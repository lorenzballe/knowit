//@ topic: technology
//@ kind: Silhouette
//@ tag: SAVE IT
//@ q: In 1990 the Tower of Pisa is close to falling. In the end engineers save it by digging. Under which side?
//@ head: The side that is higher.
//@ hint: Tap the ground to dig.
//@ sum: They took soil from under the north side, a little at a time. The tower sank back by about a tenth of its lean.
//@ keep: Some things are mended by taking away.
//@ src: Burland and others, Soils and Foundations, 2003
//@ aria: The Leaning Tower of Pisa, black against a pale sun, leaning to the right over dark ground
Due({
  s: {a: 0, up: 0, l0: 0, l1: 0, l2: 0, r0: 0, n: 0}, over: 'IT SINKS BACK', choice: 'the higher side', floor: 0, wait: .7, long: 3000,
  // eight floors of arches, 1000 tall, its foot at 0
  tower(d, h) {
    const {x} = d, k = h / 1000, c = '#FFF6C9'; x.save(); x.scale(k, k); d.box(-172, -170, 344, 176, d.INK); d.box(-182, -178, 364, 20, d.INK, 5); for (let i = 0; i < 7; i++) { const X = -150 + i * 46; d.shape(p => { p.moveTo(X, -14); p.lineTo(X, -108); p.arc(X + 12, -108, 12, Math.PI, 0); p.lineTo(X + 24, -14); }, c); }
    for (let f = 0; f < 6; f++) { const y = -178 - f * 108, w = 158 - f * 3; d.box(-w, y - 106, w * 2, 108, d.INK); d.box(-w - 12, y - 112, w * 2 + 24, 16, d.INK, 5); for (let i = 0; i < 8; i++) { const a = -w + 12 + i * (w * 2 - 24 + 10) / 8; d.shape(p => { p.moveTo(a, y - 12); p.lineTo(a, y - 62); p.arc(a + 12, y - 62, 12, Math.PI, 0); p.lineTo(a + 24, y - 12); }, c); } }
    d.box(-108, -930, 216, 110, d.INK); d.box(-120, -940, 240, 18, d.INK, 5); for (let i = 0; i < 4; i++) { const a = -88 + i * 50; d.shape(p => { p.moveTo(a, -836); p.lineTo(a, -880); p.arc(a + 13, -880, 13, Math.PI, 0); p.lineTo(a + 26, -836); }, c); } d.line([[0, -940], [0, -1000]], 7); d.shape(p => { p.moveTo(3, -1000); p.lineTo(58, -984); p.lineTo(3, -966); }, '#FF3B30'); x.restore();
  },
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), base = d.mix(H - 62, d.bot2 + 5, e), room = base - top, gy = top + room * d.mix(.77, .8, e), th = (gy - top) * .99, cx = W * .45;
    x.save(); x.beginPath(); x.rect(0, 0, W, base); x.clip(); d.disc(W * .5, gy - th * .42, Math.min(W * .42, th * .52)); d.box(0, gy, W, H, d.INK);
    // the tower turns about its own foot
    x.save(); x.translate(cx, gy + 2); x.rotate(.12 + s.a); this.tower(d, th); x.restore();
    const hole = (X, k, w) => { if (k > 0) d.shape(p => { p.moveTo(X - W * w * k, gy + 7); p.quadraticCurveTo(X - W * w * .8 * k, gy + 7 + 26 * k, X, gy + 7 + 26 * k); p.quadraticCurveTo(X + W * w * .8 * k, gy + 7 + 26 * k, X + W * w * k, gy + 7); }, '#FFC400'); }, fw = th * .172; hole(cx - fw * 1.05, s.l0, .05); hole(cx - fw * .5, s.l1, .055); hole(cx - fw * 1.6, s.l2, .045); hole(cx + fw * 1.1, s.r0, .07);
    if (!d.done) for (const X of [W * .14, W * .82]) { const y = gy + (base - gy) * .52; x.strokeStyle = '#fff'; x.lineWidth = 2.5; x.beginPath(); x.arc(X, y, 19, 0, 7); x.stroke(); d.line([[X, y - 8], [X, y + 8]], 3, '#fff'); d.line([[X - 6, y + 2], [X, y + 8], [X + 6, y + 2]], 3, '#fff'); }
    x.restore();
  },
  tap(d, s, X, Y) { if (Y < d.top + (d.H - d.top) * .4 || s.busy) return; if (X > d.W * .5) { s.busy = 1; Kit.haptic('error'); d.to('r0', 1, .25); d.to('a', .08, .5, 'power2.out'); d.hint('The wrong side.'); setTimeout(() => { d.to('a', -s.n * .016, .8, 'elastic.out(1,.5)'); d.to('r0', 0, .5); setTimeout(() => { s.busy = 0; d.hint('Tap the ground to dig.'); }, Kit.calm ? 0 : 650); }, Kit.calm ? 0 : 700); return; } d.to(['l0', 'l1', 'l2'][s.n], 1, .35); s.n++; Kit.haptic('medium'); d.to('a', -s.n * .016, .7, 'power2.out'); if (s.n >= 3) { s.busy = 1; setTimeout(() => d.finish(), Kit.calm ? 0 : 750); } },
  half(d, s) { s.n = 1; s.l0 = 1; s.a = -.016; }, play(d, s) { s.n = 3; s.l0 = s.l1 = s.l2 = 1; s.a = -.048; },
  end(d, s) { s.r0 = 0; s.l0 = s.l1 = s.l2 = 1; return [['a', -.048, .4, 'power2.out', 0], ['up', 1, 1.1, 'power3.inOut', .3]]; }
});
