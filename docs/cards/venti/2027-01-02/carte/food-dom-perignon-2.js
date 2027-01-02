//@ topic: food
//@ kind: Crowd
//@ tag: TOUCH A BOTTLE
//@ q: Champagne, about 1670. In this monk’s cellar the bottles keep blowing up. What is he trying to get rid of?
//@ head: The bubbles.
//@ hint: Touch a bottle.
//@ sum: In spring the wine woke up and made gas. Dom Pérignon did not invent the bubbles: he was probably fighting them.
//@ keep: Today’s fault can be tomorrow’s treasure.
//@ src: Tom Stevenson, GuildSomm
//@ aria: A dark wall of wine bottles, row over row, and a monk with a lamp in front of it
const R = 3, N = 7;
Due({
  s: {up: 0, z: 0, n: 0}, over: 'POP', choice: 'bubbles', floor: 0, wait: .7, long: 3000,
  fit(d, s) { s.b = s.b || Array(R * N).fill(0); },
  bottle(d, X, Y, h, c) { const w = h * .29; d.shape(p => { p.moveTo(X - w * .2, Y - h); p.lineTo(X + w * .2, Y - h); p.lineTo(X + w * .2, Y - h * .7); p.bezierCurveTo(X + w * .22, Y - h * .58, X + w / 2, Y - h * .56, X + w / 2, Y - h * .42); p.lineTo(X + w / 2, Y); p.lineTo(X - w / 2, Y); p.lineTo(X - w / 2, Y - h * .42); p.bezierCurveTo(X - w / 2, Y - h * .56, X - w * .22, Y - h * .58, X - w * .2, Y - h * .7); }, c); d.box(X - w * .27, Y - h * 1.03, w * .54, h * .07, c, 2); },
  geo(d, s, i) { const e = s.up, top = d.mix(d.top, d.top2, e), base = d.mix(d.H, d.bot2 + 5, e), room = (e > 0 ? base : d.H - 78) - top, rh = d.mix((d.H - 78 - d.top) / R, (base - top) / R, e), r = Math.floor(i / N), c = i % N; return {top, base, rh, h: rh * .74, X: d.W * (c + .5) / N, Y: top + rh * (r + .93)}; },
  draw(d, s) {
    const {x, W, H} = d, e = s.up, g0 = this.geo(d, s, 0), {top, base, rh} = g0; x.save(); x.beginPath(); x.rect(0, 0, W, base); x.clip(); d.box(0, top, W, H, d.INK);
    for (let i = 0; i < R * N; i++) { const g = this.geo(d, s, i), b = s.b[i]; if (b < .12) this.bottle(d, g.X, g.Y, g.h, d.c); }
    for (let r = 1; r <= R; r++) d.box(0, top + rh * r - rh * .07, W, 5, '#FFF6C9');
    for (let i = 0; i < R * N; i++) { const b = s.b[i]; if (b < .12) continue; const g = this.geo(d, s, i), rr = d.rnd(50 + i * 7), q = d.ease(d.clamp((b - .1) / .9)), cy = g.Y - g.h * .45; for (let j = 0; j < 9; j++) { const a = rr() * 6.283, l = g.h * (.15 + rr() * .62) * q; d.disc(g.X + Math.cos(a) * l, cy + Math.sin(a) * l * .9 - q * g.h * .08, g.h * (.05 + rr() * .11) * (.5 + q * .5), '#FFF6C9'); } for (let j = 0; j < 4; j++) { const a = rr() * 6.283, l = g.h * (.25 + rr() * .5) * q; x.save(); x.translate(g.X + Math.cos(a) * l, cy + Math.sin(a) * l); x.rotate(a * 2); d.shape(p => { p.moveTo(-g.h * .07, 0); p.lineTo(g.h * .05, -g.h * .07); p.lineTo(g.h * .06, g.h * .05); }, d.c); x.restore(); } }
    // the monk and his lamp
    const mh = d.mix(rh * 1.38, (base - top) * .8, e), mx = W * .5, my = d.mix(H - 78, base - 4, e) + 2; d.fig('monaco', mx, my, mh, {rim: '#FFF6C9', rimW: 3}); { const lx = mx + mh * .25, ly = my - mh * .5, lw = mh * .13; d.box(lx - lw / 2, ly - lw * .6, lw, lw * 1.35, '#FFF6C9', 3); d.box(lx - lw * .34, ly - lw * .42, lw * .68, lw, '#10100c', 1); d.shape(p => { p.moveTo(lx, ly - lw * .36); p.quadraticCurveTo(lx + lw * .36, ly + lw * .2, lx, ly + lw * .5); p.quadraticCurveTo(lx - lw * .36, ly + lw * .2, lx, ly - lw * .36); }, '#FFC400'); } d.line([[mx + mh * .25, my - mh * .6], [mx + mh * .16, my - mh * .64]], 2.5, '#FFF6C9');
    x.restore(); if (e < 1) { x.globalAlpha = 1 - e; d.box(0, H - 78, W, H, d.c); x.globalAlpha = 1; }
  },
  go(d, s, i, delay) { if (s.b[i] > 0) return; s.b[i] = .01; if (Kit.calm) { s.b[i] = 1; return; } gsap.to(s.b, {[i]: 1, duration: .55, ease: 'expo.out', delay, onUpdate: d.redraw}); },
  tap(d, s, X, Y) { let b = -1, bd = 1e9; for (let i = 0; i < R * N; i++) { if (s.b[i] > 0) continue; const g = this.geo(d, s, i), D = Math.hypot(g.X - X, g.Y - g.h * .5 - Y); if (D < bd) { bd = D; b = i; } } if (b < 0) return; Kit.haptic('heavy'); this.go(d, s, b, 0); s.n++; if (s.n === 2) for (const q of [b - 1, b + 1]) if (q >= 0 && q < R * N) this.go(d, s, q, .15); if (s.n >= 3) { for (let i = 0; i < R * N; i++) if (i % 5 !== 2) this.go(d, s, i, .1 + (i * 7 % 11) * .05); setTimeout(() => d.finish(), Kit.calm ? 0 : 900); } },
  half(d, s) { [1, 8, 9, 13].forEach(i => s.b[i] = 1); }, play(d, s) { s.b = s.b.map((v, i) => i % 5 === 2 ? 0 : 1); },
  end(d, s) { return [['up', 1, 1, 'power3.inOut', .4]]; }
});
