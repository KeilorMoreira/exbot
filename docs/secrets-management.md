# Secrets management

Centralized, per-instance secret store managed by the Motor CLI. **L0 only creates the empty store
directory and mounts it as a volume; the CLI below is the L1 contract.**

## Store location and permissions

- Directory: `EXBOT_SECRETS_DIR=/opt/exbot/secrets`, **outside the code tree** (`/opt/exbot/app`).
- Mode `0700`, owned by the service user `hermes` (`uid 999`, `gid 986`); files `0600`, written
  atomically (temp file + rename).
- Mounted as a dedicated volume per instance. Never baked into the image, never committed to git,
  never shared between instances.
- One active instance per trading account: two instances must not hold operational credentials for
  the same account.
- Backends: `FileSecretStore` (default) behind a `SecretStore` interface; a Docker-secrets
  (`/run/secrets/...`) or external manager backend can be added without changing the CLI.

## CLI contract (L1)

```bash
python -m exbot.core secrets init
python -m exbot.core secrets add --account <account_id>
python -m exbot.core secrets add --account <account_id> --api-key-stdin
python -m exbot.core secrets list
python -m exbot.core secrets check --verify-broker
python -m exbot.core secrets rotate --account <account_id>
```

- `secrets add` prompts for the API key with hidden input (`getpass`) or reads it from stdin with
  `--api-key-stdin`; it generates or imports the Ed25519 signing key pair, writes files atomically
  (`0600`), and prints only the public key / fingerprint to register in the broker's Key Management.
- Example without putting the secret in shell history or process arguments:

  ```bash
  read -s EXN_KEY
  printf '%s' "$EXN_KEY" | docker compose exec -T -u hermes os-base \
    python -m exbot.core secrets add --account <account_id> --api-key-stdin
  unset EXN_KEY
  ```

- `secrets list` prints metadata only (account, logical name, fingerprint, permissions, last
  rotation); it never prints values.
- `secrets check --verify-broker` validates file permissions, key format and broker authentication
  without printing secrets.
- `secrets rotate` validates the new key before the atomic replacement; revoking the old key in the
  broker's Key Management is an explicit manual step.
- The CLI never accepts the API key or private key as a visible command-line argument.

## Rules

- Never paste secrets in chat, tickets, commits, logs or documentation.
- Never read `.env` files to bypass the CLI; the Motor loads secrets from the central store.
- Backups of the secrets volume must be encrypted and access-controlled; restoring a backup into a
  different instance requires a deliberate decision (the account binding changes).
- See [exness-api-keys.md](exness-api-keys.md) for broker key scopes and rotation specifics.
