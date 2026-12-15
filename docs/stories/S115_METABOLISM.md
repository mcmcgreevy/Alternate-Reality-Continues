# S115 — Manage hunger and thirst with food and water

December 15, 2026. The player accepted the revised bloating and hunger behavior and the S115 playtest passed at a84f9f3. [PR #173](https://github.com/mcmcgreevy/Alternate-Reality-Continues/pull/173) publishes S115 to main. The December 10–16 sprint remains open. This supersedes earlier pending acceptance notes.

December 12: user authorized the complete story after reporting 87% usage remaining; [readiness](../S115_READINESS.md) passed with S123–S125 accepted/merged. Runtime implementation and automated/rendered checks are complete on `codex/s115-metabolism`; [isolated player acceptance](../S115_ACCEPTANCE.md), fixes and publication remain. This supersedes the earlier uncommitted status below. The sprint remains open.

December 11 dependency update: S114 is retired as superseded. All references below to the accepted S114 contract mean the combined S123 #166 / S124 #167 / S125 #168 handoff. S115 remains uncommitted until that contract and its full delivery sizing are accepted.

GitHub: https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/156

Parent feature: F09 #16. Split from S09 #42 on December 6, 2026. Delivery story; Backlog until readiness review. No gameplay authorization from this issue alone.

## Outcome
A traveler can eat, drink, experience need stages and required digestion effects, and resume the same state after loading.

## Acceptance
- Implement the accepted S114 contract: fractional hunger/thirst updates, stage feedback, severe penalties and source-owned recovery.
- Consume food packets/water flasks atomically with source-defined relief and digestion; implement digestion decay and bloating/recovery. Preserve hidden SPD while movement reflects effects.
- Route every existing provision/tavern need writer through the authoritative state or an explicitly approved adapter; no silent prototype overwrite.
- Persist/migrate fractions, phase, digestion and owned penalties; preserve unrelated effects, RNG, door state and chapter travel.
- Pass exact boundary, deterministic draw, split-time, legacy-save and invalid-load checks; complete isolated player eating/drinking/status/restart/round-trip acceptance, merge/publication and documentation.

## Dependencies and boundaries
S114 must be complete and scope sized before Ready. Full tavern economics, alcohol, fatigue, weather/clothing and encumbrance are excluded; dependency adapters require explicit approved contracts. This combined loop avoids declaring food complete while omitting its digestion consequences.

## Source and completion policy
Canonical source: archived Kroah Atari ST City v2.0 in assets/documentation/kroah-city-st-v2/; follow docs/SOURCE_BASELINE.md for both chapters and record Dungeon-specific exceptions. Preserve source documents unchanged. Include provenance, appropriate regression checks and documentation. A runtime story includes player acceptance, fixes, merge and publication in its estimate. Split before sprint commitment if too large; do not deliver partial acceptance as Done. S09 is retired as superseded, not delivered. F09 owns requirement tracking and stays open until all requirements are accounted for.
