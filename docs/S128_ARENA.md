# S128 · Four City approaches

**Accepted December 31, 2026.** Michael reported that the playtest passed. Closeout checks reproduced the approved response on all four approaches and the original S127 approach. All 14 directed faces matched the evidence table, and the ten inner fixtures retained their existing door behavior. The three candidate discrepancies remain documented below.

December 31, 2026. Michael approved the S127 message at the four exterior walls. Run [Play-S128.cmd](../Play-S128.cmd), choose 1–4 and press L. Press E and then W. Each should show “The Arena is not accessible yet.” The traveler stays on the same square with the same heading. Repeat for each checkpoint. The launcher replaces only the isolated S128 save.

## Directional evidence

Coordinates use the northwest origin. ST columns give candidate source and reverse codes, then destination marker and type. [Original holds](s05/review-dispositions.csv) are joined once per key by the [probe](../tools/probe_s128_faces.py). Exterior and blocked rows have class hold_original_access_evidence. The rest have class hold_directional_and_interaction_semantics.

| Key | ST pair | Marker/type | Case |
| --- | --- | --- | --- |
| 16,1S | 4/4 | 51/0 | Exterior 1, 56 steps |
| 16,2N | 4/4 | 91/0 | Street return |
| 16,2S | 4/3 | 46/6 | Scenario |
| 5,7E | 4/4 | 51/0 | Exterior 2, 65 steps |
| 6,7E | 14/3 | 46/6 | Blocked |
| 6,7W | 4/4 | 68/0 | Street return |
| 5,8E | 4/4 | 51/0 | Exterior 3, 64 steps |
| 6,8E | 4/3 | 46/6 | Scenario |
| 6,8W | 4/4 | 68/0 | Street return |
| 16,12N | 4/3 | 46/6 | Scenario |
| 16,12E | 14/3 | 46/6 | Blocked |
| 16,12S | 4/4 | 70/0 | Street return |
| 16,12W | 14/3 | 46/6 | Blocked |
| 16,13N | 4/4 | 51/0 | Exterior 4, 42 steps |

- [Exterior](S05_SPECIAL_PASSAGES.md). Door-like artwork alone does not establish entry. Candidate 4 permits local crossing into [ordinary City dispatch](S05_CATEGORY_DISPATCH.md). Retain remake 38. No opening, crossing, transfer or previous-position write. Backing toward the wall also gives the message. No drawing or save format changes.
- [Street return and scenario](S05_PASSABLE_FACE_REVIEW.md). Candidate 4 passes locally. Street returns target type 0. For each scenario row, the bounded [S127 replay](S127_ARENA.md) reached the request and restored source coordinates, partial position and original heading after simulated media failure and cancellation or temporary refusal. Tested forward and backward in slots 0 and 9. Buffered reload for slot 0 does not prove ST disk behavior.
- [Blocked](S05_PRIORITY_PASSAGES.md). Each candidate 14 stops locally before dispatch, regardless of the reverse 3. No inference about original door input. See [directional analysis](S05_ONE_WAY_INTEGRATION.md).

## Checks and limits

Run the Python probe with the [S127 dependencies](S127_ARENA.md). Run Godot headless with [route replay](../tools/preflight_sprint8_routes.gd) and [ten inner fixtures](../tools/check_s128_faces.gd). The [checkpoint test](../tools/prepare_s128_playtest.gd) verifies reload, unchanged serialized state on examine and attempted movement, and backward feedback. All four routes and S127 passed.

The ten inner directions are unreachable from the normal route screen used in preflight. When placed directly inside, each existing remake code 3 blocks a closed step, opens on E and allows a step. This includes the three candidate discrepancies. No new access, migration, S108 changes or services. For #111, retain these as separate cases before any future access changes, including historical disk verification if needed. #118, #121 and #125 must not infer duplicate access from these markers. No change to #127 or #135 reachability.
