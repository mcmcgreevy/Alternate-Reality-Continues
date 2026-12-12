# S125 independent research — December 12, 2026

Research continued at the user's request while player testing was pending. This does not select the unanswered S125 policies, implement metabolism, or commit S115. Evidence supplements the [working contract](S125_INTEGRATION_CONTRACT.md) and [draft PR #172](https://github.com/mcmcgreevy/Alternate-Reality-Continues/pull/172).

## Original consumption evidence

`tools/probe_s125_consumption.py` executes unchanged module-05 Food Packet routine `$0c4a..0c6c` and Water Flask routine `$0c6e..0c90` in the existing M68000 harness. The archive and module hashes are checked; 62 synthetic-RAM scenarios are captured in `tests/fixtures/s125_consumption_results.json`. Empty-stock paths stop at `$0c92` before the display/engine dispatch. Successful paths return normally. No instructions, random results or engine calls are patched.

| Question | Observation |
| --- | --- |
| Digestion overflow | Both routines saturate at 255: packet 240 + 28 becomes 255; flask 250 + 14 becomes 255. This makes digestion saturation evidence-backed, separately from the still-proposed hunger/thirst maximum policy. |
| Fractional relief | Only the integer need byte is reduced; the fractional byte remains unchanged even on integer underflow. Hunger 15.5 becomes 0.5 after a packet, not 0. Hunger 0.5 remains 0.5. Thirst behaves analogously with relief 15. |
| Satisfied use | With stock available, whole/fractional zero does not prevent use: stock decreases and digestion increases. This corroborates the approved satisfied-use behavior at routine level. |
| Empty stock | Branches to the empty-stock display path before changing need, digestion or stock. The display itself is not executed in this probe. |
| Penalty/recovery scheduling | These isolated routines do not alter the sentinel hunger/thirst penalty slots, sampled phase counters or RNG state. Immediate recovery/bloating is therefore a remake integration proposal, not a behavior established by these routines. |

The candidate's identity caveat remains: independently archived ST v2.0 evidence, not proven byte-identical to Kroah's disk. Kroah gives whole-number relief amounts but does not resolve this residual-fraction edge case. The draft's earlier `max(0, raw − relief*256)` rule is now explicitly a proposal, not source-established arithmetic. Recommend retaining exact subtraction with a true zero floor for the remake, but obtain approval for the deviation; alternatively preserve the candidate fraction. Neither choice has been implemented.

Startup investigation confirms only the previously located phase initialization fragment: effect 6, accumulation 25, status 12, calendar 70. It does not establish which counters new characters, loaded games or chapter changes reset. This bounded pass did not execute OS/load dispatch or reconstruct a full boot lifecycle; the first-tick decision remains open. No new historical claim is made from a guessed call path.

Reproduce:

```powershell
$env:PYTHONPATH = 'tools/reference/s29-python'
python tools/probe_s125_consumption.py
```

`--write` deliberately regenerates the observation fixture. These are original-code observations, not gameplay tests.

## Save compatibility findings

`tests/test_s125_legacy_audit.gd` exercises the current detached validator and actual JSON loading on generated versions 3–9. It uses isolated APPDATA and synthetic fixtures, never the user's journey files. All 104 checks passed; 23 observations are captured in `tests/fixtures/s125_legacy_audit.json`. Re-running writes an observation copy under ignored `tools/reference/` for comparison.

| Finding | Consequence for S115 |
| --- | --- |
| Version 3 intentionally initializes neutral needs; 4–9 retain numeric needs. | Migration must preserve this existing distinction. “Preserve old needs” does not mean overriding the established version-3 migration. |
| Digestion 255.5, 256 and 1,000,000 are currently valid secondary values. | The draft's proposed rejection of noninteger/out-of-byte-range digestion would reject previously loadable saves. This is a compatibility policy decision, not ordinary malformed-input rejection. |
| `character.hunger=999.5`, `character.thirst=777.25` and nonstandard rates coexist with authoritative `needs`. | Migration must identify authority explicitly. Prefer `needs` for active hunger/thirst; preserve or explicitly reconcile obsolete shadows instead of silently treating them as active state. |
| Numeric extra entries in `needs` are accepted. | An exact-two-key version-10 schema must account for existing extension data; do not silently erase it merely because current gameplay does not read it. |
| An unrecognized top-level `metabolism` payload is accepted in versions 3–9, retained by validation, then dropped on live load/resave. | Version 10 must add the explicit downgraded-payload rejection rule. The existing general loader does not already supply it. |
| Generic Speed penalty 254 and a custom character extension survive all tested versions. | Initialize new source-owned contributions without consuming, subtracting or reclassifying the generic penalty. Preserve unrelated extension data. |
| Saved effects survive versions 7–9 and gameplay RNG survives 8–9. | Retain existing migrations; adding metabolism must not reseed or rebuild these subsystems. |

Recommended compatibility alternatives for unusual digestion/shadow data:

