# F07 creation acceptance

Reviewed December 5, 2026 against live issues #14 and #40. The user reports all isolated player tests passed. Their final correction, always-hidden SPD, is implemented and verified. Bounded F07/S07 acceptance is satisfied. Merged December 5 in PR #153 (2217b64); both issues are closed and Project Status is Done.

| Feature criterion | Delivered evidence |
| --- | --- |
| Extract creation rules and initial state | Kroah ST roll/supply contract, full production-field matrix, 21 original-code fragment probes, and explicit approved adaptations in [creation contract](S07_CREATION.md). |
| Valid ranges and deterministic fixtures | 93 creation checks include minimum, maximum and mixed injected draws; invalid values/names; commit without reroll; and a separate RNG from continuing Dungeon play. |
| Initialize dependent character fields | Fresh valid world at Floating Gate (35,36); HP/max HP, six primary rolls, hidden Speed, wealth, supplies, clock, flags, empty inventory/effects and neutral needs. Unsupported derived stats remain absent under the accepted bounded contract. |
| Protect old and new journeys | Atomic candidate replacement, cancellation, failed-load preservation, no automatic save overwrite, version-9 round trips, no duplicate supplies, and actual travel through tavern/Dungeon/City without reinitialization. |
| Keyboard flow and presentation | Title New/Load, name entry, independent portal values, Space/Up commit, Escape cancel. Long-name/title/portal/play screens visually inspected and user playtest accepted. |

The final Speed correction preserves arithmetic, effects, legacy reveal state and saved values; all player stat views keep it hidden. Its 266 focused checks pass across stats, HUD, effects, creation and movement. The complete pre-correction run passed 25 headless suites plus real OpenGL creation and Dungeon rendering checks.

This does not claim original hardware roll timing, a byte-identical cold startup, cinematic/credits reconstruction, full portal art, equipment systems, full metabolism or later stat-producing content. F26/S26/S113 retain opening media; F09 and other owners retain their systems. Grimthorn remains at Tail of the Dog, not the original arrival point. No new Dungeon-specific rules exception or save migration is introduced.
