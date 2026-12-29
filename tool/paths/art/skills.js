// The skills' roads.
// ---- the skills
const spline = P => { let d = `M${P[0]}`; for (let i = 0; i < P.length - 1; i++) { const a = P[Math.max(0, i - 1)], b = P[i], c = P[i + 1], e = P[Math.min(P.length - 1, i + 2)]; d += `C${b[0] + (c[0] - a[0]) / 6} ${b[1] + (c[1] - a[1]) / 6} ${c[0] - (e[0] - b[0]) / 6} ${c[1] - (e[1] - b[1]) / 6} ${c[0]} ${c[1]}`; } return d; };
// one side of a jigsaw's piece from (0,0) to (1,0), its knob to the left or the right
const KNOB = [[0, 0], [.34, .02], [.4, .06], [.36, .15], [.42, .24], [.58, .24], [.64, .15], [.6, .06], [.66, .02], [1, 0]];

// Critical thinking: an argument taken apart, and the piece that is missing.
VIA['skill.critical'] = H => {
  const hy = HY, R = new Road({ thin: .42, wide: 124 });
  sky(H, ['#1E0702', '#8E2A06', '#FF7A1F', '#FFE3AE'], { hy, dark: '#160401' });
  const r = 160, x = CX, y = hy - 52, q = r * .52; halo(H, x, y, 370, '#FFE0A8');
  const side = (ax, ay, bx, by, s) => KNOB.slice(1).map(([t, n]) => [ax + (bx - ax) * t - (by - ay) * n * s, ay + (by - ay) * t + (bx - ax) * n * s]);
  const sg = (i, j, v) => ((i * 7 + j * 13 + (v ? 5 : 0)) % 2 ? 1 : -1);
  const piece = (i, j, m = 0) => { const x0 = x + (i - 2) * q, y0 = y + (j - 2) * q; let P = [[x0, y0]]; P = P.concat(side(x0, y0, x0 + q, y0, sg(i, j, 0)), side(x0 + q, y0, x0 + q, y0 + q, sg(i + 1, j, 1)), side(x0 + q, y0 + q, x0, y0 + q, -sg(i, j + 1, 0)), side(x0, y0 + q, x0, y0, -sg(i, j, 1))); return new Path2D(spline(P) + 'Z'); };
  const d = H.circle(x, y, r); H.fill(d, '#FFF6E0'); H.shade(d, H.rad(x - r * .4, y - r * .5, r * 1.95, [[0, W1(0)], [.45, W1(.03)], [.78, W1(.5)], [1, W1(.95)]]), '#FFA53C', { mix: .92 });
  for (let i = 0; i < 4; i++) for (let j = 0; j < 4; j++) H.line(piece(i, j), 'rgba(140,52,8,.75)', 3, { clip: d });
  const gone = piece(2, 1); H.fill(gone, '#7A2206', { clip: d }); H.shade(gone, H.lin(x, y - q, x + q, y, [[0, W1(.95)], [1, W1(.1)]]), '#3A0C02', { clip: d, mix: .9 }); rim(H, x, y, r);
  // the piece, on its way
  H.at(new DOMMatrix().translate(x + 196, y - 128).rotate(24).translate(-(x + q / 2), -(y - q / 2)), () => { H.move(7, 10, 1, 0, () => H.fill(gone, 'rgba(90,24,4,.45)', { blur: 9 })); H.fill(gone, '#FFF6E0'); H.shade(gone, H.lin(x, y - q, x + q, y, [[0, W1(0)], [1, W1(.75)]]), '#FF8A2A', { mix: .92 }); H.line(gone, '#FFFFFF', 2.4, { alpha: .9, clip: gone }); });
  land(H, { far: ['#B84A12', '#6A2108'], farLit: '#FFD28A', near: '#6E2408', mid: '#D0601C', lit: '#FFD894', dark: '#200903', fold: '#360F05', foldLit: '#FF9A4A' });
  const b = bed(H, R, { side: '#5A1E08', depth: 14 }); H.fill(b, '#FFF6E4'); const cut = R.cuts(.667), tone = ['#FFF6E4', '#FFE2B4', '#FF9A4A', '#FFF6E4', '#FFCB80', '#FFF0D2', '#FF7A2E'];
  const on = (u, s) => R.G(u, Math.max(0, Math.min(R.len, s)));
  cut.forEach(([s0, s1], i) => { const L = s1 - s0, c = k => -1 + 2 * k / 3; for (let j = 0; j < 3; j++) { const loop = [[c(j), s0]], add = (au, as, bu, bs, s) => KNOB.slice(1).forEach(([t, n]) => loop.push([au + (bu - au) * t - (bs - as) / L * .667 * n * s, as + (bs - as) * t + (bu - au) / .667 * L * n * s]));
      add(c(j), s0, c(j + 1), s0, i ? sg(j, i, 0) : 0); add(c(j + 1), s0, c(j + 1), s1, j < 2 ? sg(j + 1, i, 1) : 0); add(c(j + 1), s1, c(j), s1, -sg(j, i + 1, 0)); add(c(j), s1, c(j), s0, j ? -sg(j, i, 1) : 0);
      const p = new Path2D(spline(loop.map(([u, s]) => on(u, s))) + 'Z'); H.fill(p, tone[(i * 5 + j * 3) % 7]); H.line(p, 'rgba(110,38,8,.8)', Math.max(.7, 2.6 / (1 + s0 * .6))); } });
  H.shade(b, H.lin(0, hy, 0, SH, [[0, W1(.35)], [.3, W1(0)], [1, W1(.35)]]), '#8E3408', { mix: .92 }); lit(H, R, b, { sun: '#FFF3CF', near: '#200903', foot: .25 });
};

