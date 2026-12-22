# Our own Inferno, painted: every shape is designed here, given a colour study, then painted over with textured brush strokes that follow its form
import numpy as np, cv2, sys, math
from numba import njit, prange
K = (int(sys.argv[1]) if len(sys.argv) > 1 else 540) / 1080; XL = 340; W = round(1760 * K); H = round(2337 * K); PX = lambda x: (x + XL) * K; ix = lambda x: int(np.clip(PX(x), 0, W - 1)); OUT = sys.argv[2] if len(sys.argv) > 2 else 'a_'
X, Y = np.meshgrid((np.arange(W) + .5) / K - XL, (np.arange(H) + .5) / K); X = X.astype(np.float32); Y = Y.astype(np.float32); rng = np.random.default_rng(7)
PT = np.random.default_rng(3).random(65536).astype(np.float32)
@njit(parallel=True, fastmath=True)
def _vn(x, y, P):
    o = np.empty_like(x)
    for j in prange(x.shape[0]):
        for i in range(x.shape[1]):
            a = x[j, i]; b = y[j, i]; xi = math.floor(a); yi = math.floor(b); f = a - xi; g = b - yi; f = f*f*f*(f*(f*6-15)+10); g = g*g*g*(g*(g*6-15)+10); xi = int(xi); yi = int(yi)
            h = lambda p, q: P[((p & 255) + ((q & 255) << 8)) & 65535]
            o[j, i] = (h(xi, yi)*(1-f)+h(xi+1, yi)*f)*(1-g) + (h(xi, yi+1)*(1-f)+h(xi+1, yi+1)*f)*g
    return o
def fbm(x, y, o=4):
    s = 0; a = .5; n = 0; x = x.astype(np.float32); y = y.astype(np.float32)
    for _ in range(o): s = s + a * _vn(x, y, PT); n += a; x = x * 2.03 + 17.1; y = y * 2.03 + 9.7; a *= .5
    return s / n
ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
hx = lambda h: np.array([int(h[i:i+2], 16) for i in (1, 3, 5)], np.float32) / 255
def ramp(S, t):
    p = [s[0] for s in S]; c = np.array([hx(s[1]) for s in S]); return np.stack([np.interp(t, p, c[:, i]) for i in range(3)], -1).astype(np.float32)
def notes(L, x=X, y=Y, pw=2.2): # colour notes placed by hand and blended into one another
    n = 0; d = 0
    for (a, b, r, h) in L: w = 1 / (((x - a) ** 2 + (y - b) ** 2) / r ** 2 + .08) ** pw; n = n + w[..., None] * hx(h); d = d + w
    return (n / d[..., None]).astype(np.float32)
mixc = lambda a, b, t: a + (b - a) * (t[..., None] if np.ndim(t) else t)
def spline(P, y): # a smooth curve through hand-placed points (monotone in y)
    P = np.array(P, float); ys, xs = P[:, 1], P[:, 0]; d = np.diff(xs) / np.diff(ys); m = np.concatenate([[d[0]], np.where(d[1:] * d[:-1] > 0, 2 * d[1:] * d[:-1] / (d[1:] + d[:-1] + 1e-9), 0), [d[-1]]]); i = np.clip(np.searchsorted(ys, y) - 1, 0, len(ys) - 2); h = ys[i+1] - ys[i]; t = np.clip((y - ys[i]) / h, -.2, 1.2)
    return ((2*t**3-3*t**2+1)*xs[i] + (t**3-2*t**2+t)*h*m[i] + (-2*t**3+3*t**2)*xs[i+1] + (t**3-t**2)*h*m[i+1]).astype(np.float32)
# ---- textured brush strokes
@njit(fastmath=True)
def _strokes(img, S, C, A, P):
    h, w = img.shape[:2]
    for k in range(S.shape[0]):
        cx, cy, an, ln, wd, cv, sd, dry = S[k]; ca = math.cos(an); sa = math.sin(an); e = ln + wd + abs(cv) * ln
        for j in range(max(0, int(cy - e)), min(h, int(cy + e) + 1)):
            for i in range(max(0, int(cx - e)), min(w, int(cx + e) + 1)):
                dx = i + .5 - cx; dy = j + .5 - cy; a = (dx * ca + dy * sa) / ln; 
                if a < -1 or a > 1: continue
                b = (-dx * sa + dy * ca) / wd - cv * (a * a - .4) * ln / wd
                if b < -1.2 or b > 1.2: continue
                u = (a + 1) * .5; pr = (min(1., (u / .10) ** .5) * (1 - max(0., (u - .45) / .55) ** 1.7 * .82)) if dry >= 0 else (math.sin(math.pi * u ** .8) ** 1.15 * (1 + .25 * (P[(int(u * 9 + sd) & 255) + ((int(sd) & 255) << 8)] - .5)))
                q = pr - abs(b); 
                if q <= 0: continue
                v = (b * 7 + sd) % 256; vi = int(v); f = v - vi; r = u * 2.2 + sd; ri = int(r); rf = r - ri
                n = (P[(vi & 255) + ((ri & 255) << 8)] * (1-f) + P[((vi+1) & 255) + ((ri & 255) << 8)] * f) * (1-rf) + (P[(vi & 255) + (((ri+1) & 255) << 8)] * (1-f) + P[((vi+1) & 255) + (((ri+1) & 255) << 8)] * f) * rf
                al = min(1., q * wd * .8); t = max(0., (u - .42) / .58); al *= min(1., max(0., (n - t * abs(dry)) * 5 + 1 - t * .3)); al *= A[k]; al = min(1., max(0., al))
                for c in range(3): img[j, i, c] += (C[k, c] * (1 + (n - .5) * .07) - img[j, i, c]) * al
