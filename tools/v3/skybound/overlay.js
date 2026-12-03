(a) => { /* Skybound's live details: the great island's waterfall falling and breaking into spray, veils of cloud drifting past, birds far off */
  const L = SCENE.get('skybound0'); if (!L || a <= .004) return; const fin = Math.min(1, (performance.now() - L.t0) / 450) * clamp01(skyE * 1.15);
  const z = 1 + .04 * camZ(), cx = cv.width * .5, cy = cv.height * .62, asp = cv.width / cv.height, s = .165 * cv.height;
  const X0 = (.47 * asp - .55 * .165) * cv.height - scPar * .4 * cv.width * .03, Y0 = cv.height * .465;
  ctx.save(); ctx.setTransform(z, 0, 0, z, cx * (1 - z), cy * (1 - z)); ctx.fillStyle = 'rgb(250,252,255)';
  for (let i = 0; i < 30; i++) { const k = (i * .618 + .13) % 1, ph = (t * (.42 + .2 * k) + i * .37) % 1, f = .04 + ph * 1.75; // threads of water falling, faster as they go
    const w = .025 + .05 * f, xo = (k * 2 - 1) * w * .75 - .02 * f * f, len = s * (.06 + .12 * f);
    const sw = s * (.008 + .006 * f); ctx.globalAlpha = a * fin * .24 * Math.sin(ph * Math.PI) * (1 - .6 * (f / 1.8)); ctx.fillRect(X0 + xo * s - sw / 2, Y0 + f * s, sw, len); }
  const b = softBlob('244,248,255');
  for (let i = 0; i < 7; i++) { const ph = (t * .16 + i / 7) % 1, r = s * (.12 + .3 * ph); // spray billowing where the fall breaks up
    ctx.globalAlpha = a * fin * .3 * Math.sin(ph * Math.PI); ctx.drawImage(b, X0 + (Math.sin(i * 2.3) * .1 - .1) * s - r, Y0 + (1.55 + .25 * ph) * s - r * .7, r * 2, r * 1.4); }
  for (let i = 0; i < 5; i++) { const sp = .006 + i * .0025, w = cv.width * (.5 + .2 * Math.sin(i * 1.3)), h = cv.height * (.03 + .012 * Math.sin(i * 2.1)); // thin veils of cloud drifting past below the island
    const x = ((i * .37 + t * sp) % 1.6 - .3) * cv.width, y = cv.height * (.62 + .025 * Math.sin(i * 1.9));
    ctx.globalAlpha = a * fin * (.12 + .06 * Math.sin(t * .2 + i)); ctx.drawImage(b, x - w / 2, y - h / 2, w, h); }
  ctx.restore(); ctx.globalAlpha = 1;
  drawBirds(a * .55, '52,66,96', .02);
}
