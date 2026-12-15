(() => { // Inferno, live, over the traced Tungurahua: the lava strands twinkling, glowing blocks rolling down the two fans, the crater breathing,
  // sparks and embers thrown up into the ash column (the column itself billows in the sky shader) and swept up and to the right on the wind
  const Y0 = .445, HS = .16; // the cone's summit and height on screen (as the scenery shader has them)
  const sky = v => v < -.36 ? .99 - (-.36 - v) * .47 : v > .4 ? .98 - (v - .4) * .66 : .96; // the traced skyline, coarsely
  const fanPt = (th, s, asp) => { const v = th * (.36 + 1.9 * s); return [.5 + v * HS / asp, Y0 + (1 - sky(v) + s) * HS]; }; // a point on the lava fans (as the scenery shader lays them out)
  const fanTh = r => r < .55 ? -.42 + (Math.random() - .5) * .5 : .45 + (Math.random() - .5) * .44;
  const TW = Array.from({ length: 40 }, () => ({ th: fanTh(Math.random()), s: .015 + Math.pow(Math.random(), 1.8) * .3, f: Math.random() * 7, w: 2 + Math.random() * 5 }));
  const RB = Array.from({ length: 12 }, () => ({ th: fanTh(Math.random()), off: Math.random(), per: 2.2 + Math.random() * 2.6, len: .2 + Math.random() * .25, k: Math.random() }));
  const EM = Array.from({ length: 34 }, () => ({ off: Math.random(), j: Math.random(), k: Math.random(), f: Math.random() * 7 }));
  const TUNG = [[-2.314, 0.0], [-2.17, 0.068], [-2.08, 0.11], [-1.99, 0.153], [-1.9, 0.195], [-1.81, 0.238], [-1.72, 0.28], [-1.63, 0.323], [-1.54, 0.365], [-1.45, 0.397], [-1.36, 0.435], [-1.27, 0.473], [-1.18, 0.516], [-1.09, 0.569], [-1.0, 0.618], [-0.91, 0.701], [-0.82, 0.757], [-0.73, 0.819], [-0.64, 0.872], [-0.55, 0.914], [-0.5, 0.939], [-0.47, 0.951], [-0.44, 0.962], [-0.41, 0.974], [-0.38, 0.987], [-0.35, 0.999], [-0.32, 0.995], [-0.29, 0.987], [-0.26, 0.978], [-0.23, 0.974], [-0.2, 0.97], [-0.17, 0.967], [-0.14, 0.964], [-0.11, 0.962], [-0.08, 0.96], [-0.05, 0.958], [-0.02, 0.956], [0.01, 0.956], [0.04, 0.956], [0.07, 0.956], [0.1, 0.956], [0.13, 0.957], [0.16, 0.959], [0.19, 0.961], [0.22, 0.964], [0.25, 0.966], [0.28, 0.972], [0.31, 0.978], [0.34, 0.984], [0.37, 0.981], [0.4, 0.961], [0.43, 0.928], [0.46, 0.915], [0.49, 0.895], [0.5, 0.883], [0.59, 0.797], [0.68, 0.726], [0.77, 0.658], [0.86, 0.595], [0.95, 0.538], [1.04, 0.49], [1.13, 0.437], [1.22, 0.38], [1.31, 0.326], [1.4, 0.269], [1.49, 0.217], [1.58, 0.163], [1.67, 0.107], [1.76, 0.052], [1.843, 0.0]]; // the volcano's traced skyline (as the scenery shader has it)
  const tungW = v => tungH(v * (1 + .85 * Math.exp(-v * v * 2.2))); // the same drawn-in summit as the scenery
  const tungH = v => { if (v < TUNG[0][0] || v > TUNG[TUNG.length - 1][0]) return -1; for (let i = 1; i < TUNG.length; i++) if (v <= TUNG[i][0]) { const [a, b] = [TUNG[i - 1], TUNG[i]]; return a[1] + (b[1] - a[1]) * (v - a[0]) / (b[0] - a[0]); } return 0; };
  const fr = x => x - Math.floor(x), hs = (x, y) => { let a = fr(x * .1031), b = fr(y * .1031), c = fr(x * .1031); const d = a * (b + 33.33) + b * (c + 33.33) + c * (a + 33.33); a += d; b += d; c += d; return fr((a + b) * c); }; // the scenery shader's own hash
  const vn = (x, y) => { const i = Math.floor(x), j = Math.floor(y); let f = x - i, g = y - j; f = f * f * (3 - 2 * f); g = g * g * (3 - 2 * g); const a = hs(i, j), b = hs(i + 1, j), c = hs(i, j + 1), d = hs(i + 1, j + 1); return a + (b - a) * f + (c - a) * g + (a - b - c + d) * f * g; };
  const THR = Array.from({ length: 9 }, (_, i) => { const L = i < 6; return { i, L, c0: L ? -.5 + (hs(i, 1) - .5) * .34 : .48 + (hs(i, 1) - .5) * .26, f2: 9 + 5 * hs(i, 2), len: (L ? .62 : .36) * (.55 + .45 * hs(i, 3)), s0: .006 + .03 * hs(i, 4), w: (L ? .085 : .055) * (.6 + .6 * hs(i, 5)) }; }); // the lava rivers, exactly as the scenery paints them
  const flowPt = (T, s, asp) => { const c = T.c0 + .07 * Math.sin(s * T.f2 + T.i * 2.1) + .05 * (vn(T.i * 3, s * 7) - .5) + (T.L ? -.12 : .1) * s, v = c * (.36 + 1.9 * s), h = tungW(v) - s; return [.5 + v * HS / asp, Y0 + (1 - h) * HS, T.w * (.36 + 1.9 * s) * HS / asp]; };
  const BOMB = Array.from({ length: 14 }, () => ({ off: Math.random(), per: 1.6 + Math.random() * 1.8, vx: (Math.random() - .5) * .9, vy: .55 + Math.random() * .55, k: Math.random() })); // the fountain: glowing bombs thrown from the crater
  const DR = Array.from({ length: 46 }, () => ({ x: Math.random(), off: Math.random(), k: Math.random(), f: Math.random() * 7, sw: .5 + Math.random() })); // embers drifting up across the scene from the fire-lit clouds
  const BK = Array.from({ length: 6 }, (_, i) => ({ x: (i + .5) / 6 + (Math.random() - .5) * .12, off: Math.random(), k: Math.random(), f: Math.random() * 7 })); // a few close to the lens, out of focus
  return (a) => {
    const L = SCENE.get('inferno0'); if (!L || a <= .004) return; const fin = Math.min(1, (performance.now() - L.t0) / 450), A = a * fin * clamp01(skyE * 1.15);
    const T = t * .42; // a volcano this size, this far off: everything on it moves slowly
    const cw = cv.width, ch = cv.height, asp = cw / ch, z = 1 + .04 * camZ(), dpr = ch / H;
    const X = u => u * cw - scPar * .35 * cw * .03, Y = v => v * ch; // the cone layer's screen fractions to canvas pixels (its parallax)
    const sx = X(.5), sy = Y(Y0 + .012);
    ctx.save(); ctx.setTransform(z, 0, 0, z, cw * .5 * (1 - z), ch * .62 * (1 - z));
    const warm = softBlob('255,104,38'), hot = softBlob('255,190,110'), white = softBlob('255,244,214');
    ctx.globalCompositeOperation = 'lighter';
    // the strands twinkling: small incandescent flickers scattered over the two fans, brightest near the crater
    for (const p of TW) { const fl = Math.max(0, Math.sin(t * p.w * .4 + p.f)) ** 3; if (fl < .05) continue; const [u, v] = fanPt(p.th, p.s, asp), sz = (.6 + .8 * (1 - p.s / .32)) * dpr;
      ctx.globalAlpha = A * fl * .5 * (1 - p.s * 2.2); ctx.drawImage(hot, X(u) - sz * 2, Y(v) - sz * 2, sz * 4, sz * 4); }
    // glowing blocks rolling down the fans, gathering speed, cooling as they go
    for (const b of RB) { const q = ((T / b.per + b.off) % 1); const s = .02 + b.len * q * q; const [u, v] = fanPt(b.th + .04 * Math.sin(q * 9 + b.k * 6) * q, s, asp);
      const al = A * Math.min(1, q / .08) * (1 - q) * .8, sz = (.8 + .7 * b.k) * dpr * (1 - q * .4); if (al < .01) continue;
      ctx.globalAlpha = al; ctx.drawImage(hot, X(u) - sz * 2, Y(v) - sz * 2, sz * 4, sz * 4); ctx.globalAlpha = al * .25; ctx.drawImage(warm, X(u) - sz * 4, Y(v) - sz * 4, sz * 8, sz * 8); }
    // the crater breathing
    const br = .7 + .2 * Math.sin(T * 1.3) + .1 * Math.sin(T * 3.7);
    ctx.globalAlpha = A * .35 * br; ctx.drawImage(warm, sx - ch * .03, sy - ch * .012, ch * .06, ch * .022);
    // sparks and embers thrown up into the column, swept up and to the right on the wind, flickering out
    for (const e of EM) { const s = (T * (.09 + .07 * e.k) + e.off) % 1, rise = ch * .16 * s * (.55 + .6 * e.k),
        r = rise / ch, x = sx + (e.j - .5) * ch * (.03 + .15 * r) + ch * .9 * r * r + Math.sin(T * 1.7 + e.f) * ch * .008 * s, y = sy - rise; // up the column's neck, as it is drawn
      const fl = .55 + .45 * Math.sin(t * 4 + e.f * 5), al = Math.min(1, s / .05) * Math.pow(1 - s, 1.6) * fl * A; if (al < .01) continue;
      const sz = (.7 + 1. * e.k) * dpr * (1 - s * .5); ctx.globalAlpha = al * .8; ctx.drawImage(warm, x - sz * 2, y - sz * 2, sz * 4, sz * 4); }
    // the lava flowing: a faint surge pulsing down each river, and bright glints in its cracks running down it, quick near the vent and slowing as it cools
    for (const T of THR) { for (let k = 0; k < 2; k++) { const u = fr(t * .42 * (T.L ? .085 : .11) / (.6 + T.len) + k / 2 + hs(T.i, 9)), s = T.s0 + u * T.len, [x, y, w] = flowPt(T, s, asp);
        const al = A * Math.min(1, u / .06) * Math.pow(1 - u, 1.4) * (.75 + .25 * Math.sin(t * 2.5 + T.i + k * 2)); if (al < .01) continue; const r = Math.max(1.5 * dpr, w * cw * .9);
        ctx.globalAlpha = al * .3; ctx.drawImage(warm, X(x) - r * 2.6, Y(y) - r * 2.6, r * 5.2, r * 5.2); }
      const n = T.L ? 18 : 10, sp = (T.L ? .05 : .065) / (.4 + T.len);
      for (let k = 0; k < n; k++) { const ph = fr(t * sp * (.8 + .4 * hs(T.i, k + 40)) + k / n + hs(T.i, k + 20)), u = 1 - Math.pow(1 - ph, 1.7), s = T.s0 + u * T.len * .95, [x, y, w] = flowPt(T, s, asp);
        const al = A * Math.min(1, ph / .05) * Math.pow(1 - u, 1.1) * (.55 + .45 * Math.sin(t * (3 + 2 * hs(T.i, k)) + k * 1.7)); if (al < .02) continue;
        const gx = X(x + (hs(T.i, k + 30) - .5) * 1.3 * w * (1 - .3 * u)), gy = Y(y), r = (.8 + .7 * hs(T.i, k + 50)) * dpr * (1 - .35 * u);
        ctx.globalAlpha = al * .4; ctx.drawImage(warm, gx - r * 3, gy - r * 3.6, r * 6, r * 7.2); ctx.globalAlpha = al * .8; ctx.drawImage(hot, gx - r, gy - r * 2.2, r * 2, r * 4.4); ctx.globalAlpha = al * (1 - u); ctx.drawImage(white, gx - r * .5, gy - r * 1.1, r, r * 2.2); } }
    // the fountain: bombs thrown up out of the crater in arcs, trailing light, falling back onto the slopes
    for (const b of BOMB) { const q = fr(T / b.per + b.off), tt = q * b.per * .9, gx = b.vx * .07, gy = -b.vy * .15, g = .17;
      const pos = T2 => [.5 + gx * T2, Y0 + .006 + gy * T2 + g * T2 * T2 * .5]; const [bx, by] = pos(tt); const vv = (bx - .5) * asp / HS, sy = Y0 + (1 - tungW(vv)) * HS;
      if (by > sy + .004 && tt > .2) continue; const al = A * Math.min(1, q * 10) * (1 - q * .6); if (al < .01) continue;
      ctx.lineCap = 'round'; ctx.strokeStyle = b.k > .5 ? 'rgba(255,200,110,.9)' : 'rgba(255,150,60,.9)'; ctx.lineWidth = (.6 + .6 * b.k) * dpr; const [px, py] = pos(Math.max(0, tt - .09)), tg = ctx.createLinearGradient(X(px), Y(py), X(bx), Y(by)); tg.addColorStop(0, 'rgba(255,140,50,0)'); tg.addColorStop(1, b.k > .5 ? 'rgba(255,200,110,.9)' : 'rgba(255,150,60,.9)'); ctx.strokeStyle = tg; ctx.globalAlpha = al * .6;
      ctx.beginPath(); ctx.moveTo(X(px), Y(py)); ctx.lineTo(X(bx), Y(by)); ctx.stroke(); // a trail fading behind it, never an arrow
      ctx.globalAlpha = al; const r = (.8 + .9 * b.k) * dpr; ctx.drawImage(hot, X(bx) - r * 2, Y(by) - r * 2, r * 4, r * 4); }
    // the crater blazing: a white-gold heart and a broad glow that pulses with the eruption
    { const p = .78 + .14 * Math.sin(T * 2.3) + .08 * Math.sin(T * 5.7 + 1); ctx.globalAlpha = A * .3 * p; ctx.drawImage(warm, sx - ch * .07, sy - ch * .03, ch * .14, ch * .05);
      ctx.globalAlpha = A * .5 * p; ctx.drawImage(softBlob('255,236,190'), sx - ch * .03, sy - ch * .01, ch * .06, ch * .02);
      ctx.globalAlpha = A * p; ctx.drawImage(softBlob('255,252,240'), sx - ch * .012, sy - ch * .006, ch * .024, ch * .012); } // the vent itself, white-hot: the brightest thing on screen
    // the eruption's light on the sea of cloud round the volcano's foot: a warm salmon pool that follows the crater's breathing a moment later
    { const p2 = .8 + .14 * Math.sin(T * 2.3 - .8) + .06 * Math.sin(T * 5.7 + .2); ctx.globalAlpha = A * .1 * p2; ctx.drawImage(softBlob('255,140,90'), sx - cw * .55, Y(.615), cw * 1.1, ch * .09); ctx.globalAlpha = A * .1 * p2; ctx.drawImage(softBlob('255,178,130'), sx - cw * .3, Y(.615), cw * .6, ch * .05); }
    // the lava fountain: a jet of molten rock standing over the crater, flickering, its spray falling back round it (the great light of the scene)
    { const jh = ch * (.032 + .008 * Math.sin(T * 3.1) + .005 * Math.sin(T * 7.3)), jw = ch * .016; // (the fountain's light and body are the sky's fire column now: here only the spray, so nothing sits on top of it)
      for (let k = 0; k < 30; k++) { const q = fr(T * (.65 + .35 * hs(k, 3)) + k / 30), vx = (hs(k, 5) - .5) * jw * 5.5, vy = jh * (1. + .6 * hs(k, 7)), x = sx + vx * q * 1.6, y = sy - vy * 4 * q * (1 - q) * 1.15;
        const al = A * (1 - q * .8) * .85, r = (.8 + 1.1 * hs(k, 9)) * dpr; ctx.globalAlpha = al; ctx.drawImage(hot, x - r * 1.5, y - r * 1.5, r * 3, r * 3); } } // its spray arcing out and falling back
    // embers rising from the fire-lit sea of cloud, carried up and to the right, flickering, thinning out as they climb (denser near the volcano)
    for (const e of DR) { const q = (t * (.011 + .012 * e.k) + e.off) % 1, x0 = (e.x - .5) * (.5 + .9 * e.k) + .5, near = Math.exp(-Math.abs(x0 - .5) * 2.4);
      const x = X(x0) + cw * (.12 * q * q + .015 * Math.sin(t * .7 * e.sw + e.f)) , y = Y(.66 - q * (.42 + .2 * e.k));
      const fl = .5 + .5 * Math.sin(t * (2.2 + 1.8 * e.k) + e.f * 3), al = A * Math.min(1, q / .08) * Math.pow(1 - q, 1.3) * (.35 + .65 * near) * (.45 + .55 * fl); if (al < .01) continue;
      const sz = (.9 + 1.5 * e.k) * dpr; ctx.globalAlpha = Math.min(1, al * 1.3); ctx.drawImage(hot, x - sz * 1.6, y - sz * 1.6, sz * 3.2, sz * 3.2); ctx.globalAlpha = al * .5; ctx.drawImage(warm, x - sz * 5, y - sz * 5, sz * 10, sz * 10); }
    // and a few embers drifting right past the lens, large and out of focus
    for (const b of BK) { const q = (t * (.012 + .008 * b.k) + b.off) % 1, x = cw * (b.x + .08 * Math.sin(t * .2 + b.f) + .1 * q), y = ch * (1.02 - q * 1.1);
      const al = A * Math.sin(q * Math.PI) * (.1 + .05 * Math.sin(t * 1.3 + b.f)) * (y > ch * .55 ? 1 : .3), r = ch * (.014 + .016 * b.k); if (al < .01) continue;
      ctx.globalAlpha = al; ctx.drawImage(warm, x - r, y - r, r * 2, r * 2); ctx.globalAlpha = al * .7; ctx.drawImage(hot, x - r * .55, y - r * .55, r * 1.1, r * 1.1); }
    ctx.restore(); ctx.globalAlpha = 1; ctx.globalCompositeOperation = 'source-over';
  };
})()
