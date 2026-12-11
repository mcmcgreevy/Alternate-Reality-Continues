# S09 scope split — December 6, 2026

December 11 follow-up: S114 #155 was itself retired as superseded, not implemented. [S123–S125 requirement mapping](S114_RETIREMENT.md) preserves all its scope under F09; only S123 #166 is committed to the current sprint. S115 needs the combined accepted replacement handoff. The table below records the original December 6 split.

User requires oversized stories to be split before sprint commitment. S09 #42 is closed as superseded (not planned in its original form), not delivered. F09 #16 is the sole feature-level tracker and owns the requirement mapping below. Hierarchy: E03 → F09 → S114–S120. Seven real replacement issues are direct children of F09 and are listed on the project; none is declared Ready merely by being created.

| Story | Original scope preserved | Dependency / completion |
| --- | --- | --- |
| [S114 #155](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/155) | Hunger/thirst/digestion rules, update order, intervals, thresholds and save contracts | Complete research and resolved decisions; handoff and sizing for S115 |
| [S115 #156](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/156) | Hunger, thirst, food/water, digestion, bloating, severe penalties and recovery | S114; complete playable loop, integration and player acceptance |
| [S116 #157](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/157) | Fatigue, sleep recovery, hot/burdened rate inputs | Supported sleep producer from S15; shared metabolism interfaces |
| [S117 #158](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/158) | Uncertain alcohol algorithm and stage contracts | Evidence/decision story; complete fixtures and S118 sizing |
| [S118 #159](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/159) | Alcohol intake/decay, coordination, movement, blackouts, stealth and refusal predicates | S117 and supported alcohol producer; unavailable service integration stays with service owners |
| [S119 #160](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/160) | Warmth from temperature, clothing and shelter; clarity, penalties and rate contributions | S04 weather and S10 clothing inputs |
| [S120 #161](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/161) | Carried weight, strength capacity, encumbrance stages and rate/Speed effects | S10 item weights and transaction producers |

All runtime stories include exact thresholds, elapsed-time ordering, owned recovery, persistence/migration, shared-chapter exceptions, meaningful checks, player acceptance, fixes, merge/publication and documentation. Original requirements have not been discarded: food maps to S115; shelter/clothing to S119; weight/equipment to S120; sleep to S116; alcohol/service restrictions to S117/S118 and named service owners. Full service implementations retain their existing owners.

Research stories are independently assessable deliverables; they do not certify gameplay. Future implementation stories remain Backlog until dependencies and total effort fit one sprint, and must be split further if refinement reveals otherwise. No partial child delivery closes F09. S09 retirement is administrative, not implementation completion.

The [revised sprint plan](SPRINT_2026-12-07.md) now commits playable S121 for the December 6–9 transition sprint and defers S114. S115 is explicitly uncommitted until ready and sized, not an assumed partial contribution. This replaces the earlier unconditional playable-loop forecast with an honest initial research goal; any expanded commitment must explicitly revise the goal.

Local specifications: `docs/stories/S114_METABOLISM.md` through `S120_METABOLISM.md`. GitHub issue bodies carry the same acceptance requirements. No game code changed in this split.
