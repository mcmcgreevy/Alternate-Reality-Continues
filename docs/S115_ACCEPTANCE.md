# S115 — Food/water loop acceptance

December 15, 2026. The player accepted the revised bloating and hunger behavior and the S115 playtest passed at a84f9f3. [PR #173](https://github.com/mcmcgreevy/Alternate-Reality-Continues/pull/173) publishes S115 to main. The December 10–16 sprint remains open. This supersedes earlier pending acceptance notes.

December 12, 2026. Implemented on `codex/s115-metabolism`; see December 15 acceptance above. Sprint stays open through December 16. [Readiness and capacity](S115_READINESS.md), [accepted contract](S125_INTEGRATION_CONTRACT.md).

## Delivered for playtest

- F eats one Food Packet; J drinks one Water Flask in either chapter. Satisfied use is allowed, empty use gives feedback, no extra time is charged, and waits never auto-consume supplies. Creation/modal screens and unfinished strides block use; keyboard repeats cannot consume multiple items.
- Quarter-hour fractional hunger/thirst, approved exact stages and 255 caps, digestion decay, separate bloating and source-owned severe penalties/recovery. Speed remains hidden, but its penalties change movement.
- Every current tavern item uses its approved relief/digestion adapter; prices, menus and service duration remain provisional as approved. Payment, inventory, time, effects, needs and RNG settle together, or all remain unchanged.
- Combined chronological effect/metabolism transaction and piecewise movement integration, preserving the existing frame-arrival ordering and gameplay random stream.
- Version-10 saves, exact continuation, and migration of versions 3–9. Unusual previously legal digestion and obsolete fields survive in inactive compatibility data; active digestion is floored/clamped. Unrelated effects, doors, primary modifiers and chapter data remain intact.

Warmth and sleep inputs are implemented/tested but have no new production producer: normal gameplay remains awake/non-hot. Accelerated time alone does not imply sleep. No full tavern-economics, fatigue, alcohol, clothing or encumbrance implementation is included.

## Isolated player checkpoints

Run from the repository in PowerShell:

```powershell
.\tools\start_s115_playtest.cmd 1
```

The Windows launcher works without enabling PowerShell scripts. Replace the final number with 2 or 3 for the other checkpoints. Choose **Load Journey** at the title screen. Each numbered checkpoint replaces only the isolated test save in `tools/appdata-s115-playtest`. Checkpoint 0 keeps the existing isolated save for restart testing. Close the game before preparing another checkpoint. Ordinary F5/F9 operate only on that isolated journey.

1. **Eat/drink and recovery — checkpoint 1.** In the tavern, note STR/STA and three of each provision. Press F once and J once. Counts should each fall to two, the corresponding need should become normal, and STR/STA should each recover its two owned penalty points. Holding a key must not consume further items. Sit/wait: no automatic consumption. Buy a packet/flask when offered: it should enter inventory without being consumed. Check an empty-stock message after using the remaining supplies.
2. **Bloating and movement — checkpoint 2.** At the Floating Gate, you start satisfied but **Bloated**. Try a few steps; movement is slower, with no SPD number shown. Press Space three times to wait fifteen game minutes: digestion clears bloating and normal pace returns. Press F while still satisfied to see bloating return. Save with F5 and reload with F9; inventory/status must return to the saved state. Ordinary time continues while you inspect the game, so natural recovery can occur before the third wait.
3. **Legacy load, effect and round trip — checkpoint 3.** Load the generated version-9 journey at the Dungeon entrance. It starts Bloated from migrated digestion and has Physical Speed active. Press E into the Dungeon and E back to the City; possessions/status persist while each crossing charges its existing five minutes. Use F/J in the Dungeon too. Save F5, close, launch checkpoint 0 and Load Journey. The saved position, supplies and status must resume. SPD remains hidden throughout.

Checkpoint 3 deliberately loads maximum digestion (255) and contains 18 hunger in the old save. Verify **Bloated / Refreshed** after loading. Neither Fed nor Famished should appear until recovery. Hunger stays paused through recovery while thirst advances. Save and reload to verify the suspended state persists. Without further intake, digestion drops by three every 15 game minutes. Bloated clears at 10 hours 45 minutes of elapsed game time, when digestion reaches 126. Eating or drinking can extend the wait. Use checkpoint 2 for quick recovery testing. You do not need to wait out checkpoint 3 for acceptance.

Expected: no crash, double consumption, reset on chapter travel, missing saved inventory/status, incorrect recovery of unrelated penalties, or visible Speed value. Report the checkpoint and action if anything differs. Acceptance is not presumed from automated results.

## Verification completed

| Suite | Result |
| --- | --- |
| New production metabolism | 205 checks pass, including maximum digestion recovery after 129 five-minute waits, boundaries, caps, draw rejection/order, partitioned time, actual RNG arrival ordering, movement transitions, failed-purchase rollback, seven menu adapters, versions 3–10 and corrupt-load atomicity. |
| New keyboard/UI | 28 checks pass headless and rendered: both chapters, pause/modal/travel guards, no repeats, empty/satisfied use, save/load and label fit. |
| Actual byte RNG adapter | 486 checks pass: one raw draw per byte, facing interleaving and JSON continuation. |
| Stats, effect scheduler, clock, persistence, active effects | 111 / 157 / 44 / 131 / 70 checks pass. |
| Creation, movement acceptance, geometry, shared doors, repeated-open feedback | 93 / 44 / 519 / 1792 / 446 checks pass. |
| Stats scene, effect scene, clock scene, calendar persistence | 8 / 10 / 21 / 14 checks pass. Clock-scene shutdown emits an ObjectDB/resource cleanup warning despite passing checks; no gameplay assertion failed. |
| Tavern, original route, hold movement, weather | Suites pass. |

The City and Dungeon rendered captures were visually inspected; controls and status fit their panels without exposing Speed. Generated captures/logs live under ignored `tools/reference/s115-*`. All three checkpoint generators pass validation. Tests use isolated APPDATA per suite.

The old `test_s125_legacy_audit.gd` is historical evidence against the version-9 loader at S125 merge `4c33e92`, not a current version-10 regression. Its captured fixture remains unchanged. S115's production migration assertions supersede it for current behavior; replay the historical audit at its original revision when reproducing those observations.
