{"id":"new-nature","topic":"nature","base":"nature-lituya-bay-wave","title":"The tallest wave","tag":"RAISE THE WAVE","dur":7,"vh":340,
"q":"How high did the tallest wave ever recorded climb?","aria":"A narrow Alaskan bay between mountains, with the Eiffel Tower drawn beside it for size. Drag to raise the wave.",
"say":"<b>Drag</b> to raise the wave.","why":"<b>525 metres up a mountainside.</b> Lituya Bay, Alaska, 1958: an earthquake sent landslides into the bay, and they pushed up the tallest tsunami on record.",
"keep":"The tallest tsunami on record came from landslides falling into a bay.","src":"Geopop, YouTube, 2021"}
/*---*/
  const EASE = u => ss(part(u, .08, .92)), INK = '#0c1f17', S0 = 292, PX = 254 / 600, MAX = 525, rk = rnd(21), snow = [], drops = [], trees = [];
  for (let i = 0; i < 46; i++) snow.push([rk(), rk(), rk()]); for (let i = 0; i < 90; i++) drops.push([rk(), rk(), rk(), rk()]); for (let i = 0; i < 120; i++) trees.push([rk(), rk(), rk()]);
  const RID = [[110, 292], [134, 246], [150, 226], [166, 188], [184, 168], [200, 128], [216, 112], [232, 74], [246, 62], [262, 30], [276, 44], [290, 26], [310, 50]];
  const ridge = x => { for (let i = 1; i < RID.length; i++) if (x <= RID[i][0]) return mix(RID[i - 1][1], RID[i][1], (x - RID[i - 1][0]) / (RID[i][0] - RID[i - 1][0])); return 50; };
  const xAt = y => { let x = 110; while (x < 310 && ridge(x) > y) x++; return x; };
  function draw(p, t) {
    const m = MAX * p, wy = S0 - m * PX, up = Math.sin(p * Math.PI);
    g.save(); g.beginPath(); g.roundRect(0, 0, 310, 340, 16); g.clip();
    const sky = g.createLinearGradient(0, 0, 0, 300); sky.addColorStop(0, '#0a4a33'); sky.addColorStop(.6, '#12a35c'); sky.addColorStop(1, '#8df0b4'); g.fillStyle = sky; g.fillRect(0, 0, 310, 340);
    g.fillStyle = '#fff6d8'; g.beginPath(); g.arc(176, 52, 17, 0, 7); g.fill(); g.fillStyle = 'rgba(255,246,216,.16)'; g.beginPath(); g.arc(176, 52, 28, 0, 7); g.fill();
    // far peaks and the glacier
    g.fillStyle = '#0f7a4b'; g.beginPath(); g.moveTo(0, 300); [[0, 176], [24, 150], [44, 168], [78, 116], [104, 150], [132, 104], [168, 158], [210, 120], [310, 190], [310, 300]].forEach(v => g.lineTo(...v)); g.fill();
    g.fillStyle = '#d9ffe8'; for (const [a, b, c] of [[78, 116, 1], [132, 104, 1.15], [210, 120, .6]]) { g.beginPath(); g.moveTo(a, b); g.lineTo(a + 15 * c, b + 19 * c); g.lineTo(a + 6 * c, b + 15 * c); g.lineTo(a, b + 24 * c); g.lineTo(a - 6 * c, b + 14 * c); g.lineTo(a - 14 * c, b + 20 * c); g.fill(); }
    // the slope it climbed: rock, forest, snow
    g.fillStyle = '#0b3b2a'; g.beginPath(); g.moveTo(110, 340); RID.forEach(v => g.lineTo(...v)); g.lineTo(310, 340); g.fill();
    g.save(); g.clip(); g.fillStyle = '#145a3f'; for (const [a, b, c, d] of [[262, 30, 236, 200], [290, 26, 310, 210], [216, 112, 196, 260], [166, 188, 176, 300]]) { g.beginPath(); g.moveTo(a, b); g.lineTo(c, d); g.lineTo(c + 26, d + 60); g.lineTo(a + 16, b + 40); g.fill(); }
    g.fillStyle = '#fff'; g.beginPath(); g.moveTo(240, 66); g.lineTo(262, 28); g.lineTo(276, 42); g.lineTo(290, 24); g.lineTo(312, 48); g.lineTo(312, 74); g.lineTo(298, 60); g.lineTo(290, 80); g.lineTo(278, 60); g.lineTo(266, 84); g.lineTo(256, 62); g.fill();
    for (const [a, b, c] of trees) { const x = 122 + a * 184, r = ridge(x), y = r + 10 + b * (300 - r); if (y < 104) continue; const h = 6 + c * 6; g.fillStyle = c > .5 ? '#1f8a5c' : '#0f6b45'; g.beginPath(); g.moveTo(x, y - h); g.lineTo(x + h * .34, y); g.lineTo(x - h * .34, y); g.fill(); }
    g.restore();
    // the Eiffel Tower, 330 m, for size
    const E = 330 * PX, ex = 40, ey = S0; g.fillStyle = INK; g.strokeStyle = INK; g.beginPath(); g.moveTo(ex - 22, ey); g.quadraticCurveTo(ex - 5, ey - E * .36, ex - 1.6, ey - E * .9); g.lineTo(ex, ey - E); g.lineTo(ex + 1.6, ey - E * .9); g.quadraticCurveTo(ex + 5, ey - E * .36, ex + 22, ey); g.lineTo(ex + 13, ey); g.quadraticCurveTo(ex, ey - E * .24, ex - 13, ey); g.fill(); g.fillRect(ex - 15, ey - E * .19, 30, 3); g.fillRect(ex - 9, ey - E * .38, 18, 2.6); g.fillRect(ex - 3.4, ey - E * .87, 6.8, 2);
    // the wave
    const y = Math.min(wy, S0), xr = xAt(y), body = (o, c) => { g.fillStyle = c; g.beginPath(); g.moveTo(0, 340); g.lineTo(0, S0 + o + Math.sin(t * 2) * 1.2); g.bezierCurveTo(70, S0 + o + 3 * Math.sin(t * 2.2), mix(110, 120, p), S0 + o, mix(130, xr - 46, p), mix(S0, y + 60, ss(p)) + o); g.quadraticCurveTo(mix(140, xr - 22, p), y + 14 + o, xr + 3, y + o * .7); g.lineTo(312, y + 30); g.lineTo(312, 340); g.fill(); };
    const wg = g.createLinearGradient(0, y, 0, 340); wg.addColorStop(0, '#e9fff7'); wg.addColorStop(.1, '#7fe3f2'); wg.addColorStop(.45, '#1f8fe0'); wg.addColorStop(1, '#0a3f9c');
    g.save(); g.beginPath(); g.moveTo(0, 340); g.lineTo(0, 0); RID.forEach(v => g.lineTo(v[0], v[1])); g.lineTo(310, 0); g.lineTo(0, 0); g.restore();
    // water lies in front of the slope up to its own height, following the rock
    g.save(); g.beginPath(); g.rect(0, y - 40, 310, 380); g.clip(); body(0, wg); g.globalAlpha = .55; body(13, '#1668c8'); g.globalAlpha = .55; body(30, '#0c4aa8'); g.globalAlpha = 1;
    g.strokeStyle = 'rgba(233,255,247,.6)'; g.lineWidth = 1.6; for (let i = 0; i < 6; i++) { const o = 14 + i * 13; g.beginPath(); g.moveTo(18 + i * 9, S0 + 4 + i * 6); g.bezierCurveTo(90, S0 + 2 + i * 6, mix(118, 128, p), S0 + i * 5, mix(140, xr - 36 + i * 5, p), mix(S0 + 4 + i * 6, y + 58 + o, ss(p))); g.stroke(); } g.restore();
    // foam along its edge, and spray
    if (p > .02) { const n = 26; for (let i = 0; i < n; i++) { const u = i / n, fx = mix(xr - 40 * p, 306, u * u), fy = i < 9 ? y + (9 - i) * 1.5 * p + 3 : y + mix(0, 30, (fx - xr) / (312 - xr + .1)); g.fillStyle = i % 3 ? '#fff' : '#d6fbf4'; g.beginPath(); g.arc(fx, fy + Math.sin(t * 5 + i) * 1.3, mix(3, 7.4 - 3.4 * u, cl(p * 2)) * (.8 + .35 * Math.sin(i * 2.3)), 0, 7); g.fill(); }
      for (const [a, b, c, d] of drops) { const l = (t * (.5 + c * .5) + d) % 1, sx = xr - 34 + a * 60 - l * 26, sy = y + 4 - l * (26 + b * 46) * cl(p * 1.5) + l * l * 34; g.globalAlpha = (1 - l) * cl(p * 4); g.fillStyle = '#fff'; g.beginPath(); g.arc(sx, sy, .7 + c * 1.9, 0, 7); g.fill(); } g.globalAlpha = 1; }
    g.fillStyle = '#fff'; g.strokeStyle = INK; const by = S0 + Math.sin(t * 2.2) * 2 - up * 3; g.fillStyle = INK; g.beginPath(); g.moveTo(80, by - 3); g.lineTo(98, by - 3); g.lineTo(95, by + 3); g.lineTo(84, by + 3); g.fill(); g.fillStyle = '#fff'; g.beginPath(); g.moveTo(88, by - 4); g.lineTo(88, by - 19); g.lineTo(97, by - 5); g.fill();
    // the measure
    g.setLineDash([3, 4]); g.strokeStyle = '#fff'; g.lineWidth = 1.5; g.beginPath(); g.moveTo(96, y); g.lineTo(xr - 4, y); g.stroke(); g.setLineDash([]);
    g.restore();
    txt(`${Math.round(m)} m`, 16, 46, '900 40px Fraunces', '#fff');
    txt('Eiffel Tower, 330 m', 14, 326, '800 12.5px Figtree', '#fff');
  }
