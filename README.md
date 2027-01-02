# Sending from the iPhone app

02 Jan 2027 09:32 UTC, simulated iPhone 16 Pro, iOS 18.6, page pwa-v5785, app made with Xcode 27.2 Build version 27B52. A pretend FPL: nobody's team was touched.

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
09:25:08    press Skip the tour at 93,723
09:25:10    Skip the tour: touched, and no click came
09:25:12    storage {"used":2568343,"more":2555904,"why":"QuotaExceededError"}
09:25:13    press Plan at 355,178
09:25:18 PASS Opens signed in, with his fifteen
09:25:21    press Barnes’s shirt at 67,474
09:25:23    Barnes’s shirt: touched, and no click came
09:25:28    press Actions, page changing (none) at 201,196
09:25:35    press Actions, page changing (s0) at 201,196
09:25:36    Actions, page changing (s0): touched, and no click came
09:25:38    press Actions, page changing (s30) at 201,196
09:25:45    press Actions, page changing (e0) at 201,196
09:25:49    press Actions, page changing (e15) at 201,196
09:25:53    press Actions, page changing (s0) at 201,196
09:25:56    press Actions, page changing (s0) at 201,196
09:25:57    Actions, page changing (s0): touched, and no click came
09:26:00    press Actions, page changing (e0) at 201,196
09:26:00    Actions, page changing (e0): touched, and no click came
09:26:03    press Actions, page changing (e15) at 201,196
09:26:06    press Actions, page changing (s0) at 201,196
09:26:10    press Actions, page changing (none) at 201,196
09:26:13    presses none:ok(1/1) s0:ok(0/1) s30:ok(0/1) e0:ok(0/1) e15:ok(1/1) s0:ok(1/1) s0:ok(0/1) e0:ok(0/1) e15:ok(1/1) s0:ok(1/1) none:ok(1/1)
09:26:17 PASS A press still counts when the page changes under the finger
09:26:22    press Plan at 355,178
09:26:26    press Barnes’s shirt at 67,474
09:26:27    Barnes’s shirt: touched, and no click came
09:26:27    press Actions at 201,196
09:26:29    press Set Captain at 108,283
09:26:33    press Yes, Save at 266,504
09:26:35    press View Updated Squad at 201,484
09:26:37 PASS A new captain is saved
09:26:40    press Groß’s shirt at 156,474
09:26:41    Groß’s shirt: touched, and no click came
09:26:41    press Actions at 201,196
09:26:43    press Bench at 170,283
09:26:44    press Calafiori’s shirt at 153,724
09:26:46    Calafiori’s shirt: touched, and no click came
09:26:46    press Yes, Save at 266,520
09:26:49    press View Updated Squad at 201,484
09:26:51 PASS A substitution is saved
09:26:55    press Calvert-Lewin’s shirt at 127,584
09:26:56    Calvert-Lewin’s shirt: touched, and no click came
09:26:56    press Actions at 201,196
09:26:58    press Transfer Out at 46,283
09:26:59    press Transfer Browser at 278,251
09:27:02    press Evanilson in the list at 201,381
09:27:03    press Transfer In at 201,742
09:27:05    press Select at 70,411
09:27:07    press Confirm Transfer at 201,664
09:27:08    press Submit at 266,535
09:27:12    press View Updated Squad at 201,503
09:27:14 PASS A transfer is sent
09:27:17    press CHIPS at 280,127
09:27:18    CHIPS: touched, and no click came
09:27:18    press Bench Boost at 201,322
09:27:24    press Play Bench Boost at 201,500
09:27:26    press Activate at 266,494
09:27:31    press Done at 201,493
09:27:32 PASS Bench Boost goes on
09:27:41    press the Chips section at 201,324
09:27:44    press Cancel chip at 209,706
09:27:46    press Cancel chip, sure at 266,494
09:27:50    press Done at 201,493
09:27:58    press the Planner’s cross at 367,93
09:28:00 PASS Bench Boost comes off again
09:28:04    press De Cuyper’s shirt at 53,363
09:28:05    De Cuyper’s shirt: touched, and no click came
09:28:05    press Actions at 201,196
09:28:06    press Set VC at 232,283
09:28:08    home 45
09:29:12    press Yes, Save at 266,504
09:29:14    press View Updated Squad at 201,484
09:29:16 PASS A question left on screen while he is away still sends what it says
09:29:19    press Gabriel’s shirt at 127,363
09:29:20    Gabriel’s shirt: touched, and no click came
09:29:21    press Actions at 201,196
09:29:22    press Set Captain at 108,283
09:29:23    press Yes, Save at 266,504
09:29:37 PASS A save FPL refuses is not called saved
09:29:51    press Plan at 355,178
09:29:56    press Wirtz’s shirt at 201,474
09:29:58    Wirtz’s shirt: touched, and no click came
09:29:58    press Actions at 201,196
09:30:01    press Set Captain at 108,283
09:30:03    press Yes, Save at 266,504
09:30:10 PASS A save that reached FPL but whose answer was lost is not sent wrong
09:30:14    press PLAN at 240,178
09:30:15    press Open Planner at 214,657
09:30:23    press the Squad section at 201,397
09:30:29    press Approve the plan at 201,481
09:30:32    press Approve & send at 272,713
09:30:37    home 40
09:31:52 PASS Approve the plan, and he leaves while it is sending
09:32:10 PASS Everything approved is on FPL, and nothing more is asked for
09:32:12    kill
09:32:39    press Plan at 355,178
09:32:41    Plan: touched, and no click came
09:32:44 PASS Closed and opened again: still signed in, same team, same captain
09:32:46 PASS Nothing left the phone that should not have
09:32:48 PASS No errors on the page
```
</details>

Run: https://github.com/kevinquinnart-bit/pointpoacher-ios/actions/runs/53277299575
