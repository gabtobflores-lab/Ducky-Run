#!/usr/bin/env python3
"""Packs the renders of the Doomsday street into the two pictures its sky shader reads, and writes where each lies into sky.glsl (between /*ATLAS*/ marks).
Colours are square roots of light, not multiplied by cover (the shader does that); under what has no cover the nearest colour goes on.
city.webp   the street above the water, 1250 x 1420 of the 1250 x 1600 frame; beside it the tower, upright, and the light of the fires in it
parts.webp  the marched sky, the wall of dust, the wreck and its reflection, the reflection of the street, the tower's roof; and in shades of grey distance, fires, beams, and what stands in front of the tower
Usage: python3 atlas.py <folder with the exr files of city.py, sky.png and dust.png>   (needs OpenEXR, numpy, scipy, pillow)"""
import os, re, sys
import numpy as np, OpenEXR
from PIL import Image
from scipy.ndimage import distance_transform_edt as edt, gaussian_filter as gf, map_coordinates as mc
D, OUT = sys.argv[1], os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
W, H, HOR, HZ, FO, EYE = 1250, 1600, .60, -.10, .75, 9.
TBOX, WBOX = (.42, .12, .56, .66), (.30, .52, .70, .72)     # (as in plan.py)
def rd(f):
    with OpenEXR.File(os.path.join(D, f)) as x: return {k: np.nan_to_num(np.asarray(v.pixels, dtype='float32'), posinf=1e10) for p in x.parts for k, v in p.channels.items()}
def rgba(c):
    for q in c.values():
        if q.ndim == 3 and q.shape[2] == 4: return q
    return np.stack([next(v for k, v in c.items() if k.endswith(s)) for s in 'RGBA'], -1)
def dist(v): z = next(q for k, q in v.items() if k.split('.')[-1] in ('Z', 'V') or 'Depth' in k); return z if z.ndim == 2 else z[..., 0]
def rs(a, w, h):
    f = lambda q: np.asarray(Image.fromarray(q.astype('float32')).resize((w, h), Image.LANCZOS if w < q.shape[1] else Image.BICUBIC)); return f(a) if a.ndim == 2 else np.stack([f(a[..., i]) for i in range(a.shape[2])], -1)
sq = lambda c, m: np.sqrt(np.clip(c / m, 0, 1)) * 255
def coat(a, m):                                                     # light times cover -> the colour itself, carried on under what is empty
    al = np.clip(a[..., 3], 0, 1); c = sq(a[..., :3] / np.maximum(al, .02)[..., None], m); ix = edt(al < .12, return_distances=False, return_indices=True); return np.concatenate([c[tuple(ix)], al[..., None] * 255], -1)
KC, KF, KM, KW = .36, 1.6, .36, .30                                 # the brightest light each part can hold
TOP = max(rgba(rd('view_day.exr'))[..., :3].max(), 1)
v = rd('view_day.exr'); A = rgba(v); z = dist(v); F = rgba(rd('view_fire.exr')); mv = rd('mirror_day.exr'); M = rgba(mv)[::-1]; mz = dist(mv)[::-1]; MF = rgba(rd('mirror_fire.exr'))[::-1]; assert A.shape[:2] == (H, W)
consts, slots = {}, []
# ---- the street, the tower beside it
X, XF = rgba(rd('tower_day.exr')), rgba(rd('tower_fire.exr')); h2, w2 = X.shape[:2]; yy, xx = np.where(X[..., 3] > .02); x0, x1, y0, y1 = max(xx.min() - 4, 0), min(xx.max() + 5, w2), max(yy.min() - 4, 0), min(yy.max() + 5, h2); X, XF = X[y0:y1, x0:x1], XF[y0:y1, x0:x1]
TB = (TBOX[0] + x0 / w2 * (TBOX[2] - TBOX[0]), TBOX[1] + y0 / h2 * (TBOX[3] - TBOX[1]), (x1 - x0) / w2 * (TBOX[2] - TBOX[0]), (y1 - y0) / h2 * (TBOX[3] - TBOX[1])); k = .8; tw, th = round((x1 - x0) * k), round((y1 - y0) * k); assert th <= 1404, th
CW = 1250 + 12 + tw + 12 + tw // 2 + 4; city = np.zeros((1420, CW, 4), 'float32'); city[:, :1250] = coat(A, KC)[:1420]; city[:, 1250:1256] = city[:, 1249:1250]
def lay(P, a, x, y, pad=4):
    h, w = a.shape[:2]; e = np.pad(a, ((pad, pad), (pad, pad), (0, 0)), mode='edge'); yy0, xx0 = max(0, y - pad), max(0, x - pad); e = e[yy0 - y + pad:, xx0 - x + pad:]; e = e[:P.shape[0] - yy0, :P.shape[1] - xx0]; P[yy0:yy0 + e.shape[0], xx0:xx0 + e.shape[1]] = e
