#!/usr/bin/env python3
"""Hail's fast one: a chunk of clear ice the size of a block: melted round and clear, with fine threads of frozen-in air running out from its heart.
Usage: python3 ice.py <out.png> [samples] [variant]   (needs bpy, in its own environment; then pack.py <folder> hail0 hail1)"""
import sys, math, random
import bpy, bmesh
from mathutils import Vector, noise
OUT, SPP, V = sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 96, int(sys.argv[3]) if len(sys.argv) > 3 else 0
EX, EY, PX = 40, 26, 4.2; W, H, D = 70, 44, 30
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
S = bpy.context.scene; random.seed(11 + V); col = bpy.context.collection
def add(o): col.objects.link(o); return o
def chunk(w, h, d, bev, amp, seed, vox=.55):            # a cube of ice: melted round, its faces a little hollow, its outline uneven
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1); [setattr(v, 'co', Vector((v.co.x * w, v.co.y * d, v.co.z * h))) for v in bm.verts]
    random.seed(seed); [setattr(v, 'co', v.co + Vector((random.uniform(-amp, amp), random.uniform(-amp, amp), random.uniform(-amp, amp)))) for v in bm.verts]
    m = bpy.data.meshes.new('c'); bm.to_mesh(m); o = add(bpy.data.objects.new('c', m)); b = o.modifiers.new('b', 'BEVEL'); b.width = bev; b.segments = 10; b.limit_method = 'ANGLE'; b.angle_limit = .2
    r = o.modifiers.new('r', 'REMESH'); r.mode = 'VOXEL'; r.voxel_size = vox; r.use_smooth_shade = True; s = o.modifiers.new('s', 'SMOOTH'); s.iterations = 6
    t = bpy.data.textures.new('n', 'CLOUDS'); t.noise_scale = 20; t.noise_depth = 1; q = o.modifiers.new('n', 'DISPLACE'); q.texture = t; q.strength = 2.4; q.mid_level = .5
    t = bpy.data.textures.new('n2', 'CLOUDS'); t.noise_scale = 5; t.noise_depth = 1; q = o.modifiers.new('n2', 'DISPLACE'); q.texture = t; q.strength = .5; q.mid_level = .5; return o
def mat(n): m = bpy.data.materials.new(n); m.use_nodes = True; return m, m.node_tree.nodes, m.node_tree.links, m.node_tree.nodes['Principled BSDF']
def nz(N, K, sc, det, rough=.6): g = N.new('ShaderNodeNewGeometry'); t = N.new('ShaderNodeTexNoise'); t.inputs['Scale'].default_value = sc; t.inputs['Detail'].default_value = det; t.inputs['Roughness'].default_value = rough; K.new(g.outputs['Position'], t.inputs['Vector']); return t
def ramp(N, K, src, *st):
    r = N.new('ShaderNodeValToRGB'); e = r.color_ramp.elements; e[0].position, e[0].color = st[0][0], (*st[0][1], 1); e[1].position, e[1].color = st[-1][0], (*st[-1][1], 1)
    for p, c in st[1:-1]: e.new(p).color = (*c, 1)
    K.new(src, r.inputs[0]); return r
ice = chunk(W - 1, H - 1, 40, 10, 2.2, 3 + V); M, N, K, b = mat('ice'); ice.data.materials.append(M)
b.inputs['Base Color'].default_value = (.90, .965, 1., 1); b.inputs['Transmission Weight'].default_value = 1; b.inputs['IOR'].default_value = 1.33; b.inputs['Roughness'].default_value = .035
M2, N2, K2, b2 = mat('white'); b2.inputs['Base Color'].default_value = (1, 1, 1, 1); b2.inputs['Emission Color'].default_value = (.86, .95, 1, 1); b2.inputs['Emission Strength'].default_value = .5; b2.inputs['Alpha'].default_value = .20
cv = bpy.data.curves.new('k', 'CURVE'); cv.dimensions = '3D'; cv.bevel_depth = .15; cv.bevel_resolution = 2                # the frozen-in air: fine threads that run out from its heart
for i in range(64):
    a = random.uniform(0, 6.283); e = random.uniform(-.9, .9); d = Vector((math.cos(a) * 1.45, math.sin(a) * .7 * abs(e) - .1, math.sin(a) * .95 + e * .15)).normalized(); r0, r1 = random.uniform(1, 9), random.uniform(10, 21); sp = cv.splines.new('POLY'); sp.points.add(5)
    for j in range(6): t = j / 5; p = d * (r0 + (r1 - r0) * t) * Vector((1.35, .8, .9)).length * .62; p += Vector([noise.noise(Vector((i * 3.1, j * .4, k * 9))) * 1.6 * t for k in range(3)]); sp.points[j].co = (*p, 1); sp.points[j].radius = (1 - t) ** .7 * random.uniform(.5, 1.3)
o = add(bpy.data.objects.new('k', cv)); cv.materials.append(M2)
for i in range(38):                                      # and bubbles
    bpy.ops.mesh.primitive_uv_sphere_add(segments=12, ring_count=8, radius=abs(random.gauss(0, .3)) + .12, location=(random.gauss(0, 13), random.uniform(-4, 14), random.gauss(0, 7))); bpy.context.object.data.materials.append(M2)
w = bpy.data.worlds.new('w'); S.world = w; w.use_nodes = True; N, K = w.node_tree.nodes, w.node_tree.links; g = N.new('ShaderNodeTexCoord'); x = N.new('ShaderNodeSeparateXYZ'); K.new(g.outputs['Generated'], x.inputs[0]); mr = N.new('ShaderNodeMapRange'); mr.inputs[1].default_value, mr.inputs[2].default_value = -1, 1; K.new(x.outputs['Z'], mr.inputs[0])
q = ramp(N, K, mr.outputs[0], (0, (.02, .10, .30)), (.36, (.05, .22, .52)), (.50, (.36, .64, .92)), (.60, (.66, .86, 1.)), (.74, (.16, .42, .76)), (.90, (.85, .95, 1.)), (1, (1., 1., 1.))); K.new(q.outputs[0], N['Background'].inputs[0]); N['Background'].inputs[1].default_value = 1.
def area(loc, e, sx, sy, c=(1, 1, 1)):
    l = bpy.data.lights.new('l', 'AREA'); l.energy = e; l.shape = 'RECTANGLE'; l.size = sx; l.size_y = sy; l.color = c; o = add(bpy.data.objects.new('l', l)); o.location = loc; o.rotation_euler = (Vector((0, 0, 0)) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
area((-45, -75, 95), 260000, 60, 14); area((85, -50, 35), 60000, 8, 50, (.85, .94, 1)); area((0, 90, 70), 160000, 90, 30, (.8, .93, 1))
c = bpy.data.cameras.new('c'); c.type = 'ORTHO'; c.ortho_scale = EX * 2; o = add(bpy.data.objects.new('c', c)); o.location = (0, -200, 0); o.rotation_euler = (math.pi / 2, 0, 0); S.camera = o; c.clip_end = 1000
S.render.engine = 'CYCLES'; S.cycles.samples = SPP; S.cycles.use_denoising = True; S.cycles.max_bounces = 16; S.cycles.transmission_bounces = 14; S.render.film_transparent = True; S.cycles.film_transparent_glass = False
S.render.resolution_x, S.render.resolution_y, S.render.resolution_percentage = int(EX * 2 * PX), int(EY * 2 * PX), 100; S.view_settings.view_transform = 'Standard'; S.render.image_settings.file_format = 'PNG'; S.render.image_settings.color_mode = 'RGBA'; S.render.filepath = OUT
bpy.ops.render.render(write_still=True)
