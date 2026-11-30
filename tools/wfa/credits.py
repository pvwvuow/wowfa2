"""Report credits: docs/credits.json (public, the site's panel and leaderboard read it).

Never edited by hand (owner, 30 Nov 2026: "it must be automatic"). Every release task rebuilds
it from scratch (tasks.task_release), and the job credits_build does the same on demand, so the
file is always one function of two inputs:
  1. every row the data on main got or changed (data/**.json) since START, with its commit time;
  2. every report of wowfarsi.ir/report: the archive pvwvuow/wowheadFA data/wowfa_reports/
     plus the ntfy inbox of the last 12 h (reports the collector has not saved yet).
A data row is credited to the FIRST report that showed its text (status / harvest lines) and
arrived before that commit; one credit per row, ever. A report with an
"**Account:** @name (ref <id>)" line whose ref is its own id is credited to that id (the site
matches it with the account's report row). Every other report is anonymous ("a": 1); the site
sums those under one "anonymous" entry and never gives them to an account.
rows: {"r": report id, "at": arrival UTC, "n": rows fixed, "d": UTC day of the last fix, "a": 1}
No name or account of a player is written here: only random report ids.
"""
import datetime
import json
import os
import re
import subprocess
import urllib.request

from .core import ROOT, name_key, num_key

PATH = os.path.join(ROOT, "docs", "credits.json")
START = "2026-11-25T00:00:00Z"
TOPIC = "wowfarsi-rep-q7m3x9k2v8"
BIG_COMMIT = 2500          # a commit that touches more rows is a rewrite (re-sort, migration), not a fix
SKIP_KINDS = {"combat", "combatskip", "trace", "perf", "mem", "taint", "cpu"}
ACC = re.compile(r"\*\*Account:\*\*\s*@(\S+)\s*\(ref ([a-z0-9]{6,16})\)")
AT = re.compile(r"^at:\s*(\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ)\s*$", re.M)
FILE = re.compile(r"^\d{8}-web-([a-z0-9]{6,16})\.txt$")
WFR = re.compile(r"^WFR1 ([a-z0-9]{6,16}) (\d{1,3})/(\d{1,3})$")
QSTR = re.compile(r'"((?:[^"\\\n]|\\.)*)"')
COUNT = re.compile(r"^x\d+$")
ABOUT = ("Credit of reports sent from wowfarsi.ir/report, rebuilt automatically on every release "
         "(tools/wfa/credits.py): r = report id, at = when it arrived (UTC), n = data rows it got "
         "translated or fixed (first reporter only), d = UTC day of the last of those fixes, "
         "a = 1 for an anonymous report (summed as one anonymous entry on the leaderboard).")


