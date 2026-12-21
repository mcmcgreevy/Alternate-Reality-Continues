# S116 fatigue playtest

December 18, 2026. [Story #157](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/157) reached player review. The [four rules](S116_REFINEMENT.md) were approved before implementation.

## Two-minute check

1. Close any previous test game. Open [Play-S116.cmd](../Play-S116.cmd) and choose **1**. Press **F9** at the title. Only the isolated S116 test save is replaced. Choose **0** on later launches to resume.
2. Expect Weary, STR 13, 10/30 HP and two silver. The traveler starts with 44 fatigue and a two-point Strength penalty retained from previous exhaustion.
3. Tap **W** once, wait for arrival, then **A** to face south at 21N 10E. Press **E**. Leave Bed without bath and 2 hours selected. Press **Enter**, then **Y**.
4. Expect **Rested, STR 15, 16/30 HP and no coins**. The first hour removes one fatigue and the second removes seven. A quick run goes from 19:20 to 21:20. Ordinary time also passes outside the menu.
5. Press **F5**, then **F9**. Check that Rested, Strength, health and payment persist with no second recovery. Report any mismatch.

## Verification

The graphical checkpoint reproduced the walk, booking, wake and reload. The HUD showed Weary and STR 13 before booking, Rested and STR 15 after it and after reload. The regular journey was untouched. The player passed the playtest and accepted S116 on December 21 at a33a1e0. All 461 checks passed again before publication.

Run tests/test_s116.gd using the bundled Godot console with --headless --path . --script and isolated APPDATA. The 461 checks cover stage edges, all 256 severe gates, target retry, fractions and caps, independent penalties, movement, shared phase, actual lodging, interruption, accelerated time, both chapters, malformed data and 40 generated migrations from versions 3?10. Version 11 saves require this build or newer. Preserve older backups for use with earlier builds.

All 34 current Godot suites passed, including the graphical Dungeon regression. The historical S125 loader audit is pinned to a prior revision as described in [S115](S115_ACCEPTANCE.md). Some scene runs and the temporary UI harness reported resource cleanup diagnostics on shutdown. S119 and S120 retain the real warmth and burden producers.
