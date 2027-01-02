//@ topic: cinema
//@ kind: Silhouette
//@ tag: DESTROY IT
//@ q: 1925. A court case ends, and every copy of this vampire film must be destroyed. So how can we still watch it?
//@ head: A few had already got away.
//@ hint: Drag the flame up.
//@ hintclass: on-dark
//@ sum: It was “Dracula” under another name, and Bram Stoker’s widow won. But some prints of “Nosferatu” survived.
//@ keep: You can order a thing gone. You cannot count its copies.
//@ src: Brenton Film, 2015
//@ aria: The shadow of a vampire with long fingers on a frame of film
Due({
  s: {k: 0, up: 0, t: 0}, over: 'STILL HERE', choice: 'some got away', floor: 78, wait: .5, long: 3200,
  edge(d, x0, w, y) { const r = d.rnd(9), L = []; for (let i = 0; i <= 44; i++) L.push([x0 + i * w / 44, y + Math.sin(i * .5) * 9 + Math.abs(Math.sin(i * .83 + 1)) * 13 + (r() - .5) * 5]); return L; },
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(d.bot, d.bot2 - 4, e), room = floor - top;
    if (e < 1) {
      const fh = (d.bot - d.top) * .9, fw = Math.min(W * .86, fh * .82), fx = (W - fw) / 2, fy = d.top, yb = fy + fh * (.985 - s.k * 1.05); x.save(); x.globalAlpha = 1 - d.clamp(e * 3);
      x.save(); x.beginPath(); const L = this.edge(d, fx - 4, fw + 8, yb); x.moveTo(fx - 4, fy - 10); x.lineTo(fx + fw + 4, fy - 10); for (const p of [...L].reverse()) x.lineTo(...p); x.closePath(); x.clip();
      d.box(fx, fy, fw, fh, d.INK, 6); for (let i = 0; i < 12; i++) for (const X of [fx + 6, fx + fw - 17]) d.box(X, fy + 9 + i * fh / 12, 11, 13, d.c, 2); d.box(fx + 24, fy + 10, fw - 48, fh - 20, '#FFF6C9', 3);
      x.save(); x.beginPath(); x.rect(fx + 24, fy + 10, fw - 48, fh - 20); x.clip(); d.fig('nosferatu', fx + fw * .52, fy + fh * 1.02, fh * .93); x.restore(); x.restore();
      if (s.k > 0) { d.line(L, 9, '#FF7A1A'); d.line(L.map(p => [p[0], p[1] + 5]), 5, '#FFC400'); } x.restore();
      if (!d.done) { const Y = yb, X = W / 2, f = 30; d.shape(p => { p.moveTo(X, Y - f * 1.5); p.bezierCurveTo(X + f * .2, Y - f * .7, X + f * .95, Y - f * .4, X + f * .7, Y + f * .35); p.bezierCurveTo(X + f * .5, Y + f * .95, X - f * .5, Y + f * .95, X - f * .7, Y + f * .35); p.bezierCurveTo(X - f * .9, Y - f * .3, X - f * .25, Y - f * .5, X, Y - f * 1.5); }, '#FF7A1A'); d.grip(X, Y + 6, 'v', 17); }
    }
    if (e > 0) { // he comes up the wall
      x.save(); x.beginPath(); x.rect(0, top, W, floor - top + 1); x.clip(); x.globalAlpha = d.clamp(e * 1.6); d.box(0, top, W, room, '#FFF6C9'); const n = 6; for (let i = 0; i < n; i++) d.box(W * (.0 + i * .2), floor - room * .07 * (i + 1), W, room * .5, '#C9B5FF'); d.fig('nosferatu', W * .56 + (1 - e) * W * .5, floor + room * .1, room * 1.02, {}); x.restore(); }
    d.box(0, floor, W, d.mix(H, Math.max(0, d.bot2 + 5 - floor), e));
  },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.k0 = s.k; return; } s.k = Math.max(s.k, d.clamp(s.k0 + (from[1] - Y) / ((d.bot - d.top) * .72))); if (s.k > .985) return true; },
  half(d, s) { s.k = .42; }, play(d, s) { s.k = 1; },
  end(d, s) { s.k = 1; return [['up', 1, 1.5, 'power3.inOut', .5]]; }
});
