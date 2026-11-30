"""Report only (owner, 30 Nov 2026): which lines of given site reports are STILL English in the
data of main, so a report sent from an old build is not translated twice.
args: ids ["<report id>", ...] (files data/wowfa_reports/<date>-web-<id>.txt of pvwvuow/wowheadFA),
      max (rows listed, 400).
A line counts as present when its text is a template key (num_key), a name of any name table
(name_key), the title of a quest (title_hash) or a literal of the addon's Lua source (system and
alert lines live in Lua tables). Status-line noise (combat, trace, taint, err) is skipped.
Writes nothing; the list is the worklist of the next translation task."""
import glob
import os
import re

from wfa.core import ROOT, name_key, num_key, title_hash
from wfa.store import Store

SKIP = {"combat", "combatskip", "trace", "perf", "mem", "taint", "cpu", "err"}
COUNT = re.compile(r"^x(\d+)$")


def _entries(body):
    out = []
    for chunk in re.split(r" ;; |\n", body):
        segs = [x.strip() for x in chunk.split(" :: ")]
        if len(segs) < 2:
            continue
        kind = segs[0].lower()
        if kind in SKIP or not re.fullmatch(r"[a-z]{2,10}", kind):
            continue
        n = 1
        m = COUNT.match(segs[-1])
        if m:
            n = int(m.group(1))
            segs = segs[:-1]
        text = segs[1]
        if len(text) < 2 or COUNT.match(text):
            continue
        ctx = segs[2] if len(segs) > 2 else ""
        out.append((kind, text, ctx, n))
    return out


def run(args, rep):
    from wfa.tasks import WORK, sparse_fetch
    ids = [re.sub(r"[^a-z0-9]", "", str(i)) for i in args.get("ids") or []]
    ids = [i for i in ids if len(i) >= 6]
    if not ids:
        rep.fail("no report ids")
        return []
    dest = os.path.join(WORK, "gap_reports")
    sparse_fetch("wowheadFA", "main", ["/data/wowfa_reports/*-web-%s.txt" % i for i in ids], dest)
    store = Store.load()
    names = set()
    for tab in store.names.values():
        names.update(tab)
    hashes = {q.get("h") for q in store.quests.values() if isinstance(q, dict)}
    src = []
    for p in glob.glob(os.path.join(ROOT, "addon", "**", "*.lua"), recursive=True):
        with open(p, encoding="utf-8", errors="replace") as f:
            src.append(f.read())
    src = "\n".join(src)
    rep.h("Reports")
    seen, rows, have = {}, [], 0
    for rid in ids:
        files = glob.glob(os.path.join(dest, "data", "wowfa_reports", "*-web-%s.txt" % rid))
        if not files:
            rep.add("- %s: not in the archive yet" % rid)
            continue
        body = open(files[0], encoding="utf-8", errors="replace").read()
        es = _entries(body)
        rep.add("- %s: %d lines" % (rid, len(es)))
        for kind, text, ctx, n in es:
            k = text.replace(" / ", " ")
            if k in seen:
                seen[k][3] += n
                continue
            plain = text.replace(" / ", " ")
            found = (num_key(plain)[0] in store.tpl or name_key(plain) in names
                     or title_hash(plain) in hashes or (len(text) > 6 and text in src))
            if found:
                have += 1
                seen[k] = [kind, text, ctx, n, True]
                continue
            seen[k] = row = [kind, text, ctx, n, False]
            rows.append(row)
    rows.sort(key=lambda r: (-r[3], r[0], r[1]))
    rep.h("Still English (%d), already Persian (%d)" % (len(rows), have))
    cap = int(args.get("max") or 400)
    for kind, text, ctx, n, _ in rows[:cap]:
        cut = " [CUT]" if len(text) >= 295 and not re.search(r"[.!?'\")]$", text) else ""
        rep.add("- `%s` x%d %s | %s%s" % (kind, n, ctx[:40], text[:420].replace("|", "/"), cut))
    return []
