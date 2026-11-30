# City foundations sprint closeout

Accepted November 30, 2026. Planned window November 30–December 6; work began early November 28. The committed sprint goal is achieved.

| Committed outcome | Completion evidence |
| --- | --- |
| S05 inventory and identity audit | All 67 legend entries, 73 canonical occurrences, 81 current components and 75 location owners reconciled. Accepted and merged in PR #148. [Acceptance](S05_ACCEPTANCE_REVIEW.md). |
| S108 three doorways and one wall | Exactly eight directed faces corrected, versioned save migration validated, and doors/walls/save/return/Dungeon playtests accepted. Shared persistent state for these three ordinary doors explicitly approved. Merged in PR #149. [Acceptance](S108_ACCEPTANCE_REVIEW.md). |
| S06 movement acceptance | Calibration and active-tile completion approved; frame-spanning Speed expiry corrected. All 24 headless suites and the real OpenGL distance test passed, including 44 new movement checks. User reports all focused playtests pass on build `3f5056c`. PR #151 records integration. [Acceptance](S06_ACCEPTANCE_REVIEW.md). |

F06's bounded feature acceptance is also satisfied: fractional camera/map movement, modifiers and frame rates are checked, tile calibration is documented as an approved remake choice, and tap/release behavior is accepted. This does not claim measured original-ST tile timing or completion of future equipment/weather/stat producers.

Existing scene shutdown resource-cleanup warnings remain documented; no gameplay assertion failed. No gameplay changes were made after the final accepted S06 build, only acceptance records. Player saves remain in their respective original and isolated test locations; none were moved or overwritten for closeout.

F05 remains open. S109–S111 retain the remaining face classification, visual and held-passage work. S112 retains broader ordinary-door lifecycle and closing decisions; no closing policy is implied by this sprint. Optional F08 reconciliation and S07 refinement were not required for this goal and are not claimed complete.
