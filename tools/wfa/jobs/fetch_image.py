"""Turn one public picture of ours (the site's poster, a jsDelivr / raw.githubusercontent.com URL) into a game texture:
addon/WoWFA/Media/promo/<name>.tga (32-bit TGA, power-of-two sides).

args: url (https, host cdn.jsdelivr.net or raw.githubusercontent.com), name ([a-z0-9_]), size [w, h] (powers of two
up to 1024; the picture is stretched to it and shown at its real ratio by the panel), max_bytes (3000000).
Pillow is installed on the fly when the runner has none.
"""
import io
import pathlib
import re
import subprocess
import sys
import urllib.parse
import urllib.request

_P = pathlib.Path(__file__).resolve().parents
ROOT = _P[3] if len(_P) > 3 else pathlib.Path.cwd()
DIR = 'addon/WoWFA/Media/promo/'
HOSTS = ('cdn.jsdelivr.net', 'raw.githubusercontent.com')


def _pow2(n):
    return isinstance(n, int) and 1 <= n <= 1024 and (n & (n - 1)) == 0


def _pil(rep):
    try:
        from PIL import Image  # noqa: WPS433
        return Image
    except ImportError:
        pass
    for extra in ([], ['--break-system-packages']):
        p = subprocess.run([sys.executable, '-m', 'pip', 'install', '--quiet', '--user', 'pillow'] + extra,
                           capture_output=True, text=True)
        rep.add('pip install pillow -> %d' % p.returncode)
        if p.returncode == 0:
            break
    try:
        import site
        sys.path.append(site.getusersitepackages())
        from PIL import Image  # noqa: WPS433
        return Image
    except ImportError:
        return None


def run(args, rep):
    url = str(args.get('url') or '')
    name = str(args.get('name') or '')
    size = args.get('size') or []
    limit = int(args.get('max_bytes', 3000000))
    rep.h('Fetch')
    host = urllib.parse.urlparse(url).hostname or ''
    if not url.startswith('https://') or host not in HOSTS:
        rep.fail('the url must be https on one of %s' % ', '.join(HOSTS))
        return []
    if not re.match(r'^[a-z0-9_]{1,40}$', name):
        rep.fail('bad name')
        return []
    if len(size) != 2 or not (_pow2(size[0]) and _pow2(size[1])):
        rep.fail('size must be two powers of two up to 1024')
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
    Image = _pil(rep)
    if Image is None:
        rep.fail('Pillow is not available')
        return []
    try:
        im = Image.open(io.BytesIO(body)).convert('RGBA')
    except Exception as e:  # noqa: BLE001
        rep.fail('not a picture: %s' % type(e).__name__)
        return []
    w0, h0 = im.size
    im = im.resize((int(size[0]), int(size[1])), Image.LANCZOS)
    out = ROOT / DIR / (name + '.tga')
    out.parent.mkdir(parents=True, exist_ok=True)
    im.save(str(out), 'TGA')
    rep.ok('%s written: source %dx%d -> %dx%d, %d bytes' % (DIR + name + '.tga', w0, h0, size[0], size[1], out.stat().st_size))
    return [DIR + name + '.tga']
