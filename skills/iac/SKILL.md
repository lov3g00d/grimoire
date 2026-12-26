---
name: iac
description: Load before writing, reviewing or approving infrastructure as code - a Terraform, OpenTofu, Terragrunt or Pulumi module or plan, a Kubernetes manifest, a Helm chart, GitOps configuration, or suspected drift. Holds the rules - plan, code and state read together, preview only, a replace or destroy on a stateful resource is a finding, and the apply stays with the user.
---

# Infrastructure as code

Change remote infrastructure through its code, and never apply a change you have only previewed. The plan is the truth, the code is the intent, the state is the record. Read all three before you say what a change does.

## Steps

1. **Frame.** Name the change or the symptom, the module and the environment it touches, and the toolchain the repository really uses: the tool and its state backend, the templating layer, the reconciler. A wrong assumption about how a change ships produces confident wrong edits.
2. **Read the current state.** Read the real plan, diff and state, not the resource names: what exists, what the code claims, where they have drifted. Confirm which backend holds the truth and that the workspace or environment selector points where you think it does.
3. **Change through the code.** Edit the module, values or manifest that is the source of truth. A console edit or an imperative command drifts and gets reconciled away. Keep the change idempotent and factor it the way the surrounding modules already do.
4. **Preview.** Produce the plan, diff or dry run and read it line by line: the creates, the replaces and above all the destroys. Name the exact target, workspace and environment the plan is bound to.
5. **Verify.** The plan does what the change intended and nothing adjacent, it validates and lints clean, and provider and module versions resolve.
6. **Report.** What changed in the code, exactly what the plan will do, the precise apply or sync command left for the user, and the way back.

## Rules

- Preview, do not apply. The apply, the sync and any state mutation are the user's to trigger. Prefer the smallest plan and the reversible variant. Targeting single resources is for recovery, not for routine work.
- A replace or a delete on a stateful resource, or any destroy in a protected environment, is a finding, not a footnote. Name the exact ref, scope and revision and the blast radius before anyone runs it.
- Reconcile drift through the code, never by editing state by hand.
- No secrets in code or state. Reference them through the repository's secret mechanism. A credential in a committed value or a plaintext state file is a finding.
- Least privilege by default for every role, policy and binding you write.
- Pin and verify the versions you depend on. Provider, module, chart and image versions change plans silently, so confirm the active version and syntax instead of trusting memory.
- In a GitOps promotion this playbook owns the shape of the manifest, chart and values. Which artifact version goes where, and when, belongs to the release playbook.
- The [protocol](../protocol/SKILL.md) sets the approval boundary and the shape of the receipt.
