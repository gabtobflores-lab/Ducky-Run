#!/usr/bin/env python3
"""The ruined avenue of the Doomsday event, modelled from nothing and rendered with Blender's Cycles (pip install bpy, in its own environment).
Usage: python3 city.py <out folder> <what: view|tower|roof|wreck|mirror|beams> [width height samples]
Everything is built bay by bay and floor by floor, then broken: a damage field decides which slab, column and window frame still stands.
view_day, view_fire.exr      what the eye sees above the water, by the day's light (with its distance) and by the fires' light alone. Without the tower at the end of the street:
tower_day, roof_day.exr      that one is a picture of its own (and its broken top, seen from above), because it falls: straight down the street, towards the eye
wreck_day, wreck_fire.exr    what is left of it, lying in the water
beams_day.exr                the sun's light in the dust between the houses, and nothing else
mirror_day, mirror_fire.exr  the same from as far under the water: its reflection (what lies under the water is pressed flat first, or it would stand in the way)"""
import sys, math
import numpy as np
import bpy
OUT, WHAT = sys.argv[1], sys.argv[2]
W, H, SPP = [int(x) for x in (sys.argv[3:6] or (1250, 1600, 48))]
R = np.random.RandomState(11)
EYE, FOC, HOR = 9.0, .75, .60            # the eye's height (m), focal length and the horizon's place, in picture heights

# ---------- noise and damage ----------
def vnoise(p, seed):
    i = np.floor(p).astype(np.int64); f = p - i; f = f * f * (3 - 2 * f); o = 0
    for dx in (0, 1):
        for dy in (0, 1):
            for dz in (0, 1):
                n = (i[..., 0] + dx) * 374761393 + (i[..., 1] + dy) * 668265263 + (i[..., 2] + dz) * 2147483647 + seed * 1274126177
                n = (n ^ (n >> 13)) * 1274126177 & 0xffffffff; h = ((n ^ (n >> 16)) & 0xffff) / 65535.
                o = o + h * np.where(dx, f[..., 0], 1 - f[..., 0]) * np.where(dy, f[..., 1], 1 - f[..., 1]) * np.where(dz, f[..., 2], 1 - f[..., 2])
    return o
class Dmg:
    """> 0 where the building still stands"""
    def __init__(s, w, d, h, seed, cut, bites): s.w, s.d, s.h, s.seed, s.cut, s.bites = w, d, h, seed, cut, bites
    def __call__(s, p):
        a, lean, rough = s.cut
        q = p / np.array([s.w, s.d, 1.])
        top = s.h * (1 - a * np.clip(.5 + lean[0] * q[..., 0] + lean[1] * q[..., 1], 0, 1.3)) + rough * (vnoise(np.stack([p[..., 0] / 7, p[..., 1] / 7, p[..., 2] * 0], -1), s.seed) - .5) * 2 + rough * .45 * (vnoise(p / 2.6, s.seed + 5) - .5) * 2
        o = top - p[..., 2]
        for c, r in s.bites: o = np.minimum(o, np.linalg.norm(p - np.array(c), axis=-1) - r - (vnoise(p / 5., s.seed + 9) - .5) * r * .9 - (vnoise(p / 1.7, s.seed + 13) - .5) * r * .35)
        return o

