#!/usr/bin/env python3
"""Builds the crossings between the room and an event's world into mirror.html (between /*CURTAIN*/ and /*END CURTAIN*/).

curtain.js   the table of events (which crossing, how long, which colours) and the small WebGL player
common.glsl  what every crossing's shader starts with (the room itself, noise, blending)
<name>.glsl  one crossing's fragment shader; <name>.vert its own vertex shader, where it has one
*.webp       pictures (grey: a cloud bank's shape, key light and rim light side by side; ice crystals)
Usage: python3 tools/curtain/embed.py
"""
import base64, fcntl, os, re, sys

D = os.path.dirname(os.path.abspath(__file__))
HTML = os.path.join(os.path.dirname(os.path.dirname(D)), 'mirror.html')


def build():
    js, g = open(os.path.join(D, 'curtain.js')).read().strip(), []
    for f in sorted(os.listdir(D)):
        if f.endswith(('.glsl', '.vert')):
            src = open(os.path.join(D, f)).read().strip()
            if '`' in src or '${' in src:
                sys.exit(f + ': no backticks or ${ allowed (it is embedded in a JS template string)')
            g.append('\n    %s: `%s`' % (f[:-5] + ('V' if f.endswith('.vert') else ''), src))
    js = js.replace('/*@glsl*/', ','.join(g) + '\n  ')
    return re.sub(r'@asset:([\w.-]+)', lambda m: 'data:image/webp;base64,' + base64.b64encode(open(os.path.join(D, m.group(1)), 'rb').read()).decode(), js)


with open(HTML + '.lock', 'w') as lk:
    fcntl.flock(lk, fcntl.LOCK_EX)
    s = open(HTML).read()
    pat = re.compile(r'/\*CURTAIN\*/.*?/\*END CURTAIN\*/', re.S)
    assert len(pat.findall(s)) == 1
    new = '/*CURTAIN*/' + build() + '/*END CURTAIN*/'
    open(HTML, 'w').write(pat.sub(lambda m: new, s))
os.remove(HTML + '.lock')
