// The roads: a ground seen from above and ahead, and a road that winds on it to
// the horizon. Everything laid on the road goes through `G`, so what crosses it
// (keys, sleepers, slabs) is foreshortened as the road is.
const SW = 800, SH = 1300, CX = 400, HY = 520;            // units; the horizon
const TILT = 1.25;                                        // how steeply it is looked down on
const DEPTH = SH - HY;                                    // from the horizon to the foot
class Road {
  constructor({ amp = 190, k = 3.55, phase = -.35, wide = 118, thin = .42, far = 26, drift = 0, end = 0, hy = HY, sway = .78 } = {}) {
    this.o = { amp, k, phase, wide, thin, far, drift, end, hy, sway };
    // the middle of the road, by how far it is: Z from 1 (the foot) to `far`
    const n = 1400, z0 = .86, P = [];
    for (let i = 0; i <= n; i++) {
      const Z = z0 * Math.pow(far / z0, i / n), l = Math.log(Z);
      // on the screen the bends shrink as they go away; what is left of them leans to `end`
      const x = Math.sin(k * l + phase) * amp * Math.pow(Z, -sway) + end * (1 - 1 / Z);
      P.push([x * Z, Z]);                                 // on the ground
    }
    const S = [0]; for (let i = 1; i <= n; i++) S.push(S[i - 1] + Math.hypot((P[i][0] - P[i - 1][0]) / DEPTH * TILT, P[i][1] - P[i - 1][1]));
    this.P = P; this.S = S; this.len = S[n]; this.n = n;
  }
  // the ground's point (X, Z) on the screen
  see(X, Z) { return [CX + X / Z, this.o.hy + (SH - this.o.hy) / Z]; }
  i(s) { const S = this.S; let a = 0, b = this.n; if (s <= 0) return [0, 0]; if (s >= this.len) return [this.n - 1, 1]; while (b - a > 1) { const m = (a + b) >> 1; S[m] <= s ? a = m : b = m; } return [a, (s - S[a]) / (S[b] - S[a])]; }
  w(Z) { return this.o.wide * Math.pow(Z, this.o.thin); }  // half its width, on the ground
  // u from -1 to 1 across it, s along it
  G(u, s) {
    const [a, f] = this.i(s), P = this.P, p = P[a], q = P[a + 1], X = p[0] + (q[0] - p[0]) * f, Z = p[1] + (q[1] - p[1]) * f;
    const a0 = P[Math.max(0, a - 3)], b0 = P[Math.min(this.n, a + 4)];
    let dx = (b0[0] - a0[0]) / DEPTH * TILT, dz = b0[1] - a0[1]; const d = Math.hypot(dx, dz); dx /= d; dz /= d;
    const w = this.w(Z) * u;                              // across: the ground's normal
    return this.see(X + w * dz, Math.max(.3, Z - w / DEPTH * TILT * dx));
  }
  sAt(Z) { let a = 0, b = this.n; while (b - a > 1) { const m = (a + b) >> 1; this.P[m][1] <= Z ? a = m : b = m; } return this.S[a]; }
  // where the road is at a height on the screen
  sY(y) { return this.sAt((SH - this.o.hy) / (y - this.o.hy)); }
  band(u0, u1, s0 = 0, s1 = this.len, step) {
    const p = new Path2D(), n = Math.max(1, Math.ceil(step || (s1 - s0) / .012)), N = Math.min(n, 900);
    // more points near the foot, where a step is long
    const at = i => { const z = i / N; return s0 + (s1 - s0) * Math.pow(z, s1 - s0 > 4 ? 2.4 : 1); };
    for (let i = 0; i <= N; i++) { const [x, y] = this.G(u0, at(i)); i ? p.lineTo(x, y) : p.moveTo(x, y); }
    for (let i = N; i >= 0; i--) { const [x, y] = this.G(u1, at(i)); p.lineTo(x, y); }
    p.closePath(); return p;
  }
  edge(u, s0 = 0, s1 = this.len) { const p = new Path2D(), N = 700; for (let i = 0; i <= N; i++) { const s = s0 + (s1 - s0) * Math.pow(i / N, s1 - s0 > 4 ? 2.4 : 1), [x, y] = this.G(u, s); i ? p.lineTo(x, y) : p.moveTo(x, y); } return p; }
  // a small drawing laid flat on the road at (u, s): its unit is half the road's width
  lay(H, u, s, fn, turn = 0) {
    const e = .004, [x, y] = this.G(u, s), [ax, ay] = this.G(u + .02, s), [bx, by] = this.G(u, s + e);
    const [a] = this.i(s), Z = this.P[a][1], un = this.w(Z) / DEPTH * TILT;  // half the width, along the ground
    const m = new DOMMatrix([(ax - x) / .02, (ay - y) / .02, -(bx - x) / e * un, -(by - y) / e * un, x, y]);
    H.at(m.rotate(turn), fn);
  }
  // cuts it across every `len` halves of its width: [from, to] along it
  cuts(len, max = 400) { const out = []; let s = 0; while (s < this.len && out.length < max) { const [a] = this.i(s), Z = this.P[a][1], d = len * this.w(Z) / DEPTH * TILT; out.push([s, Math.min(this.len, s + d)]); s += d; } return out; }
}
const VIA = {};
function makeRoad(name, k = 1.35) { const H = new Hand(SW, SH, k, 11); VIA[name](H); return H.finish({ light: .03, dark: .04 }); }
// Where the road is, from its foot to the horizon, in shares of the picture:
// [how far across its middle is, how far down, half its width]. The same in
// every picture, give or take a hair: their roads differ in width alone.
function whereRoad() { const R = new Road({ wide: 122 }), out = []; for (let y = 1290; y >= 550; y -= 20) { const s = R.sY(y), [x] = R.G(0, s), [l] = R.G(-1, s), [r] = R.G(1, s); out.push([x / SW, y / SH, (r - l) / 2 / SW].map(v => +v.toFixed(4))); } return out; }