# ---------- boxes by the hundred thousand ----------
class Boxes:
    def __init__(s): s.v, s.c = [], []
    def add(s, ctr, size, rot=None, jit=0., tone=None, xf=None):
        ctr = np.atleast_2d(np.asarray(ctr, float)); n = len(ctr)
        if not n: return
        size = np.broadcast_to(np.asarray(size, float), (n, 3)); u = np.array([[x, y, z] for z in (-.5, .5) for y in (-.5, .5) for x in (-.5, .5)])
        v = u[None] * size[:, None]
        if jit is not None and np.any(jit): v = v + (R.rand(n, 8, 3) - .5) * np.reshape(jit, (-1, 1, 1)) * np.minimum(size[:, None], 1.6)
        if rot is not None:
            a, b, c = [np.broadcast_to(rot[..., k], (n,)) for k in range(3)]
            for ax, an in ((0, a), (1, b), (2, c)):
                i, j = [(1, 2), (2, 0), (0, 1)][ax]; cs, sn = np.cos(an)[:, None], np.sin(an)[:, None]; vi, vj = v[..., i].copy(), v[..., j].copy(); v[..., i] = vi * cs - vj * sn; v[..., j] = vi * sn + vj * cs
        v = v + ctr[:, None]
        if xf is not None: v = xf(v)
        s.v.append(v); s.c.append(np.broadcast_to(np.asarray(R.rand(n) if tone is None else tone, float), (n,)))
    def mesh(s, name, mat):
        if not s.v: return
        v = np.concatenate(s.v); c = np.concatenate(s.c); n = len(v); F = np.array([[0, 2, 3, 1], [4, 5, 7, 6], [0, 1, 5, 4], [2, 6, 7, 3], [0, 4, 6, 2], [1, 3, 7, 5]])
        f = (F[None] + np.arange(n)[:, None, None] * 8).reshape(-1); m = bpy.data.meshes.new(name); m.vertices.add(n * 8); m.vertices.foreach_set('co', v.reshape(-1).astype('float32')); m.loops.add(n * 24); m.loops.foreach_set('vertex_index', f.astype('int32')); m.polygons.add(n * 6); m.polygons.foreach_set('loop_start', np.arange(0, n * 24, 4, dtype='int32'))
        a = m.attributes.new('tone', 'FLOAT', 'POINT'); a.data.foreach_set('value', np.repeat(c, 8).astype('float32')); m.update(calc_edges=True); o = bpy.data.objects.new(name, m); bpy.context.collection.objects.link(o); m.materials.append(mat); print(name, n); return o

con, brick, steel, glass, rub, dark, wrub = [Boxes() for _ in range(7)]; STREET = con, steel, glass, dark; TOWER = Boxes(), Boxes(), Boxes(), Boxes(); WRECK = Boxes(), Boxes(), Boxes(), Boxes()
def build(g): global con, steel, glass, dark; con, steel, glass, dark = g
FIRES = []

