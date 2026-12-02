(() => { // Inferno, live: the eruption plume rolling up from the crater, lit red from below and rose on its sunward side, leaning away downwind;
  // embers and incandescent spatter thrown up over the summit; the crater's glow breathing; light from the lava and the sun trembling on the lake
  const OFF = {};
  const EM = Array.from({ length: 26 }, () => ({ off: Math.random(), j: Math.random(), k: Math.random(), f: Math.random() * 7 }));
  const BM = Array.from({ length: 9 }, () => ({ off: Math.random(), j: Math.random() - .5, k: Math.random(), per: 1.6 + Math.random() * 1.6 }));
  return (a) => {
    const L = SCENE.get('inferno0'); if (!L || a <= .004) return; const fin = Math.min(1, (performance.now() - L.t0) / 450), A = a * fin * clamp01(skyE * 1.15);
    const cw = cv.width, ch = cv.height, asp = cw / ch, z = 1 + .04 * camZ(), dpr = ch / H, Hh = .31;
    const X = (u, par) => u * cw - scPar * par * cw * .03; // a scene layer's screen fraction to canvas pixels
    const sx = X(.45 + .018 * Hh / asp, .35), sy = ch * (.77 - Hh * .975); // the crater, where the scenery puts it
    ctx.save(); ctx.setTransform(z, 0, 0, z, cw * .5 * (1 - z), ch * .62 * (1 - z));
    const warm = softBlob('255,104,38'), hot = softBlob('255,206,140');
    // the plume, painted in its own layer, set rising: two copies swell upward from the crater and cross-fade (summed off screen, so its density never dips)
    SCENE.want('inferno9', 'v3inferno', 3, .02, sceneSun('inferno'), 1.08); const PM = SCENE.get('inferno9');
    if (PM) { const pf = Math.min(1, (performance.now() - PM.t0) / 600), w = PM.c.width, h = Math.round(ch * .5), x0 = (cw - w) / 2 - scPar * .35 * cw * .03, y0 = ch * .02;
      if (!OFF.c || OFF.c.width !== w || OFF.c.height !== h) { OFF.c = document.createElement('canvas'); OFF.c.width = w; OFF.c.height = h; OFF.g = OFF.c.getContext('2d'); }
      const g = OFF.g, ax = sx - x0, ay = sy - y0; g.setTransform(1, 0, 0, 1, 0, 0); g.globalCompositeOperation = 'source-over'; g.globalAlpha = 1; g.clearRect(0, 0, w, h); g.globalCompositeOperation = 'lighter';
      for (let k = 0; k < 2; k++) { const p = (t * .03 + k * .5) % 1, wt = 1 - Math.abs(2 * p - 1), st = .975 + .05 * p; // each copy rises and swells about the crater
        g.globalAlpha = wt; g.drawImage(PM.c, 0, 0, w, h, ax * (1 - st) + (p - .5) * cw * .006, ay * (1 - st) - (p - .5) * ch * .01, w * st, h * st); }
      ctx.globalAlpha = A * pf; ctx.drawImage(OFF.c, x0, y0); }
    // the crater breathing
    ctx.globalCompositeOperation = 'lighter'; const br = .7 + .2 * Math.sin(t * 1.3) + .1 * Math.sin(t * 3.7);
    ctx.globalAlpha = A * .3 * br; ctx.drawImage(warm, sx - ch * .05, sy - ch * .018, ch * .1, ch * .03);
    ctx.globalAlpha = A * .45 * br; ctx.drawImage(hot, sx - ch * .012, sy - ch * .004, ch * .024, ch * .008);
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
