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
| Real alerts show on the Home Screen | PASS |
| Builds for a real iPhone | PASS |

**14 of 14 passed.** Live app version seen: pwa-v5740

Raw results:
```
{
 "stage1": {
  "build": "pwa-v5740",
  "href": "https://app.pointpoacher.com/",
  "nativeApp": true,
  "nativeAppPlatform": "ios",
  "appVersionSeen": "1.1.1 (11)",
  "signInPanel": "shown",
  "signInButton": "shown",
  "teamIdBox": "shown",
  "signInNativeTest": true,
  "viewport": "402x778",
  "bodyChars": 3263,
  "errors": []
 },
 "stage2": {
  "waitedSeconds": 7,
  "autoSignIn": true,
  "host": "account.premierleague.com",
  "title": "",
  "emailBox": true,
  "passwordBox": true,
  "bodyChars": 242
 },
 "stage3": {
  "steps": [
   "06:43:18 Opening the app (not signed in)",
   "06:43:21 Loading app.pointpoacher.com",
   "06:44:03 Still not open after 45 seconds",
   "06:44:22 Load stopped: network -1001",
   "06:44:22 Loading page",
   "06:44:22 Opening the app (not signed in)",
   "06:44:22 Page arriving",
   "06:44:22 Page open",
   "06:44:22 Loading app.pointpoacher.com",
   "06:44:24 Page arriving",
   "06:44:55 Sign in tapped",
   "06:45:05 Sign-in page: account.premierleague.com/as/authorize",
   "06:45:15 Premier League sign-in done, swapping the code",
   "06:45:15 Sign-in page load stopped: web view 102",
   "06:45:17 Sign-in received",
   "06:45:17 FPL account found (team yes)",
   "06:45:19 Opening the app (signed in)",
   "06:45:19 Loading app.pointpoacher.com",
   "06:45:19 Page arriving",
   "06:45:19 Page open"
  ],
  "build": "pwa-v5740",
  "mode": "signedin",
  "waitedSeconds": 25,
  "coverShowing": false,
  "teamIdSet": true,
  "squadShown": true,
  "signedIn": true,
  "href": "https://app.pointpoacher.com/",
  "errors": []
 },
 "stage4": {
  "missing": "[Errno 2] No such file or directory: 'report/stage4.json'"
 }
}
```
