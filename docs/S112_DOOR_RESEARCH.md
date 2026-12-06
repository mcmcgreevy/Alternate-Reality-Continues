# S112 ordinary-door research

December 5, 2026. Research/refinement only; no gameplay, map or save changes. S108 was accepted and merged in PR #149 (see [November closeout](SPRINT_CLOSEOUT_2026-11-30.md)); older pending text in its research is historical. S112 remains Backlog and is not implementation-complete.

## Conclusion

The reviewed evidence does not establish an ST ordinary-door closing lifecycle. Preserve the approved S108 persistent doors. Do not introduce automatic closing, a timer, a close control or blanket reverse-face opening as a historical correction.

For a future bounded implementation, the approved remake choice is to extend one shared persistent open state only to individually reviewed ordinary two-way doors. The user approved this recommendation on December 5, 2026 ("I concur"). This is an explicit remake policy, not recovered ST behavior; individual pairs still require semantic review. Keep E-to-open, no closing, chapter/save persistence and independent approached-face access. It minimizes new mechanics and follows the already accepted three-door interaction. A stricter historical interaction reconstruction needs more original-game evidence first.

## Evidence and limits

| Evidence | Supported finding | Not established |
| --- | --- | --- |
| Archived [Kroah World](../assets/documentation/kroah-city-st-v2/world.html) and [Technical Notes](../assets/documentation/kroah-city-st-v2/technicalNotes.html) | Canonical map/location and technical context. The World references to closed establishments describe content availability. | An ordinary-door close action, timeout or persistence rule. Absence from these pages is not proof no such behavior existed. |
| [S108 executable probe](s108/st-passage-probe.json), checksum-verified module05, $1058 to $10a8/$10f0 | Rerun December 5: all 16 cases pass; nibbles below 7 cross, including 3, without a separate open flag in this branch. Source/view face and module bytes remain unchanged. | Earlier input, arrival callbacks, animation, global state or full-game lifecycle. A repeat of an isolated probe is not a full-game experiment. |
| [Drawing review](S05_BOUNDARY_RENDERING.md), module07 lookup $105e | Rendering selectors and traversal are separate. 6/14 share a drawing selector but differ in passage eligibility; nibble 3 also uses neighbor category handling. | A door-looking face being reciprocal or an ordinary door; decoded full animation behavior. |
| [Directional pair review](S05_DIRECTIONAL_PAIR_REVIEW.md) | 450 candidate pairs have exactly one face below passage threshold; one-way topology must be preserved. | Permission to normalize any opposite faces. |
| Current `original_world.gd`, `city_geometry.gd`, `main.gd` | E writes true; only three S108 pairs share keys. No gameplay closing writer or timer was found. Chapter switching retains the dictionary; save/load preserves normalized state. The creation preview opens a detached preview only. | That remake behavior is historical. |

A supplementary web search for Atari ST City door closing returned cross-edition FAQs, advertising and unrelated disk-drive/intro-door wording, not a verified same-edition lifecycle rule. No new external document was adopted as evidence or claimed archived. Existing source documents remain unchanged. The local inventory and this report are derived analysis, not additions to the original-source catalog.

## Reproducible candidate inventory

Run `python tools/audit_s112_doors.py`. [Full inventory](s112/door-candidates.csv) and [summary with input SHA-256 hashes](s112/inventory-summary.json) use current runtime maps and the existing ST candidate pair ledger. Current values are read fresh; the older ledger's pre-S108 current columns are deliberately not used.

Each chapter has 8,064 interior adjacencies, enumerated once east/south. The selected inventory includes current examinable, unsupported and service door codes (3–12, 27–33), or candidate face 3. Outer edges and pairs outside this filter are not certified by this audit. Numeric code matches cannot identify service ownership or establish ordinary-door semantics.

| Disposition | City pairs | Dungeon pairs |
| --- | ---: | ---: |
| Already-approved shared S108 pairs | 3 | 0 |
| Current 3/3 and candidate 3/3; semantic review still required | 73 | 0 |
| Current 3/3 but candidate differs; hold | 8 | 0 |
| Current 3/3; Dungeon content/exception review required | 0 | 241 |
| Other selected pairs; exclude from blanket normalization | 538 | 231 |

The three approved pairs are (10,30) S, (11,31) E and (10,32) E. The eight City conflicts are:

| First cell / direction | Candidate forward / reverse |
| --- | --- |
| (16,2) S | 4 / 3 |
| (6,7) E | 14 / 3 |
| (6,8) E | 4 / 3 |
| (16,11) S | 3 / 4 |
| (15,12) E | 3 / 14 |
| (16,12) E | 14 / 3 |
| (53,22) E | 4 / 3 |
| (35,62) S | 3 / 0 |

Three include blocked candidate 14: sharing appearance/state must never grant reverse access. The other five also remain held: below-threshold values are not semantically interchangeable. S109 owns classification, S110 appearance and S111 held passage contracts. Service, secret, scenario and transition boundaries retain their owners. Dungeon counts are a review queue, not an exception register or approval to alter puzzles/links.

## Follow-up pair review

[Bounded pair review](S112_PAIR_REVIEW.md) screens all 73 numeric candidates, holds 22 service/scenario/gate and four secret-context pairs, and selects five ordinary street doors using canonical crops and candidate categories. This is an implementation handoff, not a gameplay change.

## Decision and implementation readiness

| Option | Evidence / consequence |
| --- | --- |
| Shared persistent opening, no closing (approved December 5) | Approved lifecycle based on S108 precedent; additional pairs still need individual semantic review. |
| Player close action | No recovered ST rule; requires control, eligible side, feedback, obstruction and travel-in-progress decisions. |
| Close after crossing | No recovered ST rule; requires arrival trigger and obstruction policy; would change accepted persistence if applied to S108. |
| Timed closing | No recovered ST duration or clock domain; requires timer, pause, save/load and offscreen/chapter policy. |
| Historical pass-through interaction | Bounded branch is consistent with this possibility, but full input/render/arrival trace is missing. Removing E is not justified by the probe alone. |

The lifecycle is selected. Before extending implementation, establish the exact reviewed pair list: review each proposed pair against canonical imagery, candidate categories, service/scenario ownership and reverse access. Do not approve all 73 by numeric match. Preserve S108 behavior unless explicitly superseded; retain directional access separately from shared state.

Migration should OR the two old face states only for newly approved physical pairs, use a versioned mapping, retain existing S108 keys, and preserve unrelated/unknown keys. Chapter-qualified keys must not collide. New journeys start closed; loading restores saved state; chapter travel does not reset it. These are the accepted policy's migration and persistence requirements, not implemented changes. No timer or close action is needed for this option.

Acceptance must cover each approved pair from both sides, first opening, immediate return, repeated traversal, rendering, old face-state combinations, resave/load, chapter travel, movement already in progress, and unchanged one-way/secret/service/scenario routes. If closing is chosen, add obstruction, trigger, clock/pause and persisted-timer cases before coding.

Optional future historical verification (not a prerequisite to the approved adaptation): trace the original input path into module05, arrival continuation after $10a8, rendering and save writers; observe a known ordinary pair before crossing, immediately after turning back, after waiting, leaving/re-entering and original save/reload. Capture module hashes, input sequence, coordinates, relevant memory writes and video/frame evidence. No full-game lifecycle experiment was performed in this research pass.
