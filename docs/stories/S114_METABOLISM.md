# S114 — Resolve the food-and-water implementation contract

December 11: **retired as superseded, not implemented**. Direct F09 replacements are [S123 #166](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/166), [S124 #167](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/167), [S125 #168](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/168). [Complete requirement mapping](../S114_RETIREMENT.md). Only S123 is committed; S124/S125 remain Backlog. S115 needs their combined accepted contract. The earlier status below is history.

December 6 superseding decision: deferred from the transition sprint in favor of S121. Ready research work, uncommitted and not started; reassess for December 10–16. Earlier commitment wording below is historical.

GitHub: https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/155

Parent feature: F09 #16. Split from S09 #42 on December 6, 2026. Research story; Ready and committed December 6 for the December 6–9 transition sprint; supersedes the December 7 start. See ../SPRINT_2026-12-07.md. No gameplay authorization from this issue alone.

## Outcome
Produce an implementable, source-linked contract for hunger, thirst and their required digestion behavior.

## Acceptance
- Resolve fractional representation, bounds, inclusive stages, first-update phase and ordering with effects/consumption; provide exact boundary fixtures.
- Resolve severe-need random penalties, target selection, ownership/removal, deterministic RNG and chunked-time equivalence.
- Define packet/flask use, digestion/bloating, empty/satisfied consumption, controls and time cost; inventory every current tavern/provision writer.
- Define migration for all supported saves, initial state, chapter travel and hot/sleep inputs. Obtain explicit decisions for material source gaps; unanswered blocking questions do not count as completion.
- Deliver dependency map and size S115 including implementation, player acceptance, fixes and publication. Split further before commitment if necessary.

## Dependencies and boundaries
Accepted stats/clock/effects/persistence. Use archived Metabolism, Items and Technical Notes; original-code probes only where necessary. No runtime changes.

## Source and completion policy
Canonical source: archived Kroah Atari ST City v2.0 in assets/documentation/kroah-city-st-v2/; follow docs/SOURCE_BASELINE.md for both chapters and record Dungeon-specific exceptions. Preserve source documents unchanged. Include provenance, appropriate regression checks and documentation. A runtime story includes player acceptance, fixes, merge and publication in its estimate. Split before sprint commitment if too large; do not deliver partial acceptance as Done. S09 is retired as superseded, not delivered. F09 owns requirement tracking and stays open until all requirements are accounted for.
