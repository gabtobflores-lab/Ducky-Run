#!/usr/bin/env python3
"""Embeds Crown's live scene into mirror.html: rock.vert/.frag (the titanium), dot.vert/.frag (grit, discs of light, ember glow), edge.frag (smooth edges) and scene.js (the camera, the belt, the obstacles).
Usage: python3 tools/crown/live/embed.py"""
import os, re, sys
D = os.path.dirname(os.path.abspath(__file__)); HTML = os.path.join(D, '..', '..', '..', 'mirror.html')
r = lambda n: open(os.path.join(D, n), encoding='utf-8').read().strip()
s = open(HTML, encoding='utf-8').read()
def put(tag, text):
    global s
    p = re.compile(r'/\*%s\*/.*?/\*END %s\*/' % (tag, tag), re.S); assert len(p.findall(s)) == 1, tag
    s = p.sub(lambda m: '/*%s*/%s/*END %s*/' % (tag, text, tag), s)
for n in ('rock.vert', 'rock.frag', 'dot.vert', 'dot.frag', 'edge.frag'): assert '`' not in r(n) and '${' not in r(n), n
put('CRFS', '\n    crrock: `%s`,\n    crdot: `%s`,\n    credge: `%s`,\n    ' % (r('rock.frag'), r('dot.frag'), r('edge.frag')))
put('CRVS', 'crrock: `%s`, crdot: `%s`' % (r('rock.vert'), r('dot.vert')))
put('CRJS', '\n' + r('scene.js') + '\n')
open(HTML, 'w', encoding='utf-8').write(s); print('embedded')
