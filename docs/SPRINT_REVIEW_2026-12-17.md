# Sprint 7 review · December 17–23, 2026

**Closed December 24 against the December 23 Eastern cutoff. Goal met.** All four stories were accepted and merged into main by December 21. Both player walkthroughs passed. No carryover, late completions or outstanding sprint blockers.

A weary traveler can now spend the last two silver coins on a bed at the Green Boar, wake stronger and reload without paying twice. The opening goal covered lodging rules and the surrounding map. The two additions connected that research to a playable stay.

[NotebookLM source](STAKEHOLDER_READOUT_2026-12-17.txt) · [Audio Overview instructions](NOTEBOOKLM_HOST_PROMPT_2026-12-17.txt)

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
| Dec 22 | 0 | 0 | 0 | 0 |
| Dec 23 | 0 | 0 | 0 | 0 |

The prior regular sprint delivered 26 by cutoff and 30 including late closeout. This sprint delivered three more points by cutoff. Two regular observations and a change in sizing practice provide limited forecasting evidence. Keep elapsed effort and review availability separate from points.

## Lessons and follow-up

- Keep the practice of testing the approach before committing a location. The map route alone missed a blocked entrance. Include opposite-side differences when forecasting map review.
- Track S33 final location acceptance, S142 jobs, S119 warmth and S120 burden separately. Some scene tests reported resource cleanup warnings at exit. No parent feature is being closed.
- Apply the same approach test when Arena research resumes. The December 23 planning decision deferred that work. No Arena behavior was approved or implemented here.
- GitHub showed all four stories Done at closeout. [Metrics](SCRUM_METRICS.md) count the planning and sizing changes separately from story delivery. The December 22–23 rows were reconciled at closeout.
