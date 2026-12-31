#!/usr/bin/env python3
"""Paints the Supernova's own surfaces, all made here from noise (and Mars from our own volcano painting), into atlas.webp (1024 x 2048):
  rows    0-1023  the dust disk, unrolled: across = once round the star (it closes on itself), down = sqrt(distance / 13)
  rows 1032-1479  the star's surface, unrolled (closes on itself)      rows 1488-1655  Jupiter's cloud bands
  rows 1664-2047  Mars (256 x 216), then a tile of soft cloud noise and one of threads (368 each, with 8 of margin)
Usage: python3 tools/v3/supernova/atlas.py"""
import os
import numpy as np
from PIL import Image
from scipy.ndimage import map_coordinates, gaussian_filter
D = os.path.dirname(os.path.abspath(__file__)); rg = np.random.default_rng(11)

def noise(h, w, fy, fx, sl=0.0):
    """periodic noise whose features are about fy per height and fx per width (sl: how many turns the features lean per height)"""
    f = np.fft.fft2(rg.standard_normal((h, w))); ky = np.fft.fftfreq(h, 1 / h)[:, None]; kx = np.fft.fftfreq(w, 1 / w)[None, :]
    k = np.hypot((ky + sl * kx) / fy, kx / fx); n = np.fft.ifft2(f * np.exp(-((k - .9) / .55) ** 2)).real; return n / n.std()

def warp(a, dy, dx):
    h, w = a.shape; y, x = np.mgrid[0:h, 0:w].astype(float); return map_coordinates(a, [y + dy, x + dx], order=1, mode='grid-wrap')

def lift(a, lo, hi): return np.clip((a - np.percentile(a, lo)) / (np.percentile(a, hi) - np.percentile(a, lo)), 0, 1)

N = 1024
# dust: wisps drawn out along their orbits at every scale, a few broad dark lanes, all leaning a little inward like a slow spiral
# (near the star a turn is short, so the strokes there take up more of it)
F = [(.55, 4, 2), (.95, 9, 6), (1.0, 18, 11), (.95, 36, 19), (.70, 72, 30), (.42, 140, 48), (.22, 270, 80), (.10, 420, 130)]
mk = lambda q, lean: sum(a * noise(N, N, fy, max(1.6, fx * q), lean) for a, fy, fx in F)
u = np.clip((np.arange(N)[:, None] / N - .30) / .28, 0, 1); u = u * u * (3 - 2 * u); d = mk(.34, .5) * np.sqrt(1 - u) + mk(1, .8) * np.sqrt(u)
k = .30 + .70 * u; d = warp(d, k * (9 * noise(N, N, 5, 4) + 5 * noise(N, N, 14, 11) + 1.6 * noise(N, N, 40, 26)), 18 * k * noise(N, N, 7, 6)); d = lift(d, 1.5, 99.6); d = d * d * (3 - 2 * d)
# the star: small bright cells, darker torn patches between them, a few white-hot regions
h, w = 448, 1024
c = 0; wy, wx = 4.5 * noise(h, w, 5, 10) + 1.6 * noise(h, w, 14, 30), 4.5 * noise(h, w, 5, 10) + 1.6 * noise(h, w, 14, 30)
for a, f in [(.9, 4), (.75, 9), (.62, 19), (.5, 38), (.36, 75), (.2, 140)]: c = c + a * (1 - 1.25 * np.abs(noise(h, w, f, f * w / h)))
s = lift(warp(c, wy, wx) + .45 * noise(h, w, 3, 6), 1.5, 99.2)
# Jupiter: bands torn into each other, with a red spot
h, w = 168, 1024
y = np.linspace(0, 1, h)[:, None]; ln = sum(a * noise(h, w, fy, fx) for a, fy, fx in [(1, 6, 9), (.6, 14, 22), (.35, 30, 50)])
Y = y + .0070 * ln; pr = np.array([[0, 92, 74, 64], [.07, 128, 104, 88], [.13, 176, 150, 126], [.18, 148, 112, 88], [.22, 206, 184, 158], [.27, 226, 208, 182], [.31, 168, 118, 88], [.36, 146, 96, 70], [.40, 196, 160, 130], [.45, 232, 216, 194], [.51, 238, 226, 206], [.55, 210, 176, 144], [.59, 158, 106, 78], [.64, 186, 146, 116], [.68, 222, 200, 172], [.74, 178, 146, 120], [.79, 202, 178, 152], [.86, 146, 120, 102], [.93, 116, 96, 84], [1, 86, 72, 66]])
J = np.stack([np.interp(Y, pr[:, 0], pr[:, i]) for i in (1, 2, 3)], -1) * (1 + .05 * noise(h, w, 34, 40))[..., None]
X = np.arange(w)[None, :]; e = np.hypot((X - 330) / 44, (y * h - 112) / 13); m = np.clip((1.15 - e) / .35, 0, 1)[..., None]; J = J * (1 - m) + np.array([184, 84, 52]) * (1 + .1 * np.sin(e * 9))[..., None] * m
J = np.stack([gaussian_filter(J[..., i], (.35, 1.4), mode=('nearest', 'wrap')) for i in range(3)], -1)
# two tiles of ready-made noise (they close on themselves both ways, 6 cells across), so the sky need not work it out at every pixel: soft clouds, and bright threads
T = 368
def val(f):  # value noise with f x f cells
    g = rg.random((f, f)); c = np.arange(T) / T * f; i = c.astype(int); q = c - i; q = q * q * (3 - 2 * q); i1 = (i + 1) % f; a, b = g[i][:, i], g[i][:, i1]; c0, d0 = g[i1][:, i], g[i1][:, i1]
    return (a * (1 - q) + b * q) * (1 - q[:, None]) + (c0 * (1 - q) + d0 * q) * q[:, None]
cl = sum(.5 ** (k + 1) * val(6 * 2 ** k) for k in range(5)) / .96875
def thr(f):
    n = 1 - np.abs(2 * val(f) - 1); return n * n
th = .55 * thr(6) + .275 * thr(12) + .1375 * thr(24) + .06875 * thr(48)
th = warp(th, 5 * (cl - .5) * 6, 5 * (np.roll(cl, 90, 1) - .5) * 6)
tile = lambda a: np.pad(a, 8, 'wrap')
A = np.zeros((2048, 1024, 3)); g = lambda a: np.repeat(a[..., None], 3, -1) * 255
A[:1024] = g(d); A[1024:1032] = g(d[-1:]); A[1028:1484] = g(np.pad(s, ((4, 4), (0, 0)), 'edge')); A[1484:1660] = np.pad(J, ((4, 4), (0, 0), (0, 0)), 'edge'); A[1664:, 256:640] = g(tile(cl)); A[1664:, 640:] = g(tile(th))
A[1664:1880, :256] = np.asarray(Image.open(os.path.join(D, 'mars.webp')).convert('RGB').resize((256, 216), Image.LANCZOS))  # (a crop of our own volcano painting)
Image.fromarray(A.clip(0, 255).astype('uint8')).save(os.path.join(D, 'atlas.webp'), quality=80, method=6); print(os.path.getsize(os.path.join(D, 'atlas.webp')))
