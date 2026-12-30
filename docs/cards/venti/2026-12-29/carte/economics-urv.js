//@ topic: economics
//@ kind: Silhouette
//@ tag: LET TIME PASS
//@ q: Brazil, 1994. Prices rise by almost half every month. How does the government stop them?
//@ head: With money that doesn’t exist.
//@ hint: Slide the months.
//@ sum: More and more prices were also shown in “URV”, a unit that stayed still. On 1 July 1994 it became a true currency, the real, and inflation fell.
//@ keep: Money works when people trust it to be the same tomorrow.
//@ src: Banco Central do Brasil, 2019
//@ aria: Two price tags, a black one whose number grows and a white one that stays at 1
const M = [['Mar', 647.5], ['Apr', 931.05], ['May', 1323.92], ['Jun', 1908.68], ['Jul', 2750]];
Due({
  s: {k: 0, up: 0, fall: 0, sw: 0}, over: '1 JULY 1994', choice: 'a new money', floor: 128, wait: .5, long: 2900,
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(H - 132, d.bot2, e), room = floor - top, i = Math.min(3, Math.floor(s.k * 4)), f = s.k * 4 - i, val = d.mix(M[i][1], M[i + 1][1], f), g = (val - 647.5) / 2102.5;
    const tag = (X, w, h, len, c, ink, big, small, rot, dy = 0) => { x.save(); x.translate(X, top + 4); x.rotate(rot); d.line([[0, 0], [0, len + dy + 4]], 2.5); x.translate(0, len + dy); const q = w * .24; d.shape(p => { p.moveTo(-w / 2 + q, 0); p.lineTo(w / 2 - q, 0); p.lineTo(w / 2, q); p.lineTo(w / 2, h - 8); p.quadraticCurveTo(w / 2, h, w / 2 - 8, h); p.lineTo(-w / 2 + 8, h); p.quadraticCurveTo(-w / 2, h, -w / 2, h - 8); p.lineTo(-w / 2, q); p.closePath(); }, c); d.disc(0, q * .62, Math.max(4, w * .045), d.c); d.text(big, 0, h * .66, w * .235, {color: ink, max: w * .86}); d.text(small, 0, h * .66 + Math.max(16, w * .15), Math.max(12.5, w * .088), {color: ink, sans: 1, w: 700}); x.restore(); };
    const fmt = v => v.toLocaleString('en-US', {minimumFractionDigits: 2, maximumFractionDigits: 2}), bw = d.mix(W * .36, W * .56, g), bh = bw * 1.02;
    const sw = d.mix(W * .27, Math.min(W * .48, room * .78), e), whiteX = d.mix(W * .82, W * .5, e);
    d.box(0, top, W, 6);
    if (s.fall < 1) { x.save(); x.beginPath(); x.rect(0, 0, W, d.mix(H, floor + 7, e)); x.clip(); tag(W * d.mix(.27, .33, g), bw, bh, room * .1, d.INK, d.c, fmt(val), 'cruzeiros reais', s.sw * .02 + s.fall * .3, s.fall * room * 1.6); x.restore(); }
    tag(whiteX, sw, sw * 1.02, room * d.mix(.17, .13, e), '#fff', d.INK, e > .5 ? '1' : '1', e > .5 ? 'real' : 'URV', 0);
    const ph = room * d.mix(.3, .42, e); d.fig('belle2', W * d.mix(.3, .1, e), floor + 1, ph, {flip: e > .5}); d.fig('belle1', W * d.mix(.42, .9, e), floor + 1, ph * .98, {flip: e < .5}); d.box(0, floor, W, 7);
    if (!d.done) { const y = H - 92, a = 40, b = W - 40; d.line([[a, y], [b, y]], 4); M.forEach(([m], j) => { const X = d.mix(a, b, j / 4); d.disc(X, y, 5, d.INK); d.text(m, X, y + 31, 13, {sans: 1, w: 700}); }); d.grip(d.mix(a, b, s.k), y, 'h'); }
  },
  drag(d, s, X, Y, from, how) { if (Y < d.H - 190) return; s.k = d.clamp((X - 40) / (d.W - 80)); if (how === 'move' && s.k > .985) return true; },
  half(d, s) { s.k = .5; },
  play(d, s) { s.k = 1; },
  end(d, s) { s.k = 1; return [['fall', 1, .8, 'power2.in', .15], ['up', 1, 1.1, 'power3.inOut', .5]]; }
});
