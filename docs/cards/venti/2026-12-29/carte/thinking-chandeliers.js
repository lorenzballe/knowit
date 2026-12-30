//@ topic: thinking
//@ kind: Silhouette
//@ tag: MEET THE PLAN
//@ q: A Soviet factory is paid by the tonne of chandeliers it makes. What does it make?
//@ head: Heavier and heavier ones.
//@ hint: Pull it down<br>to earn more.
//@ sum: The heavier the chandelier, the better the factory did. “But who needs such a plan?” Nikita Khrushchev asked in June 1959.
//@ keep: When a number becomes the goal, people feed the number.
//@ src: US Congress, 1960
//@ aria: A small chandelier hanging from a ceiling, and a family under it
Due({
  s: {k: 0, up: 0, sway: 0}, over: 'PLAN MET', choice: 'heavier',
  draw(d, s) {
    const {x, W} = d, e = s.up, top = d.mix(d.top + 4, d.top2 + 2, e), floor = d.mix(d.bot, d.bot2, e), room = floor - top, sag = 30 * s.k * s.k, h = d.mix(room * .24, room * 1.02 - sag, s.k), w = h * d.wide('lampadario');
    d.shape(p => { p.moveTo(-9, top - 200); p.lineTo(-9, top); p.quadraticCurveTo(W / 2, top + sag * 2, W + 9, top); p.lineTo(W + 9, top - 200); }, 'rgba(0,0,0,0)');
    d.shape(p => { p.moveTo(-9, top - 9); p.quadraticCurveTo(W / 2, top - 9 + sag * 2, W + 9, top - 9); p.lineTo(W + 9, top); p.quadraticCurveTo(W / 2, top + sag * 2, -9, top); });
    d.box(0, floor, W, 7);
    // light, then the family, then the thing itself
    for (const q of [-.43, 0, .43]) { const r = h * .15; d.disc(W / 2 + q * w, top + sag + h * .305, r * 1.5, 'rgba(255,196,0,.34)'); d.disc(W / 2 + q * w, top + sag + h * .305, r, '#FFC400'); }
    const fh = Math.min(92, room * .27), aside = d.ease(d.clamp((s.k - .42) / .5)); d.fig('belle4', d.mix(W * .5, W - fh * .36, aside), floor + 1, fh, {rim: '#F2F1EC'}); d.fig('belle5', d.mix(W * .3, fh * .16, aside), floor + 1, fh * 1.02, {rim: '#F2F1EC'});
    x.save(); x.translate(W / 2, top + sag); x.rotate(s.sway * .05); x.translate(-W / 2, -top - sag); d.fig('lampadario', W / 2, top + sag + h, h, {rim: '#F2F1EC', rimW: 2}); x.restore();
    if (!d.done) d.grip(W / 2, top + sag + h + 4, 'v');
  },
  drag(d, s, X, Y, from, how) { const room = d.bot - d.top; if (how === 'down') { s.k0 = s.k; return; } s.k = d.clamp(s.k0 + (Y - from[1]) / (room * .62)); if (s.k >= .97) return true; },
  half(d, s) { s.k = .5; },
  end(d, s) { if (!Kit.calm) gsap.fromTo(s, {sway: 1}, {sway: 0, duration: 2.6, ease: 'elastic.out(1,.22)', onUpdate: d.redraw}); return [['k', 1, .5, 'back.out(1.4)', 0], ['up', 1, 1, 'power3.inOut', .3]]; }
});