// Better decisions: the road that divides, and a compass.
VIA['skill.decisions'] = H => {
  const hy = HY, R = new Road({ thin: .42, wide: 118 });
  sky(H, ['#02051C', '#0E2A9C', '#3F7BFF', '#FFE0C0'], { hy, dark: '#010312' }); stars(H, 60, SW, hy * .6, '#E6EEFF', 41, 2.2);
  const r = 160, x = CX, y = hy - 56; halo(H, x, y, 370, '#FFE6CC'); const d = H.circle(x, y, r); H.fill(d, '#E9A23A'); H.shade(d, H.lin(x - r, y - r, x + r, y + r, [[0, W1(0)], [1, W1(1)]]), '#8A4A0C', { mix: .9 }); const f = H.circle(x, y, r * .88); H.fill(f, '#FFF8E8'); H.shade(f, H.rad(x - r * .4, y - r * .5, r * 1.8, [[0, W1(0)], [.5, W1(.03)], [.8, W1(.4)], [1, W1(.85)]]), '#8FA6E8', { mix: .92 });
  for (let i = 0; i < 72; i++) { const an = i / 72 * TAU, big = i % 18 === 0, mid = i % 9 === 0; H.line(`M${x + Math.cos(an) * r * .83} ${y + Math.sin(an) * r * .83}L${x + Math.cos(an) * r * (big ? .68 : mid ? .72 : .77)} ${y + Math.sin(an) * r * (big ? .68 : mid ? .72 : .77)}`, '#0E1E5C', big ? 5 : 1.8, { alpha: big || mid ? 1 : .6 }); }
  H.move(x, y, 1, 34, () => { H.move(4, 7, 1, 0, () => H.fill('M0 -96L20 0L0 96L-20 0Z', 'rgba(10,20,80,.35)', { blur: 5 })); H.fill('M0 -96L20 0H-20Z', '#FF4A32'); H.fill('M0 -96L20 0H0Z', '#C92A16'); H.fill('M0 96L20 0H-20Z', '#1B3AB8'); H.fill('M0 96L20 0H0Z', '#0E1E5C'); H.fill(H.circle(0, 0, 9), '#FFF8E8'); }); rim(H, x, y, r);
  const g = land(H, { far: ['#1C49C8', '#0A2068'], farLit: '#BFD2FF', near: '#0C2478', mid: '#2A5CE8', lit: '#D6E2FF', dark: '#020618', fold: '#061240', foldLit: '#6A95FF' });
  // the other way
  const cx = u => u, fork = (dx, w) => { const [ax, ay] = R.G(0, R.sY(704)); return `M${ax - 26} ${ay + 12}C${ax - 90} ${ay - 14} ${ax - 210} ${ay - 32} ${ax - 330 + dx} ${ay - 38}L${ax - 330 + dx} ${ay - 50 - w}C${ax - 190} ${ay - 48} ${ax - 70} ${ay - 36} ${ax + 26} ${ay - 12}Z`; };
  H.move(3, 9, 1, 0, () => H.fill(fork(-10, 4), 'rgba(2,6,24,.5)', { blur: 6 })); H.fill(fork(-10, 4), '#DCE4FA'); H.shade(fork(-10, 4), H.lin(60, 0, 330, 0, [[0, W1(.6)], [1, W1(0)]]), '#5F82E8', { mix: .92 });
  const b = bed(H, R, { side: '#0A1238', depth: 10 }); H.fill(b, '#E9EEFB'); H.shade(b, H.lin(0, hy, 0, SH, [[0, W1(.35)], [.35, W1(.05)], [1, W1(.4)]]), '#5C76C4', { mix: .92 });
  for (const u of [-.93, .93]) H.fill(R.band(u - .022, u + .022), '#1B3AB8');
  // which way: arrows painted on it
  R.cuts(1.5).forEach(([s0, s1], i) => { const m = (s0 + s1) / 2; if (i % 1 || m > R.len * .97) return; R.lay(H, 0, m, () => { const L = 'M-.09 .62V-.02C-.09 -.2 -.2 -.28 -.36 -.28V-.44L-.7 -.2L-.36 .04V-.1C-.26 -.1 -.25 -.04 -.25 .04', two = i % 2; if (two) { H.fill('M-.1 .6V-.12H-.3L0 -.62L.3 -.12H.1V.6Z', '#1B3AB8'); } else { H.fill('M-.1 .6V.06C-.1 -.1 -.2 -.16 -.36 -.16V-.02L-.66 -.26L-.36 -.5V-.34C-.18 -.34 -.06 -.28 0 -.18C.06 -.28 .18 -.34 .36 -.34V-.5L.66 -.26L.36 -.02V-.16C.2 -.16 .1 -.1 .1 .06V.6Z', '#FF4A32'); } }); });
  lit(H, R, b, { sun: '#FFF2E0', near: '#020618', foot: .35 });
  // the post that says it
  H.move(134, hy + 92, 1, 0, () => { H.fill(H.oval(8, 2, 22, 5), 'rgba(2,6,24,.5)'); H.fill(H.rect(-4.5, -146, 9, 148, 2), H.lin(-5, 0, 5, 0, [[0, '#FFE6CC'], [1, '#8A6A54']])); const sgn = (yy, dir, c, c2) => { const p = dir > 0 ? `M-14 ${yy}H62L80 ${yy + 15}L62 ${yy + 30}H-14Z` : `M14 ${yy}H-62L-80 ${yy + 15}L-62 ${yy + 30}H14Z`; H.fill(p, c); H.shade(p, H.lin(0, yy, 0, yy + 34, [[0, W1(0)], [1, W1(.7)]]), c2, { mix: .9 }); }; sgn(-138, 1, '#FF5A3E', '#A81C0C'); sgn(-98, -1, '#FFF8E8', '#8FA6E8'); });
};

// Money: paved with coins, up to the vault.
VIA['skill.money'] = H => {
  const hy = HY, R = new Road({ thin: .44, wide: 96 });     // the outer coins reach past it, to where the others' edge is
  sky(H, ['#0A1410', '#2C4A22', '#D9B400', '#FFF6B0'], { hy, dark: '#060D0A' });
  const r = 166, x = CX, y = hy - 58; halo(H, x, y, 380, '#FFF3A8'); const steel = (q, c0, c1, c2) => { const p = H.circle(x, y, q); H.fill(p, c0); H.shade(p, H.rad(x - q * .4, y - q * .5, q * 1.9, [[0, W1(0)], [.45, W1(.05)], [.78, W1(.55)], [1, W1(1)]]), c1, { mix: .92 }); H.line(H.circle(x, y, q - 1.4), H.lin(x - q, y - q, x + q, y + q, [[0, c2], [.5, 'rgba(255,255,255,0)'], [1, 'rgba(20,30,20,.55)']]), 3.2); return p; };
  H.fill(H.circle(x + 9, y + 4, r), '#2A3A34'); steel(r, '#C9D4CE', '#4E6560', 'rgba(255,255,255,.95)'); for (let i = 0; i < 16; i++) { const an = (i + .5) / 16 * TAU, px = x + Math.cos(an) * r * .885, py = y + Math.sin(an) * r * .885; H.fill(H.circle(px + 1.5, py + 2, 7), 'rgba(16,30,26,.6)'); H.fill(H.circle(px, py, 6.4), '#FFE27A'); H.shade(H.circle(px, py, 6.4), H.lin(px - 5, py - 5, px + 6, py + 6, [[0, W1(0)], [1, W1(1)]]), '#A87400', { mix: .8 }); }
  steel(r * .76, '#E6EDE8', '#6E8680', 'rgba(255,255,255,1)'); H.line(H.circle(x, y, r * .6), 'rgba(40,62,56,.45)', 2.4);
  H.move(x, y, 1, 18, () => { for (let i = 0; i < 3; i++) H.move(0, 0, 1, i * 60, () => { H.move(3, 5, 1, 0, () => H.line(`M0 ${-r * .52}V${r * .52}`, 'rgba(16,30,26,.45)', 13, { blur: 3 })); H.line(`M0 ${-r * .52}V${r * .52}`, '#D99A00', 12); H.line(`M-2.5 ${-r * .52}V${r * .52}`, '#FFE27A', 4); }); for (let i = 0; i < 6; i++) { const an = i / 6 * TAU - Math.PI / 2, px = Math.cos(an) * r * .52, py = Math.sin(an) * r * .52; H.fill(H.circle(px, py, 12.5), '#FFD12E'); H.shade(H.circle(px, py, 12.5), H.rad(px - 5, py - 5, 22, [[0, W1(0)], [1, W1(1)]]), '#A86400', { mix: .85 }); } }); H.fill(H.circle(x, y, 27), '#FFD12E'); H.shade(H.circle(x, y, 27), H.rad(x - 10, y - 10, 46, [[0, W1(0)], [1, W1(1)]]), '#A86400', { mix: .88 });
  land(H, { far: ['#1D7A4C', '#0A402C'], farLit: '#F4F08A', near: '#0B4A32', mid: '#1C8C54', lit: '#F2F07A', dark: '#03150E', fold: '#042419', foldLit: '#8FD05A' });
  H.move(10, 16, 1, 0, () => H.fill(R.band(-1.05, 1.05), 'rgba(2,16,10,.55)', { blur: 14 })); const bb = R.band(-1.02, 1.02); H.fill(bb, '#8A5200');
  const rr = rng(29); R.cuts(.33).map((c, i) => [c, i]).reverse().forEach(([[s0, s1], i]) => { const m = (s0 + s1) / 2; if (m > R.len * .985) return; const row = i % 2 ? [-.68, 0, .68] : [-.98, -.34, .34, .98]; for (const u of row) R.lay(H, u * .98, m, () => { const q = .36; H.fill(H.oval(.02, .06, q, q), '#7A4600'); H.fill(H.circle(0, 0, q), '#FFCF2E'); H.shade(H.circle(0, 0, q), H.rad(-q * .4, -q * .5, q * 2, [[0, W1(0)], [.45, W1(.08)], [1, W1(.95)]]), '#D07A00', { mix: .92 }); H.line(H.circle(0, 0, q * .74), '#A86400', q * .1); if (i < 40) { H.line(`M0 ${-q * .4}V${q * .4}`, '#A86400', q * .2); H.line(`M${-q * .22} ${q * .02}C${-q * .3} ${-q * .3} ${q * .3} ${-q * .3} ${q * .22} ${q * .02}`, 'rgba(255,240,170,.0)', q * .1); } H.line(H.circle(0, 0, q * .96), 'rgba(255,248,206,.85)', q * .05); }); });
  lit(H, R, bb, { sun: '#FFF9C8', near: '#1A1200', foot: .3 });
};

