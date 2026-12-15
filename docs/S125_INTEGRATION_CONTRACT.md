# S125 — Food/water integration contract (in progress)

December 14 update. The [S115 adaptation](SOURCE_BASELINE.md) pauses hunger accumulation and replaces the hunger label while Bloated, preserving saved hunger.

Acceptance update, December 12: the user accepted S125 and authorized merging PR #172 provided testing was complete. The 217 combined research checks passed again; this research-only change requires no additional gameplay playtest. Publication is tracked by PR #172. This acceptance supersedes the pending-acceptance wording retained below. S115 remains uncommitted and the sprint stays open.

Updated December 12, 2026. Research under [S125 #168](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/168), following accepted [S123 evidence](S123_NUMERICAL_EVIDENCE.md) and [S124 penalty contract](S124_PENALTY_CONTRACT.md). The user approved all six remaining policy recommendations. The contract and executable research examples are ready for review; S125 acceptance/merge is still outstanding. No runtime implementation is included. S115 remains uncommitted. The sprint remains open through December 16.

## Decision register

| Topic | Status and alternatives |
| --- | --- |
| Explicit provision use | **Approved December 11:** Eat and Drink in both chapters; remove automatic use while waiting; allow use when satisfied; no extra action-time charge, ordinary unpaused time continues; empty inventory does nothing. |
| Stage endpoints | **Approved December 12:** candidate integer comparisons: normal through integer 16, then hunger 17/49/97 and thirst 17/33/57. Fractions do not change the integer stage. |
| Need/digestion maxima | **Approved December 12:** retain the proposed 255 caps for the current design: hunger/thirst maximum exactly 255 (65280 raw units), preserving 1/256 precision below it; digestion maximum 255. After discussing the historical byte constraint and gameplay consequences of larger limits, the user accepted keeping 255. Candidate digestion saturation is observed; exact need saturation is a remake choice rather than candidate fractional overflow. Existing S124 per-source penalty caps remain approved. No new aggregate-stat cap is implied. |
| Fractional consumption relief | **Approved December 12:** exact subtraction with a true zero floor, unlike candidate integer-byte underflow retaining a fraction. |
| First-update phase and immediate status | **Approved December 12:** first accumulation and severe penalty event 15 game minutes after new-character creation or legacy migration; preserve the remaining phase on subsequent load/travel. Immediate recovery/bloating evaluation after consumption and authoritative need changes. No separate gameplay status polling clock. |
| Legacy needs | **Approved December 12:** preserve authoritative numeric hunger/thirst as whole points, not reset/rescale. Retain the existing version-3 neutral migration. New owned penalties start at zero; unrelated generic penalties remain unchanged. |
| Legacy secondary digestion | **Approved December 12:** preserve original digestion and obsolete shadows in compatibility data; active digestion is floor(original), clamped to 0–255. Absent digestion means zero. Previously legal fractional/wide values remain loadable. |
| Temporary external producers | **Approved December 12:** retain current tavern prices, menus and transaction time as provisional S16 adapters with ST relief/digestion. Production remains awake/non-hot until actual sleep/warmth producers exist; explicitly test injected contexts. Accelerated time is not sleep and prototype Hot weather is not character Hot warmth. |
| Aggregate primary stats | **Existing S08 formula retained:** sum independently owned penalties without byte clamping; effective = integer(base) + bonus − generic − hunger − thirst − bloating. Keep walking rate's existing 0–36 clamp. No new aggregate 255 cap. |

All six policy questions are resolved by the user's “Approve all six.” Architecture details below implement those choices in the research contract; they do not authorize starting S115 or merging S125.

The [independent research follow-up](S125_RESEARCH_FOLLOWUP.md) preserves the evidence and alternatives that informed these decisions, including candidate fractional relief and previously legal wide secondary fields. Its earlier pending-decision statements are superseded by this register.

## Source-backed consumption rules

Unchanged archived Kroah ST v2.0 pages: `characterItems.html` (Food Packet/Water Flask), `characterMetabolism.html` (Hunger/Thirst/Digestion), `establishmentsTaverns.html` (food/drink tables and remarks), and `characterStats.html` (effective stat and walking formulas). S123/S124 supply candidate and source-boundary evidence. These are locally cataloged sources; no new download is required.

Use fixed-point need units (256 per whole point). Kroah gives packet hunger relief 16 and digestion +28, and flask thirst relief 15 and digestion +14. **Approved remake arithmetic:** subtract 4096/3840 raw units and floor at zero. Candidate probes instead show integer-byte-only subtraction, retaining a fractional remainder on underflow (15.5 hunger becomes 0.5 after a packet); the remake produces zero. Both subtract identically when full relief fits. Consumption decrements exactly one corresponding provision. Overconsumption still adds full digestion even if little or no need is relieved, saturating at 255.

Kroah specifies ordinary accumulation +128 fixed-point units per 15 game minutes for each need; asleep +64; hot adds 20 to thirst. Compose the documented sleep reduction and hot increment additively: asleep+hot gives hunger 64, thirst 84. Digestion decreases by 3, floored at zero. S123 tested supplied rate arithmetic, not the original producer lifecycle. Bloating threshold is digestion >=128, with separately owned 0-or-4 Speed penalty per S124.

## Complete current producer/read inventory

| Location / path | Required S115 treatment |
| --- | --- |
| `original_world.gd` initial `needs`; `new_journey.gd` neutral needs and character digestion/rates | One metabolism owner; neutral approved new characters; no separate character digestion/rate copy that can diverge. Legacy fixture construction must explicitly initialize owner state. |
| `_finish_clock_advance` prototype +1 per 60/30 minutes, cap 100 | Replace with chronological 15-minute events; eliminate prototype writes entirely. |
| `order_tavern` | Existing location/menu-hour/funds checks stay; apply table below through one consumption service after the paid service duration, atomically with payment and provision grants. Failed preparation must leave clock, RNG, wallet, inventory and metabolism unchanged. |
| `wait_minutes` | Keep time advance; remove automatic food/water depletion under the approved interaction decision. |
| `secondary_stat_snapshot` / `set_secondary_stat` | Route hunger, thirst, digestion and their rate views through the owner. Validate before mutation; read requests never consume RNG or advance phase. No shadow `character` fields. |
| `needs_text`, HUD and provision display | Named accepted stages plus bloating and inventory feedback; always hide Speed. Use owner state, no old >=8 status predicate. |
| `CharacterStats.primary_snapshot`, world stat views and walking | Include separate owned contributions in the composed view. Do not copy their sum into persisted generic penalties. Preserve delusion overrides and hidden Speed policy. |
| `advance_movement_clock`, direct `walking_speed`, `begin_travel` and travel update | Merge timed bonus and metabolism penalty transitions into one chronological speed trace; integrate distance piecewise, including an interval that crosses recovery or severe-penalty events. Preserve existing active-tile and zero-speed behavior. |
| `save_snapshot`, `_validated_save`, `load_game` | New explicit schema and detached candidate validation; atomic commit only after all existing and new state passes. |
| chapter transition | Carry the same owner, phases and RNG across both directions; no local chapter initialization, grant or reset. |
| `main.gd` input dispatch | Two explicit labeled actions, suggested F=Eat and J=Drink (currently unused), visible help and empty-stock feedback. No key autorepeat; respect creation/modals/pause and existing active-travel interaction restrictions. Tavern and exploration both expose the actions. |
| legacy `world.gd` prototype | OriginalWorld overrides relevant services/persistence; do not rewrite the separate version 1/2 prototype or reinterpret its inventory Bread as a Food Packet. |

The public generic stat setters are integration surfaces even though no production hunger/thirst spell currently invokes them. Future curing spells must use the same owner, never an additional dictionary.

### Every current tavern item

| Item ID | Hunger relief | Thirst relief | Digestion addition | Provision grant |
| --- | ---: | ---: | ---: | --- |
| chili | 6 | 0 | 12 | none |
| pemmican | 4 | 0 | 8 | one food packet |
| food_packet | 0 | 0 | 0 | one food packet |
| soup | 8 | 0 | 16 | none |
| sandwich | 8 | 0 | 16 | none |
| water_flask | 0 | 0 | 0 | one water flask |
| water | 0 | 8 | 0 | none |

All existing relief amounts match Kroah's named items. The missing behavior is meal digestion (twice the food's stated hunger relief). Buying a packet/flask does not consume it; Pemmican's consumed portion adds 8 digestion and its extra packet remains inventory. Ordinary tavern water has no digestion increment; a consumed flask adds 14. Current menu has no alcoholic drinks; alcohol is not silently implemented. Prices, free-water policy, menu schedule and service durations remain explicitly approved provisional adapters, with full reconciliation owned by S16.

