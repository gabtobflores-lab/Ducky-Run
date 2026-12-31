"""The sea of clouds of the Golden Hour, computed as a real volume: light is marched through it from the low sun, scattered several times, and once from the sky above.
Seen from above the deck, facing the sun. Written: linear arrays [layer][y][x][4] = light of the sun while it is still up, light of the sun at the horizon, light of the sky, how solid.
Layers: 0 far (the horizon and the towers), 1 the middle of the deck, 2 near, 3 the high clouds overhead. The game colours them live (tools/v3/golden/sky.glsl).
Usage: Q=1 N=2 OUT=/tmp/x/ python3 tools/clouds/sea.py (about 12 minutes), then sea_pack.py"""
import numpy as np, sys, time, os
from numba import njit, prange
OUT = os.environ.get('OUT', './'); Q = float(os.environ.get('Q', '.3'))  # Q: how fine, 1 = 1850 px for the height of the screen
HZ = .68; ASP = .86; K = 1.12; SX = .12 * .46  # horizon, width in heights, field of view, where the sun is (from the middle)
Y0 = .40  # the picture starts here (of the height)

def worley(n, c, rng):  # tileable, n^3 with c^3 cells; inverted: 1 at the points
    pts = rng.random((c, c, c, 3)).astype(np.float32); return _w(n, c, pts)
@njit(parallel=True, fastmath=True, cache=True)
def _w(n, c, pts):
    o = np.empty((n, n, n), np.float32)
    for i in prange(n):
        for j in range(n):
            for k in range(n):
                x, y, z = i / n * c, j / n * c, k / n * c; a, b, d = int(x), int(y), int(z); m = 9.
                for u in range(-1, 2):
                    for v in range(-1, 2):
                        for w in range(-1, 2):
                            q = pts[(a + u) % c, (b + v) % c, (d + w) % c]; e = (a + u + q[0] - x) ** 2 + (b + v + q[1] - y) ** 2 + (d + w + q[2] - z) ** 2
                            if e < m: m = e
                o[i, j, k] = max(0., 1. - np.sqrt(m))
    return o
def value(n, c, rng):  # tileable smooth noise
    g = rng.random((c, c, c)).astype(np.float32); t = np.arange(n) / n * c; i = t.astype(int); f = t - i; f = f * f * f * (f * (f * 6 - 15) + 10); j = (i + 1) % c
    a = g[i][:, i][:, :, i]; F = f.astype(np.float32); X, Y, Z = F[:, None, None], F[None, :, None], F[None, None, :]
    L = lambda A, B, t: A + (B - A) * t; G = lambda p, q, r: g[p][:, q][:, :, r]
    return L(L(L(G(i, i, i), G(j, i, i), X), L(G(i, j, i), G(j, j, i), X), Y), L(L(G(i, i, j), G(j, i, j), X), L(G(i, j, j), G(j, j, j), X), Y), Z)
def noises():
    p = OUT + 'noise.npz'
    if os.path.exists(p): d = np.load(p); return d['a'], d['b'], d['c']
    r = np.random.default_rng(11); n = 128
    v = sum(value(n, c, r) * w for c, w in ((4, .5), (8, .25), (16, .125), (32, .0625))) / .9375
    w = worley(n, 5, r) * .60 + worley(n, 11, r) * .27 + worley(n, 23, r) * .13; w = (w - w.min()) / (w.max() - w.min()); v = (v - v.min()) / (v.max() - v.min())
    a = np.clip(w * .72 + v * .42 - .06, 0, 1).astype(np.float32)          # big billows, cauliflower
    b = worley(n, 7, r) * .55 + worley(n, 15, r) * .30 + worley(n, 31, r) * .15; b = ((b - b.min()) / (b.max() - b.min())).astype(np.float32)  # small billows, for the edges
    c = v.astype(np.float32); np.savez(p, a=a, b=b, c=c); return a, b, c

