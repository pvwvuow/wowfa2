"""Studio 1.5 (owner 28 Nov): a group never shows 0/0 any more (when none of its lines is in the current scope the whole group is
counted, dimmed), and packs can be set aside by hand: a separate status, not counted as recorded and not as remaining.
Exact anchors, each found once. Prints sha256."""
import hashlib

P = "tools/dub-studio/app.js"
H = "tools/dub-studio/index.html"
APP = [
    (r'''  var done = load('wfadub_done', {});''',
     r'''  var done = load('wfadub_done', {});
  var skipG = load('wfadub_skip', {});'''),
    (r'''  byG.forEach(function (a) { a.sort(function (x, y) { return L[x][2] - L[y][2] || nat.compare(L[x][3], L[y][3]); }); });''',
     r'''  byG.forEach(function (a) { a.sort(function (x, y) { return L[x][2] - L[y][2] || nat.compare(L[x][3], L[y][3]); }); });
  // 1.5: packs the owner marks as "set aside" (no dub needed). Key = name|kind|sex|race, plus the lowest file id when two groups share a key
  var gKey = G.map(function (g) { return g[0] + '|' + g[1] + '|' + (g[2] || '') + '|' + (g[3] || ''); });
  (function () {
    var seen = {}; gKey.forEach(function (k) { seen[k] = (seen[k] || 0) + 1; });
    gKey = gKey.map(function (k, gi) { if (seen[k] < 2 || !byG[gi].length) return k; var m = 1e12; byG[gi].forEach(function (i) { if (L[i][0] < m) m = L[i][0]; }); return k + '#' + m; });
  })();
  function isSk(gi) { return !!skipG[gKey[gi]]; }
  function setSk(gi, on) { if (on) skipG[gKey[gi]] = 1; else delete skipG[gKey[gi]]; }
  function skSave() { save('wfadub_skip', skipG); }'''),
    (r'''    stat: function (l) { return done[l[0]] ? 'done' : 'todo'; },''',
     r'''    stat: function (l) { return isSk(l[1]) ? 'skip' : done[l[0]] ? 'done' : 'todo'; },'''),
    (r'''['done', '\u0636\u0628\u0637\u200c\u0634\u062f\u0647']];''',
     r'''['done', '\u0636\u0628\u0637\u200c\u0634\u062f\u0647'], ['skip', '\u06a9\u0646\u0627\u0631 \u06af\u0630\u0627\u0634\u062a\u0647\u200c\u0634\u062f\u0647 (\u062f\u0648\u0628\u0644\u0647 \u0646\u0645\u06cc\u200c\u062e\u0648\u0627\u0647\u062f)']];'''),
    (r'''    var gi = v[0], g = G[gi], t = 0, d = 0;
    byG[gi].forEach(function (i) { if (inScope(i)) { t++; if (done[L[i][0]]) d++; } });''',
     r'''    var gi = v[0], g = G[gi], cc = gcount(gi), t = cc[0], d = cc[1], sk = isSk(gi);'''),
    (r'''  function cardHTML(v) {''',
     r'''  // "d/t" of a group: its lines inside the current scope. When none is inside (e.g. only found by search, or non-Forever) count the whole group, dimmed, instead of 0/0
  function gcount(gi) {
    var t = 0, d = 0;
    byG[gi].forEach(function (i) { if (inScope(i)) { t++; if (done[L[i][0]]) d++; } });
    if (t) return [t, d, 0];
    byG[gi].forEach(function (i) { t++; if (done[L[i][0]]) d++; });
    return [t, d, 1];
  }
  var SKT = '\u0627\u06cc\u0646 \u067e\u06a9 \u0646\u06cc\u0627\u0632 \u0628\u0647 \u062f\u0648\u0628\u0644\u0647 \u0646\u062f\u0627\u0631\u062f: \u06a9\u0646\u0627\u0631 \u0628\u06af\u0630\u0627\u0631', SKT2 = '\u06a9\u0646\u0627\u0631 \u06af\u0630\u0627\u0634\u062a\u0647 \u0634\u062f\u0647: \u0628\u0631\u06af\u0631\u062f\u0627\u0646 \u0628\u0647 \u0641\u0647\u0631\u0633\u062a \u062f\u0648\u0628\u0644\u0647', OUTT = '\u0627\u06cc\u0646 \u06af\u0631\u0648\u0647 \u0628\u0627 \u0641\u06cc\u0644\u062a\u0631 \u0641\u0639\u0644\u06cc (\u0645\u062b\u0644\u0627 Forever \u06cc\u0627 \u0646\u0648\u0639 \u0635\u062f\u0627) \u0646\u0645\u06cc\u200c\u062e\u0648\u0631\u062f \u0648 \u0641\u0642\u0637 \u0628\u0627 \u062c\u0633\u062a\u200c\u0648\u062c\u0648 \u062f\u06cc\u062f\u0647 \u0645\u06cc\u200c\u0634\u0648\u062f. \u0639\u062f\u062f \u06a9\u0644 \u062e\u0637\u200c\u0647\u0627\u06cc \u06af\u0631\u0648\u0647 \u0627\u0633\u062a';
  function badge(cc, sk) {
    var full = cc[0] && cc[1] === cc[0];
    return [sk ? 'gp skip' : 'gp' + (full ? ' full' : cc[2] ? ' out' : ''), sk ? '\u06a9\u0646\u0627\u0631' : full ? '\u2713' : fa(cc[1]) + '/' + fa(cc[0])];
  }
  function cardHTML(v) {'''),
    (r'''    return '<details class="g" data-g="' + gi + '"><summary>''' "'",
     r'''    return '<details class="g' + (sk ? ' skipped' : '') + '" data-g="' + gi + '"><summary>''' "'"),
    (r'''<span class="gp' + (full ? ' full' : '') + '">' + (full ? '\u2713' : fa(d) + '/' + fa(t)) + '</span></summary>''',
     r'''<button class="ic sk' + (sk ? ' on' : '') + '" data-act="gskip" title="' + (sk ? SKT2 : SKT) + '">\u2298</button><span class="' + badge(cc, sk)[0] + '"' + (cc[2] && !sk ? ' title="' + OUTT + '"' : '') + '>' + badge(cc, sk)[1] + '</span></summary>'''),
    (r'''    var tot = 0, rec = 0, gs = {};
    for (var i = 0; i < L.length; i++) {
      if (!inScope(i)) continue;
      var l = L[i], d = done[l[0]] ? 1 : 0;''',
     r'''    var tot = 0, rec = 0, gs = {}, skl = 0, skg = {};
    for (var i = 0; i < L.length; i++) {
      if (!inScope(i)) continue;
      var l = L[i], d = done[l[0]] ? 1 : 0;
      if (isSk(l[1])) { skl++; skg[l[1]] = 1; continue; }'''),
    (r'''    $('pbar').style.width = (tot ? rec * 100 / tot : 0) + '%';''',
     r'''    if (skl) nums.innerHTML += '<div class="sk"><b>' + fa(skl) + '</b><span>\u06a9\u0646\u0627\u0631 \u06af\u0630\u0627\u0634\u062a\u0647 (' + fa(Object.keys(skg).length) + ' \u067e\u06a9)</span></div>';
    $('pbar').style.width = (tot ? rec * 100 / tot : 0) + '%';'''),
    (r'''      var gi = +el.dataset.g, t = 0, dd = 0;
      byG[gi].forEach(function (j) { if (inScope(j)) { t++; if (done[L[j][0]]) dd++; } });
      var p = el.querySelector('.gp'), full = t && dd === t;
      p.className = 'gp' + (full ? ' full' : ''); p.textContent = full ? '\u2713' : fa(dd) + '/' + fa(t);''',
     r'''      var gi = +el.dataset.g, sk = isSk(gi), cc = gcount(gi), bd = badge(cc, sk);
      var p = el.querySelector('.gp');
      p.className = bd[0]; p.textContent = bd[1]; if (cc[2] && !sk) p.title = OUTT; else p.removeAttribute('title');
      el.classList.toggle('skipped', sk);
      var kb = el.querySelector('.ic.sk'); if (kb) { kb.classList.toggle('on', sk); kb.title = sk ? SKT2 : SKT; }'''),
    (r'''    if (act === 'gdl') { dlGroup(+b.dataset.g, b); return; }''',
     r'''    if (act === 'gskip') {
      e.preventDefault(); e.stopPropagation();
      var gs0 = +b.closest('.g').dataset.g, now = !isSk(gs0);
      setSk(gs0, now); skSave();
      toast((now ? '\u06a9\u0646\u0627\u0631 \u06af\u0630\u0627\u0634\u062a\u0647 \u0634\u062f: ' : '\u0628\u0631\u06af\u0634\u062a \u0628\u0647 \u0641\u0647\u0631\u0633\u062a \u062f\u0648\u0628\u0644\u0647: ') + G[gs0][0]);
      if (anySel(st.f.stat)) render(); else { progress(); summary(); facets(); chips(); }
      return;
    }
    if (act === 'gdl') { dlGroup(+b.dataset.g, b); return; }'''),
    (r'''      var a = view[k][1].filter(function (i) { return !done[L[i][0]]; });
      if (!a.length) continue;''',
     r'''      if (isSk(view[k][0])) continue;
      var a = view[k][1].filter(function (i) { return !done[L[i][0]]; });
      if (!a.length) continue;'''),
    (r'''  $('export').addEventListener('click', function () {''',
     r'''  function bulkSk(on) {
    var n = 0; view.forEach(function (v) { if (isSk(v[0]) !== on) n++; });
    if (!n) { toast(on ? '\u0647\u0645\u0647\u0654 \u06af\u0631\u0648\u0647\u200c\u0647\u0627\u06cc \u0627\u06cc\u0646 \u0641\u0647\u0631\u0633\u062a \u0627\u0632 \u0642\u0628\u0644 \u06a9\u0646\u0627\u0631 \u06af\u0630\u0627\u0634\u062a\u0647 \u0634\u062f\u0647\u200c\u0627\u0646\u062f' : '\u06af\u0631\u0648\u0647\u06cc \u0628\u0631\u0627\u06cc \u0628\u0631\u06af\u0631\u062f\u0627\u0646\u062f\u0646 \u0646\u06cc\u0633\u062a'); return; }
    if (!window.confirm((on ? '\u0627\u06cc\u0646 ' : '\u0627\u06cc\u0646 ') + n + (on ? ' \u067e\u06a9 \u06a9\u0646\u0627\u0631 \u06af\u0630\u0627\u0634\u062a\u0647 \u0634\u0648\u062f\u061f (\u062f\u0648\u0628\u0644\u0647 \u0646\u0645\u06cc\u200c\u062e\u0648\u0627\u0647\u0646\u062f \u0648 \u062f\u0631 \u0634\u0645\u0627\u0631\u0634 \u0636\u0628\u0637 \u0646\u0645\u06cc\u200c\u0622\u06cc\u0646\u062f)' : ' \u067e\u06a9 \u0628\u0647 \u0641\u0647\u0631\u0633\u062a \u062f\u0648\u0628\u0644\u0647 \u0628\u0631\u06af\u0631\u062f\u062f\u061f'))) return;
    view.forEach(function (v) { setSk(v[0], on); }); skSave();
    toast(fa(n) + (on ? ' \u067e\u06a9 \u06a9\u0646\u0627\u0631 \u06af\u0630\u0627\u0634\u062a\u0647 \u0634\u062f' : ' \u067e\u06a9 \u0628\u0631\u06af\u0634\u062a')); render();
  }
  $('skipall').addEventListener('click', function () { bulkSk(true); });
  $('unskipall').addEventListener('click', function () { bulkSk(false); });
  $('export').addEventListener('click', function () {'''),
]
HTML = [
    (r'''.gp.full{color:var(--ok);font-size:1.1em}''',
     r'''.gp.full{color:var(--ok);font-size:1.1em}
.gp.out{opacity:.5;font-style:italic}
.gp.skip{color:#d9a000;font-size:.78em}
details.g.skipped>summary{opacity:.55}
.ic.sk{font-size:16px}.ic.sk.on{color:#d9a000;opacity:1}
.nums .sk b{color:var(--mut)}'''),
    (r'''<button class="lnk" id="export">''',
     r'''<button class="lnk" id="skipall" title="&#x647;&#x645;&#x647;&#x654; &#x67e;&#x6a9;&#x200c;&#x647;&#x627;&#x6cc;&#x6cc; &#x6a9;&#x647; &#x627;&#x644;&#x627;&#x646; &#x62f;&#x631; &#x641;&#x647;&#x631;&#x633;&#x62a; &#x645;&#x6cc;&#x200c;&#x628;&#x6cc;&#x646;&#x6cc; &#x6a9;&#x646;&#x627;&#x631; &#x6af;&#x630;&#x627;&#x634;&#x62a;&#x647; &#x645;&#x6cc;&#x200c;&#x634;&#x648;&#x646;&#x62f;: &#x62f;&#x648;&#x628;&#x644;&#x647; &#x646;&#x645;&#x6cc;&#x200c;&#x62e;&#x648;&#x627;&#x647;&#x646;&#x62f;">&#x2298; &#x6a9;&#x646;&#x627;&#x631; &#x6af;&#x630;&#x627;&#x634;&#x62a;&#x646; &#x647;&#x645;&#x647;&#x654; &#x627;&#x6cc;&#x646; &#x641;&#x647;&#x631;&#x633;&#x62a;</button>
<button class="lnk" id="unskipall" title="&#x67e;&#x6a9;&#x200c;&#x647;&#x627;&#x6cc; &#x627;&#x6cc;&#x646; &#x641;&#x647;&#x631;&#x633;&#x62a; &#x631;&#x627; &#x627;&#x632; &#x6a9;&#x646;&#x627;&#x631; &#x6af;&#x630;&#x627;&#x634;&#x62a;&#x647;&#x200c;&#x647;&#x627; &#x628;&#x631;&#x645;&#x6cc;&#x200c;&#x6af;&#x631;&#x62f;&#x627;&#x646;&#x62f;">&#x628;&#x631;&#x6af;&#x631;&#x62f;&#x627;&#x646;&#x62f;&#x646; &#x647;&#x645;&#x647;&#x654; &#x627;&#x6cc;&#x646; &#x641;&#x647;&#x631;&#x633;&#x62a;</button>
<button class="lnk" id="export">'''),
]


def apply(path, ops, rep):
    s = open(path, encoding="utf-8").read()
    for old, new in ops:
        if s.count(old) != 1:
            raise RuntimeError("anchor found %d times: %s" % (s.count(old), old[:60]))
        s = s.replace(old, new)
    open(path, "w", encoding="utf-8", newline="\n").write(s)
    rep.ok("%s 1.5: %d bytes, sha256 %s" % (path, len(s.encode()), hashlib.sha256(s.encode()).hexdigest()))


def run(args, rep):
    s = open(P, encoding="utf-8").read()
    if "wfadub_skip" in s:
        rep.ok("already 1.5: nothing to do")
        return []
    apply(P, APP, rep)
    apply(H, HTML, rep)
    return [P, H]
