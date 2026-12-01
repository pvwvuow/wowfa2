"""Build the static, crawlable Forever dungeon pages with pvwvuow/wow tools/build_forever_pages.py
(build_dungeons only) and, when args.push is true, publish them to the public site repo
pvwvuow/wowfarsiir (dungeon/, sitemap.xml, one link on the home page) and keep pvwvuow/wow in sync.
args: push (bool, default false = dry run: build and report only), home_link (bool, default true).
Nothing is committed to this repo."""
import datetime
import glob
import os
import re
import shutil
import subprocess
import tempfile

OWNER = "pvwvuow"
SITE = "https://wowfarsi.ir"
HOME_ANCHOR = '<a href="professions.html" class="btn btn-stone btn-sm">'
HOME_LINK = ('<a href="dungeon/index.html" class="btn btn-stone btn-sm">'
             '\u062f\u0627\u0646\u062c\u0646\u200c\u0647\u0627 \u0648 \u0631\u06cc\u06cc\u062f\u0647\u0627</a>\n    ')

BUILD = """
import sys, json
sys.path.insert(0, 'tools')
import build_forever_pages as b
shell = b.shell_for(b.bn.load_shell())
lm = b.jload(b.LASTMOD, {}) or {}
b.build_dungeons(shell, lm)
b.bn.write_if_changed(b.LASTMOD, (json.dumps(lm, sort_keys=True, separators=(',', ':')) + '\\n').encode('utf-8'))
"""


def _mask(s, token):
    return (s or "").replace(token, "***") if token else (s or "")


def _run(cmd, token, cwd=None, env=None, check=True):
    r = subprocess.run(cmd, cwd=cwd, env=env, text=True, capture_output=True)
    out = _mask((r.stdout or "") + (r.stderr or ""), token).strip()
    if check and r.returncode:
        raise RuntimeError("%s failed: %s" % (" ".join(c for c in cmd[:3]), out[-600:]))
    return out


def _clone(repo, dest, token):
    url = "https://x-access-token:%s@github.com/%s/%s.git" % (token, OWNER, repo)
    _run(["git", "clone", "-q", "--depth", "1", url, dest], token)


def _commit_push(repo_dir, msg, token):
    _run(["git", "add", "-A"], token, cwd=repo_dir)
    if not _run(["git", "status", "--porcelain"], token, cwd=repo_dir):
        return "nothing to commit"
    _run(["git", "-c", "user.name=wowfa-bot", "-c", "user.email=action@github.com",
          "commit", "-q", "-m", msg], token, cwd=repo_dir)
    last = ""
    for _ in range(3):
        r = subprocess.run(["git", "push", "-q", "origin", "HEAD:main"], cwd=repo_dir, text=True, capture_output=True)
        if r.returncode == 0:
            return _run(["git", "rev-parse", "--short", "HEAD"], token, cwd=repo_dir)
        last = _mask(r.stderr, token)
        subprocess.run(["git", "pull", "--rebase", "-q", "origin", "main"], cwd=repo_dir, capture_output=True)
    raise RuntimeError("push failed: " + last[-400:])


def _patch_home(path):
    s = open(path, encoding="utf-8").read()
    if "dungeon/index.html" in s:
        return "home link already there"
    if s.count(HOME_ANCHOR) != 1:
        return "home link NOT added (anchor found %d times)" % s.count(HOME_ANCHOR)
    s = s.replace(HOME_ANCHOR, HOME_LINK + HOME_ANCHOR, 1)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(s)
    return "home link added"


def _patch_sitemap(path, files):
    s = open(path, encoding="utf-8").read()
    today = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d")
    add = []
    for fn in files:
        loc = "%s/dungeon/%s" % (SITE, fn)
        if "<loc>%s</loc>" % loc not in s:
            add.append("<url><loc>%s</loc><lastmod>%s</lastmod></url>\n" % (loc, today))
    if add:
        s = s.replace("</urlset>", "".join(add) + "</urlset>")
        with open(path, "w", encoding="utf-8", newline="\n") as f:
            f.write(s)
    return len(add)


OLD_T = '(f" | \u0633\u0637\u062d {lr[0]}-{lr[1]}" if len(lr) == 2 else "")'
NEW_T = ('(f" | \u0633\u0637\u062d {lr[0]}-{lr[1]}" if len(lr) == 2 and lr[0] != lr[1] '
         'else (f" | \u0633\u0637\u062d {lr[0]}" if len(lr) == 2 else ""))')


