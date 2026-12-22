# The small pictures of the eight weather events that have no share card, painted for 30 points: python3 tools/evcards/thumbs.py, then python3 tools/evcards/embed.py
import numpy as np, os
from PIL import Image, ImageDraw, ImageFilter
O = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'thumb'); os.makedirs(O, exist_ok=True); N = 96; M = N * 6; y, x = np.mgrid[0:M, 0:M] / M
A = lambda *c: np.array(c, float); cl = lambda v: np.clip(v, 0, 1); ss = lambda a, b, v: (lambda q: q * q * (3 - 2 * q))(cl((v - a) / (b - a)))
def sky(*st): p = [s[0] for s in st]; return np.stack([np.interp(y, p, [s[1][i] for s in st]) for i in range(3)], -1)
def mix(im, c, k): return im + (c - im) * cl(k)[..., None]
def puffs(L, soft=.012): # a cloud: how solid, and how lit from above
    d = np.max([1 - np.hypot(x - a, (y - b) * 1.12) / r for a, b, r in L], 0); top = np.max([np.where(np.hypot(x - a, (y - b) * 1.12) < r, (b - y) / r, -1) for a, b, r in L], 0); return ss(0, soft / .1, d), cl(.5 + .5 * top)
def lines(P, w, a=1., blur=0): # (x0, y0, x1, y1): streaks that taper away behind
    im = Image.new('L', (M, M)); g = ImageDraw.Draw(im)
    for x0, y0, x1, y1 in P:
        for i in range(40): u = i / 39; r = w * M * (.12 + .88 * u); X = (x0 + (x1 - x0) * u) * M; Y = (y0 + (y1 - y0) * u) * M; g.ellipse([X - r, Y - r, X + r, Y + r], fill=int(255 * a * (.15 + .85 * u)))
    return np.asarray(im.filter(ImageFilter.GaussianBlur(blur * M)) if blur else im, float) / 255
def fog():
    im = sky((0, A(.66, .73, .81)), (.7, A(.92, .935, .945))); d = np.hypot(x - .68, y - .27); im = mix(im, A(1, .99, .95), cl((.105 - d) / .01) * .9 + .35 * np.exp(-(d / .2) ** 2)); rng = np.random.default_rng(5); xs = np.arange(M) / M
    for L in range(5):
        u = L / 4; b = .40 + .135 * L; g = lambda q: b + .05 * np.sin(q * 5 + L * 2.1) + .028 * np.sin(q * 11 + L * 4.); h = g(xs); n = int(24 - 13 * u)
        for i in range(n): cx = (i + rng.uniform(-.35, .35)) / (n - 1); th = (.05 + .13 * u) * rng.uniform(.6, 1.15); w = th * .30; q = cl(1 - np.abs(xs - cx) / w); h = np.where(q > 0, np.minimum(h, g(cx) - th * cl(q + .10 * np.sin(q * 22) * (q < .95)) + .01), h)
        c = A(.66, .73, .80) * (1 - u) + A(.13, .21, .27) * u; G = g(xs)[None, :]; im = im * (1 - (m := cl((y - h[None, :]) * M / 2.5)[..., None])) + mix(np.broadcast_to(c, im.shape), A(.90, .925, .945), ss(-.05, .24, y - G) * (.9 - .4 * u)) * m
    return im
def heat():
    im = sky((0, A(.99, .52, .20)), (.35, A(1., .70, .32)), (.62, A(1., .86, .52))); d = np.hypot(x - .5 + .0022 * np.sin(y * 80), y - .40); im = mix(im, A(1, .97, .84), cl((.17 - d) / .008) + .6 * np.exp(-(d / .26) ** 2)); xs = np.arange(M) / M
    for L, (b, a, f, p, lit, sh) in enumerate([(.60, .035, 3.2, .3, A(.98, .66, .34), A(.86, .48, .24)), (.70, .075, 2.6, 2.2, A(.97, .58, .26), A(.74, .34, .17)), (.86, .09, 2.1, 4.4, A(.90, .46, .20), A(.52, .20, .12))]):
        h = (b - a * (1 - np.abs(np.sin(xs * f + p)) ** 1.3))[None, :]; k = cl(np.sin(x * f + p + 1.1 + (y - h) * 3.4) * 9)[..., None]; rp = (.018 * np.sin((y + .04 * np.sin(x * 14)) * 150 * (1.4 - L * .3)))[..., None]; im = im * (1 - (m := cl((y - h) * M / 2)[..., None])) + (sh + (lit - sh) * k + rp) * m
    return im
