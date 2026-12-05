# S07 creation implementation and playtest

Implemented December 3, 2026. On December 5 the user reported all playtests passed, with one correction: SPD must always stay hidden. That correction passed focused regression verification. Accepted and merged December 5 in PR #153 (2217b64); S07 and F07 are Done. See [sprint closeout](SPRINT_CLOSEOUT_2026-12-05.md).

## Approved contract

User approved proceeding with the bounded proposal after correcting arrival to the Floating Gate. New journeys start at internal (35,36), facing north; Tail of the Dog/Grimthorn remains available by visiting the tavern. Existing journeys retain their location on load.

Canonical roll formulas and supplies follow Kroah ST v2.0. [Candidate executable research](S07_ST_CREATION_RESEARCH.md) supports HP=max HP, required experience 200, Stealth 22 and rate bytes corresponding to 0.5. Zero starting needs/modifiers/fatigue are the approved clean-start adaptation; unsupported derived secondary quantities remain absent. Rates are represented but do not replace S09's future metabolism simulation. Current simplified metabolism remains explicitly unreconciled.

Source heading zero is consistent with north: module 05 table `$19de` selects Y (`$1834`) for heading 0 and `$1a02` gives forward delta -1, matching the imported south-positive grid. Complete original startup clearing remains qualified. The remake explicitly initializes north and uses the tile center, rather than reconstructing the original partial Y=12/36 position. This is an implementation placement choice, not a claim of exact original camera placement.

Names contain 1–31 characters after trimming. Return advances to rolling; Space or Up commits the currently readable values. Escape cancels. Independent lanes change every half real second, staggered at 1/16-second intervals. Large-frame excess is dropped for animation; focus loss pauses rolls. This cadence, safe name entry without repetition, readable-value selection and keyboard alias are approved remake behavior, not hardware-timed emulation.

## Ownership and safety

- `character_creation.gd` owns only the detached draft and dedicated RNG. Exact 24-draw injection is available for reproducible checks.
- `new_journey.gd` constructs a fresh world, clears prototype equipment, installs source values and supplies, binds a fresh empty effect runtime, and validates the complete version-9 snapshot before returning it.
- `main.gd` starts at a title with New/Load. F2 opens that menu during a journey when stationary. The current world and clock stay paused while the menu/draft is open; failed load and cancellation retain them. Confirmation swaps one world reference without replaying acceptance keys as movement.
- The preview has its own world and doorway state. It cannot mutate the continuing world or its Dungeon random generator.
- Creation never writes a save. F5 remains the explicit save/overwrite action. F9 and title Load use the existing validator and do not reroll or regrant supplies. Save format remains version 9, and existing migration behavior is unchanged.
- Existing scene regression fixtures explicitly opt out of the new title with `start_at_title = false`; creation tests exercise the actual title, keyboard, acceptance, cancellation and load paths.

## Isolated player test

From the repository directory, run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\tools\start_s07_playtest.ps1"
```

The command uses a process-only script-policy override; it does not change persistent PowerShell policy. The launcher redirects Godot's user data into ignored `tools/appdata-s07-playtest/`, then starts the game. It prepares a saved traveller named **Before the gate**, with seven food packets, five water flasks and an active Speed effect. It never replaces an existing isolated test save. Your normal game save is outside this directory.

1. At the title, press **L**. Confirm Before the gate loads at the tavern with food 7/water 5 and hidden SPD.
2. Press **F2**, **N**, enter a name, then **Return**. Check seven upper values, separate copper and no SPD. Press **Escape**. Your old traveller and supplies should return unchanged.
3. Repeat creation; choose a name you want to keep. Press **Space** or **Up** at the portal. Confirm arrival at the Floating Gate in the City Square, six rolled attributes, rolled HP, three food/water, and no sword/bread. The acceptance key should not also move you.
4. Before saving, press **F9**. Before the gate should return: creating alone did not overwrite it.
5. Create again, then **F5**. Restart using the same launcher and press **L**. Confirm name, stats, wealth and supplies are unchanged. No supplies should be added by repeated loading.
6. Visit Tail of the Dog and check Grimthorn/music/menu. Exercise movement and City/Dungeon travel. SPD always stays hidden, including after **F7** and save/load; the underlying Speed effect still works.

Review the portal cadence, readability and new/load/cancel flow. Report any problem before acceptance. Opening cinematic assets, full historical portal art, full metabolism and other stat-producing systems remain with their existing stories.

## Automated evidence

`tests/test_character_creation.gd`: 93 checks, including exact zero/max/mixed draws; invalid draft/name rejection; world initialization; full save round trips; equivalent animation frame partitions; failed-load atomicity; cancellation at title/name/portal; pause/focus behavior; no RNG/effect leakage; acceptance without reroll/movement; preview-state isolation; protection of existing save bytes; and actual travel from the Floating Gate through the tavern, into the Dungeon and back without character reinitialization.

The graphical `-- --capture` option captures title, 31-character name, portal and new-journey screens under ignored `tools/reference/s07-*.png`. Regression and final visual results are recorded in the sprint document.
