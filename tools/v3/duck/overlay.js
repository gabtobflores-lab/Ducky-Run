(a) => { /* the ducks: rubber ducks swimming on the lake, clean and simple: a mother leading three ducklings across, a pair far off going the other
   way, one close by. Each bobs and rocks on the swell, with a soft reflection wobbling beneath it, a meniscus of light at the waterline, a faint
   wake opening behind it and rings spreading round it. The duck itself is drawn once, in detail (glossy yellow vinyl, an orange bill, a bright eye) */
  if (a <= .004 && a !== -1) return; // (-1: only build the duck, while the menu is up)
  const Wc = cv.width, Hc = cv.height, z = 1 + .04 * camZ(), HZ = .6;
  // draws the rubber duck in the reference's own coordinates (559x548 frame), body above the water and the submerged part faint below
  // draws the rubber duck in the reference's own coordinates (559x548 frame), body above the water and the submerged part faint below
  const drawDuck = (G, under, rs = 2) => { // rs: how finely it is drawn (2: the game's sprite; the share card asks for more)
    const W2 = Math.round(559 * rs), H2 = Math.round(548 * rs), mk = () => { const c = document.createElement('canvas'); c.width = W2; c.height = H2; const x = c.getContext('2d'); x.scale(rs, rs); return [c, x]; };
    const [D, g] = mk();
    const Y = 'rgb(246,221,131)', SHC = 'rgb(222,178,104)', REAR = 'rgb(238,211,121)', LIP = 'rgb(250,231,158)', LINE = 'rgba(172,120,58,.95)';
    const BP = [[120, 150], [160, 156], [200, 155], [240, 153], [280, 155], [310, 160], [380, 196], [440, 238], [452, 262], [456, 285], [455, 303], [449, 321], [438, 341], [410, 359], [362, 369], [310, 367], [258, 362], [202, 352], [160, 339], [128, 321], [109, 300], [99, 280], [93, 260], [91, 240], [92, 220], [95, 200], [101, 180], [108, 163]]; // the silhouette, traced from the reference
    const body = (c, dx = 0, dy = 0) => { const n = BP.length; c.beginPath(); c.moveTo(BP[0][0] + dx, BP[0][1] + dy);
      for (let i = 0; i < n; i++) { const p0 = BP[(i - 1 + n) % n], p1 = BP[i], p2 = BP[(i + 1) % n], p3 = BP[(i + 2) % n];
        c.bezierCurveTo(p1[0] + (p2[0] - p0[0]) / 6 + dx, p1[1] + (p2[1] - p0[1]) / 6 + dy, p2[0] - (p3[0] - p1[0]) / 6 + dx, p2[1] - (p3[1] - p1[1]) / 6 + dy, p2[0] + dx, p2[1] + dy); } c.closePath(); };
    const HX = 392, HY = 152, HR = 93, head = (c, r = HR, dx = 0, dy = 0) => { c.beginPath(); c.arc(HX + dx, HY + dy, r, 0, 7); };
    const soft = (paint, px) => { // paints a shape on its own layer, its edges softened by about px (a few offset copies), so shadow edges are defined but not jagged
      const [L, c] = mk(); paint(c); const [L2, c2] = mk(); c2.setTransform(1, 0, 0, 1, 0, 0); const n = 8;
      for (let k = 0; k < n; k++) { const a = k / n * 6.283; c2.globalAlpha = 1 / (k + 1); c2.drawImage(L, Math.cos(a) * px * rs, Math.sin(a) * px * rs); }
      return L2; };
    // the body: flat
    g.fillStyle = Y; body(g); g.fill();
    g.save(); body(g); g.clip();
    g.drawImage(soft(c => { c.fillStyle = REAR; body(c); c.fill(); c.globalCompositeOperation = 'destination-out'; body(c, 14, 4); c.fill(); }, 3), 0, 0, 559, 548); // a thin shade along the rear edge
    g.drawImage(soft(c => { const sg = c.createLinearGradient(0, 228, 0, 292); sg.addColorStop(0, 'rgb(214,166,96)'); sg.addColorStop(1, 'rgb(226,186,110)'); c.fillStyle = sg; // the crescent under the head: the head's own shadow, so it tapers to nothing where the head meets the back
        c.save(); c.beginPath(); c.arc(HX + 14, HY + 30, HR + 4, 0, 7); c.clip(); c.beginPath(); c.moveTo(280, 150); c.lineTo(300, 214); c.bezierCurveTo(330, 258, 380, 283, 420, 289); c.bezierCurveTo(440, 291, 452, 289, 466, 285); c.lineTo(480, 150); c.closePath(); c.fill(); c.restore(); }, 1.2), 0, 0, 559, 548);
    g.strokeStyle = LIP; g.lineWidth = 3; g.lineCap = 'round'; g.globalAlpha = .9; g.beginPath(); g.moveTo(340, 262); g.bezierCurveTo(370, 280, 400, 290, 424, 292); g.bezierCurveTo(440, 293, 450, 292, 458, 290); g.stroke(); g.globalAlpha = 1; // a thin lighter lip just below it
    // the wing, traced from the reference: a top arc with a light highlight under it, the main stroke curving down the left, short feather branches off it
    g.lineCap = 'round'; g.lineJoin = 'round';
    const taper = (pts, w0, w1, col) => { g.strokeStyle = col; for (let i = 0; i < pts.length - 1; i++) { const f = i / (pts.length - 2 || 1); g.lineWidth = w0 + (w1 - w0) * f; g.beginPath(); g.moveTo(pts[i][0], pts[i][1]); g.lineTo(pts[i + 1][0], pts[i + 1][1]); g.stroke(); } };
    const qpts = (a, c, b, n = 14) => Array.from({ length: n + 1 }, (_, i) => { const t = i / n, u = 1 - t; return [u * u * a[0] + 2 * u * t * c[0] + t * t * b[0], u * u * a[1] + 2 * u * t * c[1] + t * t * b[1]]; });
    const SL = 'rgba(222,182,104,.85)';
    taper(qpts([226, 241], [186, 236], [154, 250]), 1.5, 3.6, SL);   // the top arc, thin at its right end
    taper(qpts([154, 250], [158, 300], [194, 345]), 3.6, 1.2, SL);   // the main stroke down the left
    taper(qpts([166, 290], [178, 296], [192, 302], 6), 2.6, .8, SL); // feathers branching off it
    taper(qpts([178, 318], [188, 326], [200, 333], 6), 2.4, .8, SL);
    taper(qpts([212, 309], [222, 311], [232, 312], 6), 2, .6, 'rgba(222,182,104,.55)');
    taper(qpts([158, 254], [174, 246], [190, 245], 8), 2.6, .8, 'rgba(255,250,226,.95)'); // the light along the inside of the top arc
    g.restore();
    g.save(); g.beginPath(); g.rect(0, 0, 559, 326); g.clip(); g.strokeStyle = LINE; g.lineWidth = 2.2; body(g); g.stroke(); g.restore(); // the line art, fading out where the body meets the water
    for (let k = 0; k < 4; k++) { g.save(); g.beginPath(); g.rect(0, 326 + k * 8, 559, 8); g.clip(); g.strokeStyle = `rgba(172,120,58,${.7 - k * .17})`; g.lineWidth = 2.2; body(g); g.stroke(); g.restore(); }
    // the head: flat, a thin shaded band round its lower right, the far eye just showing
    g.fillStyle = Y; head(g); g.fill();
    g.save(); head(g); g.clip();
    g.drawImage(soft(c => { const hg = c.createLinearGradient(HX + 40, HY - 60, HX + 60, HY + 90); hg.addColorStop(0, 'rgb(234,194,114)'); hg.addColorStop(1, 'rgb(220,166,100)'); c.fillStyle = hg; c.beginPath(); c.arc(HX, HY, HR, -.7, 2.4); c.arc(HX - 13, HY - 16, HR, 2.4, -.7, true); c.closePath(); c.fill(); }, 3)   /* one smooth band, deepest toward the bill */, 0, 0, 559, 548);
    g.fillStyle = '#3e302a'; g.beginPath(); g.ellipse(494, 144, 9, 15, 0, 0, 7); g.fill();
    g.restore();
    g.strokeStyle = LINE; g.lineWidth = 2.2; g.beginPath(); g.arc(HX, HY, HR, Math.PI * .74, Math.PI * 2.23); g.stroke();
    // the bill: flat coral, a darker lower edge, a slightly lighter top
    const bill = (c) => { c.beginPath(); c.moveTo(383, 236); c.bezierCurveTo(408, 214, 440, 197, 470, 192); c.bezierCurveTo(492, 189, 506, 200, 508, 212); c.bezierCurveTo(500, 232, 480, 244, 455, 248); c.bezierCurveTo(430, 251, 405, 248, 383, 236); c.closePath(); };
    g.fillStyle = '#dc8b5e'; bill(g); g.fill();
    g.save(); bill(g); g.clip(); g.fillStyle = '#c4714f'; g.beginPath(); g.moveTo(380, 240); g.bezierCurveTo(430, 243, 474, 236, 512, 214); g.lineTo(512, 260); g.lineTo(380, 260); g.closePath(); g.fill();
    g.fillStyle = 'rgba(238,168,122,.6)'; g.beginPath(); g.moveTo(420, 214); g.bezierCurveTo(440, 202, 465, 196, 490, 197); g.bezierCurveTo(470, 205, 446, 211, 420, 214); g.fill(); g.restore();
    g.strokeStyle = 'rgba(150,78,54,.85)'; g.lineWidth = 1.8; bill(g); g.stroke();
    // the eye: dark brown, deepest at the top, one clean catchlight
    { const eg = g.createLinearGradient(0, 166, 0, 208); eg.addColorStop(0, '#1f1714'); eg.addColorStop(1, '#4e3a2e'); g.fillStyle = eg; g.beginPath(); g.ellipse(363, 187, 16.5, 21.5, 0, 0, 7); g.fill(); }
    g.fillStyle = '#ffffff'; g.beginPath(); g.ellipse(356, 179, 5.5, 7, -.2, 0, 7); g.fill();
    const drop = (x, y, r) => { g.fillStyle = 'rgba(255,255,255,.95)'; g.beginPath(); g.ellipse(x, y, r * .8, r, 0, 0, 7); g.fill(); g.strokeStyle = 'rgba(184,150,96,.7)'; g.lineWidth = 1; g.stroke(); };
    drop(325, 118, 3.2); drop(146, 213, 3); drop(258, 328, 2.6); drop(425, 312, 3); drop(484, 244, 3.2); drop(140, 254, 2);
    // composite: the hull under the water (soft, dark), a faint glow round the outside, the duck, and a touch of softness over it all
    if (under) { const c2 = document.createElement('canvas'); c2.width = 70; c2.height = 69; const x2 = c2.getContext('2d'); x2.scale(70 / 559, 69 / 548); x2.fillStyle = under; body(x2, 0, 24); x2.fill(); G.save(); G.globalAlpha = .8; G.imageSmoothingEnabled = true; G.drawImage(c2, 0, 0, 559, 548); G.restore(); }
    { const s = document.createElement('canvas'); s.width = 32; s.height = 31; const x = s.getContext('2d'); x.scale(32 / 559, 31 / 548); x.fillStyle = 'rgb(255,248,214)'; body(x); x.fill(); head(x, 98); x.fill();
      G.save(); G.imageSmoothingEnabled = true; G.globalAlpha = .14; G.drawImage(s, -20, -22, 599, 590); G.restore(); }
    G.drawImage(D, 0, 0, 559, 548);
    { const sm = document.createElement('canvas'); sm.width = 373; sm.height = 365; sm.getContext('2d').drawImage(D, 0, 0, 373, 365); G.save(); G.globalAlpha = .35; G.drawImage(sm, 0, 0, 559, 548); G.restore(); } };
  /* the rubber duck, after the reference: traced from it and drawn in its own frame (559 x 548), cropped to the duck and rendered once at 2x */
  window.__duckDraw = drawDuck; // (the Rubber Ducks share card draws the duck large)
  const DK = sprite('duck13', 870, 720, g => { g.scale(2, 2); g.translate(-80, -50); drawDuck(g, 'rgb(18,56,76)'); });
  if (a === -1) return;
  const A = a * clamp01(skyE * 1.15); if (A <= .004) return;
  const DS = (px, py, w, dir, al) => { const h = w * 360 / 435, wl = h * 302 / 360; ctx.save(); ctx.translate(px, py); ctx.scale(dir, 1); ctx.globalAlpha = al;
    ctx.drawImage(DK, -w * .444, -wl, w, h); ctx.restore(); }; // the waterline at py, the body centred on px
  /* how they move. Each has a course across the lake as a smooth function of the event's own time (so nothing ever jumps): a base speed with gentle
     surges as it paddles (integrated, so the speed eases up and down, never steps) and a slow meander nearer and farther. Followers trace their
     leader's own course a few seconds behind it, the lag breathing (they fall back, then catch up) and drifting a little to either side of its line. */
  const EW = WX.duck, T = wx.kind === 'duck' ? (wx.phase === 'warn' ? wx.t : wx.phase === 'on' ? EW.warn + wx.t : EW.warn + EW.dur + wx.t) : t % 30;
  const S = Math.sin, C = Math.cos, fq = y => (y - HZ) / (1 - HZ), pf = y => .3 + .24 * fq(y); // pf: how much a distance across the water shrinks into the screen at that depth
  const course = (x0, v, dir, y0, s1, s2, m1, m2) => T => [x0 + dir * v * (T - s1[0] / s1[1] * C(s1[1] * T + s1[2]) - s2[0] / s2[1] * C(s2[1] * T + s2[2])), y0 + m1[0] * S(m1[1] * T + m1[2]) + m2[0] * S(m2[1] * T + m2[2])];
  const follow = (lead, lag, la, lw, lp, off, oa, ow, op) => T => { const T2 = T - lag - la * S(lw * T + lp), p = lead(T2), q = lead(T2 - .1), P = pf(p[1]), dx = (p[0] - q[0]) * Wc, dz = (p[1] - q[1]) * Hc / P, l = Math.hypot(dx, dz) || 1, o = (off + oa * S(ow * T + op)) * Wc;
    return [p[0] - dz / l * o / Wc, p[1] + dx / l * o * P / Hc]; };
  const MO = course(.06, .03, 1, .735, [.14, 1.9, 0], [.08, .73, 1.3], [.006, .19, .5], [.003, .47, 2]), FP = course(.72, .0115, -1, .667, [.18, .8, 1], [.1, 2.1, 0], [.003, .21, 1], [.0015, .6, 0]);
  const DD = [[MO, 1, 1, .03, .735], [follow(MO, 3.5, .22, .55, 0, 0, .03, .31, 1), .52, 1, .03, .735], [follow(MO, 6.1, .25, .43, 2, .008, .028, .27, 3.5), .5, 1, .03, .735], [follow(MO, 8.8, .28, .5, 4, -.008, .034, .23, 5), .54, 1, .03, .735],
    [FP, .66, -1, .0115, .667], [follow(FP, 6.2, 1.4, .17, 1, .05, .02, .13, 2), .62, -1, .0115, .667],
    [course(.2, .03, 1, .885, [.3, 1.25, 0], [.1, 2.9, 1], [.015, .068, 1.57], [.002, .41, 1]), 1.15, 1, .03, .89]]; // [course, size, facing, base speed, lane]: a mother and three ducklings, a far pair, one close by
  const at = (c, s, T) => { const p = c(T), q = c(T - .1), f = fq(p[1]), P = .3 + .24 * f, dx = (p[0] - q[0]) * Wc * 10, dz = (p[1] - q[1]) * Hc * 10 / P, v = Math.hypot(dx, dz) || 1e-3; // where a duck is at a moment, which way it heads (across the water) and how fast
    return { x: p[0] * Wc - scPar * Wc * .03 * (.4 + .8 * f), y: p[1] * Hc, hx: dx / v, hz: dz / v, v, P, w: Wc * (.05 + .2 * f) * s }; };
  const L = DD.map(([c, s, dir, v0, y0], i) => { const e = at(c, s, T), w0 = Wc * (.05 + .2 * fq(y0)) * s, vm = v0 * Wc, tm = Math.min(16, Math.max(3, 2.6 * w0 / vm)); return Object.assign(e, { i, c, s, dir, vm, tm, dt: tm / 12 }); }).sort((p, q) => p.y - q.y);
  ctx.save(); ctx.setTransform(z, 0, 0, z, Wc * .5 * (1 - z), Hc * .62 * (1 - z));
  const LP = window.__duckLily2 || (window.__duckLily2 = (() => { // a lily pad, drawn once in the ducks' cel style: seen low across the water, a clean two-tone green (lit near side, shaded far side), a bright rim, its notch and a few veins
    const c = document.createElement('canvas'); c.width = 320; c.height = 150; const g = c.getContext('2d'), cx = 160, cy = 72;
    const pad = (k) => { g.beginPath(); g.moveTo(cx, cy); g.ellipse(cx, cy, 150 * k, 60 * k, 0, -1.3, 4.6); g.closePath(); };
    g.save(); g.translate(0, 6); g.fillStyle = 'rgba(10,50,60,.22)'; pad(1); g.fill(); g.restore(); // its shadow on the water, just below
    pad(1); g.fillStyle = '#5ea85a'; g.fill();
    g.save(); pad(1); g.clip(); g.fillStyle = '#3f8650'; g.beginPath(); g.ellipse(cx + 30, cy - 34, 170, 46, 0, 0, 6.3); g.fill(); g.restore(); // the far side in shade: a clean cel edge
    g.save(); pad(1); g.clip(); g.fillStyle = '#86c873'; g.beginPath(); g.ellipse(cx - 40, cy + 40, 120, 30, 0, 0, 6.3); g.fill(); g.restore(); // a lit patch on the near side
    g.lineWidth = 4; g.strokeStyle = '#a9e08f'; g.beginPath(); g.ellipse(cx, cy, 148, 58, 0, .15, 2.9); g.stroke(); // the near rim catching the light
    g.strokeStyle = 'rgba(35,85,50,.45)'; g.lineWidth = 2.2; for (let k = 0; k < 7; k++) { const an = -1.0 + k * .62; g.beginPath(); g.moveTo(cx, cy); g.lineTo(cx + Math.cos(an) * 125, cy + Math.sin(an) * 50); g.stroke(); } // veins
    g.fillStyle = 'rgba(255,255,255,.55)'; for (const [x, y, r] of [[118, 88, 5], [205, 92, 3.5], [150, 98, 2.5]]) { g.beginPath(); g.ellipse(x, y, r, r * .6, 0, 0, 6.3); g.fill(); } // drops of water shining on it
    return c; })());
  const LF = window.__duckLotus || (window.__duckLotus = (() => { const c = document.createElement('canvas'); c.width = 160; c.height = 120; const g = c.getContext('2d'), cx = 80, cy = 82;
    const petal = (an, len, wd, c0, c1) => { g.save(); g.translate(cx, cy); g.rotate(an); const gr = g.createLinearGradient(0, 0, 0, -len); gr.addColorStop(0, c0); gr.addColorStop(1, c1); g.fillStyle = gr;
      g.beginPath(); g.moveTo(0, 0); g.quadraticCurveTo(wd, -len * .55, 0, -len); g.quadraticCurveTo(-wd, -len * .55, 0, 0); g.fill(); g.restore(); };
    for (const an of [-1.25, 1.25, -.85, .85]) petal(an, 56, 20, '#f6c3d4', '#fff3f7'); for (const an of [-.5, .5, -.2, .2, 0]) petal(an, 62, 18, '#f3a8c2', '#fff6f9');
    g.fillStyle = '#ffd45a'; g.beginPath(); g.ellipse(cx, cy - 10, 11, 6, 0, 0, 6.3); g.fill(); return c; })());
  const hs1 = n => { const v = Math.sin(n * 127.1 + 311.7) * 43758.5453; return v - Math.floor(v); };
  /* the water first, for every duck: its reflection and shadow, rings from its paddling, the wake (each crest left where the duck was, spreading out
     to either side as the duck moves on, so the V trails the duck's real path, curving where it curved, long and strong when it hurries, short and
     faint when it coasts), foam at its stern and the bow wave at its front */
  for (const d of L) { const { x, y, w, P, dir } = d, g0 = Math.min(1.5, d.v / d.vm);
    ctx.lineCap = 'round'; for (let k = 0; k < 4; k++) { const ry = y + w * P * (.1 + .17 * k), hw = w * (.3 - .055 * k) * (1 + .06 * S(t * 1.6 + k * 2.1 + d.i)), cx = x + dir * w * (.08 - .03 * k) + w * .025 * S(t * 1.1 + k * 1.7 + d.i); // its reflection, as an anime lake paints one: a few flat strokes of the duck's yellow under it, shorter and fainter deeper down, shimmering as the water moves
      ctx.globalAlpha = A * (.58 - .12 * k); ctx.strokeStyle = 'rgb(255,234,156)'; ctx.lineWidth = Math.max(1, w * (.034 - .005 * k)); ctx.beginPath(); ctx.moveTo(cx - hw, ry); ctx.lineTo(cx + hw, ry); ctx.stroke(); }
    ctx.globalAlpha = A * .16; ctx.drawImage(softBlob('20,50,70'), x - w * .5, y - w * .04, w * 1.0, w * .2); // its shadow on the water
    ctx.lineCap = 'round'; ctx.strokeStyle = 'rgba(248,253,255,1)';
    for (let k = Math.floor((T + d.i * .53) / 1.7), n = 0; n < 2; k--, n++) { const tk = k * 1.7 - d.i * .53, tau = T - tk, q = tau / 3.4; if (q >= 1) break; const e = at(d.c, d.s, tk), g = Math.min(1.5, e.v / d.vm), r = w * (.34 + .6 * q); // rings, stronger when it is slow
      ctx.globalAlpha = A * .2 * Math.pow(1 - q, 1.5) * Math.min(1, tau / .4) * clamp01(1.3 - g) * (.4 + .6 * fq(e.y / Hc)); ctx.lineWidth = Math.max(.7, w * .009); for (let j = 0; j < 3; j++) { const a0 = j * 2.094 + hs1(k * 3 + j + d.i * 7) * 1.2; ctx.beginPath(); ctx.ellipse(e.x + dir * w * .08, e.y, r, r * P, 0, a0, a0 + 1.25 + .5 * q); ctx.stroke(); } }
    const k1 = Math.floor(T / d.dt), arm = [[], []], tr = [];
    for (let k = k1; k > k1 - 13; k--) { const tk = k * d.dt, tau = T - tk, q = tau / d.tm; if (q >= 1) break; const e = at(d.c, d.s, tk), g = Math.min(1.5, e.v / d.vm), sx = e.x - e.hx * w * .22, sy = e.y - e.hz * w * .22 * P;
      const fade = Math.min(1, tau / (d.dt * 1.6)) * Math.pow(1 - q, 1.3) * (.35 + .65 * Math.min(1, g)), o = w * .13 + .354 * e.v * tau;
      for (const sd of [0, 1]) { const sg = sd ? 1 : -1; arm[sd].push([sx - e.hz * sg * o, sy + e.hx * sg * o * P, fade, e.hx, e.hz, q, g]); }
      if (k % 2 === 0 && q > .12) tr.push([sx, sy, e.hx, e.hz, o, fade]); }
    const sx0 = x - d.hx * w * .22, sy0 = y - d.hz * w * .22 * P;
    for (const sd of [0, 1]) { const sg = sd ? 1 : -1, pts = arm[sd]; let px = sx0 - d.hz * sg * w * .13, py = sy0 + d.hx * sg * w * .13 * P; // the arm itself: a fine line through its crests, fading out
      ctx.lineWidth = Math.max(.7, w * .008); for (const p of pts) { ctx.globalAlpha = A * .5 * p[2]; ctx.beginPath(); ctx.moveTo(px, py); ctx.lineTo(p[0], p[1]); ctx.stroke(); px = p[0]; py = p[1]; }
      for (const [ax, ay, fade, hx, hz, q, g] of pts) { if (fade < .02) continue; // each crest: a short tapered crescent angled back off the arm, its trough a darker line under it
        const cx0 = -hx * .6 - hz * sg * .8, cz0 = -hz * .6 + hx * sg * .8, cx = cx0, cy = cz0 * P, cl = Math.hypot(cx, cy), ux = cx / cl, uy = cy / cl, len = w * (.07 + .13 * q) * (.7 + .3 * Math.min(1, g)), th = Math.max(.8, w * (.025 - .012 * q)) * (.8 + .2 * Math.min(1, g));
        const x0 = ax - ux * len * .45, y0 = ay - uy * len * .45, x1 = ax + ux * len * .55, y1 = ay + uy * len * .55, mx = ax + hx * len * .3, my = ay + hz * len * .3 * P;
        ctx.globalAlpha = A * .5 * fade; ctx.strokeStyle = 'rgba(22,70,118,.55)'; ctx.lineWidth = th * 1.15; ctx.beginPath(); ctx.moveTo(x0, y0 + th * .9); ctx.quadraticCurveTo(mx, my + th * .9, x1, y1 + th * .9); ctx.stroke();
        ctx.globalAlpha = A * .95 * fade; ctx.strokeStyle = 'rgba(248,253,255,1)'; ctx.lineWidth = th; ctx.beginPath(); ctx.moveTo(x0, y0); ctx.quadraticCurveTo(mx, my, x1, y1); ctx.stroke();
        ctx.lineWidth = th * .45; ctx.globalAlpha = A * .75 * fade; ctx.beginPath(); ctx.moveTo(x0 - ux * len * .25, y0 - uy * len * .25); ctx.lineTo(x0, y0); ctx.stroke(); } }
    ctx.strokeStyle = 'rgba(248,253,255,1)'; ctx.lineWidth = Math.max(.8, w * .011);
    for (const [sx, sy, hx, hz, o, fade] of tr) { const lx = sx + hz * o * .72, ly = sy - hx * o * .72 * P, rx = sx - hz * o * .72, ry = sy + hx * o * .72 * P; // transverse waves across the V, their middles lagging behind
      ctx.globalAlpha = A * .42 * fade; ctx.beginPath(); ctx.moveTo(lx, ly); ctx.quadraticCurveTo(sx - hx * o * .5, sy - hz * o * .5 * P, rx, ry); ctx.stroke(); }
    ctx.fillStyle = 'rgba(250,254,255,1)';
    for (let k = Math.floor(T / .1), n = 0; n < 10; k--, n++) { const tau = T - k * .1, q = tau / .95; if (q >= 1) break; const e = at(d.c, d.s, k * .1), g = Math.min(1.3, e.v / d.vm), h1 = hs1(k + d.i * 91), h2 = hs1(k * 1.7 + d.i * 13), // foam at the stern, left behind as it goes, breaking up
        lo = (h1 - .5) * w * .2 * (1 + q), fx = e.x - e.hx * w * (.2 + .05 * h2) - e.hz * lo, fy = e.y - e.hz * w * .2 * P + e.hx * lo * P, r0 = w * (.018 + .02 * h2) * (1 - q * .5) * (.5 + .5 * g);
      ctx.globalAlpha = A * .85 * Math.pow(1 - q, 1.2) * Math.min(1, g); ctx.beginPath(); ctx.ellipse(fx, fy, r0, r0 * .45, 0, 0, 7); ctx.fill(); }
    ctx.globalCompositeOperation = 'screen'; const bx = x + dir * w * .34, gb = Math.min(1.3, g0); // the bow wave: a bright crescent pushed up at its front, bigger as it pushes harder
    ctx.globalAlpha = A * .8 * Math.min(1, .3 + .7 * gb); ctx.strokeStyle = 'rgba(240,255,252,.95)'; ctx.lineWidth = Math.max(1.2, w * .02 * (.6 + .4 * gb));
    ctx.beginPath(); ctx.ellipse(bx - dir * w * .04, y, w * .1 * (.7 + .3 * gb), w * .1 * (.7 + .3 * gb) * P * 1.5, 0, dir > 0 ? -1.3 : Math.PI - 1.3, dir > 0 ? 1.3 : Math.PI + 1.3); ctx.stroke();
    ctx.globalAlpha = A * .35 * gb; ctx.lineWidth = Math.max(1, w * .011); ctx.beginPath(); ctx.ellipse(bx + dir * w * .04, y, w * .18, w * .18 * P * 1.5, 0, dir > 0 ? -1.1 : Math.PI - 1.1, dir > 0 ? 1.1 : Math.PI + 1.1); ctx.stroke(); // and a softer ripple ahead of it
    ctx.globalCompositeOperation = 'source-over'; }
  /* then what floats, nearest last: lily pads, the water lilies and the ducks; a thin bright line where each duck's hull meets the water at the front */
  const OB = [];
  for (const [x, y, s, ph] of [[.07, .915, 1, .2], [.18, .965, .8, 1.1], [.035, .985, .75, 2.3], [.28, .985, .5, .6], [.9, .94, .95, 3.1], [.975, .905, .6, 1.7], [.83, .98, .75, 4.2]]) OB.push([y, () => { // lily pads in the near water, at the edges, clear of the play
    const w = Wc * .17 * s, h = w * .47, bob = Math.sin(t * 1.3 + ph) * Hc * .0015, px = x * Wc - scPar * Wc * .03 * 1.1, py = y * Hc + bob;
    ctx.globalAlpha = A * .25; ctx.drawImage(softBlob('10,40,50'), px - w * .55, py - h * .2, w * 1.1, h * .9);
    ctx.strokeStyle = 'rgba(244,252,255,1)'; ctx.lineCap = 'round'; const q = ((t + ph * 1.9) / 4.2) % 1, rr = w * (.5 + .32 * q); // a ring slipping out from its rim now and then, and a bright line where its edge meets the water
    ctx.globalAlpha = A * .3 * Math.pow(1 - q, 1.5) * Math.min(1, q * 6); ctx.lineWidth = Math.max(.7, w * .01); ctx.beginPath(); ctx.ellipse(px, py + h * .04, rr, rr * .42, 0, .2, Math.PI - .2); ctx.stroke();
    ctx.globalAlpha = A * .45; ctx.lineWidth = Math.max(.8, w * .012); ctx.beginPath(); ctx.ellipse(px, py + h * .06, w * .49, h * .44, 0, .35, Math.PI - .35); ctx.stroke();
    ctx.globalAlpha = A; ctx.drawImage(LP, px - w / 2, py - h / 2, w, h); }]);
  for (const [x, y, s, ph] of [[.085, .905, 1, .2], [.91, .93, .85, 3.1]]) OB.push([y + .0101, () => { const w = Wc * .075 * s, bob = Math.sin(t * 1.3 + ph) * Hc * .0015; ctx.globalAlpha = A; ctx.drawImage(LF, x * Wc - scPar * Wc * .03 * 1.1 - w / 2, y * Hc + bob - w * .62, w, w * .75); }]); // and a water lily on each side
  for (const d of L) OB.push([d.y / Hc, () => { DS(d.x, d.y, d.w, d.dir, A);
    ctx.globalAlpha = A * .55; ctx.strokeStyle = 'rgba(244,252,255,1)'; ctx.lineWidth = Math.max(.8, d.w * .012); ctx.lineCap = 'round'; ctx.beginPath(); ctx.ellipse(d.x + d.dir * d.w * .09, d.y + d.w * .004, d.w * .26, d.w * .26 * d.P * .55, 0, .35, Math.PI - .35); ctx.stroke(); }]);
  OB.sort((p, q) => p[0] - q[0]); for (const o of OB) o[1]();
  for (const sd of [-1, 1]) for (let j = 0; j < 9; j++) { // reeds at the water's edge in the near corners, swaying (their tops stay below the balls)
    const h1 = (Math.sin(j * 12.9898 + sd * 7) * 43758.5453 % 1 + 1) % 1, bx = (sd < 0 ? .01 + j * .012 : .99 - j * .012) * Wc - scPar * Wc * .03 * 1.3, hh = Hc * (.07 + .07 * h1) * (1 - j * .05), by = Hc * 1.01;
    const sw = Math.sin(t * .9 + j * .8 + sd) * Hc * .006 * (hh / (Hc * .1)), lean = -sd * Hc * .012 * (.3 + h1), tx = bx + lean + sw, ty = by - hh, wd = Wc * (.0045 + .002 * h1);
    const gr = ctx.createLinearGradient(bx, by, tx, ty); gr.addColorStop(0, 'rgb(48,92,58)'); gr.addColorStop(1, j % 3 ? 'rgb(126,170,84)' : 'rgb(150,184,96)'); ctx.fillStyle = gr; ctx.globalAlpha = A;
    ctx.beginPath(); ctx.moveTo(bx - wd, by); ctx.quadraticCurveTo(bx + lean * .3, by - hh * .5, tx, ty); ctx.quadraticCurveTo(bx + lean * .3 + wd * .6, by - hh * .5, bx + wd, by); ctx.fill();
    ctx.globalAlpha = A * .55; ctx.fillStyle = 'rgb(186,214,120)'; ctx.beginPath(); ctx.moveTo(bx + wd * .1, by); ctx.quadraticCurveTo(bx + lean * .3 + wd * .5, by - hh * .5, tx, ty); ctx.quadraticCurveTo(bx + lean * .3 + wd * .6, by - hh * .5, bx + wd, by); ctx.fill(); ctx.globalAlpha = A; // its sunlit edge, one flat lighter stroke on the sun's side
    if (j % 4 === 1) { const ky = by - hh * .82, kx = bx + (lean + sw) * .82 + lean * .0; ctx.fillStyle = 'rgb(122,78,48)'; ctx.beginPath(); ctx.ellipse(kx, ky, wd * 1.25, hh * .1, (lean + sw) / hh * .8, 0, 6.3); ctx.fill(); ctx.fillStyle = 'rgb(170,118,74)'; ctx.beginPath(); ctx.ellipse(kx + wd * .4, ky - hh * .015, wd * .45, hh * .07, (lean + sw) / hh * .8, 0, 6.3); ctx.fill(); } } // and a cattail or two
  ctx.restore(); ctx.globalAlpha = 1; ctx.globalCompositeOperation = 'source-over'; }
