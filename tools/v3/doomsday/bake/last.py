"""The last and greatest strike, seen between the houses: python3 last.py <out.npz> [picture ...]
A bank of burning cloud, hundreds of metres high, climbing slowly: soot on its heads, the fire showing from the creases between them.  Light and cover"""
import numpy as np, sys, time, math
from numba import njit, prange
src = open('front.py').read(); i = src.index("@njit(fastmath=True, inline='always')"); j = src.index("@njit(fastmath=True)\ndef body"); f4 = np.float32; exec(src[i:j])
OUT = sys.argv[1]; ONLY = [int(v) for v in sys.argv[2:]]; W, H = 266, 402; WX, Y0, HH = .20, -.105, .60   # what it covers: x +-.20, up from the water, .60 high
TT = [.05, .22, .45, .75, 1.10, 1.55, 2.10, 2.75, 3.50, 4.40]; DM = 420. / .75   # metres to a screen height, there
hgt = lambda t: 40. + 330. * (1 - math.exp(-t / 1.9)) + 22. * t; rad = lambda t: 60. + 150. * (1 - math.exp(-t / .8))
@njit(fastmath=True)
def body(x, y, z, t, Hh, R):   # a steep bank with towers, its foot spreading
    w = R * (1.05 - .35 * min(max(z / Hh, 0.), 1.)); tp = Hh * (.80 + .42 * (vn(x / 95. + 4.3, y / 160., t * .10) - .35)) - (x * x) / (w * 2.6); a = tp - z; b = w - math.sqrt(x * x * .42 + y * y); k = 46.; h = max(k - abs(a - b), 0.) / k; return min(a, b) - h * h * k * .25
@njit(fastmath=True)
def full(x, y, z, t, Hh, R, n):   # metres inside, and how deep in a crease this is
    e = body(x, y, z, t, Hh, R); c = 0.
    if e < -60. or e > 80.: return e, c
    zz = z - .72 * (Hh - 40.); X = x + (vn(x / 120., y / 120., zz / 120. + t * .1) - .5) * 60.; zz += (vn(x / 120. + 5, y / 120., zz / 120.) - .5) * 60.
    q = cell(X / 82., y / 82., zz / 74., t * .5); e += 44. * (.46 - q); c += .40 * q
    if n > 1: q = cell(X / 37. + 9, y / 37., zz / 34., t * .8); e += 23. * (.42 - q); c += .32 * q
    if n > 2 and -30. < e < 45.: q = cell(X / 17., y / 17. + 5, zz / 15.5, t * 1.2); e += 10.5 * (.40 - q); c += .22 * q
    if n > 3 and -14. < e < 22.: q = cell(X / 7.7, y / 7.7, zz / 7.2 + 7, t * 1.7); e += 4.6 * (.40 - q); c += .14 * q
    return e, c
@njit(parallel=True, fastmath=True)
def shoot(t, Hh, R, T0, o):
    for v in prange(H):
        for u in range(W):
            px = ((u + .5) / W * 2 - 1) * WX; py = Y0 + HH * (1 - (v + .5) / H); z = (py + .1) * DM; x = px * DM; y = -R - 45.; T = 1.; E = 0.; far = R * .8; y += 5. * (hs(u, v, 3) & 255) / 255.
            if z < -6.: continue
            while y < far and T > .006:
                e, c = full(x, y, z, t, Hh, R, 4); st = max(2.4, -e * .40)
                if e > -7.:
                    d = min(max((e + 7.) / 16., 0.), 1.); d = d * d; a = 1 - math.exp(-d * .22 * st); w = 3.5
                    nx_ = full(x + w, y, z, t, Hh, R, 3)[0] - full(x - w, y, z, t, Hh, R, 3)[0]; nz_ = full(x, y, z + w, t, Hh, R, 3)[0] - full(x, y, z - w, t, Hh, R, 3)[0]; ny_ = full(x, y + w, z, t, Hh, R, 3)[0] - full(x, y - w, z, t, Hh, R, 3)[0]; ln = 1. / math.sqrt(nx_ * nx_ + ny_ * ny_ + nz_ * nz_ + 1e-4); nz_ *= -ln; nx_ *= -ln
                    hot = T0 * (1.12 - .42 * min(z / Hh, 1.) + .5 * (vn(x / 60. + 7, y / 60., z / 55. - t * .8) - .5))   # how hot it still is here: the young foot more than the top
                    g = min(max((c - .62 + hot * .52) / .55, 0.), 1.4); em = 10. * hot * g ** 2.6 + .16 * hot * (.45 + .55 * max(-nz_, 0.)) + (.030 + .055 * hot * (1. - z / Hh * .5)) * max(.5 + .5 * nz_ - .30 * nx_, .05) * max(1.25 - 1.5 * c, .15)
                    E += T * a * em; T *= 1 - a
                y += st
            o[0, v, u] = E; o[1, v, u] = 1 - T
R_ = []; t0 = time.time()
for f, t in enumerate(TT):
    if ONLY and f not in ONLY: continue
    I = np.zeros((2, H, W), f4); shoot(t, hgt(t), rad(t), 1.38 * math.exp(-t / 8.5) + .9 * math.exp(-t / .28), I); R_.append(I); print(f, 'E p50 %.2f p95 %.2f' % (np.percentile(I[0][I[1] > .5], 50), np.percentile(I[0][I[1] > .5], 95)), '%.0fs' % (time.time() - t0), flush=True)
np.savez(OUT, o=np.stack(R_), t=TT, h=[hgt(t) for t in TT])
