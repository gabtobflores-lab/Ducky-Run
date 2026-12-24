#!/usr/bin/env python3
"""Packs the renders of the Doomsday street into the three pictures its sky shader reads (colours are square roots of light, already multiplied by cover).
city.webp   the street above the water, 1250 x 1420 of the 1250 x 1600 frame; beside it the leaning tower, and what stands in front of it
dust.webp   sixteen moments of a swelling cloud of dust (dust.glsl)
parts.webp  the marched sky; the reflection; and in shades of grey the distance, the fires' light, its reflection and the sunbeams
Usage: python3 atlas.py <folder with view_day/view_fire/mirror_day/mirror_fire/tower_day.exr, sky.png and dust.png>   (needs OpenEXR, numpy, scipy, pillow)"""
import os, sys
import numpy as np, OpenEXR
from PIL import Image
from scipy.ndimage import distance_transform_edt as edt, map_coordinates as mc, gaussian_filter as gf
D, OUT = sys.argv[1], os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
W, H, HOR = 1250, 1600, .60
def rd(f):
    with OpenEXR.File(os.path.join(D, f)) as x: return {k: np.asarray(v.pixels, dtype='float32') for p in x.parts for k, v in p.channels.items()}
def rgba(c):
    for q in c.values():
        if q.ndim == 3 and q.shape[2] == 4: return q
    return np.stack([next(v for k, v in c.items() if k.endswith(s)) for s in 'RGBA'], -1)
def dist(v): z = next(q for k, q in v.items() if k.split('.')[-1] in ('Z', 'V') or 'Depth' in k); return z if z.ndim == 2 else z[..., 0]
v = rd('view_day.exr'); A = rgba(v); z = dist(v); TZ = 158                    # (metres: everything nearer than this stands in front of the tower)
F = rgba(rd('view_fire.exr')); mv = rd('mirror_day.exr'); M = rgba(mv)[::-1]; mz = dist(mv)[::-1]; X = rgba(rd('tower_day.exr')); MF = rgba(rd('mirror_fire.exr'))[::-1]; assert A.shape[:2] == (H, W)
rs = lambda a, w, h: np.asarray(Image.fromarray(a.astype('float32')).resize((w, h), Image.LANCZOS if w < a.shape[1] else Image.BICUBIC))
sq = lambda c, m: np.sqrt(np.clip(c / m, 0, 1)) * 255
KC, KF, KM = .36, 1.6, .36                                           # the brightest light each part can hold
print('day', np.percentile(A[..., :3], [50, 99, 99.9, 100]), 'fire', np.percentile(F[..., :3].max(-1), [99, 99.9, 100]), 'mirror', np.percentile(M[..., :3], [99, 99.9, 100]))
city = np.zeros((1420, 1656, 4), 'float32'); city[:, :1250] = np.concatenate([sq(A[:1420, :, :3], KC), np.clip(A[:1420, :, 3:4], 0, 1) * 255], -1); city[:, 1250:1254] = city[:, 1249:1250]
yy, xx = np.where(X[..., 3] > .02); x0, x1, y0, y1 = xx.min() - 2, xx.max() + 3, yy.min() - 2, yy.max() + 3; tw = np.concatenate([sq(X[..., :3], KC), np.clip(X[..., 3:4], 0, 1) * 255], -1)[y0:y1, x0:x1]; assert tw.shape[1] < 397 and tw.shape[0] < 1000, tw.shape
city[2:2 + tw.shape[0], 1258:1258 + tw.shape[1]] = tw; print('TW=vec4(%.5f,%.5f,%.5f,%.5f),TB=vec4(%.5f,%.5f,%.5f,%.5f)' % (1258 / 1656, 2 / 1420, tw.shape[1] / 1656, tw.shape[0] / 1420, x0 / W, y0 / H, (x1 - x0) / W, (y1 - y0) / H))   # where it lies in the picture, and where it stands in the frame
fr = (np.clip(A[..., 3], 0, 1) * (z < TZ))[200:1080, 380:1160].astype('float32'); fr = np.asarray(Image.fromarray(fr).resize((390, 440), Image.BOX)); city[1420 - 442:1418, 1258:1648, :3] = fr[..., None] * 255; city[1420 - 442:1418, 1258:1648, 3] = 255; print('FM=vec4(%.5f,%.5f,%.5f,%.5f),FB=vec4(%.5f,%.5f,%.5f,%.5f)' % (1258 / 1656, (1420 - 442) / 1420, 390 / 1656, 440 / 1420, 380 / W, 200 / H, 780 / W, 880 / H))
P = np.zeros((1400, 1250, 4), 'float32'); P[..., 3] = 255; spots = {}
def put(n, a, x, y):                                                # (its edge is repeated around it, so that nothing leaks in from next door)
    a = a if a.ndim == 3 else a[..., None]; h, w = a.shape[:2]; e = np.pad(a, ((4, 4), (4, 4), (0, 0)), mode='edge'); y0, x0 = max(0, y - 4), max(0, x - 4); e = e[y0 - y + 4:, x0 - x + 4:]; e = e[:P.shape[0] - y0, :P.shape[1] - x0]; P[y0:y0 + e.shape[0], x0:x0 + e.shape[1], :e.shape[2] if e.shape[2] == 4 else 3] = e; spots[n] = [x / 1250, y / 1400, w / 1250, h / 1400]
