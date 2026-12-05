# S07 ST creation evidence — December 3, 2026

The archived candidate contains a creation routine that agrees with Kroah's roll formulas and supplies additional initialization evidence. It is the same ST v2.0 candidate used for S29/S32, not proof of byte identity with Kroah's disk. Canonical Kroah documentation remains the baseline.

## Reproduction and limits

Use the unchanged ZIP already cataloged under `assets/documentation/s29-st-research/`; no new historical document was downloaded. ZIP SHA-256 `1ee57ea2362345c6b6389f4ff5c813ea1c4ca311311d6d503ea7d507368a9000`; STX SHA-256 `e8088c06a27e87369aaabc714a22b1964787c0c344134a5c5fde5931302eca56`.

```
python tools/extract_s29_st_evidence.py
$env:PYTHONPATH = 'tools/reference/s29-python'
python tools/probe_s07_st_creation.py
```

Existing dependencies: Capstone 5.0.9 and Unicorn 2.1.4. Module 06 SHA-256 is `fadae541871e04858ac3568209b189796ec741f60389aa2fbcd9d77deaab07a6`. The extractor verifies original loader checksums. The probe verifies source identity, emits a focused listing to ignored `tools/reference/s29-verified/s07-creation-routines.asm`, and records 21 passing scenarios in `tests/fixtures/s07_st_creation_results.json`.

Probes execute unchanged fragments with synthetic RAM. They do not emulate a full boot, keyboard input, RNG dispatch, rendering or wall-clock timing. Zero-filled and sentinel-filled RAM are tested separately to expose assumptions. All addresses below are module-relative unless explicitly called global offsets. Field identities come from archived Kroah `technicalNotes.html`, Memory Addresses.

## Findings

| Evidence | Observation and interpretation |
| --- | --- |
| `$0544..$055a`, `$055c..$0574` | Three RNG dispatches per value, masked to 7 or 63, then summed with 3 or 63. Confirms Kroah's discrete sums; no uniform-range approximation. RNG correlation itself is not established. |
| `$087a` target table and `$0426..$043c` | Eight roll destinations: Stamina, Charisma, Strength, Intelligence, Wisdom, Skill, HP low byte, copper low byte. Speed is not rolled. |
| `$0464` | Copies global `$18cd` (HP low byte) to `$18d1` (maximum HP low byte). With upper bytes initially zero, maximum HP equals rolled HP. The minimum, maximum and mixed probe inputs confirm this. |
| `$043e..$045c`, tables `$088a..$08c7` | Explicit low-byte defaults include required experience 200, Stealth 22, alignment 128, food/water 3 each, gold 1, walking speed 6. Three rate bytes at `$18ea..$18ec` are 128; Kroah identifies them as fixed parts and documents ordinary rates of 0.5. Digestion is explicitly zero; ten equipment slot bytes are FF. |
| Same tables | Explicit source position bytes are X=35, Y=36; Y fractional low byte=12. Mapping into the remake's coordinates and a verified heading are still outstanding. Do not treat these bytes as an approved remake spawn. |
| `$045e` | Explicit Speed base 13. |
| `$03c6..$03ce` | Input dispatch followed by comparison to `$20` (Space). This differs from the cross-edition guidebook's Up Arrow. Keyboard translation was not executed in this probe; do not generalize to every release or rule out aliases. |
| `$04d2..$0542` | Eight independent scrolling lanes, traversed in reverse order; a lane generates its next value when its phase reaches zero. Fractional progress increments come from `$08e0`: `22 33 44 55 66 88 aa cc`. The UI does not simply reroll all eight values at one common interval. |
| `$03d0..$03f2` | On acceptance, phase values 9 or above select the outgoing buffer; lower phases retain the incoming buffer. All eight phases are then zeroed. Probes cover every phase 0..16 across all lanes. Subsequent drawing copies the selected incoming values to the committed buffer before final initialization. |
| `$080e..$0878`, `$0314..$0364` | Input buffer cleared; Escape cancels, Return submits, Backspace edits. Counter reaches 32 before forced submission; creation copies 32 bytes and compares a repeated name. A full 32-byte entry has termination-boundary concerns. A safe 31-character remake limit is a deliberate usability choice, not a claim that this candidate enforces 31. |

## Zero-state qualification

The initialization fragment does not clear hunger/thirst/fatigue, primary modifiers, the high bytes of HP/wealth/experience, or heading. Sentinel probes prove those bytes remain untouched. Exploratory bootstrap disassembly finds a clear of `$68000..$77fff` at logical bootstrap `$00e6..$00f2` (origin `$62`), covering the character region. That supports a cold-start zero-state hypothesis but is not a complete caller/dataflow trace: intermediate writes and alternate load/new paths have not all been excluded.

Accordingly, initial HP=max HP and required experience 200 are strongly supported conditional on clean upper bytes. Zero needs and modifiers are plausible clean-start values, not yet independently established across the original complete startup. The remake must explicitly initialize its own complete candidate regardless; it cannot rely on a process-wide memory clear or reuse a prior character's values.

## Concrete implementation proposal requiring decisions

**December 3 approval follow-up:** after the arrival correction below, the user said “Proceed.” The remaining bounded choices are approved for this implementation. See [current contract](S07_CREATION.md); the original proposal below is retained as decision history, not a pending request or proof of historical behavior.

**Arrival correction following user review:** the original arrival is the Floating Gate in the central City Square, not Tail of the Dog or an outer city gate. Candidate initial X/Y bytes (35,36) match the existing imported Floating Gate cell (location 61), corroborated by `docs/s05/location-comparison.csv`. The Datasoft guidebook's Getting Around section explicitly identifies arrival before the Floating Gate; the 1985 guidebook places Tail of the Dog among nearby establishments. Both PDFs are now archived and cataloged as comparison evidence. Exact heading/fractional placement still need reconciliation. Item 4 below is withdrawn as the recommended S07 arrival; retain Grimthorn as separate content rather than assuming an immediate tavern spawn. No runtime spawn has changed.

1. Use the verified discrete rolls; set HP and maximum HP to the same roll, required experience 200, Stealth 22, known source defaults and supplies. Explicitly start needs and modifiers at zero as a bounded clean-start adaptation while their complete historical initialization remains qualified. Store known rates as 0.5 in the named stat fields without changing the existing metabolism runtime. Leave unsupported derived quantities absent instead of inventing them.
2. Use a separate creation RNG with injected draw support. Present independent cycling values, with a documented remake cadence rather than claiming original hardware timing. Proposed cadence: one new value per lane per 0.5 real seconds, staggered evenly across eight lanes; select the currently readable values. Pause the existing journey clock while creating. Exact animation fidelity can remain future presentation work.
3. New -> name (1–31 characters after trimming, no duplicate entry) -> portal. Space accepts; Up may be a convenience alias. Escape discards the candidate. Loading bypasses creation entirely. Acceptance replaces in-memory state once and never automatically writes the existing save.
4. Preserve the current tavern/Grimthorn arrival at (39,34), facing south, as the explicit remake transition after the portal. The alternative is to verify and implement the historical portal arrival, with Grimthorn encountered later; that would change the existing opening flow and needs a user decision.

No proposal above is silently approved by this research. In particular, the safe name limit, cadence, selection presentation, neutral needs, and tavern transition require an explicit bounded choice under the sprint readiness contract. No production creation implementation has been added.
