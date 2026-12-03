(() => { // Inferno, live (the eruption plume itself is drawn by the live sky):
  // a lava fountain, embers and incandescent spatter over the summit; the crater's glow breathing; light from the lava and the sun trembling on the lake
  const FT = Array.from({ length: 34 }, () => ({ off: Math.random(), j: Math.random() - .5, k: Math.random(), h: .012 + Math.random() * .03, per: .9 + Math.random() * .9 }));
  const EM = Array.from({ length: 26 }, () => ({ off: Math.random(), j: Math.random(), k: Math.random(), f: Math.random() * 7 }));
  const BM = Array.from({ length: 9 }, () => ({ off: Math.random(), j: Math.random() - .5, k: Math.random(), per: 1.6 + Math.random() * 1.6 }));
  return (a) => {
    const L = SCENE.get('inferno0'); if (!L || a <= .004) return; const fin = Math.min(1, (performance.now() - L.t0) / 450), A = a * fin * clamp01(skyE * 1.15);
    const cw = cv.width, ch = cv.height, asp = cw / ch, z = 1 + .04 * camZ(), dpr = ch / H, Hh = .31;
    const X = (u, par) => u * cw - scPar * par * cw * .03; // a scene layer's screen fraction to canvas pixels
    const sx = X(.45 + .018 * Hh / asp, .35), sy = ch * (.77 - Hh * .975); // the crater, where the scenery puts it
    ctx.save(); ctx.setTransform(z, 0, 0, z, cw * .5 * (1 - z), ch * .62 * (1 - z));
    const warm = softBlob('255,104,38'), hot = softBlob('255,206,140');
    // the lava fountain: incandescent clots flung up from the crater, falling back onto the rim
    ctx.globalCompositeOperation = 'lighter';
    for (const f of FT) { const u = (t / f.per + f.off) % 1, x = sx + f.j * ch * .022 * u, y = sy - ch * f.h * 4 * u * (1 - u), sz = (1 + 1.4 * f.k) * dpr * (1 - u * .4);
      ctx.globalAlpha = A * (1 - u * .5) * .9; ctx.drawImage(hot, x - sz * 2, y - sz * 2, sz * 4, sz * 4); ctx.globalAlpha = A * .25; ctx.drawImage(warm, x - sz * 5, y - sz * 5, sz * 10, sz * 10); }
    // the crater breathing
    ctx.globalCompositeOperation = 'lighter'; const br = .7 + .2 * Math.sin(t * 1.3) + .1 * Math.sin(t * 3.7);
    ctx.globalAlpha = A * .5 * br; ctx.drawImage(warm, sx - ch * .06, sy - ch * .03, ch * .12, ch * .05);
    ctx.globalAlpha = A * .75 * br; ctx.drawImage(hot, sx - ch * .016, sy - ch * .007, ch * .032, ch * .012);
    // embers rising on the heat, drifting downwind, flickering out
    for (const e of EM) { const s = (t * (.11 + .08 * e.k) + e.off) % 1, x = sx + (e.j - .5) * ch * .03 + ch * .09 * s * s + Math.sin(t * 1.7 + e.f) * ch * .006 * s, y = sy - ch * .1 * s * (.6 + .6 * e.k);
      const fl = .55 + .45 * Math.sin(t * 9 + e.f * 5), al = Math.min(1, s / .05) * Math.pow(1 - s, 1.5) * fl * A; if (al < .01) continue;
      const sz = (.8 + 1.1 * e.k) * dpr * (1 - s * .5); ctx.globalAlpha = al * .85; ctx.drawImage(warm, x - sz * 2, y - sz * 2, sz * 4, sz * 4); }
    // incandescent spatter thrown from the crater, arcing down onto the upper cone
    for (const b of BM) { const u = (t / b.per + b.off) % 1; if (u > .7) continue; const q = u / .7, vx = b.j * ch * .09, vy = ch * (.05 + .05 * b.k);
      for (let i = 0; i < 3; i++) { const qq = Math.max(0, q - i * .025), x = sx + vx * qq, y = sy - vy * 4 * qq * (1 - qq) * 1.1 + ch * .03 * qq * qq;
        const sz = (1.6 - i * .4) * dpr; ctx.globalAlpha = A * (1 - q * .6) * (1 - i * .3) * .9; ctx.drawImage(hot, x - sz * 2, y - sz * 2, sz * 4, sz * 4); } }
    // the lake: the lava's light and the low sun trembling in long horizontal slivers
    ctx.globalCompositeOperation = 'screen'; const yL = ch * .778, cols = [[.61, warm, 1], [.47, warm, .6], [.34, warm, .4], [.12, hot, .8]];
    for (let i = 0; i < 40; i++) { const c = cols[i % 4], r1 = (i * .618034) % 1, r2 = (i * .41421) % 1, k = Math.pow((i + .5) / 40, 1.4), y = yL + (ch - yL) * (.03 + .95 * k);
      const life = .5 + .5 * Math.sin(t * (.6 + r2 * .8) + i * 2.1); if (life < .2) continue;
      const len = (6 + 26 * r2) * (.4 + 1.4 * k) * dpr, th = (.5 + 1.4 * k) * dpr, x = X(c[0], .6) + (r1 - .5) * cw * (.03 + .1 * k) + Math.sin(t * .8 + i) * 3 * dpr;
      ctx.globalAlpha = A * c[2] * life * (.25 + .3 * (1 - k)); ctx.drawImage(c[1], x - len / 2, y - th, len, th * 2); }
    ctx.restore(); ctx.globalAlpha = 1; ctx.globalCompositeOperation = 'source-over';
  };
})()
