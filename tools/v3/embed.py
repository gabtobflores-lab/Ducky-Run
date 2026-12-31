#!/usr/bin/env python3
"""Embeds the 1.2 new events (Skybound, Autumn, Supernova and the rest), built the way the Ice Halo is, into mirror.html.

Each event lives in tools/v3/<event>/:
  sky.glsl     the live sky: a SKYGL fragment shader body (the shared sky prelude is prepended: UV, camUV, fbm, fbm3, vn, hs,
               sunCam, skyCloud, grade, dith, starfield...). Uniforms it gets: sp (sun, screen fraction), cam, bk (1 while
               the scenery layers are drawn, so the sky leaves its own landscape out), ev (x: event alpha, y: progress 0..1), t, res.
  scene.glsl   the scenery, rendered once on the phone in tiles: a SCENE shader body that defines vec4 scene(vec2 uv, vec2 P)
               (straight colour + alpha; prelude: hs, vn, fbm, fbm3, ridge, canopy, conifer, over, px, asp; uniforms variant, sunp).
  layers.json  {"sun": [x, y], "layers": [{"v": 0, "top": .44, "ov": 1.08, "par": .4, "drift": [speed, phase] or 0}, ...]}
  life.glsl    optional: a second fragment shader, for animals and the like (program v3<event>life).
  pass.glsl    optional: a third one, for a small picture the sky is made with (program v3<event>pass).
  life.vert, pass.vert  optional: their vertex shaders, where they are not in SKYGL's VSX by hand.
  overlay.js   optional: a JS function expression (a) => { ... } drawing live details over the scenery each frame. Its .art() may give
               a picture for the sky shader's `art` sampler ('@asset:name.webp' becomes that file).
  paint.js     optional: an expression for an object with tick(key) that paints the scenery on a 2D canvas a little each frame and
               hands it to SCENE.put (it then replaces scene.glsl, which must still exist). '@asset:name.webp' in it becomes that file.
  bake/        the landscapes of every event as finished pictures, for the iPhones (all of one shape): see bake.js. They are built in here too, and must be
               painted again (bake.js, pack.py) whenever a scene.glsl, or a landscape shader in mirror.html, is changed: this stops until they are.
An event is embedded only when sky.glsl, scene.glsl and layers.json all exist. Usage: python3 tools/v3/embed.py
"""
import base64, fcntl, json, os, re, sys

def assets(d, js):  # '@asset:name.webp' becomes that file, /*@js:name.js*/ that code
    js = re.sub(r'/\*@js:([\w.-]+)\*/', lambda m: open(os.path.join(d, m.group(1))).read().strip().rstrip(';'), js)
    return re.sub(r'@asset:([\w.-]+)', lambda m: 'data:image/%s;base64,%s' % (m.group(1).rsplit('.', 1)[1], base64.b64encode(open(os.path.join(d, m.group(1)), 'rb').read()).decode()), js)


ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
HTML = os.path.join(ROOT, 'mirror.html')
EVENTS = ['skybound', 'autumn', 'supernova', 'duck', 'christmas', 'aqua', 'dream', 'golden']


def body(path):
    s = open(path).read()
    if '`' in s or '${' in s:
        sys.exit('%s: no backticks or ${ allowed (it is embedded in a JS template string)' % path)
    return s


def put(s, tag, text):
    pat = re.compile(r'/\*%s\*/.*?/\*END %s\*/' % (tag, tag), re.S)
    assert len(pat.findall(s)) == 1, tag
    return pat.sub(lambda m: '/*%s*/%s/*END %s*/' % (tag, text, tag), s)


with open(HTML + '.lock', 'w') as lk:
    fcntl.flock(lk, fcntl.LOCK_EX)  # the three event builders embed at the same time: one at a time
    s = open(HTML).read()
    sky, sfs, cfg, fx, pt, vsx = [], [], {}, [], [], []
    for k in EVENTS:
        d = os.path.join(ROOT, 'tools', 'v3', k)
        need = [os.path.join(d, f) for f in ('sky.glsl', 'scene.glsl', 'layers.json')]
        if not all(os.path.exists(f) for f in need):
            continue
        sky.append('\n    v3%s: `%s`,' % (k, body(need[0])))
        if os.path.exists(os.path.join(d, 'life.glsl')):  # optional: a second program, for what lives in the sky (its vertex shader is in SKYGL's VSX)
            sky.append('\n    v3%slife: `%s`,' % (k, body(os.path.join(d, 'life.glsl'))))
        if os.path.exists(os.path.join(d, 'pass.glsl')):  # optional: a third, for a small picture the sky is made with
            sky.append('\n    v3%spass: `%s`,' % (k, body(os.path.join(d, 'pass.glsl'))))
        for v in ('life', 'pass'):
            if os.path.exists(os.path.join(d, v + '.vert')):
                vsx.append(', v3%s%s: `%s`' % (k, v, body(os.path.join(d, v + '.vert')).strip()))
        sfs.append('\n  v3%s: `%s`,' % (k, body(need[1])))
        cfg[k] = json.load(open(need[2]))
        o = os.path.join(d, 'overlay.js')
        if os.path.exists(o):
            fx.append('V3FX.%s = %s;' % (k, assets(d, open(o).read()).strip().rstrip(';')))
        pj = os.path.join(d, 'paint.js')  # optional: scenery painted stroke by stroke on a 2D canvas instead of rendered by scene.glsl
        if os.path.exists(pj):
            js = assets(d, open(pj).read())
            pt.append('V3PAINT.%s = %s;' % (k, js.strip().rstrip(';')))
    s = put(s, 'V3SKY', ''.join(sky) + ('\n    ' if sky else ''))
    s = put(s, 'V3SFS', ''.join(sfs) + ('\n  ' if sfs else ''))
    s = put(s, 'V3VSX', ''.join(vsx))
    s = put(s, 'V3CFG', json.dumps(cfg, separators=(',', ':')))
    s = put(s, 'V3FX', ' '.join(fx))
    s = put(s, 'V3PAINT', ' '.join(pt))
    B = os.path.join(ROOT, 'tools', 'v3', 'bake'); sys.path.insert(0, B)
    from marks import mark
    pics = json.load(open(os.path.join(B, 'pics.json'))); old = sorted({re.sub(r'\d$', '', n) for n, p in pics.items() if mark(s, re.sub(r'\d$', '', n)) != p['by']})
    if old and '--unbaked' not in sys.argv:
        sys.exit('painted by an older shader: %s. Run tools/v3/embed.py --unbaked, then bake.js and pack.py for them, then this again' % ', '.join(old))
    s = put(s, 'SPIC', '{asp:1320/2868,' + ','.join("%s:{b:%s,u:'data:image/webp;base64,%s'}" % (n, json.dumps(p['b'], separators=(',', ':')), base64.b64encode(open(os.path.join(B, n + '.webp'), 'rb').read()).decode()) for n, p in pics.items() if n not in old) + '}')
    tmp = HTML + '.tmp'; open(tmp, 'w').write(s); os.replace(tmp, HTML)  # atomic: a screenshot never reads a half-written game
    print('embedded:', ', '.join(cfg) or 'none')
