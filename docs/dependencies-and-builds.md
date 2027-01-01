# Dependencies, versions and reproducible builds

## Single source of reference versions

`infra/versions.env` holds the reference values for L0:

| Key | Meaning |
|---|---|
| `APP_VERSION` | Semantic version of the app image (`0.1.0` initially) |
| `BASE_IMAGE` | `python:3.14-slim-trixie@sha256:<index-digest>` (pinned) |
| `HERMES_UID` / `HERMES_GID` | Service user ids (`999` / `986`) |
| `S6_OVERLAY_VERSION` | s6-overlay version (`3.2.3.2`) |
| `S6_OVERLAY_NOARCH_SHA256` | SHA-256 of `s6-overlay-noarch.tar.xz` |
| `S6_OVERLAY_AMD64_SHA256` | SHA-256 of `s6-overlay-x86_64.tar.xz` |
| `S6_OVERLAY_ARM64_SHA256` | SHA-256 of `s6-overlay-aarch64.tar.xz` |

The Dockerfile declares `ARG` defaults with the same values; `infra/verify-os.sh` fails if
`versions.env` and the Dockerfile defaults diverge.

## Reproducibility model

- The base image is pinned by **digest** (multi-arch index), not by tag.
- s6-overlay tarballs are pinned by version and verified with `sha256sum -c` per architecture.
- `apt-get` installs the current package versions unless a Debian snapshot is used; true bit-for-bit
  reproducibility is not claimed. Each build records the base digest, platform, distro and
  `dpkg-query -W` output (OCI labels / build-info). Two consecutive builds are compared on base
  digest, app layers and package manifest.
- Python dependencies (L1): the runtime image installs from a full transitive lockfile with hashes,
  `pip install --require-hashes -r requirements.lock`; `pyproject.toml` keeps development ranges.

## Image tags

- Public/release tags are semantic and derived from tags of this repository:
  `exbot-os:<version>` (L0) and `exbot-motor:<version>` (L1). `:latest` is produced only for
  approved releases.
- Local/development builds use non-publishable `exbot-lab-*` tags.
- No `:dev` tags.

## Multi-architecture and distro variants

- Architectures: `linux/amd64` and `linux/arm64` (`TARGETARCH` selects the s6 tarball).
- Default distro: Debian 13 `trixie`. Ubuntu 24.04 `noble` is a planned supported variant via
  `BASE_IMAGE`; each combination is marked supported only after its gates pass.

## Package and layout checks

- No `COPY . .`: the Dockerfile copies only `infra/` pieces needed by each stage.
- `.dockerignore` excludes `.git`, `pm`, `.venv`, `.env*`, `state/`, `secrets/`, `results/` and data.
- `infra/verify-os.sh` checks `versions.env` vs Dockerfile args, identity/time, healthcheck,
  exported filesystem for `pm/` and secret-like files.
