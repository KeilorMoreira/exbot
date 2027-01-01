# L0 OS base (`os-base`)

Headless Linux base image for exbot: **Debian 13 (trixie) + Python 3.14 + s6-overlay v3**.
It contains no trading code, no harness (Hermes or other) and no secrets. L1 (`motor`) builds on it.

## Image contents

- Base image: `python:3.14-slim-trixie` pinned by digest (see `infra/versions.env`).
- Packages (`--no-install-recommends`): `ca-certificates`, `curl`, `xz-utils`, `tzdata`, `procps`,
  `iproute2`. No UI, no editors, no ssh server, no git.
- s6-overlay **3.2.3.2** installed from official release tarballs with per-architecture SHA-256
  verification (`x86_64` for amd64, `aarch64` for arm64).
- Service user **`hermes`** (`ARG HERMES_UID=999`, `ARG HERMES_GID=986`), home `/opt/hermes-home`,
  shell `/usr/sbin/nologin`.
- Environment: `TZ=UTC`, `LANG=C.UTF-8`, `PYTHONUNBUFFERED=1`, `PYTHONDONTWRITEBYTECODE=1`,
  `PIP_NO_CACHE_DIR=1`, `EXBOT_APP_DIR=/opt/exbot/app`, `EXBOT_STATE_DIR=/opt/exbot/state`,
  `EXBOT_DATA_DIR=/opt/exbot/data`, `EXBOT_LOG_DIR=/opt/exbot/logs`,
  `EXBOT_SECRETS_DIR=/opt/exbot/secrets`.

## Layout inside the container

| Path | Purpose | Runtime mount |
|---|---|---|
| `/opt/exbot/app` | Application code (read-only in L1) | image layer |
| `/opt/exbot/state` | Instance state, heartbeats, `instance.json` | named volume |
| `/opt/exbot/data` | Candles and spec cache | named volume |
| `/opt/exbot/logs` | Persistent logs (stdout is also captured) | named volume |
| `/opt/exbot/secrets` | Centralized secret store (`0700`, files `0600`) | named volume |

Each instance owns its volumes; two instances never share `state/` or operational credentials.

## s6-overlay contract

- `ENTRYPOINT ["/init"]`. `/init` runs the s6-overlay stages and execs **`s6-svscan`**, which
  becomes PID 1 (`/proc/1/comm` = `s6-svscan`).
- PID 1 runs as root with **only** `CAP_SETUID` and `CAP_SETGID`
  (`cap_drop: ALL` + `cap_add: [SETUID, SETGID]`, `CapEff=0xc0`); `no-new-privileges` is enabled.
- Minimal longrun service `keepalive` (`/etc/s6-overlay/s6-rc.d/keepalive`), included in the
  `user` bundle (`/etc/s6-overlay/user-bundles.d/user/contents.d/keepalive`). Its `run` script is:

  ```sh
  #!/bin/sh
  exec /command/s6-setuidgid hermes sleep infinity
  ```

  so the supervised process runs as `hermes` (`uid=999`, `gid=986`, `CapEff=0`).
- L2 will add the scheduler service; it must follow the same `s6-setuidgid hermes` pattern.

## Healthcheck

`HEALTHCHECK --interval=30s --timeout=5s --retries=3 --start-period=10s` runs
`/usr/local/bin/healthcheck.sh`, which is **fail-closed**:

1. PID 1 comm must be `s6-svscan` or `init`, and `/run/s6/basedir` must exist.
2. `s6-svstat -o up /run/service/keepalive` must report `true`.
3. A `sleep infinity` process must be running under the `hermes` UID.

If any check fails, the container is marked `unhealthy` and the script prints the reason to stderr.

## Compose: network and hardening

`infra/compose.os.yml` (minimal, valid with plain `docker compose`; no deployment tool required):

- `read_only: true` root filesystem.
- `tmpfs`: `/tmp` (`noexec,nosuid,nodev`) and `/run` (**must be `exec`**: Docker mounts tmpfs with
  `noexec` by default and s6 needs to execute `/run/s6/basedir/bin/init`).
- `cap_drop: [ALL]`, `cap_add: [SETUID, SETGID]`, `security_opt: no-new-privileges:true`,
  `pids_limit: 128`.
- Dedicated bridge network with `enable_ipv6: false`; **no published ports**.
- `TZ=UTC`; named volumes for `state`, `data`, `logs`, `secrets`.
- Outbound HTTPS is required (e.g. broker API). Restricting egress strictly to TCP 443 is a host
  firewall / proxy policy, not something the image can enforce.

## Build and run

From the repository root:

```bash
docker build -f infra/Dockerfile --target os-base -t exbot-os:0.1.0 .
docker compose -f infra/compose.os.yml up -d --build
docker compose -f infra/compose.os.yml ps
docker compose -f infra/compose.os.yml down
```

Verification (host with Docker access):

```bash
sh infra/verify-os.sh exbot-os:0.1.0
```

## Not in L0

Trading Motor (`exbot.core`), lane configs, scheduler (`supercronic`), market data, secrets values,
`pm/`, harness images, dashboard. Those belong to L1/L2 or optional profiles.

## Platforms

Debian 13 `trixie` is the default base; Ubuntu 24.04 `noble` is a planned supported variant.
Targets: `linux/amd64` and `linux/arm64`; each combination is marked supported only after passing
its build and runtime gates.