## Integration design and remaining timing reconciliation

Keep GameClock's integer game-microsecond timeline and ordinary/accelerated conversion unchanged. Metabolism receives elapsed game time once; no multiplier inside metabolism. Pause advances nothing and collects no backlog. One large interval and subdivisions with the same timestamped inputs must give identical state, RNG draws, effect state and walking distance.

Current EffectClockAdapter previews the entire effects interval and commits it before the world's end-of-interval need update. That cannot remain the complete integration algorithm: metabolism must see effects at each event time, and movement must see each penalty transition. S115 needs a combined detached transaction, merging effect deadlines/owner events and metabolism deadlines in timestamp order before any live commit or observer notification. Preserve S30 owner-event-before-timer ordering at equal timestamps. Within a due metabolism tick: accumulation and digestion decay, normal-stage recovery/bloating resolution, then hunger penalty followed by thirst penalty. Never trigger penalty draws from rendering or consumption alone.

At equal timestamps, already queued external commands execute in insertion order before effect timers and metabolism. Preserve S30 owner ranks within the effect dispatcher. A command received after advance returns cannot retroactively precede that boundary's tick; immediate use occurs at the settled current timestamp. Tavern service completion follows all due events through its charged interval, then applies the meal. These distinctions are covered in the executable contract. Current frame-based random-facing arrival remains after that frame's clock advance; do not infer a new physical-arrival scheduler or unconditional frame-rate/position invariance.

