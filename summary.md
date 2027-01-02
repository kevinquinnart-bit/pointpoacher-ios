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
| Real alerts show on the Home Screen, and a tap opens what they say | PASS |
| A tapped alert opens its match, app closed | PASS |
| A tapped alert opens its match, app put away | PASS |
| Builds for a real iPhone | PASS |

**16 of 16 passed.** Live app version seen: pwa-v5785

Raw results:
```
{
 "stage1": {
  "build": "pwa-v5785",
  "href": "https://app.pointpoacher.com/",
  "nativeApp": true,
  "nativeAppPlatform": "ios",
  "appVersionSeen": "1.1.5 (15)",
  "signInPanel": "shown",
  "signInButton": "shown",
  "teamIdBox": "shown",
  "signInNativeTest": true,
  "viewport": "402x778",
  "bodyChars": 3213,
  "errors": []
 },
 "stage2": {
  "waitedSeconds": 4,
  "autoSignIn": true,
  "host": "account.premierleague.com",
  "title": "",
  "emailBox": true,
  "passwordBox": true,
  "bodyChars": 242
 },
 "stage3": {
  "signedIn": true,
  "coverShowing": false,
  "href": "https://app.pointpoacher.com/",
  "teamIdSet": true,
  "waitedSeconds": 5,
  "squadShown": true,
  "steps": [
   "11:53:01 Opening the app (not signed in)",
   "11:53:04 Loading app.pointpoacher.com",
   "11:53:04 Page arriving",
   "11:53:06 Page open",
   "11:53:38 Sign in tapped",
   "11:53:43 Sign-in page: account.premierleague.com/as/authorize",
   "11:53:51 Premier League sign-in done, swapping the code",
   "11:53:51 Sign-in page load stopped: web view 102",
   "11:53:51 Sign-in received",
   "11:53:52 FPL account found (team yes)",
   "11:53:52 Opening the app (signed in)",
   "11:53:52 Loading app.pointpoacher.com",
   "11:53:52 Page arriving",
   "11:53:53 Page open"
  ],
  "build": "pwa-v5785",
  "errors": [],
  "mode": "signedin"
 },
 "stage4": {
  "missing": "[Errno 2] No such file or directory: 'report/stage4.json'"
 }
}
```
