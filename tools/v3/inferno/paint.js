(() => { // 1.6 Inferno's scenery: the owner's painted mountain and foreground (rock.webp), laid in once at the screen's own sharpness; and the painted
  // sky the live shader sets in motion (sky.webp). Decoded quietly during play, before the event comes
  const sky = new Image(), rock = new Image(); let asked = false, size = '';
  const load = () => { if (asked) return; asked = true; for (const im of [sky, rock]) im.decoding = 'async'; sky.src = '@asset:sky.webp'; rock.src = '@asset:rock.webp'; };
  const ready = im => im.complete && im.naturalWidth > 0, CX = .3646, CY = .289, AR = 1184 / 1776, Y0 = 492 / 1776; // the crater in the painting, in fractions of its height; where the rock layer starts
  return { sky, ready: () => ready(sky), idle: load,
    tick(k) { load(); const sk = cv.width + 'x' + cv.height; if (!ready(rock) || (SCENE.get(k + 0) && size === sk)) return; size = sk;
      const top = .25, w = Math.round(cv.width * 1.08), h = Math.round(cv.height * (1 - top)), c = document.createElement('canvas'); c.width = w; c.height = h; const g = c.getContext('2d'); g.imageSmoothingEnabled = true; g.imageSmoothingQuality = 'high';
      const ch = cv.height, z = Math.max(1, cv.width / ch * .5 / .3), x = w / 2 + (.02 - CX * z) * ch, y = (CY - CY * z + Y0 * z - top) * ch;
      g.drawImage(rock, x, y, AR * z * ch, (1 - Y0) * z * ch); g.fillStyle = '#000'; const yb = (CY - CY * z + z - top) * ch - 1; if (yb < h) g.fillRect(0, yb, w, h - yb);
      SCENE.put(k + 0, c, top, 1.08); } }; })()
