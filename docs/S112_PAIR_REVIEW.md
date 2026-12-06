# S112 bounded pair review

December 5, 2026. Applies the approved persistent-opening policy; no gameplay changes in this review.

## Context screening

Joined all 73 numeric matches to the ST candidate cell categories and markers. [Row-level results](s112/city-semantic-review.csv) are reproducible with `tools/audit_s112_doors.py`.

- 22 pairs touch a non-City category or a northern/southern/western gate marker. Hold for service/scenario/gate ownership, including the Dungeon entrance. City-dispatched gate approaches remain held even when their category is zero.
- Four additional pairs touch current secret-passage/alley locations (raw locations 7/8). Hold for secret-context review; this classification is a conservative remake-context exclusion, not proof of historical secrecy.
- 47 pairs remain ordinary candidates. Both candidate cells dispatch as City; neither is identified by this screening as a service, scenario, gate or secret location. This is screening, not exhaustive content certification.

The eight previously conflicting pairs remain excluded before this screening. All Dungeon pairs remain with the separate content-review queue.

## Canonical visual review and first implementation batch

Inspected [47 canonical crops](s112/ordinary-candidate-crops.png) from unchanged Kroah Map.png. Each crop starts one cell northwest of its labeled first cell, spans 3x3 cells at 16 source pixels per cell and is enlarged twofold. Labels identify the approached east/south boundary. The image depicts physical boundaries; it cannot independently establish directional traversal or a closing lifecycle.

Select these five straightforward street-to-street pairs for the first bounded implementation. Each has an identifiable door symbol at the selected boundary, current and candidate faces 3/3, City category 0 on both sides, and ordinary street location 0 on both sides. Marker 68 is retained as candidate evidence, not interpreted as a service identity. No map code change is proposed.

| First face | Reverse face | Candidate categories | Candidate markers | Current locations |
| --- | --- | --- | --- | --- |
| (12,27) S | (12,28) N | 0 / 0 | 68 / 68 | 0 / 0 |
| (12,29) S | (12,30) N | 0 / 0 | 68 / 68 | 0 / 0 |
| (54,48) S | (54,49) N | 0 / 0 | 68 / 68 | 0 / 0 |
| (12,57) E | (13,57) W | 0 / 0 | 68 / 68 | 0 / 0 |
| (17,58) S | (17,59) N | 0 / 0 | 68 / 68 | 0 / 0 |

These five qualify for the approved remake lifecycle on the reviewed evidence. This does not claim their original E-key interaction or persistent state was recovered. The other 42 ordinary candidates are deferred from this batch, not rejected or silently certified. Dense passage clusters, enclosed areas and service-adjacent boundaries deserve individually recorded context before expansion.

## Implementation handoff

Extend only the explicit canonical pair mapping, retaining the three S108 mappings. Version the geometry/migration contract to distinguish older saves. For these five existing doors, merge either old directional open state with logical OR for every supported old-save version; unlike S108's newly restored geometry, these were already doors, so do not clear legitimate legacy openings. Preserve positions, unrelated keys and independent access checks.

Tests must exercise both sides of all five pairs, either-direction legacy opening, conflicting false/true states, stable resave/reload, existing S108 migration, chapter retention and unchanged excluded pairs. Rendering must show the same shared state from either side. Complete a focused player route/checkpoint review before claiming delivery. The prior acceptance of S108 does not accept these new doors.

Validation for this review: 73 unique screened pairs partition into 22 + 4 + 47; the selected five are unique members of the ordinary group. Re-run the inventory and compare source hashes before implementation if maps change. No runtime tests or player acceptance are claimed for this documentation-only pass.
