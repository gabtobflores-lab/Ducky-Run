# Crops the rendered event scenes (tools/evcards/render.js) to the share card's 9:16 at 1080x1920, saves them as WebP here, and embeds them in mirror.html
import sys, os, base64, json, re
from PIL import Image
src = sys.argv[1] if len(sys.argv) > 1 else None; here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(os.path.dirname(here))
TOP = {'shrink': 60, 'duck': 110, 'golden': 60, 'halo': 70, 'blossom': 90, 'firefly': 100, 'bhole': 10, 'crown': 100, 'eclipse': 20, 'inferno': 40, 'skybound': 70, 'autumn': 90, 'storm': 40, 'aurora': 40, 'meteor': 40, 'prism': 40, 'light': 0}  # where each crop starts (CSS px of the 390x844 frame)
Q = int(os.environ.get('Q', 80))
if src:
    for f in sorted(os.listdir(src)):
        if not f.endswith('.png'): continue
        k = f[:-4]; im = Image.open(os.path.join(src, f)).convert('RGB'); s = im.width / 390
        h = round(im.width * 16 / 9); y0 = min(im.height - h, round(TOP.get(k, 60) * s))
        im.crop((0, y0, im.width, y0 + h)).resize((1080, 1920), Image.LANCZOS).save(os.path.join(here, k + '.webp'), 'WEBP', quality=Q, method=6)
out = {f[:-5]: 'data:image/webp;base64,' + base64.b64encode(open(os.path.join(here, f), 'rb').read()).decode() for f in sorted(os.listdir(here)) if f.endswith('.webp')}
mp = os.path.join(root, 'mirror.html'); s = open(mp).read()
s2 = re.sub(r'/\*EVHERO\*/.*?/\*EVHERO END\*/', lambda m: '/*EVHERO*/window.EVHERO = ' + json.dumps(out, separators=(',', ':')).replace('"', "'") + ';/*EVHERO END*/', s, count=1, flags=re.S)
open(mp, 'w').write(s2)
print({k: len(v) * 3 // 4 // 1024 for k, v in out.items()}, 'KB total', sum(len(v) * 3 // 4 for v in out.values()) // 1024)
