# python3 tools/blocks/pack.py out [name ..] : the rendered blocks into mirror.html (/*BLKART*/), as small WebP pictures (with names: only those, the rest stay as they are)
import sys, io, base64, re, os
from PIL import Image
out = sys.argv[1]; src = os.path.join(os.path.dirname(__file__), '../../mirror.html'); s = open(src, encoding='utf8').read(); D = {}; tot = 0
def enc(im, q):
    global tot; b = io.BytesIO(); im.save(b, 'WEBP', quality=q, alpha_quality=92, method=6); tot += len(b.getvalue()); return base64.b64encode(b.getvalue()).decode()
if len(sys.argv) > 2:
    m = re.search(r'/\*BLKART\*/const BLKDATA = \{(.*?)\};/\*END BLKART\*/', s, re.S); D = dict(re.findall(r"(\w+):'([^']*)'", m.group(1)))
    for n in sys.argv[2:]: D[n] = enc(Image.open(f'{out}/{n}.png').convert('RGBA'), 88)
    s = s[:m.start()] + '/*BLKART*/const BLKDATA = {' + ','.join(f"{k}:'{v}'" for k, v in D.items()) + '};/*END BLKART*/' + s[m.end():]; open(src, 'w', encoding='utf8').write(s); print(', '.join(sys.argv[2:]), tot // 1024, 'KB'); sys.exit()
for n in ['cloud0', 'cloud1', 'alien0', 'alien1', 'light', 'candy', 'gift0', 'gift1', 'gift2', 'gift3', 'snow0', 'snow1', 'elec', 'titan']:
    im = Image.open(f'{out}/{n}.png').convert('RGBA'); D[n] = enc(im.crop((0, 0, im.width, im.height // 2)) if n.startswith('snow') else im, 86 if n[:4] in ('gift', 'cand') else 84)
P = [[Image.open(f'{out}/puff{v}{e}.png').convert('RGBA') for e in range(4)] for v in range(2)]; w, h = P[0][0].size; sh = Image.new('RGBA', (w * 4, h * 2))
for v in range(2):
    for e in range(4): sh.paste(P[v][e], (e * w, v * h))
D['puff'] = enc(sh, 80)
M = [Image.open(f'{out}/mol{i:02d}.png').convert('RGBA') for i in range(20)]; w = M[0].width; sh = Image.new('RGBA', (w * 5, w * 4)); [sh.paste(m, (i % 5 * w, i // 5 * w)) for i, m in enumerate(M)]; D['mol'] = enc(sh, 82) # the molten burst, twenty moments
M = [Image.open(f'{out}/lmp{v}{e}.png').convert('RGBA') for e in range(2) for v in range(4)]; w = M[0].width; sh = Image.new('RGBA', (w * 4, w * 2)); [sh.paste(m, (i % 4 * w, i // 4 * w)) for i, m in enumerate(M)]; D['lump'] = enc(sh, 86)
js = '/*BLKART*/const BLKDATA = {' + ','.join(f"{k}:'{v}'" for k, v in D.items()) + '};/*END BLKART*/'
assert s.count('/*BLKART*/') == 1; s = re.sub(r'/\*BLKART\*/.*?/\*END BLKART\*/', lambda m: js, s, flags=re.S); open(src, 'w', encoding='utf8').write(s); print(len(D), 'pictures,', tot // 1024, 'KB')
