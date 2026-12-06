# Five-door stretch delivery record

Added to the current sprint by the user on December 5, 2026. Scope is exactly the five pairs in [the bounded review](S112_PAIR_REVIEW.md), plus migration, verification, player acceptance, merge/publication and sprint review. Preserve remaining usage for integration and closeout; no further door batches are part of this commitment. Broad S112 remains open.

## Delivered

City geometry revision 3 extends the explicit shared-state mapping from three to eight pairs. Map data and save format v9 are unchanged. Readers accept geometry revisions 1–3; earlier binaries reject revision 3 rather than silently misreading the new mapping. Save versions 3–8 remain readable.

The five existing door pairs preserve either legacy opening with OR, including versions 3–8. They are deliberately excluded from S108's reset of six former-wall face keys. Existing S108 normalization, unrelated state, secret/service/scenario boundaries and chapter-qualified keys are preserved. No timer or closing action is introduced.

## Verification — December 5

- `test_s112_doors.gd`: 920 checks, zero failures. Both starting sides, initial blocking, animated crossing/return, waiting, actual City/Dungeon round trip, current save and all supported older save versions with all four face-state combinations.
- `test_city_geometry.gd`: 471 checks, zero failures, including S108 migration, added shared mappings, invalid future revision and atomic rejection.
- `test_persistence.gd`: 129 checks, zero failures.
- `test_movement_acceptance.gd`: 44 checks, zero failures; original-route/scene suite PASS.
- Real OpenGL captures inspected at the first pair: closed face, opened face and reverse face after crossing. The doorway renders open on both sides. The user accepted all player tests on December 6.
- Isolated checkpoint 1 prepared successfully; normal player saves untouched. [Player instructions](S112_PLAYTEST.md) include all ten starting-side checkpoints and legacy reverse-open checkpoint 11.

## Final integration

Player acceptance completed December 6, 2026: the user reports "All tests pass." No findings remain. Merged and published December 6 in [PR #154](https://github.com/mcmcgreevy/Alternate-Reality-Continues/pull/154), merge `f0f06f8`. [Final sprint review](SPRINT_REVIEW_2026-12-06.md). Do not close broad S112 or claim all City/Dungeon doors reconciled. Original S07/F07/F08 completion remains valid; the added stretch goal is also complete.
