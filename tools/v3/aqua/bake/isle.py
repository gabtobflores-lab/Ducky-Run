#!/usr/bin/env python3
"""The little world in the great bubble: an islet of grass with a round tree, daisies and a wind turbine (its blades are drawn live). Rendered with Blender's Cycles.
Usage: python3 isle.py <out folder> <size> <samples>     ->  isle.png (clear all around; the picture is 2 x 2 units, the bubble's radius is 1)"""
import sys, math, os
import numpy as np, bpy
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import reef as E
from reef import Mesh, tube, ball, waves, vn, fb, sm, mix, hexc, material
OUT, SIZE, SPP = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]); R = np.random.RandomState(5)
def top(x, y): r2 = x * x + y * y; return -.335 + .20 * (1 - r2 / .50) + .055 * np.exp(-((x - .16) ** 2 + (y + .05) ** 2) * 16) + .030 * (vn(x * 4 + 9, y * 4 + 9, 3) - .5)
def rim(a): return .690 * (1 + .055 * np.sin(a * 3 + 1) + .035 * np.sin(a * 5 + 2.2) + .02 * np.sin(a * 11))
def rockbed(M):  # the islet: a cap of earth on a hanging root of rock
    n, m = 900, 560; a = np.arange(n) * 2 * np.pi / n; t = np.linspace(0, 1, m); A, T = np.meshgrid(a, t); ra = rim(A); u = np.clip(T / .36, 0, 1); d = np.clip((T - .36) / .64, 0, 1); x0, y0 = np.cos(A), np.sin(A)
    rr = np.where(T < .36, ra * u, ra * (1.0 - .97 * (.72 * d ** .62 + .28 * d ** 2.2)) + .012 * np.sin(np.clip(d * 14, 0, 3.14))); x, y = x0 * rr, y0 * rr; z = np.where(T < .36, top(x, y), top(x0 * ra, y0 * ra) - .026 - .47 * d ** .86)
    P = np.stack([x, y, z], -1).reshape(-1, 3); D = d.ravel(); g = sm(.02, .10, D); k = P * np.array([1, 1, .55]); rg = lambda q, f, s: 1 - np.minimum(np.abs(waves(q, f, 18, s)) * 1.1, 1); w = waves(k, 8, 18, 3) * .040 - rg(k * np.array([1, 1, .35]), 9, 4) ** 2 * .085 - rg(P, 21, 14) ** 3 * .040 - rg(P * np.array([.6, .6, 1.8]), 40, 5) ** 3 * .020 + waves(P, 60, 16, 6) * .0045 + waves(P, 120, 16, 7) * .0022; o = np.c_[P[:, :2], np.zeros(len(P))]; o /= np.linalg.norm(o, axis=1)[:, None] + 1e-6; P = P + o * (w * g * (1 - .75 * D ** 3))[:, None]; P[:, 2] += waves(P, 13, 14, 8) * .03 * g * (1 - D)
    s = .5 + .5 * np.sin(P[:, 2] * 74 + 3.0 * waves(P, 5, 10, 9)); c = mix(hexc('#a08a6c'), hexc('#ecd9b2'), s * .35 + .65 * sm(-1.2, 1.2, waves(P, 11, 14, 10))); c = mix(c, hexc('#5c4a38'), np.clip(rg(k * np.array([1, 1, .35]), 9, 4) ** 2 * .55 + rg(P, 21, 14) ** 3 * .5, 0, .8)); c = mix(c, hexc('#5f8a34'), sm(.5, 1.3, waves(P, 9, 14, 15)) * (1 - sm(.1, .5, D)) * .8); c = mix(hexc('#3a5a1c'), c, sm(.0, .055, D + .012 * waves(P, 18, 10, 12))); i, j = [q.ravel() for q in np.meshgrid(np.arange(m - 1), np.arange(n), indexing='ij')]; j2 = (j + 1) % n; M.add(P, np.c_[i * n + j, (i + 1) * n + j, (i + 1) * n + j2, i * n + j2], c)
