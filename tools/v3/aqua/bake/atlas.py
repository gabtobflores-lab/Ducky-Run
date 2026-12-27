#!/usr/bin/env python3
"""Packs the Aqua event's rendered parts into atlas.webp (colour already multiplied by cover, as the sky shader blends it), dolphin.webp and fish.webp.
Usage: python3 atlas.py <folder with reef.exr, isle.png, dolphin_00.png .. and, if it was drawn again, fish.png>   (needs OpenEXR, numpy, scipy, pillow)
The sea bed is rendered in clear air: here the water between it and the eye is added, by its distance."""
import os, sys, glob
import numpy as np
from PIL import Image
from scipy.ndimage import distance_transform_edt
D, OUT = sys.argv[1], os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
W, H, CUT = 1700, 1290, .38
sm = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
def exr(f):
    import OpenEXR
    with OpenEXR.File(f) as x: c = {k: np.asarray(v.pixels, dtype='float32') for p in x.parts for k, v in p.channels.items()}
    q = [v for v in c.values() if v.ndim == 3 and v.shape[2] == 4]; z = next(v for k, v in c.items() if k.split('.')[-1] in ('Z', 'V') or 'Depth' in k); return q[0] if q else np.stack([next(v for k, v in c.items() if k.endswith(s)) for s in 'RGBA'], -1), z if z.ndim == 2 else z[..., 0]
def body(d):  # the open water that way: the same as in sky.glsl
    y = d[..., 1:2]; mx = lambda a, b, t: np.array(a) * (1 - t) + np.array(b) * t; c = mx([.010, .360, .720], [.060, .640, .930], sm(-.05, .62, y)); t = 1 - sm(-.28, .10, y); c = c * (1 - t) + np.array([.030, .520, .700]) * t; s = np.maximum(-(d @ np.array([.1425, -.8182, -.5581])), 0)[..., None]; return c + np.array([.20, .36, .30]) * s ** 5 + np.array([.35, .42, .36]) * s ** 26
def film(c):
    c = np.maximum(c, 0); c = c / (1 + np.maximum(c - .75, 0) * .55); l = (c @ np.array([.2126, .7152, .0722]))[..., None]; c = np.clip(l + (c - l) * 1.10, 0, 1); return c + (c * c * (3 - 2 * c) - c) * .16
rgba, z = exr(os.path.join(D, 'reef.exr')); h, w = z.shape; X, Y = np.meshgrid((np.arange(w) + .5) / w - .5, -.5 + (1 - (np.arange(h) + .5) / h) * CUT); d = np.stack([X, Y, np.full_like(X, .62)], -1); ln = np.linalg.norm(d, axis=-1, keepdims=True); d /= ln; d = np.stack([d[..., 0], d[..., 1] * .9063 + d[..., 2] * .4226, -d[..., 1] * .4226 + d[..., 2] * .9063], -1)
a = np.clip(rgba[..., 3:4], 0, 1); s = np.where(a[..., 0] > .02, z, 40)[..., None]; c = np.clip(rgba[..., :3] / np.maximum(a, 1e-3), 0, None) ** (1 / 2.2); tr = np.exp(-s * np.array([.046, .012, .010])); m = 1 - np.exp(-(np.maximum(s - 4.5, 0) * .068) ** 2.); fg = body(np.stack([d[..., 0], np.maximum(d[..., 1], .02), d[..., 2]], -1))
c = film((c * tr * 1.10 + fg * (1 - tr) * .30) * (1 - m) + fg * m); r = np.concatenate([c * a, a], -1).astype('float32') * 255; fit = lambda q, W_, H_: np.stack([np.asarray(Image.fromarray(q[..., k]).resize((W_, H_), Image.LANCZOS)) for k in range(q.shape[2])], -1) if q.shape[:2] != (H_, W_) else q
out = np.zeros((H, W, 4), 'float32'); out[0:646, 0:1700] = np.clip(fit(r, 1700, 646), 0, 255)
L = lambda n: np.asarray(Image.open(n).convert('RGBA')).astype('float32')
i = fit(L(os.path.join(D, 'isle.png')), 640, 640); i = np.clip(i, 0, 255); i[..., :3] *= i[..., 3:4] / 255; out[650:1290, 0:640] = i
v = np.clip((1 / s[..., 0] - .04) / .21, 0, 1) * 255; ix = distance_transform_edt(a[..., 0] < .78, return_distances=False, return_indices=True); v = v[tuple(ix)]; v = np.pad(np.asarray(Image.fromarray(v.astype('float32')).resize((340, 129), Image.BICUBIC)), 3, mode='edge')   # how near each part is: 1 / distance
out[652 - 3:652 + 129 + 3, 680 - 3:680 + 340 + 3, :3] = v[..., None]; out[652 - 3:652 + 129 + 3, 680 - 3:680 + 340 + 3, 3] = 255
Image.fromarray(np.clip(out + .5, 0, 255).astype('uint8'), 'RGBA').save(os.path.join(OUT, 'atlas.webp'), quality=int(os.environ.get('Q', 82)), alpha_quality=80, method=6, exact=True)
F = sorted(glob.glob(os.path.join(D, 'dolphin_*.png'))) or sorted(glob.glob(os.path.join(D, 'd', 'dolphin_*.png'))); fw, fh = 380, 190; sh = np.zeros((fh * -(-len(F) // 5), fw * 5, 4), 'float32')
for k, f in enumerate(F): p = np.clip(fit(L(f), fw, fh), 0, 255); q = p[..., :3] / 255; q = q * np.array([.86, .97, 1.0]) + np.array([.02, .13, .20]) * (1 - q) * .55; p[..., :3] = np.clip(q, 0, 1) * 255; p[..., :3][p[..., 3] < 1] = 0; sh[k // 5 * fh:(k // 5 + 1) * fh, k % 5 * fw:(k % 5 + 1) * fw] = p   # with a few metres of water before them
Image.fromarray(np.clip(sh + .5, 0, 255).astype('uint8'), 'RGBA').save(os.path.join(OUT, 'dolphin.webp'), quality=int(os.environ.get('QD', 80)), alpha_quality=84, method=6)
if os.path.exists(os.path.join(D, 'fish.png')): f = L(os.path.join(D, 'fish.png')); fa = f[..., 3:4]; f[..., :3] = np.where(fa > 0, np.clip(f[..., :3] / np.maximum(fa, 1) * 255, 0, 255), 0); Image.fromarray(np.clip(f + .5, 0, 255).astype('uint8'), 'RGBA').save(os.path.join(OUT, 'fish.webp'), quality=84, alpha_quality=85, method=6)
print({n: os.path.getsize(os.path.join(OUT, n)) // 1024 for n in ('atlas.webp', 'dolphin.webp', 'fish.webp')}, 'KB', len(F), 'dolphins')
