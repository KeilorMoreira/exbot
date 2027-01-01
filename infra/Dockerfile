# syntax=docker/dockerfile:1.7
# exbot OS base (L0) — headless Debian 13 + Python 3.14 + s6-overlay v3.
# Build from the repo root:
#   docker build -f infra/Dockerfile --target os-base -t exbot-lab-os:s1 .
# Do not copy the whole repo here (no `COPY . .`); no secrets in layers.

ARG BASE_IMAGE=python:3.14-slim-trixie@sha256:6d1ef73b35eb9aa9e2e268517bc82e2e8ec7a74dbac397b46c70b020331084d0

FROM ${BASE_IMAGE} AS os-base

ARG APP_VERSION=0.1.0
ARG HERMES_UID=999
ARG HERMES_GID=986
ARG S6_OVERLAY_VERSION=3.2.3.2
ARG S6_OVERLAY_NOARCH_SHA256=5379750ed30a84bbd2e2dd74847ba6b5bd29cd0b2e3ea2ec58049b57eb2eda12
ARG S6_OVERLAY_AMD64_SHA256=e6befcc96a437a3831386ecfc51808c5d3e939dc5fe3c02ae9284599e8aa2408
ARG S6_OVERLAY_ARM64_SHA256=b17f17a82e7a515c682a91edaf2ffdabb73f891981b6c1fd712115693a2f8b4c

LABEL org.opencontainers.image.title="exbot-os" \
      org.opencontainers.image.description="Headless Debian 13 + Python 3.14 OS base for exbot (L0)" \
      org.opencontainers.image.version="${APP_VERSION}" \
      org.opencontainers.image.base.name="${BASE_IMAGE}"

ENV TZ=UTC \
    LANG=C.UTF-8 \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    EXBOT_APP_DIR=/opt/exbot/app \
    EXBOT_STATE_DIR=/opt/exbot/state \
    EXBOT_DATA_DIR=/opt/exbot/data \
    EXBOT_LOG_DIR=/opt/exbot/logs \
    EXBOT_SECRETS_DIR=/opt/exbot/secrets

# Essential headless packages only (no UI, no editors, no ssh/git).
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates \
      curl \
      xz-utils \
      tzdata \
      procps \
      iproute2 \
 && rm -rf /var/lib/apt/lists/*

# s6-overlay v3 with per-architecture SHA-256 verification (amd64 + arm64).
RUN set -eux; \
    arch="$(dpkg --print-architecture)"; \
    case "$arch" in \
      amd64) s6arch="x86_64";  s6sha="${S6_OVERLAY_AMD64_SHA256}" ;; \
      arm64) s6arch="aarch64"; s6sha="${S6_OVERLAY_ARM64_SHA256}" ;; \
      *) echo "unsupported architecture: $arch" >&2; exit 1 ;; \
    esac; \
    base="https://github.com/just-containers/s6-overlay/releases/download/v${S6_OVERLAY_VERSION}"; \
    curl -fsSL -o /tmp/s6-overlay-noarch.tar.xz "${base}/s6-overlay-noarch.tar.xz"; \
    echo "${S6_OVERLAY_NOARCH_SHA256}  /tmp/s6-overlay-noarch.tar.xz" | sha256sum -c -; \
    curl -fsSL -o /tmp/s6-overlay-arch.tar.xz "${base}/s6-overlay-${s6arch}.tar.xz"; \
    echo "${s6sha}  /tmp/s6-overlay-arch.tar.xz" | sha256sum -c -; \
    tar -C / -Jxpf /tmp/s6-overlay-noarch.tar.xz; \
    tar -C / -Jxpf /tmp/s6-overlay-arch.tar.xz; \
    rm -f /tmp/s6-overlay-noarch.tar.xz /tmp/s6-overlay-arch.tar.xz

# Service user (uid/gid parametrizable) + clean instance layout (no exbot_dev, no pm).
RUN set -eux; \
    groupadd -g "${HERMES_GID}" hermes; \
    useradd -m -d /opt/hermes-home -u "${HERMES_UID}" -g "${HERMES_GID}" -s /usr/sbin/nologin hermes; \
    mkdir -p /opt/exbot/app /opt/exbot/state /opt/exbot/data/cache /opt/exbot/logs /opt/exbot/secrets; \
    chown -R hermes:hermes /opt/exbot; \
    chmod 700 /opt/exbot/secrets

# Minimal s6 service (keepalive) running as hermes + strict healthcheck.
COPY infra/s6/keepalive /etc/s6-overlay/s6-rc.d/keepalive
COPY infra/s6/user-bundles.d/user/contents.d/keepalive /etc/s6-overlay/user-bundles.d/user/contents.d/keepalive
COPY infra/healthcheck.sh /usr/local/bin/healthcheck.sh
RUN chmod 755 /etc/s6-overlay/s6-rc.d/keepalive/run /usr/local/bin/healthcheck.sh \
 && chmod 644 /etc/s6-overlay/s6-rc.d/keepalive/type \
             /etc/s6-overlay/s6-rc.d/keepalive/dependencies.d/base \
             /etc/s6-overlay/user-bundles.d/user/contents.d/keepalive

HEALTHCHECK --interval=30s --timeout=5s --retries=3 --start-period=10s \
  CMD ["/usr/local/bin/healthcheck.sh"]

ENTRYPOINT ["/init"]
