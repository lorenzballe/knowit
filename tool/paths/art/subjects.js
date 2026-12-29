// The subjects' roads: each is made of the subject's own thing and goes up to its own sun.
const INK = '#0D0B12', CREAM = '#FFF3DC';
// Music: the road is a keyboard, and the sun a record.
VIA.music = H => {
  const hy = HY, R = new Road({});
  sky(H, ['#14042E', '#4A0E8F', '#A62BE0', '#FFB4C8'], { hy });
  stars(H, 70, SW, hy * .8, '#FFE9FF', 5, 2.4);
  // the record
  const r = 172, x = CX + 6, y = hy - 26;
  H.fill(H.circle(x, y, r * 2), H.rad(x, y, r * 2, [[0, 'rgba(255,190,214,.75)'], [.5, 'rgba(255,150,220,.42)'], [1, 'rgba(255,150,220,0)']]));
  const d = H.circle(x, y, r); H.fill(d, INK);
  for (let i = 0; i < 17; i++) H.line(H.circle(x, y, r * (.42 + .033 * i)), i % 4 === 3 ? '#000' : 'rgba(255,255,255,.13)', i % 4 === 3 ? 3.2 : 1.1);
  for (const [an, w, al] of [[-128, 15, .5], [-52, 11, .32], [52, 15, .4], [128, 11, .3]]) { const p = new Path2D(); p.moveTo(x, y); p.arc(x, y, r * .985, (an - w) * Math.PI / 180, (an + w) * Math.PI / 180); p.closePath(); H.shade(p, H.rad(x, y, r, [[0, W1(0)], [.38, W1(0)], [.62, W1(al)], [1, W1(al * .7)]]), '#E9C6FF', { mix: .7 }); }
  H.fill(H.circle(x, y, r * .37), '#FF7A3D'); H.shade(H.circle(x, y, r * .37), H.rad(x - 20, y - 26, r * .7, [[0, W1(0)], [.4, W1(.1)], [1, W1(.9)]]), '#C2185B', { mix: .85 });
  H.line(H.circle(x, y, r * .26), 'rgba(255,243,220,.75)', 2); H.fill(H.circle(x, y, 7), '#FFE9D2');
  H.line(H.circle(x, y, r - 1), H.lin(x - r, y - r, x + r * .3, y, [[0, 'rgba(255,240,255,.95)'], [.7, 'rgba(255,240,255,0)'], [1, 'rgba(255,240,255,0)']]), 2.6);
  // far hills, then the ground
  const f1 = hills([hy - 34, hy - 6, hy + 8, hy + 2, hy - 20, hy - 52]); H.fill(f1, H.lin(0, hy - 50, 0, hy + 60, [[0, '#8C22C9'], [1, '#5A128F']])); H.shade(f1, H.lin(0, hy - 54, 0, hy + 10, [[0, W1(.7)], [1, W1(0)]]), '#FF9FD0', { mix: .85 });
  const g = ground(H, ['#3A0B66', '#7A1FB8', '#F08BD8', '#150428'], { hy: hy + 14, ys: [hy + 24, hy + 16, hy + 10, hy + 16, hy + 22] });
  folds(H, g, [[[560, 520, 505, 540, 600], .5], [[760, 700, 640, 650, 690], .6], [[930, 960, 900, 830, 800], .65]], '#1C0536', '#D96BE8');
  // the keyboard
  const b = bed(H, R, { side: '#2A0A1E', depth: 34 });
  H.fill(b, CREAM);
  const cut = R.cuts(.36); const black = [1, 1, 0, 1, 1, 1, 0];
  cut.forEach(([s0, s1], i) => { H.fill(R.band(-1, 1, s0, s1, 3), i % 2 ? '#FFF6E6' : '#FFFDF6'); H.line(R.band(-1, 1, s0, s1, 3), 'rgba(60,20,70,.85)', 1.6); });
  cut.forEach(([s0, s1], i) => { if (!black[i % 7]) return; const m = s1, h = (s1 - s0) * .3; const q = R.band(-1, .22, m - h, m + h, 3); H.move(3, 5, 1, 0, () => H.fill(q, 'rgba(40,8,60,.45)', { blur: 3 })); H.fill(q, INK); const l = R.band(-.96, .1, m - h * .25, m + h * .7, 3); H.fill(l, 'rgba(190,150,255,.28)'); });
  H.shade(b, H.lin(0, hy, 0, SH, [[0, W1(.55)], [.16, W1(.12)], [.5, W1(0)], [1, W1(.45)]]), '#7A1FB8', { mix: .85 });
  H.shade(b, H.rad(x, hy - 20, 330, [[0, W1(.9)], [1, W1(0)]]), '#FFC2DC', { mix: .85 });
};

// Economics: a till receipt that never ends, and a coin for a sun.
VIA.economics = H => {
  const hy = HY, R = new Road({ thin: .4, wide: 122 });
  sky(H, ['#2A0E00', '#A84600', '#FFA200', '#FFF07A'], { hy, dark: '#1E0A00' });
  const r = 158, x = CX, y = hy - 30;
  H.fill(H.circle(x, y, r * 2), H.rad(x, y, r * 2, [[0, 'rgba(255,240,140,.8)'], [.5, 'rgba(255,214,60,.42)'], [1, 'rgba(255,190,30,0)']]));
  const face = H.circle(x, y, r); H.fill(H.circle(x + 9, y + 3, r), '#8F4A00'); H.fill(face, '#FFD12E');
  H.shade(face, H.rad(x - r * .45, y - r * .5, r * 1.9, [[0, W1(0)], [.4, W1(.03)], [.75, W1(.55)], [1, W1(.95)]]), '#E08600', { mix: .85 });
  H.shade(face, H.rad(x - r * .42, y - r * .48, r * .95, [[0, W1(.9)], [1, W1(0)]]), '#FFF6C2', { mix: .85 });
  for (let i = 0; i < 90; i++) { const an = i / 90 * TAU; H.line(`M${x + Math.cos(an) * r * .925} ${y + Math.sin(an) * r * .925}L${x + Math.cos(an) * r * .985} ${y + Math.sin(an) * r * .985}`, '#B86A00', 2.2, { alpha: .75 }); }
  H.line(H.circle(x, y, r * .87), H.lin(x - r, y - r, x + r, y + r, [[0, '#B86A00'], [.5, '#E79A1C'], [1, '#FFF6C2']]), 5);
  // what is struck on it: the euro sign, by its strokes
  H.move(x + 4, y - 14, r / 100, 0, () => { const c = 'M34 -40C20 -56 -8 -58 -26 -34C-40 -14 -40 14 -26 34C-8 58 20 56 34 40'; for (const [dx, dy, col] of [[2.4, 2.6, '#FFF3B0'], [0, 0, '#A85C00']]) H.move(dx, dy, 1, 0, () => { H.line(c, col, 15); H.line('M-52 -11H14M-52 11H8', col, 9); }); });
  H.line(H.circle(x, y, r - 1.5), H.lin(x - r, y - r, x + r * .3, y + r * .3, [[0, 'rgba(255,253,235,1)'], [.65, 'rgba(255,253,235,0)'], [1, 'rgba(255,253,235,0)']]), 3.4);
  const f1 = hills([hy - 30, hy - 2, hy + 10, hy + 4, hy - 24, hy - 50]); H.fill(f1, H.lin(0, hy - 50, 0, hy + 60, [[0, '#0E6B46'], [1, '#06402E']])); H.shade(f1, H.lin(0, hy - 54, 0, hy + 10, [[0, W1(.75)], [1, W1(0)]]), '#C9E24A', { mix: .85 });
  const g = ground(H, ['#04402E', '#0F7A4C', '#E3E545', '#02140F'], { hy: hy + 14, ys: [hy + 24, hy + 16, hy + 10, hy + 16, hy + 22] });
  folds(H, g, [[[660, 610, 590, 632, 700], .5], [[860, 800, 730, 740, 790], .6], [[1040, 1070, 1000, 930, 900], .65]], '#02211A', '#5FC25A');
  const b = bed(H, R, { side: '#A9A08C', depth: 9 }); H.fill(b, '#FFFBF0');
  const cut = R.cuts(.3), rows = [[.7, '4.99'], [.5, '9.99'], [.86, '19.90'], [.62, '2.99'], [.78, '49.00'], [.44, '0.99'], null];
  cut.forEach(([s0, s1], i) => { const row = rows[i % 7], m = (s0 + s1) / 2, h = (s1 - s0) * .17; if (!row) { for (let q = -.82; q < .8; q += .13) H.fill(R.band(q, q + .07, m - h * .4, m + h * .4, 2), 'rgba(24,18,40,.55)'); return; }
    H.fill(R.band(-.82, -.82 + row[0], m - h, m + h, 4), 'rgba(24,18,40,.82)');
    if (i < 46) word(H, R, .8, m, row[1], .27, '#181228', { align: 'right', font: '800' }); else H.fill(R.band(.42, .8, m - h, m + h, 3), 'rgba(24,18,40,.82)'); });
  lit(H, R, b, { far: '#E3A800', sun: '#FFF2A0', near: '#0B3A2A', foot: .3 });
};

