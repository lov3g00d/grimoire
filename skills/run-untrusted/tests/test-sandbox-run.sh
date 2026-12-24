#!/usr/bin/env bash
set -u

here=$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null && pwd -P)
run=$here/../scripts/sandbox-run.sh

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/repo" "$tmp/home/project" "$tmp/a:b"
log=$tmp/podman.log

cat >"$tmp/bin/podman" <<'EOF'
#!/usr/bin/env bash
case "${1:-}" in
  info) echo "${STUB_INFO:-true false}" ;;
  image) exit "${STUB_IMAGE_EXISTS:-0}" ;;
  run) shift; printf '%s\0' "$@" >"$STUB_LOG" ;;
  *) exit 64 ;;
esac
EOF
chmod +x "$tmp/bin/podman"

for v in ${!SANDBOX_@} ${!STUB_@}; do unset "$v"; done
unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY
export PATH="$tmp/bin:$PATH" STUB_LOG="$log" HOME="$tmp/home"

pass=0
fail=0
ok() { pass=$((pass + 1)); }
bad() { fail=$((fail + 1)); echo "FAIL: $1"; }

sb() {
  local envs=()
  while [ "$1" != -- ]; do envs+=("$1"); shift; done
  shift
  rm -f "$log"
  env "${envs[@]}" "$run" "$@" >"$tmp/out" 2>"$tmp/err"
}

refuses() {
  local code=$1 name=$2 rc
  shift 2
  sb "$@"
  rc=$?
  if [ "$rc" = "$code" ] && [ ! -e "$log" ]; then
    ok
  else
    bad "$name: want exit $code and no engine run, got exit $rc$([ -e "$log" ] && echo ' and an engine run')"
  fi
}

runs() {
  local name=$1 rc
  shift
  sb "$@"
  rc=$?
  if [ "$rc" = 0 ] && [ -e "$log" ]; then ok; else bad "$name: want an engine run, got exit $rc: $(cat "$tmp/err")"; fi
}

has_arg() {
  local a
  [ -e "$log" ] || return 1
  while IFS= read -r -d '' a; do
    [ "$a" = "$1" ] && return 0
  done <"$log"
  return 1
}

has_pair() {
  local a prev=
  [ -e "$log" ] || return 1
  while IFS= read -r -d '' a; do
    [ "$prev" = "$1" ] && [ "$a" = "$2" ] && return 0
    prev=$a
  done <"$log"
  return 1
}

expect_arg() { if has_arg "$2"; then ok; else bad "$1: missing argument $2"; fi; }
expect_pair() { if has_pair "$2" "$3"; then ok; else bad "$1: missing $2 $3"; fi; }

repo=$tmp/repo

runs "default run" -- "$repo" 'echo hi && id'
expect_pair "default network" --network none
expect_arg "no implicit pull" --pull=never
expect_arg "no proxy passthrough" --http-proxy=false
expect_pair "default timeout" --timeout 600
expect_pair "capabilities dropped" --cap-drop ALL
expect_pair "no new privileges" --security-opt no-new-privileges
expect_arg "read-only root" --read-only
expect_pair "source mounted read-only" --volume "$repo:/src:ro"
expect_pair "default uid" --env SB_UID=65534
expect_pair "shell mode for one argument" --env SB_MODE=shell
expect_arg "shell string passed whole" 'echo hi && id'

runs "argv run" -- "$repo" printf '%s|' 'a b' c
expect_pair "argv mode for several arguments" --env SB_MODE=argv
expect_arg "argv element kept whole" 'a b'
if has_arg 'printf %s| a b c'; then bad "argv run: arguments were flattened into one string"; else ok; fi

runs "bridge network" SANDBOX_NETWORK=bridge -- "$repo" true
expect_pair "bridge network" --network bridge
refuses 2 "host network" SANDBOX_NETWORK=host -- "$repo" true
refuses 2 "container network" SANDBOX_NETWORK=container:x -- "$repo" true
refuses 2 "namespace network" SANDBOX_NETWORK=ns:/proc/1/ns/net -- "$repo" true

runs "numeric uid" SANDBOX_UID=1000 -- "$repo" true
expect_pair "numeric uid" --env SB_UID=1000
for u in 0 00 root -1 65536 1.5 '1 2'; do
  refuses 2 "uid '$u'" "SANDBOX_UID=$u" -- "$repo" true
done

runs "custom timeout" SANDBOX_TIMEOUT=30 -- "$repo" true
expect_pair "custom timeout" --timeout 30
for t in 0 abc -5 999999; do
  refuses 2 "timeout '$t'" "SANDBOX_TIMEOUT=$t" -- "$repo" true
done

refuses 2 "memory value" 'SANDBOX_MEM=4g --privileged' -- "$repo" true
refuses 2 "work size value" SANDBOX_WORK_SIZE=lots -- "$repo" true
refuses 2 "tmp size value" SANDBOX_TMP_SIZE=1x -- "$repo" true
refuses 2 "pids value" SANDBOX_PIDS=-1 -- "$repo" true
refuses 2 "cpus value" SANDBOX_CPUS=all -- "$repo" true
refuses 2 "image starting with a dash" SANDBOX_IMAGE=--privileged -- "$repo" true
refuses 2 "image with a space" 'SANDBOX_IMAGE=busybox --privileged' -- "$repo" true
refuses 2 "runtime given as a path" SANDBOX_RUNTIME=/tmp/runtime -- "$repo" true
runs "named runtime" SANDBOX_RUNTIME=runsc -- "$repo" true
expect_pair "named runtime" --runtime runsc

refuses 3 "image not local" STUB_IMAGE_EXISTS=1 -- "$repo" true
if grep -q 'podman pull' "$tmp/err"; then ok; else bad "image not local: message does not name the pull command"; fi
refuses 2 "remote engine" 'STUB_INFO=true true' -- "$repo" true
refuses 2 "rootful engine" 'STUB_INFO=false false' -- "$repo" true

refuses 2 "missing command" -- "$repo"
refuses 2 "empty command" -- "$repo" ''
refuses 2 "missing directory" -- "$tmp/nope" true
refuses 2 "filesystem root" -- / true
refuses 2 "home directory" -- "$tmp/home" true
refuses 2 "ancestor of home" -- "$tmp" true
refuses 2 "path with a colon" -- "$tmp/a:b" true
runs "directory inside home" -- "$tmp/home/project" true

mkdir -p "$tmp/cwd/r" "$tmp/decoy/r"
rm -f "$log"
(cd "$tmp/cwd" && env CDPATH="$tmp/decoy" "$run" r true >"$tmp/out" 2>"$tmp/err")
expect_pair "relative path ignores CDPATH" --volume "$tmp/cwd/r:/src:ro"

runs "guard run" -- "$repo" true
if grep -aq 'NoNewPrivs' "$log"; then ok; else bad "in-container guard does not check no-new-privileges"; fi

echo "passed=$pass failed=$fail"
[ "$fail" = 0 ]
