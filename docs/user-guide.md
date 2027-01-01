# exbot user guide

Outline of the end-user documentation (extended as runtime pieces are promoted).

## 1. Installation

- Requirements: Docker, Docker Compose, outbound HTTPS to the broker API.
- Build and run the OS base from this repository (see [os-base.md](os-base.md)):

  ```bash
  docker build -f infra/Dockerfile --target os-base -t exbot-os:0.1.0 .
  docker compose -f infra/compose.os.yml up -d --build
  ```

- Deploying on a fresh host; any Docker host or deployment tool may run the Compose files; they
  remain valid with plain `docker compose`.
- Secrets and configuration are never committed to the repository (see
  [secrets-management.md](secrets-management.md)).

## 2. Configuration

- Instance layout: `/opt/exbot/{app,state,data,logs,secrets}`; one instance owns its volumes.
- Broker API keys and allowed IPs: see [exness-api-keys.md](exness-api-keys.md).
- Lane manifest (1..N lanes) and runner generation are contracted for L1.

## 3. Backtesting viewer

- Launching the static viewer.
- Reading runs, metrics and analytics.

## 4. Trading lanes and schedules

- How the scheduler and lane jobs are generated (L2, `supercronic` in UTC).
- Checking lane status and heartbeats (`/opt/exbot/state`).

## 5. Backtest data

- Download directives and expected layout (`/opt/exbot/data`).

## 6. Updates and recovery

- Updating from a new promoted version / release tag.
- Backup and restore of instance volumes (`state`, `data`, `secrets`).
- Secrets rotation: see [secrets-management.md](secrets-management.md).
