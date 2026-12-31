// The sceneries as finished pictures. Every iPhone since the X has very nearly the same shape, so an event's landscape (scene.glsl, painted once per launch) comes out the same on all of them:
// it is painted here, on the computer, by the very same shader, in the size of the largest iPhone, and the phone only has to show it. Its shader is still used on every other shape (iPad, iPhone Duo, iPhone SE).
//   node tools/v3/bake/bake.js <out dir> <event> [<event> ...]      writes <shader><variant>.png   (then: python3 tools/v3/bake/pack.py <out dir>, and python3 tools/v3/embed.py)
const { chromium } = require('playwright'), fs = require('fs'), path = require('path'), [out, ...evs] = process.argv.slice(2);
(async () => { const b = await chromium.launch({ args: ['--use-gl=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] }), p = await b.newPage({ viewport: { width: 440, height: 956 }, deviceScaleFactor: 3 });
  p.on('pageerror', e => console.log('ERR', e.message)); await p.addInitScript(() => { const raf = window.requestAnimationFrame; window.requestAnimationFrame = f => window.__stop ? 0 : raf.call(window, f); });
  await p.goto('file://' + (process.env.F || path.resolve(__dirname, '../../../mirror.html'))); await p.waitForTimeout(400); fs.mkdirSync(out, { recursive: true });
  for (const k of evs) { const n = await p.evaluate(async k => { window.__stop = true; SPIC.asp = 0; /* (painted, never taken from a picture) */ await new Promise(r => setTimeout(r, 60)); window.__L = []; const L = SCENES[k];
      for (let i = 0; i < L.length; i++) { const z = performance.now(); while (!SCENE.get(k + i) && performance.now() - z < 900000) { SCENE.want(k + i, L[i].name, L[i].v, L[i].top, sceneSun(k), L[i].ov); SCENE.tick(1); await new Promise(r => setTimeout(r, 4)); } const D = SCENE.get(k + i); window.__L.push(D.c); }
      return [cv.width, cv.height, L.map((l, i) => [l.name, l.v, l.top, window.__L[i].width, window.__L[i].height])]; }, k);
    console.log(k, JSON.stringify(n)); for (let i = 0; i < n[2].length; i++) { const u = await p.evaluate(i => window.__L[i].toDataURL('image/png'), i); fs.writeFileSync(path.join(out, n[2][i][0] + n[2][i][1] + '.png'), Buffer.from(u.split(',')[1], 'base64')); } }
  await b.close(); })();
