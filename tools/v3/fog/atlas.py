"""Fog's four pictures of trees (trees.py) in one see-through picture for the game. Usage: python atlas.py <dir with A-D.png> [out.webp] [quality]"""
import os, sys
import cv2, numpy as np
from PIL import Image
D = sys.argv[1]; O = sys.argv[2] if len(sys.argv) > 2 else os.path.join(os.path.dirname(os.path.abspath(__file__)), 'trees.webp'); q = int(sys.argv[3]) if len(sys.argv) > 3 else 58
W, H = 1428, 2012; X = np.zeros((H, W, 4), np.float32); PL = {'C': (0, 0, 1428, 986), 'D': (0, 990, 1428, 646), 'B': (0, 1640, 706, 370), 'A': (716, 1640, 706, 269)}  # where each one lies (sky.glsl knows the same numbers)
for n, (x, y, w, h) in PL.items():
    a = cv2.imread(os.path.join(D, n + '.png'), -1).astype(np.float32)[..., [2, 1, 0, 3]] / 65535; a[..., :3] *= a[..., 3:]
    if a.shape[:2] != (h, w): a = cv2.resize(a, (w, h), interpolation=cv2.INTER_AREA if a.shape[1] > w else cv2.INTER_CUBIC)
    a = np.clip(a, 0, 1); m = a[..., 3]; c = a[..., :3].copy(); k = m[..., None].copy(); s = 1.5; done = k.copy()
    while s < 60: g = cv2.GaussianBlur(np.dstack([a[..., :3], m]), (0, 0), s); f = np.clip(1 - done, 0, 1) * (g[..., 3:] > 1e-3); c += g[..., :3] / np.maximum(g[..., 3:], 1e-3) * f; done += f; s *= 2.2  # the colour runs on past the edge, so no dark seam shows round a tree
    X[y:y + h, x:x + w, :3] = np.clip(c / np.maximum(done, 1e-3), 0, 1); X[y:y + h, x:x + w, 3] = m
Image.fromarray((X * 255 + .5).astype('uint8'), 'RGBA').save(O, quality=q, method=6, alpha_quality=80); print(O, os.path.getsize(O))
