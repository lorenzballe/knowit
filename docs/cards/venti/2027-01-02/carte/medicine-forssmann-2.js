//@ topic: medicine
//@ kind: Silhouette
//@ tag: X-RAY HIM
//@ q: 1929. On an X-ray, a thin tube runs up a man’s arm and into his beating heart. Who put it there?
//@ head: He did it himself.
//@ hint: Slide the plate down.
//@ hintclass: on-dark
//@ sum: Werner Forssmann pushed 65 cm of it up his own vein, then walked to the X-ray room. He shared a Nobel Prize in 1956.
//@ keep: The brave step and the reckless one can be the same step.
//@ src: NobelPrize.org, Werner Forssmann
//@ aria: The black figure of a man, and a bright X-ray plate over him that shows his bones
const P = [[150, -560], [132, -592], [128, -640], [121, -690], [112, -745], [98, -788], [74, -806], [46, -806], [24, -792], [10, -768], [4, -736], [6, -712]];
Due({
  s: {k: 0, up: 0, beat: 0}, over: '65 CM', choice: 'himself', floor: 78, wait: .5, long: 3000,
  geo(d, s) { const e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(d.bot, d.bot2 - 4, e), room = floor - top, h = Math.min(room * d.mix(2, 2.5, e), d.W * d.mix(2.4, 2.1, e)), pw = d.mix(Math.min(d.W * .78, h * .36), Math.min(d.W * .9, h * .47), e), ph = d.mix(room * .42, room * .96, e), py = d.mix(d.mix(top + 6, floor - ph - 6, s.k), top, e); return {top, floor, room, h, pw, ph, py, foot: top + h + 4}; },
  draw(d, s) {
    const {x, W, H} = d, e = s.up, g = this.geo(d, s), {floor, h, pw, ph, py, foot} = g, k = h / 1000, cx = W / 2, S = p => [cx + p[0] * k, foot + p[1] * k];
    x.save(); x.beginPath(); x.rect(0, 0, W, floor + 1); x.clip(); d.fig('corpo', cx, foot, h);
    // what the plate shows
    const px = cx - pw / 2; x.save(); x.beginPath(); x.roundRect(px, py, pw, ph, 10); x.clip(); d.box(px, py, pw, ph, '#FFF6C9'); d.fig('corpo', cx, foot, h, {color: '#3A0A0A'});
    const bone = '#FFF6C9'; d.line([S([0, -850]), S([0, -470])], 15 * k, bone); for (let i = 0; i < 8; i++) { const y = -806 + i * 30, w = [48, 66, 78, 84, 86, 82, 72, 54][i]; for (const f of [-1, 1]) { const a = S([f * 6, y]), b = S([f * w, y + 16]), c = S([f * w * .55, y + 46]); x.strokeStyle = bone; x.lineWidth = 9 * k; x.lineCap = 'round'; x.beginPath(); x.moveTo(...a); x.bezierCurveTo(a[0] + f * 30 * k, a[1] - 16 * k, b[0] + f * 8 * k, b[1] - 20 * k, b[0], b[1]); x.quadraticCurveTo(b[0] - f * 2 * k, c[1], c[0], c[1]); x.stroke(); } }
    for (const f of [-1, 1]) { d.line([S([f * 8, -830]), S([f * 100, -822])], 10 * k, bone); d.line([S([f * 116, -806]), S([f * 128, -620])], 13 * k, bone); d.line([S([f * 132, -606]), S([f * 150, -460])], 9 * k, bone); }
    d.disc(...S([0, -936]), 42 * k, bone); d.box(S([-22, 0])[0], S([0, -915])[1], 44 * k, 40 * k, bone, 9 * k); for (const f of [-1, 1]) d.disc(...S([f * 16, -940]), 10 * k, '#3A0A0A'); d.shape(p => { const a = S([0, -926]); p.moveTo(a[0], a[1]); p.lineTo(a[0] + 5 * k, a[1] + 11 * k); p.lineTo(a[0] - 5 * k, a[1] + 11 * k); }, '#3A0A0A'); for (let i = -2; i < 3; i++) d.line([S([i * 8, -904]), S([i * 8, -890])], 2.5 * k, '#3A0A0A');
    const b = 1 + .12 * s.beat, [hx, hy] = S([14, -712]), r = 40 * k * b; d.line([[hx - r * .15, hy - r * .5], [hx - r * .28, hy - r * 1.45]], r * .42, '#C4141B'); x.strokeStyle = '#FF3B30'; x.lineWidth = r * .4; x.beginPath(); x.moveTo(hx + r * .2, hy - r * .5); x.bezierCurveTo(hx + r * .1, hy - r * 1.5, hx + r * .95, hy - r * 1.5, hx + r * .85, hy - r * .75); x.stroke(); d.shape(p => { p.moveTo(hx - r * .75, hy - r * .35); p.bezierCurveTo(hx - r * .7, hy - r * .95, hx + r * .5, hy - r * 1.05, hx + r * .95, hy - r * .4); p.bezierCurveTo(hx + r * 1.35, hy + r * .25, hx + r * 1.05, hy + r * 1.05, hx + r * .7, hy + r * 1.25); p.bezierCurveTo(hx + r * .1, hy + r * 1.15, hx - r * .85, hy + r * .5, hx - r * .75, hy - r * .35); }, '#FF3B30');
    const T = P.map(S); T.unshift(S([190, -470])); x.lineJoin = 'round'; d.line(T, 15 * k, '#3A0A0A'); d.line(T, 8.5 * k, '#FFC400'); x.restore();
    x.strokeStyle = '#fff'; x.lineWidth = 6; x.beginPath(); x.roundRect(px, py, pw, ph, 10); x.stroke(); x.restore();
    d.box(0, floor, W, d.mix(H, Math.max(0, d.bot2 + 5 - floor), e)); if (!d.done) d.grip(px + pw - 6, py + ph / 2, 'v');
  },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.k0 = s.k; return; } const g = this.geo(d, s); s.k = Math.max(s.k, d.clamp(s.k0 + (Y - from[1]) / (g.room - g.ph))); if (s.k > .985) return true; },
  half(d, s) { s.k = .5; }, play(d, s) { s.k = 1; },
  end(d, s) { s.k = 1; if (!Kit.calm) gsap.to(s, {beat: 1, duration: .18, repeat: 11, yoyo: true, repeatDelay: .32, onUpdate: d.redraw}); return [['up', 1, 1.1, 'power3.inOut', .25]]; }
});
