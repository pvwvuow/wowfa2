"""Download a zip of game textures (a short-lived HTTPS relay URL) into addon/WoWFA/Media/promo/ and check its sha256.

Used for the screenshots of the 'our other add-ons' page of the settings panel (the owner, 3 Dec 2026):
binary files can not be pasted into a task file. Every file in the zip must be a plain
name.tga (letters, digits, underscore), an uncompressed or RLE true-colour TGA (24 or 32 bit) whose
width and height are powers of two up to 1024 (the game refuses other sizes). A wrong hash or a wrong
file writes nothing.

args: url (https), sha256, max_bytes (3000000)
"""
import hashlib
import io
import pathlib
import re
import urllib.request
import zipfile

_P = pathlib.Path(__file__).resolve().parents
ROOT = _P[3] if len(_P) > 3 else pathlib.Path.cwd()
DIR = 'addon/WoWFA/Media/promo/'
NAME = re.compile(r'^[a-z0-9_]{1,40}\.tga$')


def _pow2(n):
    return 1 <= n <= 1024 and (n & (n - 1)) == 0


def run(args, rep):
    url = str(args.get('url') or '')
    want = str(args.get('sha256') or '').lower()
    limit = int(args.get('max_bytes', 3000000))
    rep.h('Fetch')
    if not url.startswith('https://'):
        rep.fail('the url must be https')
        return []
    if len(want) != 64:
        rep.fail('sha256 missing')
        return []
    try:
        req = urllib.request.Request(url, headers={'User-Agent': 'wowfa2-ci'})
        with urllib.request.urlopen(req, timeout=90) as r:
            body = r.read(limit + 1)
    except Exception as e:  # noqa: BLE001 - the report must say why
        rep.fail('download failed: %s' % type(e).__name__)
        return []
    if len(body) > limit:
        rep.fail('file larger than %d bytes' % limit)
        return []
    got = hashlib.sha256(body).hexdigest()
    if got != want:
        rep.fail('sha256 differs: got %s, want %s' % (got[:12], want[:12]))
        return []
    try:
        zf = zipfile.ZipFile(io.BytesIO(body))
    except zipfile.BadZipFile:
        rep.fail('the file is not a zip')
        return []
    files = {}
    for info in zf.infolist():
        n = info.filename
        if not NAME.match(n):
            rep.fail('bad file name in the zip: %r' % n)
            return []
        data = zf.read(n)
        if len(data) < 18:
            rep.fail('%s is too small to be a TGA' % n)
            return []
        ctype, bits = data[2], data[16]
        w = data[12] | (data[13] << 8)
        h = data[14] | (data[15] << 8)
        if ctype not in (2, 10) or bits not in (24, 32) or not (_pow2(w) and _pow2(h)):
            rep.fail('%s is not a true-colour TGA with power-of-two sides (type %d, %d bit, %dx%d)' % (n, ctype, bits, w, h))
            return []
        files[n] = (data, w, h, bits)
    if not files:
        rep.fail('the zip is empty')
        return []
    out = []
    for n in sorted(files):
        data, w, h, bits = files[n]
        p = ROOT / DIR / n
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_bytes(data)
        out.append(DIR + n)
        rep.ok('%s written: %dx%d, %d bit, %d bytes' % (DIR + n, w, h, bits, len(data)))
    return out
