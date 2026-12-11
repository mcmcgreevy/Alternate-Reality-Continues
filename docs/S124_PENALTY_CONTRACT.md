# S124 — Hunger, thirst and bloating penalty contract

December 11, 2026. The user accepted S124 and explicitly authorized its merge. [S124 #167](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/167) delivers the research and executable contract examples; publication is tracked in [PR #171](https://github.com/mcmcgreevy/Alternate-Reality-Continues/pull/171). No production gameplay or save fields changed. The two adaptations below are approved; S125 integration decisions remain separate. The sprint remains open.

## Approved decisions and canonical precedence

After reviewing both alternatives, the user selected:

1. **Cap each hunger/thirst penalty contribution at 255**, rather than reproduce candidate byte overflow from 255 to 0.
2. **Track bloating separately** as a 0-or-4 Speed penalty, so recovery removes only bloating's contribution and preserves other penalties.

These are approved remake adaptations, not claims about historical behavior. The aggregate effective-stat limit remains S125's decision; separate ownership must survive any eventual aggregate clamp. For example, an unrelated penalty of 254 must still be 254 after bloating clears, regardless of how the combined active penalty is bounded.

Kroah explicitly specifies a 50% severe hunger/thirst penalty chance **every 15 game minutes**. Retain that interval under the standing canonical-source policy. The candidate's much faster status-driven attempts are a documented contradiction, not an override. This cadence choice follows existing source precedence and does not require inventing a new rate.

## Sources and experiment boundaries

Unchanged, cataloged Kroah ST City v2.0 `characterMetabolism.html` (Hunger/Thirst/Digestion), `characterStats.html` (seven primary stats, including hidden Speed) and `technicalNotes.html` (separate generic/hunger/fatigue/thirst penalty bytes for each primary stat). Their hashes are checked by the probe against the existing catalog. Source material is not modified and no new download is used.

Candidate archive SHA-256: `1ee57ea2362345c6b6389f4ff5c813ea1c4ca311311d6d503ea7d507368a9000`. The inherited probe checks module 05 SHA-256 `8dcd198113217567d412f50af3ce7b2dd33a8981d14a8cde5b8545b319e56190` before execution. The candidate is independently archived ST v2.0 evidence, not proven byte-identical to Kroah's disk. [S123 numerical evidence](S123_NUMERICAL_EVIDENCE.md) remains the phase/stage input.

The probe executes original random-byte generation, bounded sampling, penalty application, table-dispatched recovery and bloating transitions using synthetic RAM. Cached RNG words are supplied as fixture inputs to reach specific outcomes; no random return values or original instructions are patched. A persistent instruction observer records random bytes and enforces fragment boundaries, preventing translated-block reuse from running into unrelated code. An initial harness run overran a changing fragment boundary; the observer correction was made before the captured passing run. No whole-engine, display/OS, player input or production save simulation is claimed.

```powershell
# Existing extracted modules and pinned Unicorn 2.1.4 dependencies are required.
# If absent, first use python tools/extract_s29_st_evidence.py.
$env:PYTHONPATH = 'tools/reference/s29-python'
python tools/probe_s124_penalties.py
python tools/check_s124_contract.py
```

The first command compares original-code execution with [captured observations](../tests/fixtures/s124_penalty_results.json). `--write` regenerates the fixture for deliberate evidence updates. The second runs 565 independent contract checks; it is a research example, not imported by the game.

## Original-code findings

| Question | Evidence and result |
| --- | --- |
| Random gate | `$2294..229a` calls the byte generator `$1c04`; low-byte values 0–127 do nothing, 128–255 proceed. This is a 128/256 gate under uniform byte outcomes. A failed gate consumes one byte and no target draw. No statistical claim of perfect independence of the candidate generator is needed. |
| Target selection | `$229c..22ac` calls `$2ce0` with maximum 6/minimum 0. It masks a random byte with 7 and rejects 7 until 0–6 is obtained. Actual candidate draws `[128,7,53]` produce a successful gate, rejected target 7, then target 5. |
| Target domain/order | Seven slots, stride 10 bytes: Strength, Intelligence, Wisdom, Skill, Stamina, Charisma, Speed. Executed every target for hunger and thirst; hidden Speed is included. Never substitute the differently ordered runtime `PRIMARY` list without an explicit name mapping. |
| Overflow | `$22ac` increments a byte without saturation: a targeted 255 becomes 0. The approved remake contract caps at 255 instead. |
| Recovery | `$22c4` clears only all seven hunger slots; `$22dc` clears only all seven thirst slots. Neither consumes RNG or clears generic/fatigue/bonus contributions. |
| Intermediate stages | Original table dispatch preserves accumulated penalties between the recovery and severe stages; leaving Starving/Parched alone does not remove them. Recovery occurs in the normal/recovery stage. Exact numerical stage adoption remains S125 reconciliation of S123 evidence. |
| Bloating | `$1f52..1f84` sets a state bit and adds 4 once at digestion >=128; repeated status evaluations do not stack. Below 128 it subtracts 4 once and clears the flag. No RNG is consumed. |
| Shared-field saturation | Candidate generic Speed penalty 254 becomes 255 with bloating, then 251 after clearing; pre-existing points are lost. Approved separate contribution ownership avoids that loss. |

### Cadence contradiction

With the same original status gate as S123, 3,600 ordinary scheduler observations enter the status body 60 times. Running the actual severe hunger then thirst fragments at those entries consumes 187 original random bytes for the fixed seed fixture. Splitting observations into 12+58+3530 yields identical contributions, RNG state and byte sequence. Under accelerated mode, 15 observations give 15 status entries and 47 bytes, also invariant to 1+4+10 grouping.

The ordinary result corresponds to a status evaluation every 15 game seconds at the nominal serviced-clock rate established by S32, versus Kroah's penalty attempt every 15 game minutes. The located callbacks contain no further interval throttle. The experiments isolate the gate and hunger/thirst dispatch and keep other statuses neutral; they do not prove every possible external call context. Nevertheless this is concrete conflicting candidate evidence. Keep it for reconciliation; use Kroah's 15-minute contract in the remake.

## Contract for future implementation

**Inputs and event ownership.** Consume ordered penalty events on a 15-game-minute schedule supplied by the eventual metabolism clock. S125 must define first phase, persistence, accelerated-time conversion, and consumption/effect boundary ordering. Status/UI refreshes never create extra penalty attempts. The research example accepts an explicit first-due timestamp; its test value is not a new-game policy. Do not reset the penalty phase simply because a need becomes severe unless S125 establishes an explicit contract for doing so.

**Eligibility and order.** At each due event, evaluate resolved Starving and Parched predicates. Process hunger before thirst, matching inspected table dispatch order. An ineligible source consumes no draws. Intermediate need stages preserve prior contributions. Normal/recovery predicates clear only their respective source. Numerical predicate boundaries remain S125's adoption decision; S123 evidence is not silently converted into approved gameplay.

**Random interface.** Consume a deterministic stream of unsigned bytes. For each eligible source: draw the gate; if >=128, draw targets using `byte & 7`, rejecting 7. Apply +1 to the selected named primary's source contribution, capped at 255. Even a capped target consumes the gate and target draws so future outcomes remain aligned. Other statuses and unrelated consumers must not draw here. S125 supplies a versioned byte adapter to the existing saved gameplay RNG and defines interleaving with its other consumers; this contract does not replace Godot's generator with the candidate generator or assert identical cross-engine random sequences.

**Contribution ownership.** Maintain distinct per-primary hunger and thirst contributions, each integer 0–255. Fatigue, other penalties, bonuses and base values remain separately owned. Clearing hunger cannot clear thirst; neither can clear bloating or unrelated effects. Bloating owns exactly 0 or 4 points against Speed at a resolved digestion-status evaluation. Repeated evaluations are idempotent. Keep source contributions intact through aggregate calculation; never recover by blindly subtracting from a saturated aggregate. Speed remains hidden in player views.

**Time and restoration invariants.** With identical initial phase, RNG state, eligibility and input-event timeline, advancing in one block or multiple blocks must produce identical due attempts, ordered bytes and contributions. The reference checks exact boundary repeats and a detached in-memory continuation. They do not implement or certify JSON migration or cross-chapter saves. S125 must save/restore next-due phase and every owned contribution without replaying an already-applied event, and must extend checks to changing eligibility, consumption and other RNG users.

## Verified examples and remaining ownership

The 565 checks cover all 256 gate outcomes, all seven targets with repeated rejection, target-mask membership, cap draw consumption, hunger-before-thirst sequencing, split elapsed advances, duplicate endpoints, in-memory continuation, no-draw ineligible intervals, source-scoped recovery and bloating cycles with unrelated penalties up to 255. Original-code fixtures separately establish candidate behavior, including the two deliberately rejected edge cases; the reference examples do not overwrite those observations.

S124 resolves the scoped penalty semantics and source contradiction with the standing cadence policy and the user's explicit cap/ownership choices. The user accepted the research and authorized publication through PR #171. S125 owns the complete integration contract: exact numerical stage adoption, initial/load phase, need-value maximum (distinct from penalty caps), byte adapter and shared RNG interleaving, aggregation bounds, consuming food/water, all producer adapters and every supported save migration. S115 remains uncommitted. No new gameplay or expanded S125 commitment follows from accepting this research.
