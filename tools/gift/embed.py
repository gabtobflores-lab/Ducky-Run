#!/usr/bin/env python3
"""Builds the moment Mirror Fractal is given into mirror.html (between /*GIFT*/ and /*END GIFT*/).

gift.js     the film's time line, the small WebGL player, its sound, and the screen it is shown on
scene.glsl  the picture: the two lights, the cut stone, the mirrors
blur.glsl   the glow; out.glsl  the two together, as a lens would see them
Usage: python3 tools/gift/embed.py
"""
import fcntl, os, re, sys

D = os.path.dirname(os.path.abspath(__file__))
HTML = os.path.join(os.path.dirname(os.path.dirname(D)), 'mirror.html')


def build():
    g = []
    for f in ('scene', 'blur', 'out'):
        src = open(os.path.join(D, f + '.glsl')).read().strip()
        if '`' in src or '${' in src:
            sys.exit(f + ': no backticks or ${ allowed (it is embedded in a JS template string)')
        g.append('\n    %s: `%s`' % (f, src))
    return open(os.path.join(D, 'gift.js')).read().strip().replace('/*@glsl*/', ','.join(g) + '\n  ')


with open(HTML + '.lock', 'w') as lk:
    fcntl.flock(lk, fcntl.LOCK_EX)
    s = open(HTML).read()
    a, b = '/*GIFT*/', '/*END GIFT*/'
    assert s.count(a) == 1 and s.count(b) == 1
    i, j = s.index(a) + len(a), s.index(b)
    open(HTML, 'w').write(s[:i] + build() + s[j:])
os.remove(HTML + '.lock')
