# S130 · Wilderness gates

January 1, 2027 · [#179](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/179) · Player review

**Remake decision.** Michael requested the same inaccessible-area feedback as the Arena and Palace. Examining or attempting to cross any of the three outward Wilderness barriers displays “The Wilderness is not accessible yet.” The traveler remains on the gate cell. Existing City routes and saves are preserved.

**Historical evidence.** The candidate requests Wilderness disk 1 on arrival from either side or the City street. Refusal returns to the source of that exact movement. A local exit test alone cannot show that the traveler ever gains control inside the gate.

## Seven held directions

Northwest origin. Each code pair reads current → candidate. Source and target identities are marker/type. The pixel origin uses [Kroah’s archived map](../assets/documentation/kroah-city-st-v2/Map.png). All seven keys have the original `hold_directional_and_interaction_semantics` class in the [S05 disposition ledger](s05/review-dispositions.csv) and [passable review](S05_PASSABLE_FACE_REVIEW.md). The [probe](../tools/probe_s130.py) joins them once each, with the [reverse evidence](s05/passable-face-review.csv). No S108 keys are included.

| Source | Target | Face | Reverse | Source → target | Module 05 offsets | Pixel origin and orientation |
| --- | --- | --- | --- | --- | --- | --- |
| (34,0) E | (35,0) | 0 → 3 | 13 → 13 | 95/0 → 74/6 | $352c → $3530 | 560,0 vertical |
| (36,0) W | (35,0) | 0 → 3 | 13 → 13 | 95/0 → 74/6 | $3534 → $3530 | 576,0 vertical |
| (0,35) S | (0,36) | 0 → 3 | 13 → 13 | 95/0 → 75/6 | $57a4 → $58a4 | 0,576 horizontal |
| (0,37) N | (0,36) | 0 → 3 | 13 → 13 | 95/0 → 75/6 | $59a4 → $58a4 | 0,592 horizontal |
| (34,63) E | (35,63) | 0 → 3 | 13 → 13 | 95/0 → 73/6 | $742c → $7430 | 560,1008 vertical |
| (36,63) W | (35,63) | 0 → 3 | 13 → 13 | 95/0 → 73/6 | $7434 → $7430 | 576,1008 vertical |
| (35,63) N | (35,62) | 3 → 0 | 3 → 3 | 73/6 → 73/0 | $7430 → $7330 | 560,1008 horizontal |

**Drawing.** The first side of each gate has six pink pixels in its sampled strip, the other twelve. The southern exit has six. Its strip shares a pixel origin with the west-side entrance but runs perpendicular to it. Opposite faces on a single boundary share identical pixels. A mark cannot establish an opening command or the direction of movement. Keep [#146](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/146) responsible for first-person appearance.

## Candidate checks

[Kroah’s world notes](../assets/documentation/kroah-city-st-v2/world.html) name the Southern, Northern and Western Gates at markers 73, 74 and 75. Scanning the pinned map gives one type 6 cell per marker and 20, 11 and 10 type 0 cells respectively. No other cell with these markers is type 6. Do not activate matching street cells or assume all occurrences are reachable. This is candidate evidence under the [source baseline](SOURCE_BASELINE.md).

The independent local face test checked both directions of nine pairs. The [movement replay](../tools/probe_s127_arrival.py) starts at the last fractional unit, speed input 60. For each pair test forward while facing the target and backward while facing away, slots 0–7 and temporary slot 9. The seven held directions plus reverse and street controls cover 162 entry and 162 injected reverse cases.

1. **Entry.** Six side approaches and three controls from (35,1) N, (1,36) W and (35,62) S take the City input path after normalization. Candidate 3 crosses without a separate open bit in this path. That does not establish physical keyboard mapping or animation. The category changes from 0 to 6, selects special initialization and update, and module 13 takes its default handler at $0102. The request is $0401 and the resident prompt selects Wilderness disk 1.
2. **Refusal.** With a simulated sector read failure, Space retries and Escape cancels. Temporary refusal bypasses the request for media. Both restore the exact previous X/Y, Z and fractional coordinates and retain the incoming heading. The source is the listed approach, including the street controls. Backing into a gate retains the opposite heading. Dispatch $8098 refreshes the source and selects City initialization. No free exploration follows in these tests.
3. **Reverse controls.** Seed the gate directly. All six side reverses block at 13. The northern and western exits locally cross at 3. The southern northward exit crosses at 0 without examination. Its reverse is the southbound street entry at 3. Leaving a seeded gate selects special leave then City initialization. This injection does not establish that the gate handler permits movement before refusal.
4. **Limits.** Selectable slots use a buffered 510-byte copy through the resident record routines. The checks cover the pre-attempt state and restored street state, not a booted disk session or saving during the prompt. Successful media loading, physical disk persistence and historical time charges remain unverified. See [category dispatch](S05_CATEGORY_DISPATCH.md), [special handlers](S05_SPECIAL_PASSAGES.md), [priority review](S05_PRIORITY_PASSAGES.md) and [directional risk limits](S05_ONE_WAY_INTEGRATION.md).

## Remake checks and implementation handoff

The [isolated Godot check](../tools/check_s130.gd) walks every approach from the Floating Gate without passing through the destination first. The following are observed route lengths to the approach cells, before the final step.

| Gate and owner | First side | Second side | City street control | Exit to City |
| --- | --- | --- | --- | --- |
| [North #138](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/138) | (34,0) E · 41 | (36,0) W · 41 | (35,1) N · 39 | South |
| [West #139](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/139) | (0,35) S · 40 | (0,37) N · 40 | (1,36) W · 36 | East |
| [South #137](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/137) | (34,63) E · 34 | (36,63) W · 34 | (35,62) S · 30 | North |

1. **Side entries.** At each listed side, E gives generic feedback and leaves the snapshot unchanged. Code 0 allows a forward step without opening. The traveler stays in the City on the gate cell with the same heading. Turn back and examine. Reverse 13 still blocks movement. No automatic return or Wilderness transfer occurs.
2. **Street controls.** Start with a closed approach. A step fails. E opens the approached face without moving, turning or charging time. Reload and cross. The opposite door remains closed. Test the gate exit after both side and street arrivals.
3. **Exit.** Face the City direction listed above. A step fails until E opens the gate-side door. Reload and cross. The reverse street door retains its own state. At the Southern Gate this differs from candidate local code 0. Facing away from the City and attempting to leave the map cannot activate a chapter.
4. **Persistence.** Save before entry, after examination, at arrival and on return. Check position, heading, chapter, flags, doors and clock. Load all four headings at each gate with current and synthetic geometry revision 4 saves. Existing saves on a gate must retain a usable route back to the City. There is no independent persisted previous-position field in the remake.

**Playtest.** Run `Play-S130.cmd` for each checkpoint. Press L to load, then E to examine and W to attempt travel. Expect the Wilderness notice for both actions. Turn around, examine and walk back into the City. The launcher isolates its saves.

The gate stories retain geometry and legacy exit decisions. Recheck all nine approaches, older saves and the [one-way integration risks](S05_ONE_WAY_INTEGRATION.md) before any geometry change.

## Reproduce

From the repository root on Windows with the local research files available, use a fresh PowerShell session. The app data path isolates test saves from player journeys.

```powershell
$env:PYTHONPATH='tools/reference/s29-python'
python -B tools/probe_s130.py
$env:APPDATA=Join-Path $PWD 'tools/appdata-s130-research'
& tools/godot/Godot_v4.5.1-stable_win64_console.exe --headless --path . --log-file tools/reference/s130.log --script tools/check_s130.gd
```
