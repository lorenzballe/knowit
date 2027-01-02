//@ topic: economics
//@ kind: Silhouette
//@ tag: STOP THE PRICE
//@ q: Brazil, 1994. This loaf costs more every time you look. What do you write on the tag to make it stop?
//@ head: A currency that isn’t there yet.
//@ hint: Hang the white tag on the loaf.
//@ sum: In a “URV”, worth about a dollar, with no coins and no notes, prices stood still. In July it became the real, and inflation fell.
//@ keep: Money works when people trust it to be the same tomorrow.
//@ src: Banco Central do Brasil, 2019
//@ aria: A huge loaf of bread with a black price tag whose number keeps rising, and a white tag below it
Due({
  s: {p: 0, tx: 0, ty: 0, up: 0, on: 0}, over: 'IT STAYS STILL', choice: 'money nobody has', floor: 84, wait: .5, long: 2900,
  idle(d, s) { gsap.to(s, {p: 1, duration: 7, ease: 'none', repeat: -1, onUpdate: () => { if (!d.done) d.redraw(); }}); },
  geo(d, s) { const e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(d.bot, d.bot2 - 4, e), room = floor - top, w = d.W * d.mix(.9, .86, e), h = Math.min(room * d.mix(.4, .6, e), w * .5), y = d.mix(top + room * .5, floor + 1, e); return {top, floor, room, w, h, y, cx: d.W / 2}; },
  tag(d, X, Y, w, c, k, t, u) { const {x} = d, h = w * .74; x.save(); x.translate(X, Y); x.rotate(-.05); d.shape(p => { p.moveTo(-w * .26, 0); p.lineTo(w * .26, 0); p.lineTo(w / 2, h * .26); p.lineTo(w / 2, h); p.lineTo(-w / 2, h); p.lineTo(-w / 2, h * .26); }, c); d.disc(0, h * .15, w * .045, k); if (t) { d.text(t, 0, h * (u ? .64 : .7), w * .27, {color: k, max: w * .86}); if (u) d.text(u, 0, h * .9, Math.max(14, w * .115), {color: k, sans: 1, w: 700, max: w * .9}); } else { d.text('?', 0, h * .78, w * .42, {color: k}); } x.restore(); },
  draw(d, s) {
    const {x, W} = d, e = s.up, g = this.geo(d, s), {floor, w, h, y, cx} = g, L = cx - w / 2;
    // the loaf
    d.shape(p => { p.moveTo(L + w * .07, y); p.bezierCurveTo(L - w * .05, y - h * .25, L - w * .02, y - h * .78, L + w * .2, y - h * .92); p.bezierCurveTo(L + w * .4, y - h * 1.04, L + w * .6, y - h * 1.04, L + w * .8, y - h * .92); p.bezierCurveTo(L + w * 1.02, y - h * .78, L + w * 1.05, y - h * .25, L + w * .93, y); }); for (let i = 0; i < 4; i++) { const X = L + w * (.2 + i * .185); d.shape(p => { p.moveTo(X, y - h * .58); p.quadraticCurveTo(X + w * .03, y - h * .9, X + w * .12, y - h * .96); p.quadraticCurveTo(X + w * .085, y - h * .74, X, y - h * .58); }, '#FFF6C9'); }
    if (e < 1) d.box(0, y, W, 7 * (1 - e));
    const tw = d.mix(Math.min(W * .36, g.room * .36), Math.min(W * .36, h * .78), e), ax = cx, ay = y - h * d.mix(.5, .7, e), m = d.ease(d.clamp(s.p * 1.02)), price = 647.5 * Math.pow(2750 / 647.5, m);
    if (s.on < 1) { x.save(); x.globalAlpha = 1 - s.on; this.tag(d, ax, ay + s.on * 120, tw * 1.06, d.INK, '#FFE600', price.toLocaleString('en-US', {maximumFractionDigits: 0}), 'cruzeiros reais'); x.strokeStyle = '#FFE600'; x.lineWidth = 3; x.save(); x.translate(ax, ay + s.on * 120); x.rotate(-.05); const a = tw * 1.06, b = a * .74; x.beginPath(); x.moveTo(-a * .26, 0); x.lineTo(a * .26, 0); x.lineTo(a / 2, b * .26); x.lineTo(a / 2, b); x.lineTo(-a / 2, b); x.lineTo(-a / 2, b * .26); x.closePath(); x.stroke(); x.restore(); x.restore(); }
    const X = d.mix(s.tx, ax, s.on), Y = d.mix(s.ty, ay, s.on); d.line([[X, Y - 2], [X + 4, Y - tw * .14]], 3, d.INK); this.tag(d, X, Y, tw, '#fff', d.INK, s.on > .5 ? '1 URV' : '', ''); d.box(0, floor, W, 7); if (!d.done) d.grip(X + tw * .5, Y + tw * .6, 'v');
  },
  fit(d, s) { if (!d.done && !s.on) { const g = this.geo(d, s); s.tx = d.W * .3; s.ty = g.y + (g.floor - g.y) * .5 - Math.min(d.W * .36, g.room * .36) * .36; } },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.x0 = s.tx; s.y0 = s.ty; return; } s.tx = s.x0 + X - from[0]; s.ty = s.y0 + Y - from[1]; const g = this.geo(d, s); if (Math.hypot(s.tx - g.cx, s.ty - (g.y - g.h * .5)) < 62) return true; },
  half(d, s) { const g = this.geo(d, s); s.p = .6; s.tx = d.W * .36; s.ty = g.y - g.h * .05; },
  end(d, s) { return [['on', 1, .35, 'back.out(1.6)', 0], ['up', 1, 1, 'power3.inOut', .45]]; }
});
