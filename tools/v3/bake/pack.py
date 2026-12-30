#!/usr/bin/env python3
"""Packs the landscapes painted by bake.js: each cut to what is there and saved as a see-through WebP beside this file, with where it lies in its layer (pics.json).
Usage: python3 tools/v3/bake/pack.py <dir with the PNGs> [<shader><variant> ...]     then python3 tools/v3/embed.py builds them into mirror.html.
pics.json also keeps a fingerprint of the shader each was painted by: embed.py stops when one has changed since, so a picture can never be older than its landscape."""
import json, os, re, sys
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from marks import mark
Q = {'v3skybound2': 98,  # the city: tiny warm windows on dark stone, the hardest thing there is for a squeezed picture
     **{n: 97 for n in ('halo2', 'halo3', 'v3christmas1', 'v3christmas2', 'v3skybound0', 'v3skybound3')}}  # the seas of cloud: so smooth that the squares of a stronger squeeze could show
src, only = sys.argv[1], sys.argv[2:]
J = os.path.join(HERE, 'pics.json'); L = json.load(open(J)) if os.path.exists(J) else {}
s = open(os.path.join(HERE, '..', '..', '..', 'mirror.html')).read()
for f in sorted(os.listdir(src)):
    n, x = os.path.splitext(f)
    if x != '.png' or (only and n not in only): continue
    im = Image.open(os.path.join(src, f)).convert('RGBA'); a = np.asarray(im).astype(np.float32); A = a[..., 3]
    ys, xs = np.where(A > 1); x0, x1, y0, y1 = xs.min() & ~1, xs.max() + 1, ys.min() & ~1, ys.max() + 1
    a, A = a[y0:y1, x0:x1], A[y0:y1, x0:x1]; c, w = a[..., :3] * A[..., None], A.copy()  # the colour is carried on a little past every edge, so nothing dark is mixed into it when it is squeezed
    for _ in range(6):
        k = A == 0; C, Wt = np.zeros_like(c), np.zeros_like(w)
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)): C += np.roll(c, (dy, dx), (0, 1)); Wt += np.roll(w, (dy, dx), (0, 1))
        g = k & (w == 0) & (Wt > 0); c[g], w[g] = C[g] / Wt[g][:, None] * 1., 1.
    rgb = np.where(w[..., None] > 0, c / np.maximum(w[..., None], 1e-6), 0); o = Image.fromarray(np.dstack([rgb.clip(0, 255) + .5, A]).clip(0, 255).astype(np.uint8), 'RGBA')
    p = os.path.join(HERE, n + '.webp'); o.save(p, 'WEBP', quality=Q.get(n, 93), alpha_quality=100, method=6, exact=True)
    L[n] = {'b': [int(x0), int(y0), int(x1 - x0), int(y1 - y0), im.width, im.height], 'by': mark(s, re.sub(r'\d$', '', n))}; print(n, L[n]['b'], os.path.getsize(p) // 1024, 'KB')
json.dump(dict(sorted(L.items())), open(J, 'w'), indent=1); open(J, 'a').write('\n')
