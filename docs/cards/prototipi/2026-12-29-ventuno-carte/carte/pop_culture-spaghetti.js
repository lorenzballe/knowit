//@ topic: pop_culture
//@ kind: Silhouette
//@ tag: PICK SOME
//@ q: 1 April 1957. BBC television shows a Swiss family picking spaghetti from the trees. What do viewers do?
//@ head: Some ask how to grow one.
//@ hint: Pull it down.
//@ sum: Hundreds phoned. The BBC is said to have told them: “Place a sprig of spaghetti in a tin of tomato sauce and hope for the best.”
//@ keep: A serious voice makes anything sound true.
//@ src: BBC News, 1957: Spaghetti harvest
//@ aria: A big black tree with long pale strands of spaghetti hanging from it, and a farmer beside it
Due({
  s: {n: 0, pull: 0, up: 0, t: 0, drop: 0}, over: 'APRIL FOOL', choice: 'asked how to grow one', floor: 84, wait: .5, long: 3200,
  idle(d, s) { gsap.to(s, {t: 1, duration: 5, ease: 'none', repeat: -1, onUpdate: d.redraw}); },
  scene(d, s, top, floor) {
    const {x, W} = d, room = floor - top, cx = W * .5, cy = top + room * .3, P = '#FFF6C9', r = d.rnd(23);
    // the trunk and its roots, then the strands, then the crown over them
    d.shape(p => { p.moveTo(cx - 13, cy); p.bezierCurveTo(cx - 13, floor - room * .22, cx - 16, floor - 22, cx - 50, floor + 2); p.lineTo(cx + 50, floor + 2); p.bezierCurveTo(cx + 16, floor - 22, cx + 13, floor - room * .22, cx + 13, cy); }); for (const f of [-1, 1]) d.shape(p => { p.moveTo(cx - f * 8, floor - room * .36); p.quadraticCurveTo(cx + f * W * .08, cy + room * .12, cx + f * W * .24, cy); p.lineTo(cx + f * W * .17, cy - 6); p.quadraticCurveTo(cx + f * W * .05, cy + room * .06, cx - f * 8, cy + room * .1); });
    const N = 27; for (let i = 0; i < N; i++) { const q = i / (N - 1), X = W * .075 + q * W * .85, L = room * (.24 + r() * .2) * (1 - .35 * Math.abs(q - .5)), sw = Math.sin((s.t + r()) * 6.283) * 2.6, mine = i === 21, y0 = cy - 6; if (i === 13 || (mine && s.drop > 0 && s.drop < .001)) continue; const y1 = y0 + L + (mine ? s.pull : 0), X1 = X + sw; x.strokeStyle = P; x.lineWidth = mine && !d.done ? 5 : 3.6; x.lineCap = 'round'; x.beginPath(); x.moveTo(X, y0); x.bezierCurveTo(X - 3, y0 + L * .4, X1 + 4, y0 + L * .7, X1, y1); x.stroke(); if (mine) this.tip = [X1, y1]; }
    for (const [a, b, c] of [[.12, .0, .11], [.25, -.07, .135], [.4, -.12, .15], [.56, -.125, .155], [.72, -.08, .14], [.87, -.005, .115], [.33, .0, .12], [.5, -.01, .13], [.67, .0, .12]]) d.disc(W * a, cy + room * b, Math.min(W, room * 1.12) * c, d.INK);
    // a basket, and what is in it already
    const bx = W * .8, by = floor, bw = W * .2, bh = room * .13; for (let i = 0; i < 5 + s.n * 7; i++) { const a = (r() - .5) * bw * .82, b = r() * (6 + s.n * 5); x.strokeStyle = P; x.lineWidth = 3.4; x.beginPath(); x.moveTo(bx + a - 15, by - bh + 2 - b * .3); x.quadraticCurveTo(bx + a, by - bh - 9 - b, bx + a + 15, by - bh + 2 - b * .3); x.stroke(); }
    d.shape(p => { p.moveTo(bx - bw / 2, by - bh); p.lineTo(bx + bw / 2, by - bh); p.lineTo(bx + bw * .38, by + 1); p.lineTo(bx - bw * .38, by + 1); }); d.box(bx - bw / 2 - 4, by - bh - 3, bw + 8, 7, d.INK, 3);
    d.fig('contadino', W * .19, floor + 2, room * .36, {flip: true, rim: d.c, rimW: 2.4});
  },
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.top, floor = d.bot, f2 = d.bot2 - 4, room2 = f2 - d.top2, tw = Math.min(W * .56, (room2 - 46) * 1.16), th = tw / 1.24, tx = (W - tw) / 2, ty = d.top2 + 24, sc = d.mix(1, tw / W, e), L = d.mix(0, tx, e), T = d.mix(0, ty, e), R = d.mix(W, tx + tw, e), B = d.mix(H, ty + th, e), srcTop = d.mix(0, top - (th / (tw / W) - (floor - top)) + 4, e);
    if (e > .01) { const a = 12, g = tw * .2; x.save(); x.globalAlpha = d.clamp(e * 2.2 - .7); d.line([[W / 2 - 4, T - a], [W / 2 - 28, T - a - 17]], 3); d.line([[W / 2 + 4, T - a], [W / 2 + 33, T - a - 15]], 3); d.box(L - a, T - a, R - L + a * 2 + g * .8, B - T + a * 2 + 2, d.INK, 14); for (const q of [.12, .9]) d.line([[L + (R - L + g * .8) * q, B + a], [L + (R - L + g * .8) * q + (q < .5 ? -7 : 7), f2 + 2]], 6); d.disc(R + g * .42, T + th * .2, 7, d.c); d.disc(R + g * .42, T + th * .42, 7, d.c); for (let i = 0; i < 4; i++) d.box(R + g * .42 - 8, T + th * (.64 + i * .075), 16, 3, d.c); x.restore(); }
    x.save(); x.beginPath(); x.roundRect(L, T, R - L, B - T, d.mix(0, 16, e)); x.clip(); if (e > 0) d.box(L, T, R - L, B - T, d.c); x.translate(L, T); x.scale(sc, sc); x.translate(0, -srcTop); this.scene(d, s, top, floor); d.box(0, floor, W, H); x.restore();
    if (e > 0) { d.box(0, f2, W, 6); const h = room2 * .34; d.fig('padrefiglio', W * .5, f2 + 1, h / .84, {rim: d.c, rimW: 3, alpha: d.clamp(e * 2 - 1)}); d.box(0, f2, W, 6); }
    if (!d.done) d.grip(this.tip[0], this.tip[1], 'v');
  },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.free = false; return; } if (s.free) return; s.pull = d.clamp(Y - from[1], 0, 200); if (s.pull > (d.bot - d.top) * .26) { s.free = true; s.n++; s.pull = 0; Kit.haptic('light'); if (s.n >= 3) return true; } },
  lift(d, s) { if (!s.free) d.to('pull', 0, .6, 'elastic.out(1,.35)'); },
  half(d, s) { s.n = 1; s.pull = 46; s.t = .3; }, play(d, s) { s.n = 3; s.pull = 0; },
  end(d, s) { s.pull = 0; return [['up', 1, 1.4, 'power3.inOut', .35]]; }
});
