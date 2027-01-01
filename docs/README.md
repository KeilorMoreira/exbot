# exbot documentation

Operational and technical reference for the **exbot** application.

## Documents

- [os-base.md](os-base.md) — L0 OS base (`os-base`): image contents, layout, s6 contract,
  healthcheck, network and hardening, build/run and verification.
- [secrets-management.md](secrets-management.md) — centralized secret store and `secrets` CLI
  contract (L1; L0 only creates the empty store directory).
- [dependencies-and-builds.md](dependencies-and-builds.md) — pinned versions/digests, s6 SHA-256,
  dependency lockfile with hashes, reproducibility, multi-architecture, image tags.
- [connectors.md](connectors.md) — how external harnesses/scripts connect to the Motor
  (optional; SSH is operator-driven and separate from AI chat).
- [exness-api-keys.md](exness-api-keys.md) — broker API key scopes, limits and rotation.
- [user-guide.md](user-guide.md) — end-user guide outline (installation, configuration, operation).

## Status by layer

| Layer | Piece | Status |
|---|---|---|
| L0 | `os-base` (Debian 13 + Python 3.14 + s6-overlay v3) | **Implemented** (S1–S2 verified: build, layout, s6 supervision, healthcheck, network/hardening) |
| L1 | Motor CLI `exbot.core` (lanes, runners, `secrets` CLI, autonomous data) | Contracted — next layer to promote |
| L2 | Scheduler (`supercronic`, 1..N lanes) | Contracted |
| Optional | Harness connectors (Hermes or other CLI clients; remote SSH/API) | Contracted; never required inside the OS base image |

## Principles

- The OS base and Motor are the product; a harness (Hermes, another agent, a script or a human)
  is an **optional client** that talks to the Motor through its CLI connector.
- No `pm/`, development notes, personal strategies or secrets in this repository or in image layers.
- Every piece is proven in the private development repository and promoted here through a reviewed
  pull request.
