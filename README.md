# Sending from the iPhone app

01 Jan 2027 04:55 UTC, simulated iPhone 17 Pro, page pwa-v5780. A pretend FPL: nobody's team was touched.

| What a person does | Result |
|---|---|
| Opens signed in, with his fifteen | PASS |
| A new captain is saved | PASS |
| A substitution is saved | PASS |
| A transfer is sent | PASS |
| Bench Boost goes on | PASS |
| Bench Boost comes off again | PASS |
| A question left on screen while he is away still sends what it says | PASS |
| A save FPL refuses is not called saved | PASS |
| A save that reached FPL but whose answer was lost is not sent wrong | FAIL: Save Lineup? never came up |
| Approve the plan, and he leaves while it is sending | PASS |
| Everything approved is on FPL, and nothing more is asked for | PASS |
| Closed and opened again: still signed in, same team, same captain | PASS |
| Nothing left the phone that should not have | PASS |
| No errors on the page | PASS |

**13 of 14 passed.** Sent: line-up, line-up, 1 transfer(s), line-up+bboost, line-up, line-up, 1 transfer(s), line-up+bboost.

### 1-open

<img src="1-open.png" width="300">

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

### fail-9

<img src="fail-9.png" width="300">

<details><summary>Every press</summary>

```
04:48:10    press Skip the tour at 93,723
04:48:12    Skip the tour: touched, and no click came
04:48:14    storage {"used":2520681,"more":2621440,"why":"QuotaExceededError"}
04:48:16 PASS Opens signed in, with his fifteen
04:48:19    press Barnes’s shirt at 67,474
04:48:21    Barnes’s shirt: touched, and no click came
04:48:21    press Actions at 201,196
04:48:24    Actions: touched, and no click came
04:48:26    press Set Captain at 108,283
04:48:33    press Yes, Save at 266,504
04:48:38    press View Updated Squad at 201,484
04:48:40 PASS A new captain is saved
04:48:43    press Groß’s shirt at 156,474
04:48:45    Groß’s shirt: touched, and no click came
04:48:45    press Actions at 201,196
04:48:48    press Bench at 170,283
04:48:49    press Calafiori’s shirt at 153,724
04:48:51    Calafiori’s shirt: touched, and no click came
04:48:52    press Yes, Save at 266,520
04:48:54    press View Updated Squad at 201,484
04:48:57 PASS A substitution is saved
04:48:59    press N.Jackson’s shirt at 127,584
04:49:00    N.Jackson’s shirt: touched, and no click came
04:49:01    press Actions at 201,196
04:49:02    press Transfer Out at 46,283
04:49:04    press Transfer Browser at 278,251
04:49:07    press Evanilson in the list at 201,381
04:49:08    press Transfer In at 201,742
04:49:10    press Select at 70,411
04:49:12    press Confirm Transfer at 201,664
04:49:14    press Submit at 266,535
04:49:18    press View Updated Squad at 201,503
04:49:19 PASS A transfer is sent
04:49:22    press CHIPS at 280,127
04:49:23    CHIPS: touched, and no click came
04:49:23    press Bench Boost at 201,330
04:49:29    press Play Bench Boost at 201,500
04:49:30    press Activate at 266,494
04:49:35    press Done at 201,493
04:49:36 PASS Bench Boost goes on
04:49:44    press the Chips section at 201,324
04:49:47    press Cancel chip at 209,706
04:49:48    press Cancel chip, sure at 266,494
04:49:51    press Done at 201,493
04:49:58    press the Planner’s cross at 367,93
04:50:00 PASS Bench Boost comes off again
04:50:02    press De Cuyper’s shirt at 53,363
04:50:03    De Cuyper’s shirt: touched, and no click came
04:50:04    press Actions at 201,196
04:50:07    press Set VC at 232,283
04:50:09    home 45
04:51:14    press Yes, Save at 266,504
04:51:16    press View Updated Squad at 201,484
04:51:18 PASS A question left on screen while he is away still sends what it says
04:51:20    press Gabriel’s shirt at 127,363
04:51:21    Gabriel’s shirt: touched, and no click came
04:51:22    press Actions at 201,196
04:51:24    press Set Captain at 108,283
04:51:25    press Yes, Save at 266,504
04:51:38 PASS A save FPL refuses is not called saved
04:51:51    press Wirtz’s shirt at 201,474
04:51:52    Wirtz’s shirt: touched, and no click came
04:51:53    press Actions at 201,196
04:51:55    press Set Captain at 108,283
04:51:56    Set Captain: touched, and no click came
04:52:13 FAIL A save that reached FPL but whose answer was lost is not sent wrong: Save Lineup? never came up
04:52:19    press PLAN at 253,178
04:52:21    press Open Planner at 216,626
04:52:29    press the Squad section at 201,397
04:52:35    press Approve the plan at 201,482
04:52:38    press Approve & send at 272,713
04:52:43    home 40
04:54:04 PASS Approve the plan, and he leaves while it is sending
04:54:22 PASS Everything approved is on FPL, and nothing more is asked for
04:54:25    kill
04:54:56 PASS Closed and opened again: still signed in, same team, same captain
04:54:59 PASS Nothing left the phone that should not have
04:55:01 PASS No errors on the page
```
</details>

Run: https://github.com/kevinquinnart-bit/pointpoacher-ios/actions/runs/53088125955
