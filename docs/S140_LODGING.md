# S140 lodging rules

The player accepted S140 research at 15d2a43 on December 17, 2026. The player approved all four decisions on December 17, 2026. S141 owns implementation. S116 owns persistent fatigue, thresholds, penalties and recovery from those penalties.

## Evidence

[Kroah Sleeping](../assets/documentation/kroah-city-st-v2/establishmentsInns.html) sets a flat charge per rental through twelve hours. Green Boar's bed without bath costs 20 copper for either one or twelve hours. Daily averages do not enter a quote. [Exact products](S140_canonical.csv) and [candidate observations](S140_candidate.csv) cover ten tiers and seven inns independently. Keep Kroah's Lazy Griffin factor of 200% (40 copper for this bed). The ST candidate uses 409/256 (31). Its $1938 quote appears in the text at module 08 $1D0D and is subtracted at $0330 before the duration prompt. The [wallet probe](../tools/probe_s140_wallet.py) follows the debit through denomination conversion. No second adjustment appears in the tested path. All ten Lazy Griffin quotes remain below the approved tariff. The other 60 agree after flooring.

The [S29 archive](S29_ST_EFFECT_RESEARCH.md) is comparison evidence. Bootstrap $0142-01A6 and $066C-0684 give two initial opcode bytes then six bytes per entry. Modules 1-4 use 5+8+5+4 entries, so module 05 starts at $86. Module 08 calls $9E at $032C and $A4 at $0358, selecting zero-based exports 4 and 5. Module 05 $1B5E totals gold x100, silver x10 and copper. Module 08 $0330-0357 subtracts the quote and stores the remainder at A5-$4232. Module 05 $1B88 splits that remainder back into coins. For each quote, one short leaves coins and rates untouched at the refusal branch, exact clears all coins, and 139 spare returns 1/3/9. The accepted path reduces synthetic hunger/thirst rates 128/148 to 64/84 and $0454-046B restores them. See [memory fields](../assets/documentation/kroah-city-st-v2/technicalNotes.html) lines 660-679. These linked fragments skip UI, dispatcher execution and intervening game activity. They establish neither a continuous booted session nor historical refunds, vacancy rules or save behavior.

The [sleep probe](../tools/probe_s140_sleep.py) uses the module pinned in [the price probe](../tools/probe_s140_inns.py). At $0382 the candidate accepts 1–9 and A–C for 10–12. Zero and D return to input. The probe skips the state guard at $03A8. At $03C8 it subtracts the whole requested duration from fatigue up front, floored at zero. At $040E an unchanged hour loops, while a changed hour including 23 to 0 reaches a resident call. The result byte is injected at $0420. A draw below the threshold removes six extra fatigue and adds six HP, with unsigned 32-bit saturation in this fragment. This does not establish an overall maximum HP policy. All 256 inputs for each tier passed. A threshold of 255 fails on draw 255.

## Approved lodging contract

1. Use the canonical factors and round down once after multiplication. Warrior's Retreat charges 7 and 22 copper for base prices 10 and 30. Rounding to nearest with ties up would charge 8 and 23.
2. Confirm room, duration (1–12 whole hours), availability and funds together before charging. Offer configured rooms without a speculative vacancy roll. Cancel, unavailable, insufficient funds, invalid duration or clock overflow changes nothing. Exact funds succeed. Commit one charge and the stay together. An interrupted transaction restores the pre-booking snapshot including random state. Allow saves before confirmation or after waking only. Supporting partial stays would require separate refund and resume rules.
3. Follow Kroah's hourly recovery. After each complete elapsed hour remove one fatigue and draw once for an additional six fatigue and six HP. Floor fatigue at zero. Limit healing to missing HP and preserve any existing excess. A two-hour stay beginning at fatigue 20 and HP 10 of 30, threshold 45 and draws 45 then 44, yields 19/10 then 12/16. The candidate reaches 18/10 after hour one. Both finish at 12/16.
4. Anchor recovery to elapsed sleep hours. A 23:30 booking first recovers at 00:30. Preserve the existing quarter-hour phase. At equal times settle effects, then S115 metabolism and its draws, then the hourly rest draw from the journey stream, even at caps. Wake after the final recovery. This differs from using the next wall-clock hour boundary.

