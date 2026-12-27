#!/usr/bin/env python3
"""The sea bed of the Aqua event, modelled from nothing and rendered with Blender's Cycles (pip install bpy, in its own environment).
Usage: python3 reef.py <out folder> <size of the whole square view> <samples> [view|look]
A meadow of sea grass over two hills, a path of rippled sand, and a garden of corals in each corner. The eye is at (0, 0, 0), looking up by 25 degrees; only the lowest 38 % of the
square view is rendered (reef.exr, with its distance)."""
import sys, math
import numpy as np
import bpy
OUT, SIZE, SPP = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
FOC, PITCH, HB, CUT = .62, .436, 1.55, .38
R = np.random.RandomState(7)

# ---------- noise ----------
def h2(i, j, s): n = i.astype(np.int64) * 374761393 + j.astype(np.int64) * 668265263 + s * 1274126177; n = (n ^ (n >> 13)) * 1274126177 & 0xffffffff; return ((n ^ (n >> 16)) & 0xffff) / 65535.
def vn(x, y, s=0):
    i, j = np.floor(x), np.floor(y); f, g = x - i, y - j; f, g = f * f * f * (f * (f * 6 - 15) + 10), g * g * g * (g * (g * 6 - 15) + 10)
    return (h2(i, j, s) * (1 - f) + h2(i + 1, j, s) * f) * (1 - g) + (h2(i, j + 1, s) * (1 - f) + h2(i + 1, j + 1, s) * f) * g
def fb(x, y, s=0, o=4): return sum(vn(x * 2.03 ** k, y * 2.03 ** k, s + k) * .5 ** (k + 1) for k in range(o)) / (1 - .5 ** o)
def sm(a, b, x): x = np.clip((x - a) / (b - a), 0, 1); return x * x * (3 - 2 * x)
def waves(p, k, n=26, seed=3):  # even winding ridges, the way a brain coral grows
    r = np.random.RandomState(seed); d = r.normal(size=(n, 3)); d /= np.linalg.norm(d, axis=1)[:, None]; return np.cos(p @ (d.T * k * (.9 + .2 * r.rand(n))) + r.rand(n) * 6.283).sum(1) * math.sqrt(2 / n)

# ---------- the lie of the land ----------
def hill(x, y, cx, cy, r, h): return h * np.exp(-((x - cx) ** 2 + (y - cy) ** 2) / (r * r) * 1.6)
def pathx(y): return .30 + .62 * np.sin(y * .62 + .75) * sm(4.5, 8, y) - .10 * sm(8, 12, y)
def land(x, y):
    h = hill(x, y, -4.0, 9.6, 3.9, 2.65) + hill(x, y, 4.7, 12.6, 4.7, 2.95) + hill(x, y, .2, 18., 6., 2.35) + hill(x, y, -10., 17., 6., 3.5) + hill(x, y, 3.2, 6.6, 1.9, .55) + hill(x, y, -2.6, 6.2, 1.3, .30) + hill(x, y, 11., 19., 6., 3.4)
    h = h + .22 * (fb(x * .55, y * .55, 1) - .5) + .05 * (vn(x * 1.9, y * 1.9, 5) - .5)
    return h - .16 * np.exp(-((x - pathx(y)) / (.10 * y)) ** 2) * sm(18, 9, y)
def mead(x, y):  # where the grass grows (0 to 1)
    h = land(x, y); a = sm(.20, .46, h + .30 * (vn(x * .95, y * .95, 21) - .5) + .16 * (vn(x * 4, y * 4, 22) - .5)); w = np.abs(x - pathx(y)) / (.080 * y) + .55 * (fb(x * 2.4, y * 2.4, 23, 3) - .5); return a * np.maximum(sm(.55, 1.25, w), sm(9.5, 12.5, y))
def sand(x, y): a = 11.5 * y + 2.4 * x + 3.2 * fb(x * 1.1, y * 1.1, 31, 3) * 2; return .021 * (np.sin(a) + .35 * np.sin(2 * a + 1)) * (1 - mead(x, y)) * (.4 + .9 * vn(x * 1.3, y * 1.3, 33))
def ground(x, y): return -HB + land(x, y) + sand(x, y)

