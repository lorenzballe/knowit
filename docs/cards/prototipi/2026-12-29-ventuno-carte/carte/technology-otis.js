//@ topic: technology
//@ kind: Silhouette
//@ tag: CUT THE ROPE
//@ q: New York, 1854. Elisha Otis stands high on a lift, in front of a crowd, and has its only rope cut. What happens?
//@ head: It drops a few inches.
//@ hint: Swipe across the rope.
//@ sum: Without the rope’s pull, a spring snaps straight and pushes iron catches into the toothed rails. In 1857 he fitted his first lift for passengers.
//@ keep: People trust a thing once they have seen it fail safely.
//@ src: A. Bernard, Lifted, 2014
//@ aria: A man in a top hat on a platform hung from one rope, a crowd below
Due({
  s: {hx: 0, cut: 0, fall: 0, rope: 0, up: 0, city: 0}, over: 'IT HOLDS', choice: 'a few inches', floor: 78, wait: .9, long: 3300,
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top + 2, d.top2 + 4, e), floor = d.mix(d.bot, d.bot2, e), room = floor - top, L = W * .2, Rr = W * .8, py = top + room * .56 + s.fall * room * .05, mh = room * .3, yoke = py - mh * 1.2;
    // the city that comes of it
    if (s.city > 0) { const r = d.rnd(23); for (let i = 0; i < 13; i++) { const w = W * (.07 + r() * .06), X = i * W * .083 - 6, hh = room * (.35 + r() * .62) * s.city; d.box(X, floor - hh, w, hh, '#0083CC'); } }
    for (const X of [L, Rr]) { d.box(X - 6, top, 12, floor - top); d.shape(p => { const q = X === L ? 1 : -1; for (let Y = top + 12; Y < floor - 6; Y += 13) { p.moveTo(X + q * 5, Y); p.lineTo(X + q * 14, Y); p.lineTo(X + q * 5, Y + 11); } }); } d.box(L - 16, top, Rr - L + 32, 11);
    // the rope, whole or whipping away
    const ry = top + (yoke - top) * .5; if (!s.cut) d.line([[W / 2, top + 6], [W / 2, yoke - 4]], 6); else { const q = s.rope, a = (1 - q) * 30; d.line([[W / 2, top + 6], [W / 2 + a, top + 6 + (ry - top) * (1 - q) * .6], [W / 2 - a * .4, top + 6 + (ry - top) * (1 - q)]], 6); d.line([[W / 2, yoke - 4], [W / 2 + 6 + q * 14, yoke - 10 - (1 - q) * (yoke - ry) * .8], [W / 2 + 16 + q * 16, yoke - 2]], 6); }
    // the platform, its frame, the spring on top (bent while the rope pulls), the catches
    d.box(L + 17, py, Rr - L - 34, 11, d.INK, 2); d.line([[L + 26, py], [L + 26, yoke + 6], [Rr - 26, yoke + 6], [Rr - 26, py]], 5); const b = s.cut ? 0 : 1, bend = (1 - s.rope) * 16; x.strokeStyle = '#fff'; x.lineWidth = 6; x.lineCap = 'round'; x.beginPath(); const out = s.cut ? s.rope * 12 : 0; x.moveTo(L + 26 - out, yoke + 2 + bend * .6); x.quadraticCurveTo(W / 2, yoke - 6 - bend, Rr - 26 + out, yoke + 2 + bend * .6); x.stroke();
    d.fig('cilindro', W * .5, py + 1, mh * 1.02); d.box(W * .5 + mh * .24, py - mh * .27, mh * .34, mh * .27); d.box(W * .5 - mh * .62, py - mh * .2, mh * .36, mh * .2);
    // the crowd
    const ch = room * .3, F = [['belle1', .03], ['cilindro', .215, 1.12, 1], ['belle3', .36], ['belle2', .97, 1, 1], ['belle5', .84, 1.03, 1], ['belle6', .69, .8, 1], ['belle0', .52, 1.02]]; for (const [n, q, k = 1, f] of F) d.fig(n, W * q, floor + 2, ch * k * .86, {flip: !!f, rim: d.c, rimW: 2.5});
    d.box(0, floor, W, 7);
    if (!d.done) { d.line([[W / 2 - 62, ry], [W / 2 + 62, ry]], 2.5, '#fff', [1, 8]); d.grip(W / 2 - 62 + s.hx, ry, 'one'); }
  },
  fit(d) { d.one = true; },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.h0 = s.hx; return; } s.hx = d.clamp(s.h0 + X - from[0], 0, 124); if (s.hx > 62) return true; },
  lift(d, s) { d.to('hx', 0, .3); },
  half(d, s) { s.hx = 40; },
  end(d, s) { s.cut = 1; Kit.haptic('heavy'); return [['rope', 1, .28, 'power4.out', 0], ['fall', 1, .55, 'bounce.out', .02], ['up', 1, 1.1, 'power3.inOut', .95], ['city', 1, 1.5, 'power2.out', 1.5]]; }
});
