"""Prepare and test a branch of another repo of the owner with the CI's Lua.

(3 Dec: Persian mode of Bag Notebook. The font and Shape.lua come from THIS repo, and the
tests need a Lua that the owner's machine does not have.)

args: repo ('pvwvuow/...'), branch (must exist),
      shape: target path for Shape.lua (made from addon/WoWFA/Shape.lua with the ns header),
      copy: [{from, to, optional}], delete: [paths],
      replace: [{path, old, new, count}] (a replacement whose new text is already there is skipped),
      run: [[cmd ...]] (only 'sh ...' or 'lua5.1 ...'), push: bool, message.
Nothing is pushed unless every command passed. Never touches .github/. Uses BOT_TOKEN.
"""
import hashlib
import os
import pathlib
import shutil
import subprocess
import tempfile

ROOT = pathlib.Path(__file__).resolve().parents[3]
NL = chr(10)


def _run(cmd, cwd=None, timeout=300):
    p = subprocess.run(cmd, cwd=cwd, text=True, capture_output=True, timeout=timeout)
    return p.returncode, p.stdout or '', p.stderr or ''


def _bad(path):
    return path.startswith('.github') or '..' in path or path.startswith('/')


def _read(p):
    with open(p, encoding='utf-8', newline='') as f:
        return f.read()


def _write(p, s):
    with open(p, 'w', encoding='utf-8', newline='') as f:
        f.write(s)


def run(args, rep):
    repo = str(args.get('repo', '')).strip()
    branch = str(args.get('branch', '')).strip()
    rep.h('Lua tests of %s (%s)' % (repo, branch))
    if not repo.startswith('pvwvuow/') or not branch:
        rep.fail('repo must be pvwvuow/* and the branch given')
        return []
    tok = os.environ.get('BOT_TOKEN', '')
    work = pathlib.Path(tempfile.mkdtemp())
    if tok:
        url = 'https://x-access-token:%s@github.com/%s.git' % (tok, repo)
    else:
        url = 'https://github.com/%s.git' % repo
    c, o, e = _run(['git', 'clone', '--depth', '1', '--branch', branch, url, str(work)])
    if c:
        rep.fail('clone failed: ' + (e.replace(tok, '***') if tok else e)[:300])
        return []
    cwd = str(work)

    for item in args.get('copy') or []:
        src = ROOT / item['from']
        dst = work / item['to']
        if _bad(item['to']) or _bad(item['from']):
            rep.fail('refused path ' + item['to'])
            return []
        if not src.is_file():
            if item.get('optional'):
                rep.add('- not here (optional): ' + item['from'])
                continue
            rep.fail('missing source ' + item['from'])
            return []
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(str(src), str(dst))
        rep.add('- copied %s (%d bytes, sha256 %s)' % (item['to'], dst.stat().st_size, hashlib.sha256(dst.read_bytes()).hexdigest()[:12]))

    for rel in args.get('delete') or []:
        if _bad(rel):
            rep.fail('refused path ' + rel)
            return []
        if (work / rel).is_file():
            (work / rel).unlink()
            rep.add('- deleted ' + rel)

    sp = args.get('shape')
    if sp:
        if _bad(sp):
            rep.fail('refused path ' + sp)
            return []
        body = _read(ROOT / 'addon/WoWFA/Shape.lua').rstrip()
        tail = 'WoWFA_Shape = M' + NL + 'return M'
        if not body.endswith(tail):
            rep.fail('Shape.lua does not end the way this job expects')
            return []
        head = 'local _, ns = ...' + NL + "if type(ns) ~= 'table' then" + NL + '    ns = _G.BagNotebook' + NL + 'end' + NL
        _write(work / sp, head + body[:-len(tail)] + 'ns.Shape = M' + NL)
        rep.add('- wrote %s from addon/WoWFA/Shape.lua' % sp)

    for r in args.get('replace') or []:
        path = r['path']
        if _bad(path):
            rep.fail('refused path ' + path)
            return []
        f = work / path
        if not f.is_file():
            rep.fail('no such file ' + path)
            return []
        s = _read(f)
        if r['new'] in s:
            rep.add('- already applied in ' + path)
            continue
        n = s.count(r['old'])
        want = int(r.get('count', 1))
        if n != want:
            rep.fail('%s: %d matches, wanted %d - nothing pushed' % (path, n, want))
            return []
        _write(f, s.replace(r['old'], r['new']))
        rep.add('- replaced in ' + path)

    all_ok = True
    for cmd in args.get('run') or []:
        cmd = [str(x) for x in cmd]
        if not cmd or cmd[0] not in ('sh', 'lua5.1') or any(_bad(x) for x in cmd[1:]):
            rep.fail('refused command ' + ' '.join(cmd))
            return []
        c, o, e = _run(cmd, cwd=cwd)
        rep.h(' '.join(cmd))
        for ln in (o + e).splitlines()[:400]:
            if ln.startswith('FAIL'):
                rep.fail(ln)
            else:
                rep.add('- ' + ln)
        if c:
            rep.fail('exit code %d' % c)
            all_ok = False

    if args.get('push') and all_ok:
        _run(['git', 'config', 'user.name', 'wowfarsi-bot'], cwd=cwd)
        _run(['git', 'config', 'user.email', 'bot@wowfarsi.ir'], cwd=cwd)
        _run(['git', 'add', '-A'], cwd=cwd)
        c, o, e = _run(['git', 'status', '--porcelain'], cwd=cwd)
        if not o.strip():
            rep.ok('nothing to commit')
        else:
            c, o, e = _run(['git', 'commit', '-m', args.get('message') or 'update'], cwd=cwd)
            if c:
                rep.fail('commit failed: ' + (o + e)[:300])
                return []
            c, o, e = _run(['git', 'push', 'origin', 'HEAD:' + branch], cwd=cwd)
            if c:
                rep.fail('push failed: ' + (e.replace(tok, '***') if tok else e)[:300])
            else:
                rep.ok('pushed to %s %s' % (repo, branch))
    elif args.get('push'):
        rep.fail('tests failed: nothing pushed')
    return []