// Numbers: an abacus to count on, and a chart for a sun.
VIA['skill.numbers'] = H => {
  const hy = HY, R = new Road({ thin: .42, wide: 122 });
  sky(H, ['#02140A', '#0A5A2C', '#1FCB5E', '#FFF6B8'], { hy, dark: '#010C06' });
  const r = 158, x = CX, y = hy - 58; halo(H, x, y, 380, '#FFF7C4');
  const sl = (a0, a1, col, dk, out = 0) => { const m = (a0 + a1) / 2 * TAU - Math.PI / 2, ox = Math.cos(m) * out, oy = Math.sin(m) * out, A = a0 * TAU - Math.PI / 2, B = a1 * TAU - Math.PI / 2, big = a1 - a0 > .5 ? 1 : 0, p = `M${x + ox} ${y + oy}L${x + ox + Math.cos(A) * r} ${y + oy + Math.sin(A) * r}A${r} ${r} 0 ${big} 1 ${x + ox + Math.cos(B) * r} ${y + oy + Math.sin(B) * r}Z`; H.move(8, 5, 1, 0, () => H.fill(p, dk)); H.fill(p, col); H.shade(p, H.rad(x - r * .4, y - r * .5, r * 2, [[0, W1(0)], [.5, W1(.03)], [1, W1(.8)]]), dk, { mix: .9 }); H.line(p, H.lin(x - r, y - r, x + r, y + r, [[0, 'rgba(255,255,255,.95)'], [.6, 'rgba(255,255,255,.2)'], [1, 'rgba(255,255,255,0)']]), 3, { clip: p }); };
  sl(.36, .98, '#FFF9E6', '#D9A94A'); sl(.2, .36, '#FF6A3C', '#A82A0E'); sl(-.02, .2, '#FFD12E', '#C97A00', 30);
  land(H, { far: ['#0E8A44', '#054023'], farLit: '#F0F79A', near: '#064626', mid: '#0FA04E', lit: '#E4F78A', dark: '#021409', fold: '#03230F', foldLit: '#6BE07A' });
  const b = bed(H, R, { side: '#4A2408', depth: 13 }); H.fill(b, '#0A3B22'); H.shade(b, H.lin(0, hy, 0, SH, [[0, W1(.5)], [1, W1(0)]]), '#2C8A52', { mix: .9 });
  const col = [['#FF5A3C', '#A81E0C'], ['#FFD12E', '#C97A00'], ['#FFF6E2', '#C9A27A'], ['#39B8FF', '#0A5CB8']];
  R.cuts(.46).map((c, i) => [c, i]).reverse().forEach(([[s0, s1], i]) => { const m = (s0 + s1) / 2; if (m > R.len * .985) return; H.fill(R.band(-.94, .94, m - (s1 - s0) * .045, m + (s1 - s0) * .045, 5), '#F0E3C4'); const n = 6, left = [2, 4, 1, 5, 3][i % 5], [c, dk] = col[i % 4]; for (let j = 0; j < n; j++) { const u = j < left ? -.8 + j * .235 : .8 - (n - 1 - j) * .235; R.lay(H, u, m, () => { H.fill(H.oval(.03, .07, .115, .19), 'rgba(1,20,10,.6)'); const p = H.oval(0, 0, .117, .19); H.fill(p, c); H.shade(p, H.rad(-.05, -.09, .33, [[0, W1(0)], [.4, W1(.06)], [1, W1(1)]]), dk, { mix: .92 }); H.fill(H.oval(-.035, -.08, .03, .05), 'rgba(255,255,255,.75)'); }); } });
  for (const [u0, u1] of [[-1.06, -.92], [.92, 1.06]]) { const w = R.band(u0, u1); H.fill(w, '#D98A3C'); H.shade(R.band(u1 - .05, u1), H.lin(0, hy, 0, SH, [[0, W1(.4)], [1, W1(.9)]]), '#6A3208', { mix: .9 }); H.shade(R.band(u0, u0 + .04), H.lin(0, hy, 0, SH, [[0, W1(.6)], [1, W1(.9)]]), '#FFE0A8', { mix: .9 }); }
  lit(H, R, R.band(-1.06, 1.06), { sun: '#FFFBD8', near: '#021409', foot: .3 });
};

// Talking: what is said and what is answered, all the way to two people.
VIA['skill.talk'] = H => {
  const hy = HY, R = new Road({ thin: .44, wide: 124 });
  sky(H, ['#01151C', '#035A68', '#0CC4C8', '#FFE9C0'], { hy, dark: '#010E13' });
  const r = 172, x = CX, y = hy - 78; halo(H, x, y, 400, '#FFEFD0'); sunDisc(H, x, y, r, ['#FFF8E6', '#FFB46A'], { halo: '#FFE9CC' }); rim(H, x, y, r);
  const head = (f, px, k, c0, c1, lx, side) => H.move(px, hy + 52, k, 0, () => { const d = FIG[f].d; H.fill(d, H.lin(0, -1000, 0, 0, [[0, c0], [1, c1]])); H.shade(d, H.lin(lx, 0, lx + side * 420, 0, [[0, W1(.85)], [1, W1(0)]]), '#FFC9A0', { mix: .9 }); H.line(d, H.lin(lx, 0, lx + side * 300, 0, [[0, 'rgba(255,240,215,.95)'], [1, 'rgba(255,240,215,0)']]), 11, { clip: d }); });
  head('mister', CX - 208, .335, '#0B5566', '#04252E', 400, -1); head('miss', CX + 204, .322, '#D9483A', '#5E1218', -340, 1);
  land(H, { far: ['#0A8A92', '#04474F'], farLit: '#FFF0C4', near: '#04434C', mid: '#0A9AA2', lit: '#FFF1C8', dark: '#011217', fold: '#022129', foldLit: '#4ADCD8' });
  const b = bed(H, R, { side: '#01161C', depth: 12 }); H.fill(b, '#063843'); H.shade(b, H.lin(0, hy, 0, SH, [[0, W1(.7)], [.4, W1(.2)], [1, W1(0)]]), '#2AA6AE', { mix: .9 });
  const rr = rng(8); R.cuts(.7).map((c, i) => [c, i]).reverse().forEach(([[s0, s1], i]) => { const m = (s0 + s1) / 2; if (m > R.len * .985) return; const me = i % 2, wd = .56 + .16 * rr(), c = me ? .9 - wd : -.9 + wd; R.lay(H, c, m, () => { const h = .27, q = .2, g = me ? 1 : -1; const tail = `M${g * (wd - .3)} ${h - .05}C${g * (wd - .16)} ${h + .06} ${g * (wd - .06)} ${h + .14} ${g * (wd + .06)} ${h + .16}C${g * (wd - .01)} ${h + .02} ${g * wd} ${h - .12} ${g * wd} ${h - .24}Z`; const box = H.rect(-wd, -h, 2 * wd, 2 * h, q); H.move(.03, .06, 1, 0, () => { H.fill(box, 'rgba(1,14,19,.55)'); H.fill(tail, 'rgba(1,14,19,.55)'); }); const cc = me ? '#FF6A4A' : '#FFF8E8', dk = me ? '#C2331C' : '#E8C49A'; H.fill(tail, cc); H.fill(box, cc); H.shade(box, H.lin(0, -h, 0, h, [[0, W1(0)], [.5, W1(.06)], [1, W1(.65)]]), dk, { mix: .9 }); const ink = me ? '#FFE3D0' : '#0B6A7A'; if (i % 5 === 2) for (const k of [-.2, 0, .2]) H.fill(H.oval(k, 0, .058, .062), ink); else for (let j = 0; j < 2; j++) H.fill(H.rect(-wd * .74, -.125 + j * .17, wd * (j ? .7 + .5 * rr() : 1.48), .062, .031), ink); }); });
  lit(H, R, b, { sun: '#FFF6DE', near: '#011217', foot: .3 });
};

