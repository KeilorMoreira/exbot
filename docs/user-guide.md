# exbot user guide

Outline of the end-user documentation (to be filled as runtime pieces are promoted).

## 1. Installation
- Requirements: Docker, Docker Compose, outbound HTTPS to the broker API.
- Deploying the stack on a fresh host.
- Secrets and configuration (never committed to the repository).

## 2. Configuration
- Environment files per account/lane.
- Broker API keys and allowed IPs.

## 3. Backtesting viewer
- Launching the static viewer.
- Reading runs, metrics and analytics.

## 4. Trading lanes and schedules
- How the OS cron/timer jobs are generated.
- Checking lane status and heartbeats.

## 5. Backtest data
- Download directives and expected layout.

## 6. Updates and recovery
- Updating from a new promoted version.
- Backup and restore.
