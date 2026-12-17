# S140 lodging rules for review

December 17. Research only. The player approved all four decisions on December 17, 2026. S141 owns implementation. S116 owns persistent fatigue, thresholds, penalties and recovery from those penalties.

## Evidence

[Kroah Sleeping](../assets/documentation/kroah-city-st-v2/establishmentsInns.html) sets a flat charge per rental through twelve hours. Green Boar's bed without bath costs 20 copper for either one or twelve hours. Daily averages do not enter a quote. [Exact products](S140_canonical.csv) and [candidate observations](S140_candidate.csv) cover ten tiers and seven inns independently. Keep Kroah's Lazy Griffin factor of 200% (40 copper for this bed). The ST candidate uses 409/256 (31). Its $1938 quote appears in the text at module 08 $1D0D and is subtracted at $0330 before the duration prompt. The synthetic balance tests stop before the external wallet routine. No intervening price adjustment was found in these fragments. Full wallet settlement remains unverified.

The [sleep probe](../tools/probe_s140_sleep.py) uses the module pinned in [the price probe](../tools/probe_s140_inns.py). At $0382 the candidate accepts 1–9 and A–C for 10–12. Zero and D return to input. The probe skips the state guard at $03A8. At $03C8 it subtracts the whole requested duration from fatigue up front, floored at zero. At $040E an unchanged hour loops, while a changed hour including 23 to 0 reaches a resident call. The result byte is injected at $0420. A draw below the threshold removes six extra fatigue and adds six HP, with unsigned 32-bit saturation in this fragment. This does not establish an overall maximum HP policy. All 256 inputs for each tier passed. A threshold of 255 fails on draw 255.

## Approved lodging contract

1. Use the canonical factors and round down once after multiplication. Warrior's Retreat charges 7 and 22 copper for base prices 10 and 30. Rounding to nearest with ties up would charge 8 and 23.
2. Confirm room, duration (1–12 whole hours), availability and funds together before charging. Offer configured rooms without a speculative vacancy roll. Cancel, unavailable, insufficient funds, invalid duration or clock overflow changes nothing. Exact funds succeed. Commit one charge and the stay together. An interrupted transaction restores the pre-booking snapshot including random state. Allow saves before confirmation or after waking only. Supporting partial stays would require separate refund and resume rules.
3. Follow Kroah's hourly recovery. After each complete elapsed hour remove one fatigue and draw once for an additional six fatigue and six HP. Floor fatigue at zero. Limit healing to missing HP and preserve any existing excess. A two-hour stay beginning at fatigue 20 and HP 10 of 30, threshold 45 and draws 45 then 44, yields 19/10 then 12/16. The candidate reaches 18/10 after hour one. Both finish at 12/16.
4. Anchor recovery to elapsed sleep hours. A 23:30 booking first recovers at 00:30. Preserve the existing quarter-hour phase. At equal times settle effects, then S115 metabolism and its draws, then the hourly rest draw from the journey stream, even at caps. Wake after the final recovery. This differs from using the next wall-clock hour boundary.

[Fatigue and needs](../assets/documentation/kroah-city-st-v2/characterMetabolism.html) and [the approved adaptation](SOURCE_BASELINE.md) apply throughout. Only actual sleep suppresses fatigue accrual. A normal sleep tick adds 64/256 each to hunger and thirst. Heat adds 20/256 thirst. Bloating suspends hunger through the clearing tick. Acceleration alone leaves awake rates intact. Keep existing caps and independent penalty ownership. S141 should pass one recovery event per hour to S116, with elapsed hour, restful flag and requested reduction of one or seven. Never apply a second reduction on wake or reload.

## Reproduction

Run from the project root with the S29 Unicorn dependencies available.

```powershell
$env:PYTHONPATH='tools/reference/s29-python'
python -B tools/probe_s140_sleep.py
python -B tools/check_s140_contract.py
```

Both passed December 17. The [contract fixtures](../tools/check_s140_contract.py) use injected rest draws and low need values. They test a flat fee, bounds, interruption after one recovery, midnight, tick phase, heat and bloating. Runtime event interleaving, actual availability, UI, save restrictions, partition equivalence and real wallet persistence remain S141 integration checks. No gameplay or saves changed.
