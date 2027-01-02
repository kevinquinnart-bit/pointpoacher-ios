# Sending from the iPhone app

02 Jan 2027 09:39 UTC, simulated iPhone 18 Pro, iOS 27.2, page pwa-v5785, app made with Xcode 27.2 Build version 27B52. A pretend FPL: nobody's team was touched.

| What a person does | Result |
|---|---|
| Opens signed in, with his fifteen | PASS |
| A press still counts when the page changes under the finger | PASS |
| A new captain is saved | PASS |
| A substitution is saved | PASS |
| A transfer is sent | PASS |
| Bench Boost goes on | PASS |
| Bench Boost comes off again | PASS |
| A question left on screen while he is away still sends what it says | PASS |
| A save FPL refuses is not called saved | PASS |
| A save that reached FPL but whose answer was lost is not sent wrong | PASS |
| Approve the plan, and he leaves while it is sending | PASS |
| Everything approved is on FPL, and nothing more is asked for | PASS |
| Closed and opened again: still signed in, same team, same captain | PASS |
| Nothing left the phone that should not have | PASS |
| No errors on the page | PASS |

**15 of 15 passed.** Sent: line-up, line-up, 1 transfer(s), line-up+bboost, line-up, line-up, line-up, 1 transfer(s), 1 transfer(s), line-up+bboost.

### 1-open

<img src="1-open.png" width="300">

### 1b-busy

<img src="1b-busy.png" width="300">

### 2-captain

<img src="2-captain.png" width="300">

### 3-transfer

<img src="3-transfer.png" width="300">

### 4-transfer-sent

<img src="4-transfer-sent.png" width="300">

### 5-chip-on

<img src="5-chip-on.png" width="300">

### 6-back

<img src="6-back.png" width="300">

### 7-refused

<img src="7-refused.png" width="300">

### 8-planner

<img src="8-planner.png" width="300">

### 9-approve

<img src="9-approve.png" width="300">

### 10-approved

<img src="10-approved.png" width="300">

### 11-opened-again

<img src="11-opened-again.png" width="300">

<details><summary>Every press</summary>

