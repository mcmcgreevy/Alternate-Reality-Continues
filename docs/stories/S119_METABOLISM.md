# S119 — Experience heat and cold from clothing and shelter

GitHub: https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/160

Parent feature: F09 #16. Split from S09 #42 on December 6, 2026. Delivery story; Backlog until readiness review. No gameplay authorization from this issue alone.

## Outcome
A traveler feels source-grounded warmth and its consequences when clothing or surroundings change.

## Acceptance
- Compute warmth from supported ambient temperature, worn clothing protection and building status using documented bounds.
- Implement exact stages and owned cold/heat penalties, clarity effects and thirst/fatigue rate contributions; remove only this source's contributions.
- Integrate actual weather/clothing/shelter producers; preserve chapter-specific documented exceptions.
- Verify boundary temperatures, clothing changes, entering/leaving shelter, save/load and coexistence with other penalties; complete player acceptance and integration.

## Dependencies and boundaries
Depends on F04/S04 weather and F10/S10 clothing inputs; does not implement those whole systems. Research exact boundaries/clarity semantics before Ready; split further if too large.

## Source and completion policy
Canonical source: archived Kroah Atari ST City v2.0 in assets/documentation/kroah-city-st-v2/; follow docs/SOURCE_BASELINE.md for both chapters and record Dungeon-specific exceptions. Preserve source documents unchanged. Include provenance, appropriate regression checks and documentation. A runtime story includes player acceptance, fixes, merge and publication in its estimate. Split before sprint commitment if too large; do not deliver partial acceptance as Done. S09 is retired as superseded, not delivered. F09 owns requirement tracking and stays open until all requirements are accounted for.

