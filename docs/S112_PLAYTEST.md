# Five-door stretch playtest

Accepted December 6, 2026: the user reports all tests pass. Instructions below are retained for reproduction.

December 5, 2026. Isolated saves only. Close the game before choosing a checkpoint. Checkpoints 1–11 replace only the S112 test save; checkpoint 0 resumes it. Normal journeys and earlier S07/S108 tests are separate.

From PowerShell, run (change the final checkpoint number as needed):

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "D:\Documents\Local Code\Alternate Reality\tools\start_s112_playtest.ps1" -Checkpoint 1
```

At the title, choose **Load Journey**. The script-policy override applies only to this process, including on the USB drive.

| Checkpoints | Door | Starting side |
| --- | --- | --- |
| 1 / 2 | (12,27) south ↔ (12,28) north | First / reverse |
| 3 / 4 | (12,29) south ↔ (12,30) north | First / reverse |
| 5 / 6 | (54,48) south ↔ (54,49) north | First / reverse |
| 7 / 8 | (12,57) east ↔ (13,57) west | First / reverse |
| 9 / 10 | (17,58) south ↔ (17,59) north | First / reverse |
| 11 | First doorway, legacy revision-2 fixture | Reverse side was already opened |

For checkpoints 1–10:

1. Confirm the door initially looks closed and prevents forward movement.
2. Press E, walk through, then turn around. It should look open from the other side.
3. Walk back without pressing E again. Repeat the crossing; it should stay open.

At one of these doors, press F5 after opening, quit, launch checkpoint **0**, and Load Journey. The door must remain open from either side. Do not select a numbered checkpoint for this persistence check—it intentionally resets the fixture.

For checkpoint 11, Load Journey and cross immediately without E. Both sides should already look open. Save with F5 and reload with F9; it should remain open.

Report any failing checkpoint and what happened. Acceptance remains pending until the player confirms these checks. Automated tests cover older formats, chapter travel, movement in progress and protection of excluded states; they do not replace this visual/input review.
