# S126 — Keep the reviewed (8,27) street door open from either side

GitHub: https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/169

December 11: player reported “Playtest passed,” then authorized merge/closure. Accepted and published in PR #170 (`92d57a3`), closed/Done; no runtime changes after acceptance. The sprint remains open.

Parent F05 #12, drawn from retired S112 residual inventory. [Readiness evidence](../READINESS_2026-12-11.md). Committed December 11 after actual outward and return movement passed for both approaches (66/67 and 40/39 steps). The proposed (26,12) door remains held, not silently included.

Outcome: (8,27) east and (9,27) west share one persistent open state under the approved remake lifecycle. No map topology, closing action or time cost changes.

Acceptance: both approaches reachable from the Floating Gate and returnable through existing supported movement; first opening/cross/turn/return and S122 repeated feedback; all ten prior shared doors preserved; only this new pair normalized. Advance geometry revision to 5 and OR legitimate either-side legacy openings for every supported format/revision; preserve unrelated state and reject future revisions atomically. Test animated movement, waiting, actual chapter round trip, current save/load and stable legacy resave. Inspect real closed/open/reverse rendering. Provide isolated two-side and legacy checkpoints; obtain player acceptance, fix findings, merge/publish and document before Done.

Source scope: unchanged Kroah map crop, candidate 3/3 faces/category 0/0/marker 68/68, current street location 0/0. Preserve both special bytes 64 without inferring historical meaning. Persistent opening is an approved remake adaptation. No secret/service/scenario/Dungeon normalization.

Fit: existing shared-state/migration/rendering/test and launcher patterns; one implementation/fixture session, one verification session, 5–10 minute player acceptance plus correction/integration reserve. Ready for player test by December 14; December 15–16 protected for acceptance, fixes and publication. Any access failure blocks commitment instead of authorizing topology work.
