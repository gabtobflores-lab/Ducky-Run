# Crown's great fragment (keys.js) into mirror.html between /*CRKEY*/ marks: python3 tools/crown/keys.py framesdir
import sys, os, base64, json, re, io
import numpy as np, cv2
from PIL import Image
src = sys.argv[1]; here = os.path.dirname(os.path.abspath(__file__)); mp = os.path.join(here, '../../mirror.html'); K = json.load(open(os.path.join(here, 'keys.json'))); n = len(K['turn'])
def webp(im, **k): b = io.BytesIO(); im.save(b, 'WEBP', method=6, **k); return b.getvalue()
col, dep, nor = [], [], []
for i in range(n):
    a = Image.open(os.path.join(src, f'key_{i}.png')).convert('RGBA'); A = np.asarray(a).copy(); m = np.uint8(A[..., 3] < 8)  # the colour carries on a little past the outline, so its edge never picks up black
    k = np.ones((3, 3), np.uint8); rgb = A[..., :3].copy(); known = (1 - m).copy()
    for _ in range(6):
        w = cv2.blur(known.astype(np.float32), (3, 3)); c = cv2.blur(rgb.astype(np.float32) * known[..., None], (3, 3)); new = (w > 0) & (known == 0); rgb[new] = np.clip(c[new] / w[new][:, None], 0, 255); known[new] = 1
    rgb[known == 0] = 0; A[..., :3] = rgb; col.append(webp(Image.fromarray(A, 'RGBA'), quality=K.get('q', [78] * n)[i], alpha_quality=88, exact=False))
    def carry(name):  # outside the outline, the nearest value inside it
        D = np.asarray(Image.open(os.path.join(src, f'{name}_{i}.png')).convert('RGBA')); hole = np.uint8(D[..., 3] < 128); _, lab = cv2.distanceTransformWithLabels(hole, cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_PIXEL); v = np.zeros((lab.max() + 1, 3), np.uint8); v[lab[hole == 0]] = D[..., :3][hole == 0]; return v[lab]
    dep.append(webp(Image.fromarray(cv2.resize(cv2.GaussianBlur(carry('dep'), (0, 0), .8), (384, 384), interpolation=cv2.INTER_AREA)), quality=93))
    nor.append(webp(Image.fromarray(cv2.resize(carry('nor'), (384, 384), interpolation=cv2.INTER_AREA)), quality=84))  # which way its surface faces: the light that slides over it (crhero)
print('KB: colour', [len(c) // 1024 for c in col], 'depth', [len(c) // 1024 for c in dep], 'facing', [len(c) // 1024 for c in nor], 'total', sum(map(len, col + dep + nor)) // 1024)
u = lambda b: 'data:image/webp;base64,' + base64.b64encode(b).decode()
J = '/*CRKEY*/' + json.dumps({'fr': K['fr'], 'turn': K['turn'], 'k': [u(c) for c in col], 'd': [u(c) for c in dep], 'n': [u(c) for c in nor]}, separators=(',', ':')) + '/*END CRKEY*/'
s = open(mp).read(); s2, c = re.subn(r'/\*CRKEY\*/.*?/\*END CRKEY\*/', lambda m: J, s, flags=re.S); assert c == 1; open(mp, 'w').write(s2)
