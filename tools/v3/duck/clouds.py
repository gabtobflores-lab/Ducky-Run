#!/usr/bin/env python3
"""Paints the clouds of the Rubber Ducks' sky (clouds.webp): python3 tools/v3/duck/clouds.py [preview.png]
Each cloud is a real heap of billows (large round ones, smaller ones growing on them, smaller ones again), lit by the scene's sun from the upper right,
the billows casting shade on each other; the light is then laid down in flat, clean-edged tones, the way an anime background is painted. Everything here is
made by this file: nothing is taken from a picture. The atlas is 1024 x 1024: x, y, w, h of each cloud is CL in sky.glsl, printed here as well."""
import sys, os, numpy as np
from numba import njit, prange
from scipy.ndimage import gaussian_filter as G, label
from PIL import Image
SS = 3                                                    # painted three times as large, then made smaller
BOX = [(0, 0, 512, 448, 11, 'tower'), (512, 0, 512, 336, 5, 'wide'), (0, 448, 512, 448, 23, 'tower2'), (512, 336, 512, 256, 31, 'low'), (512, 592, 256, 176, 41, 'puff'), (768, 592, 256, 176, 57, 'puff2'), (512, 768, 512, 208, 63, 'low2')]
L = np.array([.50, .66, .56]); L /= np.linalg.norm(L)     # towards the sun: right, up, and a little towards us

@njit(cache=True)
def heap(Z, S, w, h):                                    # the nearest surface of all billows, as a height towards us
    for i in range(len(S)):
        x, y, z, r = S[i, 0], S[i, 1], S[i, 2], S[i, 3]
        for py in range(max(0, int(y - r)), min(h, int(y + r) + 2)):
            for px in range(max(0, int(x - r)), min(w, int(x + r) + 2)):
                d = r * r - (px - x) ** 2 - (py - y) ** 2
                if d > 0:
                    q = z + d ** .5
                    if q > Z[py, px]: Z[py, px] = q

@njit(cache=True, parallel=True)
def shade(Z, lx, ly, lz, w, h, far, soft):               # how much of the sun reaches each point past the billows in front of it: 1 all, 0 none
    O = np.ones((h, w), np.float32)
    for y in prange(h):
        for x in range(w):
            z0 = Z[y, x]
            if z0 < -1e8: continue
            t, s = 5., 1.
            while t < far:
                px, py = x + lx * t, y - ly * t
                ix, iy = int(px), int(py)
                if ix < 0 or iy < 0 or ix >= w or iy >= h: break
                c = (z0 + lz * t - Z[iy, ix]) / t
                s = min(s, .5 + c * soft)
                if s <= 0.: s = 0.; break
                t *= 1.045; t += .6
            O[y, x] = s
    return O

def lobes(kind, w, h, rng):
    """the heap: x across, y down from the top, z towards us; the base is level, near the bottom of the box"""
    base = h * .93; S = []
    def add(x, y, z, r, lv):
        S.append((x, y, z, r, lv))
        if lv == 0: return
        n = {3: 9, 2: 8, 1: 8}[lv]
        for i in range(n):
            a = rng.uniform(-.25, np.pi + .25); e = rng.uniform(.0, 1.) ** .8 * 1.25          # over the upper half, and round towards us
            k = r * rng.uniform(.80, .98); q = r * rng.uniform(.34, .56)
            nx, ny, nz = np.cos(a) * np.cos(e), -np.sin(a) * np.cos(e), np.sin(e)
            x2, y2, z2 = x + nx * k, y + ny * k, z + nz * k
            if y2 + q * .2 > base: continue
            add(x2, y2, z2, q, lv - 1)
    P = {'tower': [(.50, .80, .20, .0), (.30, .84, .17, .1), (.70, .84, .18, .05), (.42, .57, .16, .05), (.59, .58, .165, .1), (.53, .33, .125, .0), (.14, .90, .10, .1), (.87, .90, .10, .1)],
         'tower2': [(.46, .82, .20, .0), (.68, .80, .19, .05), (.24, .87, .14, .1), (.60, .54, .17, .05), (.45, .62, .14, .1), (.64, .31, .12, .0), (.88, .89, .11, .1), (.10, .92, .08, .1)],
         'wide': [(.50, .78, .17, .0), (.32, .82, .15, .1), (.68, .82, .155, .05), (.42, .52, .135, .05), (.57, .50, .14, .0), (.17, .87, .10, .1), (.84, .87, .11, .1), (.07, .92, .055, .1), (.94, .92, .06, .1)],
         'low': [(.50, .72, .13, .0), (.33, .78, .115, .1), (.67, .76, .12, .05), (.45, .50, .09, .05), (.20, .85, .085, .1), (.81, .84, .09, .1), (.09, .91, .05, .1), (.92, .91, .05, .1)],
         'low2': [(.40, .70, .105, .0), (.56, .74, .10, .1), (.70, .82, .08, .05), (.27, .80, .085, .05), (.14, .88, .055, .1), (.84, .88, .055, .1), (.93, .92, .035, .1)],
         'puff': [(.46, .66, .17, .0), (.64, .74, .14, .1), (.29, .78, .12, .05), (.80, .84, .085, .1), (.15, .87, .07, .1)],
         'puff2': [(.56, .68, .16, .0), (.38, .72, .15, .1), (.74, .80, .11, .05), (.22, .84, .09, .1), (.88, .88, .06, .1)]}[kind]
    for x, y, r, z in P: add(x * w, y * h, -z * w * .5, r * w, 3)
    return np.array(S), base

