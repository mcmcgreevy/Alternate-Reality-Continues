# S137 City map review, rows 40–47

December 17, 2026 · [#186](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/186) · Research accepted by the player December 17 at de74144

All 512 source cells and 2,048 directed faces are in the [review ledger](S137_FACES.csv). The map supports the ordinary visible geometry on 1,870 faces. **One raw discrepancy remains held** at (34,46) west. No change to geometry, doors, saves or location behavior is proposed.

| Result | Faces | What the evidence supports |
| --- | ---: | --- |
| Verified match | 1,139 | Street grid or colored fill continues without a pale divider. Both current sides use 0. |
| Verified match | 731 | Continuous pale divider. Both current sides use 13. |
| Image unresolved | 161 | 51 centered marks, 87 offset marks, 22 partial lines and the reverse of the held discrepancy. |
| Discrepancy | 1 | Current concealed 5 versus candidate 13. The continuous line does not settle examination. |
| Outside supported interpretation | 16 | Eight west and eight east strips are clipped. No outside neighbor exists. |

Verified match covers only the presence or absence of a visible divider. Side-specific rendering, service activation, traversal and original interactions remain unverified. In particular, the 2,039 equal raw values include ambiguous symbols. The nine unequal values comprise eight service encodings and the held west face.

## What to review

- **Green Boar.** (9,43) south has current 28 and candidate 3. (9,44) north has 3 in both. Both sample the same centered mark at pixel (144,704), hash `fabdd72ac0`. It also occurs at (22,41) south with 5 on both sides. The drawing cannot distinguish entry, return and concealment. A 33-step [map screen](../tools/check_s137.py) starting at (35,36) uses only source edges 0/3 and ends at (9,43) before the southward entrance. [S33 #67](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/67) must walk the route, examine the entrance and verify dispatch and return. The subsequent [S141 preflight](SPRINT_2026-12-17.md) walked this route in the headless model. Player testing remains outstanding.
- **Held wall.** (34,46) west and (33,46) east share the continuous line at (544,736), hash `f8e9813932`. The east face is 13 in both maps. The west face alone differs. [S131 #180](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/180) owns the west trace with east as a control. Keep both independent. The [earlier hold](S05_PRIORITY_PASSAGES.md) still applies.
- **Other directional cases.** At (0,40) south the 0 side shares a partial line with (0,41) north 13. At (18,40) east the 5 side shares an offset mark with (19,40) west 13. Trace each approach before assigning changes to F05 #12. S127–130 have no held keys here. S110 #146 owns appearance. At (4,46) south a 3 faces reverse 13 on the Alpha Omega perimeter. S86 should trace that possible exit separately from the marked service entrance.
- **Map limits.** At x=0 west, ten pixels are outside. At x=63 east, twenty are outside. The [movement check](../scripts/original_world.gd) requires a destination. Do not infer wraparound or invent an exterior strip.

## Service handoff

Each candidate entrance has nibble 3. Preserve the [service encoding](s05/service-entry-correspondence.csv) and [identity owner](s05/identity-inventory.csv). Six reverse approaches belong to this band. Rows 39 and 48 retain the other two. No scenario correction identified.

| Source | Current | Destination | Marker and service | Owner |
| --- | ---: | --- | --- | --- |
| 35,40 N | 27 | 35,39 | 25 Honest Trader | #92 |
| 32,41 N | 28 | 32,40 | 4 Midnight Inn | #71 |
| 32,42 E | 32 | 33,42 | 60 Dark Wizards' Guild | #129 |
| 4,43 S | 33 | 4,44 | 54 Alpha Omega Healers | #120 |
| 9,43 S | 28 | 9,44 | 0 Green Boar Inn | #67 |
| 32,43 S | 29 | 32,44 | 13 Black Devil Tavern | #80 |
| 55,46 N | 27 | 55,45 | 28 General Store | #95 |
| 25,47 S | 27 | 25,48 | 24 Smiley's Shop | #91 |

The runtime column describes the current source edge. Codes 3 and 5 use examination, 29 has a City tavern exception, and 27/28/32/33 are outside the ordinary movement and examination lists. Original dispatch remains a separate question. The [candidate movement threshold](S05_ST_MAP_DATA.md) of 7 in one routine cannot supply those interactions.

## Reproduction and coverage

Use the [source policy](SOURCE_BASELINE.md), Kroah [world map and remarks](../assets/documentation/kroah-city-st-v2/world.html#Map) and [unchanged raster](../assets/documentation/kroah-city-st-v2/Map.png). Each ledger boundary gives the left or upper endpoint in pixels from the northwest origin. Following [S05 sampling](S05_COLONNADE_IMAGE_REVIEW.md), read tangents 3 through 12, then perpendicular offsets −1, 0, +1 per tangent. Use increasing screen coordinates on both sides. Hash dot-separated uppercase ARGB or literal `outside` with SHA-256 and keep ten hex digits.

The [generator](../tools/review_s137.py) groups 33 reviewed signatures by visible mark. Examples include pale D0D0B0 on two full tracks for a divider and pink B07070 with gray 909090 for door-like marks. Checks compare the two sides separately under the [directional method](S05_DIRECTIONAL_PAIR_REVIEW.md). A shared strip is one visual observation. The [independent verifier](../tools/check_s137.py) decodes PNG filters without GDI, uses color counts instead of the signature lookup, and extracts nibbles from the pinned module 05 map block. Run from the root on Windows after [S29 extraction](S29_ST_EFFECT_RESEARCH.md).

```powershell
python -B tools/review_s137.py --first
python -B tools/review_s137.py
python -B tools/check_s137.py
```

All passed December 17. The first full row had 238 ordinary and 18 exceptional directions across 19 signatures. At planning allowances that is 95.5 minutes. Grouped review with full citations fit that allowance. Row exception counts were 18, 15, 32, 26, 21, 18, 21 and 27. The 178 total preserves the opening forecast. Sample keys are included once.

- 1,904 directions form 952 interior pairs. Another 64 north and 64 south use reverse evidence from S136 and S138 without taking ownership. Add 16 clipped directions. No missing or duplicate band keys.
- Both [historical](s05/current-city-faces.csv) and [candidate comparison](s05/candidate-st-face-comparison.csv) ledgers retain their original values. Rechecking all 16,384 keys against [today's map](../data/maps/city.json) finds only the eight S108 changes at rows 30–35. No drift here. Apply S137 as an overlay keyed by source x, y and direction, preserving the [handoff](S05_REVIEW_HANDOFF.md).
- Of 4,096 cells, 612 have at least one reviewed direction across the prior set and this band. The 144 previously unresolved faces do not overlap S137. This replaces 2,048 of 16,240 placeholders. The union has 2,192 reviewed faces, including 305 unresolved, 1,870 visible matches, one discrepancy and 16 outside. **14,192 placeholders remain** across the other seven bands. Future bands must join on distinct keys and revisit prior unresolved evidence without double counting.
