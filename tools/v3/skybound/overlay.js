(a) => { /* Skybound's live details over the twilight sky-city (the moon itself is painted in the sky shader, in the air, as the meteor night's is): the moon's path and the city's amber glow on the drifting sea of cloud, moon glints on the crests,
   a few windows lighting and going dark, lanterns rising slowly, the waterfalls shimmering, the spire's lantern breathing */
  if (a <= .004) return;
  const Wc = cv.width, Hc = cv.height, asp = Wc / Hc, z = 1 + .04 * camZ(), HZ = .655;
  ctx.save(); ctx.setTransform(z, 0, 0, z, Wc * .5 * (1 - z), Hc * .62 * (1 - z));
  const L = SCENE.get('skybound2'); const A = L ? a * Math.min(1, (performance.now() - L.t0) / 450) * clamp01(skyE * 1.15) : 0;
  if (A <= .004) { ctx.restore(); ctx.globalCompositeOperation = 'source-over'; ctx.globalAlpha = 1; return; }
  const GX = asp - .075, GW = .22, GY = .505, SX = GX - .5 * GW;
  const B2 = Math.sin(t * .42 + 1.7) * .0035, B1 = Math.sin(t * .55) * .0025; // the islands floating: the great island and the archipelago rise and settle (as the scenery layers bob)
  const X = (px, par) => px / asp * Wc - scPar * par * Wc * .03, Y = py => (py + B2) * Hc, Y1 = py => (py + B1) * Hc, Ys = py => py * Hc; // scenery coordinates to the screen, with that layer's parallax and float
  const warm = softBlob('255,168,88'), cool = softBlob('186,202,255'), pale = softBlob('255,246,228');
  const fr = (i, s) => { const v = Math.sin(i * 127.1 + s * 311.7) * 43758.5453; return v - Math.floor(v); };
  ctx.globalCompositeOperation = 'lighter';
  const mx = .25 * Wc; // the moon's path widens as it comes toward us
  for (let i = 0; i < 6; i++) { const y0 = HZ + .004 + i * .055, w = Wc * (.10 + .09 * i); ctx.globalAlpha = A * (.07 - .009 * i); ctx.drawImage(cool, mx - w / 2, Ys(y0), w, Hc * .10); } // soft and broad: a sheen, never a column
  const cx = X(GX - .45 * GW, .5); // the city's amber light pooled on the cloud beneath it, strongest right under its heart
  ctx.globalAlpha = A * .22; ctx.drawImage(warm, cx - Wc * .42, Ys(.638), Wc * .84, Hc * .12);
  ctx.globalAlpha = A * .16; ctx.drawImage(warm, cx - Wc * .2, Ys(.655), Wc * .4, Hc * .06);
  for (let i = 0; i < 16; i++) { const k = fr(i, 1), d = fr(i, 2), y = HZ + .02 + .3 * d * d, spread = .02 + .16 * d; // moon glints on the crests
    const tw = Math.max(0, Math.sin(t * (.6 + .5 * fr(i, 3)) + i * 2.1)); const s = Hc * (.0016 + .002 * d);
    ctx.globalAlpha = A * .5 * tw * tw; ctx.drawImage(pale, mx + (k - .5) * spread * Wc * 2 - s, Ys(y) - s * .6, s * 2, s * 1.2); }
  for (let i = 0; i < 12; i++) { const u = -.85 + .8 * fr(i, 4), y = GY - .006 - .008 * fr(i, 5); // windows in the lower town lighting up and going dark, slowly
    const on = .5 + .5 * Math.sin(t * (.15 + .2 * fr(i, 6)) + i * 1.7); const s = Hc * .0022;
    ctx.globalAlpha = A * .6 * Math.pow(on, 3); ctx.drawImage(warm, X(GX + u * GW, .5) - s, Y(y) - s, s * 2, s * 2); }
  for (let i = 0; i < 6; i++) { const ph = (t * (.012 + .006 * fr(i, 7)) + i / 6) % 1, x0 = GX - GW * (.15 + .7 * fr(i, 8)); // lanterns rising, sparse
    const x = X(x0 + .025 * Math.sin(ph * 5 + i) - .03 * ph, .5), y = Y(GY - .03 - .30 * ph), al = Math.sin(ph * Math.PI) * (.6 + .4 * Math.sin(t * 3 + i));
    const s = Hc * .0022, g = Hc * .012; ctx.globalAlpha = A * .9 * al; ctx.drawImage(warm, x - s, y - s, s * 2, s * 2); ctx.globalAlpha = A * .22 * al; ctx.drawImage(warm, x - g, y - g, g * 2, g * 2); }
  { // strings of paper lanterns from island to island, hung live: each end is tied to a post on its own island and rises and falls with it; they sway, and a warm shimmer runs along them
    const A0 = [.150 * asp, .5860], B0 = [.375 * asp, .6120], C0 = [.515 * asp, .6330], pt = (x, y, k) => k ? [X(x, .5), Y(y)] : [X(x, .3), Y1(y)];
    const S = [[pt(C0[0] - .0135, C0[1] - .0022), pt(B0[0] + .0222, B0[1] - .0030), .010, 6, .50, .0011], [pt(A0[0] + .0465, A0[1] - .0040), pt(B0[0] - .0222, B0[1] - .0030), .017, 9, .85, .0014], [pt(A0[0] + .0430, A0[1] - .0060), pt(GX - .965 * GW, GY - .0075, 1), .021, 15, 1, .0018]];
    S.forEach(([p, q, sg, n, br2, rad], j) => { const ph = Hc * (.0042 + .0036 * br2), P1 = [p[0], p[1] - ph], P2 = [q[0], q[1] - ph], at = k => [P1[0] + (P2[0] - P1[0]) * k + Math.sin(t * .8 + j + k * 3) * Hc * .0007 * Math.sin(k * Math.PI), P1[1] + (P2[1] - P1[1]) * k + 4 * k * (1 - k) * Hc * sg * (1 + .05 * Math.sin(t * .6 + j * 2))];
      ctx.globalCompositeOperation = 'source-over'; ctx.strokeStyle = j < 1 ? 'rgb(120,104,140)' : 'rgb(46,42,76)'; ctx.lineCap = 'round'; ctx.globalAlpha = A * (.55 + .4 * br2);
      ctx.lineWidth = Math.max(1, Hc * .0011 * br2); ctx.beginPath(); ctx.moveTo(p[0], p[1] + Hc * .0012); ctx.lineTo(P1[0], P1[1] - Hc * .0006); ctx.moveTo(q[0], q[1] + Hc * .0012); ctx.lineTo(P2[0], P2[1] - Hc * .0006); ctx.stroke(); // the posts
      ctx.lineWidth = Math.max(.8, Hc * .00055 * br2); ctx.beginPath(); for (let i = 0; i <= 28; i++) { const [x, y] = at(i / 28); i ? ctx.lineTo(x, y) : ctx.moveTo(x, y); } ctx.stroke();
      const r = Hc * rad, sh = (t * .16 + j * .37) % 1.5 - .25;
      for (let i = 0; i < n; i++) { const k = (i + .5) / n, [x, y0] = at(k), y = y0 + r * 1.35, sw = Math.sin(t * 1.4 + i * .9 + j) * r * .22, b2 = br2 * (.72 + .12 * Math.sin(t * (1.1 + .3 * fr(i, j + 60)) + i * 2.3) + .30 * Math.exp(-Math.pow((k - sh) / .10, 2)));
        ctx.globalCompositeOperation = 'lighter'; ctx.globalAlpha = A * .20 * b2; ctx.drawImage(warm, x + sw - r * 5, y - r * 5, r * 10, r * 10); ctx.globalAlpha = A * .42 * b2; ctx.drawImage(warm, x + sw - r * 2.1, y - r * 2.1, r * 4.2, r * 4.2);
        ctx.globalCompositeOperation = 'source-over'; ctx.globalAlpha = A * Math.min(1, .35 + b2 * .75); ctx.fillStyle = 'rgb(255,190,112)'; ctx.beginPath(); ctx.ellipse(x + sw, y, r * .72, r * .95, 0, 0, 7); ctx.fill(); ctx.fillStyle = 'rgb(255,240,206)'; ctx.beginPath(); ctx.ellipse(x + sw, y + r * .12, r * .38, r * .55, 0, 0, 7); ctx.fill(); } }); // a paper lantern, brightest at its heart
    ctx.globalCompositeOperation = 'lighter'; }
  for (const [u, top, len, k] of [[.06, GY + .003, .12, 1]]) { // the great island's fall is painted in the scenery; here only their life: glints running down them and the spray breathing where they give out
    const fx = X(GX + u * GW, .5), y0 = Y(top), y1 = Y(top + len), w0 = Wc * .0045 * .5, w1 = Wc * .014;
    ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = 'rgb(226,236,255)';
    for (let i = 0; i < 6; i++) { const ph = (t * (.5 + .2 * fr(i, k + 20)) + i / 6) % 1, sx2 = fx + (fr(i, k + 30) - .5) * (w0 + (w1 - w0) * ph) * .8, sh = (y1 - y0) * .12;
      ctx.globalAlpha = A * .22 * Math.sin(ph * Math.PI); ctx.fillRect(sx2 - Wc * .0005, y0 + ph * (y1 - y0) * .8 - sh * .5, Wc * .001, sh); } // glints running down it
    for (let j = 0; j < 4; j++) { const q = (t * .18 + j / 4 + k * .2) % 1, mw = w1 * (1.6 + 1.6 * q); ctx.globalCompositeOperation = 'screen'; ctx.globalAlpha = A * .2 * Math.sin(q * Math.PI); ctx.drawImage(softBlob('226,220,244'), fx - mw + (fr(j, k + 40) - .5) * w1, y1 - mw * .7 - q * Hc * .012, mw * 2, mw * 1.1); } } // mist billowing up where it gives out
  { ctx.globalCompositeOperation = 'source-over'; ctx.strokeStyle = 'rgb(30,32,66)'; ctx.lineWidth = Math.max(1, Hc * .0009); ctx.lineCap = 'round'; // a loose flock of birds going home past the city: tiny against it, so it reads as huge
    for (let i = 0; i < 7; i++) { const q = ((1.1 - t * .011 - .045 * i - .02 * fr(i, 51)) % 1.4 + 1.4) % 1.4 - .2, x = q * Wc, y = Hc * (.40 + .028 * fr(i, 52) + .006 * i % .02 + .003 * Math.sin(t * .4 + i)), s = Hc * (.0034 + .0012 * fr(i, 53));
      const fl = Math.sin(t * (6 + 2 * fr(i, 54)) + i * 1.3), gl = Math.sin(t * .5 + i) > .2 ? .25 : fl, wy = s * (.1 + .38 * gl);
      ctx.globalAlpha = A * .75; ctx.beginPath(); ctx.moveTo(x - s, y - wy); ctx.quadraticCurveTo(x - s * .45, y - wy * .2 - s * .18, x, y); ctx.quadraticCurveTo(x + s * .45, y - wy * .2 - s * .18, x + s, y - wy); ctx.stroke(); } }
  ctx.globalCompositeOperation = 'lighter';
  const sx = X(SX, .5), sy = Y(GY - .008 - .252), br = .75 + .25 * Math.sin(t * 1.3); // the spire's lantern breathing
  const beamTex = () => sprite('skybeam', 192, 512, (g, w, h) => { const id = g.createImageData(w, h); for (let y = 0; y < h; y++) { const d = 1 - (y + .5) / h, hw = .035 + .47 * d, f = Math.pow(1 - d, 1.7) * (1 - Math.exp(-d * 60)); // widening with distance, thinning out as it goes
    for (let x = 0; x < w; x++) { const u = ((x + .5) / w * 2 - 1) / hw / 1.33, v = Math.exp(-u * u * 2.6) * .20 * f + Math.exp(-u * u * 14) * .10 * f, o = (y * w + x) * 4; id.data[o] = 255; id.data[o + 1] = 226; id.data[o + 2] = 178; id.data[o + 3] = Math.min(255, v * 255 + ((x * 7 + y * 13) % 17) / 17); } } g.putImageData(id, 0, 0); });
  { const an = -Math.PI / 2 + .95 * Math.sin(t * .21), L = Hc * .62, w0 = Hc * .004, w1 = Hc * .07; // the spire's beacon: a soft beam sweeping slowly back and forth across the sky
    ctx.save(); ctx.translate(sx, sy); ctx.rotate(an + Math.PI / 2); ctx.globalCompositeOperation = 'lighter';
    ctx.globalAlpha = A; ctx.drawImage(beamTex(), -w1 * 1.5, -L, w1 * 3, L); // one smooth cone of light, soft right across
    ctx.restore(); }
  ctx.globalAlpha = A * .30 * br; ctx.drawImage(warm, sx - Hc * .02, sy - Hc * .02, Hc * .04, Hc * .04);
  ctx.globalAlpha = A * .9 * br; ctx.drawImage(pale, sx - Hc * .003, sy - Hc * .003, Hc * .006, Hc * .006);
  ctx.restore(); ctx.globalCompositeOperation = 'source-over'; ctx.globalAlpha = 1;
}
