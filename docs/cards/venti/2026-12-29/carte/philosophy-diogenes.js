//@ topic: philosophy
//@ kind: Silhouette
//@ tag: MOVE HIM
//@ q: Alexander the Great finds Diogenes lying in the sun, and offers him anything he wants. What does he ask for?
//@ head: “Stand a little out of my sun.”
//@ hint: Drag Alexander aside.
//@ hintclass: on-dark
//@ sum: So the story goes. Alexander is said to have walked away saying that, if he were not Alexander, he would be Diogenes.
//@ keep: Someone who wants nothing cannot be bought.
//@ src: Plutarch, Life of Alexander, 14
//@ aria: Alexander stands in front of a low sun, his shadow over a man lying on the ground
Due({
  s: {a: .25, up: 0}, over: 'THE STORY GOES', choice: 'stand out of my sun', floor: 78, wait: .3,
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(d.bot, d.bot2 - 4, e), room = floor - top, sx = W * .17, r = Math.min(room * .34, W * .27), sy = floor - r * .62, ah = Math.min(room * .66, W * .58), AX = s.a * W, dh = Math.min(room * .25, W * .23), DX = W * .74;
    x.save(); x.beginPath(); x.rect(0, 0, W, floor + 1); x.clip();
    d.disc(sx, sy, Math.min(W * .98, room * .92), '#6A86FF'); d.disc(sx, sy, Math.min(W * .62, room * .62), '#8AA1FF');
    // the shade behind him: from the sun's middle over his head, and down to the ground
    const side = AX > sx ? 1 : -1, tip = floor - ah * .97, dx = AX - sx; if (Math.abs(dx) > 6) { const far = side > 0 ? W + 10 : -10, m = (tip - sy) / dx, yFar = sy + m * (far - sx); d.shape(p => { p.moveTo(AX - side * 6, tip); p.lineTo(far, Math.min(yFar, tip)); p.lineTo(far, floor); p.lineTo(AX - side * 6, floor); }, d.c); }
    d.disc(sx, sy, r);
    // Diogenes, his jar, his stick
    d.shape(p => { p.ellipse(W * 1.0, floor - dh * .62, dh * .92, dh * .66, -.05, 0, 7); }); d.shape(p => { p.ellipse(W * 1.0 - dh * .92, floor - dh * .57, dh * .2, dh * .47, -.05, 0, 7); }); d.shape(p => { p.ellipse(W * 1.0 - dh * .94, floor - dh * .57, dh * .11, dh * .35, -.05, 0, 7); }, this.lit(d, s) ? '#FFF6C9' : d.c);
    d.fig('steso', DX - dh * .3, floor + 1, dh * .52, {});
    d.fig('cavaliere', AX, floor + 2, ah, {flip: true, rim: d.c, rimW: 2}); x.restore();
    d.box(0, floor, W, d.mix(H, Math.max(0, d.bot2 + 5 - floor), e));
    if (!d.done) d.grip(d.clamp(AX, 24, W - 24), floor - ah * .47, 'h');
  },
  lit: (d, s) => s.a > .97 || s.a < .02,
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.a0 = s.a; return; } s.a = d.clamp(s.a0 + (X - from[0]) / d.W, -.1, 1.04); if (s.a <= -.03 || s.a >= 1) return true; },
  half(d, s) { s.a = .1; },
  end(d, s) { return [['a', -.06, .8, 'power2.out', 0], ['up', 1, 1, 'power3.inOut', .2]]; }
});