def paint(tgt, ang, mask, sizes, base=.5, err=.03, curve=.12, dry=1.0, dens=1.0, ratio=(2.2, 4.2), jit=.12, alpha=.93):
    t = tgt.astype(np.float32); im = cv2.GaussianBlur(t, (0, 0), sizes[0] * K * base + .1).astype(np.float32)
    for wd in sizes: # broad strokes first, then finer ones only where the picture still needs them
        ref = cv2.GaussianBlur(t, (0, 0), wd * K * .28 + .1); st = max(1.5, wd * K * .62 / dens ** .5); gx, gy = np.meshgrid(np.arange(0, W, st), np.arange(0, H, st)); px = (gx + rng.uniform(-.5, .5, gx.shape) * st).ravel(); py = (gy + rng.uniform(-.5, .5, gy.shape) * st).ravel()
        i = np.clip(px.astype(int), 0, W-1); j = np.clip(py.astype(int), 0, H-1); e = np.abs(ref - im).sum(-1); e = cv2.blur(e, (int(st) * 2 + 1,) * 2); ok = (mask[j, i] > .02) & (e[j, i] > (err if wd != sizes[0] else -1)); px, py, i, j = px[ok], py[ok], i[ok], j[ok]; o = rng.permutation(len(px)); px, py, i, j = px[o], py[o], i[o], j[o]; n = len(px)
        S = np.stack([px, py, ang[j, i] + rng.normal(0, jit, n), wd * K * rng.uniform(*ratio, n) * .5, wd * K * rng.uniform(.35, .62, n), rng.normal(0, curve, n), rng.uniform(0, 200, n), rng.uniform(.3, 1, n) * dry], -1).astype(np.float64)
        _strokes(im, S, np.clip(ref[j, i] * (1 + rng.normal(0, .035, (n, 1))), 0, 1).astype(np.float32), np.full(n, alpha), PT)
    return np.clip(im, 0, 1)
# ---- smoke: a few large heads, crisp where the light finds them and lost where it does not
def union(heads, k, x, y):
    d = None
    for (a, b, r, *_) in heads: e = np.hypot(x - a, y - b) - r; d = e if d is None else (np.minimum(d, e) if k <= 0 else (lambda h: d * (1 - h) + e * h - k * h * (1 - h))(np.clip(.5 + .5 * (d - e) / k, 0, 1)))
    return d
def hook(p0, p1, p2, r0, r1, n=90): # a tapering curl, as a chain of circles along a curve
    L = []
    for i in range(n): t = i / (n - 1); a = (1-t)**2; b = 2*t*(1-t); c = t*t; L.append((p0[0]*a+p1[0]*b+p2[0]*c, p0[1]*a+p1[1]*b+p2[1]*c, r0 + (r1 - r0) * t ** .8))
    return L
def warp(amp, f, sd): return X + (fbm(X / f + sd, Y / f, 3) - .5) * amp * 2, Y + (fbm(X / f + sd + 40, Y / f + 9, 3) - .5) * amp * 2
def edge(d, lo=1.2, hi=16, f=150, sd=0, bias=.5): w = lo + (hi - lo) * ss(bias, bias + .22, fbm(X / f + sd, Y / f + sd, 2)); return ss(w, -w, d)
def lit(heads, x, y, lx, ly, fall=1.5, soft=.16): # the light over the heads, back to front: bright on each near edge, sinking into the one behind
    v = np.zeros_like(x); 
    for (a, b, r, *g) in heads: 
        g = g[0] if g else 1.; dx = (x - a) / r; dy = (y - b) / r; d = np.hypot(dx, dy); l = (dx * lx + dy * ly); t = np.clip(.5 + .5 * l, 0, 1) * g; al = ss(1.0, 1 - soft, d) * ss(-.5, .75, l * fall * .8); v = v + (t - v) * al
    return v
