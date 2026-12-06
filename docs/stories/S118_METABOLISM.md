# S118 — Experience and recover from intoxication

GitHub: https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/159

Parent feature: F09 #16. Split from S09 #42 on December 6, 2026. Delivery story; Backlog until readiness review. No gameplay authorization from this issue alone.

## Outcome
Drinking produces supported intoxication effects and recovery without corrupting movement or services.

## Acceptance
- Implement the accepted S117 intake, absorption, elimination and stage contract with owned stealth/effect contributions.
- Implement supported coordination, movement and blackout effects, including stacking and recovery; preserve accessibility and presentation decisions.
- Expose and integrate refusal predicates for the supported bank/inn jobs and smithy/shop/tavern entry paths; list unavailable services under their owners without claiming their integration.
- Persist state, phase and deterministic randomness; verify stamina changes, thresholds, sobriety, save/load and actual supported-service behavior.
- Complete focused player acceptance, fixes, merge/publication and documentation.

## Dependencies and boundaries
Requires S117 and a supported alcohol producer (S16). Ready only after remaining presentation/service scope fits one sprint; split further otherwise.

## Source and completion policy
Canonical source: archived Kroah Atari ST City v2.0 in assets/documentation/kroah-city-st-v2/; follow docs/SOURCE_BASELINE.md for both chapters and record Dungeon-specific exceptions. Preserve source documents unchanged. Include provenance, appropriate regression checks and documentation. A runtime story includes player acceptance, fixes, merge and publication in its estimate. Split before sprint commitment if too large; do not deliver partial acceptance as Done. S09 is retired as superseded, not delivered. F09 owns requirement tracking and stays open until all requirements are accounted for.

