#!/bin/sh
# Strict fail-closed healthcheck for the exbot OS base (L0).
# Fails if: PID 1 is not s6-overlay /init, the keepalive service is not up,
# or the keepalive process is not running as the hermes service user.
set -eu

fail() {
  echo "unhealthy: $*" >&2
  exit 1
}

# 1) PID 1 must be the s6-overlay supervision tree (/init execs s6-svscan)
pid1_comm="$(cat /proc/1/comm 2>/dev/null || true)"
case "$pid1_comm" in
  s6-svscan|init) ;;
  *) fail "PID 1 is not s6-svscan/init (got: ${pid1_comm:-empty})" ;;
esac
[ -d /run/s6/basedir ] || fail "s6 basedir /run/s6/basedir is missing"

# 2) keepalive service must be up
up="$(/command/s6-svstat -o up /run/service/keepalive 2>/dev/null || true)"
[ "$up" = "true" ] || fail "s6 service keepalive is not up (s6-svstat: ${up:-error})"

# 3) keepalive process must run as hermes (UID from the user database)
hermes_uid="$(id -u hermes 2>/dev/null || true)"
[ -n "$hermes_uid" ] || fail "service user hermes does not exist"
pgrep -u "$hermes_uid" -f 'sleep infinity' >/dev/null 2>&1 \
  || fail "keepalive process is not running as hermes (uid ${hermes_uid})"

echo "healthy: /init PID 1, keepalive up, hermes uid ${hermes_uid}"
