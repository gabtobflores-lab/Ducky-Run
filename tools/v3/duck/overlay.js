(a) => { /* the ducks: rubber ducks swimming on the lake, clean and simple: a mother leading three ducklings across, a pair far off going the other
   way, one close by. Each bobs and rocks on the swell, with a soft reflection wobbling beneath it, a meniscus of light at the waterline, a faint
   wake opening behind it and rings spreading round it. The duck itself is drawn once, in detail (glossy yellow vinyl, an orange bill, a bright eye) */
  if (a <= .004) return;
  const A = a * clamp01(skyE * 1.15); if (A <= .004) return;
  const Wc = cv.width, Hc = cv.height, z = 1 + .04 * camZ(), HZ = .6;
  const DK = sprite('duck4', 480, 400, g => { g.scale(2, 2); const WL = 162; /* drawn at 2x, so even the nearest duck stays crisp */
    g.save(); g.beginPath(); g.rect(0, 0, 240, WL); g.clip(); /* only what is above the water */
    const bodyP = () => { g.beginPath(); g.moveTo(44, 150); g.bezierCurveTo(30, 132, 26, 104, 34, 86); g.bezierCurveTo(40, 96, 50, 104, 62, 106); /* the perky tail */
      g.bezierCurveTo(86, 96, 150, 94, 186, 108); g.bezierCurveTo(212, 118, 214, 150, 200, 168); g.lineTo(44, 168); g.closePath(); }; /* a round, full chest at the front */
    let gr = g.createRadialGradient(108, 100, 6, 118, 128, 118); gr.addColorStop(0, '#fff4ad'); gr.addColorStop(.3, '#ffdc4e'); gr.addColorStop(.72, '#f8b51e'); gr.addColorStop(1, '#e08f10');
    g.fillStyle = gr; bodyP(); g.fill();
    g.save(); bodyP(); g.clip();
    g.beginPath(); g.moveTo(74, 122); g.bezierCurveTo(96, 100, 146, 102, 166, 124); g.bezierCurveTo(146, 140, 104, 144, 74, 122); /* the wing, embossed in the vinyl */
    const wg = g.createLinearGradient(0, 104, 0, 142); wg.addColorStop(0, 'rgba(255,250,200,.6)'); wg.addColorStop(1, 'rgba(214,138,10,.32)'); g.fillStyle = wg; g.fill(); g.strokeStyle = 'rgba(196,124,8,.32)'; g.lineWidth = 1.8; g.stroke();
    const bl = g.createLinearGradient(0, 126, 0, WL); bl.addColorStop(0, 'rgba(120,200,240,0)'); bl.addColorStop(1, 'rgba(90,170,220,.26)'); g.fillStyle = bl; g.fillRect(0, 0, 240, WL); /* the lake's blue light bouncing up onto its underside */
    g.globalCompositeOperation = 'screen'; const rl = g.createLinearGradient(0, 92, 0, 118); rl.addColorStop(0, 'rgba(200,230,255,.18)'); rl.addColorStop(1, 'rgba(200,230,255,0)'); g.fillStyle = rl; g.fillRect(0, 0, 240, WL); g.restore(); /* the sky's cool light along its back */
    g.save(); g.shadowColor = 'rgba(180,104,0,.5)'; g.shadowBlur = 14; g.shadowOffsetY = 7; g.fillStyle = '#ffd84a'; g.beginPath(); g.arc(160, 72, 38, 0, 7); g.fill(); g.restore(); /* the soft crease where the head sits on the body */
    gr = g.createRadialGradient(146, 56, 4, 158, 72, 46); gr.addColorStop(0, '#ffef8a'); gr.addColorStop(.45, '#ffd43e'); gr.addColorStop(1, '#eda012'); g.fillStyle = gr; g.beginPath(); g.arc(160, 72, 38, 0, 7); g.fill();
    g.save(); g.beginPath(); g.arc(160, 72, 38, 0, 7); g.clip(); g.globalCompositeOperation = 'screen'; const hr = g.createRadialGradient(140, 44, 30, 160, 72, 40); hr.addColorStop(0, 'rgba(200,230,255,0)'); hr.addColorStop(1, 'rgba(200,230,255,.16)'); g.fillStyle = hr; g.fillRect(100, 20, 120, 100); g.restore(); /* the sky's rim light round its head */
    const bg = g.createLinearGradient(0, 74, 0, 100); bg.addColorStop(0, '#ffb04a'); bg.addColorStop(1, '#e96512'); g.fillStyle = bg; /* the bill: a rounded upper bill over a smaller lower one */
    g.beginPath(); g.moveTo(186, 76); g.bezierCurveTo(204, 70, 226, 74, 228, 84); g.bezierCurveTo(226, 92, 204, 94, 188, 90); g.closePath(); g.fill();
    g.fillStyle = '#e2600f'; g.beginPath(); g.moveTo(188, 90); g.bezierCurveTo(204, 94, 218, 92, 220, 95); g.bezierCurveTo(214, 101, 198, 101, 189, 97); g.closePath(); g.fill();
    g.fillStyle = 'rgba(255,236,190,.65)'; g.beginPath(); g.ellipse(206, 78, 12, 2.6, -.08, 0, 7); g.fill(); g.fillStyle = 'rgba(150,50,0,.5)'; g.beginPath(); g.ellipse(214, 80, 1.6, 1, 0, 0, 7); g.fill(); /* a sheen and a nostril */
    g.fillStyle = '#1b1616'; g.beginPath(); g.ellipse(172, 61, 6.4, 8.6, .05, 0, 7); g.fill(); /* the eye, with its two catchlights */
    g.fillStyle = '#ffffff'; g.beginPath(); g.arc(170, 57, 2.7, 0, 7); g.fill(); g.globalAlpha = .65; g.beginPath(); g.arc(174, 65, 1.2, 0, 7); g.fill(); g.globalAlpha = 1;
    const hl = (x, y, rx, ry, r, al) => { g.save(); g.translate(x, y); g.rotate(r); g.scale(1, ry / rx); const q = g.createRadialGradient(0, 0, 0, 0, 0, rx); q.addColorStop(0, 'rgba(255,255,255,' + al + ')'); q.addColorStop(1, 'rgba(255,255,255,0)'); g.fillStyle = q; g.beginPath(); g.arc(0, 0, rx, 0, 7); g.fill(); g.restore(); };
    hl(146, 50, 15, 6.5, -.55, .8); hl(104, 100, 38, 6.5, -.1, .5); hl(40, 92, 8, 3.5, -1., .5); hl(196, 118, 10, 4, .6, .35); /* the gloss of the vinyl */
    g.restore();
    g.fillStyle = 'rgba(30,70,90,.35)'; g.fillRect(40, WL - 3, 170, 3); }); /* a fine dark line where it meets the water */
  const DS = (px, py, w, dir, al, refl) => { const h = w * 200 / 240, wl = h * 162 / 200; ctx.save(); ctx.translate(px, py); ctx.scale(dir, refl ? -.82 : 1); ctx.globalAlpha = al;
    ctx.drawImage(DK, -w / 2, -wl, w, h); ctx.restore(); };
  const D = [[.78, .022, 1, .1, 1], [.78, .022, 1, .1 - .085, .55], [.78, .022, 1, .1 - .15, .5], [.78, .022, 1, .1 - .205, .52], [.665, .009, -1, .55, .66], [.675, .009, -1, .64, .62], [.92, .007, 1, .9, 1.15]]; // [where on the water, speed, direction, start, size]: a mother and three ducklings, a far pair, one close by
  const L = D.map((d, i) => { const [y, sp, dir, x0, s] = d, f = (y - HZ) / (1 - HZ); let u = ((x0 + t * sp * dir) % 1.5 + 1.5) % 1.5 - .25; return { i, y, dir, s, u, f }; }).sort((p, q) => p.y - q.y);
  ctx.save(); ctx.setTransform(z, 0, 0, z, Wc * .5 * (1 - z), Hc * .62 * (1 - z));
  for (const d of L) { const w = Wc * (.05 + .2 * d.f) * d.s, px = d.u * Wc - scPar * Wc * .03 * (.4 + .8 * d.f), bob = Math.sin(t * 1.7 + d.i * 1.3) * w * .025, py = d.y * Hc + bob, rk = Math.sin(t * 1.25 + d.i * 2.1) * .045;
    ctx.globalAlpha = A * .16; ctx.drawImage(softBlob('20,50,70'), px - w * .55, py - w * .05, w * 1.1, w * .2); /* its shadow on the water */
    ctx.save(); ctx.globalCompositeOperation = 'screen'; ctx.lineCap = 'round'; /* the wake opening behind it, and rings spreading round it */
    for (let j = 0; j < 2; j++) { const q = (t * .45 + d.i * .37 + j * .5) % 1, rx = w * (.45 + .9 * q); ctx.globalAlpha = A * .16 * (1 - q) * (1 - q); ctx.lineWidth = Math.max(.8, w * .01); ctx.beginPath(); ctx.ellipse(px, py + w * .015, rx, rx * .16, 0, 0, 7); ctx.stroke(); }
    ctx.restore();
    for (let k = 0; k < 4; k++) { const wb = Math.sin(t * 2.3 + k * 1.7 + d.i) * w * .02; ctx.save(); ctx.beginPath(); ctx.rect(px - w, py + k * w * .1, w * 2, w * .1); ctx.clip(); DS(px + wb, py + w * .01, w, d.dir, A * .28 * (1 - k * .2), true); ctx.restore(); } /* its reflection, wobbling */
    ctx.save(); ctx.globalCompositeOperation = 'screen'; for (let k = 0; k < 3; k++) { const q = (t * 1.6 + k / 3 + d.i * .3) % 1; ctx.globalAlpha = A * .3 * (1 - q); ctx.drawImage(softBlob('240,250,255'), px - d.dir * (w * .4 + q * w * .35) - w * .05, py - w * .02 + q * w * .01, w * (.1 + q * .1), w * .05); } /* little splashes from its paddling feet, left behind it */
    ctx.restore();
    ctx.save(); ctx.translate(px, py); ctx.rotate(rk); DS(0, 0, w, d.dir, A, false); ctx.restore();

    ctx.save(); ctx.globalCompositeOperation = 'screen'; ctx.globalAlpha = A * .4; ctx.strokeStyle = 'rgba(240,250,255,.9)'; ctx.lineWidth = Math.max(1, w * .015); ctx.beginPath(); ctx.ellipse(px + d.dir * w * .02, py + w * .005, w * .4, w * .045, 0, .1, Math.PI - .1); ctx.stroke(); ctx.restore(); } /* the meniscus of light at the waterline */
  ctx.restore(); ctx.globalAlpha = 1; ctx.globalCompositeOperation = 'source-over'; }
