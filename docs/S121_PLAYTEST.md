# S121 two-door playtest

December 6, 2026. Player tests accepted December 7; repeated-E feedback is tracked separately as S122. These fixtures use a separate S121 save directory; normal journeys and S07/S108/S112 tests are untouched.

Close the game before selecting another checkpoint. Run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "D:\Documents\Local Code\Alternate Reality\tools\start_s121_playtest.ps1" -Checkpoint 1
```

Choose **Load Journey** at the title. Change the final checkpoint number for each case. The execution-policy override is process-only and supports the USB-drive workflow.

| Checkpoint | Position and facing | Expected starting state |
| --- | --- | --- |
| 1 | (5,18), east | First door closed |
| 2 | (6,18), west | Same door closed, opposite approach |
| 3 | (4,23), east | Second door closed |
| 4 | (5,23), west | Same door closed, opposite approach |
| 5 | (5,18), east | Revision-3 save: reverse face was opened; both sides should load open |
| 0 | Resume your S121 save | Retains whatever you last saved; does not generate a checkpoint |

For checkpoints **1–4**:

1. Confirm the door directly in front of you looks closed and blocks forward movement.
2. Press E, walk through, turn around and return without another E press. The same doorway should look open from either side.
3. Cross again. It should remain open. A different closed door farther along the passage is expected; only the selected doorway is shared.

At either opened door, press **F5**, quit, launch checkpoint **0**, and choose Load Journey. Confirm the same doorway remains open from both sides. Do not choose a numbered checkpoint for this persistence check: numbered checkpoints intentionally replace only the S121 test fixture.

For checkpoint **5**, load and cross immediately without E. Turn back and return. Save with F5 and reload with F9; the opening must persist.

Estimated review: 10–15 minutes. Report any failing checkpoint and the observed behavior. Automated checks cover legacy formats, waiting, animated travel and chapter persistence; player acceptance of the visuals and input flow is still required before merge.
