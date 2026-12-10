(() => { // Inferno, live, over the traced Tungurahua: the lava strands twinkling, glowing blocks rolling down the two fans, the crater breathing,
  // sparks and embers thrown up into the ash column (the column itself billows in the sky shader) and swept up and to the right on the wind
  const Y0 = .445, HS = .16; // the cone's summit and height on screen (as the scenery shader has them)
  const sky = v => v < -.36 ? .99 - (-.36 - v) * .47 : v > .4 ? .98 - (v - .4) * .66 : .96; // the traced skyline, coarsely
  const fanPt = (th, s, asp) => { const v = th * (.36 + 1.9 * s); return [.5 + v * HS / asp, Y0 + (1 - sky(v) + s) * HS]; }; // a point on the lava fans (as the scenery shader lays them out)
  const fanTh = r => r < .55 ? -.42 + (Math.random() - .5) * .5 : .45 + (Math.random() - .5) * .44;
  const TW = Array.from({ length: 40 }, () => ({ th: fanTh(Math.random()), s: .015 + Math.pow(Math.random(), 1.8) * .3, f: Math.random() * 7, w: 2 + Math.random() * 5 }));
  const RB = Array.from({ length: 12 }, () => ({ th: fanTh(Math.random()), off: Math.random(), per: 2.2 + Math.random() * 2.6, len: .2 + Math.random() * .25, k: Math.random() }));
  const EM = Array.from({ length: 34 }, () => ({ off: Math.random(), j: Math.random(), k: Math.random(), f: Math.random() * 7 }));
  const DR = Array.from({ length: 46 }, () => ({ x: Math.random(), off: Math.random(), k: Math.random(), f: Math.random() * 7, sw: .5 + Math.random() })); // embers drifting up across the scene from the fire-lit clouds
  const BK = Array.from({ length: 6 }, (_, i) => ({ x: (i + .5) / 6 + (Math.random() - .5) * .12, off: Math.random(), k: Math.random(), f: Math.random() * 7 })); // a few close to the lens, out of focus
  return (a) => {
    const L = SCENE.get('inferno0'); if (!L || a <= .004) return; const fin = Math.min(1, (performance.now() - L.t0) / 450), A = a * fin * clamp01(skyE * 1.15);
    const cw = cv.width, ch = cv.height, asp = cw / ch, z = 1 + .04 * camZ(), dpr = ch / H;
    const X = u => u * cw - scPar * .35 * cw * .03, Y = v => v * ch; // the cone layer's screen fractions to canvas pixels (its parallax)
    const sx = X(.5), sy = Y(Y0 + .012);
    ctx.save(); ctx.setTransform(z, 0, 0, z, cw * .5 * (1 - z), ch * .62 * (1 - z));
    const warm = softBlob('255,104,38'), hot = softBlob('255,190,110');
    ctx.globalCompositeOperation = 'lighter';
    // the strands twinkling: small incandescent flickers scattered over the two fans, brightest near the crater
    for (const p of TW) { const fl = Math.max(0, Math.sin(t * p.w + p.f)) ** 3; if (fl < .05) continue; const [u, v] = fanPt(p.th, p.s, asp), sz = (.6 + .8 * (1 - p.s / .32)) * dpr;
      ctx.globalAlpha = A * fl * .5 * (1 - p.s * 2.2); ctx.drawImage(hot, X(u) - sz * 2, Y(v) - sz * 2, sz * 4, sz * 4); }
    // glowing blocks rolling down the fans, gathering speed, cooling as they go
    for (const b of RB) { const q = ((t / b.per + b.off) % 1); const s = .02 + b.len * q * q; const [u, v] = fanPt(b.th + .04 * Math.sin(q * 9 + b.k * 6) * q, s, asp);
      const al = A * Math.min(1, q / .08) * (1 - q) * .8, sz = (.8 + .7 * b.k) * dpr * (1 - q * .4); if (al < .01) continue;
      ctx.globalAlpha = al; ctx.drawImage(hot, X(u) - sz * 2, Y(v) - sz * 2, sz * 4, sz * 4); ctx.globalAlpha = al * .25; ctx.drawImage(warm, X(u) - sz * 4, Y(v) - sz * 4, sz * 8, sz * 8); }
    // the crater breathing
    const br = .7 + .2 * Math.sin(t * 1.3) + .1 * Math.sin(t * 3.7);
    ctx.globalAlpha = A * .35 * br; ctx.drawImage(warm, sx - ch * .03, sy - ch * .012, ch * .06, ch * .022);
    // sparks and embers thrown up into the column, swept up and to the right on the wind, flickering out
    for (const e of EM) { const s = (t * (.09 + .07 * e.k) + e.off) % 1, rise = ch * .16 * s * (.55 + .6 * e.k),
        r = rise / ch, x = sx + (e.j - .5) * ch * (.03 + .15 * r) + ch * .9 * r * r + Math.sin(t * 1.7 + e.f) * ch * .008 * s, y = sy - rise; // up the column's neck, as it is drawn
      const fl = .55 + .45 * Math.sin(t * 9 + e.f * 5), al = Math.min(1, s / .05) * Math.pow(1 - s, 1.6) * fl * A; if (al < .01) continue;
      const sz = (.7 + 1. * e.k) * dpr * (1 - s * .5); ctx.globalAlpha = al * .8; ctx.drawImage(warm, x - sz * 2, y - sz * 2, sz * 4, sz * 4); }
    // embers rising from the fire-lit sea of cloud, carried up and to the right, flickering, thinning out as they climb (denser near the volcano)
    for (const e of DR) { const q = (t * (.018 + .02 * e.k) + e.off) % 1, x0 = (e.x - .5) * (.5 + .9 * e.k) + .5, near = Math.exp(-Math.abs(x0 - .5) * 2.4);
      const x = X(x0) + cw * (.12 * q * q + .015 * Math.sin(t * .7 * e.sw + e.f)) , y = Y(.66 - q * (.42 + .2 * e.k));
      const fl = .5 + .5 * Math.sin(t * (5 + 4 * e.k) + e.f * 3), al = A * Math.min(1, q / .08) * Math.pow(1 - q, 1.3) * (.35 + .65 * near) * (.45 + .55 * fl); if (al < .01) continue;
      const sz = (.9 + 1.5 * e.k) * dpr; ctx.globalAlpha = Math.min(1, al * 1.3); ctx.drawImage(hot, x - sz * 1.6, y - sz * 1.6, sz * 3.2, sz * 3.2); ctx.globalAlpha = al * .5; ctx.drawImage(warm, x - sz * 5, y - sz * 5, sz * 10, sz * 10); }
    // and a few embers drifting right past the lens, large and out of focus
    for (const b of BK) { const q = (t * (.012 + .008 * b.k) + b.off) % 1, x = cw * (b.x + .08 * Math.sin(t * .2 + b.f) + .1 * q), y = ch * (1.02 - q * 1.1);
      const al = A * Math.sin(q * Math.PI) * (.32 + .14 * Math.sin(t * 1.3 + b.f)), r = ch * (.02 + .022 * b.k); if (al < .01) continue;
      ctx.globalAlpha = al; ctx.drawImage(warm, x - r, y - r, r * 2, r * 2); ctx.globalAlpha = al * .7; ctx.drawImage(hot, x - r * .55, y - r * .55, r * 1.1, r * 1.1); }
    ctx.restore(); ctx.globalAlpha = 1; ctx.globalCompositeOperation = 'source-over';
  };
})()
