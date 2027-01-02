//@ topic: psychology
//@ kind: Silhouette
//@ tag: TAKE IT OFF
//@ q: A make-up artist paints a scar on her, then secretly wipes it off. She meets a stranger. What does she notice?
//@ head: Stares at a scar that is gone.
//@ hint: Rub the scar away.
//@ hintclass: on-dark
//@ sum: In a 1980 study nearly everyone said the stranger was uneasy with their scar. There was none. They saw what they expected to see.
//@ keep: Check that it is there before you read it in others.
//@ src: Kleck & Strenta, J. Pers. Soc. Psychol., 1980
//@ aria: The black profile of a woman with a long white scar on her cheek
const C = [[128, -742], [104, -696], [132, -654], [106, -608], [120, -562]];
Due({
  s: {k: 0, up: 0, hx: 0, hy: 0}, over: 'NOTHING THERE', choice: 'he is uneasy', floor: 0, wait: .45, long: 2900,
  scar(d, X, Y, h, cut, a) { const {x} = d, P = C.map(p => [X + p[0] * h / 1000, Y + p[1] * h / 1000]); x.save(); x.globalAlpha *= a; const n = P.length - 1; for (let i = 0; i < n; i++) { const q = (i + .5) / n; if (q < cut) continue; d.line([P[i], P[i + 1]], Math.max(5, h * .017), '#fff'); const mx = (P[i][0] + P[i + 1][0]) / 2, my = (P[i][1] + P[i + 1][1]) / 2; d.line([[mx - h * .035, my - h * .008], [mx + h * .035, my + h * .008]], Math.max(3.5, h * .011), '#fff'); } x.restore(); return P; },
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), base = d.mix(H + 2, d.bot2 + 1, e), h = d.mix(Math.min((H - d.top) * .98, W * 1.16), Math.min((d.bot2 - d.top2) * .97, W * .6), e), X = d.mix(W * .47, W * .27, e);
    x.save(); x.beginPath(); x.rect(0, 0, W, base); x.clip(); d.disc(d.mix(W * .66, W * .5, e), base - h * d.mix(.56, .5, e), d.mix(h * .38, h * .45, e), '#B98AFF');
    d.fig('profilo', X, base, h); if (e > 0) d.fig('uomo', W * d.mix(1.5, .77, e), base, h * .94, {flip: true});
    const P = this.scar(d, X, base, h, s.k, 1); if (e > .5) { x.globalAlpha = (e - .5) * 2; d.line(C.map(p => [X + p[0] * h / 1000, base + p[1] * h / 1000]), 2.5, '#fff', [1, 7]); x.globalAlpha = 1; } x.restore();
    if (e > 0) d.box(0, base - 1, W, 6 * e);
    if (!d.done) { const i = Math.min(C.length - 1, s.k * (C.length - 1)), j = Math.floor(i), f = i - j, a = P[j], b = P[Math.min(j + 1, C.length - 1)]; this.g = [d.mix(a[0], b[0], f), d.mix(a[1], b[1], f)]; d.grip(this.g[0], this.g[1], 'v', 17); }
  },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.k0 = s.k; return; } const h = Math.min((d.H - d.top) * .98, d.W * 1.16); s.k = Math.max(s.k, d.clamp(s.k0 + Math.abs(Y - from[1]) / (h * .19))); if (s.k > .985) return true; },
  half(d, s) { s.k = .5; }, play(d, s) { s.k = 1; },
  end(d, s) { s.k = 1.01; return [['up', 1, 1.1, 'power3.inOut', .25]]; }
});
