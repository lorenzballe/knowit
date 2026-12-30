//@ topic: music
//@ kind: Silhouette
//@ tag: PLAY IT
//@ q: Köln, 1975. The piano on stage is the wrong one: weak low notes, thin high ones. What does Keith Jarrett do?
//@ head: He plays the middle.
//@ hint: Slide along the keys.<br>Find the ones that work.
//@ hintclass: on-dark
//@ sum: Low in the middle of the keyboard, the same rhythms again and again, all made up on the spot. The record has sold over 3.5 million copies.
//@ keep: A limit can do half the work.
//@ src: Library of Congress, Peter Elsdon, 2025
//@ aria: A pianist bent over a grand piano, and the keys to play
Due({
  s: {up: 0, loud: 0, ring: 1, key: -1, last: 0, n: 0, amb: 0}, over: 'KÖLN, 1975', choice: 'middle', floor: 158,
  draw(d, s) {
    const {x, W, H} = d, e = s.up, N = 15, kw = W / N, ky = d.mix(H - 146, H + 20, e), floor = d.mix(H - 158, d.bot2 + 4, e), top = d.mix(d.top, d.top2 + 10, e);
    const h = Math.min((floor - top) * d.mix(.86, .9, e), W * .68), w = h * d.wide('pianista'), X = 16 + w / 2;
    // the sound: rings out of the open lid
    const cx = X + w * .16, cy = floor - h * .52; x.save(); x.beginPath(); x.rect(0, d.mix(d.top - 6, d.top2 - 4, e), W, floor - d.mix(d.top - 6, d.top2 - 4, e)); x.clip();
    for (let i = 0; i < 9; i++) { const q = (i + s.ring) / 9, r = h * .2 + q * W * 1.05, a = s.loud * (1 - q) * 1.05 - Math.max(0, i / 9 - s.loud) * 1.4; if (a <= .02) continue; x.globalAlpha = Math.min(1, a); x.strokeStyle = '#fff'; x.lineWidth = d.mix(7, 1.5, q); x.beginPath(); x.arc(cx, cy, r, Math.PI * 1.02, Math.PI * 1.98); x.stroke(); } x.restore();
    d.box(0, floor, W, d.mix(H, Math.max(0, d.bot2 + 7 - floor), e)); d.fig('pianista', X, floor + 1, h);
    // the keys
    if (e < .98) { const kh = 62; for (let i = 0; i < N; i++) { const on = i === s.key, good = Math.abs(i - 7) <= 3; d.box(i * kw + 1, ky + (on ? 4 : 0), kw - 2, kh, on ? (good ? d.SUN : '#8d8a86') : '#fff', 3); }
      for (let i = 0; i < N - 1; i++) if ([0, 1, 3, 4, 5].includes((i + 5) % 7)) d.box((i + 1) * kw - kw * .3, ky, kw * .6, kh * .58, d.INK, 2); }
  },
  press(d, s) { s.n = s.n || 0; },
  drag(d, s, X, Y) { if (Y < d.H - 176) return; const i = d.clamp(Math.floor(X / (d.W / 15)), 0, 14); if (i === s.key) return; s.key = i; const good = Math.abs(i - 7) <= 3; Kit.haptic(good ? 'light' : 'selection'); s.ring = 0; s.loud = good ? 1 : .06; d.to('ring', 1, 1.1, 'power1.out'); if (good) { s.n++; if (s.n >= 5) return true; } },
  lift(d, s) { s.key = -1; if (!d.done) d.to('loud', 0, .9); },
  half(d, s) { s.key = 7; s.loud = 1; s.ring = .5; },
  end(d, s) { s.key = -1; s.loud = 1; if (!Kit.calm) gsap.fromTo(s, {ring: 0}, {ring: 1, duration: 2.6, ease: 'none', repeat: 3, onUpdate: d.redraw}); return [['up', 1, 1.1, 'power3.inOut', .25]]; }
});
