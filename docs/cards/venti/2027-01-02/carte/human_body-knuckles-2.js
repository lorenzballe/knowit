//@ topic: human_body
//@ kind: Crowd
//@ tag: WAIT 50 YEARS
//@ q: “Crack your knuckles and you’ll get arthritis,” say his mother, his aunts, then his mother-in-law. How does he find out?
//@ head: He cracks only one hand.
//@ hint: Let the years go by.
//@ hintclass: on-dark
//@ sum: Donald Unger did it for 50 years, left hand only. No arthritis in either. One man proves little, but bigger studies found no link either.
//@ keep: Anyone can warn you. Ask who has checked.
//@ src: Scientific American, 2009
//@ aria: Three big women in black bending over a small boy
Due({
  s: {k: 0, up: 0, b: 0}, over: '50 YEARS LATER', choice: 'one hand only', floor: 134, wait: .5, long: 2900,
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(H - 134, d.bot2 - 4, e), room = floor - top, h = Math.min(room - 46, W * .86), k = s.k;
    x.save(); x.beginPath(); x.rect(0, 0, W, floor + 1); x.clip(); d.disc(W * .5, floor - room * .36, Math.min(W * .46, room * .5), '#FF7A98');
    // the ones who warn him go, one after the other, while he grows
    [['belle2', .2, 1, 1, .3], ['nonna', .82, .98, 0, .55], ['belle3', .9, .92, 0, .86]].forEach(([n, q, m, f, t], i) => { const g = i === 2 && k < .6 ? d.clamp((.55 - k) / .15) : d.clamp((k - t + .22) / .22); if (g < 1) d.fig(n, W * q + (i ? 1 : -1) * g * W * .5, floor + 2, h * m, {flip: !!f, rim: d.c, rimW: 2.5}); });
    const who = k < .3 ? 'ragazzo' : k < .78 ? 'sessanta0' : 'vecchio', mh = d.mix(h * d.mix(.5, .94, d.clamp(k / .45)), room * .86, e); if (e < 1) d.fig(who, W * .5, floor + 2, mh, {alpha: 1 - e, rim: '#FF7A98', rimW: 2.5});
    if (e > 0) { const hh = Math.min(room * .98, W * .62); for (const [q, f, t, u] of [[.27, 0, '36,500', 'cracks'], [.73, 1, 'Hardly', 'any']]) { const Y = floor + 4 + (1 - e) * room; d.fig('mano2', W * q, Y, hh, {flip: !!f}); d.text(t, W * q, Y - hh * .27, hh * .11, {color: '#fff'}); d.text(u, W * q, Y - hh * .16, Math.max(14, hh * .07), {color: '#fff', sans: 1, w: 700}); } }
    x.restore(); d.box(0, floor, W, d.mix(H, Math.max(0, d.bot2 + 5 - floor), e));
    if (!d.done) { const y = H - 86, a = 44, b = W - 44; d.line([[a, y], [b, y]], 3, 'rgba(255,255,255,.5)'); d.line([[a, y], [d.mix(a, b, k), y]], 4, '#fff'); d.grip(d.mix(a, b, k), y, 'h'); d.text(Math.round(k * 50) + (Math.round(k * 50) === 1 ? ' year' : ' years'), 28, top + 30, 28, {align: 'left', color: '#fff'}); d.text(Math.round(k * 36500).toLocaleString('en-US') + ' cracks', W - 28, top + 30, 15, {align: 'right', color: '#fff', sans: 1, w: 700}); }
  },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.k0 = s.k; return; } const w = Math.floor(s.k * 10); s.k = Math.max(s.k, d.clamp(s.k0 + (X - from[0]) / (d.W - 110))); if (Math.floor(s.k * 10) !== w) Kit.haptic('light'); if (s.k > .985) return true; },
  half(d, s) { s.k = .5; }, play(d, s) { s.k = 1; },
  end(d, s) { s.k = 1; return [['up', 1, 1.1, 'power3.inOut', .3]]; }
});
