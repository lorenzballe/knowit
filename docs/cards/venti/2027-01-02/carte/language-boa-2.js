//@ topic: language
//@ kind: Crowd
//@ tag: FEED THEM
//@ q: In the Andaman Islands an old woman talks every day in a language no one else alive speaks. Who is she talking to?
//@ head: The birds.
//@ hint: Scatter some seed.
//@ sum: “They’re the only ones who understand me,” said Boa Sr. She died in January 2010, in her eighties, and the Bo language with her.
//@ keep: A language needs somebody who answers.
//@ src: Anvita Abbi, Scientific American, 2023
//@ aria: An old woman leaning on a stick in front of a big pale sun, alone
// where each bird lands, how tall, which one, flipped
const B = [[.58, .2, 'passero', 1], [.9, .26, 'colomba2', 0], [.73, .15, 'passero', 1], [.43, .13, 'passero', 1], [.68, .34, 'colomba2', 0], [.97, .15, 'passero', 1]], A = [[.15, .2, 'rondine', -.5], [.85, .12, 'rondine2', .1], [.62, .24, 'rondine', .5]];
Due({
  s: {n: 0, b0: 0, b1: 0, b2: 0, b3: 0, b4: 0, b5: 0, a0: 0, a1: 0, a2: 0, up: 0}, over: 'ONE SPEAKER LEFT', choice: 'the birds', floor: 78, wait: .6, long: 3000,
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(d.bot, d.bot2 - 4, e), room = floor - top, h = d.mix(Math.min(room * .72, W * .78), room * .84, e);
    x.save(); x.beginPath(); x.rect(0, 0, W, floor + 1); x.clip(); d.disc(W * .55, floor - room * .36, Math.min(W * .47, room * .5)); d.fig('anziana', W * .26, floor + 2, h, {flip: true});
    for (const q of s.seed || []) d.disc(q[0] * W, floor - 4 - q[1] * 5, 3, '#FFC400');
    B.forEach(([q, m, n, f], i) => { const t = s['b' + i]; if (t <= 0) return; const g = 1 - t, bh = Math.min(room, W * 1.15) * m * 1.25, foot = n === 'passero' ? bh * .25 : 0; d.fig(n, W * q + g * W * .6, floor + 3 + foot - Math.sin(t * Math.PI) * 20 - g * room * .7, bh, {flip: !!f, rot: -g * .5, rim: '#FFF6C9', rimW: 2}); });
    A.forEach(([q, v, n, r], i) => { const t = s['a' + i]; if (t > 0) d.fig(n, W * q + (1 - t) * W * .7, top + room * v + room * .05 - (1 - t) * 60, room * .11, {rot: r}); });
    x.restore(); d.box(0, floor, W, 7);
  },
  drag(d, s, X, Y, from, how) { const now = Math.floor(X / (d.W / 9)); if (how !== 'down' && now === s.last) return; s.last = now; s.seed = (s.seed || []); const r = d.rnd(1 + s.seed.length * 31 + now); for (let i = 0; i < 4; i++) s.seed.push([d.clamp(X / d.W + (r() - .5) * .12, .42, .98), r()]); if (s.n < 6) { const i = s.n++; d.to('b' + i, 1, 1, 'power2.out', .15); if (i < 3) d.to('a' + i, 1, 1.2, 'power2.out', .3); Kit.haptic('light'); if (s.n === 6) setTimeout(() => d.finish(), Kit.calm ? 0 : 900); } },
  half(d, s) { s.n = 2; s.b0 = s.b1 = s.a0 = 1; s.seed = [[.5, .1], [.62, .5], [.8, .2], [.7, .8]]; }, play(d, s) { s.n = 6; for (let i = 0; i < 6; i++) s['b' + i] = 1; s.a0 = s.a1 = s.a2 = 1; },
  end(d, s) { return [['b0', 1, .3], ['b1', 1, .3], ['b2', 1, .3], ['b3', 1, .3], ['b4', 1, .4], ['b5', 1, .4], ['a0', 1, .4], ['a1', 1, .4], ['a2', 1, .4], ['up', 1, 1.1, 'power3.inOut', .35]]; }
});