def layer(rgb, a): return np.dstack([np.clip(rgb, 0, 1), np.clip(a, 0, 1)])
def flow(f, sd, x=X, y=Y): return (fbm(x / f + sd, y / f + sd, 2) * 9).astype(np.float32)
L = {}
SX, SY = 604, 770
def sky():
    x, y = warp(90, 260, 3); c = notes([(120, 60, 300, '#0c0c11'), (560, 40, 240, '#0b0b10'), (60, 430, 220, '#17151c'), (400, 330, 170, '#1a1719'), (430, 560, 120, '#4b3733'), (300, 640, 160, '#2b2530'), (980, 760, 190, '#17131a'), (760, 830, 150, '#2a1f28'), (1000, 1000, 160, '#3b3040'), (130, 860, 220, '#322b3a'), (380, 900, 140, '#3a2f3a'), (60, 1300, 260, '#4a4152'), (380, 1200, 180, '#5c4552'), (1000, 1300, 200, '#5a4a5c'), (900, 1050, 130, '#4d3b48'), (540, 1700, 300, '#6a4450')], x, y, 1.6)
    c = c * (1 + (fbm(X / 230 + 5, Y / 170, 4) - .5)[..., None] * .7); far = [(170, 470, 130), (290, 560, 110), (90, 590, 150), (230, 690, 140)]; xx, yy = warp(46, 130, 8); d = union(far, 30, xx, yy); c = mixc(c, ramp([(0, '#1b1820'), (1, '#3b3340')], lit(far, xx, yy, .35, -.9)), edge(d, 6, 46, 140, 2, .35) * .8)
    c = paint(c, flow(330, 2), np.ones((H, W)), [170, 90], err=.035, dry=.4, alpha=.45); c = mixc(c, cv2.GaussianBlur(c, (0, 0), 26 * K), .65)
    
    for hd, wx, pal, sd, lx in [([(905, 985, 52), (1000, 930, 112), (1090, 985, 96), (930, 1085, 98), (1050, 1110, 150), (1090, 1260, 170), (1250, 1010, 130), (1380, 1090, 160), (1240, 1190, 180), (1400, 1290, 190)], 20, [(0, '#3c3242'), (.35, '#524656'), (.7, '#776a7a'), (1, '#9a8b98')], 21, -.45), ([(-10, 950, 120), (112, 905, 104), (232, 985, 76), (70, 1070, 150), (190, 1110, 120), (300, 1120, 62), (-10, 1260, 170), (170, 1270, 150), (-190, 1000, 150), (-320, 1090, 170), (-180, 1190, 170), (-330, 1310, 180)], 20, [(0, '#3a3244'), (.35, '#514858'), (.7, '#736a7c'), (1, '#8f8698')], 11, .35)]:
        x, y = warp(wx, 120, sd); d = union(hd, 26, x, y); v = .30 + .62 * ss(-150, 0, d) * ss(1330, 900, Y) + .30 * cv2.GaussianBlur((lit(hd, x, y, lx, -.88, soft=.5) - .5).astype(np.float32), (0, 0), 16 * K) + (fbm(X / 150 + sd, Y / 110, 3) - .5) * .34; col = ramp(pal, v); warm = ss(430, 150, np.hypot((X - SX) * .72, Y - 1080)); col = mixc(col, hx('#c4695a'), warm * .62); col = mixc(col, hx('#6a4a5c'), ss(1050, 1400, Y) * .5); a = edge(d, 1.3, 26, 130, sd, .48) * ss(1560, 1240, Y + (fbm(X / 90, Y / 90 + sd, 3) - .5) * 300); m = a > .01; col = mixc(col, paint(col, flow(200, sd), m, [110, 56], err=.03, dry=.3, alpha=.5), .5); c = mixc(c, col, a)
    return layer(c, np.ones((H, W)))
def mass():
    hd = [(1010, 130, 260), (735, 210, 170), (590, 150, 74), (900, 350, 235), (1090, 440, 190), (715, 370, 140), (560, 262, 48), (1280, 200, 280), (1330, 430, 210), (1450, 330, 230)]; x, y = warp(24, 120, 31); x = x + (fbm(X / 34, Y / 34 + 5, 2) - .5) * 10; d = union(hd, 12, x, y)
    cuts = [hook((1240, 760), (1220, 660), (1290, 600), 60, 3), hook((1370, 780), (1350, 690), (1420, 640), 56, 3), hook((1180, 700), (1190, 640), (1160, 612), 30, 3), hook((900, 700), (884, 570), (950, 512), 74, 3), hook((846, 660), (838, 590), (800, 548), 46, 3), hook((1010, 700), (984, 610), (1052, 540), 62, 3), hook((1092, 700), (1096, 600), (1058, 590), 30, 3), hook((960, 640), (956, 580), (930, 566), 30, 3), hook((790, -40), (740, 60), (868, 92), 74, 3), hook((690, -20), (668, 50), (706, 78), 40, 3), hook((470, 370), (560, 372), (606, 318), 60, 3)]
    for h in cuts: e = union(h, 0, x, y); k = 20; t = np.clip(.5 - .5 * (d + e) / k, 0, 1); d = d * (1 - t) - e * t + k * t * (1 - t)
    a = edge(d, 1.1, 10, 120, 6, .58); xx, yy = warp(60, 210, 13); c = notes([(570, 170, 90, '#d9626c'), (700, 160, 120, '#f0706a'), (690, 330, 120, '#fa7560'), (850, 350, 130, '#ff8150'), (900, 230, 120, '#ff7a5a'), (1040, 130, 160, '#b9506a'), (1080, 330, 130, '#c24c66'), (980, 500, 100, '#cf5a6c'), (880, 20, 160, '#a84a62'), (790, 440, 120, '#ff9a66'), (1090, 520, 90, '#a5445c'), (640, 420, 80, '#ff8e6c')], xx, yy, 1.7)
    v = lit([(1010, 130, 260), (735, 210, 178), (900, 350, 235), (720, 380, 150), (840, 470, 140)], x, y, -.55, .55); c = c * (1 + ((v - .5) * .16 + (fbm(X / 170 + 3, Y / 130, 2) - .5) * .20)[..., None]); c = mixc(c, paint(c, flow(260, 4), a > .01, [150, 80], err=.03, dry=.3, alpha=.5), .5); return layer(c, a)
