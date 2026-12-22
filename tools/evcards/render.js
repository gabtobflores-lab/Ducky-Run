// Renders each event's own scene (no balls, blocks, HUD or divider), sharp at story size, for its share card: node tools/evcards/render.js outdir [event ...]
// Needs Playwright with Chromium. Then: python3 tools/evcards/embed.py outdir (crops to 9:16 at 1080x1920, saves WebP here, embeds them in mirror.html)
const path = require('path'), { chromium } = require('playwright');
const EV = { inferno: 8, aurora: 10, eclipse: 20, storm: 9, blossom: 10, golden: 9, halo: 8, firefly: 10, skybound: 10, crown: 12, bhole: 0, prism: 10, autumn: 10, meteor: 10, duck: 10, shrink: 10, light: 9, christmas: 7.7 }; // the moment of each event to show
(async () => {
  const out = process.argv[2], list = process.argv.slice(3).length ? process.argv.slice(3) : Object.keys(EV), DPR = +(process.env.DPR || 1080 / 390);
  const one = async k => { // each event in its own browser (pages sharing one run out of WebGL contexts)
    const b = await chromium.launch({ args: ['--use-gl=swiftshader', '--enable-unsafe-swiftshader'] });
    const p = await b.newPage({ viewport: { width: 390, height: k === 'christmas' ? 694 : 844 }, deviceScaleFactor: DPR });
    p.on('pageerror', e => console.log(k, 'ERR', e.message));
    await p.goto('file://' + path.resolve(__dirname, '../../mirror.html')); await p.waitForTimeout(1200);
    if (k === 'crown') await p.evaluate(() => { ROCKS(); if (rocksC) while (!rocksC.hiDone) rocksC.step(8); });
    await p.evaluate(([k, wt]) => {
      for (const el of document.body.children) if (el.tagName !== 'CANVAS') el.style.visibility = 'hidden';
      drawBall = () => {}; drawGoldBall = () => {}; drawGate = () => {}; drawDivider = () => {};
      mode = 'zen'; show('#menu', false); state = 'play'; reset(); wx.cool = 9999; wx.kind = k; wx.phase = 'on'; wx.t = wt;
      if (k === 'bhole') { BH.st = 'app'; BH.T = 6; BH.z = .6; }
      setInterval(() => { BY = H + 900; hudDY = -4000; speed = 300; if (wx.phase === 'on') wx.t = wt; wx.a = 1; things = []; nextY = -1e9; trail[0] = []; trail[1] = []; if (k === 'bhole') { BH.st = 'app'; BH.T = 6; } if (k === 'storm') wx.nextBolt = 99; if (k === 'light') { skyQ = skyQs = 1; skyHalf = false; t = 10; } }, 20); // Light Trails' fine strands need the sky at full sharpness (slow software GL would otherwise lower it)
    }, [k, EV[k]]);
    await p.waitForTimeout(+process.env.WAIT || (k === 'crown' ? 60000 : 150000)); // WAIT=ms for scenes whose painted layers take longer under software GL
    if (k === 'storm') { await p.evaluate(() => lightning()); await p.waitForTimeout(500); }
    await p.screenshot({ path: path.join(out, k + '.png'), timeout: 600000 }); await b.close(); console.log('done', k);
  };
  for (let i = 0; i < list.length; i += 4) await Promise.all(list.slice(i, i + 4).map(one));
})();
