---
name: threat-model
description: Use at design time for anything that handles untrusted input, credentials, personal data or money, for a change to an agent setup, or before a security scan that needs context. Drafts a lightweight threat model - what is being built, where trust changes hands, what can go wrong at each boundary, and what is done about it. The user approves it; it records risk decisions and does not make them.
---

# Threat model

A threat model answers four questions: what are we working on, what can go wrong, what are we going to do about it, and did we do a good enough job. Keep it to what a reader can check against the system in one sitting. A long list of generic threats hides the two that matter.

## Steps

1. **Draw the system from evidence.** Read the code, the configuration and the deployment description. List the components, the data they hold, and the flows between them. Do not model from the README alone.
2. **Mark the trust boundaries.** Every place where data or control crosses between parties that trust each other differently: the network edge, a service-to-service call, a queue, a plugin, a prompt that includes outside text, a credential handed to a tool.
3. **Ask what can go wrong at each boundary.** Use STRIDE as the prompt list: spoofing, tampering, repudiation, information disclosure, denial of service, elevation of privilege. For a system that includes an agent, add the OWASP lists for LLM and agentic applications: injected instructions, tool misuse, privilege abuse, poisoned memory, supply chain.
4. **Tie each threat to the system.** Name the component, the boundary and the asset. A threat that cannot be tied to all three is dropped.
5. **Decide the response** for each: eliminate, by removing the feature or component that carries the threat; mitigate, with the control and where it lives; accept, with the reason; or transfer. An accepted risk is the user's decision and is recorded as theirs.
6. **Draft from the template.** Follow [references/template.md](references/template.md).
7. **Get approval.** Status is `proposed` until the user approves it. A wrong statement in a threat model can hide a real weakness from every later review that trusts it.

## Rules

- Evidence over imagination. Cite the file, the configuration key or the diagram for each component and boundary.
- Rank by what an attacker gains and how hard it is, for this system. Do not copy a generic severity.
- A mitigation that does not exist yet is written as planned, never as present.
- Check the current list before citing an entry from it, and name the edition you checked.
- Sized to the system: omit a section instead of padding it.
