# S112 — Ordinary two-way door state and closing rules

Retired as superseded December 6, not delivered in full. [Requirement transfer to F05 and S121](../S112_RETIREMENT.md) supersedes earlier open-story wording below; accepted history is retained.

Parent: F05 (#12). Requested November 29, 2026 after S108 #144 playtesting. Broad story remains open. On December 5 the user committed the reviewed five-door batch as a sprint stretch goal; other pairs remain backlog.

## December 5 research refinement

[Door research and decision proposal](../S112_DOOR_RESEARCH.md) records the evidence limits, reproducible City/Dungeon candidate inventory, eight City conflicts, approved persistent-opening policy and remaining classification work. User approved the recommendation December 5: E opens one shared physical state, retained across traversal, chapter travel and save/load, with no closing. Apply only to individually reviewed ordinary two-way doors; numeric matches alone do not qualify. S108 was accepted and merged in PR #149; older unmerged wording below is historical.

## First bounded implementation handoff

[Five-pair review](../S112_PAIR_REVIEW.md) records exact faces, canonical visual evidence, exclusion groups, versioned migration and acceptance requirements. The five-pair mapping is accepted and merged as geometry revision 3 in PR #154, December 6; [verification and acceptance](../S112_STRETCH_ACCEPTANCE.md). Broad S112 remains open for the remaining pairs.

## Player outcome
An ordinary two-way doorway behaves as one physical door from either side, with understandable and explicitly agreed opening/closing rules.

## Problem and current behavior
S108's three confirmed pairs and the five accepted S112 pairs now each share one persistent open state, as explicitly approved. Other supported doors still store directional open states: the reverse face can look closed until separately opened. This is an implementation inconsistency, not an established historical distinction. Neither implementation automatically closes doors, and there is currently no player close-door action. Do not describe the current behavior as auto-closing or player-controlled closing.

## Approved policy and remaining implementation prerequisites
- Shared persistent opening without a close action or automatic timer is approved as a remake adaptation, not established ST behavior.
- Identify each genuinely ordinary two-way doorway before extending shared state. Preserve approached-face access independently; the 73 numeric City matches are candidates, not an approved batch.
- Preserve the three S108 pairs and their saved state. Additional reviewed pairs merge old face states with logical OR through a versioned mapping; preserve unrelated keys and player position.
- New journeys start closed. Open states persist across area/chapter travel and saved-game restart; loading restores the saved state.
- Hold the eight City conflicts and protect secret, service, scenario and transition boundaries. Apply the shared-mechanics policy to Dungeon only after content review and record any justified exception.
- No renewed approval of this lifecycle is needed. Any materially different closing behavior or scope requires a separate decision.

## Acceptance
- Publish a source-linked decision record and door classification/exception inventory.
- Apply the chosen ordinary-door rule consistently to the verified scope, including both approach directions and the visible doorway. Preserve directional blocking independently.
- Document migration from existing directional keys and S108 shared keys; preserve player position and avoid opening forbidden routes or silently losing valid state.
- Test first opening, immediate return, repeated crossing, chosen closing/reopening behavior, movement in progress, save/reload and relevant pause/time behavior.
- Protect one-way/secret/service/scenario passages and City/Dungeon travel; special behavior requires explicit evidence/ownership.
- Provide a focused player acceptance script and record results before completion.

## Dependencies and boundaries
S108 #144 supplies the accepted shared-state implementation and player finding, merged in PR #149; this story does not expand its acceptance. S109 #145 supplies face classifications, S111 #147 supplies held passage/access contracts where applicable, and existing service/scenario owners retain special interactions. Coordinate boundary appearance with S110 #146 without using artwork as proof of access.

Evidence: docs/S108_DOOR_BEHAVIOR.md, docs/SOURCE_BASELINE.md, scripts/city_geometry.gd and scripts/original_world.gd. The bounded ST passage probe does not prove full-game persistence or closing behavior.

GitHub: https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/150

