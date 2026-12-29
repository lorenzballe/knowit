//@ topic: medicine
//@ kind: Silhouette
//@ tag: PUSH IT
//@ q: 1929. A young doctor wants to prove that a thin tube can reach a living heart. Whose heart does he try?
//@ head: His own.
//@ hint: Push the tube<br>up the arm.
//@ sum: Werner Forssmann slid 65 cm of it up a vein in his left arm, then walked to the X-ray room to show it. A Nobel Prize came in 1956.
//@ keep: The brave step and the reckless one can be the same step.
//@ src: NobelPrize.org, Werner Forssmann
//@ aria: A body in silhouette, a thin white tube going up its left arm
const P = [[132, -592], [128, -640], [121, -690], [112, -745], [98, -788], [74, -806], [46, -806], [24, -792], [12, -768], [8, -742]];
Due({
  s: {k: 0, up: 0, beat: 0}, over: '65 CM', choice: 'his own', floor: 78,

  fit(d) { d.at = t => { const L = []; let sum = 0; for (let i = 1; i < P.length; i++) { sum += Math.hypot(P[i][0] - P[i - 1][0], P[i][1] - P[i - 1][1]); L.push(sum); } let q = t * sum, i = L.findIndex(l => l >= q); if (i < 0) i = L.length - 1; const a = i ? L[i - 1] : 0, f = (q - a) / (L[i] - a); return [d.mix(P[i][0], P[i + 1][0], f), d.mix(P[i][1], P[i + 1][1], f), i]; }; },
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top + 6, d.top2 + 8, e), h = d.mix((d.bot - d.top) * 1.86, (d.bot2 - d.top2) * 1.86, e), floor = top + h, X = W * d.mix(.5, .5, e), k = h / 1000, S = p => [X + p[0] * k, floor + p[1] * k];
    x.save(); if (e > 0) { x.beginPath(); x.rect(0, 0, W, d.mix(H, d.bot2 + 2, e)); x.clip(); } else { x.beginPath(); x.rect(0, 0, W, d.bot + 1); x.clip(); }
    d.fig('corpo', X, floor, h);
    // the heart
    const b = 1 + .1 * s.beat, [hx, hy] = S([14, -716]), r = 34 * k * b; d.shape(p => { p.moveTo(hx, hy + r * 1.05); p.bezierCurveTo(hx - r * 1.5, hy + r * .1, hx - r * 1.05, hy - r * 1.05, hx, hy - r * .35); p.bezierCurveTo(hx + r * 1.05, hy - r * 1.05, hx + r * 1.5, hy + r * .1, hx, hy + r * 1.05); }, '#FF3B30');
    // the vein to follow, and the tube in it
    const n = 60, V = []; for (let i = 0; i <= n; i++) V.push(S(d.at(i / n))); if (!d.done) d.line(V, 2, 'rgba(255,255,255,.55)', [1, 7]); const m = Math.round(n * s.k); const T = V.slice(0, m + 1); T.unshift(S([210, -500]), S([150, -560])); d.line(T, 5, '#fff');
    x.restore(); { const y = d.mix(d.bot, d.bot2 + 2, e); d.box(0, y, W, d.mix(H - d.bot + 1, 6, e)); }
    if (!d.done) { const [gx, gy] = S(d.at(s.k)); d.grip(gx, gy, -1.35 + s.k * -1.2); d.text(Math.round(s.k * 65) + ' cm', 28, top + 44, 32, {align: 'left', color: '#fff'}); }
  },
  drag(d, s, X, Y, from, how) { let best = 0, bd = 1e9; const top = d.top + 6, h = (d.bot - d.top) * 1.86, k = h / 1000; for (let i = 0; i <= 60; i++) { const p = d.at(i / 60), D = Math.hypot(d.W / 2 + p[0] * k - X, top + h + p[1] * k - Y); if (D < bd) { bd = D; best = i / 60; } } if (bd > 90) return; s.k += d.clamp(best - s.k, -.12, .12); if (s.k > .97) return true; },
  half(d, s) { s.k = .5; },
  end(d, s) { s.k = 1; if (!Kit.calm) gsap.to(s, {beat: 1, duration: .18, repeat: 9, yoyo: true, repeatDelay: .32, onUpdate: d.redraw}); return [['up', 1, 1, 'power3.inOut', .35]]; }
});
