# Canonical source baseline

January 1, 2027. Michael requested [S130 Wilderness feedback](S130_WILDERNESS.md) at the three outward barriers. The notice and its placement are remake choices. The historical disk request occurred on gate arrival.

January 1, 2027. [S131](S131_CONCEALED.md) reconciles the marker 56 attribution with Kroah's Blue Wizards' Guild entry. The candidate crosses three code-6 approaches without a separate examination in the tested path. The current west shortcut at (34,46) conflicts with candidate code 13. [S153](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/214) owns disposition and save review. No gameplay decision is implied.

January 1, 2027. Michael approved [S129 Palace feedback](S129_PALACE.md) at the two City exterior approaches. The shared Palace message is a remake choice. Keep historical dispatch distinct and preserve access and saves.

December 31, 2026. Michael extended the S127 message to [four S128 exterior approaches](S128_ARENA.md). This is a City feedback choice. Candidate marker 51/type 0 remains distinct from scenario marker 46/type 6.

December 31, 2026. [S127](S127_ARENA.md) records Michael's City-only adaptation. Replace the Arena disk request with “The Arena is not accessible yet.” No chapter transfer or save migration.

December 18, 2026. The player approved [S116 fatigue](S116_REFINEMENT.md) in both chapters. Use 41/73/97 stage transitions, exact 0–255 saturation with fractional carry, awake-only severe checks after hunger and thirst, isolated capped penalties and version 11 migration. The candidate clarifies overlapping endpoints. Saturation and legacy preservation are remake choices.

December 17, 2026. [S140 lodging contract](S140_LODGING.md) records the four approved decisions on pricing, atomic booking, bounded hourly recovery and elapsed sleep timing. Retain Kroah's Lazy Griffin factor despite the executable discrepancy. S116 owns fatigue stages and penalties. December 18 update. [S141](S141_PLAYTEST.md) uses an exterior counter at the Green Boar approach as a remake interface accepted December 18 after playtest. This does not establish historical entry or exit behavior.

## December 14 S115 playtest adaptation

The user approved pausing hunger while Bloated in both chapters. This supersedes independent hunger accumulation during bloating in the historical contract. See [Kroah metabolism](../assets/documentation/kroah-city-st-v2/characterMetabolism.html) and [acceptance checks](S115_ACCEPTANCE.md).

Bloated replaces the hunger label while thirst stays visible. Food supplies its usual relief and water supplies none to hunger. Existing hunger penalties remain active until actual relief returns hunger to Fed. Hunger growth and new hunger penalty draws pause through the recovery tick. Thirst and digestion continue. Versions 3–10 retain the authoritative hunger available under their migration rules. A save already rewritten with hunger reduced to 16 cannot recover discarded values without an earlier copy.

## December 12, 2026: S115 metabolism implementation

The accepted S123–S125 findings and approved adaptations are implemented for playtest in S115. See [the integration contract](S125_INTEGRATION_CONTRACT.md) and [acceptance evidence](S115_ACCEPTANCE.md). This applies the shared-mechanics policy to both chapters; player acceptance and publication remain outstanding.

## December 5, 2026: Speed always hidden

After reporting all creation playtests passed, the user specified that SPD must always stay hidden from the player. This supersedes the November 30 reveal-dependent UI choice. All player stat views hide Speed even when `speed_revealed` is true, including after F7 and save/load in either chapter. Keep Speed calculations, effects and persisted values/legacy reveal state intact. This is an approved remake presentation adaptation; Kroah's historical reveal mechanic remains documented evidence, not the current UI policy.

City baseline accepted **2026-11-16**; shared-mechanics precedence approved **2026-11-27**.

**City rules: Atari ST The City v2.0, as documented by Kroah.** This is the project's source of truth for reconstructing City behavior. Start with the [local archive](../assets/documentation/kroah-city-st-v2/README.md), the [research review](KROAH_ST_REVIEW.md), and the [original site](http://bringerp.free.fr/RE/Ar/news.php5).

## Applying the decision

- Use Kroah's documented ST algorithms and tables when implementing City systems. Link each implemented rule to the relevant archived page/section and add focused behavioral checks.
- Use same-edition manuals and executable evidence to clarify or verify findings. Record contradictions or suspected errors explicitly before reconciling them; the chosen reference is authoritative for the project, not a claim that every interpretation has been independently verified.
- Treat 8-bit City documentation, C64 material, ARX and general FAQs as comparison evidence. They must not silently replace documented ST rules.
- For undocumented or ambiguous behavior, mark the gap and any provisional choice. Preserve numerical precision and update ordering where established. Separate original bugs from intended behavior; do not reproduce crashes by default.
- Retain verified Atari 8-bit Dungeon evidence for Dungeon-specific content and mechanics. Resolve shared-mechanics conflicts using the decision below. Joining editions and two-way chapter travel remain explicit remake adaptations.
- Preserve user-approved presentation and usability choices: Tail of the Dog/Grimthorn identity, selected song, modern art, live map, hold movement and test controls. Verify the ST location mapping separately before changing geography.

## Shared mechanics across chapters

User decision, **2026-11-27**:

