//@ topic: nature
//@ kind: Silhouette
//@ tag: WIDEN THE SHOT
//@ q: In a famous film, lemmings throw themselves off a cliff together. Why do they do it?
//@ head: The film crew threw them.
//@ hint: Pull the edge<br>of the picture.
//@ sum: “White Wilderness” won an Oscar with that scene. Real lemmings leave when food runs out, and some drown trying to swim across.
//@ keep: Ask what is just outside the frame.
//@ src: Alaska Department of Fish and Game, 2003
//@ aria: A film frame with lemmings falling from a cliff
Due({
  s: {k: 0, up: 0, t: 0}, over: 'THE WHOLE SHOT', choice: 'the crew', floor: 84, wait: .3, long: 2800,
  idle(d, s) { gsap.to(s, {t: 1, duration: 2.6, ease: 'none', repeat: -1, onUpdate: d.redraw}); },
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top + 4, d.top2 + 2, e), bot = d.mix(H - 92, d.bot2, e), room = bot - top, pad = d.mix(16, 0, e), L0 = W * .2, R0 = W * .66, l = d.mix(L0, pad, s.k), r = d.mix(R0, W - pad, s.k), t = d.mix(top + room * .1, top, s.k), b = d.mix(bot - room * .1, bot, s.k), rr = d.mix(16, d.mix(16, 0, e), s.k), E = W * .47, cliff = top + room * .5, sea = bot - room * .14;
    x.save(); x.beginPath(); x.roundRect(l, t, r - l, b - t, rr); x.fillStyle = '#FFF6C9'; x.fill(); x.clip();
    // the sea, the cliff
    d.shape(p => { p.moveTo(E, cliff); p.lineTo(W + 9, cliff - 4); p.lineTo(W + 9, bot + 9); p.lineTo(E - 26, bot + 9); p.lineTo(E - 12, sea); p.lineTo(E - 19, sea - room * .1); p.lineTo(E - 3, cliff + room * .16); p.lineTo(E - 9, cliff + room * .06); p.closePath(); }); d.shape(p => { p.moveTo(-9, bot + 9); p.lineTo(-9, sea); for (let i = 0; i <= 14; i++) { const X = i * W / 26; p.quadraticCurveTo(X - W / 52, sea + 5, X, sea - 1); } p.lineTo(E, bot + 9); }, '#00A843');
    // those that fall, those that wait
    const lh = room * .062, hop = q => { const T = (q + s.t) % 1, X = E + 8 - T * W * .2, Y = cliff - room * .1 * Math.sin(Math.min(1, T * 3.2) * Math.PI * .5) + Math.max(0, T - .16) ** 2 * room * .86; d.fig('lemming', X, Math.min(Y, sea + 20), lh, {flip: false, rot: -T * 3.4}); }; [0, .23, .47, .72].forEach(hop);
    for (let i = 0; i < 3; i++) d.fig('lemming', E + 24 + i * lh * 2.05, cliff + 1, lh * (.94 + i * .05));
    // what the picture leaves out: two men with a crate, and a third with the camera
    const mh = room * .36; d.fig('sessanta0', W * .955, cliff - 2, mh); x.save(); x.translate(W * .8, cliff - mh * .5); x.rotate(-.42); d.box(-mh * .3, -mh * .17, mh * .6, mh * .32, d.INK, 2); x.restore(); d.line([[W * .905, cliff - mh * .62], [W * .83, cliff - mh * .48]], 7); for (const [q, w, a] of [[.735, .3, .5], [.712, .13, 1.1]]) d.fig('lemming', W * q, cliff - mh * w, lh, {rot: a - 1.2});
    d.shape(p => { p.moveTo(-9, bot + 9); p.lineTo(-9, sea - room * .1); p.lineTo(W * .17, sea - room * .09); p.lineTo(W * .215, sea + 4); p.lineTo(W * .23, bot + 9); }); d.fig('belle5', W * .025, sea - room * .09, mh * .96, {}); d.fig('cinepresa', W * .125, sea - room * .09, mh * .9, {flip: true, rim: '#FFF6C9'}); x.restore();
    if (s.k < 1 || !d.done) { x.strokeStyle = d.INK; x.lineWidth = 5; x.beginPath(); x.roundRect(l, t, r - l, b - t, rr); x.stroke(); } if (!d.done) d.grip(r, (t + b) / 2, 'h');
  },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.k0 = s.k; s.side = from[0] < d.W * .4 ? -1 : 1; return; } s.k = d.clamp(s.k0 + s.side * (X - from[0]) / (d.W * .3)); if (s.k > .97) return true; },
  half(d, s) { s.k = .45; s.t = .3; },
  end(d, s) { return [['k', 1, .4, 'power2.out', 0], ['up', 1, 1, 'power3.inOut', .3]]; }
});
