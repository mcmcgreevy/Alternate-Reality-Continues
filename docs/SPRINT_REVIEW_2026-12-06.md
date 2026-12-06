# Sprint review — December 6, 2026

Sprint: Create a new character with confidence. Planned December 4–10; work began December 3. The original goal was accepted and merged December 5. The added five-door stretch goal received player acceptance December 6: “All tests pass.”

## Delivered outcomes

| Scope | Outcome |
| --- | --- |
| S07 / F07 character creation | New/Load title flow, named character, independent portal rolls and safe initialization at the Floating Gate. Accepted and merged in PR #153. |
| F08 bounded stats acceptance | Reviewed stat precision, modifier channels and effect ownership. SPD always stays hidden, including older revealed saves. Accepted and merged in PR #153. |
| S112 five-door stretch | Five individually reviewed ordinary doors share persistent open state from either side, with no closing timer/action. Existing openings migrate safely; the three S108 doors retain their behavior. Player acceptance complete; integration recorded below. |

## Verification and acceptance

Creation: 266 focused checks passed after the hidden-Speed correction, repeated against clean committed files. Earlier full verification covered 25 headless suites and OpenGL rendering. The user accepted the isolated creation tests.

Door stretch: 1,564 checks passed across new-door behavior (920), S108 geometry/migration (471), persistence (129) and movement (44), plus the original-route/scene suite. Real OpenGL images confirmed the first door closed, open and open from its reverse side. The user subsequently accepted all isolated player checkpoints, including persistence and legacy reverse-side opening. [Detailed record](S112_STRETCH_ACCEPTANCE.md).

Normal player saves were not modified for testing. Geometry revision 3 remains in save format v9, accepts prior save revisions through migration, and is rejected by older binaries that cannot interpret it. Versions 3–8 remain loadable in the new build.

## Decisions and lessons

- The Floating Gate, not the tavern, is the new-character arrival point.
- Always-hidden Speed is an explicit remake presentation policy; calculations and saved values remain intact.
- Shared persistent doors are an approved remake policy, not a recovered ST closing rule. Numeric map matches alone do not certify ordinary-door semantics.
- Review source categories, special-location ownership and both approached faces before sharing state. The first five-pair batch deliberately excludes conflicts, secrets, services, scenarios and Dungeon content.
- Keep acceptance fixtures separate from real saves and support process-only PowerShell policy overrides for the USB-drive workflow.

## Remaining backlog

Broad S112 stays open. Forty-two other ordinary City candidates, 22 service/scenario/gate pairs, four secret-context pairs, eight conflicts and Dungeon review retain their documented scope. S109–S111 classification/appearance/passage work, metabolism, services, weather, equipment, combat and opening media are not claimed complete. No further implementation batch is committed by this review.

## Integration

Original goal: [PR #153](https://github.com/mcmcgreevy/Alternate-Reality-Continues/pull/153). Five-door stretch: [PR #154](https://github.com/mcmcgreevy/Alternate-Reality-Continues/pull/154), merged and published to main December 6 at `f0f06f8`. The original goal and added stretch goal are complete; this sprint is closed. No standalone binary release or public deployment is claimed; publication here means the project repository.
