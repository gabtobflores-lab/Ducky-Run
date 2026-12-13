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
  const DS = (px, py, w, dir, al, refl) => { const h = w * 360 / 435, wl = h * 302 / 360; ctx.save(); ctx.translate(px, py); ctx.scale(dir, refl ? -.82 : 1); ctx.globalAlpha = al;
    ctx.drawImage(DK, -w * .444, -wl, w, h); ctx.restore(); }; // the waterline at py, the body centred on px
  const D = [[.78, .022, 1, .1, 1], [.78, .022, 1, .1 - .085, .55], [.78, .022, 1, .1 - .15, .5], [.78, .022, 1, .1 - .205, .52], [.665, .009, -1, .55, .66], [.675, .009, -1, .64, .62], [.92, .007, 1, .9, 1.15]]; // [where on the water, speed, direction, start, size]: a mother and three ducklings, a far pair, one close by
  const L = D.map((d, i) => { const [y, sp, dir, x0, s] = d, f = (y - HZ) / (1 - HZ); let u = ((x0 + t * sp * dir) % 1.5 + 1.5) % 1.5 - .25; return { i, y, dir, s, u, f }; }).sort((p, q) => p.y - q.y);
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
  { const pads = [[.07, .905, 1, .2], [.18, .955, .8, 1.1], [.035, .975, .75, 2.3], [.25, .89, .55, .6], [.9, .935, .95, 3.1], [.965, .885, .6, 1.7], [.83, .975, .75, 4.2]]; // lily pads floating in the near water, at the edges, clear of the play
    for (const [x, y, s, ph] of pads) { const w = Wc * .17 * s, h = w * .47, bob = Math.sin(t * 1.3 + ph) * Hc * .0015, px = x * Wc - scPar * Wc * .03 * 1.1, py = y * Hc + bob;
      ctx.globalAlpha = A * .25; ctx.drawImage(softBlob('10,40,50'), px - w * .55, py - h * .2, w * 1.1, h * .9); ctx.globalAlpha = A; ctx.drawImage(LP, px - w / 2, py - h / 2, w, h); }
    for (const [x, y, s, ph] of [[.085, .895, 1, .2], [.91, .925, .85, 3.1]]) { const w = Wc * .075 * s, bob = Math.sin(t * 1.3 + ph) * Hc * .0015; ctx.globalAlpha = A; ctx.drawImage(LF, x * Wc - scPar * Wc * .03 * 1.1 - w / 2, y * Hc + bob - w * .62, w, w * .75); } } // and a water lily on each side
  for (const d of L) { const w = Wc * (.05 + .2 * d.f) * d.s, px = d.u * Wc - scPar * Wc * .03 * (.4 + .8 * d.f), py = d.y * Hc, per = .2 + .16 * d.f; // the duck holds still: the water shows it moving
    ctx.globalAlpha = A * .16; ctx.drawImage(softBlob('20,50,70'), px - w * .55, py - w * .05, w * 1.1, w * .2); /* its shadow on the water */
    ctx.save(); ctx.globalCompositeOperation = 'screen'; ctx.lineCap = 'round';
    const sx = px - d.dir * w * .42, sy = py + w * .015, Lw = w * 3.2, tn = .36; // the wake: two arms of wavelets spreading back from its tail at about 20 degrees, travelling out and fading (a Kelvin wake), in perspective on the water
    ctx.globalCompositeOperation = 'source-over'; const dr = d.dir, Lw2 = w * 2.5, DV = [Math.cos(.52), Math.sin(.52)]; // the wake, as the icon and an anime background paint it: crisp, tapered crests riding out along the two arms of a Kelvin V (about 19.5 degrees), each with a shadowed trough under it, curved waves across the V behind, broken foam at the stern
    const crest = (x, y, cx, cy, len, th, al) => { // one wave crest: a short tapered crescent; its trough a darker line just below
      const x0 = x - cx * len * .45, y0 = y - cy * len * .45, x1 = x + cx * len * .55, y1 = y + cy * len * .55, mx = x + dr * len * .16, my = y; // bowed forward, toward the duck
      ctx.globalAlpha = al * .5; ctx.strokeStyle = 'rgba(22,70,118,.55)'; ctx.lineWidth = th * 1.15; ctx.beginPath(); ctx.moveTo(x0, y0 + th * .9); ctx.quadraticCurveTo(mx, my + th * .9, x1, y1 + th * .9); ctx.stroke();
      ctx.globalAlpha = al; ctx.strokeStyle = 'rgba(248,253,255,1)'; ctx.lineWidth = th; ctx.beginPath(); ctx.moveTo(x0, y0); ctx.quadraticCurveTo(mx, my, x1, y1); ctx.stroke();
      ctx.lineWidth = th * .45; ctx.globalAlpha = al * .8; ctx.beginPath(); ctx.moveTo(x0 - cx * len * .25, y0 - cy * len * .25); ctx.lineTo(x0, y0); ctx.stroke(); }; // its thin, fading tip
    const N = 10, ph = (t * (.32 + .1 * d.f) + d.i * .37) % 1;
    for (const sd of [-1, 1]) { const ex = sx - dr * Lw2, ey = sy + sd * Lw2 * .354 * per * 1.5, gl = ctx.createLinearGradient(sx, sy, ex, ey); gl.addColorStop(0, 'rgba(248,253,255,.55)'); gl.addColorStop(.6, 'rgba(248,253,255,.18)'); gl.addColorStop(1, 'rgba(248,253,255,0)'); // the arm itself: a fine line the crests ride along
      ctx.globalAlpha = A; ctx.strokeStyle = gl; ctx.lineWidth = Math.max(.7, w * .008); ctx.beginPath(); ctx.moveTo(sx, sy); ctx.lineTo(ex, ey); ctx.stroke(); }
    for (const sd of [-1, 1]) for (let k = 0; k < N; k++) { const q = (k + ph) / N, s0 = q * Lw2, x = sx - dr * s0, y = sy + sd * s0 * .354 * per * 1.5; // along the arm, travelling out and fading
      const fade = Math.min(1, q / .08) * Math.pow(1 - q, 1.4), cx = -dr * DV[0], cy = sd * DV[1] * per * 1.5, cl = Math.hypot(cx, cy); if (fade < .02) continue;
      crest(x, y, cx / cl, cy / cl, w * (.08 + .12 * q), Math.max(.8, w * (.022 - .01 * q)), A * .95 * fade); }
    for (let k = 0; k < 4; k++) { const q = (k + ph) / 4, s0 = q * Lw2 * .62, x = sx - dr * (s0 + w * .1), hw = s0 * .354 * per * 1.5 * .72, fade = Math.min(1, q / .15) * Math.pow(1 - q, 1.6); if (fade < .02 || hw < 1) continue; // transverse waves curving across the V
      ctx.globalAlpha = A * .5 * fade; ctx.strokeStyle = 'rgba(248,253,255,1)'; ctx.lineWidth = Math.max(.8, w * .011); ctx.beginPath(); ctx.moveTo(x - dr * hw * .25, sy - hw); ctx.quadraticCurveTo(x + dr * hw * .3, sy, x - dr * hw * .25, sy + hw); ctx.stroke(); }
    for (let k = 0; k < 7; k++) { const q = ((t * .9 + k / 7 + d.i * .3) % 1), fx = sx - dr * q * w * .7, fy = sy + Math.sin(k * 2.3 + d.i) * w * .05 * q * per * 1.5, r0 = w * (.028 + .02 * ((k * 37) % 5) / 5) * (1 - q * .6); // foam at the stern: little flat white flecks breaking up as they drift back
      ctx.globalAlpha = A * .9 * (1 - q); ctx.fillStyle = 'rgba(250,254,255,1)'; ctx.beginPath(); ctx.ellipse(fx, fy, r0, r0 * .45, 0, 0, 7); ctx.fill(); }
    ctx.globalCompositeOperation = 'screen';
    const bx = px + d.dir * w * .38, fl = .8 + .2 * Math.sin(t * 5 + d.i); // the bow wave, a bright crescent pushed up at its front
    ctx.globalAlpha = A * .8 * fl; ctx.strokeStyle = 'rgba(240,255,252,.95)'; ctx.lineWidth = Math.max(1.2, w * .022);
    ctx.beginPath(); ctx.ellipse(bx - d.dir * w * .04, sy, w * .12, w * .12 * per * 2.2, 0, d.dir > 0 ? -1.3 : Math.PI - 1.3 + 2.6 - 2.6, d.dir > 0 ? 1.3 : Math.PI + 1.3); ctx.stroke();
    ctx.globalAlpha = A * .35; ctx.lineWidth = Math.max(1, w * .012); ctx.beginPath(); ctx.ellipse(bx + d.dir * w * .05, sy, w * .2, w * .2 * per * 2.2, 0, d.dir > 0 ? -1.1 : Math.PI - 1.1, d.dir > 0 ? 1.1 : Math.PI + 1.1); ctx.stroke(); // and a softer ripple ahead of it
    ctx.restore();
    DS(px, py, w, d.dir, A, false); }
  for (const sd of [-1, 1]) for (let j = 0; j < 9; j++) { // reeds at the water's edge in the near corners, swaying (their tops stay below the balls)
    const h1 = (Math.sin(j * 12.9898 + sd * 7) * 43758.5453 % 1 + 1) % 1, bx = (sd < 0 ? .01 + j * .012 : .99 - j * .012) * Wc - scPar * Wc * .03 * 1.3, hh = Hc * (.07 + .07 * h1) * (1 - j * .05), by = Hc * 1.01;
    const sw = Math.sin(t * .9 + j * .8 + sd) * Hc * .006 * (hh / (Hc * .1)), lean = -sd * Hc * .012 * (.3 + h1), tx = bx + lean + sw, ty = by - hh, wd = Wc * (.0045 + .002 * h1);
    const gr = ctx.createLinearGradient(bx, by, tx, ty); gr.addColorStop(0, 'rgb(48,92,58)'); gr.addColorStop(1, j % 3 ? 'rgb(126,170,84)' : 'rgb(150,184,96)'); ctx.fillStyle = gr; ctx.globalAlpha = A;
    ctx.beginPath(); ctx.moveTo(bx - wd, by); ctx.quadraticCurveTo(bx + lean * .3, by - hh * .5, tx, ty); ctx.quadraticCurveTo(bx + lean * .3 + wd * .6, by - hh * .5, bx + wd, by); ctx.fill();
    if (j % 4 === 1) { const ky = by - hh * .82, kx = bx + (lean + sw) * .82 + lean * .0; ctx.fillStyle = 'rgb(122,78,48)'; ctx.beginPath(); ctx.ellipse(kx, ky, wd * 1.25, hh * .1, (lean + sw) / hh * .8, 0, 6.3); ctx.fill(); } } // and a cattail or two
  ctx.restore(); ctx.globalAlpha = 1; ctx.globalCompositeOperation = 'source-over'; }
