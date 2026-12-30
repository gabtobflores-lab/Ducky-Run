"""The sea of clouds (sea.py) -> one see-through picture: r light of the high sun, g of the low sun, b of the sky, a how solid; writes where each depth lies in it into sky.glsl beside it.
Usage: AQ=88 python3 tools/clouds/sea_pack.py sea.npz tools/v3/golden/clouds.webp 92"""
import numpy as np, sys, os
from PIL import Image
from scipy import ndimage as nd
d = np.load(sys.argv[1]); D, U = d['D'], d['U']; OUT = sys.argv[2]; q = int(sys.argv[3]) if len(sys.argv) > 3 else 90; Y0 = .40; H = D.shape[1] / (1 - Y0); W = 1408
def size(a, w, h): return np.stack([np.asarray(Image.fromarray(a[..., k].astype(np.float32)).resize((w, h), Image.LANCZOS if w < a.shape[1] else Image.BICUBIC)) for k in range(4)], -1)
def tile(L, y0, y1, top, Hs, s):  # L covers from `top` (of the height) on, Hs points for the whole height; the part y0..y1 at s points for the height
    a = L[round((y0 - top) * Hs):round((y1 - top) * Hs)]; w, h = round(.86 * s), round((y1 - y0) * s); a = np.clip(size(a, w, h), 0, None); A = np.clip(a[..., 3], 0, 1)
    C, w_ = a[..., :3].copy(), A.copy() + 1e-9  # colour carried far past every edge, so the picture stays smooth there
    acc, wt = C.copy(), w_.copy(); n = 1
    lev = [(C, w_)]
    while min(lev[-1][0].shape[:2]) > 4: x, y = lev[-1]; hh, ww = x.shape[0] // 2 * 2, x.shape[1] // 2 * 2; lev.append((x[:hh, :ww].reshape(hh // 2, 2, ww // 2, 2, 3).sum((1, 3)), y[:hh, :ww].reshape(hh // 2, 2, ww // 2, 2).sum((1, 3))))
    F = lev[-1][0] / lev[-1][1][..., None]
    for x, y in lev[-2::-1]:
        f = np.stack([np.asarray(Image.fromarray(F[..., k].astype(np.float32)).resize((x.shape[1], x.shape[0]), Image.BILINEAR)) for k in range(3)], -1); k = np.clip(y * 8, 0, 1)[..., None] if x.shape[0] == h else np.clip(y, 0, 1)[..., None]; F = f * (1 - k) + x / y[..., None] * k
    g = lambda s_: 1 - np.exp(-np.clip(s_, 0, 40) * 1.55); r = np.stack([g(F[..., 0]), g(F[..., 1]), np.clip(F[..., 2], 0, 1), np.where(A < .012, 0, np.where(A > .985, 1, A))], -1)
    sg = .024 * s; m = nd.gaussian_filter(r[..., 2] * (A + 1e-4), sg) / nd.gaussian_filter(A + 1e-4, sg); r[..., 2] += np.maximum(0, m - .05 - r[..., 2]) * .85; return r  # (no pit in a cloud so dark that it looks like a hole)
Hu = U.shape[0] / .62; T = [('0', U * np.array([1.3, 1.3, 1, 1]), 0., .62, 0., Hu, 760), ('1', D[0], .55, .845, Y0, H, 1700), ('2', D[1], .69, 1., Y0, H, 1500), ('3', D[2], .80, 1., Y0, H, 1200)]
S = {}; tiles = [(n, tile(L, a, b, top, Hs, s), a, s) for n, L, a, b, top, Hs, s in T]
big = max(t[1].shape[1] for t in tiles); x = y = rowh = 0; pos = {}
for n in ('1', '2', '3', '0'):
    t = [q_ for q_ in tiles if q_[0] == n][0][1]
    if x + t.shape[1] > big: x = 0; y += rowh + 4; rowh = 0
    pos[n] = (x, y); x += t.shape[1] + 4; rowh = max(rowh, t.shape[0])
AW, AH = big, y + rowh; at = np.zeros((AH, AW, 4)); at[..., :3] = .5
for n, t, y0, s in tiles: X, Y = pos[n]; at[Y:Y + t.shape[0], X:X + t.shape[1]] = t; S['BOX' + n] = '%d.,%d.,%d.,%d.' % (X, Y, t.shape[1], t.shape[0]); S['TOP' + n] = '%.4f' % y0; S['SCL' + n] = '%.1f' % s
S['ATLAS'] = '%d.,%d.' % (AW, AH); im = Image.fromarray((at.clip(0, 1) * 255 + .5).astype(np.uint8), 'RGBA'); im.save(OUT, 'WEBP', quality=q, alpha_quality=int(os.environ.get('AQ', '90')), method=6, exact=True)
print(AW, AH, os.path.getsize(OUT) // 1024, 'KB')
line = '/*@atlas*/const vec2 AT=vec2(%s);const vec4 %s,TP=vec4(%s),SC=vec4(%s);' % (S['ATLAS'], ','.join('B%d=vec4(%s)' % (i, S['BOX%d' % i]) for i in range(4)), ','.join(S['TOP%d' % i] for i in range(4)), ','.join(S['SCL%d' % i] for i in range(4)))
import re; g = os.path.join(os.path.dirname(os.path.abspath(OUT)), 'sky.glsl')
if os.path.exists(g): s = open(g).read(); s = re.sub(r'/\*@atlas\*/[^\n]*', lambda m: line, s); open(g, 'w').write(s)
print(line)