// Space: the tracks we left on the Moon, and the Earth coming up.
VIA.space = H => {
  const hy = HY, R = new Road({ thin: .4, wide: 104 });
  const B = H.rect(0, 0, SW, SH); H.fill(B, H.lin(0, 0, 0, hy, [[0, '#02030F'], [.6, '#081049'], [1, '#1D3FD6']]));
  H.fill(B, H.rad(CX, hy, 560, [[0, 'rgba(110,170,255,.85)'], [.35, 'rgba(60,110,255,.42)'], [1, 'rgba(43,92,255,0)']]));
  H.shade(H.rect(0, 0, SW, hy), H.lin(0, 0, 0, hy * .9, [[0, W1(.8)], [1, W1(0)]]), '#02030F', { mix: .55 });
  stars(H, 230, SW, hy * .95, '#EAF1FF', 9, 3.2);
  // the Earth
  const r = 150, x = CX + 8, y = hy - 42, e = H.circle(x, y, r);
  H.fill(H.circle(x, y, r * 1.32), H.rad(x, y, r * 1.32, [[0, 'rgba(130,200,255,.9)'], [.74, 'rgba(130,200,255,.75)'], [1, 'rgba(80,150,255,0)']]));
  H.fill(e, '#1C6BFF'); H.shade(e, H.rad(x - 50, y - 70, r * 1.2, [[0, W1(.8)], [1, W1(0)]]), '#5CC4FF', { mix: .8 });
  H.move(x, y, r / 100, 0, () => { const one = H.circle(0, 0, 100);
    H.fill(EARTH, '#46C46B', { clip: one }); H.shade(EARTH, H.lin(-60, -40, 70, 70, [[0, W1(.05)], [1, W1(.85)]]), '#14794E', { clip: one, mix: .92 }); H.shade(EARTH, H.rad(8, -22, 62, [[0, W1(.95)], [1, W1(0)]]), '#F3D08A', { clip: one, mix: .92 });
    H.shade(H.oval(6, -100, 60, 17), H.lin(0, -100, 0, -84, [[0, W1(1)], [1, W1(.4)]]), '#FFFFFF', { clip: one, mix: .7 });
    for (const [d, w, al] of [['M-98 -30C-74 -44 -58 -26 -34 -34S-6 -58 14 -50', 7, .9], ['M-90 22C-66 8 -50 26 -26 18S14 26 34 16', 8, .85], ['M-60 66C-34 54 -12 70 14 62S52 60 74 50', 9, .9], ['M34 -14C50 -24 66 -12 92 -20', 6, .8], ['M-72 -2C-60 -8 -50 -2 -40 -5', 5, .7]]) H.shade(d, H.lin(-100, 0, 100, 0, [[0, W1(al)], [.5, W1(al * .95)], [1, W1(al * .55)]]), '#FFFFFF', { line: w, clip: one, mix: .6, blur: 1.6 });
  });
  H.shade(e, H.rad(x - r * .45, y - r * .55, r * 1.95, [[0, W1(0)], [.45, W1(.02)], [.72, W1(.6)], [1, W1(1)]]), '#050A3C', { mix: .8 });
  H.line(H.circle(x, y, r - 1), H.lin(x - r, y - r, x + r * .3, y + r * .2, [[0, 'rgba(235,250,255,1)'], [.7, 'rgba(235,250,255,0)'], [1, 'rgba(235,250,255,0)']]), 3);
  // the Moon's ground
  const f1 = hills([hy - 46, hy - 14, hy + 2, hy - 2, hy - 30, hy - 40]); H.fill(f1, H.lin(0, hy - 50, 0, hy + 60, [[0, '#5D78C9'], [1, '#26397F']])); H.shade(f1, H.lin(0, hy - 54, 0, hy + 14, [[0, W1(.9)], [1, W1(0)]]), '#DDE9FF', { mix: .85 });
  const g = ground(H, ['#22336F', '#7E98E0', '#F2F6FF', '#070B24'], { hy: hy + 10, ys: [hy + 20, hy + 10, hy + 6, hy + 10, hy + 20] });
  folds(H, g, [[[640, 600, 584, 626, 690], .45], [[850, 790, 720, 730, 780], .55], [[1040, 1070, 1000, 930, 900], .6]], '#0B1238', '#A9BEF5');
  for (const [cx, cy, rx] of [[120, 610, 58], [664, 588, 40], [250, 566, 24], [700, 760, 92], [96, 850, 84], [560, 556, 18], [640, 1010, 70], [150, 1130, 60]]) { const ry = rx * .3, c = H.oval(cx, cy, rx, ry);
    H.fill(H.oval(cx, cy - ry * .12, rx * 1.12, ry * 1.2), 'rgba(214,226,255,.32)'); H.fill(c, '#1B2A63'); H.shade(c, H.lin(cx, cy - ry, cx, cy + ry, [[0, W1(.95)], [1, W1(0)]]), '#070B24', { mix: .8 }); H.shade(c, H.lin(cx, cy, cx, cy + ry, [[0, W1(0)], [1, W1(.8)]]), '#C9D7FF', { mix: .8 }); }
  // the tracks
  const b = R.band(-1, 1); H.fill(b, 'rgba(8,12,44,.34)'); H.shade(b, H.rad(CX, hy, 330, [[0, W1(.7)], [1, W1(0)]]), '#FFFFFF', { mix: .8 });
  for (const [u0, u1] of [[-1, -.4], [.4, 1]]) { H.fill(R.band(u0, u1), '#C9D6FA'); H.shade(R.band(u0, u1), H.lin(0, hy, 0, SH, [[0, W1(0)], [.4, W1(.2)], [1, W1(.75)]]), '#51689F', { mix: .7 });
    for (const [s0, s1] of R.cuts(.2)) { const n = (u0 + u1) / 2, L = s1 - s0, q = new Path2D(), pts = [[u0 + .05, s0 + L * .1], [n, s0 + L * .5], [u1 - .05, s0 + L * .1], [u1 - .05, s0 + L * .5], [n, s0 + L * .9], [u0 + .05, s0 + L * .5]]; pts.forEach(([u, s], i) => { const [px, py] = R.G(u, s); i ? q.lineTo(px, py) : q.moveTo(px, py); }); q.closePath(); H.fill(q, '#1A2658', { alpha: .92 }); } }
};

// Sport: the track, its lanes, and a tennis ball for a sun.
VIA.sport = H => {
  const hy = HY, R = new Road({ thin: .42, wide: 124 });
  sky(H, ['#04120A', '#14521C', '#63B51A', '#E9FF8A'], { hy, dark: '#030D07' });
  const r = 152, x = CX, y = hy - 34, d = H.circle(x, y, r); halo(H, x, y, r * 2, '#E6FF6A');
  H.fill(d, '#D6F52A'); H.shade(d, H.rad(x - r * .4, y - r * .5, r * 1.9, [[0, W1(0)], [.4, W1(.05)], [.72, W1(.6)], [1, W1(1)]]), '#6FA800', { mix: .92 }); H.shade(d, H.rad(x - r * .42, y - r * .5, r, [[0, W1(.85)], [1, W1(0)]]), '#FBFFD0', { mix: .92 });
  for (const s of [`M${x - r * 1.02} ${y - r * .62}C${x - r * .3} ${y - r * .5} ${x - r * .22} ${y + r * .5} ${x - r * .95} ${y + r * .7}`, `M${x + r * .5} ${y - r * 1.02}C${x + r * .1} ${y - r * .2} ${x + r * .42} ${y + r * .3} ${x + r * 1.05} ${y + r * .1}`]) { H.move(2.5, 4, 1, 0, () => H.line(s, 'rgba(70,110,0,.55)', 13, { clip: d })); H.line(s, '#FFFFF2', 11, { clip: d }); }
  rim(H, x, y, r);
  land(H, { far: ['#1D8A3A', '#0A4A22'], farLit: '#D9FF5C', near: '#0B4A24', mid: '#2A9A32', lit: '#D4FF4A', dark: '#031A0E', fold: '#04260F', foldLit: '#8BE03A' });
  const b = bed(H, R, { side: '#6B160C', depth: 12 }); H.fill(b, '#E4472A'); H.shade(b, H.lin(0, hy, 0, SH, [[0, W1(.5)], [1, W1(.35)]]), '#B42A14', { mix: .92 });
  for (let i = 0; i <= 6; i++) { const u = -1 + i / 3; H.fill(R.band(u - .016 + (i ? 0 : .02), u + .016 - (i === 6 ? .02 : 0)), '#FFF6EA'); }
  const s0 = R.sY(1150); H.fill(R.band(-1, 1, s0, s0 + .022, 3), '#FFF6EA');
  for (let i = 0; i < 6; i++) word(H, R, -1 + (i + .5) / 3, R.sY(1108), String(i + 1), .34, '#FFF6EA', { family: 'Fraunces', font: '700' });
  lit(H, R, b, { far: '#FF9A3C', sun: '#FFE9A0', near: '#3A0A08', foot: .35 });
};

// Nature: a river, from the mountains.
VIA.nature = H => {
  const hy = HY, R = new Road({ thin: .46, wide: 116 });
  sky(H, ['#02140F', '#07503A', '#22B573', '#FFF2A8'], { hy, dark: '#01100C' });
  const r = 118, x = CX + 40, y = hy - 74; halo(H, x, y, 330, '#FFF3B0'); sunDisc(H, x, y, r, ['#FFF7D6', '#FFC861']); 
  // the mountains: a face in the light, a face in the shade
  const peak = (px, py, w, c0, c1, snow) => { const base = hy + 40, d = new Path2D(`M${px - w} ${base}L${px} ${py}L${px + w * 1.05} ${base}Z`), sh = new Path2D(`M${px} ${py}L${px - w * .12} ${py + (base - py) * .3}L${px + w * .1} ${py + (base - py) * .48}L${px - w * .1} ${base}L${px + w * 1.05} ${base}Z`);
    H.fill(d, c0); H.shade(d, H.lin(px, py, px, base, [[0, W1(0)], [1, W1(.8)]]), c1, { mix: .85 }); H.fill(sh, a('#02201A', .5)); H.shade(sh, H.lin(px, py, px + w, base, [[0, W1(.7)], [1, W1(.1)]]), '#03251C', { mix: .85 });
    if (snow) { const t = (base - py) * .26; H.fill(`M${px} ${py}L${px + w * 1.05 * t / (base - py)} ${py + t}L${px + 16} ${py + t * .7}L${px + 2} ${py + t * 1.12}L${px - 16} ${py + t * .74}L${px - w * t / (base - py)} ${py + t}Z`, '#F5FFF6'); H.fill(`M${px} ${py}L${px + w * 1.05 * t / (base - py)} ${py + t}L${px + 16} ${py + t * .7}L${px + 2} ${py + t * 1.12}L${px - 3} ${py + t * .6}Z`, '#9ED9C4'); } };
  peak(96, hy - 190, 210, '#2FC489', '#0B7A54', true); peak(700, hy - 226, 236, '#28B87E', '#0A6D4B', true); peak(262, hy - 96, 150, '#1FA56E', '#08603F'); peak(560, hy - 84, 140, '#1C9C68', '#075639');
  land(H, { far: ['#12805A', '#07432F'], farLit: '#A9F28C', near: '#06452F', mid: '#159A5E', lit: '#C8F77A', dark: '#021A13', fold: '#022A1D', foldLit: '#4FD688' });
  for (const [fx, fy, fh] of [[34, 566, 96], [78, 560, 74], [116, 572, 108], [158, 558, 62], [640, 560, 70], [684, 572, 112], [730, 562, 84], [774, 578, 126], [600, 552, 48], [196, 554, 44]]) fir(H, fx, fy, fh, '#04382A', '#2FBF7C');
  H.fill(R.band(-1.1, 1.1), '#04261C'); H.shade(R.band(-1.12, 1.12), H.lin(0, hy, 0, SH, [[0, W1(.7)], [.4, W1(.2)], [1, W1(0)]]), '#C8F77A', { mix: .85 });
  const b = R.band(-1, 1); H.fill(b, H.lin(0, hy, 0, SH, [[0, '#FFF6C8'], [.12, '#8FE9E0'], [.42, '#22B9CF'], [1, '#0A6E9C']]));
  const rip = (u, s0, l, w, col) => { const p = new Path2D(), N = 16; for (let i = 0; i <= N; i++) { const t = i / N, [px, py] = R.G(u + .05 * Math.sin(t * 5) - w * Math.sin(t * Math.PI), Math.min(R.len, s0 + l * t)); i ? p.lineTo(px, py) : p.moveTo(px, py); } for (let i = N; i >= 0; i--) { const t = i / N, [px, py] = R.G(u + .05 * Math.sin(t * 5) + w * Math.sin(t * Math.PI), Math.min(R.len, s0 + l * t)); p.lineTo(px, py); } p.closePath(); H.fill(p, col); };
  const rr = rng(41); for (let i = 0; i < 150; i++) { const s0 = R.len * Math.pow(rr(), 2.3), k = 1 + s0 * .5; rip(-.92 + 1.84 * rr(), s0, (.12 + .34 * rr()) * k, .012 + .032 * rr(), rr() > .42 ? `rgba(236,255,250,${(.45 + .5 * rr()).toFixed(2)})` : 'rgba(3,74,118,.42)'); }
  H.shade(R.band(-1, -.72), H.lin(0, hy, 0, SH, [[0, W1(.2)], [1, W1(.7)]]), '#054C72', { mix: .85 });
  lit(H, R, b, { sun: '#FFFBE0' });
  for (const [fx, fy, fh] of [[40, 1170, 300], [760, 1010, 210], [-6, 1250, 360], [800, 1240, 330]]) fir(H, fx, fy, fh, '#01140F', '#0B5A3E');
};

