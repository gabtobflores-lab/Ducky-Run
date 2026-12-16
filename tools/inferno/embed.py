# joins the layer shaders (as render.js does) and embeds them in mirror.html between the INFERNO_FS markers
import re, os
D = os.path.dirname(os.path.abspath(__file__)); rd = lambda f: open(os.path.join(D, f)).read()
main = rd('main.glsl').split('\n')
src = 'precision highp float;uniform vec2 res;uniform float t;\n' + '\n'.join(rd(f + '.glsl') for f in ['common', 'sky', 'plume', 'volcano']) + '\n' + main[0] + '\n' + rd('water.glsl') + '\n' + '\n'.join(main[1:])
src = src.replace('`', "'").replace('${', '$ {')
P = os.path.join(D, '..', '..', 'mirror.html'); s = open(P).read()
s, n = re.subn(r'/\*INFERNO_FS\*/`[^`]*`/\*END_INFERNO_FS\*/', lambda m: '/*INFERNO_FS*/`' + src + '`/*END_INFERNO_FS*/', s); assert n == 1
open(P, 'w').write(s); print('embedded', len(src), 'chars')
