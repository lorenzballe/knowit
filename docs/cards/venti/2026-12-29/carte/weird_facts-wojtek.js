//@ topic: weird_facts
//@ kind: Silhouette
//@ tag: GIVE HIM THE CAP
//@ q: 1944. A Polish company sails to the war in Italy, with the bear it has raised. How does he get on board?
//@ head: As a soldier.
//@ hint: Put the cap on him.
//@ sum: He is said to have been signed up as a private: Wojtek. He sailed, and the company’s badge became a bear carrying a shell.
//@ keep: People bend a rule for the one they can’t leave behind.
//@ src: HistoryNet, Private Wojtek
//@ aria: An enormous standing bear between tiny soldiers, and a white cap on the ground
Due({
  s: {cx: 0, cy: 0, on: 0, up: 0, w: 0}, over: 'PRIVATE WOJTEK', choice: 'as a soldier', floor: 78, wait: .45, long: 2900,
  cap(d, X, Y, w, rot) { const {x} = d; x.save(); x.translate(X, Y); x.rotate(rot); x.scale(w / 100, w / 100); x.lineJoin = 'round'; d.shape(p => { p.moveTo(-40, -2); p.lineTo(-54, -27); p.quadraticCurveTo(-56, -36, -44, -38); p.quadraticCurveTo(4, -50, 50, -43); p.quadraticCurveTo(58, -40, 54, -31); p.lineTo(42, -2); p.closePath(); }, '#fff'); d.shape(p => { p.moveTo(-40, -5); p.lineTo(42, -5); p.lineTo(40, 12); p.quadraticCurveTo(0, 17, -38, 12); p.closePath(); }, '#fff'); d.box(-42, -5, 86, 4.5, d.INK); d.shape(p => { p.moveTo(16, 11); p.lineTo(41, 8); p.quadraticCurveTo(62, 12, 70, 23); p.quadraticCurveTo(44, 24, 16, 17); p.closePath(); }, '#fff'); x.strokeStyle = d.INK; x.lineWidth = 2.4; x.beginPath(); x.moveTo(18, 12.5); x.quadraticCurveTo(32, 13, 42, 8); x.stroke(); d.disc(26, -23, 6, d.INK); x.restore(); },
  spot(d, s) { const e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(d.bot, d.bot2 - 4, e), room = floor - top, deck = floor - d.mix(0, room * .25, e), h = d.mix(room * .93, room * .68, e), bx = d.W * d.mix(.53, .5, e); return {top, floor, room, deck, h, bx, hx: bx + h * .06, hy: deck - h * .972, w: h * .3}; },
  draw(d, s) {
    const {x, W, H} = d, e = s.up, g = this.spot(d, s), {floor, room, deck, h, bx} = g, sh = d.mix(room * .3, room * .27, e);
    x.save(); x.beginPath(); x.rect(0, 0, W, floor + 1); x.clip(); d.disc(bx, d.mix(floor - room * .44, deck - h * .5, e), d.mix(Math.min(W * .46, room * .5), room * .46, e), '#F08BFF');
    d.fig('orsoinpiedi', bx, deck + 2, h);
    d.fig('soldati20', d.mix(W * .15, W * .24, e), deck + 2, sh, {flip: true}); d.fig('soldati20', d.mix(W * .88, W * .76, e), deck + 2, sh);
    if (e > 0) { const y = deck, b = floor, off = (1 - e) * W * .9; x.save(); x.translate(off * 0, (1 - e) * room * .3); d.shape(p => { p.moveTo(W * .02, y); p.lineTo(W * .93, y); p.lineTo(W * .99, y - 9); p.lineTo(W * .9, b + 4); p.lineTo(W * .09, b + 4); p.closePath(); }); for (let i = 0; i < 9; i++) d.disc(W * (.17 + i * .082), y + (b - y) * .45, 5.5); x.restore(); }
    x.restore(); d.box(0, floor, W, d.mix(H, Math.max(0, d.bot2 + 5 - floor), e)); if (e > .5) { x.save(); x.strokeStyle = '#fff'; x.lineWidth = 3; x.globalAlpha = (e - .5) * 2; x.beginPath(); for (let X = -8; X < W + 20; X += 22) { x.moveTo(X, floor - 2); x.quadraticCurveTo(X + 5.5, floor - 8, X + 11, floor - 2); x.quadraticCurveTo(X + 16.5, floor + 3, X + 22, floor - 2); } x.stroke(); x.restore(); }
    const on = s.on, X = d.mix(s.cx, g.hx, on), Y = d.mix(s.cy, g.hy, on); this.cap(d, X, Y, d.mix(78, g.w, on), d.mix(-.05, .2, on)); if (!d.done) d.grip(X, Y + 34, 'v');
  },
  home(d) { return [d.W * .5, d.bot - 74]; },
  fit(d, s) { if (!d.done && !s.on) [s.cx, s.cy] = this.home(d); },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.x0 = s.cx; s.y0 = s.cy; return; } s.cx = s.x0 + X - from[0]; s.cy = s.y0 + Y - from[1]; const g = this.spot(d, s); if (Math.hypot(s.cx - g.hx, s.cy - g.hy) < 44) return true; },
  lift(d, s) { const [a, b] = this.home(d); d.to('cx', a, .5, 'back.out(1.4)'); d.to('cy', b, .5, 'back.out(1.4)'); },
  half(d, s) { s.cx = d.W * .72; s.cy = d.top + (d.bot - d.top) * .34; }, play() {},
  end(d, s) { return [['on', 1, .35, 'back.out(1.6)', 0], ['up', 1, 1.1, 'power3.inOut', .45]]; }
});