// Cinema: a film, and the count before it starts.
VIA.cinema = H => {
  const hy = HY, R = new Road({ thin: .42, wide: 124 });
  sky(H, ['#0B0424', '#2C109A', '#7A3BFF', '#FFC9E6'], { hy, dark: '#070216' });
  stars(H, 60, SW, hy * .7, '#F0E8FF', 15, 2.2);
  const r = 160, x = CX, y = hy - 52, d = H.circle(x, y, r); halo(H, x, y, r * 2.1, '#E7D4FF');
  H.fill(d, '#FFF4DE'); H.fill(`M${x} ${y}L${x} ${y - r}A${r} ${r} 0 0 1 ${x + r * Math.sin(2.2)} ${y - r * Math.cos(2.2)}Z`, '#FF6A4D', { clip: d }); H.shade(d, H.rad(x - r * .4, y - r * .5, r * 1.9, [[0, W1(0)], [.5, W1(.03)], [.8, W1(.4)], [1, W1(.8)]]), '#C04A9A', { mix: .85 });
  H.line(`M${x - r} ${y}H${x + r}M${x} ${y - r}V${y + r}`, '#1A0B33', 3); H.line(H.circle(x, y, r * .84), '#1A0B33', 4.5); H.line(H.circle(x, y, r * .68), '#1A0B33', 4.5);
  H.x.save(); H.x.font = '800 176px Fraunces'; H.x.textAlign = 'center'; H.x.textBaseline = 'middle'; H.x.fillStyle = '#1A0B33'; H.x.fillText('3', x, y + 4); H.x.restore(); rim(H, x, y, r);
  land(H, { far: ['#5A22D6', '#2A0C80'], farLit: '#F2A8FF', near: '#240A78', mid: '#5B28D9', lit: '#E8A6FF', dark: '#0A0328', fold: '#12054A', foldLit: '#9A62FF' });
  const b = bed(H, R, { side: '#05020E', depth: 10 }); H.fill(b, '#160C26'); H.shade(b, H.lin(0, hy, 0, SH, [[0, W1(.5)], [.3, W1(.1)], [1, W1(0)]]), '#8A5CFF', { mix: .85 });
  for (const [s0, s1] of R.cuts(.235)) { const L = s1 - s0; for (const u of [-.88, .88]) H.fill(R.band(u - .055, u + .055, s0 + L * .22, s0 + L * .72, 3), '#FFF4DE'); }
  R.cuts(1.06).forEach(([s0, s1], i) => { const L = s1 - s0, f = R.band(-.7, .7, s0 + L * .05, s0 + L * .95, 24), m = (s0 + s1) / 2; // a frame: a day going by, one frame at a time
    const [, y0] = R.G(0, s1), [, y1] = R.G(0, s0); H.fill(f, H.lin(0, y0, 0, y1, [[0, '#FF5C8A'], [.55, '#FF9A5C'], [1, '#FFD98A']]));
    R.lay(H, -.36 + (i % 6) * .145, m, () => { H.fill(H.circle(0, -.12 + Math.abs((i % 6) - 2.5) * .06, .19), '#FFF8E6', { clip: null }); });
    H.fill(R.band(-.7, .7, s0 + L * .05, s0 + L * .3, 24), '#5A1A8C'); H.shade(R.band(-.7, .7, s0 + L * .05, s0 + L * .3, 24), H.lin(0, y0, 0, y1, [[0, W1(0)], [1, W1(.8)]]), '#1F0A50', { mix: .8 }); });
  lit(H, R, b, { far: '#A87BFF', sun: '#FFE0F2', near: '#0A0328', foot: .4 });
};

// History: a Roman road, and the sun through an aqueduct.
VIA.history = H => {
  const hy = HY, R = new Road({ thin: .42, wide: 120 });
  sky(H, ['#1C0803', '#8A2F06', '#FF8A12', '#FFE9A0'], { hy, dark: '#150502' });
  const r = 176, x = CX, y = hy - 66; halo(H, x, y, r * 2, '#FFE08A'); sunDisc(H, x, y, r, ['#FFF3C9', '#FFB52E'], { halo: '#FFE08A' });
  // two storeys of arches, against the light
  const stone = H.lin(0, hy - 150, 0, hy + 30, [[0, '#7A2E08'], [1, '#3A1205']]);
  const tier = (top, foot, n, pier, arch) => { const w = SW / n, p = new Path2D(); p.rect(-20, top, SW + 40, foot - top); for (let i = 0; i < n; i++) { const cx = (i + .5) * w, hw = w / 2 - pier / 2, a0 = top + arch + hw; p.moveTo(cx - hw, foot + 2); p.lineTo(cx - hw, a0); p.arc(cx, a0, hw, Math.PI, 0); p.lineTo(cx + hw, foot + 2); p.closePath(); }
    H.fill(p, stone, { rule: 'evenodd' }); H.shade(p, H.rad(x, y, 330, [[0, W1(.55)], [1, W1(0)]]), '#E0681A', { mix: .85, rule: 'evenodd' });
    for (let i = 0; i < n; i++) { const cx = (i + .5) * w, hw = w / 2 - pier / 2, a0 = top + arch + hw, s = cx < x ? 1 : -1; H.line(`M${cx - s * hw} ${foot}V${a0}A${hw} ${hw} 0 0 ${s > 0 ? 1 : 0} ${cx} ${a0 - hw}`, 'rgba(255,214,130,.8)', 2.6, { alpha: Math.max(0, 1 - Math.abs(cx - x) / 420) }); }
    H.fill(H.rect(-20, top - 7, SW + 40, 9), '#5A1E06'); H.line(`M0 ${top - 7}H${SW}`, H.lin(0, 0, SW, 0, [[0, 'rgba(255,214,130,0)'], [.5, 'rgba(255,226,150,.95)'], [1, 'rgba(255,214,130,0)']]), 2.4); };
  tier(hy - 136, hy - 74, 11, 17, 9); tier(hy - 68, hy + 40, 6, 30, 12);
  land(H, { far: ['#8A3A0C', '#4A1A06'], farLit: '#FFC45A', near: '#5A1F08', mid: '#B4551A', lit: '#FFD27A', dark: '#1C0803', fold: '#2E0D04', foldLit: '#E88A34', ys: [-14, 6, 16, 14, 4, -16] });
  const b = bed(H, R, { side: '#3A1408', depth: 13 }); H.fill(b, '#4A1C0A');
  const rr = rng(23), tone = ['#FFE7B8', '#F6D094', '#FFF0CE', '#EBBE7C', '#FADCA6'];
  R.cuts(.5).forEach(([s0, s1], i) => { const L = s1 - s0, m = .02, u = [-1, -.4 + (rr() - .5) * .3, .3 + (rr() - .5) * .34, 1], sk = u.map(() => (rr() - .5) * L * .3);
    for (let j = 0; j < 3; j++) { const q = new Path2D(), pts = [[u[j] + m * 1.6, s0 + L * .06 + sk[j]], [(u[j] + u[j + 1]) / 2, s0 + L * .02 + (sk[j] + sk[j + 1]) / 2 + (rr() - .5) * L * .1], [u[j + 1] - m * 1.6, s0 + L * .06 + sk[j + 1]], [u[j + 1] - m * 1.6, s1 - L * .04 + sk[j + 1] * .6], [u[j] + m * 1.6, s1 - L * .04 + sk[j] * .6]].map(([a, s]) => R.G(a, Math.max(0, Math.min(R.len, s)))); pts.forEach(([px, py], k) => { const [nx, ny] = pts[(k + 1) % pts.length], [bx, by] = pts[(k + pts.length - 1) % pts.length], t = .16; const ax = px + (bx - px) * t, ay = py + (by - py) * t; k ? q.lineTo(ax, ay) : q.moveTo(ax, ay); q.quadraticCurveTo(px, py, px + (nx - px) * t, py + (ny - py) * t); }); q.closePath();
      H.fill(q, tone[(i * 3 + j * 2 + (rr() * 3 | 0)) % 5]); if (i < 26) { const [cx, cy] = R.G((u[j] + u[j + 1]) / 2, (s0 + s1) / 2), rad = Math.abs(pts[2][0] - pts[0][0]) * .75; H.shade(q, H.rad(cx - rad * .3, cy - rad * .3, rad * 1.2, [[0, W1(0)], [.5, W1(.1)], [1, W1(.7)]]), '#B4662A', { mix: .92 }); } } });
  for (const u of [-.52, .52]) H.shade(R.band(u - .05, u + .05), H.lin(0, hy, 0, SH, [[0, W1(.3)], [1, W1(.62)]]), '#7A3412', { mix: .92 });
  lit(H, R, b, { far: '#FF9A2E', sun: '#FFF0B4', near: '#2A0C04', foot: .35 });
};

// Food: a tablecloth, and half an orange coming up.
VIA.food = H => {
  const hy = HY, R = new Road({ thin: .44, wide: 130 });
  sky(H, ['#22040A', '#8C1420', '#FF5A1F', '#FFD27A'], { hy, dark: '#1A0207' });
  const r = 172, x = CX, y = hy + 6; halo(H, x, y - 20, r * 2.1, '#FFCF6A');
  H.fill(H.circle(x, y, r), '#FF8A14'); H.shade(H.circle(x, y, r), H.rad(x - r * .3, y - r * .7, r * 1.5, [[0, W1(0)], [.5, W1(.1)], [1, W1(1)]]), '#E04A00', { mix: .85 });
  H.fill(H.circle(x, y, r * .925), '#FFF1D2');
  for (let i = 0; i < 12; i++) { const a0 = i / 12 * TAU + .045, a1 = (i + 1) / 12 * TAU - .045, R0 = r * .1, R1 = r * .865, c = (a0 + a1) / 2, P = (an, q) => [x + Math.cos(an) * q, y + Math.sin(an) * q], q = new Path2D();
    const [ax, ay] = P(c, R0), [bx, by] = P(a0 + .02, R1 - 16), [b2x, b2y] = P(a0 + .1, R1), [cx, cy] = P(a1 - .1, R1), [c2x, c2y] = P(a1 - .02, R1 - 16), [e1x, e1y] = P(a0, R1), [e2x, e2y] = P(a1, R1);
    q.moveTo(ax, ay); q.lineTo(bx, by); q.quadraticCurveTo(e1x, e1y, b2x, b2y); q.arc(x, y, R1, a0 + .1, a1 - .1); q.quadraticCurveTo(e2x, e2y, c2x, c2y); q.closePath();
    H.fill(q, '#FF9A1F'); H.shade(q, H.rad(x, y, R1, [[0, W1(.85)], [.45, W1(.2)], [.8, W1(.1)], [1, W1(.6)]]), '#FF6A00', { mix: .9 }); H.shade(q, H.rad(x - r * .35, y - r * .6, r * .8, [[0, W1(.8)], [1, W1(0)]]), '#FFD98A', { mix: .9 }); }
  H.line(H.circle(x, y, r - 1.5), H.lin(x - r, y - r, x + r * .4, y, [[0, 'rgba(255,248,220,.95)'], [.7, 'rgba(255,248,220,0)'], [1, 'rgba(255,248,220,0)']]), 3);
  land(H, { far: ['#8E1B2A', '#4C0A18'], farLit: '#FFA04A', near: '#5A0C1C', mid: '#A82230', lit: '#FFA85C', dark: '#1E040C', fold: '#2C0610', foldLit: '#E0503A' });
  const b = bed(H, R, { side: '#B8987C', depth: 7 }); H.fill(b, '#FFF8EA');
  const n = 8; for (let i = 0; i < n; i += 2) H.fill(R.band(-1 + 2 * i / n, -1 + 2 * (i + 1) / n), 'rgba(226,34,44,.62)');
  R.cuts(.25).forEach(([s0, s1], i) => { if (i % 2) H.fill(R.band(-1, 1, s0, s1, 4), 'rgba(226,34,44,.62)'); });
  H.shade(b, H.lin(0, hy, 0, SH, [[0, W1(.3)], [.5, W1(0)], [1, W1(.3)]]), '#A01224', { mix: .9 });
  for (const u of [-.985, .985]) H.fill(R.band(u - .015, u + .015), '#C4151F');
  lit(H, R, b, { sun: '#FFE4A8', near: '#2A0410', foot: .3 });
};