def _utc(iso):
    t = datetime.datetime.fromisoformat(iso.replace("Z", "+00:00"))
    return t.astimezone(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def _keys_of(text):
    s = text.replace("\\n", " ").replace(" / ", " ").strip()
    if len(s) < 3 or COUNT.match(s):
        return set()
    return {k for k in (num_key(s)[0], name_key(s)) if len(k) >= 3}


def candidates(body):
    """every data key a report shows: the "kind :: text :: where :: xN" entries of its status
    lines (split on " ;; " or line ends) and every quoted text of its WoWFA_Harvest block"""
    out = set()
    for chunk in re.split(r" ;; |\n", body):
        segs = [x.strip() for x in chunk.split(" :: ")]
        if len(segs) < 2 or segs[0].lower() in SKIP_KINDS:
            continue
        for s in segs[1:]:
            if "UIParent" in s or " > " in s:
                continue
            out |= _keys_of(s)
    for m in QSTR.finditer(body):
        raw = m.group(1)
        try:
            s = json.loads('"%s"' % raw)
        except ValueError:
            s = raw
        out |= _keys_of(s)
    return out


def _report(rid, body, at):
    m = ACC.search(body)
    own = bool(m) and m.group(2) == rid
    return {"r": rid, "at": at, "anon": not own, "keys": candidates(body)}


def _archive(rep):
    from .tasks import WORK, sparse_fetch
    dest = os.path.join(WORK, "credit_reports")
    sparse_fetch("wowheadFA", "main", ["/data/wowfa_reports/"], dest)
    d = os.path.join(dest, "data", "wowfa_reports")
    out = {}
    for fn in sorted(os.listdir(d)) if os.path.isdir(d) else []:
        m = FILE.match(fn)
        if not m:
            continue
        with open(os.path.join(d, fn), encoding="utf-8", errors="replace") as f:
            body = f.read()
        a = AT.search(body)
        if a:
            out[m.group(1)] = _report(m.group(1), body, a.group(1))
    rep.add("- archive: %d reports" % len(out))
    return out


def _inbox(rep):
    url = "https://ntfy.sh/%s/json?poll=1&since=12h" % TOPIC
    try:
        req = urllib.request.Request(url, headers={"User-Agent": "wowfa2-ci"})
        with urllib.request.urlopen(req, timeout=60) as r:
            text = r.read().decode("utf-8", "replace")
    except Exception as e:  # noqa: BLE001 - the archive still counts, say why
        rep.add("- inbox not read (%s): reports of the last hours count after the collector saves them" % type(e).__name__)
        return {}
    parts = {}
    for line in text.splitlines():
        try:
            ev = json.loads(line)
        except ValueError:
            continue
        if not isinstance(ev, dict) or ev.get("event") != "message":
            continue
        head, _, body = str(ev.get("message") or "").partition("\n")
        m = WFR.match(head.strip())
        if not m:
            continue
        p = parts.setdefault(m.group(1), {"n": int(m.group(3)), "t": int(ev.get("time") or 0), "got": {}})
        p["got"][int(m.group(2))] = body
        p["t"] = min(p["t"], int(ev.get("time") or p["t"]))
    out = {}
    for rid, p in parts.items():
        body = "".join(p["got"].get(i, "") for i in range(1, p["n"] + 1))
        at = datetime.datetime.fromtimestamp(p["t"], datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
        out[rid] = _report(rid, body, at)
    rep.add("- inbox (last 12 h): %d reports" % len(out))
    return out


def changes(rep, ref="HEAD"):
    """{data key: [commit times, oldest first]} for every row added or changed since START"""
    p = subprocess.run(["git", "log", "--reverse", "--since=" + START, "--format=@@C %H %cI", "-p",
                        "--unified=0", "--no-color", "--no-renames", ref, "--", "data"],
                       cwd=ROOT, text=True, capture_output=True, check=True)
    dec = json.JSONDecoder()
    out, t, skipped = {}, None, 0
    plus, minus = {}, {}

    def row(line):
        """'"key":value,' -> (key, value); the comma moves when a neighbour is added, so only
        the key and the value count"""
        try:
            k, i = dec.raw_decode(line)
            rest = line[i:].lstrip()
            v = dec.raw_decode(rest[1:].lstrip())[0] if rest.startswith(":") else None
        except ValueError:
            return None, None
        return (k, v) if isinstance(k, str) else (None, None)

    def flush():
        nonlocal skipped
        cur = [k for k, v in plus.items() if k not in minus or minus[k] != v]
        if t and cur:
            if len(cur) > BIG_COMMIT:
                skipped += 1
            else:
                for k in cur:
                    out.setdefault(k, []).append(t)
    for line in p.stdout.splitlines():
        if line.startswith("@@C "):
            flush()
            plus, minus, t = {}, {}, _utc(line.split()[2])
            continue
        if line.startswith('+"') or line.startswith('-"'):
            k, v = row(line[1:])
            if k is not None:
                (plus if line[0] == "+" else minus)[k] = v
    flush()
    rep.add("- data rows changed since %s: %d (%d big rewrite commits left out)" % (START[:10], len(out), skipped))
    return out


def compute(reports, ch):
    by_key = {}
    for r in reports.values():
        for k in r["keys"]:
            by_key.setdefault(k, []).append(r)
    for lst in by_key.values():
        lst.sort(key=lambda r: (r["at"], r["r"]))
    agg = {}
    for k in sorted(ch):
        rs = by_key.get(k)
        if not rs:
            continue
        for t in ch[k]:
            hit = next((r for r in rs if r["at"] <= t), None)
            if hit:
                row = agg.get(hit["r"])
                if row is None:
                    row = agg[hit["r"]] = {"r": hit["r"], "at": hit["at"], "n": 0, "d": ""}
                    if hit["anon"]:
                        row["a"] = 1
                row["n"] += 1
                row["d"] = max(row["d"], t[:10])
                break
    return sorted(agg.values(), key=lambda x: (x["at"], x["r"]))


def build(rep, ref="HEAD"):
    """rebuild docs/credits.json; returns the changed paths. Never fails the task: on a problem it
    says so and keeps the old file."""
    rep.h("Report credits")
    try:
        reports = _archive(rep)
    except Exception as e:  # noqa: BLE001
        rep.add("- archive not read (%s): credits kept as they were" % e)
        return []
    for rid, r in _inbox(rep).items():
        reports.setdefault(rid, r)
    rows = compute(reports, changes(rep, ref))
    doc = {"v": 2, "about": ABOUT, "rows": rows}
    text = json.dumps(doc, ensure_ascii=False, indent=1) + "\n"
    old = open(PATH, encoding="utf-8").read() if os.path.exists(PATH) else ""
    acc = [x for x in rows if not x.get("a")]
    anon = [x for x in rows if x.get("a")]
    rep.add("- %d reports credited: %d with an account (%d rows), %d anonymous (%d rows)" % (
        len(rows), len(acc), sum(x["n"] for x in acc), len(anon), sum(x["n"] for x in anon)))
    rep.table([(x["r"], "anonymous" if x.get("a") else "account", x["at"], x["n"], x["d"]) for x in rows[-40:]],
              ["report", "who", "arrived", "rows", "last fix"])
    if text == old:
        rep.add("- docs/credits.json unchanged")
        return []
    os.makedirs(os.path.dirname(PATH), exist_ok=True)
    with open(PATH, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)
    rep.ok("docs/credits.json rebuilt")
    return ["docs/credits.json"]
