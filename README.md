# Point Poacher on iPhone

Built 02 Jan 2027 09:01 UTC: https://github.com/kevinquinnart-bit/pointpoacher-ios/actions/runs/53272050146

Simulated iPhone 18 Pro, iOS 27.2, app made with Xcode 27.2 Build version 27B52 

**13 of 16 passed.** Live app version seen: pwa-v5785

| Check | Result |
|---|---|
| App page opened | PASS |
| Page sees the iPhone app (bridge) | PASS |
| Sign in button shows on the first screen | PASS |
| No page errors on the first screen | PASS |
| Sign in opens the Premier League page | PASS |
| Premier League page has its password box | PASS |
| Real sign-in: the Premier League accepted it | PASS |
| Real sign-in: the green start-up screen lifts | PASS |
| Real sign-in: the app opens signed in | PASS |
| Real sign-in: the team loads | PASS |
| Every kind of alert card draws | PASS |
| Deadline reminders are set on the phone | PASS |
| Real alerts show on the Home Screen, and a tap opens what they say | FAIL |
| A tapped alert opens its match, app closed | FAIL |
| A tapped alert opens its match, app put away | FAIL |
| Builds for a real iPhone | PASS |

### The iPhone asks first

<img src="alerts-1-question.png" width="300">

### An alert that opens a page outside the app

<img src="alerts-6-tap-outside.png" width="300">

### The whole run, one picture a second (played at double speed)

<img src="flow.gif" width="300">

### Start-up screen

<img src="0-startup.png" width="300">

### First screen

<img src="stage1.png" width="300">

### After tapping Sign in

<img src="stage2.png" width="300">

### After tapping Back, or signed in

<img src="stage3.png" width="300">

## Every alert card

### deadline

<img src="card-deadline.png" width="500">

### fulltime

<img src="card-fulltime.png" width="500">

### goal

<img src="card-goal.png" width="500">

### kickoff

<img src="card-kickoff.png" width="500">

### lineups

<img src="card-lineups.png" width="500">

### plan

<img src="card-plan.png" width="500">

### points

<img src="card-points.png" width="500">

### prediction

<img src="card-prediction.png" width="500">

### price

<img src="card-price.png" width="500">

### rank

<img src="card-rank.png" width="500">

### subs

<img src="card-subs.png" width="500">

Downloads: the app for a simulated iPhone (PointPoacher-simulator.zip) and for a real one, unsigned (PointPoacher-unsigned.ipa), are in this branch.
