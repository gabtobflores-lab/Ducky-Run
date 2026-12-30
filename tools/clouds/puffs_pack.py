"""python3 tools/clouds/puffs_pack.py puffs.npz tools/curtain/puffs.webp 88: the six clouds in one see-through picture (2 across, 3 down): r, g, b = front sun, back sun (square root), sky; alpha = how thick the cloud is (square root), so that the game can let it billow out of its own core"""
import numpy as np, sys, os
from PIL import Image
from scipy import ndimage as nd
R = np.load(sys.argv[1])['R']; n, h, w, _ = R.shape; O = np.zeros((h * 3, w * 2, 4), np.float32)
for k in range(n):
    p = R[k]; a = np.maximum(p[..., 3:4], 1e-4); l = p[..., :3] / a; ok = p[..., 3] > .04; i = nd.distance_transform_edt(~ok, return_distances=False, return_indices=True); l = l[i[0], i[1]]
    far = nd.gaussian_filter(l, (6, 6, 0)); d = np.clip(nd.distance_transform_edt(~ok) / 10, 0, 1)[..., None]; l = l * (1 - d) + far * d
    c = np.concatenate([l[..., :1] * 9.2, np.sqrt(np.maximum(l[..., 1:2], 0) / .56), l[..., 2:3]], -1); t = np.sqrt(np.clip(p[..., 4:5] / 26., 0, 1)); x, y = k % 2 * w, k // 2 * h; O[y:y + h, x:x + w] = np.concatenate([c, t], -1)
    e = np.ones((h, w)); m = 3; e[:m] = e[-m:] = 0; e[:, :m] = e[:, -m:] = 0; O[y:y + h, x:x + w, 3] *= e; print(k, 'thick', round(float(p[..., 4].max()), 1), 'front', round(float(c[..., 0].max()), 2), 'sky', round(float(c[..., 2].min()), 2))
im = Image.fromarray((np.clip(O, 0, 1) * 255 + .5).astype(np.uint8), 'RGBA'); im.save(sys.argv[2], quality=int(sys.argv[3]) if len(sys.argv) > 3 else 86, alpha_quality=90, method=6, exact=True); print(im.size, os.path.getsize(sys.argv[2]) // 1024, 'KB')
