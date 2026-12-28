"""Looks at the burst from the street: python3 shoot.py <dir> <out.npy> [W H] : three pictures a moment: the light it makes itself, the light of the horizon on it, how much it covers"""
import numpy as np, sys, glob, time
from numba import njit, prange
from scipy.ndimage import gaussian_filter, zoom
f4 = np.float32; D = sys.argv[1]; OUT = sys.argv[2]; W, H = [int(v) for v in (sys.argv[3:5] or (240, 270))]
@njit(parallel=True, fastmath=True)
def shade(S, sx, sz, k, o):   # light from behind and a little to the side, sheet by sheet towards the eye (y falls)
    a, b, c = S.shape
    for j in range(b - 2, -1, -1):
        for i in prange(a):
            for l in range(c):
                x = min(max(i + sx, f4(0)), f4(a - 1.001)); z = min(max(l + sz, f4(0)), f4(c - 1.001)); I = int(x); K = int(z); fx = x - I; fz = z - K
                p = (o[I, j + 1, K] * (1 - fz) + o[I, j + 1, K + 1] * fz) * (1 - fx) + (o[I + 1, j + 1, K] * (1 - fz) + o[I + 1, j + 1, K + 1] * fz) * fx; o[i, j, l] = p * np.exp(-k * S[i, j, l])
@njit(parallel=True, fastmath=True)
def march(S, E, Lk, k, W, H, o):
    a, b, c = S.shape
    for y in prange(H):
        for x in range(W):
            X = (x + f4(.5)) / W * a - f4(.5); Z = (H - y - f4(.5)) / H * c - f4(.5); X = min(max(X, f4(0)), f4(a - 1.001)); Z = min(max(Z, f4(0)), f4(c - 1.001)); I = int(X); K = int(Z); fx = X - I; fz = Z - K; w0 = (1 - fx) * (1 - fz); w1 = (1 - fx) * fz; w2 = fx * (1 - fz); w3 = fx * fz; T = f4(1); e = f4(0); l = f4(0)
            for j in range(b):
                s = S[I, j, K] * w0 + S[I, j, K + 1] * w1 + S[I + 1, j, K] * w2 + S[I + 1, j, K + 1] * w3
                if s < 1e-4: continue
                q = 1 - np.exp(-k * s); e += T * q * (E[I, j, K] * w0 + E[I, j, K + 1] * w1 + E[I + 1, j, K] * w2 + E[I + 1, j, K + 1] * w3); l += T * q * (Lk[I, j, K] * w0 + Lk[I, j, K + 1] * w1 + Lk[I + 1, j, K] * w2 + Lk[I + 1, j, K + 1] * w3); T *= 1 - q
                if T < .004: break
            o[0, y, x] = e; o[1, y, x] = l; o[2, y, x] = 1 - T
R = []; Ts = []; t0 = time.time()
for f in sorted(glob.glob(D + '/s*.npz')):
    q = np.load(f); T, d = q['T'].astype(f4), q['R'].astype(f4); n = T.shape[0]; h = 2. / n; S = np.clip(d - .015, 0, 3) * 1.0 + np.clip(T - .10, 0, 2) * .55 + np.clip(q['F'].astype(f4), 0, 1) * .8
    B = np.clip((T - .16) / .84, 0, 2) ** 1.9 * 3.2   # how brightly it glows
    G = B * np.minimum(S, 1.); gl = sum(gaussian_filter(G, s * n / 144, truncate=2.5) * w for s, w in ((2.2, .9), (6, 1.5), (15, 2.6))).astype(f4)   # its own light, scattered about inside the smoke
    k = f4(h * 34); sh = np.ones_like(S); shade(S, f4(.30), f4(.12), f4(h * 11), sh); sh = sh * .9 + .1 * np.exp(-np.cumsum(S[:, :, ::-1], 2)[:, :, ::-1] * h * 6)
    o = np.empty((3, H, W), f4); march(S, B + gl * .55, sh, k, W, H, o); R.append(o); Ts.append(float(q['t']))
np.savez(OUT, top=h * T.shape[2], o=np.stack(R), t=np.array(Ts)); print(len(R), 'pictures', '%.0fs' % (time.time() - t0), np.stack(R)[:, 0].max((1, 2)).round(1))
