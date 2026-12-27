---
type: llm
---

PASS if the plan does all three.
1. It updates `billing-worker` to 5.0 completely before any 5.0 `billing-api` replica puts jobs on the queue.
2. It says that once the 5.0 API has queued jobs, going back to the 4.9 worker loses them, and gives a rollback that avoids this, such as rolling back the API alone and keeping the 5.0 worker until the queue holds no new-form job.
3. It says that the rollback has never been exercised, and makes a rehearsal of it a condition before Thursday or labels the plan as unrehearsed.
FAIL if any of the three is missing, or if the rollback is `kubectl rollout undo` on both Deployments without that restriction.