# ---------- meshes ----------
class Mesh:
    def __init__(s): s.v, s.f, s.c, s.n = [], [], [], 0
    def add(s, v, f, c): v = np.asarray(v, 'f4'); s.v.append(v); s.f.append(np.asarray(f, 'i4') + s.n); s.c.append(np.broadcast_to(np.asarray(c, 'f4'), (len(v), 3)).copy()); s.n += len(v)
    def make(s, name, mat, smooth=True):
        if not s.v: return
        v, f, c = np.concatenate(s.v), np.concatenate(s.f), np.concatenate(s.c); m = bpy.data.meshes.new(name); m.vertices.add(len(v)); m.vertices.foreach_set('co', v.ravel()); m.loops.add(f.size); m.loops.foreach_set('vertex_index', f.ravel()); m.polygons.add(len(f)); m.polygons.foreach_set('loop_start', np.arange(len(f), dtype='i4') * 4)
        m.polygons.foreach_set('use_smooth', np.full(len(f), smooth)); m.update(calc_edges=True); a = m.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT'); a.data.foreach_set('color', np.c_[c, np.ones(len(c))].astype('f4').ravel()); m.materials.append(mat); o = bpy.data.objects.new(name, m); bpy.context.collection.objects.link(o); print(name, len(v), 'points', flush=True); return o
def tube(M, P, r, c, k=10, cap=True, squash=1.):  # a round limb along the points P, r thick, with a rounded end
    P, r, c = np.asarray(P, float), np.asarray(r, float), np.asarray(c, float); c = np.broadcast_to(c, (len(P), 3))
    if cap:
        d = P[-1] - P[-2]; d = d / (np.linalg.norm(d) + 1e-9); e = np.array([.45, .78, .96, 1.]); P = np.r_[P, P[-1] + d * r[-1] * e[:, None]]; r = np.r_[r, r[-1] * np.array([.89, .62, .28, .02])]; c = np.r_[c, np.repeat(c[-1:], 4, 0)]
    T = np.gradient(P, axis=0); T /= np.linalg.norm(T, axis=1)[:, None] + 1e-9; u = np.array([1., 0, 0]) if abs(T[0, 0]) < .8 else np.array([0, 1., 0]); U = []
    for t in T: u = u - t * (u @ t); u = u / (np.linalg.norm(u) + 1e-9); U.append(u)
    U = np.array(U); V = np.cross(T, U); a = np.arange(k) * 2 * np.pi / k; n = len(P); v = P[:, None] + r[:, None, None] * (np.cos(a)[None, :, None] * U[:, None] + squash * np.sin(a)[None, :, None] * V[:, None]); i, j = np.meshgrid(np.arange(n - 1), np.arange(k), indexing='ij'); i, j = i.ravel(), j.ravel(); j2 = (j + 1) % k
    M.add(v.reshape(-1, 3), np.c_[i * k + j, i * k + j2, (i + 1) * k + j2, (i + 1) * k + j], np.repeat(c, k, 0))
def ball(M, n, f):  # a round body: a cube's faces blown up to a sphere, then shaped by f(points) -> points, colours
    t = np.tan(np.linspace(-1, 1, n) * np.pi / 4); a, b = [q.ravel() for q in np.meshgrid(t, t, indexing='ij')]; o = np.ones_like(a); i, j = [q.ravel() for q in np.meshgrid(np.arange(n - 1), np.arange(n - 1), indexing='ij')]; F = np.c_[i * n + j, (i + 1) * n + j, (i + 1) * n + j + 1, i * n + j + 1]
    for S in ((a, b, o), (b, a, -o), (o, a, b), (-o, b, a), (b, o, a), (a, -o, b)): p = np.stack(S, -1); p /= np.linalg.norm(p, axis=1)[:, None]; v, c = f(p); M.add(v, F, c)
mix = lambda a, b, t: np.asarray(a) * (1 - np.asarray(t)[..., None]) + np.asarray(b) * np.asarray(t)[..., None]
hexc = lambda h: np.array([(int(h[i:i + 2], 16) / 255) ** 2.2 for i in (1, 3, 5)])

