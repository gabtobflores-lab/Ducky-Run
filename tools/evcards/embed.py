# Crops the rendered event scenes (tools/evcards/render.js) to the share card's 9:16 at 1080x1920, saves them as WebP here, and embeds them in mirror.html
import sys, os, base64, json, re
from PIL import Image
src = sys.argv[1] if len(sys.argv) > 1 else None; here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(os.path.dirname(here))
TOP = {'shrink': 60, 'duck': 0, 'duck_event': 150, 'golden': 151, 'halo': 70, 'blossom': 90, 'firefly': 100, 'bhole': 10, 'crown': 0, 'eclipse': 20, 'inferno': 40, 'skybound': 8, 'autumn': 90, 'storm': 0, 'aurora': 40, 'meteor': 40, 'prism': 40, 'light': 0, 'christmas': 0}  # where each crop starts (CSS px of the 390x844 frame)
GRADE = {'storm': (1.6, (.84, .92, 1.0))}  # a still's grade: gamma, tint (the storm darker, so its lightning is what lights the card)
Q = int(os.environ.get('Q', 80))
if src:
    for f in sorted(os.listdir(src)):
        if not f.endswith('.png'): continue
        k = f[:-4]; im = Image.open(os.path.join(src, f)).convert('RGB'); s = im.width / 390  # (duck.png comes from duck_render.js, already 9:16)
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
FOC = {'aurora': .3, 'autumn': .4, 'bhole': .25, 'blossom': .72, 'crown': .45, 'duck': .5, 'eclipse': .2, 'firefly': .7, 'golden': .7, 'halo': .62, 'inferno': .35, 'light': .4, 'meteor': .35, 'prism': .3, 'shrink': .5, 'skybound': .35, 'storm': .4}
import io
th = {}
for f in sorted(os.listdir(here)):
    if not f.endswith('.webp') or '_' in f: continue
    k = f[:-5]; im = Image.open(os.path.join(here, f)).convert('RGB'); w = im.width; y = min(im.height - w, max(0, round(FOC.get(k, .5) * im.height - w / 2)))
    b = io.BytesIO(); im.crop((0, y, w, y + w)).resize((72, 72), Image.LANCZOS).save(b, 'WEBP', quality=72, method=6); th[k] = 'data:image/webp;base64,' + base64.b64encode(b.getvalue()).decode()
s2 = re.sub(r'/\*EVTHUMB\*/.*?/\*EVTHUMB END\*/', lambda m: '/*EVTHUMB*/window.EVTHUMB = ' + json.dumps(th, separators=(',', ':')).replace('"', "'") + ';/*EVTHUMB END*/', s2, count=1, flags=re.S)
open(mp, 'w').write(s2)
print({k: len(v) * 3 // 4 // 1024 for k, v in out.items()}, 'KB total', sum(len(v) * 3 // 4 for v in out.values()) // 1024)
