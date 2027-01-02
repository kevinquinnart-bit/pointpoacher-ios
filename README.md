# Sending from the iPhone app

02 Jan 2027 06:54 UTC, simulated iPhone 17 Pro, iOS 26.5, page pwa-v5785, app made with Xcode 27.2 Build version 27B52. A pretend FPL: nobody's team was touched.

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
06:46:48    press Skip the tour at 93,723
06:46:50    Skip the tour: touched, and no click came
06:46:52    storage {"used":2568214,"more":2555904,"why":"QuotaExceededError"}
06:46:53    press Plan at 355,178
06:46:59 PASS Opens signed in, with his fifteen
06:47:02    press Barnes’s shirt at 67,474
06:47:07    Barnes’s shirt: touched, and no click came
06:47:12    press Actions, page changing (none) at 201,196
06:47:17    press Actions, page changing (s0) at 201,196
06:47:20    Actions, page changing (s0): touched, and no click came
06:47:22    press Actions, page changing (s30) at 201,196
06:47:24    Actions, page changing (s30): touched, and no click came
06:47:26    press Actions, page changing (e0) at 201,196
06:47:27    Actions, page changing (e0): touched, and no click came
06:47:30    press Actions, page changing (e15) at 201,196
06:47:33    press Actions, page changing (s0) at 201,196
06:47:37    press Actions, page changing (s0) at 201,196
06:47:39    Actions, page changing (s0): touched, and no click came
06:47:42    press Actions, page changing (e0) at 201,196
06:47:43    Actions, page changing (e0): touched, and no click came
06:47:45    press Actions, page changing (e15) at 201,196
06:47:48    press Actions, page changing (s0) at 201,196
06:47:52    press Actions, page changing (none) at 201,196
06:47:55    presses none:ok(1/1) s0:ok(0/1) s30:ok(0/1) e0:ok(0/1) e15:ok(1/1) s0:ok(1/1) s0:ok(0/1) e0:ok(0/1) e15:ok(1/1) s0:ok(1/1) none:ok(1/1)
06:47:59 PASS A press still counts when the page changes under the finger
06:48:05    press Plan at 355,178
06:48:08    press Barnes’s shirt at 67,474
06:48:09    Barnes’s shirt: touched, and no click came
06:48:10    press Actions at 201,196
06:48:12    press Set Captain at 108,283
06:48:15    press Yes, Save at 266,504
06:48:17    press View Updated Squad at 201,484
06:48:18 PASS A new captain is saved
06:48:22    press Groß’s shirt at 156,474
06:48:23    Groß’s shirt: touched, and no click came
06:48:23    press Actions at 201,196
06:48:24    press Bench at 170,283
06:48:25    press Calafiori’s shirt at 153,724
06:48:27    Calafiori’s shirt: touched, and no click came
06:48:27    press Yes, Save at 266,520
06:48:30    press View Updated Squad at 201,484
06:48:31 PASS A substitution is saved
06:48:35    press Calvert-Lewin’s shirt at 127,584
06:48:36    Calvert-Lewin’s shirt: touched, and no click came
06:48:36    press Actions at 201,196
06:48:37    press Transfer Out at 46,283
06:48:39    press Transfer Browser at 278,251
06:48:41    press Evanilson in the list at 201,381
06:48:43    press Transfer In at 201,742
06:48:44    press Select at 70,411
06:48:47    press Confirm Transfer at 201,664
06:48:48    press Submit at 266,535
06:48:52    press View Updated Squad at 201,503
06:48:54 PASS A transfer is sent
06:48:57    press CHIPS at 280,127
06:48:58    CHIPS: touched, and no click came
06:48:58    press Bench Boost at 201,330
06:49:04    press Play Bench Boost at 201,500
06:49:05    press Activate at 266,494
06:49:10    press Done at 201,493
06:49:11 PASS Bench Boost goes on
06:49:20    press the Chips section at 201,324
06:49:22    press Cancel chip at 209,706
06:49:23    press Cancel chip, sure at 266,494
06:49:26    press Done at 201,493
06:49:33    press the Planner’s cross at 367,93
06:49:36 PASS Bench Boost comes off again
06:49:39    press De Cuyper’s shirt at 53,363
06:49:40    De Cuyper’s shirt: touched, and no click came
06:49:40    press Actions at 201,196
06:49:42    press Set VC at 232,283
06:49:43    home 45
06:50:46    press Yes, Save at 266,504
06:50:48    press View Updated Squad at 201,484
06:50:50 PASS A question left on screen while he is away still sends what it says
06:50:53    press Gabriel’s shirt at 127,363
06:50:54    Gabriel’s shirt: touched, and no click came
06:50:55    press Actions at 201,196
06:50:57    press Set Captain at 108,283
06:50:58    press Yes, Save at 266,504
06:51:11 PASS A save FPL refuses is not called saved
06:51:25    press Plan at 355,178
06:51:30    press Wirtz’s shirt at 201,474
06:51:31    Wirtz’s shirt: touched, and no click came
06:51:32    press Actions at 201,196
06:51:33    press Set Captain at 108,283
06:51:34    press Yes, Save at 266,504
06:51:41 PASS A save that reached FPL but whose answer was lost is not sent wrong
06:51:45    press PLAN at 240,178
06:51:46    press Open Planner at 214,657
06:51:56    press the Squad section at 201,397
06:52:02    press Approve the plan at 201,481
06:52:05    press Approve & send at 272,713
06:52:10    home 40
06:53:32 PASS Approve the plan, and he leaves while it is sending
06:53:51 PASS Everything approved is on FPL, and nothing more is asked for
06:53:53    kill
06:54:21    press Plan at 355,178
06:54:23    Plan: touched, and no click came
06:54:28 PASS Closed and opened again: still signed in, same team, same captain
06:54:30 PASS Nothing left the phone that should not have
06:54:33 PASS No errors on the page
```
</details>

Run: https://github.com/kevinquinnart-bit/pointpoacher-ios/actions/runs/53260953356