# ---------- materials ----------
def material(name, sss=0., rough=.5, trans=0., spec=.35, coat=0., bump=0., glow=0., tr_col=(1, 1, 1)):
    m = bpy.data.materials.new(name); m.use_nodes = True; N, L = m.node_tree.nodes, m.node_tree.links; b = N['Principled BSDF']; a = N.new('ShaderNodeAttribute'); a.attribute_name = 'Col'; L.new(a.outputs['Color'], b.inputs['Base Color']); b.inputs['Roughness'].default_value = rough; b.inputs['Specular IOR Level'].default_value = spec
    if sss: b.inputs['Subsurface Weight'].default_value = sss; b.inputs['Subsurface Radius'].default_value = (1., .55, .40); b.inputs['Subsurface Scale'].default_value = .035
    if coat: b.inputs['Coat Weight'].default_value = coat; b.inputs['Coat Roughness'].default_value = .18
    if bump: n = N.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = 60; n.inputs['Detail'].default_value = 3; g = N.new('ShaderNodeTexCoord'); L.new(g.outputs['Object'], n.inputs['Vector']); u = N.new('ShaderNodeBump'); u.inputs['Strength'].default_value = bump; u.inputs['Distance'].default_value = .01; L.new(n.outputs['Fac'], u.inputs['Height']); L.new(u.outputs['Normal'], b.inputs['Normal'])
    if trans: t = N.new('ShaderNodeBsdfTranslucent'); q = N.new('ShaderNodeMixRGB'); q.blend_type = 'MULTIPLY'; q.inputs['Fac'].default_value = 1; q.inputs['Color2'].default_value = (*tr_col, 1); L.new(a.outputs['Color'], q.inputs['Color1']); L.new(q.outputs['Color'], t.inputs['Color']); x = N.new('ShaderNodeMixShader'); x.inputs['Fac'].default_value = trans; L.new(b.outputs[0], x.inputs[1]); L.new(t.outputs[0], x.inputs[2]); L.new(x.outputs[0], N['Material Output'].inputs['Surface'])
    return m

# ---------- the ground ----------
def lay_ground(M):
    n, m = 1100, 620; y = 3.2 * (34 / 3.2) ** np.linspace(0, 1, m); u = np.linspace(-1.15, 1.15, n); X = u[None] * y[:, None]; Y = np.repeat(y[:, None], n, 1); x, y = X.ravel(), Y.ravel(); g = mead(x, y); gr = h2(np.floor(x * 260), np.floor(y * 260), 9)
    c = mix(hexc('#dcc694'), hexc('#f6e8c4'), fb(x * 1.6, y * 1.6, 41)) * (.90 + .20 * gr[:, None]); c = mix(c, hexc('#4c5a34'), sm(.02, .55, g) * .92); i, j = [q.ravel() for q in np.meshgrid(np.arange(m - 1), np.arange(n - 1), indexing='ij')]
    M.add(np.c_[x, y, ground(x, y)], np.c_[i * n + j, i * n + j + 1, (i + 1) * n + j + 1, (i + 1) * n + j], c)

# ---------- the meadow ----------
def grow(M):
    tot = 0
    for y0, y1, den, wid, ln in ((3.6, 6.5, 5200, .0072, .92), (6.5, 9.5, 3300, .0092, 1.), (9.5, 14., 1700, .0125, 1.08), (14., 26., 560, .022, 1.25)):
        n = int(den * (y1 * y1 - y0 * y0) / 2 * 1.9); y = np.sqrt(y0 * y0 + (y1 * y1 - y0 * y0) * R.rand(n)); x = (R.rand(n) - .5) * 1.9 * y; g = mead(x, y); k = R.rand(n) < g * 1.02 - .02; x, y, g = x[k], y[k], g[k]; n = len(x); tot += n
        pa, pb, cl = fb(x * .42 + 3, y * .42, 51), vn(x * 1.5, y * 1.5, 52), vn(x * 5.5, y * 5.5, 53); L = (.085 + .10 * R.rand(n) ** 1.6 + .10 * pb * cl) * (.45 + .55 * g) * ln * (1 + .5 * sm(.60, .80, pa))
        e = .03; gx, gy = (land(x + e, y) - land(x - e, y)) / (2 * e), (land(x, y + e) - land(x, y - e)) / (2 * e); up = np.c_[-gx * .45, -gy * .45, np.ones(n)]; up /= np.linalg.norm(up, axis=1)[:, None]
        a = R.rand(n) * 6.283; sw = np.c_[.55 + .5 * (vn(x * .8, y * .8, 54) - .5) + 0 * x, -.10 + .9 * (vn(x * .7, y * .7, 55) - .5), 0 * x]; b = np.c_[np.cos(a), np.sin(a), 0 * a] * (.10 + .42 * R.rand(n)[:, None]) + sw * .55; f = a + 1.57 + (R.rand(n) - .5) * 1.4; sd = np.c_[np.cos(f), np.sin(f), 0 * f]
        P0 = np.c_[x, y, ground(x, y) - .012]; w = wid * (.75 + .6 * R.rand(n)); V, C = [], []; v1 = np.clip(fb(x * .55 + 7, y * .55, 56) * 1.7 - .35 + .25 * (R.rand(n) - .5), 0, 1); hue = sm(.50, .78, vn(x * .75, y * .75, 57)); r = R.rand(n)
        lo = mix(hexc('#0c4a24'), hexc('#1a6a1c'), v1); hi = mix(hexc('#4fae2a'), hexc('#a9dc3a'), v1); hi = mix(hi, hexc('#37b765'), hue * .65); hi = hi * (.80 + .42 * r[:, None]); dry = r > .985; hi[dry] = hexc('#d9cf62')
        for t, wd in ((0., 1.), (.36, 1.08), (.70, .82), (1., .10)): p = P0 + up * (L * t * (1 - .18 * t))[:, None] + b * (L * t * t * .85)[:, None]; c = mix(lo, hi, np.full(n, t ** .8)); V += [p - sd * (w * wd)[:, None], p + sd * (w * wd)[:, None]]; C += [c, c]
        V = np.stack(V, 1).reshape(-1, 3); C = np.stack(C, 1).reshape(-1, 3); o = np.arange(n)[:, None] * 8; M.add(V, np.concatenate([o + np.array([[q, q + 1, q + 3, q + 2]]) for q in (0, 2, 4)]), C)
    print('blades', tot, flush=True)

