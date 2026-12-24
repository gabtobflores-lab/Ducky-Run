#!/usr/bin/env python3
"""Doomsday's block: a chunk of concrete with its corners broken off, the steel inside it bare, and embers still glowing in the cracks.
Usage: python3 ruin.py <out.png> [samples]   (needs bpy, in its own environment; then pack.py <folder> ruin0 ruin1)"""
import sys, math, random
import bpy, bmesh
from mathutils import Vector, noise
OUT, SPP, V = sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 64, int(sys.argv[3]) if len(sys.argv) > 3 else 0
EX, EY, PX = 40, 26, 4.2; W, H, D = 70, 44, 26          # half the picture, pixels to a unit; the block
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
S = bpy.context.scene; random.seed(4 + V); col = bpy.context.collection
def add(o): col.objects.link(o); return o
bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1); [setattr(v, 'co', Vector((v.co.x * W, v.co.y * D, v.co.z * H))) for v in bm.verts]
bmesh.ops.bevel(bm, geom=[e for e in bm.edges if abs(e.verts[0].co.y - e.verts[1].co.y) > 1], offset=8.5, segments=10, profile=.5, affect='EDGES'); bmesh.ops.bevel(bm, geom=[e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) > 1.2], offset=1.7, segments=4, profile=.5, affect='EDGES')
m = bpy.data.meshes.new('b'); bm.to_mesh(m); block = add(bpy.data.objects.new('b', m))
r = block.modifiers.new('r', 'REMESH'); r.mode = 'VOXEL'; r.voxel_size = .42
def bite(x, z, y, s, seed):                               # a noisy lump taken out of it
    b = bmesh.new(); bmesh.ops.create_icosphere(b, subdivisions=5, radius=1)
    for v in b.verts: n = v.co.normalized(); v.co = n * s * (1 + .34 * noise.noise(n * 1.3 + Vector((seed, 0, 0))) + .16 * noise.noise(n * 3.4 + Vector((0, seed, 0))) + .07 * noise.noise(n * 9 + Vector((0, 0, seed))))
    q = bpy.data.meshes.new('c'); b.to_mesh(q); o = add(bpy.data.objects.new('c', q)); o.location = (x, y, z); o.hide_render = True; d = block.modifiers.new('d', 'BOOLEAN'); d.operation = 'DIFFERENCE'; d.solver = 'MANIFOLD' if 'MANIFOLD' in d.bl_rna.properties['solver'].enum_items.keys() else 'EXACT'; d.object = o
L = [[(37, 23, -11, 15.5, 3), (-38, -22, -11, 14, 8), (-12, 24, -13, 5.5, 14), (22, -25, -13, 6, 21)], [(-37, 23, -11, 15.5, 5), (38, -22, -11, 13.5, 17), (10, 25, -13, 5.5, 29), (-20, -25, -12, 6.5, 33)]][V]
for x, z, y, s, k in L: bite(x, z, y, s, k)
tx = bpy.data.textures.new('n', 'CLOUDS'); tx.noise_scale = 5; tx.noise_depth = 5; d = block.modifiers.new('n', 'DISPLACE'); d.texture = tx; d.strength = .9; d.mid_level = .5
def mat(n): m = bpy.data.materials.new(n); m.use_nodes = True; return m, m.node_tree.nodes, m.node_tree.links, m.node_tree.nodes['Principled BSDF']
M, N, K, b = mat('concrete'); block.data.materials.append(M); b.inputs['Roughness'].default_value = .92; g = N.new('ShaderNodeNewGeometry')
def nz(sc, det, rough=.6): t = N.new('ShaderNodeTexNoise'); t.inputs['Scale'].default_value = sc; t.inputs['Detail'].default_value = det; t.inputs['Roughness'].default_value = rough; K.new(g.outputs['Position'], t.inputs['Vector']); return t
def ramp(src, *st): r = N.new('ShaderNodeValToRGB'); e = r.color_ramp.elements; e[0].position, e[0].color = st[0][0], (*st[0][1], 1); e[1].position, e[1].color = st[-1][0], (*st[-1][1], 1); [setattr(e.new(p), 'color', (*c, 1)) for p, c in st[1:-1]]; K.new(src, r.inputs[0]); return r
def mix(a, b2, f, mode='MIX'): x = N.new('ShaderNodeMix'); x.data_type = 'RGBA'; x.blend_type = mode; K.new(a, x.inputs['A']); (K.new(b2, x.inputs['B']) if not isinstance(b2, tuple) else setattr(x.inputs['B'], 'default_value', (*b2, 1))); (K.new(f, x.inputs['Factor']) if not isinstance(f, float) else setattr(x.inputs['Factor'], 'default_value', f)); return x.outputs['Result']
base = ramp(nz(.09, 6).outputs['Fac'], (.30, (.20, .18, .165)), (.55, (.36, .325, .29)), (.72, (.50, .45, .39))).outputs['Color']; c = mix(base, ramp(nz(1.6, 8, .7).outputs['Fac'], (.25, (.25, .25, .25)), (.75, (.75, .75, .75))).outputs['Color'], .60, 'OVERLAY')
st = ramp(nz(.5, 3).outputs['Fac'], (.655, (0, 0, 0)), (.70, (.7, .7, .7))); c = mix(c, (.20, .17, .15), st.outputs['Color'])                # stones in the mix
# the cracks: the seams of a warped mosaic, only where a slow noise lets them through
wp = N.new('ShaderNodeVectorMath'); wp.operation = 'MULTIPLY_ADD'; K.new(nz(.16, 5, .65).outputs['Color'], wp.inputs[0]); wp.inputs[1].default_value = (11, 0, 11); K.new(g.outputs['Position'], wp.inputs[2]); fl = N.new('ShaderNodeVectorMath'); fl.operation = 'MULTIPLY_ADD'; fl.inputs[1].default_value = (1, .3, 1); fl.inputs[2].default_value = (17.3 + 40 * V, 5, 9.1); K.new(wp.outputs[0], fl.inputs[0])
vo = N.new('ShaderNodeTexVoronoi'); vo.feature = 'DISTANCE_TO_EDGE'; vo.inputs['Scale'].default_value = .045; K.new(fl.outputs[0], vo.inputs['Vector']); w = N.new('ShaderNodeMapRange'); w.inputs['From Min'].default_value = .47; w.inputs['From Max'].default_value = .66; w.inputs['To Min'].default_value = .0005; w.inputs['To Max'].default_value = .040; K.new(nz(.05, 2).outputs['Fac'], w.inputs['Value'])
dv = N.new('ShaderNodeMath'); dv.operation = 'DIVIDE'; K.new(vo.outputs['Distance'], dv.inputs[0]); K.new(w.outputs[0], dv.inputs[1]); cr = ramp(dv.outputs[0], (.0, (1, 1, 1)), (.62, (.75, .75, .75)), (1., (0, 0, 0))); c = mix(c, (.020, .014, .012), cr.outputs['Color']); K.new(c, b.inputs['Base Color'])
em = ramp(dv.outputs[0], (.0, (1., .40, .07)), (.26, (.85, .13, .008)), (.62, (0, 0, 0))); K.new(em.outputs['Color'], b.inputs['Emission Color']); b.inputs['Emission Strength'].default_value = 2.1
h = N.new('ShaderNodeMath'); h.operation = 'MULTIPLY_ADD'; K.new(cr.outputs['Color'], h.inputs[0]); h.inputs[1].default_value = -2.2; K.new(nz(1.1, 10, .72).outputs['Fac'], h.inputs[2]); bp = N.new('ShaderNodeBump'); bp.inputs['Strength'].default_value = .75; bp.inputs['Distance'].default_value = 1.; K.new(h.outputs[0], bp.inputs['Height']); K.new(bp.outputs['Normal'], b.inputs['Normal'])
M2, N2, K2, b2 = mat('steel'); b2.inputs['Base Color'].default_value = (.23, .10, .055, 1); b2.inputs['Metallic'].default_value = .7; b2.inputs['Roughness'].default_value = .5
def bar(P, rad=.95):
    cu = bpy.data.curves.new('r', 'CURVE'); cu.dimensions = '3D'; cu.bevel_depth = rad; cu.bevel_resolution = 4; sp = cu.splines.new('NURBS'); sp.points.add(len(P) - 1); sp.use_endpoint_u = True; sp.order_u = 3; [setattr(q, 'co', (*p, 1)) for q, p in zip(sp.points, P)]; cu.materials.append(M2); add(bpy.data.objects.new('r', cu))
    for i in range(1, 9): t = i / 9; a = Vector(P[0]).lerp(Vector(P[-1]), t)
