"""Number first: 'X را 6% افزایش می‌دهد' becomes '6% X را افزایش می‌دهد' (the owner 30 Nov: the number belongs at the start of the clause,
next to the thing it changes, as in '6% damage ... را افزایش می‌دهد').
Only a percent number ({0}% or {0}٪) between 'را' and the verb افزایش/کاهش می‌دهد(ند). The clause starts at the start of the text, after a full stop or a colon,
or after a finished verb (+ comma or 'و'). A comma inside a list of names is NOT a clause start. Clauses that start with a conjunction or hold a relative 'که' are left alone.
args: apply (false), sample (40)"""
import re

from wfa.store import Store

MARK = re.compile(r"\{\{[^{}]*\}\}")
VERB = "(?:\u0627\u0641\u0632\u0627\u06cc\u0634|\u06a9\u0627\u0647\u0634)\\s+\u0645\u06cc\u200c\u062f\u0647(?:\u062f|\u0646\u062f)"
DONE = ["\u0645\u06cc\u200c\u062f\u0647\u062f", "\u0645\u06cc\u200c\u06a9\u0646\u062f", "\u0645\u06cc\u200c\u0634\u0648\u062f"]
ALTS = ["\\A", "(?<=[.:])\\s+"]
for _d in DONE:
    ALTS.append("(?<=%s)\\s+\u0648\\s+" % _d)
    ALTS.append("(?<=%s)\u060c\\s*" % _d)
PRE = "(?P<pre>" + "|".join(ALTS) + ")"
RX = re.compile(PRE + "(?P<obj>[^\\s\u060c.;:{}\\d][^.;:{}\\d]*?)\\s+\u0631\u0627\\s+(?P<num>\\{\\d+\\}\\s?[%\u066a])\\s+(?P<verb>" + VERB + ")")
BAD_WORDS = {"\u06a9\u0647", "\u062a\u0627", "\u0627\u06af\u0631", "\u0648\u0642\u062a\u06cc", "\u0647\u0646\u06af\u0627\u0645\u06cc", "\u06cc\u0627", "\u0627\u0645\u0627"}
RA = "\u0631\u0627"
COMMA = "\u060c"
VAV = "\u0648"


def rewrite(value):
    if "|c" in value or "|T" in value:
        return value
    marks = []

    def hide(m):
        marks.append(m.group(0))
        return "\ue000" + chr(0xE100 + len(marks) - 1) + "\ue001"

    s = MARK.sub(hide, value)

    def sub(m):
        obj = m.group("obj")
        words = obj.split()
        if not words or words[0] == VAV or RA in words or len(words) > 9 or COMMA in obj:
            return m.group(0)
        if any(w in BAD_WORDS for w in words):
            return m.group(0)
        return "%s%s %s %s %s" % (m.group("pre"), m.group("num"), obj, RA, m.group("verb"))

    s = RX.sub(sub, s)
    return re.sub("\ue000(.)\ue001", lambda m: marks[ord(m.group(1)) - 0xE100], s)


def run(args, rep):
    store = Store.load()
    apply = bool(args.get("apply"))
    nsamp = int(args.get("sample", 40))
    changed = {}
    for k, v in store.tpl.items():
        nv = rewrite(v)
        if nv != v:
            changed[k] = (v, nv)
    rep.h("number first")
    rep.ok("%d templates %s" % (len(changed), "rewritten" if apply else "would change"))
    shown = 0
    for k, (a, b) in changed.items():
        if shown >= nsamp:
            break
        if "serpent sting" in k or "focus regeneration" in k or nsamp > 100:
            shown += 1
            rep.add("- %s" % k[:50])
            rep.add("  after:  %s" % b[:170])
    if not apply or not changed:
        rep.ok("report only: nothing written" if not apply else "nothing to write")
        return []
    for k, (a, b) in changed.items():
        store.tpl[k] = b
    store.save()
    return ["data"]
