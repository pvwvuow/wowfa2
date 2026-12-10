"""Report only (owner 10 Dec, Dwarf male voice test): every line of the male Dwarf player packs in the shipped
voice_db (after the studio's sex split): file id, line name, group, category, in Forever. One JSON line per pack."""
import json
import subprocess

JS = r"""
global.window = global;
require(process.cwd() + '/tools/dub-studio/voice_db.js');
require(process.cwd() + '/tools/dub-studio/loader.js');
const R = window.VO_RAW, D = window.WfaBuild.build(R.L, R.G), fv = new Set(R.FV || []);
const out = {};
D.lines.forEach(l => {
  const g = D.groups[l[1]];
  if (g[1] !== 'h' || g[3] !== 'dwarf' || g[2] !== 'm') return;
  const k = g[0];
  (out[k] = out[k] || []).push([l[0], l[3], D.cats[l[2]], fv.has(l[0]) ? 1 : 0]);
});
console.log(JSON.stringify(out));
"""


def run(args, rep):
    r = subprocess.run(["node", "-e", JS], capture_output=True, text=True)
    if r.returncode:
        rep.fail("loader failed: %s" % (r.stderr or r.stdout)[-1200:])
        return []
    d = json.loads(r.stdout.strip().splitlines()[-1])
    rep.h("male Dwarf player packs")
    for k in sorted(d):
        rep.add("PACK %s %d" % (k, len(d[k])))
        rep.add("```")
        rep.add(json.dumps(d[k], separators=(",", ":")))
        rep.add("```")
    return []
