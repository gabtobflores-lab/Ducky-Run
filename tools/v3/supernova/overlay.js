(() => { // Supernova, live: the star, the dust, the planets and the blast are the live sky (sky.glsl). This hands it the atlas of surfaces, gives the blast its sound and its kick, and throws
  // sparks out of the star: thin, quick streaks that fly past and cool from white to gold to deep red
  const IMG = new Image(); let okAt = 0, asked = false, BMP = null, was = 0, HERO = null; const TB = 9.4;
  const ready = () => { if (asked) return; asked = true; IMG.src = '@asset:atlas.webp'; const go = () => { okAt = performance.now(); }; (IMG.decode ? IMG.decode() : Promise.resolve()).catch(() => {}).then(() => createImageBitmap(IMG)).then(b => { BMP = b; go(); }).catch(() => { if (IMG.complete && IMG.naturalWidth) go(); else IMG.onload = go; }); };
  const SP = Array.from({ length: 34 }, (_, i) => ({ an: Math.random() * 6.2832, v: .22 + Math.random() * .75, del: Math.pow(Math.random(), 1.6) * 5, k: Math.random(), w: Math.random() }));
  const now = () => wx.kind === 'supernova' ? (wx.phase === 'on' ? wx.t : wx.phase === 'out' ? WX.supernova.dur : 0) : 0;
  const fx = a => { const T = now(), tb = T - TB; if (state === 'play' && was > 0 && was < TB && tb >= 0 && tb < .5) { hush(420, .7, 2.2, .10, 60, 0, .5); hush(1500, .8, 1.1, .04, 200, 0, .4); beep(46, 1.5, 'sine', .11, -18); if (typeof haptic === 'function') haptic('heavy'); } was = T; // the blast: a deep, rolling boom
    if (a <= .004 || tb <= 0 || RM) return; const cw = cv.width, ch = cv.height, kz = Math.max(1, cw / ch * 1.55), SX = .5 - .1385 / kz * ch / cw, SY = .5 - .165 / kz /* where the sky puts the star, on any screen */, z = 1 + .04 * camZ(), A = a * (skyE > 0 ? clamp01(skyE * 1.15) : 1);
    ctx.save(); ctx.setTransform(z, 0, 0, z, cw * .5 * (1 - z), ch * .62 * (1 - z)); ctx.globalCompositeOperation = 'lighter'; ctx.lineCap = 'round';
    for (const p of SP) { const life = 1.5 + p.k * 1.6, u = (tb - p.del) / life; if (u <= 0 || u >= 1) continue; const D = q => p.v * (1 - Math.pow(1 - q, 2.2)), d1 = D(u), d0 = D(Math.max(0, u - .014 * (1 - u) - .004)), c = Math.cos(p.an), s = Math.sin(p.an), x = SX * cw, y = SY * ch, hot = 1 - u;
      ctx.globalAlpha = A * Math.min(1, u * 9) * Math.pow(hot, 1.3) * .9; ctx.strokeStyle = hot > .7 ? 'rgb(255,242,214)' : hot > .42 ? 'rgb(255,196,104)' : 'rgb(255,112,44)'; ctx.lineWidth = (.7 + p.w * 1.3) * ch / 1688 * (1 + d1 * 1.6); ctx.beginPath(); ctx.moveTo(x + c * d0 * ch, y + s * d0 * ch); ctx.lineTo(x + c * d1 * ch, y + s * d1 * ch); ctx.stroke(); }
    ctx.restore(); ctx.globalAlpha = 1; ctx.globalCompositeOperation = 'source-over'; };
  fx.heat = () => { const T = now(); return wx.kind === 'supernova' ? .30 + .70 * smooth(clamp01((T - TB + .3) / 1.6)) : 1; }; // how hot the rock blocks are: dark and barely glowing until the star goes, then molten
  fx.slow = () => { const T = now(); return T < 8.4 ? 3 : T > 11.6 ? 2 : 1; }; // the calm parts move slowly and are painted over a few frames; the collapse and the blast are drawn live
  fx.u = () => ({ fla: RM ? .3 : 1 }); // a gentler flash with Reduce Motion on
  fx.still = a => { ready(); const cw = cv.width, ch = cv.height; ctx.save(); ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.globalAlpha = a; ctx.fillStyle = '#0b0807'; ctx.fillRect(0, 0, cw, ch); // without the GPU: the share card's picture of it
    if (!HERO && window.EVHERO && EVHERO.supernova) { HERO = new Image(); HERO.src = EVHERO.supernova; } if (HERO && HERO.complete && HERO.naturalWidth) { const k = Math.max(cw / HERO.naturalWidth, ch / HERO.naturalHeight), w = HERO.naturalWidth * k, h = HERO.naturalHeight * k; ctx.imageSmoothingQuality = 'high'; ctx.drawImage(HERO, (cw - w) * .28, (ch - h) / 2, w, h); }
    ctx.restore(); ctx.globalAlpha = 1; };
  fx.ready = ready; fx.art = () => { ready(); return okAt ? BMP || IMG : null; }; return fx;
})()