def _patch_builder(wow, rep):
    p = os.path.join(wow, "tools", "build_forever_pages.py")
    s = open(p, encoding="utf-8").read()
    if NEW_T in s:
        return
    if s.count(OLD_T) != 1:
        rep.add("title fix NOT applied (anchor found %d times)" % s.count(OLD_T))
        return
    with open(p, "w", encoding="utf-8", newline="\n") as f:
        f.write(s.replace(OLD_T, NEW_T, 1))
    rep.add("title fix applied (no more level 63-63)")


def run(args, rep):
    push = bool(args.get("push", False))
    home = bool(args.get("home_link", True))
    token = os.environ.get("BOT_TOKEN", "").strip()
    rep.h("Dungeon pages (%s)" % ("PUSH" if push else "dry run"))
    if not token:
        rep.fail("BOT_TOKEN is not set")
        return []
    tmp = tempfile.mkdtemp(prefix="sitepages-")
    env = dict(os.environ, GH_TOKEN=token, SITE_URL=SITE)
    try:
        wow = os.path.join(tmp, "wow")
        _clone("wow", wow, token)
        _patch_builder(wow, rep)
        out = _run(["python3", "-c", BUILD], token, cwd=wow, env=env)
        rep.add("builder said: " + out[-300:])
        files = sorted(os.path.basename(p) for p in glob.glob(os.path.join(wow, "dungeon", "*.html")))
        rep.add("%d files" % len(files))
        if not files or "index.html" not in files:
            rep.fail("no dungeon pages were built")
            return []
        bad = []
        for fn in files:
            t = open(os.path.join(wow, "dungeon", fn), encoding="utf-8").read()
            if "\ufffd" in t or "<h1>" not in t or "canonical" not in t:
                bad.append(fn)
        if bad:
            rep.fail("broken pages: %s" % ", ".join(bad))
            return []
        pick = "molten-core.html" if "molten-core.html" in files else [f for f in files if f != "index.html"][0]
        sample = open(os.path.join(wow, "dungeon", pick), encoding="utf-8").read()
        m = re.search(r"<title>(.*?)</title>", sample, re.S)
        h = re.search(r"<h1>(.*?)</h1>", sample, re.S)
        rep.add("sample %s title: %s | h1: %s" % (pick, m.group(1) if m else "?", h.group(1) if h else "?"))
        body = re.sub(r"<[^>]+>", " ", sample.split('<div class="fs-wrap">')[-1])
        rep.add("sample text: " + re.sub(r"\s+", " ", body)[:700])
        sizes = [os.path.getsize(os.path.join(wow, "dungeon", fn)) for fn in files]
        rep.add("page size min/max: %d / %d bytes" % (min(sizes), max(sizes)))
        perm = _run(["gh", "api", "repos/%s/wowfarsiir" % OWNER, "--jq", ".permissions.push"], token, env=env, check=False)
        rep.add("push permission on wowfarsiir: %s" % perm)
        if not push:
            rep.ok("dry run done, nothing pushed")
            return []
        if perm.strip() != "true":
            rep.fail("BOT_TOKEN cannot push to wowfarsiir (got %r)" % perm)
            return []
        # public site repo
        site = os.path.join(tmp, "site")
        _clone("wowfarsiir", site, token)
        shutil.rmtree(os.path.join(site, "dungeon"), ignore_errors=True)
        shutil.copytree(os.path.join(wow, "dungeon"), os.path.join(site, "dungeon"))
        n = _patch_sitemap(os.path.join(site, "sitemap.xml"), files)
        rep.add("sitemap: %d urls added" % n)
        if home:
            rep.add("public " + _patch_home(os.path.join(site, "index.html")))
        sha = _commit_push(site, "seo: static dungeon pages (%d) + sitemap + home link" % len(files), token)
        rep.ok("wowfarsiir: %s" % sha)
        # private source repo (same files; its sitemap is generated by build_news.py)
        if home:
            rep.add("private " + _patch_home(os.path.join(wow, "index.html")))
        sha = _commit_push(wow, "seo: static dungeon pages (%d) + home link" % len(files), token)
        rep.ok("wow: %s" % sha)
    except Exception as e:  # report, never raise: the PR body is the log
        rep.fail(_mask(str(e), token)[:700])
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    return []
