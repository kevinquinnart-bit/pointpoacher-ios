# Point Poacher iPhone app - notes for any Claude chat

CLAUDE.md v1, 30 Nov 2026. Owner: Kevin (not a software engineer: plain English, short replies, full tappable links,
never ask him to run commands or upload files). The main project is kevinquinnart-bit/fpl-advisor-android (private):
the server and the app page live there, and its CLAUDE.md has the rest.

- Why a separate public project: GitHub's Mac machines are free on public projects and cost about 10x on private ones.
  Nothing secret goes here: no keys, no server code.
- What it is: a WKWebView frame on https://app.pointpoacher.com with the same NativeApp bridge the Android app gives the
  page (app/src/main/java/com/fpladvisor/app/MainActivity.kt in the main project). Accounts.swift copies Android's
  account rules function by function; keep them in step when Android's change.
- The bridge can't answer the page synchronously on iOS, so saved data and boot values are handed to the page at
  document start (AppViewController.installBridge) and kept up to date with window.__ppMirror.
- Not done yet: alerts (need Apple push = Step 3), FPL team picker, warmArt and alert cards (Android-only).
- Build: push to main, the "iPhone build" workflow builds with XcodeGen + xcodebuild, runs the app on a simulator with
  -ppSelfTest, screenshots each stage, and fails if a check fails (.github/check_selftest.py). Report = the run's
  "iphone-report" download and its summary.
- Every release bumps MARKETING_VERSION / CURRENT_PROJECT_VERSION in project.yml and the "v1.0.0" header of each edited file.
- Step 3 needs the 99 USD Apple Developer membership (Kevin will pay at the last minute): signing, TestFlight, then APNs
  push alerts.