@njit(fastmath=True, inline='always')
def tri(T, x, y, z):
    n = T.shape[0]; x *= n; y *= n; z *= n; i, j, k = int(np.floor(x)), int(np.floor(y)), int(np.floor(z)); f, g, h = x - i, y - j, z - k; m = n - 1
    a, b, c, d, e, l = i & m, j & m, k & m, (i + 1) & m, (j + 1) & m, (k + 1) & m
    return ((T[a, b, c] * (1 - f) + T[d, b, c] * f) * (1 - g) + (T[a, e, c] * (1 - f) + T[d, e, c] * f) * g) * (1 - h) + ((T[a, b, l] * (1 - f) + T[d, b, l] * f) * (1 - g) + (T[a, e, l] * (1 - f) + T[d, e, l] * f) * g) * h

# towers: heaps of round heads piled on each other, wide at the foot, the highest ones small (x, z, how wide, how high; camera at 0, 1, 0; the deck's top about 0)
def towers():
    r = np.random.default_rng(int(os.environ.get('TS', '5'))); L = []
    for x, z, w, h, n in ((-5.3, 21., 3.0, 3.1, 34), (-2.6, 30., 2.2, 1.3, 16), (7.6, 33., 3.9, 3.5, 34), (3.6, 46., 2.6, 1.3, 14), (-12.5, 27., 4.2, 4.6, 34), (18.5, 40., 5.2, 5.4, 34), (-7.4, 52., 4.4, 2.6, 18), (14.5, 66., 6.5, 4.4, 24), (1.2, 84., 6., 2.2, 16), (-15., 92., 9., 4.6, 22), (27., 100., 11., 7.0, 24), (-42., 100., 13., 9.0, 24), (-2.5, 9.8, 1.3, .50, 12), (3.4, 13.4, 1.7, .75, 12)):
        for q in range(n):
            k = (q + .5) / n; f = 1 - k ** 1.25; a = r.random() * 6.28; d = r.random() ** .6 * w * (.95 * f + .10); R = w * (.20 + .26 * f) * (.75 + .5 * r.random()); L.append((x + np.cos(a) * d, k ** .9 * h - R * .45, z + np.sin(a) * d * .8, R))
    return np.array(L, np.float64)
TW = towers(); HX = float(os.environ.get('HX', '21'))
@njit(fastmath=True, inline='always')
def dens(A, B, C, TW, x, y, z, fine):
    lf = min(1., 14. / (z + 1e-3)); l2 = min(1., 5. / (z + 1e-3))
    h = -.42 + .62 * tri(C, x * .035 + .3, .5, z * .035) + .30 * tri(C, x * .11, .2, z * .11 + .4)  # long swells of the deck
    s = (h - y) / .55
    if y > -.6 and s < 1.6:
        b = 0.
        for i in range(TW.shape[0]):
            R = TW[i, 3]; dz = z - TW[i, 2]
            if dz > R * 1.3 or dz < -R * 1.3: continue
            dx, dy = x - TW[i, 0], y - TW[i, 1]; q = (dx * dx + dy * dy + dz * dz) / (R * R)
            if q < 1.69: b = max(b, (1.3 - np.sqrt(q)) * min(2.2, R * 1.5))
        if b > 0.: s = max(s, -.25) + b
    if s <= -.25: return 0.
    if s > 1.6: s = 1.6
    n = tri(A, x * .155, y * .17 + .13, z * .155); d = n + s * .62 - .72
    if d <= 0.: return 0.
    if fine:
        e = tri(B, x * .52, y * .52, z * .52); d -= (.45 + (.55 - e) * lf) * .27 * max(0., 1. - d * 1.35)
        e2 = tri(B, x * 1.9 + .3, y * 1.9, z * 1.9); d -= (.5 + (.5 - e2) * l2) * .115 * max(0., 1. - d * 2.0); l3 = min(1., 3. / (z + 1e-3))
        if l3 > .25: d -= (.5 - tri(B, x * 5.3 + .1, y * 5.3 + .6, z * 5.3)) * l3 * .05 * max(0., 1. - d * 2.0)
        if d <= 0.: return 0.
    else: d -= .15 * max(0., 1. - d * 1.35)
    return min(1., max(0., d) * 8.)
