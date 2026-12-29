//@ topic: science
//@ kind: Silhouette
//@ tag: DROP THE CAT
//@ q: A cat falls upside down. There is nothing to push against in the air. How does it turn over?
//@ head: It pushes against itself.
//@ hint: Pull it down.
//@ sum: It bends at the waist and twists its front one way and its back the other, so the two spins cancel out. Its total spin stays at zero.
//@ keep: You can turn round with nothing to lean on.
//@ src: Gregory Gbur, BBC Science Focus, 2020
//@ aria: A huge black cat falling on its back past the windows of a building
Due({
  s: {k: 0, up: 0, ar: 0}, over: 'ON ITS FEET', choice: 'against itself', floor: 84, wait: .4, long: 2800,
  cat(d, X, Y, h, front, back, bend) {
    // two halves of one cat, each turning round the line of the back; between one side and the other you see it from above
    const {x} = d, k = h / 1000, ax = -512; const half = (sy, side) => { const f = Math.cos(sy * Math.PI), c = side < 0; x.save(); x.rotate(side * bend); x.save(); x.scale(1, -f); x.translate(0, -ax); x.beginPath(); x.rect(c ? -900 : -1, -1400, 901, 2800); x.clip(); x.fillStyle = d.INK; x.fill(d.path('gatto')); x.restore();
      x.fillStyle = d.INK; x.beginPath(); const t = 1 - Math.abs(f), m = (a, b) => a + (b - a) * t; if (c) { x.ellipse(-190, -8 * f, m(210, 290), m(112, 165), 0, 0, 7); x.fill(); x.beginPath(); x.ellipse(-452, f * 205, m(80, 128), m(76, 118), 0, 0, 7); } else x.ellipse(180, 0, m(170, 262), m(104, 158), 0, 0, 7); x.fill(); x.restore(); };
    x.save(); x.translate(X, Y); x.scale(k, k); half(front, -1); half(back, 1); x.fillStyle = d.INK; x.beginPath(); x.arc(0, 0, 158 + 24 * Math.min(Math.abs(Math.cos(front * Math.PI)), Math.abs(Math.cos(back * Math.PI))), 0, 7); x.fill(); x.restore();
  },
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(d.bot, d.bot2 - 4, e), room = floor - top, k = s.k, front = d.ease(d.clamp(k / .6)), back = d.ease(d.clamp((k - .36) / .64)), bend = -Math.sin(Math.PI * d.clamp(k * 1.05)) * .3;
    x.save(); x.beginPath(); x.rect(0, 0, W, floor + 1); x.clip();
    // the building it falls past: the windows go up as it goes down
    const go = k * 760, bh = 74, lit = d.rnd(3), L = Array.from({length: 40}, () => lit()), dark = '#00B881'; for (const [X, w] of [[0, W * .15], [W * .85, W * .15]]) { d.box(X, top, w, H, dark); for (let i = -1; i < H / bh + 1; i++) { const Y = i * bh - (go % bh) + 18, j = (i + Math.floor(go / bh) + (X ? 17 : 0)) % 40; if (Y > top - 40) d.box(X + w * .24, Y, w * .52, 40, L[Math.abs(j)] > .55 ? '#FFF6C9' : 'rgba(16,16,12,.16)', 2); } }
    d.box(0, 0, W, top, d.c);
    const R = d.mix(Math.min(room * .4, W * .4), Math.min(room * .5, W * .36), e); d.disc(W / 2, d.mix(top + room * .46, floor - room * .42, e), R);
    const h = d.mix(Math.min(W * .62, room * .66), Math.min(room * .74, W * .5), e), Y = d.mix(top + room * d.mix(.4, .5, k), floor - h * .512 + 2, e); this.cat(d, W * .5, Y, h, front, back, bend * (1 - e)); this.y = Y;
    // the two turns, one against the other
    const a = d.done ? s.ar : 0; if (a > .02) for (const [q, f] of [[-.36, 1], [.33, -1]]) { const X = W * .5 + q * h, y = Y - h * d.mix(.46, .39, e) - (q < 0 ? h * .2 * e : 0), r = h * .12; x.save(); x.globalAlpha = a; x.strokeStyle = d.INK; x.lineWidth = 4.5; x.lineCap = x.lineJoin = 'round'; x.beginPath(); x.ellipse(X, y, r, r * .5, 0, f > 0 ? Math.PI * 1.02 : 0 - .02, f > 0 ? Math.PI * 1.98 : Math.PI + .02, f < 0); x.stroke(); const ex = X + f * r, d1 = f; x.beginPath(); x.moveTo(ex - d1 * 9, y - 5); x.lineTo(ex, y + 3); x.lineTo(ex + d1 * 5, y - 8); x.stroke(); x.restore(); }
    x.restore(); if (e > 0) { d.box(0, floor, W, 7 * e); }
    if (!d.done) d.grip(W / 2, Y, 'v');
  },
  fit(d) { d.path = n => this.p || (this.p = new Path2D(window.SAGOME[n].d)); },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.k0 = s.k; return; } s.k = d.clamp(s.k0 + (Y - from[1]) / 190); if (s.k > .985) return true; },
  half(d, s) { s.k = .5; }, play(d, s) { s.k = 1; },
  end(d, s) { return [['k', 1, .25, 'power2.out', 0], ['up', 1, 1, 'power3.inOut', .25], ['ar', 1, .5, 'power2.out', 1.2]]; }
});
