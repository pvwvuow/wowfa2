"""Number first: 'X را 6% افزایش می‌دهد' becomes '6% X را افزایش می‌دهد' (the owner 30 Nov: the number belongs at the start of the clause,
next to the thing it changes, as in '6% damage ... را افزایش می‌دهد').
Only a percent number ({0}% or {0}٪) between 'را' and the verb افزایش/کاهش می‌دهد(ند). The clause starts at the start of the text, after a comma or a full stop,
or after a finished verb + 'و'. Clauses that start with a conjunction (که تا اگر ...) or hold another number are left alone.
args: apply (false), sample (40)"""
import re

from wfa.store import Store

ZW = "\u200c"
MARK = re.compile(r"\{\{[^{}]*\}\}")
VERB = "(?:\u0627\u0641\u0632\u0627\u06cc\u0634|\u06a9\u0627\u0647\u0634)\\s+\u0645\u06cc\u200c\u062f\u0647(?:\u062f|\u0646\u062f)"
DONE = "(?:\u0645\u06cc\u200c\u062f\u0647\u062f|\u0645\u06cc\u200c\u06a9\u0646\u062f|\u0645\u06cc\u200c\u0634\u0648\u062f)"
PRE = "(?P<pre>\\A|(?<=\u060c)\\s*|(?<=[.;:])\\s+|(?<=\u0645\u06cc\u200c\u062f\u0647\u062f)\\s+\u0648\\s+|(?<=\u0645\u06cc\u200c\u06a9\u0646\u062f)\\s+\u0648\\s+|(?<=\u0645\u06cc\u200c\u0634\u0648\u062f)\\s+\u0648\\s+)"
RX = re.compile(PRE + "(?P<obj>[^\\s\u060c.;:{}\\d][^\u060c.;:{}\\d]*?)\\s+\u0631\u0627\\s+(?P<num>\\{\\d+\\}\\s?[%\u066a])\\s+(?P<verb>" + VERB + ")")
BAD_FIRST = {"\u06a9\u0647", "\u062a\u0627", "\u0627\u06af\u0631", "\u0648\u0642\u062a\u06cc", "\u0647\u0646\u06af\u0627\u0645\u06cc", "\u0648", "\u06cc\u0627", "\u0627\u0645\u0627"}
RA = "\u0631\u0627"


def rewrite(value):
    if "|c" in value or "|T" in value:
        return value
    marks = []

    def hide(m):
        marks.append(m.group(0))
        return "\ue000%d\ue001" % (len(marks) - 1)

    s = MARK.sub(hide, value)

    def sub(m):
        obj = m.group("obj")
        words = obj.split()
        if not words or words[0] in BAD_FIRST or RA in words or len(words) > 9:
            return m.group(0)
        return "%s%s %s %s %s" % (m.group("pre"), m.group("num"), obj, RA, m.group("verb"))

    s = RX.sub(sub, s)
    return re.sub("\ue000(\\d+)\ue001", lambda m: marks[int(m.group(1))], s)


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
        shown += 1
        rep.add("- %s" % k[:60])
        rep.add("  before: %s" % a[:200])
        rep.add("  after:  %s" % b[:200])
    if not apply or not changed:
        rep.ok("report only: nothing written" if not apply else "nothing to write")
        return []
    for k, (a, b) in changed.items():
        store.tpl[k] = b
    store.save()
    return ["data"]
