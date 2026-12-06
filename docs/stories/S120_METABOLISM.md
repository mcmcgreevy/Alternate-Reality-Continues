# S120 — Carry weight and experience encumbrance

GitHub: https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/161

Parent feature: F09 #16. Split from S09 #42 on December 6, 2026. Delivery story; Backlog until readiness review. No gameplay authorization from this issue alone.

## Outcome
A traveler sees the documented consequences of carried weight and recovers when the load decreases.

## Acceptance
- Count documented provisions, currency, gems/jewelry and inventory/equipped/worn item weight with exact grouping/rounding.
- Apply effective-Strength capacity and burdened/encumbered/immobilized boundaries; own fatigue-rate and Speed penalties without stacking/leaking.
- Recompute on inventory, currency, equipment and Strength changes; retain consistent save/load behavior.
- Verify pack boundaries, capacity thresholds, equip/drop/trade changes and coexistence with other movement penalties; complete player acceptance and integration.

## Dependencies and boundaries
Depends on F10/S10 item weight/identity and transaction producers. Does not silently assign unknown item weights. Refine and split further before commitment if needed.

## Source and completion policy
Canonical source: archived Kroah Atari ST City v2.0 in assets/documentation/kroah-city-st-v2/; follow docs/SOURCE_BASELINE.md for both chapters and record Dungeon-specific exceptions. Preserve source documents unchanged. Include provenance, appropriate regression checks and documentation. A runtime story includes player acceptance, fixes, merge and publication in its estimate. Split before sprint commitment if too large; do not deliver partial acceptance as Done. S09 is retired as superseded, not delivered. F09 owns requirement tracking and stays open until all requirements are accounted for.

