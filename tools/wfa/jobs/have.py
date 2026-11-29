"""Report only: which English lines of a status report are already in the data.
args.items [[kind, English], ...]; kind npc/spell look in the name tables, boss too for npc, every other kind in the templates.
Lines of the Lua tables (sys, alert) are not checked here."""
import glob
import json

from wfa.core import name_key, num_key


def _load(pattern):
    out = {}
    for p in glob.glob(pattern):
        with open(p, encoding="utf-8") as f:
            out.update(json.load(f))
    return out


def run(args, rep):
    tpl = _load("data/tpl/*.json")
    spell = _load("data/names/spell/*.json")
    npc = _load("data/names/npc/*.json")
    npc.update(_load("data/names/boss/*.json"))
    ok = 0
    miss = []
    for kind, text in args.get("items") or []:
        if kind == "npc":
            found = name_key(text) in npc
        elif kind == "spell":
            found = name_key(text) in spell
        else:
            found = num_key(text)[0] in tpl
        if found:
            ok += 1
        else:
            miss.append((kind, text))
    rep.h("still missing")
    for kind, text in miss:
        rep.add("- %s | %s" % (kind, text))
    rep.add("%d lines are already translated, %d are missing" % (ok, len(miss)))
    return []
