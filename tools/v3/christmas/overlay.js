(() => {
// Santa's team, only ever seen as a silhouette against the moonlit clouds: sixteen frames of the gallop, drawn once, a piece at a time while the
// event is announced, into one small sheet the sky shader reads (red = the shape, green = the upper edge the moon catches)
const FW = 512, FH = 168, U = FW / 505, cvs = (w, h) => { const c = document.createElement('canvas'); c.width = w; c.height = h; c.getContext('2d', { willReadFrequently: true }); return c; }; // (kept as plain numbers: the sheet is read back, a row at a time, and handed on)
const NOSE = [304 + 74, -33]; let sheet = null, raw = null, n = 0; const deer = []; onGone(() => { if (n < 36) { n = 0; sheet = raw = null; deer.length = 0; } });
const limb = (g, x, y, a, l, w0, w1) => { const x2 = x + Math.sin(a) * l, y2 = y + Math.cos(a) * l, nx = Math.cos(a), ny = -Math.sin(a); g.beginPath(); g.moveTo(x - nx * w0, y - ny * w0); g.lineTo(x2 - nx * w1, y2 - ny * w1); g.arc(x2, y2, w1, Math.PI - a, -a, true); g.lineTo(x + nx * w0, y + ny * w0); g.closePath(); g.fill(); return [x2, y2]; };
function leg(g, x, y, p, hind) { const s = Math.sin(p), c = Math.cos(p); // a gallop: the thigh swings, the knee folds back as it comes forward, the hock the other way
  if (hind) { const a = -.12 + .80 * s, b = .5 + .6 * Math.max(0, c); let q = limb(g, x, y, a, 17, 7.6, 2.8); q = limb(g, q[0], q[1], a - b, 10, 2.7, 1.7); q = limb(g, q[0], q[1], a - b * .1, 13, 1.6, 1.15); limb(g, q[0], q[1], a - b * .1 + .5 * c, 3.8, 1.3, 1.9); }
  else { const a = .15 + .92 * s, b = -.12 - 1.25 * Math.max(0, c); let q = limb(g, x, y, a, 16, 5.6, 2.2); q = limb(g, q[0], q[1], a + b, 17, 1.9, 1.15); limb(g, q[0], q[1], a + b - .3, 3.8, 1.3, 1.9); } }
function drawDeer(ph) { const c = cvs(300, 316), g = c.getContext('2d'); g.scale(2, 2); g.translate(62, 110); g.fillStyle = g.strokeStyle = '#f00'; g.lineCap = g.lineJoin = 'round';
  const T = (w, ...p) => { g.lineWidth = w; g.beginPath(); g.moveTo(p[0], p[1]); for (let i = 2; i < p.length; i += 4) g.quadraticCurveTo(p[i], p[i + 1], p[i + 2], p[i + 3]); g.stroke(); };
  for (const [x, y] of [[5, 1.5], [0, 0]]) { g.save(); g.translate(x, y); // the antlers: a long beam sweeping back, up and forward, its tines rising from it
    T(2.3, 50, -47, 39, -54, 36, -67); T(1.8, 36, -67, 35, -79, 45, -88); T(1.3, 45, -88, 49, -91, 52, -91); T(1.4, 49, -49, 57, -52, 62, -58); T(1.1, 57, -54, 62, -55, 66, -55);
    T(1.4, 38, -59, 31, -62, 27, -68); T(1.3, 36, -68, 29, -72, 27, -80); T(1.3, 37, -78, 34, -85, 35, -93); T(1.2, 41, -85, 41, -91, 44, -97); g.restore(); }
  leg(g, 24, 4, ph + 2.5, false); leg(g, -24, -1, ph + 2.7, true); leg(g, -25, 0, ph + .3, true); leg(g, 26, 3, ph, false);
  g.beginPath(); g.moveTo(-34, -13); g.quadraticCurveTo(-43, -20, -42, -10); g.quadraticCurveTo(-40, -5, -34, -5); g.fill();
  g.beginPath(); g.moveTo(26, -21); g.bezierCurveTo(16, -23, 6, -17, -6, -17); g.bezierCurveTo(-18, -17, -26, -21, -34, -15); g.bezierCurveTo(-40, -8, -37, 4, -29, 7); g.bezierCurveTo(-20, 5, -10, 5, 2, 9); g.bezierCurveTo(14, 13, 28, 13, 35, 4); g.bezierCurveTo(40, -5, 36, -17, 26, -21); g.fill();
  g.beginPath(); g.moveTo(18, -21); g.bezierCurveTo(28, -26, 36, -38, 43, -48); g.lineTo(56, -35); g.bezierCurveTo(54, -26, 50, -16, 45, -8); g.lineTo(45, -1); g.lineTo(41, -3); g.lineTo(40, 5); g.lineTo(35, 2); g.lineTo(28, 3); g.fill();
  g.beginPath(); g.moveTo(45, -46); g.quadraticCurveTo(35, -52, 31, -48); g.quadraticCurveTo(36, -42, 46, -42); g.fill();
  g.beginPath(); g.moveTo(43, -47); g.bezierCurveTo(47, -53, 55, -51, 60, -45); g.bezierCurveTo(65, -40, 71, -38, 74, -34); g.bezierCurveTo(76, -30, 73, -26.5, 69, -27); g.bezierCurveTo(63, -28, 59, -29, 55, -33); g.bezierCurveTo(49, -35, 43, -40, 43, -47); g.fill(); return c; }
function drawSleigh(g) { g.fillStyle = g.strokeStyle = '#f00'; g.lineCap = g.lineJoin = 'round'; g.save(); g.translate(-85, -88);
  g.beginPath(); g.moveTo(22, 60); g.bezierCurveTo(10, 40, 28, 24, 44, 28); g.bezierCurveTo(48, 22, 54, 24, 53, 30); g.bezierCurveTo(70, 34, 76, 58, 68, 92); g.lineTo(24, 92); g.fill(); // the sack, full to bursting
  g.beginPath(); g.moveTo(80, 50); g.bezierCurveTo(68, 56, 65, 80, 69, 94); g.lineTo(107, 94); g.bezierCurveTo(110, 80, 106, 58, 97, 50); g.fill(); g.lineWidth = 9; g.beginPath(); g.moveTo(90, 61); g.quadraticCurveTo(100, 73, 117, 63); g.stroke();
  g.beginPath(); g.ellipse(93, 38, 9.4, 10, .1, 0, 7); g.fill(); g.beginPath(); g.moveTo(84, 38); g.bezierCurveTo(84, 44, 96, 44, 104, 42); g.bezierCurveTo(109, 50, 105, 60, 98, 65); g.bezierCurveTo(88, 64, 78, 52, 84, 38); g.fill(); // leaning into the wind, his beard blown
  g.beginPath(); g.moveTo(82.5, 33); g.bezierCurveTo(82, 20, 90, 13, 97, 18); g.bezierCurveTo(101, 22, 103, 27, 103.5, 32); g.fill(); g.beginPath(); g.moveTo(94, 16); g.bezierCurveTo(80, 10, 68, 14, 59, 25); g.bezierCurveTo(68, 21, 77, 23, 84, 31); g.fill(); g.beginPath(); g.arc(58, 26, 4, 0, 7); g.fill();
  g.beginPath(); g.moveTo(12, 54); g.bezierCurveTo(2, 50, 2, 64, 10, 66); g.bezierCurveTo(14, 92, 24, 108, 46, 110); g.lineTo(108, 110); g.bezierCurveTo(130, 110, 143, 98, 145, 79); g.bezierCurveTo(144, 69, 135, 68, 132, 75); g.bezierCurveTo(128, 85, 118, 88, 106, 87); g.bezierCurveTo(74, 85, 38, 82, 20, 62); g.bezierCurveTo(18, 57, 16, 56, 12, 54); g.fill();
  g.lineWidth = 2.6; g.beginPath(); g.moveTo(6, 124); g.lineTo(126, 124); g.bezierCurveTo(152, 124, 163, 108, 154, 97); g.bezierCurveTo(149, 92, 143, 97, 147, 102); g.stroke(); g.lineWidth = 1.9; for (const [a, b] of [[36, 30], [64, 64], [92, 92], [116, 120]]) { g.beginPath(); g.moveTo(a, 109); g.lineTo(b, 124); g.stroke(); } g.restore(); }
const bobY = (i, f) => Math.sin(f / 16 * 6.2832 - i * 1.1) * 2.6, PX = [124, 214, 304], PY = [6, -1, -9];
function step() { // one small piece of the sheet at a time; true once it is whole
  if (n >= 36) return true; if (n >= 32) { const k = n - 32; raw.d.set(sheet.getContext('2d').getImageData(0, k * FH, FW * 4, FH).data, k * FH * FW * 16); n++; if (n >= 36) sheet = null; return n >= 36; } if (n < 16) { deer.push(drawDeer(n / 16 * 6.2832)); n++; return false; }
  if (!sheet) { sheet = cvs(FW * 4, FH * 4); const g = sheet.getContext('2d'); g.fillStyle = '#000'; g.fillRect(0, 0, FW * 4, FH * 4); }
  const f = n - 16, c = cvs(FW, FH), g = c.getContext('2d'), e = cvs(FW, FH), h = e.getContext('2d'), s = sheet.getContext('2d'), fr = (i, k) => deer[(f + i * 5 + k * 3) % 16]; g.imageSmoothingQuality = 'high';
  g.translate(FW * .5 - 153 * U, 116); g.scale(U, U); // (the sheet's middle is the team's middle)
  for (let i = 0; i < 3; i++) g.drawImage(fr(i, 1), PX[i] - 62 + 14, PY[i] + bobY(i, f) - 117, 150, 158);
  g.save(); g.translate(0, bobY(-1, f) * .7); drawSleigh(g); g.restore();
  g.lineWidth = 1; g.strokeStyle = '#f00'; g.beginPath(); g.moveTo(58, 8); for (let i = 0; i < 3; i++) { const y = PY[i] + bobY(i, f); g.quadraticCurveTo(PX[i] - 45, y + 2, PX[i] - 33, y - 7); g.lineTo(PX[i] + 34, y - 4); } g.stroke(); // the traces, and the reins
  g.lineWidth = .8; g.beginPath(); g.moveTo(34, -24); g.quadraticCurveTo(150, -48, PX[2] + 60, PY[2] + bobY(2, f) - 36); g.stroke();
  for (let i = 0; i < 3; i++) g.drawImage(fr(i, 0), PX[i] - 62, PY[i] + bobY(i, f) - 110, 150, 158);
  h.drawImage(c, 0, 0); h.globalCompositeOperation = 'destination-out'; h.drawImage(c, -.5, 1.5); h.globalCompositeOperation = 'source-in'; h.fillStyle = '#0f0'; h.fillRect(0, 0, FW, FH);
  s.globalCompositeOperation = 'lighter'; const x = f % 4 * FW, y = (f >> 2) * FH; s.drawImage(c, x, y); s.drawImage(e, x, y); n++; if (n >= 32) { deer.length = 0; raw = { w: FW * 4, h: FH * 4, c: 4, d: new Uint8Array(FW * FH * 64) }; } return false; }
const D = 10.4; let jing = 0, lastT = 0, dust = [], F = null;
function flight() { // where the team is now, in fractions of the screen: once a night, slowly across the sky through the clouds and past the moon
  const tt = wx.phase === 'on' ? wx.t - 1.6 : -1; if (!step() || raw || RM || tt < 0 || tt >= D) return null;
  const q = tt / D, asp = cv.width / cv.height, w = .56 * Math.min(asp, .62), sp = w / asp, at = u => [-sp * .55 + u * (1 + sp * 1.1), .395 - .150 * Math.sin(Math.min(1, u * 1.12) * 2.6) + .01 * Math.sin(u * 9)];
  const [x, y] = at(q), [x2, y2] = at(q + .02); return { q, x, y, w, an: Math.atan2(y2 - y, (x2 - x) * asp) * .8 - .02, f: Math.floor(t * 21) % 16 }; }
const fx = a => { /* Winter Night, live, over the moonlit peaks and the sea of cloud: the Snow event's own flakes falling in depth, and the fine silver light Santa's team leaves behind it */
  const g = clamp01(skyE * 1.15) * a; V3FX.xmFly = 0; if (g < .01) return; const dt = Math.min(.05, Math.max(0, t - lastT)); lastT = t;
  if (F) { V3FX.xmFly = F.q > .08 && F.q < .92 ? 1 : 0; if (F.q < .04) jing = 0; else if (!jing && F.q < .4 && state === 'play') { jing = 1; if (typeof xmasJingle === 'function') { xmasJingle(.5); setTimeout(() => xmasJingle(.35), 1600); setTimeout(() => xmasJingle(.2), 3300); } }
    const z = 1 + .04 * camZ(), G = (u, v) => [((.5 + (u - .5) * z) * cv.width - offX) / scale, ((.62 + (v - .62) * z) * cv.height - offY) / scale], L = F.w * cv.height / scale;
    if (dust.length < 130 && Math.random() < dt * 34) { const [cx, cy] = G(F.x, F.y), u = Math.random() - .55; dust.push({ x: cx + u * L * .9, y: cy + L * .07 - u * L * .05 + Math.random() * 5, vx: -5 - Math.random() * 10, vy: 7 + Math.random() * 13, l: 0, m: 2 + Math.random() * 2.4, s: .5 + Math.random() * .9, w: Math.random() * 7, k: Math.random() < .14 }); } }
  if (dust.length) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; const sv = softBlob('200,222,255'); dust = dust.filter(p => { p.l += dt; if (p.l > p.m) return false; const f = p.l / p.m, tw = .5 + .5 * Math.sin(t * 7 + p.w), al = g * Math.min(1, f * 8) * (1 - f) * (.3 + .7 * tw); p.x += p.vx * dt; p.y += p.vy * dt; const r = p.s * 2.6; ctx.globalAlpha = al * .8; ctx.drawImage(sv, p.x - r, p.y - r, r * 2, r * 2); if (p.k) star4(p.x, p.y, p.s * 4.5, al); return true; }); ctx.restore(); }
  drawSnow(a, false); };
fx.u = () => { F = flight(); if (!F) return { sn: [0, 0, 1, 0], sf: [0, 0, 0, 0] }; const f = F.f; // for the sky shader: where, how big, how tilted; which frame, how solid, and where the nose is on it
  return { sn: [F.x, F.y, F.w, F.an], sf: [f, 1, .5 + (NOSE[0] - 153) * U / FW, (116 + (PY[2] + bobY(2, f) + NOSE[1]) * U) / FH] }; };
fx.art = () => n >= 36 ? raw : null; fx.sent = () => { raw = null; }; fx.reset = () => { if (!raw) { n = 0; sheet = null; deer.length = 0; } else raw.y = 0; }; fx.step = step; return fx; })()
