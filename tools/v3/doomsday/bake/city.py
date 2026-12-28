#!/usr/bin/env python3
"""Doomsday's drowned avenue, modelled from nothing and rendered with Blender's Cycles.
Usage: python3 city.py <out> <layer: street|far|tower|mirror> <passes: key,amb,fire> [w h spp pct]"""
import sys, math, numpy as np, bpy
from scipy.spatial import ConvexHull
OUT, WHAT, PASS = sys.argv[1], sys.argv[2], sys.argv[3].split(',')
W, H, SPP, PCT = [int(x) for x in (sys.argv[4:8] or (1250, 1600, 64, 100))]
EYE, FOC, HOR = 6.0, .75, .60
R = np.random.RandomState(7)

def vnoise(p, seed):
    i = np.floor(p).astype(np.int64); f = p - i; f = f * f * (3 - 2 * f); o = 0
    for dx in (0, 1):
        for dy in (0, 1):
            for dz in (0, 1):
                n = (i[..., 0] + dx) * 374761393 + (i[..., 1] + dy) * 668265263 + (i[..., 2] + dz) * 2147483647 + seed * 1274126177
                n = (n ^ (n >> 13)) * 1274126177 & 0xffffffff; h = ((n ^ (n >> 16)) & 0xffff) / 65535.
                o = o + h * np.where(dx, f[..., 0], 1 - f[..., 0]) * np.where(dy, f[..., 1], 1 - f[..., 1]) * np.where(dz, f[..., 2], 1 - f[..., 2])
    return o
def fb(p, s): return vnoise(p, s) * .55 + vnoise(p * 2.1, s + 1) * .28 + vnoise(p * 4.3, s + 2) * .17

class Mesh:
    """everything of one material, gathered as arrays"""
    def __init__(s): s.v, s.f, s.t, s.n = [], [], [], 0
    def raw(s, v, f, tone):   # v (n,3), f (m,4) quads or tris padded with -1
        s.v.append(v); s.f.append(np.where(f >= 0, f + s.n, -1)); s.t.append(np.broadcast_to(tone, (len(v),)).astype('f4')); s.n += len(v)
    U = np.array([[x, y, z] for z in (-.5, .5) for y in (-.5, .5) for x in (-.5, .5)]); F = np.array([[0, 2, 3, 1], [4, 5, 7, 6], [0, 1, 5, 4], [2, 6, 7, 3], [0, 4, 6, 2], [1, 3, 7, 5]])
    def box(s, c, size, rot=None, jit=0., tone=None, xf=None):
        c = np.atleast_2d(np.asarray(c, float)); n = len(c)
        if not n: return
        size = np.broadcast_to(np.asarray(size, float), (n, 3)); v = s.U[None] * size[:, None]
        if np.any(jit): v = v + (R.rand(n, 8, 3) - .5) * np.reshape(np.broadcast_to(jit, (n,)), (-1, 1, 1)) * np.minimum(size[:, None], 1.2)
        if rot is not None: v = turn(v, rot, n)
        v = v + c[:, None]; v = xf(v) if xf else v; t = np.broadcast_to(np.asarray(R.rand(n) if tone is None else tone, float), (n,))
        s.raw(v.reshape(-1, 3), (s.F[None] + np.arange(n)[:, None, None] * 8).reshape(-1, 4), np.repeat(t, 8))
    def pane(s, c, ax, su, sz, tilt, tone=None, xf=None):   # single sheets of glass, each at its own slight angle
        n = len(c)
        if not n: return
        u = np.array([1., 0, 0]) if ax == 0 else np.array([0, 1., 0]); nn = np.array([0, 1., 0]) if ax == 0 else np.array([1., 0, 0]); a, b = tilt[:, 0:1], tilt[:, 1:2]
        U = (u + nn * a) * su / 2; V = (np.array([0, 0, 1.]) + nn * b) * sz / 2; v = np.stack([c - U - V, c + U - V, c + U + V, c - U + V], 1); v = xf(v) if xf else v
        s.raw(v.reshape(-1, 3), np.arange(n * 4).reshape(-1, 4), np.repeat(R.rand(n) if tone is None else tone, 4))
    def shards(s, c, size, rot, tone, kind=None):   # broken concrete: convex pieces with real edges
        n = len(c); k = R.randint(0, len(SH), n) if kind is None else kind
        for j in range(len(SH)):
            m = k == j; q = m.sum()
            if not q: continue
            V, F = SH[j]; v = turn(np.broadcast_to(V[None], (q,) + V.shape) * size[m][:, None], rot[m], q) + c[m][:, None]; f = (F[None] + np.arange(q)[:, None, None] * len(V)); f = np.where(np.broadcast_to(F[None] < 0, f.shape), -1, f)
            s.raw(v.reshape(-1, 3), f.reshape(-1, 4), np.repeat(tone[m], len(V)))
    def cyl(s, c, r0, r1, h, n=14, tone=.5, rot=None):
        a = np.arange(n) / n * 2 * math.pi; v = np.r_[np.c_[r0 * np.cos(a), r0 * np.sin(a), np.zeros(n)], np.c_[r1 * np.cos(a), r1 * np.sin(a), np.full(n, h)], [[0, 0, 0], [0, 0, h]]]
        if rot is not None: v = turn(v[None], np.atleast_2d(rot), 1)[0]
        i = np.arange(n); j = (i + 1) % n; s.raw(v + np.asarray(c), np.r_[np.c_[i, j, j + n, i + n], np.c_[j, i, np.full(n, 2 * n), np.full(n, -1)], np.c_[i + n, j + n, np.full(n, 2 * n + 1), np.full(n, -1)]], tone)
    def rod(s, P, th, tone=.5, xf=None):
        P = np.asarray(P, float); d = P[1:] - P[:-1]; l = np.linalg.norm(d, axis=1) + 1e-6
        s.box((P[1:] + P[:-1]) / 2, np.c_[np.full((len(l), 2), th), l * 1.03], rot=np.c_[-np.arcsin(np.clip(d[:, 1] / l, -1, 1)), np.arctan2(d[:, 0], d[:, 2]), np.zeros(len(l))], tone=tone, xf=xf)
    def bake(s, name, mat, smooth=False):
        if not s.v: return None
        v = np.concatenate(s.v).astype('f4'); f = np.concatenate(s.f); t = np.concatenate(s.t); q = f[:, 3] >= 0; ls = np.where(q, 4, 3); idx = f.reshape(-1); idx = idx[idx >= 0]
        m = bpy.data.meshes.new(name); m.vertices.add(len(v)); m.vertices.foreach_set('co', v.reshape(-1)); m.loops.add(len(idx)); m.loops.foreach_set('vertex_index', idx.astype('i4')); m.polygons.add(len(f)); m.polygons.foreach_set('loop_start', np.r_[0, np.cumsum(ls)[:-1]].astype('i4'))
        a = m.attributes.new('tone', 'FLOAT', 'POINT'); a.data.foreach_set('value', t); m.update(calc_edges=True); o = bpy.data.objects.new(name, m); bpy.context.collection.objects.link(o); m.materials.append(mat); print(name, len(f)); return o
