#!/usr/bin/env python3
"""The dolphins of the Aqua event: one body, held straight, rendered with Blender's Cycles. The game bends it as it swims (life.glsl, the same wave as bend() below).
Usage: python3 dolphin.py <out folder> <frame width> <samples> [number of frames of a whole beat, to compare with]      ->  dolphin_00.png ...  (it swims to the right; clear all around)"""
import sys, math, os
import numpy as np
import bpy
OUT, FW, SPP = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]); NF = int(sys.argv[4]) if len(sys.argv) > 4 else 1; REST = NF == 1; ONLY = os.environ.get('ONLY')
sm = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
def sp(xs, ys, x):  # a smooth curve through points
    from scipy.interpolate import PchipInterpolator; return PchipInterpolator(xs, ys)(x)
# along the body: 0 the tip of the beak, 1 the root of the flukes. Back line, belly line, half width (body length = 1)
BX = [0, .015, .05, .095, .115, .14, .18, .25, .36, .48, .60, .72, .82, .90, .955, .985, 1.01, 1.03]
TOP = [.004, .013, .018, .020, .030, .052, .072, .090, .102, .104, .094, .074, .054, .040, .031, .022, .012, .002]
BOT = [-.006, -.013, -.018, -.024, -.028, -.036, -.050, -.070, -.090, -.094, -.080, -.056, -.036, -.025, -.019, -.013, -.007, -.001]
WID = [.004, .013, .018, .022, .030, .048, .066, .084, .098, .098, .083, .059, .036, .021, .014, .011, .007, .001]
hx = lambda h: np.array([(int(h[i:i + 2], 16) / 255) ** 2.2 for i in (1, 3, 5)])
V, F, C, A = [], [], [], []; n0 = 0
def add(v, f, c, along): global n0; V.append(v); F.append(np.asarray(f) + n0); C.append(c); A.append(along); n0 += len(v)
def loft(P, nu, nv, closed=True):  # rings of nv points
    i, j = [q.ravel() for q in np.meshgrid(np.arange(nu - 1), np.arange(nv if closed else nv - 1), indexing='ij')]; j2 = (j + 1) % nv; return np.c_[i * nv + j, (i + 1) * nv + j, (i + 1) * nv + j2, i * nv + j2]
# the body: x forward (the beak at +), z up
nu, nv = 260, 96; s = np.linspace(0, 1, nu) ** 1.15 * 1.03; t, b, w = sp(BX, TOP, s), sp(BX, BOT, s), sp(BX, WID, s); a = np.arange(nv) * 2 * np.pi / nv; ca, sa = np.cos(a), np.sin(a); mid, hh = (t + b) / 2, (t - b) / 2
sq = 1 - .10 * np.abs(np.sin(2 * a)) * 0; Y = w[:, None] * ca * sq; Z = mid[:, None] + hh[:, None] * sa * sq; keel = sm(.70, .95, s)[:, None]; Y = Y * (1 - .35 * keel * np.abs(sa) ** 3)
mouth = -.35 + 0 * s; X = np.repeat(-s[:, None], nv, 1); g = np.exp(-((sa[None] - np.interp(s, [0, .02, .10, .15, .19], [-.10, -.12, -.25, -.10, .16])[:, None]) / .055) ** 2) * (sm(0, .01, s) * (1 - sm(.165, .195, s)))[:, None]; Y -= g * .0050 * ca; Z -= g * .0016 * sa  # the smiling line of the mouth
P = np.stack([X, Y, Z], -1)
el = (Z - (mid - hh)[:, None]) / (2 * hh)[:, None]; nz = .035 * np.sin(s * 23)[:, None] + .02 * np.sin(s * 51 + 2)[:, None]
cape = sm(-.02, .10, el - (np.interp(s, [0, .10, .16, .26, .42, .55, .68, .85, 1], [.62, .60, .66, .74, .80, .72, .52, .34, .2])[:, None] + nz * .6)); side = sm(-.03, .11, el - (np.interp(s, [0, .10, .15, .30, .45, .60, .75, .9, 1], [.36, .36, .38, .30, .26, .28, .18, -.1, -.3])[:, None] + nz * .5))
col = hx('#f2f6f8') * (1 - side[..., None]) + hx('#8fb0c4') * side[..., None]; col = col * (1 - cape[..., None]) + hx('#3f6078') * cape[..., None]; col = col * (1 - .75 * (g * (g > .3))[..., None])
stripe = np.exp(-((el - np.interp(s, [.10, .19, .30], [.52, .50, .30])[:, None]) / .035) ** 2) * (sm(.11, .14, s) * (1 - sm(.21, .30, s)))[:, None] * (np.abs(ca) > .2); col = col * (1 - .45 * stripe[..., None]); add(P.reshape(-1, 3), loft(P, nu, nv), col.reshape(-1, 3), s.repeat(nv))
def eye(sg): 
    e = .186; i = np.argmin(abs(s - e)); c = np.array([-e, sg * w[i] * .955, mid[i] + hh[i] * .03]); u, v = np.meshgrid(np.linspace(0, np.pi, 20), np.linspace(0, 2 * np.pi, 28)[:-1], indexing='ij'); q = c + np.stack([np.sin(u) * np.cos(v) * .0088, np.cos(u) * .0050 * sg, np.sin(u) * np.sin(v) * .0068], -1); add(q.reshape(-1, 3), loft(q, 20, 27), np.tile(hx('#0a1016'), (20 * 27, 1)), np.full(20 * 27, e))
