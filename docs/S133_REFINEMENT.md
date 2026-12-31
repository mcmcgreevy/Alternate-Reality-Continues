# S133 refinement · December 31, 2026

[Issue 182](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/182) remains uncommitted at 8 points. This pilot covers NW-origin y=8 only, against the S128 branch at 0d76224. Recheck the inputs after merge before reusing the [256-key ledger](S133_ROW8.csv). No geometry, access, save or historical ledger edits. No sprint credit.

## Evidence

The [review](../tools/review_s133_row8.py) uses the pinned [Kroah ST v2.0 map](../assets/documentation/kroah-city-st-v2/Map.png), S137 reference patterns and the [S05 sampling convention](S05_COLONNADE_IMAGE_REVIEW.md). Each boundary cites its pixel origin and a SHA-256 prefix over the 30 samples. Eight of 23 signatures needed separate inspection. Each direction retains its own codes, reverse, previous status, interpretation, limit, player impact, next check and owner.

| Outcome | Directions | Basis |
| --- | ---: | --- |
| Visible match | 228 | 169 uninterrupted grids or fills and 59 continuous pale dividers. No traversal claim. |
| Image unresolved | 23 | Door and service symbols, asymmetric pairs, and colonnade artwork. |
| Discrepancy | 3 | (5,8) E and (25,8) W retain 38 versus 4. (6,8) E retains 3 versus 4. These are directed access differences, not findings of map error. |
| Outside supported interpretation | 2 | West at x=0 and east at x=63 have no exterior neighbor. |

Twelve source codes differ. Alongside the three discrepancies, three service encodings, five 13/14 artwork differences and the reverse fixture (6,8) W remain image unresolved. The latter's 3/4 difference leads back toward the street. Its opposite is the accepted exterior refusal. See [S127](S127_ARENA.md) and [S128](S128_ARENA.md). Do not use a shared strip to override either decision. In particular (24,8) E and (25,8) W have identical pixels but different candidate codes.

The [independent check](../tools/check_s133_row8.py) reads GDI+ pixels separately from the PNG scanline decoder and extracts directional nibbles from the pinned module 05 block. All 256 keys passed, including 126 same-row directions, 128 adjacent-row directions and both limits. No current row drift. Seven of 144 prior reviews overlap this row. Combined with [S137](S137_REVIEW.md), the provisional union is 2,441 reviewed faces across 673 cells, leaving 13,943 placeholders. Do not count the pilot twice. The full band would yield 4,197 reviewed faces if no other band lands first.

## Remaining work and capacity

The written pilot report and count recheck were complete at 13:37:55 Eastern, 4m06s after the first timed check. This is elapsed time, not a time sheet for the sprint.

| Source row | Exceptions | Code differences | Prior reviews |
| --- | ---: | ---: | ---: |
| 8 pilot | 28 | 12 | 7 |
| 9 | 24 | 9 | 6 |
| 10 | 29 | 8 | 6 |
| 11 | 37 | 2 | 1 |
| 12 | 44 | 10 | 6 |
| 13 | 42 | 15 | 9 |
| 14 | 25 | 6 | 4 |
| 15 | 16 | 6 | 4 |
| Remaining | 217 | 56 | 36 |

The first timed workspace check was at 13:33:49 Eastern. Independent verification finished at 13:37:09, 3m20s elapsed including setup and automation. This measures one assisted pass. It excludes final reporting, player review and publication. The previous allowance was 113 minutes for row 8 (228 ordinary at 15s and 28 exceptions at 2m). Reuse of S137 and grouped strip inspection account for much of the difference.

Budget 2–4 hours for 1,792 more directions, including unseen signatures, owner lookups, row-specific rules and integration of the pilot. This allows roughly 17–34 minutes per row. Reforecast after row 9 and before the denser rows 12–13. Retain 2h independent full-band checks, 1h player evidence review, 3h corrections, documentation and publication. Total 8–10h delivery plus 8h protected reserve. Plan against 18h remaining and a January 4 or 5 review slot. If less is available, defer the full commitment. Preserve the original 22h estimate in planning history.

Reproduce from the repository root on Windows with the archived candidate module present.

```powershell
python -B tools/review_s133_row8.py
python -B tools/check_s133_row8.py
```
