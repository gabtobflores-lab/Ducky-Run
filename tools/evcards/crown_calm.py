# python3 tools/evcards/crown_calm.py card.png <open.js pictures> out.png : the grain in what is out of focus on Crown's ray-traced card is smoothed away, there and nowhere else. Where that is, the opening's own pictures of the pieces say (tools/crown/openpack.py)
import sys, json, numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter as gf, median_filter as mf
card, src, out = sys.argv[1:4]; I = np.asarray(Image.open(card).convert('RGB'), np.float32) / 255; H, W = I.shape[:2]; m = np.zeros((H, W), np.float32); hero = m.copy()
for n in ('far', 'mid', 'near', 'hero'):
    J = json.load(open(f'{src}/{n}.json')); w = np.fromfile(f'{src}/{n}.u16', np.uint16).reshape(J['H'], J['W'], 4, 4)[::-1, :, 0, 3].astype(np.float32) / 12000; x0, x1, y0, y1 = J['box']
    X, Y = round(W / 2 + x0 * H), round(H / 2 - y1 * H); w = np.asarray(Image.fromarray(np.clip(w, 0, 1)).resize((round((x1 - x0) * H), round((y1 - y0) * H)), Image.BILINEAR)); h, k = w.shape
    a, b, c, d = max(0, Y), min(H, Y + h), max(0, X), min(W, X + k); w = w[a - Y:b - Y, c - X:d - X]
    if n == 'hero': hero[a:b, c:d] = w; continue
    f = gf(4 * w * (1 - w), 5); f = np.clip((f - .10) / .20, 0, 1); f = np.maximum(f, 0) * np.clip(gf(w, 3) * 8, 0, 1); m[a:b, c:d] = np.maximum(m[a:b, c:d], f)
m[430:640, 860:] = np.maximum(m[430:640, 860:], .8 * gf(np.pad(np.ones((130, 160), np.float32), ((40, 40), (60, 0))), (14, 14))[:, :220]) * 1.0  # (the large one at the right edge: soft all over)
m = gf(m, 4) * (1 - np.clip(gf(hero, 2.5) * 6, 0, 1)); L = np.stack([gf(mf(I[:, :, c], 5), 4.5) for c in range(3)], 2); O = I * (1 - m[..., None]) + L * m[..., None]
Image.fromarray(np.uint8(np.clip(O + (np.random.default_rng(1).random(O.shape) - .5) / 255, 0, 1) * 255 + .5)).save(out); Image.fromarray(np.uint8(m * 255)).save(out.replace('.png', '_mask.png'))