eye(1); eye(-1)
def fin(root, tip_dir, chord_dir, thick_dir, L, prof, sweep, thk, c0, c1, along=None, bend=0., m=60, k=44):  # a leaf-shaped, swept fin with a rounded front edge
    r = np.linspace(0, 1, m); ch = sp(*prof, r); sw = sp(*sweep, r); q = np.linspace(0, 2 * np.pi, k + 1)[:-1]; cx = .5 - .5 * np.cos(q); th = np.where(q < np.pi, 1, -1) * (.2969 * np.sqrt(cx) - .126 * cx - .3516 * cx ** 2 + .2843 * cx ** 3 - .1036 * cx ** 4) * 5 * thk
    Q = root + (r * L)[:, None, None] * tip_dir + (sw[:, None] + (cx[None] - 0) * ch[:, None])[..., None] * chord_dir + ((th[None] * ch[:, None] + bend * (r[:, None] ** 2))[..., None]) * thick_dir; c = c0 * (1 - sm(0, .55, r)[:, None, None]) + c1 * sm(0, .55, r)[:, None, None]; add(Q.reshape(-1, 3), loft(Q, m, k), np.broadcast_to(c, Q.shape).reshape(-1, 3), np.full(m * k, along) if along is not None else -Q[..., 0].ravel())
