"""Report only: the shape of data/quests/q0000.json and every entry (any depth) of data/quests/*.json whose key or text
contains a word. args: words (lower-case substrings), limit (per word, default 10)"""
import glob
import json


def walk(o, path, w, hits):
    if isinstance(o, dict):
        for k, v in o.items():
            if w in str(k).lower():
                hits.append((path + "/" + str(k)[:70], json.dumps(v, ensure_ascii=False)[:260]))
            walk(v, path + "/" + str(k)[:30], w, hits)
    elif isinstance(o, list):
        for i, v in enumerate(o):
            walk(v, path + "[%d]" % i, w, hits)
    elif isinstance(o, str):
        if w in o.lower():
            hits.append((path, o[:260]))


def run(args, rep):
    files = sorted(glob.glob("data/quests/*.json"))
    d0 = json.load(open(files[0], encoding="utf-8"))
    rep.h("Shape")
    rep.add("%d files; first is %s with %s" % (len(files), type(d0).__name__, len(d0)))
    items = list(d0.items())[:2] if isinstance(d0, dict) else d0[:2]
    rep.add("```\n%s\n```" % json.dumps(items, ensure_ascii=False)[:900])
    limit = int(args.get("limit", 10))
    datas = [(f, json.load(open(f, encoding="utf-8"))) for f in files]
    for w in args.get("words", []):
        rep.h(w)
        n = 0
        for f, d in datas:
            hits = []
            walk(d, "", w, hits)
            for p, t in hits:
                if n < limit:
                    rep.add("- %s %s | %s" % (f.split("/")[-1], p, t))
                n += 1
        rep.add("(%d in all)" % n)
    return []
