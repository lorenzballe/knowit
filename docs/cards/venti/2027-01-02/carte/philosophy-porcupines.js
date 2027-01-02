//@ topic: philosophy
//@ kind: Silhouette
//@ tag: KEEP THEM WARM
//@ q: A freezing night. Two porcupines need each other’s warmth, and both are covered in quills. How close should they get?
//@ head: Close, but not touching.
//@ hint: Bring them together.
//@ sum: Too far, they freeze; too near, they prick. For Arthur Schopenhauer people are the same: the right distance is politeness.
//@ keep: Every closeness has its distance.
//@ src: Arthur Schopenhauer, 1851
//@ aria: Two black porcupines facing each other from the two sides of a cold night
Due({
  s: {k: 0, up: 0, ouch: 0, w: 0}, over: 'JUST RIGHT', choice: 'close, not touching', floor: 84, wait: .5, long: 2800,
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(d.bot, d.bot2 - 4, e), room = floor - top, h = d.mix(Math.min(room * .52, W * .41), Math.min(room * .7, W * .4), e), w = h * d.wide('istrice'), far = W * .5 - w * .2, near = w * .46, off = d.mix(far, near, s.k) + s.ouch * W * .1, warm = d.clamp(1 - Math.abs(s.k - .7) / .5), R = d.mix(Math.min(W * .5, room * .52), Math.min(room * .62, W * .44), e) * d.clamp(.12 + warm * .88);
    x.save(); x.beginPath(); x.rect(0, 0, W, floor + 1); x.clip(); d.disc(W / 2, floor - h * .3, R, '#8AA1FF'); d.disc(W / 2, floor - h * .3, R * .62, '#FFF6C9');
    const r = d.rnd(17); for (let i = 0; i < 46; i++) { const X = r() * W, Y = top + (d.done ? 0 : 48) + r() * (room - 60), q = 1.6 + r() * 2.6; x.globalAlpha = 1 - warm * .82; d.disc(X, Y, q, '#fff'); } x.globalAlpha = 1;
    d.fig('istrice', W / 2 - off, floor + 2, h); d.fig('istrice', W / 2 + off, floor + 2, h, {flip: true});
    if (s.ouch > .05) for (let i = 0; i < 9; i++) { const a = -Math.PI * (i + .5) / 9, r0 = h * .22, r1 = r0 + h * .2 * s.ouch; d.line([[W / 2 + Math.cos(a) * r0, floor - h * .42 + Math.sin(a) * r0], [W / 2 + Math.cos(a) * r1, floor - h * .42 + Math.sin(a) * r1]], 5, '#fff'); }
    x.restore(); d.box(0, floor, W, 7);
    if (!d.done) { const t = s.ouch > .05 ? 'Ouch.' : s.k < .25 ? 'Freezing.' : s.k < .62 ? 'Still cold.' : 'Warm.'; d.text(t, 28, top + 32, 34, {align: 'left', color: '#fff'}); d.grip(d.clamp(W / 2 + off, 30, W - 30), floor - h * .36, 'h'); }
  },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.k0 = s.k; s.hit = 0; return; } if (s.hit) return; s.k = d.clamp(s.k0 + (from[0] - X) / (d.W * .46), 0, 1.02); if (s.k > .97) { s.hit = 1; Kit.haptic('heavy'); s.ouch = 1; d.to('ouch', 0, .8, 'power2.out'); d.to('k', .3, .5, 'back.out(1.6)'); } },
  lift(d, s) { if (!s.hit && s.k > .6) return true; },
  half(d, s) { s.k = 0; s.ouch = 0; s.k = .4; }, play(d, s) { s.k = .66; },
  end(d, s) { return [['k', .66, .4, 'power2.out', 0], ['up', 1, 1, 'power3.inOut', .35]]; }
});
