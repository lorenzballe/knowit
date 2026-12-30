//@ topic: maths
//@ kind: Silhouette
//@ tag: ADD A DOT
//@ q: Join every dot on a circle to every other. How many pieces do you get?
//@ head: 31, not 32.
//@ hint: Tap the edge.
//@ sum: One dot, one piece. Then 2, 4, 8, 16. The sixth dot gives 31, the seventh 57. Five numbers fitted a rule that was never there.
//@ keep: A pattern is not a proof.
//@ src: Moser’s circle problem
//@ aria: A big pale disc with dots on its edge, cut by the lines that join them
Due({
  s: {n: 1, up: 0}, over: '31 PIECES', choice: '31', floor: 84, wait: .4, long: 2600,
  draw(d, s) {
    const {x, W} = d, e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(d.bot, d.bot2 - 4, e), room = floor - top, R = Math.min(W * .4, room * .47), cx = W / 2, cy = top + room * .5;
    const P = [7.9, 67.8, 120.2, 187.9, 240.2, 312.3].map(a => [cx + R * Math.cos(a * Math.PI / 180), cy - R * Math.sin(a * Math.PI / 180)]);
    d.disc(cx, cy, R, '#FFF6C9'); window.DISCO = [cx, cy, R];
    for (let i = 0; i < s.n; i++) for (let j = 0; j < i; j++) d.line([P[i], P[j]], 3.4, d.c);
    for (let i = 0; i < s.n; i++) d.disc(P[i][0], P[i][1], 7.5, d.INK);
  },
  tap(d, s) { s.n++; return s.n > 6; }, half(d, s) { s.n = 4; }, play(d, s) { s.n = 6; }, end() { return [['up', 1, 1, 'power3.inOut', .3]]; }
});
