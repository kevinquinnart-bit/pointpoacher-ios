# Sending from the iPhone app

02 Jan 2027 06:22 UTC, simulated iPhone 18 Pro, iOS 27.2, page pwa-v5785, app made with Xcode 26.6 Build version 17F113. A pretend FPL: nobody's team was touched.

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
06:10:47    press Skip the tour at 93,723
06:10:49    Skip the tour: touched, and no click came
06:10:51    storage {"used":2568161,"more":2555904,"why":"QuotaExceededError"}
06:10:52    press Plan at 355,178
06:10:57 PASS Opens signed in, with his fifteen
06:11:01    press Barnes’s shirt at 67,474
06:11:03    Barnes’s shirt: touched, and no click came
06:11:08    press Actions, page changing (none) at 201,196
06:11:13    press Actions, page changing (s0) at 201,196
06:11:14    Actions, page changing (s0): touched, and no click came
06:11:16    press Actions, page changing (s30) at 201,196
06:11:19    press Actions, page changing (e0) at 201,196
06:11:23    press Actions, page changing (e15) at 201,196
06:11:27    press Actions, page changing (s0) at 201,196
06:11:30    press Actions, page changing (s0) at 201,196
06:11:32    Actions, page changing (s0): touched, and no click came
06:11:34    press Actions, page changing (e0) at 201,196
06:11:37    press Actions, page changing (e15) at 201,196
06:11:41    press Actions, page changing (s0) at 201,196
06:11:44    press Actions, page changing (none) at 201,196
06:11:47    presses none:ok(1/1) s0:ok(0/1) s30:ok(0/1) e0:ok(0/1) e15:ok(1/1) s0:ok(1/1) s0:ok(0/1) e0:ok(0/1) e15:ok(1/1) s0:ok(1/1) none:ok(1/1)
06:11:51 PASS A press still counts when the page changes under the finger
06:11:56    press Plan at 355,178
06:12:00    press Barnes’s shirt at 67,474
06:12:01    Barnes’s shirt: touched, and no click came
06:12:01    press Actions at 201,196
06:12:03    press Set Captain at 108,283
06:12:05    press Yes, Save at 266,505
06:12:07    press View Updated Squad at 201,484
06:12:09 PASS A new captain is saved
06:12:13    press Groß’s shirt at 156,474
06:12:14    Groß’s shirt: touched, and no click came
06:12:14    press Actions at 201,196
06:12:15    press Bench at 170,283
06:12:16    press Calafiori’s shirt at 153,723
06:12:18    Calafiori’s shirt: touched, and no click came
06:12:18    press Yes, Save at 266,520
06:12:20    press View Updated Squad at 201,484
06:12:22 PASS A substitution is saved
06:12:25    press Calvert-Lewin’s shirt at 127,583
06:12:26    Calvert-Lewin’s shirt: touched, and no click came
06:12:27    press Actions at 201,196
06:12:29    press Transfer Out at 46,283
06:12:30    press Transfer Browser at 278,252
06:12:33    press Evanilson in the list at 201,381
06:12:34    press Transfer In at 201,742
06:12:36    press Select at 70,412
06:12:39    press Confirm Transfer at 201,664
06:12:40    press Submit at 266,535
06:12:43    press View Updated Squad at 201,503
06:12:46 PASS A transfer is sent
06:12:49    press CHIPS at 280,127
06:12:50    CHIPS: touched, and no click came
06:12:51    press Bench Boost at 201,330
06:12:57    press Play Bench Boost at 201,503
06:12:58    press Activate at 266,495
06:13:05    press Done at 201,494
06:13:06 PASS Bench Boost goes on
06:13:14    press the Chips section at 201,326
06:13:18    press Cancel chip at 209,709
06:13:19    press Cancel chip, sure at 266,495
06:13:23    press Done at 201,494
06:13:30    press the Planner’s cross at 367,93
06:13:33 PASS Bench Boost comes off again
06:13:36    press De Cuyper’s shirt at 53,364
06:13:37    De Cuyper’s shirt: touched, and no click came
06:13:38    press Actions at 201,196
06:13:40    press Set VC at 232,283
06:13:42    home 45
06:14:44    press Yes, Save at 266,505
06:14:46    press View Updated Squad at 201,484
06:14:48 PASS A question left on screen while he is away still sends what it says
06:14:51    press Gabriel’s shirt at 127,364
06:14:53    Gabriel’s shirt: touched, and no click came
06:14:53    press Actions at 201,196
06:14:55    press Set Captain at 108,283
06:14:57    press Yes, Save at 266,505
06:15:10 PASS A save FPL refuses is not called saved
06:15:24    press Plan at 355,178
06:15:29    press Wirtz’s shirt at 201,474
06:15:30    Wirtz’s shirt: touched, and no click came
06:15:30    press Actions at 201,196
06:15:33    press Set Captain at 108,283
06:15:34    press Yes, Save at 266,505
06:15:42 PASS A save that reached FPL but whose answer was lost is not sent wrong
06:15:45    press PLAN at 240,178
06:15:46    press Open Planner at 214,657
06:15:54    press the Squad section at 201,399
06:16:00    press Approve the plan at 201,482
06:16:02    press Approve & send at 272,713
06:16:08    home 40
06:17:30 PASS Approve the plan, and he leaves while it is sending
06:17:49 PASS Everything approved is on FPL, and nothing more is asked for
06:17:50    kill
06:18:55    press Plan at 355,178
06:19:02 PASS Closed and opened again: still signed in, same team, same captain
06:19:05 PASS Nothing left the phone that should not have
06:19:07 PASS No errors on the page
```
</details>

Run: https://github.com/kevinquinnart-bit/pointpoacher-ios/actions/runs/53257707855
