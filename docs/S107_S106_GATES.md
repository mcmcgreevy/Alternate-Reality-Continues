# S107 and S106 gate research

December 15, 2026. Both stories meet the research readiness gate under F05. S05 supplied the inventory and S108 supplied an executable crossing check. Each location now has a directly tested name, access in each direction, a category binding and a disposition for interaction and persistence. The shared probe passed before commitment. With 64% weekly usage reported, allow one evidence and documentation session today and reserve December 16 for review, corrections, publication and sprint review. No player-facing change requires playtesting. The user accepted both research findings on December 15 and authorized publication through PR #174.

## S107 Floating Gate

At (35,36), module 05 offset $5930 contains 03 00 2D 00. Marker 45 selects record $8536, with Floating Gate text at $853D. This corroborates the [creation coordinates](S07_ST_CREATION_RESEARCH.md) independently of the ARX label (raw 61). Each neighbor permits incoming crossing with code 0. North exit uses 3 and the other exits use 0. All eight local checks cross. Preserve the arrival position and directional distinction. A north door face alone provides no evidence for linking opposite opening states.

## S106 Acrinimiril's Gate

At (31,27), offset $5020 contains 5D DD 2C 00. Marker 44 selects record $851A with Acrinimiril's Gate text at $8521 (current raw 60). Only the east neighbor (32,27) provides access. Westward entry from there and eastward return use 5. The other six checks use 13 and block. Preserve this approach. No evidence justifies opening the other sides.

## Reproduction and scope

Use the [cataloged ST candidate](S05_ST_MAP_DATA.md) with the existing S108 dependencies. From the repository run the following in PowerShell.

```powershell
$env:PYTHONPATH='tools/reference/s29-python'
python -B tools/probe_city_gates.py
```

[The probe](../tools/probe_city_gates.py) verifies both module hashes. Module 05 reads the marker at A5−$253E, doubles it and adds the selected word to table base $7FDE. The probe executes $024E–$025D and the arrival lookup $10B2–$10C1 independently for both markers, stopping before the resident call. Each resulting record contains its name after seven control bytes. It also feeds the appropriate source nibble for each direction into the S108 $1058 crossing routine. These tests cover local eligibility, not rendering or a continuous original-game session.

Both cells use type 0. The [dispatch trace](S05_CATEGORY_DISPATCH.md) binds them to City module 07, not the type 6 scenario handler. Both markers fall below 95 at $00A4, $0158 and $01F8 and in the additional comparisons at $02E2 and $034A. At $02E8 the lower path selects via $1830 and table $2DC4. At $0350 it falls through to another $1830 check. The initialization helper at $05E0 calls $02E2. These comparisons supply no gate-specific activation.

Kroah's [archived map](../assets/documentation/kroah-city-st-v2/Map.png) leaves both cells unnumbered. The names are confirmed for the candidate, whose exact equivalence to Kroah's disk is unproven. Neither lookup establishes a destination, trigger, return rule or the absence of every possible later event. Indirect callbacks and later continuations remain outside the trace.

For each gate, retain ordinary City interaction and current save coordinates, facing and door state. No portal implementation story, new save field or migration is warranted on this evidence. Revisit under F05 if a same-edition execution trace establishes an activation and its return behavior. Existing S109–S111 obligations remain open.
