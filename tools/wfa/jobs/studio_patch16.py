"""Studio 1.6 (owner 9 Dec): delete a take that went wrong (row button + drawer button): the file goes from fa/<group>/
(and a <group>__<line> copy), the line counts as not recorded again. A folder scan also drops "recorded" marks whose file
is gone (only when the scan found at least one take, so a wrong folder never wipes the marks). Exact anchors, each once.
Then a report: the Dwarf player packs on the shipped database after the 1.6 sex split, and the owner's 117 Dwarf takes."""
import hashlib
import json
import subprocess

P = "tools/dub-studio/app.js"
H = "tools/dub-studio/index.html"
APP = [
    ('<button class="ic rc" data-act="rec"',
     r'''<button class="ic del" data-act="del" title="' + DELT + '">\u2715</button><button class="ic rc" data-act="rec"'''),
    (r"""    if (act === 'play') playOrig(i);""",
     r"""    if (act === 'del') { delTake(i); return; }
    if (act === 'play') playOrig(i);"""),
    (r"""    oldTake = null; $('sold').classList.remove('on'); $('sedit').classList.remove('on');""",
     r"""    oldTake = null; $('sold').classList.remove('on'); $('sedit').classList.remove('on'); $('sdel').classList.toggle('on', !!done[L[i][0]]);"""),
    (r"""  function prepOld(i) {""",
     r"""  // 1.6 (the owner 9 Dec: a take recorded by mistake must go): delete the take of a line. The file goes from
  // fa/<group>/ and a download-style <group>__<line> copy in the folder; the line counts as not recorded again.
  // Without a folder only the mark goes (the browser cannot delete a downloaded file).
  var DELT = '\u062d\u0630\u0641 \u0636\u0628\u0637 \u0627\u06cc\u0646 \u062e\u0637', DELQ = '\u0636\u0628\u0637 \u0627\u06cc\u0646 \u062e\u0637 \u067e\u0627\u06a9 \u0634\u0648\u062f\u061f \u0641\u0627\u06cc\u0644\u0634 \u0627\u0632 \u067e\u0648\u0634\u0647 \u062d\u0630\u0641 \u0645\u06cc\u200c\u0634\u0648\u062f \u0648 \u062e\u0637 \u062f\u0648\u0628\u0627\u0631\u0647 \u0636\u0628\u0637\u200c\u0646\u0634\u062f\u0647 \u062d\u0633\u0627\u0628 \u0645\u06cc\u200c\u0634\u0648\u062f.';
  function rmIn(dir, name) { return dir.removeEntry(name).then(function () { return 1; }, function () { return 0; }); }
  function delTake(i) {
    var l = L[i], g = G[l[1]], exts = ['wav', 'ogg', 'mp3', 'webm'];
    if (!window.confirm(DELQ + '\n' + l[3])) return;
    var p = !(root && rootOk) ? Promise.resolve(-1) : faDir(false).then(function (fd) {
      return Promise.all([
        fd.getDirectoryHandle(safe(g[0])).then(function (d) { return Promise.all(exts.map(function (e) { return rmIn(d, l[3] + '.' + e); })); }, function () { return []; }),
        Promise.all(exts.map(function (e) { return rmIn(fd, safe(g[0]) + '__' + l[3] + '.' + e); }))
      ]).then(function (r) { var n = 0; r.forEach(function (a) { a.forEach(function (x) { n += x; }); }); return n; });
    }, function () { return 0; });
    p.then(function (n) {
      delete done[l[0]]; save('wfadub_done', done);
      var r = list.querySelector('.row[data-i="' + i + '"]'); if (r) { r.classList.remove('ok'); r.querySelector('.st').textContent = ''; }
      if (sline === i) { $('sgroup').innerHTML = esc(g[0]) + ' \u00b7 ' + CAT_FA[CATS[l[2]]]; prepOld(i); }
      progress(); summary(); packs(); facets();
      toast(n > 0 ? '\u0636\u0628\u0637 \u067e\u0627\u06a9 \u0634\u062f: ' + l[3] : n === 0 ? '\u0641\u0627\u06cc\u0644\u06cc \u062f\u0631 \u067e\u0648\u0634\u0647 \u067e\u06cc\u062f\u0627 \u0646\u0634\u062f\u061b \u0641\u0642\u0637 \u0639\u0644\u0627\u0645\u062a \u0636\u0628\u0637 \u0628\u0631\u062f\u0627\u0634\u062a\u0647 \u0634\u062f' : '\u067e\u0648\u0634\u0647 \u0627\u0646\u062a\u062e\u0627\u0628 \u0646\u0634\u062f\u0647: \u0639\u0644\u0627\u0645\u062a \u0636\u0628\u0637 \u0628\u0631\u062f\u0627\u0634\u062a\u0647 \u0634\u062f\u060c \u0641\u0627\u06cc\u0644 \u062f\u0627\u0646\u0644\u0648\u062f\u0634\u062f\u0647 \u0631\u0627 \u062e\u0648\u062f\u062a \u067e\u0627\u06a9 \u06a9\u0646');
    });
  }
  function prepOld(i) {"""),
    (r"""    var res = { found: 0, miss: 0, err: '' };""",
     r"""    var res = { found: 0, miss: 0, gone: 0, err: '' }, seenF = {};"""),
    (r"""      if (fid) done[fid] = 1; else if (a) a.forEach(function (x) { done[x] = 1; }); else { res.miss++; return; }""",
     r"""      if (fid) { done[fid] = 1; seenF[fid] = 1; } else if (a) a.forEach(function (x) { done[x] = 1; seenF[x] = 1; }); else { res.miss++; return; }"""),
    (r"""walk(root, '', 0).catch(function (e) { res.err = (e && e.message) || String(e); }).then(function () { scanRes = res;""",
     r"""walk(root, '', 0).catch(function (e) { res.err = (e && e.message) || String(e); }).then(function () { scanRes = res;
      // 1.6: the folder is the truth: a mark whose file is gone is dropped (never when nothing was found: wrong folder)
      if (!res.err && res.found) Object.keys(done).forEach(function (k) { if (!seenF[k]) { delete done[k]; res.gone++; } });"""),
    (r"""  function scanMsg() {""",
     r"""  function scanMsg() { var m0 = scanMsg0(); return m0 && scanRes && scanRes.gone ? m0 + '\u060c ' + fa(scanRes.gone) + ' \u0639\u0644\u0627\u0645\u062a \u0642\u062f\u06cc\u0645\u06cc \u06a9\u0647 \u0641\u0627\u06cc\u0644\u0634 \u062f\u0631 \u067e\u0648\u0634\u0647 \u0646\u0628\u0648\u062f \u0628\u0631\u062f\u0627\u0634\u062a\u0647 \u0634\u062f' : m0; }
  function scanMsg0() {"""),
    (r"""  $('sold').addEventListener('click', function () { if (oldTake) playPCM(oldTake.x, oldTake.sr); });""",
     r"""  $('sold').addEventListener('click', function () { if (oldTake) playPCM(oldTake.x, oldTake.sr); });
  $('sdel').addEventListener('click', function () { if (sline >= 0) delTake(sline); });"""),
]
HTML = [
    (r""".row.ok .mine{display:inline-block;color:var(--ok)}""",
     r""".row.ok .mine{display:inline-block;color:var(--ok)}.row .del{display:none}.row.ok .del{display:inline-block}.ic.del:hover{color:var(--bad)}"""),
    (r"""#sold,#sedit{display:none}#sold.on,#sedit.on{display:inline-block}""",
     r"""#sold,#sedit,#sdel{display:none}#sold.on,#sedit.on,#sdel.on{display:inline-block}"""),
    ('<button class="btn" id="sdl"',
     r'''<button class="btn" id="sdel">&#x2715; &#x62d;&#x630;&#x641; &#x636;&#x628;&#x637;</button><button class="btn" id="sdl"'''),
]
MINE = ['dwarfmale_err_2h_equipped04', 'dwarfmale_err_2h_skillnotfound03', 'dwarfmale_err_2h_skillnotfound04', 'dwarfmale_err_abilitycooldown01', 'dwarfmale_err_abilitycooldown02', 'dwarfmale_err_abilitycooldown03', 'dwarfmale_err_ammoonly02', 'dwarfmale_err_bagfull01', 'dwarfmale_err_cantcreatehere03', 'dwarfmale_err_cantdropsoulbounditem01', 'dwarfmale_err_cantdropsoulbounditem03', 'dwarfmale_err_cantequipever01', 'dwarfmale_err_cantequiplevel01', 'dwarfmale_err_cantequiplevel02', 'dwarfmale_err_cantequipskill03', 'dwarfmale_err_cantlearnspell01', 'dwarfmale_err_cantloot01', 'dwarfmale_err_canttradesoulbounditem01', 'dwarfmale_err_cantuseitem01', 'dwarfmale_err_chestinuse02', 'dwarfmale_err_genericnotarget01', 'dwarfmale_err_genericnotarget02', 'dwarfmale_err_genericnotarget04', 'dwarfmale_err_guildpermissions01', 'dwarfmale_err_guildpermissions04', 'dwarfmale_err_inventoryfull01', 'dwarfmale_err_inventoryfull02', 'dwarfmale_err_itemcooldown02', 'dwarfmale_err_itemcooldown04', 'dwarfmale_err_itemcooldown06', 'dwarfmale_err_itemlocked01', 'dwarfmale_err_itemmaxcount01', 'dwarfmale_err_loottoofar02', 'dwarfmale_err_loottoofar03', 'dwarfmale_err_loottoofar04', 'dwarfmale_err_mustequipitem02', 'dwarfmale_err_mustequipitem03', 'dwarfmale_err_noammo05', 'dwarfmale_err_noenergy01', 'dwarfmale_err_noenergy02', 'dwarfmale_err_nomana01', 'dwarfmale_err_nomana02', 'dwarfmale_err_nomana03', 'dwarfmale_err_norage01', 'dwarfmale_err_norage05', 'dwarfmale_err_notabag01', 'dwarfmale_err_notenoughmoney01', 'dwarfmale_err_notenoughmoney02', 'dwarfmale_err_notenoughmoney03', 'dwarfmale_err_notequippable01', 'dwarfmale_err_outofrange02', 'dwarfmale_err_outofrange04', 'dwarfmale_err_outofrange05', 'dwarfmale_err_partyfull03', 'dwarfmale_err_potioncooldown01', 'dwarfmale_err_proficiencyneeded01', 'dwarfmale_err_spellcooldown01', 'dwarfmale_err_spellcooldown02', 'dwarfmale_err_spellcooldown03', 'dwarfmalechicken01', 'dwarfmalechoochoo01', 'dwarfmalecongratulations01', 'dwarfmalecongratulations02', 'dwarfmalecongratulations03', 'dwarfmalecongratulations04', 'dwarfmalecongratulations05', 'dwarfmaleflee01', 'dwarfmaleflee02', 'dwarfmaleflee03', 'dwarfmaleflirt01', 'dwarfmaleflirt02', 'dwarfmaleflirt03', 'dwarfmaleflirt04', 'dwarfmaleflirt05', 'dwarfmaleflirt06', 'dwarfmalefollowme01', 'dwarfmalefollowme02', 'dwarfmalefollowme03', 'dwarfmalegoodbye01', 'dwarfmalegoodbye02', 'dwarfmalegoodbye03', 'dwarfmalehealme01', 'dwarfmalehealme02', 'dwarfmalehealme03', 'dwarfmalehello01', 'dwarfmalehello02', 'dwarfmalehello03', 'dwarfmalehello04', 'dwarfmalehelp01', 'dwarfmalehelp02', 'dwarfmaleincoming01', 'dwarfmaleincoming02', 'dwarfmaleno01', 'dwarfmaleno02', 'dwarfmaleno03', 'dwarfmaleno04', 'dwarfmaleopenfire01', 'dwarfmaleopenfire02', 'dwarfmaleoutofmana01', 'dwarfmaleoutofmana02', 'dwarfmalesigh01', 'dwarfmalethankyou01', 'dwarfmalethankyou02', 'dwarfmalethankyou03', 'dwarfmalethankyou04', 'dwarfmalewaithere01', 'dwarfmalewaithere02', 'dwarfmalewaithere03', 'dwarfmaleyawn01', 'dwarfmaleyes01', 'dwarfmaleyes02', 'dwarfmaleyes03', 'dwarfmaleyes04', 'dwarfmaleyourewelcome01', 'dwarfmaleyourewelcome02', 'dwarfmaleyourewelcome03', 'vo_pcdwarffemaleroar01']
JS = r"""
global.window = global;
require(process.cwd() + '/tools/dub-studio/voice_db.js');
require(process.cwd() + '/tools/dub-studio/loader.js');
const R = window.VO_RAW, D = window.WfaBuild.build(R.L, R.G), fv = new Set(R.FV || []);
const mine = JSON.parse(process.argv[1]);
const packs = [];
D.groups.forEach((g, gi) => {
  if (g[3] !== 'dwarf' || g[1] !== 'h') return;
  const ls = D.lines.filter(l => l[1] === gi);
  packs.push({name: g[0], sex: g[2] || '-', lines: ls.length, forever: ls.filter(l => fv.has(l[0])).length, female_lines: ls.filter(l => l[5] === 'f').length, male_lines: ls.filter(l => l[5] === 'm').length});
});
let wrong = 0; D.lines.forEach(l => { const g = D.groups[l[1]]; if (l[5] && l[5] !== g[2]) wrong++; });
const where = {};
mine.forEach(n => { const hit = D.lines.filter(l => l[3].toLowerCase() === n); where[n] = hit.map(l => D.groups[l[1]][0] + '/' + (D.groups[l[1]][2] || '-') + (fv.has(l[0]) ? '' : ' (not in Forever)')); });
console.log(JSON.stringify({packs, wrong, where, splits: (D.split || []).length}));
"""


