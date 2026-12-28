"""The burst as one sheet of grey pictures: python3 fireatlas.py b.npz -> fire.webp, fire.json. Three pictures a moment (its own light, the horizon's light on it, how much it covers), each framed as closely as the burst allows, and how it moves on to the next"""
import numpy as np, cv2, json, os, sys
from PIL import Image
q = np.load(sys.argv[1]); o = q['o']; T = q['t']; top = float(q['top']); N, _, H, W = o.shape; TW, TH = 232, 256; FW, FH = 58, 64; G = 2; KE, KL = 16., 1.; ppu = W / 2.
win = []; w0 = .62
for f in range(N):
    k = o[f, 2]; ys, xs = np.where(k > .03); hw = max(abs(xs - W / 2 + .5).max() / ppu, .2); hh = (H - ys.min()) / ppu; w0 = max(w0, min(2., 2 * hw * 1.05), hh * 1.05 * TW / TH); w0 = min(w0, 2.6 * TW / TH); win.append(w0)
def crop(im, w):   # the window: w wide about the middle, standing on the ground
    h = w * TH / TW; M = np.array([[w * ppu / TW, 0, W / 2 - w * ppu / 2], [0, h * ppu / TH, H - h * ppu]]); s = max(1, w * ppu / TW); im = cv2.GaussianBlur(im, (0, 0), .5 * s) if s > 1.15 else im
    M[:, 2] += .5 * np.array([M[0, 0], M[1, 1]]) - .5; return cv2.warpAffine(im, M, (TW, TH), flags=cv2.INTER_LINEAR | cv2.WARP_INVERSE_MAP, borderMode=cv2.BORDER_CONSTANT, borderValue=0)
def flow(a, b):
    A = [np.clip((np.sqrt(np.maximum(q[0], 0) / KE) * .45 + np.sqrt(np.maximum(q[1], 0) / KL) * .30 + q[2] * .35) * 255, 0, 255).astype('u1') for q in (a, b)]; f = cv2.DISOpticalFlow_create(cv2.DISOPTICAL_FLOW_PRESET_MEDIUM); f.setFinestScale(0); v = f.calc(A[0], A[1], None)
    w = np.clip(cv2.GaussianBlur(np.maximum(a[2], b[2]), (0, 0), 4)[..., None] * 3, 0, 1); return cv2.GaussianBlur(v * w, (0, 0), 4) / (cv2.GaussianBlur(w, (0, 0), 4)[..., None] + .05) / np.array([TW, TH])
big, small, mx = [], [], []; FM = .16
for f in range(N):
    c = [crop(o[f, i].astype('f4'), win[f]) for i in range(3)]; big += [np.clip(c[0] / KE, 0, 1) ** (1 / 3), np.sqrt(np.clip(c[1] / KL, 0, 1)), c[2]]
    g = min(f + 1, N - 1); n = [crop(o[g, i].astype('f4'), win[f]) for i in range(3)]; v = flow(c, n); mx.append(abs(v).max())   # (the next moment, seen through this one's window)
    small += [np.clip(cv2.resize(v[..., i].astype('f4'), (FW, FH), interpolation=cv2.INTER_AREA) / FM * .5 + 128 / 255, 0, 1) for i in range(2)]
C = 12 if N * 3 > 72 else 9; R = -(-len(big) // C); sw, sh = C * (TW + G), R * (TH + G); fc = sw // (FW + G); fr = -(-len(small) // fc); y3 = sh + fr * (FH + G); z = np.load('last.npz'); l = z['o']; LH, LW = l.shape[-2:]; LN = sw // (LW + G); lr = -(-2 * len(l) // LN); im = np.zeros((y3 + lr * (LH + G), sw), 'f4'); im[sh:y3] = 128 / 255   # (under them: the last strike, light and cover)
def put(x, y, q):
    h, w = q.shape; im[y:y + h, x:x + w] = q; im[y + h:y + h + G, x:x + w] = q[-1]; im[y:y + h, x + w:x + w + G] = q[:, -1:]
for i, q in enumerate(big): put((i % C) * (TW + G), (i // C) * (TH + G), q)
for i, q in enumerate(small): put((i % fc) * (FW + G), sh + (i // fc) * (FH + G), q)
for i in range(2 * len(l)): put((i % LN) * (LW + G), y3 + (i // LN) * (LH + G), np.clip(l[i // 2, 0] / KE, 0, 1) ** (1 / 3) if i % 2 == 0 else l[i // 2, 1])
I = Image.fromarray((np.clip(im, 0, 1) * 255 + .5).astype('u1')); I.save('fire.png'); I.convert('RGB').save('fire.webp', quality=74, method=6); print(I.size, 'flow', max(mx), 'kB', os.path.getsize('fire.webp') // 1024, 'win', np.round(win, 2))
json.dump(dict(size=I.size, W=TW, H=TH, G=G, C=C, sh=sh, FW=FW, FH=FH, fc=fc, N=N, T=[round(float(v), 3) for v in T], win=[round(float(v), 3) for v in win], KE=KE, KL=KL, FM=FM, last=dict(y=y3, n=LN, W=LW, H=LH, T=[round(float(v), 2) for v in z['t']], h=[round(float(v) / 560 * .72 / .60, 4) for v in z['h']])), open('fire.json', 'w'))
