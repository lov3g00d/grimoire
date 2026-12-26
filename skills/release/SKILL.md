---
name: release
description: Load before designing or reviewing a CI/CD pipeline, planning a cutover or rollback, promoting a build between environments, or writing version and release records. Holds the rules - one artifact promoted by digest, pinned inputs, a rollback that was rehearsed, and the production trigger left to the user.
---

# Release

Build and rehearse the path a change travels from merge to production, and leave the production trigger to the user. A release without a rehearsed rollback is a draft.

## Steps

1. **Frame.** Name the release or the change, the environments in play, and the tooling the project really uses: the CI system, the artifact registry, the release record. Name the gates a change must pass and what a rollback looks like before you touch the pipeline.
2. **Map the pipeline.** Read the real workflow, its stages, gates and permissions, not the job names. Confirm what triggers each stage, what artifact it produces, and where secrets and credentials enter. Trace one change through it end to end before you edit it.
3. **Build the machinery.** Edit the pipeline, promotion or release configuration that is the source of truth. Promote the same immutable artifact by digest instead of rebuilding per environment. Pin actions, images and runners to a digest or a commit. Keep every step idempotent and safe to run again.
4. **Rehearse.** Exercise the change where iteration is cheap: a dry run or a local build first. Confirm the gates fire, the artifact is what you expect, and the rollback restores the previous release. A pipeline that was green once is not a rehearsed rollback.
5. **Plan the cutover.** Write the ordered steps, the verification after each, and the rollback for each, with the production trigger marked as the user's. State every dependency between steps. A cutover with an unstated order has a hidden failure.
6. **Report.** What changed in the delivery machinery, the rehearsed result, the ordered cutover and rollback, and the exact production step left for the user.

## Rules

- Every release ships with a rollback that was rehearsed, not assumed. If you could not rehearse it, label the plan an unrehearsed draft and say what the rehearsal still needs.
- One artifact, pinned inputs. A rebuild between staging and production ships something staging never tested, and a moving tag changes the build under you.
- A new or updated dependency is an input. Confirm on the registry that the package exists and is the one meant, by name and publisher, and respect the project's release-age hold where it has one. An install script you have not vetted runs through `run-untrusted`.
- A branch build on shared CI or a deploy to a lower environment needs the user's approval first.
- Versions and changelogs follow the project's existing scheme. Do not introduce one.
- Verify the active syntax and API of the CI and release tooling you write. These change, and a stale key or a deprecated action produces a pipeline that does not run.
- This playbook owns which artifact goes where and when. The shape of the manifest or chart belongs to the infrastructure playbook.
- The [protocol](../protocol/SKILL.md) sets the approval boundary and the shape of the receipt.
