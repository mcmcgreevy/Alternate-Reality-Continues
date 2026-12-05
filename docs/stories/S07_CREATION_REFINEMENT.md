# S07 — Character creation

December 5 follow-up: user reports all playtests passed. Their final correction requires SPD always hidden, including revealed saves and F7; that local correction supersedes reveal-dependent UI descriptions below. Accepted and merged December 5 in PR #153; S07 is Done. Earlier pending-acceptance text below is historical.
Parent: F07 (#14). Refined 2026-11-22; implementation handoff December 3. Local creation implementation is ready for focused player testing under the approved bounded contract linked below. Earlier readiness gaps are retained as research history; remaining historical qualifications are explicit adaptations, not undocumented defaults. Not yet accepted or merged.

## Player outcome

December 3 implementation follow-up: the user approved proceeding after correcting arrival to the Floating Gate. [Current implementation contract and player test](../S07_CREATION.md) supersede the readiness-only status and pending proposal below. Implementation is local and awaits focused player acceptance; the story is not Done.

December 3 kickoff: [production initialization matrix and remaining decisions](../S07_INITIALIZATION_REVIEW.md). The separately approved hidden-Speed HUD correction is implemented locally; complete creation remains gated and has not been accepted.
Create a source-grounded new character without replacing or rerolling an existing saved journey.

## Confirmed source contract
Archived Kroah characterCreation.html, Creation section:
- Six visible primary stats (Stamina, Charisma, Strength, Intelligence, Wisdom, Skill) and Hit Points each use 3 + three draws in inclusive 0..7, producing 3..24.
- Random copper wealth uses 63 + three draws in inclusive 0..63, producing 63..252.
- These are discrete sums, not uniform draws over the final ranges or a Gaussian approximation.
- Hidden starting Speed 13, alignment 128, unnoticeability 32, treasure finding 0; level 0 and experience 0.
- Three food packets, three water flasks, one gold coin in addition to rolled coppers; no weapon, armor or clothing.
- Sowings 29, Year 0, 06:00 via the existing clock. Do not implement a second calendar.
The source describes eight scrolling portal values; the seven upper values include HP, not hidden Speed.

## Research tasks before implementation
- Build an initialization matrix for every required production field: source-defined, derived with evidence, existing remake choice, or unresolved.
- Resolve initial maximum HP, missing secondary fields (including needs/rates and required experience), starting location/facing and modifier defaults from same-edition evidence. The Creation page alone does not settle all of these.
- Document portal roll/update/selection semantics and whether generation has shared/correlated draws. Deterministic software draw order is an adaptation unless historical order is verified.
- Preserve the approved tavern/Grimthorn experience, but do not infer that it authorizes an undocumented historical spawn. Present any real conflict with the portal/start flow explicitly before implementation.
- Define name input, cancel/new-game/load behavior, and when a new character replaces in-memory state. Propose no automatic overwrite of an existing save; saving remains an explicit action.
- Keep character creation randomness separate from continuing Dungeon gameplay. Define reproducible input sequences for tests without claiming to reproduce original random hardware timing.

## Acceptance examples for the settled contract
- Injected all-zero draws yield each upper value 3 and copper 63; maximum draws yield 24 and 252.
- Stat draw triple [0,3,7] yields 13; copper triple [0,31,63] yields 157. Verify exact sum behavior, not flaky sampled-distribution assertions.
- The HP roll initializes HP; it must not substitute for Speed or overwrite another primary stat. Maximum HP follows the separately verified initialization rule.
- Starting possessions and hidden values match the confirmed source; wealth normalization preserves total value through existing currency units.
- Confirming creates one complete valid journey; cancel leaves the current journey unchanged. Loading never rolls creation or adds starting supplies again.
- Newly created stats and supplies survive current-version save/load, with hidden Speed still hidden absent a supported reveal.
- Existing saves remain loadable and retain their existing stats/wealth rather than being 'corrected' into new-character defaults.
- Naming/portal behavior is usable by keyboard and preserves the approved presentation; defer opening-credit reconstruction to F26.

Dependencies: existing S08 state model, S03 clock, F01 effects and S02 persistence. No full item system is required merely to represent the existing food/water counts; do not pull equipment or metabolism simulation into creation. Coding waits for closure of the specific initialization gaps.


## November 30 decision: restore hidden SPD in normal play

The user supersedes the November 27 always-visible HUD choice. During S07, remove the normal UI override while retaining Speed calculations, saved values and supported reveal state. Do not show Speed as a rolled/selectable creation attribute. Any diagnostic display must be explicitly separate from normal play.

Acceptance: a new unrevealed character has no SPD field in creation or normal player stats; an unrevealed existing save remains hidden after load without changing its Speed value; a supported revealed state survives save/load and retains the intended reveal behavior. Check City and Dungeon UI. This records future work; no runtime change is made by this refinement.

Additional comparison lead: Robert Hagenstrom's FAQ v1.05, https://gamefaqs.gamespot.com/atari8bit/575500-alternate-reality-the-city/faqs/1531. Listed under Atari 8-bit but discusses multiple editions. Check each claim's platform and corroborate against archived ST evidence; it does not replace Kroah's baseline. User is also researching creation; incorporate supplied findings before settling unresolved flow decisions.


## Amiga presentation reference - November 30, 2026

The user accepts Amiga visuals as a reference for creation/UI and opening presentation, using https://www.lemonamiga.com/game/alternate-reality-the-city. This permits Amiga-informed art direction; it does not replace the canonical ST City v2.0 mechanics or require pixel-identical recreation. Preserve the hidden-SPD decision and approved existing music choices. Compare song versions before selecting replacements; availability alone does not select a track for the game.

The page is cataloged as URL-only: direct retrieval returned HTTP 403. Indexed content identifies a screenshot gallery and music information/download at ExoticA; individual screenshots and songs have not been inspected or archived. Use the user-identified creation/UI screenshots for S07 refinement when accessible, and coordinate opening imagery/music with S26/S113. Archive available references and provenance before relying on them for implementation; record unresolved details explicitly.


Screenshot intake: three user-supplied Amiga images are now archived unchanged. See [visual observations](../AMIGA_CITY_UI_REFERENCES.md) for creation, exploration and encounter layouts. Screenshot archival is no longer blocked; full-page/music archival remains outstanding. Still images do not settle creation timing or rules.

## December 1 player-flow research

The supplied walkthrough gives S07 a concrete player journey: choose New, enter a name, watch the values cycle at the portal, then move forward to commit the roll and enter the City. The [Datasoft guidebook, Character Decision Menu and Entering The City](https://colorcomputerarchive.com/repo/Documents/Manuals/Games/Alternate%20Reality%20-%20The%20City%20%28Datasoft%29.pdf#page=6) corroborates N, a name of up to 31 letters followed by Return, and Up Arrow to cross. It also describes E for returning characters, who bypass the portal. Treat the guidebook as cross-edition evidence pending verification on the ST v2.0 candidate. The already archived ST/Mac/PC Survival Handbook supports timing entrance for a favorable roll. The exact ST input bindings, naming constraints, roll sampling, and arrival tile/facing remain open.

Use Kroah's 3–24 range for each visible stat and HP and 63–252 for copper. The walkthrough's rough 3–20 range, Secret Name, temporary-character option, disk rules, and progression/advice claims are edition-sensitive and supply no new S07 requirements. See the [source register](../SOURCES.md#december-1-character-creation-flow).
