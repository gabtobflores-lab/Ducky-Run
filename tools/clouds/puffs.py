"""The clouds we fly through between two events, computed as real volumes: six heaps of round heads, each lit three times (a sun in front of us, a sun behind the cloud, the sky above).
Written: one see-through picture, 3 x 2 clouds; r, g, b = the three lights, a = how solid.
Usage: N=2 OUT=/tmp/x/ python3 tools/clouds/puffs.py (about a minute), then puffs_pack.py"""
import numpy as np, sys, os, time
from numba import njit, prange
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sea import noises, tri, hg
OUT = os.environ.get('OUT', './'); PX = int(os.environ.get('PX', '512')); AS = .66; NN = int(os.environ.get('N', '1'))

def heap(seed, wide, tall, n):  # a few great heads grown into one body, smaller ones budding out of them, and smaller ones out of those
    r = np.random.default_rng(seed); L = [(((q + .5) / n - .5) * wide * 1.15 + r.normal() * .03, r.normal() * .05 * tall + tall * .30 * np.cos(((q + .5) / n - .5) * 2.6), r.normal() * .08, .30 * (.8 + .4 * r.random()) * (1.12 - abs((q + .5) / n - .5) * .75)) for q in range(n)]; G = L
    for cnt, k0, k1 in ((n * 4, .42, .68), (n * 11, .34, .58)):
        N = []
        while len(N) < cnt:
            b = G[int(r.random() * len(G))]; v = r.normal(size=3); v /= np.linalg.norm(v)
            if v[1] < -.55 or v[2] > .5: continue
            N.append((b[0] + v[0] * b[3] * .78, b[1] + v[1] * b[3] * .78, b[2] + v[2] * b[3] * .78, b[3] * (k0 + (k1 - k0) * r.random())))
        L = L + N; G = N
    A = np.array(L); lo = (A[:, :3] - A[:, 3:]).min(0); hi = (A[:, :3] + A[:, 3:]).max(0); A[:, :2] -= (lo + hi)[:2] / 2; s = min(.93 / ((hi - lo)[0] / 2), .93 * AS / ((hi - lo)[1] / 2)); return A * s

@njit(fastmath=True, inline='always')
def dens(A, B, H, o, x, y, z, fine):
    b = 0.; x0, y0, z0 = x, y, z; x += (tri(A, x0 * .8 + o, y0 * .8, z0 * .8) - .5) * .17; y += (tri(A, x0 * .8, y0 * .8 + o, z0 * .8 + .5) - .5) * .17; z += (tri(B, x0 * .7 + .5, y0 * .7, z0 * .7 + o) - .5) * .12
    for i in range(H.shape[0]):
        R = H[i, 3]; dx = x - H[i, 0]; dy = y - H[i, 1]; dz = z - H[i, 2]; M = R * 1.3
        if dx > M or dx < -M or dy > M or dy < -M or dz > M or dz < -M: continue
        b = max(b, (1.3 - np.sqrt(dx * dx + dy * dy + dz * dz) / R) * min(1., .55 + R * 1.6))
    if b <= .004: return 0.
    n = tri(A, x * .62 + o, y * .62 + o * .7, z * .62); d = b * 1.35 + n * .62 - .86
    if d <= 0.: return 0.
    d -= (.62 - tri(B, x * .95 + o, y * .95, z * .95 + o)) * .52 * max(0., 1. - d * .8)
    if d <= 0.: return 0.
    if fine:
        d -= (.60 - tri(B, x0 * 2.3, y * 2.3 + o, z * 2.3)) * .30 * max(0., 1. - d * 1.); d -= (.62 - tri(A, x * 4.6, y * 4.6, z * 4.6 + o)) * .20 * max(0., 1. - d * 1.3)
        if d <= 0.: return 0.
    return min(1., max(0., d) * 3.6)
@njit(fastmath=True, inline='always')
def tau(A, B, H, o, x, y, z, L, SG):
    t = 0.; s = .028; q = s * .5
    for i in range(8):
        t += dens(A, B, H, o, x + L[0] * q, y + L[1] * q, z + L[2] * q, i < 3) * s; q += s * .5; s *= 1.55; q += s * .5
    return t * SG
@njit(parallel=True, fastmath=True, cache=True)
def cloud(A, B, H, o, n, L1, L2, L3, SEED):
    hh = int(n * .66); O = np.zeros((hh, n, 5), np.float32); SG = 17.; m = 150; st = 2.2 / m
    for j_ in prange(hh):
        j = j_ * 7919 % hh
        for i in range(n):
            x = (i + .5) / n * 2 - 1; y = hh / n - (j + .5) / n * 2; jx = ((i * 73856093 ^ j * 19349663 ^ SEED) % 1009) / 1009.; T = 1.; c1 = -L1[2]; c2 = L2[2]
            for q in range(m):
                z = -1.1 + (q + jx) * st; X = x * (1 + .10 * z); Y = y * (1 + .10 * z); d = dens(A, B, H, o, X, Y, z, True)
                if d <= 0.: continue
                t1 = tau(A, B, H, o, X, Y, z, L1, SG); t2 = tau(A, B, H, o, X, Y, z, L2, SG); t3 = tau(A, B, H, o, X, Y, z, L3, SG); e1 = e2 = 0.; a_, b_, g_ = 1., 1., .70
                for r in range(4): e1 += b_ * np.exp(-t1 * a_) * hg(-L1[2] * -1., g_ * .3); e2 += b_ * np.exp(-t2 * a_) * hg(L2[2], g_); a_ *= .40; b_ *= .55; g_ *= .52
                e3 = .30 * np.exp(-t3 * .55) + .70 * np.exp(-t3 * .16); pw = 1. - .50 * np.exp(-d * 2.4); a = 1. - np.exp(-d * SG * st); w = T * a; O[j, i, 0] += w * e1 * pw; O[j, i, 1] += w * e2 * pw; O[j, i, 2] += w * e3; T *= 1. - a
                if T < .003: break
            O[j, i, 3] = 1. - T; th = 0.
            for q in range(m):
                z = -1.1 + (q + jx) * st; th += dens(A, B, H, o, x * (1 + .10 * z), y * (1 + .10 * z), z, True)
            O[j, i, 4] = th * SG * st
    return O
if __name__ == '__main__':
    A, B, C = noises(); t = time.time(); N = lambda *v: np.array(v) / np.linalg.norm(v); L1, L2, L3 = N(-.45, .62, -.64), N(.10, .30, 1.), N(0., 1., -.12)
    KIND = [(3, 1.15, .8, 5), (8, .85, 1.2, 4), (21, 1.35, .6, 6), (34, .7, 1.2, 4), (47, 1.05, .9, 5), (61, 1.4, .8, 6)]
    R = [sum(cloud(A, B, heap(s, w, h, n), s * .13, PX, L1, L2, L3, 7919 * (k + 1)) for k in range(NN)) / NN for s, w, h, n in KIND]; print(round(time.time() - t, 1), 's'); np.savez(OUT + os.environ.get('NAME', 'puffs') + '.npz', R=np.array(R))