def grass(M):
    n = 90000; a = R.rand(n) * 6.283; r = np.sqrt(R.rand(n)) * 1.012; x, y = np.cos(a) * rim(a) * r, np.sin(a) * rim(a) * r; k = (np.hypot(x - TR[0], y - TR[1]) > .024) & (np.hypot(x - WT[0], y - WT[1]) > .018); x, y, r, a = x[k], y[k], r[k], a[k]; n = len(x); L = .026 + .030 * R.rand(n) ** 1.5 + .022 * vn(x * 7, y * 7, 11); b = R.rand(n) * 6.283; edge = sm(.90, 1.0, r)
    lean = np.c_[np.cos(b), np.sin(b), 0 * b] * (.15 + .5 * R.rand(n))[:, None] + np.array([.35, 0, 0]) * (vn(x * 5, y * 5, 12))[:, None] + np.c_[np.cos(a), np.sin(a), -.5 + 0 * a] * edge[:, None] * .9; f = b + 1.57 + (R.rand(n) - .5) * 1.4; sd = np.c_[np.cos(f), np.sin(f), 0 * f]; P0 = np.c_[x, y, top(x, y) - .004]; w = .0021 * (.8 + .5 * R.rand(n)); v = np.clip(fb(x * 4, y * 4, 13) * 1.6 - .3 + .3 * (R.rand(n) - .5), 0, 1); lo = mix(hexc('#2a6a14'), hexc('#3f8a18'), v); hi = mix(hexc('#78c828'), hexc('#c4ee50'), v) * (.85 + .35 * R.rand(n))[:, None]; V, C = [], []
    for t, wd in ((0., 1.), (.36, 1.08), (.70, .82), (1., .10)): p = P0 + np.array([0, 0, 1.]) * (L * t * (1 - .15 * t))[:, None] + lean * (L * t * t * .9)[:, None]; c = mix(lo, hi, np.full(n, t ** .8)); V += [p - sd * (w * wd)[:, None], p + sd * (w * wd)[:, None]]; C += [c, c]
    o = np.arange(n)[:, None] * 8; M.add(np.stack(V, 1).reshape(-1, 3), np.concatenate([o + np.array([[q, q + 1, q + 3, q + 2]]) for q in (0, 2, 4)]), np.stack(C, 1).reshape(-1, 3))
TR, WT = (-.245, .04), (.235, .05)
def tree(W, F):
    z0 = float(top(np.array([TR[0]]), np.array([TR[1]]))[0]); base = np.array([TR[0], TR[1], z0]); t = np.linspace(0, 1, 12); tr = base + np.c_[.018 * np.sin(t * 2.4), .006 * t, -.02 + .27 * t]; tube(W, tr, .024 * (1 - .52 * t) + .020 * np.exp(-t * 14), mix(hexc('#4a3424'), hexc('#7a5a3c'), t), k=18); c0 = base + np.array([.01, 0, .375]); ends = []
    r = np.random.RandomState(9)
    def limb(p, d, l, rad, k):
        P = [p]; q = d
        for i in range(5): q = q + (r.rand(3) - .5) * .35 + np.array([0, 0, .06]); q = q / np.linalg.norm(q); P.append(P[-1] + q * l / 5)
        tube(W, P, np.linspace(rad, rad * .6, 6), hexc('#6a4c32'), k=8)
        if k: [limb(P[-1], (lambda e: e / np.linalg.norm(e))(q + (r.rand(3) - .5) * 1.5), l * .74, rad * .6, k - 1) for _ in range(3)]
    for i in range(6): a = i * 1.047 + r.rand(); limb(tr[7 + i % 4], np.array([math.cos(a) * .8, math.sin(a) * .8, .75]) / 1.36, .10, .009, 2)
    # the crown: a few round masses, covered in leaves that face outwards
    bl = [(np.array([0, 0, 0.]), .175), (np.array([-.110, -.03, -.045]), .112), (np.array([.108, -.04, -.050]), .115), (np.array([.01, -.06, .095]), .120), (np.array([.0, -.115, -.055]), .098), (np.array([-.065, -.07, .060]), .095), (np.array([.075, -.05, .055]), .098), (np.array([.05, .10, -.02]), .12), (np.array([-.06, .10, .0]), .12)]; Q, N_ = [], []
    for c, ra in bl: n = int(15000 * (ra / .17) ** 2); d = r.normal(size=(n, 3)); d /= np.linalg.norm(d, axis=1)[:, None]; Q.append(c0 + c + d * (ra * (1 - .28 * r.rand(n) ** 2.2) * (1 + .055 * waves(d, 6, 14, int(ra * 1000))))[:, None]); N_.append(d)
    P, D = np.concatenate(Q), np.concatenate(N_); ins = np.zeros(len(P), bool)
    for c, ra in bl: ins |= np.linalg.norm(P - c0 - c, axis=1) < ra * .70
    P, D = P[~ins], D[~ins]; n = len(P); h = D + (r.rand(n, 3) - .5) * 1.5 + np.array([0, 0, .25]); h /= np.linalg.norm(h, axis=1)[:, None]; u = np.cross(h, r.normal(size=(n, 3))); u /= np.linalg.norm(u, axis=1)[:, None]; v = np.cross(h, u); L = .0135 * (.7 + .7 * r.rand(n))[:, None]; w = L * .52; droop = np.array([0, 0, -.35]) * L
    cl = np.clip(.5 + .9 * (P[:, 2] - c0[2]) / .25 + .35 * waves(P, 16, 14, 21) * .5 + .5 * (r.rand(n) - .5), 0, 1); c = mix(hexc('#3a8a16'), hexc('#b8ec40'), cl); c = mix(c, hexc('#d8f468'), sm(.93, 1, r.rand(n)) * .5); V = np.stack([P - u * L, P - v * w + h * L * .12, P + u * L + droop, P + v * w + h * L * .12], 1); F.add(V.reshape(-1, 3), np.arange(n * 4).reshape(-1, 4), np.repeat(c, 4, 0)); print('leaves', n)