// Persuading: arrows that pull, and a spiral you cannot stop looking at.
VIA['skill.persuade'] = H => {
  const hy = HY, R = new Road({ thin: .42, wide: 120 });
  sky(H, ['#1C0216', '#86083E', '#FF3D7F', '#FFD9B8'], { hy, dark: '#13010F' });
  const r = 176, x = CX, y = hy - 66; halo(H, x, y, 400, '#FFE0C8'); const d = H.circle(x, y, r); H.fill(d, '#FFF7EA');
  const arm = off => { const p = new Path2D(), N = 700, T = 6, w = Math.PI / 2, pt = (t, o) => { const q = r * 1.08 * Math.pow(t / 4.4, 1.1), an = t * TAU + off + o; return [x + Math.cos(an) * q, y + Math.sin(an) * q]; }; for (let i = 0; i <= N; i++) { const [a, b] = pt(T * i / N, -w / 2); i ? p.lineTo(a, b) : p.moveTo(a, b); } for (let i = N; i >= 0; i--) { const [a, b] = pt(T * i / N, w / 2); p.lineTo(a, b); } p.closePath(); return p; };
  for (const o of [0, Math.PI]) H.fill(arm(o), '#D90F55', { clip: d }); H.shade(d, H.rad(x - r * .4, y - r * .5, r * 1.95, [[0, W1(0)], [.5, W1(.02)], [.8, W1(.35)], [1, W1(.8)]]), '#5A0436', { mix: .9 }); rim(H, x, y, r);
  land(H, { far: ['#B01452', '#5E0630'], farLit: '#FFD9A8', near: '#62072F', mid: '#D01F62', lit: '#FFD6B0', dark: '#1C0213', fold: '#30041E', foldLit: '#FF6F9C' });
  const b = bed(H, R, { side: '#5A0430', depth: 12 }); H.fill(b, '#FFF7EA'); const at = pace(R, .04), chev = (i0, w, col) => { const p = new Path2D(), n = 10, on = (u, t) => R.G(u, at[Math.max(0, Math.min(at.length - 1, Math.round(t)))]); for (let k = 0; k <= 2 * n; k++) { const u = -1 + k / n, [a, c] = on(u, i0 + (1 - Math.abs(u)) * 16); k ? p.lineTo(a, c) : p.moveTo(a, c); } for (let k = 2 * n; k >= 0; k--) { const u = -1 + k / n, [a, c] = on(u, i0 + w + (1 - Math.abs(u)) * 16); p.lineTo(a, c); } p.closePath(); H.fill(p, col, { clip: b }); };
  for (let i = -20, k = 0; i < at.length; i += 19, k++) chev(i, 9.5, k % 4 === 1 ? '#FFB000' : '#E5185E');
  H.shade(R.band(-1, 0), H.lin(0, hy, 0, SH, [[0, W1(.04)], [1, W1(.22)]]), '#8A0A3E', { mix: .9 });
  lit(H, R, b, { far: '#FFC2B0', sun: '#FFF3DE', near: '#1C0213', foot: .32 });
};

// People: paper dolls hand in hand, and a heart.
VIA['skill.people'] = H => {
  const hy = HY, R = new Road({ thin: .43, wide: 126 });
  sky(H, ['#0E0528', '#43169C', '#A05CFF', '#FFD0D8'], { hy, dark: '#0A031D' });
  const x = CX, y = hy - 118, heart = 'M0 112C-52 74 -128 22 -128 -44C-128 -88 -96 -116 -60 -116C-32 -116 -10 -100 0 -76C10 -100 32 -116 60 -116C96 -116 128 -88 128 -44C128 22 52 74 0 112Z';
  halo(H, x, y, 390, '#FFDCE2'); H.move(x, y, 1.32, 0, () => { H.move(6, 5, 1, 0, () => H.fill(heart, '#A01238')); H.fill(heart, '#FF4A5E'); H.shade(heart, H.rad(-52, -62, 250, [[0, W1(0)], [.4, W1(.04)], [.75, W1(.5)], [1, W1(1)]]), '#B30F4A', { mix: .92 }); H.shade(heart, H.rad(-62, -66, 92, [[0, W1(.95)], [1, W1(0)]]), '#FFD9C8', { mix: .88 }); H.line(heart, H.lin(-120, -110, 60, 60, [[0, 'rgba(255,244,236,1)'], [.6, 'rgba(255,244,236,.1)'], [1, 'rgba(255,244,236,0)']]), 4.4, { clip: heart }); });
  land(H, { far: ['#5E2BC4', '#2C1070'], farLit: '#FFD6E6', near: '#2C1172', mid: '#7238E0', lit: '#FFD2EA', dark: '#0C0424', fold: '#170742', foldLit: '#B07CFF' });
  const b = bed(H, R, { side: '#12052F', depth: 10 }); H.fill(b, '#2A0F6E'); H.shade(b, H.lin(0, hy, 0, SH, [[0, W1(.75)], [.4, W1(.2)], [1, W1(0)]]), '#7C46E8', { mix: .9 });
  const doll = 'M-.075 -.2C-.06 -.215 .06 -.215 .075 -.2C.15 -.21 .25 -.255 .334 -.275V-.185C.26 -.16 .17 -.125 .1 -.1L.2 .14C.2 .165 .18 .17 .16 .17H.1L.095 .39C.09 .42 .02 .42 .018 .39L.012 .17H-.012L-.018 .39C-.02 .42 -.09 .42 -.095 .39L-.1 .17H-.16C-.18 .17 -.2 .165 -.2 .14L-.1 -.1C-.17 -.125 -.26 -.16 -.334 -.185V-.275C-.25 -.255 -.15 -.21 -.075 -.2Z', man = 'M-.09 -.2C-.06 -.215 .06 -.215 .09 -.2C.16 -.21 .25 -.255 .334 -.275V-.185C.26 -.16 .17 -.12 .115 -.09L.11 .1L.12 .39C.12 .42 .04 .42 .035 .39L.012 .14H-.012L-.035 .39C-.04 .42 -.12 .42 -.12 .39L-.11 .1L-.115 -.09C-.17 -.12 -.26 -.16 -.334 -.185V-.275C-.25 -.255 -.16 -.21 -.09 -.2Z';
  const tone = [['#FFF8EE', '#DDBFD8'], ['#FF6A7A', '#B81C48'], ['#FFC83A', '#D07A00'], ['#C9A6FF', '#7A3CE0'], ['#7CE0D0', '#1A8A8E']];
  R.cuts(.86).map((c, i) => [c, i]).reverse().forEach(([[s0, s1], i]) => { const m = (s0 + s1) / 2; if (m > R.len * .985) return; for (const [j, u] of [[0, -.667], [1, 0], [2, .667]]) R.lay(H, u, m, () => { const f = (i + j) % 2 ? man : doll, [c, dk] = tone[(i * 2 + j) % 5]; H.move(.025, .05, 1, 0, () => { H.fill(f, 'rgba(12,3,36,.6)'); H.fill(H.circle(0, -.315, .105), 'rgba(12,3,36,.6)'); }); H.fill(f, c); H.fill(H.circle(0, -.315, .105), c); H.shade(f, H.lin(0, -.25, 0, .42, [[0, W1(0)], [.4, W1(.08)], [1, W1(.8)]]), dk, { mix: .9 }); H.shade(H.circle(0, -.315, .105), H.rad(-.04, -.36, .2, [[0, W1(0)], [1, W1(.7)]]), dk, { mix: .9 }); }); });
  lit(H, R, b, { sun: '#FFE6EE', near: '#0C0424', foot: .25 });
};

