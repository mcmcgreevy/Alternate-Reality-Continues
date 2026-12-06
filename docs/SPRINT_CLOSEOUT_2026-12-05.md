# Character creation sprint closeout

Completed December 5, 2026. Planned window December 4–10; work began early December 3. The committed goal, creating and safely resuming a source-grounded new character, is achieved.

| Outcome | Completion evidence |
| --- | --- |
| S07 / F07 character creation | Title New/Load, name entry, independent portal rolls and atomic initialization at the Floating Gate. User reports all isolated tests passed. [F07 acceptance](F07_ACCEPTANCE_REVIEW.md), [creation contract](S07_CREATION.md). |
| Always-hidden Speed | Final December 5 user correction implemented: no player stat view reveals SPD, including F7 and legacy revealed saves. Values, effects and save compatibility remain intact. |
| F08 bounded shared-stat acceptance | Base/effective/displayed precision, modifier channels, hidden stats and bounded effect ownership/removal are reconciled. [F08 acceptance](F08_ACCEPTANCE_REVIEW.md). |

Integrated through [PR #153](https://github.com/mcmcgreevy/Alternate-Reality-Continues/pull/153), merge `2217b64d6266cbaba74937d91585ff68d8bd2b2d`. S07 #40, F07 #14 and F08 #15 are closed; their Project Status is Done. Unrelated pending S113 planning and the prior sprint-review draft were preserved outside this integration.

## Verification

- 93 creation checks cover exact injected sums, initialization, independent RNG, cancellation/load safety, old-save byte preservation, and actual travel from Floating Gate through tavern/Dungeon/City.
- 266 focused checks pass after the final Speed correction, repeated successfully from a clean archive of committed head `8a9d408`: 111 stat, eight HUD, ten effect-scene, 93 creation and 44 movement checks.
- Before that presentation correction, all 25 headless suites and real OpenGL creation/Dungeon rendering checks passed. Title/name/portal/play screens were visually inspected; the user accepted the isolated player tests.
- Six newly included reference documents/images have verified catalog hashes. `git diff --check` passes. Clean Godot import completed with an editor-settings safe-save warning; runtime checks passed without a gameplay assertion failure.
- An audio regression test's fixed frame deadline failed under scheduling delays. It now compares playback progression to measured elapsed time; production music code and approved audio assets are unchanged.

No normal player save was read, moved or overwritten for validation. The isolated launcher retains its existing test save and supports a process-only PowerShell script-policy override; persistent machine policy is unchanged.

## Added stretch goal after original closeout

The user subsequently added a bounded five-door S112 implementation/playtest to this sprint. [Stretch delivery record](S112_STRETCH_ACCEPTANCE.md) records acceptance and integration in PR #154 on December 6. [Final sprint review](SPRINT_REVIEW_2026-12-06.md) closes the added work. This document records completion of the original goal, not completion of the added stretch work.

## Boundaries and follow-up

Exact historical cold-start clearing, RNG timing/correlation and fractional camera placement remain qualified in [ST creation research](S07_ST_CREATION_RESEARCH.md). Approved neutral starting needs/modifiers, modern input/cadence and centered placement are labeled adaptations. No claim of full metabolism fidelity, historical portal-art reconstruction or opening cinematics is made.

Optional S112 door research was not needed for the achieved goal and is not claimed delivered. S109–S112, F09 metabolism, location services, weather, equipment, combat and F26 opening media retain their own backlog scope. Choose/refine the next bounded outcome before starting a new implementation sprint.
