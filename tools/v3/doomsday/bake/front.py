"""The wall of dust the fallen tower drives up the street, as the eye sees it: python3 front.py <out.npz> [W H] [picture ...]
A body with a nose and lobes, covered in rounded billows of four sizes which roll over as it comes; the light stands behind it. Its light, its cover and how far off it is, so the houses can stand in it"""
import numpy as np, sys, time, math
from numba import njit, prange
from scipy.ndimage import gaussian_filter as gf
f4 = np.float32; OUT = sys.argv[1]; W, H = [int(v) for v in (sys.argv[2:4] or (360, 360))]; ONLY = [int(v) for v in sys.argv[4:]]
yf = lambda t: 236. - 96. * t + 7.4 * t * t    # where its nose is (metres from the eye), t seconds after the tower lands
TT = [.12, .42]; 
while yf(TT[-1]) > 14 and len(TT) < 16:   # a new picture each time it looks a fifth larger, or every third of a second
    a = TT[-1]; b = a
    while b - a < .30 and yf(b) > yf(a) / 1.26: b += .01
    TT.append(round(b, 2))
TT += [round(TT[-1] + .16, 2), round(TT[-1] + .36, 2)]; print(len(TT), [(t, round(yf(t))) for t in TT])
@njit(fastmath=True, inline='always')
def hs(i, j, k): n = (i * 374761393 + j * 668265263 + k * 1274126177) & 0xffffffff; n = ((n ^ (n >> 13)) * 1274126177) & 0xffffffff; return n ^ (n >> 16)
@njit(fastmath=True)
def vn(x, y, z):
    i = int(math.floor(x)); j = int(math.floor(y)); k = int(math.floor(z)); a = x - i; b = y - j; c = z - k; a = a * a * (3 - 2 * a); b = b * b * (3 - 2 * b); c = c * c * (3 - 2 * c); h = lambda p, q, r: (hs(p, q, r) & 0xffff) / 65535.
    return ((h(i, j, k) * (1 - a) + h(i + 1, j, k) * a) * (1 - b) + (h(i, j + 1, k) * (1 - a) + h(i + 1, j + 1, k) * a) * b) * (1 - c) + ((h(i, j, k + 1) * (1 - a) + h(i + 1, j, k + 1) * a) * (1 - b) + (h(i, j + 1, k + 1) * (1 - a) + h(i + 1, j + 1, k + 1) * a) * b) * c
@njit(fastmath=True)
def cell(x, y, z, t):   # square of the distance to the nearest of the scattered, slowly wandering points
    i = int(math.floor(x)); j = int(math.floor(y)); k = int(math.floor(z)); m = 9.
    for a in range(-1, 2):
        for b in range(-1, 2):
            for c in range(-1, 2):
                n = hs(i + a, j + b, k + c); u = a + (n & 255) / 255. + i - x; v = b + (n >> 8 & 255) / 255. + j - y; w = c + (n >> 16 & 255) / 255. + k - z; q = (n >> 24) * .0246; u += .16 * math.sin(t + q); w += .16 * math.cos(t + q); d = u * u + v * v + w * w
                if d < m: m = d
    return m
@njit(fastmath=True)
def body(x, y, z, t, Y):   # metres inside the smooth body
    l = (vn(x / 15. + 3, t * .22, 5.) - .5) * 26. + (vn(x / 6.5, t * .4, 9.) - .5) * 9.; d = y - Y + l; g = min(max((y - Y) / 110., 0.), 1.); hd = 43. + 38. * (vn(x / 17. + 11, (y - .8 * Y) / 34., t * .3) - .5) + 26. * g; a = hd - z; q = max(z - 5., 0.) / 32.; b = d - 7. * q * q + 3. * math.exp(-z * .5) * 0.; k = 11.; h = max(k - abs(a - b), 0.) / k; return min(a, b) - h * h * k * .25
@njit(fastmath=True)
def full(x, y, z, t, Y, n):   # ... and with its billows
    e = body(x, y, z, t, Y)
    if e < -14. or e > 24.: return e
    yy = y - .84 * Y; zz = z - 6.5 * t; X = x + (vn(x / 21., yy / 21., zz / 21.) - .5) * 12.; zz += (vn(x / 21. + 5, yy / 21., zz / 21.) - .5) * 12.
    e += 9.5 * (.50 - cell(X / 17., yy / 17., zz / 15., t * .9)); 
    if n > 1: e += 5.6 * (.42 - cell(X / 7.9 + 9, yy / 7.9, zz / 7.4, t * 1.5))
    if n > 2 and -4. < e < 6.: e += 2.3 * (.40 - cell(X / 3.6, yy / 3.6 + 5, zz / 3.4, t * 2.2))
    if n > 3 and -2. < e < 3.: e += .95 * (.40 - cell(X / 1.65, yy / 1.65, zz / 1.6 + 7, t * 3.))
    return e
hg = 2.4; X0, Y0 = -75., 2.; nx, ny, nz = 64, 116, 62
@njit(parallel=True, fastmath=True)
def grid(t, Y, o):
    for i in prange(nx):
        for j in range(ny):
            for k in range(nz): o[i, j, k] = min(max(full(X0 + (i + .5) * hg, Y0 + (j + .5) * hg, (k + .5) * hg, t, Y, 2) / 2.4 + .3, 0.), 1.)
