# python3 tools/blocks/pack.py out : the rendered blocks into mirror.html (/*BLKART*/), as small WebP pictures
import sys, io, base64, re, os
from PIL import Image
out = sys.argv[1]; src = os.path.join(os.path.dirname(__file__), '../../mirror.html'); s = open(src, encoding='utf8').read(); D = {}; tot = 0
def enc(im, q):
    global tot; b = io.BytesIO(); im.save(b, 'WEBP', quality=q, alpha_quality=92, method=6); tot += len(b.getvalue()); return base64.b64encode(b.getvalue()).decode()
for n in ['cloud0', 'cloud1', 'alien0', 'alien1', 'light', 'candy', 'gift0', 'gift1', 'gift2', 'gift3', 'snow0', 'snow1', 'elec']:
    im = Image.open(f'{out}/{n}.png').convert('RGBA'); D[n] = enc(im.crop((0, 0, im.width, im.height // 2)) if n.startswith('snow') else im, 86 if n[:4] in ('gift', 'cand') else 84)
P = [[Image.open(f'{out}/puff{v}{e}.png').convert('RGBA') for e in range(4)] for v in range(2)]; w, h = P[0][0].size; sh = Image.new('RGBA', (w * 4, h * 2))
for v in range(2):
    for e in range(4): sh.paste(P[v][e], (e * w, v * h))
D['puff'] = enc(sh, 80)
js = '/*BLKART*/const BLKDATA = {' + ','.join(f"{k}:'{v}'" for k, v in D.items()) + '};/*END BLKART*/'
assert s.count('/*BLKART*/') == 1; s = re.sub(r'/\*BLKART\*/.*?/\*END BLKART\*/', lambda m: js, s, flags=re.S); open(src, 'w', encoding='utf8').write(s); print(len(D), 'pictures,', tot // 1024, 'KB')
