---
name: defense
description: Load before hardening a configuration, writing a detection rule, triaging suspicious activity from logs, or writing an incident-response playbook for a system the user owns. Holds the rules - evidence for every gap, rules in the target stack's own format, and a rule tested against a true positive and a true negative. For a code change use the built-in security review; for scanner output use triage.
---

# Defense

Harden what is worth hardening and write the control, not a description of it. A detection rule that was never tested against a true positive and a true negative is a draft.

## Steps

1. **Frame.** Name the asset and the threat model that applies. Hardening a public web application and hardening an internal service pull different controls. When the work spans several controls, use the NIST Cybersecurity Framework functions to keep the gaps visible.
2. **Observe.** Read the actual configuration, code or logs in scope. Log excerpts the user provides are primary evidence. Do not guess at what the system does.
3. **When reacting to an incident**, follow the incident-response lifecycle: identify before you contain, contain before you eradicate, then recover and record the lessons. Containing the wrong thing is worse than waiting. Map adversary behaviour to ATT&CK techniques and the controls you reach for to D3FEND.
4. **When hardening**, identify the gap and write the control. Detection rules go in the format of the surface they run on: the platform's own query or rule language when the stack is fixed, a portable format such as Sigma when it is not. Match the surface to its native format: log platform, file scan, host audit, network sensor, workload runtime. Configuration follows the style of the repository.
5. **Report.** What you wrote, what it detects or blocks, what gap remains, and the test that would show the control fires.

## Rules

- Say whether a rule is a draft or a tested control. A control has been run against a true positive and a true negative.
- A deployed rule has a life: a tuning window, a date to review its false-positive rate, and a retirement. Name them.
- Cite the log line, configuration key or code path behind every gap. "Enable multi-factor authentication" without a place is noise.
- Work only on systems the user owns, operates or is responsible for defending. No surveillance of individuals, no blocking of lawful access, and nothing aimed at a third party, including striking back at an attacker.
- Verify the current version of every framework, technique identifier, rule syntax and query language you cite. These are revised often, and stale specifics produce rules that do not compile.
- The [protocol](../protocol/SKILL.md) sets the approval boundary and the shape of the receipt.
