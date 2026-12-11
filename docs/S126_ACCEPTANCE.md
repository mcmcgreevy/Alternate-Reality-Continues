# S126 — Single street-door acceptance

December 11, 2026. The user reported “Playtest passed,” then explicitly authorized merge and closure. [S126 #169](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/169) is accepted, merged and published in PR #170 (`92d57a3`), and closed/Done. No runtime changes followed acceptance. The sprint remains open by user direction.

Only (8,27) E / (9,27) W is added to the explicit shared-state mapping. Geometry revision 5 retains legitimate old face openings with OR. Map data, approached-face access, all ten prior shared pairs and S122 feedback remain unchanged. The proposed (26,12) pair failed incoming-access readiness and stays independent under F05, with no hidden topology fix.

Verification: 6 actual-route/access checks, 1,792 shared-door/legacy-migration checks, 446 repeated-feedback checks, 519 geometry/migration checks, 129 persistence checks and 44 movement checks passed (2,936 total), plus the original route/scene suite. The access suite actually walks both routes and checks that the held pair remains unchanged. Godot 4.5.1 used isolated `tools/appdata-s126-playtest` storage.

Real OpenGL rendering was inspected for six views: closed, open and crossed/reversed, starting on each side. The closed leaf blocks the view; both opened approaches show the passage with no reverse-side leaf. Reproduction script and images are development-only under `tools/reference/capture_s126.gd` and `s126-{8,9}-{0,1,2}.png`. The user subsequently accepted the playtest below.

## Five-to-ten-minute player test

From the project directory:

```powershell
powershell -ExecutionPolicy Bypass -File tools/start_s126_playtest.ps1 -Checkpoint 1
```

Choose **Load Journey**. Each numbered checkpoint replaces only the isolated S126 test save. Normal player saves are separate.

1. Checkpoint 1 begins at (8,27) facing east. Press E: door opens. Press E again: already-open feedback. Cross, turn around and return without opening the other face. Both sides should look open.
2. Press F5 to save and F9 to load. The doorway must still be open and passable in both directions. Repeated E must report already open.
3. Restart with `-Checkpoint 2` and repeat from (9,27), facing west.
4. Restart with `-Checkpoint 3`. This revision-4 fixture had only the reverse face open. After loading, both sides should already be open and passable; save/load once more.

Use `-Checkpoint 0` to resume the isolated save without replacement. Automated checks cover waiting and actual chapter round trips in addition to the short player test. Report any blocked return, mismatched appearance, incorrect feedback or save regression. After acceptance, allow fixes and integration/publication before December 16. The sprint remains open.
