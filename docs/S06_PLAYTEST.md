# S06 focused movement playtest

## Final acceptance — November 30, 2026

The user reports all tests pass for build `3f5056c`. The focused movement playtest is accepted, completing S06 acceptance alongside the approved calibration and automated evidence. Earlier pending statements below are historical and superseded. No gameplay changes follow this acceptance.

November 30, 2026. Branch: `codex/s06-movement-acceptance`. Not yet run by the player. Allow about 3–5 minutes. This checks the build after a timing correction; the chosen movement pace and tile completion have already been approved.

Close the game and run **Play-S06.cmd**. This uses `tools/appdata-s06-playtest`, separate from your regular, S108 and previous sprint saves. Start at the tavern and choose **3** to leave. Find a clear stretch of street; use Tab if helpful.

1. Tap forward: complete one smooth tile. Hold forward briefly, then release: finish the active tile without starting another. Turning once centered should work normally. A turn or interaction pressed during a stride should not fire later as a queued action.
2. Press **H** to switch to classic input. Holding forward should produce one tile per fresh press. Press H again to restore hold mode.
3. With Tab open, move and confirm the map marker tracks movement. During a stride, open the chapter overview with **C**; wait a few seconds, then close it. Movement and clock should resume without a catch-up jump. Repeat by switching to another application and back.
4. At a tile center, press **F5**, move elsewhere, stop, then press **F9**. Confirm the saved position returns and the character stays put until a fresh movement press. Close/relaunch and F9 if you want to check the isolated save across restart; the existing persistence regression and your S108 restart acceptance already cover that path.

Optional: F7 applies Physical Speed in this debug build. At starting Speed 13, +5 raises SPD to 18 but stays within the same walking-rate tier; unchanged walking pace is expected. Automated tests use a different base to exercise actual rate changes at expiry.

Report Pass/Fail for these four checks, plus coordinates and observed behavior for any problem. No repeat of the full Dungeon tour or S108 door checkpoints is required. Leave S06 unmerged until these results are accepted.
