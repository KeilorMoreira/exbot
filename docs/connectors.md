# Connectors — how harnesses talk to the Motor

The OS base and the Motor are the product. Hermes (or any other agent, script or human) is an
**optional client**; it connects through the Motor CLI. The Motor never imports or requires a
harness.

## Topologies

- **T1 — Motor alone (default).** The container runs the Motor and its scheduler. Operators run
  commands with `docker exec` or a local CLI.
- **T2 — Remote harness (harness on a laptop, Motor on a VPS).** The harness invokes the same CLI
  remotely through a transport. **SSH is operator-driven** (see below); an HTTPS API is a future
  option.
- **T3 — Optional joint stack.** A compose profile runs a harness service (e.g. Hermes) next to the
  Motor; it still talks to the Motor through the CLI connector, never through imports or shared
  files. Harness images are never baked into L0/L1.

## CLI connector contract (L1)

- Command form: `python -m exbot.core <command> [--json]`, with stable exit codes (0 success,
  non-zero classified errors) and machine-readable JSON on stdout.
- The connector is a thin wrapper: no business logic outside `exbot.core`.
- Secrets are never passed as CLI arguments; the Motor reads them from its central store
  (`/opt/exbot/secrets`).
- Future transports (HTTPS API, MCP) must expose the same command/JSON contract.

## SSH: operator-driven, separate from AI chat

**The AI agent does not open or drive SSH sessions as a chat channel.** Its role is to guide the
operator and provide scripts/commands/checks; the operator (or a local tool the operator runs)
executes SSH outside the conversation. Private keys never appear in chat.

The initial SSH setup is therefore **manual on the operator side**, once:

1. On the Motor host, create a restricted account (or use the existing service account) and add the
   operator's **public** key to `~/.ssh/authorized_keys`; prefer a dedicated key without a
   passphrase stored in an agent, or a hardware-backed key.
2. Optionally restrict the key with `authorized_keys` options (e.g. `restrict`, `from="<operator IP>"`)
   and/or a wrapper command that only allows `python -m exbot.core ...`.
3. On the operator machine, add an alias in `~/.ssh/config`:

   ```sshconfig
   Host exbot-motor
       HostName <motor-host>
       User <restricted-user>
       IdentityFile ~/.ssh/id_ed25519_exbot
       IdentitiesOnly yes
   ```

4. Verify from the operator terminal:

   ```bash
   ssh exbot-motor 'python3 -m exbot.core status --json'
   ```

5. A local script or the harness's tool layer can then run the same `ssh` command; the connection is
   still initiated outside the chat and can be audited/revoked by the operator.

Notes:

- The Motor CLI (`exbot.core`) does not exist yet in L0; this contract is implemented in L1.
- L0 has no SSH server inside the container. Remote access to the host is the host's responsibility;
  containers expose no ports.
- For local development the operator can also run commands through `docker exec` on the host.

## Future connectors

- **HTTPS API** on the Motor (authenticated, same JSON contract) for remote harnesses without SSH.
- **MCP** wrapper (higher token/consumption cost) exposing the same CLI contract; optional.
