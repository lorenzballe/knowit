//@ topic: nature
//@ kind: Silhouette
//@ tag: SWIM WITH HER
//@ q: July 2018, off Canada. An orca’s calf dies soon after it is born. What does the mother do?
//@ head: She carries it for 17 days.
//@ hint: Lift it up, and go on.
//@ sum: Tahlequah kept it at the surface for 1,600 kilometres. The scientists who follow her called it a tour of grief.
//@ keep: Letting go takes the time it takes.
//@ src: Center for Whale Research, 2018
//@ aria: A black orca at the surface, and her small calf sinking in front of her
Due({
  s: {k: 0, up: 0, sink: 0}, over: '17 DAYS', choice: 'she carries it', floor: 0, wait: .5, long: 3200,
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), base = d.mix(H + 2, d.bot2 + 4, e), room = base - top, sea = top + room * d.mix(.47, .5, e), w = d.mix(Math.min(W * .92, (H - 62 - sea) * 2.15), Math.min(W * .8, room * 1.55), e), h = w / 1, pan = s.k * W * 5, bob = Math.sin(s.k * 26) * 5;
    x.save(); x.beginPath(); x.rect(0, 0, W, base); x.clip();
    d.disc(W * .5, sea, d.mix(Math.min(W * .33, room * .36), Math.min(W * .34, room * .5), e));
    d.shape(p => { p.moveTo(-5, base + 9); p.lineTo(-5, sea); const n = 9; for (let i = -1; i <= n + 1; i++) { const a = i * W / n - (pan * .5 % (W / n)), b = W / n; p.quadraticCurveTo(a + b * .25, sea - 9, a + b * .5, sea); p.quadraticCurveTo(a + b * .75, sea + 9, a + b, sea); } p.lineTo(W + 5, base + 9); }, '#009A3B');
    // the mother, her head up, and the calf on it
    const fh = h * .48, l = d.ease(d.clamp(s.k / .14)), X = W * d.mix(.33, .42, l), Y = sea + fh * d.mix(.68, .56, l) + bob; x.save(); x.translate(X, Y); x.rotate(-.1); d.fig('orca', 0, fh * .5, fh, {flip: true}); x.restore();
    const cf = fh * .4, cx = d.mix(W * .84, X + w * .4, l), cy = d.mix(sea + fh * .86, Y - fh * .42, l), turn = d.mix(.95, .2, l); x.save(); x.translate(cx, cy); x.rotate(turn); d.fig('orca', 0, cf * .5, cf, {flip: true, rim: '#FFF6C9', rimW: 2.4}); x.restore();
    x.strokeStyle = '#00D451'; x.lineWidth = 3.5; x.lineCap = 'round'; const r = d.rnd(8); for (let i = 0; i < 12; i++) { const q = ((r() * W * 1.6 - pan * (.5 + r() * .5)) % (W * 1.3) + W * 1.3) % (W * 1.3) - W * .15, yy = sea + room * (.28 + r() * .24), l = 16 + r() * 26; if (yy > base - (d.done ? 8 : 74)) continue; x.beginPath(); x.moveTo(q, yy); x.quadraticCurveTo(q + l / 2, yy - 6, q + l, yy); x.stroke(); }
    if (!d.done) { d.box(0, H - 62, W, 70, '#00D451'); d.text('Day ' + Math.max(1, Math.round(s.k * 17)), 28, top + 34, 34, {align: 'left'}); d.grip(X - w * .04, Y + 4, 'one'); } x.restore();
  },
  fit(d) { d.one = true; },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.k0 = s.k; return; } const was = Math.round(s.k * 17); s.k = Math.max(s.k, d.clamp(s.k0 + (X - from[0]) / (d.W * .8))); if (Math.round(s.k * 17) !== was) Kit.haptic('selection'); if (s.k > .985) return true; },
  half(d, s) { s.k = .5; }, play(d, s) { s.k = 1; },
  end(d, s) { s.k = 1; return [['up', 1, 1.2, 'power3.inOut', .3]]; }
});