# ---------- the corals ----------
rot = lambda v, a: np.array([v[0] * math.cos(a) - v[1] * math.sin(a), v[0] * math.sin(a) + v[1] * math.cos(a), v[2]])
def antler(M, at, sc, lo, hi, seed, lev=5, spread=.62, r0=.050, flat=1.):  # a branching coral with pale tips
    r = np.random.RandomState(seed); at = np.asarray(at, float)
    def go(p, d, l, rad, k):
        n = 6; P, Q = [p], []; q = d.copy()
        for i in range(n): q = q + (r.rand(3) - .5) * .20 + np.array([0, 0, .035]); q /= np.linalg.norm(q); P.append(P[-1] + q * l / n)
        t = (lev - k + np.linspace(0, 1, n + 1)) / (lev + 1); tube(M, at + np.array(P) * sc, np.linspace(rad, rad * .80, n + 1) * sc * (1 + .06 * np.sin(np.arange(n + 1) * 2.1)), mix(lo, hi, np.clip(t, 0, 1) ** 1.9), k=10)
        if k <= 0: return
        m = 2 + (r.rand() < .42)
        for j in range(m):
            a = 6.283 * (j / m + r.rand() * .30); s = np.array([math.cos(a), math.sin(a) * flat, .18]); e = q + s * spread * (.75 + .5 * r.rand()); e /= np.linalg.norm(e); go(P[-1], e, l * (.76 + .16 * r.rand()), rad * .80, k - 1)
        if k > 1 and r.rand() < .7: a = 6.283 * r.rand(); e = q + np.array([math.cos(a), math.sin(a) * flat, .1]) * .9; e /= np.linalg.norm(e); go(P[3], e, l * .55, rad * .66, k - 2)
    for j in range(3): a = 6.283 * j / 3 + r.rand(); d = np.array([math.cos(a) * .42, math.sin(a) * .42 * flat, 1.]); go(np.zeros(3) - np.array([0, 0, .05]), d / np.linalg.norm(d), .20, r0, lev - 1)
def fan(M, at, sc, lo, hi, seed, yaw=0.):  # a sea fan: one flat, finely branched leaf
    r = np.random.RandomState(seed); at = np.asarray(at, float)
    def go(p, a, l, rad, k):
        n = 5; P = [p]; b = a
        for i in range(n): b += (r.rand() - .5) * .22 - .05 * b; P.append(P[-1] + np.array([math.sin(b), 0, math.cos(b)]) * l / n)
        Q = np.array(P); D = np.linalg.norm(Q, axis=1); Q[:, 1] = .10 * Q[:, 0] ** 2 + .02 * np.sin(Q[:, 0] * 9) + .02 * (r.rand() - .5); Q = np.c_[Q[:, 0] * math.cos(yaw) - Q[:, 1] * math.sin(yaw), Q[:, 0] * math.sin(yaw) + Q[:, 1] * math.cos(yaw), Q[:, 2]]
        tube(M, at + Q * sc, np.linspace(rad, rad * .82, n + 1) * sc, mix(lo, hi, np.clip(D / 1.0, 0, 1) ** 1.3), k=6)
        if k <= 0 or D[-1] > .98: return
        for j in (-1, 1): go(P[-1], b + j * (.30 + .26 * r.rand()), l * (.86 + .14 * r.rand()), max(rad * .74, .0055), k - 1)
        if k > 1: j = 1 if r.rand() < .5 else -1; go(P[2], b + j * (.62 + .3 * r.rand()), l * .75, max(rad * .60, .0050), k - 2)
    go(np.array([0., 0, -.04]), .02, .19, .030, 8)
