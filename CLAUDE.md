# Point Poacher iPhone app - notes for any Claude chat

CLAUDE.md v12, 2 Jan 2027. Owner: Kevin (not a software engineer: plain English, short replies, full tappable links,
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
- Since 1.1.4 (2 Jan 2027) it is made with Apple's iOS 27 tools (Xcode 27, GitHub's free xcode-27 Macs) and its window is made by SceneDelegate.swift. Apple's email about build 8 (ITMS-90725, 2 Jan) was early notice:
  from April 2027 it takes no upload made with older tools. Made with the new ones the old way, window in AppDelegate, the app never opens (tried: 1 of 14): never put it back there.
- Build: a push to main, or by hand (gh api -X POST repos/kevinquinnart-bit/pointpoacher-ios/actions/workflows/build.yml/
  dispatches -f ref=main -f 'inputs[mac]=xcode-27'). Both tests also take: app= (the app made on one Mac, tried on another Mac's iPhone: -f 'inputs[mac]=macos-26' -f 'inputs[app]=xcode-27' is the new tools' app on iOS 26),
  ios= (18, 26.1; macos-15 has 18 and 26), phone= (a whole name, such as iPhone Duo). A try-out branch has its own page, report-BRANCH. It runs the app on a simulated iPhone with -ppSelfTest, takes a
  picture of each stage, shows real alerts on the Home Screen (AlertsUITests) and fails if a check fails
  (.github/check_selftest.py). The report, with every picture:
  https://github.com/kevinquinnart-bit/pointpoacher-ios/blob/report/README.md
- 1.1.5 (2 Jan 2027): clear of the strip down the right of the folding iPhone (iPhone Duo, closed), where its clock and battery are; an app made with the new tools is drawn under it. Every screen's sides go by the safe area now.
  Opened out it has not been looked at: nothing on these Macs can unfold it.
- Where 1.1.5 stands, made with Xcode 27.2 (2 Jan 2027, pwa-v5785): start-up, a real sign-in, alerts, and a tapped alert opening its match (app closed, and put away) or a page in Safari: 16 of 16 on iOS 27.2, 26.5 and 18.6. Send test:
  15 of 15 on iOS 27.2 and 18.6 (1.1.4, the same but for the sides of the screen: 26.5 and 26.2). Build 8 (1.1.3, made with Xcode 26) passed the send test on iOS 27.2 too.
- AN APP PUT ON A SIMULATED IPHONE BEFORE THAT IPHONE'S ALERT SERVICE IS UP (some minutes after it starts, on iOS 27) never gets an alert, however long one waits: the question comes late and every alert is refused ("Source is not
  authorized", "local client does not exist" in the phone's log; a tiny app that did nothing but ask showed the same, 2 Jan). Taken off and put on again later it works at once, so build.yml does that, up to five times, and prints each go (iOS 27.2, 2 Jan: go 1 no alert, go 2 everything).
  Nothing to look for in the app there, and nothing a real iPhone does: its service is up long before anybody installs anything.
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
  It fails on any page older than pwa-v5781. The first few steps alone: -f 'inputs[only]=2'. Another iOS or another Mac's app: app=, ios=, phone=, as in Build above.
  While a gameweek is being played the app opens on Review, so steps.js (v5) presses Plan first and waits for the shirts to finish sliding to their Plan places; when the page moved under a finger that came late it looks and presses again, and says so ("moved").
  1 Jan, pwa-v5784, GW19 live: 15 of 15 on macos-15. The macos-26-intel run stopped three times on the test or the Mac, never on the app: a slip in the test (a missing word), a shirt measured in the middle of that slide (the film shows it), the app brought back two minutes late.
  The macos-26 run after it (pwa-v5785, 23:07): 12 of 15, every step that sends a transfer, a chip or the whole plan; the three misses were the finger, which came over three minutes late (once after the page had been loaded again, on the Review button).
  Between the two, every step has passed on iOS 26 with GW19 live. "The finger never came" is always the Mac. Nothing to look for in the app there.
  The same steps run on any machine for nothing, in Safari's engine, in seven minutes: tools/truth/play/iphone_steps.mjs in the main project (1 Jan, pwa-v5784, GW19 live: 15 of 15). Do that one first.
  Run it before any build goes to testers. The main project runs the same buttons in Safari's engine for nothing (tools/truth/play, ENGINE=webkit IPHONE=1).
- Branches left over from try-outs, nothing on them that main lacks: try-5781, sdk27, sdk27-old, b8-on-27, probe-alerts and the report-... pages. A chat cannot delete a branch here.
- Every release bumps MARKETING_VERSION / CURRENT_PROJECT_VERSION in project.yml and the header of each edited file.

## TestFlight (Kevin paid Apple on 1 Jan 2027; individual membership, renews 1 Jan 2028)
- One secret in this project, APPLE_KEY: an App Store Connect team key with the Admin role, as one line. Kevin made the line on his phone with his key page
  (https://claude.ai/artifact/FePZnvaKskHHahs7FrYdo5, private to him) and pasted it into GitHub himself. Never ask for it in a chat. Its parts and every question to Apple are in .github/asc.py. Chats cannot read or set secrets.
- It opens the real app (Release, no test parts) on a simulated iPhone before it sends, and sends nothing if the first screen is not right (since v7, 2 Jan). Apple's sending tool in Xcode 27 can write an ERROR line of its own in the middle
  of a good upload: go by UPLOAD SUCCEEDED (v8). what=give with number=N finishes a build Apple already has.
- .github/workflows/testflight.yml, by hand: gh api -X POST repos/kevinquinnart-bit/pointpoacher-ios/actions/workflows/testflight.yml/dispatches -f ref=main -f 'inputs[what]=check' (is the key good; makes the two
  bundle IDs), what=try (the real-iPhone build, no key, sends nothing), what=sign (the same, signed), what=send (signs, sends, waits for Apple, gives it to Kevin). The build number is the workflow's own run number.
- IN TESTFLIGHT for the internal group "Kevin", with him in it: app 1.1.5, build 14 (2 Jan 2027, 10:43), the one to use. Before it 1.1.4, build 11 (2 Jan) and 1.1.3, build 8 (1 Jan). Each works for 90 days: build 14 until 2 April 2027, so a
  new one goes up before then. As far as the chat knows (2 Jan) none has been put on a real iPhone yet and no real save made from one.
- The build is unsigned and signed afterwards: a team with no iPhone registered cannot have the development profile that signing while building asks for. Xcode's own sign-in to Apple refuses a good team key ("Authentication failed";
  other developers report it too), so asc.py asks Apple for the certificate (good to 1 Jan 2028, its private key worked out from APPLE_KEY) and the two profiles, and altool sends the app. what=sign tries all of it and sends nothing.
- The folder shared by the app and its alerts part (app group) is left out: it needs forms at Apple, and the alerts fetch their own badges and shirts without it.
- Kevin made the app in App Store Connect on 1 Jan (Point Poacher, com.pointpoacher.app).
- Before friends can have it: an external group, a description, a contact and a sign-in for Apple's reviewer. Kevin types any password into Apple's page himself.
- Order agreed with Kevin: he tries it first, one real captain save on a real iPhone, then his friends. He can test at once as an internal tester; friends are external testers, and Apple looks at the first build they get.
- Still to do: match alerts through Apple need a second key (APNs, .p8), set on the server as APNS_KEY, a line of JSON: { "key": the .p8 text, "kid": its key ID, "team": the Team ID }. /alerts/register then takes
  iPhone addresses. Not one alert has been sent through Apple yet.