> Use Atari ST City v2.0, as documented by Kroah, for shared mechanics unless a documented Dungeon-specific requirement justifies an exception. Record every exception.

This is an approved remake policy for a consistent combined game, not historical evidence of how an unreleased ST Dungeon would have worked.

- Shared stats, time, effects, equipment, metabolism and other genuinely shared systems default to documented ST City rules when conflicts arise.
- Verified 8-bit Dungeon evidence remains authoritative for Dungeon geography, encounters, puzzles, treasures, progression and mechanics without a City equivalent. Shared rules may govern how content is resolved; they do not replace the content itself.
- Review content-sensitive conflicts before applying a shared rule that could break a Dungeon puzzle, encounter, reward or progression requirement. A documented requirement can justify a narrow exception. Do not silently change content or preserve prototype behavior without evidence.
- Missing ST evidence remains a gap. Do not invent ST behavior; identify available sources and label provisional choices. Independently demonstrated contradictions still require explicit reconciliation.
- Existing approved remake choices remain in force. This decision guides research, story acceptance and implementation; it does not certify existing code, authorize broad rewrites or merging, or waive save migration and playtests.

### Exception records

December 3 S07 decision: user approved the bounded creation proposal after correcting arrival to the Floating Gate. [Creation contract](S07_CREATION.md) records explicit neutral needs/modifiers, safe name input, independent remake roll cadence, cancellation/save protection, and centered north-facing placement at (35,36). The prior immediate tavern-spawn proposal is withdrawn. These are shared creation/UI adaptations, not a Dungeon-specific mechanics exception or approval of full metabolism fidelity. Existing saves are not repositioned or reinitialized.

S07 follow-up evidence: [ST candidate creation research](S07_ST_CREATION_RESEARCH.md) documents the initialization table, HP copy and portal interaction observations against Kroah's memory map. The Space comparison differs from cross-edition Up Arrow guidance. Complete startup clearing remains qualified; the bounded remake choices were subsequently approved and are recorded in S07_CREATION.md.

Document each exception in the affected system or story and link it here. Record:

1. Mechanic and chapter scope.
2. Conflicting editions and archived source locators.
3. The documented Dungeon-specific requirement.
4. Chosen behavior and rationale.
5. Cross-chapter character and save-state implications.
6. Acceptance checks.

Evidence-backed exceptions follow this policy. A discretionary new remake adaptation that changes established scope or behavior requires an explicit decision rather than being presented as historical necessity.

**Exception register:** None newly approved by this decision. Existing differences still require review; this does not assert that no exceptions will be needed. Previously approved travel and presentation adaptations remain documented separately.

## Existing implementation awaiting reconciliation

December 12 S125 integration decisions: the user approved all six recommendations: candidate integer stage boundaries (hunger 17/49/97, thirst 17/33/57); exact consumption subtraction floored at zero; first tick after 15 game minutes on creation/legacy migration with immediate recovery/bloating and preserved subsequent phase; preservation of authoritative old needs and unrelated penalties, with original unusual digestion/obsolete fields retained in inactive compatibility data while active digestion is floored/clamped to 0–255; current tavern prices/menus/time retained as provisional adapters; and production awake/non-hot until actual sleep/warmth producers exist. [Resolved contract](S125_INTEGRATION_CONTRACT.md) defines fields and ordering. These supersede earlier pending-decision statements below. They approve the research contract's policies, not runtime implementation, S125 acceptance/merge or S115 sprint commitment.

December 12 S125 bound decision: after discussing the historical byte limit and the recovery/balance effects of raising it, the user accepted retaining the proposed 255 limits. Hunger/thirst saturate at exactly 255 (65280 fixed-point units), retaining fractional precision below the maximum; digestion saturates at 255. The existing S124 per-source penalty caps remain unchanged. This does not approve an aggregate-stat clamp, fractional consumption-underflow policy, or migration loss. Limits can be reconsidered through an explicit future design change informed by playtesting. No runtime change is included.

December 11 S125 interaction decision: the user approved explicit Eat and Drink actions in both chapters, removal of automatic provision consumption while waiting, use even when satisfied, and no extra action-time charge (ordinary unpaused time continues). Empty inventory does nothing. These are remake interaction adaptations, not established historical ST input/time rules. [S125 working contract](S125_INTEGRATION_CONTRACT.md) records them separately from still-pending stage, bound, phase and migration choices. No runtime change has been made.

December 12 S125 evidence: [consumption and compatibility follow-up](S125_RESEARCH_FOLLOWUP.md) executes candidate packet/flask routines, confirming digestion saturation at 255 and showing fractional need remainders survive integer underflow. Kroah's whole-number relief descriptions do not settle the fractional edge. Exact subtraction with a true zero floor remains an unapproved remake proposal. Startup/load phase and migration of previously legal wide secondary fields remain unresolved; research acceptance must not silently select them.

