function stars(H, n, w, h, col, seed = 5, max = 2.2) { const r = rng(seed); for (let i = 0; i < n; i++) { const x = r() * w, y = r() * h, s = .5 + Math.pow(r(), 5) * max, t = .25 + .7 * r(); H.fill(H.circle(x, y, s), col, { alpha: t }); } }
// The land they share: far hills, the ground and its folds, in a scene's own colours.
function land(H, { far, farLit, near, mid, lit, dark, fold, foldLit, hy = HY, ys, x = CX }) {
  const f1 = hills((ys || [-30, -2, 10, 4, -24, -50]).map(v => hy + v));
  H.fill(f1, H.lin(0, hy - 50, 0, hy + 60, [[0, far[0]], [1, far[1]]])); H.shade(f1, H.lin(0, hy - 54, 0, hy + 10, [[0, W1(.72)], [1, W1(0)]]), farLit, { mix: .85 });
  const g = ground(H, [near, mid, lit, dark], { hy: hy + 14, ys: [hy + 24, hy + 16, hy + 10, hy + 16, hy + 22], glowx: x });
  folds(H, g, [[[660, 610, 590, 632, 700].map(v => v + hy - 520), .5], [[860, 800, 730, 740, 790].map(v => v + hy - 520), .6], [[1040, 1070, 1000, 930, 900].map(v => v + hy - 520), .65]], fold, foldLit);
  return g;
}
const halo = (H, x, y, r, c, al = .8) => H.fill(H.circle(x, y, r), H.rad(x, y, r, [[0, a(c, al)], [.5, a(c, al * .5)], [1, a(c, 0)]]));
const rim = (H, x, y, r, w = 3, c = 'rgba(255,253,240,') => H.line(H.circle(x, y, r - w / 2), H.lin(x - r, y - r, x + r * .3, y + r * .2, [[0, c + '.95)'], [.7, c + '0)'], [1, c + '0)']]), w);
// a fir, its foot at (0,0), one unit wide at the lowest branch
function fir(H, x, y, h, col, litc) { H.move(x, y, h / 100, 0, () => { let d = 'M0 -100'; const L = [[8, -78], [4, -78], [15, -56], [8, -56], [22, -33], [12, -33], [29, -8], [4, -8], [4, 0]]; for (const [px, py] of L) d += `L${px} ${py}`; for (const [px, py] of L.slice().reverse()) d += `L${-px} ${py}`; H.fill(d + 'Z', col); if (litc) H.shade(d + 'Z', H.lin(-30, 0, 14, 0, [[0, W1(.7)], [1, W1(0)]]), litc, { mix: .85 }); }); }

// ---- what lies on the road
// a disc cut at the horizon is a sun; these say how a road is lit
const lit = (H, R, b, { far, sun, near, hy = HY, x = CX, foot = .4 }) => {
  if (far) H.shade(b, H.lin(0, hy, 0, SH, [[0, W1(.6)], [.14, W1(.14)], [.42, W1(0)], [1, W1(0)]]), far, { mix: .85 });
  if (near) H.shade(b, H.lin(0, hy, 0, SH, [[0, W1(0)], [.6, W1(0)], [1, W1(foot)]]), near, { mix: .6 });
  if (sun) H.shade(b, H.rad(x, hy - 20, 300, [[0, W1(.9)], [1, W1(0)]]), sun, { mix: .85 });
};
// words laid on the road, as printed on it
const word = (H, R, u, s, t, size, col, { font = '700', family = 'Figtree', align = 'center', turn = 0, alpha = 1 } = {}) => R.lay(H, u, s, () => { const x = H.x; x.save(); const m = H.m[H.m.length - 1]; x.transform(m.a, m.b, m.c, m.d, m.e, m.f); x.globalAlpha = alpha; x.fillStyle = col; x.font = `${font} 100px ${family}`; x.textAlign = align; x.textBaseline = 'middle'; x.scale(size / 100, size / 100); x.fillText(t, 0, 0); x.restore(); }, turn);
// how far along the road, in halves of its width there: [s at every step]
const pace = (R, step = .05) => R.cuts(step, 4000).map(c => c[0]);
// a ribbon on the road whose middle and half width are told by the step
const ribbon = (R, at, i0, i1, mid, half) => { const p = new Path2D(), A = []; for (let i = i0; i <= i1 && i < at.length; i++) A.push(i); if (A.length < 2) return p; A.forEach((i, j) => { const [x, y] = R.G(mid(i) - half(i), at[i]); j ? p.lineTo(x, y) : p.moveTo(x, y); }); for (const i of A.reverse()) { const [x, y] = R.G(mid(i) + half(i), at[i]); p.lineTo(x, y); } p.closePath(); return p; };
const ball = (H, x, y, r, c, dk, hi = '#FFFFFF') => { const d = H.circle(x, y, r); H.fill(d, c); H.shade(d, H.rad(x - r * .4, y - r * .5, r * 1.95, [[0, W1(0)], [.42, W1(.04)], [.76, W1(.52)], [1, W1(1)]]), dk, { mix: .9 }); H.shade(d, H.rad(x - r * .42, y - r * .48, r * .8, [[0, W1(.8)], [1, W1(0)]]), hi, { mix: .85 }); return d; };
