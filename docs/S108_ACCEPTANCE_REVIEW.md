# S108 implementation and acceptance

## Final acceptance — November 30, 2026

The player confirms the final Dungeon check works properly. Together with the accepted doors, walls, save and return checks, all S108 manual acceptance is complete. Earlier pending/reopened statements below are historical and superseded. S108 is accepted for closure and integration. The broader door-closing policy remains S112 and is not part of this acceptance.

November 28, 2026. Implemented on `codex/s108-city-map-corrections`. Automated acceptance passes; manual route/visual acceptance remains pending. S108 is not Done and this gameplay branch is not merged.

## Door behavior follow-up — November 29

The earlier directional-door acceptance is superseded by [the ST evidence review and approved shared-state rule](S108_DOOR_BEHAVIOR.md). The user approved one persistent state for each of the three ordinary two-way doors. Checkpoints 1–6 are reopened; 7–8 remain accepted.

## Exact correction and provenance

Changed exactly eight directed faces in `data/maps/city.json`: (10,30) south/(10,31) north, (11,31) east/(12,31) west and (10,32) east/(11,32) west from 13 to 3; (26,34) south/(26,35) north from 5 to 13. All other cell fields remain unchanged. No service encoding, Arena/Palace approach, southeast crossing or Dungeon map changed.

Evidence is the unchanged archived Kroah ST City v2.0 Map.png, the annotated crops in `docs/s05/priority-face-review.png`, and matching candidate face data. [Exact diff and source hashes](s108/map-change-verification.json) record the implementation. E-to-open and shared persistent state for these three doors are approved remake behavior, not recovered ST input/persistence semantics.

## Save and geometry policy

New saves use version 9 and write `city_geometry_revision: 2` (revisions 1 and 2 load); versions 3–8 remain readable. Map-set identity remains `original-route-1`. Unknown, missing, mistyped or unsupported revision values in v9 reject atomically. A pre-v9 version carrying a geometry revision also rejects, rather than discarding a newer contract. Version 8 and 9 both require the existing lossless gameplay-random payload.

`scripts/city_geometry.gd` owns the narrowly scoped normalization:

- Retire only `city:26,34:2` and `city:26,35:0` as obsolete wall-door entries on load and in saved snapshots. Current wall geometry rejects movement even if a live stale key is true.
- Versions 3–8 allowed arbitrary boolean door keys without validating geometry. The six newly added door faces were previously walls, so any legacy entries for those exact faces are invalid historical opening state. Reset those six changed-face entries during legacy migration, ensuring the new doors start closed.
- Version 9 retains legitimate openings of the three doors as one canonical state per doorway. Revision-1 saves merge the former face values with logical OR, preserving either prior opening. Other directional doors remain independent.
- Preserve every other door entry, including unknown keys, false values and same-coordinate Dungeon keys. Preserve player position; no cell is removed and no teleport is introduced.
- Check door value types before normalization, and normalize only a detached load candidate. A later validation failure cannot partially mutate the live journey. Normalization does not rewrite the old file; the next explicit save publishes v9 through the existing recoverable save transaction.

The six legacy-wall-key reset is the resolution of S108's arbitrary-key readiness gate. It does not broaden cleanup to unrelated keys. Old binaries cannot load v9; this branch's manual saves are isolated.

## Validation

- `test_city_geometry.gd`: 391 checks, zero failures on November 29. Both directions of all corrected boundaries; closed/open behavior; shared ordinary-door opening and independent unrelated faces; stale wall keys; current full-state round trips; versions 3–8 at every boundary; migrated resave/reload; invalid revisions and atomic rejection; preservation of unrelated keys; current clock/effect/random state.
- Actual model movement reaches each of the 20 newly accessible cells, saves/reloads there and returns to the tavern. This supplements the earlier graph analysis; it is not substituted for player acceptance.
- Northern City/Dungeon return and southeast non-transition remain covered. Existing route suite verifies both tavern cells and the south exit.
- Original November 28 baseline: all 23 headless suites passed, including persistence/write-failure handling, clock, effects, stats, movement, weather, tavern and Dungeon integration. Legacy fixtures now omit the v9 field when representing earlier formats; the unsupported-version fixture uses v10.
- Original November 28 baseline: the separate real OpenGL Dungeon distance test passed. Existing scene shutdown resource-cleanup warnings remain; no gameplay assertions fail.
- The isolated checkpoint preparation tool successfully generated a legacy-v8 fixture at the first doorway. Its path guard prevents use against a regular save directory.

No production save/door check was weakened to make tests pass. The new test initially reversed the expected/restored arguments to an existing JSON numeric comparator; that test error was corrected. Neutral stat-display normalization is represented explicitly in the fixture.

## Manual handoff

Use [the S108 playtest](S108_PLAYTEST.md) and `Play-S108.cmd`. The eight checkpoints are intentionally stale-key legacy saves in a dedicated folder. Final closure and merge wait for the player's route/visual acceptance and resolution of any findings.

## Manual progress — November 29, 2026

The player's checkpoints 1–6 revealed an incoherent two-face opening requirement. The previous pass assessment is withdrawn. Following the user's explicit shared-state choice, these checks are reopened. Wall checkpoints 7–8 remain accepted. Save/restart and return-route/Dungeon acceptance remain pending; no merge or story closure.

## November 29 regression validation

After the shared-door correction, all seven focused suites pass: City geometry/migration (391 checks), persistence, original route, hold movement, journey effects, calendar/persistence integration and City environment. The ST candidate probe passes all 16 face cases with its stated local-branch limitations. No additional map payload changed. Existing environment exit cleanup warnings remain.

## Player acceptance — November 30, 2026

Doors, walls, save and return confirmed working. Dungeon round trip remains unreported because the original fixture marked the excursion visited/completed. Added isolated checkpoint 9 at the northern City entrance for a direct E-to-enter/E-to-return retest. No game behavior changed; this fixes the test setup and instructions. S108 stays open and unmerged pending that result.