RNG adapter `metabolism-byte-v1` consumes exactly one `RandomNumberGenerator.randi()` result and uses its low eight bits; it does not replace `godot-4.5-pcg32-v1` or reseed it. Hunger then thirst follows S124; rejection target 7 consumes another byte, even if the eventual contribution is capped. Existing `next_facing()` retains its implementation and shares the saved stream in command order. UI reads, empty use, migration and chapter travel consume no draws. Godot checks cover restore/continuation; injected-byte fixtures cover event ordering, not PCG reproduction.

## Save schema and migration obligations

Advance original-route top-level version to 10. Keep existing geometry revision, clock, effects, gameplay_random, doors, chapter and travel validations. Versions 3–9 remain accepted through their existing migrations; version 1/2 is a different legacy prototype and remains outside this loader.

`metabolism` payload version 1 has exactly: `version`; integer `hunger_raw`/`thirst_raw` (0–65280); integer `digestion` (0–255); named seven-entry `hunger_penalties`/`thirst_penalties` (0–255 each); `bloating_speed_penalty` (0 or 4, consistent with digestion); `tick_remaining_game_microseconds` (1–900000000); and `rate_context` with boolean `asleep`/`hot`. Initial context is false/false. Derived rates are not separately persisted. Remaining time avoids an unrepresentable future absolute deadline near the clock ceiling. Accumulation and penalties share this phase. No tick at zero elapsed; repeated endpoints cannot replay. Normal-stage owned penalties must be zero; reject inconsistent version-10 payloads instead of silently repairing them.

Retain `needs.hunger`/`needs.thirst` as exactly two validated numeric compatibility views (`raw / 256`), not competing owners. Require exact agreement with raw fields. Remove character hunger/thirst/digestion/hunger_rate/thirst_rate shadows from active character storage; unrelated fields remain.

Preserve those original shadow values and extra need entries in `metabolism_legacy` with exactly `version:1`, `source_save_version` (3–9, or 0 for a new character), `character_fields` and `extra_needs`. New characters have empty dictionaries. Character-field keys are restricted to the five removed fields, with finite numeric values 0–1000000 as previously accepted. Extra needs exclude hunger/thirst and retain previously legal integers 0–100. Preserve originals without rounding in this inactive record; never use it for gameplay or RNG. Active digestion is `min(255, floor(original))`, absent means zero. Preserve authoritative need numbers; do not infer them from obsolete shadows. Validate the legacy record on every load and preserve it on resave. Existing world validation runs before this migration; unrelated extensions, effects, doors, clock and RNG stay under their existing validation/ownership.