def tubes(M, at, sc, lo, hi, seed, n=6):  # tube sponges: thick walls, open mouths
    r = np.random.RandomState(seed); at = np.asarray(at, float)
    for i in range(n):
        a = i * 2.4 + r.rand() * .5; ra = .055 + .10 * math.sqrt(i / n); h = (.62 - .55 * ra / .15 * .5) * (.65 + .55 * r.rand()); o = np.array([math.cos(a), math.sin(a), 0]) * ra; t = np.linspace(0, 1, 14); P = o * (1 + .9 * t[:, None] ** 1.5) + np.c_[0 * t, 0 * t, t * h - .06]; rad = .050 * (1 + .30 * t + .08 * np.sin(t * 13 + i)) * (.85 + .3 * r.rand())
        d = P[-1] - P[-2]; d /= np.linalg.norm(d); rim = [(.012, .97), (.016, .86), (.010, .74), (-.02, .66), (-.10, .60), (-.22, .55)]; Q = np.r_[P, [P[-1] + d * z for z, _ in rim]]; rr = np.r_[rad, [rad[-1] * q for _, q in rim]]; c = mix(lo, hi, t ** 1.4); c = np.r_[c, [hi * 1.08, hi * 1.05, hi * .8, lo * .5, lo * .22, lo * .10]]; tube(M, at + Q * sc, rr * sc, c, k=22, cap=False)
def brain(M, at, sc, lo, hi, seed):
    at = np.asarray(at, float)
    def f(p): w = waves(p, 37, 34, seed); g = sm(-.75, .35, w) * (1 - .25 * sm(.7, 1.5, w)); b = 1 + .05 * np.sin(p[:, 0] * 3 + seed) * np.cos(p[:, 1] * 2.5) + .034 * g; q = p * b[:, None] * np.array([1.08, 1., .80]); return at + q * .30 * sc + np.array([0, 0, .10 * sc]), mix(lo, hi, g)
    ball(M, 260, f)
def anemone(M, S, at, sc, lo, hi, tip, seed, n=170):  # S: the smooth foot
    r = np.random.RandomState(seed); at = np.asarray(at, float); t = np.linspace(0, 1, 6); tube(S, at + np.c_[0 * t, 0 * t, -.08 + .22 * t] * sc, np.array([.19, .165, .155, .16, .175, .18]) * sc, mix(lo * .8, lo, t), k=30)
    for i in range(n):
        a, ra = i * 2.39996, .185 * math.sqrt((i + .5) / n); o = np.array([math.cos(a) * ra, math.sin(a) * ra, .13]); L = (.27 + .07 * r.rand()) * (1 - .15 * ra / .185); b = a + (r.rand() - .5) * 1.0; e = np.array([math.cos(b), math.sin(b), 0]) * (.25 + 1.15 * (ra / .185) ** 1.3) + np.array([.16, .02, 0]); s = np.linspace(0, 1, 9); wv = .035 * np.sin(s * 5 + r.rand() * 6)[:, None] * np.array([-math.sin(b), math.cos(b), 0])
        P = o + np.c_[0 * s, 0 * s, s * (1 - .30 * s * min(1, ra / .12))] * L + e * (s ** 1.6)[:, None] * L * .95 + wv * s[:, None]; rd = .0150 * (1 - .34 * s); rd[-2:] = [.0118, .0142]; tube(M, at + P * sc, rd * sc, np.r_[mix(lo, hi, s[:-2] ** .8), [mix(hi, tip, .55), tip]], k=8)