def turn(v, rot, n):
    v = np.array(v, float); a, b, c = [np.broadcast_to(np.asarray(rot, float)[..., k], (n,)) for k in range(3)]
    for ax, an in ((0, a), (1, b), (2, c)):
        i, j = [(1, 2), (2, 0), (0, 1)][ax]; cs, sn = np.cos(an)[:, None], np.sin(an)[:, None]; vi, vj = v[..., i].copy(), v[..., j].copy(); v[..., i] = vi * cs - vj * sn; v[..., j] = vi * sn + vj * cs
    return v
def shard(seed, flat):   # a block or a slab, cut by a few random planes
    r = np.random.RandomState(seed); p = np.array([[x, y, z] for x in (-.5, .5) for y in (-.5, .5) for z in (-.5, .5)]) * [1, .8, flat]
    for _ in range(3 + r.randint(0, 4)):   # each cut takes a corner off
        n = r.normal(size=3) * [1, 1, .5 if flat < .5 else 1]; n /= np.linalg.norm(n); d = (p @ n).max() * (.45 + .3 * r.rand()); h = ConvexHull(p); E = set()
        for t in h.simplices:
            for a, b in ((0, 1), (1, 2), (2, 0)): E.add((min(t[a], t[b]), max(t[a], t[b])))
        q = [x for x in p if x @ n <= d]
        for a, b in E:
            A, B = p[a] @ n - d, p[b] @ n - d
            if A * B < 0: q.append(p[a] + (p[b] - p[a]) * A / (A - B))
        p = np.array(q)
    h = ConvexHull(p); c = p.mean(0); F = []
    for t, e in zip(h.simplices, h.equations): F.append(t if np.dot(np.cross(p[t[1]] - p[t[0]], p[t[2]] - p[t[0]]), e[:3]) > 0 else t[::-1])
    return p, np.c_[np.array(F), np.full(len(F), -1)]
SH = [shard(100 + i, .22 if i < 7 else .6 + .06 * i / 2) for i in range(12)]

G = {k: Mesh() for k in 'con brick steel glass dark rub paint tyre bone'.split()}
FIRES = []
class Dmg:
    def __init__(s, w, d, h, seed, cuts, bites): s.__dict__.update(w=w, d=d, h=h, seed=seed, cuts=cuts, bites=bites)
    def __call__(s, p):   # > 0: still standing (roughly the distance to the break, in metres)
        o = np.full(p.shape[:-1], 99.); n = (fb(p / 6.5, s.seed) - .5) * 9. + (vnoise(p / 1.9, s.seed + 9) - .5) * 2.6
        for (nx, ny, nz, d) in s.cuts: l = math.sqrt(nx * nx + ny * ny + nz * nz); o = np.minimum(o, d - (p[..., 0] * nx + p[..., 1] * ny + p[..., 2] * nz) / l + n)
        for c, r in s.bites: q = (p - np.array(c)); o = np.minimum(o, np.linalg.norm(q * [1, 1, .72], axis=-1) - r + n * .75)
        return o