def column():
    hd = [(888, 590, 66), (850, 512, 88), (748, 534, 78), (800, 612, 98), (694, 636, 66), (742, 686, 62), (664, 706, 54), (596, 722, 36), (618, 762, 34)]; x, y = warp(15, 74, 51); x = x + (fbm(X / 26, Y / 26, 2) - .5) * 9; d = union(hd, 16, x, y)
    a = edge(d, 1.0, 9, 80, 9, .58) * ss(796, 764, Y); xx, yy = warp(34, 90, 23); c = notes([(742, 500, 80, '#fff0c4'), (700, 590, 70, '#fff0be'), (800, 540, 80, '#ffeac0'), (870, 510, 60, '#ffdca8'), (905, 600, 60, '#ffb79a'), (840, 670, 60, '#fb8a80'), (750, 690, 50, '#ff9f86'), (680, 700, 44, '#ffd98a'), (640, 760, 40, '#ffb070'), (560, 716, 60, '#ffe4a4'), (480, 690, 40, '#e9c08a'), (780, 610, 70, '#ffecc4')], xx, yy, 1.8)
    v = lit(hd, x, y, -.62, -.62); c = c * (1 + ((v - .55) * .24 + (fbm(X / 60 + 3, Y / 60, 3) - .5) * .22)[..., None]); c = mixc(c, paint(c, flow(120, 14), a > .01, [60, 30], err=.03, dry=.3, alpha=.5), .5); return layer(c, a)
def spill():
    ch = hook((592, 752), (524, 776), (478, 826), 30, 26) + hook((478, 826), (456, 862), (424, 878), 26, 17) + hook((424, 878), (376, 908), (346, 886), 17, 7) + hook((346, 886), (326, 868), (346, 856), 7, 3); x, y = warp(11, 52, 61); x = x + (fbm(X / 20, Y / 20, 2) - .5) * 8; d = union(ch, 0, x, y); a = edge(d, 1.2, 16, 60, 3, .5) * ss(300, 480, X) * .95; c = notes([(570, 780, 50, '#ffe9a0'), (510, 820, 50, '#f6d39c'), (450, 880, 44, '#b99c86'), (380, 890, 40, '#8b7c7c')], *warp(20, 60, 5), 2); c = c * (1 + (np.clip(-(d) / 24, 0, 1) * -.18 + (fbm(X / 34, Y / 34, 3) - .5) * .3)[..., None]); return layer(c, a)
