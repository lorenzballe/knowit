//@ topic: life
//@ kind: Crowd
//@ tag: WHICH WAY?
//@ q: Harvard followed the same men for almost 80 years. At 50, what best predicted who would be healthy at 80?
//@ head: The people around them.
//@ hint: Walk him to the answer.
//@ sum: How happy they were with their relationships told more than cholesterol did. It is a link, not proof of a cause.
//@ keep: Look after your friends the way you look after your heart.
//@ src: Harvard Gazette, 2017
//@ aria: An old man between a tube of blood marked Cholesterol and a group of people
const G = [['sessanta1', .98, 1, 0], ['belle2', .72, .9, 0], ['padre', .84, 1, 1], ['belle5', .62, .96, 0], ['sessanta0', .92, .98, 0], ['belle3', .54, .86, 1]];
Due({
  s: {k: 0, up: 0, no: 0}, over: 'NOT ALONE', choice: 'the people', floor: 84, wait: .4, long: 2800,
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(d.bot, d.bot2 - 4, e), room = floor - top, k = s.k, h = d.mix(Math.min(room * .7, W * .62), room * .7, e), R = d.mix(d.mix(room * .3, room * .48, k), room * .5, e), SX = d.mix(W * .78, W * .5, d.clamp(k + e));
    x.save(); x.beginPath(); x.rect(0, 0, W, floor + 1); x.clip(); d.disc(SX, floor - R * .62, R, '#FFF6C9');
    const mid = W * .5; for (const [n, q, m, f] of G) { const X0 = W * q, side = (q - .76) * W * 1.15; d.fig(n, d.mix(X0 + W * .2, mid + side + (q > .76 ? W * .15 : -W * .12), d.clamp(k * 1.1 - .1)), floor + 2, h * m, {flip: !!f, rim: '#FFF6C9', rimW: 2.2}); }
    if (e < .5) { const a = 1 - d.clamp(k * 2.2), tx = W * .105, ty = floor - h * .1, tw = W * .085, th = h * .5; if (a > 0) { x.save(); x.globalAlpha = a; d.shape(p => { p.moveTo(tx - tw / 2, ty - th); p.lineTo(tx + tw / 2, ty - th); p.lineTo(tx + tw / 2, ty - tw / 2); p.arc(tx, ty - tw / 2, tw / 2, 0, Math.PI); p.closePath(); }, '#fff'); d.shape(p => { p.moveTo(tx - tw / 2 + 3, ty - th * .62); p.lineTo(tx + tw / 2 - 3, ty - th * .62); p.lineTo(tx + tw / 2 - 3, ty - tw / 2); p.arc(tx, ty - tw / 2, tw / 2 - 3, 0, Math.PI); p.closePath(); }, '#E0322B'); d.box(tx - tw * .72, ty - th - 7, tw * 1.44, 9, d.INK, 3); d.text('Cholesterol', 16, ty - th - 20, 14.5, {align: 'left', sans: 1, w: 700}); x.restore(); } }
    this.at = [d.mix(W * .42, mid, k) - s.no * W * .2, floor - h * .5]; d.fig('vecchio', this.at[0], floor + 2, h * 1.02, {flip: s.no < .1, rim: k > .5 ? '#FFF6C9' : d.c, rimW: 3}); x.restore();
    d.box(0, floor, W, 7); if (!d.done) d.grip(this.at[0] + 4, floor - h * .42, 'h');
  },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.k0 = s.k; return; } const g = (X - from[0]) / (d.W * .34); s.k = d.clamp(s.k0 + g); s.no = d.clamp(-g * 1.7); if (s.no > .95 && !s.said) { s.said = 1; Kit.haptic('error'); d.hint('That told less.'); } if (s.k > .985) return true; },
  lift(d, s) { s.said = 0; d.to('no', 0, .6, 'back.out(1.4)'); if (s.k < .5) d.to('k', 0, .5); },
  half(d, s) { s.k = .5; }, play(d, s) { s.k = 1; },
  end(d, s) { s.k = 1; return [['up', 1, 1.1, 'power3.inOut', .25]]; }
});
