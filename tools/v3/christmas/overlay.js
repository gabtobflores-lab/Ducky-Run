(a) => { /* Christmas, live, over the painted village: the snow falling in depth (the Snow event's own flakes), the tree's lights twinkling on their
   garlands, the star's sparkle, a few windows breathing, smoke curling from the chimneys, and now and then a sleigh crossing the moon */
  const g = clamp01(skyE * 1.15) * a; if (g < .01) return; const C = V3.christmas, TR = C.tree, z = 1 + .04 * camZ(), cw = cv.width, ch = cv.height;
  const L2G = (u, v, lp) => { const xp = u * cw - lp * scPar * cw * .03, yp = v * ch; return [(cw * .5 + (xp - cw * .5) * z - offX) / scale, (ch * .62 + (yp - ch * .62) * z - offY) / scale]; }; // a point of a scenery layer (screen fractions) in game units
  const PX = ch / scale * z; // one screen-height fraction, in game units
  ctx.save(); ctx.globalCompositeOperation = 'lighter';
  { const [sx, sy] = L2G(TR[0], TR[1] - .012, .9), tw = RM ? .85 : .7 + .3 * Math.sin(t * 1.3) * Math.sin(t * .71 + 1); // the star: a soft glow and a slow four-point sparkle
    ctx.globalAlpha = g * .5 * tw; ctx.drawImage(softBlob('255,206,120'), sx - 34, sy - 34, 68, 68); ctx.globalAlpha = g * .8; ctx.drawImage(softBlob('255,240,200'), sx - 9, sy - 9, 18, 18);
    ctx.save(); ctx.translate(sx, sy); ctx.rotate(RM ? 0 : t * .12); star4(0, 0, 13 + 5 * tw, g * .55 * tw); ctx.rotate(Math.PI / 4); star4(0, 0, 7 + 3 * tw, g * .35 * tw); ctx.restore(); }
  const LC = V3FX.xmL || (V3FX.xmL = (() => { const out = [], R = mulberry(4242), cols = ['255,214,150', '255,214,150', '255,226,170', '255,96,80', '110,230,140', '120,170,255', '255,176,70'];
    for (let i = 0; i < 7; i++) { const n = 4 + i; for (let j = 0; j < n; j++) { const s = -.86 + 1.72 * (j + .5 + (R() - .5) * .5) / n, u = (i + .62 + .12 * R()) / 7, wv = TR[3] * (.06 + .94 * u);
      out.push({ u: TR[0] + s * wv * .92, v: TR[1] + u * (TR[2] - TR[1]) + .011 * (1 - s * s) * (.4 + u), c: cols[R() < .55 ? R() * 3 | 0 : 3 + (R() * 4 | 0)], ph: R() * 7, sp: .6 + R() * 1.4, s: .8 + R() * .5 }); } }
    return out; })());
  for (const l of LC) { const [x, y] = L2G(l.u, l.v, .9), tw = RM ? .8 : .45 + .55 * Math.max(0, Math.sin(t * l.sp + l.ph)) ** 1.5; // each light breathes on its own slow rhythm
    ctx.globalAlpha = g * .38 * tw; const r = 9 * l.s; ctx.drawImage(softBlob(l.c), x - r, y - r, r * 2, r * 2);
    ctx.globalAlpha = g * (.55 + .45 * tw); const r2 = 1.9 * l.s; ctx.drawImage(softBlob(l.c), x - r2 * 1.6, y - r2 * 1.6, r2 * 3.2, r2 * 3.2); ctx.fillStyle = '#fff6e6'; ctx.globalAlpha = g * (.4 + .5 * tw); ctx.fillRect(x - .6, y - .6, 1.2, 1.2); }
  { const [mx, my] = L2G(.46, .69, .5); ctx.globalAlpha = g * (.10 + .03 * Math.sin(t * .5)); ctx.drawImage(softBlob('255,170,90'), mx - W * .45, my - PX * .05, W * .9, PX * .1); } // the village's light hanging in the snowy air
  ctx.restore(); ctx.globalAlpha = 1;
  { ctx.save(); const sm = softBlob('200,206,228'); // smoke curling up from a few chimneys, lit faintly by the moon
    for (const [u, v, ph] of [[.23, .655, 0], [.58, .665, 2.1], [.40, .69, 4.3]]) { const [x0, y0] = L2G(u, v, .5); for (let k = 0; k < 7; k++) { const q = ((RM ? .4 : t * .09) + k / 7 + ph) % 1, x = x0 + Math.sin(q * 5 + ph + t * .3) * 6 * q + q * 22, y = y0 - q * PX * .07, r = 3 + q * 14;
      ctx.globalAlpha = g * .16 * Math.sin(q * Math.PI) * (1 - q * .5); ctx.drawImage(sm, x - r, y - r, r * 2, r * 2); } } ctx.restore(); }
  { const per = 27, ph = (t + 9) % per, dur = 7.5; // now and then a sleigh crosses the moon
    if (!RM && ph < dur) { const q = ph / dur, mu = (C.sun[0] - .5) * (1 + .04 * camZ()) + .5 - scPar * .006, mv = (C.sun[1] - .62) * (1 + .04 * camZ()) + .62, Mx = (mu * cw - offX) / scale, My = (mv * ch - offY) / scale, R = .072 * cw / scale * (1 + .04 * camZ());
      if (state === 'play' && !V3FX.xmJ && q < .1) { V3FX.xmJ = 1; if (typeof xmasJingle === 'function') xmasJingle(.55); } if (q > .5) V3FX.xmJ = 0;
      const x = Mx + (q - .5) * R * 9, y = My + R * .15 - Math.sin(q * Math.PI) * R * .55 + Math.sin(t * 5) * 1.2, al = smooth(clamp01(q / .12)) * smooth(clamp01((1 - q) / .12));
      const SL = xmasSleigh(); ctx.save(); ctx.globalAlpha = g * al * .92; ctx.translate(x, y); ctx.rotate(-.12 * Math.cos(q * Math.PI)); const sw = R * 2.3, sh = sw * SL.height / SL.width; ctx.drawImage(SL, -sw / 2, -sh / 2, sw, sh); ctx.restore(); } }
  drawSnow(a, false); }