# ---------- one building ----------
def building(x, y, nx, ny, nf, seed, cut=(.45, (.6, .3), 6.), bites=(), style='punched', mat=None, bay=3.7, fh=3.7, lean=0., sink=0., fire=0, detail=1, lay=None):
    """x, y: the middle of its foot. nx, ny: bays; nf: floors"""
    global R
    keep = R; R = np.random.RandomState(seed); w, d, h = nx * bay, ny * bay, nf * fh; D = Dmg(w, d, h, seed, cut, bites); B = mat or con; tone = R.rand()
    cl, sl = math.cos(lean), math.sin(lean); px = -np.sign(lean) * w / 2 if lean else 0
    def xf(v):
        o = v.copy()
        if lean: a = v[..., 0] - px * -1; o[..., 0] = a * cl + v[..., 2] * sl + px * -1; o[..., 2] = -a * sl + v[..., 2] * cl
        if lay is not None: return lay(o)                                                                                                             # (a piece that lies somewhere)
        o[..., 0] += x; o[..., 1] += y; o[..., 2] -= sink; return o
    T = lambda n, s=.10: np.clip(tone + (R.rand(n) - .5) * s, 0, 1)
    k = 3 if detail else 1; t = bay / k; gx, gy = (np.arange(nx * k) + .5) * t - w / 2, (np.arange(ny * k) + .5) * t - d / 2; gz = np.arange(1, nf + 1) * fh
    X, Y, Z = np.meshgrid(gx, gy, gz, indexing='ij'); P = np.stack([X, Y, Z], -1).reshape(-1, 3); s = D(P); a = s > .25; e = a & (s < 1.6)          # slabs, tile by tile, ragged where they broke off
    con.add(P[a & ~e], (t * 1.002, t * 1.002, .34), tone=T((a & ~e).sum()), xf=xf); con.add(P[e], (t * 1.02, t * 1.02, .36), jit=.34, rot=np.stack([(R.rand(e.sum()) - .5) * .12, (R.rand(e.sum()) - .5) * .12, R.rand(e.sum()) * 0], -1), tone=T(e.sum(), .3), xf=xf)
    hang = (s > .1) & (s < 1.2) & (R.rand(len(s)) < .10)                                                                                        # slabs that hang by their steel
    m = hang.sum(); con.add(P[hang] + np.c_[np.zeros(m), np.zeros(m), -R.rand(m) * 1.5 - .8], np.c_[t * (.8 + R.rand(m)), np.full(m, .28), 1.6 + 2.2 * R.rand(m)], rot=np.c_[(R.rand(m) - .5) * 1.3, (R.rand(m) - .5) * .9, R.rand(m) * 3.14], jit=.35, tone=T(m, .3), xf=xf)
    cx, cy = np.arange(nx + 1) * bay - w / 2, np.arange(ny + 1) * bay - d / 2; cx = np.clip(cx, -w / 2 + .3, w / 2 - .3); cy = np.clip(cy, -d / 2 + .3, d / 2 - .3)
    X, Y, Z = np.meshgrid(cx, cy, (np.arange(nf) + .5) * fh, indexing='ij'); P = np.stack([X, Y, Z], -1).reshape(-1, 3); s = D(P - np.array([0, 0, 1.4])); a = s > 0; con.add(P[a], (.55, .55, fh), jit=np.where(s[a] < 2, .25, 0.), tone=T(a.sum()), xf=xf)
    if detail:
        tp = a & (D(P + np.array([0, 0, fh - 1.4])) <= 0); q = P[tp]; m = len(q)                                                                      # bent steel, where the columns snapped
        for i in range(4): l = .5 + 1.5 * R.rand(m) ** 2; r = np.c_[(R.rand(m) - .5) * .9, (R.rand(m) - .5) * .9, np.zeros(m)]; dr = np.c_[np.sin(r[:, 1]), -np.sin(r[:, 0]), np.cos(r[:, 0]) * np.cos(r[:, 1])]; steel.add(q + np.c_[(R.rand(m) - .5) * .4, (R.rand(m) - .5) * .4, np.full(m, fh / 2)] + dr * l[:, None] / 2, np.c_[np.full((m, 2), .04), l], rot=r, xf=xf)
    if detail and nx > 2 and ny > 2:                                                                                                               # rooms: walls inside, so that no one looks straight through
        X, Y, Z = np.meshgrid((np.arange(nx) + .5) * bay - w / 2, (np.arange(1, ny)) * bay - d / 2, (np.arange(nf) + .5) * fh, indexing='ij'); P = np.stack([X, Y, Z], -1).reshape(-1, 3); a = (D(P) > .6) & (R.rand(len(P)) < .62); dark.add(P[a], (bay, .16, fh), tone=T(a.sum(), .4), xf=xf)
        X, Y, Z = np.meshgrid(np.arange(1, nx) * bay - w / 2, (np.arange(ny) + .5) * bay - d / 2, (np.arange(nf) + .5) * fh, indexing='ij'); P = np.stack([X, Y, Z], -1).reshape(-1, 3); a = (D(P) > .6) & (R.rand(len(P)) < .62); dark.add(P[a], (.16, bay, fh), tone=T(a.sum(), .4), xf=xf)
    for side in range(4):                                                                                                                          # the four faces
        n = nx if side < 2 else ny; sg = -1 if side % 2 == 0 else 1; L = (np.arange(n) + .5) * bay - n * bay / 2; F = np.arange(nf) * fh; l, f = [q.reshape(-1) for q in np.meshgrid(L, F, indexing='ij')]; off = sg * ((d if side < 2 else w) / 2)
        def put(du, dz, su, sz, th, B2=None, dep=0., p=1., jit=0., tn=None):
            u = l + du; o = np.full_like(u, off + sg * dep); P = np.stack([u, o, f + dz] if side < 2 else [o, u, f + dz], -1); s = D(P); a = (s > .15) & (R.rand(len(u)) < p); m = a.sum()
            if m: (B2 or B).add(P[a], (su, th, sz) if side < 2 else (th, su, sz), jit=np.where(s[a] < 1.5, .30, jit), tone=T(m, .14) if tn is None else tn, xf=xf)
        if style == 'punched':
            put(0, .55, bay, 1.1, .34); put(0, fh - .3, bay, .6, .34); put(0, 1.14, bay + .02, .12, .52)
            for u in (-bay / 2 + .32, 0, bay / 2 - .32): put(u, fh / 2, .62 if u else .5, fh - 1.6, .34)
            for u in (-bay / 4, bay / 4): put(u, fh / 2 + .02, .07, fh - 1.6, .10, steel, -.06, .55); put(u, fh / 2 + .3, bay / 2 - .5, .07, .10, steel, -.06, .55); put(u, fh / 2, bay / 2 - .5, fh - 1.7, .03, glass, -.10, .16, 0.)
        elif style == 'ribbon':
            put(0, .60, bay, 1.2, .30); put(0, fh - .2, bay, .4, .30); put(0, 1.22, bay + .02, .08, .40, steel)
            for u in (-bay / 3, 0, bay / 3): put(u - bay / 6, fh / 2 + .4, .08, fh - 1.6, .14, steel, 0., .8)
            for u in (-bay / 3, 0, bay / 3): put(u, fh / 2 + .4, bay / 3 - .1, fh - 1.62, .03, glass, -.04, .26)
        elif style == 'fins':
            put(0, .35, bay, .7, .26, dep=-.2)
            for u in (-bay / 2 + .2, -bay / 6, bay / 6): put(u, fh / 2, .34, fh, .95, dep=.22)
            for u in (-bay / 3 + .02, 0, bay / 3): put(u, fh / 2 + .3, bay / 3 - .3, fh - .8, .03, glass, -.2, .22)
        elif style == 'glass':
            put(0, .16, bay, .34, .30, steel)
            for u in (-bay / 2, -bay / 4, 0, bay / 4): put(u, fh / 2, .09, fh, .20, steel, 0., .93)
            put(0, fh * .42, bay, .07, .12, steel, 0., .85)
            for u in (-3 * bay / 8, -bay / 8, bay / 8, 3 * bay / 8): put(u, fh * .72, bay / 4 - .06, fh * .52, .03, glass, 0., .42); put(u, fh * .22, bay / 4 - .06, fh * .36, .03, glass, 0., .42)
    for _ in range(fire):                                                                                                                         # somewhere inside, it still burns
        for _ in range(60):
            i, j = R.randint(0, max(1, nf - 1)), R.randint(0, ny); sgn = -np.sign(x) if x else 1; P = np.array([sgn * (w / 2 - bay * .6), (j + .5) * bay - d / 2, i * fh + 1.0])
            if D(P + np.array([0, 0, 1.5])) > 0 and i > 1: FIRES.append(tuple(xf(P[None])[0])); break
    R = keep; return D