def mount():
    j = lambda f, a, sd: (fbm(Y / f, Y * 0 + sd, 3) - .5) * a
    Lf = spline([(566, SY), (540, 826), (486, 896), (428, 946), (362, 974), (330, 1050), (276, 1170), (204, 1290), (100, 1402), (-50, 1500), (-220, 1600), (-400, 1720), (-700, 2000)], Y) + (j(60, 26, 3) + j(15, 9, 5)) * ss(SY, SY + 90, Y)
    Rt = spline([(634, SY), (680, 846), (748, 930), (820, 1000), (884, 1024), (936, 1034), (976, 1104), (1040, 1194), (1130, 1290), (1260, 1400), (1460, 1560), (1900, 2000)], Y) + (j(60, 26, 13) + j(15, 9, 15)) * ss(SY, SY + 90, Y)
    d = np.maximum(np.maximum(Lf - X, X - Rt), SY + 5 + (fbm(X / 11, X * 0 + 2, 2) - .5) * 34 - Y); a = ss(1.2, -1.2, d)
    # the fall lines: they fan from above the summit, every mark on the slope follows them
    def fan(cx, cy, pw): fx, fy = X - cx, np.maximum(40, Y - cy); return np.arctan2(np.ones_like(fx), pw * fx / fy), fx / (fy / 300) ** pw / 300 * 1.2 + .15 * (fbm(X / 150, Y / 150 + 3, 2) - .5), np.hypot(fx, fy)
    A1, B1, R1 = fan(SX + 190, SY - 90, 1.12); A2, B2, R2 = fan(SX - 170, SY - 90, 1.10) # the slope breaks at the ridge: marks fall away to either side of it
    def tongues(B, R): st = lambda f, l, sd: fbm(B * f + sd, R / l + sd * .37, 2) - .5; return st(6, 230, 3) * 1.0 + st(15, 170, 11) * .6 + st(34, 110, 29) * .3
    Rg = spline([(600, SY - 40), (606, SY), (616, 850), (640, 930), (690, 1010), (750, 1085), (820, 1165), (900, 1250), (990, 1330), (1100, 1420), (1300, 1600)], Y); w = np.maximum(30, (np.hypot(X - SX, Y - SY + 60) - 40) * .22); k1 = tongues(B1, R1); k2 = tongues(B2, R2); q = (X - Rg) / w + k2 * 1.9; right = (q > 0) | (X - Rg > 40); right = right & ~((Y > 1180) & (X < 712 - .45 * (Y - 1180))); lick = np.where(right, k2, k1); ang = np.where(right, A2, A1); r = np.hypot(X - SX, Y - SY + 60) # the ridge: fire on its left, night on its right
    apex = (712, 1180); m1 = (Y - apex[1]) / 330; lo = apex[0] - 10 - 170 * np.clip(m1, 0, 2) ** 1.0; hi = apex[0] + 20 + 330 * np.clip(m1, 0, 2) ** .92; an3 = np.where(X < 735 + .30 * (Y - 1180), 2.28, .80); cr = X * np.sin(an3) - Y * np.cos(an3); al3 = X * np.cos(an3) + Y * np.sin(an3); lk3 = (fbm(cr / 34 + 3, al3 / 230, 2) - .5) * 1.1 + (fbm(cr / 15 + 9, al3 / 150, 2) - .5) * .6; md = np.minimum((X - lo), (hi - X)) / 80 + lk3 * 1.9; tri = ss(-.02, .10, md) * ss(-.05, .06, m1 + lk3 * .16); ang = np.where(tri > .3, an3, ang) # the dark buttress in the middle of the slope
    xx, yy = X + lick * 120 * np.cos(ang) * 0 + (fbm(B1 * 5 + 3, R1 / 260, 2) - .5) * 130, Y + (fbm(B1 * 5 + 9, R1 / 260, 2) - .5) * 90; T = .5 + lick * .5
    c = notes([(575, 800, 40, '#ffb23a'), (530, 880, 62, '#ffd02c'), (470, 950, 60, '#ffb424'), (585, 960, 60, '#ff921c'), (400, 1010, 50, '#ff7a1c'), (540, 1070, 90, '#ff831a'), (440, 1090, 60, '#ff6418'), (345, 1090, 60, '#ff4416'), (560, 1200, 100, '#ff701c'), (420, 1230, 90, '#ff5a16'), (290, 1220, 70, '#fb3216'), (640, 1130, 60, '#ff5a18'), (520, 1340, 110, '#ff4814'), (330, 1350, 110, '#ff3c16'), (170, 1350, 90, '#ee2a1a'), (440, 1480, 130, '#f8461e'), (180, 1480, 150, '#e93424'), (-40, 1540, 150, '#d02a28'), (620, 1420, 90, '#e8421f')], xx, yy, 1.9)
    sweep = np.clip((fbm(B1 * 7 + 5, R1 / 420 + 2, 2) - .50) * 4.5, 0, 1) * ss(900, 1040, Y) * ss(640, 480, X); c = mixc(c, hx('#f42a16'), sweep * .55); sweep = np.clip((fbm(B1 * 8 + 15, R1 / 460 + 7, 2) - .52) * 4.5, 0, 1) * ss(860, 960, Y); c = mixc(c, hx('#ff8a28'), sweep * .5)
    x2, y2 = X + (fbm(B2 * 6 + 3, R2 / 240, 2) - .5) * 120, Y + (fbm(B2 * 6 + 9, R2 / 240, 2) - .5) * 90
    cn = notes([(622, 800, 34, '#7a1a18'), (640, 880, 50, '#5a1016'), (690, 900, 40, '#a81c18'), (660, 960, 40, '#6a1216'), (730, 960, 50, '#c42418'), (700, 1030, 46, '#2c1016'), (790, 1020, 50, '#6a1618'), (770, 1100, 44, '#3a1218'), (860, 1060, 56, '#1c1218'), (930, 1070, 60, '#13131b'), (990, 1160, 60, '#15131c'), (850, 1140, 54, '#d01e18'), (920, 1200, 60, '#ff2a16'), (820, 1200, 50, '#ff4a18'), (1010, 1270, 70, '#e0201a'), (900, 1290, 70, '#e42c1c'), (1100, 1340, 80, '#8a1a22'), (1000, 1400, 100, '#7a1c26'), (1150, 1480, 120, '#5a1a28')], x2, y2, 2.0)
    sweep = np.clip((fbm(B2 * 9 + 5, R2 / 380 + 2, 2) - .54) * 10, 0, 1); c2 = mixc(cn, hx('#ff3a18'), sweep * .7 * ss(1100, 860, X + (Y - 1000) * .1) * ss(900, 1000, Y)); sweep = np.clip((fbm(B2 * 9 + 25, R2 / 380 + 12, 2) - .55) * 10, 0, 1); c2 = mixc(c2, hx('#1c0f16'), sweep * .75 * ss(1330, 1180, Y)); c = mixc(c, c2, ss(-.06, .12, q))
    ct = notes([(720, 1200, 50, '#3c1a18'), (800, 1260, 60, '#421e18'), (690, 1300, 60, '#2a1820'), (850, 1340, 70, '#241620'), (760, 1370, 60, '#3a1c22'), (640, 1390, 60, '#5a2c30'), (720, 1470, 80, '#7a3438'), (860, 1460, 80, '#2a1a26'), (600, 1500, 80, '#8e3c3c'), (960, 1500, 100, '#33202e')], xx, yy, 2); sweep = np.clip((fbm(cr / 46 + 35, al3 / 260 + 4, 2) - .54) * 9, 0, 1); ct = mixc(ct, hx('#b8443a'), sweep * .7 * ss(1230, 1330, Y)); c = mixc(c, ct, tri)
    hz = ss(1330, 1700, Y + (fbm(X / 150, Y / 110, 3) - .5) * 130); c = mixc(c, notes([(0, 1600, 200, '#c8484a'), (300, 1620, 200, '#d0605e'), (620, 1600, 160, '#8f4a58'), (950, 1600, 200, '#6d4152')]), hz * .74)
    def marks(): # single, deliberate strokes: cuts of red, slabs of bare rock, licks of molten yellow
        nonlocal c
        Z = []; rg = np.random.default_rng(12)
        def add(n, x0, x1, y0, y1, w0, w1, r0, r1, cols, cond, al=.92, lean=0.):
            k = 0; t = 0
            while k < n and t < n * 60:
                t += 1; x = rg.uniform(x0, x1); y = rg.uniform(y0, y1); i = ix(x); j = int(np.clip(y * K, 0, H-1))
                if a[j, i] < .5 or not cond(q[j, i], tri[j, i], T[j, i]): continue
                sc = .55 + .75 * (y - SY) / 800; w = rg.uniform(w0, w1) * sc; Z.append(((PX(x), y * K, ang[j, i] + rg.normal(lean, .10), w * K * rg.uniform(r0, r1), w * K, rg.normal(0, .10), rg.uniform(0, 200), -rg.uniform(.1, .6)), hx(cols[rg.integers(len(cols))]), al)); k += 1
        F_ = lambda q, t, T: q < -.4 and t < .3
        add(12, 0, 520, 1010, 1480, 12, 26, 6, 10, ['#ea2418', '#f22c16', '#d8201a'], lambda q, t, T: F_(q, t, T) and T < .60, .85)
        add(14, 200, 660, 980, 1460, 10, 24, 6, 11, ['#ff8a26', '#ff7a1e', '#ffa03c'], lambda q, t, T: F_(q, t, T) and T > .50, .7)
        add(30, 430, 612, 830, 1010, 4, 11, 5, 9, ['#ffd84e', '#ffe67a', '#ffc53a', '#ffb52c'], F_, .9)
        add(10, 420, 612, 860, 1060, 4, 8, 4, 7, ['#d8301a', '#c92a1a', '#b8241a'], F_, .9)
        add(13, 60, 640, 1080, 1480, 4, 10, 3, 5.5, ['#6a1218', '#a01c1a', '#c0221a'], F_, .9)
        add(46, 620, 1080, 830, 1400, 4, 12, 6, 12, ['#ff4a18', '#f2331a', '#ff6a22', '#d8261a'], lambda q, t, T: q > .3 and t < .3, .92)
        add(34, 640, 1000, 830, 1300, 5, 15, 5, 9, ['#1c0f16', '#3a121c', '#6a161c'], lambda q, t, T: q > .1 and t < .3, .92)
        add(20, 560, 1060, 1300, 1540, 5, 15, 5, 10, ['#d23a2c', '#a82c2a', '#f0502c', '#ff6a30'], lambda q, t, T: t > .4, .85)
        add(14, 560, 1060, 1230, 1560, 12, 30, 3.5, 7, ['#22151e', '#3a222c', '#1a1018', '#4c2c36'], lambda q, t, T: t > .5, .5)
        S = np.array([z[0] for z in Z], np.float64); im = c.astype(np.float32).copy(); _strokes(im, S, np.array([z[1] for z in Z], np.float32), np.array([z[2] for z in Z], np.float64), PT); hz2 = ss(1380, 1640, Y); c = mixc(im, c, hz2 * .8)
    c = paint(c, ang.astype(np.float32), a > .01, [130, 70, 32], err=.09, dry=.6, ratio=(3.2, 6.0), curve=.07, jit=.09, alpha=.75); u0 = c; c = mixc(c, cv2.GaussianBlur(c, (0, 0), 15 * K), .5)
    marks()
    glow = np.exp(-(((X - 580) / 56) ** 2 + ((Y - 784) / 44) ** 2)); c = 1 - (1 - c) * (1 - glow[..., None] * hx('#ffb050') * .7) # the lip
    def river(P, w): 
        nonlocal c
        p = np.array(P, float); q2 = []; 
        for i in range(len(p) - 1):
            for t in np.linspace(0, 1, 7, endpoint=False): q2.append(p[i] * (1 - t) + p[i+1] * t + rng.normal(0, 1.7, 2))
        q2 = np.array(q2 + [p[-1]]) + np.array([XL, 0]); m = np.zeros((H, W), np.float32); n = len(q2)
        for i in range(n - 1): cv2.line(m, tuple(int(v * K * 16) for v in q2[i]), tuple(int(v * K * 16) for v in q2[i+1]), 1., max(1, round(w * K * (1 - .72 * i / n) * (1 + .3 * math.sin(i * 1.7)))), cv2.LINE_AA, 4)
        g = cv2.GaussianBlur(m, (0, 0), 7 * K); c = 1 - (1 - c) * (1 - np.clip(g * 1.5, 0, 1)[..., None] * hx('#ff6a1c')); g = cv2.GaussianBlur(m, (0, 0), 1.6 * K + .2); c = mixc(c, hx('#ffb648'), np.clip(g * 1.2, 0, 1)); c = mixc(c, hx('#fff1b8'), np.clip(m, 0, 1) * .95)
    river([(612, 776), (632, 812), (628, 856), (610, 890), (622, 932), (654, 968), (668, 1010), (704, 1052), (722, 1100), (764, 1140), (790, 1186)], 6.4); river([(622, 932), (596, 962), (600, 992), (566, 1018), (552, 1060), (520, 1084)], 3.6); river([(668, 1010), (650, 1046), (664, 1090)], 3); river([(630, 790), (664, 826), (672, 866), (700, 896)], 3.2); river([(764, 1140), (812, 1158), (846, 1200)], 2.6)
    return layer(c, a)
