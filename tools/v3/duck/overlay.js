(a) => { /* the ducks: rubber ducks swimming on the lake, clean and simple: a mother leading three ducklings across, a pair far off going the other
   way, one close by. Each bobs and rocks on the swell, with a soft reflection wobbling beneath it, a meniscus of light at the waterline, a faint
   wake opening behind it and rings spreading round it. The duck itself is drawn once, in detail (glossy yellow vinyl, an orange bill, a bright eye) */
  if (a <= .004) return;
  const A = a * clamp01(skyE * 1.15); if (A <= .004) return;
  const Wc = cv.width, Hc = cv.height, z = 1 + .04 * camZ(), HZ = .6;
  const DK = sprite('duck6', 480, 400, g => { g.scale(2, 2); const WL = 162; /* after the reference: a soft anime rubber duck, pale lemon yellow, gently shaded, no gloss; drawn at 2x */
    const Y0 = '#fbeea0', Y1 = '#f6e283', Y2 = '#e8cd62', Y3 = '#d4b44c';
    const bodyP = () => { g.beginPath(); g.moveTo(38, 172); g.bezierCurveTo(22, 150, 18, 112, 28, 82); g.bezierCurveTo(36, 76, 48, 84, 60, 90); /* the tail, rising to a soft point */
      g.bezierCurveTo(96, 80, 156, 82, 190, 100); g.bezierCurveTo(222, 116, 224, 160, 206, 184); g.bezierCurveTo(160, 198, 80, 198, 38, 172); g.closePath(); }; /* a full, round body */
    g.save(); g.beginPath(); g.rect(0, WL, 240, 60); g.clip(); g.globalAlpha = .38; /* the part under the water, seen faintly through it */
    g.fillStyle = '#c9cf8a'; bodyP(); g.fill(); g.globalAlpha = 1; g.restore();
    g.save(); g.beginPath(); g.rect(0, 0, 240, WL); g.clip();
    let gr = g.createLinearGradient(0, 82, 0, WL); gr.addColorStop(0, Y0); gr.addColorStop(.45, Y1); gr.addColorStop(1, Y2); g.fillStyle = gr; bodyP(); g.fill();
    g.save(); bodyP(); g.clip();
    const sh = g.createRadialGradient(150, 175, 10, 140, 170, 90); sh.addColorStop(0, 'rgba(196,160,60,.55)'); sh.addColorStop(1, 'rgba(196,160,60,0)'); g.fillStyle = sh; g.fillRect(0, 0, 240, WL); /* soft shade under its chest */
    const lt = g.createRadialGradient(80, 104, 4, 90, 112, 60); lt.addColorStop(0, 'rgba(255,252,226,.75)'); lt.addColorStop(1, 'rgba(255,252,226,0)'); g.fillStyle = lt; g.fillRect(0, 0, 240, WL); /* soft light along its back */
    g.restore();
    g.strokeStyle = 'rgba(214,180,80,.7)'; g.lineWidth = 2.2; g.lineCap = 'round'; /* the wing: a few soft strokes, as drawn */
    g.beginPath(); g.moveTo(74, 112); g.bezierCurveTo(98, 104, 128, 108, 142, 122); g.stroke();
    g.lineWidth = 1.8; g.beginPath(); g.moveTo(88, 124); g.bezierCurveTo(100, 134, 108, 146, 110, 156); g.stroke(); g.beginPath(); g.moveTo(102, 120); g.bezierCurveTo(116, 130, 124, 142, 126, 154); g.stroke();
    g.strokeStyle = 'rgba(255,253,236,.8)'; g.lineWidth = 1.6; g.beginPath(); g.moveTo(76, 109); g.bezierCurveTo(98, 101, 126, 105, 140, 118); g.stroke();
    g.restore();
    g.fillStyle = 'rgba(205,172,70,.45)'; g.beginPath(); g.ellipse(158, 110, 36, 10, 0, 0, 7); g.fill(); /* the soft shadow the head casts on the body */
    gr = g.createRadialGradient(150, 42, 6, 160, 62, 48); gr.addColorStop(0, '#fdf3b4'); gr.addColorStop(.55, Y1); gr.addColorStop(1, Y2); g.fillStyle = gr; g.beginPath(); g.arc(160, 64, 44, 0, 7); g.fill();   /* the big round head, sunk a little into the body */
    g.save(); g.beginPath(); g.arc(160, 64, 44, 0, 7); g.clip(); const hs2 = g.createLinearGradient(0, 72, 0, 110); hs2.addColorStop(0, 'rgba(200,166,66,0)'); hs2.addColorStop(1, 'rgba(200,166,66,.4)'); g.fillStyle = hs2; g.fillRect(110, 20, 110, 110); g.restore();
    g.fillStyle = 'rgba(40,30,20,.25)'; g.beginPath(); g.ellipse(203, 56, 2.5, 6, -.1, 0, 7); g.fill(); /* the far eye, just showing past the head */
    const bg = g.createLinearGradient(0, 78, 0, 100); bg.addColorStop(0, '#f39a6c'); bg.addColorStop(1, '#e0744a'); g.fillStyle = bg; /* the bill: flat and coral, a lighter top */
    g.beginPath(); g.moveTo(188, 76); g.bezierCurveTo(202, 68, 224, 68, 234, 76); g.bezierCurveTo(236, 84, 224, 90, 208, 91); g.bezierCurveTo(198, 91, 190, 88, 188, 84); g.closePath(); g.fill();
    g.fillStyle = 'rgba(250,186,150,.7)'; g.beginPath(); g.ellipse(212, 74, 15, 3, -.05, 0, 7); g.fill();
    g.strokeStyle = 'rgba(190,90,60,.45)'; g.lineWidth = 1.2; g.beginPath(); g.moveTo(192, 84); g.quadraticCurveTo(214, 86, 232, 80); g.stroke();
    g.fillStyle = '#1e1a18'; g.beginPath(); g.ellipse(178, 58, 6, 7.5, 0, 0, 7); g.fill(); /* the eye: small and dark, one bright catchlight */
    g.fillStyle = '#ffffff'; g.beginPath(); g.arc(176.2, 55.5, 2.2, 0, 7); g.fill();
    const drop = (x, y, r) => { g.fillStyle = 'rgba(255,255,255,.85)'; g.beginPath(); g.ellipse(x, y, r * .7, r, 0, 0, 7); g.fill(); g.fillStyle = 'rgba(200,170,80,.35)'; g.beginPath(); g.ellipse(x + r * .3, y + r * .4, r * .4, r * .5, 0, 0, 7); g.fill(); };
    drop(150, 34, 2.4); drop(72, 100, 1.8); drop(140, 140, 1.6); drop(122, 148, 1.3); drop(226, 92, 1.5); /* little drops of water on the vinyl */
    g.fillStyle = 'rgba(70,110,80,.3)'; g.fillRect(36, WL - 1.5, 176, 2); });
  const DS = (px, py, w, dir, al, refl) => { const h = w * 200 / 240, wl = h * 162 / 200; ctx.save(); ctx.translate(px, py); ctx.scale(dir, refl ? -.82 : 1); ctx.globalAlpha = al;
    ctx.drawImage(DK, -w / 2, -wl, w, h); ctx.restore(); };
  const D = [[.78, .022, 1, .1, 1], [.78, .022, 1, .1 - .085, .55], [.78, .022, 1, .1 - .15, .5], [.78, .022, 1, .1 - .205, .52], [.665, .009, -1, .55, .66], [.675, .009, -1, .64, .62], [.92, .007, 1, .9, 1.15]]; // [where on the water, speed, direction, start, size]: a mother and three ducklings, a far pair, one close by
  const L = D.map((d, i) => { const [y, sp, dir, x0, s] = d, f = (y - HZ) / (1 - HZ); let u = ((x0 + t * sp * dir) % 1.5 + 1.5) % 1.5 - .25; return { i, y, dir, s, u, f }; }).sort((p, q) => p.y - q.y);
  ctx.save(); ctx.setTransform(z, 0, 0, z, Wc * .5 * (1 - z), Hc * .62 * (1 - z));
  for (const d of L) { const w = Wc * (.05 + .2 * d.f) * d.s, px = d.u * Wc - scPar * Wc * .03 * (.4 + .8 * d.f), bob = Math.sin(t * 1.7 + d.i * 1.3) * w * .025, py = d.y * Hc + bob, rk = Math.sin(t * 1.25 + d.i * 2.1) * .045;
    ctx.globalAlpha = A * .16; ctx.drawImage(softBlob('20,50,70'), px - w * .55, py - w * .05, w * 1.1, w * .2); /* its shadow on the water */
    ctx.save(); ctx.globalCompositeOperation = 'screen'; ctx.lineCap = 'round'; /* the wake opening behind it, and rings spreading round it */
    for (let j = 0; j < 2; j++) { const q = (t * .35 + d.i * .37 + j * .5) % 1, rx = w * (.5 + .6 * q); ctx.globalAlpha = A * .7 * (1 - q) * Math.min(1, q * 5); ctx.strokeStyle = 'rgba(225,255,245,.95)'; ctx.lineWidth = Math.max(1, w * .016); for (const [a0, a1] of [[.15, .9], [1.25, 1.75], [2.1, 2.95], [3.4, 4.1], [4.6, 5.6]]) { ctx.beginPath(); ctx.ellipse(px, py + w * .02, rx, rx * .2, 0, a0, a1); ctx.stroke(); } } // rings of light spreading round it, broken into arcs as in the reference
    ctx.restore();
    for (let k = 0; k < 4; k++) { const wb = Math.sin(t * 2.3 + k * 1.7 + d.i) * w * .02; ctx.save(); ctx.beginPath(); ctx.rect(px - w, py + k * w * .1, w * 2, w * .1); ctx.clip(); DS(px + wb, py + w * .01, w, d.dir, A * .28 * (1 - k * .2), true); ctx.restore(); } /* its reflection, wobbling */
    ctx.save(); ctx.globalCompositeOperation = 'screen'; for (let k = 0; k < 3; k++) { const q = (t * 1.6 + k / 3 + d.i * .3) % 1; ctx.globalAlpha = A * .3 * (1 - q); ctx.drawImage(softBlob('240,250,255'), px - d.dir * (w * .4 + q * w * .35) - w * .05, py - w * .02 + q * w * .01, w * (.1 + q * .1), w * .05); } /* little splashes from its paddling feet, left behind it */
    ctx.restore();
    ctx.save(); ctx.translate(px, py); ctx.rotate(rk); DS(0, 0, w, d.dir, A, false); ctx.restore();

    ctx.save(); ctx.globalCompositeOperation = 'screen'; ctx.globalAlpha = A * .4; ctx.strokeStyle = 'rgba(240,250,255,.9)'; ctx.lineWidth = Math.max(1, w * .015); ctx.beginPath(); ctx.ellipse(px + d.dir * w * .02, py + w * .005, w * .4, w * .045, 0, .1, Math.PI - .1); ctx.stroke(); ctx.restore(); } /* the meniscus of light at the waterline */
  ctx.restore(); ctx.globalAlpha = 1; ctx.globalCompositeOperation = 'source-over'; }
