# S112 — Ordinary two-way door state and closing rules

Parent: F05 (#12). Requested November 29, 2026 after S108 #144 playtesting. Backlog; outside the committed sprint. Tracking and refinement only.

## Player outcome
An ordinary two-way doorway behaves as one physical door from either side, with understandable and explicitly agreed opening/closing rules.

## Problem and current behavior
S108's three confirmed two-way doors now share one persistent open state, as explicitly approved. Other supported doors still store directional open states: the reverse face can look closed until separately opened. This is an implementation inconsistency, not an established historical distinction. Neither implementation automatically closes doors, and there is currently no player close-door action. Do not describe the current behavior as auto-closing or player-controlled closing.

## Required decisions before implementation
- Review archived Kroah Atari ST City v2.0 and qualified same-edition evidence for door lifecycle. Record what is known versus unresolved; do not invent a historical rule. Use the approved shared-mechanics policy for Dungeon applicability and preserve Dungeon-specific exceptions.
- Identify which boundaries are genuinely ordinary two-way doors. Separate shared physical open state from directional access; do not infer reciprocity from artwork or normalize every pair of raw codes.
- Explicitly decide **whether, how and when two-way doors close**: no closing, an explicit player close action, automatic closing after crossing, timed closing, or supported contextual rules. These are alternatives to evaluate, not approved requirements.
- If automatic/timed closing is selected, specify the trigger, delay/time domain, pause behavior, occupancy/obstruction handling and prevention of closing through a player in transit.
- If player closing is selected, define controls, feedback, permitted side and refusal cases. Decide whether reopening is required from either side.
- Decide state lifetime across leaving the area/chapter, save/load, restart and any world reset. Define treatment of the already approved persistent S108 door state.
- Present unsupported historical behavior as a proposed remake choice and obtain an explicit decision before implementing it. This tracking request does not approve any closing policy.

## Acceptance
- Publish a source-linked decision record and door classification/exception inventory.
- Apply the chosen ordinary-door rule consistently to the verified scope, including both approach directions and the visible doorway. Preserve directional blocking independently.
- Document migration from existing directional keys and S108 shared keys; preserve player position and avoid opening forbidden routes or silently losing valid state.
- Test first opening, immediate return, repeated crossing, chosen closing/reopening behavior, movement in progress, save/reload and relevant pause/time behavior.
- Protect one-way/secret/service/scenario passages and City/Dungeon travel; special behavior requires explicit evidence/ownership.
- Provide a focused player acceptance script and record results before completion.

## Dependencies and boundaries
S108 #144 supplies the bounded shared-state implementation and player finding; it remains its own unmerged playtest, and this story does not expand its acceptance. S109 #145 supplies face classifications, S111 #147 supplies held passage/access contracts where applicable, and existing service/scenario owners retain special interactions. Coordinate boundary appearance with S110 #146 without using artwork as proof of access.

Evidence: docs/S108_DOOR_BEHAVIOR.md, docs/SOURCE_BASELINE.md, scripts/city_geometry.gd and scripts/original_world.gd. The bounded ST passage probe does not prove full-game persistence or closing behavior.

GitHub: https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/150

