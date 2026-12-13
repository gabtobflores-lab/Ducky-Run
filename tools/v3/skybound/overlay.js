(a) => { /* Skybound's live details over the twilight sky-city: the game's photographic moon (drawn as the meteor night draws it; its wide outer glow
   is in the sky shader, behind the scenery), the moon's path and the city's amber glow on the drifting sea of cloud, moon glints on the crests,
   a few windows lighting and going dark, lanterns rising slowly, the waterfalls shimmering, the spire's lantern breathing */
  if (a <= .004) return;
  const Wc = cv.width, Hc = cv.height, asp = Wc / Hc, z = 1 + .04 * camZ(), HZ = .655, MA = a * clamp01(skyE * 1.15);
  ctx.save(); ctx.setTransform(z, 0, 0, z, Wc * .5 * (1 - z), Hc * .62 * (1 - z));
  if (MA > .004) { const R = Wc * .1, mx = Wc * .25, my = Hc * .285; ctx.globalCompositeOperation = 'screen'; // the moon, wrapped in its soft inner glow; nothing in the scenery reaches it
    ctx.globalAlpha = .42 * MA; ctx.drawImage(softBlob('240,232,255'), mx - R * 2.2 + R * .3, my - R * 2.2, R * 4.4, R * 4.4);
    ctx.globalCompositeOperation = 'source-over'; ctx.globalAlpha = MA; ctx.drawImage(MOONG(), mx - R * 1.032, my - R * 1.032, R * 2.064, R * 2.064);
    ctx.globalCompositeOperation = 'screen'; ctx.globalAlpha = .6 * MA; ctx.drawImage(MOONG(), mx - R * 1.032, my - R * 1.032, R * 2.064, R * 2.064); // on a blue-hour sky (not the meteor night's black) the photo is lifted once over itself, so it stays the brightest thing up there
    ctx.globalCompositeOperation = 'screen'; ctx.globalAlpha = .35 * MA; ctx.drawImage(softBlob('255,250,255'), mx - R * .9 + R * .35, my - R * 1.1, R * 1.8, R * 2.2); // its bright side blooms
    // painted into the scene rather than pasted on: its craters softened under a cream wash, a warm halo round it, and a wisp of cloud drifting across its lower edge
    const PM = window.__sbMoon || (moonG ? (window.__sbMoon = (() => { const m = MOONG(), c = document.createElement('canvas'); c.width = m.width; c.height = m.height; const g = c.getContext('2d'); g.drawImage(m, 0, 0); g.globalCompositeOperation = 'source-atop'; g.fillStyle = 'rgba(246,236,222,.34)'; g.fillRect(0, 0, c.width, c.height); return c; })()) : null); // the cream wash, only on its lit part
    if (PM) { ctx.globalCompositeOperation = 'source-over'; ctx.globalAlpha = MA; ctx.drawImage(PM, mx - R * 1.032, my - R * 1.032, R * 2.064, R * 2.064); }
    ctx.globalCompositeOperation = 'screen'; ctx.globalAlpha = .22 * MA; ctx.drawImage(softBlob('255,226,196'), mx - R * 1.9, my - R * 1.9, R * 3.8, R * 3.8);
    ctx.globalCompositeOperation = 'source-over'; { const wx0 = mx + R * (.25 * Math.sin(t * .02)), wy = my + R * .55; ctx.globalAlpha = .34 * MA; ctx.drawImage(softBlob('176,182,230'), wx0 - R * 2.2, wy - R * .2, R * 4.4, R * .42); ctx.globalAlpha = .22 * MA; ctx.drawImage(softBlob('214,206,240'), wx0 - R * 1.4 + R * .5, wy - R * .1, R * 2.6, R * .22); } }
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
  ctx.fillStyle = 'rgb(210,224,255)'; // the waterfalls glinting in the moonlight as they fall
  [[.15 * asp + .03, .588, .035, .3, 1]].forEach(([fx, fy, fl, par, wd], j) => { j = 1; // (only the small island's waterfall: the great island no longer has one)
    for (let i = 0; i < 7; i++) { const ph = (t * (.35 + .1 * fr(i, j + 9)) + i / 7) % 1; ctx.globalAlpha = A * .35 * Math.sin(ph * Math.PI) * (1 - ph * .6);
      ctx.fillRect(X(fx + .002 * ph * ph, par) - wd * .5, Y1(fy + ph * fl), wd, Hc * fl * .12); }
    const mxx = X(fx + .003, par), my = Y1(fy + fl * 1.35), mw = Hc * (j ? .03 : .06); ctx.globalAlpha = A * (.10 + .04 * Math.sin(t * .7 + j)); ctx.drawImage(cool, mxx - mw, my - mw * .4, mw * 2, mw * .8); }); // the mist breathing where it meets the cloud
  for (const [u, top, len, wd, k] of [[-.6, GY + .006, .085, .02, 0], [.06, GY + .004, .072, .015, 1]]) { // waterfalls pouring off the great island's rim into the clouds below, streaming and misting as they fall
    const fx = X(GX + u * GW, .5), y0 = Y(top), y1 = Y(top + len), w = Wc * wd;
    const gr = ctx.createLinearGradient(0, y0, 0, y1); gr.addColorStop(0, 'rgba(200,214,255,.55)'); gr.addColorStop(.6, 'rgba(225,225,255,.35)'); gr.addColorStop(1, 'rgba(255,240,240,0)');
    ctx.globalCompositeOperation = 'source-over'; ctx.globalAlpha = A; ctx.fillStyle = gr; ctx.beginPath(); ctx.moveTo(fx - w * .5, y0); ctx.lineTo(fx + w * .5, y0); ctx.lineTo(fx + w * .85, y1); ctx.lineTo(fx - w * .85, y1); ctx.closePath(); ctx.fill(); ctx.globalCompositeOperation = 'lighter'; ctx.globalAlpha = A * .18; ctx.drawImage(cool, fx - w * 1.6, y0, w * 3.2, y1 - y0); // the sheet of water, widening as it falls, and the moonlit spray glowing round it
    ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = 'rgb(220,232,255)';
    for (let i = 0; i < 9; i++) { const ph = (t * (.55 + .2 * fr(i, k + 20)) + i / 9) % 1, sx2 = fx + (fr(i, k + 30) - .5) * w * (1 + ph * .6), sh = (y1 - y0) * .18;
      ctx.globalAlpha = A * .45 * Math.sin(ph * Math.PI); ctx.fillRect(sx2 - Wc * .0007, y0 + ph * (y1 - y0) - sh * .5, Wc * .0014, sh); } // streaks running down it
    for (let j = 0; j < 3; j++) { const q = (t * .25 + j / 3 + k * .2) % 1, mw = w * (2.2 + 1.6 * q); ctx.globalAlpha = A * .22 * Math.sin(q * Math.PI); ctx.drawImage(pale, fx - mw, y1 - mw * .55 - q * Hc * .01, mw * 2, mw * 1.1); } } // mist billowing where it meets the cloud
  ctx.globalCompositeOperation = 'lighter';
  const sx = X(SX, .5), sy = Y(GY - .008 - .252), br = .75 + .25 * Math.sin(t * 1.3); // the spire's lantern breathing
  { const an = -Math.PI / 2 + .95 * Math.sin(t * .21), L = Hc * .62, w0 = Hc * .004, w1 = Hc * .07; // the spire's beacon: a soft beam sweeping slowly back and forth across the sky
    ctx.save(); ctx.translate(sx, sy); ctx.rotate(an + Math.PI / 2); ctx.globalCompositeOperation = 'lighter';
    for (const [k, al] of [[1, .05], [.65, .06], [.35, .07], [.15, .08]]) { const bg = ctx.createLinearGradient(0, 0, 0, -L); bg.addColorStop(0, `rgba(255,230,180,${al})`); bg.addColorStop(.45, `rgba(255,220,170,${al * .45})`); bg.addColorStop(1, 'rgba(255,220,170,0)');
      ctx.globalAlpha = A; ctx.fillStyle = bg; ctx.beginPath(); ctx.moveTo(-w0 * k, 0); ctx.lineTo(-w1 * k, -L); ctx.lineTo(w1 * k, -L); ctx.lineTo(w0 * k, 0); ctx.closePath(); ctx.fill(); } // layered, so its edges fade softly
    ctx.restore(); }
  ctx.globalAlpha = A * .30 * br; ctx.drawImage(warm, sx - Hc * .02, sy - Hc * .02, Hc * .04, Hc * .04);
  ctx.globalAlpha = A * .9 * br; ctx.drawImage(pale, sx - Hc * .003, sy - Hc * .003, Hc * .006, Hc * .006);
  ctx.restore(); ctx.globalCompositeOperation = 'source-over'; ctx.globalAlpha = 1;
}
