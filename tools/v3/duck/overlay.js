(a) => { /* the ducks: rubber ducks swimming on the lake, clean and simple: a mother leading three ducklings across, a pair far off going the other
   way, one close by. Each bobs and rocks on the swell, with a soft reflection wobbling beneath it, a meniscus of light at the waterline, a faint
   wake opening behind it and rings spreading round it. The duck itself is drawn once, in detail (glossy yellow vinyl, an orange bill, a bright eye) */
  if (a <= .004) return;
  const A = a * clamp01(skyE * 1.15); if (A <= .004) return;
  const Wc = cv.width, Hc = cv.height, z = 1 + .04 * camZ(), HZ = .6;
  // draws the rubber duck in the reference's own coordinates (559x548 frame), body above the water and the submerged part faint below
  // draws the rubber duck in the reference's own coordinates (559x548 frame), body above the water and the submerged part faint below
  const drawDuck = (G, under) => {
    const W2 = 1118, H2 = 1096, mk = () => { const c = document.createElement('canvas'); c.width = W2; c.height = H2; const x = c.getContext('2d'); x.scale(2, 2); return [c, x]; };
    const [D, g] = mk();
    const Y = '#f6dd83', LIT = '#fbeaa8', SH = '#ebc874', SH2 = '#e2ba64', LINE = 'rgba(176,124,60,.95)';
    const BP = [[120, 150], [160, 156], [200, 155], [240, 153], [280, 155], [310, 160], [380, 196], [440, 238], [452, 262], [456, 285], [455, 303], [449, 321], [438, 341], [410, 359], [362, 369], [310, 367], [258, 362], [202, 352], [160, 339], [128, 321], [109, 300], [99, 280], [93, 260], [91, 240], [92, 220], [95, 200], [101, 180], [108, 163]]; // the silhouette, traced from the reference
    const body = (c, dx = 0, dy = 0) => { const n = BP.length; c.beginPath(); c.moveTo(BP[0][0] + dx, BP[0][1] + dy);
      for (let i = 0; i < n; i++) { const p0 = BP[(i - 1 + n) % n], p1 = BP[i], p2 = BP[(i + 1) % n], p3 = BP[(i + 2) % n];
        c.bezierCurveTo(p1[0] + (p2[0] - p0[0]) / 6 + dx, p1[1] + (p2[1] - p0[1]) / 6 + dy, p2[0] - (p3[0] - p1[0]) / 6 + dx, p2[1] - (p3[1] - p1[1]) / 6 + dy, p2[0] + dx, p2[1] + dy); } c.closePath(); };
    const HX = 392, HY = 152, HR = 93, head = (c, r = HR, dx = 0, dy = 0) => { c.beginPath(); c.arc(HX + dx, HY + dy, r, 0, 7); };
    const cel = (shape, fill, ux, uy, d1, d2) => { // a cel shade along one edge of a shape: the shape, minus itself shifted along (ux, uy), its inner edge feathered from d1 to d2
      const [L, c] = mk(); c.fillStyle = fill; shape(c, 0, 0); c.fill(); c.globalCompositeOperation = 'destination-out'; const n = 6;
      for (let k = 0; k < n; k++) { const d = d1 + (d2 - d1) * k / (n - 1); c.globalAlpha = 1 / (n - k); shape(c, ux * d, uy * d); c.fill(); }
      g.drawImage(L, 0, 0, 559, 548); };
    const bodyS = (c, dx, dy) => body(c, dx, dy), headS = (c, dx, dy) => head(c, HR, dx, dy);
    // the body: a flat base; the top of the back lit; the rear and the waterline in warm shade
    g.fillStyle = Y; body(g); g.fill();
    cel(bodyS, LIT, 0, 1, 26, 50);                                   // the top of the back, seen a little from above, catches the light
    cel(bodyS, SH, 1, 0, 14, 30);                                    // a soft shade along the rear
    cel(bodyS, SH, 0, -1, 18, 34);                                   // the band of shade along the waterline
    g.save(); body(g); g.clip();
    g.fillStyle = Y; g.globalAlpha = 1; // the head's shade on the chest: a clean crescent below it
    { const [L, c] = mk(); c.fillStyle = SH2; c.beginPath(); c.ellipse(406, 240, 84, 42, -.08, 0, 7); c.fill(); c.globalCompositeOperation = 'destination-out'; for (let k = 0; k < 6; k++) { c.globalAlpha = 1 / (6 - k); head(c, HR + 6 - k * 1.5, -4 + k, -10 + k * 2); c.fill(); } g.globalAlpha = .55; g.drawImage(L, 0, 0, 559, 548); g.globalAlpha = 1; }
    g.fillStyle = 'rgba(214,150,80,.5)'; g.beginPath(); g.ellipse(438, 254, 40, 8, -.15, 0, 7); g.fill(); // the bill's shadow on the chest
    // the wing: a lighter rounded shape, its top edge catching the light, two feather lines at its tip
    g.fillStyle = 'rgba(251,236,170,.22)'; g.beginPath(); g.moveTo(150, 250); g.bezierCurveTo(190, 236, 240, 238, 270, 252); g.bezierCurveTo(250, 270, 230, 300, 210, 334); g.bezierCurveTo(186, 318, 164, 290, 150, 250); g.fill();
    g.lineCap = 'round'; g.strokeStyle = 'rgba(255,252,232,.95)'; g.lineWidth = 2.6; g.beginPath(); g.moveTo(152, 250); g.bezierCurveTo(190, 236, 240, 238, 268, 252); g.stroke();
    g.strokeStyle = 'rgba(206,160,82,.5)'; g.lineWidth = 1.6; g.beginPath(); g.moveTo(152, 254); g.bezierCurveTo(164, 292, 186, 318, 210, 334); g.stroke();
    for (const [x0, y0, x1, y1, x2, y2] of [[176, 262, 184, 290, 200, 312], [196, 262, 206, 286, 222, 304]]) { g.beginPath(); g.moveTo(x0, y0); g.quadraticCurveTo(x1, y1, x2, y2); g.stroke(); }
    g.restore();
    g.strokeStyle = LINE; g.lineWidth = 2.2; g.lineJoin = 'round'; body(g); g.stroke(); // the line art
    // the head: flat base, lit upper left, shade toward the lower right
    g.fillStyle = Y; head(g); g.fill();
    g.save(); head(g); g.clip();
    { const [L, c] = mk(); c.fillStyle = LIT; head(c, HR * .78, -18, -20); c.fill(); g.globalAlpha = .0; g.globalAlpha = 1; } 
    cel(headS, SH, -.7, -.7, 16, 34);                                // the shade round its lower right
    cel(headS, LIT, .6, .75, 20, 40);                                // the light round its upper left
    g.fillStyle = '#4a3b33'; g.beginPath(); g.ellipse(494, 144, 9, 15, 0, 0, 7); g.fill(); // the far eye, just showing past the head
    g.restore();
    g.strokeStyle = LINE; g.lineWidth = 2.2; g.beginPath(); g.arc(HX, HY, HR, Math.PI * .74, Math.PI * 2.23); g.stroke(); // its line, stopping where it meets the body
    // the bill: flat coral, a darker lower edge, a slightly lighter top
    const bill = (c) => { c.beginPath(); c.moveTo(383, 236); c.bezierCurveTo(408, 214, 440, 197, 470, 192); c.bezierCurveTo(492, 189, 506, 200, 508, 212); c.bezierCurveTo(500, 232, 480, 244, 455, 248); c.bezierCurveTo(430, 251, 405, 248, 383, 236); c.closePath(); };
    g.fillStyle = '#dd8c5f'; bill(g); g.fill();
    g.save(); bill(g); g.clip(); g.fillStyle = '#c4714f'; g.beginPath(); g.moveTo(380, 240); g.bezierCurveTo(430, 243, 474, 236, 512, 214); g.lineTo(512, 260); g.lineTo(380, 260); g.closePath(); g.fill();
    g.fillStyle = 'rgba(240,172,126,.6)'; g.beginPath(); g.moveTo(420, 214); g.bezierCurveTo(440, 202, 465, 196, 490, 197); g.bezierCurveTo(470, 205, 446, 211, 420, 214); g.fill(); g.restore();
    g.strokeStyle = 'rgba(158,82,56,.85)'; g.lineWidth = 1.8; bill(g); g.stroke();
    // the eye: dark brown, deepest at the top, one clean catchlight
    { const eg = g.createLinearGradient(0, 166, 0, 208); eg.addColorStop(0, '#1f1714'); eg.addColorStop(1, '#4e3a2e'); g.fillStyle = eg; g.beginPath(); g.ellipse(363, 187, 16.5, 21.5, 0, 0, 7); g.fill(); }
    g.fillStyle = '#ffffff'; g.beginPath(); g.ellipse(356, 179, 5.5, 7, -.2, 0, 7); g.fill();
    const drop = (x, y, r) => { g.fillStyle = 'rgba(255,255,255,.95)'; g.beginPath(); g.ellipse(x, y, r * .8, r, 0, 0, 7); g.fill(); g.strokeStyle = 'rgba(184,150,96,.7)'; g.lineWidth = 1; g.stroke(); };
    drop(325, 118, 3.2); drop(146, 213, 3); drop(258, 328, 2.6); drop(425, 312, 3); drop(484, 244, 3.2); drop(140, 254, 2);
    // composite: the hull under the water (soft, dark), a soft glow round the outside, then the clean duck
    if (under) { const [c2, h2] = [document.createElement('canvas'), null]; c2.width = 70; c2.height = 69; const x2 = c2.getContext('2d'); x2.scale(70 / 559, 69 / 548); x2.fillStyle = under; body(x2, 0, 24); x2.fill(); G.save(); G.globalAlpha = .8; G.imageSmoothingEnabled = true; G.drawImage(c2, 0, 0, 559, 548); G.restore(); }
    { const s = document.createElement('canvas'); s.width = 32; s.height = 31; const x = s.getContext('2d'); x.scale(32 / 559, 31 / 548); x.fillStyle = 'rgb(255,248,214)'; body(x); x.fill(); head(x, 98); x.fill();
      G.save(); G.imageSmoothingEnabled = true; G.globalAlpha = .14; G.drawImage(s, -20, -22, 599, 590); G.restore(); }
    G.drawImage(D, 0, 0, 559, 548); };
  /* the rubber duck, after the reference: traced from it and drawn in its own frame (559 x 548), cropped to the duck and rendered once at 2x */
  const DK = sprite('duck11', 870, 720, g => { g.scale(2, 2); g.translate(-80, -50); drawDuck(g, 'rgb(18,56,76)'); });
  const DS = (px, py, w, dir, al, refl) => { const h = w * 360 / 435, wl = h * 302 / 360; ctx.save(); ctx.translate(px, py); ctx.scale(dir, refl ? -.82 : 1); ctx.globalAlpha = al;
    ctx.drawImage(DK, -w * .444, -wl, w, h); ctx.restore(); }; // the waterline at py, the body centred on px
  const D = [[.78, .022, 1, .1, 1], [.78, .022, 1, .1 - .085, .55], [.78, .022, 1, .1 - .15, .5], [.78, .022, 1, .1 - .205, .52], [.665, .009, -1, .55, .66], [.675, .009, -1, .64, .62], [.92, .007, 1, .9, 1.15]]; // [where on the water, speed, direction, start, size]: a mother and three ducklings, a far pair, one close by
  const L = D.map((d, i) => { const [y, sp, dir, x0, s] = d, f = (y - HZ) / (1 - HZ); let u = ((x0 + t * sp * dir) % 1.5 + 1.5) % 1.5 - .25; return { i, y, dir, s, u, f }; }).sort((p, q) => p.y - q.y);
  ctx.save(); ctx.setTransform(z, 0, 0, z, Wc * .5 * (1 - z), Hc * .62 * (1 - z));
  for (const d of L) { const w = Wc * (.05 + .2 * d.f) * d.s, px = d.u * Wc - scPar * Wc * .03 * (.4 + .8 * d.f), bob = Math.sin(t * 1.7 + d.i * 1.3) * w * .025, py = d.y * Hc + bob, rk = Math.sin(t * 1.25 + d.i * 2.1) * .045;
    ctx.globalAlpha = A * .16; ctx.drawImage(softBlob('20,50,70'), px - w * .55, py - w * .05, w * 1.1, w * .2); /* its shadow on the water */
    ctx.save(); ctx.globalCompositeOperation = 'screen'; ctx.lineCap = 'round'; /* the wake opening behind it, and rings spreading round it */
    for (let j = 0; j < 2; j++) { const q = (t * .35 + d.i * .37 + j * .5) % 1, rx = w * (.5 + .6 * q); ctx.globalAlpha = A * .7 * (1 - q) * Math.min(1, q * 5); ctx.strokeStyle = 'rgba(225,255,245,.95)'; ctx.lineWidth = Math.max(1, w * .016); for (const [a0, a1] of [[.15, .9], [1.25, 1.75], [2.1, 2.95], [3.4, 4.1], [4.6, 5.6]]) { ctx.beginPath(); ctx.ellipse(px, py + w * .02, rx, rx * .2, 0, a0, a1); ctx.stroke(); } } // rings of light spreading round it, broken into arcs as in the reference
    ctx.restore();
    ctx.save(); ctx.globalCompositeOperation = 'screen'; for (let k = 0; k < 3; k++) { const q = (t * 1.6 + k / 3 + d.i * .3) % 1; ctx.globalAlpha = A * .3 * (1 - q); ctx.drawImage(softBlob('240,250,255'), px - d.dir * (w * .4 + q * w * .35) - w * .05, py - w * .02 + q * w * .01, w * (.1 + q * .1), w * .05); } /* little splashes from its paddling feet, left behind it */
    ctx.restore();
    ctx.save(); ctx.translate(px, py); ctx.rotate(rk); DS(0, 0, w, d.dir, A, false); ctx.restore(); }
  ctx.restore(); ctx.globalAlpha = 1; ctx.globalCompositeOperation = 'source-over'; }
