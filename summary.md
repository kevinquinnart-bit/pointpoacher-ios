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
  "appVersionSeen": "1.1.4 (14)",
  "signInPanel": "shown",
  "signInButton": "shown",
  "teamIdBox": "shown",
  "signInNativeTest": true,
  "viewport": "402x778",
  "bodyChars": 3173,
  "errors": []
 },
 "stage2": {
  "waitedSeconds": 5,
  "autoSignIn": true,
  "host": "account.premierleague.com",
  "title": "",
  "emailBox": true,
  "passwordBox": true,
  "bodyChars": 233
 },
 "stage3": {
  "steps": [
   "08:57:01 Opening the app (not signed in)",
   "08:57:05 Loading app.pointpoacher.com",
   "08:57:05 Page arriving",
   "08:57:10 Page open",
   "08:57:40 Sign in tapped",
   "08:57:48 Sign-in page: account.premierleague.com/as/authorize",
   "08:57:55 Premier League sign-in done, swapping the code",
   "08:57:55 Sign-in page load stopped: web view 102",
   "08:57:56 Sign-in received",
   "08:57:56 FPL account found (team yes)",
   "08:57:57 Opening the app (signed in)",
   "08:57:57 Loading app.pointpoacher.com",
   "08:57:57 Page arriving",
   "08:57:57 Page open"
  ],
  "mode": "signedin",
  "signedIn": true,
  "squadShown": true,
  "teamIdSet": true,
  "href": "https://app.pointpoacher.com/",
  "errors": [],
  "coverShowing": false,
  "waitedSeconds": 5,
  "build": "pwa-v5785"
 },
 "stage4": {
  "missing": "[Errno 2] No such file or directory: 'report/stage4.json'"
 }
}
```
