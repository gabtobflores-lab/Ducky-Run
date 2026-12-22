# Crown's baked rocks (bake.js) into two sheets, embedded in mirror.html between /*CRROCK*/ marks: python3 tools/crown/pack.py framesdir
import sys, os, base64, json, re, glob
from PIL import Image
src = sys.argv[1]; here = os.path.dirname(os.path.abspath(__file__)); mp = os.path.join(here, '../../mirror.html')
fr = lambda k: [Image.open(f).convert('RGBA') for f in sorted(glob.glob(os.path.join(src, k + '_*.png')))]
def sheet(S, cols): T = S[0].width; o = Image.new('RGBA', (cols * T, -(-len(S) // cols) * T)); [o.paste(a, (i % cols * T, i // cols * T)) for i, a in enumerate(S)]; return o
for k in ('r0', 'r1', 'core'): sheet(fr(k), 6).save(os.path.join(here, k + '.webp'), quality=76, method=6, alpha_quality=80)
v = [Image.composite(a.convert('L'), Image.new('L', a.size), a.getchannel('A')).convert('RGB') for a in fr('vein')]; T = v[0].width; o = Image.new('RGB', (6 * T, 4 * T)); [o.paste(a, (i % 6 * T, i // 6 * T)) for i, a in enumerate(v)]; o.save(os.path.join(here, 'vein.webp'), quality=70, method=6)
d = {k: 'data:image/webp;base64,' + base64.b64encode(open(os.path.join(here, k + '.webp'), 'rb').read()).decode() for k in ('r0', 'r1', 'core', 'vein')}
s = open(mp).read(); s2, n = re.subn(r'/\*CRROCK\*/.*?/\*END CRROCK\*/', lambda m: '/*CRROCK*/' + json.dumps(d, separators=(',', ':')) + '/*END CRROCK*/', s, flags=re.S); assert n == 1; open(mp, 'w').write(s2)
print({k: len(v) * 3 // 4 // 1024 for k, v in d.items()}, 'KB')
