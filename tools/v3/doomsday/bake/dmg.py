def vnoise(p, seed):
    i = np.floor(p).astype(np.int64); f = p - i; f = f * f * (3 - 2 * f); o = 0
    for dx in (0, 1):
        for dy in (0, 1):
            for dz in (0, 1):
                n = (i[..., 0] + dx) * 374761393 + (i[..., 1] + dy) * 668265263 + (i[..., 2] + dz) * 2147483647 + seed * 1274126177
                n = (n ^ (n >> 13)) * 1274126177 & 0xffffffff; h = ((n ^ (n >> 16)) & 0xffff) / 65535.
                o = o + h * np.where(dx, f[..., 0], 1 - f[..., 0]) * np.where(dy, f[..., 1], 1 - f[..., 1]) * np.where(dz, f[..., 2], 1 - f[..., 2])
    return o
def fb(p, s): return vnoise(p, s) * .55 + vnoise(p * 2.1, s + 1) * .28 + vnoise(p * 4.3, s + 2) * .17

class Dmg:
    def __init__(s, w, d, h, seed, cuts, bites): s.__dict__.update(w=w, d=d, h=h, seed=seed, cuts=cuts, bites=bites)
    def __call__(s, p):   # > 0: still standing (roughly the distance to the break, in metres)
        o = np.full(p.shape[:-1], 99.); n = (fb(p / 6.5, s.seed) - .5) * 9. + (vnoise(p / 1.9, s.seed + 9) - .5) * 2.6
        for (nx, ny, nz, d) in s.cuts: l = math.sqrt(nx * nx + ny * ny + nz * nz); o = np.minimum(o, d - (p[..., 0] * nx + p[..., 1] * ny + p[..., 2] * nz) / l + n)
        for c, r in s.bites: q = (p - np.array(c)); o = np.minimum(o, np.linalg.norm(q * [1, 1, .72], axis=-1) - r + n * .75)
        return o

TWB = [((13.5, -11, 101), 8.5), ((-13, -13, 60), 6.), ((-9, -12, 160), 9.)]; TWC = [(.80, -.30, .62, 101), (-1.0, -.35, .52, 97)];