for x, z, y, s, k in L[:2]: sx, sz = math.copysign(1, x), math.copysign(1, z); bar([(x - sx * 15, y + 4, z - sz * 4), (x - sx * 5, y + 2, z - sz * 4.2), (x + sx * .5, y - 1, z - sz * 3.2)]); bar([(x - sx * 14, y + 8, z - sz * 10), (x - sx * 4, y + 6, z - sz * 9.6), (x + sx * 1.2, y + 3, z - sz * 10.6)]); bar([(x - sx * 9, y + 6, z - sz * 14), (x - sx * 8.6, y + 5, z - sz * 5), (x - sx * 9.6, y + 2, z + sz * .6)])
def light(kind, e, col_, rot, size=30, loc=(0, -60, 40)): l = bpy.data.lights.new('l', kind); l.energy = e; l.color = col_; o = add(bpy.data.objects.new('l', l)); o.location = loc; o.rotation_euler = Vector(rot).to_track_quat('Z', 'Y').to_euler(); (setattr(l, 'size', size) if kind == 'AREA' else setattr(l, 'angle', .25))
light('SUN', 5.2, (1., .70, .44), (.45, -.30, 1.)); light('SUN', 3.6, (1., .46, .17), (-.6, .35, .75)); light('SUN', .75, (.75, .82, 1.), (-.4, -1., .15)); w = bpy.data.worlds.new('w'); S.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs['Color'].default_value = (.42, .47, .58, 1); w.node_tree.nodes['Background'].inputs['Strength'].default_value = .30
c = bpy.data.cameras.new('c'); c.type = 'ORTHO'; c.ortho_scale = EX * 2; o = add(bpy.data.objects.new('c', c)); o.location = (0, -200, 0); o.rotation_euler = (math.pi / 2, 0, 0); S.camera = o; c.clip_end = 1000
S.render.engine = 'CYCLES'; S.cycles.samples = SPP; S.cycles.use_denoising = True; S.render.film_transparent = True; S.render.resolution_x, S.render.resolution_y, S.render.resolution_percentage = int(EX * 2 * PX), int(EY * 2 * PX), 100; S.view_settings.view_transform = 'Standard'; S.view_settings.look = 'Medium High Contrast' if 'Medium High Contrast' in S.view_settings.bl_rna.properties['look'].enum_items.keys() else 'None'; S.view_settings.exposure = -.55; S.render.image_settings.file_format = 'PNG'; S.render.image_settings.color_mode = 'RGBA'; S.render.filepath = OUT; bpy.ops.render.render(write_still=True)
