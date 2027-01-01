# exbot — application stack

Application repository for the **exbot** project. It holds **only the runtime pieces**
required to install, run and operate the system — no development or project-management
material (those live in the private development repository).

**Status:** L0 OS base promoted (S1–S2). Pieces are promoted here only after they are
proven in the private development repository `main`.

## Promoted pieces

- `infra/` — **L0 OS base (`os-base`)**: headless Debian 13 + Python 3.14 + s6-overlay v3
  container base. Includes `Dockerfile`, `versions.env` (pinned base digest + s6 SHA-256),
  `healthcheck.sh` (fail-closed), minimal s6 `keepalive` service running as `hermes`,
  minimal `compose.os.yml` (read-only rootfs, `cap_drop: ALL`, `no-new-privileges`,
  IPv6 off, no published ports), `verify-os.sh` and `README.md`.
- `.dockerignore` — build context exclusions (no `pm/`, no `.env*`, no state/secrets).
- `docs/` — technical and end-user documentation. Start at [`docs/README.md`](docs/README.md).

## Architecture (summary)

- **L0 `os-base`**: Debian 13 + Python 3.14 + s6-overlay v3; service user `hermes`
  (uid/gid `999/986`); clean layout `/opt/exbot/{app,state,data,logs,secrets}`
  (secrets `0700`, outside the code tree); no Hermes, no `pm`, no secrets in layers.
- **L1 Motor CLI (`exbot.core`)** — next layer to promote: lane manifest (1..N lanes),
  runner generators, `core secrets` central store, autonomous instance data.
- **Harness optional**: Hermes (or any other agent/script) connects to the Motor through
  its CLI connector; it is never required inside the OS base image.
- **Platforms**: Debian 13 (`trixie`, default) and Ubuntu 24.04 (`noble`); `linux/amd64`
  and `linux/arm64`.

## Build and run (plain Docker / Compose — no Dokploy required)

```bash
# from the repository root
docker build -f infra/Dockerfile --target os-base -t exbot-os:0.1.0 .
docker compose -f infra/compose.os.yml up -d --build
docker compose -f infra/compose.os.yml ps
```

Verification on a host with Docker access: `sh infra/verify-os.sh exbot-os:0.1.0`.
Deployment through Dokploy (or any other tool) is optional and never required by the app.

## Branch and review workflow

- `main` is **protected**: direct pushes are disabled. Every change goes through a pull
  request with at least 1 approval (reviewers: `keilor`, `jussmoreira`).
- Promotion from development: create a short-lived branch in this repo (e.g.
  `promote/YYYYMMDD`) from the proven pieces of the private development repository `main`, open a PR to `main`,
  get it approved, merge, delete the promotion branch.
- No permanent development branch lives in this repository.
- Release images use semantic versions (`exbot-os:<version>`, `exbot-motor:<version>`);
  no `:dev` tags.

## Out of scope (for now)

- `botsettings`: future viewer section to inspect demo strategies and edit parameters
  (saving parameters would regenerate the trading cron jobs). Not implemented yet.