def bush(F, x, y, ra, seed, lo, hi, n=3600):
    r = np.random.RandomState(seed); c0 = np.array([x, y, float(top(np.array([x]), np.array([y]))[0]) + ra * .45]); d = r.normal(size=(n, 3)); d /= np.linalg.norm(d, axis=1)[:, None]; P = c0 + d * (ra * (1 - .3 * r.rand(n) ** 2) * (1 + .10 * waves(d, 5, 12, seed)))[:, None] * np.array([1.2, 1, .8]); h = d + (r.rand(n, 3) - .5) * 1.4; h /= np.linalg.norm(h, axis=1)[:, None]; u = np.cross(h, r.normal(size=(n, 3))); u /= np.linalg.norm(u, axis=1)[:, None]; v = np.cross(h, u); L = .0085 * (.7 + .7 * r.rand(n))[:, None]; c = mix(hexc(lo), hexc(hi), np.clip(.45 + .5 * d[:, 2] + .5 * (r.rand(n) - .5), 0, 1)); F.add(np.stack([P - u * L, P - v * L * .5, P + u * L, P + v * L * .5], 1).reshape(-1, 3), np.arange(n * 4).reshape(-1, 4), np.repeat(c, 4, 0))
def daisies(F, W):
    r = np.random.RandomState(31)
    for i in range(46):
        a = 6.283 * r.rand(); q = .16 + .47 * math.sqrt(r.rand()); x, y = math.cos(a) * q, math.sin(a) * q
        if y > .22 or math.hypot(x - TR[0], y - TR[1]) < .06: continue
        z = float(top(np.array([x]), np.array([y]))[0]); h = .052 + .022 * r.rand(); up = np.array([(r.rand() - .5) * .5, -.55 - .3 * r.rand(), .8]); up /= np.linalg.norm(up); p = np.array([x, y, z + h]); tube(W, [np.array([x, y, z]), np.array([x, y, z + h * .5]), p], [.0016, .0014, .0012], hexc('#4a9a20'), k=5, cap=False); u = np.cross(up, [1., 0, 0]); u /= np.linalg.norm(u); v = np.cross(up, u); s = .0175 * (.8 + .5 * r.rand()); kind = r.randint(0, 5); pc = hexc(('#ffffff', '#ffffff', '#fff6d8', '#ffd0e4', '#fff07a')[kind]); m = 11
        for k in range(m): b = 6.283 * k / m; e = math.cos(b) * u + math.sin(b) * v; g = -math.sin(b) * u + math.cos(b) * v; F.add(np.array([p + e * s * .16 - g * s * .07, p + e * s * .16 + g * s * .07, p + e * s * .72 + g * s * .19 + up * s * .10, p + e * s * .72 - g * s * .19 + up * s * .10]), [[0, 1, 2, 3]], pc); F.add(np.array([p + e * s * .72 - g * s * .19 + up * s * .10, p + e * s * .72 + g * s * .19 + up * s * .10, p + e * s + g * s * .06 + up * s * .04, p + e * s - g * s * .06 + up * s * .04]), [[0, 1, 2, 3]], pc)
        tube(W, [p - up * .001, p + up * s * .14], [s * .24, s * .20], hexc('#ffc21c'), k=10)
