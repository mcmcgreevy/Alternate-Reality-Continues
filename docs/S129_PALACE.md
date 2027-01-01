# S129 · Palace and gate approaches

January 1, 2027 · [#178](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/178) · Playtest accepted

Michael confirmed the Palace playtest passed January 1. Closeout checks reproduced both exterior messages, the existing inner gate behavior and isolated reloads. All 72 bounded S129 replays and the S127 and S128 regression checks passed.

**January 1 player decision.** Michael requested Arena-style feedback at the Palace. Both reachable exterior approaches show “The Palace is not accessible yet.” Access, interior doors and saves remain unchanged. This feedback is a remake adaptation. The historical gate street and Palace entrance have different dispatch paths.

Run [Play-S129.cmd](../Play-S129.cmd) separately for checkpoints 1 and 2. Press L to load, E to examine and W to attempt entry. Both actions should show the Palace message without moving the traveler. The launcher replaces only the isolated S129 test save.

## Four source directions

Northwest origin. Code pairs are current → candidate. The marker and category describe the destination. Each key occurs once in the [S05 holds](s05/review-dispositions.csv) and [S134 review](S134_FACES.csv). A is the original hold_original_access_evidence class from [special passages](S05_SPECIAL_PASSAGES.md). B is hold_directional_and_interaction_semantics from [passable faces](S05_PASSABLE_FACE_REVIEW.md).

| Key | Hold | Source | Reverse | Destination · marker/type | Map pixel origin | Candidate result |
| --- | --- | --- | --- | --- | --- | --- |
| (59,16) S | A | 37 → 6 | 13 → 13 | (59,17) · 47/6 | 944,272 | Palace request, restore (59,16) on refusal |
| (52,22) E | A | 38 → 4 | 3 → 4 | (53,22) · 48/0 | 848,352 | City update at (53,22) |
| (53,22) E | B | 3 → 4 | 3 → 3 | (54,22) · 47/6 | 864,352 | Palace request, restore (53,22) on refusal |
| (53,22) W | B | 3 → 4 | 38 → 4 | (52,22) · 69/0 | 848,352 | City update at (52,22) |

[Kroah's ST v2.0 world notes](../assets/documentation/kroah-city-st-v2/world.html) name 47 Palace and 48 Palace Gates. The [map](../assets/documentation/kroah-city-st-v2/Map.png) shows an offset mark at the south approach and centered marks at the gate. The same strip serves both directions at 848,352. It cannot establish collision, opening input or dispatch. Retain the [source hierarchy](SOURCE_BASELINE.md). [Priority passage](S05_PRIORITY_PASSAGES.md) and [one-way integration](S05_ONE_WAY_INTEGRATION.md) findings prohibit inferring reciprocity. No S108 keys or geometry edits.

## Candidate behavior

The [probe](../tools/probe_s129.py) checks source and reverse nibbles in the archived candidate module and joins hold classes to the reviewed directions. The [movement replay](../tools/probe_s127_arrival.py) seeds the last fractional unit at speed input 60. For each row, use command 1 facing the indicated direction and command 2 facing the opposite direction. Both move toward the named destination. Each runs with slots 0–7 and temporary slot 9. All 72 cases passed.

- **Opening and crossing.** All four low faces pass the bounded movement check without an injected door opening. That does not settle input or animation before the branch. Reverse 13 at (59,17) N blocks both attempted orientations before leaving the cell. Other reverse codes 3 and 4 pass the local threshold.
- **Palace.** After movement snapshots the exact previous coordinates, type 6 selects City leave, special init and special update. Module 13 marker 47 selects $0501. With a failed sector read supplied, the resident prompt selects Palace disk 1. Space retries and Escape cancels. Temporary refusal skips the disk prompt. Both copy the previous X/Y, Z and partial coordinates back, retain heading and refresh the original City cell via $8098. Southward return keeps S forward or N backing. Eastward return keeps E forward or W backing. No automatic turn to the opposite side.
- **Street.** Both type 0 arrivals select $81b8, the [City update](S05_CATEGORY_DISPATCH.md), with no scenario request at that point. Previous position is the exact source. Heading stays E forward or W backing on eastward travel, W forward or E backing on westward travel. Returning to the street requires a separate movement. Marker 48 alone cannot select a Palace handler.
- **Isolation.** A source-directed screen from (35,36) expands 3,232 candidate type 0 cells, allowing local faces below 7. It finds only the two Palace transitions above into 47/6 or 48/6. The other gate at (61,21) is 48/6 and has no direct street approach in that screen. Do not transfer the 48/0 result to it. This screen excludes other categories and is a reachability risk check only.

For selectable slots the probe copies a 510-byte character payload through the resident buffer loop before and after the attempt. Position, previous coordinates, heading and category survive. Screen services, hardware and complete startup are outside the replay. It does not establish physical disk saves, successful media load, elapsed historical time or actual keyboard opening. No temporary-slot persistence is inferred.

## Remake checks and handoff

The [isolated Godot check](../tools/check_s129.gd) uses the current City map. These cases describe the existing remake and form the regression baseline for future decisions.

1. Walk from the Floating Gate to (59,16) in 46 steps or (52,22) in 31. Face south or east respectively. Examine and attempt entry, including backing toward the barrier. Each reports “The Palace is not accessible yet.” No opening, movement, clock charge or transfer. Position, facing and saved state stay unchanged. The directly seeded reverse at (59,17) north retains its ordinary blocked response.
2. Seed (53,22) facing east. A closed step fails. Examine opens the door in place. Save, reload and step east to (54,22). The remake stays in the City. Turn west, examine and return to (53,22). This is fixture behavior only.
3. Repeat from (53,22) west. After opening and reloading, the step reaches (52,22) facing west. Turning east and examining does not permit re-entry. Preserve that directionality.
4. No guide route from the Floating Gate reaches (53,22), (54,22), (59,17) or (61,21). Direct saves at each cell retain all four headings without forced movement in both current and synthetic geometry revision 4 fixtures. Compare position, heading, chapter, doors, flags, minutes, fraction and clock. First load normalizes numeric JSON types and character defaults. The remake has no separate persisted previous-position field.

[S78 #112](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/112) owns Palace refusal wording, time policy, any further media verification and recovery from interior saves. [S79 #113](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/113) owns street opening, exit behavior and the isolated duplicate. Before any future access change, repeat these checks and review reachability under #12 and visual differences under #146. Neither the Arena decision nor the candidate movement threshold authorizes new access.

## Reproduce

From the repository root in a fresh PowerShell session with the existing local ST research files and Godot 4.5.1 installed in tools, run the following. The Godot check uses isolated app data.

```powershell
$env:PYTHONPATH='tools/reference/s29-python'
python -B tools/probe_s127_arrival.py
python -B tools/probe_s128_faces.py
python -B tools/probe_s129.py
$env:APPDATA=Join-Path $PWD 'tools/appdata-s129-research'
& tools/godot/Godot_v4.5.1-stable_win64_console.exe --headless --path . --log-file tools/reference/s129.log --script tools/check_s129.gd
```
