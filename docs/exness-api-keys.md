# Exness Trading API — API key scopes and limits

Reference: <https://exness-api.com/authentication/api-key-and-host-setup> and
<https://exness-api.com/documentation/create-api-key>.

## Limits (official)

- Each user can have up to **30 active API keys**.
- Each key can have **at least one and no more than four scopes**.
- Trading and Partnership each offer **Full access** or **Read-only**; at most one of them per group.
  Transfers scopes are separate and follow their own dependency rules.

| Option in Key Management | What it allows | Condition |
|---|---|---|
| Trading — **Full access** | Place orders, manage positions, change desired leverage or execution type, deposit to own trial account | **Exactly one** trading account |
| Trading — **Read-only** | View account, position and trading data | **From 1 to 10** trading accounts |

- **Allowed IPs** are configured per key and must include the IPv4 address of the host running the
  Motor. The API client forces IPv4; an IPv6 egress triggers `401 AUTH_INVALID_API_KEY`.
- Rate limits are not fixed constants: fetch them at startup with
  `GET /v1/configuration/accounts/{account_id}/limits`. The endpoint returns configured limits, not
  remaining quota; the client must store them and count sent requests locally.

## What this means for exbot

- **One lane = one trading account = one Full key.** N lanes need N Full keys (one per account); the
  30-key ceiling per user leaves room for many lanes. This matches the invariant "one instance per
  account": two lanes or replicas sharing a key and state would duplicate orders.
- The «10» is the reach of a **Read-only** key (monitoring up to 10 accounts), not of a Full key: a
  Full key can only operate one account.
- The key identifier (`exnsk-…`, public) is not the signing key. The Ed25519 private key is stored
  in the instance secret store (`/opt/exbot/secrets`, file mode `600`); never print or commit it.
- Key rotation: create the new key in Key Management (same scope, same allowed IP, new public key),
  install it through the secrets CLI, run `secrets check --verify-broker`, then revoke the old key.
  The old key must not be reused across lanes.
- Read-only keys are not used for trading lanes; they are the natural choice for dashboards or
  monitoring that needs several accounts per key.
- See [secrets-management.md](secrets-management.md) for the CLI contract.
