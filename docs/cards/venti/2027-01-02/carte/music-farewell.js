//@ topic: music
//@ kind: Crowd
//@ tag: PUT THEM OUT
//@ q: 1772. The prince will not let Haydn’s musicians go home to their families. How does Haydn tell him, without a word?
//@ head: They leave, one by one.
//@ hint: Tap the candles.
//@ hintclass: on-dark
//@ sum: At the end of the symphony each player puts out his candle and goes, until two violins are left. The prince understood.
//@ keep: Sometimes leaving says it best.
//@ src: Joseph Haydn, Symphony No. 45, 1772
//@ aria: An orchestra of black figures, each with a lit candle
// x, height, back row, flipped, figure
const M = [[.16, .8, 1, 0], [.4, .84, 1, 0], [.6, .82, 1, 1], [.84, .8, 1, 1], [.3, 1.04, 0, 0], [.7, 1.02, 0, 1]], STAY = [4, 5], GO = [0, 3, 1, 2];
Due({
  s: {up: 0, dark: 0, g0: 0, g1: 0, g2: 0, g3: 0, g4: 0, g5: 0}, over: 'TWO VIOLINS LEFT', choice: 'one by one', floor: 78, wait: .6, long: 2800,
  spot(d, s, i) { const e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(d.bot, d.bot2 - 4, e), room = floor - top, [q, k, back, f] = M[i], h = d.mix(Math.min(room * .54, d.W * .58), Math.min(room * .8, d.W * .62), e) * k, X = d.mix(d.W * q, d.W * (i === 4 ? .3 : i === 5 ? .7 : q), e), Y = floor - (back ? room * .44 : 0) * (1 - e); const side = f ? -1 : 1; return {X, Y, h, f, cx: X - side * h * .3, cy: Y - h * .56, top, floor, room}; },
  draw(d, s) {
    const {x, W, H} = d, e = s.up, g0 = this.spot(d, s, 4), {floor} = g0; x.save(); x.beginPath(); x.rect(0, 0, W, floor + 1); x.clip(); if (e < 1) { const y = d.bot - (d.bot - d.top) * .44; x.globalAlpha = 1 - e; d.box(0, y, W, H, '#8F1FC7'); x.globalAlpha = 1; }
    for (let i = 0; i < 6; i++) { const a = 1 - s['g' + i], p = this.spot(d, s, i); if (a > 0) { x.globalAlpha = a; d.disc(p.cx, p.cy - 6, p.h * .34, 'rgba(255,246,201,.26)'); d.disc(p.cx, p.cy - 6, p.h * .2, 'rgba(255,246,201,.4)'); } } x.globalAlpha = 1;
    
    for (let i = 0; i < 6; i++) { const g = s['g' + i], p = this.spot(d, s, i), side = M[i][0] < .5 ? -1 : 1; if (g < 1) d.fig(['seduto', 'violoncello', 'violoncello', 'seduto2', 'violinista', 'violinista'][i], p.X + g * side * W * .5, p.Y + 2, p.h, {flip: !!p.f, alpha: 1 - g * .9});
      const keep = STAY.includes(i) || e < .02; if (!keep) continue; d.line([[p.cx, p.Y], [p.cx, p.cy + p.h * .1]], 4); d.box(p.cx - p.h * .045, p.cy - 1, p.h * .09, p.h * .12, '#fff', 2); if (g < .3) { const f = p.h * .075; d.shape(q => { q.moveTo(p.cx, p.cy - f * 2.5); q.quadraticCurveTo(p.cx + f * 1.3, p.cy - f * .6, p.cx, p.cy - 1); q.quadraticCurveTo(p.cx - f * 1.3, p.cy - f * .6, p.cx, p.cy - f * 2.5); }, '#FFC400'); } else if (!d.done) d.line([[p.cx, p.cy - 4], [p.cx + 4, p.cy - 12], [p.cx - 2, p.cy - 20]], 2, 'rgba(255,255,255,.7)'); }
    x.restore(); d.box(0, floor, W, d.mix(H, Math.max(0, d.bot2 + 5 - floor), e));
  },
  out(d, s, i) { if (s.o && s.o[i]) return; (s.o = s.o || {})[i] = 1; s.n = (s.n || 0) + 1; Kit.haptic('light'); d.to('g' + i, 1, .9, 'power2.in'); if (s.n >= 4) setTimeout(() => d.finish(), Kit.calm ? 0 : 700); },
  tap(d, s, X, Y) { let b = -1, bd = 90; for (const i of GO) { if (s.o && s.o[i]) continue; const p = this.spot(d, s, i), D = Math.min(Math.hypot(p.cx - X, p.cy - Y), Math.hypot(p.X - X, p.Y - p.h * .5 - Y)); if (D < bd) { bd = D; b = i; } } if (b < 0) b = GO.find(i => !(s.o && s.o[i])); if (b != null) this.out(d, s, b); },
  half(d, s) { for (const i of [0, 3]) { s['g' + i] = 1; (s.o = s.o || {})[i] = 1; } s.n = 2; }, play(d, s) { for (const i of GO) s['g' + i] = 1; },
  end(d, s) { for (const i of GO) s['g' + i] = 1; return [['up', 1, 1.1, 'power3.inOut', .2]]; }
});
