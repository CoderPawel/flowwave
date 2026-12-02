# Prompt 11: rhythm engine (verbatim)

Source: the owner's Copilot plan, pasted on 2026-12-02. Kept verbatim so later
steps can refer to the exact wording. How it was implemented, and where it was
adapted to the project rules, is in [roadmap step 11](../roadmap.md) and
decision [0023](../architecture/0023-rhythm-engine-v1.md).

```text
Prompt 11: silnik sinusoidy

Implement version 1 of the FlowWave personal rhythm analytics engine.

This is a deterministic analytical engine, not machine learning.

Inputs:
- self check-ins
- sleep duration
- sleep midpoint and regularity
- steps
- exercise
- heart rate relative to personal baseline
- focus sessions
- device usage categories
- context switch counts
- meals
- caffeine
- rest events

Processing:
- divide each local day into 30-minute buckets
- calculate rolling 7-day and 28-day personal baselines
- use medians where outliers are likely
- calculate confidence based on sample coverage
- never infer a score when minimum data is not available
- support timezone changes and daylight-saving transitions

Outputs:
- energy curve
- focus curve
- overload curve
- probable READY windows
- probable FLOW windows
- probable recovery windows
- possible OVERDRIVE periods
- confidence score
- explanation factors

Every output must include:
- input coverage
- calculation version
- explanation
- limitations

Write pure TypeScript functions with exhaustive tests.
Use synthetic fixtures clearly marked as synthetic.
Document formulas and thresholds.
```
