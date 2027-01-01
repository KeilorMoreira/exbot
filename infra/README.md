# infra — exbot OS base (L0)

Headless Debian 13 + Python 3.14 + s6-overlay v3 base image for exbot (`os-base` stage).
Part of **CRDV-154 · OS Base**; plan: `/opt/hermes-home/.hermes/plans/2027-01-01_2018-os-base-docker-plan.md`.

## Build / run (plain Docker, no Dokploy required)

```bash
# from the repo root
docker build -f infra/Dockerfile --target os-base -t exbot-lab-os:s1 .
docker run --rm --user hermes exbot-lab-os:s1 id        # uid=999(hermes) gid=986(hermes)
docker run --rm --user hermes exbot-lab-os:s1 python3 -V
docker compose -f infra/compose.os.yml up -d --build
docker compose -f infra/compose.os.yml ps
docker compose -f infra/compose.os.yml down
```

Verification script: `sh infra/verify-os.sh exbot-lab-os:s1` (run by Keilor; `hermes` has no Docker socket).

## Files

- `Dockerfile` — multi-stage, currently only `os-base` (L0); `motor`, `motor-test`, `cron` come in L1/L2.
- `versions.env` — reference versions/digests; defaults in Dockerfile `ARG` must match (checked by `verify-os.sh`).
- `compose.os.yml` — minimal compose (layout, network `enable_ipv6: false`, hardening `read_only` + `cap_drop ALL` + `no-new-privileges`).
- `s6/keepalive` — minimal s6 service running as `hermes` via `s6-setuidgid`; included in the `user` bundle.
- `healthcheck.sh` — fail-closed: PID 1 `/init`, `keepalive` up, process running as `hermes`.

## Layout inside the container

`/opt/exbot/app` (code, read-only in L1), `/opt/exbot/state`, `/opt/exbot/data`, `/opt/exbot/logs`,
`/opt/exbot/secrets` (`0700`, instance-owned volume). No `pm/`, no `exbot_dev` paths, no Hermes.

## Notes

- Dokploy (our own deployment tool) can run this compose in project `DevTesting`; the files stay
  valid with plain `docker compose`.
- No secrets are copied into the image; `.dockerignore` excludes `.env*`, `state/`, `secrets/`, `pm/`.
