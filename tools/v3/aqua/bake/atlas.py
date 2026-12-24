#!/usr/bin/env python3
"""Packs the Aqua event's painted parts into atlas.webp (colour already multiplied by cover, as the sky shader blends it) and fish.webp.
Usage: python3 atlas.py <folder with reef.png depth.png isle.png fish.png>"""
import os, sys
import numpy as np
from PIL import Image
from scipy.ndimage import distance_transform_edt, gaussian_filter
D, OUT = sys.argv[1], os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
W, H = 1700, 1290
L = lambda n: np.asarray(Image.open(os.path.join(D, n)).convert('RGBA')).astype('float32')
out = np.zeros((H, W, 4), 'float32')
r = L('reef.png'); out[0:646, 0:1700] = r            # (the renderer adds up empty samples as black: its colours are multiplied by cover already)
i = L('isle.png'); out[650:1290, 0:640] = i
d = L('depth.png'); a = d[..., 3]; v = d[..., 0] / np.maximum(a, 1) * 255; ix = distance_transform_edt(a < 200, return_distances=False, return_indices=True); v = v[tuple(ix)]
m = Image.fromarray(v.astype('float32')).resize((340, 129), Image.BICUBIC); v = np.asarray(m); v = np.pad(v, 3, mode='edge')
out[652 - 3:652 + 129 + 3, 680 - 3:680 + 340 + 3, :3] = v[..., None]; out[652 - 3:652 + 129 + 3, 680 - 3:680 + 340 + 3, 3] = 255
im = Image.fromarray(np.clip(out + .5, 0, 255).astype('uint8'), 'RGBA')
q = int(os.environ.get('Q', 82)); im.save(os.path.join(OUT, 'atlas.webp'), quality=q, alpha_quality=80, method=6, exact=True)
f = L('fish.png'); fa = f[..., 3:4]; f[..., :3] = np.where(fa > 0, np.clip(f[..., :3] / np.maximum(fa, 1) * 255, 0, 255), 0); Image.fromarray(np.clip(f + .5, 0, 255).astype('uint8'), 'RGBA').save(os.path.join(OUT, 'fish.webp'), quality=84, alpha_quality=85, method=6)
print({n: os.path.getsize(os.path.join(OUT, n)) // 1024 for n in ('atlas.webp', 'fish.webp')}, 'KB')
print('RF', 0, 0, 1700 / W, 646 / H, 'DA', 680 / W, 652 / H, 340 / W, 129 / H, 'IS', 0, 650 / H, 640 / W, 640 / H)
