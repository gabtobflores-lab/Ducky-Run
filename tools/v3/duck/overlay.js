(a) => { /* the ducks: rubber ducks swimming on the lake, clean and simple: a mother leading three ducklings across, a pair far off going the other
   way, one close by. Each bobs and rocks on the swell, with a soft reflection wobbling beneath it, a meniscus of light at the waterline, a faint
   wake opening behind it and rings spreading round it. The duck itself is drawn once, in detail (glossy yellow vinyl, an orange bill, a bright eye) */
  if (a <= .004) return;
  const A = a * clamp01(skyE * 1.15); if (A <= .004) return;
  const Wc = cv.width, Hc = cv.height, z = 1 + .04 * camZ(), HZ = .705;
  const DK = sprite('duck1', 240, 200, g => { const WL = 162;
    g.save(); g.beginPath(); g.rect(0, 0, 240, WL); g.clip(); /* only what is above the water */
    const bodyP = () => { g.beginPath(); g.ellipse(122, 130, 84, 44, 0, 0, 7); g.moveTo(80, 110); g.ellipse(60, 108, 32, 20, -.62, 0, 7); };
    let gr = g.createRadialGradient(98, 96, 6, 112, 124, 112); gr.addColorStop(0, '#fff3a6'); gr.addColorStop(.32, '#ffdb4c'); gr.addColorStop(.78, '#f7b41d'); gr.addColorStop(1, '#e3940f');
    g.fillStyle = gr; bodyP(); g.fill();
    g.save(); bodyP(); g.clip(); /* the wing, embossed in the vinyl */
    g.beginPath(); g.moveTo(70, 118); g.bezierCurveTo(92, 96, 140, 98, 160, 120); g.bezierCurveTo(140, 136, 100, 140, 70, 118); const wg = g.createLinearGradient(0, 100, 0, 140); wg.addColorStop(0, 'rgba(255,248,190,.55)'); wg.addColorStop(1, 'rgba(214,138,10,.35)'); g.fillStyle = wg; g.fill();
    g.strokeStyle = 'rgba(200,128,10,.35)'; g.lineWidth = 2; g.stroke();
    const sh = g.createLinearGradient(0, 128, 0, WL); sh.addColorStop(0, 'rgba(190,110,0,0)'); sh.addColorStop(1, 'rgba(170,96,0,.42)'); g.fillStyle = sh; g.fillRect(0, 0, 240, WL); g.restore(); /* deeper toward the water */
    g.save(); g.shadowColor = 'rgba(190,112,0,.5)'; g.shadowBlur = 16; g.shadowOffsetY = 7; g.fillStyle = '#ffd84a'; g.beginPath(); g.arc(158, 72, 38, 0, 7); g.fill(); g.restore(); /* the soft crease where the head sits on the body */
    gr = g.createRadialGradient(144, 56, 4, 156, 72, 46); gr.addColorStop(0, '#fff6b8'); gr.addColorStop(.42, '#ffd94a'); gr.addColorStop(1, '#f1a816'); g.fillStyle = gr; g.beginPath(); g.arc(158, 72, 38, 0, 7); g.fill();
    const bg = g.createLinearGradient(0, 74, 0, 100); bg.addColorStop(0, '#ffad42'); bg.addColorStop(1, '#ec6a14'); g.fillStyle = bg; /* the bill */
    g.beginPath(); g.ellipse(198, 84, 25, 10.5, -.06, 0, 7); g.fill(); g.beginPath(); g.ellipse(193, 93, 18, 6, -.04, 0, 7); g.fill();
    g.strokeStyle = 'rgba(170,60,0,.45)'; g.lineWidth = 1.6; g.beginPath(); g.moveTo(178, 89); g.quadraticCurveTo(198, 92, 220, 87); g.stroke();
    g.fillStyle = 'rgba(255,230,180,.6)'; g.beginPath(); g.ellipse(198, 79, 13, 3, -.06, 0, 7); g.fill();
    g.fillStyle = '#1c1717'; g.beginPath(); g.ellipse(171, 62, 6.5, 9, .05, 0, 7); g.fill(); /* the eye */
    g.fillStyle = '#ffffff'; g.beginPath(); g.arc(169, 58, 2.6, 0, 7); g.fill(); g.globalAlpha = .6; g.beginPath(); g.arc(173, 66, 1.2, 0, 7); g.fill(); g.globalAlpha = 1;
    const hl = (x, y, rx, ry, r, al) => { g.save(); g.translate(x, y); g.rotate(r); g.scale(1, ry / rx); const q = g.createRadialGradient(0, 0, 0, 0, 0, rx); q.addColorStop(0, 'rgba(255,255,255,' + al + ')'); q.addColorStop(1, 'rgba(255,255,255,0)'); g.fillStyle = q; g.beginPath(); g.arc(0, 0, rx, 0, 7); g.fill(); g.restore(); };
    hl(144, 50, 16, 7, -.55, .75); hl(96, 98, 36, 7, -.12, .45); hl(48, 92, 10, 4, -.9, .5); /* the gloss of the vinyl */
    g.restore(); });
  const DS = (px, py, w, dir, al, refl) => { const h = w * 200 / 240, wl = h * 162 / 200; ctx.save(); ctx.translate(px, py); ctx.scale(dir, refl ? -.82 : 1); ctx.globalAlpha = al;
    ctx.drawImage(DK, -w / 2, -wl, w, h); ctx.restore(); };
  const D = [[.84, .026, 1, .1, 1], [.84, .026, 1, .1 - .085, .55], [.84, .026, 1, .1 - .15, .5], [.84, .026, 1, .1 - .205, .52], [.738, .011, -1, .55, .62], [.748, .011, -1, .64, .6], [.93, .008, 1, .9, 1.1], [.76, .016, 1, .3, .7]]; // [where on the water, speed, direction, start, size]: a mother and three ducklings, a pair far off, one close by, one on its own
  const L = D.map((d, i) => { const [y, sp, dir, x0, s] = d, f = (y - HZ) / (1 - HZ); let u = ((x0 + t * sp * dir) % 1.5 + 1.5) % 1.5 - .25; return { i, y, dir, s, u, f }; }).sort((p, q) => p.y - q.y);
  ctx.save(); ctx.setTransform(z, 0, 0, z, Wc * .5 * (1 - z), Hc * .62 * (1 - z));
  for (const d of L) { const w = Wc * (.05 + .2 * d.f) * d.s, px = d.u * Wc - scPar * Wc * .03 * (.4 + .8 * d.f), bob = Math.sin(t * 1.7 + d.i * 1.3) * w * .025, py = d.y * Hc + bob, rk = Math.sin(t * 1.25 + d.i * 2.1) * .045;
    ctx.globalAlpha = A * .16; ctx.drawImage(softBlob('20,50,70'), px - w * .55, py - w * .05, w * 1.1, w * .2); /* its shadow on the water */
    ctx.save(); ctx.globalCompositeOperation = 'screen'; ctx.lineCap = 'round'; /* the wake opening behind it, and rings spreading round it */
    for (let j = 0; j < 2; j++) { const s2 = j ? 1 : -1, L2 = w * (1.3 + .3 * Math.sin(t + d.i)); ctx.globalAlpha = A * .12; ctx.strokeStyle = 'rgba(235,248,255,.9)'; ctx.lineWidth = Math.max(1, w * .014);
      ctx.beginPath(); ctx.moveTo(px - d.dir * w * .38, py + w * .01); ctx.quadraticCurveTo(px - d.dir * (w * .38 + L2 * .5), py + w * .02 + s2 * w * .05, px - d.dir * (w * .38 + L2), py + w * .03 + s2 * w * .12); ctx.stroke(); }
    for (let j = 0; j < 2; j++) { const q = (t * .45 + d.i * .37 + j * .5) % 1, rx = w * (.45 + .9 * q); ctx.globalAlpha = A * .16 * (1 - q) * (1 - q); ctx.lineWidth = Math.max(.8, w * .01); ctx.beginPath(); ctx.ellipse(px, py + w * .015, rx, rx * .16, 0, 0, 7); ctx.stroke(); }
    ctx.restore();
    for (let k = 0; k < 4; k++) { const wb = Math.sin(t * 2.3 + k * 1.7 + d.i) * w * .02; ctx.save(); ctx.beginPath(); ctx.rect(px - w, py + k * w * .1, w * 2, w * .1); ctx.clip(); DS(px + wb, py + w * .01, w, d.dir, A * .28 * (1 - k * .2), true); ctx.restore(); } /* its reflection, wobbling */
    ctx.save(); ctx.translate(px, py); ctx.rotate(rk); DS(0, 0, w, d.dir, A, false); ctx.restore();
    ctx.save(); ctx.globalCompositeOperation = 'screen'; ctx.globalAlpha = A * .4; ctx.strokeStyle = 'rgba(240,250,255,.9)'; ctx.lineWidth = Math.max(1, w * .015); ctx.beginPath(); ctx.ellipse(px + d.dir * w * .02, py + w * .005, w * .4, w * .045, 0, .1, Math.PI - .1); ctx.stroke(); ctx.restore(); } /* the meniscus of light at the waterline */
  ctx.restore(); ctx.globalAlpha = 1; ctx.globalCompositeOperation = 'source-over'; }
