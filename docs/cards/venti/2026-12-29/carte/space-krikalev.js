//@ topic: space
//@ kind: Silhouette
//@ tag: TAKE HIM ROUND
//@ q: In May 1991 Sergei Krikalev leaves the Soviet Union for a space station. Which country does he come back to?
//@ head: Another one.
//@ hint: Drag the station.
//@ hintclass: on-dark
//@ sum: While he was up there, for 311 days, the Soviet Union ended. He landed in Kazakhstan, by then a country of its own.
//@ keep: A country is an agreement. It can end while you are away.
//@ src: Spacefacts, Soyuz TM-12 and TM-13
//@ aria: A space station over a huge black Earth with the letters USSR standing on it
const T = [['U', -23.5], ['S', -8], ['S', 7], ['R', 22]];
Due({
  s: {k: 0, up: 0, land: 0}, over: '25 MARCH 1992', choice: 'another one', floor: 0, wait: .3, long: 3000,
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), base = d.mix(H, d.bot2 + 5, e), room = base - top, R = W * d.mix(.92, .92, e), ey = top + room * d.mix(.66, .74, e) + R, cx = W / 2, P = (a, r) => [cx + Math.sin(a) * r, ey - Math.cos(a) * r];
    x.save(); x.beginPath(); x.rect(0, 0, W, base); x.clip(); const r = d.rnd(5); for (let i = 0; i < 46; i++) d.disc(r() * W, d.top - 8 + r() * room, .7 + r() * 1.1, 'rgba(255,255,255,.75)');
    const oa = a => d.mix(-.235, .235, a), or = R + room * d.mix(.42, .42, e), A = oa(s.k), size = room * .2;
    T.forEach(([t, g], i) => { const a = g * Math.PI / 180 * .82, gone = d.clamp((s.k - (.16 + i * .2)) / .16), [X, Y] = P(a, R - gone * size * 1.1); if (gone < 1) d.text(t, X, Y + 3, Math.min(size * 1.3, W * .24), {color: '#fff', rot: a}); });
    d.disc(cx, ey, R, d.INK);
    x.strokeStyle = 'rgba(255,255,255,.75)'; x.lineWidth = 2; x.setLineDash([1, 8]); x.lineCap = 'round'; x.beginPath(); x.arc(cx, ey, or, -Math.PI / 2 - .5, -Math.PI / 2 + .5); x.stroke(); x.setLineDash([]);
    const [sx, sy] = P(A, or), mh = room * .2 * (1 - e * .1); if (s.land < 1) { x.save(); x.globalAlpha = 1 - s.land; x.translate(sx, sy); x.rotate(A); d.fig('mir', 0, mh / 2, mh, {}); x.restore(); }
    if (s.land > 0) { const ph = room * .5, [lx, ly] = P(.2, R + (1 - s.land) * room * .5); x.save(); x.translate(lx, ly); x.rotate(.2 * s.land); x.save(); x.beginPath(); x.rect(-ph, -ph * 1.2, ph * 2, ph * 1.2 - ph * .175); x.clip(); d.fig('paracadute', 0, 1, ph, {color: '#fff'}); x.restore();
      { const b = ph * .092, t = ph * .2; d.shape(p => { p.moveTo(-b * .5, -t); p.quadraticCurveTo(0, -t * 1.12, b * .5, -t); p.bezierCurveTo(b * .82, -t * .72, b, -t * .4, b, -t * .16); p.quadraticCurveTo(b, 0, b * .72, 0); p.lineTo(-b * .72, 0); p.quadraticCurveTo(-b, 0, -b, -t * .16); p.bezierCurveTo(-b, -t * .4, -b * .82, -t * .72, -b * .5, -t); }, '#fff'); d.disc(0, -t * .5, b * .24, d.INK); } x.restore(); d.text('Kazakhstan', cx, ey - R + room * .17, Math.min(26, room * .11), {color: '#fff', alpha: s.land}); }
    x.restore();
    if (!d.done) { const [gx, gy] = P(A, or - mh * .5 - 21); d.grip(gx, gy, A); d.text('Day ' + Math.round(s.k * 311), cx, ey - R + Math.min(58, room * .15), Math.min(34, room * .095), {color: '#fff'}); }
  },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.k0 = s.k; return; } s.k = Math.max(s.k, d.clamp(s.k0 + (X - from[0]) / (d.W * .66))); if (s.k > .985) return true; },
  half(d, s) { s.k = .5; },
  play(d, s) { s.k = 1; },
  end(d, s) { s.k = 1; return [['up', 1, 1, 'power3.inOut', .15], ['land', 1, 1.8, 'power2.out', .8]]; }
});
