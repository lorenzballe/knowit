//@ topic: maths
//@ kind: Crowd
//@ tag: MOVE THEM ALONG
//@ q: A hotel has endless rooms, and every one is taken. A guest walks in. Is there a room for him?
//@ head: Always.
//@ hint: Push the first guest.
//@ sum: Everyone moves one door along: 1 goes to 2, 2 goes to 3, and so on without end. There is no last guest left in the corridor, and room 1 is free.
//@ keep: Endless plus one is still endless.
//@ src: Helge Kragh, Hilbert’s Infinite Hotel, 2014
//@ aria: A row of lit doors with a guest in each, getting smaller towards the horizon without ever ending
const P = ['belle2', 'sessanta0', 'belle1', 'belle6', 'belle3', 'belle5', 'belle2', 'belle0'], Q = .745;
Due({
  s: {k: 0, up: 0, g: 0}, over: 'ROOM 1 IS FREE', choice: 'always', floor: 78, wait: .5, long: 3000,
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(d.bot, d.bot2 - 4, e), room = floor - top, x0 = W * .27, vx = W * 1.03, vy = top + room * .5, hT = room * .5, hB = room * .42, at = p => vx - (vx - x0) * Q ** p, f = p => Q ** p;
    x.save(); x.beginPath(); x.rect(0, 0, W, floor); x.clip();
    d.shape(p => { p.moveTo(x0, vy - hT); p.lineTo(vx, vy); p.lineTo(x0, vy + hB); }, d.INK); d.box(x0 - 7, vy - hT - 8, 9, hT + hB + 8);
    const door = (i, inset = 0) => p => { const a = i + .13 + inset, b = i + .9, t = .6, u = .97; p.moveTo(at(a), vy - hT * t * f(a)); p.lineTo(at(b), vy - hT * t * f(b)); p.lineTo(at(b), vy + hB * u * f(b)); p.lineTo(at(a), vy + hB * u * f(a)); p.closePath(); };
    for (let i = 0; i < 24; i++) { d.shape(door(i), '#FFF6C9'); if (i < 9) d.text(String(i + 1), at(i + .5), vy - hT * .7 * f(i + .5), 27 * f(i), {color: '#fff'}); }
    // every guest, on the way from one door to the next
    for (let i = 0; i < 16; i++) { const p = i + s.k, c = Math.floor(p); x.save(); x.beginPath(); door(c)(x); if (p > c) door(c + 1)(x); x.clip(); const q = p + .5; d.fig(P[i % P.length], at(q), vy + hB * .97 * f(q), (hT * .52 + hB * .97) * f(q)); x.restore(); }
    // the one who has just arrived
    const h = room * .48, g = s.g; const guest = (X, Y, h) => { d.fig('cilindro', X, Y, h, {flip: true}); d.box(X + h * .1, Y - h * .28, h * .2, h * .15, d.INK, 2); d.line([[X + h * .16, Y - h * .28], [X + h * .17, Y - h * .32], [X + h * .23, Y - h * .32], [X + h * .24, Y - h * .28]], h * .018); }; if (g < .55) { x.save(); x.globalAlpha = 1 - d.clamp((g - .4) / .15); guest(d.mix(W * .11, x0 - 8, g / .55), floor + 1 - Math.abs(Math.sin(g * 22)) * 3, h); x.restore(); } if (g > .4) { x.save(); x.beginPath(); door(0)(x); x.clip(); guest(d.mix(at(0), at(.47), d.clamp((g - .4) / .6)), vy + hB * .97 * f(.5), (hT * .5 + hB * .97) * f(.5)); x.restore(); }
    x.restore(); d.box(0, floor, W, d.mix(H, Math.max(0, d.bot2 + 5 - floor), e));
    if (!d.done) d.grip(d.clamp(at(.5 + s.k), 0, W - 30), vy + hB * .3 * f(.5 + s.k), 'one');
  },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.k0 = s.k; return; } s.k = d.clamp(s.k0 + (X - from[0]) / (d.W * .3)); if (s.k > .985) return true; },
  lift(d, s) { if (s.k > .6) { s.k = 1; return true; } d.to('k', 0, .35); },
  half(d, s) { s.k = .45; }, play(d, s) { s.k = 1; },
  end(d, s) { return [['k', 1, .25, 'power2.out', 0], ['up', 1, 1, 'power3.inOut', .3], ['g', 1, 1.5, 'power1.inOut', .8]]; }
});
