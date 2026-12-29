"""Fog's trees: every fir and leafy tree is grown here, needle by needle and leaf by leaf, and photographed in soft overcast light, one see-through picture for each distance.
Usage: python trees.py <out dir> [scale 1] [samples 48] [layers ABCD]"""
import bpy, sys, os, math
import numpy as np
out = os.path.abspath(sys.argv[1]); K = float(sys.argv[2]) if len(sys.argv) > 2 else 1.; SPP = int(sys.argv[3]) if len(sys.argv) > 3 else 48; WANT = sys.argv[4] if len(sys.argv) > 4 else 'ABCD'
os.makedirs(out, exist_ok=True)
nrm = lambda v: v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)

def mesh(name, V, C, mat, quad=False):  # V: (n, 3 or 4, 3) loose faces, C: (n, 3) their colours
    k = V.shape[1]; n = len(V); me = bpy.data.meshes.new(name); me.vertices.add(n * k); me.vertices.foreach_set('co', V.astype(np.float32).ravel()); me.loops.add(n * k); me.loops.foreach_set('vertex_index', np.arange(n * k, dtype=np.int32))
    me.polygons.add(n); me.polygons.foreach_set('loop_start', np.arange(0, n * k, k, dtype=np.int32)); me.update(calc_edges=True)
    a = me.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT'); c = np.ones((n * k, 4), np.float32); c[:, :3] = np.repeat(C, k, axis=0); a.data.foreach_set('color', c.ravel()); me.materials.append(mat); return me

def material():
    m = bpy.data.materials.new('leaf'); m.use_nodes = True; t = m.node_tree; t.nodes.clear(); N = t.nodes.new
    a = N('ShaderNodeVertexColor'); a.layer_name = 'Col'; o = N('ShaderNodeObjectInfo'); h = N('ShaderNodeHueSaturation'); mr = N('ShaderNodeMapRange'); mr.inputs['To Min'].default_value = .72; mr.inputs['To Max'].default_value = 1.22
    t.links.new(o.outputs['Random'], mr.inputs['Value']); t.links.new(mr.outputs['Result'], h.inputs['Value']); t.links.new(a.outputs['Color'], h.inputs['Color'])
    d = N('ShaderNodeBsdfDiffuse'); s = N('ShaderNodeBsdfTranslucent'); x = N('ShaderNodeMixShader'); x.inputs[0].default_value = .30; u = N('ShaderNodeOutputMaterial')
    t.links.new(h.outputs['Color'], d.inputs['Color']); t.links.new(h.outputs['Color'], s.inputs['Color']); t.links.new(d.outputs[0], x.inputs[1]); t.links.new(s.outputs[0], x.inputs[2]); t.links.new(x.outputs[0], u.inputs['Surface']); return m

def needles(P0, P1, rng, gap, ln, wd, col, dr=.0):  # clothes the straight twigs P0->P1 in needles
    L = np.linalg.norm(P1 - P0, axis=1); n = np.maximum(3, (L / gap).astype(int)); i = np.repeat(np.arange(len(L)), n); s = np.concatenate([(np.arange(k) + rng.random(k)) / k for k in n]); D = nrm(P1 - P0)[i]
    B = P0[i] + (P1 - P0)[i] * s[:, None]; up = np.array([0, 0, 1.]); S = nrm(np.cross(D, up)); U = np.cross(S, D); sg = np.where(rng.random(len(i)) < .5, -1., 1.)[:, None]
    d = nrm(D * (.75 + .5 * rng.random((len(i), 1))) + S * sg * (.55 + .5 * rng.random((len(i), 1))) + U * (rng.random((len(i), 1)) * .9 - .25)); l = ln * (.7 + .6 * rng.random((len(i), 1))) * np.clip(.42 + (1 - B[:, 2:]) * 7, 0, 1) * (1.05 - .45 * s[:, None]); w = nrm(np.cross(d, rng.normal(size=d.shape))) * wd
    c = col[i] * (.72 + .5 * rng.random((len(i), 1))) * (.55 + .95 * s[:, None]); return np.stack([B - w, B + w, B + d * l], 1), c

