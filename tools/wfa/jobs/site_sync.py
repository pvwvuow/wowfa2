"""Site files from the private source pvwvuow/wow to the public pvwvuow/wowfarsiir (BOT_TOKEN), and an
end-to-end probe of the accounts database (wow docs/ACCOUNTS.md) before anything goes live.
Nothing in this repo changes.
args:
  probe: {url, key}       run first; on any failure nothing is edited or copied
  edits: [{file, old, new, count}]   applied to the file in wow main first (exact count)
  paths: ["account.html", ...]     copied from wow main to every repo of dst
  dst: ["wowfarsiir"]"""
import base64
import json
import os
import random
import string
import urllib.error
import urllib.request

OWNER = "pvwvuow"
SRC = "wow"


def gh(method, path, body=None):
    req = urllib.request.Request("https://api.github.com" + path, method=method,
                                 data=json.dumps(body).encode() if body is not None else None,
                                 headers={"Authorization": "Bearer " + os.environ.get("BOT_TOKEN", ""),
                                          "Accept": "application/vnd.github+json", "User-Agent": "wowfa2-ci"})
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            return r.status, json.loads(r.read().decode() or "{}")
    except urllib.error.HTTPError as e:
        return e.code, {}


def get_file(repo, path):
    st, cur = gh("GET", "/repos/%s/%s/contents/%s?ref=main" % (OWNER, repo, path))
    if st != 200 or not isinstance(cur, dict) or "content" not in cur:
        return st, None, None
    return st, base64.b64decode(cur["content"]), cur.get("sha")


def put_file(repo, path, data, msg):
    st, _, sha = get_file(repo, path)
    body = {"message": msg, "content": base64.b64encode(data).decode(), "branch": "main"}
    if sha:
        body["sha"] = sha
    st, res = gh("PUT", "/repos/%s/%s/contents/%s" % (OWNER, repo, path), body)
    return st, ((res.get("content") or {}).get("sha") if isinstance(res, dict) else None)


def sb(url, key, method, path, body=None, token=None, prefer=None):
    h = {"apikey": key, "Content-Type": "application/json", "User-Agent": "wowfa2-ci"}
    if token:
        h["Authorization"] = "Bearer " + token
    if prefer:
        h["Prefer"] = prefer
    req = urllib.request.Request(url + path, method=method, headers=h,
                                 data=json.dumps(body).encode() if body is not None else None)
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            t = r.read().decode()
            return r.status, (json.loads(t) if t else None)
    except urllib.error.HTTPError as e:
        t = e.read().decode(errors="replace")
        try:
            return e.code, json.loads(t)
        except ValueError:
            return e.code, t[:300]
    except Exception as e:  # noqa: BLE001
        return 0, type(e).__name__


