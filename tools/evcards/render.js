// Renders each event's own scene (no balls, blocks, HUD or divider), sharp at story size, for its share card: node tools/evcards/render.js outdir [event ...]
// Needs Playwright with Chromium. Then: python3 tools/evcards/embed.py outdir (crops to 9:16 at 1080x1920, saves WebP here, embeds them in mirror.html)
const path = require('path'), { chromium } = require('playwright');
const EV = { supernova: 8.2, aurora: 10, eclipse: 20, storm: 9, blossom: 10, golden: 9, halo: 8, firefly: 10, skybound: 10, bhole: 0, prism: 10, autumn: 10, meteor: 10, shrink: 10, light: 9, christmas: 7.7, snow: 10, fog: 9, rain: 10, hail: 9, wind: 8, heat: 8, sun: 3, alien: 12 }; // the moment of each event to show
(async () => {
  const out = process.argv[2], list = process.argv.slice(3).length ? process.argv.slice(3) : Object.keys(EV), DPR = +(process.env.DPR || 1080 / 390);
  const one = async k => { // each event in its own browser (pages sharing one run out of WebGL contexts)
    const b = await chromium.launch({ args: ['--use-gl=swiftshader', '--enable-unsafe-swiftshader'] });
    const p = await b.newPage({ viewport: { width: 390, height: k === 'christmas' ? 694 : 844 }, deviceScaleFactor: DPR });
    p.on('pageerror', e => console.log(k, 'ERR', e.message));
    if (k === 'supernova') await p.addInitScript(() => { const f = WebGLRenderingContext.prototype.shaderSource; WebGLRenderingContext.prototype.shaderSource = function (o, q) { return f.call(this, o, q.includes('vec4 PL(int i)') ? q.replace('.5-uv.y);p*=max(1.,asp*1.55);', '.5-uv.y);p=vec2((uv.x-.215)*asp,.60-uv.y)/1.22;p=mat2(cos(.33),-sin(.33),sin(.33),cos(.33))*p+vec2(-.1385,.165);').replace('float flash=', 'float flash=.07+') : q); }; }); // its card comes closer and leans, so the planets climb across it from the star (render it at 9:16, e.g. 1080x1920)
    await p.goto('file://' + path.resolve(__dirname, '../../mirror.html')); await p.waitForTimeout(1200);
    if (k === 'crown') await p.evaluate(() => { ROCKS(); }); if (k === 'supernova') await p.evaluate(() => { V3FX.supernova.ready(); });
    await p.evaluate(([k, wt]) => {
      for (const el of document.body.children) if (el.tagName !== 'CANVAS') el.style.visibility = 'hidden';
      drawBall = () => {}; drawGoldBall = () => {}; drawGate = () => {}; drawDivider = () => {};
      mode = 'zen'; show('#menu', false); state = 'play'; reset(); wx.cool = 9999; wx.kind = k; wx.phase = 'on'; wx.t = wt;
      if (k === 'bhole') { BH.st = 'app'; BH.T = 6; BH.z = .6; }
      setInterval(() => { BY = H + 900; hudDY = -4000; speed = 300; if (wx.phase === 'on') wx.t = wt; wx.a = 1; things = []; nextY = -1e9; trail[0] = []; trail[1] = []; if (k === 'bhole') { BH.st = 'app'; BH.T = 6; } if (k === 'storm') wx.nextBolt = 99; if (k === 'light') { skyQ = skyQs = 1; skyHalf = false; t = 10; } }, 20); // Light Trails' fine strands need the sky at full sharpness (slow software GL would otherwise lower it)
    }, [k, EV[k]]);
    await p.waitForTimeout(+process.env.WAIT || (k === 'crown' ? 60000 : k === 'supernova' ? 25000 : 150000)); // WAIT=ms for scenes whose painted layers take longer under software GL
    if (k === 'storm') await p.evaluate(([SD, X0, X1]) => { // the game's own lightning, held at the instant of the return stroke: a full channel from the cloud with its forks, one crawler lighting the deck
      const R0 = Math.random; let sd = SD; Math.random = () => (sd = (sd * 16807) % 2147483647) / 2147483647; for (let i = 0; i < 9; i++) Math.random();
      const pts = boltPts(W * X0, -30, W * X1, H + 60, .27), br = forks(pts, 6), cp = boltPts(W * .1, cloudH() * .42, W * .86, cloudH() * .30, .38), cb = forks(cp, 3, true); Math.random = R0;
      wx.bolt = { pts, br, t: .505, pre: .3, lead: .2, st: [{ t: 0, k: 1 }], dur: 1e9 }; wx.glows = [{ pts: cp, br: cb, t: .27, lead: .2, st: [{ t: 0, k: .8 }], dur: 1e9 }];
const fine = (P, k, n) => { for (; n--;) { const o = []; for (let i = 0; i < P.length - 1; i++) { const [x0, y0] = P[i], [x1, y1] = P[i + 1], d = (Math.random() - .5) * k; o.push(P[i], [(x0 + x1) / 2 - (y1 - y0) * d, (y0 + y1) / 2 + (x1 - x0) * d]); } o.push(P[P.length - 1]); P = o; } return P; }, M = fine(pts, .5, 2), F = br.map(f => fine(f.pts, .5, 1)); // the finer kinks a still picture has time to show
      drawBolt = () => { ctx.save(); ctx.globalCompositeOperation = 'screen'; ctx.lineJoin = ctx.lineCap = 'round'; const q = softBlob('150,175,255'); pts.forEach(([x, y], i) => { if (i % 2) return; ctx.globalAlpha = .07; ctx.drawImage(q, x - 110, y - 90, 220, 180); }); ctx.globalAlpha = 1; // the air round the channel lit by it
        const line = (P, w, c, bl) => { ctx.filter = bl ? `blur(${bl}px)` : 'none'; ctx.strokeStyle = c; ctx.lineWidth = w; ctx.beginPath(); P.forEach(([x, y], i) => i ? ctx.lineTo(x, y) : ctx.moveTo(x, y)); ctx.stroke(); };
        line(M, 12, 'rgba(120,145,255,.55)', 22); line(M, 5, 'rgba(160,185,255,.8)', 8); line(M, 2.6, 'rgba(215,228,255,.9)', 2.5); F.forEach(P => { line(P, 3, 'rgba(150,175,255,.6)', 7); line(P, .85, 'rgba(236,242,255,.85)', .6); });
        const n = M.length; for (let i = 0; i < n - 1; i += 6) line(M.slice(i, i + 7), 2 - .7 * i / n + .5 * Math.sin(i * 1.7) ** 2, '#ffffff', 0); ctx.restore(); };
      setInterval(() => { wx.bolt.t = .505; wx.glows.forEach(g => { g.t = .27; }); wx.nextGlow = 99; }, 4); }, [+(process.env.SD || 97716), +(process.env.X0 || .70), +(process.env.X1 || .66)]).then(() => p.waitForTimeout(2500));
    await p.screenshot({ path: path.join(out, k + '.png'), timeout: 600000 }); await b.close(); console.log('done', k);
  };
  for (let i = 0; i < list.length; i += 4) await Promise.all(list.slice(i, i + 4).map(one));
})();