def turbine(W):
    z = float(top(np.array([WT[0]]), np.array([WT[1]]))[0]); t = np.linspace(0, 1, 10); tube(W, np.c_[WT[0] + 0 * t, WT[1] + 0 * t, z - .02 + .685 * t], .0145 - .0072 * t, (.92, .94, .97), k=24); tube(W, [np.array([WT[0], WT[1] + .034, z + .667]), np.array([WT[0], WT[1] - .022, z + .667])], [.0125, .0118], (.92, .94, .97), k=20)
    print('the hub', WT[0], WT[1], z + .665)
def main():
    s = E.scene(); s.render.use_border = s.render.use_crop_to_border = False; s.render.resolution_x = s.render.resolution_y = SIZE; s.cycles.samples = SPP; cam = s.camera; cam.data.lens = 40 * 3.5; pt = .135; cam.location = (0, -7 * math.cos(pt), 7 * math.sin(pt)); cam.rotation_euler = (math.pi / 2 - pt, 0, 0)
    from mathutils import Vector
    for o in [o for o in bpy.data.objects if o.type == 'LIGHT']: bpy.data.objects.remove(o)
    def sun(d, col, e, an): l = bpy.data.lights.new('sun', 'SUN'); l.energy, l.color, l.angle = e, col, an; q = bpy.data.objects.new('sun', l); q.rotation_euler = Vector(d).to_track_quat('-Z', 'Y').to_euler(); s.collection.objects.link(q)
    sun((.56, .42, -.72), (1., .96, .84), 4.7, .06); sun((-.4, .7, .35), (.50, .85, 1.), .55, 1.0)
    K, G, F, W = [Mesh() for _ in range(4)]; rockbed(K); grass(G); tree(W, F); bush(F, .43, -.12, .078, 3, '#2f8a1c', '#9ade3a'); bush(F, .52, -.02, .060, 4, '#2f8a1c', '#b4e84a'); bush(F, -.50, -.06, .064, 5, '#c23a78', '#ff9ac8', 2600); bush(F, .08, -.50, .046, 6, '#2f8a1c', '#9ade3a', 2200); daisies(F, W); turbine(W)
    for i, (x, y, z) in enumerate(((-.40, -.25, .10), (.30, -.30, .075), (.50, -.17, .05), (-.05, -.40, .06), (-.34, -.31, .045))): E.rock(K, np.array([x, y, float(top(np.array([x]), np.array([y]))[0]) + .006]), z * 1.6 if z * 1.6 > .2 else .201 * z / .1 * .8, 60 + i, '#a9b89a')
    K.make('rock', material('rock', rough=.85, spec=.2, bump=.5)); G.make('grass', material('grass', rough=.42, trans=.42, spec=.35, tr_col=(1.2, 1.15, .55))); F.make('leaf', material('leaf', rough=.40, trans=.40, spec=.40, tr_col=(1.2, 1.15, .6)), False); W.make('wood', material('wood', rough=.55, spec=.35))
    s.view_settings.view_transform = 'Standard'; im = s.render.image_settings; im.file_format = 'PNG'; im.color_mode = 'RGBA'; s.render.filepath = OUT + '/isle.png'; bpy.ops.render.render(write_still=True); print('done')
main()
