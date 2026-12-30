//@ topic: psychology
//@ kind: Crowd
//@ tag: ADD PEOPLE
//@ q: Alone, a man pulls a rope with a force of 85 kilos. How hard does each one pull in a team of fourteen?
//@ head: Less. About 61 each.
//@ hint: Drag to add people.
//@ hintclass: on-dark
//@ sum: Partly it is timing: they never pull at quite the same instant. Later studies found the rest, people in a group simply try less.
//@ keep: Effort hides in a crowd. Give each person a piece that is theirs.
//@ src: Kravitz & Martin, J. Pers. Soc. Psychol., 1986
//@ aria: One man pulling a rope, with a big number over him
const N = [[1, 85], [7, 65], [14, 61]];
Due({
  s: {k: 0, up: 0, n: 1, kg: 85, tug: 0}, over: '14 PEOPLE', choice: 'less', floor: 134, wait: .3,
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(H - 134, d.bot2 - 4, e), room = floor - top, big = Math.min(room * .4, W * .3);
    d.text(Math.round(s.kg), W * .5 - big * .16, top + big * .86, big, {color: '#fff', align: 'center'}); d.text('kg each', W * .5 + big * .5, top + big * .84, Math.max(14, big * .17), {color: '#fff', align: 'left', sans: 1, w: 700});
    // the rope, and everybody on it: the more, the smaller, in depth
    const n = Math.max(1, s.n), h = Math.min(room * .58, W * .5) * d.mix(1, .6, d.clamp((n - 1) / 13)), w = h * d.wide('tira'), step = Math.min(W * .52, (W - w * .95) / Math.max(1, n - 1)), y = floor - h * .545; x.save(); x.beginPath(); x.rect(0, 0, W, floor + 1); x.clip();
    const X0 = n <= 1.01 ? W * .5 : W * .035 + w * .5; d.line([[-10, y + 3], [n <= 1.01 ? X0 - w * .2 : X0 + (n - 1) * step * .985 - w * .2, y + 3]], 5);
    for (let i = Math.ceil(n) - 1; i >= 0; i--) { const born = d.clamp(n - i), X = X0 + i * step * .985; d.fig(i % 3 === 1 ? 'tirab' : 'tira', X + (1 - born) * W * .5, floor + 2, h * (1 - (i % 4) * .025), {rim: d.c, rimW: 2.2, alpha: born, rot: s.tug * .03 * (i % 2 ? 1 : -1)}); } x.restore();
    d.box(0, floor, W, d.mix(H, Math.max(0, d.bot2 + 5 - floor), e));
    if (!d.done) { const y = H - 86, a = 44, b = W - 44; d.line([[a, y], [b, y]], 3, 'rgba(255,255,255,.55)'); N.forEach(([m], j) => { const X = d.mix(a, b, j / 2); d.disc(X, y, 4.5, '#fff'); d.text(m, X, y - 25, 13.5, {sans: 1, w: 700, color: '#fff'}); }); d.grip(d.mix(a, b, s.k), y, 'h'); }
  },
  at(d, s, j) { if (s.j === j) return; s.j = j; Kit.haptic('light'); d.to('n', N[j][0], .8, 'power2.out'); d.to('kg', N[j][1], .8, 'power2.out'); if (!Kit.calm) gsap.fromTo(s, {tug: 1}, {tug: 0, duration: .7, ease: 'elastic.out(1,.3)', onUpdate: d.redraw}); },
  drag(d, s, X, Y, from, how) { if (Y < d.H - 190) return; s.k = d.clamp((X - 44) / (d.W - 88)); this.at(d, s, s.k < .3 ? 0 : s.k < .8 ? 1 : 2); },
  lift(d, s) { if (s.j === 2) { s.k = 1; return true; } if (s.j === 1) d.to('k', .5, .2); else d.to('k', 0, .2); },
  half(d, s) { s.k = .5; s.n = 7; s.kg = 65; },
  play(d, s) { s.k = 1; s.n = 14; s.kg = 61; },
  end(d, s) { return [['n', 14, .6, 'power2.out', 0], ['kg', 61, .6, 'power2.out', 0], ['up', 1, 1, 'power3.inOut', .25]]; }
});