def cloudtop(im, dark, light, L): k, l = puffs(L); return im * (1 - k[..., None]) + (dark + (light - dark) * l[..., None]) * k[..., None]
DECK = [(.05, .10, .26), (.30, .17, .24), (.56, .12, .27), (.82, .16, .25), (1.0, .06, .26), (.42, .0, .3), (.7, .0, .3)]
def rain():
    im = sky((0, A(.26, .34, .47)), (.5, A(.38, .49, .63)), (1, A(.55, .68, .80))); r = np.random.default_rng(3); P = [(a + .085, b - .26, a, b) for a, b in [(.10, .66), (.28, .86), (.33, .56), (.50, .74), (.56, .97), (.70, .60), (.78, .84), (.94, .72), (.06, .96)]]; im = mix(im, A(.86, .94, 1.), lines([(a + .05, b - .16, a, b) for a, b in r.uniform(0, 1.1, (26, 2)) * A(1, 1) + A(0, .1)], .004, .5)); im = mix(im, A(.93, .98, 1.), lines(P, .0145)); return cloudtop(im, A(.24, .30, .42), A(.66, .73, .84), DECK)
def hail():
    im = sky((0, A(.16, .26, .40)), (.5, A(.25, .42, .56)), (1, A(.42, .64, .74)))
    for a, b, r in [(.18, .56, .055), (.44, .78, .075), (.70, .54, .05), (.84, .82, .07), (.14, .90, .06), (.62, .97, .045)]: im = mix(im, A(.80, .93, 1.), lines([(a + .04, b - .30, a, b)], r * .75, .42)); d = np.hypot(x - a, y - b) / r; l = cl(.55 - .6 * ((x - a) + (y - b)) / r); im = im * (1 - (m := cl((1 - d) * r * M / 2)[..., None])) + (A(.62, .77, .88) + (A(1, 1, 1) - A(.62, .77, .88)) * l[..., None]) * m
    return cloudtop(im, A(.15, .22, .34), A(.52, .64, .76), DECK)
def snow():
    im = sky((0, A(.45, .60, .82)), (.6, A(.72, .83, .95)), (1, A(.93, .96, 1.))); r = np.random.default_rng(8)
    for a, b, q, k in [*[(*r.uniform(0, 1, 2), .011, .7) for _ in range(22)], *[(*r.uniform(0, .9, 2), .021, .9) for _ in range(9)]]: im = mix(im, A(1, 1, 1), k * ss(q * 1.35, q * .6, np.hypot(x - a, y - b)))
    f = Image.new('L', (M, M)); g = ImageDraw.Draw(f); c, R = M * .5, M * .30
    for i in range(6):
        t = np.pi / 3 * i + np.pi / 6; v = lambda s, o=0.: (c + np.cos(t + o) * R * s, c * .92 + np.sin(t + o) * R * s); g.line([v(0), v(1)], fill=255, width=int(M * .040))
        for s in (.45, .72):
            for o in (.62, -.62): e = v(s); L = R * (.36 if s < .6 else .26); g.line([e, (e[0] + np.cos(t + o) * L, e[1] + np.sin(t + o) * L)], fill=255, width=int(M * .034))
        g.ellipse([v(1)[0] - M * .02, v(1)[1] - M * .02, v(1)[0] + M * .02, v(1)[1] + M * .02], fill=255)
    m = np.asarray(f, float) / 255; sh = np.asarray(f.filter(ImageFilter.GaussianBlur(M * .03)), float) / 255; im = mix(im, A(.24, .42, .70), .45 * sh); im = mix(im, A(1, 1, 1), m); hl = .86 + .05 * np.sin(x * 4 + 1); return mix(im, A(1, 1, 1), cl((y - hl) * M / 2))
