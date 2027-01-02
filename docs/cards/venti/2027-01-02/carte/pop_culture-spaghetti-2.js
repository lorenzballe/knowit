//@ topic: pop_culture
//@ kind: Silhouette
//@ tag: GROW ONE
//@ q: 1957. The BBC shows a harvest of spaghetti from the trees, and viewers ask how to grow one at home. What are they told?
//@ head: Plant it in tomato sauce.
//@ hint: Pull it up.
//@ hintclass: on-dark
//@ sum: “Place a sprig of spaghetti in a tin of tomato sauce and hope for the best,” the BBC is said to have answered.
//@ keep: A serious voice makes anything sound true.
//@ src: Swissinfo, Swiss spaghetti hoax
//@ aria: A big open tin with no label, and one sprig of spaghetti sticking out of it
Due({
  s: {k: 0, up: 0, t: 0}, over: 'APRIL FOOL', choice: 'in tomato sauce', floor: 78, wait: .5, long: 3000,
  idle(d, s) { gsap.to(s, {t: 1, duration: 4, ease: 'none', repeat: -1, onUpdate: d.redraw}); },
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(d.bot, d.bot2 - 4, e), room = floor - top, k = s.k, cw = d.mix(Math.min(W * .54, room * .5), Math.min(W * .34, room * .52), e), ch = cw * .9, cx = W / 2, cy = floor - ch, P = '#FFF6C9', ry = cw * .13;
    x.save(); x.beginPath(); x.rect(0, 0, W, floor + 1); x.clip();
    // the lid bent back, the tin, the sauce
    x.save(); x.translate(cx + cw * .46, cy - ry * .2); x.rotate(.35); d.shape(p => p.ellipse(cw * .1, -cw * .3, cw * .12, cw * .36, 0, 0, 7)); x.restore();
    d.shape(p => { p.moveTo(cx - cw / 2, cy); p.lineTo(cx - cw / 2, floor - ry); p.quadraticCurveTo(cx, floor + ry * 1.2, cx + cw / 2, floor - ry); p.lineTo(cx + cw / 2, cy); }); d.shape(p => p.ellipse(cx, cy, cw / 2, ry, 0, 0, 7)); d.shape(p => p.ellipse(cx, cy, cw * .45, ry * .76, 0, 0, 7), d.done ? '#FF3B30' : '#5A0F28');
    const grow = d.ease(k), th = d.mix(room * .2, cy - top - 4, grow), R = d.mix(0, Math.min(W * .46, th * .9), d.clamp((grow - .15) / .85)), ty = cy - th; this.tip = [cx, ty];
    // the sprig, which becomes a tree
    const sw = Math.sin(s.t * 6.283) * 2; d.shape(p => { const w = d.mix(2.6, cw * .075, grow); p.moveTo(cx - w * 1.5, cy + ry * .1); p.quadraticCurveTo(cx - w * .6, cy - th * .4, cx - w * .7, ty + R * .3); p.lineTo(cx + w * .7, ty + R * .3); p.quadraticCurveTo(cx + w * .6, cy - th * .4, cx + w * 1.5, cy + ry * .1); }, grow > .12 ? d.INK : P);
    if (R > 4) { const N = 22, r = d.rnd(5); for (let i = 0; i < N; i++) { const q = i / (N - 1) * 2 - 1, X = cx + q * R * .96, L = th * (.42 + r() * .3) * d.clamp(grow * 1.3) * (1 - .25 * Math.abs(q)), a = Math.sin((s.t + r()) * 6.283) * 3; if (Math.abs(q) < .07) continue; x.strokeStyle = P; x.lineWidth = d.mix(3.6, 4, e); x.lineCap = 'round'; x.beginPath(); x.moveTo(X, ty + R * .22); x.bezierCurveTo(X - 3, ty + R * .22 + L * .4, X + a + 4, ty + R * .22 + L * .7, X + a, ty + R * .22 + L); x.stroke(); } const f = R * .62; for (const [a, b, c] of [[-.76, .26, .3], [-.42, .06, .4], [0, -.02, .46], [.42, .06, .4], [.76, .26, .3], [-.2, .3, .34], [.25, .3, .34]]) d.disc(cx + a * R, ty + f * (.52 + b), f * c * 1.15, grow > .12 ? d.INK : P); } else { for (const f of [-1, 0, 1]) { x.strokeStyle = P; x.lineWidth = 4.5; x.lineCap = 'round'; x.beginPath(); x.moveTo(cx, cy); x.quadraticCurveTo(cx + f * 6, cy - th * .6, cx + f * (22 + sw), ty + Math.abs(f) * 16); x.stroke(); } }
    d.shape(p => { p.moveTo(cx - cw / 2, cy); p.quadraticCurveTo(cx, cy + ry * 2, cx + cw / 2, cy); p.lineTo(cx + cw / 2, cy + ch * .3); p.lineTo(cx - cw / 2, cy + ch * .3); }); const ly = cy + ch * .3, lh = ch * .46; d.shape(p => { p.moveTo(cx - cw / 2, ly); p.quadraticCurveTo(cx, ly + ry * 1.9, cx + cw / 2, ly); p.lineTo(cx + cw / 2, ly + lh); p.quadraticCurveTo(cx, ly + lh + ry * 1.9, cx - cw / 2, ly + lh); }, '#FFF6C9'); if (!d.done) d.text('?', cx, ly + lh * .5 + ry * .9 + lh * .28, lh * .78, {}); else d.disc(cx, ly + lh * .5 + ry * .9, lh * .36, '#FF3B30'); if (d.done) for (let i = 0; i < 5; i++) { const a = -Math.PI / 2 + (i - 2) * .55, Y = ly + lh * .5 + ry * .9 - lh * .3; d.line([[cx, Y], [cx + Math.cos(a) * lh * .2, Y + Math.sin(a) * lh * .13]], 4, '#00A63E'); }
    d.fig('padrefiglio', d.mix(-W * .3, W * .15, e), floor + 2, room * .32, {alpha: e}); d.fig('contadino', d.mix(W * 1.3, W * .87, e), floor + 2, room * .44, {alpha: e});
    x.restore(); d.box(0, floor, W, d.mix(H, Math.max(0, d.bot2 + 5 - floor), e)); if (!d.done) d.grip(this.tip[0], this.tip[1] + 6, 'v');
  },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.k0 = s.k; return; } s.k = d.clamp(s.k0 + (from[1] - Y) / ((d.bot - d.top) * .36)); if (s.k > .985) return true; },
  lift(d, s) { if (s.k < .4) d.to('k', 0, .5, 'back.out(1.6)'); },
  half(d, s) { s.k = .55; s.t = .3; }, play(d, s) { s.k = 1; },
  end(d, s) { s.k = 1; return [['up', 1, 1.1, 'power3.inOut', .3]]; }
});