// ---- the ground they share
// sky: dark above, where the words stand; alight at the horizon
function sky(H, [top, mid, low, glow], { sunx = CX, hy = HY, r = 620, dark = top } = {}) {
  const B = H.rect(0, 0, SW, SH);
  H.fill(B, H.lin(0, 0, 0, hy + 40, [[0, top], [.45, mid], [1, low]]));
  H.fill(B, H.rad(sunx, hy, r, [[0, a(glow, .95)], [.28, a(glow, .55)], [.62, a(glow, .16)], [1, a(glow, 0)]]));
  H.shade(H.rect(0, 0, SW, hy + 60), H.lin(0, 0, 0, hy * .9, [[0, W1(.85)], [1, W1(0)]]), dark, { mix: .6 });
}
// a line of hills from the left to the right: heights at even steps
function hills(ys, base = SH, x0 = -20, x1 = SW + 20) {
  const n = ys.length - 1, X = i => x0 + (x1 - x0) * i / n; let d = `M${x0} ${base}L${x0} ${ys[0]}`;
  for (let i = 0; i < n; i++) { const m = (X(i) + X(i + 1)) / 2; d += `C${m} ${ys[i]} ${m} ${ys[i + 1]} ${X(i + 1)} ${ys[i + 1]}`; }
  return new Path2D(d + `L${x1} ${base}Z`);
}
function ground(H, [near, far, lit, dark], { hy = HY, ys, glowx = CX } = {}) {
  const g = hills(ys || [hy + 6, hy - 4, hy + 2, hy - 2, hy + 5]);
  H.fill(g, H.lin(0, hy, 0, SH, [[0, far], [.34, near], [1, dark]]));
  H.shade(g, H.rad(glowx, hy - 30, 560, [[0, W1(.95)], [.3, W1(.55)], [1, W1(0)]]), lit, { mix: .85 });
  return g;
}
// folds in the ground, lit on the side of the sun
function folds(H, g, list, dark, lit) {
  for (const [ys, al] of list) { const f = hills(ys); const top = Math.min(...ys), bot = Math.max(...ys) + 120;
    H.shade(f, H.lin(0, top, 0, bot, [[0, W1(al)], [1, W1(0)]]), dark, { clip: g, mix: .85 });
    H.shade(f, H.lin(0, top - 4, 0, top + 34, [[0, W1(al * .8)], [1, W1(0)]]), lit, { clip: g, mix: .85 }); }
}
// the road's own shadow, its side and its light
function bed(H, R, { side = '#000', sideLight, depth = 16, shadow = 'rgba(0,0,0,.5)' } = {}) {
  const b = R.band(-1, 1);
  H.move(10, depth + 12, 1, 0, () => H.fill(R.band(-1.04, 1.04), shadow, { blur: 14 }));
  const steps = 10; for (let i = steps; i > 0; i--) { const q = new Path2D(), N = 500; // thick near, thin far
    const e = (u, back) => { for (let j = 0; j <= N; j++) { const jj = back ? N - j : j, s = R.len * Math.pow(jj / N, 2.4), [x, y] = R.G(u, s), t = (y - R.o.hy) / (SH - R.o.hy); (j || back) ? q.lineTo(x, y + depth * t * i / steps) : q.moveTo(x, y + depth * t * i / steps); } }; e(-1); e(1, true); q.closePath(); H.fill(q, side); }
  return b;
}
function sunDisc(H, x, y, r, [core, edge], { halo = core } = {}) {
  H.fill(H.circle(x, y, r * 1.9), H.rad(x, y, r * 1.9, [[0, a(halo, .5)], [.5, a(halo, .3)], [1, a(halo, 0)]]));
  const d = H.circle(x, y, r); H.fill(d, core); H.shade(d, H.rad(x - r * .3, y - r * .45, r * 1.8, [[0, W1(0)], [.45, W1(.03)], [.8, W1(.45)], [1, W1(.85)]]), edge, { mix: .85 }); return d;
}