| Existing version | Preserve before adding metabolism |
| --- | --- |
| 3 | Existing neutral needs/provisions and silver/copper defaults, original position/character/doors; reconstructed clock and default RNG. |
| 4 | Existing needs/provisions, weather-seed fallback and reconstructed clock; default RNG. |
| 5–6 | Existing exact clock; existing pre-effects migration; default RNG. |
| 7 | Exact clock and validated effects; default RNG. |
| 8 | Exact clock/effects/gameplay RNG; existing legacy geometry normalization. |
| 9 | Exact clock/effects/RNG and explicit supported geometry revision. |

Existing version checks reject smuggled effects/RNG/revision payloads in downgraded saves. Extend that rule: version <=9 with a metabolism payload must reject, never silently discard continuation state. On version 10 validate all fields, integer/finite domains, exact keys, contribution names, phases and cross-field consistency before touching live world, external input dictionary or RNG. Reject future versions. New-character neutral state differs from migration: no saved need reset, reroll, reposition or penalty erasure. Preserve the ordinary conversion remainder.

## External dependencies and delivery assessment

Rate context is sampled at each accumulation tick; do not reset the phase or prorate an unfinished tick on a context change. The research timeline may supply prequeued consumption events to test boundary ordering; production provision input is synchronous and does not create a new persisted future-consumption queue. Effect-owner queues retain their existing persistence. Use F for Eat and J for Drink with labeled help, subject to the existing modal/travel input guards.

S16 owns full tavern pricing, service/menu economics and alcohol offers. S119 owns warmth from weather/clothing; inn/sleep producers and S116 own sleep/fatigue integration. The combined metabolism interface can accept explicitly timestamped awake/asleep and hot/not-hot inputs without inventing those systems. S115 must test those injected rates; normal production stays awake/non-hot until an approved producer supplies them. Accelerated time alone never means asleep. Shared behavior applies in both chapters; no Dungeon-specific exception found in this bounded review.

S115 integration is broader than adding two buttons: one state owner, combined timeline/transaction, movement trace, all seven menu adapters, atomic save migrations, UI, regressions and player acceptance. The completed research estimate and readiness recommendation are in [S115 delivery sizing](S115_DELIVERY_SIZING.md). The current sprint commitment gate remains an accepted contract and credible tested playable handoff by December 14, leaving December 15–16 for player acceptance, corrections and publication.

## Research checks completed and required next

`python tools/check_s125_sources.py` verifies four canonical HTML hashes and all seven current menu adapters; 46 arithmetic checks illustrate the approved exact-subtraction relief and source amount distinctions. `--write` deliberately refreshes the inventory. This is source-linked transcription and remake arithmetic, not execution of original consumption instructions. The separate original-code probe preserves candidate residual-fraction observations unchanged.

`tools/godot/Godot_v4.5.1-stable_win64_console.exe --headless --path . --script tests/test_s125_rng_contract.gd` passes 486 checks against Godot 4.5.1 using three seeds. It verifies one raw draw per byte, interleaving with the existing facing method, decimal-string seed/state JSON restoration and subsequent byte/facing continuation. It does not claim exact ST RNG compatibility, statistical testing, or production metabolism integration. Use isolated APPDATA `tools/appdata-s125-research` to protect player saves.

`python tools/check_s125_integration.py` passes 217 executable research checks: all accepted stage boundaries, capped accumulation, exact fractional relief, empty/satisfied use, additive sleep/hot rates, source-scoped recovery, capped-target draw consumption, effect/consumption/tick ordering, irregular time partitions and repeated endpoints, three hand-calculated movement cases, late-failure rollback including byte cursor, seven tavern transactions and failed purchases, clock ceiling, legacy-data preservation for versions 3–9, version-10 JSON continuation, and invalid schemas/domains/views.

The model deliberately uses injected random bytes and a supplied event timeline. It is not the PCG implementation, the real effect scheduler, a player interface or the complete Godot loader. Its legacy projection starts **after** existing version-specific validation; the 104-check Godot audit supplies evidence for that boundary. Existing S30 timing passes 157 checks; the 486-check RNG audit covers the actual Godot stream. These layers establish the contract without claiming production integration has passed.

S115 must port the expectations to its actual runtime, retaining the existing pause/mode and chapter-continuity guarantees, and verify atomic full-envelope validation and movement/input behavior in Godot. A future failing runtime check cannot be waived because this reference model passed. S125 policy questions are resolved and research is ready for acceptance; issue closure and merge still require that acceptance.