def mist():
    c0 = np.zeros((H, W, 3), np.float32); A = np.zeros((H, W), np.float32)
    for hd, sd, pal, k, lx in [([(470, 1500, 52), (396, 1528, 74), (300, 1580, 70), (200, 1622, 62), (530, 1590, 70), (420, 1640, 110)], 71, [(0, '#c05a5c'), (.5, '#cc7470'), (1, '#dc9288')], .62, .5), ([(1050, 1420, 92), (950, 1500, 96), (1090, 1530, 120), (850, 1590, 90), (980, 1630, 120), (740, 1680, 100), (1220, 1440, 120), (1360, 1500, 130), (1250, 1610, 150), (1420, 1650, 140)], 81, [(0, '#54404f'), (.4, '#7d5a66'), (.75, '#b88484'), (1, '#e0a898')], .97, -.75), ([(60, 1720, 110), (300, 1730, 100), (520, 1740, 110), (-120, 1690, 120), (-290, 1680, 120)], 91, [(0, '#8a4650'), (1, '#b8686a')], .6, 0)]:
        x, y = warp(16, 96, sd); d = union(hd, 30, x, y); v = .22 + .66 * ss(-120, 0, d) + .4 * cv2.GaussianBlur((lit(hd, x, y, lx, -.75, soft=.5) - .5).astype(np.float32), (0, 0), 14 * K) + (fbm(X / 110 + sd, Y / 80, 3) - .5) * .4; a = edge(d, 1.3, 34, 110, sd, .44) * k; col = ramp(pal, v); col = mixc(col, paint(col, flow(150, sd), a > .01, [80, 40], err=.03, dry=.3, alpha=.5), .5); a2 = a + A * (1 - a); c0 = (col * a[..., None] + c0 * (A * (1 - a))[..., None]) / np.maximum(a2, 1e-4)[..., None]; A = a2
    return layer(c0, A)
