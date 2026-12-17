# F05 Arena duplicates, December 15

Closed December 17, 2026. The player accepted S93 and S101 in PR #175. The [final sprint review](SPRINT_REVIEW_2026-12-10.md) supersedes earlier status notes.

The player authorized investigation of all five and commitment where complete delivery fits by December 16. S05 supplied the [occurrences](s05/identity-inventory.csv). [Kroah's map remarks](../assets/documentation/kroah-city-st-v2/world.html) explicitly describe all five as inaccessible. Compare [ARX labels](S05_LOCATION_COMPARISON.md), [candidate cells](s05/candidate-st-cells.csv), [category dispatch](S05_CATEGORY_DISPATCH.md) and [service indices](S05_SERVICE_IDENTITIES.md). Coordinates start in the northwest. Keep every accessible namesake separate.

## Investigated first and held

| Story | Duplicate and former identity | Candidate approaches from outside the footprint |
| --- | --- | --- |
| S84 #118 | One Way Soothers, marker 53, raw 69, (25,13). Armstrong Builders | (25,14) north 5 |
| S87 #121 | Alpha Omega Healers, marker 54, raw 70, (26,16–17). Apollo Trainers | (25,17) east 3 |
| S91 #125 | Light Wizards' Guild, marker 57, raw 73, five cells around (22,16). Davids Weapons Trainers | (20,16) east 3, (24,16) west 3, (21,17) east 5 |

ARX uses the former businesses. Kroah describes Palace closures and scenario replacements. All eight cells are type 6. The [module 13 switch](S05_SPECIAL_PASSAGES.md) sends these markers to the default $0102 request $0401 if invoked. This proves neither an actual event nor a closure message. The current route search reaches no adjacent cell for any of the three. A fabricated interior start cannot establish playable entry. Keep all three in Backlog pending Arena access and return evidence with S77/S111. No healer or guild activation.

## Committed for player verification

S93 #127 covers (23–25,20) and (25,19), raw 79. Kroah identifies the inaccessible Green Wizards' Academy replacing Power Wizards Institute (Stamina). ARX calls it Paladins Guild. Candidate marker 58, type 8, would select module 15 index 3 by subtracting 55, also used by the separate western academy (raw 80). The concealed approach from (26,19) west uses 5 and has no route from spawn.

S101 #135 covers (32,7–8), raw 86. Kroah identifies the inaccessible Physicians' Guild replacing Mercenary Guild (Strength), the name ARX retained. Marker 65, type 8, would select module 15 index 10, also used at (5,49), raw 88. The unreachable approach (32,9) north retains current 32 versus candidate 3 per the [disposition ledger](s05/review-dispositions.csv). Recheck both guilds if Arena access changes.

For each story the supported outcome is no service. Every reachable adjacent approach has wall 13 in both maps. No guild event, transaction, reward or effect occurs. Preserve valid positions including existing interior coordinates on reload, with no geometry or schema migration. The generic feedback below is current remake behavior. Exact historical text and original interior serialization remain unknown. No guild economy or new scenario behavior is needed.

Both stories fit because existing behavior passed before commitment. Allow 5–10 minutes per story for player checks, one shared correction and retest session, and reserve December 16 for acceptance, publication and sprint review. Reassess if a route or persistence defect emerges. Both stories passed player acceptance on December 17.

## Player checks

From the repository run `.\tools\start_f05_duplicates.cmd 1` and choose **Load Journey**. Close the game between checkpoints. Substitute each number below. Each starts at a wall after walking from the Floating Gate. Number 0 retains the last isolated save. Normal saves are separate.

| Story | Checkpoint numbers in order | Positions and facing | Steps from spawn |
| --- | --- | --- | --- |
| S93 | 1, 2, 3 | (23,21), (24,21), (25,21) north | 27, 26, 25 |
| S101 | 4, 5, 6 | (32,6) south, (31,7) east, (31,8) east | 33, 35, 36 |

Press E, then Up. Expect “No mechanism here is ready to use.” then “Stone blocks your way.” Stay outside with no service, charge or reward. At least once per story press F5, turn, press F9 and repeat. Confirm position, facing and possessions return. Ordinary unpaused time continues.

Automated reproduction uses the bundled Godot console with `--headless --path . --script tools/check_duplicate_access.gd` and isolated APPDATA. Without checkpoint arguments it checks 14 footprint cells and all adjacent directions, walks all six routes, repeats interaction and movement across saves, compares complete snapshots and round-trips all six guild interior coordinates. Passed December 15.
