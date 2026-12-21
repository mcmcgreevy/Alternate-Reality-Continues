# Sprint 7 review · Wednesday, December 23

**Draft as of Monday, December 21.** Sprint window December 17–23, 2026, Eastern time. The original goal was met. The team established the lodging rules and reviewed every directed face in the City band containing the Green Boar approach. Two additions turned the research into a playable stay with persistent fatigue recovery. All four stories were accepted and merged into main. The sprint remains open until review.

## Meeting plan · 25 minutes

| Minutes | Topic | Outcome |
| --- | --- | --- |
| 0–3 | Confirm goal, cutoff and project status | Record any changes since Monday |
| 3–10 | Demonstrate the Green Boar stay | Verify the player-visible outcome and reload |
| 10–15 | Inspect the map evidence | Distinguish visible geometry from unresolved access |
| 15–19 | Review scope changes and delivery | Confirm points, open risks and follow-ups |
| 19–25 | Decide the next goal | Confirm holiday capacity, review slots and a smaller alternative |

## Demonstrate the result

Use [Play-S116.cmd](../Play-S116.cmd) on Windows with Godot 4.5.1. Option 1 replaces only the isolated S116 checkpoint. Use 0 to retain an existing test save. Press F9 at the title, tap W once, wait for the stride, then A and E. Review the two-hour bed with Enter. Decline with N and confirm no charge. Review again, press Y and check the changes. Save with F5 and reload with F9.

| Check | Before booking | After wake and reload |
| --- | --- | --- |
| Wallet | Two silver | Empty after one 20-copper payment |
| Fatigue and Strength | Weary, 13 | Rested, 15 |
| Health | 10/30 | 16/30 |
| Time and position | South at 21N 10E | Two hours elapsed, same cell and facing |

Ordinary outdoor time continues. For a short review, use the [accepted checkpoint](S116_PLAYTEST.md) and [lodging report](S141_PLAYTEST.md) instead. The pilot uses an exterior counter. Version 11 saves require the new loader. Keep older backups when switching builds.

## Evidence for acceptance

| Story | Points | Published | What to show |
| --- | ---: | --- | --- |
| S140 | 5 | Dec 17 · [#192](https://github.com/mcmcgreevy/Alternate-Reality-Continues/pull/192) | [70 tariffs](S140_LODGING.md), hourly draws, rollback and payment checks |
| S137 | 8 | Dec 17 · [#192](https://github.com/mcmcgreevy/Alternate-Reality-Continues/pull/192) | [512 cells and 2,048 directions](S137_REVIEW.md) with independent raster and module checks |
| S141 | 8 | Dec 18 · [#194](https://github.com/mcmcgreevy/Alternate-Reality-Continues/pull/194) | 3,002 checks, player purchase and reload |
| S116 | 8 | Dec 21 · [#195](https://github.com/mcmcgreevy/Alternate-Reality-Continues/pull/195) | 461 checks including 40 migration cases, player recovery and reload |

For the map discussion, filter the [ledger](S137_FACES.csv) to (9,43) south and (9,44) north. The same symbol served both directions. Actual approach testing and an explicit interface decision made the pilot possible. The 1,870 visible matches establish divider appearance only. Of the rest, 161 are unresolved, 16 are clipped and one is held at (34,46) west under #180. No geometry correction was made.

## Scope and delivery

Opening scope delivered **13/13**. Added scope delivered **16/16**. Removed 0. Total **29/29** published by Monday. The [ledger](SCRUM_STORY_POINTS.csv) and [sprint record](SPRINT_2026-12-17.md) retain the original estimates. S140 and S137 were sized after kickoff. S141 and S116 were sized before promotion.

| Date ET | Added | Removed | Newly Done | Remaining |
| --- | ---: | ---: | --- | ---: |
| Dec 17 | 0 | 0 | S140 + S137 (13) | 0 |
| Dec 18 | 16 | 0 | S141 (8) | 8 |
| Dec 19 | 0 | 0 | 0 | 8 |
| Dec 20 | 0 | 0 | 0 | 8 |
| Dec 21 | 0 | 0 | S116 (8) | 0 |
| Dec 22 | | | | |
| Dec 23 | | | | |

The prior regular sprint delivered 26 by cutoff and 30 including late closeout. Compare 29 with 26 only if Wednesday confirms the Monday total. Two regular observations and a change in sizing practice provide limited forecasting evidence. Keep elapsed effort and review availability separate from points.

## Discussion and closeout

- Keep the practice of testing the approach before committing a location. The map route alone missed a blocked entrance. Include opposite-side differences when forecasting map review.
- Track S33 final location acceptance, S142 jobs, S119 warmth and S120 burden separately. Some scene tests reported resource cleanup warnings at exit. No parent feature is being closed.
- Decide whether to pursue the [Arena boundary and street evidence](SPRINT_2026-12-24.md) if 38 hours are available, or take the smaller option. Two one-hour evidence reviews are available by December 29. Confirm dates. Approval to review fallback choices leaves the actual rules open.
- On Wednesday reconcile the final two days with GitHub, verify main and any reopened work, record blockers, goal outcome and final velocity in [metrics](SCRUM_METRICS.md), and capture feedback and owners. Record closeout only after the review.

**Review date, feedback, decisions and owners** — pending the meeting.
