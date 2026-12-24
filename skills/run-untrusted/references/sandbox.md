# Sandbox reference

Detail for `scripts/sandbox-run.sh`: its settings, why the image is trusted code, and what has and has not been checked.

## Settings (environment variables)

Every value is validated; anything outside the stated form exits 2 before the engine is called.

- `SANDBOX_IMAGE` a plain image reference that is already local (default `docker.io/library/busybox:1.36`, shell only).
- `SANDBOX_NETWORK` `none` (default) or `bridge`; `bridge` only on explicit user request. No other mode is accepted.
- `SANDBOX_UID` the uid the command runs as, 1 to 65535 (default 65534). Never 0 and never a name.
- `SANDBOX_TIMEOUT` seconds before the container is killed, 1 to 86400 (default 600).
- `SANDBOX_MEM` memory cap, default `4g`. Swap is pinned equal to it. tmpfs counts against this cap, so keep it above `SANDBOX_WORK_SIZE + SANDBOX_TMP_SIZE`.
- `SANDBOX_WORK_SIZE` / `SANDBOX_TMP_SIZE` tmpfs sizes (default `2g` / `256m`).
- `SANDBOX_PIDS` / `SANDBOX_CPUS` process and CPU caps (default `256` / `2`).
- `SANDBOX_RUNTIME` a runtime name such as `runsc` (gVisor) for a user-space kernel. Run the self-test with it set before relying on it; some rootless gVisor setups do not enforce the cgroup caps.

Exit codes from the wrapper itself: 2 a refused setting, path, or engine; 3 image not local; 97 the image has no privilege-drop tool; 98 the drop did not take effect. Any other code is the command's own, or the engine's when the timeout fires.

## Image trust

The image is trusted code. Its shell, `cp`, `chmod`, and privilege-drop tool run as container root, which rootless podman maps to your own user, before the command is dropped to the throwaway uid.

- Use official runtime images the user already chose to pull, e.g. `docker.io/library/python:3.12-slim`, `docker.io/library/node:22-slim`. Prefer a digest reference (`name@sha256:...`) over a tag when the user has one; a tag can move.
- The wrapper never pulls. A missing image exits 3 and prints the `podman pull` command; that fetch is the user's to run.
- Never use an image the repo names, builds, or ships, and never bake the repo into an image. That defeats the read-only-source guarantee.
- The image needs one of `setpriv`, `setuidgid`, or `su-exec`.

## What is checked, and where

**Before anything starts (static).** The wrapper refuses host root, a remote or rootful engine, a missing image, a repo path that is `/` or contains your home directory, and any out-of-range setting. `tests/test-sandbox-run.sh` covers these, and the flags the wrapper passes, with a stub engine. It starts no container and proves nothing about enforcement.

**Inside the container, on every run.** Before the command starts, a guard confirms the uid, that neither the primary nor a supplementary group is root, that no effective capability remains, and that no-new-privileges is set. If any is off it exits 98 and the command does not run.

**At run time, on this host.** `scripts/sandbox-selftest.sh` observes from inside a real container, with a harmless fixture, that: the command runs as the throwaway uid with no root group and no effective capabilities, no-new-privileges is set, only loopback exists, `/src` and the root filesystem are read-only, no proxy variable is present, the memory and pid caps read back, the timeout ends the container, an argument vector arrives intact, and the host fixture is unchanged. These hold only for the host, image, and runtime it ran with.

## What is not covered

- **The host's Podman configuration.** The wrapper sets its own flags and trusts the rest. A `containers.conf` or similar that adds mounts, environment variables, devices, or default capabilities is passed through untouched, and the self-test looks for only some of that (proxy variables, capabilities). Check the configuration before relying on the jail on a host you did not set up.
- **Kernel exploits.** The container shares the host kernel, and nested user namespaces are reachable inside. A container is a meaningful boundary but not a VM. For code you treat as genuinely malicious, escalate to `SANDBOX_RUNTIME=runsc` (gVisor) or a microVM (Kata, Firecracker). This matches NIST SP 800-190: a host kernel should run containers of a single trust level, and an internet repo is not your workstation's trust level.
- **The `docker` group.** If the invoking user is in the `docker` group, a container-runtime CVE running as that user becomes host root. Run the sandbox from a dedicated host account that is **not** in `docker` and cannot read your secrets (`~/.ssh`, cloud and git credentials). This is a host-account change, not a wrapper flag.
- **Secrets inside the repo directory.** Everything under `<repo-dir>` is readable by the untrusted code, including `.git/config` and any `.env`.
- **Untested paths.** The self-test does not exercise `bridge` networking, the `su-exec` drop unless your image uses it, or a runtime you did not run it with.
