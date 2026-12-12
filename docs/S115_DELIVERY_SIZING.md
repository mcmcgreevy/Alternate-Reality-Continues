# S115 delivery sizing after S125 refinement

Subsequent decision, December 12: S125 is accepted/merged and the user authorized S115 after reporting 87% usage remaining. [Fresh readiness](S115_READINESS.md) supersedes the historical non-commitment below; [implementation and acceptance](S115_ACCEPTANCE.md) tracks delivery.

December 12, 2026. This is S125's sizing deliverable, not a commitment to implement S115. The user approved the six remaining integration policies; [the contract](S125_INTEGRATION_CONTRACT.md) now specifies the complete outcome, adapters, state schema, migration and ordering. S123/S124 are accepted; S125 review and publication remain outstanding.

## Whole delivery estimate

Estimate **4–6 focused implementation/verification sessions, then 2–3 acceptance, correction and publication sessions**. Sessions are effort units, not promised hours or measured usage. The estimate includes migration compatibility work and the combined scheduler; it does not assume that the existing prototype only needs two buttons.

| Work | Expected effort | Completion evidence |
| --- | --- | --- |
| Authoritative state, named stages and owned-stat views | 1 session | Boundary/cap/recovery checks; hidden Speed; no shadow writers or aggregate ownership loss. |
| Combined clock/effects/RNG transaction and movement trace | 1–2 sessions | Real Godot split-time/ordering tests, random-arrival ordering, movement at equal-time transitions, failed preparation with no live mutation. |
| Explicit controls and all seven tavern adapters | 1 session | Both chapters; satisfied/empty use; no wait auto-consumption; payment/grants/time atomicity; unchanged provisional prices/menu costs. |
| Version-10 persistence and complete regressions | 1–2 sessions | Actual versions 3–9 through existing migration plus new state; preserved compatibility record, effects/RNG/doors, malformed-load atomicity, restart/round-trip. |
| Isolated player acceptance, fixes, final review and publication | 2–3 sessions | User eating/drinking/bloating/recovery playtest, fixes and retest as needed, merge/publication, documentation and sprint review. |

Total 6–9 sessions, including review/closeout. Protect at least 35% of the available effort for acceptance/correction/publication; the table is not permission to spend that reserve on implementation. The lower bound assumes the combined scheduler integrates cleanly; the upper bound allows one additional timing/migration correction cycle. A new architectural blocker requires visible replanning.

## Readiness and remaining-sprint recommendation

The story is now refined enough to identify a plausible complete **normal-sprint** delivery, subject to acceptance of S125 and capacity confirmation when scheduling. No scope is known to require more than a full normal sprint, so there is not yet evidence that the original S115 must be retired as oversized.

For the **remaining December 10–16 sprint**, confidence is insufficient: December 15–16 is reserved, leaving December 12–14 for S125 acceptance/publication and four to six implementation/verification sessions. Neither current measured remaining usage nor a demonstrated combined Godot scheduler is available to justify compressing the estimate. Recommend **finish and publish S125 this sprint; leave S115 uncommitted**. This replaces the earlier “possible stretch” with a concrete, evidence-based no-commit recommendation for the remaining window, not a claim that S115 is technically impossible by Wednesday.

Do not consume the acceptance reserve to make a commitment appear feasible. If the user later requests S115 in this sprint, reassess actual capacity and the December 14 playable/regression-tested handoff gate before committing. If a smaller replacement is needed, split and retire S115 with all requirements mapped under F09; do not implement only consumption buttons and omit digestion, persistence or acceptance.

## Runtime acceptance checklist

- New neutral character; first tick after 15 game minutes; no reset on ordinary save/load or chapter travel; accelerated time does not imply sleep and pause adds no backlog.
- Explicit Eat/Drink in both chapters, stock decrement once, empty use unchanged, satisfied use can bloat, no extra time charge and no key autorepeat/automatic wait consumption.
- Exact approved stages, fractional accumulation/relief, caps, severe hunger-before-thirst draws, source-scoped recovery and separate bloating; movement changes at the correct boundary while SPD remains hidden.
- Every current tavern item follows the approved adapter; stale quotes, insufficient funds and failed clock/validation preparation leave wallet, stock, clock, effects, needs and RNG unchanged.
- All supported saves remain loadable under the explicit migration rules; unusual legal values survive in inactive compatibility data. Atomic rejection of corrupt/downgraded new-format state; unrelated state and subsequent RNG continuation preserved.
- Isolated player checkpoints cover eating/drinking, stage feedback, bloating and recovery, restart, City/Dungeon round-trip and an active Speed effect. Record user acceptance and resolve defects before merge/publication.

No runtime work is authorized by the S125 policy approval alone. F09 remains open and owns the deferred implementation.
