(a) => { /* Autumn's live details: the valley mist drifting slowly, the river glinting far below, a few motes in the low sun, sparse leaves tumbling down, two butterflies */
  const g = clamp01(skyE * 1.15) * a; if (g < .01) return; const ex = offX / scale, span = W + 2 * ex, Sx = W * .26, Sy = H * .50;
  const z = 1 + .04 * camZ(), zx = x => W * .5 + (x - W * .5) * z, zy = y => H * .62 + (y - H * .62) * z; // follow the scenery's slow push-in
  ctx.save(); const mw = softBlob('255,236,214'), mc = softBlob('226,222,238');
  for (let i = 0; i < 9; i++) { const sp = 2.2 + i * .7, x = ((i * 211 + t * sp) % (span + 360)) - ex - 180 - scPar * .6 * W * .03, y = H * (.725 + .013 * i % .11 + .005 * Math.sin(t * .19 + i * 1.3)), // the valley mist, drifting in long soft banks
      w = W * (.55 + .25 * Math.sin(i * 1.7)), h = H * (.022 + .01 * Math.sin(i * 2.9)), warm = Math.max(0, 1 - Math.abs(x - Sx) / (W * .8));
    ctx.globalAlpha = g * (.10 + .07 * Math.sin(t * .13 + i * 2.1)); ctx.drawImage(warm > .4 ? mw : mc, zx(x - w / 2), zy(y - h / 2), w * z, h * z); }
  ctx.globalCompositeOperation = 'lighter'; const gb = softBlob('255,246,226');
  for (let i = 0; i < 11; i++) { const u = i / 10, x = W * (.50 + .20 * u) - scPar * .6 * W * .03, y = H * (.733 + .004 * Math.sin(u * 6.3 + 1.2)), tw = Math.pow(Math.max(0, Math.sin(t * (1.1 + (i % 4) * .37) + i * 2.3)), 6); // the river glinting where the mist parts
    if (tw < .02) continue; const w = 7 + 6 * ((i * .618) % 1); ctx.globalAlpha = g * tw * .5 * Math.sin(u * Math.PI); ctx.drawImage(gb, zx(x - w), zy(y - 1.6), w * 2 * z, 3.2 * z); }
  const db = softBlob('255,222,160');
  for (let i = 0; i < 14; i++) { const r = (i * .618034) % 1, r2 = (i * .7548) % 1, u = (t * (.012 + .01 * r2) + r) % 1, x = Sx + (r2 - .3) * W * .8 + Math.sin(t * .3 + i) * 14, y = Sy - H * .18 + u * H * .3 + Math.sin(t * .5 + i * 2) * 6; // motes drifting in the low sun, brightest near it
    const near = Math.max(0, 1 - Math.hypot(x - Sx, y - Sy) / (W * .7)), tw = .5 + .5 * Math.sin(t * (1.3 + r * 2) + i * 3); if (near < .05) continue; ctx.globalAlpha = g * near * tw * .45; const s = 2 + 2.5 * r2; ctx.drawImage(db, x - s, y - s, s * 2, s * 2); }
  ctx.restore(); ctx.globalAlpha = 1;
  const SP = AUL(); ctx.save(); // photographic leaves tumbling down, lit from the low sun at the upper left
  AULV.forEach((L, n) => { if (L.near || n % 3 !== 0) return; /* sparse: one leaf in three; the big out-of-focus leaves stay out */ const y = (((L.y + t * L.v) % 1.25) - .12) * H, sway = Math.sin(t * L.sf + L.ph), x = -ex + (((L.x + t * .01 * (1 + L.v * 12)) % 1.1 + 1.1) % 1.1 - .05) * span + sway * L.sw;
    const flip = Math.cos(t * L.ff + L.ph * 2), face = flip >= 0, fx = Math.max(.1, Math.abs(flip)), rot = L.rot + t * L.sp + sway * .55, k = L.s / 80, sy = .82 + .18 * Math.abs(Math.sin(t * L.ff * .5 + L.ph));
    const img = (L.near ? (face ? SP.D : SP.DB) : (face ? SP.F : SP.B))[L.kind], toward = Math.max(0, 1 - Math.hypot(x - Sx, y - Sy) / (W * 1.15));
    for (let gh = 0; gh < 2; gh++) { ctx.save(); ctx.translate(x, y - (gh ? 0 : (L.near ? 6 : 2.5))); ctx.rotate(rot); ctx.scale(k * fx, k * sy); // a faint trail behind it: a hint of motion blur
      ctx.globalAlpha = g * (gh ? (L.near ? .8 : .95) : (L.near ? .28 : .2)); ctx.drawImage(img, -56, -54, 112, 112);
      if (gh && face) { ctx.globalCompositeOperation = 'lighter'; ctx.globalAlpha = g * (.08 + .3 * toward) * fx; ctx.drawImage(img, -56, -54, 112, 112); ctx.globalCompositeOperation = 'source-over'; } // the sun shining through the leaf
      ctx.restore(); } });
  [['monarch', .28, .3, 0], ['lady', .72, .56, 2.7]].forEach(([sp, fx0, fy, ph]) => { const tt = t + ph * 9, glide = Math.pow(Math.max(0, Math.sin(tt * .41 + ph)), 8), // a butterfly: an erratic, bobbing flight, now and then a glide on open wings
      beat = Math.sin(tt * 40), open = glide > .5 ? .92 + .06 * Math.sin(tt * 3) : .5 + .5 * beat, sx = .1 + .9 * open,
      x = -ex + ((((fx0 + tt * .009 + .07 * Math.sin(tt * .23 + ph) + .03 * Math.sin(tt * .79 + 1)) % 1.2) + 1.2) % 1.2 - .1) * span,
      y = H * fy + 34 * Math.sin(tt * .5 + ph) + 13 * Math.sin(tt * 1.6 + 2) + 5 * Math.sin(tt * 3.3) - (1 - glide) * 1.6 * beat, k = sp === 'monarch' ? .3 : .27, toward = Math.max(0, 1 - Math.hypot(x - Sx, y - Sy) / (W * 1.15));
    ctx.save(); ctx.translate(x, y); ctx.rotate(.22 * Math.sin(tt * .6 + ph) + .12 * Math.sin(tt * 1.9)); ctx.globalAlpha = g;
    for (const sd of [-1, 1]) { ctx.save(); ctx.scale(sd * sx * k, (.94 + .06 * open) * k); ctx.drawImage(SP.W[sp], -3, -45, 90, 90);
      ctx.globalCompositeOperation = 'lighter'; ctx.globalAlpha = g * (.05 + .22 * toward) * open; ctx.drawImage(SP.W[sp], -3, -45, 90, 90); ctx.globalCompositeOperation = 'source-over'; ctx.globalAlpha = g; ctx.restore(); }
    const bg = ctx.createLinearGradient(-1.2, 0, 1.2, 0); bg.addColorStop(0, '#1a0f09'); bg.addColorStop(.5, '#4a3324'); bg.addColorStop(1, '#1a0f09'); ctx.fillStyle = bg; ctx.beginPath(); ctx.ellipse(0, .6, 1, 5.6, 0, 0, 7); ctx.fill(); // the furry body
    ctx.fillStyle = '#22140c'; ctx.beginPath(); ctx.arc(0, -5.2, 1.1, 0, 7); ctx.fill(); ctx.strokeStyle = 'rgba(30,18,10,.7)'; ctx.lineWidth = .45; ctx.beginPath(); ctx.moveTo(-.4, -5.9); ctx.quadraticCurveTo(-1.9, -8.8, -2.9, -10.1); ctx.moveTo(.4, -5.9); ctx.quadraticCurveTo(1.9, -8.8, 2.9, -10.1); ctx.stroke(); ctx.restore(); });
  ctx.restore(); ctx.globalAlpha = 1; }