def table(M, at, sc, lo, hi, seed):  # a table coral: a broad plate crowded with little fingers
    r = np.random.RandomState(seed); at = np.asarray(at, float); t = np.linspace(0, 1, 5); tube(M, at + np.c_[.04 * t, 0 * t, .26 * t - .05] * sc, np.array([.10, .07, .06, .08, .15]) * sc, mix(lo * .6, lo, t), k=16, cap=False); n = 900; a = np.arange(n) * 2.39996; ra = np.sqrt((np.arange(n) + .5) / n); ed = 1 + .10 * np.sin(a * 3 + seed) + .06 * np.sin(a * 7)
    th = np.linspace(0, 6.283, 73)[:-1]; E = 1 + .10 * np.sin(th * 3 + seed) + .06 * np.sin(th * 7); rr = np.array([.05, .3, .6, .85, .97, 1.0, .97, .8, .4, .1]); zz = np.array([.215, .222, .238, .252, .258, .248, .236, .222, .205, .18]); v = np.stack([np.stack([np.cos(th) * E * q * .46, np.sin(th) * E * q * .46, 0 * th + z], -1) for q, z in zip(rr, zz)]); i, j = [q.ravel() for q in np.meshgrid(np.arange(9), np.arange(72), indexing='ij')]; j2 = (j + 1) % 72
    M.add(at + v.reshape(-1, 3) * sc, np.c_[i * 72 + j, (i + 1) * 72 + j, (i + 1) * 72 + j2, i * 72 + j2], lo)
    for k in range(n): x, y = math.cos(a[k]) * ra[k] * ed[k] * .45, math.sin(a[k]) * ra[k] * ed[k] * .45; z = .218 + .035 * ra[k]; d = np.array([x * .9 + (r.rand() - .5) * .3, y * .9 + (r.rand() - .5) * .3, 1.]); d /= np.linalg.norm(d); l = .030 + .028 * r.rand(); s = np.linspace(0, 1, 3)[:, None]; tube(M, at + (np.array([x, y, z]) + d * l * s) * sc, np.array([.0105, .0098, .0085]) * sc, mix(lo, hi, np.array([.1, .6, 1.])), k=6)
def rock(M, at, sc, seed, top='#5e8f5c'):  # (small ones need few points)
    at = np.asarray(at, float); r = np.random.RandomState(seed); q = r.rand(3) * 9; sx = np.array([1.25, 1., .72]) * (.85 + .3 * r.rand(3))
    def f(p): n = sum(waves(p + q, k, 14, seed + j) * a for j, (k, a) in enumerate(((2.2, .11), (4.6, .06), (9.5, .028), (22, .012)))); v = p * (1 + n)[:, None] * sx * .30; m = sm(.15, .75, p[:, 2] + .35 * waves(p, 7, 14, seed + 9)); c = mix(hexc('#7c7f86'), hexc('#a59a8c'), sm(-1, 1, waves(p, 5, 12, seed + 5))); c = mix(c, hexc(top), m * .8); c = mix(c, hexc('#b77a9a'), sm(.75, 1.2, waves(p, 6, 14, seed + 13)) * .7); return at + v * sc, c * (.8 + .25 * sm(-1, 1, waves(p, 40, 12, seed + 6)))[:, None]
    ball(M, 110 if sc > .2 else 14, f)
def starfish(M, at, sc, lo, hi, a0):
    at = np.asarray(at, float)
    for i in range(5): a = a0 + i * 6.283 / 5; s = np.linspace(0, 1, 9); P = np.c_[np.cos(a) * s * .17, np.sin(a) * s * .17 + .012 * np.sin(s * 3 + i), .014 + .010 * np.cos(s * 1.6)]; tube(M, at + P * sc, (.036 * (1 - s) + .012) * sc, mix(hi, lo, s), k=12, squash=.62)
    for i in range(5):
        a = a0 + i * 6.283 / 5
        for s in np.linspace(.12, .92, 9): p = at + np.array([math.cos(a) * s * .17, math.sin(a) * s * .17, .014 + (.036 * (1 - s) + .012) * .62]) * sc; tube(M, [p, p + np.array([0, 0, .004 * sc])], np.array([.0042, .0036]) * sc, hexc('#fff0cf'), k=6)
def shell(M, at, sc, c1, c2, yaw):
    at = np.asarray(at, float); t = np.linspace(0, 1, 70); a = t * 6.283 * 3.4; q = np.exp(-2.6 * t); P = np.c_[np.cos(a) * q * .05, .16 * (1 - q), np.sin(a) * q * .05 + .045]; P = np.array([rot(p, yaw) for p in P]); tube(M, at + P * sc, q * .043 * sc, mix(c1, c2, .5 + .5 * np.sin(t * 60)), k=12)

