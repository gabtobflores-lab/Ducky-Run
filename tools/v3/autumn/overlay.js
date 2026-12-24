(a) => { /* Autumn's live details: the valley mist drifting slowly, a few motes in the low sun, sparse leaves tumbling down, two butterflies */
  const g = clamp01(skyE * 1.15) * a; if (g < .01) return; const ex = offX / scale, span = W + 2 * ex, Sx = W * .26, Sy = H * .505;
  const z = 1 + .04 * camZ(), zx = x => W * .5 + (x - W * .5) * z, zy = y => H * .62 + (y - H * .62) * z; // follow the scenery's slow push-in
  ctx.save(); const mw = softBlob('255,236,214'), mc = softBlob('226,222,238');
  for (let i = 0; i < 9; i++) { const sp = 2.2 + i * .7, x = ((i * 211 + t * sp) % (span + 360)) - ex - 180 - scPar * .6 * W * .03, y = H * (.725 + .013 * i % .11 + .005 * Math.sin(t * .19 + i * 1.3)), // the valley mist, drifting in long soft banks
      w = W * (.55 + .25 * Math.sin(i * 1.7)), h = H * (.022 + .01 * Math.sin(i * 2.9)), warm = Math.max(0, 1 - Math.abs(x - Sx) / (W * .8));
    ctx.globalAlpha = g * (.10 + .07 * Math.sin(t * .13 + i * 2.1)); ctx.drawImage(warm > .4 ? mw : mc, zx(x - w / 2), zy(y - h / 2), w * z, h * z); }
  ctx.globalCompositeOperation = 'lighter';
  const db = softBlob('255,222,160');
  for (let i = 0; i < 14; i++) { const r = (i * .618034) % 1, r2 = (i * .7548) % 1, u = (t * (.012 + .01 * r2) + r) % 1, x = Sx + (r2 - .3) * W * .8 + Math.sin(t * .3 + i) * 14, y = Sy - H * .18 + u * H * .3 + Math.sin(t * .5 + i * 2) * 6; // motes drifting in the low sun, brightest near it
    const near = Math.max(0, 1 - Math.hypot(x - Sx, y - Sy) / (W * .7)), tw = .5 + .5 * Math.sin(t * (1.3 + r * 2) + i * 3); if (near < .05) continue; ctx.globalAlpha = g * near * tw * .45; const s = 2 + 2.5 * r2; ctx.drawImage(db, x - s, y - s, s * 2, s * 2); }
  ctx.restore(); ctx.globalAlpha = 1;
  const GT = wx.kind === 'autumn' && wx.phase !== 'warn' ? wxAge() : 0, GU = gustAt(GT), gn = Math.floor(GT / 3.4), gp = smooth(clamp01((GT - gn * 3.4) / 2.1)), GX = gn % 2 ? 1 - gp : gp; // the gust that pushes the balls carries the leaves across too, and brings more of them
  const SP = AUL(); ctx.save(); // photographic leaves tumbling down, lit from the low sun at the upper left
  AULV.forEach((L, n) => { const ga = n % 3 === 0 ? 1 : Math.min(1, Math.abs(GU) * 1.3) * .9; if (L.near || ga < .02) return; /* sparse: one leaf in three until a gust brings the rest; the big out-of-focus leaves stay out */ const y = (((L.y + t * L.v) % 1.25) - .12) * H, sway = Math.sin(t * L.sf + L.ph), x = -ex + (((L.x + t * .01 * (1 + L.v * 12) + GX * (.34 + L.v * 2.2)) % 1.1 + 1.1) % 1.1 - .05) * span + sway * L.sw;
    const flip = Math.cos(t * L.ff + L.ph * 2), face = flip >= 0, fx = Math.max(.1, Math.abs(flip)), rot = L.rot + t * L.sp + sway * .55 + GX * 2.6, k = L.s / 80, sy = .82 + .18 * Math.abs(Math.sin(t * L.ff * .5 + L.ph));
    const img = (L.near ? (face ? SP.D : SP.DB) : (face ? SP.F : SP.B))[L.kind], toward = Math.max(0, 1 - Math.hypot(x - Sx, y - Sy) / (W * 1.15));
    for (let gh = 0; gh < 2; gh++) { ctx.save(); ctx.translate(x, y - (gh ? 0 : (L.near ? 6 : 2.5))); ctx.rotate(rot); ctx.scale(k * fx, k * sy); // a faint trail behind it: a hint of motion blur
      ctx.globalAlpha = g * ga * (gh ? (L.near ? .8 : .95) : (L.near ? .28 : .2)); ctx.drawImage(img, -56, -54, 112, 112);
      if (gh && face) { ctx.globalCompositeOperation = 'lighter'; ctx.globalAlpha = g * ga * (.08 + .3 * toward) * fx; ctx.drawImage(img, -56, -54, 112, 112); ctx.globalCompositeOperation = 'source-over'; } // the sun shining through the leaf
      ctx.restore(); } });
  const bfC = V3FX.bfC || (V3FX.bfC = Object.assign(document.createElement('canvas'), { width: 96, height: 96 })), bx = bfC.getContext('2d'); // each butterfly is painted small, then folded into the valley air before it reaches the screen
  [['monarch', .28, .34, 0], ['lady', .72, .58, 2.7]].forEach(([sp, fx0, fy, ph]) => { const tt = t + ph * 9, glide = Math.pow(Math.max(0, Math.sin(tt * .41 + ph)), 8), // an erratic, bobbing flight, now and then a glide on open wings
      beat = Math.sin(tt * 40), open = glide > .5 ? .92 + .06 * Math.sin(tt * 3) : .5 + .5 * beat, sx = .1 + .9 * open,
      x = -ex + ((((fx0 + tt * .009 + .07 * Math.sin(tt * .23 + ph) + .03 * Math.sin(tt * .79 + 1)) % 1.2) + 1.2) % 1.2 - .1) * span,
      y = H * fy + 34 * Math.sin(tt * .5 + ph) + 13 * Math.sin(tt * 1.6 + 2) + 5 * Math.sin(tt * 3.3) - (1 - glide) * 1.6 * beat, toward = Math.max(0, 1 - Math.hypot(x - Sx, y - Sy) / (W * 1.15));
    bx.setTransform(1, 0, 0, 1, 0, 0); bx.clearRect(0, 0, 96, 96); bx.globalCompositeOperation = 'source-over'; bx.globalAlpha = 1; bx.translate(48, 50); bx.rotate(.22 * Math.sin(tt * .6 + ph) + .12 * Math.sin(tt * 1.9));
    for (const sd of [-1, 1]) { bx.save(); bx.scale(sd * sx * .5, (.94 + .06 * open) * .5); bx.drawImage(SP.W[sp], -3, -45, 90, 90); bx.restore(); }
    bx.fillStyle = '#3a2a22'; bx.beginPath(); bx.ellipse(0, 1, 1.5, 8.5, 0, 0, 7); bx.fill(); bx.beginPath(); bx.arc(0, -8, 1.6, 0, 7); bx.fill(); // the body, already softened toward the haze
    bx.setTransform(1, 0, 0, 1, 0, 0); bx.globalCompositeOperation = 'source-atop'; // the air of the valley laid over the whole butterfly: rose-lavender away from the sun, warm gold where the sun is behind it
    bx.fillStyle = toward > .35 ? `rgba(250,212,168,${.3 + .2 * toward})` : 'rgba(222,200,214,.4)'; bx.fillRect(0, 0, 96, 96); bx.globalCompositeOperation = 'source-over';
    const S = 42 * (sp === 'monarch' ? 1 : .9) * z, X = zx(x), Y = zy(y); // drawn small, as something a little way off in the valley, never a sticker on the glass
    ctx.save(); ctx.globalAlpha = g * .09; ctx.drawImage(bfC, X - S * .53, Y - S * .53, S * 1.06, S * 1.06); // a soft halo: the edges melt into the light instead of cutting out of it
    ctx.globalAlpha = g * .8; ctx.drawImage(bfC, X - S / 2, Y - S / 2, S, S);
    if (toward > .2) { ctx.globalCompositeOperation = 'lighter'; ctx.globalAlpha = g * .25 * toward * open; ctx.drawImage(bfC, X - S / 2, Y - S / 2, S, S); } // the low sun glowing through the open wings
    ctx.restore(); });
  ctx.restore(); ctx.globalAlpha = 1; }
