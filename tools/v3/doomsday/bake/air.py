"""(the same burst in the air, for the ball) A ground burst, worked out as physics: fuel burns and swells, hot gas climbs and curls over, smoke is left behind, burning pieces fly out on their own arcs.
python3 boom.py <N> <outdir> [seed]  (box: 2 wide and deep, 2.6 high, the ground at the bottom; about 4 s of film)"""
import numpy as np, sys, time, os
from numba import njit, prange, set_num_threads
from scipy.fft import dct, dst, idct, idst
N = int(sys.argv[1]); OUT = sys.argv[2]; seed = int(sys.argv[3]) if len(sys.argv) > 3 else 3; os.makedirs(OUT, exist_ok=True); set_num_threads(4); WK = 4
LX = 2.0; h = LX / N; nx = ny = N; nz = int(round(2.6 / h / 8)) * 8; rng = np.random.default_rng(seed); f4 = np.float32
x = (np.arange(nx) + .5) * h - LX / 2; z = (np.arange(nz) + .5) * h; X, Y, Z = np.meshgrid(x, x, z, indexing='ij'); X, Y, Z = [q.astype(f4) for q in (X, Y, Z)]
print(nx, ny, nz, 'cells %.2fM' % (nx * ny * nz / 1e6))
@njit(parallel=True, fastmath=True)
def adv(q, u, v, w, dt, o, lo, hi, lim):   # one look back along the flow; lo and hi: the values around, to keep the sharper second look honest
    a, b, c = q.shape
    for i in prange(a):
        for j in range(b):
            for k in range(c):
                x = min(max(i - dt * u[i, j, k], f4(0)), f4(a - 1.001)); y = min(max(j - dt * v[i, j, k], f4(0)), f4(b - 1.001)); z = min(max(k - dt * w[i, j, k], f4(0)), f4(c - 1.001))
                I = int(x); J = int(y); K = int(z); fx = x - I; fy = y - J; fz = z - K
                p0 = q[I, J, K]; p1 = q[I, J, K + 1]; p2 = q[I, J + 1, K]; p3 = q[I, J + 1, K + 1]; p4 = q[I + 1, J, K]; p5 = q[I + 1, J, K + 1]; p6 = q[I + 1, J + 1, K]; p7 = q[I + 1, J + 1, K + 1]
                o[i, j, k] = ((p0 * (1 - fz) + p1 * fz) * (1 - fy) + (p2 * (1 - fz) + p3 * fz) * fy) * (1 - fx) + ((p4 * (1 - fz) + p5 * fz) * (1 - fy) + (p6 * (1 - fz) + p7 * fz) * fy) * fx
                if lim: lo[i, j, k] = min(p0, p1, p2, p3, p4, p5, p6, p7); hi[i, j, k] = max(p0, p1, p2, p3, p4, p5, p6, p7)
@njit(parallel=True, fastmath=True)
def fix(o, a, q, lo, hi):
    n, m, l = q.shape
    for i in prange(n):
        for j in range(m):
            for k in range(l): o[i, j, k] = min(max(a[i, j, k] + f4(.5) * (q[i, j, k] - o[i, j, k]), lo[i, j, k]), hi[i, j, k])
A, Bf, Lo, Hi = [np.empty((nx, ny, nz), f4) for _ in range(4)]
def carry(q, u, v, w, dt):
    adv(q, u, v, w, dt, A, Lo, Hi, True); adv(A, u, v, w, -dt, Bf, Lo, Hi, False); fix(Bf, A, q, Lo, Hi); return Bf.copy()
kx = (np.pi * np.arange(nx) / LX).astype(f4)[:, None, None]; ky = (np.pi * np.arange(ny) / LX).astype(f4)[None, :, None]; kz = (np.pi * np.arange(nz) / (nz * h)).astype(f4)[None, None, :]; K2 = kx * kx + ky * ky + kz * kz; K2[0, 0, 0] = 1
def C3(q, ax, inv=False):   # sines along ax, cosines along the others: walls that let nothing through
    for a in range(3): q = (dst if a == ax else dct)(q, type=2, axis=a, norm='ortho', workers=WK) if not inv else (idst if a == ax else idct)(q, type=2, axis=a, norm='ortho', workers=WK)
    return q