def fir(seed, slim=1., gap=.00175, whorls=62):
    rng = np.random.default_rng(seed); P0, P1, C = [], [], []; R = .40 * slim; lop = rng.random(2) * 6.28
    for w in range(whorls):
        u = .010 + .990 * ((w + .4 + .3 * rng.random()) / whorls) ** 1.14; z = 1 - u; nb = int(rng.integers(6, 9)) + (4 if u > .22 else 0); a0 = rng.random() * 6.28
        for b in range(nb):
            if rng.random() < .07: continue
            az = a0 + 6.283 * (b + rng.random() * .7) / nb; L = R * (max(u - .012, 0) ** .98 + .004) * (.62 + .52 * rng.random()) * (1 + .13 * math.sin(az * 2 + lop[0]) + .08 * math.sin(u * 21 + lop[1]))
            if rng.random() < .10: L *= 1.18
            H = np.array([math.cos(az), math.sin(az), 0.]); rise = 1.0 * (1 - u) ** 2.6 + .10; sag = .62 * min(1, u * 2.4) + .22 * rng.random(); m = max(3, int(L / .0085)); s = np.linspace(0, 1, m + 1); zz = L * (rise * s - (sag + rise * .35) * s ** 2 + .42 * s ** 3)
            Q = H * (L * s)[:, None] + np.array([0, 0, 1.]) * (z + zz)[:, None]; P0.append(Q[:-1]); P1.append(Q[1:]); tone = .66 + .72 * rng.random(); C.append(np.tile(np.array([[.040, .068, .046]]) * tone, (m, 1)) * (.42 + .72 * s[1:, None]))
            sd = np.array([-H[1], H[0], 0.]); k = np.repeat(np.arange(1, m), 2)
            if len(k) == 0: continue
            sg = np.tile([-1., 1.], m - 1); sk = s[k]; tl = (L * .46 * (1 - sk) ** .70 * np.minimum(1, sk * 3.2) + .002 + .009 * min(1, u * 5)) * (.7 + .6 * rng.random(len(k))); fw = .75 + .5 * sk
            D = nrm(H * fw[:, None] + sd * (sg * (1.05 - .3 * sk))[:, None] + np.array([0, 0, 1.]) * (-.25 - .80 * min(1, u * 1.6) * rng.random(len(k)))[:, None] + rng.normal(size=(len(k), 3)) * .10); A = Q[k]; P0.append(A); P1.append(A + D * tl[:, None])
            C.append(np.array([[.056, .092, .056]]) * tone * (.22 + 1.16 * sk[:, None] ** 1.1))
    P0, P1, C = np.concatenate(P0), np.concatenate(P1), np.concatenate(C); V, c = needles(P0, P1, rng, gap, .0094, .00088, C)
    n = 40; k = 90; uu = np.linspace(.10, 1, k); th = np.linspace(0, 6.283, n + 1); J = rng.random((k, n)); J = np.concatenate([J, J[:, :1]], 1); saw = (uu * whorls * .5) % 1; rr = R * (uu[:, None] - .06) * (.10 + .16 * saw[:, None] + .30 * J) # the dark inside of it, boughs behind boughs
    G3 = np.stack([rr * np.cos(th), rr * np.sin(th), (1 - uu)[:, None] - .02 * J - .10 * rr], -1); core = np.stack([G3[:-1, :-1], G3[1:, :-1], G3[1:, 1:], G3[:-1, 1:]], 2).reshape(-1, 4, 3); core = np.concatenate([core[:, [0, 1, 2]], core[:, [0, 2, 3]]])
    n = 14; th = np.linspace(0, 6.283, n + 1); r0 = .013; T = [] # its trunk, and its leader at the very top
    for a, b in zip(th[:-1], th[1:]): T.append([[r0 * math.cos(a), r0 * math.sin(a), 0], [r0 * math.cos(b), r0 * math.sin(b), 0], [0, 0, .985]])
    T = np.array(T); t0 = np.array([[0, 0, .955]]); lv, lc = needles(t0, np.array([[0, 0, .994]]), rng, .0009, .0090, .0008, np.array([[.040, .070, .048]]))
    return np.concatenate([V, T, lv, core]), np.concatenate([c, np.tile([[.030, .026, .022]], (len(T), 1)), lc, np.tile([[.011, .020, .015]], (len(core), 1))])

