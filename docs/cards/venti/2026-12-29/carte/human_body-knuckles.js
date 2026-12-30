//@ topic: human_body
//@ kind: Silhouette
//@ tag: CRACK THEM
//@ q: A doctor cracks the knuckles of one hand for 50 years, and almost never the other’s. What happens to them?
//@ head: Nothing.
//@ hint: Tap a knuckle.
//@ hintclass: on-dark
//@ sum: At least 36,500 cracks on the left, and no arthritis in either hand. One man proves little, but studies of hundreds found no link either.
//@ keep: Before you believe a warning, ask how anyone knows.
//@ src: Scientific American, 2009
//@ aria: A large open hand in black, its knuckles marked
const K = [[-108, -505], [2, -528], [118, -498], [212, -420], [-226, -330]], C = [2, 730, 7300, 18250, 36500], Y = ['the first day', 'after a year', 'after 10 years', 'after 25 years', 'after 50 years'];
Due({
  s: {n: 0, up: 0, b: 0, at: 1, num: 0}, over: 'LEFT AND RIGHT', choice: 'nothing', floor: 0,
  draw(d, s) {
    const {x, W, H} = d, e = s.up, base = d.mix(H + 4, d.bot2 + 4, e), h0 = Math.min((H - d.top) * .96, W * 1.2), h = d.mix(h0, Math.min((d.bot2 - d.top2) * .98, W * .6), e), w = h * d.wide('mano2'), X = d.mix(W * .56, W * .26, e);
    d.fig('mano2', X, base, h); if (e > 0) { const X2 = d.mix(W * 1.6, W * .74, e); d.fig('mano2', X2, base, h, {flip: true}); for (const [q, t, u] of [[X, '36,500', 'cracks'], [X2, 'Hardly', 'any']]) { d.text(t, q, base - h * .29, h * .1, {color: '#fff', alpha: e}); d.text(u, q, base - h * .19, Math.max(12, h * .062), {color: '#fff', alpha: e, sans: 1, w: 700}); } }
    const k = h / 1000; if (!d.done) K.forEach((p, i) => { const X1 = X + p[0] * k, Y1 = base + p[1] * k; x.strokeStyle = '#fff'; x.lineWidth = 2.5; x.beginPath(); x.arc(X1, Y1, 12, 0, 7); x.stroke(); d.disc(X1, Y1, 4.5, '#fff'); if (i === s.at && s.b > 0 && s.b < 1) { for (let j = 0; j < 10; j++) { const a = j / 10 * 6.283, r0 = 18 + s.b * 12, r1 = r0 + 20 * (1 - s.b); d.line([[X1 + Math.cos(a) * r0, Y1 + Math.sin(a) * r0], [X1 + Math.cos(a) * r1, Y1 + Math.sin(a) * r1]], 4, '#fff'); } } });
    if (s.num > 0 && !d.done) { const t = Math.round(s.num).toLocaleString('en-US'); d.text(t, 27, d.top + 30, 34, {align: 'left', color: '#fff'}); d.text(Y[Math.max(0, s.n - 1)], 28, d.top + 49, 13.5, {align: 'left', color: '#fff', sans: 1, w: 700}); }
  },
  tap(d, s, X, Y0) { const h = Math.min((d.H - d.top) * .96, d.W * 1.2), k = h / 1000; let best = -1, bd = 60; K.forEach((p, i) => { const D = Math.hypot(d.W * .56 + p[0] * k - X, d.H + 4 + p[1] * k - Y0); if (D < bd) { bd = D; best = i; } }); if (best < 0) best = s.n % 5; s.at = best; s.b = .01; d.to('b', 1, .45); Kit.haptic('medium'); d.to('num', C[s.n], .5); s.n++; if (s.n >= 5) { setTimeout(() => d.finish(), Kit.calm ? 0 : 900); } },
  half(d, s) { s.n = 3; s.num = 7300; s.b = .4; s.at = 1; },
  end(d, s) { return [['up', 1, 1, 'power3.inOut', .1]]; }
});