def pile(x, y, sx, sy, hgt, n, big=2.4, seed=1):                                                                                                      # rubble: a heap of broken slabs and blocks
    r = np.random.RandomState(seed); a = r.normal(size=(n, 2)) * .55; env = np.exp(-(a ** 2).sum(1) * 1.1); z = env * hgt * (.55 + .5 * r.rand(n)) - .5; s = np.exp(r.normal(size=n) * .55) * .75; s = np.clip(s, .22, big); fl = r.rand(n) < .45; size = np.stack([s * (1 + r.rand(n)), s * (.7 + .7 * r.rand(n)), np.where(fl, .28, s * (.5 + .5 * r.rand(n)))], -1)
    rub.add(np.c_[x + a[:, 0] * sx, y + a[:, 1] * sy, z], size, rot=np.c_[(r.rand(n) - .5) * 1.5, (r.rand(n) - .5) * 1.5, r.rand(n) * 6.28], jit=.45)
    m = n // 9; b = r.normal(size=(m, 2)) * .5; e = np.exp(-(b ** 2).sum(1) * 1.1); l = 1.2 + 3 * r.rand(m); steel.add(np.c_[x + b[:, 0] * sx, y + b[:, 1] * sy, e * hgt * .8 + .2], np.c_[np.full((m, 2), .06), l], rot=np.c_[(r.rand(m) - .5) * 2.4, (r.rand(m) - .5) * 2.4, r.rand(m) * 6])
    con.add([[x, y, hgt * .10 - 1.2]], (sx * 1.0, sy * 1.0, hgt * .5 + 1.6), jit=.9)
paint, tyre = Boxes(), Boxes()
def rigid(x, y, z, yaw=0., pitch=0., roll=0.):
    from mathutils import Euler
    M = np.array(Euler((pitch, roll, yaw)).to_matrix())
    return lambda v: v @ M.T + np.array([x, y, z])
