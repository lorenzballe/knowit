//@ topic: cinema
//@ kind: Silhouette
//@ tag: HOLD TO KISS
//@ q: Hollywood, 1946. A kiss is said to last three seconds at most. How does Hitchcock film one that goes on for two and a half minutes?
//@ head: He keeps stopping.
//@ hint: Press and hold.
//@ hintclass: on-dark
//@ sum: “Notorious” strings together at least twenty kisses, none over three seconds, and has the two of them talk in between.
//@ keep: Read a rule closely and it shows you the door.
//@ src: Hitchcock and the Censors, 2019
//@ aria: Two faces in profile, close to each other, in front of a round light
Due({
  s: {gap: 1, t: 0, up: 0, all: 0, n: 0}, over: '2 MINUTES 30', choice: 'he kept stopping', floor: 74,
  draw(d, s) {
    const {x, W, H} = d, e = s.up, base = d.mix(d.bot, d.bot2 + 2, e), top = d.mix(d.top + 6, d.top2 + 8, e), h = Math.min((base - top) * d.mix(.92, .9, e), W * 1.06), R = Math.min(W * .44, (base - top) * .47, (base - top - 19) / 2), cy = top + R + 4, g = -W * .052 + s.gap * W * .15, lean = (1 - s.gap) * .05;
    x.save(); x.beginPath(); x.rect(0, 0, W, base); x.clip(); d.disc(W / 2, cy, R);
    d.fig('uomo', W / 2 - g / 2 - h * .385 - lean * h * .5, base + 6, h, {rot: lean}); d.fig('donna2', W / 2 + g / 2 + h * .325 + lean * h * .5, base + 6, h * .97, {rot: -lean}); x.restore(); d.box(0, base, W, d.mix(H - d.bot + 1, 6, e));
    const sec = s.all > 0 ? s.all * 150 : s.t * 3; if (!d.done || s.all > 0) { x.strokeStyle = '#fff'; x.lineWidth = 6; x.lineCap = 'round'; x.beginPath(); x.arc(W / 2, cy, R + 9, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * (d.done ? (s.all * 20) % 1 || (s.all >= 1 ? 1 : 0) : Math.max(.0001, s.t))); x.stroke(); }
    if (!d.done) d.text(Math.ceil(3 - s.t * 3 - .001) || 3, W - 30, cy - R + 26, 34, {align: 'right', color: '#fff'});
  },
  press(d, s) { d.to('gap', 0, .28, 'power2.out'); s.t = 0; Kit.haptic('light'); if (Kit.calm) return; gsap.to(s, {t: 1, duration: 3, ease: 'none', overwrite: 'auto', onUpdate: d.redraw, onComplete: () => { d.to('gap', 1, .35); d.tag('CUT!'); Kit.haptic('warning'); s.n++; if (s.n >= 2) d.finish(); else d.hint('Three seconds.<br>Now again.'); }}); },
  lift(d, s) { if (s.t >= 1) return; if (typeof gsap !== 'undefined') gsap.killTweensOf(s, 't'); d.to('gap', 1, .35); s.n++; if (s.n >= 3) return true; d.hint('Again. Three<br>seconds at most.'); },
  half(d, s) { s.gap = 0; s.t = .55; },
  end(d, s) { if (Kit.calm) return [['up', 1], ['all', 1], ['gap', 0]]; gsap.killTweensOf(s); gsap.to(s, {gap: 0, duration: .16, repeat: 12, yoyo: true, ease: 'sine.inOut', onUpdate: d.redraw}); return [['up', 1, 1, 'power3.inOut', .3], ['all', 1, 2.3, 'power1.inOut', .1]]; }
});
