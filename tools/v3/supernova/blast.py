"""The Supernova's blast, made here from nothing but numbers, in three layers the sky then moves, lights and colours (sky.glsl):
   web    the shell: a crumpled, see-through skin of some forty million points; where it folds over itself it glows, as real remnants do
   flame  the tongues peeling off the young blast: gas carried through a turbulent flow
   heart  the cloud inside: billows in the same flow, lit from within, dark in their creases
   python3 blast.py <out dir> 1024 web; python3 blast.py <out dir> 512 flame,heart; python3 blast.py <out dir> 512 none blast.webp      each picture spans -E..E, the shell's radius being 1 */
"""
import sys, os, numpy as np, numba as nb
from PIL import Image
OUT = sys.argv[1]; T = int(sys.argv[2]) if len(sys.argv) > 2 else 512; WHAT = sys.argv[3].split(',') if len(sys.argv) > 3 else ['web', 'flame', 'heart']; E = 1.42; N = 160
def field(seed, k0, k1, p):  # smooth random numbers in a box that closes on itself: waves k0..k1, falling off as k^-p
    r = np.random.default_rng(seed); f = np.fft.rfftn(r.standard_normal((N, N, N), 'f')); a = np.fft.fftfreq(N, 1 / N); k = np.sqrt(a[:, None, None] ** 2 + a[None, :, None] ** 2 + np.fft.rfftfreq(N, 1 / N)[None, None] ** 2)
    f *= np.where((k >= k0) & (k <= k1), np.maximum(k, 1.) ** -p, 0); v = np.fft.irfftn(f, (N, N, N), axes=(0, 1, 2)).astype('f'); return v / v.std()
def grad(v): return np.stack([(np.roll(v, -1, i) - np.roll(v, 1, i)) * .5 for i in range(3)], -1)
def ball(c):  # a flow's mean drift over the part of the box the blast fills
    a = (np.arange(N) + .5) / N; r = np.sqrt((a[:, None, None] - .3) ** 2 + (a[None, :, None] - .3) ** 2 + (a[None, None] - .3) ** 2); return c[r < .2].mean(0)
def curl(s, k0, k1, p):
    g = [grad(field(s + i, k0, k1, p)) for i in range(3)]; c = np.stack([g[2][..., 1] - g[1][..., 2], g[0][..., 2] - g[2][..., 0], g[1][..., 0] - g[0][..., 1]], -1); c /= c.std(); return (c - ball(c)).astype('f')
unit = lambda g: (g / g.std()).astype('f')
@nb.njit(fastmath=True, inline='always')
def at(v, x, y, z):
    x = x * N; y = y * N; z = z * N; a = np.floor(x); b = np.floor(y); c = np.floor(z); fx = x - a; fy = y - b; fz = z - c; i = int(a) % N; j = int(b) % N; k = int(c) % N; i1 = (i + 1) % N; j1 = (j + 1) % N; k1 = (k + 1) % N
    return ((v[i, j, k] * (1 - fx) + v[i1, j, k] * fx) * (1 - fy) + (v[i, j1, k] * (1 - fx) + v[i1, j1, k] * fx) * fy) * (1 - fz) + ((v[i, j, k1] * (1 - fx) + v[i1, j, k1] * fx) * (1 - fy) + (v[i, j1, k1] * (1 - fx) + v[i1, j1, k1] * fx) * fy) * fz
@nb.njit(fastmath=True, inline='always')
def at3(v, x, y, z):
    x = x * N; y = y * N; z = z * N; a = np.floor(x); b = np.floor(y); c = np.floor(z); fx = x - a; fy = y - b; fz = z - c; i = int(a) % N; j = int(b) % N; k = int(c) % N; i1 = (i + 1) % N; j1 = (j + 1) % N; k1 = (k + 1) % N
    w0 = (1 - fx) * (1 - fy) * (1 - fz); w1 = fx * (1 - fy) * (1 - fz); w2 = (1 - fx) * fy * (1 - fz); w3 = fx * fy * (1 - fz); w4 = (1 - fx) * (1 - fy) * fz; w5 = fx * (1 - fy) * fz; w6 = (1 - fx) * fy * fz; w7 = fx * fy * fz
    g = lambda q: v[i, j, k, q] * w0 + v[i1, j, k, q] * w1 + v[i, j1, k, q] * w2 + v[i1, j1, k, q] * w3 + v[i, j, k1, q] * w4 + v[i1, j, k1, q] * w5 + v[i, j1, k1, q] * w6 + v[i1, j1, k1, q] * w7
    return g(0), g(1), g(2)