def front():
    c0 = np.zeros((H, W, 3), np.float32); A = np.zeros((H, W), np.float32)
    def ridge(P, sd, pal, amp):
        nonlocal c0, A
        px = np.array(P, float); yy = np.interp(X, px[:, 0], px[:, 1]) + (fbm(X / 70, X * 0 + sd, 3) - .5) * 2 * amp + (fbm(X / 13, X * 0 + sd, 2) - .5) * amp * .5; dd = Y - yy; a = ss(-1.2, 1.2, dd); gr = np.gradient(cv2.GaussianBlur(yy.astype(np.float32), (0, 0), 22 * K), axis=1) * 1; sl = np.sign(gr); an = np.where(sl < 0, 2.15, 1.0); f = fbm((X * np.sin(an) - Y * np.cos(an)) / 46 + sd, (X * np.cos(an) + Y * np.sin(an)) / 190, 3); t = np.clip((f - .36) * 2.6, 0, 1) * ss(330, 0, dd) + .10 * ss(26, 0, dd)
        col = paint(ramp(pal, t), an.astype(np.float32), a > .01, [60, 28, 12], err=.02, ratio=(3, 6), dry=1.1, jit=.12); a2 = a + A * (1 - a); c0 = (col * a[..., None] + c0 * (A * (1 - a))[..., None]) / np.maximum(a2, 1e-4)[..., None]; A = a2; return yy[0]
    def ink(m, col='#07060a'): nonlocal c0, A; a2 = m + A * (1 - m); c0 = (hx(col) * m[..., None] + c0 * (A * (1 - m))[..., None]) / np.maximum(a2, 1e-4)[..., None]; A = a2
    def tree(x, y, h, lean, pads): # a wind-shaped pine: a bent trunk and a few flat, ragged clouds of needles
        m = np.zeros((H, W), np.uint8); P = lambda a, b: (int(PX(a) * 16), int(b * K * 16)); D = lambda a, b: (int(a * K * 16), int(b * K * 16)); pt = []
        for i in range(9): t = i / 8; pt.append((x + lean * h * (.10 * t + .30 * t * t) + math.sin(t * 5 + x) * h * .03, y - h * t))
        for i in range(8): cv2.line(m, P(*pt[i]), P(*pt[i+1]), 255, max(1, round(h * .075 * (1 - i / 9) * K)), cv2.LINE_AA, 4)
        for u in np.linspace(.38, 1.0, pads):
            i = min(7, int(u * 8)); bx, by = pt[i]; w = h * (.40 - .20 * u) * rng.uniform(.8, 1.15); ox = lean * w * .45 + rng.uniform(-.12, .12) * h
            for _ in range(26): a = rng.uniform(-1, 1); cv2.ellipse(m, P(bx + ox + a * w, by - rng.uniform(-.02, .05) * h - (1 - a * a) * h * .035), D(rng.uniform(.08, .17) * w + 1.5, rng.uniform(.016, .036) * h + .8), rng.uniform(-22, 22), 0, 360, 255, -1, cv2.LINE_AA, 4)
            cv2.line(m, P(bx, by + h * .03), P(bx + ox, by), 255, max(1, round(h * .02 * K)), cv2.LINE_AA, 4)
        ink(m.astype(np.float32) / 255)
    def grass(Yf, x0, x1, n, hh):
        m = np.zeros((H, W), np.uint8)
        for _ in range(n):
            x = rng.uniform(x0, x1); y = Yf[ix(x)] + 6; h = rng.uniform(.35, 1) * hh; l = rng.uniform(.1, .7); p = [(x - 2.4, y), (x + l * h * .35 - .6, y - h * .6), (x + l * h, y - h), (x + l * h * .35 + 2, y - h * .55), (x + 2.6, y)]; cv2.fillPoly(m, [np.array([(int(PX(a) * 16), int(b * K * 16)) for a, b in p])], 255, cv2.LINE_AA, 4)
        ink(m.astype(np.float32) / 255)
    Y1 = ridge([(-360, 1560), (-200, 1590), (-20, 1660), (90, 1720), (230, 1800), (420, 1850), (700, 1840), (830, 1740), (930, 1640), (1010, 1570), (1100, 1530), (1230, 1500), (1440, 1560)], 3, [(0, '#0e0c13'), (.45, '#1d1a28'), (.8, '#2d2940'), (1, '#3b3650')], 16)
    for x, h, l in [(1180, 84, -.7), (1300, 66, -.8), (-240, 70, .7), (872, 74, -.8), (912, 92, -.6), (838, 48, -.9), (120, 84, .7), (78, 62, .8)]: tree(x, Y1[ix(x)] + 6, h, l, 4)
    grass(Y1, 960, 1060, 26, 34)
    Y2 = ridge([(-360, 1770), (-190, 1740), (-20, 1800), (110, 1830), (260, 1880), (400, 1846), (480, 1760), (548, 1700), (590, 1730), (650, 1790), (760, 1850), (900, 1880), (1100, 1850), (1240, 1800), (1440, 1840)], 9, [(0, '#08070b'), (.5, '#14111b'), (.8, '#211d2e'), (1, '#2f2a42')], 13)
    for x, h, l in [(212, 130, .5), (262, 96, .7), (-120, 110, .6), (-210, 80, .7), (1190, 100, -.6), (1290, 76, -.7), (668, 78, .8), (706, 58, .9), (956, 90, -.6), (1010, 66, -.8)]: tree(x, Y2[ix(x)] + 8, h, l, 5)
    grass(Y2, 20, 170, 40, 40); grass(Y2, 330, 400, 34, 54); grass(Y2, 760, 880, 50, 52); grass(Y2, 0, 1080, 70, 16)
    c0 = mixc(c0, hx('#060508'), ss(1840, 2080, Y))
    m = np.zeros((H, W), np.float32)
    for P, w in [([(418, 1880), (452, 1898), (488, 1894), (520, 1916), (566, 1922), (604, 1944), (640, 1948)], 4.4), ([(566, 1922), (536, 1946), (492, 1956), (440, 1972), (396, 1974)], 3.2), ([(100, 1950), (170, 1962), (236, 1958)], 2), ([(810, 1960), (880, 1950), (930, 1964)], 2)]:
        n = len(P); 
        for i in range(n - 1): cv2.line(m, (int(PX(P[i][0]) * 16), int(P[i][1] * K * 16)), (int(PX(P[i+1][0]) * 16), int(P[i+1][1] * K * 16)), .4 if w < 3 else 1., max(1, round(w * K * (1 - .8 * abs(i / (n - 1) - .45)))), cv2.LINE_AA, 4)
    g = cv2.GaussianBlur(m, (0, 0), 12 * K); c0 = 1 - (1 - c0) * (1 - np.clip(g * 1.6, 0, 1)[..., None] * hx('#ff2a14')); g = cv2.GaussianBlur(m, (0, 0), 1.8 * K + .2); c0 = mixc(c0, hx('#ff4a1a'), np.clip(g * 1.3, 0, 1)); c0 = mixc(c0, hx('#ffb050'), np.clip(cv2.GaussianBlur(m, (0, 0), .7 * K + .1), 0, 1) * .8)
    return layer(c0, A)