def leafy(seed, col, leaf=.0125, dens=1.):  # a crown one unit wide: upright shoots, each a spray of leaves, dark within and pale where it grows
    rng = np.random.default_rng(seed); n = 620; g = np.arange(n) + .5; ph = np.arccos(1 - 1.70 * g / n); th = g * 2.39996 + rng.random() * 6; X = np.stack([np.cos(th) * np.sin(ph), np.sin(th) * np.sin(ph), np.cos(ph) * 1.22], 1)
    h = lambda f, a, b, c: np.sin(X[:, 0] * f + a) * np.sin(X[:, 1] * f * .9 + b) + np.sin(X[:, 2] * f * 1.1 + X[:, 0] * f * .5 + c); q3 = rng.random(9) * 6.28; big = h(3.4, *q3[:3]); sm = h(8.5, *q3[3:6]); lump = 1 + .115 * big + .075 * sm + rng.normal(size=n) * .045
    Cn = X * .39 * lump[:, None]; V, C = [], []
    for i in range(n):
        m = int(250 * dens * (.7 + .6 * rng.random())); ln = .105 * (.55 + .9 * rng.random()); wd = .030 * (.7 + .6 * rng.random()); ax = nrm(X[i] * .55 + np.array([0, 0, .85]) + rng.normal(size=3) * .30); s = rng.random((m, 1)) ** .8; q = nrm(rng.normal(size=(m, 3)))
        prof = wd * np.sin(np.pi * np.clip(.16 + .84 * s, 0, 1)) ** .7 + .003; p = Cn[i] + ax * (s - .45) * ln + q * prof * rng.random((m, 1)) ** .45
        nn = nrm(q * .9 + ax * .7 + np.array([0, 0, .5]) + rng.normal(size=(m, 3)) * .5); a = nrm(np.cross(nn, rng.normal(size=(m, 3))) * .6 + ax * .7); b = nrm(np.cross(nn, a)); l = leaf * (.55 + .8 * rng.random((m, 1))) * (1.05 - .35 * s); w = l * .55
        V.append(np.stack([p - a * l * .5, p + b * w * .5, p + a * l * .5, p - b * w * .5], 1)); tone = (.55 + .75 * rng.random()) * (.75 + .5 * rng.random((m, 1))) * (.16 + 1.12 * s ** 1.1) * np.clip(.62 + .22 * (big[i] + sm[i]), .30, 1.25); mix = rng.random((m, 1)) * .5 * s
        C.append(np.array([col]) * tone * (1 - mix * .2) + np.array([[.040, .036, .006]]) * mix * tone)
    u, v = np.meshgrid(np.linspace(0, 6.283, 25), np.linspace(0, 2.2, 13)); S = np.stack([np.cos(u) * np.sin(v), np.sin(u) * np.sin(v), np.cos(v) * 1.15], -1) * .29; core = np.stack([S[:-1, :-1], S[1:, :-1], S[1:, 1:], S[:-1, 1:]], 2).reshape(-1, 4, 3)
    return np.concatenate(V + [core]), np.concatenate(C + [np.tile([[.010, .017, .011]], (len(core), 1))])

bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; MAT = material(); FIR = [mesh('fir%d' % i, *fir(11 + i * 7, [1, .92, 1.06, .96, .88][i]), MAT) for i in range(5)]
G = {'deep': (.062, .104, .066), 'green': (.110, .176, .098), 'moss': (.165, .262, .140), 'gold': (.262, .352, .165)}; LEAF = {k: [mesh('leaf' + k + str(i), *leafy(40 + i * 9 + j * 31, G[k]), MAT) for i in range(2)] for j, k in enumerate(G)}
sc.render.engine = 'CYCLES'; sc.cycles.device = 'CPU'; sc.cycles.samples = SPP; sc.cycles.use_denoising = False; sc.cycles.max_bounces = 5; sc.cycles.diffuse_bounces = 3; sc.cycles.transmission_bounces = 3; sc.cycles.filter_width = 1.2; sc.render.film_transparent = True; sc.render.threads_mode = 'FIXED'; sc.render.threads = 4
sc.view_settings.view_transform = 'Standard'; sc.render.image_settings.file_format = 'PNG'; sc.render.image_settings.color_mode = 'RGBA'; sc.render.image_settings.color_depth = '16'
wo = bpy.data.worlds.new('w'); sc.world = wo; wo.use_nodes = True; t = wo.node_tree; bg = t.nodes['Background']; tc = t.nodes.new('ShaderNodeTexCoord'); sp = t.nodes.new('ShaderNodeSeparateXYZ'); rp = t.nodes.new('ShaderNodeValToRGB'); mp = t.nodes.new('ShaderNodeMapRange'); mp.inputs['From Min'].default_value = -1
t.links.new(tc.outputs['Generated'], sp.inputs[0]); t.links.new(sp.outputs['Z'], mp.inputs['Value']); t.links.new(mp.outputs['Result'], rp.inputs[0]); t.links.new(rp.outputs[0], bg.inputs[0]); e = rp.color_ramp.elements; e[0].position = .50; e[0].color = (.006, .010, .012, 1); e[1].position = 1; e[1].color = (.90, .98, 1.0, 1); x = e.new(.66); x.color = (.16, .20, .215, 1); bg.inputs[1].default_value = 2.6
su = bpy.data.lights.new('s', 'SUN'); su.energy = 1.5; su.angle = 1.1; su.color = (.95, 1, 1); so = bpy.data.objects.new('s', su); so.rotation_euler = (math.radians(38), math.radians(-24), 0); sc.collection.objects.link(so)
cam = bpy.data.cameras.new('c'); co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co; cam.type = 'ORTHO'; cam.clip_end = 100

