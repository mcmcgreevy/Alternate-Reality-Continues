# F08 bounded acceptance review

Reviewed December 5, 2026 against live issue #15. Bounded feature acceptance is satisfied, including the user's accepted creation playtest and final always-hidden-SPD correction. Merged December 5 in PR #153 (2217b64); F08 is closed and Project Status is Done. Closing this feature does not complete downstream combat, metabolism or other stat producers.

| Feature criterion | Evidence and conclusion |
| --- | --- |
| Separate base/effective/displayed values | `character_stats.gd` and S08 tests preserve fractional base, integer effective values and detached presentation overrides. Delivered. |
| Modifiers and hidden stats | S08 exposes separate bonus/penalty channels. The final December 5 UI decision always hides Speed while preserving its saved value and legacy reveal flag. City/Dungeon round trips cover both flag states. |
| Documented precision | Full-precision save JSON and regression values immediately below integer boundaries protect fractions. Existing saves are not rerolled. |
| Prevent stacking/removal errors | S29 owns duplicate suppression and owner/group removal; S30/S31 integrate bounded Physical Speed arithmetic and persistence. Removal does not invent inverse arithmetic. This is bounded supported content, not all future effects. |

The feature's shared representation criteria have implementation evidence. Creation, combat, metabolism, future rewards and unsupported effect operations retain their existing owners. No new story is needed merely to duplicate those systems inside F08.

Kickoff validation: `test_character_stats.gd` passes 111 checks, including four current-version hidden/revealed save round trips across City and Dungeon. Scene and movement regression results are recorded with the sprint work. Before closure, record focused player acceptance of the restored visibility behavior and integration of that slice; keep the live issue open meanwhile. Earlier S08 documentation describes the version-6 introduction; current production saves are version 9.

December 5 acceptance supersedes the kickoff hold above: [S07 creation](S07_CREATION.md) initializes the six primary rolls and hidden Speed without changing existing saves. The user reports all playtests passed. The final visibility-only correction passed 266 focused checks for stats, scene, effects, creation and movement. All 25 headless suites and real-renderer creation/Dungeon checks passed before that correction; no change to rendering geometry or persistence format was made afterward.
