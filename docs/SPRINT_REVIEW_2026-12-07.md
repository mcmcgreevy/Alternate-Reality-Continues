# Transition sprint review — December 7, 2026

Planned window: December 6–9. Sole playable commitment: S121, two reviewed street doors. Accepted, merged and published December 7 through [PR #163](https://github.com/mcmcgreevy/Alternate-Reality-Continues/pull/163), merge `6216eb9`. The sprint goal is complete early; no additional scope is automatically committed.

## Delivered

The doors at (5,18) east and (4,23) east share one persistent state from both sides. Geometry revision 4 preserves legitimate prior openings through migration, retains the eight previously accepted shared pairs and changes no map topology. [Detailed evidence](S121_ACCEPTANCE.md).

Verification: 2,104 checks passed across street-door behavior, geometry/migration, persistence and movement, plus the original-route/scene suite. Actual rendered closed/open/reverse views were inspected for both doors. The user reported all player tests pass and explicitly accepted the delivery December 7. No runtime changes followed those checks; subsequent work records acceptance and integration.

## Accepted follow-up

Repeated E on an already-open door still announces “The door opens.” The user explicitly accepted S121 with this deferred observation. [S122 #164](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/164) tracks accurate already-open feedback for future interaction work. It is Backlog, not delivered here, and does not authorize a closing mechanic. The persistent-open policy remains intact.

## Scope and planning lessons

- The initial research-only plan did not meet the user's expectation of playable delivery. The reviewed two-door story replaced it before implementation; S114 research was deferred in full, not counted partially complete.
- The exact door evidence, migration precedent, short player test and closeout reserve made this batch a reasonable sprint commitment.
- Oversized S112 was retired as superseded; F05 retains the residual requirement mapping. Retirement is not completion of the entire door system.
- Regular sprints run Thursday–Wednesday. The next regular window is December 10–16; its stories still require readiness and capacity review. Do not spend unused allowance by silently adding scope.

S121 is Done. F05 and F09 remain open. S114 and S115–S120 are uncommitted; S122 is a future follow-up. Player saves were isolated during testing, and unrelated local planning drafts were preserved. Publication means repository main, not a standalone binary release.