def apply(path, ops, rep):
    s = open(path, encoding="utf-8").read()
    for old, new in ops:
        if s.count(old) != 1:
            raise RuntimeError("anchor found %d times: %s" % (s.count(old), old[:70]))
        s = s.replace(old, new)
    open(path, "w", encoding="utf-8", newline="\n").write(s)
    rep.ok("%s 1.6: %d bytes, sha256 %s" % (path, len(s.encode()), hashlib.sha256(s.encode()).hexdigest()))


def report(rep):
    rep.h("Dwarf player packs on the shipped database (after the 1.6 sex split)")
    r = subprocess.run(["node", "-e", JS, json.dumps(MINE)], capture_output=True, text=True)
    if r.returncode:
        rep.fail("loader failed: %s" % (r.stderr or r.stdout)[-1200:])
        return
    d = json.loads(r.stdout.strip().splitlines()[-1])
    rep.ok("%d groups split by sex; lines whose sex differs from their pack: %d" % (d["splits"], d["wrong"]))
    for p in d["packs"]:
        rep.add("- %s [%s]: %d lines (%d in Forever), male-named %d, female-named %d" % (p["name"], p["sex"], p["lines"], p["forever"], p["male_lines"], p["female_lines"]))
    rep.h("The owner's 117 Dwarf takes")
    miss = [n for n, w in d["where"].items() if not w]
    fem = [n for n, w in d["where"].items() if any("/f" in x for x in w)]
    rep.add("no line with that name: %d %s" % (len(miss), miss[:20]))
    rep.add("sit in a female pack: %s" % fem)
    multi = {n: w for n, w in d["where"].items() if len(w) > 1}
    rep.add("name in more than one pack: %s" % json.dumps(multi)[:1500])


def run(args, rep):
    s = open(P, encoding="utf-8").read()
    changed = []
    if "1.6 (the owner 9 Dec" in s:
        rep.ok("app.js already 1.6: nothing to patch")
    else:
        apply(P, APP, rep)
        apply(H, HTML, rep)
        changed = [P, H]
    report(rep)
    return changed