st = lambda a, b, x: (lambda u: u * u * (3 - 2 * u))(np.clip((x - a) / (b - a), 0, 1))
mix = lambda a, b, k: a + (b - a) * k[..., None]
C = lambda *v: np.array(v, float) / 255

def paint(kind, w0, h0, seed):
    w, h = w0 * SS, h0 * SS; rng = np.random.default_rng(seed); S, base = lobes(kind, w, h, rng)
    m = 14 * SS; S[:, 0] = m + S[:, 0] * (w - 2 * m) / w                                        # room round the edges
    U = w / 512 / SS; u = U ** .5                                                                # one unit for all sizes of box
    Z = np.full((h, w), -1e9); heap(Z, S, w, h); inn = Z > -1e8; edge = G(inn.astype(float), .6 * SS)
    def form(top, s, T=S):                                                                       # the surface of the billows down to one size, melted together a little (only within the cloud: its edge does not bend inwards)
        T = T[T[:, 4] >= top]; Q = np.full((h, w), -1e9); heap(Q, T, w, h); q = Q > -1e8; F = np.where(q, Q, 0.); g = G(F, s) / np.maximum(G(q.astype(float), s), 1e-6)
        return np.where(G(q.astype(float), s) > 1e-3, g, np.nan)
    big, mid = form(2, 5. * SS * u), form(1, 2.4 * SS * u); lo = np.nanmin(mid); big = np.nan_to_num(big, nan=lo); mid = np.nan_to_num(mid, nan=lo)
    def lit(A): gy, gx = np.gradient(A); n = np.stack([-gx, gy, np.ones_like(gx)], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True); return n @ L
    out = .45 * lit(big) + .55 * lit(mid)
    O = shade(np.where(inn, mid, -1e9), L[0] / np.hypot(L[0], L[1]), L[1] / np.hypot(L[0], L[1]), L[2] / np.hypot(L[0], L[1]), w, h, w * .5, 1.5)
    O = G(O, 2.2 * SS * u); ao = np.clip((mid - G(mid, 14. * SS * u)) / (20. * SS * u), -1, 1)
    yy = np.mgrid[0:h, 0:w][0] / base; v = (.70 * np.clip(out, -.2, 1) + .30) * (.52 + .48 * O) + .16 * ao + .08 * (1 - yy)
    v = G(v, 1.3 * SS)
    q = np.quantile(v[inn], [.09, .22, .40, .62])                                               # four edges between five tones; specks too small for a brush are left out
    def tone(k, soft, area):
        M = v > q[k]
        for m in (True, False):
            n, c = label((M == m) & inn); z = np.bincount(n.ravel()); z[0] = 1 << 30; M = np.where(z[n] < area * SS * SS * u * u, not m, M)
        return G(M.astype(float), soft * SS)
    c = np.broadcast_to(C(172, 192, 234), (h, w, 3))
    c = mix(c, C(196, 211, 244), tone(0, 3., 160)); c = mix(c, C(220, 231, 251), tone(1, 1.6, 200)); c = mix(c, C(246, 249, 255), tone(2, .55, 260)); c = mix(c, C(255, 254, 249), tone(3, 2.2, 420))
    lt = tone(2, .55, 260)
    rim = st(0, 1, (G(inn.astype(float), 3 * SS) - .5) / .28); c = mix(c, np.minimum(1, c * .5 + C(226, 238, 255) * .5), (1 - rim) * (1 - lt) * .8)   # the shaded outline catches the sky
    hz = st(.55, 1., yy); c = mix(c, C(222, 236, 255), hz * .5)                                 # towards its base it sinks into the haze
    wob = G(rng.standard_normal((h, w)), 14 * SS) ; wob /= wob.std(); a = edge * st(1.005, .90, yy + .012 * wob)
    a = st(.30, .70, edge) * st(1.0, .885, yy + .010 * wob)
    d = lambda q: q.reshape(h0, SS, w0, SS, -1).mean((1, 3)); al = d(a[..., None]); rgb = d(c * a[..., None]) / np.maximum(al, 1e-4)
    k = G(al[..., 0], 5)[..., None]; fill = np.stack([G(rgb[..., i] * al[..., 0], 5) for i in range(3)], -1) / np.maximum(k, 1e-4)   # the colour runs on past the edge, so nothing dark can creep in when it is scaled
    far = np.stack([np.full((h0, w0), x) for x in C(236, 242, 253)], -1); fill = np.where(k > 2e-3, fill, far); rgb = np.where(al > .02, rgb, fill)
    return np.clip(rgb, 0, 1), al[..., 0]

if __name__ == '__main__':
    A = np.zeros((1024, 1024, 4)); A[..., :3] = C(236, 242, 253)
    for x, y, w, h, seed, kind in BOX: rgb, a = paint(kind, w, h, seed); A[y:y + h, x:x + w, :3] = rgb; A[y:y + h, x:x + w, 3] = a
    here = os.path.dirname(os.path.abspath(__file__)); im = Image.fromarray((A * 255 + .5).astype(np.uint8), 'RGBA')
    if len(sys.argv) > 1:
        bg = Image.new('RGBA', im.size); g = np.linspace(0, 1, 1024)[:, None, None]; b = np.broadcast_to(C(92, 160, 232) * (1 - g) + C(168, 214, 250) * g, (1024, 1024, 3)); bg = Image.fromarray((b * 255).astype(np.uint8)).convert('RGBA'); bg.alpha_composite(im); bg.convert('RGB').save(sys.argv[1], quality=93)
    else: im.save(os.path.join(here, 'clouds.webp'), quality=90, alpha_quality=92, method=6, exact=True); print(os.path.getsize(os.path.join(here, 'clouds.webp')), 'bytes')