def bus(x, y, z, tone, **k):
    f = rigid(x, y, z, **k); L, w, h = 11., 2.6, 2.9; paint.add([[0, 0, .75], [0, 0, h - .12]], [(w, L, 1.1), (w, L, .24)], tone=tone, xf=f); paint.add([[0, 0, h + .04]], (w * .82, L * .96, .14), tone=tone, xf=f)
    ys = np.linspace(-L / 2 + .08, L / 2 - .08, 9)
    for sx in (-1, 1): paint.add(np.c_[np.full(9, sx * (w / 2 - .05)), ys, np.full(9, 2.05)], (.10, .16, 1.55), tone=tone, xf=f); g = np.array([1, 0, 1, 1, 0, 0, 1, 1]) > 0; ym = (ys[1:] + ys[:-1]) / 2; glass.add(np.c_[np.full(8, sx * (w / 2 - .06)), ym, np.full(8, 2.05)][g], (.03, 1.2, 1.4), xf=f); dark.add(np.c_[np.full(3, sx * .5), [-3, 0, 3], np.full(3, 1.6)], (.5, .5, .9), xf=f)
    for sy in (-1, 1): paint.add([[-w / 2 + .08, sy * (L / 2 - .05), 2.], [w / 2 - .08, sy * (L / 2 - .05), 2.]], (.16, .1, 1.5), tone=tone, xf=f); glass.add([[0, sy * (L / 2 - .04), 2.1]], (w - .3, .03, 1.2), xf=f)
    dark.add([[0, 0, .28]], (w - .1, L - .2, .3), xf=f); tyre.add([[a, b, .42] for a in (-1.15, 1.15) for b in (-3.6, 3.4)], (.34, 1., .95), xf=f)
def car(x, y, z, tone, **k):
    f = rigid(x, y, z, **k); paint.add([[0, 0, .62], [0, 1.45, .82], [0, -1.55, .84], [0, -.15, 1.44]], [(1.8, 4.3, .5), (1.7, 1.3, .16), (1.7, 1.1, .20), (1.35, 1.7, .10)], jit=.10, tone=tone, xf=f)
    for sx in (-.72, .72): paint.add([[sx, .75, 1.14], [sx, -.15, 1.14], [sx, -1.0, 1.14]], (.08, .10, .60), rot=np.array([[.55, 0, 0], [0, 0, 0], [-.5, 0, 0]]), tone=tone, xf=f)
    glass.add([[0, .82, 1.14]], (1.3, .03, .66), rot=np.array([[.9, 0, 0]]), xf=f); dark.add([[0, -.2, .95]], (1.5, 2.2, .3), xf=f); tyre.add([[a, b, .34] for a in (-.82, .82) for b in (-1.35, 1.35)], (.24, .68, .68), xf=f)
def rod(P, th, B=None):   # a bent pipe or a cable, piece by piece
    P = np.asarray(P, float); d = P[1:] - P[:-1]; l = np.linalg.norm(d, axis=1); (B or steel).add((P[1:] + P[:-1]) / 2, np.c_[np.full((len(l), 2), th), l * 1.04], rot=np.c_[-np.arcsin(np.clip(d[:, 1] / l, -1, 1)), np.arctan2(d[:, 0], d[:, 2]), np.zeros(len(l))])
def lamp(x, y, side, tilt, h=9.):
    t = np.linspace(0, 1, 9); px = x + side * (tilt * h * t ** 2); pz = -1 + h * t * (1 - .12 * tilt * t); rod(np.c_[px, np.full(9, y), pz], .17); e = np.array([px[-1], y, pz[-1]]); a = np.linspace(0, 1, 6); rod(np.c_[e[0] + side * 2.6 * a, np.full(6, y), e[2] + .7 * np.sin(a * 2.2) - tilt * 1.5 * a], .12); dark.add([[e[0] + side * 2.9, y, e[2] + .45 - tilt * 1.5]], (1.1, .42, .20), rot=np.array([[0, tilt * .5 * side, 0]]))
def cable(a, b, sag, th=.07, n=22): t = np.linspace(0, 1, n)[:, None]; P = np.array(a) * (1 - t) + np.array(b) * t; P[:, 2] -= sag * (4 * t * (1 - t))[:, 0]; rod(P, th)
exec(open(__file__.replace('city.py', 'plan.py')).read())

