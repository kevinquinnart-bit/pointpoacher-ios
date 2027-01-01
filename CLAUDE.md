# Point Poacher iPhone app - notes for any Claude chat

CLAUDE.md v6, 1 Jan 2027. Owner: Kevin (not a software engineer: plain English, short replies, full tappable links,
never ask him to run commands or upload files). The main project is kevinquinnart-bit/fpl-advisor-android (private):
the server and the app page live there, and its CLAUDE.md has the rest.

- Why a separate public project: GitHub's Mac machines are free on public projects and cost about 10x on private ones.
  Nothing secret goes here: no keys, no server code.
- What it is: a WKWebView frame on https://app.pointpoacher.com with the same NativeApp bridge the Android app gives the
  page (app/src/main/java/com/fpladvisor/app/MainActivity.kt in the main project). Accounts.swift copies Android's
  account rules function by function; keep them in step when Android's change.
- The bridge can't answer the page synchronously on iOS, so saved data and boot values are handed to the page at
  document start (AppViewController.installBridge) and kept up to date with window.__ppMirror.
- Since 1.1 (25 Dec 2026): the phone's own copy of the page (OfflinePage.swift, so the app opens with no internet), the
  team picker, alert cards drawn like Android's (Shared/, used by the app and by AlertService), and deadline reminders
  the phone keeps itself (Alerts.swift), which work without the Apple membership.
- Match alerts come from the server through Apple: ready on both sides (pwa-v5740), asleep until APNS_KEY is set on the
  server. The app asks Apple for its address only in a build with PP_PUSH=YES, which testflight.yml makes.
- Build: a push to main, or by hand (gh api -X POST repos/kevinquinnart-bit/pointpoacher-ios/actions/workflows/build.yml/
  dispatches -f ref=main -f 'inputs[mac]=macos-26-intel'). It runs the app on a simulated iPhone with -ppSelfTest, takes a
  picture of each stage, shows real alerts on the Home Screen (AlertsUITests) and fails if a check fails
  (.github/check_selftest.py). The report, with every picture:
  https://github.com/kevinquinnart-bit/pointpoacher-ios/blob/report/README.md
- Last run: 25 Dec 2026, 14 of 14 passed, page pwa-v5740.
- Send test (1 Jan 2027, .github/workflows/sends.yml, by hand: gh api -X POST repos/kevinquinnart-bit/pointpoacher-ios/actions/workflows/
  sends.yml/dispatches -f ref=main): a finger presses every button that sends something (captain, substitution, transfer, chip on and off,
  Approve the plan), with the app put away in the middle, a save refused, an answer lost, and the app closed and opened. SendTests/
  pretend-fpl.js is a pretend FPL inside the page (made-up team 99000001, made-up sign-in) and steps.js says what to press; the app side is
  SendTest.swift, in test builds only. Nobody's team is touched and nothing is kept on the server. The result:
  https://github.com/kevinquinnart-bit/pointpoacher-ios/blob/report-sends/README.md
  1 Jan: 14 of 14 on iOS 26 and on iOS 18.5, pwa-v5779. GitHub's Macs are sometimes so slow that the finger comes a minute late, or a press never
  reaches the phone; the log says "the phone felt it and the page did not" only when it is the page. Several at once: -f 'inputs[tag]=a'.
  The second step changes the page under the finger on purpose: Safari then drops the click. pwa-v5780: 5 of 11 presses lost, the same on two phones; with pwa-v5781's fix put in ahead of it (branch try-5781): none, 15 of 15 steps on both.
  Live on pwa-v5781 (1 Jan, 09:55): no press lost on either phone; 15 of 15 on macos-15. The macos-26 run stopped at step 3 because the Mac's own test finger timed out ("Timed out while evaluating UI query", no press was made): the machine, not the app.
  It fails on any page older than pwa-v5781. The first few steps alone: -f 'inputs[only]=2'.
  Run it before any build goes to testers. The main project runs the same buttons in Safari's engine for nothing (tools/truth/play, ENGINE=webkit IPHONE=1).
- Every release bumps MARKETING_VERSION / CURRENT_PROJECT_VERSION in project.yml and the header of each edited file.

## When the 99 USD Apple Developer membership is paid (Kevin pays it at the last minute)
1. Make the app in App Store Connect: bundle ID com.pointpoacher.app.
2. Put four secrets in this project: APPLE_TEAM_ID, ASC_KEY_ID, ASC_ISSUER_ID, ASC_KEY_P8 (the list is at the top of
   .github/workflows/testflight.yml), then run "TestFlight". It has never been run: expect to mend it once or twice.
3. Alerts: make an APNs key (.p8) at Apple and set it on the server as APNS_KEY, a line of JSON:
   { "key": the .p8 text, "kid": its key ID, "team": the Team ID }. /alerts/register then takes iPhone addresses.
4. Try a real alert on a real iPhone. Not one has been sent through Apple yet.