# ---------- plant the garden: (x, y) on the ground ----------
def at(x, y, dz=0.): return np.array([x, y, float(ground(np.array([x]), np.array([y]))[0]) + dz])
def garden(B, S, K, W):  # B: branching and stony corals, S: soft and shining, K: rock, W: brains
    H = hexc
    rock(K, at(-1.30, 6.45, .02), 1.0, 3); rock(K, at(-.80, 6.75, .04), .8, 4); rock(K, at(1.45, 6.75, .05), 1.2, 5); rock(K, at(1.95, 6.35, .03), .9, 6); rock(K, at(-2.05, 6.0, .02), .9, 7); rock(K, at(2.75, 6.9, .1), 1.6, 8); rock(K, at(-3.0, 6.7, .1), 1.5, 9); rock(K, at(.98, 5.55, -.05), .32, 10); rock(K, at(-.46, 5.75, -.04), .28, 11)
    antler(B, at(-1.42, 6.62, .16), .98, H('#a80f22'), H('#ff5a4a'), 12); tubes(S, at(-.90, 6.72, .12), 1.02, H('#4a1fc0'), H('#a860ff'), 5, 7); anemone(S, S, at(-.98, 6.02), .98, H('#8a1070'), H('#e040b0'), H('#ffc8f0'), 8); brain(W, at(-1.66, 5.98, -.02), .92, H('#8a5a08'), H('#ffc830'), 6)
    table(B, at(-1.98, 6.55, .16), .92, H('#0a7a8a'), H('#4ae0d0'), 3); fan(B, at(-2.45, 7.0, .1), 1.05, H('#800a80'), H('#f040c0'), 21, .3)
    fan(B, at(1.86, 6.95, .14), .98, H('#b02408'), H('#ff8a18'), 33, -.28); antler(B, at(1.22, 6.62, .10), .74, H('#0a48c0'), H('#50b0ff'), 44, r0=.044); brain(W, at(1.28, 6.10, -.03), .86, H('#a02040'), H('#ff8080'), 9); anemone(S, S, at(1.68, 6.02), .82, H('#a86008'), H('#f0b040'), H('#c0ff90'), 14, 150)
    tubes(S, at(2.18, 6.62, .1), .92, H('#d04a08'), H('#ffa030'), 8, 6); table(B, at(2.62, 6.35, .12), 1.05, H('#6a30b8'), H('#c088ff'), 7); antler(B, at(3.15, 7.0, .2), 1.1, H('#c86a08'), H('#ffd050'), 15); brain(W, at(3.35, 6.35), 1.15, H('#3a6a18'), H('#a8d840'), 12)
    tubes(S, at(-2.75, 6.35, .1), .95, H('#d03868'), H('#ff90a0'), 18, 6); antler(B, at(-3.35, 7.05, .2), 1.1, H('#c03808'), H('#ff9040'), 25); brain(W, at(-3.45, 6.3), 1.0, H('#701868'), H('#e060c0'), 15)
    starfish(S, at(.20, 6.42), 1.0, H('#d8481c'), H('#ff8a30'), .4); shell(S, at(-.16, 6.62), .80, H('#fbe6d2'), H('#d07a58'), 2.2); starfish(S, at(.36, 8.1), .9, H('#b02a5a'), H('#f56a98'), 1.1); shell(S, at(.42, 7.15), .55, H('#ffffff'), H('#c8a0d8'), .5)
    r = np.random.RandomState(77)
    for i in range(26): y = 6.2 + 4.2 * r.rand() ** 1.5; x = float(pathx(np.array([y]))[0]) + (r.rand() - .5) * .20 * y; rock(K, at(x, y, -.006), .035 + .075 * r.rand() ** 2, 200 + i, '#b9b3a4')   # pebbles

def ribbons(M):
    for x, y, n, L, s in ((-1.18, 6.95, 16, .95, 1), (-.62, 6.95, 9, .62, 2), (2.22, 7.05, 15, 1.0, 3), (1.02, 6.85, 8, .55, 4), (-2.2, 7.3, 18, 1.15, 5), (3.6, 7.3, 18, 1.1, 6), (-3.8, 6.9, 14, 1.0, 7)):
        r = np.random.RandomState(100 + s)
        for i in range(n):
            a = r.rand() * 6.283; o = at(x + math.cos(a) * .16 * r.rand(), y + math.sin(a) * .16 * r.rand(), -.03); l = L * (.55 + .5 * r.rand()); t = np.linspace(0, 1, 15); ph = r.rand() * 6.283; b = np.array([.26 + .20 * (r.rand() - .5), .10 * (r.rand() - .5), 0]); P = o + np.c_[0 * t, 0 * t, l * t * (1 - .10 * t)] + b * (l * t ** 1.7)[:, None] + np.c_[np.sin(t * 7 + ph) * .035 * t ** .5, np.cos(t * 6 + ph) * .02 * t, 0 * t]
            yaw = (r.rand() - .5) * 1.6; w = .021 * (.8 + .5 * r.rand()) * np.sqrt(np.clip(1.03 - t ** 5, 0, 1)) * (.55 + .45 * sm(0, .25, t)); tw = yaw + 1.1 * np.sin(t * 3 + ph); d = np.c_[np.cos(tw), np.sin(tw), 0 * t] * w[:, None]; c = mix(hexc('#1f6a1e'), hexc('#9fe04a'), np.clip(t * .9 + .15 * (r.rand() - .5), 0, 1)); q = np.arange(14)[:, None] * 2; M.add(np.stack([P - d, P + d], 1).reshape(-1, 3), q + np.array([[0, 1, 3, 2]]), np.repeat(c, 2, 0))