// Philosophy: out of the cave, up the steps, to the light.
VIA.philosophy = H => {
  const hy = HY, R = new Road({ thin: .42, wide: 122 });
  const B = H.rect(0, 0, SW, SH); H.fill(B, H.lin(0, 0, 0, hy, [[0, '#1E34D0'], [.55, '#4C6FFF'], [1, '#B9C6FF']]));
  const r = 122, x = CX, y = hy - 52; halo(H, x, y, 330, '#FFE9B8', .9); H.shade(B, H.rad(x, y, 330, [[0, W1(.8)], [1, W1(0)]]), '#FFD98E', { mix: .92 }); sunDisc(H, x, y, r, ['#FFFBEA', '#FFC24A'], { halo: '#FFE9B8' }); rim(H, x, y, r, 2.4);
  land(H, { far: ['#8FA2FF', '#4A5FE0'], farLit: '#FFFFFF', near: '#1B2680', mid: '#5A70F0', lit: '#F3F5FF', dark: '#05071F', fold: '#0E1450', foldLit: '#9DB0FF', ys: [-40, -18, 4, 8, -10, -34] });
  // the steps: the face of each in shade, its top in the light
  const b = bed(H, R, { side: '#141C5C', depth: 22 }); H.fill(b, '#EEF1FF');
  R.cuts(.42).forEach(([s0, s1], i) => { const L = s1 - s0; H.fill(R.band(-1, 1, s0, s1, 5), '#FBFAF2'); H.shade(R.band(-1, 1, s0, s1, 5), H.lin(0, R.G(0, s1)[1], 0, R.G(0, s0)[1], [[0, W1(.0)], [1, W1(.5)]]), '#A9B6F5', { mix: .92 }); H.fill(R.band(-1, 1, s0, s0 + L * .3, 5), '#3546C4'); H.shade(R.band(-1, 1, s0, s0 + L * .3, 5), H.lin(0, R.G(0, s0 + L * .3)[1], 0, R.G(0, s0)[1], [[0, W1(0)], [1, W1(.9)]]), '#121A66', { mix: .9 }); H.line(R.band(-1, 1, s0 + L * .3, s0 + L * .3 + .0004, 3), 'rgba(255,255,255,.85)', 1.2); });
  lit(H, R, b, { sun: '#FFFFFF', near: '#05071F', foot: .55 });
  // one who has got out
  H.move(486, hy + 36, .078, 0, () => { H.move(-FIG.man.w / 2, 0, 1, 0, () => {}); });
  // the cave, all round
  const cave = 'M-10 -10H810V1310H770C742 1240 760 1180 730 1120C700 1062 742 1000 726 930C712 868 748 800 730 730C714 664 740 600 716 540C694 486 690 430 646 384C606 342 566 316 512 300C470 288 440 262 392 270C340 278 300 280 250 306C196 334 150 360 122 420C96 474 100 520 82 580C62 648 88 700 70 770C50 846 88 900 66 976C46 1048 80 1100 58 1170C44 1220 40 1270 24 1310H-10Z';
  H.fill(cave, 'rgba(5,7,31,.55)', { blur: 26 }); H.fill(cave, H.lin(0, 0, 0, SH, [[0, '#070A26'], [1, '#03040F']])); H.shade(cave, H.rad(x, y + 40, 470, [[0, W1(1)], [.62, W1(.75)], [1, W1(0)]]), '#3E53D8', { mix: .92 });
  H.line(cave, H.rad(x, y, 420, [[0, 'rgba(235,240,255,1)'], [.7, 'rgba(180,195,255,.75)'], [1, 'rgba(120,140,255,0)']]), 3.4, { clip: cave });
  for (const d of ['M250 306C230 250 190 220 120 190', 'M512 300C540 240 600 210 690 190', 'M82 580C50 560 20 556 -10 560', 'M730 730C760 716 790 720 810 724', 'M392 270C400 220 380 170 400 110']) H.shade(d, H.rad(x, y, 460, [[0, W1(.9)], [1, W1(0)]]), '#5A6EF0', { line: 34, clip: cave, mix: .92, blur: 10 });
};

// Technology: a circuit, and a sun made of pixels.
VIA.technology = H => {
  const hy = HY, R = new Road({ thin: .42, wide: 118 });
  sky(H, ['#010A1C', '#03356E', '#0A8CFF', '#C4F4FF'], { hy, dark: '#010714' });
  const x = CX, y = hy - 30, c = 23, r = 166; halo(H, x, y, r * 2, '#BDF2FF');
  const rr = rng(77), row = ['#FFFFFF', '#F2FCFF', '#D6F6FF', '#B4EEFF', '#8CE3FF', '#5FD3FF', '#36BEFF'];
  const px1 = new Path2D(); for (let i = -9; i <= 9; i++) for (let j = -11; j <= 4; j++) { const px = x + i * c, py = y + j * c, dd = Math.hypot(i * c, j * c), fly = dd > r; if (fly && (j > -5 || dd > r + 62 || rr() > .34 - (dd - r) / 320)) continue; const sz = fly ? c * (.3 + .36 * rr()) : c - 3.2, k = Math.max(0, Math.min(6, Math.round((j + 8) / 2 + (rr() - .5))));
    const sq = H.rect(px - sz / 2, py - sz / 2, sz, sz, 2); H.fill(sq, row[k], { alpha: fly ? .9 : 1 }); if (!fly) px1.addPath(sq); }
  H.shade(px1, H.rad(x - r * .5, y - r * .5, r * 1.9, [[0, W1(0)], [.45, W1(0)], [.75, W1(.3)], [1, W1(.8)]]), '#0A6BE0', { mix: .9 });
  land(H, { far: ['#0B5FC0', '#052C66'], farLit: '#9BEBFF', near: '#042A63', mid: '#0A66C4', lit: '#9FEFFF', dark: '#010C20', fold: '#021636', foldLit: '#2FA6FF' });
  const b = bed(H, R, { side: '#010A18', depth: 13 }); H.fill(b, '#03234E'); H.shade(b, H.lin(0, hy, 0, SH, [[0, W1(.5)], [.4, W1(0)], [1, W1(.5)]]), '#010E24', { mix: .9 });
  // the traces: some stop at a pad, some turn into the next lane
  const wire = (u, w, col, s0 = 0, s1 = R.len) => H.fill(R.band(u - w, u + w, s0, s1), col), L = R.len;
  const pad = (u, s, q, col) => R.lay(H, u, s, () => { H.fill(H.circle(0, 0, q), col); H.fill(H.circle(0, 0, q * .45), '#03234E'); });
  const jog = (u0, u1, w, col, s0, s1) => { const p = new Path2D(), N = 40, U = t => u0 + (u1 - u0) * Math.max(0, Math.min(1, (t - .35) / .3)); for (let i = 0; i <= N; i++) { const t = i / N, [px, py] = R.G(U(t) - w, s0 + (s1 - s0) * t); i ? p.lineTo(px, py) : p.moveTo(px, py); } for (let i = N; i >= 0; i--) { const t = i / N, [px, py] = R.G(U(t) + w, s0 + (s1 - s0) * t); p.lineTo(px, py); } p.closePath(); H.fill(p, col); };
  const C1 = '#7DEBFF', C2 = '#FFC46B', C3 = '#36A8FF';
  wire(-.86, .028, C3); wire(.86, .028, C3); wire(0, .045, C1);
  let s = 0; const lanes = [-.66, -.46, -.24, .24, .46, .66]; const q = rng(12);
  for (const u of lanes) { let s0 = -.1 * q(); while (s0 < L) { const len = (.5 + q() * .9) * (1 + s0 * .55), s1 = Math.min(L, s0 + len), col = [C1, C3, C1, C2][q() * 4 | 0], v = lanes[Math.max(0, Math.min(5, lanes.indexOf(u) + (q() > .5 ? 1 : -1)))], to = Math.sign(v) === Math.sign(u) && q() > .4 ? u + (v - u) * .5 : u;
    jog(u, to, .022, col, Math.max(0, s0), s1); if (s0 > 0) pad(u, s0, .062, col); pad(to, s1 - .002, .062, col); s0 = s1 + .1 * (1 + s1 * .5); } }
  R.cuts(2.6).forEach(([s0, s1], i) => { const m = s0 + (s1 - s0) * .5, L2 = s1 - s0; if (i > 6) return; const u = i % 2 ? .18 : -.18, k = R.band(u - .27, u + .27, m, m + L2 * .21, 8); H.move(3, 5, 1, 0, () => H.fill(k, 'rgba(0,4,14,.7)', { blur: 4 })); for (let j = 0; j < 5; j++) H.fill(R.band(u - .34, u + .34, m + L2 * (.018 + j * .04), m + L2 * (.032 + j * .04), 3), '#CFF6FF'); H.fill(k, '#0A1220'); H.shade(k, H.lin(0, R.G(0, m + L2 * .21)[1], 0, R.G(0, m)[1], [[0, W1(.55)], [1, W1(0)]]), '#3B6FA8', { mix: .9 }); });
  lit(H, R, b, { far: '#2FA6FF', sun: '#D8F8FF', near: '#010A1C', foot: .4 });
};

// Maths: a measuring tape across squared paper, to a protractor.
VIA.maths = H => {
  const hy = HY, R = new Road({ thin: .42, wide: 116 });
  sky(H, ['#021712', '#05523C', '#12B07C', '#E2FFC9'], { hy, dark: '#010F0B' });
  const r = 196, x = CX, y = hy + 10; halo(H, x, y - 20, r * 1.9, '#DFFFC2');
  const d = H.circle(x, y, r); H.fill(d, '#FFF6DC'); H.shade(d, H.rad(x - r * .4, y - r * .7, r * 1.7, [[0, W1(0)], [.5, W1(.05)], [1, W1(.8)]]), '#F2B33C', { mix: .9 });
  const P = (an, q) => [x + Math.cos(an) * q, y + Math.sin(an) * q], D = Math.PI / 180;
  for (let i = 0; i <= 180; i += 2.5) { const t = i % 45 === 0 ? 34 : i % 10 === 0 ? 25 : i % 5 === 0 ? 17 : 10, [ax, ay] = P(Math.PI + i * D, r - 7), [bx, by] = P(Math.PI + i * D, r - 7 - t); H.line(`M${ax} ${ay}L${bx} ${by}`, '#0A3B2D', i % 45 === 0 ? 3.6 : i % 10 === 0 ? 2.6 : 1.5); }
  for (let i = 30; i < 180; i += 30) H.line(`M${P(Math.PI + i * D, 26).join(' ')}L${P(Math.PI + i * D, r * .58).join(' ')}`, 'rgba(10,59,45,.55)', 1.8);
  for (const [i, t] of [[30, '30'], [60, '60'], [90, '90'], [120, '120'], [150, '150']]) { const [px, py] = P(Math.PI + i * D, r * .7); H.x.save(); H.x.translate(px, py); H.x.rotate((i - 90) * D); H.x.font = '700 23px Figtree'; H.x.textAlign = 'center'; H.x.textBaseline = 'middle'; H.x.fillStyle = '#0A3B2D'; H.x.fillText(t, 0, 0); H.x.restore(); }
  H.line(H.circle(x, y, r * .58), '#0A3B2D', 2.2); H.fill(H.circle(x, y, 26), '#FF5B3A'); rim(H, x, y, r);
  const g = land(H, { far: ['#0F8A62', '#064A36'], farLit: '#D3FF9A', near: '#06503A', mid: '#12A273', lit: '#D9FF9E', dark: '#021A14', fold: '#022B20', foldLit: '#46D79C' });
  // squared paper, seen as the ground is
  const q = 58; H.x.save(); H.x.clip(g); H.x.strokeStyle = '#BFFFE0'; for (let i = -60; i <= 60; i++) { const X = i * q, [ax, ay] = R.see(X, .9), [bx, by] = R.see(X, 14); H.x.globalAlpha = i % 5 ? .13 : .3; H.x.lineWidth = i % 5 ? 1 : 1.6; H.x.beginPath(); H.x.moveTo(ax, ay); H.x.lineTo(bx, by); H.x.stroke(); }
  for (let i = 0; i < 130; i++) { const Z = .9 + i * q / DEPTH * TILT; if (Z > 13) break; const yy = R.see(0, Z)[1]; H.x.globalAlpha = (i % 5 ? .13 : .3) * Math.min(1, 3 / Z); H.x.lineWidth = i % 5 ? 1 : 1.6; H.x.beginPath(); H.x.moveTo(0, yy); H.x.lineTo(SW, yy); H.x.stroke(); } H.x.restore();
  const b = bed(H, R, { side: '#8A5A00', depth: 11 }); H.fill(b, '#FFD21F'); H.shade(b, H.lin(0, hy, 0, SH, [[0, W1(.5)], [.4, W1(0)], [1, W1(.45)]]), '#F29A00', { mix: .92 });
  R.cuts(.62).forEach(([s0, s1], i) => { const Lh = s1 - s0; for (let j = 0; j < 10; j++) { const s = s0 + Lh * j / 10, len = j === 0 ? 1.28 : j === 5 ? .62 : .36; if (i > 22 && j % 5) continue; H.fill(R.band(-1, -1 + len, s, s + Lh * (j === 0 ? .055 : .04), 3), '#14110A'); if (j) H.fill(R.band(1 - len * .55, 1, s, s + Lh * .04, 3), '#14110A'); }
    if (i < 24) word(H, R, .36, s0 + Lh * .46, String(i + 1), .74, (i + 1) % 10 === 0 ? '#D8260F' : '#14110A', { family: 'Fraunces', font: '700' }); });
  lit(H, R, b, { far: '#FFE98A', sun: '#FFFBD0', near: '#3A2400', foot: .3 });
};

