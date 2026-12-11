# S123 — Hunger, thirst and digestion numerical evidence

December 11, 2026. The user explicitly accepted S123 as a bounded research result and deferred gameplay decisions to S124/S125. Accepted and published in PR #170 (`92d57a3`); S123 #166 is closed/Done. No runtime metabolism changes. [Requirement ownership](S114_RETIREMENT.md) keeps penalties and final integration with S124/S125; the sprint remains open.

## Sources and reproducibility

Kroah Atari ST City v2.0 remains canonical: archived `characterMetabolism.html` (Hunger/Thirst/Digestion), `characterItems.html` (Food Packet/Water Flask), `technicalNotes.html` (global offsets `$18e4..18ed`). The probe verifies these unchanged files against the existing catalog. No new source download or catalog entry is needed.

Independent candidate: existing `assets/documentation/s29-st-research/alternate-reality-city-st-v2-candidate.zip`, SHA-256 `1ee57ea2362345c6b6389f4ff5c813ea1c4ca311311d6d503ea7d507368a9000`. Decoded module 05 SHA-256 `8dcd198113217567d412f50af3ce7b2dd33a8981d14a8cde5b8545b319e56190`. Extracted image provenance is in [S29 research](S29_ST_EFFECT_RESEARCH.md); the executable is not proven byte-identical to Kroah's disk. Treat differences as reconciliation findings, not permission to override the baseline.

```powershell
# If extracted modules are absent, use the existing checksum-verifying extractor first:
python tools/extract_s29_st_evidence.py
$env:PYTHONPATH = 'tools/reference/s29-python'
python tools/probe_s123_metabolism.py
```

Existing research dependencies: Unicorn 2.1.4; Capstone 5.0.9 for extraction/disassembly. The default probe re-executes unchanged candidate instructions and compares [captured results](../tests/fixtures/s123_metabolism_results.json). `--write` regenerates those observations for deliberate evidence updates. Synthetic RAM supplies rates and state; no OS calls are stubbed. Alcohol is zero during the accumulation experiments. Stage probes stop before indirect penalty/recovery callbacks. These are fragment experiments, not a full game or consumption playthrough.

## Arithmetic and inputs

Technical Notes' adjacent integer/fixed bytes form a big-endian unsigned 8.8 quantity: raw value / 256. `$1e94..1eb4` adds the unsigned byte hunger/thirst rate to the complete word. Inputs tested: 0, 64 (0.25), 128 (0.5), 148 (0.578125). Kroah supplies sleeping/ordinary rates and the hot increment 1/12.8 = 20/256. These experiments establish arithmetic with supplied rates, not the full sleep/weather producer lifecycle.

At 16-bit overflow the candidate sets only the integer byte to 255 and retains the wrapped fractional byte. For example, raw `0xff80 + 0x80` becomes `0xff00`, not `0xffff`. Integer need stays 255, but fractional state can decrease. This is an explicit edge-case reconciliation for S125; no clamp or historical overflow behavior is implemented here.

Digestion at `$1ec4..1ece` is an integer byte: subtract 3, clamp underflow to 0. Executed inputs 0,1,2,3,4,127,128,130,131,255 produce 0,0,0,0,1,124,125,127,128,252. The status fragment `$1f52..1f84` recognizes bit 7: 127 is not bloated; 128 and 255 are. Starting with clear flag and zero Speed penalty yields +4 when bloated. Repeated application/removal and interaction with other Speed sources remain S124's work, not certified here.

## Independent timing

Original initialization writes at `$021c..0234` set effect countdown 6, accumulation countdown 25, status countdown 12 and calendar countdown 70. This establishes that initialization fragment only; it does not prove every new-character or load path preserves these phases. S125 must reconcile them with the approved remake creation/save behavior.

| Path | Candidate observations | Meaning and limits |
| --- | --- | --- |
| Ordinary accumulation `$1e34` | Updates on calls 25, 3625, 7225; reload 3600 | Steady interval agrees with Kroah's 15 game minutes when every nominal 60 Hz scheduler observation is serviced. First update is not 15 minutes after initialization. |
| Accelerated accumulation | Updates on calls 1,16,31 from initialization | Subtracts 240, then an additional 1 if neither borrow nor zero; from 3600 the next countdown is 3359. Mixed-mode phase needs this detail. |
| Ordinary status gate `$1ed0` | Body reached on calls 12,72,132; reload 60 | Separate status-evaluation cadence. This does not establish the penalty random-event frequency. |
| Accelerated status gate | Body reached on every observed call | Countdown is bypassed while accelerated. |

S32's inspected scheduler `$039e..03b2` orders owner events, effects, accumulation, status and then the following subsystem. S123 executes the numerical/status fragments, not the complete interleaved scheduler. A full S125 integration contract must preserve verified ordering and settle consumer actions at simultaneous boundaries.

Numerical grouping check: 7200 serviced accumulation calls in one group and in groups 25+3575+1+3599 produce the same remaining phase and quantities. This establishes invariance to grouping identical serviced observations; it does **not** establish catch-up for skipped polls, elapsed-time batching with random penalties, or consumption ordering. S32 already documents that the original outer scheduler observes changed counters rather than processing every missed interrupt. An elapsed-time remake adapter must be specified and tested in S125.

## Exact stage boundaries

The candidate loads only the integer need byte before calling `$20b4`. Its comparison selects the first inclusive upper threshold; fractions do not affect that selection. Tables at `$20c8` and `$20e0` contain:

| Need | Integer range | Status code | Interpretation from canonical stage order |
| --- | --- | --- | --- |
| Hunger | 0–16 | 0 | No named hunger stage; recovery callback `$22c4` |
| Hunger | 17–48 | 26 | Famished |
| Hunger | 49–96 | 13 | Hungry |
| Hunger | 97–255 | 39 | Starving; callback `$2290` |
| Thirst | 0–16 | 0 | No named thirst stage; recovery callback `$22dc` |
| Thirst | 17–32 | 52 | Thirsty |
| Thirst | 33–56 | 65 | Very Thirsty |
| Thirst | 57–255 | 78 | Parched; callback `$22b2` |

Executed fixtures include each printed threshold minus 1/256, exact threshold, plus 1/256, plus 255/256, and the next integer, plus raw minimum/maximum. Thus 16.99609375 remains in the initial stage; 17 enters the next stage. Kroah's printed adjacent ranges overlap at 16/48/96 and 16/32/56. The candidate provides precise evidence for this ambiguity, not an unreviewed replacement of the canonical text.

## Handoff and acceptance

S123 delivered the scoped numerical observations and reproducible fixtures, accepted with the experiment limits above. No player controls or saves changed; research acceptance is acceptance of evidence, not a gameplay claim or automatic approval of candidate behavior.

S124 owns severe penalty gate/frequency/target selection, random draws, recovery and bloating contribution ownership. S125 owns consumption timing, producer adapters, creation/load phase, exact maximum policy, shared-chapter/save contracts, combined split-time/RNG equivalence and all required reconciliation decisions. S115 remains uncommitted until the complete combined handoff is accepted and sized. The original S114 is superseded, not complete by virtue of these findings.
