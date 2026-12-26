{"id":"new-cinema","topic":"cinema","base":"cinema-cgi-7","title":"The wait that stayed","tag":"THE WAIT","dur":7,"vh":316,
"q":"Pixar’s computers grew vastly faster from 1995 to 2013. What happened to the wait for each frame?","aria":"One film frame. Drag the years from 1995 to 2013: computers climb, the frame fills with hair and light, the hours per frame stay.",
"say":"<b>Drag</b> the years from 1995 to 2013.","why":"<b>It stayed at hours.</b> Artists spent every gain on more hair, light bounces and detail. Graphics people call it Blinn’s law.",
"keep":"Faster tools save time only if the ambitions stay where they were.","src":"GamesBeat on Monsters University, 2013"}
/*---*/
  const EASE = ss, X0 = 0, Y0 = 0, FW = 310, FH = 222, CX = 155, CY = 106, R = 53, LG = [.5, -.62, .6], AM = '#ffd06a';
  const ln = Math.hypot(...LG), LD = LG.map(v => v / ln), r1 = rnd(7), hair = [];
  for (let i = 0; i < 9000; i++) { const y = 1 - 2 * (i + .5) / 9000, a = i * 2.399963, q = Math.sqrt(1 - y * y), n = [q * Math.cos(a), y, q * Math.sin(a)]; if (n[2] > -.35) hair.push({n, l: .7 + r1() * .55, a: r1() * 6.28, w: r1(), s: r1()}); }
  hair.sort((a, b) => a.n[2] - b.n[2]);
  const shade = v => v < .5 ? rgb([44, 14, 128], [139, 92, 255], v * 2) : rgb([139, 92, 255], [255, 250, 240], v * 2 - 1);
  const lit = n => cl(.16 + .84 * Math.max(0, n[0] * LD[0] + n[1] * LD[1] + n[2] * LD[2]));
  function draw(p, t) {
    // the strip
    g.fillStyle = '#12042f'; g.beginPath(); g.roundRect(X0, Y0, FW, FH, 10); g.fill();
    g.fillStyle = '#6c39ff'; const sh = (p * 90) % 21; for (let i = -1; i < 16; i++) for (const y of [6, FH - 14]) { const x = i * 21 + 6 + sh; if (x < 3 || x > FW - 13) continue; g.beginPath(); g.roundRect(x, y, 11, 8, 2); g.fill(); }
    g.save(); g.beginPath(); g.rect(8, 21, FW - 16, FH - 42); g.clip();
    // the room it stands in
    const bg = g.createLinearGradient(0, 20, 0, 200); bg.addColorStop(0, rgb([58, 28, 140], [34, 12, 92], p)); bg.addColorStop(.72, rgb([88, 50, 190], [70, 34, 168], p)); g.fillStyle = bg; g.fillRect(0, 0, FW, FH);
    const fy = 158; const fl = g.createLinearGradient(0, fy, 0, 202); fl.addColorStop(0, rgb([72, 40, 160], [92, 52, 206], p)); fl.addColorStop(1, '#25106a'); g.fillStyle = fl; g.fillRect(0, fy, FW, 60);
    if (p > .05) { const u = part(p, .05, .5); g.globalAlpha = u; let rg = g.createRadialGradient(236, 34, 4, 236, 34, 190); rg.addColorStop(0, 'rgba(255,214,120,.55)'); rg.addColorStop(.35, 'rgba(255,190,110,.14)'); rg.addColorStop(1, 'rgba(255,190,110,0)'); g.fillStyle = rg; g.fillRect(0, 0, FW, FH); g.globalAlpha = 1; }
    // its shadow: a hard blot in 1995, soft in 2013
    const soft = part(p, .2, .9); for (let i = 0; i < 9; i++) { const k = i / 8, e = mix(1, 1 + k * .5, soft); g.fillStyle = `rgba(14,2,48,${mix(i ? 0 : .8, .16, soft)})`; g.beginPath(); g.ellipse(CX - 22 - 6 * k * soft, CY + R - 2, 58 * e, 9 * e, 0, 0, 7); g.fill(); }
    // light bounced off the floor
    const bounce = part(p, .45, 1);
    // the ball: flat facets, then finer
    const m = Math.round(mix(5, 34, ss(part(p, 0, .34)))), tilt = .35;
    for (let i = 0; i < m; i++) for (let j = 0; j < m * 2; j++) {
      const q = (a, b) => { const th = Math.PI * a / m, ph = Math.PI * b / m + t * .25 * (1 - part(p, .2, .4)); let x = Math.sin(th) * Math.cos(ph), y = -Math.cos(th), z = Math.sin(th) * Math.sin(ph); return [x, y * Math.cos(tilt) + z * Math.sin(tilt), z * Math.cos(tilt) - y * Math.sin(tilt)]; };
      const n = q(i + .5, j + .5); if (n[2] < -.12) continue; const c = [q(i, j), q(i, j + 1), q(i + 1, j + 1), q(i + 1, j)]; g.fillStyle = g.strokeStyle = shade(lit(n) * mix(1, .55, part(p, .3, .7))); g.lineWidth = .5; g.beginPath(); c.forEach((v, k) => g[k ? 'lineTo' : 'moveTo'](CX + v[0] * R, CY + v[1] * R)); g.closePath(); g.fill(); g.stroke();
    }
    // the hair
    const gr = part(p, .3, .92), cnt = cl(gr * 1.6), len = R * .44 * ss(gr);
    if (gr > 0) for (const h of hair) { if (h.s > cnt) continue; const [nx, ny, nz] = h.n, sw = Math.sin(t * 1.6 + nx * 3 + ny * 2) * .1, L = len * h.l;
      const dx = nx * .82 + Math.cos(h.a) * .26 + sw, dy = ny * .82 + Math.sin(h.a) * .26 + .32, x0 = CX + nx * R, y0 = CY + ny * R, xm = x0 + dx * L * .55, ym = y0 + (dy - .22) * L * .55, x1 = x0 + dx * L, y1 = y0 + dy * L;
      let v = lit([nx * .85 + Math.cos(h.a) * .2, ny * .85 + Math.sin(h.a) * .2, nz]) * (.72 + .5 * h.w); const rim = Math.pow(1 - Math.max(0, nz), 3) * Math.max(0, nx * .8 - ny * .6), bb = bounce * Math.max(0, ny) * .55;
      let c = shade(cl(v + bb * .5)); if (rim > .3) c = rgb([255, 226, 160], [255, 250, 235], h.w); else if (bb > .28) c = rgb([150, 92, 255], [255, 170, 130], bb * 1.3 * h.w);
      g.strokeStyle = c; g.lineWidth = .75; g.beginPath(); g.moveTo(x0, y0); g.quadraticCurveTo(xm, ym, x1, y1); g.stroke(); }
    // the lamp and its rays
    const ry = part(p, .4, .75); if (ry > 0) { g.strokeStyle = 'rgba(255,214,120,.75)'; g.lineWidth = .9; g.setLineDash([3, 4]); g.lineDashOffset = -t * 16; for (const pts of [[[236, 40], [205, 96], [274, 176]], [[236, 40], [262, 190], [196, 146]], [[236, 40], [168, 52], [60, 24]]]) { g.beginPath(); pts.forEach((v, i) => { if (!i) g.moveTo(...v); else { const u = cl(ry * 2 - (i - 1)); if (u > 0) g.lineTo(mix(pts[i - 1][0], v[0], u), mix(pts[i - 1][1], v[1], u)); } }); g.stroke(); } g.setLineDash([]); }
    g.fillStyle = AM; g.beginPath(); g.arc(236, 38, 7, 0, 7); g.fill();
    // the square being rendered now
    const bx = Math.floor(t * 9) % 28, bs = 42; const X = 8 + (bx % 7) * bs, Y = 21 + Math.floor(bx / 7) * 45; g.strokeStyle = '#fff'; g.lineWidth = 1.4; const c = 8; for (const [x, y, a, b] of [[X, Y, 1, 1], [X + bs, Y, -1, 1], [X, Y + 45, 1, -1], [X + bs, Y + 45, -1, -1]]) { g.beginPath(); g.moveTo(x + a * c, y); g.lineTo(x, y); g.lineTo(x, y + b * c); g.stroke(); }
    g.restore();
    // the year, and the two bars
    txt(String(Math.round(1995 + 18 * p)), 0, 262, '900 30px Fraunces', '#fff');
    txt('Computers', 100, 247, '700 12px Figtree', '#fff'); txt('Wait per frame', 100, 285, '700 12px Figtree', '#fff');
    for (const [y, w, c] of [[253, mix(10, 210, Math.pow(p, 1.5)), '#fff'], [291, 72, AM]]) { g.fillStyle = 'rgba(255,255,255,.18)'; g.beginPath(); g.roundRect(100, y, 210, 13, 6.5); g.fill(); g.fillStyle = c; g.beginPath(); g.roundRect(100, y, w, 13, 6.5); g.fill(); }
    txt(p > .97 ? '29 hours' : 'hours', 178, 302.5, '800 13px Fraunces', '#fff'); if (p > .97) txt('24,000 cores', 303, 263.6, '800 11.5px Figtree', '#6c39ff', 'right');
  }
