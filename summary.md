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

**10 of 10 passed.** Live app version seen: pwa-v5618

Raw results:
```
{
 "stage1": {
  "build": "pwa-v5618",
  "href": "https://app.pointpoacher.com/",
  "nativeApp": true,
  "nativeAppPlatform": "ios",
  "appVersionSeen": "1.0.8 (9)",
  "signInPanel": "shown",
  "signInButton": "shown",
  "teamIdBox": "shown",
  "signInNativeTest": true,
  "viewport": "402x778",
  "bodyChars": 147,
  "errors": []
 },
 "stage2": {
  "waitedSeconds": 9,
  "autoSignIn": true,
  "host": "account.premierleague.com",
  "title": "",
  "emailBox": true,
  "passwordBox": true,
  "bodyChars": 242
 },
 "stage3": {
  "build": "pwa-v5618",
  "squadShown": true,
  "href": "https://app.pointpoacher.com/",
  "errors": [],
  "mode": "signedin",
  "signedIn": true,
  "waitedSeconds": 6,
  "coverShowing": false,
  "steps": [
   "10:46:09 Opening the app (not signed in)",
   "10:46:17 Loading app.pointpoacher.com",
   "10:46:18 Page arriving",
   "10:46:21 Page open",
   "10:46:41 Sign in tapped",
   "10:46:54 Sign-in page: account.premierleague.com/as/authorize",
   "10:47:07 Premier League sign-in done, swapping the code",
   "10:47:07 Sign-in page load stopped: web view 102",
   "10:47:09 Sign-in received",
   "10:47:10 FPL account found (team yes)",
   "10:47:11 Opening the app (signed in)",
   "10:47:11 Loading app.pointpoacher.com",
   "10:47:12 Page arriving",
   "10:47:12 Page open"
  ],
  "teamIdSet": true
 },
 "stage4": {
  "missing": "[Errno 2] No such file or directory: 'report/stage4.json'"
 }
}
```
