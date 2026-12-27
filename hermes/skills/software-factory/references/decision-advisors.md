# Remote decision advisors

Use this only when evaluating a hosted model such as TypeSafe Jev for task routing. Keep deterministic policy rules authoritative; the advisor is an optional signal, not an approval engine. Keep the advisor separate from Hermes's main model: Jev classifies a bounded state, while the selected Hermes provider performs the agent loop and reasoning. A local preview such as `hermes-tier-advisor` is off unless the user turns it on, and nothing it prints sets or lowers a tier, opens a gate or approves anything.

Before claiming what currently powers Hermes, inspect the saved default and installed providers:

```bash
hermes config get model.provider
hermes config get model.default
hermes plugins list --user --json
```

A saved default does not prove the model of an already-running session if it has a session override. Distinguish Claude authentication paths: Hermes's core `anthropic` OAuth route documents Max plus extra-usage credits; the official experimental `claude-subscription-directsdk` invokes the logged-in Claude Code CLI via Agent SDK and says usage is charged against the account's Agent SDK allowance, without a separate API key or per-token bill. Do not assume that allowance is the same as ordinary Claude Code quota. Verify the plugin is actually installed/enabled, the model is selected, and current account billing terms before saying Hermes is using the subscription. Do not install or switch providers just because the user is asking what is possible.

## Safe integration sequence

1. **Define the boundary first.** Name the provider, exact endpoint, request fields, purpose, approximate volume/cost, and what is retained. The user's explicit approval must cover sending those fields; project names, paths, diffs, prompts, tickets, secrets, and client data are excluded unless separately approved.
2. **Inspect current provider terms.** For TypeSafe, the System One API is `POST https://api.typesafe.ai/v1/systemone`, with a Bearer API key and JSON `model`, `state`, and named `questions`; Choice is suitable for a fixed tier set. `jev-latest` is an alias, so record the returned model. Official docs: https://docs.typesafe.ai/api and https://docs.typesafe.ai/models.
3. **Treat retention separately from training.** TypeSafe says customer inputs/outputs are not used to train Jev, but standard retention has no fixed published duration. Zero data retention is available by request; verify it is enabled for the account before relying on it. Review current terms and processing-region needs before any transmission: https://help.typesafe.ai/articles/5974925716-how-is-submitted-data-used-or-retained and https://help.typesafe.ai/articles/9520184411-do-you-offer-zdr.
4. **Keep credentials out of configuration artifacts.** Read the key at runtime from an approved secret source; never place it in Nix, source control, command arguments, logs, or benchmark fixtures.
5. **Start with local preview.** Validate a strict schema and reject unknown fields. Generate the exact payload without making a network call. Exercise valid, missing, wrong-type, out-of-range, and forbidden-content cases. Confirm that the advisor is disabled by default.
6. **Then use shadow mode only after approval.** Send only the approved allowlisted structured fields. Log a sanitized recommendation beside the deterministic rule result; validate the response schema and model/version. The result may flag a possible escalation for operator review, but cannot lower a required tier, bypass a gate, choose a builder, or grant approval.
7. **Evaluate before routing.** Compare against labeled outcomes on representative tasks; measure missed risk separately from unnecessary escalation, calibration, latency, and cost. Do not promote a probability threshold from a few examples. Keep the rule-based fallback and disable switch; only make the advisor authoritative after a separately reviewed and approved design.

A local request preview proves payload construction only. It does not prove API connectivity, a valid key, response parsing, model quality, privacy settings, or that routing changed.
