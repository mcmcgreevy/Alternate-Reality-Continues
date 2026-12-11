# S123 — Establish numerical metabolism and timing evidence

GitHub: https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/166

December 11: accepted as a bounded research result, with gameplay decisions deferred to S124/S125; merged/published in PR #170 (`92d57a3`) and closed/Done. The sprint remains open.

Parent F09 #16. Replaces part of S114 #155; see [ownership mapping](../S114_RETIREMENT.md). Committed December 11 following [readiness](../READINESS_2026-12-11.md).

Outcome: a reproducible, source-linked evidence package for hunger/thirst accumulation, digestion decay, cadence/phase and exact stage boundaries, usable independently by the remaining contract stories.

Acceptance:
- Verify pinned source hashes and preserve unchanged Kroah/ST archives; distinguish canonical documentation from independently archived candidate execution.
- Demonstrate fixed-point representation, carry/saturation behavior, ordinary and accelerated countdowns, initial phase and relative effect/accumulation/status order. Cover rate inputs 0, normal, sleeping and hot; do not implement weather/inn producers.
- Execute exact hunger/thirst stage boundaries with adjacent fractional cases and digestion decay/bloating threshold checks. Record any discrepancy with canonical wording explicitly rather than silently selecting an override.
- Check numerical chunked advance/phase equivalence using source-derived fixtures. Do not claim that these prove penalty RNG or consumer ordering.
- Deliver deterministic probe, captured results, readable conclusions and handoff to S124/S125. Obtain review, resolve findings, and publish before Done.

Boundaries: no runtime changes, full OS/game emulation, penalty RNG, consumption semantics, save migration or final S115 sizing. Those retain S124/S125 ownership. A reproducible numerical result is required; a timebox ending with unanswered numerical questions is not completion.

Fit: located isolated fragments, existing Capstone/Unicorn harness and pinned extracted modules; two research/fixture sessions plus review/revision/publication. Due December 16, with evidence ready by December 14 and acceptance reserve December 15–16. Candidate-versus-canonical discrepancies are evidence outputs; any proposed remake policy is explicitly deferred to S125 decision review.
