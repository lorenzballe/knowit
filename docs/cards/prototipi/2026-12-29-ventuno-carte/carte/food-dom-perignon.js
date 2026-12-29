//@ topic: food
//@ kind: Silhouette
//@ tag: PUSH IT DOWN
//@ q: Dom Pérignon, a monk, spent years on the bubbles in champagne. What was he trying to do?
//@ head: Get rid of them, most likely.
//@ hint: Push the cork in.
//@ sum: He did not invent sparkling champagne. The wine woke up again in the bottle, bottles burst in the cellar, and a cellar master had to stop it.
//@ keep: Some of the best things began as the problem.
//@ src: Tom Stevenson, Dom Pérignon, GuildSomm
//@ aria: A tiny monk standing on the cork of a huge black bottle
Due({
  s: {k: 0, up: 0, pop: 0, t: 0}, over: 'POP', choice: 'get rid of them', floor: 84, wait: .35, long: 3000,
  idle(d, s) { gsap.to(s, {t: 1, duration: 5, ease: 'none', repeat: -1, onUpdate: d.redraw}); },
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(d.bot, d.bot2 - 4, e), room = floor - top, cx = W / 2, U = Math.min(room, d.mix(room, 330, e)), nw = W * .078, bw = W * .265, ny = d.mix(top + room * .37, floor - room * .42, e), sh = d.mix(room * .32, room * .34, e), nl = d.mix(room * .1, room * .1, e), shake = d.done ? 0 : Math.sin(s.k * 90) * s.k * 1.6;
    const bottle = p => { p.moveTo(cx - nw, ny); p.lineTo(cx - nw, ny + nl); p.bezierCurveTo(cx - nw - 2, ny + nl + sh * .55, cx - bw, ny + nl + sh * .5, cx - bw, ny + nl + sh * 1.12); p.lineTo(cx - bw, floor + 40); p.lineTo(cx + bw, floor + 40); p.lineTo(cx + bw, ny + nl + sh * 1.12); p.bezierCurveTo(cx + bw, ny + nl + sh * .5, cx + nw + 2, ny + nl + sh * .55, cx + nw, ny + nl); p.lineTo(cx + nw, ny); p.closePath(); };
    x.save(); x.beginPath(); x.rect(0, 0, W, floor + 1); x.clip(); x.translate(shake, 0);
    // what comes out
    if (s.pop > 0) { const r = d.rnd(17); for (let i = 0; i < 96; i++) { const a = (r() - .5) * 2, q = r(), sz = 3 + r() ** 2 * 17, life = d.clamp(s.pop * 1.5 - q * .5), X = cx + a * W * .62 * life ** .8 * (.35 + q * .75), Y = ny - ((ny - top - 22) * q + 8) * life; if (life > 0) d.disc(X, Y - Math.sin((s.t + q) * 6.28) * 2, sz * (.4 + .6 * life) * (1 - q * .25)); } }
    d.shape(bottle); x.save(); x.beginPath(); bottle(x); x.clip();
    const r = d.rnd(9), n = Math.round(d.mix(16, 70, s.k)); for (let i = 0; i < 70; i++) { const a = r(), q = r(), z = 1.6 + r() * 4.4, sp = 1 + Math.floor(r() * 3), u = (q + s.t * sp) % 1; if (i < n) d.disc(cx + (a - .5) * bw * 1.8 * d.clamp(.14 + u * 1.5), ny + (1 - (1 - u)) * (floor - ny) + 8, z * (.5 + .5 * u)); } x.restore();
    if (e < .5) { x.save(); x.globalAlpha = 1 - e * 2; const lw = bw * 1.24, ly = floor - room * .185; d.box(cx - lw / 2, ly, lw, room * .3, d.c, 5); d.text('Hautvillers', cx, ly + room * .085, Math.max(12, room * .05)); d.text('1668', cx, ly + room * .165, room * .085); x.restore(); }
    d.box(cx - nw - 4, ny + nl * .16, nw * 2 + 8, 7, d.INK, 3);
    // the cork, and who is standing on it
    const ch = room * d.mix(.085, .12, e), push = s.k * ch * .72, fly = s.pop, cy = d.mix(ny + push, top + room * .5, fly), rot = fly * .22, mh = room * d.mix(.28, .36, e); x.save(); x.translate(cx + fly * W * .02, cy); x.rotate(rot); d.box(-nw * .86, -ch * .52, nw * 1.72, ch * .95, '#fff', 3); d.box(-nw * 1.14, -ch * .86, nw * 2.28, ch * .5, '#fff', 6); d.fig('monaco', 0, -ch * .82, mh, {sy: 1 - s.k * .05 * (1 - fly)}); x.restore();
    x.restore(); d.box(0, floor, W, 7); this.cork = cy;
    if (!d.done) d.grip(cx + nw * 1.14 + 30, cy - ch * .5, 'v');
  },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.k0 = s.k; return; } s.k = d.clamp(s.k0 + (Y - from[1]) / 92); if (s.k > .97) return true; },
  lift(d, s) { d.to('k', 0, .7, 'elastic.out(1,.4)'); },
  half(d, s) { s.k = .7; s.t = .3; }, play(d, s) { s.k = 1; },
  end(d, s) { return [['k', 0, .1, 'none', 0], ['pop', 1, 1.6, 'expo.out', .05], ['up', 1, 1.1, 'power3.inOut', .1]]; }
});