lay(city, rs(coat(X, KC), tw, th), 1262, 6); consts['TW'] = (1262 / CW, 6 / 1420, tw / CW, th / 1420); consts['TB'] = TB
g = sq(rs(np.clip(gf(np.minimum(XF[..., :3].max(-1), 3.), .7), 0, None), tw // 2, th // 2), KF); lay(city, np.dstack([g, g, g, np.full_like(g, 255)]), 1262 + tw + 12, 6); consts['TF'] = ((1274 + tw) / CW, 6 / 1420, (tw // 2) / CW, (th // 2) / 1420)
# ---- everything else, on shelves
def slot(n, a, wrap=False):
    a = a if a.ndim == 3 else np.repeat(a[..., None], 3, -1); a = a if a.shape[2] == 4 else np.dstack([a, np.full(a.shape[:2], 255., 'float32')]); slots.append([n, np.clip(a, 0, 255), wrap])
slot('SK', np.asarray(Image.open(os.path.join(D, 'sky.png')).convert('RGB').resize((820, 640), Image.LANCZOS)).astype('float32'))
du = np.asarray(Image.open(os.path.join(D, 'dust.png')).convert('RGBA')).astype('float32'); a = np.dstack([gf(du[..., i], .55, mode='wrap') if i < 2 else du[..., i] for i in range(3)]); al = a[..., 2] / 255; ix = edt(al < .05, return_distances=False, return_indices=True); c = np.dstack([a[..., 0], a[..., 1], a[..., 0]])[tuple(ix)]; slot('DU', np.dstack([c, al * 255]), True)
ok = (z < 9e3) & (A[..., 3] > .02); zz = z[tuple(edt(~ok, return_distances=False, return_indices=True))]; dep = 255 / (1 + zz / 60); slot('DP', rs(dep, 400, 512)[:455])
slot('FI', sq(rs(np.minimum(F[..., :3].max(-1), 5.), 625, 800)[:710], KF))
y0 = int(800 * HOR); m = coat(M, KM)[y0:]; slot('MI', m[:, :616] if m.shape[1] < 617 else rs(m, 616, 320))
mm = (np.clip(M[..., 3], 0, 1) * (mz < 175)).astype('float32'); slot('MM', rs(mm[y0:], 312, 160) * 255); slot('MF', sq(rs(np.minimum(MF[y0:, :, :3].max(-1), 5.), 312, 160), KF))
# what stands in front of the tower, wherever it has got to: nearer than 175, 115 and 70 metres
FB = (.27, .38, .46, .38); q = [int(round(i)) for i in (FB[0] * W, FB[1] * H, (FB[0] + FB[2]) * W, (FB[1] + FB[3]) * H)]; fr = np.dstack([(np.clip(A[..., 3], 0, 1) * (z < d))[q[1]:q[3], q[0]:q[2]] for d in (175, 115, 70)]).astype('float32'); slot('FM', rs(fr, 432, round(432 * fr.shape[0] / fr.shape[1])) * 255); consts['FB'] = (q[0] / W, q[1] / H, (q[2] - q[0]) / W, (q[3] - q[1]) / H)
# the wreck: only what of it is nearer than the street in front of it; and its reflection, thrown down point by point
wv = rd('wreck_day.exr'); K, wz, KFi = rgba(wv).copy(), dist(wv), rgba(rd('wreck_fire.exr')).copy(); wh, ww = K.shape[:2]; bx, by = int(WBOX[0] * W), int(WBOX[1] * H); sub = lambda a: np.kron(a[by:by + wh // 2, bx:bx + ww // 2], np.ones((2, 2), 'float32')); near = sub(np.where(A[..., 3] > .5, z, 1e10)); vis = gf((wz < near + 1.5).astype('float32'), .8); K *= vis[..., None]; KFi *= vis[..., None]
yy, xx = np.where(K[..., 3] > .02); a0, a1, b0, b1 = max(xx.min() - 6, 0), min(xx.max() + 7, ww), max(yy.min() - 6, 0), min(yy.max() + 7, wh); wr = K[b0:b1, a0:a1]; sw = 640; sh_ = round(sw * wr.shape[0] / wr.shape[1]); slot('WR', rs(coat(wr, KW), sw, sh_)); slot('WF', sq(rs(np.minimum(KFi[b0:b1, a0:a1, :3].max(-1), 4.), sw // 2, sh_ // 2), KF))
consts['WB'] = (WBOX[0] + a0 / ww * (WBOX[2] - WBOX[0]), WBOX[1] + b0 / wh * (WBOX[3] - WBOX[1]), (a1 - a0) / ww * (WBOX[2] - WBOX[0]), (b1 - b0) / wh * (WBOX[3] - WBOX[1]))
rw, rh, RB = 320, 256, (WBOX[0], .60, WBOX[2] - WBOX[0], .32); R, RZ = np.zeros((rh, rw, 4), 'float32'), np.full((rh, rw), 1e9, 'float32'); jj, ii = np.where((K[..., 3] > .5) & (wz < 1e4)); o = np.argsort(-wz[jj, ii]); jj, ii = jj[o], ii[o]; Y = wz[jj, ii]; py = .5 - (WBOX[1] + jj / wh * (WBOX[3] - WBOX[1])); Zm = EYE + (py - HZ) / FO * Y; ry = HZ - FO * (np.maximum(Zm, 0) + EYE) / Y
u = ((WBOX[0] + ii / ww * (WBOX[2] - WBOX[0])) - RB[0]) / RB[2] * rw; t = (.5 - ry - RB[1]) / RB[3] * rh; g_ = (t >= 0) & (t < rh - 1) & (u >= 0) & (u < rw - 1)
for dy in (0, 1):
    for dx in (0, 1): R[t[g_].astype(int) + dy, u[g_].astype(int) + dx] = np.concatenate([K[jj[g_], ii[g_], :3] / K[jj[g_], ii[g_], 3:4], np.ones((g_.sum(), 1), 'float32')], -1)
R = np.dstack([gf(R[..., i], 1.0) for i in range(4)]); slot('WM', coat(R, KW)); consts['WN'] = RB
slot('RF', rs(coat(rgba(rd('roof_day.exr')), 1.), 160, 160))
b = rgba(rd('beams_day.exr'))[..., :3].mean(-1); bw, bh = b.shape[1], b.shape[0]; c0, c1 = int((.5 - .060 * H / W) * bw), int((.5 + .046 * H / W) * bw); t = np.linspace(0, 1, c1 - c0)[None]; e0, e1 = b[:, c0 - 4:c0 - 1].mean(1)[:, None], b[:, c1 + 1:c1 + 4].mean(1)[:, None]; b[:, c0:c1] = np.maximum(b[:, c0:c1], e0 * (1 - t) + e1 * t); slot('SH', sq(gf(b, .7), 1.))   # (the tower's own shadow in the air is taken out: it will not always stand there)
PW_, PH = 1664, 0; slots.sort(key=lambda s: -s[1].shape[0]); shelves = []
for s in slots:
    h, w = s[1].shape[:2]; h, w = h + 10, w + (18 if s[2] else 10)
    for q in shelves:
        if q[2] + w <= PW_ and h <= q[1]: s += [q[2] + (9 if s[2] else 5), q[0] + 5]; q[2] += w; break
    else: shelves.append([PH, h, w]); s += [9 if s[2] else 5, PH + 5]; PH += h
P = np.zeros((PH, PW_, 4), 'float32'); P[..., 3] = 255
for n, a, wrap, x, y in slots:
    if wrap: a2 = np.concatenate([a[:, -4:], a, a[:, :4]], 1); lay(P, a2, x - 4, y)
    else: lay(P, a, x, y)
    consts[n] = (x / PW_, y / PH, a.shape[1] / PW_, a.shape[0] / PH)
Q = int(os.environ.get('Q', 88)); f = lambda a: Image.fromarray(np.clip(a + .5, 0, 255).astype('uint8'), 'RGBA')
f(city).save(os.path.join(OUT, 'city.webp'), quality=Q, alpha_quality=88, method=6, exact=True); f(P).save(os.path.join(OUT, 'parts.webp'), quality=Q, alpha_quality=88, method=6, exact=True); f(P).save(os.path.join(D, 'parts.png')); f(city).save(os.path.join(D, 'city.png'))
print({n: os.path.getsize(os.path.join(OUT, n)) // 1024 for n in ('city.webp', 'parts.webp')}, 'KB; sizes', city.shape, P.shape, 'shelves', shelves)
line = '/*ATLAS*/const vec4 ' + ','.join('%s=vec4(%s)' % (k, ','.join('%.5f' % x for x in q)) for k, q in consts.items()) + ';const float KC=%.2f,KF=%.1f,KW=%.2f,CW=%.5f;/*ATLAS*/' % (KC, KF, KW, 1250 / CW); print(line)
p = os.path.join(OUT, 'sky.glsl'); s = open(p).read(); n = len(re.findall(r'/\*ATLAS\*/', s))
if n == 2: open(p, 'w').write(re.sub(r'/\*ATLAS\*/.*?/\*ATLAS\*/', lambda m: line, s, flags=re.S))