// Language: a strip of letters from everywhere, and something being said.
VIA.language = H => {
  const hy = HY, R = new Road({ thin: .42, wide: 122 });
  sky(H, ['#011519', '#03505A', '#08C2C4', '#FFE9C4'], { hy, dark: '#010E11' });
  const r = 122, x = CX + 14, y = hy - 146; halo(H, x, y + 30, 350, '#FFEFCF');
  const bub = new Path2D(`M${x - r * .8} ${y + r * .56}C${x - r * .82} ${y + r * .86} ${x - r * .98} ${y + r * 1.04} ${x - r * 1.2} ${y + r * 1.12}C${x - r * .86} ${y + r * 1.2} ${x - r * .44} ${y + r * 1.1} ${x - r * .2} ${y + r * .94}Z`), disc = H.circle(x, y, r), all = new Path2D(); all.addPath(disc); all.addPath(bub);
  H.move(8, 10, 1, 0, () => H.fill(all, 'rgba(2,60,66,.4)', { blur: 16 })); H.fill(all, '#FFF7E6'); H.shade(all, H.rad(x - r * .4, y - r * .5, r * 2.1, [[0, W1(0)], [.45, W1(.03)], [.8, W1(.5)], [1, W1(.95)]]), '#FF9C6B', { mix: .9 }); rim(H, x, y, r);
  for (const dx of [-46, 0, 46]) { H.fill(H.circle(x + dx, y + 2, 14.5), '#063A40'); }
  land(H, { far: ['#0A98A0', '#045058'], farLit: '#FFF0C8', near: '#04525A', mid: '#0CA7AC', lit: '#E8FFE4', dark: '#011A1E', fold: '#022C31', foldLit: '#48DCD8' });
  const b = bed(H, R, { side: '#B9A88C', depth: 8 }); H.fill(b, '#FFFAEF');
  const T = ['A', 'あ', 'Ω', 'ж', 'ñ', '字', 'ب', 'ß', 'ก', 'क', 'é', '한', 'Æ', 'ל', 'ç', 'И', '?', 'ə', 'の', 'Þ', '語', 'ü', 'Σ', '&'], col = ['#063A40', '#FF5B3A', '#063A40', '#06979C', '#063A40', '#063A40', '#FF5B3A', '#063A40'];
  R.cuts(.98).forEach(([s0, s1], i) => { if (i < 24) word(H, R, 0, (s0 + s1) / 2, T[i % T.length], 1.18, col[i % 8], { family: 'Fraunces, "WenQuanYi Zen Hei", "Noto Sans", FreeSerif, serif', font: '700' }); H.fill(R.band(-.94, .94, s1 - (s1 - s0) * .012, s1, 3), 'rgba(6,58,64,.28)'); });
  for (const u of [-.93, .93]) H.fill(R.band(u - .007, u + .007), 'rgba(6,58,64,.28)');
  lit(H, R, b, { far: '#5FD8D2', sun: '#FFF0CC', near: '#022C31', foot: .3 });
};

// Thinking: a chessboard that goes on, and the piece that never moves straight.
VIA.thinking = H => {
  const hy = HY, R = new Road({ thin: .42, wide: 126 });
  sky(H, ['#0B0A10', '#3A3440', '#A39A92', '#FFF6E0'], { hy, dark: '#070609' });
  const r = 178, x = CX, y = hy - 52; halo(H, x, y, r * 1.9, '#FFF3D8'); sunDisc(H, x, y, r, ['#FFFBEF', '#E8C98A'], { halo: '#FFF6E0' }); rim(H, x, y, r);
  const kh = 262, k = kh / 1000; H.move(x - FIG.knight.w * k / 2 + 6, hy + 14 - kh, k, 0, () => { H.fill(FIG.knight.d, H.lin(0, 0, FIG.knight.w, 1000, [[0, '#2A2530'], [1, '#0C0A10']])); H.shade(FIG.knight.d, H.rad(520, 260, 620, [[0, W1(.55)], [1, W1(0)]]), '#8C7F96', { mix: .92 }); H.line('M300 30C470 60 610 210 590 430C578 560 540 640 520 720', 'rgba(255,246,224,.9)', 11, { clip: FIG.knight.d }); H.fill(H.circle(196, 238, 17), '#FFF6E0'); });
  land(H, { far: ['#6E655F', '#322D33'], farLit: '#FFF3D4', near: '#2B262E', mid: '#7A706A', lit: '#FFF4DA', dark: '#0A090D', fold: '#141118', foldLit: '#B8ABA0' });
  const b = bed(H, R, { side: '#1C1712', depth: 20 }); H.fill(b, '#FFF8E8');
  R.cuts(.5).forEach(([s0, s1], i) => { for (let j = 0; j < 4; j++) if ((i + j) % 2) H.fill(R.band(-1 + j * .5, -.5 + j * .5, s0, s1, 6), '#17131C'); });
  H.shade(b, H.lin(0, hy, 0, SH, [[0, W1(.4)], [.3, W1(0)], [1, W1(.3)]]), '#8C7A66', { mix: .9 });
  lit(H, R, b, { sun: '#FFF3CF', near: '#0A090D', foot: .3 });
};

// Psychology: from the tangle in a head, a clear line.
VIA.psychology = H => {
  const hy = HY, R = new Road({ thin: .46, wide: 108 });
  sky(H, ['#0E0428', '#3F1690', '#A050FF', '#FFC7B8'], { hy, dark: '#090219' });
  const x = CX, hh = 356, k = hh / 1000, hx = x - FIG.head.w * k * .5 + 2, top = hy + 24 - hh, sx = x + 24, sy = top + 118;
  halo(H, sx, sy + 60, 400, '#FFC9B4');
  H.move(hx, top, k, 0, () => { const d = FIG.head.d; H.move(26, 22, 1, 0, () => H.fill(d, 'rgba(40,6,90,.4)', { blur: 40 })); H.fill(d, H.lin(0, 0, 900, 1000, [[0, '#2B0E6B'], [1, '#12042F']])); H.shade(d, H.rad(520, 330, 560, [[0, W1(.75)], [1, W1(0)]]), '#8A3BFF', { mix: .92 });
    H.line('M640 40C760 120 760 230 760 290C776 330 800 360 806 382C800 400 784 404 782 414C786 436 792 446 782 458C790 480 780 500 772 512C760 540 720 540 690 548', H.lin(560, 0, 800, 560, [[0, 'rgba(255,221,206,.25)'], [.4, 'rgba(255,232,214,1)'], [1, 'rgba(255,232,214,.2)']]), 9, { clip: d }); });
  // the tangle: one line that crosses itself many times, and leaves
  const rr = rng(8), pts = []; let an = .6, rad = 58; for (let i = 0; i < 64; i++) { an += 1.05 + rr() * 1.5; rad = 26 + rr() * 58; pts.push([sx - 14 + Math.cos(an) * rad * 1.08, sy + 2 + Math.sin(an) * rad * .92]); }
  const cr = P => { let d = `M${P[0]}`; for (let i = 0; i < P.length - 1; i++) { const a = P[Math.max(0, i - 1)], b = P[i], c = P[i + 1], e = P[Math.min(P.length - 1, i + 2)]; d += `C${b[0] + (c[0] - a[0]) / 6} ${b[1] + (c[1] - a[1]) / 6} ${c[0] - (e[0] - b[0]) / 6} ${c[1] - (e[1] - b[1]) / 6} ${c[0]} ${c[1]}`; } return d; };
  const cols = ['#FF7A5C', '#FFE6C9', '#C99BFF', '#FFB13D', '#FF4F8B']; cols.forEach((c, i) => { const part = pts.slice(i * 12, i * 12 + 16); H.move(2, 3, 1, 0, () => H.line(cr(part), 'rgba(12,2,40,.55)', 5.5)); H.line(cr(part), c, 5); });
  land(H, { far: ['#6A2AD8', '#320F80'], farLit: '#FFB9C6', near: '#2C0E78', mid: '#6E30DE', lit: '#F0B0FF', dark: '#0C0326', fold: '#160648', foldLit: '#A56BFF', ys: [-24, 4, 18, 20, 2, -30] });
  // and the threads, side by side
  H.move(8, 14, 1, 0, () => H.fill(R.band(-1, 1), 'rgba(8,0,30,.45)', { blur: 12 }));
  cols.forEach((c, i) => { const u = -.8 + i * .4; H.fill(R.band(u - .165, u + .165), '#12042F'); H.fill(R.band(u - .15, u + .15), c); H.shade(R.band(u - .02, u + .15), H.lin(0, hy, 0, SH, [[0, W1(.2)], [1, W1(.62)]]), '#3A0F6B', { mix: .92 }); H.shade(R.band(u - .15, u - .05), H.lin(0, hy, 0, SH, [[0, W1(.2)], [1, W1(.6)]]), '#FFFFFF', { mix: .92 });
    let s = 0; for (const [s0, s1] of R.cuts(.22, 60)) { const p = new Path2D(), L = s1 - s0, [ax, ay] = R.G(u - .15, s0), [bx, by] = R.G(u + .15, s0 + L * .8); p.moveTo(ax, ay); p.lineTo(bx, by); H.line(p, 'rgba(30,6,70,.32)', Math.max(.6, 2.6 / (1 + s0))); } });
  lit(H, R, R.band(-1, 1), { sun: '#FFE3D2', near: '#0C0326', foot: .4 });
};

