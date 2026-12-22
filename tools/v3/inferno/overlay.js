(() => { // Inferno, live, over the painted scene: the painted burst breathing and churning as it billows up, embers and sparks thrown out of
  // the crater and carried off on the wind, glowing fragments arcing out, pulses of molten light running down the painted cracks, the crater
  // breathing. Drawn as a painter dabs them: small, short, angular flecks with crisp edges and a faint glow, never soft blobs.
  const P = () => V3PAINT.inferno, XS = .02, YS = .3; // the crater, as the painting has it (height units from the screen's middle)
  const fr = x => x - Math.floor(x);
  const EM = Array.from({ length: 70 }, () => ({ off: Math.random(), k: Math.random(), j: Math.random(), f: Math.random() * 7, a: Math.random() * 6.3, sp: Math.random() })); // embers off the crater
  const DR = Array.from({ length: 40 }, () => ({ x: Math.random(), y: Math.random(), k: Math.random(), f: Math.random() * 7, a: Math.random() * 6.3 })); // embers drifting through the whole sky
  const BOMB = Array.from({ length: 16 }, () => ({ off: Math.random(), per: 2.2 + Math.random() * 2.2, vx: (Math.random() - .35) * 1.2, vy: .7 + Math.random() * .6, k: Math.random() })); // glowing fragments thrown out in arcs
  const COL = ['255,74,22', '255,120,40', '255,212,90', '255,236,170'];
  return (a) => {
    const L = SCENE.get('inferno0'); if (!L || a <= .004) return; const fin = Math.min(1, (performance.now() - L.t0) / 450), A = a * fin * clamp01(skyE * 1.15);
    const cw = cv.width, ch = cv.height, z = 1 + .04 * camZ(), dpr = ch / H;
    const par = -scPar * .35 * cw * .03, X = u => cw / 2 + u * ch + par, Y = v => v * ch; // height units to canvas pixels, on the painted layer (its parallax)
    const sx = X(XS), sy = Y(YS);
    ctx.save(); ctx.setTransform(z, 0, 0, z, cw * .5 * (1 - z), ch * .62 * (1 - z));
    // the burst, painted on its own canvas, breathing: swelling and leaning with the wind about the crater, a second copy churning over it
    const B = P().burst; if (B) { const ox = (cw - L.c.width) / 2 + par, bx = ox + B.x, by = B.y, cx = ox + B.cx, cy = B.cy;
      for (const [al, ph, k] of [[1, 0, 1], [.16, 2.1, .7]]) { const sw = 1 + .02 * k * Math.sin(t * .37 + ph), sh = 1 + .035 * k * Math.sin(t * .29 + 1 + ph), lean = .035 * k * Math.sin(t * .23 + ph);
        ctx.save(); ctx.globalAlpha = A * al; ctx.translate(cx, cy); ctx.transform(sw, 0, -lean, sh, 0, 0); ctx.translate(-cx, -cy); ctx.drawImage(B.c, bx, by); ctx.restore(); } }
    const warm = softBlob('255,104,38'), hot = softBlob('255,190,110');
    ctx.globalCompositeOperation = 'lighter';
    const fleck = (x, y, s, ang, c, al) => { // a painted fleck: a short angular dab with a faint glow
      ctx.globalAlpha = al * .2; ctx.drawImage(warm, x - s * 3, y - s * 3, s * 6, s * 6);
      ctx.globalAlpha = al; ctx.fillStyle = `rgb(${c})`; ctx.save(); ctx.translate(x, y); ctx.rotate(ang); ctx.beginPath(); ctx.moveTo(-s * 1.7, -s * .1); ctx.lineTo(s * .2, -s * .5); ctx.lineTo(s * 1.5, s * .15); ctx.lineTo(-s * .3, s * .45); ctx.closePath(); ctx.fill(); ctx.restore(); };
    // the crater breathing
    const br = .75 + .15 * Math.sin(t * 1.3) + .1 * Math.sin(t * 3.7);
    ctx.globalAlpha = A * .35 * br; ctx.drawImage(warm, sx - ch * .04, sy - ch * .018, ch * .08, ch * .03);
    ctx.globalAlpha = A * .3 * br; ctx.drawImage(softBlob('255,236,190'), sx - ch * .012, sy - ch * .006, ch * .024, ch * .01);
    // pulses of molten light running down the painted cracks: quick near the crater, slowing as they cool
    const CR = P().cracks || []; for (let i = 0; i < CR.length; i++) { const pts = CR[i]; if (pts.length < 2) continue;
      for (let k = 0; k < 3; k++) { const ph = fr(t * (.09 + .02 * i) + k / 3 + i * .37), u = 1 - Math.pow(1 - ph, 1.6), f = u * (pts.length - 1), n = Math.min(pts.length - 2, f | 0), g = f - n;
        const px = pts[n][0] + (pts[n + 1][0] - pts[n][0]) * g, py = pts[n][1] + (pts[n + 1][1] - pts[n][1]) * g, al = A * Math.min(1, ph / .06) * Math.pow(1 - u, 1.2) * (i ? .7 : 1); if (al < .02) continue; const s = (1.3 - .5 * u) * dpr;
        ctx.globalAlpha = al * .5; ctx.drawImage(warm, X(px) - s * 5, Y(py) - s * 5, s * 10, s * 10); ctx.globalAlpha = al; ctx.drawImage(hot, X(px) - s * 1.6, Y(py) - s * 1.6, s * 3.2, s * 3.2); } }
    // embers thrown up out of the crater, carried up and off to the right on the wind, flickering out
    for (const e of EM) { const s = fr(t * (.05 + .05 * e.sp) + e.off), up = s * (.2 + .24 * e.k);
      const x = XS + (e.j - .5) * (.03 + .25 * up) + up * up * 2 + .01 * Math.sin(t * 1.3 + e.f), y = YS - .01 - up;
      const fl = .6 + .4 * Math.sin(t * (3 + 4 * e.k) + e.f * 5), al = A * Math.min(1, s / .04) * Math.pow(1 - s, 1.3) * fl; if (al < .02) continue;
      fleck(X(x), Y(y), (1.3 + 2 * e.k) * dpr * (1 - .4 * s), e.a + t * (1 + e.k), COL[Math.min(3, (e.k * 2.6 + s * 1.2) | 0)], al); }
    // embers drifting through the whole sky, slowly, as the reference scatters them
    for (const d of DR) { const asp = cw / ch, x = fr(d.x + t * (.004 + .006 * d.k)) * (1.2 * asp) - .6 * asp, y = .04 + fr(d.y - t * (.003 + .004 * d.k)) * .8;
      const fl = .55 + .45 * Math.sin(t * (1.5 + 2 * d.k) + d.f), al = A * fl * (.35 + .4 * d.k); if (al < .02) continue;
      fleck(X(x) - par * (1 - d.k), Y(y), (1.1 + 1.9 * d.k) * dpr, d.a + t * .4, d.k > .7 ? COL[2] : d.k > .35 ? COL[1] : COL[0], al); }
    // glowing fragments arcing out of the burst, trailing light, falling back onto the slopes
    ctx.lineCap = 'round';
    for (const b of BOMB) { const q = fr(t / b.per + b.off), tt = q * b.per * .8, gx = b.vx * .05, gy = -b.vy * .11, g = .12;
      const pos = T2 => [XS + gx * T2, YS - .006 + gy * T2 + g * T2 * T2 * .5], [bx, by] = pos(tt); if (by > YS + .06) continue;
      const al = A * Math.min(1, q * 8) * (1 - q * .7) * .9; if (al < .02) continue;
      const [px, py] = pos(Math.max(0, tt - .18)), tg = ctx.createLinearGradient(X(px), Y(py), X(bx), Y(by)); tg.addColorStop(0, 'rgba(255,90,30,0)'); tg.addColorStop(1, b.k > .5 ? 'rgba(255,214,120,.95)' : 'rgba(255,130,50,.95)');
      ctx.strokeStyle = tg; ctx.lineWidth = (.8 + .8 * b.k) * dpr; ctx.globalAlpha = al * .7; ctx.beginPath(); ctx.moveTo(X(px), Y(py)); ctx.lineTo(X(bx), Y(by)); ctx.stroke();
      fleck(X(bx), Y(by), (1 + b.k) * dpr, Math.atan2(Y(by) - Y(py), X(bx) - X(px)), b.k > .5 ? COL[3] : COL[2], al); }
    ctx.restore(); ctx.globalAlpha = 1; ctx.globalCompositeOperation = 'source-over';
  };
})()
