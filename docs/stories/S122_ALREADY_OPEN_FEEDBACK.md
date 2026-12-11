# S122 — Accurate already-open door feedback

December 11: player reported “Playtest passed.” Accepted, merged and published in PR #165 (`b262936`); closed/Done. The user explicitly kept the sprint open. See [acceptance evidence](../S122_ACCEPTANCE.md).

Refined December 10, 2026. Parent F05 #12; [issue #164](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/164). Committed to December 10–16 following the user's instruction to start the sprint and confirmation of normal weekly capacity.

Outcome: E on an already-open ordinary door says “The door is already open.” First opening still says “The door opens.”

Scope: existing examinable boundary codes 3/4 in either chapter. Read the existing canonical door-state query so reviewed shared faces agree and directional faces remain independent. Return before writing state or invalidating geometry when already open. No map, closing, time-cost, save-schema or shared-pair changes. Concealed codes 5/6, service code 29, unsupported mechanisms, tavern menus and chapter entrance dispatch retain existing behavior.

Acceptance: first and repeated interactions from both sides of all ten reviewed shared pairs; repeated feedback after save/load; independent ordinary faces in both chapters; preserved secret/service/transition dispatch; production keyboard-to-journal integration. Player verifies visible feedback and persistent opening before Done. Fixes, repository integration/publication and documentation remain part of this story.

Evidence: SOURCE_BASELINE.md and the archived Kroah world reference retain historical authority. This is feedback for the approved persistent-opening remake policy, not a claim about original ST wording or lifecycle. Existing OriginalWorld.interact(), door_open() and CityGeometry.open_state_key() provide the complete dependency path; main.gd routes E/Enter and draws world.journal.

Sizing: small, localized early-return change with existing persistence and scene test infrastructure. No unresolved algorithm or asset dependency. Allow one implementation/check session, a five-minute player test, a correction session and integration/review; reserve at least 35% of sprint effort for acceptance and closeout. Player availability remains a dependency; unfinished acceptance stays visible. Normal capacity is user-reported, not a measured token allowance.