@nb.njit(fastmath=True, inline='always')
def ss(a, b, x):
    t = min(1., max(0., (x - a) / (b - a))); return t * t * (3 - 2 * t)
# ------------------------------------------------------------------ the web
@nb.njit(parallel=True, fastmath=True)
def web(M, S, E, lo, g1, g2, g3, pat, D, r0, seed):
    P = 8; out = np.zeros((P, S, S), 'f'); G = np.pi * (3 - 5 ** .5)
    for t in nb.prange(P):
        for m in range(t, M, P):
            z = 1 - 2 * (m + .5) / M; q = np.sqrt(1 - z * z); f = m * G; x = q * np.cos(f); y = q * np.sin(f); ox = .5 + seed; c = .22
            a, b, d = x * c + ox, y * c + .5, z * c + .5; h = at(lo, a, b, d); u = at3(g1, a, b, d); v = at3(g2, a, b, d); w = at3(g3, a, b, d)
            dx = D * (.110 * u[0] + .046 * v[0] + .016 * w[0]); dy = D * (.110 * u[1] + .046 * v[1] + .016 * w[1]); dz = D * (.110 * u[2] + .046 * v[2] + .016 * w[2])
            k = (dx * x + dy * y + dz * z) * .62; r = r0 * (1 + .034 * h); X = x * r + dx - k * x; Y = y * r + dy - k * y      # mostly sliding along the skin, gathering into threads and knots
            br = ss(-.7, 1.9, at(pat, a, b, d)); br = .10 + 1.5 * br * br
            i = (X / E * .5 + .5) * S - .5; j = (.5 - Y / E * .5) * S - .5; i0 = int(np.floor(i)); j0 = int(np.floor(j))
            if i0 < 0 or j0 < 0 or i0 >= S - 1 or j0 >= S - 1: continue
            i -= i0; j -= j0; out[t, j0, i0] += br * (1 - i) * (1 - j); out[t, j0, i0 + 1] += br * i * (1 - j); out[t, j0 + 1, i0] += br * (1 - i) * j; out[t, j0 + 1, i0 + 1] += br * i * j
    return out.sum(0)
# ------------------------------------------------------------------ gas, traced back through the flow to where it began
@nb.njit(parallel=True, fastmath=True)
def gas(S, E, kind, age, lo, big, mid, fine, tex, tex2, NZ):
    I = np.zeros((S, S), 'f'); O = np.zeros((S, S), 'f')
    for j in nb.prange(S):
        for i in range(S):
            x0 = ((i + .5) / S * 2 - 1) * E; y0 = (1 - (j + .5) / S * 2) * E; jt = (52.9829189 * ((.06711056 * i + .00583715 * j) % 1.)) % 1.; tr = 1.; acc = 0.
            for k in range(NZ):
                z0 = (1 - (k + jt) / NZ * 2) * E; x, y, z = x0, y0, z0; R = np.sqrt(x * x + y * y + z * z)
                if R > E: continue
                edge = 1 - ss(E * .86, E, R)
                n = 14
                for s in range(n):
                    r = np.sqrt(x * x + y * y + z * z) + 1e-6; c = .22; a = at3(big, x * c + .3, y * c + .3, z * c + .3); b = at3(mid, x * c + .3, y * c + .3, z * c + .3); d = at3(fine, x * c + .3, y * c + .3, z * c + .3); h = at(lo, x / r * c * .9 + .7, y / r * c * .9 + .7, z / r * c * .9 + .7); ru = ss(.18, .8, r)
                    if kind == 0: A = age / n; vr = .20 * (h * .9 + .15) * ru; k1, k2, k3 = .21, .150, .055
                    else: A = age / n; vr = .07 * h * ru; k1, k2, k3 = .10, .120, .062
                    x -= A * (x / r * vr + ru * (k1 * a[0] + k2 * b[0] + k3 * d[0])); y -= A * (y / r * vr + ru * (k1 * a[1] + k2 * b[1] + k3 * d[1])); z -= A * (z / r * vr + ru * (k1 * a[2] + k2 * b[2] + k3 * d[2]))
                r = np.sqrt(x * x + y * y + z * z); c = .22; q = at(tex, x * c + .1, y * c + .1, z * c + .1); q2 = at(tex2, x * c * 1.7 + .6, y * c * 1.7 + .6, z * c * 1.7 + .6)
                if kind == 0:
                    e = (r - .67 - .05 * q) / .080; den = np.exp(-e * e) * ss(-.9, 1.5, q + .5 * q2) + .35 * np.exp(-((r - .56) / .06) ** 2) * ss(-.2, 1.6, q2); em = den * 1.; al = den * .55
                else:
                    e = .70 + .095 * q + .040 * q2 - r; sh = np.exp(-(q + .25 * q2) ** 2 / .10) + .7 * np.exp(-(q2 - .5 * q) ** 2 / .07); den = ss(0, .09, e) * (.16 + .84 * min(1., sh)); skin = np.exp(-(max(e, 0.) / .045) ** 2) * ss(-.02, .02, e); em = den * (.35 + 1.5 * np.exp(-R * R * 5.)) + skin * (.75 + .5 * q2 * .6); al = .55 * den + .9 * skin   # sheets and billows, lit from the middle, bright along their skins
                em *= edge; al *= edge; t = np.exp(-al * 5.2 * 2 * E / NZ); acc += tr * em * (1 - t) / max(al * 5.2, 1e-4) * 5.2 if al > 1e-5 else 0.; tr *= t
            I[j, i] = acc; O[j, i] = 1 - tr
    return I, O
