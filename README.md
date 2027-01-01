# Sending from the iPhone app

01 Jan 2027 07:20 UTC, simulated iPhone 17 Pro, page pwa-v5780. A pretend FPL: nobody's team was touched.

| What a person does | Result |
|---|---|
| Opens signed in, with his fifteen | PASS |
| A press still counts when the page changes under the finger | FAIL: 5 of 11 presses did nothing: s0, s30, e0, s0, e0 |

**1 of 2 passed.** Sent: nothing.

### 1-open

<img src="1-open.png" width="300">

### 1b-busy

<img src="1b-busy.png" width="300">

### fail-2

<img src="fail-2.png" width="300">

<details><summary>Every press</summary>

```
07:18:09    press Skip the tour at 93,723
07:18:14    Skip the tour: touched, and no click came
07:18:15    storage {"used":2520837,"more":2621440,"why":"QuotaExceededError"}
07:18:18 PASS Opens signed in, with his fifteen
07:18:20    press Barnes’s shirt at 67,474
07:18:24    Barnes’s shirt: touched, and no click came
07:18:29    press Actions, page changing (none) at 201,196
07:18:31    Actions, page changing (none): touched, and no click came
07:18:37    press Actions, page changing (s0) at 201,196
07:18:56    Actions, page changing (s0): touched, and no click came
07:19:00    press Actions, page changing (s30) at 201,196
07:19:06    Actions, page changing (s30): touched, and no click came
07:19:08    press Actions, page changing (e0) at 201,196
07:19:13    Actions, page changing (e0): touched, and no click came
07:19:15    press Actions, page changing (e15) at 201,196
07:19:23    press Actions, page changing (s0) at 201,196
07:19:27    press Actions, page changing (s0) at 201,196
07:19:28    Actions, page changing (s0): touched, and no click came
07:19:31    press Actions, page changing (e0) at 201,196
07:19:33    Actions, page changing (e0): touched, and no click came
07:19:36    press Actions, page changing (e15) at 201,196
07:19:40    press Actions, page changing (s0) at 201,196
07:19:43    press Actions, page changing (none) at 201,196
07:19:46    presses none:ok(1/1) s0:LOST(0/0) s30:LOST(0/0) e0:LOST(0/0) e15:ok(1/1) s0:ok(1/1) s0:LOST(0/0) e0:LOST(0/0) e15:ok(1/1) s0:ok(1/1) none:ok(1/1)
07:19:50 FAIL A press still counts when the page changes under the finger: 5 of 11 presses did nothing: s0, s30, e0, s0, e0
```
</details>

Run: https://github.com/kevinquinnart-bit/pointpoacher-ios/actions/runs/53105113095