def wind():
    im = sky((0, A(.24, .52, .86)), (1, A(.60, .80, .97))); k, l = puffs([(.74, .20, .13), (.86, .24, .15), (.98, .20, .16), (.62, .25, .09)]); im = im * (1 - k[..., None]) + (A(.80, .89, .98) + (A(1, 1, 1) - A(.80, .89, .98)) * l[..., None]) * k[..., None]
    f = Image.new('L', (M, M)); g = ImageDraw.Draw(f)
    for y0, x0, x1, r, w in [(.46, -.05, .66, .105, .040), (.62, .10, .80, .10, .034), (.78, -.05, .50, .075, .030)]: # a gust that curls over at its end
        up = -1 if y0 < .6 else 1; P = [(x0 + (x1 - x0) * i / 40, y0 + .018 * np.sin(i / 40 * 6)) for i in range(41)]; yy = P[-1][1]; P += [(x1 + r * np.sin(a), yy + up * r * (1 - np.cos(a))) for a in np.linspace(0, 4.3, 50)]
        for i, (a, b) in enumerate(P): q = w * M * .5 * min(1, .15 + i / 26); g.ellipse([a * M - q, b * M - q, a * M + q, b * M + q], fill=255)
    m = np.asarray(f, float) / 255; im = mix(im, A(.10, .30, .62), .30 * np.asarray(f.filter(ImageFilter.GaussianBlur(M * .018)), float) / 255); return mix(im, A(1, 1, 1), m)
def sun():
    im = sky((0, A(.16, .46, .90)), (1, A(.52, .78, .98))); d = np.hypot(x - .5, y - .5); a = np.arctan2(y - .5, x - .5); im = mix(im, A(1, .95, .74), .75 * np.exp(-(d / .30) ** 2)); ray = cl(np.cos(a * 6) * 4 + .2) * ss(.245, .27, d) * ss(.47, .40, d); w = np.abs(((a / (np.pi / 6) + .5) % 1) - .5) * (np.pi / 6) * d; im = mix(im, A(1, .97, .82), cl((.026 - w) * M / 2.5) * ss(.262, .272, d) * ss(.415, .40, d)); return mix(im, A(1, .985, .88), cl((.205 - d) * M / 2))
def alien():
    im = sky((0, A(.05, .07, .16)), (.6, A(.12, .12, .24)), (1, A(.20, .16, .26))); r = np.random.default_rng(4)
    for a, b in r.uniform(0, 1, (26, 2)): im = mix(im, A(1, 1, 1), .8 * ss(.008, .003, np.hypot(x - a, y - b)))
    b = cl((y - .42) / .58); im = mix(im, A(.62, 1., .80), ss(.06 + .30 * b, .02 + .26 * b, np.abs(x - .5)) * (y > .42) * (.85 - .55 * b)); D = ((x - .5) / .17) ** 2 + ((y - .325) / .15) ** 2; im = mix(im, A(.55, .86, .95), cl((1 - D) * 14) * (y < .37)); im = mix(im, A(1, 1, 1), .8 * ss(.05, .0, np.hypot(x - .44, y - .25)))
    E = ((x - .5) / .39) ** 2 + ((y - .40) / .105) ** 2; lit = cl(.62 - (y - .40) / .12); im = im * (1 - (m := cl((1 - E) * 16)[..., None])) + (A(.30, .33, .42) + (A(.86, .90, .97) - A(.30, .33, .42)) * lit[..., None]) * m
    for a in (.24, .37, .5, .63, .76): im = mix(im, A(1, .86, .42), ss(.026, .017, np.hypot(x - a, y - (.425 + .035 * (1 - ((a - .5) / .3) ** 2)))))
    return im
if __name__ == '__main__':
    for f in (fog, wind, rain, hail, sun, snow, heat, alien): Image.fromarray(np.uint8(cl(f()) * 255 + .5)).resize((N, N), Image.LANCZOS).save(os.path.join(O, f.__name__ + '.webp'), quality=84, method=6)