def save(n, I, k, g):  # light, squeezed so both the faintest veil and the brightest knot survive in eight bits: v = (1 - e^(-I/k))^g
    v = (1 - np.exp(-np.maximum(I, 0) / k)) ** g; Image.fromarray((v * 255 + .5).astype('uint8')).save(f'{OUT}/{n}.png'); np.save(f'{OUT}/{n}.npy', I.astype('f')); print(n, I.shape, 'max', round(float(I.max()), 2), 'mean', round(float(I.mean()), 3))
import time; t0 = time.time()
if 'web' in WHAT:
    lo, pat = field(1, 1, 5, 2.2), field(9, 2, 9, 1.8); g1, g2, g3 = unit(grad(field(2, 3, 9, 2.2))), unit(grad(field(3, 8, 22, 2.2))), unit(grad(field(4, 20, 60, 2.))); S = T * 2
    for i, (D, r0) in enumerate([(.74, 1.)]):
        M = int(14e6 * (T / 512) ** 2); I = web(M, S, E, lo, g1, g2, g3, pat, D, r0, .0); I += .42 * web(M // 2, S, E, lo, g1, g2, g3, pat, D * .9, .80, .31) * 2; I = I.reshape(T, 2, T, 2).mean((1, 3)) * S * S / M; save(f'web{i}', I, 9., .5)
    print('web', round(time.time() - t0, 1), 's')
if 'flame' in WHAT or 'heart' in WHAT:
    lo = field(21, 1, 5, 1.6); big, mid, fine = curl(31, 2, 6, 2.0), curl(41, 6, 16, 2.4), curl(51, 16, 44, 2.6); tex, tex2 = field(61, 2, 26, 2.1), field(71, 8, 60, 1.9)
    for kd, nm in enumerate(('flame', 'heart')):
        if nm not in WHAT: continue
        for i, age in enumerate((.60, 1.25) if kd == 0 else (.9,)):
            I, O = gas(T, E, kd, age, lo, big, mid, fine, tex, tex2, int(T * .80)); save(f'{nm}{i}', I, .55, .6); save(f'{nm}{i}o', O, 1., 1.)
        print(nm, round(time.time() - t0, 1), 's')
if len(sys.argv) > 4:  # pack them into the one picture the game carries: the web, then the two flames over the heart and how solid it is
    A = Image.new('L', (2048, 1024)); [A.paste(Image.open(f'{OUT}/{n}.png').convert('L').resize((z, z), Image.LANCZOS), at) for n, z, at in (('web0', 1024, (0, 0)), ('flame0', 512, (1024, 0)), ('flame1', 512, (1536, 0)), ('heart0', 512, (1024, 512)), ('heart0o', 512, (1536, 512)))]
    A.save(f'{OUT}/blast.png'); A.convert('RGB').save(sys.argv[4], quality=76, method=6); print('packed', os.path.getsize(sys.argv[4]) // 1024, 'KB')
