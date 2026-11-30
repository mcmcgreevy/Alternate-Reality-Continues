# S108 focused playtest

## Final acceptance — November 30, 2026

The player confirms the final Dungeon check works properly. Together with the accepted doors, walls, save and return checks, all S108 manual acceptance is complete. Earlier pending/reopened statements below are historical and superseded. S108 is accepted for closure and integration. The broader door-closing policy remains S112 and is not part of this acceptance.

Build: `codex/s108-city-map-corrections`, November 28, 2026. Status: checkpoints 1–6 reopened for shared-door retest November 29; 7–8 passed. Save/restart and return-route acceptance remain pending. Allow about 10–15 minutes.

## Start safely

Close any running copy of the game. Run **Play-S108.cmd** from this development checkout. It stores saves in `tools/appdata-s108-playtest`, separately from normal play, the previous sprint and automated tests.

Choose **1–9** to replace only the isolated S108 test save with that checkpoint, then press **F9** in the game to load it. Each checkpoint is an old-format save containing deliberately stale door entries. Choose **0** to resume your existing S108 test save without replacing it. Close the current game before selecting another checkpoint. These test saves are disposable; do not copy them over a regular journey.

## Check the corrected boundaries

| Choice | Displayed City coordinates | Facing | Expected boundary |
| --- | --- | --- | --- |
| 1 | 34N 11E | South | First doorway |
| 2 | 33N 11E | North | First doorway, opposite side |
| 3 | 33N 12E | East | Second doorway |
| 4 | 33N 13E | West | Second doorway, opposite side |
| 5 | 32N 11E | East | Third doorway |
| 6 | 32N 12E | West | Third doorway, opposite side |
| 7 | 30N 27E | South | Restored wall |
| 8 | 29N 27E | North | Restored wall, opposite side |

For **1–6**: after F9, verify a closed door is visible and W cannot cross it. Press E, then W; the doorway should open and allow travel. Turn around: the same doorway should already be open. Cross back **without pressing E again**, then cross repeatedly; it must remain open in both directions. Record any closed reverse view, invisible barrier or unexpected second-opening requirement.

This shared persistent state is the remake behavior explicitly approved November 29. Only these three ordinary two-way doors change; it is not a blanket change to one-way or secret passages. Restart the game to use the updated build and regenerate each checkpoint with the launcher.

For **7–8**: verify a solid wall. W must not cross it, and E must not turn it into an opening. The intentionally stale save keys must not bypass it.

## Save and return checks

1. At any opened doorway, stop moving and press F5. Close the game, rerun the launcher with **0**, and press F9. Your position, facing and opened-door state should return. Loading repeatedly must not close a legitimate newly opened door.
2. From a newly accessible area, follow the return guide to Tail of the Dog. Confirm you can leave the area and reach the tavern without getting stranded. Tab can help inspect the route; the guide may require opening a door with E.
3. Take the existing northern Dungeon excursion and return. Confirm the Dungeon remains dark in the distance, SPD remains visible and the City return still works. The automated suite covers every newly accessible cell, both tavern cells, the south exit and the unchanged southeast behavior; no need to walk to the southeast corner solely for this test.

Report the build/branch, checkpoint numbers passed, save/restart and return-route results, plus any failure's coordinates, facing and screenshot. S108 remains in Playtest until these results are accepted. No full rerun of the prior sprint checklist is required.

## Player results — November 29, 2026

The initial checkpoints 1–6 exposed a confusing directional-state artifact. The earlier pass assessment is withdrawn. The player approved one persistent state shared by both sides; these six checks need the focused retest above. Checkpoints 7–8 worked as expected and remain accepted; they do not need repetition unless new symptoms appear. Save/restart, return-route and Dungeon round-trip results remain unreported. S108 stays in Playtest and unmerged.

## November 30 results and remaining check

Player confirms doors and walls work correctly, and save and return worked fine. Those checks are accepted. Dungeon round-trip retest was blocked by the checkpoint setup: checkpoints 1–8 mark the Dungeon visited to guide the player home, so returning completes the excursion and leaves open exploration. This was a test-instruction/setup problem, not a reported Dungeon travel failure.

Only the Dungeon check remains. Close the game, run **Play-S108.cmd**, choose **9**, then press **F9**. This replaces only the isolated S108 test save and places you at **61N 50E in the City, facing east**, next to the northern entrance.

1. Press **E** to enter the Dungeon. Confirm the chapter changes and you face west.
2. Look down the corridor to confirm the distant background remains dark and SPD is visible. You can turn without leaving the entrance cell.
3. Press **E** again at the entrance cell to return to the City. If you walked away, follow the entrance guide back first.
4. Confirm the City view and return guide appear. No need to repeat the long walk to the tavern; that return is already accepted.

Report this short round trip as Pass/Fail. S108 remains unmerged until this final result is recorded.
