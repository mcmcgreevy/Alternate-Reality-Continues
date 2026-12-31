# S127 · Arena boundary review, December 31

Research and local feedback change. [Source precedence](SOURCE_BASELINE.md) applies. The candidate executable supplies conditional evidence. No verified Kroah rule here establishes the complete interaction.

| Approach | Evidence | Limit |
| --- | --- | --- |
| (25,8) west | [Map preflight](../tools/preflight_sprint8.py) reaches the approach in 58 steps. Remake edge 38 differs from candidate 4. | Reaching the approach does not prove entry. |
| (24,8) east | [Directional review](S05_SPECIAL_PASSAGES.md) identifies reverse 13 and a wall-like image. Raw 67 is the remake label at this cell. Candidate marker 46 and category 6 describe the destination. | No evidence of symmetric travel or a normal playable starting position here. |

The later [category analysis](S05_CATEGORY_DISPATCH.md) resolves the earlier static binding question. Type 6 selects module 13 through init $0242 and update $0248. Type 0 selects module 7. Exclude marker 51 approaches, duplicate cells and other scenarios.

## Reproduce the conditional return

From the repository root in PowerShell with the existing local research dependencies and verified module available, run

```powershell
$env:PYTHONPATH='tools/reference/s29-python'
python tools/probe_s127_return.py
```

The [probe](../tools/probe_s127_return.py) starts inside module 13 at fresh initialization, skips the resident display call, then executes update through the marker switch. Marker 46 selects $0301. It uses distinct sentinel bytes for previous X/Y, Z and partial coordinates. It stops before $8098.

| Slot | Injected resident results | Observed in module 13 |
| --- | --- | --- |
| 0 and 8 | $0038 mismatch, $004a D1 = 1 | Both restore the previous ten bytes. |
| 0 and 8 | Same mismatch, D1 = 0 then 1 | Both retry the request once before restoring. |
| 9 | Skip message calls | Temporary refusal reaches the same copy. |

Five cases passed. The retry matters because a request mismatch alone does not establish immediate refusal. No actual media response, normal arrival from the street, post-return callback, facing, elapsed time, door state or disk reload was observed. The ten bytes cannot establish those outcomes. Independent replay is pending.

## December 31 follow-up · movement, heading and persistence

The [arrival replay](../tools/probe_s127_arrival.py) supersedes the isolated test for normal slot selection. Module 06 at $0140–0152 accepts keys 1 through 8, yielding slots 0–7. Slot 8 only tests the numerical cutoff in module 13. Slot 9 exercises temporary refusal.

From a seeded boundary position, module 05 builds the view from its own map at $1150. Starting at $0fc2 executes the position snapshot and movement arithmetic. West through face 4 reaches (24,8), marker 46/type 6. The observed selectors are City leave $81be, special init $8242 and special update $8248. The probe checks selectors and runs the bound routines explicitly. It skips screen and input services.

With a failed sector read supplied at $0852, the resident request routine returns zero. The resident prompt selects Arena disk 1. Space retries, then Escape cancels. The temporary path bypasses the disk prompt. Both restore (25,8) including Z and partial coordinates. Dispatch $8098 re-enters module 05 at $10a8, refreshes marker 51/type 0, leaves special and selects City init. Heading at $1830 stays west on forward travel and east when backing west. The restored block begins at $1832 and excludes heading. Reverse movement through face 13 from a seeded (24,8) stays there through special update selection. This does not establish a playable interior or a safe recovery exit.

All 54 westbound and 54 reverse cases passed across three speed inputs, two travel orientations, eight selectable slots and one temporary case. For selectable slots, 144 buffered checks covered both starting sides and the returned street state. Module 05 $0dd2 and module 06 $0196 agree on record $b6 plus slot and address $1800. The resident copy loop moved a 510-byte test payload out and back across a cleared buffer. Heading, position, previous coordinates and category survived the copy and view rebuild. This checks a payload prefix, **not** disk persistence. It bypasses media, directory handling, save eligibility and parts of startup. No evidence that saving during the prompt is permitted.

The [Godot check](../tools/check_s127_reload.gd) walked the 58-step route and used real isolated JSON writes and fresh world loads. Both cells retained all four headings with current geometry and synthetic revision 4 fixtures. On the westward street face and eastward reverse face, examine and step separately left position, heading, clock, flags and doors unchanged through reload. The behind-boundary fixture was placed directly. The current save schema has no independent previous-position field. These results do not establish ST behavior.

Run from the repository root in a fresh PowerShell session with the local research files present.

```powershell
$env:PYTHONPATH='tools/reference/s29-python'
python tools/probe_s127_arrival.py
$env:APPDATA=Join-Path $PWD 'tools/appdata-s127-research'
& tools/godot/Godot_v4.5.1-stable_win64_console.exe --headless --path . --log-file tools/reference/s127.log --script tools/check_s127_reload.gd
```

## December 31 player decision

Michael chose a direct message because players have no scenario disks to insert. This supersedes the earlier refusal wording and removes booted ST verification as a prerequisite for this adaptation. Historical disk reload remains unverified.

At (25,8), examine west or try to move west, including backward travel while facing east. The journal shows “The Arena is not accessible yet.” Stay in place with unchanged heading, doors, flags and clock. No interior, service, transfer or retry prompt opens. The Godot check above passed after the change.

Existing saves at (24,8) retain position and facing. No recovery exit was authorized or added. Reachability is unchanged for #127 and #135. The other approaches remain separate under S128.

## Accepted December 31, 2026

Michael passed the [isolated playtest](../Play-S127.cmd). Load with L, examine with E and attempt entry with W. Both show the approved message. [Regression cases](../tools/check_s127_reload.gd) also cover backward movement and reload. From the reverse fixture facing east, E gives generic feedback and forward travel stays blocked. Neither direction opens a door.

The sole [held key](s05/review-dispositions.csv#L67) is 25,8W, class `hold_original_access_evidence`. Retain 38 despite candidate 4 and reverse 13. [One-way analysis](S05_ONE_WAY_INTEGRATION.md) and [visual evidence](S05_SPECIAL_PASSAGES.md) distinguish movement from artwork. No drawing edits, duplicate dispatch, S108 door changes or marker-based access. [Passable faces](S05_PASSABLE_FACE_REVIEW.md) and [priority review](S05_PRIORITY_PASSAGES.md) retain their historical findings.

For #111, #118, #121 and #125, use this checkpoint and disposition. The S05 evidence archive remains the reference for any future historical disk study. Full ST reload is unverified and outside the accepted adaptation.
