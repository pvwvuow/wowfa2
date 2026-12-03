"""Prepare and test a branch of another repo of the owner with the CI's Lua.

(3 Dec: Persian mode of Bag Notebook. The font comes from THIS repo, the tests need a Lua that
the owner's machine does not have, and the bot may read that repo but not write to it.)

args: repo ('pvwvuow/...'), branch (must exist),
      copy: [{from, to, optional}]   files of this repo put into the clone (not pushed anywhere),
      compare_shape: path of a Shape.lua in the clone that must be the same code as
                     addon/WoWFA/Shape.lua (comments, spaces, quote marks and the first and last
                     lines do not count),
      replace: [{path, old, new, count}] (a replacement whose new text is already there is skipped),
      run: [[cmd ...]] ('sh ...', 'lua5.1 ...' or 'python3 ci/release.py --dry'),
      collect: [{from, to}] files built in the clone (to must be under ci/builds/) handed back as changed paths,
      zip_to: path in THIS repo for a test zip of the addon (the TOC files, README, CHANGELOG,
              LICENSE and Fonts/): returned as the changed path, so the PR carries it.
Nothing is pushed to the other repo. Never touches .github/.
"""
import hashlib
import os
import pathlib
import re
import shutil
import subprocess
import tempfile
import zipfile

ROOT = pathlib.Path(__file__).resolve().parents[3]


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


def _norm(s):
    s = re.sub(r'--[^\n]*', '', s)
    s = s.replace('"', "'")
    return re.sub(r'\s+', '', s)


def _compare_shape(work, path, rep):
    a = _norm(_read(ROOT / 'addon/WoWFA/Shape.lua'))
    b = _norm(_read(work / path))
    tail = 'WoWFA_Shape=MreturnM'
    head = "local_,ns=...iftype(ns)~='table'thenns=_G.BagNotebookend"
    if not a.endswith(tail):
        rep.fail('the WoWFA Shape.lua ends differently than this job expects')
        return
    if not b.startswith(head) or not b.endswith('ns.Shape=M'):
        rep.fail('the copy of Shape.lua has another first or last line than expected')
        return
    a = a[:-len(tail)]
    b = b[len(head):-len('ns.Shape=M')]
    if a == b:
        rep.ok('Shape.lua is the same code as the WoWFA one (%d characters)' % len(a))
        return
    n = next((i for i in range(min(len(a), len(b))) if a[i] != b[i]), min(len(a), len(b)))
    rep.fail('Shape.lua differs at character %d: wowfa %r / copy %r' % (n, a[max(0, n - 30):n + 30], b[max(0, n - 30):n + 30]))


def _zip(work, dest, rep):
    meta_files = []
    for line in _read(work / 'BagNotebook.toc').splitlines():
        line = line.strip()
        if line and not line.startswith('#'):
            meta_files.append(line.replace(chr(92), '/'))
    extra = ['README.md', 'CHANGELOG.md', 'LICENSE', 'Fonts/WoWFAChat.ttf', 'Fonts/WoWFAChat-OFL.txt']
    out = ROOT / dest
    out.parent.mkdir(parents=True, exist_ok=True)
    n = 0
    with zipfile.ZipFile(str(out), 'w', zipfile.ZIP_DEFLATED) as z:
        for f in ['BagNotebook.toc'] + meta_files + extra:
            p = work / f
            if not p.is_file():
                if f in extra:
                    continue
                rep.fail('the TOC lists %s but it is not there' % f)
                return []
            z.write(str(p), 'BagNotebook/' + f)
            n += 1
    rep.ok('%s: %d files, %d bytes' % (dest, n, out.stat().st_size))
    return [dest]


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
        data = dst.read_bytes()
        rep.add('- copied %s (%d bytes, sha256 %s)' % (item['to'], len(data), hashlib.sha256(data).hexdigest()))

    if args.get('compare_shape'):
        _compare_shape(work, args['compare_shape'], rep)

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
            rep.fail('%s: %d matches, wanted %d' % (path, n, want))
            return []
        _write(f, s.replace(r['old'], r['new']))
        rep.add('- replaced in ' + path)

    all_ok = True
    for cmd in args.get('run') or []:
        cmd = [str(x) for x in cmd]
        allowed = cmd and (cmd[0] in ('sh', 'lua5.1') or cmd == ['python3', 'ci/release.py', '--dry'])
        if not allowed or any(_bad(x) for x in cmd[1:]):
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

    got = []
    if all_ok:
        for item in args.get('collect') or []:
            src = work / item['from']
            dst = item['to']
            if _bad(item['from']) or _bad(dst) or not dst.startswith('ci/builds/'):
                rep.fail('refused path ' + dst)
                return []
            if not src.is_file():
                rep.fail('nothing to collect at ' + item['from'])
                return []
            (ROOT / dst).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(str(src), str(ROOT / dst))
            rep.ok('%s: %d bytes' % (dst, (ROOT / dst).stat().st_size))
            got.append(dst)

    if args.get('zip_to') and all_ok:
        if _bad(args['zip_to']) or not args['zip_to'].startswith('ci/builds/'):
            rep.fail('zip_to must be under ci/builds/')
            return []
        return got + _zip(work, args['zip_to'], rep)
    return got