# ---------- materials ----------
def mat(name, cols, rough=.9, metal=0., soot=.75, bump=.25, scale=1.):
    m = bpy.data.materials.new(name); m.use_nodes = True; N, L = m.node_tree.nodes, m.node_tree.links; b = N['Principled BSDF']; b.inputs['Roughness'].default_value = rough; b.inputs['Metallic'].default_value = metal
    at = N.new('ShaderNodeAttribute'); at.attribute_name = 'tone'; rp = N.new('ShaderNodeValToRGB'); e = rp.color_ramp.elements; e[0].color = (*cols[0], 1); e[1].color = (*cols[-1], 1)
    for i, c in enumerate(cols[1:-1]): q = e.new((i + 1) / (len(cols) - 1)); q.color = (*c, 1)
    L.new(at.outputs['Fac'], rp.inputs['Fac']); g = N.new('ShaderNodeNewGeometry'); mp = N.new('ShaderNodeMapping'); mp.inputs['Scale'].default_value = (.55 * scale, .55 * scale, .10 * scale); L.new(g.outputs['Position'], mp.inputs['Vector'])   # rain and soot run down the walls
    n1 = N.new('ShaderNodeTexNoise'); n1.inputs['Detail'].default_value = 8; n1.inputs['Roughness'].default_value = .62; L.new(mp.outputs['Vector'], n1.inputs['Vector']); n2 = N.new('ShaderNodeTexNoise'); n2.inputs['Scale'].default_value = 1.6 * scale; n2.inputs['Detail'].default_value = 10; L.new(g.outputs['Position'], n2.inputs['Vector'])
    r1 = N.new('ShaderNodeMapRange'); r1.inputs['From Min'].default_value = .42; r1.inputs['From Max'].default_value = .66; L.new(n1.outputs['Fac'], r1.inputs['Value']); mx = N.new('ShaderNodeMix'); mx.data_type = 'RGBA'; mu = N.new('ShaderNodeMath'); mu.operation = 'MULTIPLY'; mu.inputs[1].default_value = soot; L.new(r1.outputs['Result'], mu.inputs[0])
    L.new(mu.outputs[0], mx.inputs['Factor']); L.new(rp.outputs['Color'], mx.inputs['A']); mx.inputs['B'].default_value = (.022, .020, .020, 1); m2 = N.new('ShaderNodeMix'); m2.data_type = 'RGBA'; m2.blend_type = 'OVERLAY'; m2.inputs['Factor'].default_value = .55; L.new(mx.outputs['Result'], m2.inputs['A']); L.new(n2.outputs['Fac'], m2.inputs['B']); L.new(m2.outputs['Result'], b.inputs['Base Color'])
    if bump: bp = N.new('ShaderNodeBump'); bp.inputs['Strength'].default_value = bump; bp.inputs['Distance'].default_value = .25; L.new(n2.outputs['Fac'], bp.inputs['Height']); L.new(bp.outputs['Normal'], b.inputs['Normal'])
    return m
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
mc, ms = mat('con', [(.26, .25, .24), (.36, .33, .30), (.44, .40, .35)]), mat('stl', [(.10, .075, .06), (.20, .13, .09)], rough=.6, metal=.55, soot=.3, bump=0); mg, md = mat('gls', [(.02, .025, .03), (.05, .06, .065)], rough=.08, soot=.35, bump=0), mat('drk', [(.12, .11, .10), (.22, .19, .17)], soot=.8)
for g, n in ((STREET, ''), (TOWER, ' (tower)'), (WRECK, ' (wreck)')): g[0].mesh('concrete' + n, mc); g[1].mesh('steel' + n, ms); g[2].mesh('glass' + n, mg); g[3].mesh('rooms' + n, md)
brick.mesh('brick', mat('brk', [(.25, .13, .09), (.34, .20, .14), (.30, .24, .20)], soot=.7)); mr_ = mat('rub', [(.20, .18, .17), (.34, .30, .27), (.42, .38, .33)], soot=.5); rub.mesh('rubble', mr_); wrub.mesh('rubble (wreck)', mr_)
paint.mesh('paint', mat('pnt', [(.42, .10, .05), (.50, .33, .08), (.30, .34, .33), (.10, .24, .27)], rough=.5, soot=.55, bump=.1)); tyre.mesh('tyres', mat('tyr', [(.02, .02, .02), (.03, .03, .03)], bump=0))