@njit(parallel=True, fastmath=True)
def light(R, kx, kz, ex, L):
    a, b, c = R.shape; L[:, b - 1] = 1
    for j in range(b - 2, -1, -1):
        for i in prange(a):
            for k in range(c): x = min(max(i + kx, 0.), a - 1.001); z = min(k + kz, c - 1.001); I = int(x); K = int(z); f = x - I; g = z - K; p = (L[I, j + 1, K] * (1 - f) + L[I + 1, j + 1, K] * f) * (1 - g) + (L[I, j + 1, K + 1] * (1 - f) + L[I + 1, j + 1, K + 1] * f) * g; L[i, j, k] = p * math.exp(-ex * R[i, j, k])
@njit(fastmath=True)
def tri(q, x, y, z):
    gx = min(max((x - X0) / hg - .5, 0.), nx - 1.001); gy = min(max((y - Y0) / hg - .5, 0.), ny - 1.001); gz = min(max(z / hg - .5, 0.), nz - 1.001); I = int(gx); J = int(gy); K = int(gz); f = gx - I; g = gy - J; e = gz - K
    return ((q[I, J, K] * (1 - f) + q[I + 1, J, K] * f) * (1 - g) + (q[I, J + 1, K] * (1 - f) + q[I + 1, J + 1, K] * f) * g) * (1 - e) + ((q[I, J, K + 1] * (1 - f) + q[I + 1, J, K + 1] * f) * (1 - g) + (q[I, J + 1, K + 1] * (1 - f) + q[I + 1, J + 1, K + 1] * f) * g) * e
@njit(parallel=True, fastmath=True)
def shoot(L, B, t, Y, W, H, o):
    lx, ly, lz = .026, .985, .170
    for v in prange(H):
        for u in range(W):
            q = (u + .5) / W * 2 - 1; px = (1. if q > 0 else -1.) * abs(q) ** 1.35 * .392; vy = (v + .5) / H; py = .5 - vy / .84 * .70 if vy < .84 else -.2 - (vy - .84) / .16 * .30; dx = px / .75; dz = (py + .1) / .75; T = 1.; li = 0.; am = 0.; D = 0.; y = 3.; far = min(270., (150. - 6) / dz if dz > 1e-4 else 270., -5.7 / dz if dz < -1e-4 else 270.); y += .5 * (hs(u, v, 3) & 255) / 255.
            while y < far:
                x = dx * y; z = 6 + dz * y; e = full(x, y, z, t, Y, 4); st = max(.45 + y * .0022, -e * .42)
                if e > -1.5:
                    d = min(max((e + 1.5) / 3.6, 0.), 1.); d = d * d; a = 1 - math.exp(-d * .85 * st); w = .8; D += T * a * y
                    nx_ = full(x + w, y, z, t, Y, 3) - full(x - w, y, z, t, Y, 3); nz_ = full(x, y, z + w, t, Y, 3) - full(x, y, z - w, t, Y, 3); ny_ = full(x, y + w, z, t, Y, 3) - full(x, y - w, z, t, Y, 3); ln = 1. / math.sqrt(nx_ * nx_ + ny_ * ny_ + nz_ * nz_ + 1e-4); nx_ *= -ln; ny_ *= -ln; nz_ *= -ln
                    sh = tri(L, x + lx * 4, y + ly * 4, z + lz * 4) * math.exp(-max(full(x + lx * 1.5, y + ly * 1.5, z + lz * 1.5, t, Y, 3) + .6, 0.) * .55) * math.exp(-max(full(x + lx * 4.5, y + ly * 4.5, z + lz * 4.5, t, Y, 3), 0.) * .20)
                    ao = math.exp(-max(full(x + nx_ * 3.2, y + ny_ * 3.2, z + nz_ * 3.2, t, Y, 3) + 2.0, 0.) * .42) * math.exp(-1.5 * max(tri(B, x + nx_ * 5, y + ny_ * 5, z + nz_ * 5) - .15, 0.))
                    li += T * a * sh; am += T * a * ao * (.30 + .52 * max(nz_, 0.) + .18 * nz_ + .22 * max(-nx_ * .8 - ny_ * .5, 0.)); T *= 1 - a
                if T < .006: break
                y += st
            o[0, v, u] = li; o[1, v, u] = am; o[2, v, u] = 1 - T; o[3, v, u] = D / max(1 - T, 1e-3)
R_ = []; t0 = time.time()
for f, t in enumerate(TT):
    if ONLY and f not in ONLY: continue
    Y = yf(t); B = np.zeros((nx, ny, nz), f4); grid(t, Y, B); L = np.ones_like(B); light(B, .026 / .985, .170 / .985, hg * .16, L); I = np.zeros((4, H, W), f4); shoot(L, gf(B, 1.3), t, Y, W, H, I); R_.append(I); print(f, '%.0fs' % (time.time() - t0), flush=True)
np.savez(OUT, o=np.stack(R_), t=[TT[f] for f in (ONLY or range(len(TT)))], Y=[yf(TT[f]) for f in (ONLY or range(len(TT)))])