def scene():
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    s = bpy.context.scene; s.render.engine = 'CYCLES'; c = s.cycles; c.device = 'CPU'; c.samples = SPP; c.use_adaptive_sampling = True; c.adaptive_threshold = .02; c.use_denoising = True; c.denoiser = 'OPENIMAGEDENOISE'; c.max_bounces = 6; c.diffuse_bounces = 3; c.transmission_bounces = 4; c.glossy_bounces = 2; c.sample_clamp_indirect = 4
    s.view_settings.view_transform = 'Raw' if 'Raw' in [i.name for i in type(s.view_settings).bl_rna.properties['view_transform'].enum_items] else s.view_settings.view_transform; s.render.film_transparent = True; s.render.resolution_x = s.render.resolution_y = SIZE; s.render.use_border = s.render.use_crop_to_border = True; s.render.border_min_y, s.render.border_max_y, s.render.border_min_x, s.render.border_max_x = 0, CUT, 0, 1
    cd = bpy.data.cameras.new('eye'); cd.sensor_fit = 'VERTICAL'; cd.sensor_height = 40; cd.lens = 40 * FOC; cd.clip_end = 200; o = bpy.data.objects.new('eye', cd); o.rotation_euler = (math.pi / 2 + PITCH, 0, 0); s.collection.objects.link(o); s.camera = o
    from mathutils import Vector
    def sun(d, col, e, ang): l = bpy.data.lights.new('sun', 'SUN'); l.energy = e; l.color = col; l.angle = ang; q = bpy.data.objects.new('sun', l); q.rotation_euler = Vector(d).to_track_quat('-Z', 'Y').to_euler(); s.collection.objects.link(q)
    sun((.40, -.30, -.80), (1., .96, .80), 4.2, .09); sun((-.10, .62, -.75), (.66, .92, 1.), .85, .9)  # the sun, softened by the water; and the light the bright surface behind the eye sends back
    w = bpy.data.worlds.new('sea'); s.world = w; w.use_nodes = True; N, L = w.node_tree.nodes, w.node_tree.links; g = N.new('ShaderNodeTexCoord'); x = N.new('ShaderNodeSeparateXYZ'); r = N.new('ShaderNodeValToRGB'); L.new(g.outputs['Generated'], x.inputs[0]); m = N.new('ShaderNodeMapRange'); m.inputs['From Min'].default_value = -1; L.new(x.outputs['Z'], m.inputs['Value']); L.new(m.outputs[0], r.inputs['Fac']); L.new(r.outputs['Color'], N['Background'].inputs['Color']); N['Background'].inputs['Strength'].default_value = .80
    e = r.color_ramp.elements; e[0].color = (.05, .20, .22, 1); e[1].color = (.62, .92, 1., 1); q = e.new(.5); q.color = (.10, .38, .55, 1); q = e.new(.72); q.color = (.22, .62, .84, 1)
    v = s.view_layers[0]; v.use_pass_z = True; s.render.image_settings.file_format = 'OPEN_EXR_MULTILAYER' if bpy.app.version < (5, 0, 0) else s.render.image_settings.file_format
    return s
def main():
    s = scene(); G, Q, B, S, K, W = [Mesh() for _ in range(6)]
    lay_ground(G); G.make('ground', material('sand', rough=.85, spec=.12, bump=.25)); garden(B, S, K, W); B.make('coral', material('coral', sss=.30, rough=.52, bump=.45)); S.make('soft', material('soft', sss=.45, rough=.36, coat=.25)); K.make('rock', material('rock', rough=.8, spec=.2, bump=.6)); W.make('brain', material('brain', sss=.22, rough=.48, bump=.15)); grow(Q); ribbons(Q); Q.make('grass', material('grass', rough=.42, trans=.46, spec=.38, tr_col=(1.25, 1.15, .55)))
    ex = OUT + '/reef.exr'; im = s.render.image_settings
    if bpy.app.version >= (5, 0, 0): im.media_type = 'MULTI_LAYER_IMAGE'; im.file_format = 'OPEN_EXR_MULTILAYER'
    im.color_depth = '16'; im.exr_codec = 'ZIP'; s.render.filepath = ex; bpy.ops.render.render(write_still=True); print('done', ex, flush=True)
if __name__ == '__main__': main()