// Art: one long stroke, under a sky that turns.
VIA.art = H => {
  const hy = HY, R = new Road({ thin: .42, wide: 118 });
  sky(H, ['#1F0216', '#7C0450', '#F01792', '#FFB08A'], { hy, dark: '#170010' });
  const x = CX, y = hy - 58, r = 118, g = rng(5); halo(H, x, y, 330, '#FFD9A0');
  // the strokes of the sky go round the sun, and past it
  const dash = (px, py, an, l, w, col, al) => { const c = Math.cos(an), s = Math.sin(an), bend = l * .16; H.line(`M${px - c * l / 2} ${py - s * l / 2}Q${px - s * bend} ${py + c * bend} ${px + c * l / 2} ${py + s * l / 2}`, col, w, { alpha: al, clip: H.rect(0, 0, SW, hy + 30) }); };
  const ringC = [['#FFF3B8', '#FFD34A', '#FFB01F'], ['#FFD34A', '#FF9A3C', '#FFF3B8'], ['#FF8A5C', '#FF5FA8', '#FFD9A0'], ['#FF5FA8', '#E31C8E', '#FFB9A0'], ['#E31C8E', '#B00B6E', '#FF7DB8'], ['#C2107C', '#8C0858', '#FF5FA8']];
  for (let q = r + 16, k = 0; q < 470; q += 17, k++) { const n = Math.round(q * TAU / 46), off = g() * TAU, set = ringC[Math.min(5, Math.floor(k / 3))]; for (let i = 0; i < n; i++) { const an = off + i / n * TAU + (g() - .5) * .05, px = x + Math.cos(an) * q, py = y + Math.sin(an) * q * .97, fade = Math.max(0, Math.min(1, (py - 96) / 190)) * (1 - Math.max(0, q - 300) / 240); if (fade <= 0 || g() < .08) continue; dash(px, py, an + Math.PI / 2 + .1, 26 + g() * 18, 5 + g() * 5, set[g() * 3 | 0], fade * (.6 + .4 * g())); } }
  const sun = H.circle(x, y, r); H.fill(sun, '#FFC81E'); for (let q = r - 5; q > 4; q -= 11) { const n = Math.max(4, Math.round(q * TAU / 40)), off = g() * TAU; for (let i = 0; i < n; i++) { const an = off + i / n * TAU; const c = Math.cos(an), s = Math.sin(an); dash(x + c * q, y + s * q, an + Math.PI / 2 + .1, 30, 8 + g() * 3, ['#FFE98A', '#FFD34A', '#FFF6C8', '#FFB01F'][g() * 4 | 0], .95); } }
  H.shade(sun, H.rad(x - 40, y - 46, r * 1.8, [[0, W1(0)], [.5, W1(.02)], [.85, W1(.45)], [1, W1(.8)]]), '#F27A1F', { mix: .9 });
  // paper: each sheet throws its shadow on the one behind
  const sheet = (ys, col, hi, low = .6) => { const f = hills(ys.map(v => v + hy)); H.move(0, -7, 1, 0, () => H.fill(f, 'rgba(60,0,40,.5)', { blur: 12 })); H.fill(f, col); H.shade(f, H.lin(0, hy + Math.min(...ys), 0, hy + Math.max(...ys) + 210, [[0, W1(0)], [1, W1(low)]]), '#2A0420', { mix: .9 }); H.line(f, hi, 2.4, { alpha: .85, clip: f }); return f; };
  sheet([-50, -12, 6, 0, -30, -62], '#2B4BFF', '#AFC0FF', .5);
  // a cypress, as he saw them
  H.move(92, hy + 60, 1, 0, () => { const c = 'M0 20C-44 8 -52 -34 -40 -72C-52 -92 -40 -126 -30 -146C-36 -176 -20 -206 -10 -232C-10 -256 0 -276 8 -296C10 -270 22 -250 18 -226C34 -204 34 -178 30 -152C46 -128 44 -100 36 -76C52 -40 40 6 0 20Z'; H.move(5, 4, 1, 0, () => H.fill(c, 'rgba(30,0,40,.45)', { blur: 7 })); H.fill(c, '#0E3B4C'); const q = rng(9); for (let i = 0; i < 46; i++) { const yy = 6 - q() * 280, wd = 34 * (1 - Math.pow((-yy + 6) / 300, 2)); const xx = (q() - .5) * 2 * wd * .8; H.line(`M${xx} ${yy}q${-6 + q() * 12} -16 ${-4 + q() * 8} -34`, ['#12B5A6', '#0A8F8C', '#06222E', '#1FD0B4'][q() * 4 | 0], 5 + q() * 3, { clip: c, alpha: .9 }); } });
  sheet([26, 14, 8, 14, 22], '#FF6A4D', '#FFD9B8', .35); sheet([140, 92, 70, 116, 182], '#D30F78', '#FF9AC8', .55); sheet([340, 286, 212, 222, 270], '#7A0650', '#E0408F'); sheet([524, 552, 486, 412, 384], '#420330', '#A3085F');
  // the stroke
  const wob = (u0, u1) => { const p = new Path2D(), N = 520, A = []; for (let i = 0; i <= N; i++) A.push(R.len * Math.pow(i / N, 2.4)); A.forEach((s, i) => { const [px, py] = R.G(u0 + (g() - .5) * .035, s); i ? p.lineTo(px, py) : p.moveTo(px, py); }); A.reverse().forEach(s => { const [px, py] = R.G(u1 + (g() - .5) * .035, s); p.lineTo(px, py); }); p.closePath(); return p; };
  H.move(10, 16, 1, 0, () => H.fill(R.band(-1.02, 1.02), 'rgba(40,0,28,.5)', { blur: 13 })); const b = wob(-.98, .98); H.fill(b, '#FFF4E2');
  const tone = ['#FFFFFF', '#FFE7CF', '#FFD3BE', '#FFB9B5', '#FF8FB0', '#FFFFFF', '#FFF9EE']; for (let i = 0; i < 130; i++) { const u = -0.96 + 1.92 * g(), wd = .006 + .02 * g() * g(), s0 = R.len * Math.pow(g(), 2.2) * .9, l = (.5 + 1.7 * g()) * (1 + s0 * .6); H.fill(R.band(u - wd, u + wd, g() > .4 ? s0 : 0, Math.min(R.len, s0 + l), 60), tone[g() * tone.length | 0], { alpha: .85 }); }
  for (let i = 0; i < 26; i++) { const u = (g() > .5 ? 1 : -1) * (.8 + .22 * g()), wd = .006 + .012 * g(), s0 = R.len * Math.pow(g(), 2) * .8, l = (.3 + .7 * g()) * (1 + s0 * .5); H.fill(R.band(u - wd, u + wd, s0, s0 + l, 30), '#E4107F', { alpha: .5 }); }
  lit(H, R, b, { far: '#FFB9C4', sun: '#FFEFC4', near: '#3E0329', foot: .28 });
};

// Pop culture: the red carpet, and a mirror ball.
VIA.pop_culture = H => {
  const hy = HY, R = new Road({ thin: .42, wide: 118 });
  sky(H, ['#1A0212', '#7A0A3C', '#FF2F6E', '#FFD6C2'], { hy, dark: '#12010C' });
  const r = 146, x = CX, y = hy - 74;
  // beams, from the ball outwards
  for (const [an, w, c, al] of [[-164, 7, '#FFE3A8', .5], [-140, 5, '#FF9BD0', .5], [-118, 8, '#FFE3A8', .42], [-96, 4, '#FFFFFF', .4], [-76, 6, '#FF9BD0', .42], [-52, 8, '#FFE3A8', .5], [-30, 5, '#FFFFFF', .4], [-13, 6, '#FF9BD0', .5]]) { const p = new Path2D(), D = Math.PI / 180; p.moveTo(x, y); p.lineTo(x + Math.cos((an - w) * D) * 900, y + Math.sin((an - w) * D) * 900); p.lineTo(x + Math.cos((an + w) * D) * 900, y + Math.sin((an + w) * D) * 900); p.closePath(); H.shade(p, H.rad(x, y, 560, [[0, W1(al)], [.35, W1(al * .6)], [1, W1(0)]]), c, { mix: .8, clip: H.rect(0, 0, SW, hy + 20) }); }
  halo(H, x, y, 300, '#FFE6D2');
  H.line(`M${x} ${y - r}V-10`, 'rgba(255,214,194,.5)', 2.4); H.fill(H.rect(x - 15, y - r - 15, 30, 20, 4), '#FFD6C2'); H.shade(H.rect(x - 15, y - r - 15, 30, 20, 4), H.lin(x - 15, 0, x + 15, 0, [[0, W1(0)], [1, W1(1)]]), '#8A1240', { mix: .9 });
  const ball = H.circle(x, y, r); H.fill(ball, '#5A0A38'); const rr = rng(19), lat = 13, D = Math.PI;
  for (let i = 0; i < lat; i++) { const a0 = -D / 2 + D * i / lat, a1 = -D / 2 + D * (i + 1) / lat, y0 = Math.sin(a0), y1 = Math.sin(a1), c0 = Math.cos(a0), c1 = Math.cos(a1), n = Math.max(5, Math.round(26 * Math.cos((a0 + a1) / 2)));
    for (let j = 0; j < n; j++) { const b0 = -D / 2 + D * j / n, b1 = -D / 2 + D * (j + 1) / n, s0 = Math.sin(b0), s1 = Math.sin(b1), q = new Path2D(), m = .06, X = (s, c) => x + s * c * r, Y = v => y + v * r; q.moveTo(X(s0 + (s1 - s0) * m, c0), Y(y0 + (y1 - y0) * m)); q.lineTo(X(s1 - (s1 - s0) * m, c0), Y(y0 + (y1 - y0) * m)); q.lineTo(X(s1 - (s1 - s0) * m, c1), Y(y1 - (y1 - y0) * m)); q.lineTo(X(s0 + (s1 - s0) * m, c1), Y(y1 - (y1 - y0) * m)); q.closePath();
      const nx = (s0 + s1) / 2 * (c0 + c1) / 2, ny = (y0 + y1) / 2, li = Math.max(0, .55 - nx * .62 - ny * .68) , v = li * .8 + rr() * .5; const pal = v > 1.02 ? '#FFFFFF' : v > .84 ? '#FFE9DC' : v > .66 ? '#FFB8C8' : v > .48 ? '#FF6F9F' : v > .3 ? '#D42A6B' : '#8E1450'; H.fill(q, pal); } }
  H.shade(ball, H.rad(x - r * .4, y - r * .5, r * 1.95, [[0, W1(0)], [.5, W1(0)], [.8, W1(.4)], [1, W1(.85)]]), '#4A0630', { mix: .9 }); rim(H, x, y, r);
  for (const [px, py, s] of [[x - 62, y - 74, 26], [x + 34, y - 104, 15]]) H.fill(`M${px} ${py - s}Q${px + s * .12} ${py - s * .12} ${px + s} ${py}Q${px + s * .12} ${py + s * .12} ${px} ${py + s}Q${px - s * .12} ${py + s * .12} ${px - s} ${py}Q${px - s * .12} ${py - s * .12} ${px} ${py - s}Z`, '#FFFFFF');
  const g = land(H, { far: ['#8E1048', '#4A0628'], farLit: '#FFB3A8', near: '#52062E', mid: '#B0164F', lit: '#FFA59A', dark: '#1A0210', fold: '#280318', foldLit: '#F04A7A' });
  // the light it throws about
  const q0 = rng(61); for (let i = 0; i < 46; i++) { const Z = 1 + 7 * Math.pow(q0(), 1.6), X = (q0() - .5) * 1500 * Math.pow(Z, .5), [px, py] = R.see(X, Z), s = 34 / Z; if (px < 0 || px > SW) continue; H.fill(H.oval(px, py, s, s * .42), ['#FFE3A8', '#FF9BD0', '#FFFFFF'][i % 3], { alpha: .3 + .3 * q0(), clip: g }); }
  const b = bed(H, R, { side: '#4A0214', depth: 8 }); H.fill(b, '#E0112B'); H.shade(b, H.lin(0, hy, 0, SH, [[0, W1(.4)], [.3, W1(.05)], [1, W1(.6)]]), '#8A0420', { mix: .92 });
  for (const u of [-.9, .9]) H.fill(R.band(u - .03, u + .03), '#FFC94A'); for (const u of [-.8, .8]) H.fill(R.band(u - .008, u + .008), '#FFC94A');
  H.shade(R.band(-.3, .2), H.lin(0, hy, 0, SH, [[0, W1(.2)], [1, W1(.4)]]), '#FF5A5A', { mix: .92 });
  // the posts and their ropes
  const post = (u, s) => { const [px, py] = R.G(u, s), t = (py - hy) / DEPTH, h = 128 * t; return [px, py, h, t]; }, seq = [.12, .48, .9, 1.42];
  // on the right and near the foot alone: elsewhere the stops have their names
  for (const u of [1.24]) { const P = seq.map(s => post(u, s)).reverse(); P.forEach(([px, py, h, t], i) => { if (i) { const [ax, ay, ah] = P[i - 1]; H.line(`M${ax} ${ay - ah * .82}Q${(ax + px) / 2} ${(ay - ah * .82 + py - h * .82) / 2 + h * .42} ${px} ${py - h * .82}`, '#7A0A2A', 11 * t); H.line(`M${ax} ${ay - ah * .84}Q${(ax + px) / 2} ${(ay - ah * .84 + py - h * .84) / 2 + h * .42} ${px} ${py - h * .84}`, '#E8476A', 4 * t); }
      H.fill(H.oval(px + 5 * t, py + 3 * t, 26 * t, 8 * t), 'rgba(26,2,16,.5)'); H.fill(H.oval(px, py, 20 * t, 6.5 * t), '#C98A1E'); H.fill(H.rect(px - 4.5 * t, py - h, 9 * t, h), H.lin(px - 4.5 * t, 0, px + 4.5 * t, 0, [[0, '#FFF0B8'], [.5, '#FFC94A'], [1, '#9A5A0A']])); H.fill(H.circle(px, py - h, 10 * t), H.rad(px - 3 * t, py - h - 3 * t, 13 * t, [[0, '#FFF6D0'], [.6, '#FFC94A'], [1, '#9A5A0A']])); }); }
  lit(H, R, b, { sun: '#FFB9A0', near: '#1A0210', foot: .4 });
};

