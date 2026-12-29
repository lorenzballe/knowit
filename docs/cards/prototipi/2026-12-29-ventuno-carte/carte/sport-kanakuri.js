//@ topic: sport
//@ kind: Silhouette
//@ tag: RUN THE CLOCK
//@ q: Stockholm, 1912. Overcome by the heat, Shizo Kanakuri leaves the Olympic marathon and goes home to Japan. When does he finish it?
//@ head: In 1967.
//@ hint: Turn the watch.
//@ sum: Aged 75 he went back, ran through a tape, and they read out his time. It was a ceremony, and it is still the slowest marathon ever.
//@ keep: Some finish lines wait.
//@ src: Guinness World Records
//@ aria: A runner on top of a huge black stopwatch that reads 1912
Due({
  s: {k: 0, up: 0, tape: 0}, over: '20 MARCH 1967', choice: '1967', floor: 78, wait: .4, long: 3000,
  geo(d, s) { const e = s.up, room = d.mix(d.bot, d.bot2 - 4, e) - d.mix(d.top, d.top2, e), top = d.mix(d.top, d.top2, e), rh = d.mix(52, Math.min(66, room * .32), e), R = d.mix(Math.min((room - 50) / 2, d.W * .45), d.W * .66, e); return {R, cx: d.W / 2, cy: top + rh + d.mix(0, 8, e) + R, rh, top, floor: d.mix(d.H, d.bot2 - 4, e)}; },
  draw(d, s) {
    const {x, W, H} = d, e = s.up, {R, cx, cy, rh, top, floor} = this.geo(d, s), turn = s.k * Math.PI * 2;
    x.save(); x.beginPath(); x.rect(0, 0, W, floor); x.clip();
    if (e > 0) d.disc(cx, cy - R + 6, Math.min(W * .27, rh + 16) * e);
    x.save(); x.translate(cx, cy); if (e < 1) { x.globalAlpha = 1 - e; for (const [a, w, h] of [[.62, 26, 15], [-.62, 18, 11]]) { x.save(); x.rotate(a); d.box(-w / 2, -R - h, w, h + 6, d.INK, 3); x.restore(); } x.globalAlpha = 1; }
    d.disc(0, 0, R, d.INK); x.save(); x.rotate(turn * -1); for (let i = 0; i < 60; i++) { x.save(); x.rotate(i * Math.PI / 30); d.box(-1, -R + 7, i % 5 ? 1.6 : 3, i % 5 ? 6 : 12, d.c); x.restore(); } x.restore();
    if (e < 1) { x.globalAlpha = 1 - e; const q = R * .73; x.lineCap = 'round'; x.lineWidth = 5; x.strokeStyle = 'rgba(166,255,0,.28)'; x.beginPath(); x.arc(0, 0, q, 0, 7); x.stroke(); x.strokeStyle = d.c; x.lineWidth = 7; x.beginPath(); x.arc(0, 0, q, -Math.PI / 2, -Math.PI / 2 + turn); x.stroke(); d.text(String(Math.round(1912 + s.k * 55)), 0, R * .17, R * .5, {color: '#fff'}); x.globalAlpha = 1; if (!d.done) d.grip(Math.sin(turn) * q, -Math.cos(turn) * q, turn); }
    x.restore();
    if (e > .3) { const a = d.clamp((e - .3) / .6), y = cy - R, z = Math.min(1, (floor - y) / 152); d.text('54 years', cx, y + 96 * z, 50 * z, {color: '#fff', alpha: a}); if (z > .82) { d.text('8 months, 6 days, 5 hours,', cx, y + 123 * z, 15 * z, {color: d.c, alpha: a, sans: 1, w: 700}); d.text('32 minutes and 20.3 seconds', cx, y + 142 * z, 15 * z, {color: d.c, alpha: a, sans: 1, w: 700}); } }
    const bob = Math.abs(Math.sin(s.k * 46)) * 4 * (1 - e), rx = cx, ry = cy - R + 2 - bob;
    if (s.tape > 0) { const a = d.clamp(s.tape), L = W * .3 * a; for (const f of [-1, 1]) d.line([[cx + f * W * .34, cy - Math.sqrt(R * R - (W * .34) ** 2) + 3], [cx + f * W * .34, cy - R - rh * .9]], 5); x.save(); x.strokeStyle = d.INK; x.lineWidth = 5; x.lineCap = 'round'; const ty = ry - rh * .66; x.beginPath(); x.moveTo(cx - W * .34, ty - 4); x.quadraticCurveTo(cx - W * .16, ty + 8, cx + rh * .1, ty); x.quadraticCurveTo(cx + W * .1, ty - 22 * a, cx + W * .17, ty - 8 + 10 * a); x.quadraticCurveTo(cx + W * .22, ty + 4, cx + W * .27, ty - 14 * a); x.stroke(); x.restore(); }
    d.fig('corridore', rx, ry, rh, {rot: .05}); x.restore();
  },
  drag(d, s, X, Y, from, how) { const g = this.geo(d, s), a = Math.atan2(X - g.cx, g.cy - Y); if (how === 'down') { s.a = a; return; } let q = a - s.a; if (q > Math.PI) q -= Math.PI * 2; if (q < -Math.PI) q += Math.PI * 2; s.a = a; const was = Math.floor(s.k * 11); s.k = d.clamp(s.k + q / (Math.PI * 2)); if (Math.floor(s.k * 11) !== was) Kit.haptic('selection'); if (s.k > .985) return true; },
  half(d, s) { s.k = .42; }, play(d, s) { s.k = 1; },
  end(d, s) { return [['k', 1, .2, 'none', 0], ['up', 1, 1.1, 'power3.inOut', .35], ['tape', 1, .7, 'power2.out', 1.2]]; }
});
