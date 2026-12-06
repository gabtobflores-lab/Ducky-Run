(a) => { /* Skybound's live details over the twilight sky-city: the moon's path and the city's warm glow on the drifting sea of cloud, moon glints
   on the crests, a few windows lighting and going dark, lanterns rising slowly, the waterfalls shimmering, the spire's lantern breathing */
  const L = SCENE.get('skybound2'); if (!L || a <= .004) return;
  const A = a * Math.min(1, (performance.now() - L.t0) / 450) * clamp01(skyE * 1.15); if (A <= .004) return;
  const Wc = cv.width, Hc = cv.height, asp = Wc / Hc, z = 1 + .04 * camZ(), HZ = .655;
  const GX = asp - .0313, GW = .22, GY = .505, SX = GX - .5 * GW;
  const X = (px, par) => px / asp * Wc - scPar * par * Wc * .03, Y = py => py * Hc; // scenery coordinates to the screen, with that layer's parallax
  const warm = softBlob('255,168,88'), cool = softBlob('186,202,255'), pale = softBlob('255,246,228');
  const fr = (i, s) => { const v = Math.sin(i * 127.1 + s * 311.7) * 43758.5453; return v - Math.floor(v); };
  ctx.save(); ctx.setTransform(z, 0, 0, z, Wc * .5 * (1 - z), Hc * .62 * (1 - z)); ctx.globalCompositeOperation = 'lighter';
  const mx = .25 * Wc; // the moon's path widens as it comes toward us
  for (let i = 0; i < 6; i++) { const y0 = HZ + .004 + i * .055, w = Wc * (.10 + .09 * i); ctx.globalAlpha = A * (.075 - .009 * i); ctx.drawImage(cool, mx - w / 2, Y(y0), w, Hc * .10); } // soft and broad: a sheen, never a column
  ctx.globalAlpha = A * .26; ctx.drawImage(warm, X(.74 * asp - .27, .5), Y(.645), .54 / asp * Wc, Hc * .11); // the city's glow pooled on the cloud beneath it
  for (let i = 0; i < 16; i++) { const k = fr(i, 1), d = fr(i, 2), y = HZ + .02 + .3 * d * d, spread = .02 + .16 * d; // moon glints on the crests
    const tw = Math.max(0, Math.sin(t * (.6 + .5 * fr(i, 3)) + i * 2.1)); const s = Hc * (.0016 + .002 * d);
    ctx.globalAlpha = A * .55 * tw * tw; ctx.drawImage(pale, mx + (k - .5) * spread * Wc * 2 - s, Y(y) - s * .6, s * 2, s * 1.2); }
  for (let i = 0; i < 12; i++) { const u = -.85 + .8 * fr(i, 4), y = GY - .003 - .012 * fr(i, 5); // windows lighting up and going dark, slowly
    const on = .5 + .5 * Math.sin(t * (.15 + .2 * fr(i, 6)) + i * 1.7); const s = Hc * .0022;
    ctx.globalAlpha = A * .7 * Math.pow(on, 3); ctx.drawImage(warm, X(GX + u * GW, .5) - s, Y(y) - s, s * 2, s * 2); }
  for (let i = 0; i < 6; i++) { const ph = (t * (.012 + .006 * fr(i, 7)) + i / 6) % 1, x0 = GX - GW * (.15 + .7 * fr(i, 8)); // lanterns rising, sparse
    const x = X(x0 + .025 * Math.sin(ph * 5 + i) - .03 * ph, .5), y = Y(GY - .03 - .30 * ph), al = Math.sin(ph * Math.PI) * (.6 + .4 * Math.sin(t * 3 + i));
    const s = Hc * .0022, g = Hc * .012; ctx.globalAlpha = A * .9 * al; ctx.drawImage(warm, x - s, y - s, s * 2, s * 2); ctx.globalAlpha = A * .22 * al; ctx.drawImage(warm, x - g, y - g, g * 2, g * 2); }
  ctx.fillStyle = 'rgb(205,220,255)'; // the waterfalls shimmering in the moonlight
  [[GX - .985 * GW, GY, .10, .5, 1.6], [.15 * asp + .03, .588, .035, .3, 1]].forEach(([fx, fy, fl, par, wd], j) => {
    for (let i = 0; i < 7; i++) { const ph = (t * (.35 + .1 * fr(i, j + 9)) + i / 7) % 1; ctx.globalAlpha = A * .35 * Math.sin(ph * Math.PI) * (1 - ph * .6);
      ctx.fillRect(X(fx + .002 * ph * ph, par) - wd * .5, Y(fy + ph * fl), wd, Hc * fl * .12); } });
  const sx = X(SX, .5), sy = Y(GY - .008 - .272), br = .75 + .25 * Math.sin(t * 1.3); // the spire's lantern breathing
  ctx.globalAlpha = A * .30 * br; ctx.drawImage(warm, sx - Hc * .02, sy - Hc * .02, Hc * .04, Hc * .04);
  ctx.globalAlpha = A * .9 * br; ctx.drawImage(pale, sx - Hc * .003, sy - Hc * .003, Hc * .006, Hc * .006);
  ctx.restore(); ctx.globalAlpha = 1;
}