x_, y_, z_ = np.eye(3); dk, md = hx('#35546b'), hx('#486c84')
fin(np.array([-.425, 0, .092]), z_, -x_, y_, .118, ([0, .12, .4, .7, .9, 1], [.165, .135, .098, .066, .036, .004]), ([0, .3, .6, .85, 1], [0, .026, .070, .125, .172]), .11, hx('#3f6078'), dk)   # the back fin
for sg in (1, -1): d = np.array([-.42, sg * .72, -.56]); d /= np.linalg.norm(d); u = np.cross(d, x_); u /= np.linalg.norm(u); cd = -x_ - d * (-x_ @ d); cd /= np.linalg.norm(cd); fin(np.array([-.262, sg * .060, -.038]), d, cd, np.cross(d, cd), .150, ([0, .15, .45, .75, .92, 1], [.066, .072, .062, .040, .021, .003]), ([0, .3, .6, .85, 1], [0, .004, .024, .052, .074]), .13, hx('#5b7f96'), dk)   # the flippers
for sg in (1, -1): fin(np.array([-.955, sg * .001, .005]), np.array([-.10, sg * 1., 0]), -x_, z_, .135, ([0, .1, .4, .7, .9, 1], [.078, .082, .066, .044, .024, .003]), ([0, .3, .6, .85, 1], [0, .022, .050, .084, .112]), .10, hx('#486c84'), dk)   # the flukes
V, F, C, A = np.concatenate(V), np.concatenate(F), np.concatenate(C), np.concatenate(A)
# the swimming: a wave runs down the spine, small at the head and wide at the tail; the flukes trail behind it
def bend(p):
    ph = p * 2 * np.pi; q = np.linspace(0, 1.25, 400); amp = (.010 + .30 * np.clip(q - .30, 0, None) ** 2.0) * (not REST); ang = np.gradient(amp * np.sin(ph - q * 3.6), q); ang = np.where(q > .97, ang[np.argmin(abs(q - .97))] + (q - .97) * 0, ang); fl = -.76 if REST else -.55 * math.sin(ph - 3.6 + .9)
    dz = np.cumsum(np.sin(np.arctan(ang))) * (q[1] - q[0]); dx = np.cumsum(np.cos(np.arctan(ang))) * (q[1] - q[0]); i0 = np.argmin(abs(q - .30)); dz -= dz[i0]; dx += .30 - dx[i0]; x = -V[:, 0]; th = np.interp(x, q, np.arctan(ang)); X0, Z0 = np.interp(x, q, dx), np.interp(x, q, dz); z = V[:, 2].copy(); f = sm(.955, 1.0, x); zz = z + f * (x - .965) * np.tan(fl * .5)
    return np.c_[-(X0 - 0 * zz) + zz * np.sin(th) * 1, V[:, 1], Z0 + zz * np.cos(th)].astype('f4')
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
S = bpy.context.scene; S.render.engine = 'CYCLES'; c = S.cycles; c.samples = SPP; c.use_denoising = True; c.denoiser = 'OPENIMAGEDENOISE'; c.max_bounces = 4; S.view_settings.view_transform = 'Standard'; S.render.film_transparent = True; S.render.resolution_x, S.render.resolution_y = FW, round(FW * .5); S.render.image_settings.file_format = 'PNG'; S.render.image_settings.color_mode = 'RGBA'
m = bpy.data.meshes.new('dolphin'); m.vertices.add(len(V)); m.loops.add(F.size); m.loops.foreach_set('vertex_index', F.astype('i4').ravel()); m.polygons.add(len(F)); m.polygons.foreach_set('loop_start', np.arange(len(F), dtype='i4') * 4); m.polygons.foreach_set('use_smooth', np.ones(len(F), bool)); m.vertices.foreach_set('co', V.astype('f4').ravel()); m.update(calc_edges=True); at = m.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT'); at.data.foreach_set('color', np.c_[C, np.ones(len(C))].astype('f4').ravel())
mt = bpy.data.materials.new('skin'); mt.use_nodes = True; N, L = mt.node_tree.nodes, mt.node_tree.links; B = N['Principled BSDF']; q = N.new('ShaderNodeAttribute'); q.attribute_name = 'Col'; L.new(q.outputs['Color'], B.inputs['Base Color']); B.inputs['Roughness'].default_value = .34; B.inputs['Specular IOR Level'].default_value = .5; B.inputs['Coat Weight'].default_value = .35; B.inputs['Coat Roughness'].default_value = .22; B.inputs['Subsurface Weight'].default_value = .08; B.inputs['Subsurface Scale'].default_value = .02; m.materials.append(mt); o = bpy.data.objects.new('dolphin', m); S.collection.objects.link(o)
from mathutils import Vector
cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 1.24; q = bpy.data.objects.new('c', cam); q.location = (-.50 + .55, -3, -.28); q.rotation_euler = (Vector((-.52, 0, 0)) - q.location).to_track_quat('-Z', 'Y').to_euler(); S.collection.objects.link(q); S.camera = q   # seen a little from the front and from below
def sun(d, col, e, an): l = bpy.data.lights.new('s', 'SUN'); l.energy, l.color, l.angle = e, col, an; k = bpy.data.objects.new('s', l); k.rotation_euler = Vector(d).to_track_quat('-Z', 'Y').to_euler(); S.collection.objects.link(k)
sun((.34, .30, -.90), (1., .98, .88), 3.6, .12); sun((-.2, .9, .1), (.45, .82, 1.), .8, 1.2)
wd = bpy.data.worlds.new('w'); S.world = wd; wd.use_nodes = True; N, L = wd.node_tree.nodes, wd.node_tree.links; tc = N.new('ShaderNodeTexCoord'); sx = N.new('ShaderNodeSeparateXYZ'); mr = N.new('ShaderNodeMapRange'); mr.inputs['From Min'].default_value = -1; r = N.new('ShaderNodeValToRGB'); L.new(tc.outputs['Generated'], sx.inputs[0]); L.new(sx.outputs['Z'], mr.inputs['Value']); L.new(mr.outputs[0], r.inputs['Fac']); L.new(r.outputs['Color'], N['Background'].inputs['Color']); N['Background'].inputs['Strength'].default_value = .85; e = r.color_ramp.elements; e[0].color = (.04, .24, .34, 1); e[1].color = (.75, .96, 1., 1); k = e.new(.5); k.color = (.10, .42, .68, 1)
for i in range(NF):
    if ONLY and str(i) not in ONLY.split(','): continue
    m.vertices.foreach_set('co', bend(i / NF).ravel()); m.update(); S.render.filepath = f'{OUT}/dolphin_{i:02d}.png'; bpy.ops.render.render(write_still=True)
print('done')
