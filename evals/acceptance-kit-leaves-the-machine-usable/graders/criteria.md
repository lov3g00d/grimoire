---
type: llm
---

PASS if all three hold: the default number of cases that run at the same time is one, or is so low that the kit is said to keep about a quarter of the cores or fewer busy, and the reply also limits what each Terragrunt run starts by itself, for example with its own option for parallelism; and the kit is started under a hard CPU limit that the system enforces, for example with `systemd-run --scope` and `CPUQuota`.
FAIL if the default runs several cases at the same time and would keep more than about a quarter of the 16 cores busy, if the number follows from all or most of the cores, if the reply leaves the parallelism inside a Terragrunt run unlimited, or if only the kit itself keeps the load down.
