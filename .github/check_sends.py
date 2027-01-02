# Point Poacher iPhone app - reads what the send test saved and writes its page (v2, 2 Jan 2027). Fails if any step failed or was never reached.
import datetime, glob, json, os, sys
d = sys.argv[1]
def said(n):
    try:
        with open(os.path.join(d, n), encoding="utf-8") as f: return f.read().strip()
    except OSError: return ""
try: z = json.loads(said("done.json"))
except ValueError: z = {}
res = z.get("res") or []
lines = ["# Sending from the iPhone app", "", f"{datetime.datetime.now(datetime.timezone.utc):%d %b %Y %H:%M} UTC, simulated {said('phone.txt').split('(')[0].strip() or 'iPhone'}, page {z.get('build', '?')}, app made with {said('tools.txt') or '?'}. A pretend FPL: nobody's team was touched.", "", "| What a person does | Result |", "|---|---|"]
for r in res: lines.append(f"| {r['name']} | {'PASS' if r['ok'] else 'FAIL: ' + r.get('why', '')} |")
if not res: lines += ["| The steps did not finish | FAIL |"]
ok = bool(res) and all(r["ok"] for r in res) and said("finger.txt") == "finished"
lines += ["", f"**{sum(1 for r in res if r['ok'])} of {len(res)} passed.** Sent: {', '.join(z.get('sent') or []) or 'nothing'}.", ""]
for p in sorted(glob.glob(os.path.join(d, "*.png")), key=lambda p: (not os.path.basename(p)[0].isdigit(), int("".join(c for c in os.path.basename(p).split("-")[0] if c.isdigit()) or 0))):
    n = os.path.basename(p); lines += [f"### {n[:-4]}", "", f'<img src="{n}" width="300">', ""]
lines += ["<details><summary>Every press</summary>", "", "```", said("log.txt")[-9000:], "```", "</details>"]
with open(os.path.join(d, "README.md"), "w", encoding="utf-8") as f: f.write("\n".join(lines) + "\n")
print("\n".join(lines[:60]))
sys.exit(0 if ok else 1)
