# S134 · City map rows 16–23

December 31, 2026 · [#183](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/183) · 8 points · Awaiting player evidence review

**Recommendation.** Accept the [2,048 classifications](S134_FACES.csv) and keep the current map and access rules. Five passage differences need follow-up under existing stories. This audit establishes no new entrance, service or movement rule. No gameplay playtest is required.

## Five passage differences

Coordinates start at the northwest corner. Each row compares the current code with the candidate ST code for the named direction. The reverse column shows the independently read opposite side.

| Source | Current → candidate | Reverse current → candidate | Evidence and next decision |
| --- | --- | --- | --- |
| (17,16) E | 5 → 6 | 5 → 5 | Concealed approach to marker 56/type 8. [S131 #180](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/180) and #123 should check opening and return separately. |
| (59,16) S | 37 → 6 | 13 → 13 | The Palace approach is blocked in the current map. Candidate marker 47/type 6 requires a scenario trace and return check under #178 and #112. |
| (52,22) E | 38 → 4 | 3 → 4 | The gate leads to marker 48/type 0 in the candidate. Keep this distinct from the Palace request. Check City dispatch under #178 and #113. |
| (53,22) E | 3 → 4 | 3 → 3 | Check eastward exit and reverse examination independently under #178. |
| (53,22) W | 3 → 4 | 38 → 4 | The reverse is the blocked exterior approach. Preserve the asymmetry pending #178. |

[S129 #178](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/178) owns all four Palace and gate cases. The [special passage review](S05_SPECIAL_PASSAGES.md) and [category bindings](S05_CATEGORY_DISPATCH.md) explain why the gate and Palace need different evidence. The Arena message approved for S127 and S128 does not extend to these cases.

## Reading the evidence

- **One line, two directions.** (55,19) E and (56,19) W share a partial pale divider at pixel (896,304), signature `77b38beb14`. Both datasets give 13 east and 0 west. The strip cannot verify a one-way passage. #112 owns the location check.
- **Across the band boundary.** (22,16) N and the [S133](S133_REVIEW.md) face (22,15) S share the centered mark at (352,256). The same symbol appears at the two shop approaches (20,21) N and (21,21) N. Keep the Light Wizards' Guild duplicate under #125 and the marker 29 shop checks under #96. The symbol alone cannot prove service access.
- **Raw code differences.** Of 34 differences, 27 involve structural code 14 and two encode shop entries as 27 versus 3. These 29 remain image unresolved. The five passage cases above are flagged separately. Visual follow-up belongs to #146. The ledger routes location questions to their existing owners and unassigned passage questions to #12.

## Coverage

| Row | Visible match | Image unresolved | Discrepancy | Outside | Prior reviews revisited |
| --- | ---: | ---: | ---: | ---: | ---: |
| 16 | 220 | 32 | 2 | 2 | 12 |
| 17 | 222 | 32 | 0 | 2 | 2 |
| 18 | 233 | 21 | 0 | 2 | 3 |
| 19 | 234 | 20 | 0 | 2 | 3 |
| 20 | 227 | 27 | 0 | 2 | 2 |
| 21 | 224 | 30 | 0 | 2 | 2 |
| 22 | 232 | 19 | 3 | 2 | 4 |
| 23 | 219 | 35 | 0 | 2 | 2 |
| **Total** | **1,811** | **216** | **5** | **16** | **30** |

Visible matches cover 1,206 uninterrupted grid or fill strips and 605 continuous pale dividers. These counts describe geometry only. All 237 exceptions received separate directional records. The 512 source cells contribute 1,904 internal directions (952 pairs), 128 adjacent-band directions and 16 clipped map limits. Adjacent rows 15 and 24 supply opposite evidence without duplicate ownership.

The original 4,096 cells had 16,384 directions, including 144 prior reviews and 16,240 placeholders. S134 revisits 30 prior reviews and replaces 2,018 placeholders. Combined with [S137](S137_REVIEW.md) and S133, **6,215 distinct directions across 1,588 cells** have evidence. The union contains 5,484 visible matches, 669 image unresolved, 14 discrepancies and 48 outside. **10,169 placeholders remain.**

## Verification

The 64-direction planning sample spanned all eight rows, with 26 exceptions, six code differences and five prior reviews. Extraction and joins took about 10 ms after loading, excluding interpretation and verification. Sample keys count once. Five additional strip signatures were inspected beyond the S133 library.

Run from the root on Windows with the archived candidate module present.

```powershell
python -B tools/review_s134.py
python -B tools/check_s133_row8.py --s134
```

The [generator](../tools/review_s134.py) uses the [Kroah map](../assets/documentation/kroah-city-st-v2/Map.png), [strip convention](S05_COLONNADE_IMAGE_REVIEW.md), [directional pairs](S05_DIRECTIONAL_PAIR_REVIEW.md) and [S05 handoff](S05_REVIEW_HANDOFF.md). Read the CSV as a separate overlay keyed by x, y and direction. Each entry retains the historical code, prior status, current and candidate pair, strip origin and hash, limitation, player impact, next evidence and owner.

The [independent verifier](../tools/check_s133_row8.py) used GDI+ to check pixels independently of the scanline decoder, checked color categories, decoded [candidate map bytes](S05_ST_MAP_DATA.md), verified destination markers and checked the shared S133 edge. All passed on main 0a711ca inputs. The only historical map deltas were eight S108 changes outside this band. The row 8 pilot and S133 band checks also passed. No archived source, gameplay or save changes.
