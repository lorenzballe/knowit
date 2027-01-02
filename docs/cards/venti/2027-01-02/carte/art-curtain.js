//@ topic: art
//@ kind: Silhouette
//@ tag: PULL IT ASIDE
//@ q: Two painters compete. Zeuxis paints grapes so real that birds fly to them. What is Parrhasius hiding behind this curtain?
//@ head: Nothing. The curtain is painted.
//@ hint: Pull the curtain.
//@ hintclass: on-dark
//@ sum: Zeuxis asked him to open it, then admitted he had lost. He had fooled the birds; Parrhasius had fooled a painter.
//@ keep: The best trick is the one you try to open.
//@ src: Pliny the Elder, Natural History, 35.36
//@ aria: A big curtain hanging from a rod, and a painter in a long robe reaching for it
Due({
  s: {k: 0, up: 0, tilt: 0}, over: 'A PAINTING', choice: 'nothing', floor: 78, wait: .5, long: 3000,
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(d.bot, d.bot2 - 4, e), room = floor - top, h = room * d.mix(.93, .8, e), w = d.mix(W * .84, Math.min(W * .56, h * .95), e), cx = d.mix(W * .5, W * .6, e), y0 = top + room * d.mix(.02, .07, e), N = 7;
    x.save(); x.translate(cx, y0); x.rotate(s.tilt * .09); x.translate(-cx, -y0);
    // the frame, which only the end gives away
    if (e > 0) { x.globalAlpha = d.clamp(e * 2); d.box(cx - w / 2 - 15, y0 - 11, w + 30, h * .92 + 24, d.INK, 3); d.box(cx - w / 2 - 6, y0 - 2, w + 12, h * .92 + 6, '#FFC400'); x.globalAlpha = 1; }
    d.box(cx - w / 2, y0, w, h * .92, '#B8006E');
    const fold = (i, c) => { const a = cx - w / 2 + i * w / N, b = w / N, yb = y0 + h * (.9 - (i % 2 ? .012 : 0)); d.shape(p => { p.moveTo(a, y0 + 8); p.bezierCurveTo(a - 2, y0 + h * .3, a + 4, y0 + h * .6, a, yb); p.quadraticCurveTo(a + b / 2, yb + 15, a + b, yb); p.bezierCurveTo(a + b + 4, y0 + h * .6, a + b - 2, y0 + h * .3, a + b, y0 + 8); }, c); };
    x.save(); x.beginPath(); x.rect(cx - w / 2, y0 - 4, w, h * .94); x.clip(); for (let i = 0; i < N; i++) { fold(i, '#FFF6C9'); const a = cx - w / 2 + i * w / N, b = w / N; d.shape(p => { p.moveTo(a + b * .62, y0 + 10); p.bezierCurveTo(a + b * .7, y0 + h * .35, a + b * .52, y0 + h * .6, a + b * .66, y0 + h * .93); p.lineTo(a + b, y0 + h * .93); p.bezierCurveTo(a + b + 4, y0 + h * .6, a + b - 2, y0 + h * .3, a + b, y0 + 10); }, '#FFB3DF'); } x.restore();
    d.box(cx - w / 2 - 14 * (1 - e), y0 - 1, w + 28 * (1 - e), 9, d.INK, 4); for (let i = 0; i <= N; i++) d.disc(d.clamp(cx - w / 2 + i * w / N, cx - w / 2 + 6, cx + w / 2 - 6), y0 + 8, 5.5, d.INK);
    x.restore();
    // who was fooled, and what fools birds
    d.fig('toga', d.mix(W * .22, W * .17, e), floor + 2, room * d.mix(.62, .68, e), {rim: e > .5 ? null : d.c, rimW: 2.4});
    d.box(0, floor, W, d.mix(H, Math.max(0, d.bot2 + 5 - floor), e));
    if (!d.done) d.grip(cx + w * .2 + s.k * W * .22, y0 + h * .46, 'h');
  },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.k0 = s.k; s.n = 0; return; } s.k = d.clamp(s.k0 + (X - from[0]) / (d.W * .3), -1.4, 1); s.tilt = -s.k * .55; if (Math.abs(s.k) > .95) { Kit.haptic('heavy'); return true; } },
  lift(d, s) { d.to('k', 0, .5, 'back.out(2)'); d.to('tilt', 0, .7, 'elastic.out(1,.35)'); },
  half(d, s) { s.k = .6; s.tilt = -.33; },
  end(d, s) { return [['tilt', 0, 1, 'elastic.out(1,.4)', 0], ['up', 1, 1.1, 'power3.inOut', .4]]; }
});