def shot(name, S, y0, y1, pitch, T, wide=.84):  # T: (kind, x, y of its tip, size, depth, turn): x from the middle and y from the top, both in screen heights
    th = math.radians(pitch); F = np.array([0, math.cos(th), -math.sin(th)]); U = np.array([0, math.sin(th), math.cos(th)]); Rr = np.array([1., 0, 0]); obs = []
    for i, (k, x, y, s, d, tn) in enumerate(T):
        tip = Rr * x + U * (.5 - y) + F * d; me = FIR[k] if isinstance(k, int) else LEAF[k[:-1]][int(k[-1])]; o = bpy.data.objects.new('t%d' % i, me); top = 1.0 if isinstance(k, int) else .50; o.scale = (s, s, s); o.location = tip - np.array([0, 0, top * s]); o.rotation_euler = (0, 0, tn); sc.collection.objects.link(o); obs.append(o)
    cam.ortho_scale = max(wide, y1 - y0); co.location = U * (.5 - (y0 + y1) / 2) - F * 5; co.rotation_euler = (math.pi / 2 - th, 0, 0); sc.render.resolution_x = round(wide * S * K); sc.render.resolution_y = round((y1 - y0) * S * K); sc.render.resolution_percentage = 100; sc.render.filepath = os.path.join(out, name + '.png'); bpy.ops.render.render(write_still=True)
    for o in obs: bpy.data.objects.remove(o)

rs = np.random.default_rng(5)
if 'A' in WANT: shot('A', 900, .30, .62, 4, [(0, -.112, .333, .50, 0, .4), (2, .118, .337, .47, .1, 2.2), (1, -.262, .405, .46, .2, 1.1), (3, .278, .372, .50, .1, 4.), (4, .385, .42, .42, .2, .2), (0, -.385, .355, .5, .2, 3.)])
if 'B' in WANT: shot('B', 900, .46, .90, 13, [('moss0', .098, .528, .25, .3, 1.), ('green1', .180, .565, .24, .2, 2.), ('deep0', -.225, .535, .25, .3, .5), ('moss1', -.168, .604, .23, .1, 2.6), ('green0', -.045, .590, .22, .2, 4.), (3, .262, .500, .60, .4, 1.7), ('deep1', .040, .610, .24, .1, 5.), ('green1', .245, .640, .25, .1, 3.3), (1, -.330, .490, .60, .4, 2.), ('green0', -.300, .640, .26, .1, 1.4), ('moss0', .350, .600, .26, .1, 3.), ('deep1', -.400, .620, .26, .2, 2.), ('deep0', .400, .560, .28, .3, 1.), ('deep0', .125, .650, .25, 0, 2.4), ('deep1', -.110, .670, .25, 0, .9), ('green1', -.21, .69, .24, 0, 3.9), ('deep0', .02, .72, .26, -.1, 3.), ('deep1', .30, .73, .26, -.1, 1.), ('deep1', -.31, .75, .26, -.1, 1.)])
if 'C' in WANT: shot('C', 1700, .42, 1.0, 16, [(2, -.008, .443, .74, .3, .9), (0, .040, .505, .66, .45, 4.1), (4, -.088, .552, .60, .1, 2.3), (0, .176, .497, .66, .2, 3.7), (3, .098, .640, .54, .4, .3), (1, -.205, .655, .52, .1, 5.), (4, .285, .560, .62, .2, 1.9), (2, -.300, .540, .66, .2, 2.8), (0, .395, .520, .68, .3, .1), (1, -.390, .600, .58, .2, 4.), (3, .135, .700, .5, 0, 4.4), (0, -.140, .690, .5, .05, 1.2), (1, .235, .690, .5, 0, 3.), (2, .035, .72, .48, -.1, 2.), (4, .34, .70, .5, 0, 5.), (3, -.26, .74, .48, -.1, .6), (0, -.35, .73, .48, -.1, 1.), (2, -.055, .74, .46, -.1, 3.), (1, .10, .80, .4, -.2, 2.), (3, .28, .80, .4, -.2, 2.)])
if 'D' in WANT: shot('D', 1700, .62, 1.0, 24, [('green0', .062, .770, .225, .2, 1.), ('gold1', .138, .868, .225, 0, 2.), (0, -.128, .745, .46, .3, 3.2), (3, -.215, .690, .52, .4, .7), ('green1', .222, .838, .20, .2, 4.), (1, -.048, .850, .38, .1, 5.), ('moss0', .045, .930, .17, -.1, 3.), (2, -.170, .880, .36, .1, 1.6), (4, .285, .740, .48, .3, 2.), ('moss1', .300, .895, .21, 0, .3), ('deep1', .372, .800, .26, .2, 2.7), (4, -.245, .860, .36, .2, 5.1), (2, -.340, .720, .50, .3, 1.8), ('green1', -.300, .905, .20, .1, .4), ('gold0', -.395, .880, .22, 0, .4), (3, -.095, .930, .3, -.1, 1.1), ('deep0', .40, .93, .2, -.1, 3.1)])
print('done')
