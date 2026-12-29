# The living world's weather and lands, softened to suit the game: clear light, feathered edges, no grit.
#   python3 weather.py <dir>            makes the three plain pictures n_w0 (how thick the cloud is), n_w1 (its shade) and n_w2 (the land's height)
#   python3 soft.py <dir> [out]         makes the ones the game uses (out: this folder)
import os, sys
import numpy as np, cv2, numba as nb
from PIL import Image
@nb.njit(parallel=True, cache=True)
def kuw(I, Jx, Jy, r, q):  # anisotropic Kuwahara: every point takes the calmest of eight sectors round it, stretched along the flow: broad brush strokes with clean edges
    h, w = I.shape; O = np.empty_like(I)
    for y in nb.prange(h):
        m = np.zeros(8); s = np.zeros(8); n = np.zeros(8)
        for x in range(w):
            m[:] = 0; s[:] = 0; n[:] = 0; cx, cy = Jx[y, x], Jy[y, x]
            for dy in range(-r, r + 1):
                yy = min(h - 1, max(0, y + dy))
                for dx in range(-r, r + 1):
                    u = (dx * cx + dy * cy) / 1.7; v = (-dx * cy + dy * cx) * 1.5; d = u * u + v * v
                    if d > r * r: continue
                    xx = min(w - 1, max(0, x + dx)); g = np.exp(-2.2 * d / (r * r)); a = I[yy, xx]; k = int((np.arctan2(v, u) + np.pi) / (2 * np.pi) * 8) % 8
                    if d < 1: 
                        for k in range(8): m[k] += a * g; s[k] += a * a * g; n[k] += g
                    else: m[k] += a * g; s[k] += a * a * g; n[k] += g
            A = 0.; B = 0.
            for k in range(8):
                if n[k] > 0:
                    e = m[k] / n[k]; vv = abs(s[k] / n[k] - e * e); z = 1. / (1. + (vv * 900.) ** q); A += e * z; B += z
            O[y, x] = A / B
    return O
def paint(I, r=9, q=4., s=6):
    G = lambda x, a: cv2.GaussianBlur(x, (0, 0), a); gx, gy = cv2.Sobel(I, cv2.CV_32F, 1, 0), cv2.Sobel(I, cv2.CV_32F, 0, 1); E, F, H = G(gx * gx, s), G(gx * gy, s), G(gy * gy, s); th = .5 * np.arctan2(2 * F, E - H) + np.pi / 2
    return kuw(I.astype(np.float32), np.cos(th).astype(np.float32), np.sin(th).astype(np.float32), r, q).astype(np.float32)
if __name__ == '__main__':
    here = os.path.dirname(os.path.abspath(__file__)); D = sys.argv[1]; O = sys.argv[2] if len(sys.argv) > 2 else here
    rd = lambda n: np.asarray(Image.open(os.path.join(D, n + '.webp')).convert('L')).astype(np.float32) / 255; T, g, E = rd('n_w0'), rd('n_w1'), rd('n_w2')
    G = lambda x, s: cv2.GaussianBlur(x, (0, 0), s); ss = lambda a, b, x: (lambda k: k * k * (3 - 2 * k))(np.clip((x - a) / (b - a), 0, 1))
    t = .62 * G(T, 1.) + .18 * G(T, 4.5) + .20 * G(paint(paint(T, 9), 7), 1.); t = ss(.03, 1.02, t) * .6 + t * .4
    d = (G(g, 1.3) - G(g, 26)) * .80 + (G(T, 9) - G(T, 60)) * .22  # how each heap stands in the light, large and small
    for n, a, q in (('n_w0', t, 66), ('n_w1', np.clip(.76 + d * 1.15, .12, 1.), 66), ('n_w2', G(paint(E, 7), 1.), 84)):
        Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype('uint8')).save(os.path.join(O, n + '.webp'), quality=q, method=6)
