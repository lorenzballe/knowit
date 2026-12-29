//@ topic: life
//@ kind: Silhouette
//@ tag: GROW UP
//@ q: You turn 18 and leave home. How much of your time with your parents is already behind you?
//@ head: About 90%.
//@ hint: Pull the sun down.
//@ sum: That is if you then see them about ten days a year, as one writer worked out for himself. The sum changes if you go more often.
//@ keep: Count the visits left, and the next one changes.
//@ src: Tim Urban, Wait But Why, 2015
//@ aria: Two parents swinging a child by the hands in front of a big pale sun
// how high the sun stands when only this share of it is above the line
const up = f => { let a = 0, b = Math.PI * 2; for (let i = 0; i < 30; i++) { const m = (a + b) / 2; (m - Math.sin(m)) / (Math.PI * 2) < f ? a = m : b = m; } return 1 - Math.cos(a / 2); };
Due({
  s: {k: 0, up: 0, go: 0}, over: 'AGE 18', choice: 'about 90%', floor: 84, wait: .4, long: 2900,
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(d.bot, d.bot2 - 4, e), room = floor - top, R = d.mix(Math.min(W * .4, room * .47), room * .47, e), left = 1 - s.k * .9, rise = up(left) * R, cy = floor - rise + R, cx = W / 2; this.R = R;
    x.save(); x.beginPath(); x.rect(0, 0, W, floor + 1); x.clip(); d.disc(cx, cy - d.mix(6, 0, d.clamp(s.k * 6)), R, '#FFF6C9'); if (s.k > .02) { x.setLineDash([3, 7]); x.lineCap = 'round'; x.strokeStyle = d.INK; x.lineWidth = 2; x.globalAlpha = .45 * d.clamp(s.k * 5); x.beginPath(); x.arc(cx, floor - R - 6, R, 0, 7); x.stroke(); x.globalAlpha = 1; x.setLineDash([]); }
    const h = d.mix(Math.min(room * .27, 88), room * .42, e), g = s.go;
    if (g < 1) d.fig('famiglia', cx - W * .1 * g, floor + 2, h, {alpha: 1 - g}); if (g > 0) { d.fig('sessanta1', cx - W * .35 * g, floor + 2, h, {alpha: g}); d.fig('sessanta0', cx + W * .37 * g, floor + 2, h * .97, {alpha: g}); }
    x.restore(); d.box(0, floor, W, 7);
    if (!d.done) { d.text('Age ' + Math.round(s.k * 18), 28, top + 32, 34, {align: 'left'}); d.grip(cx, Math.min(floor - 2, cy - R + 26 * d.clamp(rise / 40)) + (s.k < .7 ? 0 : 0), 'v'); }
    if (e > .4) d.text('10% left', cx, floor - rise - 13, 21, {alpha: d.clamp((e - .4) * 2)});
  },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.k0 = s.k; return; } s.k = d.clamp(s.k0 + (Y - from[1]) / ((d.bot - d.top) * .62)); if (s.k > .985) return true; },
  half(d, s) { s.k = .5; }, play(d, s) { s.k = 1; },
  end(d, s) { return [['k', 1, .3, 'power2.out', 0], ['up', 1, 1.1, 'power3.inOut', .35], ['go', 1, 1.2, 'power2.inOut', .8]]; }
});
