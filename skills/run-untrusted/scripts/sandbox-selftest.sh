#!/usr/bin/env bash
set -u

here=$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null && pwd -P)
run=$here/sandbox-run.sh
img=${SANDBOX_IMAGE:-docker.io/library/busybox:1.36}

fix=$(mktemp -d)
trap 'rm -rf "$fix"' EXIT
echo "selftest fixture" >"$fix/marker.txt"
before=$(ls -A "$fix"; cat "$fix/marker.txt")

pass=0
fail=0
check() {
  if [ "$2" = "$3" ]; then
    pass=$((pass + 1))
    echo "PASS $1"
  else
    fail=$((fail + 1))
    echo "FAIL $1: want '$3', got '$2'"
  fi
}

probe='
echo "uid=$(id -u)"
echo "gid=$(id -g)"
echo "groups=$(id -G)"
echo "capeff=$(sed -n "s/^CapEff:[[:space:]]*//p" /proc/self/status)"
echo "nnp=$(sed -n "s/^NoNewPrivs:[[:space:]]*//p" /proc/self/status)"
echo "ifaces=$(ls /sys/class/net 2>/dev/null | tr "\n" " ")"
( : >/src/selftest-write ) 2>/dev/null && echo src_write=yes || echo src_write=no
( : >/selftest-write ) 2>/dev/null && echo root_write=yes || echo root_write=no
( : >/work/selftest-write ) 2>/dev/null && echo work_write=yes || echo work_write=no
echo "proxy_vars=$(env | grep -ci proxy)"
echo "mem=$(cat /sys/fs/cgroup/memory.max 2>/dev/null)"
echo "pids=$(cat /sys/fs/cgroup/pids.max 2>/dev/null)"
echo "marker=$(cat /work/marker.txt 2>/dev/null)"
'

out=$(
  SANDBOX_IMAGE=$img SANDBOX_MEM=64m SANDBOX_WORK_SIZE=16m SANDBOX_TMP_SIZE=8m SANDBOX_PIDS=64 \
    http_proxy=http://proxy.invalid:3128 HTTPS_PROXY=http://proxy.invalid:3128 \
    "$run" "$fix" "$probe" 2>&1
)
rc=$?
val() { sed -n "s/^$1=//p" <<<"$out"; }

check "probe ran" "$rc" 0
if [ "$rc" != 0 ]; then echo "$out"; fi
check "runs as the throwaway uid" "$(val uid)" 65534
check "primary group is not root" "$([ "$(val gid)" != 0 ] && [ -n "$(val gid)" ] && echo yes || echo no)" yes
check "no supplementary root group" "$(case " $(val groups) " in *" 0 "*) echo no ;; *) echo yes ;; esac)" yes
check "no effective capabilities" "$(val capeff | tr -d 0)" ""
check "capability line was read" "$([ -n "$(val capeff)" ] && echo yes || echo no)" yes
check "no-new-privileges is set" "$(val nnp)" 1
check "only loopback interface" "$(val ifaces)" "lo "
check "source mount is read-only" "$(val src_write)" no
check "root filesystem is read-only" "$(val root_write)" no
check "work directory is writable" "$(val work_write)" yes
check "no proxy variables inside" "$(val proxy_vars)" 0
check "memory cap applied" "$(val mem)" 67108864
check "pid cap applied" "$(val pids)" 64
check "source copied into work" "$(val marker)" "selftest fixture"
check "host fixture unchanged" "$(ls -A "$fix"; cat "$fix/marker.txt")" "$before"

argv_out=$(SANDBOX_IMAGE=$img "$run" "$fix" printf '%s|' 'a b' c 2>&1)
check "argument vector kept intact" "$argv_out" "a b|c|"

start=$SECONDS
SANDBOX_IMAGE=$img SANDBOX_TIMEOUT=3 "$run" "$fix" 'sleep 30' >/dev/null 2>&1
rc=$?
elapsed=$((SECONDS - start))
check "timeout ends the container" "$([ "$rc" != 0 ] && [ "$elapsed" -lt 20 ] && echo yes || echo "no (exit $rc after ${elapsed}s)")" yes

SANDBOX_IMAGE=$img SANDBOX_NETWORK=host "$run" "$fix" true >/dev/null 2>&1
check "host network refused" "$?" 2
SANDBOX_IMAGE=$img SANDBOX_UID=0 "$run" "$fix" true >/dev/null 2>&1
check "uid 0 refused" "$?" 2

echo "image=$img runtime=${SANDBOX_RUNTIME:-default} passed=$pass failed=$fail"
echo "These results hold for this host, image and runtime only."
[ "$fail" = 0 ]
