# Crown's baked rocks (bake.js) into two sheets, embedded in mirror.html between /*CRROCK*/ marks: python3 tools/crown/pack.py framesdir
import sys, os, base64, json, re, glob
import numpy as np, cv2
from PIL import Image
src = sys.argv[1]; here = os.path.dirname(os.path.abspath(__file__)); mp = os.path.join(here, '../../mirror.html')
fr = lambda k: [Image.open(f).convert('RGBA') for f in sorted(glob.glob(os.path.join(src, k + '_*.png')))]
def sheet(S, cols): T = S[0].width; o = Image.new('RGBA', (cols * T, -(-len(S) // cols) * T)); [o.paste(a, (i % cols * T, i // cols * T)) for i, a in enumerate(S)]; return o
def bokeh(im, r):  # a rock close to the lens: its light spread over the aperture's disc
    a = np.asarray(im, np.float32) / 255; a[..., :3] = (a[..., :3] ** 2.2) * a[..., 3:]; k = np.zeros((2 * r + 1,) * 2, np.float32); cv2.circle(k, (r, r), r, 1, -1, cv2.LINE_AA); a = cv2.filter2D(a, -1, k / k.sum(), borderType=cv2.BORDER_CONSTANT); al = a[..., 3:]; a[..., :3] = np.maximum(0, a[..., :3] / np.maximum(al, 1e-3)) ** (1 / 2.2); return Image.fromarray(np.uint8(np.clip(a, 0, 1) * 255 + .5), 'RGBA')
sheet(fr('hero'), 6).save(os.path.join(here, 'hero.webp'), quality=80, method=6, alpha_quality=80)
for k in ('r0', 'r1', 'b0', 'b1', 'core'): sheet(fr(k), 6).save(os.path.join(here, k + '.webp'), quality=76, method=6, alpha_quality=80)
v = [Image.composite(a.convert('L'), Image.new('L', a.size), a.getchannel('A')).convert('RGB') for a in fr('vein')]; T = v[0].width; o = Image.new('RGB', (6 * T, 4 * T)); [o.paste(a, (i % 6 * T, i // 6 * T)) for i, a in enumerate(v)]; o.save(os.path.join(here, 'vein.webp'), quality=70, method=6)
def pad(im, p): o = Image.new('RGBA', (im.width + 2 * p,) * 2); o.paste(im, (p, p)); return o
sheet([bokeh(pad(fr('r0')[1], 30), 13), bokeh(pad(fr('r1')[14], 30), 13)], 2).save(os.path.join(here, 'near.webp'), quality=70, method=6, alpha_quality=70)
d = {k: 'data:image/webp;base64,' + base64.b64encode(open(os.path.join(here, k + '.webp'), 'rb').read()).decode() for k in ('hero', 'r0', 'r1', 'b0', 'b1', 'core', 'vein', 'near')}
s = open(mp).read(); s2, n = re.subn(r'/\*CRROCK\*/.*?/\*END CRROCK\*/', lambda m: '/*CRROCK*/' + json.dumps(d, separators=(',', ':')) + '/*END CRROCK*/', s, flags=re.S); assert n == 1; open(mp, 'w').write(s2)
print({k: len(v) * 3 // 4 // 1024 for k, v in d.items()}, 'KB')
