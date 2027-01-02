# Point Poacher iPhone app - reads the self-test files and writes a plain report on the build page (v7).
# Fails the build if any check fails.
import json, os, sys

d = sys.argv[1]

def load(n):
    try:
        with open(os.path.join(d, n)) as f:
            return json.load(f)
    except Exception as e:
        return {"missing": str(e)}

s1, s2, s3, s4, al = load("stage1.json"), load("stage2.json"), load("stage3.json"), load("stage4.json"), load("alerts.json")

def said(n):
    try:
        with open(os.path.join(d, n)) as f:
            return f.read().strip()
    except OSError:
        return ""

real = s2.get("autoSignIn") is True or s3.get("mode") == "signedin"
checks = [
    ("App page opened", s1.get("href", "").startswith("https://app.pointpoacher.com")),
    ("Page sees the iPhone app (bridge)", s1.get("nativeApp") is True and s1.get("nativeAppPlatform") == "ios"),
    ("Sign in button shows on the first screen", s1.get("signInButton") == "shown"),
    ("No page errors on the first screen", s1.get("errors") == []),
    ("Sign in opens the Premier League page", s2.get("host", "").endswith("premierleague.com")),
    ("Premier League page has its password box", s2.get("passwordBox") is True),
] + ([
    ("Real sign-in: the Premier League accepted it", any("Sign-in received" in x for x in s3.get("steps", []))),
    ("Real sign-in: the green start-up screen lifts", s3.get("coverShowing") is False),
    ("Real sign-in: the app opens signed in", s3.get("signedIn") is True),
    ("Real sign-in: the team loads", s3.get("squadShown") is True),
] if real else [
    ("Back returns to the app's sign-in screen", s3.get("signInButton") == "shown"),
    ("No page errors after Back", s3.get("errors") == []),
    ("After a sign-in, the green start-up screen lifts", s4.get("coverShowing") is False),
    ("After a sign-in, the app page opens", s4.get("href", "").startswith("https://app.pointpoacher.com") and s4.get("bodyChars", 0) > 0),
]) + [
    ("Every kind of alert card draws", len(al.get("cards", [])) == al.get("wanted", -1)),
    ("Deadline reminders are set on the phone", al.get("reminders") == 6),
    ("Real alerts show on the Home Screen, and a tap opens what they say", said("alerts-shown.txt") == "pass"),
    ("A tapped alert opens its match, app closed", load("tap-lu12.json").get("up") is True),
    ("A tapped alert opens its match, app put away", load("tap-lu711.json").get("up") is True),
    ("Builds for a real iPhone", said("device.txt") == "built"),
]
lines = ["## iPhone simulator self-test", "", "| Check | Result |", "|---|---|"]
for name, ok in checks:
    lines.append(f"| {name} | {'PASS' if ok else 'FAIL'} |")
passed = sum(1 for _, ok in checks if ok)
lines += ["", f"**{passed} of {len(checks)} passed.** Live app version seen: {s1.get('build', '?')}", "",
          "Raw results:", "```", json.dumps({"stage1": s1, "stage2": s2, "stage3": s3, "stage4": s4}, indent=1)[:6000], "```"]
text = "\n".join(lines)
print(text)
with open(os.path.join(d, "summary.md"), "w") as f:
    f.write(text + "\n")
summ = os.environ.get("GITHUB_STEP_SUMMARY")
if summ:
    with open(summ, "a") as f:
        f.write(text + "\n")
sys.exit(0 if passed == len(checks) else 1)