// Spotting the fakes: a road of newspaper, and a glass to read it with.
VIA['skill.fakes'] = H => {
  const hy = HY, R = new Road({ thin: .42, wide: 124 });
  sky(H, ['#1A0406', '#8A120E', '#FF4A32', '#FFE4C4'], { hy, dark: '#120204' });
  const r = 142, x = CX - 14, y = hy - 146; halo(H, x, y, 400, '#FFEAD2');
  // the handle, planted behind the hill
  const an = 47 / 180 * Math.PI, c = Math.cos(an), s = Math.sin(an); H.line(`M${x + c * r + 8} ${y + s * r + 5}L${x + c * (r + 190) + 8} ${y + s * (r + 190) + 5}`, 'rgba(60,4,4,.55)', 40, { blur: 7 }); H.line(`M${x + c * r} ${y + s * r}L${x + c * (r + 56)} ${y + s * (r + 56)}`, H.lin(x + c * r - 16 * s, y + s * r + 16 * c, x + c * r + 16 * s, y + s * r - 16 * c, [[0, '#8A5A1A'], [.55, '#FFD98A'], [1, '#C48A2E']]), 24, { cap: 'butt' }); H.line(`M${x + c * (r + 46)} ${y + s * (r + 46)}L${x + c * (r + 210)} ${y + s * (r + 210)}`, H.lin(x + c * r - 22 * s, y + s * r + 22 * c, x + c * r + 22 * s, y + s * r - 22 * c, [[0, '#1C0A0C'], [.6, '#6A2A26'], [.8, '#A24A3A'], [1, '#4A1614']]), 38);
  const d = H.circle(x, y, r); H.fill(d, '#FFF8EA'); H.shade(d, H.rad(x - r * .3, y - r * .4, r * 1.7, [[0, W1(0)], [.5, W1(.03)], [.8, W1(.35)], [1, W1(.9)]]), '#F2B98A', { mix: .92 });
  // the same paper, seen close
  for (const [px, py, w] of [[-170, -92, 120], [-170, -56, 96], [-170, -20, 112], [-170, 16, 92], [-170, 52, 104], [-170, 88, 130], [60, -92, 130], [78, -56, 130], [66, -20, 130], [84, 16, 130], [70, 52, 130], [50, 88, 130]]) H.fill(H.rect(x + px, y + py, w, 15, 3), '#5A3A34', { clip: d, alpha: .5 });
  H.x.save(); H.x.clip(H.p(d)); H.x.font = '900 268px Fraunces'; H.x.textAlign = 'center'; H.x.textBaseline = 'middle'; H.x.fillStyle = 'rgba(214,30,18,.28)'; H.x.fillText('?', x + 9, y + 24); H.x.fillStyle = '#1E0A0C'; H.x.fillText('?', x, y + 16); H.x.restore();
  H.shade(`M${x - r * .72} ${y - r * .1}A${r * .74} ${r * .74} 0 0 1 ${x + r * .1} ${y - r * .74}`, H.lin(x - r, y, x, y - r, [[0, W1(.2)], [1, W1(1)]]), '#FFFFFF', { line: 17, mix: .7, blur: 1 });
  H.line(H.circle(x, y, r + 5), '#6A4312', 22); H.line(H.circle(x, y, r + 5), H.lin(x - r, y - r, x + r, y + r, [[0, '#FFF3CC'], [.3, '#FFC94E'], [.7, '#C27F1C'], [1, '#7A4A10']]), 17); H.line(H.circle(x, y, r + 10), H.lin(x - r, y - r, x + r * .2, y + r * .2, [[0, 'rgba(255,255,255,1)'], [1, 'rgba(255,255,255,0)']]), 3);
  land(H, { far: ['#A81E18', '#5A0C10'], farLit: '#FFD0A8', near: '#5E0C10', mid: '#CC2A20', lit: '#FFC4A4', dark: '#1C0406', fold: '#2E060A', foldLit: '#F5604A' });
  const b = bed(H, R, { side: '#7A5A4C', depth: 9 }); H.fill(b, '#FBF1E0'); const rr = rng(33), K = '#241014';
  // pages, one after another: a headline, columns, a picture in dots
  R.cuts(2.9).forEach(([s0, s1], i) => { const L = s1 - s0, at = t => s1 - L * t, bar = (u0, u1, t0, t1, col, al = 1) => H.fill(R.band(u0, u1, at(t1), at(t0), 6), col, { alpha: al }); if (i > 11) { bar(-.9, .9, .04, .9, K, .35); return; }
    bar(-.94, .94, .02, .028, K); if (i < 7) word(H, R, 0, at(.115), ['NEWS', '100%', '?!', '−50%', '1 : 3', 'NEWS', '99%'][i], .56, i % 2 ? '#D9261A' : K, { family: 'Fraunces', font: '900' }); else bar(-.7, .7, .06, .15, K); bar(-.94, .94, .2, .208, K);
    const pic = i % 2, cols = [[-.92, -.36], [-.28, .28], [.36, .92]]; cols.forEach(([a0, a1], j) => { const img = j === (pic ? 0 : 2); for (let t = .24; t < .95; t += .031) { if (img && t < .56) continue; bar(a0, a1 - (rr() > .75 ? .2 * rr() + .08 : 0), t, t + .0145, K, .62); } if (img) { const p = R.band(a0, a1, at(.54), at(.24), 8); H.fill(p, i % 3 ? '#E9A48E' : '#C9B7A8'); if (i < 6) for (let q = 0; q < 11; q++) for (let w = 0; w < 9; w++) { const uu = a0 + (a1 - a0) * (w + .5) / 9, tt = .24 + .3 * (q + .5) / 11, near = 1 - Math.hypot((w - 4) / 5.2, (q - 6) / 6.4); if (near > 0) R.lay(H, uu, at(tt), () => H.fill(H.circle(0, 0, .036 * Math.min(1, near * 1.7)), '#7A0C10')); } } });
    bar(-1, 1, .975, 1, '#7A5A4C', .55); });
  lit(H, R, b, { far: '#FFCDB0', sun: '#FFF3E0', near: '#1C0406', foot: .25 });
};