# ---------- light: a low sun down the street, a burning horizon, a dark lid of smoke; and the fires, kept apart so that they can flicker ----------
S = bpy.context.scene; w = bpy.data.worlds.new('w'); S.world = w; w.use_nodes = True; N, L = w.node_tree.nodes, w.node_tree.links; bg = N['Background']; tc = N.new('ShaderNodeTexCoord'); sx = N.new('ShaderNodeSeparateXYZ'); L.new(tc.outputs['Generated'], sx.inputs['Vector'])
SAZ, SEL = math.radians(-52), math.radians(31)      # it stands far to the left, over the roofs and out of sight: its light falls across the street
SUN = np.array([math.sin(SAZ) * math.cos(SEL), math.cos(SAZ) * math.cos(SEL), math.sin(SEL)])
rp = N.new('ShaderNodeValToRGB'); e = rp.color_ramp.elements; e[0].position = 0.; e[0].color = (.95, .36, .12, 1); e[1].position = 1.; e[1].color = (.085, .135, .190, 1); q = e.new(.10); q.color = (.80, .33, .15, 1); q = e.new(.32); q.color = (.20, .165, .175, 1); mz = N.new('ShaderNodeMath'); mz.operation = 'ABSOLUTE'; L.new(sx.outputs['Z'], mz.inputs[0]); L.new(mz.outputs[0], rp.inputs['Fac'])
dt = N.new('ShaderNodeVectorMath'); dt.operation = 'DOT_PRODUCT'; L.new(tc.outputs['Generated'], dt.inputs[0]); dt.inputs[1].default_value = tuple(SUN); mr = N.new('ShaderNodeMapRange'); mr.inputs['From Min'].default_value = -.4; mr.inputs['From Max'].default_value = 1.; mr.inputs['To Min'].default_value = .50; mr.inputs['To Max'].default_value = 1.7; L.new(dt.outputs['Value'], mr.inputs['Value']); L.new(rp.outputs['Color'], bg.inputs['Color']); L.new(mr.outputs['Result'], bg.inputs['Strength'])
from mathutils import Vector
su = bpy.data.lights.new('sun', 'SUN'); su.energy = 9.; su.angle = math.radians(1.6); su.color = (1., .58, .28); so = bpy.data.objects.new('sun', su); so.rotation_euler = Vector(SUN).to_track_quat('Z', 'Y').to_euler(); bpy.context.collection.objects.link(so)
VL = S.view_layers[0]
FIRES += {'wreck': WFIRES, 'tower': TFIRES}.get(WHAT, [])
for i, p in enumerate(FIRES):
    l = bpy.data.lights.new('f%d' % i, 'POINT'); dist = max(20, p[1]); l.energy = 2600 * (dist / 60) ** .6; l.color = (1., .36, .08); l.shadow_soft_size = .7; o = bpy.data.objects.new('f%d' % i, l); o.location = p; bpy.context.collection.objects.link(o)

# ---------- the eye ----------
cd = bpy.data.cameras.new('c'); cd.sensor_fit = 'VERTICAL'; cd.sensor_height = 24; cd.lens = 24 * FOC; cd.shift_y = HOR - .5; cd.clip_end = 5000; c = bpy.data.objects.new('c', cd); bpy.context.collection.objects.link(c); S.camera = c
S.render.engine = 'CYCLES'; C = S.cycles; C.device = 'CPU'; C.samples = SPP; C.use_adaptive_sampling = True; C.adaptive_threshold = .03; C.use_denoising = False; C.max_bounces = 5; C.diffuse_bounces = 3; C.glossy_bounces = 2; C.sample_clamp_indirect = 4
S.render.film_transparent = True; S.render.resolution_x, S.render.resolution_y, S.render.resolution_percentage = W, H, 100; S.view_settings.view_transform = 'Raw' if 0 else S.view_settings.view_transform
VL.use_pass_z = True; im = S.render.image_settings
C.use_denoising = True; C.denoiser = 'OPENIMAGEDENOISE'; C.denoising_input_passes = 'RGB_ALBEDO_NORMAL'
def shoot(name, z=False):   # the day's light first, then the fires alone; each cleaned of noise on its own
    if z: im.media_type = 'MULTI_LAYER_IMAGE'; im.file_format = 'OPEN_EXR_MULTILAYER'
    else: im.media_type = 'IMAGE'; im.file_format = 'OPEN_EXR'
    im.color_depth = '16'; im.exr_codec = 'ZIP'; S.render.filepath = OUT + '/' + name + '.exr'; bpy.ops.render.render(write_still=True)
def fires(on):
    so.hide_render = on; bg.mute = on
    for o in bpy.data.objects:
        if o.name.startswith('f') and o.type == 'LIGHT': o.hide_render = not on
    if on: bg.inputs['Strength'].default_value = 0; [w.node_tree.links.remove(l) for l in list(bg.inputs['Strength'].links)]