December 11 S124 decisions: after reviewing alternatives, the user approved capping each hunger/thirst penalty contribution at 255 and keeping bloating's 0-or-4 Speed penalty separately owned. These are remake adaptations, not candidate behavior. [Penalty contract and source reconciliation](S124_PENALTY_CONTRACT.md) records the candidate's byte wrap and shared-slot loss. Retain Kroah's documented 15-game-minute severe-penalty cadence despite the candidate's faster status path. No runtime implementation is approved by this research; S125 retains aggregation bounds, stage/phase, RNG integration and save/consumer decisions.

December 11: [S123 numerical evidence](S123_NUMERICAL_EVIDENCE.md) records candidate inclusive integer stage comparisons, startup phases and fractional overflow details against Kroah's canonical documentation. No runtime metabolism rule or adaptation is approved by that research. S125 owns reconciliation decisions before implementation; S124 owns penalty/recovery behavior.

| Area | Current departure / next verification |
| --- | --- |
| Calendar and time | S03 reconciles the ST start date, calendar, ordinary/accelerated clock and explicit pause policy; see S03_CLOCK.md. Service content and movement distance calibration remain separately owned. |
| Weather | Five combined conditions and hourly equal probabilities versus separate weather types, seasonal selection, durations and ambient temperature. |
| Storms | Cosmetic prototype timing; reconcile ordinary rain versus storm strength and documented frequency. |
| Stats and metabolism | S08 supplies fractional base/effective/displayed views, hidden Speed and typed Speed actions; see S08_STATS.md. Metabolism formulas, delusion producers and timed content remain separately owned. |
| Clothing and equipment | Not implemented; derive protection, warmth and modifiers from the ST reference. |
| Taverns | Existing 8-bit/ARX-informed prices, free water and simplified menus require ST reconciliation, including local price factors and friendship. |
| City geography | Tail of the Dog and the northern Dungeon entrance are now checked against ST markers 16 and 49; see `ST_LOCATION_CORRECTION.md`. Wider ARX geometry and other establishment identities still need ST validation. |

This decision establishes direction; it does not claim those systems have already been converted. The existing playable build remains a scaffold until each subsystem is reconciled and tested.

## Playtest UI choices — 2026-11-27

User approved always displaying SPD in the remake HUD on November 27. **Superseded November 30 for the upcoming S07 character-creation work:** the user now requests hidden Speed in the normal player UI. Remove the always-visible override during S07; keep Speed in the underlying model and preserve saved values and the supported reveal flag. Creation must not present Speed as a rolled or selectable portal attribute. Any playtest-only display must remain separate from normal play. This is a planned UI correction, not a claim that the current build has changed.

Dungeon geometry beyond the rendered neighborhood uses black background/fog without City sky contribution; that approved rendering choice is unchanged.

December 3 implementation follow-up: the local S07 slice now restores the normal HUD's persisted Speed reveal check in both chapters. Values and save fields are unchanged. This supersedes the planned-only implementation status above; player acceptance and integration remain outstanding.

## Approved S108 ordinary-door interaction — November 29, 2026

The three confirmed two-way S108 doorways use one persistent open state: E from either side opens the doorway for both directions, retained through crossing and save/load. This is an explicitly approved remake choice, not verified ST persistence behavior. Other directional, secret and service boundaries are unchanged. Evidence, limits and migration: [S108 door reconciliation](S108_DOOR_BEHAVIOR.md).

S112 December 5 research: [door lifecycle evidence and proposal](S112_DOOR_RESEARCH.md) finds no established closing rule in the reviewed evidence. User approved the recommendation on December 5: extend shared persistent opening, E-to-open and no closing only to individually reviewed ordinary two-way doors. Retain state across chapter travel and save/load; keep access checks directional and preserve S108. This is a remake adaptation. The candidate inventory is not semantic certification or blanket approval of its pairs; Dungeon content review and any documented exceptions remain required.

## Approved S06 movement calibration — November 30, 2026

The user chose to keep the playtested pace (six walking units per tile, approximately one real second at starting Speed 13) and finish the active tile after releasing movement without starting another. Apply the same calibration in City and Dungeon. These are approved remake choices, not measured ST tile timing. The documented ST walking-rate formula and 15x ordinary clock remain authoritative. See [S06 acceptance](S06_ACCEPTANCE_REVIEW.md).


## Amiga presentation reference - November 30, 2026

The user accepts Amiga visuals as a reference for creation/UI and opening presentation, using https://www.lemonamiga.com/game/alternate-reality-the-city. This permits Amiga-informed art direction; it does not replace the canonical ST City v2.0 mechanics or require pixel-identical recreation. Preserve the hidden-SPD decision and approved existing music choices. Compare song versions before selecting replacements; availability alone does not select a track for the game.

The page is cataloged as URL-only: direct retrieval returned HTTP 403. Indexed content identifies a screenshot gallery and music information/download at ExoticA; individual screenshots and songs have not been inspected or archived. Use the user-identified creation/UI screenshots for S07 refinement when accessible, and coordinate opening imagery/music with S26/S113. Archive available references and provenance before relying on them for implementation; record unresolved details explicitly.


November 30 screenshot follow-up: the user supplied three Amiga PNGs, now archived unchanged with hashes. See [creation/exploration/encounter observations](AMIGA_CITY_UI_REFERENCES.md). This supersedes the screenshot archival limitation above; full page and music files remain unarchived.
