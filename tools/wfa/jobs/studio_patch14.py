"""Studio 1.4 (owner 28 Nov): side filters with checkboxes and counts, search-everything switch,
light theme colours for the canvas. Rewrites tools/dub-studio/app.js from the 1.3.x text by exact anchors
(every anchor must be found exactly once, else nothing is written). Prints the sha256 of the result."""
import hashlib

P = "tools/dub-studio/app.js"


def run(args, rep):
    s = open(P, encoding="utf-8").read()
    if "wfadub_f2" in s:
        rep.ok("already 1.4: nothing to do")
        return []

    def one(old, new):
        nonlocal s
        if s.count(old) != 1:
            raise RuntimeError("anchor found %d times: %s" % (s.count(old), old[:60]))
        s = s.replace(old, new)

    # --- A: state
    one("var st = { q: '', cat: -1, sex: 'all', era: 'old', kind: 'all', place: 'all', fac: 'all', fv: 'on', voc: 'react', race: 'all', status: 'all', sort: 'name', page: 60 };",
    "var st = { q: '', ign: true, f: { cat: {}, kind: {}, race: {}, sex: {}, stat: {}, place: {}, fac: {} }, era: 'old', fv: 'on', voc: 'react', sort: 'name', page: 60 };")

    # --- B: prefs, scope, facets predicate (PK ... up to the text helpers)
    NEWB = r'''var PK = 'wfadub_f2';
  (function () {
    var p = load(PK, null); if (!p) return;
    ['era', 'fv', 'voc', 'sort'].forEach(function (k) { if (typeof p[k] === 'string') st[k] = p[k]; });
    if (typeof p.ign === 'boolean') st.ign = p.ign;
    if (p.f) Object.keys(st.f).forEach(function (k) { if (p.f[k] && typeof p.f[k] === 'object') st.f[k] = p.f[k]; });
  })();
  function savePrefs() { save(PK, { era: st.era, fv: st.fv, voc: st.voc, sort: st.sort, ign: st.ign, f: st.f }); }
  // 1.2.3 (the owner 28 Nov: dub only what Forever needs): FV = the sound files the Forever client has (voice_forever job).
  // With the filter on, only those lines count, and only player races that can be played in Forever; the era filter is not needed then.
  var FVS = D.fv || null, PLAY = { human: 1, dwarf: 1, gnome: 1, nightelf: 1, orc: 1, troll: 1, tauren: 1, scourge: 1 };
  var BADH = /^(pc)?dh|demonhunter|skyborne|kultiran|darkiron|highelf|lightforged|voidelf|nightborne|worgen|zandalari|mechagnome|vulpera|pandaren|draenei|bloodelf|goblin/;
  // strict: an NPC group counts only when a creature of it is really spawned in the vanilla world (M.n, from the CMaNGOS dump)
  function isFv(l, g) {
    if (!FVS) return true;
    var lr = l[7] || g[3], hk = (l[8] || g[1]) === 'h';
    if (hk && ((lr && !PLAY[lr]) || BADH.test(g[0].toLowerCase()))) return false;
    if (!FVS[l[0]]) return false;
    if (st.fv === 'strict' && !hk) { var mm = MT[l[1]]; if (!(mm && mm.n > 0)) return false; }
    return true;
  }
  // 1.4 (the owner 28 Nov): scope = what the numbers count (Forever filter, era, spoken-only). While searching with
  // "search everything" on, the scope is skipped, so any sound can be found; the checkboxes on the side still apply.
  function scopeOk(i, ign) {
    if (ign) return true;
    var l = L[i], g = G[l[1]];
    if (st.fv !== 'all' && !isFv(l, g)) return false;
    if (st.fv === 'all' && st.era === 'old' && l[6] !== 'old') return false;
    // voc = spoken only (0-5), spoken + reactions (no beasts, default) or everything
    if (st.voc === 'voice' && (l[2] === 11 ? l[9] : l[2]) > 5) return false;
    if (st.voc === 'react' && l[2] === 9) return false;
    return true;
  }
  var FKEYS = ['cat', 'kind', 'race', 'sex', 'stat', 'place', 'fac'], act = [];
  var PL_D = ['d'], PL_W = ['w'], PL_B = ['d', 'w'], PL_U = ['?'], FC_A = ['A'], FC_H = ['H'], FC_B = ['A', 'H'], FC_N = ['N'];
  var FK = {
    cat: function (l) { return String(l[2]); },
    kind: function (l, g) { return l[8] || g[1]; },
    race: function (l, g) { var r = l[7] || g[3] || ''; return PLAY[r] ? r : '-'; },
    sex: function (l, g) { return l[5] || g[2] || 'u'; },
    stat: function (l) { return done[l[0]] ? 'done' : 'todo'; },
    place: function (l) { var m = MT[l[1]], p = m ? m.p : ''; return p === 'd' ? PL_D : p === 'w' ? PL_W : p === 'b' ? PL_B : PL_U; },
    fac: function (l) { var m = MT[l[1]], f = m ? m.f : ''; return f === 'A' ? FC_A : f === 'H' ? FC_H : f === 'B' ? FC_B : FC_N; }
  };
  function anySel(o) { for (var k in o) if (o[k]) return true; return false; }
  function selCount(o) { var n = 0; for (var k in o) if (o[k]) n++; return n; }
  function refreshActive() { act = FKEYS.filter(function (f) { return anySel(st.f[f]); }); }
  function hit(sel, v) { if (typeof v === 'string') return !!sel[v]; for (var j = 0; j < v.length; j++) if (sel[v[j]]) return true; return false; }
  function passF(i, skip) {
    var l = L[i], g = G[l[1]];
    for (var n = 0; n < act.length; n++) { var f = act[n]; if (skip && skip[f]) continue; if (!hit(st.f[f], FK[f](l, g))) return false; }
    return true;
  }
  var SKIP_NUM = { cat: 1, stat: 1 };
  function inScope(i) { return scopeOk(i, false) && passF(i, SKIP_NUM); }
  function lineOk(i) { return scopeOk(i, !!(st.q && st.ign)) && passF(i, null); }
  '''
    i=s.index("var PK = 'wfadub_f';"); j=s.index("var TX = D.T || {}")
    s=s[:i]+NEWB+s[j:]

    # --- C: compute needs the active list refreshed first
    one("  function compute() {\n    view = [];","  function compute() {\n    view = []; refreshActive();")

    # --- D: progress(): numbers only (the category tabs became the side facets)
    i=s.index("    var tot = 0, rec = 0, pc = CATS.map"); j=s.index("$('fcat').innerHTML = h;")+len("$('fcat').innerHTML = h;")
    NEWD = r'''    refreshActive();
    var tot = 0, rec = 0, gs = {};
    for (var i = 0; i < L.length; i++) {
      if (!inScope(i)) continue;
      var l = L[i], d = done[l[0]] ? 1 : 0;
      tot++; rec += d;
      var c = gs[l[1]] || (gs[l[1]] = [0, 0]); c[0]++; c[1] += d;
    }
    var gt = 0, gd = 0; for (var k in gs) { gt++; if (gs[k][0] === gs[k][1]) gd++; }
    nums.innerHTML = '<div><b>' + fa(tot) + '</b><span>\u062e\u0637 \u0635\u062f\u0627</span></div><div class="ok"><b>' + fa(rec) + '</b><span>\u0636\u0628\u0637\u200c\u0634\u062f\u0647 \u2713</span></div><div><b>' + fa(tot - rec) + '</b><span>\u0645\u0627\u0646\u062f\u0647</span></div><div><b>' + fa(gd) + ' / ' + fa(gt) + '</b><span>\u06af\u0631\u0648\u0647 \u06a9\u0627\u0645\u0644</span></div><div><b>' + fa(tot ? Math.round(rec * 100 / tot) : 0) + '\u066a</b><span>\u067e\u06cc\u0634\u0631\u0641\u062a</span></div>';
    $('pbar').style.width = (tot ? rec * 100 / tot : 0) + '%';'''
    s=s[:i]+NEWD+s[j:]
    assert "$('pbar').style.width = (tot ? rec * 100 / tot : 0) + '%';" in s

    # --- E: render() also builds the side facets and the chips
    one("    progress(); summary(); packs();\n  }","    progress(); summary(); packs(); facets(); chips();\n  }")

    # --- F: packs() condition, 'on' mark and click
    one("if (st.kind !== 'h' && st.race === 'all') { el.innerHTML = ''; return; }","if (!st.f.kind.h && !anySel(st.f.race)) { el.innerHTML = ''; return; }")
    one("(st.race === r && st.sex === sx ? ' on' : '')","(isPack(r, sx) ? ' on' : '')")
    one("""      var same = st.race === tr.dataset.r && st.sex === tr.dataset.s;
      st.race = same ? 'all' : tr.dataset.r; st.sex = same ? 'all' : tr.dataset.s; st.kind = 'h'; st.page = 60;
      $('frace').value = st.race; $('fsex').value = st.sex; $('fkind').value = st.kind; savePrefs(); render();""",
    """      var r0 = tr.dataset.r, s0 = tr.dataset.s, same = isPack(r0, s0);
      st.f.race = {}; st.f.sex = {}; st.f.kind = {};
      if (!same) { st.f.race[r0] = 1; st.f.sex[s0] = 1; st.f.kind.h = 1; }
      st.page = 60; savePrefs(); render();""")
    one("  function packs() {","  function isPack(r, sx) { return !!(st.f.race[r] && st.f.sex[sx] && selCount(st.f.race) === 1 && selCount(st.f.sex) === 1); }\n  function packs() {")

    # --- G: filters: facets + chips + handlers replace the old selects and tabs
    i=s.index("  function bindSel(id, key) {"); j=s.index("  var tq; $('q').addEventListener")
    NEWG = r'''  var FLAB = { cat: '\u062f\u0633\u062a\u0647\u200c\u0628\u0646\u062f\u06cc', kind: '\u0646\u0648\u0639', race: '\u0646\u0698\u0627\u062f', sex: '\u062c\u0646\u0633\u06cc\u062a', stat: '\u0648\u0636\u0639\u06cc\u062a \u0636\u0628\u0637', place: '\u0645\u06a9\u0627\u0646', fac: '\u062c\u0628\u0647\u0647' };
  var RACE_ORDER = ['human', 'dwarf', 'gnome', 'nightelf', 'orc', 'troll', 'tauren', 'scourge'];
  function facetVals(f) {
    if (f === 'cat') return CATS.map(function (c, i) { return [String(i), CAT_FA[c], 'c' + i]; });
    if (f === 'kind') return [['c', 'NPC \u0648 \u0645\u0648\u062c\u0648\u062f\u0627\u062a'], ['h', '\u0646\u0698\u0627\u062f\u0647\u0627\u06cc \u0628\u0627\u0632\u06cc\u06a9\u0646']];
    if (f === 'race') return RACE_ORDER.map(function (r) { return [r, RACE_FA[r]]; }).concat([['-', '\u063a\u06cc\u0631 \u0646\u0698\u0627\u062f \u0628\u0627\u0632\u06cc\u06a9\u0646']]);
    if (f === 'sex') return [['m', '\u0645\u0631\u062f'], ['f', '\u0632\u0646'], ['u', '\u0646\u0627\u0645\u0634\u062e\u0635']];
    if (f === 'stat') return [['todo', '\u0636\u0628\u0637\u200c\u0646\u0634\u062f\u0647'], ['done', '\u0636\u0628\u0637\u200c\u0634\u062f\u0647']];
    if (f === 'place') return [['d', '\u062f\u0627\u0646\u062c\u0646 \u0648 \u0631\u06cc\u06cc\u062f'], ['w', '\u062f\u0646\u06cc\u0627\u06cc \u0628\u06cc\u0631\u0648\u0646'], ['?', '\u0645\u06a9\u0627\u0646 \u0646\u0627\u0645\u0634\u062e\u0635']];
    return [['A', '\u0622\u0644\u06cc\u0627\u0646\u0633'], ['H', '\u0647\u0648\u0631\u062f'], ['N', '\u0628\u06cc\u200c\u0637\u0631\u0641 \u06cc\u0627 \u0646\u0627\u0645\u0634\u062e\u0635']];
  }
  var RADIOS = [
    ['fv', '\u0645\u0646\u0628\u0639 \u0644\u0627\u0632\u0645 \u0628\u0647 \u062f\u0648\u0628\u0644\u0647', [['on', '\u0641\u0642\u0637 \u0627\u0632 Forever \u0644\u0627\u0632\u0645 \u0627\u0633\u062a'], ['strict', '\u0633\u062e\u062a\u200c\u06af\u06cc\u0631\u0627\u0646\u0647: \u0641\u0642\u0637 NPC\u0647\u0627\u06cc\u06cc \u06a9\u0647 \u062f\u0631 \u062f\u0646\u06cc\u0627\u06cc Forever \u062f\u06cc\u062f\u0647 \u0645\u06cc\u200c\u0634\u0648\u0646\u062f'], ['all', '\u0647\u0645\u0647 (\u062d\u062a\u06cc \u0686\u06cc\u0632\u06cc \u06a9\u0647 Forever \u0646\u062f\u0627\u0631\u062f)']]],
    ['voc', '\u0646\u0648\u0639 \u0635\u062f\u0627', [['react', '\u062d\u0631\u0641 + \u0648\u0627\u06a9\u0646\u0634\u200c\u0647\u0627 (\u0628\u06cc \u062c\u0627\u0646\u0648\u0631\u0627\u0646)'], ['voice', '\u0641\u0642\u0637 \u062d\u0631\u0641 \u0648 \u067e\u06cc\u0627\u0645'], ['all', '\u0647\u0645\u0647\u060c \u062d\u062a\u06cc \u0635\u062f\u0627\u06cc \u062c\u0627\u0646\u0648\u0631\u0627\u0646']]],
    ['era', '\u0646\u0633\u062e\u0647\u0654 \u0635\u062f\u0627 (\u0648\u0642\u062a\u06cc \u00ab\u0647\u0645\u0647\u00bb \u0627\u0633\u062a)', [['old', '\u0635\u062f\u0627\u0647\u0627\u06cc \u0642\u062f\u06cc\u0645\u06cc'], ['all', '\u0647\u0645\u0647\u0654 \u0646\u0633\u062e\u0647\u200c\u0647\u0627']]],
    ['sort', '\u0645\u0631\u062a\u0628\u200c\u0633\u0627\u0632\u06cc', [['name', '\u0627\u0644\u0641\u0628\u0627'], ['sex', '\u062c\u0646\u0633\u06cc\u062a'], ['count', '\u0628\u06cc\u0634\u062a\u0631\u06cc\u0646 \u062e\u0637']]]
  ];
  var openF = {}, side = $('side');
  // counts follow the usual shop-filter rule: a value shows how many lines you get if you tick it, with the other ticks kept
  function facets() {
    if (!side) return;
    refreshActive();
    var ign = !!(st.q && st.ign), cnt = {};
    FKEYS.forEach(function (f) { cnt[f] = {}; });
    for (var i = 0; i < L.length; i++) {
      var l = L[i];
      if (!scopeOk(i, ign)) continue;
      if (st.q && !qOk(l[1], i)) continue;
      var g = G[l[1]], bad = '', nb = 0;
      for (var n = 0; n < act.length; n++) { if (!hit(st.f[act[n]], FK[act[n]](l, g))) { nb++; bad = act[n]; if (nb > 1) break; } }
      if (nb > 1) continue;
      for (var m = 0; m < FKEYS.length; m++) {
        var f2 = FKEYS[m]; if (nb === 1 && f2 !== bad) continue;
        var v = FK[f2](l, g);
        if (typeof v === 'string') cnt[f2][v] = (cnt[f2][v] || 0) + 1; else for (var j = 0; j < v.length; j++) cnt[f2][v[j]] = (cnt[f2][v[j]] || 0) + 1;
      }
    }
    var keep = side.scrollTop, h = '<div class="sidehead"><span>\u0641\u06cc\u0644\u062a\u0631\u0647\u0627</span><button class="lnk" data-clear="1">\u067e\u0627\u06a9 \u06a9\u0631\u062f\u0646 \u0647\u0645\u0647</button></div>';
    FKEYS.forEach(function (f) {
      var sel = selCount(st.f[f]), o = '';
      facetVals(f).forEach(function (v) {
        var c = cnt[f][v[0]] || 0, on = !!st.f[f][v[0]];
        if (!c && !on) return;
        o += '<label class="opt' + (c ? '' : ' zero') + '"><input type="checkbox" data-f="' + f + '" data-v="' + v[0] + '"' + (on ? ' checked' : '') + '>' + (v[2] ? '<i class="dot ' + v[2] + '"></i>' : '') + '<span>' + esc(v[1]) + '</span><em>' + fa(c) + '</em></label>';
      });
      if (!o) return;
      h += '<details class="fs" data-fs="' + f + '"' + (openF[f] === false ? '' : ' open') + '><summary>' + FLAB[f] + (sel ? '<b>' + fa(sel) + '</b>' : '') + '</summary><div class="fl">' + o + '</div></details>';
    });
    RADIOS.forEach(function (r) {
      if (r[0] === 'era' && st.fv !== 'all') return;
      h += '<details class="fs" data-fs="r' + r[0] + '"' + (openF['r' + r[0]] === false ? '' : ' open') + '><summary>' + r[1] + '</summary><fieldset class="seg">' + r[2].map(function (v) {
        return '<label><input type="radio" name="r_' + r[0] + '" data-r="' + r[0] + '" value="' + v[0] + '"' + (st[r[0]] === v[0] ? ' checked' : '') + '><span>' + esc(v[1]) + '</span></label>';
      }).join('') + '</fieldset></details>';
    });
    side.innerHTML = h; side.scrollTop = keep;
  }
  function chips() {
    var el = $('chips'); if (!el) return;
    var h = '';
    FKEYS.forEach(function (f) {
      var lab = {}; facetVals(f).forEach(function (v) { lab[v[0]] = v[1]; });
      Object.keys(st.f[f]).forEach(function (k) { if (st.f[f][k]) h += '<button class="chip" data-f="' + f + '" data-v="' + k + '">' + esc(FLAB[f] + ': ' + (lab[k] || k)) + ' <i>\u00d7</i></button>'; });
    });
    if (h) h += '<button class="chip clr" data-clear="1">\u067e\u0627\u06a9 \u06a9\u0631\u062f\u0646 \u0647\u0645\u0647</button>';
    el.innerHTML = h;
  }
  function clearAll() { FKEYS.forEach(function (f) { st.f[f] = {}; }); st.page = 60; savePrefs(); render(); }
  if (side) {
    side.addEventListener('change', function (e) {
      var t = e.target;
      if (t.dataset.f) { if (t.checked) st.f[t.dataset.f][t.dataset.v] = 1; else delete st.f[t.dataset.f][t.dataset.v]; }
      else if (t.dataset.r) st[t.dataset.r] = t.value;
      else return;
      st.page = 60; savePrefs(); render();
    });
    side.addEventListener('click', function (e) { if (e.target.dataset && e.target.dataset.clear) clearAll(); });
    side.addEventListener('toggle', function (e) { var d = e.target; if (d.dataset && d.dataset.fs) openF[d.dataset.fs] = d.open; }, true);
  }
  $('chips').addEventListener('click', function (e) {
    var b = e.target.closest('button'); if (!b) return;
    if (b.dataset.clear) { clearAll(); return; }
    delete st.f[b.dataset.f][b.dataset.v]; st.page = 60; savePrefs(); render();
  });
  var ign = $('ign'); ign.checked = st.ign;
  ign.addEventListener('change', function () { st.ign = ign.checked; st.page = 60; savePrefs(); render(); });
  var stg = $('sidetoggle'); if (stg) stg.addEventListener('click', function () { side.classList.toggle('open'); });
  document.addEventListener('keydown', function (e) {
    if (e.key === '/' && !/INPUT|SELECT|TEXTAREA/.test(e.target.tagName) && !S.classList.contains('open')) { e.preventDefault(); $('q').focus(); }
  });
'''
    s=s[:i]+NEWG+s[j:]

    # --- H: theme colours for the canvas
    one("c.clearRect(0, 0, w, h); c.fillStyle = '#2a3440'; c.fillRect(0, h / 2, w, 1);","c.clearRect(0, 0, w, h); c.fillStyle = tc('--wave0', '#2a3440'); c.fillRect(0, h / 2, w, 1);")
    one("c.fillStyle = '#f0c454';\n    var step","c.fillStyle = tc('--wave', '#f0c454');\n    var step")
    one("c.fillStyle = 'rgba(8,11,16,.65)'; c.fillRect(0, 0, xa, h); c.fillRect(xb, 0, w - xb, h);\n    c.fillStyle = '#e9c46a';","c.fillStyle = tc('--dim', 'rgba(8,11,16,.65)'); c.fillRect(0, 0, xa, h); c.fillRect(xb, 0, w - xb, h);\n    c.fillStyle = tc('--acc', '#e9c46a');")
    one("  function drawWave() { drawWave0(); drawCrop(); }","  function tc(n, d) { var v = ''; try { v = getComputedStyle(document.documentElement).getPropertyValue(n).trim(); } catch (e) {} return v || d; }\n  window.addEventListener('wfatheme', function () { drawWave(); });\n  function drawWave() { drawWave0(); drawCrop(); }")

    for bad in ("$('fcat')", "bindSel", "st.cat"):
        if bad in s:
            raise RuntimeError("left over: " + bad)
    open(P, "w", encoding="utf-8", newline="\n").write(s)
    rep.ok("app.js 1.4: %d bytes, sha256 %s" % (len(s.encode()), hashlib.sha256(s.encode()).hexdigest()))
    page = open("ci/inbox/index_14.html", encoding="utf-8").read()
    open("tools/dub-studio/index.html", "w", encoding="utf-8", newline="\n").write(page)
    rep.ok("index.html 1.4: %d bytes, sha256 %s" % (len(page.encode()), hashlib.sha256(page.encode()).hexdigest()))
    return [P, "tools/dub-studio/index.html"]
