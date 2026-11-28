"""Studio 1.5.2 (owner 28 Nov): the "d/t" on a group card now counts the lines you see when you open it (same category, status and
search filters as the rows), and shows "of N" when a filter hides some of the group. Exact anchors, each found once. Prints sha256."""
import hashlib

P = "tools/dub-studio/app.js"
H = "tools/dub-studio/index.html"
APP = [
    (r'''  // "d/t" of a group: its lines inside the current scope. When none is inside (e.g. only found by search, or non-Forever) count the whole group, dimmed, instead of 0/0
  function gcount(gi) {
    var t = 0, d = 0;
    byG[gi].forEach(function (i) { if (inScope(i)) { t++; if (done[L[i][0]]) d++; } });
    if (t) return [t, d, 0];
    byG[gi].forEach(function (i) { t++; if (done[L[i][0]]) d++; });
    return [t, d, 1];
  }''',
     r'''  // 1.5.2: "d/t" of a group = the lines you see when you open it (same filters, category and search as the rows). [3] = lines of the group inside the scope, so "of N" can be shown when a filter hides some. [2] = 1 when the group is outside the scope (found only by search)
  function gcount(gi) {
    var t = 0, d = 0, a = 0;
    byG[gi].forEach(function (i) {
      if (inScope(i)) a++;
      if (lineOk(i) && qOk(gi, i)) { t++; if (done[L[i][0]]) d++; }
    });
    return [t, d, a ? 0 : 1, a];
  }'''),
    (r'''  function badge(cc, sk) {
    var full = cc[0] && cc[1] === cc[0];
    return [sk ? 'gp skip' : 'gp' + (full ? ' full' : cc[2] ? ' out' : ''), sk ? '\u06a9\u0646\u0627\u0631' : full ? '\u2713' : fa(cc[1]) + '/' + fa(cc[0])];
  }''',
     r'''  var HIDT = '\u0641\u06cc\u0644\u062a\u0631 \u06cc\u0627 \u062c\u0633\u062a\u200c\u0648\u062c\u0648\u06cc \u0641\u0639\u0644\u06cc \u0628\u0639\u0636\u06cc \u062e\u0637\u200c\u0647\u0627\u06cc \u0627\u06cc\u0646 \u06af\u0631\u0648\u0647 \u0631\u0627 \u067e\u0646\u0647\u0627\u0646 \u06a9\u0631\u062f\u0647. \u00ab\u0627\u0632 N\u00bb \u06cc\u0639\u0646\u06cc \u06a9\u0644 \u062e\u0637\u200c\u0647\u0627\u06cc \u06af\u0631\u0648\u0647';
  function badge(cc, sk) {
    var hid = !cc[2] && cc[3] > cc[0], full = cc[0] && cc[1] === cc[0] && !hid;
    return [sk ? 'gp skip' : 'gp' + (full ? ' full' : cc[2] ? ' out' : hid ? ' part' : ''), sk ? '\u06a9\u0646\u0627\u0631' : full ? '\u2713' : fa(cc[1]) + '/' + fa(cc[0]) + (hid ? ' \u0627\u0632 ' + fa(cc[3]) : ''), sk ? '' : cc[2] ? OUTT : hid ? HIDT : ''];
  }'''),
    (r'''(cc[2] && !sk ? ' title="' + OUTT + '"' : '')''',
     r'''(badge(cc, sk)[2] ? ' title="' + badge(cc, sk)[2] + '"' : '')'''),
    (r'''if (cc[2] && !sk) p.title = OUTT; else p.removeAttribute('title');''',
     r'''if (bd[2]) p.title = bd[2]; else p.removeAttribute('title');'''),
]
HTML = [
    (r'''.gp.full{color:var(--ok);font-size:1.1em}''',
     r'''.gp.full{color:var(--ok);font-size:1.1em}
.gp{white-space:nowrap}.gp.part{color:var(--fg2)}'''),
]


def apply(path, ops, rep):
    s = open(path, encoding="utf-8").read()
    for old, new in ops:
        if s.count(old) != 1:
            raise RuntimeError("anchor found %d times: %s" % (s.count(old), old[:60]))
        s = s.replace(old, new)
    open(path, "w", encoding="utf-8", newline="\n").write(s)
    rep.ok("%s 1.5.2: %d bytes, sha256 %s" % (path, len(s.encode()), hashlib.sha256(s.encode()).hexdigest()))


def run(args, rep):
    s = open(P, encoding="utf-8").read()
    if "1.5.2" in s:
        rep.ok("already 1.5.2: nothing to do")
        return []
    apply(P, APP, rep)
    apply(H, HTML, rep)
    return [P, H]