def building(x, y, nx, ny, nf, seed, style='curtain', cuts=(), bites=(), mat='con', bay=3.9, fh=3.8, glass=.8, roof=1, fire=0, yaw=0., lod=0, lean=(0, 0), bare=1e9):
    global R
    keep = R; R = np.random.RandomState(seed); w, d, h = nx * bay, ny * bay, nf * fh; D = Dmg(w, d, h, seed, cuts, bites); con, brick, steel, gl, dark = [G[k] for k in ('con', 'brick', 'steel', 'glass', 'dark')]; B = G[mat]; tone = .25 + .5 * R.rand()
    cy, sy = math.cos(yaw), math.sin(yaw)
    def xf(v): a = v[..., 0] + v[..., 2] * lean[0]; b = v[..., 1] + v[..., 2] * lean[1]; return np.stack([x + a * cy - b * sy, y + a * sy + b * cy, v[..., 2]], -1)
    T = lambda n, s=.12: np.clip(tone + (R.rand(n) - .5) * s, 0, 1)
    # floors: thin slabs in tiles, their edges where they broke ragged and drooping
    k = 1 if lod else 2; t = bay / k; gx, gy, gz = (np.arange(nx * k) + .5) * t - w / 2, (np.arange(ny * k) + .5) * t - d / 2, np.arange(1, nf + 1) * fh
    P = np.stack(np.meshgrid(gx, gy, gz, indexing='ij'), -1).reshape(-1, 3); s = D(P); a = s > .4; e = a & (s < 2.4)
    con.box(P[a & ~e], (t * 1.002, t * 1.002, .30), tone=T((a & ~e).sum(), .05), xf=xf); m = e.sum(); dr = (2.4 - s[e]) / 2
    con.box(P[e] - np.c_[np.zeros((m, 2)), dr ** 2 * .9], np.c_[t * (1 - .3 * R.rand(m) * dr), t * (1 - .3 * R.rand(m) * dr), np.full(m, .28)], rot=np.c_[(R.rand(m) - .5) * .5 * dr, (R.rand(m) - .5) * .5 * dr, (R.rand(m) - .5) * .2 * dr], jit=.18, tone=T(m, .2), xf=xf)
    hg = (s > -.6) & (s < .5) & (R.rand(len(s)) < .16); m = hg.sum(); con.box(P[hg] - np.c_[np.zeros((m, 2)), 1.2 + 1.2 * R.rand(m)], np.c_[t * (.4 + .5 * R.rand(m)), np.full(m, .2), 1.4 + 1.8 * R.rand(m)], rot=np.c_[(R.rand(m) - .5) * .7, (R.rand(m) - .5) * .7, R.rand(m) * 3.1], jit=.2, tone=T(m, .25), xf=xf)   # slabs hanging by their steel
    # columns, and the bent steel where they snapped
    cx, cyy = np.linspace(-w / 2 + .5, w / 2 - .5, nx + 1), np.linspace(-d / 2 + .5, d / 2 - .5, ny + 1); P = np.stack(np.meshgrid(cx, cyy, (np.arange(nf) + .5) * fh, indexing='ij'), -1).reshape(-1, 3); s = D(P - [0, 0, 1.2]); a = s > 0; con.box(P[a], (.6, .6, fh), tone=T(a.sum(), .05), xf=xf)
    if not lod:
        tp = a & (D(P + [0, 0, fh * .8]) <= 0); q = P[tp] + [0, 0, fh / 2]
        for c in q:
            for _ in range(5):
                l = .6 + 1.8 * R.rand() ** 2; dx, dy = (R.rand(2) - .5) * 1.4; u = np.linspace(0, 1, 5)[:, None]; steel.rod(xf(c + (R.rand(3) - .5) * [.45, .45, 0] + np.c_[dx * u ** 2 * l, dy * u ** 2 * l, u * l * (1 - .35 * u * R.rand())]), .045, tone=.5)
        q = P[(s > .2) & (s < 1.6) & (R.rand(len(s)) < .25)]
        for c in q[:60]: u = np.linspace(0, 1, 8)[:, None]; l = 2 + 5 * R.rand(); dx, dy = (R.rand(2) - .5) * 2.; steel.rod(xf(c + np.c_[dx * u + .3 * np.sin(u * 7 + c[0]), dy * u, -l * u]), .05, tone=.3)   # cables, pipes and ducts that hang out of the break
    core = np.stack(np.meshgrid((np.arange(max(1, nx // 3) + 1) - max(1, nx // 3) / 2) * bay, [0], (np.arange(nf) + .5) * fh, indexing='ij'), -1).reshape(-1, 3); a = (D(core) > 0) & (core[:, 2] < bare); dark.box(core[a], (bay * 1.02, d * .42, fh), tone=T(a.sum()), xf=xf)   # lift shafts and stairs: nobody looks straight through
    if nx > 2 and not lod:   # some rooms still have their walls
        P = np.stack(np.meshgrid((np.arange(nx) + .5) * bay - w / 2, np.arange(1, ny) * bay - d / 2, (np.arange(nf) + .5) * fh, indexing='ij'), -1).reshape(-1, 3); a = (D(P) > .8) & (R.rand(len(P)) < .4) & (P[:, 2] < bare); dark.box(P[a], (bay, .14, fh), tone=T(a.sum(), .5), xf=xf)
    # four faces
    for side in range(4):
        n = nx if side < 2 else ny; sg = -1 if side % 2 == 0 else 1; L = (np.arange(n) + .5) * bay - n * bay / 2; F = np.arange(nf) * fh; l, f = [q.reshape(-1) for q in np.meshgrid(L, F, indexing='ij')]; off = sg * ((d if side < 2 else w) / 2); ax = 0 if side < 2 else 1
        at = lambda u, dep, z: np.stack([u, np.full_like(u, off + sg * dep), z] if ax == 0 else [np.full_like(u, off + sg * dep), u, z], -1)
        def put(M, du, dz, su, sz, th, dep=0., p=1., tn=None, edge=.3, jit=0.):
            P = at(l + du, dep, f + dz); s = D(P); a = (s > edge) & (R.rand(len(l)) < (p if style != 'curtain' else p * np.clip(1.25 - (P[:, 2] - bare) / 30., .25, 1.))); m = a.sum()
            if m: M.box(P[a], (su, th, sz) if ax == 0 else (th, su, sz), tone=T(m) if tn is None else tn, xf=xf, jit=jit, rot=np.where((s[a] < 2.2)[:, None], (R.rand(m, 3) - .5) * .10, 0))
        def panes(du, dz, su, sz, dep, p):
            P = at(l + du, dep, f + dz); s = D(P); pr = p * np.clip((s - .3) / 9., 0, 1) ** .7 * np.where(fb(P / 11., seed + 31) > .60, .25, 1.); pr = pr * np.clip((bare + 6 * np.sin(l * .5 + side) - P[:, 2]) / 14., 0, 1); a = R.rand(len(l)) < pr; m = a.sum(); tl = R.normal(size=(m, 2)) * .0045 + (R.rand(m, 1) < .05) * R.normal(size=(m, 2)) * .05
            gl.pane(P[a], ax, su, sz, tl, xf=xf)
            b = ~a & (s > .5) & (R.rand(len(l)) < .22) & (P[:, 2] < bare); m = b.sum(); dark.box(P[b] - np.array([0, sg * .25, 0] if ax == 0 else [sg * .25, 0, 0]) + np.c_[np.zeros((m, 2)), sz * .5 * R.rand(m)], (su * .96, .03, sz * .5) if ax == 0 else (.03, su * .96, sz * .5), tone=T(m, 1.), xf=xf, rot=np.c_[(R.rand(m) - .5) * .1, (R.rand(m) - .5) * .1, np.zeros(m)])   # blinds
        if style == 'curtain':
            put(steel, 0, 0., bay, .10, .16, .02, .97); put(steel, 0, .95, bay, .07, .12, .02, .92)
            for i in range(3): u = (i - 1) * bay / 3; put(steel, u - bay / 6, fh / 2, .07, fh, .20, .03, .96); panes(u, .95 + (fh - .95) / 2, bay / 3 - .06, fh - 1.02, 0., glass); panes(u, .48, bay / 3 - .06, .86, 0., min(1., glass + .12))
        elif style == 'punched':
            put(B, 0, .50, bay, 1.0, .40); put(B, 0, fh - .35, bay, .70, .40)
            for u, su in ((-bay / 2 + .45, .9), (0, .55), (bay / 2 - .45, .9)): put(B, u, fh / 2, su, fh - 1.6, .40)
            for u in (-.95, .95): put(B, u, 1.04, 1.5, .10, .62, .04); put(steel, u, 2.0, .06, 2.1, .08, -.10, .7); put(steel, u, 2.05, 1.3, .06, .08, -.10, .7); panes(u, 2.05, 1.34, 2.05, -.12, glass)
            put(B, 0, fh - .02, bay, .16, .58, .05)
            put(steel, -.95, 1.5, .8, .55, .6, .35, .05)
        elif style == 'ribbon':
            put(B, 0, .55, bay, 1.1, .34, .06); put(B, 0, fh - .14, bay, .30, .34)
            for i in range(3): u = (i - 1) * bay / 3; put(steel, u - bay / 6, 2.3, .07, 2.4, .14, -.05, .93); panes(u, 2.32, bay / 3 - .07, 2.42, -.08, glass)
        elif style == 'fins':
            put(B, 0, .22, bay, .44, .30, -.1)
            for i in range(3): u = (i - 1) * bay / 3; put(B, u - bay / 6, fh / 2, .26, fh, .80, .30, 1.); panes(u, fh / 2 + .2, bay / 3 - .26, fh - .5, -.1, glass)
        if roof and not lod: P = at(np.linspace(-n * bay / 2, n * bay / 2, n * 2), -.1, np.full(n * 2, h + .7)); a = D(P) > 1.; (B if style != 'curtain' else steel).box(P[a], (bay * .52, .35, 1.4) if ax == 0 else (.35, bay * .52, 1.4), tone=T(a.sum()), xf=xf)
    if roof:
        r = R.rand; hx, hy = (r() - .5) * w * .4, (r() - .5) * d * .4
        if D(np.array([hx, hy, h + 3])) > 2:
            con.box([[hx, hy, h + 2.4]], (w * .34, d * .32, 4.8), xf=xf); steel.box([[hx + w * .1, hy, h + 5.6]], (w * .16, d * .16, 1.6), xf=xf)
            if r() < .8: l = 6 + 12 * r(); steel.rod(xf(np.array([[hx, hy, h + 4], [hx + (r() - .5) * .8, hy, h + 4 + l * .6], [hx + (r() - .5) * 2, hy, h + 4 + l]])), .16, tone=.3); steel.rod(xf(np.array([[hx - 1.1, hy, h + 4 + l * .55], [hx + 1.1, hy, h + 4 + l * .55]])), .09, tone=.3)
        for _ in range(4):
            c = np.array([(r() - .5) * w * .8, (r() - .5) * d * .8, h + 1.1])
            if D(c) > 2: steel.box([c], (1.8 + 2 * r(), 1.8 + 2 * r(), 1.8), tone=.4, xf=xf)
    R = keep; return D, xf

def tank(x, y, z, r=2.1):   # a water tank on its legs
    for a in range(4): G['steel'].rod([[x + 1.7 * math.cos(a * 1.57 + .78), y + 1.7 * math.sin(a * 1.57 + .78), z], [x + 1.4 * math.cos(a * 1.57 + .78), y + 1.4 * math.sin(a * 1.57 + .78), z + 4]], .16, tone=.3)
    G['brick'].cyl((x, y, z + 4), r, r * .96, 4.2, 20, .2); G['steel'].cyl((x, y, z + 8.2), r * 1.05, .1, 1.5, 20, .3)
def pile(x, y, sx, sy, h, n, seed=1, big=2.6):   # a bank of broken concrete: a few great slabs, many small pieces, gravel between
    r = np.random.RandomState(seed); a = r.normal(size=(n, 2)) * .5; env = np.exp(-(a ** 2).sum(1) * 1.5); s = np.clip(np.exp(r.normal(size=n) * .75) * .42, .10, big); z = env * h * (.75 + .3 * r.rand(n)) - .35 - s * .1; c = np.c_[x + a[:, 0] * sx, y + a[:, 1] * sy, z]
    G['rub'].shards(c, np.c_[s * (1 + r.rand(n)), s * (1 + r.rand(n)), s * 1.2], np.c_[r.normal(size=(n, 2)) * .42, r.rand(n) * 6.28], .15 + .7 * r.rand(n))
    N = 44; g = np.linspace(-1.5, 1.5, N); X, Y = np.meshgrid(g, g, indexing='ij'); Z = np.exp(-(X ** 2 + Y ** 2) * 1.5) * h * .92 - .75 + (fb(np.stack([X * 6, Y * 6, X * 0 + seed], -1), seed) - .5) * h * .30; i = np.arange(N * N).reshape(N, N); G['rub'].raw(np.c_[(x + X * sx).ravel(), (y + Y * sy).ravel(), Z.ravel()], np.stack([i[:-1, :-1], i[1:, :-1], i[1:, 1:], i[:-1, 1:]], -1).reshape(-1, 4), .3)
    for _ in range(n // 26):
        b = r.normal(size=2) * .45; e = math.exp(-(b ** 2).sum() * 1.5); p = np.array([x + b[0] * sx, y + b[1] * sy, e * h * .8]); u = np.linspace(0, 1, 6)[:, None]; l = 1 + 3 * r.rand(); d = r.normal(size=2) * .7; G['steel'].rod(p + np.c_[d[0] * u ** 2 * l, d[1] * u ** 2 * l, u * l * (1 - .3 * u)], .05, tone=.5)
def beam(a, b, th, M='steel', tone=.4): G[M].rod([a, b], th, tone)
def rigid(x, y, z, yaw=0., pitch=0., roll=0.):
    from mathutils import Euler
    M = np.array(Euler((pitch, roll, yaw)).to_matrix()); return lambda v: v @ M.T + np.array([x, y, z])
def bus(x, y, z, tone, **k):
    f = rigid(x, y, z, **k); P, g, L, w, h = G['paint'], G['glass'], 11.4, 2.55, 3.0; P.box([[0, 0, .82], [0, 0, h - .16], [0, 0, h + .03]], [(w, L, 1.05), (w, L, .32), (w * .84, L * .97, .16)], tone=tone, xf=f); ys = np.linspace(-L / 2 + .08, L / 2 - .08, 8)
    for sx in (-1, 1): P.box(np.c_[np.full(8, sx * (w / 2 - .05)), ys, np.full(8, 2.1)], (.10, .18, 1.6), tone=tone, xf=f); ym = (ys[1:] + ys[:-1]) / 2; on = np.array([1, 0, 1, 1, 0, 1, 1]) > 0; g.pane(np.c_[np.full(7, sx * (w / 2 - .06)), ym, np.full(7, 2.08)][on], 1, 1.4, 1.4, R.normal(size=(on.sum(), 2)) * .006, xf=f)
    for sy in (-1, 1): P.box([[a * (w / 2 - .08), sy * (L / 2 - .05), 2.1] for a in (-1, 1)], (.16, .1, 1.6), tone=tone, xf=f)
    G['dark'].box([[0, 0, .3], [0, 0, 1.6]], [(w - .1, L - .2, .3), (.7, L * .8, 1.0)], tone=.3, xf=f); G['tyre'].box([[a, b, .45] for a in (-1.12, 1.12) for b in (-3.6, 3.5)], (.34, .98, .98), xf=f)
def car(x, y, z, tone, **k):
    f = rigid(x, y, z, **k); P = G['paint']; P.box([[0, 0, .60], [0, 1.45, .84], [0, -1.6, .86], [0, -.2, 1.47]], [(1.82, 4.4, .46), (1.72, 1.35, .13), (1.72, 1.05, .16), (1.36, 1.75, .07)], tone=tone, xf=f)
    for sx in (-.72, .72): P.box([[sx, .78, 1.17], [sx, -.18, 1.17], [sx, -1.08, 1.17]], (.07, .08, .64), rot=np.array([[.62, 0, 0], [0, 0, 0], [-.55, 0, 0]]), tone=tone, xf=f)
    G['glass'].pane(np.array([[0, .84, 1.17], [0, -1.12, 1.17]]), 0, 1.3, .7, np.array([[0, -.72], [0, .62]]), xf=f); G['dark'].box([[0, -.2, 1.0]], (1.45, 2.2, .3), xf=f); G['tyre'].box([[a, b, .34] for a in (-.82, .82) for b in (-1.4, 1.4)], (.24, .68, .68), xf=f)
def lamp(x, y, side, tilt, h=9.5):
    u = np.linspace(0, 1, 9); px = x + side * tilt * h * u ** 2; pz = -1.5 + (h + 1.5) * u * (1 - .10 * tilt * u); G['steel'].rod(np.c_[px, np.full(9, y), pz], .20, .3); a = np.linspace(0, 1, 7); G['steel'].rod(np.c_[px[-1] + side * 2.8 * a, np.full(7, y), pz[-1] + .75 * np.sin(a * 1.9) - side * tilt * 0], .12, .3); G['steel'].box([[px[-1] + side * 3.1, y, pz[-1] + .66]], (1.1, .42, .20), tone=.3)
def signal(x, y, side, arm=7.5, tilt=0.):   # a traffic light on its long arm over the street
    h = 7.; G['steel'].rod([[x, y, -2], [x + side * tilt * h, y, h]], .28, .3); a = np.linspace(0, 1, 8); q = np.c_[x + side * (tilt * h + arm * a), np.full(8, y), h - .3 + .5 * np.sin(a * 1.4) - arm * a * tilt * 1.2]; G['steel'].rod(q, .16, .3)
    for i in (4, 7): G['steel'].box([q[i] - [0, 0, .85]], (.42, .38, 1.25), rot=np.array([[0, .18 * (i - 5), 0]]), tone=.15)
def cable(a, b, sag, th=.055, n=26): t = np.linspace(0, 1, n)[:, None]; P = np.array(a, float) * (1 - t) + np.array(b, float) * t; P[:, 2] -= sag * (4 * t * (1 - t))[:, 0]; G['steel'].rod(P, th, .1)

TW = (-3., 252., 47, math.radians(33), 118.); TWB = [((13.5, -11, 101), 8.5), ((-13, -13, 60), 6.), ((-9, -12, 160), 9.)]; TWC = [(.80, -.30, .62, 101), (-1.0, -.35, .52, 97)]; FIRES += [((TW[0] + 3, TW[1] - 17, 101), 9000), ((TW[0] - 9, TW[1] - 15, 58), 6000)] if WHAT == 'tower' else []
exec(open(__file__.replace('city.py', 'plan.py')).read())

# ---------- materials ----------
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
def mat(name, cols, rough=.85, metal=0., soot=.6, bump=.3, grain=1., spec=.5, wet=0.):
    m = bpy.data.materials.new(name); m.use_nodes = True; N, L = m.node_tree.nodes, m.node_tree.links; b = N['Principled BSDF']; b.inputs['Metallic'].default_value = metal; b.inputs['Specular IOR Level'].default_value = spec
    at = N.new('ShaderNodeAttribute'); at.attribute_name = 'tone'; rp = N.new('ShaderNodeValToRGB'); e = rp.color_ramp.elements; e[0].color = (*cols[0], 1); e[1].color = (*cols[-1], 1)
    for i, c in enumerate(cols[1:-1]): q = e.new((i + 1) / (len(cols) - 1)); q.color = (*c, 1)
    L.new(at.outputs['Fac'], rp.inputs['Fac']); g = N.new('ShaderNodeNewGeometry')
    def noise(sc, det, ro=.6):
        mp = N.new('ShaderNodeMapping'); mp.inputs['Scale'].default_value = sc; L.new(g.outputs['Position'], mp.inputs['Vector']); n = N.new('ShaderNodeTexNoise'); n.inputs['Detail'].default_value = det; n.inputs['Roughness'].default_value = ro; L.new(mp.outputs['Vector'], n.inputs['Vector']); return n.outputs['Fac']
    def rng(x, a, b_, c, d): r = N.new('ShaderNodeMapRange'); L.new(x, r.inputs['Value']); [setattr(r.inputs[k], 'default_value', v) for k, v in zip(('From Min', 'From Max', 'To Min', 'To Max'), (a, b_, c, d))]; return r.outputs['Result']
    streak, spots, fine = noise((.7, .7, .05), 6), noise((.16, .16, .16), 7, .65), noise((2.2 * grain,) * 3, 9, .7)
    mu = N.new('ShaderNodeMath'); mu.operation = 'MAXIMUM'; L.new(rng(streak, .50, .70, 0, soot), mu.inputs[0]); L.new(rng(spots, .52, .70, 0, soot), mu.inputs[1]); mx = N.new('ShaderNodeMix'); mx.data_type = 'RGBA'; L.new(mu.outputs[0], mx.inputs['Factor']); L.new(rp.outputs['Color'], mx.inputs['A']); mx.inputs['B'].default_value = (.018, .017, .018, 1)
    hv = N.new('ShaderNodeMix'); hv.data_type = 'RGBA'; hv.blend_type = 'MULTIPLY'; hv.inputs['Factor'].default_value = 1.; L.new(mx.outputs['Result'], hv.inputs['A']); cr = N.new('ShaderNodeCombineColor'); v = rng(fine, .3, .7, .62, 1.25); [L.new(v, cr.inputs[i]) for i in range(3)]; L.new(cr.outputs['Color'], hv.inputs['B']); L.new(hv.outputs['Result'], b.inputs['Base Color'])
    L.new(rng(spots, .40, .62, rough - wet, rough), b.inputs['Roughness'])
    if bump: bp = N.new('ShaderNodeBump'); bp.inputs['Strength'].default_value = bump; bp.inputs['Distance'].default_value = .10; L.new(fine, bp.inputs['Height']); L.new(bp.outputs['Normal'], b.inputs['Normal'])
    return m
MT = {'con': mat('con', [(.22, .215, .21), (.34, .325, .305), (.45, .43, .40)], wet=.25), 'brick': mat('brk', [(.20, .085, .060), (.30, .135, .090), (.36, .22, .16)], soot=.55), 'steel': mat('stl', [(.05, .05, .055), (.16, .10, .07), (.26, .26, .27)], rough=.45, metal=.7, soot=.35, bump=0),
      'glass': mat('gls', [(.010, .014, .018), (.020, .028, .034)], rough=.05, soot=.12, bump=0, spec=1.), 'dark': mat('drk', [(.05, .045, .042), (.11, .10, .09), (.17, .155, .14)], soot=.6), 'rub': mat('rub', [(.075, .072, .072), (.13, .122, .118), (.21, .195, .18)], soot=.45, bump=.7, grain=1.6, wet=.18, spec=.3), 'paint': mat('pnt', [(.34, .05, .03), (.55, .33, .04), (.26, .29, .30), (.06, .13, .16)], rough=.35, soot=.5, bump=.05), 'tyre': mat('tyr', [(.015, .015, .015), (.03, .03, .03)], bump=0), 'bone': mat('bon', [(.3, .3, .3), (.5, .5, .5)])}
MT['glass'].node_tree.nodes['Principled BSDF'].inputs['Metallic'].default_value = 0.; MT['glass'].node_tree.nodes['Principled BSDF'].inputs['IOR'].default_value = 1.9   # coated glass: a strong mirror at a slant
for k, m in G.items(): m.bake(k, MT[k])

# ---------- light ----------
S = bpy.context.scene; from mathutils import Vector
KAZ, KEL = math.radians(1.5), math.radians(8.5); KEY = np.array([math.sin(KAZ) * math.cos(KEL), math.cos(KAZ) * math.cos(KEL), math.sin(KEL)])   # the burning horizon, straight behind the last tower
w = bpy.data.worlds.new('w'); S.world = w; w.use_nodes = True; N, L = w.node_tree.nodes, w.node_tree.links; bg = N['Background']; tc = N.new('ShaderNodeTexCoord'); sx = N.new('ShaderNodeSeparateXYZ'); L.new(tc.outputs['Generated'], sx.inputs[0])
def mth(op, a, b=None, c=None):
    m = N.new('ShaderNodeMath'); m.operation = op
    for i, q in enumerate((a, b, c)):
        if q is None: continue
        if isinstance(q, (int, float)): m.inputs[i].default_value = q
        else: L.new(q, m.inputs[i])
    return m.outputs[0]
dt = N.new('ShaderNodeVectorMath'); dt.operation = 'DOT_PRODUCT'; L.new(tc.outputs['Generated'], dt.inputs[0]); dt.inputs[1].default_value = tuple(KEY); el = mth('MAXIMUM', sx.outputs[2], 0.); fw = mth('MAXIMUM', dt.outputs['Value'], 0.)
hz = mth('EXPONENT', mth('MULTIPLY', el, -6.)); g1 = mth('MULTIPLY', mth('POWER', fw, 5.), hz); g2 = mth('POWER', fw, 40.)
def col(f, c):
    m = N.new('ShaderNodeVectorMath'); m.operation = 'SCALE'; m.inputs[0].default_value = c; L.new(f, m.inputs['Scale']); return m.outputs[0]
def add(a, b): m = N.new('ShaderNodeVectorMath'); m.operation = 'ADD'; L.new(a, m.inputs[0]); L.new(b, m.inputs[1]); return m.outputs[0]
sky = add(add(col(g1, (3.2, 1.12, .30)), col(g2, (5.0, 2.2, .75))), add(col(mth('ADD', .55, mth('MULTIPLY', el, .9)), (.050, .098, .135)), col(hz, (.16, .070, .040)))); L.new(sky, bg.inputs['Color'])
su = bpy.data.lights.new('sun', 'SUN'); su.energy = 14.; su.angle = math.radians(5.); su.color = (1., .50, .18); so = bpy.data.objects.new('sun', su); so.rotation_euler = Vector(KEY).to_track_quat('Z', 'Y').to_euler(); bpy.context.collection.objects.link(so)
FL = []
for i, (p, e) in enumerate(FIRES):
    l = bpy.data.lights.new('fire%d' % i, 'POINT'); l.energy = e; l.color = (1., .33, .07); l.shadow_soft_size = .8; o = bpy.data.objects.new('fire%d' % i, l); o.location = p; bpy.context.collection.objects.link(o); FL.append(o)
wm = bpy.data.materials.new('wm'); wm.use_nodes = True; b = wm.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value = (.012, .016, .018, 1); b.inputs['Roughness'].default_value = .08
water = bpy.data.meshes.new('water'); water.from_pydata([(-4000, -50, 0), (4000, -50, 0), (4000, 6000, 0), (-4000, 6000, 0)], [], [(0, 1, 2, 3)]); wo = bpy.data.objects.new('water', water); bpy.context.collection.objects.link(wo); water.materials.append(wm); wo.is_holdout = True

# ---------- the eye ----------
cd = bpy.data.cameras.new('c'); cd.sensor_fit = 'VERTICAL'; cd.sensor_height = 24; cd.lens = 24 * FOC; cd.shift_y = HOR - .5; cd.clip_end = 6000; c = bpy.data.objects.new('c', cd); bpy.context.collection.objects.link(c); S.camera = c; c.location = (0, 0, EYE); c.rotation_euler = (math.pi / 2, 0, 0)
S.render.engine = 'CYCLES'; C = S.cycles; C.device = 'CPU'; C.samples = SPP; C.use_adaptive_sampling = True; C.adaptive_threshold = .02; C.max_bounces = 5; C.diffuse_bounces = 3; C.glossy_bounces = 3; C.sample_clamp_indirect = 6; C.use_denoising = True; C.denoiser = 'OPENIMAGEDENOISE'; C.denoising_input_passes = 'RGB_ALBEDO_NORMAL'; C.denoising_prefilter = 'ACCURATE'; C.pixel_filter_type = 'BLACKMAN_HARRIS'; C.filter_width = 1.3
S.render.film_transparent = True; S.render.resolution_x, S.render.resolution_y, S.render.resolution_percentage = W, H, PCT; VL = S.view_layers[0]; VL.use_pass_z = True; im = S.render.image_settings
if WHAT == 'mirror':
    c.location = (0, 0, -EYE); cd.shift_y = .5 - HOR; wo.hide_render = True
    for o in bpy.data.objects:
        if o.type == 'MESH' and o is not wo: v = np.empty(len(o.data.vertices) * 3, 'f4'); o.data.vertices.foreach_get('co', v); v[2::3] = np.maximum(v[2::3], 0.); o.data.vertices.foreach_set('co', v); o.data.update()
if WHAT.startswith('air'):   # the key light in the air between the houses, and nothing else: every surface black, the street full of haze
    k = bpy.data.materials.new('soot'); k.use_nodes = True; q = k.node_tree.nodes['Principled BSDF']; q.inputs['Base Color'].default_value = (0, 0, 0, 1); q.inputs['Specular IOR Level'].default_value = 0; wo.hide_render = True
    for o in bpy.data.objects:
        if o.type == 'MESH': o.data.materials.clear(); o.data.materials.append(k)
    d = bpy.data.meshes.new('air'); x0, x1, y0, y1, h = -260, 260, -3, 900, 260; d.from_pydata([(x, y, z) for z in (-1, h) for y in (y0, y1) for x in (x0, x1)], [], [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)]); ao = bpy.data.objects.new('air', d); bpy.context.collection.objects.link(ao)
    v = bpy.data.materials.new('air'); v.use_nodes = True; N2, L2 = v.node_tree.nodes, v.node_tree.links; N2.remove(N2['Principled BSDF']); vs = N2.new('ShaderNodeVolumeScatter'); vs.inputs['Anisotropy'].default_value = .72; L2.new(vs.outputs[0], N2['Material Output'].inputs['Volume']); vs.inputs['Density'].default_value = 1 / 420.
    d.materials.append(v); C.volume_bounces = 0; C.max_bounces = 0; C.denoising_input_passes = 'RGB'; S.render.film_transparent = False; su.color = (1, 1, 1); su.angle = math.radians(1.2)
for p in PASS:
    so.hide_render = p != 'key'; bg.mute = p == 'fire'
    if p == 'key': sv = [(l.from_socket, l.to_socket) for l in L if l.to_socket == bg.inputs['Color']]; bg.inputs['Strength'].default_value = 0.
    else: bg.inputs['Strength'].default_value = 0. if p == 'fire' else 1.
    for o in FL: o.hide_render = p != 'fire'
    z = p == PASS[0]; im.media_type = 'MULTI_LAYER_IMAGE' if z else 'IMAGE'; im.file_format = 'OPEN_EXR_MULTILAYER' if z else 'OPEN_EXR'; im.color_depth = '16'; im.exr_codec = 'ZIP'; S.render.filepath = '%s/%s_%s.exr' % (OUT, WHAT, p); bpy.ops.render.render(write_still=True)