1. Preserve original noncanonical values in an explicitly versioned legacy-data record and normalize only the active metabolism value under an approved mapping. This keeps saves loadable and avoids invisible data loss, but adds a persisted compatibility field and tests.
2. Reject those previously accepted saves with a clear explanation and leave their files untouched. Simpler implementation, but deliberately narrower compatibility.

Do not choose by accident. Ordinary new-character saves have digestion zero and rates 0.5, but the existing public setter and validator permit the wider values. This audit establishes what is accepted, not how often players have those values.

```powershell
$env:APPDATA = Join-Path $PWD 'tools/appdata-s125-research'
& tools/godot/Godot_v4.5.1-stable_win64_console.exe --headless --path . --script tests/test_s125_legacy_audit.gd
```

## Timing and movement constraints

The existing S30 timing suite passes all 157 checks. It establishes chronological effects, owner-event removal before equal-time expiry, validation before commit, and persisted scheduler continuity. Keep these invariants. It does not establish metabolism ordering.

The integration needs one detached candidate containing clock, effect runtime, metabolism, provisions/wallet for a transaction, and gameplay RNG. Process the union of due timestamps; at each time retain S30's owner/timer ordering, then apply the eventually approved metabolism ordering. Validate the whole transaction before committing or emitting observers. A failure after an earlier simulated tick must discard its RNG draws and effect changes too.

### Equal-time ledger to implement after policy approval

| Event relation | Required distinction |
| --- | --- |
| Already queued effect owner event versus its timer | Preserve existing owner-first S30 behavior. |
| Effect expiry and metabolism tick | Same timestamp, one post-boundary composed stat state; no positive-duration movement at an intermediate state. |
| Command queued before advancing to a boundary | Its placement needs the accepted consumption/event ordering; cannot infer it from a later UI callback. |
| Eat/Drink received after advance returns at that boundary | Cannot undo the completed tick or its RNG draws. Apply once at current time. |
| Tavern meal completing its paid duration | Existing transaction advances time before providing relief. Keep that distinction visible when choosing the adapter. |
| Paused elapsed request | No advance, catch-up or metabolism draws. Existing effect behavior must remain intact. |
| Duplicate elapsed endpoint | No replay of an already processed metabolism tick. |

### Hand-calculated movement acceptance examples

These use supplied transition timestamps, not a decision about startup phase or consumption/status latency. Ordinary time is 15 game seconds per real second. Each example lasts half a real second; the transition occurs at one quarter second (3,750,000 game microseconds). Existing walking formula and 0–36 movement bound apply.

| Supplied state transition | Rate before → after | Correct integrated walking units |
| --- | --- | --- |
| Base Speed 13; bloating contribution 4 clears | 4 → 6 | 0.25×4 + 0.25×6 = 2.5 |
| Base Speed 13; hunger adds one Speed penalty | 6 → 4 | 0.25×6 + 0.25×4 = 2.5 |
| Base Speed 12; bonus 5 expires exactly as bloating 4 clears | 6 → 4 | 2.5; no elapsed segment between the equal-time changes |

The current frame adapter's trace records bonus changes only, so it cannot express all these cases. Extend trace records to the composed Speed state (or sufficient independent contributions), while leaving persisted ownership separate.

There is a second boundary: `main.gd` advances the frame clock before `advance_travel` commits arrival; a random-facing Dungeon link draws from the shared RNG at arrival. Large frames also intentionally commit at most one tile and discard excess movement. Therefore elapsed-partition invariance must be stated for **the same timestamped input/arrival timeline**, not as unconditional frame-rate/position invariance. S115 must test a penalty tick and random arrival in both orders. It must not silently promise exact within-frame physical-arrival timing or rewrite the accepted one-tile-per-frame policy. If exact arrival interleaving is desired, size that as additional scope before commitment.

## Refined S115 work and sprint forecast

December 12: four days remain until December 16 closeout; keep December 15–16 for player acceptance, corrections and publication. No measured usage or hours guarantee is available.

| Work package | Completion evidence |
| --- | --- |
| One authoritative state and views | Fractional updates, all owned penalties, effective/displayed stats, no duplicate writers; accepted bounds and stages. |
| Clock/effects/RNG/movement integration | Combined atomic candidate, boundary trace, supplied-arrival RNG order, ordinary/accelerated/paused and split-time regressions. |
| Consumption and all service adapters | Explicit actions in both chapters, seven menu adapters, no wait auto-use, empty/satisfied cases and atomic failure. |
| Persistence | Version 10 plus every supported legacy version, agreed handling of previously legal wider fields, JSON continuation and unchanged unrelated state. |
| Player delivery | Eating/drinking/status/bloating and recovery, restart/round-trip, hidden Speed, fixes, documentation, acceptance and publication. |

The save audit adds a real compatibility decision and the arrival audit narrows the determinism promise. Both reduce uncertainty, but neither justifies committing S115 before the contract is accepted. A full playable/regression-tested handoff by December 14 remains the gate. With timing, migration and policy work still open, S115 is **not yet a confident whole-story sprint commitment**. Finish S125 first, then either establish a credible full delivery estimate or visibly split/retire S115 with all requirements assigned; do not declare only buttons and basic arithmetic Done.
