//@ topic: maths
//@ kind: Silhouette
//@ tag: BURN THE NIGHT
//@ q: Paris, 1832. Évariste Galois is 20, and has a duel in the morning. How does he spend his last night?
//@ head: Correcting his maths.
//@ hint: Pull the candle down.
//@ hintclass: on-dark
//@ sum: “I do not have the time,” he wrote in the margin. Shot, he died the next day. His ideas helped found modern algebra.
//@ keep: Write it down while there is still a night.
//@ src: MacTutor, University of St Andrews
//@ aria: The black profile of a young man in front of a tall lit candle, at night
const F = ['x² + px + q', '√5', 'x⁵ − x − 1', 'a + b√2', 'n!', 'x³ = 2'];
Due({
  s: {k: 0, up: 0, t: 0}, over: '30 MAY 1832', choice: 'his maths', floor: 78, wait: .5, long: 3400,
  idle(d, s) { gsap.to(s, {t: 1, duration: 1.6, ease: 'sine.inOut', repeat: -1, yoyo: true, onUpdate: () => { if (!d.done) d.redraw(); }}); },
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(d.bot, d.bot2 - 4, e), room = floor - top, k = s.k, h = d.mix(Math.min(room * .8, W * .78), room * .9, e);
    x.save(); x.beginPath(); x.rect(0, 0, W, floor + 1); x.clip();
    const page = (px, py, a, w, i) => { x.save(); x.translate(px, py); x.rotate(a); d.box(-w / 2, -w * .36, w, w * .72, '#fff', 2); x.strokeStyle = d.INK; x.lineWidth = 1.5; x.strokeRect(-w / 2, -w * .36, w, w * .72); d.text(F[i % 6], 0, 5, 14.5, {max: w * .84}); x.restore(); };
    if (e < 1) { x.globalAlpha = 1 - e; const r = d.rnd(6); for (let i = 0; i < 30; i++) { x.globalAlpha = (1 - k) * (1 - e); d.disc(r() * W, top + r() * room * .7, .9 + r() * 1.3, '#fff'); } x.globalAlpha = 1 - e;
      // the candle is the night: what is left of it, and its light
      const cx = W * .78, full = room * .62, cw = W * .085, lh = d.mix(full, room * .1, k), fy = floor - lh, f = cw * d.mix(.95, 1.08, s.t); this.at = [cx, fy]; d.disc(cx, fy - cw * .8, Math.min(W * .3, room * .24), '#2FB48A'); d.disc(cx, fy - cw * .8, Math.min(W * .17, room * .15), '#FFF6C9'); d.box(cx - cw / 2, fy, cw, lh + 2, '#fff', 3); d.box(cx - cw * .95, floor - 9, cw * 1.9, 10, d.INK, 3); d.line([[cx, fy], [cx, fy - cw * .3]], 3); d.shape(p => { p.moveTo(cx, fy - f * 2.1); p.quadraticCurveTo(cx + f * 1.05, fy - f * .7, cx, fy - f * .18); p.quadraticCurveTo(cx - f * 1.05, fy - f * .7, cx, fy - f * 2.1); }, '#FF7A1A');
      d.fig('uomo', W * .33, floor + 2, h);
      const q = d.rnd(31), n = Math.round(k * 15); for (let i = 0; i < 15; i++) { const px = W * (.3 + q() * .68), py = floor - 10 - q() * room * .07 - Math.floor(i / 5) * 15, a = (q() - .5) * .7; if (i < n) page(px, py, a, Math.max(56, W * .18), i); } x.globalAlpha = 1; }
    if (e > 0) { x.globalAlpha = e; const R = Math.min(W * .4, room * .6), dh = room * .82; d.disc(W / 2, floor - R * .4, R); const q = d.rnd(31); for (let i = 0; i < 16; i++) page(W * (.03 + i * .063), floor - 8 - q() * room * .1, (q() - .5) * .8, Math.max(54, W * .16), i); for (const f of [0, 1]) { const X = W / 2 + (f ? 1 : -1) * dh * .15; d.fig('cilindro', X, floor + 2, dh, {flip: !!f}); x.save(); x.translate(X + (f ? 1 : -1) * dh * .1, floor - dh * .62); x.scale(f ? 1 : -1, 1); x.rotate(-1.45); d.box(0, -2.5, 25, 5, d.INK, 2); d.box(-3, -2, 7, 12, d.INK, 2); x.restore(); } x.globalAlpha = 1; }
    x.restore(); d.box(0, floor, W, d.mix(H, Math.max(0, d.bot2 + 5 - floor), e));
    if (!d.done) d.grip(this.at[0], this.at[1] + 24, 'v');
  },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.k0 = s.k; return; } const w = Math.floor(s.k * 15); s.k = Math.max(s.k, d.clamp(s.k0 + (Y - from[1]) / ((d.bot - d.top) * .5))); if (Math.floor(s.k * 15) !== w) Kit.haptic('light'); if (s.k > .985) return true; },
  half(d, s) { s.k = .5; }, play(d, s) { s.k = 1; },
  end(d, s) { s.k = 1; return [['up', 1, 1.1, 'power3.inOut', .35]]; }
});
