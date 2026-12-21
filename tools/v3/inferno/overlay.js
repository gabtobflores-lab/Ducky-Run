(() => { // Inferno, live, over the painted volcano: embers and sparks thrown up out of the crater and carried off on the wind, glowing fragments
  // arcing out of the burst, pulses of molten light running down the cracks, the crater breathing. Drawn as an anime painter dabs them:
  // small flat flecks with crisp edges and a faint glow, never soft blobs. (The burst itself is painted live in the sky shader.)
  const XS = .025, YS = .255; // the crater, as the scenery and the sky have it (height units from the screen's middle)
  const fr = x => x - Math.floor(x), hs = (x, y) => { let a = fr(x * .1031), b = fr(y * .1031), c = fr(x * .1031); const d = a * (b + 33.33) + b * (c + 33.33) + c * (a + 33.33); a += d; b += d; c += d; return fr((a + b) * c); }; // the scenery shader's own hash
  const vn = (x, y) => { const i = Math.floor(x), j = Math.floor(y); let f = x - i, g = y - j; f = f * f * (3 - 2 * f); g = g * g * (3 - 2 * g); const a = hs(i, j), b = hs(i + 1, j), c = hs(i, j + 1), d = hs(i + 1, j + 1); return a + (b - a) * f + (c - a) * g + (a - b - c + d) * f * g; };
  const thR = r => .27 + .06 * Math.sin(r * 17 + 1) + .05 * (vn(r * 11, 2) - .5); // the ridge's angle from the crater, as the scenery paints it
  const crack = (i, r) => { const r0 = i === 0 ? .008 : .05 + .045 * i, base = i === 0 ? thR(r) - .035 : thR(r0) - .06 - .05 * i + (r - r0) * (i - 1.5) * .5; // a molten crack's path, as painted
    const u = r * 24 + i * 3.7, n = Math.floor(u), f = u - n, off = ((hs(n, i) - .5) * (1 - f) + (hs(n + 1, i) - .5) * f) * .012;
    return [XS + r * Math.sin(base) + off * Math.cos(base), YS + r * Math.cos(base) - off * Math.sin(base)]; };
  const CR = [[0, .008, .27], [1, .095, .185], [2, .14, .26], [3, .185, .335]]; // each crack: index, where it starts and ends (distance from the crater)
  const chan = (i, r) => { const c = thR(r) - .07 - .27 * i + .04 * Math.sin(r * (9 + 3 * i) + i * 2) + .03 * (vn(r * 14, i * 5) - .5) - .1 * i * r; return [XS + r * Math.sin(c), YS + r * Math.cos(c)]; }; // the molten channels, as painted
  const EM = Array.from({ length: 70 }, () => ({ off: Math.random(), k: Math.random(), j: Math.random(), f: Math.random() * 7, a: Math.random() * 6.3, sp: Math.random() })); // embers off the crater
  const DR = Array.from({ length: 34 }, () => ({ x: Math.random(), y: Math.random(), k: Math.random(), f: Math.random() * 7, a: Math.random() * 6.3 })); // embers drifting through the whole sky
  const BOMB = Array.from({ length: 16 }, () => ({ off: Math.random(), per: 2.2 + Math.random() * 2.2, vx: (Math.random() - .35) * 1.2, vy: .7 + Math.random() * .6, k: Math.random() })); // glowing fragments thrown out in arcs
  const COL = ['255,74,22', '255,120,40', '255,212,90', '255,236,170'];
  return (a) => {
    const L = SCENE.get('inferno0'); if (!L || a <= .004) return; const fin = Math.min(1, (performance.now() - L.t0) / 450), A = a * fin * clamp01(skyE * 1.15);
    const cw = cv.width, ch = cv.height, asp = cw / ch, z = 1 + .04 * camZ(), dpr = ch / H;
    const par = -scPar * .35 * cw * .03, X = u => (.5 + u / asp) * cw + par, Y = v => v * ch; // height units to canvas pixels, on the cone layer (its parallax)
    const sx = X(XS), sy = Y(YS);
    ctx.save(); ctx.setTransform(z, 0, 0, z, cw * .5 * (1 - z), ch * .62 * (1 - z));
    const warm = softBlob('255,104,38'), hot = softBlob('255,190,110');
    ctx.globalCompositeOperation = 'lighter';
    const fleck = (x, y, s, ang, c, al) => { // a painted fleck: a short tapered dab with a faint glow
      ctx.globalAlpha = al * .22; ctx.drawImage(warm, x - s * 3, y - s * 3, s * 6, s * 6);
      ctx.globalAlpha = al; ctx.fillStyle = `rgb(${c})`; ctx.save(); ctx.translate(x, y); ctx.rotate(ang); ctx.beginPath(); ctx.moveTo(-s * 1.6, 0); ctx.quadraticCurveTo(0, -s * .55, s * 1.4, 0); ctx.quadraticCurveTo(0, s * .55, -s * 1.6, 0); ctx.fill(); ctx.restore(); };
    // the crater breathing: its lip flaring and dimming
    const br = .75 + .15 * Math.sin(t * 1.3) + .1 * Math.sin(t * 3.7);
    ctx.globalAlpha = A * .4 * br; ctx.drawImage(warm, sx - ch * .045, sy - ch * .02, ch * .09, ch * .035);
    ctx.globalAlpha = A * .35 * br; ctx.drawImage(softBlob('255,236,190'), sx - ch * .014, sy - ch * .006, ch * .028, ch * .012);
    // pulses of molten light running down the cracks: quick near the crater, slowing as they cool
    for (const [i, r0, r1] of CR) for (let k = 0; k < 3; k++) { const ph = fr(t * (.09 + .02 * i) + k / 3 + hs(i, k + 3)), u = 1 - Math.pow(1 - ph, 1.6), r = r0 + (r1 - r0) * u;
      const [px, py] = crack(i, r), al = A * Math.min(1, ph / .06) * Math.pow(1 - u, 1.2) * (i ? .7 : 1); if (al < .02) continue; const s = (1.3 - .5 * u) * dpr;
      ctx.globalAlpha = al * .5; ctx.drawImage(warm, X(px) - s * 5, Y(py) - s * 5, s * 10, s * 10); ctx.globalAlpha = al; ctx.drawImage(hot, X(px) - s * 1.6, Y(py) - s * 1.6, s * 3.2, s * 3.2); }
    // and slow surges down the molten channels
    for (let i = 0; i < 3; i++) for (let k = 0; k < 2; k++) { const ph = fr(t * (.05 - .008 * i) + k / 2 + i * .31), r = .02 + ph * (.26 - .06 * i), [px, py] = chan(i, r);
      const al = A * Math.min(1, ph / .08) * Math.pow(1 - ph, 1.3) * .5; if (al < .02) continue; const s = ch * (.006 + .03 * r);
      ctx.globalAlpha = al; ctx.drawImage(softBlob('255,170,70'), X(px) - s, Y(py) - s * 1.4, s * 2, s * 2.8); }
    // embers thrown up out of the crater, carried up and off to the right on the wind, flickering out
    for (const e of EM) { const s = fr(t * (.05 + .05 * e.sp) + e.off), up = s * (.18 + .22 * e.k);
      const x = XS + (e.j - .5) * (.03 + .25 * up) + up * up * 2.2 + .01 * Math.sin(t * 1.3 + e.f), y = YS - .01 - up;
      const fl = .6 + .4 * Math.sin(t * (3 + 4 * e.k) + e.f * 5), al = A * Math.min(1, s / .04) * Math.pow(1 - s, 1.3) * fl; if (al < .02) continue;
      fleck(X(x), Y(y), (1.3 + 2 * e.k) * dpr * (1 - .4 * s), e.a + t * (1 + e.k), COL[Math.min(3, (e.k * 2.6 + s * 1.2) | 0)], al); }
    // embers drifting through the whole sky, slowly, like the reference's scattered sparks
    for (const d of DR) { const x = fr(d.x + t * (.004 + .006 * d.k)) * (1.2 * asp) - .6 * asp, y = .04 + fr(d.y - t * (.003 + .004 * d.k)) * .62;
      const fl = .55 + .45 * Math.sin(t * (1.5 + 2 * d.k) + d.f), al = A * fl * (.35 + .4 * d.k) * Math.min(1, (.66 - y) / .08); if (al < .02) continue;
      fleck(X(x) - par * (1 - d.k), Y(y), (1.1 + 1.9 * d.k) * dpr, d.a + t * .4, d.k > .7 ? COL[2] : d.k > .35 ? COL[1] : COL[0], al); }
    // glowing fragments arcing out of the burst, trailing light, falling back onto the slopes
    ctx.lineCap = 'round';
    for (const b of BOMB) { const q = fr(t / b.per + b.off), tt = q * b.per * .8, gx = b.vx * .05, gy = -b.vy * .11, g = .12;
      const pos = T2 => [XS + gx * T2, YS - .006 + gy * T2 + g * T2 * T2 * .5], [bx, by] = pos(tt); if (by > YS + .05) continue;
      const al = A * Math.min(1, q * 8) * (1 - q * .7) * .9; if (al < .02) continue;
      const [px, py] = pos(Math.max(0, tt - .18)), tg = ctx.createLinearGradient(X(px), Y(py), X(bx), Y(by)); tg.addColorStop(0, 'rgba(255,90,30,0)'); tg.addColorStop(1, b.k > .5 ? 'rgba(255,214,120,.95)' : 'rgba(255,130,50,.95)');
      ctx.strokeStyle = tg; ctx.lineWidth = (.8 + .8 * b.k) * dpr; ctx.globalAlpha = al * .7; ctx.beginPath(); ctx.moveTo(X(px), Y(py)); ctx.lineTo(X(bx), Y(by)); ctx.stroke();
      fleck(X(bx), Y(by), (1 + b.k) * dpr, Math.atan2(Y(by) - Y(py), X(bx) - X(px)), b.k > .5 ? COL[3] : COL[2], al); }
    ctx.restore(); ctx.globalAlpha = 1; ctx.globalCompositeOperation = 'source-over';
  };
})()
