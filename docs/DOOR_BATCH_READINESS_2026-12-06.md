# Two-door playable batch — precommitment review

December 6, 2026. User requested the concrete review and sizing steps before commitment. No gameplay changes, sprint commitment, acceptance or delivery are claimed.

## Exact player outcome

Open either side of either reviewed street doorway once; cross, turn back and return without opening a second face. The doorway looks open on both sides and stays open after waiting, chapter travel and save/load. This applies the already approved remake policy; it does not recover an original ST closing lifecycle.

| First face | Reverse face | Current / candidate faces | Categories / markers / current locations |
| --- | --- | --- | --- |
| (5,18) east | (6,18) west | 3/3 in both maps | 0/0; 68/68; 0/0 |
| (4,23) east | (5,23) west | 3/3 in both maps | 0/0; 68/68; 0/0 |

## Evidence and scope checks

Reviewed the exact rows in `docs/s112/city-semantic-review.csv`, current map cells and the corresponding labeled crops in [the canonical contact sheet](s112/ordinary-candidate-crops.png). Both selected physical boundaries show door symbols. Both candidate cells dispatch as City, with ordinary current street locations, not identified service/scenario/gate or secret contexts. Candidate marker 68 is retained as data, not invented service identity.

All three inventory input hashes still match [the recorded summary](s112/inventory-summary.json). Neither pair appears in the existing eight-pair shared-state mapping. The current model confirms each selected doorway can be opened and crossed from the first side while the reverse state remains closed—the precise defect this proposed batch addresses.

Actual model route checks reached all four cells from the Floating Gate (35,36) and returned successfully, using existing supported interactions. This is current-remake access verification, not original-game execution or player acceptance. No normal save was loaded or written.

Current imported `special` bytes are 64/0 and 128/128. Preserve them unchanged. The current City traversal does not interpret these as transition handlers; no historical meaning for these bytes is inferred here. Candidate category, map appearance and current access support this bounded remake interaction; wider historical event fidelity is not certified.

## Full delivery scope

- Add only two explicit shared pairs; retain all eight accepted pairs and every map cell/edge.
- Advance the geometry revision with backward-compatible loading. Merge either older directional opening with OR, including saves from current revision 3; do not add these existing doors to S108's former-wall reset.
- Preserve unrelated state, excluded asymmetric/secret/service boundaries and chapter-qualified keys. Reject unsupported future revisions atomically.
- Extend focused migration/door tests: both approach sides, all four prior face-state combinations, every supported old format, stable resave, repeated/animated crossing, waiting and chapter retention. Re-run relevant geometry, persistence, movement and route suites.
- Inspect actual rendered closed/open/reverse views at both doors.
- Provide four isolated starting-side checkpoints plus one legacy reverse-open checkpoint, a resume option and the USB-safe process-only PowerShell launcher.
- Obtain player acceptance, fix findings, merge, publish repository changes and update sprint review/backlog. No binary release or other door batch.

## Effort and fit assessment

This is smaller and more predictable than the accepted five-door batch: the interaction architecture, migration pattern, regression suites and isolated launcher pattern already exist. No new mechanic, source algorithm, service, map correction or UI control is required.

Planning allocation: 10% story/sprint administration, 25% implementation and fixtures, 30% automated/visual verification, and at least 35% for player feedback, fixes, merge/publication and review. These are effort shares, not measured account usage or a token guarantee. The earlier reported 50% balance may have changed during this review.

Reasonable forecast: implement and verify December 7; player test December 8; fixes and publication by Wednesday December 9. The manual script should take approximately 10–15 minutes. This forecast depends on timely player feedback and no newly discovered save/rendering defect. If either fails, report unfinished work explicitly and replan; never waive acceptance to meet Wednesday.

## Recommendation before commitment

Commit this complete two-door story as the sole playable outcome for the transition sprint and defer S114 in full to regular-sprint planning. Do not attempt both research and this delivery within the remaining allowance. S115 remains uncommitted.

On approval, create the concrete delivery issue under F05 and update the sprint goal. Since this replaces a portion of oversized S112, retire S112 as superseded under the standing rule, retain its delivered-batch history, and transfer remaining scope and links to F05 with visible replacement backlog ownership. Include that administrative work in the 10% allocation; do not leave S112 as another active umbrella. No remaining door requirements may be dropped.

The proposed batch passes the technical evidence/sizing review. Sprint replacement and commitment are still pending the user's decision; the current research commitment has not been silently changed.
