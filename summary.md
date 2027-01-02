## iPhone simulator self-test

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

**13 of 16 passed.** Live app version seen: pwa-v5785

Raw results:
```
{
 "stage1": {
  "build": "pwa-v5785",
  "href": "https://app.pointpoacher.com/",
  "nativeApp": true,
  "nativeAppPlatform": "ios",
  "appVersionSeen": "1.1.3 (13)",
  "signInPanel": "shown",
  "signInButton": "shown",
  "teamIdBox": "shown",
  "signInNativeTest": true,
  "viewport": "402x778",
  "bodyChars": 3173,
  "errors": []
 },
 "stage2": {
  "waitedSeconds": 6,
  "autoSignIn": true,
  "host": "account.premierleague.com",
  "title": "",
  "emailBox": true,
  "passwordBox": true,
  "bodyChars": 233
 },
 "stage3": {
  "errors": [],
  "squadShown": true,
  "coverShowing": false,
  "teamIdSet": true,
  "build": "pwa-v5785",
  "href": "https://app.pointpoacher.com/",
  "steps": [
   "07:12:52 Opening the app (not signed in)",
   "07:12:54 Loading app.pointpoacher.com",
   "07:12:55 Page arriving",
   "07:12:58 Page open",
   "07:13:28 Sign in tapped",
   "07:13:32 Sign-in page: account.premierleague.com/as/authorize",
   "07:13:45 Premier League sign-in done, swapping the code",
   "07:13:45 Sign-in page load stopped: web view 102",
   "07:13:45 Sign-in received",
   "07:13:45 FPL account found (team yes)",
   "07:13:46 Opening the app (signed in)",
   "07:13:46 Loading app.pointpoacher.com",
   "07:13:46 Page arriving",
   "07:13:47 Page open"
  ],
  "signedIn": true,
  "mode": "signedin",
  "waitedSeconds": 5
 },
 "stage4": {
  "missing": "[Errno 2] No such file or directory: 'report/stage4.json'"
 }
}
```
