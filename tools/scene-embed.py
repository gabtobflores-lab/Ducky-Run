# embeds tools/<event>/ (layers joined as scene-src.js does) into mirror.html between /*SCENE_FS:<event>*/`...`/*END*/
import re, os, sys
T = os.path.dirname(os.path.abspath(__file__))
for ev in sys.argv[1:]:
    D = os.path.join(T, ev); rd = lambda f: open(os.path.join(D, f)).read()
    L = rd('layers.txt').split()
    src = 'precision highp float;uniform vec2 res;uniform float t;\n' + rd('common.glsl') + '\n' + '\n'.join(rd(l + '.glsl') for l in L) + '\n' + rd('main.glsl')
    src = src.replace('`', "'").replace('${', '$ {')
    P = os.path.join(T, '..', 'mirror.html'); s = open(P).read()
    s, n = re.subn(r'/\*SCENE_FS:%s\*/`[^`]*`/\*END\*/' % ev, lambda m: '/*SCENE_FS:%s*/`' % ev + src + '`/*END*/', s); assert n == 1, ev
    open(P, 'w').write(s); print('embedded', ev, len(src))
