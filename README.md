# Sending from the iPhone app

01 Jan 2027 23:07 UTC, simulated iPhone 17 Pro, page pwa-v5785. A pretend FPL: nobody's team was touched.

| What a person does | Result |
|---|---|
| Opens signed in, with his fifteen | PASS |
| A press still counts when the page changes under the finger | FAIL: Actions, page changing (s30): the finger never came |
| A new captain is saved | FAIL: Plan is covered by GW19 Reviewer ✕ |
| A substitution is saved | FAIL: Bench: the finger never came |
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

**12 of 15 passed.** Sent: 1 transfer(s), line-up+bboost, line-up, line-up, line-up, 1 transfer(s), 1 transfer(s), line-up+bboost.

### 1-open

<img src="1-open.png" width="300">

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

### fail-4

<img src="fail-4.png" width="300">

### fail-2

<img src="fail-2.png" width="300">

### fail-3

<img src="fail-3.png" width="300">

<details><summary>Every press</summary>

```
22:42:18    press Skip the tour at 93,723
22:42:42    Skip the tour: touched, and no click came
22:42:42    storage {"used":2568277,"more":2555904,"why":"QuotaExceededError"}
22:42:43    press Plan at 355,178
22:42:59    Plan: touched, and no click came
22:43:04 PASS Opens signed in, with his fifteen
22:43:05    press Barnes’s shirt at 67,474
22:43:24    Barnes’s shirt: touched, and no click came
22:43:31    press Actions, page changing (none) at 201,196
22:44:03    press Actions, page changing (s0) at 201,196
22:44:35    press Actions, page changing (s30) at 201,196
22:47:55 FAIL A press still counts when the page changes under the finger: Actions, page changing (s30): the finger never came
22:48:16 FAIL A new captain is saved: Plan is covered by GW19 Reviewer ✕
22:48:25    press Plan at 355,178
22:48:39    press Barnes’s shirt at 67,474
22:48:45    Barnes’s shirt: touched, and no click came
22:48:45    press Actions at 201,196
22:49:06    press Bench at 170,283
22:55:15 FAIL A substitution is saved: Bench: the finger never came
22:57:37    press Plan at 355,178
22:57:40    Plan: touched, and no click came
22:57:43    press Calvert-Lewin’s shirt at 127,584
22:57:48    Calvert-Lewin’s shirt: touched, and no click came
22:57:49    press Actions at 201,196
22:57:54    press Transfer Out at 46,283
22:57:57    press Transfer Browser at 278,251
22:58:02    press Evanilson in the list at 201,381
22:58:05    press Transfer In at 201,742
22:58:07    press Select at 70,411
22:58:12    press Confirm Transfer at 201,664
22:58:16    press Submit at 266,535
22:58:20    press View Updated Squad at 201,503
22:58:22 PASS A transfer is sent
22:58:25    press CHIPS at 279,127
22:58:26    CHIPS: touched, and no click came
22:58:26    press Bench Boost at 201,330
22:58:32    press Play Bench Boost at 201,500
22:58:34    press Activate at 266,494
22:58:39    press Done at 201,493
22:58:40 PASS Bench Boost goes on
22:58:48    press the Chips section at 201,324
22:58:51    press Cancel chip at 209,706
22:58:52    press Cancel chip, sure at 266,494
22:58:55    press Done at 201,493
22:59:02    press the Planner’s cross at 367,93
22:59:05 PASS Bench Boost comes off again
22:59:08    press De Cuyper’s shirt at 67,363
22:59:09    De Cuyper’s shirt: touched, and no click came
22:59:09    press Actions at 201,196
22:59:10    press Set VC at 232,283
22:59:11    home 45
23:00:17    press Yes, Save at 266,504
23:00:55    press View Updated Squad at 201,484
23:00:58 PASS A question left on screen while he is away still sends what it says
23:01:02    press Gabriel’s shirt at 156,363
23:01:05    Gabriel’s shirt: touched, and no click came
23:01:05    press Actions at 201,196
23:01:07    press Set Captain at 108,283
23:01:09    press Yes, Save at 266,504
23:01:22 PASS A save FPL refuses is not called saved
23:01:36    press Plan at 355,178
23:01:41    press Barnes’s shirt at 67,474
23:01:42    Barnes’s shirt: touched, and no click came
23:01:42    press Actions at 201,196
23:01:44    press Set Captain at 108,283
23:01:45    press Yes, Save at 266,504
23:01:52 PASS A save that reached FPL but whose answer was lost is not sent wrong
23:01:56    press PLAN at 240,178
23:01:57    press Open Planner at 214,716
23:02:07    press the Squad section at 201,397
23:02:14    press Approve the plan at 201,481
23:02:17    press Approve & send at 272,713
23:02:23    home 40
23:03:36 PASS Approve the plan, and he leaves while it is sending
23:03:54 PASS Everything approved is on FPL, and nothing more is asked for
23:03:56    kill
23:04:26    press Plan at 355,178
23:04:38 PASS Closed and opened again: still signed in, same team, same captain
23:04:40 PASS Nothing left the phone that should not have
23:04:42 PASS No errors on the page
```
</details>

Run: https://github.com/kevinquinnart-bit/pointpoacher-ios/actions/runs/53209513910