@njit(fastmath=True, inline='always')
def high(A, B, C, TW, x, y, z, fine):  # the clouds far overhead: long streets of small soft heaps, combed by the wind toward the sun, with clear sky between them
    k = 1. - ((y - 3.4) / .20) ** 2
    if k <= 0.: return 0.
    X = x + HX - .11 * z + .35 * tri(C, x * .07, .4, z * .05); c = tri(C, X * .105 + .37, .7, z * .017 + .2) * .72 + tri(C, X * .23, .1, z * .05) * .28
    n = tri(A, X * .30, y * .30, z * .115 + .3) * .55 + tri(B, X * .42, y * .4, z * .20) * .45; d = n * .62 + c * 1.25 - .98 - (1. - k) * .20
    if fine: d -= (1. - tri(B, X * 1.1, y, z * .55)) * .07
    if d <= 0.: return 0.
    return min(1., d * 2.4) * .42
@njit(fastmath=True, inline='always')
def hg(c, g): return (1 - g * g) / (4 * np.pi * (1 + g * g - 2 * g * c) ** 1.5)
@njit(fastmath=True, inline='always')
def tau(A, B, C, TW, x, y, z, L, SG, up):  # how much cloud stands between here and the light
    t = 0.; s = .045; q = s * .5
    for i in range(9):
        X, Y, Z = x + L[0] * q, y + L[1] * q, z + L[2] * q
        if up == 0: t += dens(A, B, C, TW, X, Y, Z, i < 4) * s
        else: t += high(A, B, C, TW, X, Y, Z, 0) * s
        q += s * .5; s *= 1.62; q += s * .5
        if up == 0 and Y > 7.: break
    return t * SG
@njit(parallel=True, fastmath=True, cache=True)
def deck(A, B, C, TW, w, h, HZ, ASP, K, Y0, L1, L2, cut, SEED):
    o = np.zeros((3, h, w, 4), np.float32); SG = 13.
    for j_ in prange(h):
        j = j_ * 7919 % h  # (the far rows are the slow ones: shared out evenly)
        for i in range(w):
            u = (i + .5) / w * ASP - ASP / 2; v = Y0 + (j + .5) / h * (1 - Y0); dx, dy, dz = u * K, -(v - HZ) * K, 1.; ln = np.sqrt(dx * dx + dy * dy + 1.); jx = ((i * 73856093 ^ j * 19349663 ^ SEED) % 1009) / 1009.
            c1 = (dx * L1[0] + dy * L1[1] + dz * L1[2]) / ln; c2 = (dx * L2[0] + dy * L2[1] + dz * L2[2]) / ln
            z = 1.7; T = np.ones(3); z += .02 * z * jx; ins = False; emp = 0
            while z < 230.:
                st = (.0085 + .00003 * z) * z; y = 1. + dy * z
                if y < -1.7 or (dy > 0 and y > 7.): break
                x = dx * z; d = dens(A, B, C, TW, x, y, z, True) if y < 6.5 else 0.
                if d > 0. and not ins:
                    ins = True; z -= st * .8; continue
                if d > 0.:
                    st *= .34; t1 = tau(A, B, C, TW, x, y, z, L1, SG, 0); t2 = tau(A, B, C, TW, x, y, z, L2, SG, 0); ab = 0.; s = .16
                    for q in range(3): ab += dens(A, B, C, TW, x, y + s, z, False) * s; s *= 2.1
                    e1 = e2 = 0.; a_, b_, g_ = 1., 1., .72
                    for q in range(4): e1 += b_ * np.exp(-t1 * a_) * hg(c1, g_); e2 += b_ * np.exp(-t2 * a_) * hg(c2, g_); a_ *= .38; b_ *= .56; g_ *= .52
                    pw = 1. - .55 * np.exp(-d * 2.6); am = .20 + .80 * np.exp(-ab * 2.4); a = 1. - np.exp(-d * SG * st * ln)
                    for k in range(3):
                        lo, hi = cut[k, 0], cut[k, 1]; f = min(1., max(0., (z - lo) / (.12 * lo + 1e-6))) * min(1., max(0., (hi - z) / (.10 * hi)))
                        if f <= 0.: continue
                        ak = a * f; m = T[k] * ak; o[k, j, i, 0] += m * e1 * pw; o[k, j, i, 1] += m * e2 * pw; o[k, j, i, 2] += m * am; T[k] *= 1. - ak
                    if T[0] < .003 or (T[2] < .003 and z > cut[2, 1]) and T[1] < .003 and z > cut[1, 1] and T[0] < .003: break
                    z += st; emp = 0
                else: z += st * (.34 if ins and emp < 6 else 1.2); emp += 1; ins = ins and emp < 6
            for k in range(3): o[k, j, i, 3] = 1. - T[k]
    return o
