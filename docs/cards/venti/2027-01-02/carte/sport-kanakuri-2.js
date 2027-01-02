//@ topic: sport
//@ kind: Silhouette
//@ tag: RUN HIM TO THE END
//@ q: 1912. Shizo Kanakuri leaves the Olympic marathon half way, and goes home to Japan. When does he cross the line?
//@ head: 54 years later.
//@ hint: Pull him along.
//@ sum: In 1967, aged 75, he ran through a tape in Stockholm’s stadium, and they read out his time: 54 years, 8 months and 6 days.
//@ keep: Some finish lines wait for you.
//@ src: Guinness World Records
//@ aria: A black runner in front of a big pale sun, with the year 1912 over him
Due({
  s: {k: 0, up: 0, tape: 0}, over: '20 MARCH 1967', choice: '54 years later', floor: 78, wait: .5, long: 3000,
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(d.bot, d.bot2 - 4, e), room = floor - top, pan = s.k * W * 4.3, far = '#7CC400', h = d.mix(Math.min(room * .62, W * .72), room * .8, e);
    x.save(); x.beginPath(); x.rect(0, 0, W, floor + 1); x.clip(); d.disc(W * .54, floor - room * .36, d.mix(Math.min(W * .4, room * .42), Math.min(W * .36, room * .5), e));
    const at = q => q * W - pan * .8, town = X0 => { for (const [q, w, t, sp] of [[0, .13, .2, 0], [.14, .1, .28, 1], [.25, .16, .17, 0], [.42, .09, .24, 1], [.52, .14, .19, 0]]) { const X = X0 + q * W; d.shape(p => { p.moveTo(X, floor); p.lineTo(X, floor - room * t); if (sp) { p.lineTo(X + w * W * .5, floor - room * (t + .2)); } else p.lineTo(X + w * W * .5, floor - room * (t + .05)); p.lineTo(X + w * W, floor - room * t); p.lineTo(X + w * W, floor); }, far); } };
    town(at(.05)); town(at(3.52));
    // the sea and its ship, then Fuji
    { const X = at(1.0); d.shape(p => { p.moveTo(X, floor - room * .13); p.lineTo(X + W * .46, floor - room * .13); p.lineTo(X + W * .4, floor); p.lineTo(X + W * .06, floor); }, far); d.box(X + W * .13, floor - room * .2, W * .2, room * .08, far); for (const q of [.16, .24]) d.box(X + W * q, floor - room * .32, W * .045, room * .14, far); }
    { const X = at(1.75); d.shape(p => { p.moveTo(X, floor); p.quadraticCurveTo(X + W * .4, floor - room * .12, X + W * .55, floor - room * .52); p.quadraticCurveTo(X + W * .635, floor - room * .49, X + W * .72, floor - room * .52); p.quadraticCurveTo(X + W * .88, floor - room * .12, X + W * 1.3, floor); }, far); d.shape(p => { p.moveTo(X + W * .55, floor - room * .52); p.quadraticCurveTo(X + W * .635, floor - room * .49, X + W * .72, floor - room * .52); p.lineTo(X + W * .775, floor - room * .36); p.lineTo(X + W * .7, floor - room * .4); p.lineTo(X + W * .635, floor - room * .35); p.lineTo(X + W * .57, floor - room * .4); p.lineTo(X + W * .5, floor - room * .36); }, '#fff'); }
    const X = W * .46, bob = e ? 0 : Math.abs(Math.sin(s.k * 40)) * 7, tx = d.mix(at(4.02), X + h * .2, s.tape || (d.done ? 1 : 0)); if (tx < W * 1.3) { for (const f of [-1, 1]) { const px = tx + f * W * .3; d.line([[px, floor], [px, floor - h * .8]], 6); } x.strokeStyle = '#fff'; x.lineWidth = 8; x.lineCap = 'round'; x.beginPath(); const ty = floor - h * .68; x.moveTo(tx - W * .3, ty - 6); x.quadraticCurveTo(X - h * .02, ty + 14, X + h * .13 * (d.done ? 1 : 0) + (d.done ? 0 : h * .5), ty); x.quadraticCurveTo(tx + W * .14, ty - 20, tx + W * .3, ty - 6); x.stroke(); }
    d.fig(d.done ? 'anziano' : 'corridore', X, floor + 2 - bob, h, {rim: d.c, rimW: 2}); x.restore(); d.box(0, floor, W, 7);
    if (!d.done) { d.text(String(Math.round(d.mix(1912, 1967, s.k))), 28, top + 44, 46, {align: 'left'}); d.grip(X + h * .42, floor - h * .56, 'one'); }
  },
  fit(d) { d.one = true; },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.k0 = s.k; return; } const w = Math.floor(s.k * 11); s.k = Math.max(s.k, d.clamp(s.k0 + (X - from[0]) / (d.W * .9))); if (Math.floor(s.k * 11) !== w) Kit.haptic('selection'); if (s.k > .985) return true; },
  half(d, s) { s.k = .52; }, play(d, s) { s.k = 1; },
  end(d, s) { s.k = 1; return [['tape', 1, .5, 'power2.out', 0], ['up', 1, 1.1, 'power3.inOut', .4]]; }
});
