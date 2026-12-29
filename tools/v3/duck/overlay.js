Object.assign((a) => { /* the ducks: rubber ducks swimming on the lake: a mother leading three ducklings across, a pair far off going the other way, one close by. The duck
   is drawn once, in detail, and never animated frame by frame: all its life is in how it moves (buoyant on the swell, paddling, turning, looking about)
   and in what the water does round it (its reflection, a Kelvin wake, rings, foam, the bow wave) */
  if (a <= .004 && !(a < 0)) return; // (-1: only build the duck, -2: and its reflection and the wakes' crests, -3: and how they all swim, and the lilies; while the menu is up)
  const Wc = cv.width, Hc = cv.height, z = 1 + .04 * camZ(), HZ = .6;
  const refl = (SL, Lw, rH, hb) => { const c = document.createElement('canvas'); c.width = Lw; c.height = hb; const g = c.getContext('2d'); g.save(); g.translate(0, hb); g.scale(1, -1); g.drawImage(SL.c, 0, rH - hb, Lw, hb, 0, 0, Lw, hb); g.restore();
      g.globalCompositeOperation = 'source-atop'; g.fillStyle = 'rgba(30,86,128,.3)'; g.fillRect(0, 0, Lw, hb);
      g.globalCompositeOperation = 'destination-in'; const gr = g.createLinearGradient(0, 0, 0, hb); gr.addColorStop(0, 'rgba(0,0,0,.84)'); gr.addColorStop(.14, 'rgba(0,0,0,.8)'); gr.addColorStop(.5, 'rgba(0,0,0,.48)'); gr.addColorStop(.8, 'rgba(0,0,0,.14)'); gr.addColorStop(1, 'rgba(0,0,0,0)'); g.fillStyle = gr; g.fillRect(0, 0, Lw, hb); SL.refl = c; return c; }; // the far shore mirrored, made once
  if (a === -4) { const SL = SCENE.get('duck0'); return SL ? SL.refl || refl(SL, SL.c.width, Math.round(Hc * (HZ - SL.top)), Math.round(Hc * .078)) : undefined; }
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
  const RF = sprite('duck13r', 436, 300, g => { // the duck's reflection: the duck flipped, sunk into the lake's blue, fading away from the waterline
    g.save(); g.translate(0, 300); g.scale(1, -1); g.drawImage(DK, 0, 4, 870, 600, 0, 0, 436, 300); g.restore();
    g.globalCompositeOperation = 'source-atop'; g.fillStyle = 'rgba(70,112,140,.3)'; g.fillRect(0, 0, 436, 300);
    g.globalCompositeOperation = 'destination-in'; const gr = g.createLinearGradient(0, 0, 0, 300); gr.addColorStop(0, '#000'); gr.addColorStop(.45, 'rgba(0,0,0,.6)'); gr.addColorStop(1, 'rgba(0,0,0,0)'); g.fillStyle = gr; g.fillRect(0, 0, 436, 300); });
  /* the crests of the wakes: 300 short curved strokes a frame, so each shape they come in (by thickness, then by length) is drawn once, white and trough blue,
     at the screen's own pixels, and put down turned and trimmed to size */
  const CT = 1.12, CL = 1.22, CR = sprite('duckcr' + scale.toFixed(3), 1024, 1100, (g, W0) => { const F = [], cap = 290 * scale; g.lineCap = 'round'; let x = 0, y = 1, hr = 0; const c0 = g.canvas; c0.cells = F;
    for (let i = 0, th = .8 * scale * .8; th < 14 * scale; i++, th *= CT) { F[i] = []; const q = Math.min(1, (.034 - Math.min(.034, th / cap)) / .026), rm = (.09 + .08 * q) / (.034 - .026 * q);
      for (let j = 0, r = .25; j < 40; j++, r *= CL) { const L = th * r, w = Math.ceil(L + th + 3), h = Math.ceil(th + L * .15 + 3); if (x + w > W0) { x = 0; y += hr + 1; hr = 0; } if (y + h * 2 + 2 > 1100) return;
        const ax = x + 1.5 + th / 2, ay = y + 1.5 + th / 2; g.lineWidth = th; for (const [k, col] of [[0, 'rgb(248,253,255)'], [1, 'rgb(24,74,124)']]) { const yy = ay + k * (h + 1); g.strokeStyle = col; g.beginPath(); g.moveTo(ax, yy); g.quadraticCurveTo(ax + L * (.5 + .1026), yy + L * .1476, ax + L, yy); g.stroke(); }
        F[i][j] = [x, y, w, h, ax - x + L / 2, ay - y, th, L]; x += w + 1; hr = Math.max(hr, h * 2 + 1); if (r > rm) break; } } });
  if (a === -2) return;
  const A = a * clamp01(skyE * 1.15); if (A <= .004 && a >= 0) return;
  const EW = WX.duck, T = wx.kind === 'duck' ? (wx.phase === 'warn' ? wx.t : wx.phase === 'on' ? EW.warn + wx.t : EW.warn + EW.dur + wx.t) : t % 30;
  const S = Math.sin, C = Math.cos, PI = Math.PI, fq = y => (y - HZ) / (1 - HZ), pf = y => .3 + .24 * fq(y), cl = (v, lo, hi) => v < lo ? lo : v > hi ? hi : v; // pf: how much a distance across the water shrinks into the screen at that depth
  const hs1 = n => { const v = Math.sin(n * 127.1 + 311.7) * 43758.5453; return v - Math.floor(v); };
  /* how they move: worked out once for the whole event, a small physical simulation on a fixed clock (so any moment can be drawn exactly, and nothing ever
     jumps). The mother and the two other leaders glide along gentle curves, their speed surging softly with each stroke; the mother slows to a stop twice,
     turns to look back at her brood and glances about, then sets off again. Each duckling paddles in little bursts (a kick, then a glide as the water
     drags it back), kicking harder when it has fallen behind, so they bunch up round her when she stops and string out again as she goes. Each one's
     heading eases round to follow where it is really going, so nothing slides sideways */
  const SIM = window.__duckSim3 || (window.__duckSim3 = (() => {
    const DT = 1 / 30, TA = -24, TB = 66, N = Math.ceil((TB - TA) / DT) + 1, AR = 2.16, pfv = y => .3 + .24 * (y - .6) / .4;
    const ss = (p, q, x) => { const u = Math.min(1, Math.max(0, (x - p) / (q - p))); return u * u * (3 - 2 * u); }, bump = (p, q, r0, r1, x) => ss(p, p + r0, x) * (1 - ss(q - r1, q, x));
    const MP = s => [.33 + .027 * s, .735 + .009 * Math.sin(.16 * s + .4) + .004 * Math.sin(.41 * s + 2)], FPp = s => [.76 - .0118 * s, .667 + .003 * Math.sin(.21 * s + 1) + .0015 * Math.sin(.6 * s)],
      CP = s => [.2 + .028 * s, .905 - .028 * (1 - Math.cos(.075 * s)) + .004 * Math.sin(.3 * s)];
    const idM = T => bump(6.6, 9.6, 1.1, 1.3, T) + bump(15.6, 18.2, 1., 1.2, T), idC = T => .8 * bump(11, 14, 1.2, 1.2, T);
    const D = [ // [path, lead, size, speed(T), look(T), idle(T)] for leaders; followers: gap, stroke period, drag, eagerness, min gap, sway
      { P: MP, sz: 1, sg: T => (1 + .16 * Math.sin(1.9 * T) + .08 * Math.sin(.73 * T + 1.3)) * (1 - idM(T)), lk: T => PI * bump(7.4, 9., .5, .5, T) - .8 * bump(16.1, 16.9, .35, .3, T) + .55 * bump(17., 17.75, .3, .3, T), id: idM },
      { P: MP, L: 0, pv: 0, sz: .52, gap: 3.4, p: .62, c: 2.2, kp: .9, mg: 3.3, lat: T => .006 * Math.sin(.31 * T + 2.1) + .003 * Math.sin(.83 * T + 1) },
      { P: MP, L: 0, pv: 1, sz: .5, gap: 5.9, p: .55, c: 2.3, kp: .8, mg: 2.1, lat: T => .006 * Math.sin(.29 * T + 4.2) + .003 * Math.sin(.77 * T + 2) },
      { P: MP, L: 0, pv: 2, sz: .54, gap: 8.5, p: .68, c: 2.1, kp: .85, mg: 2.1, lat: T => .007 * Math.sin(.27 * T + 6.3) + .003 * Math.sin(.9 * T + 3) },
      { P: FPp, sz: .66, sg: T => 1 + .2 * Math.sin(.8 * T + 1) + .1 * Math.sin(2.1 * T), lk: () => 0, id: () => 0 },
      { P: FPp, L: 4, pv: 4, sz: .62, gap: 4.4, p: 1.1, c: .8, kp: .5, mg: 3, lat: T => .03 + .008 * Math.sin(.27 * T) },
      { P: CP, sz: 1.15, sg: T => (1 + .28 * Math.sin(1.25 * T) + .1 * Math.sin(2.9 * T + 1)) * (1 - idC(T)), lk: T => .55 * bump(11.9, 13.2, .45, .45, T), id: idC }];
    const pos = (d, s, l) => { const p = d.P(s), q = d.P(s + .05), tx = q[0] - p[0], tz = (q[1] - p[1]) * AR / pfv(p[1]), n = Math.hypot(tx, tz) || 1e-6; return [p[0] - tz / n * l, p[1] + tx / n * l * pfv(p[1]) / AR]; };
    const O = D.map(d => { const f = () => new Float32Array(N), p0 = d.P(0), p1 = d.P(1); return { X: f(), Y: f(), YW: f(), YR: f(), SP: f(), AC: f(), TH: f(), ID: f(), ARC: f(), R: [], sz: d.sz, nom: Math.hypot(p1[0] - p0[0], (p1[1] - p0[1]) * AR / pfv(p0[1])) }; });
    const st = D.map((d, i) => ({ s: TA, v: 1, ns: TA + hs1(i + .5) * (d.p || 1), k: 0, s0: -99, J: 0, sg: 1, psi: d.P(1)[0] > d.P(0)[0] ? 0 : PI, x: 0, y: 0, sp: 0, yw: 0, yr: 0, ac: 0, arc: 0, lr: TA, th: 0 }));
    D.forEach((d, i) => { if (d.L !== undefined) st[i].s = TA - d.gap; });
    for (let n = 0; n < N; n++) { const T = TA + n * DT;
      D.forEach((d, i) => { const q = st[i], o = O[i]; let l = 0, th = 0;
        if (d.L === undefined) { q.sg = d.sg(T); if (n) q.s += q.sg * DT; }
        else { const ld = st[d.L], J0 = d.c * d.p, g = d.gap * (1 + .07 * Math.sin(.37 * T + 2 * i)) * (.7 + .3 * (1 - D[d.L].id(T - .25 * i)));
          if (T >= q.ns) { const err = ld.s - g - q.s; q.J = cl(J0 * (ld.sg + d.kp * err), 0, J0 * 3.2); q.s0 = T; q.ns = T + d.p * (.82 + .36 * hs1(i * 37 + q.k++)); if (q.J > J0 * .3 && n) o.R.push([T, Math.min(1, q.J / (J0 * 1.6)) * .7]); }
          const u = T - q.s0, dl = .17, f = u < dl ? q.J * (1 - Math.cos(2 * PI * u / dl)) / dl : 0;
          q.v = Math.max(0, q.v + (f - d.c * q.v) * DT); q.s += q.v * DT; const lim = st[d.pv].s - d.mg; if (q.s > lim) { q.s = lim; q.v = Math.min(q.v, ld.sg); }
          l = d.lat(T); th = f * dl / (2 * J0); }
        const p = pos(d, q.s, l), P = pfv(p[1]);
        if (n) { const gx = (p[0] - q.x) / DT, gz = (p[1] - q.y) / DT * AR / P, sp = Math.hypot(gx, gz), al = 1 - Math.exp(-DT * 5 * Math.min(1, (sp / (.6 * o.nom)) ** 2));
          let dv = Math.atan2(gz, gx) - q.psi; dv -= Math.round(dv / (2 * PI)) * 2 * PI; q.psi += dv * al;
          const sp2 = q.sp + (sp - q.sp) * .5; q.ac += ((sp2 - q.sp) / DT / o.nom - q.ac) * .25; q.sp = sp2; q.arc += sp * DT; }
        const yw = q.psi + (d.lk ? d.lk(T) : 0); if (n) q.yr += ((yw - q.yw) / DT - q.yr) * .35; q.yw = yw; q.x = p[0]; q.y = p[1]; q.th += (th - q.th) * .5;
        const idl = d.id ? d.id(T) : 0;
        if (d.L === undefined && n && T - q.lr > (Math.abs(q.yr) > 2.5 ? .6 : q.sp < .45 * o.nom ? 1.25 : 2.6)) { q.lr = T; o.R.push([T, Math.abs(q.yr) > 2.5 ? .8 : q.sp < .45 * o.nom ? .55 : .22]); } // rings as it stops, turns, or paddles on
        o.X[n] = p[0]; o.Y[n] = p[1]; o.YW[n] = yw; o.YR[n] = q.yr; o.SP[n] = q.sp; o.AC[n] = q.ac; o.TH[n] = q.th; o.ID[n] = idl; o.ARC[n] = q.arc; }); }
    return { O, TA, DT, N };
  })());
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
  if (a === -3) return;
  const G = (o, T) => { const f = cl((T - SIM.TA) / SIM.DT, 0, SIM.N - 1.001), i = f | 0, u = f - i, L = r => r[i] + (r[i + 1] - r[i]) * u;
    return { x: L(o.X), y: L(o.Y), yw: L(o.YW), yr: L(o.YR), sp: L(o.SP), ac: L(o.AC), th: L(o.TH), id: L(o.ID), arc: L(o.ARC) }; };
  const scr = e => { const f = fq(e.y); return [e.x * Wc - scPar * Wc * .03 * (.4 + .8 * f), e.y * Hc]; };
  /* each duck rides the swell: it rises and settles, and pitches and rolls a little with the slope of the water under it (ducklings quicker and livelier),
     each at its own place on the waves, so no two move together; a duckling's kick lifts its bill and stretches it a touch; a turn leans it and squashes it
     lightly as it comes round */
  const L = SIM.O.map((o, i) => { const e = G(o, T), f = fq(e.y), P = pf(e.y), w = Wc * (.05 + .2 * f) * o.sz, kid = o.sz < .6, [x, y] = scr(e), fr = kid ? 1.3 : 1;
    const w1 = (2.1 * T + 11 * e.x + 40 * e.y) * fr + i * 1.93, w2 = (3.3 * T - 7 * e.x + 23 * e.y) * fr + i * 3.3, bob = w * (kid ? .02 : .014) * (.6 * S(w1) + .4 * S(w2)) * (1 + .6 * e.id);
    const ca = C(e.yw), sa = S(e.yw), sq = Math.min(1, Math.abs(e.yr) / 3) * .08, rl = S(w1 * .7 + 1.3);
    const pit = (kid ? .055 : .035) * (.6 * C(w1) + .4 * C(w2 + .6)) * (1 + .5 * e.id) + (kid ? .05 : .03) * cl(e.ac, -1.2, 1.2) + cl(e.yr * .025, -.07, .07) + .045 * e.id * S(T * 3.3 + i);
    return { i, o, e, x, y: y + bob, y0: y, bob, w, P, f, ca, sa, kid, pit, sx: (1 + sq * .5) * (1 + .05 * e.th), sy: (1 - sq) * (1 + .015 * rl) * (1 - .035 * e.th), g: e.sp / o.nom, nom: o.nom }; }).sort((p, q) => p.y0 - q.y0);
  const H0 = 360 / 435, W0 = 302 / 360;
  const frame = (d, mir) => { ctx.translate(d.x, d.y); ctx.transform(d.ca, d.sa * d.P, 0, 1, 0, 0); ctx.rotate(mir ? d.pit : -d.pit); ctx.scale(d.sx, d.sy); }; // the duck's own frame: its waterline at the origin, its bill along +x, turned (and foreshortened) to its heading
  ctx.save(); ctx.setTransform(z, 0, 0, z, Wc * .5 * (1 - z), Hc * .62 * (1 - z));
  /* the far shore mirrored in the lake: the scenery's own shore, flipped, a little darker and bluer, fading with depth, cut into thin strips that the water
     slides gently to and fro, so the reflection wavers as real water bends it */
  { const SL = SCENE.get('duck0'); if (SL) { const Lw = SL.c.width, rH = Math.round(Hc * (HZ - SL.top)), hb = Math.round(Hc * .078);
    if (!SL.refl) refl(SL, Lw, rH, hb);
    const x0 = (Wc - Lw) / 2 - scPar * .3 * Wc * .03, sh = Math.max(2, Math.round(Hc * .0032)), fin = Math.min(1, (performance.now() - SL.t0) / 450);
    for (let j = 0, y = 0; y < hb; j++, y += sh) { const k = y / hb, dx = Wc * (.0007 + .0065 * k) * (.6 * S(t * 1.7 + j * .9) + .4 * S(t * 3.1 - j * 1.7)), cut = 1 - .2 * Math.max(0, S(t * .6 + j * 2.3 + 1.3 * S(j * .7))) ** 8 * Math.min(1, k * 3);
      ctx.globalAlpha = A * fin * cut; ctx.drawImage(SL.refl, 0, y, Lw, Math.min(sh, hb - y), x0 + dx, Hc * HZ + y, Lw, Math.min(sh, hb - y)); } } }
  const CM = ctx.getTransform(), crest = (k, x, y, dx, dy, sg, L, th) => { const T0 = th * scale, i = Math.max(0, Math.ceil(Math.log(T0 / (.64 * scale)) / Math.log(CT) - .01)), R = CR.cells[i]; if (!R) return false; const j = Math.max(0, Math.ceil(Math.log(L * scale / R[0][6] / .25) / Math.log(CL) - .01)), q = R[j]; if (!q) return false;
    const u = (L + th) / (q[7] + q[6]), v = th / q[6], e = v * sg, a = dx * u, b = dy * u, c = -dy * e, d = dx * e; ctx.setTransform(CM.a * a + CM.c * b, CM.b * a + CM.d * b, CM.a * c + CM.c * d, CM.b * c + CM.d * d, CM.a * x + CM.c * y + CM.e, CM.b * x + CM.d * y + CM.f); ctx.drawImage(CR, q[0], q[1] + k * (q[3] + 1), q[2], q[3], -q[4], -q[5], q[2], q[3]); return true; };
  /* the water round each duck, all of it first: its reflection (cut into strips the ripples slide apart), a soft contact shadow, rings spreading where it
     kicked, stopped or turned, the Kelvin wake (two arms at 19.5 degrees off its real path, built from where it actually was, so the V curves where it
     curved, spreads while it swims and fades when it stops; tapered crests, thick near the bow, broken and thin behind, a darker trough under each, and
     the curved transverse waves inside the V), foam at its stern, and the bow wave */
  ctx.lineCap = 'round';
  for (const d of L) { const { x, y, w, P, o, e } = d, sgn = d.ca >= 0 ? 1 : -1;
    let rip = 0; const RS = []; for (let k = o.R.length - 1; k >= 0; k--) { const [t0, s0] = o.R[k], age = T - t0; if (age < 0) continue; if (age > 3.2) break; RS.push([t0, s0, age]); if (age < 1.4) rip += s0 * (1 - age / 1.4); }
    { const hr = w * H0 * W0 * .9, n = 6; ctx.save(); frame(d, 1); ctx.globalAlpha = A * .5; // the reflection
      for (let j = 0; j < n; j++) { const dx = w * (.005 + .028 * j / n) * (.7 * S(T * 2.4 + j * 1.9 + d.i * 2) + Math.min(1.2, rip) * S(T * 8.5 + j * 2.7)); ctx.drawImage(RF, 0, j * 50, 436, 50, -w * .444 + dx, j * hr / n, w, hr / n + .6); }
      ctx.restore(); }
    ctx.globalAlpha = A * .24; ctx.drawImage(softBlob('12,48,80'), x - w * .48 * (.7 + .3 * Math.abs(d.ca)), y - w * .045, w * .96 * (.7 + .3 * Math.abs(d.ca)), w * .17); // the contact shadow, darkest right at the hull
    ctx.strokeStyle = 'rgba(248,253,255,1)';
    for (const [t0, s0, age] of RS) { const q = age / 3.2, ep = G(o, t0), [cx, cy] = scr(ep), r = w * (.3 + 1.05 * q), Pc = pf(ep.y); // rings
      ctx.globalAlpha = A * .34 * s0 * Math.pow(1 - q, 1.6) * Math.min(1, age / .25); ctx.lineWidth = Math.max(.7, w * .013 * (1 - .5 * q));
      for (let j = 0; j < 3; j++) { const a0 = j * 2.094 + hs1(t0 * 7 + j) * 1.3; ctx.beginPath(); ctx.ellipse(cx, cy + d.bob * .5, r, r * Pc, 0, a0, a0 + 1.35 + .4 * q); ctx.stroke(); } }
    const tm = Math.min(15, Math.max(3.2, 2.5 * w / (d.nom * Wc))), nS = 11, dt = tm / nS, k1 = Math.floor(T / dt), arm = [[], []], tr = [];
    const bow = (ep, ex, ey) => { const c = C(ep.yw), s = S(ep.yw), Pe = pf(ep.y); return [ex + c * w * .26, ey + s * w * .26 * Pe, c, s, Pe]; };
    const [bx0, by0, c0, s0, P0] = bow(e, x, d.y0);
    for (let k = k1 + 1; k > k1 - nS; k--) { const tk = k > k1 ? T : k * dt, tau = T - tk, q = tau / tm; if (q >= 1) break;
      const ep = k > k1 ? e : G(o, tk), [ex, ey] = k > k1 ? [x, d.y0] : scr(ep), [bx, by, c, s, Pe] = bow(ep, ex, ey), g = Math.min(1.4, ep.sp / d.nom), Dg = (e.arc - ep.arc) * Wc, of = w * .11 + .354 * Dg + Wc * .004 * tau;
      const fade = Math.pow(1 - q, 1.4) * (.25 + .75 * Math.min(1, g));
      for (const sd of [0, 1]) { const sg = sd ? 1 : -1; arm[sd].push([bx - s * sg * of, by + c * sg * of * Pe, fade, c, s, q, Pe]); }
      if (k % 2 === 0 && q > .1 && tau > dt) tr.push([bx, by, c, s, of, fade, Pe]); }
    ctx.globalAlpha = A * .035; ctx.fillStyle = 'rgba(235,250,255,1)'; if (arm[0].length > 2) { ctx.beginPath(); arm[0].forEach((p, k) => k ? ctx.lineTo(p[0], p[1]) : ctx.moveTo(p[0], p[1])); for (let k = arm[1].length - 1; k >= 0; k--) ctx.lineTo(arm[1][k][0], arm[1][k][1]); ctx.fill(); } // the stirred water inside the V, a shade lighter
    for (const sd of [0, 1]) { const sg = sd ? 1 : -1, pts = arm[sd]; // each arm: a row of short, separate crests, curved like a bracket opening into the V, thick and bright near the bow, thinning and fading behind
      for (let k = 1; k < pts.length; k++) { const [ax, ay, fade, , , q] = pts[k], [px, py] = pts[k - 1], ux = ax - px, uy = ay - py, ul = Math.hypot(ux, uy) || 1, nx = -uy / ul * sg, ny = ux / ul * sg;
        const L = Math.min(ul * .7, w * (.09 + .08 * q)), th = Math.max(.8, w * (.034 - .026 * q)), cx = (ax + px) / 2, cy = (ay + py) / 2, ca = .82, sa = .57 * sg, dxu = (ux / ul * ca - uy / ul * sa), dyu = (uy / ul * ca + ux / ul * sa), ex = dxu * L / 2, ey = dyu * L / 2, bo = L * .18; // turned outward a little off the arm, as the Kelvin crests stand in echelon
        ctx.globalAlpha = A * .22 * fade; if (crest(1, cx, cy + th, dxu, dyu, sg, L, th * .8)) { ctx.globalAlpha = A * Math.min(1, 1.05 * fade); if (crest(0, cx, cy, dxu, dyu, sg, L, th)) continue; } ctx.setTransform(CM);
        ctx.globalAlpha = A * .22 * fade; ctx.strokeStyle = 'rgba(24,74,124,1)'; ctx.lineWidth = th * .8; ctx.beginPath(); ctx.moveTo(cx - ex, cy - ey + th); ctx.quadraticCurveTo(cx + nx * bo, cy + ny * bo + th, cx + ex, cy + ey + th); ctx.stroke(); // a faint trough under it
        ctx.globalAlpha = A * Math.min(1, 1.05 * fade); ctx.strokeStyle = 'rgba(248,253,255,1)'; ctx.lineWidth = th; ctx.beginPath(); ctx.moveTo(cx - ex, cy - ey); ctx.quadraticCurveTo(cx + nx * bo, cy + ny * bo, cx + ex, cy + ey); ctx.stroke(); } }
    ctx.setTransform(CM); ctx.strokeStyle = 'rgba(248,253,255,1)';
    for (const [sx, sy, c, s, of, fade, Pe] of tr) { const lx = sx - s * of * .7, ly = sy + c * of * .7 * Pe, rx = sx + s * of * .7, ry = sy - c * of * .7 * Pe; // transverse waves across the V, their middles lagging behind
      ctx.globalAlpha = A * .22 * fade; ctx.lineWidth = Math.max(.7, w * .008); ctx.beginPath(); ctx.moveTo(lx, ly); ctx.quadraticCurveTo(sx - c * of * .45, sy - s * of * .45 * Pe, rx, ry); ctx.stroke(); }
    ctx.setLineDash([]); ctx.fillStyle = 'rgba(250,254,255,1)';
    for (let k = Math.floor(T / .14), n = 0; n < 5; k--, n++) { const tau = T - k * .14, q = tau / .7; if (q >= 1) break; const ep = G(o, k * .14), [ex, ey] = scr(ep), c = C(ep.yw), s = S(ep.yw), Pe = pf(ep.y), g = Math.min(1.3, ep.sp / d.nom) * (d.kid ? .55 + .9 * ep.th : 1), h1 = hs1(k + d.i * 91), h2 = hs1(k * 1.7 + d.i * 13); // foam at the stern, left behind and breaking up (a duckling's kicks churn it)
      const lo = (h1 - .5) * w * .3 * (1 + q), fx = ex - c * w * (.22 + .05 * h2) - s * lo, fy = ey - s * w * .22 * Pe + c * lo * Pe, r0 = w * (.016 + .02 * h2) * (1 - q * .5) * (.5 + .5 * Math.min(1, g));
      ctx.globalAlpha = A * .5 * Math.pow(1 - q, 1.5) * Math.min(1, g); ctx.beginPath(); ctx.ellipse(fx, fy, r0 * .8, r0 * .36, 0, 0, 7); ctx.fill(); }
    { const gb = Math.min(1.3, d.g), pu = 1 + .1 * S(T * 5.5 + d.i * 2); ctx.save(); ctx.translate(bx0, by0 + d.bob * .6); ctx.transform(c0, s0 * P0, -s0, c0 * P0, 0, 0); // the bow wave, in the water's own plane: a bright crescent pushed up ahead of the bill, pulsing as it paddles
      ctx.globalCompositeOperation = 'screen'; ctx.strokeStyle = 'rgba(240,255,252,.95)'; const rb = w * .09 * (.7 + .3 * gb) * pu;
      ctx.globalAlpha = A * .85 * Math.min(1, .25 + .75 * gb); ctx.lineWidth = Math.max(1.2, w * .024 * (.6 + .4 * gb)); ctx.beginPath(); ctx.arc(-rb * .6, 0, rb, -1.25, 1.25); ctx.stroke();
      ctx.globalAlpha = A * .35 * gb; ctx.lineWidth = Math.max(1, w * .014); ctx.beginPath(); ctx.arc(-rb * .2, 0, rb * 1.9, -1.05, 1.05); ctx.stroke(); ctx.restore(); ctx.globalCompositeOperation = 'source-over'; } }
  /* petals from a cherry tree somewhere near, lying on the water and drifting with it, rocking on the swell */
  const petal = (px, py, r, an, fl, al) => { ctx.save(); ctx.translate(px, py); ctx.rotate(an); ctx.scale(1, fl); ctx.globalAlpha = al; ctx.fillStyle = '#f2b6c8'; ctx.beginPath(); ctx.ellipse(0, 0, r, r * .55, 0, 0, 7); ctx.fill();
    ctx.fillStyle = '#fde4ec'; ctx.beginPath(); ctx.ellipse(-r * .15, -r * .12, r * .62, r * .3, 0, 0, 7); ctx.fill(); ctx.restore(); };
  for (let k = 0; k < 11; k++) { const h1 = hs1(k * 3.1 + .5), h2 = hs1(k * 7.7 + 1.3), h3 = hs1(k * 1.9 + 4.1), yy = .63 + .36 * h2, f = fq(yy), P = pf(yy), xx = ((h1 + t * .0016 * (.4 + h3)) % 1.1) - .05;
    const px = xx * Wc - scPar * Wc * .03 * (.4 + .8 * f), py = yy * Hc + S(t * 1.6 + k * 2.3 + xx * 20) * Hc * .001 * (.3 + f), r = Wc * (.002 + .011 * f) * (.8 + .4 * h3);
    ctx.globalAlpha = A * .2; ctx.drawImage(softBlob('10,50,80'), px - r * 1.2, py - r * .2, r * 2.4, r * P * 1.6);
    petal(px, py, r, h3 * 6 + .25 * S(t * .5 + k), P * 1.5, A * .95); }
  const OB = [];
  /* lily pads in the near water, at the edges, clear of the play: they ride the swell, and rock when a wake or a ring from a passing duck reaches them */
  const rock = (px, py) => { let E = 0; for (const d of L) for (let tau = .45; tau < 4.4; tau += .55) { const p = G(d.o, T - tau), dx = (px - p.x) * Wc, dz = (py - p.y) * Hc / pf(py), R = .075 * Wc * tau + d.w * .3;
    E += Math.min(1.3, p.sp / d.nom) * Math.exp(-(((Math.hypot(dx, dz) - R) / (.055 * Wc)) ** 2)) * (1 - tau / 4.6) * d.o.sz; } return Math.min(1, E * .55); };
  const PADS = [[.07, .915, 1, .2], [.18, .965, .8, 1.1], [.035, .985, .75, 2.3], [.28, .985, .5, .6], [.9, .94, .95, 3.1], [.975, .905, .6, 1.7], [.83, .98, .75, 4.2]].map(([x, y, s, ph]) => { const E = rock(x, y);
    return { x, y, s, ph, E, bob: Math.sin(t * 1.3 + ph) * Hc * .0015 + E * Hc * .004 * S(t * 3.4 + ph), ang: E * .13 * S(t * 2.7 + ph * 2) + .02 * S(t * .9 + ph) }; });
  for (const p of PADS) OB.push([p.y, () => { const w = Wc * .17 * p.s, h = w * .47, px = p.x * Wc - scPar * Wc * .03 * 1.1, py = p.y * Hc + p.bob;
    ctx.globalAlpha = A * .25; ctx.drawImage(softBlob('10,40,50'), px - w * .55, py - h * .2, w * 1.1, h * .9);
    ctx.strokeStyle = 'rgba(244,252,255,1)'; ctx.lineCap = 'round'; const q = ((t + p.ph * 1.9) / 4.2) % 1, rr = w * (.5 + .32 * q); // a ring slipping out from its rim now and then (and more when it rocks), and a bright line where its edge meets the water
    ctx.globalAlpha = A * (.3 + .4 * p.E) * Math.pow(1 - q, 1.5) * Math.min(1, q * 6); ctx.lineWidth = Math.max(.7, w * .01); ctx.beginPath(); ctx.ellipse(px, py + h * .04, rr, rr * .42, 0, .2, Math.PI - .2); ctx.stroke();
    ctx.save(); ctx.translate(px, py); ctx.rotate(p.ang); ctx.globalAlpha = A * (.45 + .3 * p.E); ctx.lineWidth = Math.max(.8, w * .012); ctx.beginPath(); ctx.ellipse(0, h * .06, w * .49, h * .44, 0, .35, Math.PI - .35); ctx.stroke();
    ctx.globalAlpha = A; ctx.drawImage(LP, -w / 2, -h / 2, w, h); ctx.restore(); }]);
  for (const [pi, s] of [[0, 1], [4, .85]]) { const p = PADS[pi]; OB.push([p.y + .0101, () => { const w = Wc * .075 * s, px = (p.x + (pi ? .01 : .015)) * Wc - scPar * Wc * .03 * 1.1, py = (p.y - .01) * Hc + p.bob; // and a water lily on two of them, rocking with its pad
    ctx.save(); ctx.translate(px, py); ctx.rotate(p.ang * 1.4); ctx.globalAlpha = A; ctx.drawImage(LF, -w / 2, -w * .62, w, w * .75); ctx.restore(); }]); }
  for (const d of L) OB.push([d.y0 / Hc, () => { const h = d.w * H0, wl = h * W0;
    ctx.save(); frame(d, 0); ctx.globalAlpha = A; ctx.drawImage(DK, -d.w * .444, -wl, d.w, h); ctx.restore();
    const rx = d.w * .3 * (.55 + .45 * Math.abs(d.ca)), sgn = d.ca >= 0 ? 1 : -1; // its waterline: a broken ring of foam round the hull, its dashes slipping back as it swims
    ctx.globalAlpha = A * .6; ctx.strokeStyle = 'rgba(244,252,255,1)'; ctx.lineWidth = Math.max(.8, d.w * .013); ctx.setLineDash([d.w * .07, d.w * .04]); ctx.lineDashOffset = -sgn * d.e.arc * Wc * 1.4;
    ctx.beginPath(); ctx.ellipse(d.x + d.ca * d.w * .07, d.y + d.w * .006, rx, d.w * .3 * d.P * .55, d.sa * d.P * .5 * sgn, .3, Math.PI - .3); ctx.stroke(); ctx.setLineDash([]); ctx.lineDashOffset = 0; }]);
  OB.sort((p, q) => p[0] - q[0]); for (const o of OB) o[1]();
  /* in the air: a few petals tumbling slowly down on the breeze, and pollen drifting and catching the sun (small and soft, never in the way) */
  for (let k = 0; k < 5; k++) { const h1 = hs1(k * 5.3 + 2), h2 = hs1(k * 2.9 + 7), u = ((t + k * 3.7) / (15 + 5 * h2)) % 1, sp = C(t * (1.6 + h2) + k * 1.7);
    const px = (h1 * .7 - .05 + u * .45) * Wc + S(t * 1.1 + k) * Wc * .025, py = (.3 + u * .62) * Hc + S(t * 2.2 + k * 3) * Hc * .006, r = Wc * (.0045 + .002 * h2);
    petal(px, py, r, S(t * .8 + k) * .9 + k, .35 + .65 * Math.abs(sp), A * .9 * Math.min(1, u * 8, (1 - u) * 8)); }
  for (let k = 0; k < 16; k++) { const h1 = hs1(k * 1.3 + 9), h2 = hs1(k * 4.1 + 3), h3 = hs1(k * 6.7 + 1), px = (((h1 + t * .004 * (h2 - .35)) % 1 + 1) % 1) * Wc + S(t * .5 + k) * Wc * .01, py = (.42 + .5 * h2 + .02 * S(t * .37 + k * 1.3)) * Hc;
    const tw = .45 + .55 * Math.max(0, S(t * (.8 + h3) + k * 2.1)), r = Wc * (.006 + .006 * h3);
    ctx.globalAlpha = A * .3 * tw; ctx.drawImage(softBlob('255,238,170'), px - r, py - r, r * 2, r * 2); ctx.globalAlpha = A * .75 * tw; ctx.fillStyle = 'rgb(255,248,214)'; ctx.beginPath(); ctx.arc(px, py, Math.max(.6, r * .14), 0, 7); ctx.fill(); }
  for (const sd of [-1, 1]) for (let j = 0; j < 9; j++) { // reeds at the water's edge in the near corners, swaying (their tops stay below the balls)
    const h1 = (Math.sin(j * 12.9898 + sd * 7) * 43758.5453 % 1 + 1) % 1, bx = (sd < 0 ? .01 + j * .012 : .99 - j * .012) * Wc - scPar * Wc * .03 * 1.3, hh = Hc * (.07 + .07 * h1) * (1 - j * .05), by = Hc * 1.01;
    const sw = Math.sin(t * .9 + j * .8 + sd) * Hc * .006 * (hh / (Hc * .1)), lean = -sd * Hc * .012 * (.3 + h1), tx = bx + lean + sw, ty = by - hh, wd = Wc * (.0045 + .002 * h1);
    const gr = ctx.createLinearGradient(bx, by, tx, ty); gr.addColorStop(0, 'rgb(48,92,58)'); gr.addColorStop(1, j % 3 ? 'rgb(126,170,84)' : 'rgb(150,184,96)'); ctx.fillStyle = gr; ctx.globalAlpha = A;
    ctx.beginPath(); ctx.moveTo(bx - wd, by); ctx.quadraticCurveTo(bx + lean * .3, by - hh * .5, tx, ty); ctx.quadraticCurveTo(bx + lean * .3 + wd * .6, by - hh * .5, bx + wd, by); ctx.fill();
    ctx.globalAlpha = A * .55; ctx.fillStyle = 'rgb(186,214,120)'; ctx.beginPath(); ctx.moveTo(bx + wd * .1, by); ctx.quadraticCurveTo(bx + lean * .3 + wd * .5, by - hh * .5, tx, ty); ctx.quadraticCurveTo(bx + lean * .3 + wd * .6, by - hh * .5, bx + wd, by); ctx.fill(); ctx.globalAlpha = A; // its sunlit edge, one flat lighter stroke on the sun's side
    if (j % 4 === 1) { const ky = by - hh * .82, kx = bx + (lean + sw) * .82 + lean * .0; ctx.fillStyle = 'rgb(122,78,48)'; ctx.beginPath(); ctx.ellipse(kx, ky, wd * 1.25, hh * .1, (lean + sw) / hh * .8, 0, 6.3); ctx.fill(); ctx.fillStyle = 'rgb(170,118,74)'; ctx.beginPath(); ctx.ellipse(kx + wd * .4, ky - hh * .015, wd * .45, hh * .07, (lean + sw) / hh * .8, 0, 6.3); ctx.fill(); } } // and a cattail or two
  ctx.restore(); ctx.globalAlpha = 1; ctx.globalCompositeOperation = 'source-over'; }, { u() { let L = this.LB; if (!L) { L = this.LB = new Float32Array(800); // the clouds' lobes, for the sky: small ones round the outline (0 to 15), larger ones inside (16 to 21), the body behind (22 to 24)
    const F = Math.fround, hs = (x, y) => { const v = F(Math.sin(F(F(x * F(127.1)) + F(y * F(311.7)))) * F(43758.5453)); return v - Math.floor(v); }, st = (a, b, x) => { x = Math.max(0, Math.min(1, (x - a) / (b - a))); return x * x * (3 - 2 * x); };
    for (let k = 0; k < 8; k++) for (let j = 0; j < 25; j++) { const sd = F(k * 3.7 + 1), h1 = hs(j, sd), h2 = hs(j, sd + 5), i = (k * 25 + j) * 4; let x, y, r, c = 0;
      if (j < 16) { const th = 3.1416 * (j + .3 + .4 * h2) / 16, sn = Math.sin(th); r = (.11 + .09 * h1) * (.7 + .3 * sn); x = -Math.cos(th) * .84; y = -sn * (1.05 + .15 * h1); if (x < .25 && h2 > .3) c = st(-1.25, -.6, y); }
      else if (j < 22) { const th = 3.1416 * (j - 16 + .5 + .3 * h2) / 6; r = .23 + .1 * h1; x = -Math.cos(th) * .52; y = -Math.sin(th) * .68 - .06; }
      else { const g = j - 23; r = .4 - .06 * Math.abs(g); x = g * .5; y = 0; }
      L[i] = x; L[i + 1] = y; L[i + 2] = r; L[i + 3] = c; } } return { LB: L }; } })
