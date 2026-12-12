# S125 — Food/water integration contract (in progress)

December 11, 2026. Research under [S125 #168](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/168), following accepted [S123 evidence](S123_NUMERICAL_EVIDENCE.md) and [S124 penalty contract](S124_PENALTY_CONTRACT.md). This document is a working contract, not runtime implementation or completed acceptance. S115 remains uncommitted. The sprint remains open through December 16.

## Decision register

| Topic | Status and alternatives |
| --- | --- |
| Explicit provision use | **Approved December 11:** Eat and Drink in both chapters; remove automatic use while waiting; allow use when satisfied; no extra action-time charge, ordinary unpaused time continues; empty inventory does nothing. |
| Stage endpoints | **Awaiting answer:** recommend candidate integer comparisons (normal through integer 16, then hunger 17/49/97 and thirst 17/33/57) to disambiguate Kroah's overlapping endpoints. Alternative: printed 16/48/96 and 16/32/56 as stage starts. |
| Need/digestion maxima | **Approved December 12:** retain the proposed 255 caps for the current design: hunger/thirst maximum exactly 255 (65280 raw units), preserving 1/256 precision below it; digestion maximum 255. After discussing the historical byte constraint and gameplay consequences of larger limits, the user accepted keeping 255. Candidate digestion saturation is observed; exact need saturation is a remake choice rather than candidate fractional overflow. Existing S124 per-source penalty caps remain approved. No new aggregate-stat cap is implied. |
| First-update phase and immediate status | **Proposed:** first accumulation and severe penalty event 15 game minutes after new-character creation or legacy migration; immediate recovery/bloating evaluation after consumption and authoritative need changes. No separate gameplay status polling clock. Alternative: reproduce candidate startup offsets and delayed status cadence, whose new/load lifecycle is not established. |
| Legacy needs | **Proposed:** preserve existing numeric hunger/thirst values as whole points, not reset or rescale. New owned penalties start at zero; preserve unrelated generic penalties. Alternative: translate old prototype stages into new stages, changing saved numerical values. |
| Legacy secondary digestion | **Unresolved after audit:** existing loader accepts fractional digestion and values up to 1,000,000. The earlier proposed rejection outside integer 0–255 would break that compatibility. Choose an explicit lossless legacy-data record plus normalized active value, or deliberate rejection; do not silently clamp or discard. Normal new-journey value is zero. |
| Temporary external producers | **Proposed:** retain current tavern prices, menus and transaction time as explicitly provisional S16 adapters while using ST relief/digestion; normal/awake metabolism until S119 warmth and inn/sleep producers exist, with explicit tested hot/sleep inputs. Do not equate prototype weather label Hot with character warmth Hot. |
| Aggregate primary stats | **Recommended from existing formula:** sum independently owned penalties without byte clamping; effective = integer(base) + bonus − generic − hunger − thirst − bloating. Keep walking rate's existing 0–36 clamp. This retains existing S08 effective-stat semantics; no new aggregate 255 cap. |

Unanswered choices are blocking acceptance. Fixtures must label any proposal-specific expectations; they cannot turn an assumption into approval.

December 12 [independent research follow-up](S125_RESEARCH_FOLLOWUP.md) adds original consumption evidence and a current-save compatibility audit. Digestion saturation at 255 is now observed in the candidate. Fractional relief and previously accepted wide secondary values require reconciliation; the draft proposals below are not silently adopted.

## Source-backed consumption rules

Unchanged archived Kroah ST v2.0 pages: `characterItems.html` (Food Packet/Water Flask), `characterMetabolism.html` (Hunger/Thirst/Digestion), `establishmentsTaverns.html` (food/drink tables and remarks), and `characterStats.html` (effective stat and walking formulas). S123/S124 supply candidate and source-boundary evidence. These are locally cataloged sources; no new download is required.

Use fixed-point need units (256 per whole point). Kroah gives packet hunger relief 16 and digestion +28, and flask thirst relief 15 and digestion +14. **Proposed arithmetic, awaiting reconciliation:** subtract 4096/3840 raw units and floor at zero. December 12 candidate probes instead show integer-byte-only subtraction, retaining a fractional remainder on underflow (15.5 hunger becomes 0.5 after a packet). Both subtract identically when the full relief fits. Consumption decrements exactly one corresponding provision. Overconsumption still adds the full digestion amount even if little or no need is relieved; candidate digestion saturates at 255. The approved satisfied-use interaction permits this consequence.

Kroah specifies ordinary accumulation +128 fixed-point units per 15 game minutes for each need; asleep +64; hot adds 20 to thirst. Digestion decreases by 3, floored at zero. Hot-plus-sleep inputs require a named composition rule in the accepted contract. S123 tested supplied rate arithmetic, not the original producer lifecycle. Bloating threshold is digestion >=128, with separately owned 0-or-4 Speed penalty per S124.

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

All existing relief amounts match Kroah's named items. The missing behavior is meal digestion (twice the food's stated hunger relief), not a need to replace every menu value. Buying a packet/flask does not consume it; Pemmican's consumed portion adds 8 digestion and its extra packet remains inventory. Ordinary tavern water has no digestion increment; a consumed flask adds 14. Current menu has no alcoholic drinks; alcohol is not silently implemented. Prices, free-water policy, menu schedule and service durations remain provisional pending explicit adapter approval, owned by S16.

## Integration design and remaining timing reconciliation

Keep GameClock's integer game-microsecond timeline and ordinary/accelerated conversion unchanged. Metabolism receives elapsed game time once; no multiplier inside metabolism. Pause advances nothing and collects no backlog. One large interval and subdivisions with the same timestamped inputs must give identical state, RNG draws, effect state and walking distance.

