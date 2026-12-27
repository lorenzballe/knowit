// The hand the courses' covers and lessons are drawn with: shapes with crisp
// edges, light falling from one side, and shade laid down as grain of ink,
// as in a print, so nothing looks like a flat drawing (owner, 27 December
// 2026: covers in one colour look "tutta in tinta unita"). Loaded in a page by
// draw.cjs, beside covers.js.
const TAU = Math.PI * 2;
function rng(seed) { let s = seed >>> 0; return () => ((s = (Math.imul(s ^ (s >>> 15), 0x2c1b3c6d) + 0x9e3779b9) >>> 0) / 4294967296); }
class Hand {
  constructor(w, h, k, seed = 7) {           // w,h in units; k pixels a unit
    this.w = w; this.h = h; this.k = k;
    this.c = document.createElement('canvas'); this.c.width = Math.round(w * k); this.c.height = Math.round(h * k);
    this.x = this.c.getContext('2d'); this.x.scale(k, k); this.x.lineCap = 'round'; this.x.lineJoin = 'round';
    this.o = document.createElement('canvas'); this.o.width = this.c.width; this.o.height = this.c.height;
    this.ox = this.o.getContext('2d', { willReadFrequently: true }); this.ox.scale(k, k);
    const r = rng(seed), n = this.c.width * this.c.height; this.n = new Float32Array(n); this.r = r;
    for (let i = 0; i < n; i++) this.n[i] = r();
    this.m = [new DOMMatrix()];
  }
  // where the drawing stands: every path goes through this
  at(m, fn) { this.m.push(this.m[this.m.length - 1].multiply(m)); fn(); this.m.pop(); }
  move(x, y, s = 1, rot = 0, fn) { this.at(new DOMMatrix().translate(x, y).rotate(rot).scale(s), fn); }
  p(d) { const p = d instanceof Path2D ? d : new Path2D(d), q = new Path2D(); q.addPath(p, this.m[this.m.length - 1]); return q; }
  circle(x, y, r) { const p = new Path2D(); p.arc(x, y, r, 0, TAU); return p; }
  oval(x, y, rx, ry, rot = 0) { const p = new Path2D(); p.ellipse(x, y, rx, ry, rot * Math.PI / 180, 0, TAU); return p; }
  rect(x, y, w, h, r = 0) { const p = new Path2D(); r ? p.roundRect(x, y, w, h, r) : p.rect(x, y, w, h); return p; }
  pt(x, y) { const q = this.m[this.m.length - 1].transformPoint(new DOMPoint(x, y)); return [q.x, q.y]; }
  sc() { const m = this.m[this.m.length - 1]; return Math.hypot(m.a, m.b); }
  lin(x0, y0, x1, y1, stops) { const [a, b] = this.pt(x0, y0), [c, d] = this.pt(x1, y1), g = this.x.createLinearGradient(a, b, c, d); for (const [t, col] of stops) g.addColorStop(t, col); return g; }
  rad(x, y, r, stops, r0 = 0, fx = x, fy = y) { const [a, b] = this.pt(x, y), [c, d] = this.pt(fx, fy), s = this.sc(), g = this.x.createRadialGradient(c, d, r0 * s, a, b, r * s); for (const [t, col] of stops) g.addColorStop(t, col); return g; }
  fill(d, col, { rule = 'nonzero', blend, alpha = 1, blur = 0, clip } = {}) {
    const x = this.x; x.save(); if (clip) for (const c of [].concat(clip)) x.clip(this.p(c)); if (blend) x.globalCompositeOperation = blend; x.globalAlpha = alpha; if (blur) x.filter = `blur(${blur * this.k * this.sc()}px)`;
    x.fillStyle = col; x.fill(this.p(d), rule); x.restore();
  }
  line(d, col, w, { blend, alpha = 1, blur = 0, clip, dash } = {}) {
    const x = this.x; x.save(); if (clip) for (const c of [].concat(clip)) x.clip(this.p(c)); if (blend) x.globalCompositeOperation = blend; x.globalAlpha = alpha; if (blur) x.filter = `blur(${blur * this.k * this.sc()}px)`;
    if (dash) x.setLineDash(dash.map(v => v * this.sc())); x.strokeStyle = col; x.lineWidth = w * this.sc(); x.stroke(this.p(d)); x.restore();
  }
  // shade: a gradient of alphas turned into grain of one colour. mix 1 = all grain, 0 = smooth
  shade(d, grad, col, { mix = .75, clip, rule = 'nonzero', blend, alpha = 1, line = 0, blur = 0, cell = 1 } = {}) {
    const { o, ox, x } = this; ox.save(); ox.setTransform(1, 0, 0, 1, 0, 0); ox.clearRect(0, 0, o.width, o.height); ox.restore();
    ox.save(); if (clip) for (const c of [].concat(clip)) ox.clip(this.p(c)); if (blur) ox.filter = `blur(${blur * this.k * this.sc()}px)`;
    if (line) { ox.strokeStyle = grad; ox.lineWidth = line * this.sc(); ox.lineCap = 'round'; ox.stroke(this.p(d)); } else { ox.fillStyle = grad; ox.fill(this.p(d), rule); } ox.restore();
    const im = ox.getImageData(0, 0, o.width, o.height), q = im.data, [r, g, b] = hex(col), W = o.width;
    for (let i = 0, j = 0; i < q.length; i += 4, j++) {
      const a = q[i + 3] / 255; if (a === 0) continue;
      let n = this.n[j]; if (cell > 1) { const px = j % W, py = (j / W) | 0; n = this.n[((py / cell) | 0) * W + ((px / cell) | 0)]; }
      const hard = Math.min(1, Math.max(0, (a - n) * 7 + .5)); // soft edged dots
      q[i] = r; q[i + 1] = g; q[i + 2] = b; q[i + 3] = 255 * (a >= 1 ? 1 : (a * (1 - mix) + hard * mix));
    }
    ox.putImageData(im, 0, 0); x.save(); x.setTransform(1, 0, 0, 1, 0, 0); if (blend) x.globalCompositeOperation = blend; x.globalAlpha = alpha; x.drawImage(o, 0, 0); x.restore();
  }
  // the paper's grain over all of it
  finish({ light = .055, dark = .07 } = {}) {
    const im = this.x.getImageData(0, 0, this.c.width, this.c.height), q = im.data, r = this.r;
    for (let i = 0; i < q.length; i += 4) { const n = r() + r() - 1, k = n > 0 ? n * light * 255 : n * dark * 255; q[i] += k; q[i + 1] += k; q[i + 2] += k; }
    this.x.putImageData(im, 0, 0); return this.c;
  }
}
function hex(c) { const v = parseInt(c.slice(1), 16); return [v >> 16, (v >> 8) & 255, v & 255]; }
const a = (c, t) => { const [r, g, b] = hex(c); return `rgba(${r},${g},${b},${t})`; };
const W1 = t => `rgba(255,255,255,${t})`;