// Thinking like a scientist: the thread of life, and what is in the flask.
VIA['skill.science'] = H => {
  const hy = HY, R = new Road({ thin: .43, wide: 124 });
  sky(H, ['#01100F', '#045046', '#08C493', '#FFF6CC'], { hy, dark: '#010A0A' }); stars(H, 46, SW, hy * .5, '#E4FFF4', 12, 2);
  const r = 150, x = CX, y = hy - 72; halo(H, x, y, 400, '#FFF6CC'); const bulb = `M${x - 34} ${y - r - 50}V${y - r * .97}A${r} ${r} 0 1 0 ${x + 34} ${y - r * .97}V${y - r - 50}Z`;
  H.fill(bulb, 'rgba(226,255,244,.62)'); H.shade(bulb, H.lin(x - r, 0, x + r, 0, [[0, W1(.9)], [.35, W1(.12)], [.7, W1(0)], [1, W1(0)]]), '#FFFFFF', { mix: .85 }); H.shade(bulb, H.lin(x, 0, x + r, 0, [[0, W1(0)], [1, W1(.7)]]), '#1FA88A', { mix: .88 });
  const inb = H.circle(x, y, r - 11), liq = H.rect(x - r, y - 34, 2 * r, r + 60); H.x.save(); H.x.clip(H.p(inb)); H.fill(liq, H.lin(0, y - 34, 0, y + r, [[0, '#FFD62E'], [.5, '#FF8A2A'], [1, '#FF4A5E']])); H.shade(liq, H.rad(x - 60, y - 20, r * 1.7, [[0, W1(0)], [.5, W1(.05)], [1, W1(.9)]]), '#B01A4A', { mix: .9 }); H.fill(H.oval(x, y - 34, r - 14, 13), '#FFF0A0'); H.shade(H.oval(x, y - 34, r - 14, 13), H.lin(x - r, 0, x + r, 0, [[0, W1(0)], [1, W1(.8)]]), '#FFB52E', { mix: .85 });
  for (const [px, py, q] of [[-62, 26, 12], [-20, 60, 8], [34, 18, 15], [70, 44, 8], [6, 8, 6], [-90, 6, 6], [54, 74, 6]]) { H.fill(H.circle(x + px, y + py, q), 'rgba(255,246,190,.85)'); H.shade(H.circle(x + px, y + py, q), H.rad(x + px - q * .3, y + py - q * .4, q * 1.6, [[0, W1(0)], [1, W1(.85)]]), '#FF8A2A', { mix: .8 }); } H.x.restore();
  for (const [px, py, q] of [[-6, -r - 14, 7], [10, -r + 26, 9], [-12, -84, 6]]) H.fill(H.circle(x + px, y + py, q), 'rgba(255,214,60,.95)');
  H.line(bulb, H.lin(x - r, y - r, x + r, y + r, [[0, '#FFFFFF'], [.5, 'rgba(255,255,255,.55)'], [1, 'rgba(20,90,74,.8)']]), 6); H.fill(H.rect(x - 46, y - r - 64, 92, 20, 10), '#F2FFF9'); H.shade(H.rect(x - 46, y - r - 64, 92, 20, 10), H.lin(x - 46, 0, x + 46, 0, [[0, W1(0)], [1, W1(.9)]]), '#3FA892', { mix: .85 }); H.shade(`M${x - r * .76} ${y + 10}A${r * .77} ${r * .77} 0 0 1 ${x - r * .34} ${y - r * .69}`, H.lin(0, y + 10, 0, y - r, [[0, W1(.3)], [1, W1(1)]]), '#FFFFFF', { line: 15, mix: .7, blur: 1 });
  land(H, { far: ['#0A9A78', '#04503F'], farLit: '#F4FFCC', near: '#04493D', mid: '#0BA07F', lit: '#F0FFC8', dark: '#011512', fold: '#02241E', foldLit: '#3FDDA8' });
  const b = bed(H, R, { side: '#010F0D', depth: 11 }); H.fill(b, '#053B33'); H.shade(b, H.lin(0, hy, 0, SH, [[0, W1(.7)], [.4, W1(.2)], [1, W1(0)]]), '#1FA88A', { mix: .9 });
  const st = .05, at = pace(R, st), n = at.length, W = 1.32, ph = i => i * st * W, A = .74, base = [['#FF5A4E', '#FFC93A'], ['#3FA9FF', '#FFF6E2']], u1 = i => A * Math.sin(ph(i)), z1 = i => Math.cos(ph(i));
  // the rungs, then each thread, the farther first where they cross
  for (let i = 6, k = 0; i < n; i += 7, k++) { const a0 = u1(i), a1 = -a0; if (Math.abs(a0) < .13) continue; const [c0, c1] = base[(k * 7 % 5) % 2], sw = (k * 3 % 4) > 1, d0 = at[Math.max(0, i - 1)], d1 = at[Math.min(n - 1, i + 1)]; H.fill(R.band(a0, 0, d0, d1, 3), sw ? c1 : c0); H.fill(R.band(0, a1, d0, d1, 3), sw ? c0 : c1); }
  const seg = (sg, front) => { let i = 0; while (i < n) { const f = k => (sg * z1(k) > 0) === front; if (!f(i)) { i++; continue; } let j = i; while (j < n && f(j)) j++; const a = Math.max(0, i - 2), z = Math.min(n - 1, j + 1); H.move(3, 6, 1, 0, () => H.fill(ribbon(R, at, a, z, k => sg * u1(k), () => .115), 'rgba(1,18,15,.5)')); const p = ribbon(R, at, a, z, k => sg * u1(k), () => .11); H.fill(p, sg > 0 ? '#EFFFF6' : '#25E0A6'); H.fill(ribbon(R, at, a, z, k => sg * u1(k) + .07, () => .04), sg > 0 ? '#9ADBC4' : '#0B8F6E'); H.fill(ribbon(R, at, a, z, k => sg * u1(k) - .06, () => .022), 'rgba(255,255,255,.9)'); i = j; } };
  seg(1, false); seg(-1, false); seg(1, true); seg(-1, true);
  lit(H, R, b, { sun: '#FFFCE0', near: '#011512', foot: .25 });
};

// Focus: raked sand, a few stones, and one thing to aim at.
VIA['skill.focus'] = H => {
  const hy = HY, R = new Road({ thin: .43, wide: 126 });
  sky(H, ['#1E0A02', '#8A4204', '#FFA81E', '#FFF2BE'], { hy, dark: '#160701' });
  const r = 168, x = CX, y = hy - 74; halo(H, x, y, 400, '#FFF0B8'); H.fill(H.circle(x + 9, y + 5, r), '#6A1C08'); [['#FFF8E6', 1], ['#E8381E', .82], ['#FFF8E6', .63], ['#E8381E', .44], ['#FFCB1F', .235]].forEach(([c, q]) => { const d = H.circle(x, y, r * q); H.fill(d, c); if (q < 1) H.line(d, 'rgba(90,20,4,.28)', 2.4); }); const d = H.circle(x, y, r); H.shade(d, H.rad(x - r * .4, y - r * .5, r * 1.95, [[0, W1(0)], [.5, W1(.02)], [.8, W1(.38)], [1, W1(.85)]]), '#8A2A0A', { mix: .92 }); rim(H, x, y, r);
  // the arrow, in the middle of it
  H.at(new DOMMatrix().translate(x, y).rotate(-38), () => { H.move(5, 13, 1, 0, () => H.line('M2 0H232', 'rgba(70,16,2,.4)', 9, { blur: 4 })); H.line('M0 0H240', H.lin(0, -5, 0, 5, [[0, '#FFE9C0'], [1, '#A86A2A']]), 9); H.fill('M-4 0L20 -9V9Z', '#3A1408'); for (const [k, c1, c2] of [[178, '#1F7AE8', '#0E4AA8'], [198, '#1F7AE8', '#0E4AA8'], [218, '#FFF8E6', '#D9B98A']]) { H.fill(`M${k} -3L${k + 26} -30H${k + 44}L${k + 20} -3Z`, c1); H.fill(`M${k} 3L${k + 26} 30H${k + 44}L${k + 20} 3Z`, c2); } });
  land(H, { far: ['#C26A12', '#6E3006'], farLit: '#FFF0A8', near: '#6E3208', mid: '#D67E16', lit: '#FFEFA4', dark: '#200B02', fold: '#381604', foldLit: '#FFB648' });
  const b = bed(H, R, { side: '#7A4A1A', depth: 12 }); H.fill(b, '#FFE2A6');
  const st = .05, at = pace(R, st), n = at.length, rocks = [[-.3, 34, .3], [.42, 84, .24], [-.36, 142, .32], [.3, 206, .26], [-.28, 268, .3], [.4, 336, .26], [-.3, 410, .3], [.36, 500, .28], [-.3, 610, .3]];
  // the rake goes round each stone
  const bend = (u, i) => { for (const [ur, ir, q] of rocks) { const e = (i - ir) * st, d = u - ur; if (Math.abs(e) > 2.2) continue; const sg = d < 0 ? -1 : 1, D = Math.abs(d); let v = Math.sqrt(D * D + q * q) + D * .2; const Q = q * 1.12; v = D + Q; for (let k = 0; k < 12; k++) v = v - (v * (1 - Q * Q / (e * e + v * v)) - D) / (1 - Q * Q * (e * e - v * v) / Math.pow(e * e + v * v, 2)); const f = Math.exp(-Math.pow(Math.max(0, Math.abs(u) - .55) / .3, 2)); u = ur + sg * (D + (v - D) * f); } return Math.max(-.985, Math.min(.985, u)); };
  for (let k = 0; k <= 19; k++) { const u = -.95 + k * .1; H.fill(ribbon(R, at, 0, n - 1, i => bend(u, i), i => .017), '#C98A3A'); H.fill(ribbon(R, at, 0, n - 1, i => bend(u, i) + .026, i => .011), '#FFF7DC'); }
  rocks.slice().reverse().forEach(([ur, ir, q], i) => { if (ir >= n) return; R.lay(H, ur, at[ir], () => { H.fill(H.oval(.1, .12, q * .96, q * .8), 'rgba(80,34,4,.45)'); const s = H.oval(0, -q * .16, q * .86, q * .82); H.fill(s, i % 2 ? '#5C463C' : '#46342E'); H.shade(s, H.rad(-q * .3, -q * .7, q * 1.5, [[0, W1(1)], [.5, W1(.35)], [1, W1(0)]]), '#C9A98E', { mix: .88 }); H.shade(s, H.lin(0, -q * .4, 0, q * .7, [[0, W1(0)], [1, W1(1)]]), '#1C0C06', { mix: .88 }); }); });
  lit(H, R, b, { far: '#FFE0A0', sun: '#FFFADC', near: '#200B02', foot: .3 });
};

