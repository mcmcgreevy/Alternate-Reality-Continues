# S116 — Become tired and recover through sleep

GitHub: https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/157

Parent feature: F09 #16. Split from S09 #42 on December 6, 2026. Delivery story; Backlog until readiness review. No gameplay authorization from this issue alone.

## Outcome
A traveler experiences fatigue and recovers through a supported sleeping action.

## Acceptance
- Reconcile fatigue cadence, stages, severe penalties, recovery and exact ordering from archived evidence.
- Apply sleeping, hot and burdened rate inputs through explicit interfaces; remove only fatigue-owned penalties.
- Integrate an accepted sleep producer and persistent phase/state; do not invent an inn service or mark this story complete using fixture-only sleep.
- Verify thresholds, sleep/wake, accelerated time, save migration and coexistence with other need penalties; player acceptance and integration required.

## Dependencies and boundaries
Requires accepted metabolism clock/ownership contract and a supported sleep producer owned by S15. S119/S120 own hot/burden inputs. Split further if readiness shows it exceeds one sprint.

## Source and completion policy
Canonical source: archived Kroah Atari ST City v2.0 in assets/documentation/kroah-city-st-v2/; follow docs/SOURCE_BASELINE.md for both chapters and record Dungeon-specific exceptions. Preserve source documents unchanged. Include provenance, appropriate regression checks and documentation. A runtime story includes player acceptance, fixes, merge and publication in its estimate. Split before sprint commitment if too large; do not deliver partial acceptance as Done. S09 is retired as superseded, not delivered. F09 owns requirement tracking and stays open until all requirements are accounted for.

