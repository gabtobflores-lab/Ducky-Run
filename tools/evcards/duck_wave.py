# The Rubber Ducks share card: Katsushika Hokusai's "Under the Wave off Kanagawa" (about 1831, in the public domain), with a rubber duck riding up behind its front swell.
# great_wave.jpg is a crop of the Metropolitan Museum of Art's Open Access photograph of its impression JP1847 (public domain, CC0): https://www.metmuseum.org/art/collection/search/45434
# python3 tools/evcards/duck_wave.py out.png
import sys, os, subprocess, tempfile
import numpy as np
from PIL import Image
from scipy import ndimage as nd
here = os.path.dirname(os.path.abspath(__file__)); rng = np.random.default_rng(5)
P = np.asarray(Image.open(os.path.join(here, 'great_wave.jpg')).convert('RGB'), float); H, W = P.shape[:2]   # 1800 x 2594, x counted from the crop's edge
CREAM = np.median(P[1560:1640, 370:620].reshape(-1, 3), 0)
# two old stains on the front swell, cleaned
for x0, y0, x1, y1 in [(485, 1722, 550, 1768), (436, 1668, 460, 1692), (426, 1950, 458, 1978)]:
    w = P[y0:y1, x0:x1]; m = nd.gaussian_filter(nd.binary_dilation(w.sum(2) < CREAM.sum() - 70, iterations=4).astype(float), 1.5)[..., None]; w[:] = w * (1 - m) + P[y0 - 80:y1 - 80, x0 - 70:x1 - 70] * m
# more sky above: the print's own top tone carried up, with its own paper grain (a patch of clear sky from the same print, laid in overlapping pieces)
EX = 607; G = P[20:200, 900:1790]; G = G - nd.gaussian_filter(G, (14, 14, 0)); gh, gw = G.shape[:2]
gr, ws = np.zeros((EX + 80, W, 3)), np.zeros((EX + 80, W, 1)); win = (np.sin(np.pi * (np.arange(120) + .5) / 120)[:, None] * np.sin(np.pi * (np.arange(240) + .5) / 240)[None])[..., None]
for y in range(-60, EX + 80, 60):
    for x in range(-120, W, 120):
        a, b = rng.integers(0, gh - 120), rng.integers(0, gw - 240); y0, x0 = max(0, y), max(0, x); y1, x1 = min(EX + 80, y + 120), min(W, x + 240); k = win[y0 - y:y1 - y, x0 - x:x1 - x]; gr[y0:y1, x0:x1] += G[a + y0 - y:a + y1 - y, b + x0 - x:b + x1 - x] * k; ws[y0:y1, x0:x1] += k * k
gr /= np.sqrt(np.maximum(ws, 1e-6))
tone = nd.gaussian_filter1d(P[20:90].mean(0), 90, axis=0)[None]; u = np.linspace(1, 0, EX + 80)[:, None, None]; sky = tone * (1 - .10 * u * np.array([.8, 1, 1.35])) + gr   # a touch deeper toward the top, as a printer wipes the block
top = np.concatenate([sky[:EX], P]); k = np.linspace(0, 1, 80)[:, None, None]; k = k * k * (3 - 2 * k); top[EX:EX + 80] = sky[EX:] * (1 - k) + P[:80] * k
# the front swell stands before the duck: everything under its outline
base = np.zeros((H, W), bool); lum = P.sum(2)
for x in range(0, 760):
    y = 1760 if x < 180 else 1690 if x < 300 or x > 700 else 1640
    while y > 1400 and lum[y, x] > CREAM.sum() - 190: y -= 1
    base[y - 3:, x] = 1
edge = np.array([H - base[:, x].sum() for x in range(760)]); edge = np.where(np.arange(760) < 330, nd.median_filter(edge, 41), nd.median_filter(edge, 9)); print('swell', edge[::60])
yy = np.arange(H)[:, None]; front = np.zeros((H, W)); front[:, :760] = np.clip(yy - edge[None] + 6.5, 0, 1); front[:, 760:] = (yy > 1640)
# the duck
DX, DY, SC, TURN = 420, 1548, 5.5, -.10
t = tempfile.mktemp('.png'); subprocess.run(['node', os.path.join(here, 'duck_print.js'), t, str(SC), str(TURN)], check=True); D = np.asarray(Image.open(t).convert('RGBA'), float); os.remove(t)
dh, dw = D.shape[:2]; A = np.zeros((H + EX, W, 4)); y0, x0 = round(DY + EX - 110 * SC), round(DX - 90 * SC); sx = max(0, -x0); A[y0:y0 + dh, max(0, x0):x0 + dw] = D[:, sx:]
al = A[..., 3:] / 255 * (1 - np.concatenate([np.zeros((EX, W)), front]))[..., None]
# printed, not pasted: the edge as soft as the print's, the paper's grain through the ink, the ink taken a little unevenly
al = nd.gaussian_filter(al, (.8, .8, 0)); C = nd.gaussian_filter(A[..., :3] * A[..., 3:] / 255, (.8, .8, 0)) / np.maximum(nd.gaussian_filter(A[..., 3:] / 255, (.8, .8, 0)), 1e-3)
R = P[1560:1660, 390:610]; R = (R / nd.gaussian_filter(R, (12, 12, 0))); tile = np.tile(np.concatenate([np.concatenate([R, R[:, ::-1]], 1), np.concatenate([R[::-1], R[::-1, ::-1]], 1)]), (18, 6, 1))[:H + EX, :W]
n = nd.gaussian_filter(rng.standard_normal((H + EX, W)), 1.1); n /= n.std(); n2 = nd.gaussian_filter(rng.standard_normal((H + EX, W)), 9); n2 /= n2.std()
C = np.clip(C * (1 + (tile - 1) * 1.5) * (1 + .022 * n + .012 * n2)[..., None], 0, 255)
out = top * (1 - al) + C * al
# the spray falls in front of it too: flecks of the print's own kind
for x, y, r in [(640, 1330, 13), (672, 1392, 8), (118, 1392, 10), (150, 1470, 14), (96, 1500, 7), (690, 1290, 7), (178, 1330, 7), (236, 1560, 9)]:
    q = rng.uniform(.72, 1.12, 7); th = np.arange(7) / 7 * 2 * np.pi + rng.uniform(0, 1); Y, X = np.mgrid[-24:25, -24:25]; a = np.arctan2(Y, X) % (2 * np.pi); rr = np.interp(a, np.r_[th - 2 * np.pi, th, th + 2 * np.pi], np.tile(q, 3)) * r; m = np.clip(rr - np.hypot(X, Y) + .5, 0, 1)[..., None]
    s = np.s_[y + EX - 24:y + EX + 25, x - 24:x + 25]; out[s] = out[s] * (1 - m) + CREAM * tile[s] * m
h = round(W * 16 / 9); out = out[H + EX - h:] if H + EX >= h else out
Image.fromarray(np.uint8(np.clip(out, 0, 255) + .5)).resize((1080, 1920), Image.LANCZOS).save(sys.argv[1]); print(out.shape)