// Leading: one opens the way, the others come after.
VIA['skill.lead'] = H => {
  const hy = HY, R = new Road({ thin: .43, wide: 126 });
  sky(H, ['#14032A', '#5C0E8E', '#C13AFF', '#FFD9C0'], { hy, dark: '#0E021E' });
  const r = 176, x = CX, y = hy - 96; halo(H, x, y, 410, '#FFE6D2'); sunDisc(H, x, y, r, ['#FFF7E6', '#FFB07A'], { halo: '#FFE6D2' }); rim(H, x, y, r);
  // the mountain, lit from the left, its snow and its flag
  const px = CX + 10, py = hy - 236, M = `M${px - 300} ${hy + 60}L${px - 210} ${hy - 44}L${px - 168} ${hy - 62}L${px - 96} ${hy - 148}L${px - 62} ${hy - 160}L${px} ${py}L${px + 46} ${hy - 172}L${px + 74} ${hy - 160}L${px + 142} ${hy - 78}L${px + 186} ${hy - 62}L${px + 290} ${hy + 60}Z`;
  H.fill(M, H.lin(0, py, 0, hy + 30, [[0, '#7A2AC8'], [1, '#3A0E72']])); const sh = `M${px} ${py}L${px + 46} ${hy - 172}L${px + 74} ${hy - 160}L${px + 142} ${hy - 78}L${px + 186} ${hy - 62}L${px + 290} ${hy + 60}H${px - 34}L${px + 22} ${hy - 40}L${px - 18} ${hy - 96}L${px + 14} ${hy - 150}Z`; H.fill(sh, '#2A0958', { clip: M }); H.shade(sh, H.lin(px, py, px + 200, hy, [[0, W1(.05)], [1, W1(.55)]]), '#8E3ADE', { clip: M, mix: .9 });
  const snow = `M${px} ${py}L${px + 46} ${hy - 172}L${px + 74} ${hy - 160}L${px + 88} ${hy - 143}L${px + 52} ${hy - 128}L${px + 34} ${hy - 146}L${px + 10} ${hy - 110}L${px - 18} ${hy - 138}L${px - 44} ${hy - 112}L${px - 62} ${hy - 132}L${px - 112} ${hy - 128}L${px - 96} ${hy - 148}L${px - 62} ${hy - 160}Z`; H.fill(snow, '#FFF6F0', { clip: M }); H.fill(`M${px} ${py}L${px + 46} ${hy - 172}L${px + 74} ${hy - 160}L${px + 88} ${hy - 143}L${px + 52} ${hy - 128}L${px + 34} ${hy - 146}L${px + 10} ${hy - 110}L${px + 2} ${hy - 124}L${px + 14} ${hy - 150}Z`, '#C9A0F0', { clip: M });
  H.line(`M${px} ${py + 6}V${py - 78}`, '#2A0958', 6); H.line(`M${px - 1.4} ${py + 6}V${py - 78}`, '#FFE0C8', 2.4); H.move(px + 2, py - 76, 1, 0, () => { const f = 'M0 0C22 -12 40 10 62 -2C76 -8 84 -2 92 2L78 22L94 46C76 50 60 38 42 44C26 50 14 38 0 44Z'; H.move(4, 5, 1, 0, () => H.fill(f, 'rgba(42,9,88,.35)', { blur: 3 })); H.fill(f, '#FF4A3E'); H.shade(f, H.lin(0, 0, 92, 0, [[0, W1(.1)], [.28, W1(.7)], [.5, W1(0)], [.76, W1(.7)], [1, W1(.1)]]), '#B0143A', { mix: .9 }); });
  land(H, { far: ['#8A2ACE', '#4A0F82'], farLit: '#FFE0D0', near: '#4A1088', mid: '#A64AF0', lit: '#FFE6DA', dark: '#12032A', fold: '#240650', foldLit: '#D08AFF' });
  const b = bed(H, R, { side: '#7A5AA8', depth: 11 }); H.fill(b, '#FBF1FF'); H.shade(b, H.lin(0, hy, 0, SH, [[0, W1(.1)], [.5, W1(.2)], [1, W1(.5)]]), '#B98AE8', { mix: .92 });
  // boots: the leader's own go all the way, theirs come after
  const sole = 'M-.075 -.2C-.09 -.27 .03 -.3 .07 -.2C.095 -.13 .075 -.05 .06 .02L-.05 .02C-.06 -.05 -.065 -.13 -.075 -.2Z', heel = 'M-.05 .06H.06C.07 .15 .05 .2 .005 .2C-.045 .2 -.06 .15 -.05 .06Z';
  const print = (u, s, side, c, c2, k = 1) => R.lay(H, u + side * .085 * k, s, () => H.x.save() || (H.move(0, 0, k * (side < 0 ? 1 : 1), side * 7, () => { for (const p of [sole, heel]) { H.move(.012, .022, 1, 0, () => H.fill(p, '#FFFFFF')); H.fill(p, c); H.shade(p, H.lin(-.08, 0, .08, 0, [[0, W1(.9)], [1, W1(0)]]), c2, { mix: .9 }); } for (const yy of [-.2, -.14, -.08, -.03]) H.fill(H.rect(-.05, yy, .1, .016, .008), 'rgba(255,255,255,.28)'); }), H.x.restore()));
  const at = pace(R, .05), n = at.length, tracks = [[-.62, 150, 2], [.6, 118, 5], [-.33, 84, 0], [.33, 62, 3], [-.8, 40, 6]];
  for (let i = 2, k = 0; i < n - 3; i += 7, k++) { for (const [u, to, off] of tracks) { const j = i + off; if (j < to) print(u + .03 * Math.sin(k * 1.7 + off), at[j], k % 2 ? 1 : -1, '#A67AD8', '#5E2AA0', 1.05); } }
  for (let i = 0, k = 0; i < n - 3; i += 7, k++) print(.02 * Math.sin(k), at[i], k % 2 ? 1 : -1, '#FF5A4A', '#A8143E', 1.25);
  lit(H, R, b, { far: '#FFD9D0', sun: '#FFF6EA', near: '#12032A', foot: .3 });
};

