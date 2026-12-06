(() => { // Inferno, live, over the traced Tungurahua: the lava strands twinkling, glowing blocks rolling down the two fans, the crater breathing,
  // the ash plume rolling up from its baked glowing base and drifting downwind, embers rising on the heat
  const Y0 = .435, HS = .175, K = HS / .40; // the cone's summit and height on screen (as the scenery shader has them)
  const fanPt = (th, s, asp) => [.5 + th * (.42 + 1.9 * s) * HS / asp, Y0 + .009 * K + s * HS]; // a point on the lava fans (as the scenery shader lays them out), in screen fractions
  const fanTh = r => r < .55 ? -.42 + (Math.random() - .5) * .5 : .45 + (Math.random() - .5) * .44;
  const TW = Array.from({ length: 46 }, () => ({ th: fanTh(Math.random()), s: .015 + Math.pow(Math.random(), 1.8) * .26, f: Math.random() * 7, w: 2 + Math.random() * 5 }));
  const RB = Array.from({ length: 11 }, () => ({ th: fanTh(Math.random()), off: Math.random(), per: 2.2 + Math.random() * 2.6, len: .18 + Math.random() * .25, k: Math.random() }));
  const PF = Array.from({ length: 16 }, (_, i) => ({ off: i / 16 + Math.random() * .04, j: Math.random() - .5, k: Math.random() }));
  const EM = Array.from({ length: 24 }, () => ({ off: Math.random(), j: Math.random(), k: Math.random(), f: Math.random() * 7 }));
  return (a) => {
    const L = SCENE.get('inferno0'); if (!L || a <= .004) return; const fin = Math.min(1, (performance.now() - L.t0) / 450), A = a * fin * clamp01(skyE * 1.15);
    const cw = cv.width, ch = cv.height, asp = cw / ch, z = 1 + .04 * camZ(), dpr = ch / H;
    const X = u => u * cw - scPar * .35 * cw * .03, Y = v => v * ch; // the cone layer's screen fractions to canvas pixels (its parallax)
    const sx = X(.5), sy = Y(Y0 + .004 * K);
    ctx.save(); ctx.setTransform(z, 0, 0, z, cw * .5 * (1 - z), ch * .62 * (1 - z));
    const warm = softBlob('255,104,38'), hot = softBlob('255,214,150'), ash = softBlob('112,118,136'), glowA = softBlob('255,80,40');
    ctx.globalCompositeOperation = 'lighter';
    // the strands twinkling: small incandescent flickers scattered over the two fans, brightest near the crater
    for (const p of TW) { const fl = Math.max(0, Math.sin(t * p.w + p.f)) ** 3; if (fl < .05) continue; const [u, v] = fanPt(p.th, p.s, asp), sz = (.8 + 1.1 * (1 - p.s / .3)) * dpr;
      ctx.globalAlpha = A * fl * .7 * (1 - p.s * 2.2); ctx.drawImage(hot, X(u) - sz * 2, Y(v) - sz * 2, sz * 4, sz * 4); }
    // glowing blocks rolling down the fans, gathering speed, cooling as they go
    for (const b of RB) { const q = ((t / b.per + b.off) % 1); const s = .02 + b.len * q * q; const [u, v] = fanPt(b.th + .04 * Math.sin(q * 9 + b.k * 6) * q, s, asp);
      const al = A * Math.min(1, q / .08) * (1 - q) * .95, sz = (1. + .9 * b.k) * dpr * (1 - q * .4); if (al < .01) continue;
      ctx.globalAlpha = al; ctx.drawImage(hot, X(u) - sz * 2, Y(v) - sz * 2, sz * 4, sz * 4); ctx.globalAlpha = al * .35; ctx.drawImage(warm, X(u) - sz * 5, Y(v) - sz * 5, sz * 10, sz * 10); }
    // the crater breathing
    const br = .7 + .2 * Math.sin(t * 1.3) + .1 * Math.sin(t * 3.7);
    ctx.globalAlpha = A * .45 * br; ctx.drawImage(warm, sx - ch * .035, sy - ch * .014, ch * .07, ch * .025);
    ctx.globalAlpha = A * .6 * br; ctx.drawImage(hot, sx - ch * .01, sy - ch * .005, ch * .02, ch * .008);
    // the ash plume rolling up from its glowing base: soft puffs, lit red underneath low down, greying as they rise and drift downwind
    ctx.globalCompositeOperation = 'source-over';
    for (const p of PF) { const q = (t * .055 + p.off) % 1, rise = .025 + q * .14, u = .5 + p.j * .008 + rise * rise * 2.6 / asp,
        v = Y0 - rise, r = ch * (.007 + .038 * q) * (.8 + .4 * p.k), al = A * Math.min(1, q / .12) * Math.pow(1 - q, 1.4) * .55; if (al < .01) continue;
      const x = X(u), y = Y(v);
      ctx.globalAlpha = al; ctx.drawImage(ash, x - r, y - r, r * 2, r * 2);
      if (q < .35) { ctx.globalCompositeOperation = 'lighter'; ctx.globalAlpha = al * (1 - q / .35) * .5; ctx.drawImage(glowA, x - r * .8, y - r * .3, r * 1.6, r * 1.2); ctx.globalCompositeOperation = 'source-over'; } }
    // embers rising on the heat, drifting downwind, flickering out
    ctx.globalCompositeOperation = 'lighter';
    for (const e of EM) { const s = (t * (.1 + .07 * e.k) + e.off) % 1, x = sx + (e.j - .5) * ch * .016 + ch * .06 * s * s + Math.sin(t * 1.7 + e.f) * ch * .006 * s, y = sy - ch * .07 * s * (.6 + .6 * e.k);
      const fl = .55 + .45 * Math.sin(t * 9 + e.f * 5), al = Math.min(1, s / .05) * Math.pow(1 - s, 1.5) * fl * A; if (al < .01) continue;
      const sz = (.8 + 1.1 * e.k) * dpr * (1 - s * .5); ctx.globalAlpha = al * .85; ctx.drawImage(warm, x - sz * 2, y - sz * 2, sz * 4, sz * 4); }
    ctx.restore(); ctx.globalAlpha = 1; ctx.globalCompositeOperation = 'source-over';
  };
})()
