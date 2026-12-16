#!/usr/bin/env bash
# Refreshes app-update/: the exact files the Mac updater (update-mac.sh) copies into the Xcode project's MirrorDrop folder.
#   index.html          the game, about 400 KB
#   aurora.mp4          not shipped any more: the aurora is drawn live (see AURORA_VIDEO below)
#   index-inline.html   the same file, kept for older updaters that ask for it
# Run tools/build-release.sh first so release/index.html is current.
set -euo pipefail
cd "$(dirname "$0")/.."
bash tools/build-release.sh >/dev/null   # always from the current game, never a stale release copy
mkdir -p app-update
ver=$(git rev-parse --short HEAD 2>/dev/null || date +%s)
# both halves carry the version, so the start-up check shows whether the iPhone really runs the newest build
sed "s/static let appBuild = \"dev\"/static let appBuild = \"$ver\"/" swift-app/MirrorDropApp.swift > app-update/MirrorDropApp.swift
export VER="$ver"
python3 - release/index.html app-update <<'PY'
import base64, re, sys
s = open(sys.argv[1]).read(); out = sys.argv[2]
import os
s = s.replace('<title>Mirror Drop</title>', '<title>Mirror Drop</title>\n<meta name="build" content="' + os.environ.get('VER', 'dev') + '">', 1)
# the app needs neither the web install manifest, the offline helper nor the home-screen icons (iOS uses the app's own icon)
s = s.replace('<link rel="manifest" href="manifest.webmanifest">\n', '', 1)
s = re.sub(r'<link rel="(apple-touch-icon|icon)"[^>]*>\n?', '', s)
s = re.sub(r"<script>if \('serviceWorker' in navigator[^\n]*</script>\n", '', s)
open(out + '/index-inline.html', 'w').write(s)
# the aurora is drawn live in the app again (its luminous blue look); the pre-rendered loop (tools/aurora-render/aurora.mp4) is kept
# for reference only. Set AURORA_VIDEO = True to ship it beside the game again.
import shutil
AURORA_VIDEO = False
if AURORA_VIDEO and os.path.exists('tools/aurora-render/aurora.mp4'):
    shutil.copy('tools/aurora-render/aurora.mp4', out + '/aurora.mp4')
    s, n = re.subn(r"(const AURVID = \{ type: '[^']*', )src: '', data: ''", r"\1src: 'aurora.mp4', data: ''", s); assert n == 1, 'AURVID'
elif os.path.exists(out + '/aurora.mp4'): os.remove(out + '/aurora.mp4')
# and the ray-traced black hole (tools/blackhole/blackhole.mp4)
if os.path.exists('tools/blackhole/blackhole.mp4'):
    shutil.copy('tools/blackhole/blackhole.mp4', out + '/blackhole.mp4')
    s, n = re.subn(r"(const BHVID = \{ type: '[^']*', )src: '', data: ''", r"\1src: 'blackhole.mp4', data: ''", s); assert n == 1, 'BHVID'
elif os.path.exists(out + '/blackhole.mp4'): os.remove(out + '/blackhole.mp4')
# 1.2 painted event art (art/<event>.jpg), carried inside the game so it needs no Xcode project changes and works offline.
# Autumn, Inferno and Skybound are now drawn on the phone like the Ice Halo (tools/v3), so their older baked pictures are no longer shipped.
for k in ['prism']:
    for ext, mime in (('jpg', 'image/jpeg'), ('png', 'image/png')):
        f = 'art/%s.%s' % (k, ext)
        if os.path.exists(f):
            uri = 'data:%s;base64,%s' % (mime, base64.b64encode(open(f, 'rb').read()).decode())
            s, n = re.subn(r"(const EVART = \{[^}]*?\b%s: )''" % k, lambda m: m.group(1) + "'" + uri + "'", s, count=1); assert n == 1, k; break
    f = 'art/%s-mask.png' % k
    if os.path.exists(f):
        # packed opaque: the mask's RGB on top, its alpha as grey below (Safari un-premultiplies a decoded PNG, which would wipe RGB wherever alpha is 0)
        from PIL import Image; import io; im = Image.open(f).convert('RGBA'); w, h = im.size; pk = Image.new('RGB', (w, h * 2)); pk.paste(im.convert('RGB'), (0, 0)); pk.paste(im.getchannel('A').convert('RGB'), (0, h))
        bio = io.BytesIO(); pk.save(bio, 'PNG', optimize=True); uri = 'data:image/png;base64,' + base64.b64encode(bio.getvalue()).decode()
        s, n = re.subn(r"(EVMASK = \{[^}]*?\b%s: )''" % k, lambda m: m.group(1) + "'" + uri + "'", s, count=1); assert n == 1, 'mask ' + k
open(out + '/index.html', 'w').write(s)
PY
(cd native/MirrorDrop && ls *.swift) > app-update/native-files.txt
ls -la app-update
