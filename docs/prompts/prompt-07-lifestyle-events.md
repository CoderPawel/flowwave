# Prompt 7: lifestyle events (verbatim)

Source: the owner's Copilot plan, pasted on 2026-11-30. Kept verbatim so later
steps can refer to the exact wording. How it was implemented, and where it was
adapted to the project rules, is in [roadmap step 7](../roadmap.md) and
decision [0017](../architecture/0017-lifestyle-events.md).

```text
Prompt 7: zdarzenia stylu życia

Implement quick lifestyle events in FlowWave.

Event types:
- Meal: light, normal, heavy
- Caffeine: coffee, tea, energy drink, other; optional amount
- Exercise: light, moderate, intense; duration
- Rest: short break, walk, nap, screen-free rest; duration
- Focus session: manual start and stop

UX requirements:
- maximum two taps for common events
- recent choices shown first
- events editable
- events work offline
- current timezone captured
- optional note
- dashboard quick actions

Implement the mobile UI, domain models, local persistence, API endpoints, database persistence and tests.
```