[Fatigue and needs](../assets/documentation/kroah-city-st-v2/characterMetabolism.html) and [the approved adaptation](SOURCE_BASELINE.md) apply throughout. Only actual sleep suppresses fatigue accrual. A normal sleep tick adds 64/256 each to hunger and thirst. Heat adds 20/256 thirst. Bloating suspends hunger through the clearing tick. Acceleration alone leaves awake rates intact. Keep existing caps and independent penalty ownership. S141 should pass one recovery event per hour to S116, with elapsed hour, restful flag and requested reduction of one or seven. Never apply a second reduction on wake or reload.

## Acceptance traces and handoff

Use game microseconds, with [clock ceiling](../scripts/game_clock.gd) 9,000,000,000,000,000 inclusive. Reject if duration exceeds ceiling minus now. Preserve 1-900,000,000 microseconds remaining until the next needs tick. Sample context at that tick without proration. For the mixed stay above with 7.5 minutes remaining, ticks start at 23:37:30 and end at 01:22:30. Wake at 01:30 with 7.5 minutes remaining, 512 raw units added to each need and zero fatigue gained. The next ordinary awake tick adds 128 raw units to each need and 128 raw fatigue, including during accelerated waiting.

For a coincident final tick, start at hunger 96, thirst 56 and a full quarter remaining. After four sleeping ticks reach 97/57. Resolve the due effect first, then [S115](S115_ACCEPTANCE.md) under [S125 ordering](S125_INTEGRATION_CONTRACT.md). Bytes 128, 7, 3 trigger hunger, reject target 7 and select 3. Byte 0 skips thirst's penalty. Byte 44 makes the bed restful. Wake with five draws consumed. The [runtime tick](../scripts/journey_metabolism.gd) owns penalty changes. The research model checks draw order only.

- [S116 #157](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/157) owns persistent precision, saturation, migration and penalty resolution. [Fatigue lines 107-121](../assets/documentation/kroah-city-st-v2/characterMetabolism.html) give +0.5 per awake quarter, Hot +20/256 and Burdened +32/256. Sleep suppresses accrual. The printed bands overlap at 40, 72 and 96. Test immediately below, at and above each before settling comparisons. Verify normal clears only fatigue penalties, Weary and Tired labels, and Very Tired's 50% random primary penalty each quarter, including interaction with recovery. S140 sets no new penalty ordering or fatigue storage cap.
- [S141 #190](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/190) stages funds, clocks, effects, needs, context, HP, RNG and S116 events together. Compare one advance against irregular partitions including repeated endpoints. Publish only on success. A failed final validation discards even the last draw and staged events. Save a settled awake snapshot before confirmation or after success, with no pending debit or recovery. On reload before booking, require fresh confirmation. After wake, continue at the saved phase and next draw. Do not resume or replay a stay. Verify real saves, migration, entrance, UI and player purchase in S141. Agree the interface with S116 before commitment.

## Reproduction

Run from the project root with the S29 Unicorn dependencies available.

```powershell
$env:PYTHONPATH='tools/reference/s29-python'
python -B tools/probe_s140_inns.py
python -B tools/probe_s140_wallet.py
python -B tools/probe_s140_sleep.py
python -B tools/check_s140_contract.py
```

All four passed December 17. The first regenerates both CSVs from the archive and candidate. The [standalone fixtures](../tools/check_s140_contract.py) need only Python and the canonical CSV. They check an independent tariff transcription, 280 exact/short bookings, 2,560 draw outcomes, bounds, caps, clearing bloating, midnight, partitioning, checkpoint round trips and early/final rollback. Injected bytes, a single coincident effect marker and JSON snapshots model the contract. They do not exercise Godot persistence or actual effect dispatch. No gameplay or saves changed.
