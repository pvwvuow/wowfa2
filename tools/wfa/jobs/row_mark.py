"""Row-gated marking of plain Persian terms and names inside the description templates (data/tpl).

mark_tpl / tm_learn mark a Persian string wherever it stands, so a common word (fire, holy, power) is hit
in the wrong sense. This job marks a Persian string ONLY in a template whose ENGLISH key holds the
English term (whole word), so the Persian of 'Intellect' is marked in 'Increases Intellect by #' and nowhere else.
Pairs: tm  = the {{tm:EN|FA}} pairs already in the templates (>= min_count uses) + tm_extra [[en, fa], ...]
       sp  = names.spell, cls = names.class, zn = names.zone  (short English names of one word are only
             taken when listed in `single`: "sp:revenge" ...)
args: apply (false), fams (["tm","sp","cls","zn"]), min_count (2), min_len (2), tm_extra, stop (Persian
      strings never marked), single (list "fam:english" allowed for one-word names / terms; tm one-word
      terms from the learned pairs need this too), only (list "fam:english": when given, only these),
      top (80), sample (3)
Report first, then apply with `only` or `single` set to what the report showed is right."""
import collections
import random
import re

from wfa.store import Store

SKIP = re.compile(r"\{\{[^{}]*\}\}|\{\d+\}|<[^<>]*>|\$[GgNnCcRrBb](?:[^;:\s]*:[^;]*;)?|\|c[0-9a-fA-F]{8}|\|r|\|T[^|]*\|t")
PERS = "\u0621-\u063a\u0641-\u064a\u0670\u0679-\u06d3\u06f0-\u06f9\u200c"
# possessive / plural endings that stay inside the marker text, as the data already writes them
SUF = "(?:\u200c(?:\u0627\u062a|\u062a\u0627\u0646|\u0645\u0627\u0646|\u0634\u0627\u0646|\u0647\u0627|\u0647\u0627\u06cc|\u0647\u0627\u06cc\u062a|\u0647\u0627\u06cc\u0634)|\u062a\u0627\u0646|\u0645\u0627\u0646|\u0634\u0627\u0646|\u062a|\u0645|\u0634)?"
TM = re.compile(r"\{\{tm:([^|{}]*)\|([^{}]+)\}\}")
FAMNAME = {"sp": "spell", "cls": "class", "zn": "zone"}


def each_seg(text, fn):
    out, pos = [], 0
    for m in SKIP.finditer(text):
        out.append(fn(text[pos:m.start()]))
        out.append(m.group(0))
        pos = m.end()
    out.append(fn(text[pos:]))
    return "".join(out)


def letters(s):
    return len(s.replace("\u200c", "").replace(" ", ""))


def title(key):
    small = {"of", "the", "and", "in", "on", "at", "to"}
    return " ".join(w if (i and w in small) else w[:1].upper() + w[1:] for i, w in enumerate(key.split(" ")))


def run(args, rep):
    store = Store.load()
    apply = bool(args.get("apply"))
    fams = args.get("fams") or ["tm", "sp", "cls", "zn"]
    min_count = int(args.get("min_count", 2))
    min_len = int(args.get("min_len", 2))
    stop = set(args.get("stop") or [])
    single = set(x.lower() for x in (args.get("single") or []))
    only = set(x.lower() for x in (args.get("only") or []))
    top = int(args.get("top", 80))
    nsamp = int(args.get("sample", 3))

    cand = {}  # (fam, en_lower) -> (display, fa)
    if "tm" in fams:
        seen = collections.defaultdict(collections.Counter)
        disp = {}
        for v in store.tpl.values():
            for m in TM.finditer(v):
                en, fa = m.group(1).strip(), m.group(2).strip()
                if en and fa:
                    seen[en.lower()][fa] += 1
                    disp.setdefault(en.lower(), collections.Counter())[en] += 1
        for en, c in seen.items():
            fa, n = c.most_common(1)[0]
            if n >= min_count and letters(fa) >= min_len and not re.search(r"[A-Za-z0-9{}|]", fa):
                cand[("tm", en)] = (disp[en].most_common(1)[0][0], fa)
        for en, fa in args.get("tm_extra") or []:
            cand[("tm", en.lower())] = (en, fa)
    for fam in ("sp", "cls", "zn"):
        if fam not in fams:
            continue
        for kind in ([FAMNAME[fam]] + (["tree"] if fam == "cls" and False else [])):
            for key, fa in store.names.get(kind, {}).items():
                fa = (fa or "").strip()
                if letters(fa) >= min_len and not re.search(r"[A-Za-z0-9{}|]", fa):
                    cand.setdefault((fam, key.lower()), (title(key), fa))
    # one-word English terms/names need an explicit ok
    keep = {}
    for (fam, en), (dsp, fa) in cand.items():
        if fa in stop:
            continue
        tag = "%s:%s" % (fam, en)
        if only and tag not in only:
            continue
        if " " not in en and not only and not args.get("single_all") and tag not in single:
            continue
        keep[(fam, en)] = (dsp, fa)
    rep.h("pairs")
    rep.ok("%d usable pairs (%s)" % (len(keep), ", ".join("%s %d" % (f, sum(1 for k in keep if k[0] == f)) for f in fams)))

    # compile English gates
    gate = {k: re.compile(r"(?<![a-z'])%s(?:s|es|ed|ing)?(?![a-z])" % re.escape(k[1])) for k in keep}
    # every Persian string of every pair, longest first: a longer name or term that is NOT gated in this
    # template is consumed (and left plain) so its first word is never marked on its own
    allfa = sorted({v[1] for v in keep.values()}, key=lambda s: (-len(s), s))
    rx_all = re.compile("(?<![%sA-Za-z0-9])(?P<fa>%s)(?P<suf>%s)(?![%sA-Za-z0-9])" % (PERS, "|".join(re.escape(x) for x in allfa), SUF, PERS)) if allfa else None
    stats = collections.Counter()
    rows = collections.Counter()
    ctx = collections.defaultdict(list)
    new_tpl = {}
    for tk, tv in store.tpl.items():
        low = tk.lower()
        act = [k for k, rx in gate.items() if rx.search(low)]
        if not act or rx_all is None:
            continue
        by_fa = {}
        for k in act:
            fa = keep[k][1]
            if fa not in by_fa or len(k[1]) > len(by_fa[fa][1]):
                by_fa[fa] = k

        def mark(s):
            def sub(m):
                k = by_fa.get(m.group("fa"))
                if k is None:
                    return m.group(0)
                stats[k] += 1
                if len(ctx[k]) < nsamp:
                    ctx[k].append("%s => ...%s..." % (tk[:50], s[max(0, m.start() - 22):m.end() + 22].replace("\n", " ")))
                return "{{%s:%s|%s}}" % (k[0], keep[k][0], m.group(0))
            return rx_all.sub(sub, s)
        nv = each_seg(tv, mark)
        if nv != tv:
            new_tpl[tk] = nv
    rep.h("plain names/terms that get marked")
    rep.ok("%d templates %s, %d hits" % (len(new_tpl), "rewritten" if apply else "would change", sum(stats.values())))
    rep.table([(k[0], keep[k][0], keep[k][1], n) for k, n in stats.most_common(top)], ["fam", "english", "persian", "hits"])
    rep.h("contexts")
    for k, n in stats.most_common(top):
        for c in ctx[k]:
            rep.add("- %s:%s: %s" % (k[0], keep[k][0], c))
    if not apply or not new_tpl:
        rep.ok("report only: nothing written" if not apply else "nothing to write")
        return []
    for k, v in new_tpl.items():
        store.tpl[k] = v
    store.save()
    return ["data"]
