# S131 · Concealed approaches and asymmetric wall

January 1, 2027 · [#180](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/180) · Accepted by Michael

Michael accepted all four findings on January 1. The two colonnade approaches are one-way in both movement models. The guild entrance selects the Blue Wizards’ Guild in the candidate. Of the four approaches, only the west shortcut permits crossing in the remake while blocking it in the tested candidate. Gameplay remains unchanged pending the separate S153 decision.

Closeout verification passed all 48 movement replays, eight local face checks, isolated Godot passage and reload checks, and the detached detour test.

## Four original holds

Coordinates start in the northwest. Code pairs are current → candidate. Markers and categories show source → destination, ignoring the independent high flags. The [probe](../tools/probe_s131.py) checks both full cell words and both faces. The first three keys have class `hold_directional_and_interaction_semantics` in the [original ledger](s05/review-dispositions.csv) and [passable review](S05_PASSABLE_FACE_REVIEW.md). The fourth has `hold_original_access_evidence` in the [priority review](S05_PRIORITY_PASSAGES.md). No S108 keys are included.

| Source | Destination | Outward | Reverse | Marker/type | Module 05 offsets | Map pixel and strip |
| --- | --- | --- | --- | --- | --- | --- |
| (27,7) W | (26,7) | 5 → 6 | 13 → 14 | 85/0 → 81/0 | $3c10 → $3c0c | 432,112 · 0d9d43b9cf |
| (26,9) E | (27,9) | 5 → 6 | 13 → 14 | 81/0 → 85/0 | $3e0c → $3e10 | 432,144 · 19ff823edd |
| (17,16) E | (18,16) | 5 → 6 | 5 → 5 | 70/0 → 56/8 | $44e8 → $44ec | 288,256 · 28da7b0a5e |
| (34,46) W | (33,46) | 5 → 13 | 13 → 13 | 72/0 → 89/0 | $632c → $6328 | 544,736 · f8e9813932 |

**Identity correction.** The original issue and S05 prose assigned marker 56 to #122. [Kroah’s ST v2.0 table](../assets/documentation/kroah-city-st-v2/world.html) places the Thieves’ Guild at 55 and the Blue Wizards’ Guild at 56. The [identity inventory](s05/identity-inventory.csv) independently joins current raw location 77 at (18,16) to [S89 #123](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/123). The historical replay selects index 1 after subtracting 55. No service implementation or inventory changes follow from that index.

## Evidence and acceptance cases

**Drawing.** The first three [canonical map](../assets/documentation/kroah-city-st-v2/Map.png) strips contain 12, 6 and 18 pink pixels respectively. Each is shared with its reverse. Candidate [artwork](S05_BOUNDARY_ARTWORK.md) uses colonnade imagery for 6 and 14. The final strip has a continuous pale line, consistent with [S137](S137_REVIEW.md). The raster cannot determine a hidden opening or the side from which it operates. [S110 #146](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/146) owns comparison of both first-person views, including closed wall versus colonnade.

**Movement.** Eight isolated face checks and 48 movement replays passed. At each end use the last fractional unit before the boundary, speeds 6, 60 and 108, forward facing the crossing and backward facing away. For City sources the replay starts after input normalization in module 07 at $029a, runs through movement dispatch $8092 and executes module 05 $0fc2. No prior E command or door bit is supplied. Faces 5 and 6 cross in this path. Faces 13 and 14 stop without changing the integer cell or heading. A separate examine action is required in the remake. The historical test does not establish physical keyboard mapping, animation or every possible prior input state.

**Dispatch.** The first two approaches select City update $81b8. At (17,16) E the actual movement path selects City leave, then guild init $8272. Module 15 reads marker 56 and stores index 1. Injected reverse movement from (18,16) selects guild leave $827e after crossing. Whether the guild offers that action in its interface remains with #123. Neither a guild service nor a scenario load was executed. No type 6 scenario occurs in these four pairs. See [category bindings](S05_CATEGORY_DISPATCH.md), [special passages](S05_SPECIAL_PASSAGES.md) and [one-way risks](S05_ONE_WAY_INTEGRATION.md).

**Remake.** The [Godot check](../tools/check_s131.gd) walked from the Floating Gate to both ends of every pair. Each test also starts independently from a fresh closed fixture. A step before examination must fail. E opens only the approached code 5 in place. Save, reload and step across with the same heading. Save and reload again, turn around and try the reverse before and after E. Compare position, heading, chapter, flags, clock and directional door state at reload.

| Source | Steps to source / other end | Expected after crossing |
| --- | --- | --- |
| (27,7) W | 55 / 56 | East stays blocked even after E. |
| (26,9) E | 60 / 57 | West stays blocked even after E. |
| (17,16) E | 38 / 39 | West needs its own examination. The same holds when starting west and returning east. Remain in the City. |
| (34,46) W | 11 / 12 | The current shortcut opens west only. East remains blocked. Candidate movement blocks both directions. |

## Wall disposition

[S153 #214](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/214) is a separate Backlog story under F05. A detached simulation replacing only (34,46) W with 13 retains all 3,285 reachable non-tavern cells from the Floating Gate, but lengthens 52 shortest routes. Godot walked the alternate route to (33,46) in 48 steps instead of 12. This single-origin check cannot exclude stranding elsewhere. Review existing open saves, other origins and the historical evidence before deciding whether to close the shortcut or preserve it explicitly. No map, save or runtime files changed.

## Reproduce

From the project root on Windows with the archived research inputs, use a fresh PowerShell session. The save directory is isolated. S127, S128 and S129 replays also passed after the shared probe update.

```powershell
$env:PYTHONPATH='tools/reference/s29-python'
python -B tools/probe_s131.py
$env:APPDATA=Join-Path $PWD 'tools/appdata-s131-research'
& tools/godot/Godot_v4.5.1-stable_win64_console.exe --headless --path . --script tools/check_s131.gd
```
