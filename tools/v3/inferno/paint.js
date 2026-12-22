(() => { // 1.3 Inferno, painted stroke by stroke, the way a background artist paints anime concept art, once, into the scenery canvas (seeded, so it
  // is the same painting every time). First an underpainting of big soft value masses authored from simple functions and hand-placed
  // control points: the dark sky, the volcano's blazing left face and dark right face, the rock buttress, the mist at its foot, the cloud
  // masses. Then each mass is repainted with three passes of bristle-textured brush dabs, large, medium and small; each dab takes the
  // underpainting's colour at its centre with a little jitter, quantised so it reads as a deliberate stroke, and lies along a flow field
  // (down the slope on the mountain, round the billow in smoke). Edges are lost and found: each mass is cut by a mask that is crisp only where
  // light meets dark (the ridge, a lit crest) and dissolves everywhere else. Accents last: molten cracks, near-black foreground peaks.
  // The burst is painted onto its own canvas so the overlay can keep it breathing. The work runs a few milliseconds a frame, so it never stalls.
  const XS = .02, YS = .3; // the crater, in height units (X from the screen's middle, Y down from the top)
  const fr = x => x - Math.floor(x), hs = (x, y) => { let a = fr(x * .1031), b = fr(y * .1031), c = fr(x * .1031); const d = a * (b + 33.33) + b * (c + 33.33) + c * (a + 33.33); a += d; b += d; c += d; return fr((a + b) * c); };
  const vn = (x, y) => { const i = Math.floor(x), j = Math.floor(y); let f = x - i, g = y - j; f = f * f * (3 - 2 * f); g = g * g * (3 - 2 * g); const a = hs(i, j), b = hs(i + 1, j), c = hs(i, j + 1), d = hs(i + 1, j + 1); return a + (b - a) * f + (c - a) * g + (a - b - c + d) * f * g; };
  const fbm = (x, y, o = 4) => { let v = 0, a = .5, n = 0; for (let k = 0; k < o; k++) { v += a * vn(x, y); n += a; const x2 = x * 1.6 - y * 1.2 + 1.7; y = x * 1.2 + y * 1.6 + 9.2; x = x2; a *= .5; } return v / n; };
  const bil = (x, y, o = 3) => { let v = 0, a = .5, n = 0; for (let k = 0; k < o; k++) { v += a * (1 - Math.abs(vn(x, y) * 2 - 1)); n += a; const x2 = x * 1.7 - y * 1.1 + 3.1; y = x * 1.1 + y * 1.7 + 1.3; x = x2; a *= .5; } return v / n; }; // billowed: round heads split by creases
  const cl = (x, a = 0, b = 1) => x < a ? a : x > b ? b : x, sm = (a, b, x) => { const t = cl((x - a) / (b - a)); return t * t * (3 - 2 * t); };
  const mix = (a, b, t) => [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t];
  const hex = s => [parseInt(s.slice(0, 2), 16) / 255, parseInt(s.slice(2, 4), 16) / 255, parseInt(s.slice(4, 6), 16) / 255];
  const C = { ink: hex('111116'), smoke: hex('292333'), red: hex('a71918'), orange: hex('ff4a16'), yellow: hex('ffd45a'), cream: hex('fff2cc'), salmon: hex('ff845a'), rose: hex('c4566a'),
    lav: hex('6e6680'), lavD: hex('3a3346'), char: hex('17141d'), maroon: hex('4a1016'), violet: hex('241d2c') };
  const pl = (P, x) => { if (x <= P[0][0]) return P[0][1]; for (let i = 1; i < P.length; i++) if (x <= P[i][0]) { const [a, b] = [P[i - 1], P[i]]; return a[1] + (b[1] - a[1]) * (x - a[0]) / (b[0] - a[0]); } return P[P.length - 1][1]; };
  const E = [XS + .05, .19]; // where the eruption's light comes from: the heart of the burst
  /* ---- the volcano: an asymmetric mass, a shoulder on its left, a broken, stepped ridge on its right ---- */
  const LS = [[0, 0], [.012, .006], [.05, .07], [.082, .108], [.1, .118], [.135, .13], [.16, .15], [.22, .22], [.32, .33], [.5, .51]]; // the left skyline (distance left of the crater, depth below it): the shoulder at .09-.12
  const RS = [[0, 0], [.012, .004], [.032, .062], [.052, .068], [.07, .112], [.098, .12], [.116, .17], [.146, .178], [.17, .232], [.2, .24], [.3, .36], [.5, .56]]; // the right one, stepped
  const vsky = X => { const d = X - XS; const y = d < 0 ? pl(LS, -d) : pl(RS, d); return YS + y + .004 * (vn(X * 90, 3) - .5) + .002 * (vn(X * 260, 5) - .5); };
  const RG = [[0, .0], [.04, .026], [.07, .04], [.1, .066], [.13, .082], [.17, .118], [.2, .132], [.25, .17], [.32, .22], [.5, .34]]; // the ridge: X right of the crater by depth, broken into steps
  const ridgeX = Y => XS + pl(RG, Y - YS) + .006 * (vn(Y * 40, 7) - .5);
  const butX = Y => XS + .1 + .12 * (Y - .5), butW = Y => cl((Y - .48) * .45, 0, .08); // the dark rock buttress emerging mid-slope beside the ridge, widening as it falls
  const volD = (X, Y) => (Y - vsky(X)) * 12;
  const volCol = (X, Y) => {
    const dx = X - XS, dy = Y - YS, r = Math.hypot(dx, dy), s = X - ridgeX(Y);
    const fa = Math.atan2(dx, dy + .02), band = fbm(fa * 7 + 3, r * 3 + 2, 3) - .5; // broad bands down the fall lines, as the strokes lay them
    let L = .64 + .26 * Math.exp(-r / .05) + .1 * Math.exp(-r / .14) + .3 * sm(-.02, -.11, s) * sm(.3, .06, dy) - .16 * sm(.26, .55, dy) + band * .36;
    L += .3 * Math.exp(-(((s + .014) / .008) ** 2)) * sm(.36, .04, dy); // a molten streak down the ridge's lit side
    L -= .5 * sm(-.05, -.02, s) * sm(.02, -.01, s) * sm(.36, .14, dy) * sm(.45, .62, fbm(fa * 30, r * 7, 3)); // dark rock clustered along the ridge
    const rk = fbm(fa * 16 + 4 + r * 9, r * 11, 3); const rq = rk + .14 * sm(-.06, 0, s) + .06 * sm(.3, .5, dy); L -= .22 * sm(.58, .62, rq) + .25 * sm(.68, .72, rq); // deep red and dark rock in short broken strokes, swept down and across the slope // dark rock strokes in clusters
    let c = palV(L);
    const far = sm(-.004, .008, s + .006 * (vn(Y * 60, 2) - .5)) * sm(.42, .28, dy); // the dark face beyond the ridge
    if (far > 0) { const fv = fbm(X * 8, Y * 7 + 5, 3); const edgeR = sm(.03, .09, X - ridgeX(Y)); const cf = mix(mix(hex('8a2218'), hex('d4401a'), sm(.42, .66, fv)), mix(C.violet, hex('3a2c40'), fv), edgeR * sm(.3, .05, dy) * .7); c = mix(c, cf, far); }
    const bw = butW(Y); if (bw > 0) { const u = (X - butX(Y)) / bw, bm = sm(1, .8, Math.abs(u) + .25 * (fbm(X * 14, Y * 10, 3) - .5)); // the buttress: near-black rock, its left edge catching the fire
      if (bm > 0) { const rim = sm(-.5, -.9, u) + .7 * sm(.04, 0, Y - .45 - Math.abs(u) * bw * .6); c = mix(c, mix(mix(hex('24121a'), hex('5a1a1c'), fbm(X * 20, Y * 12, 3)), hex('e04a1c'), cl(rim) * .85), bm); } }
    { const w = fbm(X * 6 + fbm(X * 3, Y * 8, 2) * .8, Y * 14, 3), band = Math.exp(-(((Y - .62 - .04 * Math.sin(X * 8)) / .07) ** 2)) * sm(.12, -.08, X); c = mix(c, mix(hex('e98a72'), hex('ffb090'), sm(.55, .7, w)), sm(.38, .58, w) * band * .85); } // salmon mist drifting over the lower left flank
    const mist = sm(.68, .86, Y + .05 * (fbm(X * 5, Y * 9, 3) - .5)); c = mix(c, mix(hex('b85a52'), hex('1e1824'), sm(.76, .9, Y) + .6 * sm(.1, .3, Math.abs(X - XS + .03))), mist * .92); // the foot lost in smoky mist, darkening toward the play area // the foot lost in mist
    return c; };
  const palV = L => { L = cl(L, 0, 1.15); let c = mix(hex('1a0c12'), hex('4a0e14'), sm(0, .16, L)); c = mix(c, C.red, sm(.14, .38, L)); c = mix(c, hex('e0301a'), sm(.36, .52, L)); c = mix(c, C.orange, sm(.5, .64, L));
    c = mix(c, hex('ff7a20'), sm(.62, .76, L)); c = mix(c, hex('ffa832'), sm(.74, .88, L)); c = mix(c, C.yellow, sm(.86, .98, L)); return mix(c, C.cream, sm(.98, 1.12, L)); };
  /* ---- cloud masses from hand-placed billows: a soft union, broken by billowed noise ---- */
  const blobD = (B, X, Y, nk, na, K = 9) => { let s = 0; for (const [x, y, rx, ry, w = 1] of B) { const d = Math.hypot((X - x) / rx, (Y - y) / ry); s += Math.exp(K * (1 - d) * w); } return Math.log(s + 1e-9) / K + na * (bil(X * nk, Y * nk * 1.3) - .5); };
  const grad = (f, X, Y) => { const e = .004, a = f(X, Y); return [(f(X + e, Y) - a) / e, (f(X, Y + e) - a) / e]; };
  const mass = (B, nk, na, look, K = 9) => { const D = (X, Y) => blobD(B, X, Y, nk, na, K), D0 = (X, Y) => blobD(B, X, Y, nk, 0, K); // a cloud mass: its density, colour and edges
    return { D, col: (X, Y) => { const g = grad(D0, X, Y), gl = Math.hypot(g[0], g[1]) + 1e-6, n = [-g[0] / gl, -g[1] / gl]; // the outward normal (of the big shapes)
      const toE = [E[0] - X, E[1] - Y], te = Math.hypot(...toE), fire = (n[0] * toE[0] + n[1] * toE[1]) / te, up = -n[1], d = D(X, Y), dist = Math.max(0, d) / gl, near = Math.exp(-te / look.reach);
      const rim = sm(.035, 0, dist), dep = sm(0, .09, dist), br = (bil(X * nk * .5, Y * nk * .7) - .5) * (1 - dep) * .6; // how near the surface, how deep in; and the billows within
      let c = mix(look.lit, look.body, cl(sm(-.3, .5, -up) * rim + dep * .9 - br * .7)); // lit along the crowns and on the heads of the billows, darker deep in
      c = mix(c, look.shade, sm(.3, 1, dep) * .45 + sm(.1, .9, -up) * .35);
      c = mix(c, mix(look.warm, look.hot, near), cl(sm(.1, .7, fire) * (1 - dep * .6) * near * 2.2 + near * look.glow)); // warm where it faces the fire
      return c; }, edge: (X, Y) => { const g = grad(D0, X, Y), gl = Math.hypot(g[0], g[1]) + 1e-6, n = [-g[0] / gl, -g[1] / gl], toE = [E[0] - X, E[1] - Y], te = Math.hypot(...toE);
      const lit = Math.max(-n[1] * .8, (n[0] * toE[0] + n[1] * toE[1]) / te * Math.exp(-te / look.reach) * 1.6); return (.018 + (.0012 - .018) * sm(.25, .7, lit)) * (look.soft || 1); },
      flow: (X, Y) => { const g = grad(D0, X, Y), gl = Math.hypot(g[0], g[1]) + 1e-6, a = Math.atan2(g[0], -g[1]), k = sm(.06, .01, Math.max(0, D(X, Y)) / gl); return Math.atan2(Math.sin(a) * (.25 + .75 * k), Math.cos(a)) + .2 * (vn(X * 12, Y * 12) - .5); }, big: 2, jt: .3, al: .6, fat: 1.5, smooth: 1, dS: 20 }; }; // round the curl at the crests, broad and level within
  const L_lav = { lit: hex('948aa4'), body: hex('595066'), shade: hex('2a2432'), warm: hex('8a4a52'), hot: hex('f08a70'), reach: .14, glow: .05 };
  const L_dark = { lit: hex('3a3344'), body: hex('1e1a24'), shade: hex('110f15'), warm: hex('5a2228'), hot: hex('c4503c'), reach: .12, glow: .03 };
  const L_head = { lit: hex('ffa070'), body: hex('ff7c52'), shade: hex('b8425a'), warm: hex('ff8a5a'), hot: hex('ffb880'), reach: .2, glow: .35, soft: 1.6 };
  const EL = []; // the masses, back to front: { name, box: [x0, y0, x1, y1], D, col, edge, flow, n: strokes per pass weight }
  const addMass = (name, B, nk, na, look, box, w = 1) => { const m = mass(B, nk, na, look); EL.push(Object.assign({ name, box, w }, m)); };
  addMass('lavL', [[-.26, .37, .09, .05], [-.17, .35, .06, .045], [-.11, .38, .05, .04], [-.06, .41, .035, .03], [-.3, .45, .1, .06], [-.2, .44, .08, .055], [-.12, .47, .06, .05], [-.22, .52, .1, .07], [-.14, .315, .025, .02], [-.21, .325, .03, .022]], 9, .22, L_lav, [-.4, .26, 0, .64]);
  addMass('lavR', [[.17, .4, .05, .035], [.24, .38, .07, .045], [.31, .41, .08, .05], [.2, .45, .08, .05], [.14, .43, .035, .03], [.27, .345, .03, .02]], 9, .22, L_lav, [.08, .3, .42, .56]);
  addMass('darkTL', [[-.3, .03, .14, .1], [-.18, .1, .1, .07], [-.1, .16, .07, .05], [-.2, .2, .11, .06], [-.32, .25, .12, .06], [-.05, .08, .05, .05], [-.12, .01, .08, .06]], 7, .26, L_dark, [-.45, -.1, .05, .34]);
  addMass('head', [[.12, .05, .17, .11], [.02, .03, .1, .08], [.24, .02, .12, .1], [.17, .13, .1, .06], [-.04, .1, .05, .045], [.3, .11, .09, .06], [.07, .14, .06, .04]], 6, .2, L_head, [-.12, -.12, .45, .24]);
  addMass('smokeR', [[.14, .225, .055, .03], [.21, .21, .07, .035], [.29, .2, .07, .04], [.18, .255, .06, .03], [.26, .245, .07, .03]], 12, .34, L_dark, [.06, .14, .42, .3]);
  EL.push({ name: 'volcano', box: [-.45, YS - .01, .45, 1], D: volD, col: volCol, w: 1.6,
    edge: (X, Y) => Y > .66 ? .03 : .0012, // crisp against the sky; its foot lost in the mist
    flow: (X, Y) => { const s = X - ridgeX(Y), a = Math.atan2(Y - YS + .03, X - XS); return a + (s < 0 ? .22 : -.12) + .3 * (vn(X * 25, Y * 25) - .5); } });
  /* the sea of cloud: four broad banks, overlapping, with long soft gaps, dark charcoal-violet, salmon only near the volcano */
  const BANKS = [[.86, -.42, .08, 11, .8], [.885, -.06, .42, 23, .9], [.93, -.45, .04, 37, 1], [.98, -.12, .45, 51, 1.1]]; // base, x from, x to, seed, size
  BANKS.forEach(([base, xa, xb, sd, sz], i) => { const B = []; let x = xa; // irregular heaps along the bank: sizes vary tenfold
    while (x < xb) { const h = hs(sd, x * 97), r = (.03 + .07 * h) * sz, cx = x + r * .8, cy = base - r * (.35 + .45 * hs(sd + 1, x * 53)); B.push([cx, cy, r * 1.15, r * .9]); // a heap
      const nk = 2 + (hs(sd + 3, x * 17) * 3 | 0); for (let k = 0; k < nk; k++) { const a = -2.6 + 2.2 * hs(sd + 4 + k, x * 41), rr = r * (.12 + .22 * hs(sd + 6 + k, x * 23)); B.push([cx + Math.cos(a) * r * .95, cy + Math.sin(a) * r * .75, rr, rr * .9]); } // small billows riding on its crown
      x += r * (1.1 + .7 * hs(sd + 2, x * 31)); }
    const m = mass(B.concat([[(xa + xb) / 2, base + .05, (xb - xa) * .55, .06]]), 14, .06, { lit: hex('26202e'), body: hex('110e16'), shade: hex('07060a'), warm: hex('4a2430'), hot: hex('c8685e'), reach: .09 + .02 * i, glow: 0 }, 40);
    const D0 = m.D; m.D = (X, Y) => Math.min(D0(X, Y), (base + .1 - Y) * 8, (X - xa + .04) * 6, (xb + .04 - X) * 6); // dissolving below and at its ends
    m.col = (X, Y) => { // the bank's billows as a painter lays them: each lit along its crown, darkening down into the one beneath; the nearest billow wins
      let best = null, bz = -1e9; for (const [x, y, rx, ry] of B) { const u = (X - x) / rx; if (Math.abs(u) >= 1) continue; const top = y - ry * Math.sqrt(1 - u * u); if (Y < top || Y > y + ry) continue; if (y > bz) { bz = y; best = [x, y, rx, ry, top]; } }
      const near = Math.exp(-Math.abs(X - XS) / .15) * Math.exp(-(Y - .84) / .06), dk = sm(base - .02, base + .1, Y);
      let c = mix(hex('17131e'), hex('09080d'), dk);
      if (best) { const [x, y, rx, ry, top] = best, v = (Y - top) / ry, side = cl(.5 + (XS - X) / .2 * Math.sign(XS - x + 1e-4) * .0 + .5 * Math.sign(XS - x) * (X - x) / rx);
        const crest = Math.exp(-v / .13) * (.5 + .5 * side) * (1 - .6 * dk), gl = sm(.05, .5, Math.exp(-v / .45));
        c = mix(c, mix(hex('231d2c'), hex('6a4458'), near), gl * (1 - dk) * .8); c = mix(c, mix(hex('3e3550'), hex('ff9a74'), sm(.05, .6, near)), cl(crest * (.75 + .5 * near))); }
      return c; };
    m.jt = .3; m.al = .7;
    const e0 = m.edge; m.edge = (X, Y) => (Y > base - .01 ? .03 : e0(X, Y)); EL.push(Object.assign({ name: 'bank' + i, box: [xa - .1, base - .2, xb + .1, base + .16], w: 1.2 }, m)); });
  EL.push({ name: 'peaks', box: [-.45, .7, .45, 1.05], w: .6, D0: (X, Y) => { const l = .86 + Math.abs(X + .2) * (X < -.2 ? .8 : 1.5) - .025 * Math.max(0, 1 - Math.abs(X + .14) / .025) + .012 * (fbm(X * 30, 2, 3) - .5), r2 = .83 + Math.abs(X - .2) * (X > .2 ? .7 : 1.6) - .03 * Math.max(0, 1 - Math.abs(X - .26) / .03) + .012 * (fbm(X * 30, 5, 3) - .5);
      return (Y - Math.min(l, r2) - .006 * (vn(X * 70, 1) - .5)) * 12; },
    D: (X, Y) => { const p = [[-.27, .84], [-.2, .8], [-.15, .845], [-.11, .87], [.13, .86], [.17, .825], [.215, .79], [.26, .815]]; let top = 1.2; for (const [x, y] of p) top = Math.min(top, y + Math.abs(X - x) * (1.1 + .6 * hs(x * 100, 3))); // near-black peaks in the foreground corners: crags, notches, a few spires
      return (Y - top - .01 * (fbm(X * 40, 1, 3) - .5) - .004 * (vn(X * 160, 2) - .5)) * 12; },
    col(X, Y) { const d = this.D(X, Y) / 12, inner = X < 0 ? sm(-.24, -.12, X) : sm(.26, .14, X), g = fbm(X * 30 + Y * 18, Y * 10, 3); // near-black rock: a cool rim on the outer crags, the fire's on the inner ones, a few planes catching it
      let c = mix(hex('0b0a0f'), hex('1c1218'), sm(.5, .65, g) * sm(.95, .8, Y)); c = mix(c, mix(hex('3a3450'), hex('c8502a'), inner), Math.exp(-d / .004) * .55); return c; }, edge: () => .0012, flow: (X, Y) => (X < 0 ? .9 : 2.2) });
  const BURST = (() => { const B = [[XS, YS - 0.011, 0.022, 0.013], [XS + 0.002, YS - 0.030, 0.026, 0.019], [XS + 0.010, YS - 0.053, 0.030, 0.024], [XS - 0.022, YS - 0.048, 0.021, 0.014], [XS + 0.022, YS - 0.080, 0.040, 0.030], [XS - 0.016, YS - 0.088, 0.034, 0.027], [XS + 0.068, YS - 0.092, 0.030, 0.024], [XS + 0.040, YS - 0.126, 0.060, 0.044], [XS - 0.016, YS - 0.132, 0.040, 0.032], [XS + 0.096, YS - 0.128, 0.040, 0.032], [XS + 0.072, YS - 0.168, 0.056, 0.036], [XS + 0.016, YS - 0.172, 0.048, 0.032], [XS - 0.046, YS - 0.044, 0.026, 0.013], [XS - 0.070, YS - 0.056, 0.019, 0.010]];
    const m = mass(B, 9, .12, { lit: hex('fff3d2'), body: hex('ffd08e'), shade: hex('e07a60'), warm: hex('ffe6b0'), hot: hex('fffbe8'), reach: .07, glow: 0 }, 22);
    m.col = (X, Y) => { // each billow of the burst shaded as a ball lit from the fire beneath and the front: cream on its lit side, peach and salmon in its creases
      let best = null, bz = -1e9; for (const [x, y, rx, ry] of B) { const dx = (X - x) / rx, dy = (Y - y) / ry, d2 = dx * dx + dy * dy; if (d2 >= 1) continue; const z = y * 2 + Math.sqrt(1 - d2) * ry; if (z > bz) { bz = z; best = [dx, dy, Math.sqrt(1 - d2)]; } }
      let c = hex('e8906a'); if (best) { const [nx, ny, nz] = best, li = cl(nx * -.45 + ny * .3 + nz * .75 + .15 + .12 * (bil(X * 40, Y * 40) - .5));
        c = mix(hex('ec8e66'), hex('ffd696'), sm(.0, .35, li)); c = mix(c, hex('fff4d2'), sm(.35, .65, li)); }
      const up = sm(YS - .07, YS - .2, Y); c = mix(c, mix(hex('ffc29a'), hex('f08a70'), sm(.0, .1, X - XS - .04)), up * .5);
      return mix(c, hex('fffdf0'), Math.exp(-Math.hypot(X - XS, Y - YS) / .025) * .8); };
    m.smooth = 1; m.al = .7; m.jt = .3; m.big = .7; m.fat = 1.2;
    m.edge = (X, Y) => (X - XS - .03 < 0 && Y > YS - .15 ? .0012 : .006) + .02 * sm(YS - .15, YS - .21, Y); m.flow = (X, Y) => { const g = grad(m.D, X, Y); return Math.atan2(g[0], -g[1]) + .5 * (vn(X * 30, Y * 30) - .5); };
    return Object.assign({ name: 'burst', box: [XS - .11, YS - .25, XS + .17, YS + .01], w: 1.6 }, m); })();
  const sky = (X, Y) => { let c = mix(C.ink, C.smoke, sm(.0, .62, Y)); c = mix(c, hex('120f18'), sm(.75, 1, Y)); const f = fbm(X * 3 + 1, Y * 4, 3); c = mix(c, hex('1e1a26'), (f - .5) * .8 + .2);
    const te = Math.hypot(X - E[0], (Y - E[1]) * 1.1); return mix(c, hex('5a2a30'), Math.exp(-te / .13) * .55); };
  /* the cracks: thin molten lines kinked down the ridge's lit side, and a few branches (the overlay pulses light along them) */
  const CRACKS = (() => { let sd = 917; const R = () => (sd = (sd * 16807) % 2147483647) / 2147483647; const out = [];
    for (let k = 0; k < 4; k++) { const pts = []; let Y = YS + (k ? .03 + .05 * k : .004), off = k ? -.02 - .018 * k : -.008; const Y1 = k ? Y + .1 + .05 * R() : .62;
      while (Y < Y1) { pts.push([ridgeX(Y) + off + (R() - .5) * .004, Y]); Y += .007 + .01 * R(); off += (R() - .55) * .004 - (k ? .003 : 0); } out.push(pts); } return out; })();
  /* ---- painting ---- */
  const brushes = (() => { let sd = 31; const R = () => (sd = (sd * 16807) % 2147483647) / 2147483647; const out = []; // bristle brushes: a loaded stroke, round where it lands, thinning and breaking up where it lifts
    for (let v = 0; v < 4; v++) { const c = document.createElement('canvas'); c.width = 128; c.height = 40; const g = c.getContext('2d'); g.lineCap = 'round';
      g.fillStyle = '#fff'; for (let x = 4; x < 124; x += 1.5) { const u = (x - 4) / 120, r = 17 * Math.pow(Math.sin(Math.PI * Math.min(1, u * 1.25 + .05)), .55) * (1 - .55 * u) * (.85 + .3 * R()); if (r < .5) continue; // the stroke's body: full at the start, tapering out
        g.beginPath(); g.arc(x, 20 + (R() - .5) * 2, r, 0, 7); g.fill(); }
      g.globalCompositeOperation = 'destination-out'; g.lineWidth = 1; for (let i = 0; i < 14; i++) { const y = 3 + R() * 34, x0 = 20 + R() * 70; g.strokeStyle = `rgba(0,0,0,${.25 + .5 * R()})`; g.lineWidth = .6 + 1.2 * R(); g.beginPath(); g.moveTo(x0, y); g.lineTo(x0 + 30 + 60 * R(), y + (R() - .5) * 2); g.stroke(); } // dry streaks where the bristles part
      for (let i = 0; i < 40; i++) { const x = 70 + R() * 58, y = 4 + R() * 32; g.fillStyle = `rgba(0,0,0,${.4 + .6 * R()})`; g.fillRect(x, y, 2 + 6 * R(), 1 + R()); } // the end breaking up
      const mips = [c]; for (let m = 1; m < 3; m++) { const p0 = mips[m - 1], c2 = document.createElement('canvas'); c2.width = p0.width / 2; c2.height = p0.height / 2; const g2 = c2.getContext('2d'); g2.imageSmoothingQuality = 'high'; g2.drawImage(p0, 0, 0, c2.width, c2.height); mips.push(c2); } // smaller copies, so a small dab never aliases
      out.push(mips); }
    return out; })();
  const q = v => Math.round(cl(v) * 22) / 22; // colours quantised a little: each dab reads as a deliberate stroke
  function* paint(w, h, out) { // w, h: the screen in device pixels; out receives { main, burst }
    const mw = Math.round(w * 1.08), dpr = h / 844, main = document.createElement('canvas'); main.width = mw; main.height = h; const mg = main.getContext('2d');
    const toX = px => (px - mw / 2) / h, toPx = X => X * h + mw / 2;
    const scratch = document.createElement('canvas'); scratch.width = 128; scratch.height = 40; const sg = scratch.getContext('2d');
    let sd = 7; const R = () => (sd = (sd * 16807) % 2147483647) / 2147483647;
    const dab = (g, X, Y, col, ang, len, wid, al, jt = 1) => { const m = len > 70 ? 0 : len > 30 ? 1 : 2, b = brushes[(R() * 4) | 0][m], bw = b.width, bh = b.height, j = (R() - .5) * .14 * jt, c = [q(col[0] * (1 + j) + (R() - .5) * .03 * jt), q(col[1] * (1 + j) + (R() - .5) * .03 * jt), q(col[2] * (1 + j) + (R() - .5) * .03 * jt)];
      sg.globalCompositeOperation = 'copy'; sg.drawImage(b, 0, 0); sg.globalCompositeOperation = 'source-in'; sg.fillStyle = `rgb(${c[0] * 255 | 0},${c[1] * 255 | 0},${c[2] * 255 | 0})`; sg.fillRect(0, 0, bw, bh);
      g.save(); g.translate(toPx(X), Y * h); g.rotate(ang); g.globalAlpha = al; g.drawImage(scratch, 0, 0, bw, bh, -len / 2, -wid / 2, len, wid); g.restore(); };
    // the underpainting of the sky, soft, then its own strokes
    const U = document.createElement('canvas'); U.width = 60; U.height = 130; const ug = U.getContext('2d'), id = ug.createImageData(60, 130);
    for (let y = 0; y < 130; y++) { for (let x = 0; x < 60; x++) { const c = sky(toX((x + .5) / 60 * mw), (y + .5) / 130), o = (y * 60 + x) * 4; id.data[o] = c[0] * 255; id.data[o + 1] = c[1] * 255; id.data[o + 2] = c[2] * 255; id.data[o + 3] = 255; } if (y % 20 === 19) yield; }
    ug.putImageData(id, 0, 0); mg.imageSmoothingEnabled = true; mg.imageSmoothingQuality = 'high'; mg.drawImage(U, 0, 0, mw, h); yield 'skybase';
    const X0 = toX(0), X1 = toX(mw);
    for (let i = 0; i < 700; i++) { const X = X0 + R() * (X1 - X0), Y = R(); dab(mg, X, Y, sky(X, Y), (R() - .5) * .5, (40 + 50 * R()) * dpr, (12 + 10 * R()) * dpr, .5); if (i % 8 === 7) yield 'skydab'; }
    const paintEl = function* (el, g0, ox, oy) { // one mass: three passes of strokes on its own canvas, then cut by its lost-and-found mask, then laid on
      const [bx0, by0, bx1, by1] = el.box, px0 = Math.max(0, Math.floor(toPx(bx0))), py0 = Math.max(0, Math.floor(by0 * h)), px1 = Math.min(mw, Math.ceil(toPx(bx1))), py1 = Math.min(h, Math.ceil(by1 * h)); if (px1 <= px0 || py1 <= py0) return;
      let work = 0; const tw = px1 - px0, th = py1 - py0, T = document.createElement('canvas'); T.width = tw; T.height = th; yield 'new'; const tg = T.getContext('2d'); tg.translate(-px0 + (toPx(0) - toPx(0)), -py0);
      const area = (tw * th) / (dpr * dpr) / 330000; // in screens
      const passes = [[1500, 80, 150, .22, .92], [5000, 28, 55, .22, .88], [2600, 10, 20, .28, .9]];
      if (el.smooth) { // soft masses (cloud) are laid in first as a smooth wash of their own colours, then only broad, thin strokes go over it
        const bw2 = Math.ceil(tw / (3 * dpr)), bh2 = Math.ceil(th / (3 * dpr)), Bc = document.createElement('canvas'); Bc.width = bw2; Bc.height = bh2; const bgx = Bc.getContext('2d'), bd = bgx.createImageData(bw2, bh2);
        for (let y = 0; y < bh2; y++) { const Y = (py0 + (y + .5) / bh2 * th) / h; for (let x = 0; x < bw2; x++) { const X = toX(px0 + (x + .5) / bw2 * tw), o = (y * bw2 + x) * 4; if (el.D(X, Y) < -.03) continue; const c = el.col(X, Y); bd.data[o] = c[0] * 255; bd.data[o + 1] = c[1] * 255; bd.data[o + 2] = c[2] * 255; bd.data[o + 3] = 255; } if (y % 6 === 5) yield; }
        bgx.putImageData(bd, 0, 0); tg.save(); tg.setTransform(1, 0, 0, 1, 0, 0); tg.imageSmoothingEnabled = true; tg.imageSmoothingQuality = 'high'; tg.drawImage(Bc, 0, 0, tw, th); tg.restore(); }
      const bg = el.big || 1; for (const [n0, l0, l1, wr, al] of (el.smooth ? passes.slice(1, 3) : passes)) { const n = Math.round(n0 * area * el.w / (bg * bg)); let k = 0;
        for (let i = 0; i < n * 3 && k < n; i++) { const X = toX(px0 + R() * tw), Y = (py0 + R() * th) / h; if (el.D(X, Y) < -.02) continue; k++;
          const len = (l0 + (l1 - l0) * R()) * dpr * bg; const wd = len * wr * (.7 + .5 * R()) * (el.fat || 1); dab(tg, X, Y, el.col(X, Y), el.flow(X, Y), len, wd, al * (el.al || 1) * (el.smooth ? .32 : 1), el.jt || 1); work += len * wd + 3000; if (work > 6e5) { work = 0; yield 'dab'; } } }
      // the mask: crisp where light meets dark, dissolving elsewhere (at one CSS pixel, scaled up)
      const ms = Math.max(1, dpr), mwid = Math.ceil(tw / ms), mhei = Math.ceil(th / ms), M = document.createElement('canvas'); M.width = mwid; M.height = mhei; const mgx = M.getContext('2d'), md = mgx.createImageData(mwid, mhei);
      for (let y = 0; y < mhei; y++) { const Y = (py0 + (y + .5) * ms) / h; for (let x = 0; x < mwid; x++) { const X = toX(px0 + (x + .5) * ms), d = el.D(X, Y) / (el.dS || 12); let a = 0;
          if (d > .03) a = 1; else if (d > -.03) { const e = el.edge(X, Y); a = sm(-e, e, d + e * .5); } md.data[(y * mwid + x) * 4 + 3] = a * 255; } if (y % 3 === 2) yield 'mask'; }
      mgx.putImageData(md, 0, 0); tg.setTransform(1, 0, 0, 1, 0, 0); tg.globalCompositeOperation = 'destination-in'; tg.imageSmoothingEnabled = true; tg.drawImage(M, 0, 0, tw, th);
      yield 'cut'; g0.drawImage(T, px0 - ox, py0 - oy); yield 'lay'; };
    for (const el of EL) { if (el.name === 'peaks') continue; yield* paintEl(el, mg, 0, 0);
      if (el.name === 'volcano') { // the molten cracks, thin and white-gold, with a faint glow
        mg.save(); mg.lineJoin = 'round'; mg.lineCap = 'round'; for (const [k, pts] of CRACKS.entries()) for (let i = 1; i < pts.length; i++) { if (hs(k * 13, i) > .9) continue; // broken here and there
          const [X0, Y0] = pts[i - 1], [X1, Y1] = pts[i], u = i / pts.length, wd = (1.6 - 1.1 * u) * dpr * (k ? .75 : 1) * (.7 + .6 * hs(k, i * 7));
          mg.strokeStyle = 'rgba(255,110,40,.22)'; mg.lineWidth = wd * 3.5; mg.beginPath(); mg.moveTo(toPx(X0), Y0 * h); mg.lineTo(toPx(X1), Y1 * h); mg.stroke();
          mg.strokeStyle = `rgba(255,${200 + 40 * (1 - u) | 0},${110 + 60 * (1 - u) | 0},.95)`; mg.lineWidth = wd; mg.beginPath(); mg.moveTo(toPx(X0), Y0 * h); mg.lineTo(toPx(X1), Y1 * h); mg.stroke(); } mg.restore(); yield; } }
    yield* paintEl(EL.find(e => e.name === 'peaks'), mg, 0, 0);
    // the burst, on its own canvas
    const [bx0, by0, bx1, by1] = BURST.box, ox = Math.floor(toPx(bx0)), oy = Math.floor(by0 * h), bc = document.createElement('canvas'); bc.width = Math.ceil(toPx(bx1)) - ox; bc.height = Math.ceil(by1 * h) - oy;
    yield* paintEl(BURST, bc.getContext('2d'), ox, oy);
    out.main = main; out.burst = { c: bc, x: ox, y: oy, cx: toPx(XS), cy: YS * h };
  }
  const under = (w, h) => { // the underpainting alone, every mass with soft edges (for judging the composition and values)
    const c = document.createElement('canvas'); c.width = w; c.height = h; const g = c.getContext('2d'), id = g.createImageData(w, h), asp = w / h;
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const X = (x + .5) / h - asp / 2, Y = (y + .5) / h; let col = sky(X, Y);
      for (const el of EL.concat([BURST])) { const [a0, b0, a1, b1] = el.box; if (X < a0 || X > a1 || Y < b0 || Y > b1) continue; const d = el.D(X, Y) / 12; if (d < -.03) continue; col = mix(col, el.col(X, Y), sm(-.012, .012, d)); }
      const o = (y * w + x) * 4; id.data[o] = col[0] * 255; id.data[o + 1] = col[1] * 255; id.data[o + 2] = col[2] * 255; id.data[o + 3] = 255; }
    g.putImageData(id, 0, 0); return c; };
  let job = null, res = null, key = '';
  return { XS, YS, cracks: CRACKS, under, paint, get burst() { return res && res.burst; },
    run(ms) { const sk = cv.width + 'x' + cv.height; if (sk !== key) { key = sk; res = null; job = null; } if (res) return true; // paints for up to ms milliseconds; true once the painting is finished
      if (!job) { const o = {}; job = { g: paint(cv.width, cv.height, o), o }; }
      const t0 = performance.now(); while (performance.now() - t0 < ms) if (job.g.next().done) { res = job.o; job = null; return true; } return false; },
    idle() { this.run(2); }, // during play, before any event: a little each frame, so the painting is usually ready before the event is announced
    tick(k) { if (this.run(7) && !SCENE.get(k + '0')) SCENE.put(k + '0', res.main, 0, 1.08); } }; // while the event is on: faster, then handed to the scenery layers
})()
