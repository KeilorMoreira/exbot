# exbot — application stack

Application repository for the **exbot** project (formerly fxbot). It holds **only the
runtime pieces** required to install, run and operate the system — no development or
project-management material (`pm`, research drafts, session history live in
`keilor/exbot_dev`).

**Status:** bootstrap skeleton. Pieces are promoted here only after they are proven in
`keilor/exbot_dev` `main`.

## Planned contents

- Docker stack: Debian 13 base + Hermes Agent harness + trading engine + backtesting
  viewer.
- OS-level cron/timer generation for the trading lanes.
- Backtest data download directives.
- End-user documentation (`docs/`).

## Branch and review workflow

- `main` is **protected**: direct pushes are disabled. Every change goes through a pull
  request with at least 1 approval (reviewers: `keilor`, `jussmoreira`).
- Promotion from development: create a short-lived branch in this repo (e.g.
  `promote/YYYYMMDD`) from the proven pieces of `exbot_dev` `main`, open a PR to `main`,
  get it approved, merge, delete the promotion branch.
- No permanent development branch lives in this repository.

## Out of scope (for now)

- `botsettings`: future viewer section to inspect demo strategies and edit parameters
  (saving parameters would regenerate the trading cron jobs). Not implemented yet.
