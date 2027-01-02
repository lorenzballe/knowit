//@ topic: history
//@ kind: Silhouette
//@ tag: TURN HIM ROUND
//@ q: Nobody can ride this horse: something scares him. A boy sees what it is, and turns him round. What was it?
//@ head: His own shadow.
//@ hint: Turn the horse.
//@ sum: Facing the sun, he could not see it. The boy stroked him, jumped on and rode: Alexander, on Bucephalus.
//@ keep: Before you push harder, look at what the other one sees.
//@ src: Plutarch, Life of Alexander, 6
//@ aria: A black horse rearing in front of a huge dark shadow of himself, with the sun low behind him
Due({
  s: {k: 0, up: 0, calm: 0}, over: 'FACING THE SUN', choice: 'his shadow', floor: 78, wait: .5, long: 3000,
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(d.bot, d.bot2 - 4, e), room = floor - top, h = d.mix(Math.min(room * .6, W * .62), room * .86, e), t = Math.cos(s.k * Math.PI), X = W * d.mix(.4, .46, e);
    x.save(); x.beginPath(); x.rect(0, top - 6, W, floor - top + 7); x.clip();
    d.disc(W * d.mix(.1, .14, e), floor - room * d.mix(.2, .32, e), d.mix(room * .2, room * .4, e));
    // the shadow stands up on the right, whichever way he looks
    const q = Math.abs(t) < .34 ? .34 * (t < 0 ? -1 : 1) : t, sh = h * d.mix(d.mix(1.5, 1.2, s.k), 1.12, e), SX = X + h * d.mix(.2, .1, e); x.save(); x.translate(SX, floor); x.transform(1, 0, d.mix(-.62, -.5, e), 1, 0, 0); x.globalAlpha = d.mix(1, .8, e); if (s.calm < .5) { x.scale(q, 1); d.fig('rampante', 0, 3, sh, {flip: true, color: '#C77F00'}); } else d.fig('cavaliere', 0, 3, sh, {color: '#D98F00'}); x.restore();
    if (s.calm < 1) { x.save(); x.globalAlpha = 1 - s.calm; x.translate(X, floor); x.scale(q, 1); d.fig('rampante', 0, 3, h, {flip: true, rot: -.1 * (1 - s.k)}); x.restore(); d.fig('ragazzo', W * d.mix(.83, .1, d.ease(s.k)), floor + 2, h * .62, {flip: s.k < .5, alpha: 1 - s.calm, rim: '#FFF6C9', rimW: 2.4}); }
    if (s.calm > 0) d.fig('cavaliere', X, floor + 2, h, {alpha: s.calm});
    x.restore(); d.box(0, floor, W, 7);
    if (!d.done) d.grip(X + t * h * .2, floor - h * .42, 'h');
  },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.k0 = s.k; return; } s.k = d.clamp(s.k0 + Math.abs(X - from[0]) / (d.W * .46)); if (s.k > .985) return true; },
  lift(d, s) { d.to('k', 0, .5, 'back.out(1.4)'); },
  half(d, s) { s.k = .3; }, play(d, s) { s.k = 1; },
  end(d, s) { s.k = 1; return [['calm', 1, .5, 'power2.inOut', .35], ['up', 1, 1.1, 'power3.inOut', .5]]; }
});
