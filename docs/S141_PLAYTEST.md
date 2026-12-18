# S141 Green Boar playtest

December 18, 2026. Player playtest passed and S141 was accepted at ec255dc on December 18. [Story #190](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/190) implements the [accepted lodging contract](S140_LODGING.md) at the [S137 approach](S137_REVIEW.md).

## Player check

1. Run [Play-S141.cmd](../Play-S141.cmd), choose 1 and press F9 at the title. This replaces only the isolated S141 checkpoint. Choose 0 on subsequent launches to keep your test save.
2. Tap W once and wait for the stride to finish. Tap A to face south at 21N 10E. Press E for Green Boar Inn. You start with 10/30 HP and two silver (20 copper). Time pauses at the counter.
3. Leave Bed without bath and 2 hours selected. Enter reviews the quote. Press N to decline. Check that the wallet, clock and HP have not changed. Optionally check that changing the hours leaves the price unchanged and the 30-copper room refuses payment.
4. Return to the two-hour bed at 20 copper. Press Enter then Y. Expect one restful hour, 16/30 HP, zero coins and two hours elapsed across midnight. The clock runs again outside the menu.
5. Press F5, then F9. Confirm the same position, facing, money and health, with no extra stay. Report any mismatch or confusing interaction.

## Delivery limits and checks

The pilot uses a street counter, a remake interface choice. No door or footprint is opened. Only this approach offers lodging. S33 owns final location acceptance and S142 owns jobs. S116 owns fatigue storage and penalties. A sleep record supplies elapsed hour, timestamp, restful flag, requested reduction and actual healing. No fatigue reduction is displayed as applied.

Godot 4.5.1 ran [3,002 checks](../tests/test_s141.gd) with zero failures, including all 70 room and factor combinations at one and twelve hours, capped draws across every threshold, full payment and refusal, interrupted rollback after simulated recovery, shared RNG order, effect expiry, split intervals, exact clock limit and keyboard controls. Version 9 migrated through lodging to version 10 and reloaded. No schema migration was added. Existing S115 tests cover versions 3 through 10.

The isolated checkpoint was loaded with the real renderer. A keyboard walk, decline and purchase gave one restful hour, 16 HP and 01:30 from 23:30. Current regression suites passed including the Dungeon distance check with a graphical backend. The historical S125 audit fails against the current loader as documented in [S115](S115_ACCEPTANCE.md). Several scene tests and the temporary renderer harness emitted Godot resource cleanup diagnostics at exit. No acceptance claim is based on that historical audit.

Reproduce from the repository root with a separate APPDATA test directory and the bundled Godot console executable using `--headless --path . --script tests/test_s141.gd`. The player launcher uses tools/appdata-s141-playtest and never reads the regular journey.
