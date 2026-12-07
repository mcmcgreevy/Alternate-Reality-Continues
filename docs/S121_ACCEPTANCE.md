# S121 two street doors — delivery record

December 6, 2026. [S121 #162](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/162) is the sole playable commitment for the December 6–9 transition sprint. S114 research is deferred, not partially delivered. [Precommitment evidence and sizing](DOOR_BATCH_READINESS_2026-12-06.md).

## Implemented locally

Geometry revision 4 adds exactly (5,18) E ↔ (6,18) W and (4,23) E ↔ (5,23) W to the shared-state mapping. Both are existing ordinary doors. Opening either side opens the physical doorway for both views; no closing timer or action is added. The eight previously accepted pairs remain mapped; no map data changed.

Save format remains v9. Revisions 1–4 load; prior binaries reject revision 4. Versions 3–8 still load. All supported older directional openings are OR-merged for these pairs, including revision 3. S108's former-wall reset remains separate; unrelated and chapter-qualified keys are preserved.

## Verification

- Expanded street-door suite: **1,428 checks, zero failures** across the five prior street pairs and two new pairs, including both approaches, animated travel, return, waiting, chapter travel, all legacy face-state combinations and current resave.
- Geometry/migration suite: **503 checks, zero failures**, including prior S108 scope and future-revision atomic rejection.
- Persistence: **129 checks, zero failures**. Movement: **44 checks, zero failures**. Original-route/scene suite: **PASS**.
- **2,104 counted checks**, plus route/scene assertions. Relevant checks only; no claim that every repository test was rerun.
- Real OpenGL captures of both doors were inspected closed, open and from the reverse side after crossing. Both shared doorways remain visibly open; other farther doors remain independently closed.
- Isolated checkpoints 1 and 5 prepared successfully. No normal save loaded or overwritten. [Player instructions](S121_PLAYTEST.md).

## Player acceptance — December 7, 2026

User reports all tests pass and explicitly accepts S121. Repeated E on an already-open door still announces opening; this is accepted as separate follow-up S122, not a blocker or permission to add closing. Merged and published December 7 in PR #163 (6216eb9). S121 is Done. [Final sprint review](SPRINT_REVIEW_2026-12-07.md). S121 replaces a bounded part of retired S112; broader requirements are retained under F05, not counted delivered.
