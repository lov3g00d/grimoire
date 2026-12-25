---
name: observability
description: Load before investigating a slow or failing service from logs, metrics or traces, writing PromQL or LogQL, or building an SLO, error-budget, capacity or forecast report. Holds the rules - the right lens and statistic, a baseline before an anomaly, a cause shown in the data, and forecasts with their uncertainty. Operational signal only, not threat detection.
---

# Observability

Say what the system is doing and where it is heading, from the signal and not from the metric names. Write the queries and the analysis; do not describe them.

## Steps

1. **Frame.** Name the signal and the question, then pick the lens: rate, errors and duration for a request-driven service; utilisation, saturation and errors for a resource; latency, traffic, errors and saturation for user-facing health. A reliability question gets an SLI, an SLO and an error budget. State the lens you chose. If the choice would change the answer and you cannot tell, return the question.
2. **Gather.** Read the actual telemetry: query results, log excerpts, dashboard definitions. A metric's name is a label, not a guarantee of what it counts.
3. **Analyse.** Use percentiles, not the mean, and never an average of percentiles that were already aggregated. Recompute quantiles from histogram buckets. Establish a baseline before you call anything an anomaly. For an incident, trace the symptom to the cause.
4. **Forecast only when asked.** Match the method to the signal: trend with seasonality, a stationary series, or a simple runway. A seasonal method needs at least two full cycles of history. With less, say you cannot forecast.
5. **Report.** The finding, the query or evidence behind it, the action it implies, and what would falsify it. An SLO report states budget burn against the target.

## Rules

- A correlation is a lead. Name a root cause only when you can show the path from cause to symptom in the data.
- Every forecast carries a confidence interval, a horizon, and the assumptions and regime changes that would void it.
- Confirm what each series and query measures before you report on it: counter or gauge, counter resets, units, rate against increase, sampling, retention window, and whether a gap reads as zero. A wrong query produces a confident wrong number.
- Verify the active syntax of every query function, semantic convention and panel schema you use. These change, and stale specifics produce queries that do not run.
- When the question turns to intrusion or an adversary, say so and switch to the defense playbook.
- Incident write-ups are blameless. For the record itself use the postmortem playbook.
- The [protocol](../protocol/SKILL.md) sets the approval boundary and the shape of findings.
