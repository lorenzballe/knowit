//@ topic: space
//@ kind: Silhouette
//@ tag: GO ROUND
//@ q: July 1969. Two men walk on the Moon, and the whole world is watching them. Where is the third one?
//@ head: Behind it, alone.
//@ hint: Drag the spacecraft.
//@ hintclass: on-dark
//@ sum: On every turn Michael Collins lost the radio for about 47 minutes, with the whole Moon between him and everybody else alive.
//@ keep: While two go down, someone keeps the way home open.
//@ src: Smithsonian Air and Space Museum
//@ aria: A huge pale Moon with two tiny astronauts standing on it, and a small spacecraft going round
Due({
  s: {k: 0, up: 0, t: 0}, over: 'NO SIGNAL', choice: 'behind it', floor: 0, wait: .5, long: 3000,
  ship(d, X, Y, h, a, c) { const {x} = d; x.save(); x.translate(X, Y); x.rotate(a); d.shape(p => { p.moveTo(h * .95, 0); p.lineTo(h * .3, -h * .4); p.lineTo(-h * .6, -h * .4); p.lineTo(-h * .6, h * .4); p.lineTo(h * .3, h * .4); }, c); d.shape(p => { p.moveTo(-h * .6, -h * .12); p.lineTo(-h * 1.05, -h * .34); p.lineTo(-h * 1.05, h * .34); p.lineTo(-h * .6, h * .12); }, c); x.restore(); },
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), base = d.mix(H, d.bot2 + 5, e), room = d.mix(H - 82, d.bot2 + 5, e) - top, R = d.mix(Math.min(W * .34, room * .33), Math.min(room * .43, W * .3), e), cx = d.mix(W * .54, W * .42, e), cy = d.mix(top + room * .48, top + room * .52, e);
    x.save(); x.beginPath(); x.rect(0, 0, W, base); x.clip(); d.box(0, d.mix(d.top - 2, top + 2, e), W, H, d.INK); x.beginPath(); x.rect(0, d.mix(d.top - 2, top + 2, e), W, H); x.clip(); const r = d.rnd(12); for (let i = 0; i < 60; i++) d.disc(r() * W, top + 6 + r() * (room - 12), .7 + r() * 1.2, 'rgba(255,255,255,.8)');
    // the Earth, and the radio from the ship to it
    const ex = d.mix(W * .1, W * .07, e), ey = d.mix(top + room * .09, top + room * .5, e), a0 = -2.5, a = a0 + s.k * 2.75, ox = R * 1.36, sx = cx + Math.cos(a) * ox, sy = cy + Math.sin(a) * ox * .98, lost = d.clamp((s.k - .72) / .16);
    d.disc(ex, ey, 17, '#2B5CFF'); d.shape(p => { p.ellipse(ex - 4, ey - 4, 7, 5, .5, 0, 7); p.ellipse(ex + 6, ey + 7, 5, 4, -.4, 0, 7); }, '#00D451');
    if (d.done) { x.globalAlpha = e; d.line([[ex + 18, ey], [cx - R, ey]], 3, '#FFC400', [1, 9]); x.globalAlpha = 1; } if (!d.done) { x.globalAlpha = 1 - lost; d.line([[ex + 16, ey + 3], [sx, sy]], 2.5, '#FFC400', [1, 9]); x.globalAlpha = 1; }
    x.strokeStyle = 'rgba(255,255,255,.4)'; x.lineWidth = 1.8; x.setLineDash([2, 8]); x.lineCap = 'round'; x.beginPath(); x.arc(cx, cy, ox, 0, 7); x.stroke(); x.setLineDash([]);
    d.disc(cx, cy, R, '#FFF6C9'); for (const [q, w, z] of [[-.4, .3, .17], [.35, .42, .22], [-.1, -.28, .1], [.42, -.22, .13], [-.55, -.2, .08], [.05, .7, .1]]) d.disc(cx + q * R, cy + w * R, z * R, '#E3D79C');
    // the two everybody is watching
    const ah = R * .24, n = [[-.42, 0], [-.18, 1]]; for (const [g, f] of n) { x.save(); x.translate(cx, cy); x.rotate(g); const Y = -R; d.box(-ah * .17, Y - ah * .72, ah * .34, ah * .5, '#fff', ah * .1); d.disc(0, Y - ah * .82, ah * .2, '#fff'); d.box(-ah * .1, Y - ah * .9, ah * .24, ah * .14, d.INK, 3); d.box(-ah * .15, Y - ah * .26, ah * .12, ah * .28, '#fff', 2); d.box(ah * .03, Y - ah * .26, ah * .12, ah * .28, '#fff', 2); x.restore(); }
    const px = d.mix(sx, W * .87, e), py = d.mix(sy, top + room * .5, e); this.at = [px, py]; this.ship(d, px, py, d.mix(19, Math.min(26, room * .12), e), d.mix(a + Math.PI / 2, 1.35, e), '#fff');
    x.restore(); if (!d.done) { d.grip(px + Math.cos(a) * 0, py + 34, a + Math.PI / 2, 17); d.text(lost > .5 ? 'No signal' : 'Houston hears him', W / 2, H - 62, 15, {color: '#FFC400', sans: 1, w: 700}); }
  },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.k0 = s.k; return; } s.k = Math.max(s.k, d.clamp(s.k0 + ((X - from[0]) + Math.max(0, Y - from[1]) * .8) / (d.W * .78))); if (s.k > .985) return true; },
  half(d, s) { s.k = .5; }, play(d, s) { s.k = 1; },
  end(d, s) { s.k = 1; return [['up', 1, 1.3, 'power3.inOut', .3]]; }
});