ORDER = ['back', 'mass', 'column', 'mount', 'spill', 'mist', 'front']; F = dict(back=sky, mass=mass, column=column, mount=mount, spill=spill, mist=mist, front=front)
if __name__ == '__main__' and len(sys.argv) > 4: k = sys.argv[3]; rng = np.random.default_rng(len(k) * 17); np.save(OUT + k + '.npy', F[k]().astype(np.float16)); sys.exit()
if __name__ == '__main__':
    import time; T0 = time.time(); acc = np.zeros((H, W, 3), np.float32); only = sys.argv[3].split(',') if len(sys.argv) > 3 else ORDER; gl = ss(1, 0, np.hypot((X - 640) / 520, (Y - 780) / 560)) ** 2 * .34
    for k in ORDER:
        if k in only and only != ['none']: rng = np.random.default_rng(len(k) * 17); l = F[k](); np.save(OUT + k + '.npy', l.astype(np.float16)); cv2.imwrite(OUT + k + '.png', (np.dstack([l[..., 2], l[..., 1], l[..., 0], l[..., 3]]) * 255 + .5).astype(np.uint8))
        else: l = np.load(OUT + k + '.npy').astype(np.float32)
        acc = acc + (l[..., :3] - acc) * l[..., 3:4]
        if k == 'back':
            acc = 1 - (1 - acc) * (1 - gl[..., None] * hx('#d8553a')); m_ = cv2.GaussianBlur((np.load(OUT + 'mount.npy')[..., 3] ).astype(np.float32), (0, 0), 34 * K); acc = 1 - (1 - acc) * (1 - (m_ * ss(1700, 1300, Y) * ss(780, 980, Y) * .62)[..., None] * hx('#f0503a')); np.save(OUT + 'night.npy', acc.astype(np.float16)) # firelight on the night around the summit
    cv2.imwrite('o_wide.png', (np.clip(acc, 0, 1)[..., ::-1] * 255 + .5).astype(np.uint8)); x0 = round(XL * K); cv2.imwrite('o_all.png', (np.clip(acc[:, x0:x0 + round(1080 * K)], 0, 1)[..., ::-1] * 255 + .5).astype(np.uint8)); print('%.1fs' % (time.time() - T0))
