(() => { // Inferno, live, over the mountain (the billowing eruption, the clouds and the running lava are the live sky): a fountain of molten rock thrown
  // out of the crater in surges and falling back in arcs, embers carried off on the wind, heat breathing over the slope. Small, short, angular flecks with crisp edges and a faint glow, never soft blobs.
  const XS = .0274, YS = .3295, KS = () => 1; // the crater, as the painting has it (height units from the screen's middle)
  const IMG = new Image(); let okAt = 0; let BMP = null, asked = false; IMG.src = '@asset:art.webp'; const ready = () => { if (asked) return; asked = true; for (let i = 0; i < 3; i++) setTimeout(() => smkSheet(i), 60 + 90 * i); const go = () => { okAt = performance.now(); }; (IMG.decode ? IMG.decode() : Promise.resolve()).catch(() => {}).then(() => createImageBitmap(IMG, { premultiplyAlpha: 'premultiply' })).then(b => { BMP = b; go(); }).catch(() => { if (IMG.complete && IMG.naturalWidth) go(); else IMG.onload = go; }); }; // the painting, in parts on one sheet: the sky shader puts it together and moves it
  const fr = x => x - Math.floor(x);
  const EM = Array.from({ length: 70 }, () => ({ off: Math.random(), k: Math.random(), j: Math.random(), f: Math.random() * 7, a: Math.random() * 6.3, sp: Math.random() })); // embers off the crater
  const DR = Array.from({ length: 40 }, () => ({ x: Math.random(), y: Math.random(), k: Math.random(), f: Math.random() * 7, a: Math.random() * 6.3 })); // embers drifting through the whole sky
  const BOMB = Array.from({ length: 34 }, () => ({ off: Math.random(), per: 2.2 + Math.random() * 2.2, vx: (Math.random() - .35) * 1.2, vy: .7 + Math.random() * .6, k: Math.random() })); // glowing fragments thrown out in arcs
  const COL = ['255,74,22', '255,120,40', '255,212,90', '255,236,170'];
  const fx = (a) => {
    if (!okAt || a <= .004) return; const A = a * (skyE > 0 ? clamp01(skyE * 1.15) : 1);
    const cw = cv.width, ch = cv.height, z = 1 + .04 * camZ(), dpr = ch / H;
    const par = -scPar * .35 * cw * .03, ks = KS(), X = u => cw / 2 + (XS + (u - XS) * ks) * ch + par, Y = v => (YS + (v - YS) * ks) * ch; // height units to canvas pixels, on the painted layer (its parallax)
    const sx = X(XS), sy = Y(YS);
    ctx.save(); ctx.setTransform(z, 0, 0, z, cw * .5 * (1 - z), ch * .62 * (1 - z));
    const warm = softBlob('255,104,38'), hot = softBlob('255,190,110');
    ctx.globalCompositeOperation = 'lighter';
    const fleck = (x, y, s, ang, c, al) => { // a painted dash of fire: a short stroke, hot along its middle, in a small glow of its own
      ctx.globalAlpha = al * .34; ctx.drawImage(warm, x - s * 4, y - s * 4, s * 8, s * 8);
      ctx.save(); ctx.translate(x, y); ctx.rotate(ang); ctx.lineCap = 'round'; ctx.globalAlpha = al; ctx.strokeStyle = `rgb(${c})`; ctx.lineWidth = s * .85; ctx.beginPath(); ctx.moveTo(-s * 1.5, s * .1); ctx.lineTo(s * 1.4, -s * .1); ctx.stroke();
      if (s > 2 * dpr) { ctx.strokeStyle = 'rgba(255,226,150,.9)'; ctx.lineWidth = s * .34; ctx.beginPath(); ctx.moveTo(-s * .5, 0); ctx.lineTo(s * 1.3, -s * .1); ctx.stroke(); } ctx.restore(); };
    // the crater breathing
    const br = .75 + .15 * Math.sin(t * 1.3) + .1 * Math.sin(t * 3.7);
    ctx.globalAlpha = A * .14 * br; ctx.drawImage(warm, sx - ch * .04, sy - ch * .018, ch * .08, ch * .03);
    ctx.globalAlpha = A * .05 * br; ctx.drawImage(softBlob('255,236,190'), sx - ch * .012, sy - ch * .006, ch * .024, ch * .01);
    // the slope glows and fades with each surge
    ctx.globalAlpha = A * .16 * br; ctx.drawImage(warm, X(-.045) - ch * .13, Y(.50) - ch * .20, ch * .26, ch * .40);
    // embers thrown up out of the crater, carried up and off to the right on the wind, flickering out
    for (const e of EM) { const s = fr(t * (.05 + .05 * e.sp) + e.off), up = s * (.2 + .24 * e.k);
      const x = XS + (e.j - .5) * (.03 + .25 * up) + up * up * 2 + .01 * Math.sin(t * 1.3 + e.f), y = YS - .01 - up;
      const fl = .6 + .4 * Math.sin(t * (3 + 4 * e.k) + e.f * 5), al = A * smooth(clamp01((s - .10) / .25)) * Math.pow(1 - s, 1.1) * fl * clamp01(Math.abs(x - XS - .5 * up) / .06 - .25); if (al < .02) continue;
      fleck(X(x), Y(y), (1.5 + 3.2 * e.k * e.k) * dpr * (1 - .35 * s), e.a + t * (1 + e.k), COL[Math.min(3, (e.k * 2.6 + s * 1.2) | 0)], al); }
    // embers drifting through the whole sky, slowly, as the reference scatters them
    for (const d of DR) { const asp = cw / ch, x = fr(d.x + t * (.004 + .006 * d.k)) * (1.2 * asp) - .6 * asp, y = .04 + fr(d.y - t * (.003 + .004 * d.k)) * .8;
      const fl = .55 + .45 * Math.sin(t * (1.5 + 2 * d.k) + d.f), al = A * fl * (.5 + .5 * d.k); if (al < .02) continue;
      fleck(X(x) - par * (1 - d.k), Y(y), (1.1 + 3.6 * d.k * d.k) * dpr, -.7 + .5 * Math.sin(d.a + t * .5), d.k > .8 ? COL[2] : d.k > .45 ? COL[1] : COL[0], al); }
    // glowing fragments arcing out of the burst, trailing light, falling back onto the slopes
    ctx.lineCap = 'round';
    for (const b of BOMB) { const q = fr(t / b.per + b.off), tt = q * b.per * .8, sg = .72 + .45 * Math.sin((t - tt) * .9) * Math.sin((t - tt) * .37 + 1), gx = b.vx * .055, gy = -b.vy * .15 * sg, g = .13;
      const pos = T2 => [XS + gx * T2, YS - .006 + gy * T2 + g * T2 * T2 * .5], [bx, by] = pos(tt); if (by > YS + Math.max(.012, 1.1 * Math.abs(bx - XS))) continue; // (it has come down on the slope)
      const al = A * Math.min(1, q * 8) * (1 - q * .7) * .9; if (al < .02) continue;
      const [px, py] = pos(Math.max(0, tt - .18)), tg = ctx.createLinearGradient(X(px), Y(py), X(bx), Y(by)); tg.addColorStop(0, 'rgba(255,90,30,0)'); tg.addColorStop(1, b.k > .5 ? 'rgba(255,214,120,.95)' : 'rgba(255,130,50,.95)');
      ctx.strokeStyle = tg; ctx.lineWidth = (.8 + .8 * b.k) * dpr; ctx.globalAlpha = al * .7; ctx.beginPath(); ctx.moveTo(X(px), Y(py)); ctx.lineTo(X(bx), Y(by)); ctx.stroke();
      fleck(X(bx), Y(by), (1 + b.k) * dpr, Math.atan2(Y(by) - Y(py), X(bx) - X(px)), b.k > .5 ? COL[3] : COL[2], al); }
    ctx.restore(); ctx.globalAlpha = 1; ctx.globalCompositeOperation = 'source-over';
  };
  // the painting put together without the GPU, for a frame when its live sky is not there (its memory taken back, or a phone that will not draw it): the same parts in the same places, drifting gently
  const PARTS = [[-340, 0, 1420, 1700, 0, 1272, .45, .12, 5, .10], [490, 0, 1420, 650, 1194, 0, .7, .22, 9, .16], [540, 400, 980, 800, 1194, 460, .85, .30, 5, .31], [-200, 760, 1200, 1700, 0, 0, .85, .36, 0, 0], [316, 700, 640, 915, 1572, 460, .85, .30, 4, .4], [-340, 1270, 1420, 1870, 1412, 803, .35, .6, 22, .061], [-340, 1424, 1420, 2004, 0, 803, .8, 1, 0, 0]];
  fx.still = a => { ready(); const cw = cv.width, ch = cv.height, z = 1 + .04 * camZ(), k = ch / 2337; ctx.save(); ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.globalAlpha = a;
    const g = ctx.createLinearGradient(0, 0, 0, ch); g.addColorStop(0, '#111116'); g.addColorStop(.62, '#3a2c3a'); g.addColorStop(.84, '#060508'); g.addColorStop(1, '#060508'); ctx.fillStyle = g; ctx.fillRect(0, 0, cw, ch);
    if (okAt) { ctx.setTransform(z, 0, 0, z, cw * .5 * (1 - z), ch * .62 * (1 - z)); ctx.imageSmoothingQuality = 'high'; for (const [x0, y0, x1, y1, ax, ay, q, par, d, sp] of PARTS) { const w = x1 - x0, h = y1 - y0, wide = Math.max(1, cw / k / 1700); ctx.drawImage(IMG, ax + 1, ay + 1, w * q - 2, h * q - 2, cw / 2 + ((x0 - 540) * wide + d * Math.sin(t * sp)) * k - scPar * par * cw * .03, y0 * k, w * k * wide, h * k); } }
    ctx.restore(); ctx.globalAlpha = 1; fx(a); };
  fx.ready = ready; fx.art = () => { ready(); return okAt ? BMP || IMG : null; }; return fx;
})()