def project(V, src):
    F = [C3(V[a], a) for a in range(3)]; D = -C3(src, -1)
    D[1:] += kx[1:] * F[0][:-1]; D[:, 1:] += ky[:, 1:] * F[1][:, :-1]; D[:, :, 1:] += kz[:, :, 1:] * F[2][:, :, :-1]; P = -D / K2; P[0, 0, 0] = 0
    F[0][:-1] += kx[1:] * P[1:]; F[1][:, :-1] += ky[:, 1:] * P[:, 1:]; F[2][:, :, :-1] += kz[:, :, 1:] * P[:, :, 1:]
    return [C3(F[a], a, True).astype(f4) for a in range(3)]
@njit(parallel=True, fastmath=True)
def confine(u, v, w, eps, g):   # give the small whirls back what the grid takes from them
    a, b, c = u.shape; O = np.zeros((4, a, b, c), f4)
    for i in prange(1, a - 1):
        for j in range(1, b - 1):
            for k in range(1, c - 1):
                p = f4(.5) * (w[i, j + 1, k] - w[i, j - 1, k] - v[i, j, k + 1] + v[i, j, k - 1]); q = f4(.5) * (u[i, j, k + 1] - u[i, j, k - 1] - w[i + 1, j, k] + w[i - 1, j, k]); r = f4(.5) * (v[i + 1, j, k] - v[i - 1, j, k] - u[i, j + 1, k] + u[i, j - 1, k])
                O[0, i, j, k] = p; O[1, i, j, k] = q; O[2, i, j, k] = r; O[3, i, j, k] = np.sqrt(p * p + q * q + r * r)
    for i in prange(1, a - 1):
        for j in range(1, b - 1):
            for k in range(1, c - 1):
                gx = O[3, i + 1, j, k] - O[3, i - 1, j, k]; gy = O[3, i, j + 1, k] - O[3, i, j - 1, k]; gz = O[3, i, j, k + 1] - O[3, i, j, k - 1]; l = eps * g[i, j, k] / (np.sqrt(gx * gx + gy * gy + gz * gz) + f4(1e-5)); gx *= l; gy *= l; gz *= l
                p = O[0, i, j, k]; q = O[1, i, j, k]; r = O[2, i, j, k]; u[i, j, k] += gy * r - gz * q; v[i, j, k] += gz * p - gx * r; w[i, j, k] += gx * q - gy * p
