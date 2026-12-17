# Project reference documentation

## Sprint cadence

User decision, 2026-12-06: **Regular sprints run Thursday through Wednesday**, aligned with the Thursday usage reset. Reserve capacity for acceptance, fixes, merge/publication and the sprint review before Wednesday closeout. Remaining usage is capacity, not a reason to add unrefined scope or reopen a completed sprint. Reassess dates and capacity before committing stories; do not assume work starts automatically.

## Sprint story sizing

User decision, 2026-12-17. Every story must have a relative size in the GitHub project's **Story Points** field and a matching estimate in the sprint record before commitment. Apply this to research, replacements, additions and stretch work promoted to committed scope. Follow [the sizing and reporting guide](docs/SCRUM_METRICS.md). Retain the original estimate, log scope changes and record remaining points daily. Points supplement the full delivery and capacity check below.

User decision, 2026-12-06: **Do not commit to a story until refinement provides reasonable confidence that the complete story fits within one sprint.** Establish its outcome, acceptance criteria, dependencies, material uncertainties and effort against available capacity before commitment. Include necessary research, implementation, regression checks, player acceptance, fixes, merge/publication and documentation. Unknown scope is not a commitment: resolve it through a separately bounded research story or further refinement first. Apply this gate to stretch goals as well.

**Stories too large to fit must be split, and the original story must be retired.** Create visible, independently testable replacement stories under the owning feature; preserve every original requirement and record its new owner. Link the original to its replacements, close it as superseded (not implemented), and remove/archive it from active sprint views while retaining history. Do not keep a split story open as an umbrella or create a duplicate feature; feature-level tracking belongs to the existing parent feature. Retiring the original does not complete that feature.

If work proves too large during a sprint, explicitly split/replan it, retire the original, preserve evidence of completed work and identify remaining acceptance in the replacement stories. Do not redefine partial delivery as Done or hide unfinished scope in checklists. A replacement must independently pass the same readiness and sizing gate before commitment.

## Canonical City rules baseline

User decision, 2026-11-16: **Atari ST The City v2.0, as documented by Kroah, is the source of truth for City rules.** Consult the archived collection in `assets/documentation/kroah-city-st-v2/` and `docs/SOURCE_BASELINE.md` before implementing or revising City systems. Do not substitute 8-bit City, C64, ARX remake, FAQ, or provisional prototype rules when Kroah documents the ST behavior. Other editions are comparison evidence only. Record gaps, ambiguities and contradictions explicitly; do not invent undocumented details or silently override this baseline. Any independently demonstrated error should be documented for reconciliation.

Existing implementation is not automatically compliant: clock/calendar, weather, stats/metabolism, equipment, tavern economics and City location identities need reconciliation. Verified 8-bit Dungeon evidence remains authoritative for Dungeon-specific content and mechanics. Preserve explicitly approved remake choices (including Grimthorn, selected music and interface improvements) and label adaptations separately from historical rules. This source decision does not authorize indiscriminate rewrites or intentional reproduction of crash bugs.

## Shared-mechanics precedence

User decision, 2026-11-27: **Use Atari ST City v2.0, as documented by Kroah, for shared mechanics across City and Dungeon unless a documented Dungeon-specific requirement justifies an exception. Record every exception.** This is an approved remake policy, not evidence about an unreleased ST Dungeon. Preserve verified 8-bit Dungeon geography, encounters, puzzles, treasures, progression and mechanics without a City equivalent. Review content-sensitive conflicts; missing ST evidence remains a gap. Document exception scope, archived sources, rationale, cross-chapter/save impact and acceptance checks, and link it from `docs/SOURCE_BASELINE.md`. This policy does not authorize broad rewrites or merging or certify existing code.

## Code readability

Use explicit names for gameplay quantities, positions, source boundary codes and time units. Explain non-obvious invariants and reasons in comments, especially around one-way passages, transitions, save migration and independent clocks. Keep the architecture overview in `docs/CODE_GUIDE.md` current. Readability changes should preserve behavior and persisted field names, and run the relevant regression tests.

## Documentation library

The user wants reference documentation preserved in the assets library, not only linked online. When finding and using new manuals, hintbooks, or other documentation for this project, download the available document to `assets/documentation/` and add its provenance to that directory's catalog. For web-only documentation, preserve an appropriate local snapshot when available; if it cannot be archived, record the URL and limitation rather than claiming a local copy exists.

Record title, original URL, retrieval date, edition/platform, local filename, and SHA-256. Keep differing editions distinct and identify which version supports a rule. Link relevant findings from `docs/SOURCES.md`. Preserve source documents unchanged and put analysis in separate notes. Documentation is a development reference library, excluded from game imports via `.gdignore`.
