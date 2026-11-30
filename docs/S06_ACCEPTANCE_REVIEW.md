# S06 movement implementation and acceptance

## Final acceptance — November 30, 2026

The user reports all tests pass for build `3f5056c`. The focused movement playtest is accepted, completing S06 acceptance alongside the approved calibration and automated evidence. Earlier pending statements below are historical and superseded. No gameplay changes follow this acceptance.

November 30, 2026. Baseline: accepted main `f837355` (S108). Work branch: `codex/s06-movement-acceptance`. Calibration/control decision accepted; automated checks and final focused player acceptance are recorded below. S06 is not complete until the new timing correction's handoff is accepted.

## Source and approved calibration

Unchanged Kroah ST City v2.0 `characterStats.txt`, Walking Speed, specifies the effective-Speed walking formula `((effective speed + 5) / 6) * 2`, maximum 36, with initial rate 6 at Speed 13. `world.txt`, Time Span, specifies 15x ordinary time. These are the historical rules; their raw HTML and provenance remain archived.

The existing candidate movement analysis uses 36-unit coordinate subdivisions, but neither that local arithmetic nor the drawing projection establishes real elapsed time per tile. No verified original-ST tiles-per-second measurement is claimed. The user explicitly chose **keep the current pace and tile completion** on November 30 after the distinction was presented.

Approved remake calibration: six walking units per tile; starting Speed 13 takes approximately one real second per tile. A released key finishes its current tile without starting another. Hold/classic choice, quarter turns, live map and focus/overview pause remain. The same calibration applies in City and Dungeon under the approved shared-mechanics policy, not as a claim about an unreleased ST Dungeon.

| Effective Speed | Walking rate | Real seconds per tile | Game minutes per tile |
| --- | --- | --- | --- |
| 0 | 0 | No motion | Clock can continue |
| 7 | 4 | 1.5 | 0.375 |
| 12 | 4 | 1.5 | 0.375 |
| 13 | 6 | 1.0 | 0.25 |
| 18 | 6 | 1.0 | 0.25 |
| 19 | 8 | 0.75 | 0.1875 |
| 25 | 10 | 0.6 | 0.15 |

The +5 Physical Speed effect at starting Speed 13 therefore does not cross a walking-rate threshold. Testing expiry at base 12.75 instead exercises a real change from rate 6 to 4; fractional bases are retained, while effective Speed uses the documented truncation behavior.

## Defect found and corrected

The previous scene advanced effects for the full frame, then moved using the final Speed for that entire frame. If a bonus expired during the frame, this incorrectly discarded some faster pre-expiry movement. New equal-elapsed checks failed at 30/60 FPS and on a delayed frame.

`OriginalWorld.advance_movement_clock()` now advances the clock/effects once and integrates walking units across the ordered timer-action timestamps. It uses the clock conversion remainder to locate each action within the real frame. The supported timer actions affect Speed bonus; the trace supplies each post-action value. Future action types require an explicit extension of this integration contract.

The scene passes that distance to the current stride. It still commits at most one cell per frame and discards travel beyond that arrival, preventing a delayed frame from jumping through cells or events. All elapsed simulation time is retained. If a stride completed before a later expiry reduces Speed to zero, its arrival is retained; a new stride cannot start at zero. An unfinished stride freezes at its actual position until movement is possible again.

No save format, map, door rule, movement calibration or effect-duration change is introduced. Direct model actions still use their existing nominal tile-duration contract; the frame integration fixes the interactive path.

## Acceptance coverage

- New `test_movement_acceptance.gd`: equal-elapsed 30/60/144 FPS half-tile/camera checks, released single-tile completion within one frame, exact clock accounting within one game microsecond, fractional bases and thresholds, cap/penalties/zero, expiry during travel and a delayed frame, expiry to zero before/after arrival, pause/resume, mid-stride turn/interact/load refusal, and no held-input replay after F9.
- Existing `test_hold_movement.gd`: hold/classic preference, releases/autorepeat, live map, focus/overview pause, direct-action time costs, wall blocking and automatic Dungeon transitions cancelling repeat.
- Existing original-route, Dungeon and S108 geometry suites: directional passages, tavern/entrance handling, City/Dungeon routes and accepted shared ordinary doors.
- Existing clock, stats, effect and persistence suites: integer clock/rate formulas, exact timed effect expiry, current saves, supported legacy migration and failed-write protection.

Frame scheduling boundary: arrival occurs on a frame boundary, allowing up to one frame of quantization; held movement starts the next stride without consuming excess elapsed travel in that frame. Identical frame counts are not a promise of identical multi-tile distance under stalls. The clock always receives the full valid elapsed interval. Zero Speed does not stop the clock. Paused real time is not banked for later movement or effects.

## Player evidence and remaining handoff

The prior user playtests accepted improved movement and prompt stopping, then the integrated S108 routes/save/return. Those observations are preserved, not relabeled as tests of every new edge case. The November 30 decision explicitly accepts current pace and tile completion as remake behavior.

A short [S06 focused playtest](S06_PLAYTEST.md) checks the interactive build after this timing correction. Automated checks cover exact frame rates and expiry arithmetic; no manual frame-rate measurement is required. S06/F06 and the sprint remain open until the focused handoff is accepted.

## Verification result — November 30

All 24 headless suites pass, including 44 new S06 checks. The separate real OpenGL Dungeon distance test also passes. Tests used isolated `tools/appdata`, not player saves. Existing scene shutdown resource-cleanup warnings remain; no gameplay assertion failed. Final focused player test is pending; no merge or feature closure.
