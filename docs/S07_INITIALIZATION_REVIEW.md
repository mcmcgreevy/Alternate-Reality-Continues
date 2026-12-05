# S07 initialization review

Sprint kickoff: December 3, 2026. This is the initial gap matrix, retained as research history. Subsequent executable research and the user's approval with Floating Gate arrival led to the [implemented creation contract](S07_CREATION.md), now awaiting player testing. This review does not establish historical defaults from prototype values.

## Production-field matrix

Sources: archived Kroah ST v2.0 `characterCreation.html`, `characterStats.html` and `characterMetabolism.html` in `assets/documentation/kroah-city-st-v2/`. Creation supplies the explicit starting values below; the stat registry and metabolism descriptions do not by themselves establish all initialization values.

| Production state | Starting contract / evidence status |
| --- | --- |
| `character.name` | Required string. Name entry is supported by cross-edition guidebook evidence; ST limits remain unverified. |
| `stamina`, `charisma`, `strength`, `intelligence`, `wisdom`, `skill`, `hp` | Source-defined: each 3 plus three inclusive 0..7 draws. |
| `max_hp` | Required by production validation. Initial relationship to rolled HP remains unresolved; prototype 24 is not evidence. |
| `speed` | Source-defined 13; exclude from portal rolls. |
| `alignment`, `unnoticeability`, `treasure_finding`, `level`, `experience` | Source-defined 128, 32, 0, 0, 0 respectively. |
| Primary `_bonus` / `_penalty` fields | APIs currently default absent channels to zero. Historical initialization remains unverified; distinguish representation defaults from evidence. |
| `speed_revealed`, `stat_display` | Existing model supports hidden/actual readings through false/empty defaults. Hidden normal UI explicitly approved November 30. |
| `gold`, `silver`, `copper` | Required integer currency fields. Source gives one gold plus 63 + three inclusive 0..63 copper draws; use existing currency conversion without changing total value. |
| `inventory` | Source says no weapon, armor or clothes. Inherited prototype contains Worn sword and Bread: explicitly clear those when constructing a new journey. |
| `provisions.food`, `provisions.water` | Source-defined three each; existing provision owner, not duplicate inventory entries. |
| `needs.hunger`, `needs.thirst` | Required production needs store; prototype 18/16 is not a verified start. Current 0..100 scale and simplified consumption require explicit reconciliation. |
| `required_experience`, `stealth` | Optional in current serializer; historical starting values unresolved. Do not silently initialize to zero. |
| `hunger_rate`, `thirst_rate`, `fatigue`, `fatigue_rate`, `digestion` | Optional stat fields; creation defaults unresolved. Hunger/thirst remain in `needs`, never shadowed in character. |
| `alcohol_blood`, `alcohol_intestine`, `alcohol_digestion_rate`, `blackout_duration`, `coordination`, `balance` | Optional stat fields; no starting values established by this review. Runtime formula/reset values are not proof of creation initialization. |
| `warmth`, `encumbrance`, `clarity`, `delusion`, `invisibility`, `paralysis` | Optional stat fields; starting values unresolved. |
| `magical_protection`, `protection_efficiencies` | Optional named maps; no default protection claims established here. |
| Clock / conversion remainder | Existing S03 owner: Sowings 29, Year 0, 06:00; fresh clock with no accumulated remainder. |
| Chapter / position / facing | City confirmed; exact portal arrival unresolved. Current tavern (39,34), south-facing, is the existing remake opening, not verified historical portal arrival. |
| Flags / journal / doors | Fresh journey state must use existing owners and preserve the approved Grimthorn opening. Never inherit explored/open-door state from the cancelled/replaced journey. |
| Effects | Fresh empty runtime bound to the new character and clock. Never reuse references to the prior character. |
| Weather seed / gameplay RNG | Existing remake infrastructure. Creation rolls need a separate generator; cancellation must not advance the continuing Dungeon sequence. |
| Save metadata | Current production payload version 9, map set and geometry revision supplied by existing save owner. Creation must not write a save automatically. |

## Proposed flow for review

Follow-up: [candidate ST executable research](S07_ST_CREATION_RESEARCH.md) supplies the HP copy, required experience 200, Stealth 22, explicit half-unit rate bytes, independent scroll/selection mechanics and a Space-key comparison. These findings qualify/supersede the corresponding unresolved entries above; zero-state assumptions and original arrival mapping remain open. The linked document contains a concrete bounded remake proposal for the remaining choices.

New -> name entry -> cycling portal -> Up to accept the displayed values -> approved opening. Escape cancels the candidate and restores the existing journey unchanged. Load bypasses rolling and supplies. Build and validate a detached complete candidate before one in-memory replacement; saving stays explicit. These are proposed flow details, not newly approved historical claims.

Remaining decisions: verify or explicitly choose initial maximum HP and production needs; resolve historical initialization versus deferred optional fields; settle draw order/correlation and update cadence; reconcile portal arrival with the tavern/Grimthorn opening; settle name constraints and confirmation/cancellation controls. No timer or distribution approximation is authorized by this document.

## First implementation slice

Restore normal HUD visibility to the persisted Speed reveal flag in both chapters, as already approved November 30. Preserve saved Speed and modifiers; no migration or reroll. Focused tests cover hidden/revealed round trips and effective/displayed stat behavior. Full character creation and player acceptance remain outstanding.
