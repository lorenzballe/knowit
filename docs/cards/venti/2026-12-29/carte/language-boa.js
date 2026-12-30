//@ topic: language
//@ kind: Crowd
//@ tag: LET TIME PASS
//@ q: Boa Sr was the last person alive who spoke Bo, the language she grew up with. Who did she talk to?
//@ head: The birds.
//@ hint: Pull the sun down.
//@ sum: “They’re the only ones who understand me,” she told the linguist who asked her why. She died in January 2010, in her eighties, and Bo with her.
//@ keep: A language lives between two people.
//@ src: Anvita Abbi, Scientific American, 2023
//@ aria: A crowd of small people under a pale sun, with an old woman among them
const G = [['padre', 1], ['sessanta0', .98], ['famiglia', .98], ['vecchio', .94], ['coppia', .9], ['sessanta1', 1], ['famiglia2', 1], ['padre', .96, 1], ['sessanta0', .94, 1]];
Due({
  s: {k: 0, up: 0, b: 0}, over: 'ONE SPEAKER LEFT', choice: 'the birds', floor: 84, wait: .5, long: 3400,
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(d.bot, d.bot2 - 4, e), room = floor - top, k = d.ease(s.k), r = d.mix(d.mix(room * .13, room * .37, k), room * .46, e), X = d.mix(d.mix(W * .3, W * .5, k), W * .42, e), Y = d.mix(top + room * .18, floor - r * .5, k); this.at = [X, Y];
    x.save(); x.beginPath(); x.rect(0, 0, W, floor + 1); x.clip(); d.disc(X, Y, r);
    const h = Math.min(room * .19, 62), n = this.rnd || (this.rnd = (() => { const q = d.rnd(41); return Array.from({length: 60}, () => q()); })());
    for (let row = 0; row < 3; row++) { const c = [9, 8, 7][row]; for (let i = 0; i < c; i++) { const j = row * 9 + i, gone = d.clamp((s.k - (.06 + n[j] * .78)) / .1), [g, f, fl] = G[(j * 4 + row) % 9], a = 1 - gone; if (a > 0) d.fig(g, W * ((i + .5 + (n[j + 30] - .5) * .5) / c), floor + 2 - (2 - row) * h * .2 + gone * h * .25, h * f * [.72, .84, .98][row], {flip: !!fl, rim: d.c, rimW: 2.2, alpha: a}); } }
    d.fig('anziana', d.mix(W * .5, W * .36, e), floor + 2, d.mix(h * .9, room * .34, e), {flip: true, rim: s.k < .9 ? d.c : null, rimW: 2.2});
    // and then they come
    if (s.b > 0) { const b = 1 - s.b, bh = Math.min(room * .8, W * .5); d.fig('passero', W * .76 + b * W * .7, floor + bh * .27 - b * room * .5, bh, {flip: true, rot: -b * .3}); d.fig('rondine', W * .14 - b * W * .5, top + room * .3 - b * 60, room * .15, {rot: -.5}); d.fig('rondine2', W * .3 - b * W * .6, top + room * .2 - b * 90, room * .13, {rot: .2}); d.fig('colomba2', W * .1 - b * W * .5, floor + 1 - b * room * .4, room * .22, {flip: true}); }
    x.restore(); d.box(0, floor, W, 7);
    if (!d.done) d.grip(X, Y, 'v');
  },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.k0 = s.k; return; } s.k = d.clamp(s.k0 + (Y - from[1]) / ((d.bot - d.top) * .55)); if (s.k > .985) return true; },
  half(d, s) { s.k = .55; }, play(d, s) { s.k = 1; },
  end(d, s) { return [['k', 1, .3, 'power2.out', 0], ['up', 1, 1.1, 'power3.inOut', .4], ['b', 1, 1.5, 'power3.out', 1]]; }
});