// Culture: a road of books, up to a frame that holds the sun.
VIA['skill.culture'] = H => {
  const hy = HY, R = new Road({ thin: .43, wide: 124 });
  sky(H, ['#020F26', '#063F86', '#12A0F0', '#FFE9C4'], { hy, dark: '#010A1B' });
  const w = 330, h = 300, x0 = CX - w / 2, y0 = hy - h + 34, t = 34; halo(H, CX, y0 + h / 2, 400, '#FFF0D0');
  H.move(12, 10, 1, 0, () => H.fill(H.rect(x0, y0, w, h, 4), 'rgba(2,20,56,.55)', { blur: 10 }));
  // what hangs in it: the same sun, painted
  const inn = H.rect(x0 + t, y0 + t, w - 2 * t, h - 2 * t); H.fill(inn, H.lin(0, y0, 0, y0 + h, [[0, '#1B2C9C'], [.45, '#E0457A'], [.8, '#FFB04A'], [1, '#FFE08A']]));
  H.x.save(); H.x.clip(H.p(inn)); const g = rng(6); const sx = CX + 8, sy = y0 + h * .56, sr = 66; for (let q = sr + 10; q < 230; q += 15) { const n = Math.round(q * TAU / 40), off = g() * TAU; for (let i = 0; i < n; i++) { if (g() < .16) continue; const an = off + i / n * TAU, px = sx + Math.cos(an) * q, py = sy + Math.sin(an) * q; H.move(px, py, 1, an * 180 / Math.PI + 96, () => H.line('M-14 0Q0 4 14 0', ['#FFE9A0', '#FF9A5A', '#FF6A8A', '#8A5AE8', '#5AA0FF'][Math.min(4, Math.floor(q / 52) + (g() > .6 ? 1 : 0))], 6 + g() * 3, { alpha: .85 })); } }
  ball(H, sx, sy, sr, '#FFF1B8', '#FF9A3C'); H.fill(`M${x0} ${y0 + h * .77}C${x0 + 90} ${y0 + h * .69} ${x0 + 180} ${y0 + h * .8} ${x0 + w} ${y0 + h * .72}V${y0 + h}H${x0}Z`, '#14306E'); H.fill(`M${x0} ${y0 + h * .85}C${x0 + 120} ${y0 + h * .78} ${x0 + 220} ${y0 + h * .87} ${x0 + w} ${y0 + h * .81}V${y0 + h}H${x0}Z`, '#0A1B48'); H.x.restore();
  // the frame: four mitred sides, gilded
  const P = (a, b, c, d) => `M${a}L${b}L${c}L${d}Z`, A = [x0, y0], B = [x0 + w, y0], C = [x0 + w, y0 + h], D = [x0, y0 + h], a2 = [x0 + t, y0 + t], b2 = [x0 + w - t, y0 + t], c2 = [x0 + w - t, y0 + h - t], d2 = [x0 + t, y0 + h - t];
  for (const [p, gr] of [[P(A, B, b2, a2), H.lin(0, y0, 0, y0 + t, [[0, '#FFF3C0'], [.35, '#F0B63A'], [.6, '#FFDF86'], [1, '#A86A10']])], [P(A, a2, d2, D), H.lin(x0, 0, x0 + t, 0, [[0, '#FFEDB0'], [.35, '#E0A22E'], [.6, '#FFD774'], [1, '#9A5E0C']])], [P(B, C, c2, b2), H.lin(x0 + w, 0, x0 + w - t, 0, [[0, '#8A520A'], [.4, '#D9962A'], [.65, '#F7C85E'], [1, '#8A520A']])], [P(D, d2, c2, C), H.lin(0, y0 + h, 0, y0 + h - t, [[0, '#7A4608'], [.5, '#C98420'], [1, '#FFDF8E']])]]) { H.fill(p, gr); H.line(p, 'rgba(110,62,6,.55)', 1.4); }
  for (let i = 0; i < 40; i++) { const u = i / 39; H.fill(H.circle(x0 + 10 + (w - 20) * u, y0 + 17, 3.1), 'rgba(122,70,8,.55)'); H.fill(H.circle(x0 + 9 + (w - 20) * u, y0 + 16, 2.5), '#FFF1BE'); H.fill(H.circle(x0 + 17, y0 + 10 + (h - 20) * u, 3.1), 'rgba(122,70,8,.55)'); H.fill(H.circle(x0 + 16, y0 + 9 + (h - 20) * u, 2.5), '#FFE9A8'); H.fill(H.circle(x0 + w - 16, y0 + 9 + (h - 20) * u, 2.5), '#F7C85E'); }
  H.line(H.rect(x0 + t, y0 + t, w - 2 * t, h - 2 * t), 'rgba(60,28,0,.7)', 3);
  land(H, { far: ['#0C6CC4', '#06326E'], farLit: '#FFF0CC', near: '#06366E', mid: '#1484DC', lit: '#FFF0CE', dark: '#020E22', fold: '#041C40', foldLit: '#5AC0FF' });
  H.move(10, 16, 1, 0, () => H.fill(R.band(-1.02, 1.02), 'rgba(2,14,34,.55)', { blur: 14 })); H.fill(R.band(-.98, .98), '#03183A');
  const rr = rng(21), tone = [['#FF5A3C', '#9A1E0E', '#FFE3C0'], ['#FFF6E4', '#D0A884', '#C2331C'], ['#FFC62E', '#C27400', '#5A2A06'], ['#1FC2A8', '#0A6A66', '#EFFFF6'], ['#2B4BFF', '#0E1E8A', '#FFE08A'], ['#FF8FB0', '#B8346A', '#4A0A2A'], ['#0E2A66', '#040E2C', '#FFD98A'], ['#8A4AF0', '#3E129A', '#FFE9C4']];
  const L = []; let s = 0, last = -1; while (s < R.len * .985 && L.length < 260) { const [i] = R.i(s), Z = R.P[i][1], un = R.w(Z) / DEPTH * TILT, th = (.15 + .16 * rr()) * un; let c = Math.floor(rr() * 8); if (c === last) c = (c + 3) % 8; last = c; L.push([s, Math.min(R.len, s + th), c, -1.04 + rr() * .14, 1.04 - rr() * .14, Math.floor(rr() * 4), un]); s += th; }
  L.reverse().forEach(([s0, s1, c, u0, u1, k], i) => { const [f, dk, ink] = tone[c], d = s1 - s0, p = R.band(u0, u1, s0 + d * .03, s1 - d * .03, 8); H.move(2, 5, 1, 0, () => H.fill(p, 'rgba(2,10,28,.6)')); H.fill(p, f); H.fill(R.band(u0, u1, s0 + d * .03, s0 + d * .3, 6), dk, { alpha: .55 }); H.fill(R.band(u0, u1, s1 - d * .2, s1 - d * .08, 6), '#FFFFFF', { alpha: .34 }); const near = L.length - i < 60; const m = (a, b, q0 = .2, q1 = .82) => H.fill(R.band(a, b, s0 + d * q0, s0 + d * q1, 4), ink); if (!near) { m(u0 + .3, u1 - .3, .4, .62); return; } if (k === 0) { m(u0 + .1, u0 + .15, .06, .94); m(u1 - .15, u1 - .1, .06, .94); m(-.45, .35, .4, .62); } else if (k === 1) { m(u0 + .12, u0 + .3, .06, .94); m(-.3, .5, .32, .48); m(-.3, .2, .6, .72); } else if (k === 2) { m(-.6, .1, .38, .64); m(.5, .54, .06, .94); m(.58, .62, .06, .94); m(.75, .86, .3, .7); } else { m(-.8, -.72, .3, .72); m(-.4, .62, .4, .6); } });
  const b = R.band(-1.04, 1.04); lit(H, R, b, { far: '#FFE9C4', sun: '#FFF9E4', near: '#020E22', foot: .3 });
};