@njit(parallel=True, fastmath=True, cache=True)
def sheet(A, B, C, TW, w, h, H1, HZ, ASP, K, L1, L2, SEED):
    o = np.zeros((h, w, 4), np.float32); SG = 7.
    for j_ in prange(h):
        j = j_ * 7919 % h  # (the far rows are the slow ones: shared out evenly)
        for i in range(w):
            u = (i + .5) / w * ASP - ASP / 2; v = (j + .5) / h * H1; dx, dy = u * K, -(v - HZ) * K; ln = np.sqrt(dx * dx + dy * dy + 1.); c1 = (dx * L1[0] + dy * L1[1] + L1[2]) / ln; c2 = (dx * L2[0] + dy * L2[1] + L2[2]) / ln
            z0, z1 = 2.2 / dy, 2.6 / dy; T = 1.; n = 26; jx = ((i * 73856093 ^ j * 19349663 ^ SEED) % 1009) / 1009.
            for q in range(n):
                z = z0 + (z1 - z0) * (q + jx) / n; x, y = dx * z, 1. + dy * z; d = high(A, B, C, TW, x, y, z, 1)
                if d <= 0.: continue
                t1 = tau(A, B, C, TW, x, y, z, L1, SG, 1); t2 = tau(A, B, C, TW, x, y, z, L2, SG, 1); e1 = e2 = 0.; a_, b_, g_ = 1., 1., .60
                for r in range(4): e1 += b_ * np.exp(-t1 * a_) * hg(c1, g_); e2 += b_ * np.exp(-t2 * a_) * hg(c2, g_); a_ *= .4; b_ *= .58; g_ *= .5
                a = 1. - np.exp(-d * SG * (.4 / n) * ln / max(dy, .05) * 1.); m = T * a; o[j, i, 0] += m * e1; o[j, i, 1] += m * e2; o[j, i, 2] += m * (.45 + .55 * (y - 3.2) / .4); T *= 1. - a
            o[j, i, 3] = 1. - T
    return o
def sun(e, x): v = np.array([x * K, np.tan(np.radians(e)), 1.]); return v / np.linalg.norm(v)
if __name__ == '__main__':
    A, B, C = noises(); t = time.time(); px = 1850 * Q; w = round(ASP * px); h = round((1 - Y0) * px); n = int(os.environ.get('N', '1')); L1, L2 = sun(9.5, SX), sun(1.6, SX)
    cut = np.array([[15., 1e9], [6.2, 17.5], [.1, 7.0]]); D = sum(deck(A, B, C, TW, w, h, HZ, ASP, K, Y0, L1, L2, cut, 7919 * (s + 1)) for s in range(n)) / n; print('deck', w, h, round(time.time() - t, 1)); t = time.time()
    H1 = .62; hw, hh = round(ASP * px * .55), round(H1 * px * .55); U = sum(sheet(A, B, C, TW, hw, hh, H1, HZ, ASP, K, L1, L2, 104729 * (s + 1)) for s in range(n * 2)) / (n * 2); print('high', hw, hh, round(time.time() - t, 1))
    np.savez(OUT + os.environ.get('NAME', 'sea') + '.npz', D=D, U=U)
