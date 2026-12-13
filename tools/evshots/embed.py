# Crops the rendered event scenes (tools/evshots/render.js) to the share card's 9:16, saves them as JPEGs here, and embeds them in mirror.html
import sys, os, io, base64, json, re
from PIL import Image
src = sys.argv[1]; here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(os.path.dirname(here))
TOP = {'duck': 150, 'golden': 70, 'halo': 90, 'blossom': 120, 'firefly': 120, 'bhole': 20, 'crown': 110, 'eclipse': 40, 'inferno': 50, 'skybound': 120, 'autumn': 110}  # where each crop starts (CSS px of the 390x844 frame)
out = {}
for f in sorted(os.listdir(src)):
    if not f.endswith('.png'): continue
    k = f[:-4]; im = Image.open(os.path.join(src, f)).convert('RGB'); s = im.width / 390
    h = round(im.width * 16 / 9); y0 = min(im.height - h, round(TOP.get(k, 60) * s))
    im = im.crop((0, y0, im.width, y0 + h)).resize((540, 960), Image.LANCZOS)
    p = os.path.join(here, k + '.jpg'); im.save(p, 'JPEG', quality=80, optimize=True, progressive=True)
for f in sorted(os.listdir(here)):
    if f.endswith('.jpg'): out[f[:-4]] = 'data:image/jpeg;base64,' + base64.b64encode(open(os.path.join(here, f), 'rb').read()).decode()
mp = os.path.join(root, 'mirror.html'); s = open(mp).read()
s2 = re.sub(r'/\*EVSHOT\*/.*?/\*EVSHOT END\*/', lambda m: '/*EVSHOT*/const EVSHOT = ' + json.dumps(out, separators=(',', ':')).replace('"', "'") + ';/*EVSHOT END*/', s, count=1, flags=re.S)
assert s2 != s or '/*EVSHOT*/' in s; open(mp, 'w').write(s2)
print({k: len(v) // 1024 for k, v in out.items()}, 'KB total', sum(len(v) for v in out.values()) // 1024)
