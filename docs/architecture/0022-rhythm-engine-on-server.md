# 0022. Rhythm engine runs on the server

- Status: Accepted
- Date: 2026-12-02
- Decides: roadmap decision A (where the rhythm engine runs, steps 11–14); changes the "computed on the device" plan in [data flow](data-flow.md#estimates-and-suggestions); builds on [0001](0001-monorepo-and-shared-core.md), [0014](0014-consent-types-export-and-deletion.md) and [0021](0021-offline-first-synchronization.md)

## Context

Steps 11–14 add the rhythm engine, the Energy Score, Intensity Debt and
recommendations. The data flow document planned to compute estimates on the
phone, but no estimate code exists in the app yet: the only calculation is
`packages/core/src/scoring/energyEstimate.ts` in TypeScript, and
`packages/analytics-engine` holds the metadata every result must carry
(calculation version, input coverage, explanation, limitations).

Two options were open:

- **Server:** one TypeScript engine in `packages/analytics-engine`, run by the
  API on synced data. Insights need an account and sync; the phone shows the
  last results offline.
- **Phone and server:** the same engine also in Dart, so insights work without
  an account, at the cost of two implementations kept equal by test vectors.

The engine will grow (rhythm by time of day over weeks of history, load,
debt, recommendations with explanations), and every formula change would have
to land twice and be versioned twice. The owner chose the recommended option.

## Decision

- **One engine, on the server.** Rhythm, Energy Score, Intensity Debt and
  recommendations are written once in TypeScript in
  `packages/analytics-engine` and run by the API. They are not ported to
  Dart. The phone keeps only the capture rules it already mirrors through
  shared vectors (validation, missing data, time, consent).
- **Capture stays fully offline.** Check-ins, lifestyle events, Health
  Connect imports and phone usage work without an account or network, as
  today. Only insights need the server.
- **Explicit consent for server processing.** Computing estimates from
  synced data is a purpose of its own, so it gets its own consent type
  (working name `insights`, own text version, decided in step 11's note).
  Without it the server stores synced data but computes nothing. Withdrawing
  it stops computation at once and deletes the stored results on the server
  and the cached results on the phone. Account deletion and the server export
  include the results.
- **EU hosting.** Server processing is offered only when the API runs in an
  EU region; the hosting provider is chosen in a separate decision note before
  the pilot (step 16), as the security boundaries already assume.
- **Results are derived and recomputable.** The server writes the results
  tables that exist since step 3 (`daily_scores`, `rhythm_buckets`,
  `recommendations`, [0012](0012-data-model.md)); the phone does not upload
  results. Each result carries its calculation version, the input window,
  the factors used and missing, the explanation and the disclaimer (rules 1,
  2, 10, 12). Late or edited
  inputs (a delayed Mi Fitness sync, an edited check-in) trigger recomputation
  of the affected windows; a new calculation version recomputes from inputs.
  Missing inputs stay missing; nothing is imputed (rule 11).
- **Phone offline.** The phone caches the last results it fetched and shows
  when they were computed. Inputs recorded after that time are not in them,
  and the screen says so instead of guessing.
- **Without an account or consent** the app shows the user's own history
  (check-ins, events, sleep, steps, phone use) and explains that estimates
  need an account and the server processing consent. It shows no score and
  no placeholder score.

## Consequences

- The "Estimates and suggestions" rows in the data flow and the offline
  quality attribute in the system overview change: insights are the second
  feature, after sync, that needs a network.
- Step 11 adds the consent type (core, API, phone, consent texts in English
  and Polish, data inventory), any changes the engine needs in the existing
  results tables, the recomputation trigger after uploads, and a read
  endpoint the phone caches.
- Users who never create an account get capture and history but no
  estimates. This is a product trade-off the owner accepted.
- Formula changes ship with an API deploy, without an app update, and every
  result names the calculation version that produced it.
- The server holds more derived health information; the security review
  (step 17) covers the results tables like the inputs.
- Revisiting: if insights without an account become a requirement, the
  engine can still be compiled or ported for the phone; results already carry
  a calculation version, so both can coexist.

## Not decided here

The formulas, labels and thresholds (steps 11–14), the consent text, changes
to the results tables, when recomputation runs (after each upload, debounced, or on
read), and the hosting provider.