def probe(p, rep):
    url, key = p["url"].rstrip("/"), p["key"]
    rep.h("probe: the accounts database")
    ok = True

    def check(name, cond, detail):
        nonlocal ok
        (rep.ok if cond else rep.fail)("%s: %s" % (name, detail))
        ok = ok and cond
        return cond

    st, s = sb(url, key, "GET", "/auth/v1/settings")
    check("auth settings", st == 200, "HTTP %s" % st)
    if st == 200:
        check("confirm email off", bool(s.get("mailer_autoconfirm")), "mailer_autoconfirm=%s" % s.get("mailer_autoconfirm"))
        check("email sign-up on", bool((s.get("external") or {}).get("email")) and not s.get("disable_signup"),
              "email=%s disable_signup=%s" % ((s.get("external") or {}).get("email"), s.get("disable_signup")))
    st, r = sb(url, key, "POST", "/rest/v1/rpc/wowfa_username_taken", {"name": "nobody_here"})
    check("sql: wowfa_username_taken", st == 200 and r is False, "HTTP %s %s" % (st, r))
    st, r = sb(url, key, "POST", "/rest/v1/rpc/wowfa_board", {})
    check("sql: wowfa_board", st == 200 and isinstance(r, list), "HTTP %s (%s rows)" % (st, len(r) if isinstance(r, list) else r))
    st, r = sb(url, key, "GET", "/rest/v1/reports?select=id&limit=1")
    check("anon can not read reports", st in (200, 401, 403) and not (isinstance(r, list) and r), "HTTP %s %s" % (st, r))
    if not ok:
        return False

    # a throwaway account, end to end, deleted again
    u = "ciprobe_" + "".join(random.choice(string.ascii_lowercase + string.digits) for _ in range(8))
    pw = "".join(random.choice(string.ascii_letters + string.digits) for _ in range(20)) + "!9a"
    st, d = sb(url, key, "POST", "/auth/v1/signup",
               {"email": u + "@users.wowfarsi.ir", "password": pw, "data": {"app": "wowfa", "username": u, "display_name": "CI probe"}})
    tok = isinstance(d, dict) and d.get("access_token")
    if not check("sign up gives a session", st == 200 and bool(tok), "HTTP %s %s" % (st, "" if tok else str(d)[:200])):
        return False
    uid = d["user"]["id"]
    st, r = sb(url, key, "GET", "/rest/v1/profiles?select=username,display_name,show_on_board&id=eq." + uid, token=tok)
    check("profile made by the trigger", st == 200 and isinstance(r, list) and r and r[0]["username"] == u, "HTTP %s %s" % (st, r))
    st, r = sb(url, key, "PATCH", "/rest/v1/profiles?id=eq." + uid, {"username": "hijack"}, token=tok)
    check("username can not be changed", st in (401, 403), "HTTP %s" % st)
    st, r = sb(url, key, "PATCH", "/rest/v1/profiles?id=eq." + uid, {"display_name": "CI probe 2"}, token=tok, prefer="return=representation")
    check("display name can be changed", st == 200 and isinstance(r, list) and r and r[0]["display_name"] == "CI probe 2", "HTTP %s" % st)
    rid = "".join(random.choice("abcdefghijkmnpqrstuvwxyz23456789") for _ in range(10))
    st, r = sb(url, key, "POST", "/rest/v1/reports", {"id": rid, "kind": "bug", "summary": "ci probe", "build": "ci"}, token=tok, prefer="return=minimal")
    check("report row saved", st == 201, "HTTP %s %s" % (st, r))
    st, r = sb(url, key, "POST", "/rest/v1/reports", {"id": rid[::-1], "kind": "bug", "user_id": "00000000-0000-0000-0000-000000000000"}, token=tok)
    check("report for another user refused", st in (401, 403), "HTTP %s" % st)
    st, r = sb(url, key, "GET", "/rest/v1/reports?select=id,created_at", token=tok)
    check("own reports readable", st == 200 and isinstance(r, list) and any(x["id"] == rid for x in r), "HTTP %s %s" % (st, r))
    st, r = sb(url, key, "POST", "/rest/v1/rpc/wowfa_board", {})
    check("report on the board", st == 200 and any(x.get("rid") == rid for x in (r or [])), "HTTP %s" % st)
    st, r = sb(url, key, "POST", "/rest/v1/rpc/wowfa_username_taken", {"name": u.upper()})
    check("username taken", st == 200 and r is True, "HTTP %s %s" % (st, r))
    st, r = sb(url, key, "POST", "/rest/v1/rpc/wowfa_delete_me", {}, token=tok)
    check("account deleted again", st in (200, 204), "HTTP %s %s" % (st, r))
    st, r = sb(url, key, "POST", "/rest/v1/rpc/wowfa_username_taken", {"name": u})
    check("profile gone", st == 200 and r is False, "HTTP %s %s" % (st, r))
    return ok


def run(args, rep):
    if args.get("probe") and not probe(args["probe"], rep):
        rep.fail("probe failed: nothing edited or copied")
        return []
    for e in args.get("edits") or []:
        rep.h("edit %s" % e["file"])
        st, data, _ = get_file(SRC, e["file"])
        if data is None:
            rep.fail("%s: HTTP %s" % (e["file"], st))
            return []
        text = data.decode("utf-8")
        n = text.count(e["old"])
        if n != int(e.get("count", 1)):
            rep.fail("%s: found %d times, want %s" % (e["file"], n, e.get("count", 1)))
            return []
        text = text.replace(e["old"], e["new"])
        st, sha = put_file(SRC, e["file"], text.encode("utf-8"), "site: %s" % e.get("why", "edit " + e["file"]))
        (rep.ok if st in (200, 201) else rep.fail)("%s/%s: HTTP %s %s" % (SRC, e["file"], st, sha or ""))
        if st not in (200, 201):
            return []
    for repo in args.get("dst") or ["wowfarsiir"]:
        rep.h("copy to " + repo)
        for path in args.get("paths") or []:
            st, data, src_sha = get_file(SRC, path)
            if data is None:
                rep.fail("%s: read HTTP %s" % (path, st))
                continue
            st, sha = put_file(repo, path, data, "site: %s from wow" % path)
            good = st in (200, 201) and sha == src_sha
            (rep.ok if good else rep.fail)("%s: HTTP %s %s (wow %s)" % (path, st, sha or "", src_sha))
    return []
