#!/bin/sh
# Verification for L0 OS base (S1–S4). Run by Keilor on a host with Docker
# (the hermes user has no Docker socket access).
# Usage: sh infra/verify-os.sh [image-tag]   (from the repo root)
set -eu

IMG="${1:-exbot-lab-os:s1}"
cd "$(dirname "$0")/.."

echo "== 1) versions.env vs Dockerfile ARG defaults =="
for key in BASE_IMAGE HERMES_UID HERMES_GID S6_OVERLAY_VERSION \
           S6_OVERLAY_NOARCH_SHA256 S6_OVERLAY_AMD64_SHA256 S6_OVERLAY_ARM64_SHA256; do
  val="$(grep -E "^${key}=" infra/versions.env | cut -d= -f2-)"
  [ -n "$val" ] || { echo "FAIL: ${key} missing in infra/versions.env"; exit 1; }
  grep -q "^ARG ${key}=${val}$" infra/Dockerfile \
    || { echo "FAIL: Dockerfile ARG default for ${key} does not match versions.env"; exit 1; }
done
echo "OK: versions.env and Dockerfile ARG defaults match"

echo "== 2) build os-base =="
docker build -f infra/Dockerfile --target os-base -t "$IMG" .
echo "OK: build finished"

echo "== 3) identity / python / time =="
docker run --rm --user hermes "$IMG" id
docker run --rm --user hermes "$IMG" python3 -V
docker run --rm --user hermes "$IMG" date

echo "== 4) s6 init + healthcheck =="
CID="$(docker run -d --name exbot-os-verify "$IMG")"
sleep 3
docker exec exbot-os-verify ps -p 1 -o pid,comm,args
docker exec exbot-os-verify /usr/local/bin/healthcheck.sh
docker exec exbot-os-verify /command/s6-svstat -o up /run/service/keepalive

echo "== 5) no secrets / no pm in image filesystem =="
docker export "$CID" | tar -tf - | grep -E 'opt/hermes-home/exbot_dev/pm(/|$)' \
  && { echo "FAIL: pm present in image"; docker rm -f exbot-os-verify >/dev/null; exit 1; } || echo "OK: no pm"
docker export "$CID" | tar -tf - | grep -E '\.env($|\.)|secrets/.*\.pem|exnsk-' \
  && { echo "FAIL: secret-like path in image"; docker rm -f exbot-os-verify >/dev/null; exit 1; } || echo "OK: no secret files"

docker rm -f exbot-os-verify >/dev/null

echo "ALL CHECKS PASSED for $IMG"