water = bpy.data.meshes.new('water'); water.from_pydata([(-4000, -50, 0), (4000, -50, 0), (4000, 6000, 0), (-4000, 6000, 0)], [], [(0, 1, 2, 3)]); wo = bpy.data.objects.new('water', water); bpy.context.collection.objects.link(wo)
wm = bpy.data.materials.new('wm'); wm.use_nodes = True; b = wm.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value = (.02, .02, .022, 1); b.inputs['Roughness'].default_value = .05; water.materials.append(wm)
LOC = {'view': (EYE, HOR - .5, 100), 'tower': (EYE, HOR - .5, 200), 'wreck': (EYE, HOR - .5, 200), 'beams': (EYE, HOR - .5, 25), 'mirror': (-EYE, .5 - HOR, 50)}   # the reflection is what an eye as far under the water as ours is above it would see, upside down
fires(False)
if WHAT == 'mirror':
    for o in bpy.data.objects:
        if o.type == 'MESH' and o is not wo: v = np.empty(len(o.data.vertices) * 3, 'float32'); o.data.vertices.foreach_get('co', v); v[2::3] = np.maximum(v[2::3], 0.); o.data.vertices.foreach_set('co', v); o.data.update()
for o in bpy.data.objects:
    if o.type == 'MESH' and o is not wo:
        if '(tower)' in o.name: o.hide_render = WHAT not in ('tower', 'roof', 'beams')
        elif '(wreck)' in o.name: o.hide_render = WHAT != 'wreck'
        elif WHAT in ('tower', 'roof', 'wreck'): o.visible_camera = False
if WHAT in ('tower', 'roof', 'wreck'): S.render.use_border = S.render.use_crop_to_border = True; q = {'tower': TBOX, 'roof': (0, 0, 1, 1), 'wreck': WBOX}[WHAT]; S.render.border_min_x, S.render.border_max_x, S.render.border_min_y, S.render.border_max_y = q[0], q[2], 1 - q[3], 1 - q[1]   # (only where it is, twice as fine)
if WHAT == 'roof': c.location = (TWX, TWY, 400); c.rotation_euler = (0, 0, 0); cd.type = 'ORTHO'; cd.sensor_fit = 'AUTO'; cd.ortho_scale = TWW * 1.12; cd.shift_y = 0; S.render.resolution_x = S.render.resolution_y = 192; wo.hide_render = True; shoot('roof_day'); sys.exit()
if WHAT == 'beams':
    k = bpy.data.materials.new('soot'); k.use_nodes = True; k.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (0, 0, 0, 1); k.node_tree.nodes['Principled BSDF'].inputs['Specular IOR Level'].default_value = 0; VL.material_override = k; bg.mute = True; [w.node_tree.links.remove(l) for l in list(bg.inputs['Strength'].links)]; bg.inputs['Strength'].default_value = 0; wo.visible_camera = True
    d = bpy.data.meshes.new('air'); a, b, e, f, h = -140, 140, 2, 330, 170; d.from_pydata([(x, y, z) for z in (.05, h) for y in (e, f) for x in (a, b)], [], [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)]); ao = bpy.data.objects.new('air', d); bpy.context.collection.objects.link(ao); m = bpy.data.materials.new('air'); m.use_nodes = True; N, L = m.node_tree.nodes, m.node_tree.links; N.remove(N['Principled BSDF']); v = N.new('ShaderNodeVolumeScatter'); v.inputs['Density'].default_value = .004; v.inputs['Anisotropy'].default_value = .35; L.new(v.outputs[0], N['Material Output'].inputs['Volume']); d.materials.append(m); VL.material_override = None
    for o in bpy.data.objects:
        if o.type == 'MESH' and o is not ao: o.data.materials.clear(); o.data.materials.append(k)
    C.volume_bounces = 0; S.render.film_transparent = False; c.location = (0, 1, EYE); cd.clip_start = .01; C.denoising_input_passes = 'RGB'
for part in ('day', 'fire')[:1 if WHAT == 'beams' else 2]:
    if part == 'fire': fires(True); C.samples = max(16, SPP)
    for k, (z, sh, pc) in LOC.items():
        if WHAT != k: continue
        c.location = (0, 0, z); c.rotation_euler = (math.pi / 2, 0, 0); cd.shift_y = sh; wo.is_holdout = k in ('view', 'wreck'); wo.visible_camera = k in ('view', 'wreck', 'beams')
        S.render.resolution_percentage = pc; shoot(k + '_' + part, part == 'day')