// Weird facts: an octopus, and the arm it holds out.
VIA.weird_facts = H => {
  const hy = HY, R = new Road({ thin: .34, wide: 112 });
  sky(H, ['#160320', '#5A0A78', '#E23BFF', '#FFD0E4'], { hy, dark: '#0F0217' });
  stars(H, 90, SW, hy * .8, '#FFEAFF', 33, 2.6);
  const x = CX, y = hy - 8; halo(H, x, y - 90, 380, '#FFC9F0');
  // its head, out of the water
  const head = `M${x - 168} ${y + 40}C${x - 150} ${y - 6} ${x - 128} ${y - 30} ${x - 142} ${y - 82}C${x - 162} ${y - 158} ${x - 96} ${y - 246} ${x + 8} ${y - 250}C${x + 112} ${y - 252} ${x + 176} ${y - 168} ${x + 150} ${y - 84}C${x + 136} ${y - 32} ${x + 158} ${y - 8} ${x + 176} ${y + 40}Z`;
  H.move(8, 10, 1, 0, () => H.fill(head, 'rgba(60,4,80,.45)', { blur: 18 })); H.fill(head, H.lin(0, y - 250, 0, y + 40, [[0, '#FF7A5C'], [.55, '#E8305F'], [1, '#8E1260']]));
  H.shade(head, H.rad(x - 50, y - 180, 330, [[0, W1(0)], [.4, W1(.05)], [.75, W1(.6)], [1, W1(1)]]), '#7A0C5A', { mix: .9 }); H.shade(head, H.rad(x - 52, y - 188, 130, [[0, W1(.9)], [1, W1(0)]]), '#FFC2A0', { mix: .9 });
  const rr = rng(44); for (let i = 0; i < 26; i++) { const an = rr() * TAU, q = Math.sqrt(rr()) * 118, px = x + 4 + Math.cos(an) * q, py = y - 150 + Math.sin(an) * q * .84; if (py > y - 92) continue; H.fill(H.oval(px, py, 5 + rr() * 9, 4 + rr() * 7), '#B01A5C', { alpha: .4, clip: head }); }
  for (const s of [-1, 1]) { const ex = x + 4 + s * 82, ey = y - 66; H.fill(H.oval(ex, ey - 8, 45, 36), '#C2205E'); H.shade(H.oval(ex, ey - 8, 45, 36), H.lin(ex, ey - 44, ex, ey + 28, [[0, W1(.8)], [1, W1(0)]]), '#FF9A84', { mix: .9 }); H.fill(H.oval(ex, ey, 35, 25), '#FFF3DC'); H.shade(H.oval(ex, ey, 35, 25), H.lin(ex, ey - 26, ex, ey + 8, [[0, W1(.9)], [1, W1(0)]]), '#E9A24A', { mix: .9 }); H.fill(H.rect(ex - 23, ey - 6, 46, 13, 6.5), '#170320'); H.fill(H.circle(ex - 13, ey - 9, 4.5), '#FFFFFF'); }
  // the sea
  const f1 = hills([hy + 10, hy + 4, hy + 8, hy + 4, hy + 10]); H.fill(f1, H.lin(0, hy, 0, SH, [[0, '#F06BE8'], [.1, '#A026C8'], [.42, '#4A0C78'], [1, '#12021E']])); H.shade(f1, H.rad(x, hy, 420, [[0, W1(.9)], [1, W1(0)]]), '#FFC6EE', { mix: .88 });
  const w = rng(73); for (let i = 0; i < 90; i++) { const Z = 1 + 12 * Math.pow(w(), 1.5), [px, py] = R.see((w() - .5) * 900 * Z, Z), l = (60 + 120 * w()) / Math.sqrt(Z) , hgt = 5.4 / Math.pow(Z, .8); H.fill(`M${px - l} ${py}Q${px} ${py - hgt * 2} ${px + l} ${py}Q${px} ${py + hgt * .4} ${px - l} ${py}Z`, w() > .45 ? '#F9A6F2' : '#2A0548', { alpha: .16 + .3 * w() }); }
  for (const [d, wd] of [[`M${x - 150} ${y + 40}C${x - 220} ${y + 6} ${x - 262} ${y - 40} ${x - 250} ${y - 96}C${x - 242} ${y - 132} ${x - 200} ${y - 126} ${x - 206} ${y - 96}`, 25], [`M${x + 160} ${y + 40}C${x + 236} ${y + 14} ${x + 290} ${y - 22} ${x + 292} ${y - 74}C${x + 294} ${y - 112} ${x + 252} ${y - 116} ${x + 250} ${y - 86}`, 23]]) { const cl = H.rect(0, 0, SW, hy + 14); H.line(d, '#D42A60', wd, { clip: cl }); H.shade(d, H.lin(0, y - 120, 0, y + 30, [[0, W1(.1)], [1, W1(.95)]]), '#7A0C5A', { line: wd, clip: cl, mix: .9 }); H.move(-4, -4, 1, 0, () => H.shade(d, H.lin(0, y - 130, 0, y + 10, [[0, W1(.8)], [1, W1(0)]]), '#FFB49A', { line: wd * .4, clip: cl, mix: .9 })); }
  // the arm: its smooth side, and the row of cups along it
  const b = bed(H, R, { side: '#6B0A4C', depth: 34 }); H.fill(b, H.lin(0, hy, 0, SH, [[0, '#FFB9A6'], [.3, '#FF7A62'], [1, '#E8305F']])); H.shade(R.band(-1, -.3), H.lin(0, hy, 0, SH, [[0, W1(.3)], [1, W1(.5)]]), '#FFD0B4', { mix: .92 }); H.shade(R.band(.45, 1), H.lin(0, hy, 0, SH, [[0, W1(.35)], [1, W1(.8)]]), '#9A1258', { mix: .92 });
  R.cuts(.66).forEach(([s0, s1], i) => { for (const [u, ds, q] of [[-.36, .25, .3], [.4, .75, .3]]) { const s = s0 + (s1 - s0) * ds; if (s > R.len * .97) continue; R.lay(H, u, s, () => { H.fill(H.circle(.03, -.05, q * 1.12), 'rgba(120,10,70,.5)'); H.fill(H.circle(0, 0, q), '#FFE9DC'); H.shade(H.circle(0, 0, q), H.rad(-q * .3, q * .3, q * 1.7, [[0, W1(0)], [.5, W1(.1)], [1, W1(.9)]]), '#FF8FA8', { mix: .9 }); H.fill(H.circle(0, 0, q * .5), '#B41C5C'); H.shade(H.circle(0, 0, q * .5), H.lin(0, q * .5, 0, -q * .5, [[0, W1(.9)], [1, W1(0)]]), '#4A0636', { mix: .9 }); }); } });
  lit(H, R, b, { sun: '#FFE0EC', near: '#1E0330', foot: .45 });
};

// The human body: a hand against the light, and what runs in it.
VIA.human_body = H => {
  const hy = HY, R = new Road({ thin: .44, wide: 116 });
  sky(H, ['#1C0210', '#7E0A30', '#FF2F5C', '#FFD0B0'], { hy, dark: '#14010B' });
  const r = 158, x = CX, y = hy - 92; halo(H, x, y, 390, '#FFD9BC'); sunDisc(H, x, y, r, ['#FFF6E4', '#FF9E6A'], { halo: '#FFE0C4' }); rim(H, x, y, r);
  // a hand held up to the light, which comes through it red
  const d = FIG.hand.d; H.move(x + 6, hy + 40, .33, 0, () => { H.fill(d, H.lin(0, -1000, 0, 0, [[0, '#C4122F'], [.45, '#8E0A2C'], [1, '#4A0620']])); H.shade(d, H.rad(0, -330, 640, [[0, W1(1)], [.42, W1(.75)], [.8, W1(.1)], [1, W1(0)]]), '#5A0522', { mix: .9 });
    H.x.save(); H.x.clip(H.p(d)); H.x.restore(); H.line(d, '#FF4A3C', 34, { clip: d, alpha: .85, blur: 9 }); H.line(d, '#FFB08A', 11, { clip: d, alpha: .95, blur: 2 });
    for (const v of ['M-40 -40C-70 -170 -20 -270 -70 -420C-90 -500 -110 -560 -120 -640', 'M-46 -230C20 -300 40 -380 34 -520', 'M-60 -330C-140 -380 -190 -400 -250 -470', 'M20 -330C90 -390 120 -450 140 -560']) H.shade(v, H.lin(0, -640, 0, 0, [[0, W1(.1)], [.5, W1(.5)], [1, W1(.2)]]), '#E0324A', { line: 13, clip: d, mix: .85, blur: 2 }); });
  land(H, { far: ['#8E1034', '#4C061E'], farLit: '#FFB29A', near: '#56061F', mid: '#B4143C', lit: '#FFA08A', dark: '#1C020E', fold: '#2C0414', foldLit: '#F0485E', ys: [-30, -2, 12, 14, -10, -42] });
  const b = bed(H, R, { side: '#5A0418', depth: 14 }); H.fill(b, '#D80F2E'); H.shade(R.band(-1, -.55), H.lin(0, hy, 0, SH, [[0, W1(.4)], [1, W1(.85)]]), '#8E0420', { mix: .92 }); H.shade(R.band(.55, 1), H.lin(0, hy, 0, SH, [[0, W1(.4)], [1, W1(.85)]]), '#8E0420', { mix: .92 }); H.shade(R.band(-.4, .4), H.lin(0, hy, 0, SH, [[0, W1(.3)], [1, W1(.55)]]), '#FF4A4A', { mix: .92 });
  // the cells
  const rr = rng(17), cells = []; R.cuts(.36).forEach(([s0, s1], i) => { const n = i % 2 ? 2 : 3; for (let j = 0; j < n; j++) cells.push([(n === 3 ? [-.62, .02, .64][j] : [-.3, .34][j]) + (rr() - .5) * .16, s0 + (s1 - s0) * rr(), .19 + rr() * .05, rr() * 60 - 30]); });
  cells.reverse().forEach(([u, s, q, t], i) => { if (s > R.len * .98 || i % 7 === 3) return; R.lay(H, u, s, () => { H.move(.03, -.07, 1, t, () => H.fill(H.oval(0, 0, q * 1.05, q * .95), 'rgba(90,2,22,.6)')); H.move(0, 0, 1, t, () => { const o = H.oval(0, 0, q, q * .88); H.fill(o, '#FF6A5C'); H.shade(o, H.rad(-q * .4, q * .5, q * 1.9, [[0, W1(0)], [.4, W1(.05)], [1, W1(1)]]), '#C40F30', { mix: .92 }); H.fill(H.oval(0, 0, q * .46, q * .38), '#C9142F'); H.shade(H.oval(0, 0, q * .46, q * .38), H.lin(0, q * .4, 0, -q * .4, [[0, W1(.9)], [1, W1(0)]]), '#8E0420', { mix: .92 }); }); }); });
  lit(H, R, b, { sun: '#FFD9C4', near: '#1C020E', foot: .4 });
};

