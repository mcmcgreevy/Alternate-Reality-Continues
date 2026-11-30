# S108 ordinary door behavior reconciliation

November 29, 2026. The player correctly identified a physical inconsistency: the old implementation made the reverse face look closed after crossing, then left both sides open only after opening each separately. The initial claim that checkpoints 1–6 passed was premature. Matching the implementation was not sufficient acceptance of a coherent doorway.

## Evidence and its limits

The archived Kroah ST City v2.0 World text and existing map research establish these three doorways but do not specify a persistent open/closed lifecycle. Earlier candidate analysis distinguished drawing from passage eligibility and explicitly did not establish our E-to-open interaction as original behavior.

The new bounded executable probe runs checksum-verified candidate module05 from $1058 to either $10a8 (before arrival handling) or $10f0 (blocked continuation). Across all 16 face nibbles, values below 7 cross and values 7–15 block. Door nibble 3 crosses without consulting a separate open flag. The source/view face and module/map bytes remain unchanged in this branch. Feedback bytes and the movement coordinate are written as shown in the trace.

This proves only that local branch's behavior. It excludes earlier input, arrival callbacks and rendering, and cannot establish full-game animations, automatic closing or the absence of persistent state elsewhere. It supplies no justification for the remake's former two-direction opening requirement. A supplementary web search did not supply a verified same-edition persistence rule; no new external document was used as implementation authority.

Reproduce with `PYTHONPATH=tools/reference/s29-python` and `python tools/probe_s108_st_passage.py` after the existing checksum-verified S29 extraction. [Probe results](s108/st-passage-probe.json) preserve exact source hash, branch traces, memory writes and limitations. The original archive is unchanged; this is a derived analysis artifact.

## Explicitly approved remake choice

The user selected **one shared persistent state** on November 29. Keep E-to-open for S108's three confirmed ordinary two-way doors. Opening either side opens the same doorway from both sides; it stays open on later crossings and after save/load. There is no automatic closing or second opening requirement.

This is an approved interaction adaptation, not a recovered ST persistence rule. It applies only to the pairs at (10,30)/(10,31), (11,31)/(12,31) and (10,32)/(11,32). Other doors, secret passages, service entrances and one-way boundaries keep their existing rules. Passage eligibility still checks the approached map face independently of open-state storage.

## Implementation and save compatibility

City geometry revision 2 retains the same eight corrected map faces as revision 1; save format remains v9. Each of the three doorways now uses one canonical state key. Both rendering and movement resolve either approached face to that key. Unrelated keys are untouched.

Version-9 revision-1 test saves migrate using the logical OR of the two former face values: if the player opened either side, the shared doorway remains open. The reverse duplicate key is removed. Revisions 1 and 2 load; future revisions reject atomically. Versions 3–8 still reset these former-wall keys so a legacy arbitrary key cannot open a newly added door. The restored wall's two obsolete keys are still retired.

Regression checks cover opening from either side, immediate return without another E press, repeated traversal, current save/load, each old face-state combination, stable migrated resaves and preservation of unrelated directional state. Existing route checks protect other one-way behavior.

## Acceptance status

Checkpoints 1–6 are reopened for the corrected shared-door behavior. Wall checkpoints 7–8 remain accepted. Save/restart and the return-route/Dungeon checks remain pending as previously reported. S108 and draft PR #149 stay open and unmerged until the updated player acceptance is complete.

## Broader reconciliation follow-up

[S112 #150](https://github.com/mcmcgreevy/Alternate-Reality-Continues/issues/150) tracks consistent ordinary two-way door state and explicit decisions on whether, how and when doors close, including controls/triggers, timing, occupancy and persistence. No closing policy has been approved. This remains outside S108 and the committed sprint.
