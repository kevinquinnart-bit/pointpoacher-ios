# Sending from the iPhone app

01 Jan 2027 09:54 UTC, simulated iPhone 17 Pro, page ?. A pretend FPL: nobody's team was touched.

| What a person does | Result |
|---|---|
| The steps did not finish | FAIL |

**0 of 0 passed.** Sent: nothing.

### 1-open

<img src="1-open.png" width="300">

### 1b-busy

<img src="1b-busy.png" width="300">

### fail-3

<img src="fail-3.png" width="300">

<details><summary>Every press</summary>

```
09:41:40    press Skip the tour at 93,723
09:41:54    Skip the tour: touched, and no click came
09:41:56    storage {"used":2521275,"more":2654208,"why":"QuotaExceededError"}
09:41:59 PASS Opens signed in, with his fifteen
09:42:01    press Barnes’s shirt at 67,474
09:42:03    Barnes’s shirt: touched, and no click came
09:42:08    press Actions, page changing (none) at 201,196
09:42:17    press Actions, page changing (s0) at 201,196
09:42:50    Actions, page changing (s0): touched, and no click came
09:42:53    press Actions, page changing (s30) at 201,196
09:43:14    press Actions, page changing (e0) at 201,196
09:43:27    press Actions, page changing (e15) at 201,196
09:43:34    press Actions, page changing (s0) at 201,196
09:43:39    press Actions, page changing (s0) at 201,196
09:43:50    Actions, page changing (s0): touched, and no click came
09:43:53    press Actions, page changing (e0) at 201,196
09:43:56    Actions, page changing (e0): touched, and no click came
09:43:58    press Actions, page changing (e15) at 201,196
09:44:10    press Actions, page changing (s0) at 201,196
09:44:18    press Actions, page changing (none) at 201,196
09:44:27    presses none:ok(0/1) s0:ok(0/1) s30:ok(0/1) e0:ok(0/1) e15:ok(1/1) s0:ok(1/1) s0:ok(0/1) e0:ok(0/1) e15:ok(0/1) s0:ok(1/1) none:ok(1/1)
09:44:35 PASS A press still counts when the page changes under the finger
09:44:37    press Barnes’s shirt at 67,474
09:44:46    Barnes’s shirt: touched, and no click came
09:44:46    press Actions at 201,196
09:51:24 FAIL A new captain is saved: Actions: the finger never came
09:51:37    press Barnes’s shirt at 67,474
```
</details>

Run: https://github.com/kevinquinnart-bit/pointpoacher-ios/actions/runs/53119746669
