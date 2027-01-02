//@ topic: thinking
//@ kind: Crowd
//@ tag: MOVE THE TARGET
//@ q: A man fires at a barn without aiming. An hour later every shot he shows you is near the bull’s-eye. How?
//@ head: He painted the target last.
//@ hint: Put the target where it helps.
//@ sum: Fire often enough and some shots land close together by chance. Draw the circle round them and luck looks like skill.
//@ keep: Ask when the target was painted.
//@ src: Atul Gawande, The New Yorker, 1999
//@ aria: A big black barn full of bullet holes, and a red and white target to move onto it
const HOLES = [[.14, .2], [.3, .1], [.52, .17], [.88, .13], [.1, .52], [.2, .84], [.43, .9], [.9, .9], [.93, .5], [.33, .42], [.5, .55], [.64, .58], [.69, .5], [.72, .62], [.66, .67], [.6, .49], [.76, .55], [.7, .56]], AT = [.685, .57];
Due({
  s: {tx: 0, ty: 0, up: 0, on: 0}, over: 'A PERFECT SCORE', choice: 'target last', floor: 84, wait: .45, long: 2800,
  box(d, s) { const e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(d.bot, d.bot2 - 4, e), room = floor - top, w = d.W * d.mix(.9, .96, e), x0 = (d.W - w) / 2, roof = room * d.mix(.24, .16, e); return {top, floor, room, x0, w, y0: top + roof, h: room - roof, roof, R: Math.min(w * .17, (room - roof) * d.mix(.22, .3, e))}; },
  spot(g) { return [g.x0 + AT[0] * g.w, g.y0 + AT[1] * g.h]; },
  draw(d, s) {
    const {x, W} = d, g = this.box(d, s), {top, floor, x0, w, y0, h, roof, R} = g;
    d.shape(p => { p.moveTo(x0, floor + 2); p.lineTo(x0, y0); p.lineTo(x0 - 9, y0); p.lineTo(x0 + w * .2, top + roof * .32); p.lineTo(W / 2, top + 4); p.lineTo(x0 + w * .8, top + roof * .32); p.lineTo(x0 + w + 9, y0); p.lineTo(x0 + w, y0); p.lineTo(x0 + w, floor + 2); });
    x.save(); x.globalAlpha = .16; for (let i = 1; i < 9; i++) d.line([[x0 + i * w / 9, y0 + 3], [x0 + i * w / 9, floor]], 1.5, '#fff'); x.restore();
    const [sx, sy] = this.spot(g), X = d.mix(s.tx, sx, s.on), Y = d.mix(s.ty, sy, s.on), r = d.mix(R, R * 1.08, s.up); [[1, '#FF3B30'], [.78, '#fff'], [.56, '#FF3B30'], [.34, '#fff'], [.14, '#FF3B30']].forEach(([q, c]) => d.disc(X, Y, r * q, c));
    for (const [a, b] of HOLES) { const hx = x0 + a * w, hy = y0 + b * h, over = Math.hypot(hx - X, hy - Y) < r; d.disc(hx, hy, 6.5, over ? d.INK : '#F2F1EC'); if (over) d.disc(hx, hy, 2.4, '#F2F1EC'); }
    d.box(0, floor, W, 7); if (!d.done) d.grip(X + r * .72, Y + r * .72, .78, 17);
  },
  fit(d, s) { if (!d.done && !s.on) { const g = this.box(d, s); s.tx = g.x0 + g.w * .22; s.ty = g.y0 + g.h * .56; } },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.x0 = s.tx; s.y0 = s.ty; return; } s.tx = s.x0 + X - from[0]; s.ty = s.y0 + Y - from[1]; const g = this.box(d, s), [a, b] = this.spot(g); if (Math.hypot(s.tx - a, s.ty - b) < g.R * .34) return true; },
  half(d, s) { const g = this.box(d, s); s.tx = g.x0 + g.w * .45; s.ty = g.y0 + g.h * .36; },
  end(d, s) { return [['on', 1, .3, 'back.out(1.5)', 0], ['up', 1, 1, 'power3.inOut', .4]]; }
});
