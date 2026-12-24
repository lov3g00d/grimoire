#!/usr/bin/env bash
set -euo pipefail

die() {
  echo "sandbox-run: $2" >&2
  exit "$1"
}

matches() { [[ $1 =~ $2 ]]; }

usage="usage: sandbox-run <repo-dir> '<shell command>'  |  sandbox-run <repo-dir> <program> <arg>..."
[ "$#" -ge 2 ] || die 2 "$usage"
repo=$1
shift
[ -n "$1" ] || die 2 "$usage"

[ -d "$repo" ] || die 2 "not a directory: $repo"
repo=$(CDPATH='' cd -- "$repo" >/dev/null && pwd -P)
home=$(CDPATH='' cd -- "${HOME:-/}" >/dev/null 2>&1 && pwd -P) || home=/
[ "$repo" != / ] || die 2 "refusing to mount the filesystem root"
case "$home/" in
  "$repo"/*) die 2 "refusing to mount $repo: it is or contains your home directory" ;;
esac
case "$repo" in
  *:*) die 2 "repo path must not contain ':'" ;;
esac

img=${SANDBOX_IMAGE:-docker.io/library/busybox:1.36}
net=${SANDBOX_NETWORK:-none}
work_size=${SANDBOX_WORK_SIZE:-2g}
tmp_size=${SANDBOX_TMP_SIZE:-256m}
mem=${SANDBOX_MEM:-4g}
pids=${SANDBOX_PIDS:-256}
cpus=${SANDBOX_CPUS:-2}
uid=${SANDBOX_UID:-65534}
timeout=${SANDBOX_TIMEOUT:-600}
runtime=${SANDBOX_RUNTIME:-}

size='^[1-9][0-9]{0,9}[kmg]?$'
matches "$img" '^[A-Za-z0-9][A-Za-z0-9._/:@-]*$' || die 2 "SANDBOX_IMAGE is not a plain image reference"
case "$net" in
  none | bridge) ;;
  *) die 2 "SANDBOX_NETWORK must be none or bridge" ;;
esac
{ matches "$uid" '^[1-9][0-9]{0,4}$' && [ "$uid" -le 65535 ]; } ||
  die 2 "SANDBOX_UID must be a number from 1 to 65535 (under rootless podman, container uid 0 maps to your host user, which voids the jail)"
{ matches "$timeout" '^[1-9][0-9]{0,4}$' && [ "$timeout" -le 86400 ]; } ||
  die 2 "SANDBOX_TIMEOUT must be a number of seconds from 1 to 86400"
matches "$mem" "$size" || die 2 "SANDBOX_MEM must be a size such as 4g"
matches "$work_size" "$size" || die 2 "SANDBOX_WORK_SIZE must be a size such as 2g"
matches "$tmp_size" "$size" || die 2 "SANDBOX_TMP_SIZE must be a size such as 256m"
matches "$pids" '^[1-9][0-9]{0,5}$' || die 2 "SANDBOX_PIDS must be a number from 1 to 999999"
matches "$cpus" '^(0\.[0-9]*[1-9][0-9]*|[1-9][0-9]{0,2}(\.[0-9]+)?)$' || die 2 "SANDBOX_CPUS must be a positive number"
[ -z "$runtime" ] || matches "$runtime" '^[a-z][a-z0-9_-]*$' || die 2 "SANDBOX_RUNTIME must be a runtime name, not a path"

[ "$(id -u)" != 0 ] || die 2 "refusing to run as host root: this jail relies on rootless podman"
command -v podman >/dev/null 2>&1 || die 2 "podman not found"
engine=$(podman info --format '{{.Host.Security.Rootless}} {{.Host.ServiceIsRemote}}' 2>/dev/null) ||
  die 2 "cannot query the podman engine"
[ "$engine" = "true false" ] ||
  die 2 "need a local rootless podman engine (reported rootless/remote: $engine)"
podman image exists "$img" ||
  die 3 "image $img is not available locally and this wrapper never pulls. Pulling is a network fetch and a trust decision for the user to make: podman pull $img"

if [ "$#" -eq 1 ]; then mode=shell; else mode=argv; fi

args=(
  --rm
  --pull=never
  --network "$net"
  --http-proxy=false
  --timeout "$timeout"
  --cap-drop ALL
  # SETUID/SETGID exist only so the trusted bootstrap below can drop to an
  # unprivileged uid; the untrusted command runs with CapEff 0 under no-new-privs
  # and cannot reacquire them. Removing these breaks the drop (exit 97), it does
  # not harden the jail.
  --cap-add SETUID
  --cap-add SETGID
  --security-opt no-new-privileges
  --read-only
  --tmpfs "/tmp:rw,size=$tmp_size,mode=1777,nosuid,nodev"
  --tmpfs "/work:rw,size=$work_size,mode=0777,nosuid,nodev"
  --volume "$repo:/src:ro"
  --memory "$mem"
  --memory-swap "$mem"
  --pids-limit "$pids"
  --cpus "$cpus"
  --ulimit "nofile=1024:1024"
  --ulimit "fsize=1073741824:1073741824"
  --workdir /work
  --entrypoint ""
  --env "SB_UID=$uid"
  --env "SB_MODE=$mode"
  --env "SB_IMAGE=$img"
)
[ -z "$runtime" ] || args+=(--runtime "$runtime")

bootstrap=$(
  cat <<'EOF'
set -e
inner=$1
shift
cp -R /src/. /work/
chmod -R a+rwX /work
cd /work
if command -v setpriv >/dev/null 2>&1 \
   && setpriv --reuid "$SB_UID" --regid "$SB_UID" --clear-groups true 2>/dev/null; then
  exec setpriv --reuid "$SB_UID" --regid "$SB_UID" --clear-groups /bin/sh -c "$inner" sandbox "$@"
elif command -v setuidgid >/dev/null 2>&1; then
  exec setuidgid "$SB_UID" /bin/sh -c "$inner" sandbox "$@"
elif command -v su-exec >/dev/null 2>&1; then
  exec su-exec "$SB_UID:$SB_UID" /bin/sh -c "$inner" sandbox "$@"
fi
echo "sandbox-run: no setpriv/setuidgid/su-exec in image $SB_IMAGE to drop privileges" >&2
exit 97
EOF
)

inner=$(
  cat <<'EOF'
refuse() {
  echo "sandbox-run: $1, refusing to run the command" >&2
  exit 98
}
[ "$(id -u)" = "$SB_UID" ] || refuse "uid is $(id -u), not $SB_UID"
[ "$(id -g)" != 0 ] || refuse "still in gid 0"
case " $(id -G) " in *" 0 "*) refuse "still in supplementary group 0" ;; esac
grep -Eq "^CapEff:[[:space:]]*0+$" /proc/self/status || refuse "capabilities survived the privilege drop"
grep -Eq "^NoNewPrivs:[[:space:]]*1$" /proc/self/status || refuse "no-new-privileges is not set"
if [ "$SB_MODE" = shell ]; then exec /bin/sh -c "$1"; fi
exec "$@"
EOF
)

exec podman run "${args[@]}" "$img" /bin/sh -c "$bootstrap" sandbox "$inner" "$@"
