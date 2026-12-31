# python3 tools/crown/openpack.py out : Crown's opening shot (open.js) as small WebP pictures in tools/crown/live: o_a (what the great fragment has from the sky), o_11 (how solid it is, and what it has from the sun at three of its twelve places), o_near/o_mid/o_far (the pieces round it, by depth: in each, how solid, the sun at four of its places, the sky's light)
import sys, os, json, numpy as np
from PIL import Image
out = sys.argv[1]; L = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'live'); tot = 0; SUN, SKY = 2.4, 1.2
def load(n):
    J = json.load(open(f'{out}/{n}.json')); return np.fromfile(f'{out}/{n}.u16', np.uint16).reshape(J['H'], J['W'], 4, 4)[::-1].astype(np.float32) / 12000, J
def down(a): h, w = a.shape[0] // 2 * 2, a.shape[1] // 2 * 2; return (a[:h:2, :w:2] + a[1:h:2, :w:2] + a[:h:2, 1:w:2] + a[1:h:2, 1:w:2]) / 4
def fill(c, w): # beyond its outline a picture goes on in the colours nearest to it, so nothing dark creeps in at the edge
    if min(w.shape) < 4: return c / np.maximum(w, 1e-4)[..., None]
    hh, ww = w.shape; p = np.pad(c * 1., ((0, hh % 2), (0, ww % 2), (0, 0)), 'edge'); q = np.pad(w, ((0, hh % 2), (0, ww % 2)), 'edge'); b, k = down(p), down(q); m = np.minimum(1, k * 4) / np.maximum(k, 1e-6); f = fill(b * m[..., None], k * m); f = f.repeat(2, 0).repeat(2, 1)[:hh, :ww]; return c + f * (1 - w)[..., None]
def own(c, w): # the colour a thing has by itself, right out to the soft rim it has out of focus: divided there by almost nothing, the least error would show as speckles, so it goes on in the colours next to it
    k = np.clip((w - .06) / .30, 0, 1)[..., None]; k = k * k * (3 - 2 * k); return c / np.maximum(w, .02)[..., None] * k + fill(c, w) * (1 - k)
def save(a, n, q):
    global tot; p = f'{L}/{n}.webp'; Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype(np.uint8)).save(p, 'WEBP', quality=q, method=6); tot += os.path.getsize(p); print(n, a.shape[1], a.shape[0], os.path.getsize(p) // 1024, 'KB')
A, J = load('hero'); w = A[:, :, 0, 3]; X = np.concatenate([A[:, :, 0, :3], A[:, :, 1:].reshape(*w.shape, 12)], 2); X = fill(X, np.where(w > .999, 1, w * .999)); print('hero', J)
save((X[:, :, :3] / SKY) ** (1 / 2.2), 'o_a', 80)
g = lambda i: (X[:, :, 3 + i] / SUN) ** (1 / 2.2); save(np.concatenate([np.concatenate([w, g(7)], 1), np.concatenate([g(9), g(11)], 1)], 0), 'o_11', 76)  # four in one: how solid it is, and the sun at three of its places: coming round, nearly there, and as on the card
for n in ('near', 'mid', 'far'):
    A, J = load(n); w = A[:, :, 0, 3]; B = own(np.concatenate([A[:, :, 1:].reshape(*w.shape, 12), A[:, :, 0, 2:3]], 2), w); T = [w] + [np.maximum(B[:, :, i] / SUN, 0) ** (1 / 2.2) for i in (0, 4, 8, 11)] + [np.maximum(B[:, :, 12] / SKY, 0) ** (1 / 2.2)]; print(n, J); save(np.concatenate([np.concatenate(T[:3], 1), np.concatenate(T[3:], 1)], 0), 'o_' + n, 86)
print(tot // 1024, 'KB')