def field(lo, hi, p, s):
    r = np.random.default_rng(s); n = 128; k = np.fft.fftfreq(n) * n; kz_ = np.fft.rfftfreq(n) * n; K = np.sqrt(k[:, None, None] ** 2 + k[None, :, None] ** 2 + kz_[None, None] ** 2); K[0, 0, 0] = 1
    q = np.fft.irfftn(np.fft.rfftn(r.standard_normal((n, n, n))) * K ** (-p / 2) * ((K >= lo) & (K <= hi)), s=(n, n, n), axes=(0, 1, 2)).astype(f4); q /= q.std(); ix = lambda m: (np.arange(m) * 128 // max(nx, 1)) % n
    return q[np.ix_(ix(nx), ix(ny), ix(nz))]
n1 = field(4, 30, 3., seed); n2 = field(8, 50, 2.2, seed + 1)
F = np.zeros((nx, ny, nz), f4); T = np.zeros_like(F); R = np.zeros_like(F); V = [np.zeros_like(F) for _ in range(3)]
# several charges that go off one after another, none in the middle: the ball is lopsided and lobed
CH = [(0., 0., 1.15, .15, 0.)] + [(.20 * np.cos(a) * np.sqrt(1 - q * q), .20 * np.sin(a) * np.sqrt(1 - q * q), 1.15 + .20 * q, .06 + .07 * rng.random(), .01 + .16 * rng.random()) for a, q in zip(np.arange(11) * 2.4 + rng.random(), np.linspace(-.9, .9, 11)[rng.permutation(11)])]
fired = [False] * len(CH)
def fire(c):
    d = np.sqrt((X - c[0]) ** 2 + (Y - c[1]) ** 2 + ((Z - c[2]) * 1.15) ** 2); m = 1 / (1 + np.exp(np.clip((d - c[3] * (1 + .22 * n1)) / (h * .8), -40, 40))); np.maximum(F, m, out=F); np.maximum(T, m * .75, out=T)
    dv = np.exp(-(d / (c[3] * 1.4)) ** 2) * 1.4; s = 1 / (d + .02); V[0][:] += dv * (X - c[0]) * s; V[1][:] += dv * (Y - c[1]) * s; V[2][:] += dv * (Z - c[2]) * s
# burning pieces: each flies out, falls, and leaves a trail
NP = 1; th = np.where(rng.random(NP) < .5, 0, np.pi) + (rng.random(NP) - .5) * 2.1 + np.pi * .04; el = np.arccos(rng.random(NP) ** .55 * .97); sp = 1.0 + 1.25 * rng.random(NP) ** 1.4; PP = np.c_[.05 * np.cos(th), .05 * np.sin(th), np.full(NP, .08)]; PV = np.c_[sp * np.sin(el) * np.cos(th), sp * np.sin(el) * np.sin(th), sp * np.cos(el)]; PS = .007 + .017 * rng.random(NP) ** 1.5; PB = np.full(NP, -1.)
FPS = 24; SUB = 3; dt = 1 / FPS / SUB; NF = 64; t = 0.; t0 = time.time(); GR = 1.9; CF = 5.6
KEEP = [0, 1, 2, 3, 4, 5, 6, 8, 10, 12, 14, 17, 20, 23, 27, 31, 35, 40, 45, 50, 56, 62, 69, 76, 84, 91]
for f in range(NF):
    for s in range(SUB):
        for i, c in enumerate(CH):
            if not fired[i] and t >= c[4]: fire(c); fired[i] = True
        dg = f4(dt / h); q = V; V = [carry(q[a], *q, dg) for a in range(3)]; T = carry(T, *q, dg); R = carry(R, *q, dg); F = carry(F, *q, dg)
        b = np.minimum(F, (np.clip((T - .12) * 9, 0, 1) * dt * 3.4).astype(f4)); F = F - b; T = np.minimum(T + b * 2.6, 1.6); R = R + b * 1.05
        T = T - dt * (1.05 * T ** 3 + .16 * T) - dt * .0; T = np.maximum(T, 0); R *= f4(1 - dt * .10)
        for i in range(NP):   # the pieces
            if t > PB[i] * 1.9 or PP[i, 2] < 0: continue
            PV[i, 2] -= GR * dt; PV[i] *= 1 - .55 * dt; old = PP[i].copy(); PP[i] += PV[i] * dt; n = max(1, int(np.linalg.norm(PP[i] - old) / h)); heat = max(0., 1 - t / PB[i])
            for m in range(n):
                p = old + (PP[i] - old) * (m + rng.random()) / n; r = PS[i] * (1 + .4 * rng.random()); I = ((p + [LX / 2, LX / 2, 0]) / h).astype(int); w = int(r / h * 2) + 2; sl = tuple(slice(max(0, I[a] - w), min((nx, ny, nz)[a], I[a] + w + 1)) for a in range(3))
                if min(sl[a].stop - sl[a].start for a in range(3)) < 1: continue
                d2 = (X[sl] - p[0]) ** 2 + (Y[sl] - p[1]) ** 2 + (Z[sl] - p[2]) ** 2; g = np.exp(-d2 / r / r); R[sl] = np.maximum(R[sl], g * .75); T[sl] = np.maximum(T[sl], g * 1.05 * heat)
                for a in range(3): V[a][sl] += g * (PV[i, a] * .25 - V[a][sl]) * .5
        V[2] += (dt * (3.1 * T - .16 * R)).astype(f4)
        confine(V[0], V[1], V[2], f4(dt * CF), np.minimum(1, R * 1.5 + T).astype(f4))
        dv = b / dt * 1.05; V = project(V, dv.astype(f4)); t += dt
        for a in range(3): V[a] *= f4(1 - dt * .32)
    if f in KEEP: np.savez(f'{OUT}/s{KEEP.index(f):02d}.npz', T=T.astype(np.float16), R=R.astype(np.float16), F=F.astype(np.float16), t=t)
    if f % 8 == 0: print(f, 't %.2f' % t, 'v %.2f' % max(np.abs(q).max() for q in V), 'T %.2f' % T.max(), 'R %.2f' % R.max(), 'top %.2f' % (z[np.where((R + T).max((0, 1)) > .08)[0].max()] if (R + T).max() > .08 else 0), '%.0fs' % (time.time() - t0), flush=True)
