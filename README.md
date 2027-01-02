# Sending from the iPhone app

02 Jan 2027 06:50 UTC, simulated iPhone 18 Pro, iOS 27.2, page pwa-v5785, app made with Xcode 27.2 Build version 27B52. A pretend FPL: nobody's team was touched.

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
06:41:49    press Skip the tour at 93,723
06:41:51    Skip the tour: touched, and no click came
06:41:52    storage {"used":2467501,"more":2752512,"why":"QuotaExceededError"}
06:41:54    press Plan at 355,178
06:41:59 PASS Opens signed in, with his fifteen
06:42:02    press Barnes’s shirt at 67,474
06:42:03    Barnes’s shirt: touched, and no click came
06:42:08    press Actions, page changing (none) at 201,196
06:42:12    press Actions, page changing (s0) at 201,196
06:42:12    Actions, page changing (s0): touched, and no click came
06:42:15    press Actions, page changing (s30) at 201,196
06:42:18    press Actions, page changing (e0) at 201,196
06:42:21    press Actions, page changing (e15) at 201,196
06:42:25    press Actions, page changing (s0) at 201,196
06:42:28    press Actions, page changing (s0) at 201,196
06:42:29    Actions, page changing (s0): touched, and no click came
06:42:31    press Actions, page changing (e0) at 201,196
06:42:32    Actions, page changing (e0): touched, and no click came
06:42:34    press Actions, page changing (e15) at 201,196
06:42:37    press Actions, page changing (s0) at 201,196
06:42:41    press Actions, page changing (none) at 201,196
06:42:44    presses none:ok(1/1) s0:ok(0/1) s30:ok(0/1) e0:ok(0/1) e15:ok(1/1) s0:ok(1/1) s0:ok(0/1) e0:ok(0/1) e15:ok(1/1) s0:ok(1/1) none:ok(1/1)
06:42:47 PASS A press still counts when the page changes under the finger
06:42:52    press Plan at 355,178
06:42:56    press Barnes’s shirt at 67,474
06:42:58    Barnes’s shirt: touched, and no click came
06:42:58    press Actions at 201,196
06:43:00    press Set Captain at 108,283
06:43:03    press Yes, Save at 266,505
06:43:05    press View Updated Squad at 201,484
06:43:07 PASS A new captain is saved
06:43:10    press Groß’s shirt at 156,474
06:43:12    Groß’s shirt: touched, and no click came
06:43:12    press Actions at 201,196
06:43:14    press Bench at 170,283
06:43:15    press Calafiori’s shirt at 153,723
06:43:17    Calafiori’s shirt: touched, and no click came
06:43:17    press Yes, Save at 266,520
06:43:20    press View Updated Squad at 201,484
06:43:22 PASS A substitution is saved
06:43:25    press Calvert-Lewin’s shirt at 127,583
06:43:26    Calvert-Lewin’s shirt: touched, and no click came
06:43:26    press Actions at 201,196
06:43:28    press Transfer Out at 46,283
06:43:29    press Transfer Browser at 278,252
06:43:31    press Evanilson in the list at 201,381
06:43:32    press Transfer In at 201,742
06:43:34    press Select at 70,412
06:43:37    press Confirm Transfer at 201,664
06:43:38    press Submit at 266,535
06:43:42    press View Updated Squad at 201,503
06:43:44 PASS A transfer is sent
06:43:47    press CHIPS at 280,127
06:43:48    CHIPS: touched, and no click came
06:43:48    press Bench Boost at 201,330
06:43:54    press Play Bench Boost at 201,503
06:43:55    press Activate at 266,495
06:44:01    press Done at 201,494
06:44:02 PASS Bench Boost goes on
06:44:10    press the Chips section at 201,326
06:44:13    press Cancel chip at 209,709
06:44:14    press Cancel chip, sure at 266,495
06:44:18    press Done at 201,494
06:44:25    press the Planner’s cross at 367,93
06:44:28 PASS Bench Boost comes off again
06:44:31    press De Cuyper’s shirt at 53,364
06:44:33    De Cuyper’s shirt: touched, and no click came
06:44:33    press Actions at 201,196
06:44:34    press Set VC at 232,283
06:44:36    home 45
06:45:38    press Yes, Save at 266,505
06:45:41    press View Updated Squad at 201,484
06:45:43 PASS A question left on screen while he is away still sends what it says
06:45:46    press Gabriel’s shirt at 127,364
06:45:47    Gabriel’s shirt: touched, and no click came
06:45:47    press Actions at 201,196
06:45:49    press Set Captain at 108,283
06:45:50    press Yes, Save at 266,505
06:46:04 PASS A save FPL refuses is not called saved
06:46:17    press Plan at 355,178
06:46:23    press Wirtz’s shirt at 201,474
06:46:24    Wirtz’s shirt: touched, and no click came
06:46:25    press Actions at 201,196
06:46:27    press Set Captain at 108,283
06:46:28    press Yes, Save at 266,505
06:46:35 PASS A save that reached FPL but whose answer was lost is not sent wrong
06:46:38    press PLAN at 240,178
06:46:40    press Open Planner at 214,657
06:46:47    press the Squad section at 201,399
06:46:53    press Approve the plan at 201,482
06:46:56    press Approve & send at 272,713
06:47:01    home 40
06:48:15 PASS Approve the plan, and he leaves while it is sending
06:48:41 PASS Everything approved is on FPL, and nothing more is asked for
06:48:43    kill
06:50:06    press Plan at 355,178
06:50:14 PASS Closed and opened again: still signed in, same team, same captain
06:50:16 PASS Nothing left the phone that should not have
06:50:18 PASS No errors on the page
```
</details>

Run: https://github.com/kevinquinnart-bit/pointpoacher-ios/actions/runs/53260949879
