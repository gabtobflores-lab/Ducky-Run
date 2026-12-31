// The Apple Watch app's pictures, drawn by the game's own code (drawBall, drawBlock, drawGem in mirror.html), so the balls and blocks are the same as on iPhone.
//   NODE_PATH=$(npm root -g) node tools/make-watch-art.js      → watch-app/Assets.xcassets
const { chromium } = require('playwright'), path = require('path'), fs = require('fs'), ROOT = path.join(__dirname, '..'), OUT = path.join(ROOT, 'watch-app/Assets.xcassets');
(async () => { const b = await chromium.launch(), p = await b.newPage({ viewport: { width: 390, height: 844 } }); await p.goto('file://' + path.join(ROOT, 'mirror.html')); await p.waitForTimeout(1200);
  const art = await p.evaluate(() => { const PX = 2.4, out = {}; // pixels for one of the game's units: twice what the largest watch shows, so they stay sharp at any size
    const make = (n, w, h, f) => { const c = document.createElement('canvas'); c.width = Math.round(w * PX); c.height = Math.round(h * PX); const g = c.getContext('2d'), keep = [ctx, scale, offX, offY, rimA]; ctx = g; scale = PX; offX = w / 2 * PX; offY = h / 2 * PX; rimA = 0; /* the block's sprite is made at this scale */ g.setTransform(PX, 0, 0, PX, w / 2 * PX, h / 2 * PX); try { f(g); } finally { [ctx, scale, offX, offY, rimA] = keep; } out[n] = c.toDataURL('image/png'); };
    const shell = (P, side) => () => { t = .6; drawBall(0, 0, 20, P, side, 1, 1, .2); };
    make('BallPink', 92, 92, shell(PAL[0], -1)); make('BallTeal', 92, 92, shell(PAL[1], 1));
    make('Block', 100, 88, () => drawBlock(0, 0, 70, 44, 0));
    make('Gem', 64, 64, () => { t = 0; drawGem(0, 0, 0); });
    return out; });
  const set = (n, url) => { const d = path.join(OUT, n + '.imageset'); fs.mkdirSync(d, { recursive: true }); fs.writeFileSync(path.join(d, n + '.png'), Buffer.from(url.split(',')[1], 'base64')); fs.writeFileSync(path.join(d, 'Contents.json'), JSON.stringify({ images: [{ filename: n + '.png', idiom: 'universal', scale: '2x' }], info: { author: 'xcode', version: 1 } }, null, 2) + '\n'); };
  for (const n in art) set(n, art[n]); await b.close();
  const ic = path.join(OUT, 'AppIcon.appiconset'); fs.mkdirSync(ic, { recursive: true }); fs.copyFileSync(path.join(ROOT, 'xcode/MirrorDrop/Assets.xcassets/AppIcon.appiconset/icon-1024.png'), path.join(ic, 'icon-1024.png'));
  fs.writeFileSync(path.join(ic, 'Contents.json'), JSON.stringify({ images: [{ filename: 'icon-1024.png', idiom: 'universal', platform: 'watchos', size: '1024x1024' }], info: { author: 'xcode', version: 1 } }, null, 2) + '\n');
  fs.writeFileSync(path.join(OUT, 'Contents.json'), JSON.stringify({ info: { author: 'xcode', version: 1 } }, null, 2) + '\n'); console.log(Object.keys(art).join(', ')); })();