Current EffectClockAdapter previews the entire effects interval and commits it before the world's end-of-interval need update. That cannot remain the complete integration algorithm: metabolism must see effects at each event time, and movement must see each penalty transition. S115 needs a combined detached transaction, merging effect deadlines/owner events and metabolism deadlines in timestamp order before any live commit or observer notification. Preserve S30 owner-event-before-timer ordering at equal timestamps. Within a due metabolism tick: accumulation and digestion decay, normal-stage recovery/bloating resolution, then hunger penalty followed by thirst penalty. Never trigger penalty draws from rendering or consumption alone.

An external action at an already processed boundary cannot retroactively precede that boundary's tick. Action ordering must distinguish a command queued before advancing to its timestamp from one received after advance returns. Tavern service completion follows all due events through its charged interval, then applies the meal. This preserves current transaction placement and prevents a meal from escaping time already spent hungry. Exact tie behavior must be covered in fixtures before final acceptance.

RNG adapter proposal: `metabolism-byte-v1` consumes exactly one `RandomNumberGenerator.randi()` result and uses its low eight bits; it does not replace `godot-4.5-pcg32-v1` or reseed it. Hunger then thirst follows S124; rejection target 7 consumes another byte. Existing `next_facing()` retains its own implementation and shares the saved stream in chronological command order. UI reads, empty use, migration and chapter travel consume no draws. Verify against actual Godot restore/continuation as well as injected-byte fixtures; do not equate Python RNG or candidate ST sequences with Godot.

## Save schema proposal and migration obligations

Advance original-route top-level version to 10. Keep existing geometry revision, clock, effects, gameplay_random, doors, chapter and travel validations. Versions 3–9 remain accepted through their existing migrations; version 1/2 is a different legacy prototype and remains outside this loader.

Proposed `metabolism` payload version 1: integer `hunger_raw`, `thirst_raw`; integer `digestion`; named seven-entry `hunger_penalties` and `thirst_penalties` (0–255 each); `bloating_speed_penalty` (0 or 4, consistent with digestion if immediate-status choice accepted); and exact remaining interval `tick_remaining_game_microseconds` (1–900000000). Remaining time avoids an unrepresentable future absolute deadline near the clock ceiling. Save both accumulation and penalties on this shared phase only if the phase proposal is approved. No tick at zero elapsed; repeated boundary cannot replay.

Retain `needs.hunger`/`needs.thirst` as validated compatibility views in whole-point numbers (`raw / 256`), not competing owners. In version 10 require exact agreement with raw fields. Remove migrated character hunger/thirst/digestion/rate shadows from canonical output; any unrelated secondary fields remain. Exact policy for unexpected legacy shadow fields must be settled before acceptance.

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

S16 owns full tavern pricing, service/menu economics and alcohol offers. S119 owns warmth from weather/clothing; inn/sleep producers and S116 own sleep/fatigue integration. The combined metabolism interface can accept explicitly timestamped awake/asleep and hot/not-hot inputs without inventing those systems. S115 must test those injected rates; normal production stays awake/non-hot until an approved producer supplies them. Accelerated time alone never means asleep. Shared behavior applies in both chapters; no Dungeon-specific exception found in this bounded review.

S115 integration is broader than adding two buttons: one state owner, combined timeline/transaction, movement trace, all seven menu adapters, atomic save migrations, UI, regressions and player acceptance. A complete estimate remains pending contract decisions and integration fixtures. Do not commit or split S115 on the strength of this draft. The decision gate is an accepted contract and credible tested playable handoff by December 14, leaving December 15–16 for player acceptance, corrections and publication.

## Research checks completed and required next

`python tools/check_s125_sources.py` verifies the captured inventory of four canonical HTML hashes and all seven current menu adapters; 46 arithmetic checks illustrate the proposed exact-subtraction relief and source amount distinctions. `--write` deliberately refreshes the inventory. This is a source-linked transcription and proposal comparison, not execution of original consumption instructions. The separate December 12 original-code probe demonstrates candidate residual fractions; the comparison examples do not approve a deviation. Stage/max/phase choices remain open.

`tools/godot/Godot_v4.5.1-stable_win64_console.exe --headless --path . --script tests/test_s125_rng_contract.gd` passes 486 checks against Godot 4.5.1 using three seeds. It verifies one raw draw per byte, interleaving with the existing facing method, decimal-string seed/state JSON restoration and subsequent byte/facing continuation. It does not claim exact ST RNG compatibility, statistical testing, or production metabolism integration. Use isolated APPDATA `tools/appdata-s125-research` to protect player saves.

Remaining fixture requirements after policy answers (the December 12 audit now supplies current-version observations, not a version-10 migration):

- Accepted stage boundaries immediately below/at/above each transition, fractional saturation and zero-floor consumption.
- Supplied input timelines combining effect expiry, consumption, accumulation, recovery, bloating and hunger/thirst draws; whole interval versus irregular partitions and repeated endpoints. Include before-boundary and after-boundary commands distinctly.
- Piecewise movement when bloating clears at a tick, when severe penalties target Speed, and when Physical Speed expires at the same time. Preserve unrelated bonuses and generic penalties.
- All save versions 3–9, full version-10 JSON continuation, downgraded payloads, unknown fields/versions, missing contributions, noninteger/nonfinite values, inconsistent views/bloating and invalid phase. Every failure leaves live state, RNG and caller input unchanged.
- Existing scalar character digestion/rate/shadow fields: identify valid conversion and explicit reject/preserve decisions; do not hide migration loss in a default.
- Clock-ceiling remainder, no catch-up after pause, mode changes that do not reset phase, both chapter transitions, empty and satisfied explicit use, tavern purchase atomicity and no wait auto-consumption.

S125 stays In Progress until these fixtures, the accepted decisions and full-delivery sizing are complete. Passing the initial checks does not make the contract Done.
