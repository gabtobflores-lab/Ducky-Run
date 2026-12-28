# Crops the rendered event scenes (tools/evcards/render.js) to the share card's 9:16 at 1080x1920, saves them as WebP here, and embeds them in mirror.html
import sys, os, base64, json, re
from PIL import Image
src = sys.argv[1] if len(sys.argv) > 1 else None; here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(os.path.dirname(here))
TOP = {'shrink': 60, 'duck': 0, 'golden': 151, 'halo': 70, 'blossom': 90, 'firefly': 100, 'bhole': 10, 'crown': 0, 'eclipse': 20, 'supernova': 90, 'skybound': 8, 'autumn': 90, 'storm': 0, 'aurora': 6, 'meteor': 40, 'prism': 40, 'light': 0, 'christmas': 0, 'aqua': 96, 'doomsday': 22, 'dream': 96}  # where each crop starts (CSS px of the 390x844 frame; the Supernova's is 424 wide, so that all of its cloud fits)
GRADE = {'storm': (1.6, (.84, .92, 1.0))}  # a still's grade: gamma, tint (the storm darker, so its lightning is what lights the card)
Q = int(os.environ.get('Q', 80))
if src:
    for f in sorted(os.listdir(src)):
        if not f.endswith('.png'): continue
        k = f[:-4]; im = Image.open(os.path.join(src, f)).convert('RGB'); s = im.width / (424 if k == 'supernova' else 390)  # (duck.png is made by duck_wave.py, already 9:16)
        h = round(im.width * 16 / 9); y0 = min(im.height - h, round(TOP.get(k, 60) * s))
        im = im.crop((0, y0, im.width, y0 + h)).resize((1080, 1920), Image.LANCZOS)
        if k in GRADE:
            import numpy as np
            (gm, tint), v = GRADE[k], np.asarray(im, float) / 255; x = np.clip((v.max(2, keepdims=True) - .72) / .22, 0, 1); x = x * x * (3 - 2 * x)  # the brightest tones kept as they are, white
            im = Image.fromarray(np.uint8(np.clip(v ** gm * np.array(tint) * (1 - x) + np.maximum(v, .9 * v.max(2, keepdims=True)) * x, 0, 1) * 255 + .5))
        im.save(os.path.join(here, k + '.webp'), 'WEBP', quality=Q, method=6)
out = {f[:-5]: 'data:image/webp;base64,' + base64.b64encode(open(os.path.join(here, f), 'rb').read()).decode() for f in sorted(os.listdir(here)) if f.endswith('.webp')}
mp = os.path.join(root, 'mirror.html'); s = open(mp).read()
s2 = re.sub(r'/\*EVHERO\*/.*?/\*EVHERO END\*/', lambda m: '/*EVHERO*/window.EVHERO = ' + json.dumps(out, separators=(',', ':')).replace('"', "'") + ';/*EVHERO END*/', s, count=1, flags=re.S)
# the event picker's chips: a small square of each scene round its subject, so the share screen never decodes the full heroes just for a dot
FOC = {'aqua': .42, 'dream': .5, 'doomsday': .4, 'aurora': .3, 'autumn': .4, 'bhole': .25, 'blossom': .72, 'crown': .45, 'duck': .56, 'eclipse': .2, 'firefly': .7, 'golden': .7, 'halo': .62, 'supernova': .44, 'light': .4, 'meteor': .35, 'prism': .3, 'shrink': .5, 'skybound': .35, 'storm': .4}
import io
BOX = {'aqua': (.5, .42, 1.2), 'dream': (.70, .36, 1.6), 'doomsday': (.5, .44, 1.35), 'aurora': (.55, .42, 1.2), 'autumn': (.52, .44, 1.15), 'bhole': (.62, .36, 1.25), 'blossom': (.5, .74, 1.25), 'christmas': (.36, .66, 1.5), 'crown': (.56, .42, 1.15), 'duck': (.32, .52, 1.35), 'eclipse': (.62, .2, 1.9), 'firefly': (.6, .72, 1.3), 'golden': (.5, .72, 1.1), 'halo': (.52, .62, 1.15), 'light': (.62, .52, 1.25), 'meteor': (.36, .36, 1.35), 'prism': (.36, .2, 1.25), 'shrink': (.56, .86, 2.9), 'skybound': (.66, .48, 1.35), 'storm': (.68, .5, 1.3), 'supernova': (.5, .32, 1.05)}  # closer in: centre x, y (parts of the picture) and zoom
th = {}
for f in sorted(os.listdir(here)):
    if not f.endswith('.webp') or '_' in f: continue
    k = f[:-5]; im = Image.open(os.path.join(here, f)).convert('RGB'); cx, cy, z = BOX.get(k, (.5, FOC.get(k, .5), 1)); w = round(im.width / z); x = min(im.width - w, max(0, round(cx * im.width - w / 2))); y = min(im.height - w, max(0, round(cy * im.height - w / 2)))
    b = io.BytesIO(); im.crop((x, y, x + w, y + w)).resize((96, 96), Image.LANCZOS).save(b, 'WEBP', quality=76, method=6); th[k] = 'data:image/webp;base64,' + base64.b64encode(b.getvalue()).decode()
s2 = re.sub(r'/\*EVTHUMB\*/.*?/\*EVTHUMB END\*/', lambda m: '/*EVTHUMB*/window.EVTHUMB = ' + json.dumps(th, separators=(',', ':')).replace('"', "'") + ';/*EVTHUMB END*/', s2, count=1, flags=re.S)
open(mp, 'w').write(s2)
print({k: len(v) * 3 // 4 // 1024 for k, v in out.items()}, 'KB total', sum(len(v) * 3 // 4 for v in out.values()) // 1024)
