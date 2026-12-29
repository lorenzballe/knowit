//@ topic: art
//@ kind: Crowd
//@ tag: HOLD THE SHUTTER
//@ q: Paris, 1838. Louis Daguerre photographs a street full of people. Why does only one man show up?
//@ head: He was the one who stood still.
//@ hint: Hold it open.
//@ sum: The plate took several minutes, and whoever moved left no trace. He had stopped to have his boots cleaned: the bootblack is a blur.
//@ keep: A picture shows what stayed, not what was there.
//@ src: City of Paris, 2026
//@ aria: A street full of carriages and people in front of old houses
const M = [['calesse', .1, .16, .5, 1], ['carrozza', .72, -.12, .46, 0], ['belle2', .2, .07, .4, 0], ['belle4', .52, -.06, .41, 0], ['belle5', .64, .08, .4, 1], ['cilindro', .86, -.07, .43, 0], ['belle3', .98, .06, .4, 1], ['belle1', .4, -.08, .39, 0], ['belle0', .06, .09, .41, 1], ['nonna', 1.1, -.05, .4, 0], ['coppia', .8, .04, .37, 0]];
Due({
  s: {z: 0, up: 0, t: 0}, over: 'SEVERAL MINUTES LATER', choice: 'stood still', floor: 96, wait: .2, long: 2600,
  idle(d, s) { gsap.to(s, {t: '+=60', duration: 60, ease: 'none', repeat: -1, onUpdate: () => { if (!d.done) d.redraw(); }}); },
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2 + 2, e), floor = d.mix(d.bot, d.bot2 - 4, e), room = floor - top, z = s.z;
    x.save(); x.beginPath(); x.rect(0, 0, W, floor + 1); x.clip(); if (z > 0) { x.globalAlpha = z; d.box(0, top, W, H, '#FFF6C9'); x.globalAlpha = 1; }
    // the houses of the boulevard: tall windows, slate roofs, chimneys
    const r = d.rnd(5), far = '#C9007F', pane = z > .5 ? '#FFF6C9' : d.c; let X = -14; while (X < W + 10) { const w = 50 + r() * 26, h = room * (.66 + r() * .2), rh = room * .1; d.shape(p => { p.moveTo(X, floor); p.lineTo(X, floor - h); p.lineTo(X + 6, floor - h - rh); p.lineTo(X + w - 6, floor - h - rh); p.lineTo(X + w, floor - h); p.lineTo(X + w, floor); }, far); d.box(X + w * .2, floor - h - rh - 13, 9, 15, far); d.box(X + w * .62, floor - h - rh - 9, 13, 11, far); x.save(); x.globalAlpha = .5; const c = w > 62 ? 4 : 3; for (let q = 0; q < 4; q++) for (let i = 0; i < c; i++) d.box(X + 9 + i * (w - 18) / c + 2, floor - h + 12 + q * h * .2, (w - 18) / c - 5, h * .125, pane); x.restore(); X += w + 1.5; }
    // whoever moves: at first a figure, then a streak, then nothing
    if (z < 1) for (const [n, p0, v, hh, f] of M) { const n1 = z > .02 ? 6 : 1, h = room * hh * (n === 'calesse' || n === 'carrozza' ? .82 : 1); for (let i = 0; i < n1; i++) { const u = (((p0 + v * s.t * .32 + v * z * i * .5) % 1.5) + 1.5) % 1.5 - .25; d.fig(n, W * u, floor + 2, h, {flip: !!f, alpha: (n1 > 1 ? .34 : 1) * (1 - z) ** 1.2}); } }
    // and the one who does not
    const h = room * d.mix(.42, .5, e), mx = W * .34; d.fig('cilindro', mx, floor + 1, h, {flip: false, rim: z < .4 ? d.c : null, rimW: 2.4}); for (const q of z > .3 ? [-3.5, 0, 3.5] : [0]) d.fig('accucciato', mx - h * .42 + q * z, floor + 1, h * .56, {flip: true, rim: z < .3 ? d.c : null, rimW: 2.4, alpha: z > .3 ? d.mix(.5, .2, z) : 1}); d.box(mx - h * .19, floor - h * .07, h * .16, h * .08);
    x.restore(); d.box(0, floor, W, d.mix(H, Math.max(0, d.bot2 + 5 - floor), e));
    if (!d.done) { const Y = H - 47, R = 27; d.disc(W * .53, Y, R + 6, 'rgba(255,255,255,.28)'); d.disc(W * .53, Y, R - (s.held ? 4 : 0), '#fff'); x.strokeStyle = d.c; x.lineWidth = 6; x.lineCap = 'round'; x.beginPath(); x.arc(W * .53, Y, R + 3, -Math.PI / 2, -Math.PI / 2 + z * Math.PI * 2); if (z > .01) x.stroke(); }
  },
  press(d, s) { s.held = true; Kit.haptic('light'); if (Kit.calm) { s.z = 1; return; } gsap.to(s, {z: 1, duration: 2.4 * (1 - s.z), ease: 'none', overwrite: 'auto', onUpdate: d.redraw, onComplete: () => d.finish()}); },
  lift(d, s) { s.held = false; if (s.z >= 1) return true; d.to('z', 0, .5, 'power2.out'); },
  half(d, s) { s.z = .34; }, play(d, s) { s.z = 1; },
  end(d, s) { s.z = 1; return [['up', 1, 1, 'power3.inOut', .15]]; }
});