sky = np.asarray(Image.open(os.path.join(D, 'sky.png')).convert('RGB').resize((800, 624), Image.LANCZOS)).astype('float32'); put('SK', sky, 4, 4)
ok = (z < 9e3) & (A[..., 3] > .02); zz = z[tuple(edt(~ok, return_distances=False, return_indices=True))]; dep = 255 / (1 + zz / 60); put('DP', rs(dep, 400, 512)[:455], 812, 4)
fl = F[..., :3].max(-1); put('FI', sq(rs(fl, 625, 800)[:710], KF), 4, 640)
y0 = int(800 * HOR); m = np.concatenate([sq(M[y0:, :, :3], KM), np.clip(M[y0:, :, 3:4], 0, 1) * 255], -1); put('MI', m, 616 + 16 + 4, 640)
mm = (np.clip(M[..., 3], 0, 1) * (mz < TZ)).astype('float32'); put('MM', rs(mm[y0:], 312, 160) * 255, 636, 1140)
put('MF', sq(rs(MF[y0:, :, :3].max(-1), 312, 160), KF), 636, 968)
# sunbeams: what the sun's side of the sky sends past the broken edges, drawn out along the lines that run from it
w2, h2 = 300, 384; a = rs(A[..., 3], w2, h2); yy, xx = np.mgrid[0:h2, 0:w2].astype('float32'); sx, sy = (.5 * W / H + .75 * np.tan(np.radians(1.7))) * h2, (.5 - (-.10 + .75 * np.tan(np.radians(4.)))) * h2
open_ = np.clip(1 - a, 0, 1) * np.exp(-np.hypot(xx - sx, yy - sy) / (h2 * .24)); b = 0; N = 160
for i in range(N): k = i / N; b = b + mc(open_, [sy + (yy - sy) * (1 - k * .97), sx + (xx - sx) * (1 - k * .97)], order=1, mode='constant') * (1 - k) ** .3 / N
b = gf(b, .6); b = b / b.max(); put('SH', sq(b, 1), 956, 968)
Q = int(os.environ.get('Q', 88)); f = lambda a: Image.fromarray(np.clip(a + .5, 0, 255).astype('uint8'), 'RGBA')
f(city).save(os.path.join(OUT, 'city.webp'), quality=Q, alpha_quality=80, method=6, exact=True); f(P).save(os.path.join(OUT, 'parts.webp'), quality=Q + 4, alpha_quality=80, method=6, exact=True); f(P).save(os.path.join(D, 'parts.png')); f(city).save(os.path.join(D, 'city.png'))
du = np.asarray(Image.open(os.path.join(D, 'dust.png')).convert('RGBA')).astype('float32'); f(du).save(os.path.join(OUT, 'dust.webp'), quality=Q - 6, alpha_quality=70, method=6, exact=True)
print({n: os.path.getsize(os.path.join(OUT, n)) // 1024 for n in ('city.webp', 'parts.webp', 'dust.webp')}, 'KB')
for k, q in spots.items(): print(k + '=vec4(' + ','.join('%.5f' % x for x in q) + ')', end=',')
print()
