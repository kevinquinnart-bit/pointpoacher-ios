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
  "appVersionSeen": "1.1.5 (15)",
  "signInPanel": "shown",
  "signInButton": "shown",
  "teamIdBox": "shown",
  "signInNativeTest": true,
  "viewport": "382x644",
  "bodyChars": 3173,
  "errors": []
 },
 "stage2": {
  "waitedSeconds": 4,
  "autoSignIn": true,
  "host": "account.premierleague.com",
  "title": "",
  "emailBox": true,
  "passwordBox": true,
  "bodyChars": 233
 },
 "stage3": {
  "waitedSeconds": 5,
  "teamIdSet": true,
  "mode": "signedin",
  "coverShowing": false,
  "href": "https://app.pointpoacher.com/",
  "steps": [
   "10:12:32 Opening the app (not signed in)",
   "10:12:34 Loading app.pointpoacher.com",
   "10:12:34 Page arriving",
   "10:12:35 Page open",
   "10:13:05 Sign in tapped",
   "10:13:11 Sign-in page: account.premierleague.com/as/authorize",
   "10:13:19 Premier League sign-in done, swapping the code",
   "10:13:19 Sign-in page load stopped: web view 102",
   "10:13:19 Sign-in received",
   "10:13:20 FPL account found (team yes)",
   "10:13:21 Opening the app (signed in)",
   "10:13:21 Loading app.pointpoacher.com",
   "10:13:21 Page arriving",
   "10:13:21 Page open"
  ],
  "squadShown": true,
  "errors": [],
  "signedIn": true,
  "build": "pwa-v5785"
 },
 "stage4": {
  "missing": "[Errno 2] No such file or directory: 'report/stage4.json'"
 }
}
```
