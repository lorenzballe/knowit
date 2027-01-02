//@ topic: science
//@ kind: Silhouette
//@ tag: TURN HIM ROUND
//@ q: The 1960s. In space there is nothing to push against. Who can show an astronaut how to turn round?
//@ head: A falling cat.
//@ hint: Try to turn him.
//@ sum: It twists its front one way and its back the other: the spins cancel, and it has turned. NASA helped pay for the study.
//@ keep: Somebody has solved it already. It may have four legs.
//@ src: Gregory Gbur, BBC Science Focus, 2020
//@ aria: An astronaut floating upside down in the black of space
Due({
  s: {a: 0, up: 0, n: 0, cat: 0, turn: 0, ar: 0}, over: 'LIKE THIS', choice: 'a falling cat', floor: 0, wait: .5, long: 3400,
  // in two halves, joined at the waist, like the cat
  astro(d, X, Y, h, rot, tw) {
    const {x} = d, k = h / 1000, w = '#fff', g = '#00E5A0'; x.save(); x.translate(X, Y); x.rotate(rot); x.scale(k, k); const L = (p, q) => d.line(p, q, w);
    x.save(); x.rotate(-tw); L([[-62, 60], [-96, 240], [-70, 410]], 104); L([[62, 60], [118, 220], [150, 390]], 104); d.box(-142, 400, 140, 74, w, 34); d.box(92, 384, 148, 74, w, 34); d.line([[-136, 330], [-22, 340]], 15, d.INK); d.line([[86, 312], [198, 296]], 15, d.INK); x.restore();
    x.save(); x.rotate(tw); d.box(-168, -262, 336, 300, w, 70); d.box(-138, -250, 276, 292, d.INK, 64); d.box(-122, -244, 244, 300, w, 56); L([[-112, -170], [-250, -110], [-318, -240]], 92); L([[112, -170], [252, -80], [356, -30]], 92); d.line([[-286, -152], [-212, -176]], 14, d.INK); d.line([[244, -142], [212, -28]], 14, d.INK); d.disc(0, -350, 150, w); d.box(-104, -408, 208, 138, d.INK, 62); d.box(-76, -388, 66, 26, g, 13); d.box(-62, -150, 124, 76, d.INK, 12); d.disc(-28, -112, 15, '#FF3B30'); d.disc(28, -112, 15, '#FFC400'); x.restore(); x.restore();
  },
  cat(d, X, Y, h, front, back, c) {
    const {x} = d, k = h / 1000, ax = -512, half = (sy, side) => { const f = Math.cos(sy * Math.PI), L = side < 0; x.save(); x.rotate(side * -.16); x.save(); x.scale(1, -f); x.translate(0, -ax); x.beginPath(); x.rect(L ? -900 : -1, -1400, 901, 2800); x.clip(); x.fillStyle = c; x.fill(this.p); x.restore(); x.restore(); };
    this.p = this.p || new Path2D(window.SAGOME['gatto'].d); x.save(); x.translate(X, Y); x.scale(k, k); half(front, -1); half(back, 1); d.disc(0, 0, 172, c); x.restore();
  },
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), base = d.mix(H - 78, d.bot2 + 5, e), room = base - top;
    x.save(); x.beginPath(); x.rect(0, 0, W, base); x.clip(); d.box(0, top - d.mix(4, 0, e), W, H, d.INK); const r = d.rnd(14); for (let i = 0; i < 52; i++) d.disc(r() * W, top + 8 + r() * (room - 14), .8 + r() * 1.4, 'rgba(255,255,255,.85)');
    const cy = top + room * .5, h = d.mix(Math.min(room * .9, W * .86), Math.min(room * .86, W * .5), e), ax = d.mix(W * .5, W * .25, e); this.c = [ax, cy];
    this.astro(d, ax, cy, h, Math.PI * .9 + s.a, d.mix(s.a * .12, .34 * s.turn, e));
    if (s.cat > 0) { const ch = Math.min(room * .78, W * .42), X = W * .72, Y = d.mix(top - ch, cy, s.cat); this.cat(d, X, Y, ch, s.turn, s.turn * .12, d.c);
      if (s.ar > 0) for (const [q, f] of [[-.44, 1], [.46, -1]]) { const X1 = X + q * ch, y = Y + (f > 0 ? -ch * .4 : ch * .36), R = ch * .13; x.save(); x.globalAlpha = s.ar; x.strokeStyle = '#FFC400'; x.lineWidth = 4.5; x.lineCap = x.lineJoin = 'round'; x.beginPath(); x.ellipse(X1, y, R, R * .55, 0, f > 0 ? Math.PI : 0, f > 0 ? Math.PI * 1.95 : Math.PI * .95); x.stroke(); const ex = X1 + f * R, v = f > 0 ? 1 : -1; x.beginPath(); x.moveTo(ex - f * 9, y - 4 * v); x.lineTo(ex, y + 4 * v); x.lineTo(ex + f * 5, y - 8 * v); x.stroke(); x.restore(); } }
    x.restore(); if (!d.done) { const q = s.a + .2; d.grip(ax + Math.cos(q) * h * .38, cy + Math.sin(q) * h * .38, q + Math.PI / 2); }
  },
  drag(d, s, X, Y, from, how) { const a = Math.atan2(Y - this.c[1], X - this.c[0]); if (how === 'down') { s.g = a; s.a0 = s.a; return; } let q = a - s.g; if (q > Math.PI) q -= 6.283; if (q < -Math.PI) q += 6.283; s.a = s.a0 + q * .6; },
  lift(d, s) { if (Math.abs(s.a) < .15) { d.to('a', 0, .3); return; } s.n++; Kit.haptic('warning'); d.to('a', 0, 1, 'elastic.out(1,.4)'); d.tag('HE SPINS BACK'); if (s.n >= 2) setTimeout(() => d.finish(), Kit.calm ? 0 : 800); else d.hint('Try again.'); },
  half(d, s) { s.a = .7; s.n = 1; },
  end(d, s) { return [['a', 0, .3], ['up', 1, 1.1, 'power3.inOut', .2], ['cat', 1, .9, 'power2.out', .9], ['turn', 1, .8, 'power2.inOut', 1.6], ['ar', 1, .4, 'power2.out', 2.2]]; }
});
