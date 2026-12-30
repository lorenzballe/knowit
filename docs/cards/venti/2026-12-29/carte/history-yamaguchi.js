//@ topic: history
//@ kind: Silhouette
//@ tag: TAKE HIM HOME
//@ q: Hiroshima, 6 August 1945. Tsutomu Yamaguchi survives the bomb, and gets on a train home. Where is home?
//@ head: Nagasaki.
//@ hint: Drag the train.
//@ sum: Three days after the first, as he told it, he was describing it to his boss when a second flash filled the room. He lived to 93.
//@ keep: Chance keeps no count.
//@ src: ABC News Australia, 2009
//@ aria: A steam train in front of a pale disc of light, leaving a town
const R = 2.1;
Due({
  s: {k: 0, up: 0, two: 0, puff: 0}, over: '9 AUGUST 1945', choice: 'Nagasaki', floor: 84, wait: .8, long: 3200,
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(d.bot, d.bot2 - 4, e), room = floor - top, pan = s.k * R * W, h1 = Math.min(room * .8, W * .7);
    x.save(); x.beginPath(); x.rect(0, 0, W, floor + 1); x.clip();
    d.disc(W * .3 - pan * .8, floor - h1 * .34, h1 * .62); if (s.two > 0) d.disc(W * .5 + (R - s.k * R) * W * .8, floor - h1 * .3, s.two * Math.max(W * .62, h1 * .8));
    // far hills go by slowly, near things faster
    d.shape(p => { p.moveTo(0, floor); const r = d.rnd(11); for (let i = 0; i <= 26; i++) { const X = i * W * .16 - pan * .55, hh = room * (.06 + .22 * Math.sin(i * .72) ** 2 * d.clamp((i - 4) / 3) * d.clamp((17 - i) / 3)); p.lineTo(X, floor - hh); } p.lineTo(W, floor); p.closePath(); }, '#D98F00');
    const house = (X, w, h, t) => d.shape(p => { p.moveTo(X, floor); p.lineTo(X, floor - h); p.lineTo(X - 4, floor - h); p.lineTo(X + w / 2, floor - h - t); p.lineTo(X + w + 4, floor - h); p.lineTo(X + w, floor - h); p.lineTo(X + w, floor); }); const r = d.rnd(7);
    for (let i = 0; i < 5; i++) house(-8 + i * 27 - pan, 20 + r() * 9, 12 + r() * 17, 8 + r() * 6); for (const i of [0, 1, 2, 3, 9, 10, 11, 12, 13]) house(W * R + i * 27 - pan, 20 + r() * 9, 11 + r() * 16, 8 + r() * 6);
    for (let i = 0; i < 9; i++) { const X = W * .93 + i * W * .23 - pan, hh = room * .27; d.line([[X, floor], [X, floor - hh]], 3); d.line([[X - 9, floor - hh + 6], [X + 9, floor - hh + 6]], 2.5); d.line([[X - 7, floor - hh + 13], [X + 7, floor - hh + 13]], 2.5); }
    x.restore();
    // the train, and what it leaves in the air
    const th = Math.min(42, room * .15), tw = th * d.wide('locomotiva'), X = W * .6, out = d.done ? 1 - d.clamp((s.up - .1) * 1.6) : 1, tx = X - (1 - out) * W * 1.2;
    for (let i = 0; i < 7; i++) { const q = ((s.puff + i / 7) % 1), a = s.k > 0 || d.done ? 1 : (i < 3 ? 1 : 0); if (a && out > .02) d.disc(tx + tw * .36 - q * W * .52, floor - th * 1.12 - q * th * 1.1, th * (.16 + q * .34), i % 2 ? '#10100c' : '#10100c'); }
    if (out > .02) { x.save(); x.beginPath(); x.rect(-W, floor - th * 1.2, W * 4, th * 1.2 + 1); x.clip(); d.fig('locomotiva', tx, floor + th * .06, th, {flip: true}); x.restore(); }
    if (d.done && s.two > .2) d.fig('sessanta0', W * .5, floor + 1, room * .3 * d.clamp((s.two - .2) * 2));
    d.box(0, floor, W, 7); if (e < .5) for (let i = -1; i < W / 13 + 2; i++) d.box(i * 13 - (pan % 13), floor + 9, 7, 4);
    if (!d.done) d.grip(X + tw * .1, floor - th * .5 - 46, 'h');
  },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.k0 = s.k; return; } const k = d.clamp(s.k0 + (X - from[0]) / (d.W * .62)); s.puff += Math.abs(k - s.k) * 2.4; s.k = Math.max(s.k, k); if (s.k > .985) return true; },
  half(d, s) { s.k = .5; s.puff = .4; },
  play(d, s) { s.k = 1; },
  end(d, s) { s.k = 1; return [['two', 1, 1.5, 'expo.out', .35], ['up', 1, 1.1, 'power3.inOut', .7]]; }
});
