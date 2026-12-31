# S133 · City map rows 8–15

December 31, 2026 · [#182](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/182) · 8 points · Awaiting player evidence review

**Review decision requested.** Accept the classifications for 512 City cells and retain the existing access decisions. The [2,048-direction ledger](S133_FACES.csv) records evidence and follow-up owners. No map, door, service, gameplay or save changes are proposed. No runtime playtest is needed.

## Eight discrepancies to review

Coordinates start at the northwest corner. The code pair reads current → candidate. The reverse column gives the opposite candidate face independently.

| Source and direction | Codes | Reverse | Recommended disposition |
| --- | --- | --- | --- |
| (5,8) E | 38 → 4 | 4 | Keep the [S128](S128_ARENA.md) exterior message and barrier. |
| (6,8) E | 3 → 4 | 3 | Keep the inner door. A fixture here does not establish normal access. |
| (25,8) W | 38 → 4 | 13 | Keep the [S127](S127_ARENA.md) refusal. Both directions share the same strip, despite the opposite wall. |
| (26,9) E | 5 → 6 | 14 | Leave the concealed approach for [S131 #180](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/180). Compare the reverse artwork under #146. |
| (16,12) N | 3 → 4 | 3 | Retain the S128 inner fixture and conditional scenario evidence. |
| (16,12) E | 3 → 14 | 3 | Candidate blocks locally. Retain the current fixture door pending access review. |
| (16,12) W | 3 → 14 | 3 | Same outcome independently confirmed on the west face. |
| (16,13) N | 38 → 4 | 4 | Keep the S128 exterior message and barrier. |

Seven are Arena cases under [#111](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/111). None warrants new access from this audit. The other two Arena 3 → 4 differences, (6,8) W and (16,12) S, face back toward the street. Both remain image unresolved. Keep the directional distinction between a return and an inward approach.

## Why some faces remain unresolved

- **Same symbol, different doors.** In [Kroah's map](../assets/documentation/kroah-city-st-v2/Map.png), (26,12) S at pixel (416,208) and (25,13) S at (400,224) share strip hash `fabdd72ac0`. The first has code 3 and the second 5 in both datasets. The mark cannot establish visibility or activation. #118 owns the One Way Soothers duplicate at (25,13), including its reverse at (25,14) N.
- **Same strip, different sides.** At (26,9) E and (27,9) W, pixel (432,144), strip `19ff823edd` spans candidate 6 and 14. A single image cannot prove two-way passage. The different codes 14 and 0 at (26,9) S and (26,10) N also remain separate.
- **Band boundary.** (22,15) S has the centered mark and code 5. Its opposite belongs to S134. #125 retains the Light Wizards' Guild duplicate investigation, including (21,16). No inference of service access.

The **68 raw differences** comprise 48 structural variants, ten service entries and ten passage differences. Structural variants and service encodings stay unresolved, as do the two street returns above. The eight other passage differences are flagged for review. The 245 exceptions also include equal-code doors, unequal opposites and map limits. Equal numbers alone never verify an image.

The five tavern entry codes in this band do not lead to the implemented Tail of the Dog. The final ledger clarifies this label, including two row 8 entries. No pilot classification changed.

## Coverage

| Source row | Visible match | Image unresolved | Discrepancy | Outside | Prior reviews revisited |
| --- | ---: | ---: | ---: | ---: | ---: |
| 8 | 228 | 23 | 3 | 2 | 7 |
| 9 | 232 | 21 | 1 | 2 | 6 |
| 10 | 227 | 27 | 0 | 2 | 6 |
| 11 | 219 | 35 | 0 | 2 | 1 |
| 12 | 212 | 39 | 3 | 2 | 6 |
| 13 | 214 | 39 | 1 | 2 | 9 |
| 14 | 231 | 23 | 0 | 2 | 4 |
| 15 | 240 | 14 | 0 | 2 | 4 |
| **Total** | **1,803** | **221** | **8** | **16** | **43** |

Visible matches cover 1,258 continuing grids or fills and 545 pale dividers. They establish visible geometry only. The 1,904 internal directions form 952 pairs. Another 128 use adjacent-band reverse evidence without taking ownership. Sixteen limits lack exterior neighbors.

The original 16,384 directions across 4,096 cells comprised 16,240 placeholders and 144 prior reviews. [S137](S137_REVIEW.md) replaced 2,048 placeholders. S133 replaces 2,005 more and revisits 43 prior keys. The combined ledger covers **4,197 distinct directions across 1,096 cells**. Of these, 3,673 match visible geometry, 483 are image unresolved, nine are discrepancies and 32 are outside supported interpretation. **12,187 placeholders remain.** The [row 8 pilot](S133_REFINEMENT.md) is included exactly once.

## Reproduction and handoff

Run from the project root on Windows with the archived candidate module available.

```powershell
python -B tools/review_s133.py
python -B tools/check_s133_row8.py --band
```

The [generator](../tools/review_s133.py) checks the pilot against main 1a15db9 inputs, samples the [canonical strips](S05_COLONNADE_IMAGE_REVIEW.md) with a PNG scanline decoder and retains per-face origin, signature, previous status, both code pairs, image interpretation, limitation, impact, next check and owner. [Independent verification](../tools/check_s133_row8.py) reads GDI+ pixels and pinned [module 05 map bytes](S05_ST_MAP_DATA.md), checks each reverse including rows 7 and 16, and verifies unique keys and cumulative totals. All checks passed. The only historical map deltas are the eight S108 directions outside this band.

Preserve the [S05 handoff](S05_REVIEW_HANDOFF.md) and [directional pairs](S05_DIRECTIONAL_PAIR_REVIEW.md). Use the CSV as a separate overlay keyed by source x, y and direction. Refer visual questions to #146, service evidence to the listed identity owners and unassigned directional questions to #12. No original executable behavior was inferred solely from the raster.
