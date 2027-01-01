# Sending from the iPhone app

01 Jan 2027 23:27 UTC, simulated iPhone 17 Pro, page ?. A pretend FPL: nobody's team was touched.

| What a person does | Result |
|---|---|
| The steps did not finish | FAIL |

**0 of 0 passed.** Sent: nothing.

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

### fail-7

<img src="fail-7.png" width="300">

### fail-6

<img src="fail-6.png" width="300">

### fail-8

<img src="fail-8.png" width="300">

### fail-9

<img src="fail-9.png" width="300">

<details><summary>Every press</summary>

```
22:47:17    press Skip the tour at 93,723
22:49:06    Skip the tour: touched, and no click came
22:49:10    storage {"used":2567653,"more":2555904,"why":"QuotaExceededError"}
22:49:10    press Plan at 355,178
22:50:04    Plan: touched, and no click came
22:50:09 PASS Opens signed in, with his fifteen
22:50:09    press Barnes’s shirt at 67,474
22:50:26    Barnes’s shirt: touched, and no click came
22:50:33    press Actions, page changing (none) at 201,196
22:50:50    press Actions, page changing (s0) at 201,196
22:51:05    Actions, page changing (s0): touched, and no click came
22:51:07    press Actions, page changing (s30) at 201,196
22:51:27    Actions, page changing (s30): touched, and no click came
22:51:31    press Actions, page changing (e0) at 201,196
22:51:43    press Actions, page changing (e15) at 201,196
22:51:55    press Actions, page changing (s0) at 201,196
22:52:06    press Actions, page changing (s0) at 201,196
22:52:14    Actions, page changing (s0): touched, and no click came
22:52:16    press Actions, page changing (e0) at 201,196
22:52:29    press Actions, page changing (e15) at 201,196
22:52:37    press Actions, page changing (s0) at 201,196
22:52:57    press Actions, page changing (none) at 201,196
22:53:06    presses none:ok(1/1) s0:ok(0/1) s30:ok(0/1) e0:ok(0/1) e15:ok(1/1) s0:ok(1/1) s0:ok(0/1) e0:ok(0/1) e15:ok(1/1) s0:ok(1/1) none:ok(1/1)
22:53:22 PASS A press still counts when the page changes under the finger
22:53:29    press Plan at 355,178
22:53:46    press Barnes’s shirt at 67,474
22:54:03    Barnes’s shirt: touched, and no click came
22:54:04    press Actions at 201,196
22:54:19    press Set Captain at 108,283
22:54:36    press Yes, Save at 266,504
22:54:46    press View Updated Squad at 201,484
22:54:58 PASS A new captain is saved
22:55:03    press Groß’s shirt at 156,474
22:55:13    Groß’s shirt: touched, and no click came
22:55:13    press Actions at 201,196
22:55:22    press Bench at 170,283
22:55:31    press Calafiori’s shirt at 153,724
22:55:51    Calafiori’s shirt: touched, and no click came
22:55:51    press Yes, Save at 266,520
22:56:07    press View Updated Squad at 201,484
22:56:17 PASS A substitution is saved
22:56:20    press Calvert-Lewin’s shirt at 127,584
22:56:30    Calvert-Lewin’s shirt: touched, and no click came
22:56:31    press Actions at 201,196
22:56:43    press Transfer Out at 46,283
22:56:56    press Transfer Browser at 278,251
22:57:06    press Evanilson in the list at 201,381
22:57:50    press Transfer In at 201,742
22:58:26    press Select at 70,411
22:58:33    press Confirm Transfer at 201,664
22:58:35    press Submit at 266,535
22:58:43    press View Updated Squad at 201,503
22:58:54 PASS A transfer is sent
22:58:56    press CHIPS at 279,127
22:59:04    press Bench Boost at 201,330
22:59:16    press Play Bench Boost at 201,659
23:01:28    Play Bench Boost: moved 88 while the finger was on its way, which landed on Triple Captain Hold Hold. B.Fernandes, o
23:01:29    press Play Bench Boost at 201,571
23:02:40    press Activate at 266,494
23:05:49    press Done at 201,493
23:09:10 FAIL Bench Boost goes on: Done: the finger never came
23:10:33 FAIL Bench Boost comes off again: the Planner never came back
23:10:44    press Plan at 355,178
23:14:09 FAIL A question left on screen while he is away still sends what it says: Plan: the finger never came
23:14:20    press Plan at 355,178
23:17:45 FAIL A save FPL refuses is not called saved: Plan: the finger never came
```
</details>

Run: https://github.com/kevinquinnart-bit/pointpoacher-ios/actions/runs/53209515983
