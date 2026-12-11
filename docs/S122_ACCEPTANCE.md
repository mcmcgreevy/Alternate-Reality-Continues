# S122 — Verification and player acceptance

December 11, 2026: the user reported “Playtest passed.” Player acceptance is complete with no reported defects. Subsequently merged and published in PR #165 at `b262936` after explicit user authorization. S122 is closed/Done; the sprint remains open by user direction.

Published in [PR #165](https://github.com/mcmcgreevy/Alternate-Reality-Continues/pull/165), implementation commit `5de685b`. The earlier automatic-review block was resolved by explicit merge authorization; repository main contains the accepted change. No standalone binary release is claimed.

Automated verification with bundled Godot 4.5.1 and isolated `tools/appdata-s122-tests`: S122 feedback suite 408 checks, zero failures; S112/S121 shared-door and legacy-save suite 1,428 checks, zero failures; original route/directional-door/save/production-scene suite PASS. `git diff --check` passed. The production keyboard test enters an existing journey explicitly; its first run incorrectly left the title screen active and was corrected before the passing run.

The focused scene check verifies E-to-journal routing; the user's subsequent passing playtest supplies player acceptance of visible feedback. No normal player saves were used by automated verification. No runtime changes followed the passing checks or player acceptance.

## Five-minute player test

Reuse the existing isolated S121 launcher from the project directory:

```powershell
powershell -ExecutionPolicy Bypass -File tools/start_s121_playtest.ps1 -Checkpoint 1
```

This resets only the S121 test checkpoint. Choose **Load Journey**.

1. Press E: “The door opens.” Press E again: “The door is already open.”
2. Walk through, turn around, and press E: already-open feedback; the doorway stays open and can be crossed back.
3. Press F5, then F9 to load. Face the open doorway and press E again: already-open feedback, still passable.
4. Repeat using `-Checkpoint 3` for the second street doorway. Checkpoint 2 or 4 can start from the reverse side; checkpoint 5 provides the legacy reverse-open save.

The user accepted this playtest December 11 and authorized its completed integration. Sprint review remains scheduled separately; story completion does not close the sprint.
