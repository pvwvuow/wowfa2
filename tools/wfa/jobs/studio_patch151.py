"""Studio 1.5.1 (owner 28 Nov): packs set aside are also left out of the bar number (groups / lines), the race pack table and the
summary table. Exact anchors, each found once. Prints sha256."""
import hashlib

P = "tools/dub-studio/app.js"
APP = [
    (r'''  function render() {''',
     r'''  // 1.5.1: the bar number leaves out packs set aside (it is also called when a pack is set aside without a full re-render)
  function countBar() {
    var tot = 0, skN = 0, skL = 0; view.forEach(function (v) { tot += v[1].length; if (isSk(v[0])) { skN++; skL += v[1].length; } });
    var skOnly = !!st.f.stat.skip;
    $('count').textContent = skN && !skOnly ? fa(view.length - skN) + ' \u06af\u0631\u0648\u0647 \u00b7 ' + fa(tot - skL) + ' \u062e\u0637 \u00b7 ' + fa(skN) + ' \u06a9\u0646\u0627\u0631 \u06af\u0630\u0627\u0634\u062a\u0647' : fa(view.length) + ' \u06af\u0631\u0648\u0647 \u00b7 ' + fa(tot) + ' \u062e\u0637';
  }
  function render() {'''),
    (r'''    var h = '';
    for (var k = 0; k < Math.min(view.length, st.page); k++) h += cardHTML(view[k]);''',
     r'''    countBar();
    var h = '';
    for (var k = 0; k < Math.min(view.length, st.page); k++) h += cardHTML(view[k]);'''),
    (r'''if (anySel(st.f.stat)) render(); else { progress(); summary(); facets(); chips(); }''',
     r'''if (anySel(st.f.stat)) render(); else { countBar(); progress(); summary(); facets(); chips(); }'''),
    (r'''      var r = l[7] || g[3]; if (!PLAY[r]) continue;''',
     r'''      if (isSk(l[1])) continue;
      var r = l[7] || g[3]; if (!PLAY[r]) continue;'''),
    (r'''var l = L[i], kd = (''',
     r'''var l = L[i]; if (isSk(l[1])) continue; var kd = ('''),
]


def run(args, rep):
    s = open(P, encoding="utf-8").read()
    if "1.5.1" in s:
        rep.ok("already 1.5.1: nothing to do")
        return []
    for old, new in APP:
        if s.count(old) != 1:
            raise RuntimeError("anchor found %d times: %s" % (s.count(old), old[:60]))
        s = s.replace(old, new)
    open(P, "w", encoding="utf-8", newline="\n").write(s)
    rep.ok("%s 1.5.1: %d bytes, sha256 %s" % (P, len(s.encode()), hashlib.sha256(s.encode()).hexdigest()))
    return [P]