// Medicine: a strip of pills, and a tablet for a sun.
VIA.medicine = H => {
  const hy = HY, R = new Road({ thin: .42, wide: 118 });
  sky(H, ['#1A0406', '#86100E', '#FF3B2A', '#FFDCC2'], { hy, dark: '#130204' });
  const r = 146, x = CX, y = hy - 44; halo(H, x, y, 360, '#FFE6D2'); const d = H.circle(x, y, r);
  H.fill(H.circle(x + 10, y + 5, r), '#C9A79A'); H.fill(d, '#FFF9F0'); H.shade(d, H.rad(x - r * .4, y - r * .5, r * 1.95, [[0, W1(0)], [.45, W1(.02)], [.78, W1(.4)], [1, W1(.85)]]), '#E89A86', { mix: .92 }); H.line(H.circle(x, y, r * .86), H.lin(x - r, y - r, x + r, y + r, [[0, 'rgba(190,110,95,.65)'], [.5, 'rgba(190,110,95,.15)'], [1, 'rgba(255,255,255,1)']]), 4.5);
  H.move(x, y - 12, 1, -34, () => { H.line(`M${-r * .7} 0H${r * .7}`, '#E3A08E', 10); H.line(`M${-r * .7} 4H${r * .7}`, '#FFFFFF', 4); }); rim(H, x, y, r);
  land(H, { far: ['#9E1A18', '#560C10'], farLit: '#FFC2A0', near: '#5E0C10', mid: '#C4241E', lit: '#FFB79C', dark: '#1C0406', fold: '#2E060A', foldLit: '#F5604A' });
  const b = bed(H, R, { side: '#6E7480', depth: 10 }); H.fill(b, H.lin(0, hy, 0, SH, [[0, '#F6F1EE'], [.4, '#D5DAE2'], [1, '#A9B2C0']]));
  // foil: a fine cross-hatch, and a tear line at every pair
  const cut = R.cuts(.62); cut.forEach(([s0, s1], i) => { if (i < 30) for (let j = 0; j < 9; j++) { const L = s1 - s0, p = new Path2D(), [ax, ay] = R.G(-1, s0 + L * j / 9), [bx, by] = R.G(1, s0 + L * (j + 5) / 9), [cx, cy] = R.G(-1, s0 + L * (j + 5) / 9), [ex, ey] = R.G(1, s0 + L * j / 9); p.moveTo(ax, ay); p.lineTo(bx, by); p.moveTo(cx, cy); p.lineTo(ex, ey); H.line(p, i % 1 ? '#fff' : 'rgba(90,100,122,.2)', .9, { clip: b }); } });
  H.shade(R.band(-1, -.1), H.lin(0, hy, 0, SH, [[0, W1(.2)], [1, W1(.6)]]), '#FFFFFF', { mix: .92 });
  cut.forEach(([s0, s1], i) => { const L = s1 - s0, m = (s0 + s1) / 2; H.fill(R.band(-1, 1, s1 - L * .012, s1 + L * .012, 3), 'rgba(70,80,102,.38)'); for (const [u, rot] of [[-.48, 0], [.48, 0]]) R.lay(H, u, m, () => { const w = .33, hh = .185, cap = H.rect(-w, -hh, 2 * w, 2 * hh, hh), half = H.rect(-w - .01, -hh - .01, w + .01, 2 * hh + .02);
    H.fill(H.rect(-w - .055, -hh - .055, 2 * w + .11, 2 * hh + .11, hh + .055), 'rgba(70,80,102,.4)'); H.fill(H.rect(-w - .04, -hh - .02, 2 * w + .08, 2 * hh + .08, hh + .04), 'rgba(255,255,255,.75)'); H.fill(cap, '#FFFDF8'); H.fill(cap, '#F0261C', { clip: half }); H.shade(cap, H.lin(0, hh, 0, -hh, [[0, W1(0)], [.45, W1(.06)], [1, W1(.8)]]), '#7A0A12', { mix: .92 }); H.fill(H.rect(-w + .09, .045, 2 * w - .2, .055, .027), 'rgba(255,255,255,.85)'); }); });
  lit(H, R, b, { far: '#FFC9B0', sun: '#FFF0E0', near: '#1C0406', foot: .35 });
};

// Science: white light meets a prism, and the road is what comes out.
VIA.science = H => {
  const hy = HY, R = new Road({ thin: .44, wide: 118 });
  sky(H, ['#010F10', '#034A42', '#06B888', '#D8FFE2'], { hy, dark: '#010A0B' });
  stars(H, 80, SW, hy * .7, '#E4FFF4', 27, 2.2);
  const x = CX, base = hy + 30, w = 176, top = hy - 262; halo(H, x, hy - 70, 340, '#D8FFE8');
  // the ray that comes in
  const ray = `M-20 ${hy - 330}L${x - 62} ${hy - 104}L${x - 58} ${hy - 112}L-20 ${hy - 352}Z`; H.fill(ray, 'rgba(255,255,255,.55)', { blur: 9 }); H.fill(ray, '#FFFFFF');
  const tri = `M${x} ${top}L${x + w} ${base}H${x - w}Z`, side = `M${x} ${top}L${x + w} ${base}L${x + w * 1.34} ${base - 22}L${x + 40} ${top + 12}Z`;
  H.fill(side, '#0A7F68'); H.shade(side, H.lin(x, top, x + w, base, [[0, W1(.7)], [1, W1(.05)]]), '#C8FFE9', { mix: .9 });
  H.fill(tri, H.lin(x - w, top, x + w, base, [[0, '#D9FFF0'], [.5, '#5FE0BC'], [1, '#0F9A7C']])); H.shade(tri, H.lin(x - w * .6, 0, x + w, 0, [[0, W1(0)], [1, W1(.75)]]), '#056150', { mix: .9 }); H.shade(tri, H.lin(x - w, 0, x + 10, 0, [[0, W1(.95)], [1, W1(0)]]), '#FFFFFF', { mix: .9 });
  const SP = ['#FF3B4A', '#FF8A1F', '#FFD91F', '#3EDB6B', '#1FB8FF', '#4C5BFF', '#B04CFF'];
  // inside, it opens
  SP.forEach((c, i) => { const n = SP.length, y0 = hy - 108, a0 = x - 60, q = `M${a0} ${y0}L${x - 46 + 92 * i / n} ${base + 6}L${x - 46 + 92 * (i + 1) / n} ${base + 6}Z`; H.fill(q, c, { clip: tri, alpha: .8 }); });
  H.line(`M${x - w + 3} ${base}L${x} ${top + 3}`, 'rgba(255,255,255,.95)', 4); H.line(`M${x} ${top + 3}L${x + w - 3} ${base}`, 'rgba(255,255,255,.7)', 2.4);
  land(H, { far: ['#0A9A78', '#04503F'], farLit: '#E2FFD4', near: '#04493D', mid: '#0BA07F', lit: '#D6FFD6', dark: '#011512', fold: '#02241E', foldLit: '#3FDDA8', ys: [-26, -2, 12, 14, -6, -34] });
  const b = bed(H, R, { side: '#02110E', depth: 10 }); const n = SP.length; SP.forEach((c, i) => H.fill(R.band(-1 + 2 * i / n, -1 + 2 * (i + 1) / n + .012), c)); halo(H, x, hy + 40, 210, '#FFFFFF', .5);
  H.shade(R.band(-1, -.8), H.lin(0, hy, 0, SH, [[0, W1(.3)], [1, W1(.5)]]), '#FFFFFF', { mix: .92 }); H.shade(b, H.lin(0, hy, 0, SH, [[0, W1(0)], [.5, W1(.05)], [1, W1(.4)]]), '#062B4A', { mix: .92 });
  lit(H, R, b, { sun: '#FFFFFF', near: '#011512', foot: .3 });
};

// Life: one day after another, and what time it is.
VIA.life = H => {
  const hy = HY, R = new Road({ thin: .42, wide: 122 });
  sky(H, ['#1E0A10', '#8A3A34', '#FF9468', '#FFE9C8'], { hy, dark: '#17070B' });
  const r = 152, x = CX, y = hy - 60; halo(H, x, y, 370, '#FFE6C4'); const d = H.circle(x, y, r); H.fill(d, '#FFF9EC'); H.shade(d, H.rad(x - r * .4, y - r * .5, r * 1.95, [[0, W1(0)], [.5, W1(.03)], [.8, W1(.45)], [1, W1(.9)]]), '#FFA46A', { mix: .92 });
  for (let i = 0; i < 60; i++) { const an = i / 60 * TAU, big = i % 5 === 0, a0 = r * .92, a1 = r * (big ? .79 : .87); H.line(`M${x + Math.cos(an) * a0} ${y + Math.sin(an) * a0}L${x + Math.cos(an) * a1} ${y + Math.sin(an) * a1}`, '#5A1E22', big ? 6 : 2, { alpha: big ? 1 : .6 }); }
  H.line(`M${x} ${y}L${x - 54} ${y - 38}`, '#3A1018', 12); H.line(`M${x} ${y}L${x + 42} ${y - 88}`, '#3A1018', 8); H.fill(H.circle(x, y, 13), '#FF5B3A'); rim(H, x, y, r);
  land(H, { far: ['#C25A48', '#7A2C2E'], farLit: '#FFE2B0', near: '#6E2830', mid: '#D06A50', lit: '#FFE0B4', dark: '#210A12', fold: '#371018', foldLit: '#F59A74' });
  const b = bed(H, R, { side: '#B08E7C', depth: 12 }); H.fill(b, '#7A3A34'); let day = 1;
  R.cuts(.56).forEach(([s0, s1], i) => { const L = s1 - s0; for (let j = 0; j < 3; j++) { const u0 = -1 + 2 * j / 3 + .025, u1 = -1 + 2 * (j + 1) / 3 - .025, m = (s0 + s1) / 2, c = (u0 + u1) / 2, on = day === 8, q = R.band(u0, u1, s0 + L * .04, s1 - L * .04, 6); H.fill(q, on ? '#FF4A2E' : day % 7 === 0 ? '#FFD9B4' : '#FFF9EE'); H.fill(R.band(u0, u1, s1 - L * .2, s1 - L * .04, 6), on ? '#C92A16' : '#FF8A66'); if (i < 13) word(H, R, c, s0 + L * .43, String((day - 1) % 31 + 1), .4, on ? '#FFF9EE' : '#3A1018', { family: 'Fraunces', font: '700' }); day++; } });
  lit(H, R, b, { far: '#FFC9A0', sun: '#FFF3D4', near: '#210A12', foot: .3 });
};