```
09:30:56    press Skip the tour at 93,723
09:30:59    Skip the tour: touched, and no click came
09:31:00    storage {"used":2467349,"more":2752512,"why":"QuotaExceededError"}
09:31:02    press Plan at 355,178
09:31:03    Plan: touched, and no click came
09:31:07 PASS Opens signed in, with his fifteen
09:31:10    press Barnes’s shirt at 67,474
09:31:16    Barnes’s shirt: touched, and no click came
09:31:21    press Actions, page changing (none) at 201,196
09:31:24    press Actions, page changing (s0) at 201,196
09:31:29    Actions, page changing (s0): touched, and no click came
09:31:31    press Actions, page changing (s30) at 201,196
09:31:33    Actions, page changing (s30): touched, and no click came
09:31:36    press Actions, page changing (e0) at 201,196
09:31:38    Actions, page changing (e0): touched, and no click came
09:31:41    press Actions, page changing (e15) at 201,196
09:31:45    press Actions, page changing (s0) at 201,196
09:31:49    press Actions, page changing (s0) at 201,196
09:31:50    Actions, page changing (s0): touched, and no click came
09:31:52    press Actions, page changing (e0) at 201,196
09:31:53    Actions, page changing (e0): touched, and no click came
09:31:55    press Actions, page changing (e15) at 201,196
09:31:59    press Actions, page changing (s0) at 201,196
09:32:03    press Actions, page changing (none) at 201,196
09:32:06    presses none:ok(1/1) s0:ok(0/1) s30:ok(0/1) e0:ok(0/1) e15:ok(1/1) s0:ok(1/1) s0:ok(0/1) e0:ok(0/1) e15:ok(1/1) s0:ok(1/1) none:ok(1/1)
09:32:10 PASS A press still counts when the page changes under the finger
09:32:15    press Plan at 355,178
09:32:19    press Barnes’s shirt at 67,474
09:32:20    Barnes’s shirt: touched, and no click came
09:32:20    press Actions at 201,196
09:32:22    press Set Captain at 108,283
09:32:25    press Yes, Save at 266,505
09:32:27    press View Updated Squad at 201,484
09:32:29 PASS A new captain is saved
09:32:32    press Groß’s shirt at 156,474
09:32:33    Groß’s shirt: touched, and no click came
09:32:34    press Actions at 201,196
09:32:36    press Bench at 170,283
09:32:37    press Calafiori’s shirt at 153,723
09:32:39    Calafiori’s shirt: touched, and no click came
09:32:39    press Yes, Save at 266,520
09:32:42    press View Updated Squad at 201,484
09:32:44 PASS A substitution is saved
09:32:47    press Calvert-Lewin’s shirt at 127,583
09:32:49    Calvert-Lewin’s shirt: touched, and no click came
09:32:49    press Actions at 201,196
09:32:50    press Transfer Out at 46,283
09:32:52    press Transfer Browser at 278,252
09:32:54    press Evanilson in the list at 201,381
09:32:56    press Transfer In at 201,742
09:32:57    press Select at 70,412
09:33:00    press Confirm Transfer at 201,664
09:33:02    press Submit at 266,535
09:33:06    press View Updated Squad at 201,503
09:33:08 PASS A transfer is sent
09:33:11    press CHIPS at 280,127
09:33:13    CHIPS: touched, and no click came
09:33:14    press Bench Boost at 201,330
09:33:20    press Play Bench Boost at 201,503
09:33:22    press Activate at 266,495
09:33:27    press Done at 201,494
09:33:29 PASS Bench Boost goes on
09:33:37    press the Chips section at 201,326
09:33:40    press Cancel chip at 209,709
09:33:41    press Cancel chip, sure at 266,495
09:33:44    press Done at 201,494
09:33:51    press the Planner’s cross at 367,93
09:33:54 PASS Bench Boost comes off again
09:33:58    press De Cuyper’s shirt at 53,364
09:33:59    De Cuyper’s shirt: touched, and no click came
09:34:00    press Actions at 201,196
09:34:01    press Set VC at 232,283
09:34:02    home 45
09:35:05    press Yes, Save at 266,505
09:35:07    press View Updated Squad at 201,484
09:35:09 PASS A question left on screen while he is away still sends what it says
09:35:12    press Gabriel’s shirt at 127,364
09:35:14    Gabriel’s shirt: touched, and no click came
09:35:14    press Actions at 201,196
09:35:16    press Set Captain at 108,283
09:35:17    press Yes, Save at 266,505
09:35:30 PASS A save FPL refuses is not called saved
09:35:44    press Plan at 355,178
09:35:49    press Wirtz’s shirt at 201,474
09:35:50    Wirtz’s shirt: touched, and no click came
09:35:51    press Actions at 201,196
09:35:53    press Set Captain at 108,283
09:35:54    press Yes, Save at 266,505
09:36:02 PASS A save that reached FPL but whose answer was lost is not sent wrong
09:36:05    press PLAN at 240,178
09:36:21    press Open Planner at 217,640
09:36:36    press the Squad section at 201,399
09:36:46    press Approve the plan at 201,482
09:36:56    press Approve & send at 272,713
09:37:02    home 40
09:38:14 PASS Approve the plan, and he leaves while it is sending
09:38:33 PASS Everything approved is on FPL, and nothing more is asked for
09:38:35    kill
09:39:26    press Plan at 355,178
09:39:27    Plan: touched, and no click came
09:39:33 PASS Closed and opened again: still signed in, same team, same captain
09:39:35 PASS Nothing left the phone that should not have
09:39:37 PASS No errors on the page
```
</details>

Run: https://github.com/kevinquinnart-bit/pointpoacher-ios/actions/runs/53277297623
