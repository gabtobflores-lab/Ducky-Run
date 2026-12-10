(a) => { /* the ducks: rubber ducks swimming on the lake, clean and simple: a mother leading three ducklings across, a pair far off going the other
   way, one close by. Each bobs and rocks on the swell, with a soft reflection wobbling beneath it, a meniscus of light at the waterline, a faint
   wake opening behind it and rings spreading round it. The duck itself is drawn once, in detail (glossy yellow vinyl, an orange bill, a bright eye) */
  if (a <= .004) return;
  const A = a * clamp01(skyE * 1.15); if (A <= .004) return;
  const Wc = cv.width, Hc = cv.height, z = 1 + .04 * camZ(), HZ = .6;
  // draws the rubber duck in the reference's own coordinates (559x548 frame), body above the water and the submerged part faint below
  const drawDuck = (g, under) => { // (g is reassigned briefly to draw the hull on a small canvas)
    const Y = '#f6dd83', OUT = 'rgba(196,146,74,.75)';
    const BP = [[120, 150], [160, 156], [200, 155], [240, 153], [280, 155], [310, 160], [380, 196], [440, 238], [452, 262], [456, 285], [455, 303], [449, 321], [438, 341], [410, 359], [362, 369], [310, 367], [258, 362], [202, 352], [160, 339], [128, 321], [109, 300], [99, 280], [93, 260], [91, 240], [92, 220], [95, 200], [101, 180], [108, 163]]; // the silhouette, traced from the reference
    const body = () => { const n = BP.length; g.beginPath(); g.moveTo(BP[0][0], BP[0][1]); // a smooth curve through the traced points (Catmull-Rom)
      for (let i = 0; i < n; i++) { const p0 = BP[(i - 1 + n) % n], p1 = BP[i], p2 = BP[(i + 1) % n], p3 = BP[(i + 2) % n];
        g.bezierCurveTo(p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6, p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6, p2[0], p2[1]); } g.closePath(); };
    if (under) { const c2 = document.createElement('canvas'); c2.width = 70; c2.height = 69; const h2 = c2.getContext('2d'); h2.scale(70 / 559, 69 / 548); h2.translate(0, 24); h2.fillStyle = under; const gg = g; g = h2; body(); g.fill(); g = gg; g.save(); g.globalAlpha = .8; g.imageSmoothingEnabled = true; g.drawImage(c2, 0, 0, 559, 548); g.restore(); } // the hull under the water, seen soft and dark through it
    g.fillStyle = Y; body(); g.fill();
    g.save(); body(); g.clip();
    let q = g.createLinearGradient(0, 330, 0, 372); q.addColorStop(0, 'rgba(200,170,92,0)'); q.addColorStop(.6, 'rgba(196,166,90,.3)'); q.addColorStop(1, 'rgba(120,130,78,.75)'); g.fillStyle = q; g.fillRect(0, 0, 559, 548); // shade along the waterline
    q = g.createRadialGradient(400, 262, 10, 400, 262, 90); q.addColorStop(0, 'rgba(222,178,90,.55)'); q.addColorStop(1, 'rgba(222,178,90,0)'); g.fillStyle = q; g.save(); g.translate(400, 262); g.scale(1, .45); g.translate(-400, -262); g.fillRect(250, 100, 300, 330); g.restore(); // the head's soft shadow on the chest
    q = g.createRadialGradient(160, 200, 5, 160, 200, 110); q.addColorStop(0, 'rgba(252,236,170,.14)'); q.addColorStop(1, 'rgba(252,236,170,0)'); g.fillStyle = q; g.fillRect(0, 0, 559, 548); // a soft light on the back
    g.lineCap = 'round'; // the wing: a light fold along its top and two soft grooves curving down
    g.strokeStyle = 'rgba(253,240,186,.7)'; g.lineWidth = 3; g.beginPath(); g.moveTo(150, 250); g.bezierCurveTo(185, 238, 230, 238, 268, 252); g.stroke();
    g.strokeStyle = 'rgba(222,182,100,.5)'; g.lineWidth = 2.2; // three short feathers fanning down from the wing's tip
    for (const [x0, y0, x1, y1, x2, y2] of [[154, 256, 156, 282, 166, 306], [170, 258, 176, 286, 190, 312], [188, 258, 196, 284, 212, 304]]) { g.beginPath(); g.moveTo(x0, y0); g.quadraticCurveTo(x1, y1, x2, y2); g.stroke(); }
    g.strokeStyle = 'rgba(253,240,186,.5)'; g.lineWidth = 1.5; for (const [x0, y0, x1, y1, x2, y2] of [[158, 256, 160, 280, 170, 302], [174, 258, 180, 284, 193, 308]]) { g.beginPath(); g.moveTo(x0 + 3, y0); g.quadraticCurveTo(x1 + 3, y1, x2 + 3, y2); g.stroke(); }
    g.restore();
    g.save(); g.beginPath(); g.rect(0, 0, 559, 318); g.clip(); g.strokeStyle = OUT; g.lineWidth = 2.6; body(); g.stroke(); g.restore(); // a thin warm outline, as drawn, fading out toward the water
    g.save(); g.beginPath(); g.rect(0, 318, 559, 40); g.clip(); g.strokeStyle = 'rgba(196,146,74,.3)'; g.lineWidth = 2.4; body(); g.stroke(); g.restore();
    q = g.createRadialGradient(360, 110, 10, 395, 150, 100); q.addColorStop(0, '#f8e294'); q.addColorStop(.6, Y); q.addColorStop(1, '#efd176'); g.fillStyle = q; g.beginPath(); g.arc(392, 152, 93, 0, 7); g.fill(); // the big round head
    g.save(); g.beginPath(); g.arc(392, 152, 93, 0, 7); g.clip();
    q = g.createLinearGradient(0, 190, 0, 250); q.addColorStop(0, 'rgba(224,182,96,0)'); q.addColorStop(1, 'rgba(224,182,96,.35)'); g.fillStyle = q; g.fillRect(290, 150, 210, 110); // its underside a little deeper
    g.fillStyle = '#4a3b33'; g.beginPath(); g.ellipse(494, 144, 9, 15, 0, 0, 7); g.fill(); // the far eye, just showing past the head
    g.restore();
    g.fillStyle = 'rgba(214,168,84,.4)'; g.save(); g.beginPath(); g.rect(0, 0, 559, 548); g.arc(392, 152, 93, 0, 7, true); g.clip('evenodd'); g.clip(); for (let k = 0; k < 4; k++) { g.globalAlpha = .35; g.beginPath(); g.ellipse(396, 236 + k * 5, 86 - k * 9, 18 + k * 2, 0, 0, 7); g.fill(); } g.globalAlpha = 1; g.restore(); // the head's soft shadow, hugging it where it meets the chest
    g.strokeStyle = OUT; g.lineWidth = 2.6; g.beginPath(); g.arc(392, 152, 93, Math.PI * .74, Math.PI * 2.23); g.stroke(); // its outline, stopping where it meets the body
    const bill = () => { g.beginPath(); g.moveTo(383, 236); g.bezierCurveTo(408, 214, 440, 197, 470, 192); g.bezierCurveTo(492, 189, 506, 200, 508, 212); g.bezierCurveTo(500, 232, 480, 244, 455, 248); g.bezierCurveTo(430, 251, 405, 248, 383, 236); g.closePath(); };
    g.fillStyle = '#dc8c5e'; bill(); g.fill(); // the bill: flat and coral, one piece
    g.save(); bill(); g.clip(); g.fillStyle = '#c06e4e'; g.beginPath(); g.moveTo(380, 240); g.bezierCurveTo(430, 243, 474, 236, 512, 214); g.lineTo(512, 260); g.lineTo(380, 260); g.closePath(); g.fill(); // its lower edge, a darker band
    g.fillStyle = 'rgba(240,170,124,.5)'; g.beginPath(); g.moveTo(420, 214); g.bezierCurveTo(440, 202, 465, 196, 490, 197); g.bezierCurveTo(470, 205, 446, 211, 420, 214); g.fill(); g.restore(); // a slightly lighter top
    g.strokeStyle = 'rgba(160,84,58,.7)'; g.lineWidth = 2; bill(); g.stroke();
    g.fillStyle = '#2e2420'; g.beginPath(); g.ellipse(363, 187, 16.5, 21.5, 0, 0, 7); g.fill(); g.strokeStyle = 'rgba(90,60,40,.6)'; g.lineWidth = 1.5; g.stroke(); // the eye
    g.fillStyle = '#ffffff'; g.beginPath(); g.ellipse(356, 180, 5.5, 7, -.2, 0, 7); g.fill(); // its catchlight
    const drop = (x, y, r) => { g.fillStyle = 'rgba(255,255,255,.9)'; g.beginPath(); g.ellipse(x, y, r * .8, r, 0, 0, 7); g.fill(); g.strokeStyle = 'rgba(190,160,110,.6)'; g.lineWidth = 1; g.stroke(); };
    drop(325, 118, 3.2); drop(146, 213, 3); drop(258, 328, 2.6); drop(425, 312, 3); drop(484, 244, 3.2); drop(140, 254, 2); };
  /* the rubber duck, after the reference: traced from it and drawn in its own frame (559 x 548), cropped to the duck and rendered once at 2x */
  const DK = sprite('duck8', 870, 720, g => { g.scale(2, 2); g.translate(-80, -50); drawDuck(g, 'rgb(18,56,76)'); });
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
