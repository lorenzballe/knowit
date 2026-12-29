// The courses' covers, one scene a course, drawn with the hand of hand.js.
//
// Each is drawn twice: `front`, the whole of a book's cover (800 x 1196 units:
// the top 300 stay calm and dark, the title stands there in white), and `head`,
// the course's own page (900 x 940: the title runs across at 260 to 370, the
// line stands bottom left, 40 to 430 across and 760 to 850 down, so what is
// drawn is low and to the right). The foot is dark on both: the reader's
// progress is drawn over it in white.
//
// One idea a cover, and the course's own: the tag that is a bait, the glass over
// a page of numbers, the planet over the small dome that watches it, the moon put
// to bed, the road that divides, each coin larger than the last.
const SCENE = {};
const FORM = { front: [800, 1196, 1.05], head: [900, 940, 1.22] };
function make(name, kind) { const [w, h, k] = FORM[kind]; const H = new Hand(w, h, k, 11); SCENE[name](H, kind, w, h); return H.finish({ light: .03, dark: .04 }); }
function stars(H, n, w, h, col, seed = 5, max = 2.2) { const r = rng(seed); for (let i = 0; i < n; i++) { const x = r() * w, y = r() * h, s = .5 + Math.pow(r(), 5) * max, t = .25 + .7 * r(); H.fill(H.circle(x, y, s), col, { alpha: t }); } }

// How we know the universe: a planet over a small observatory.
SCENE['space-how-we-know'] = (H, kind, w, h) => {
  const tall = kind === 'front', B = H.rect(0, 0, w, h);
  H.fill(B, H.lin(0, 0, 0, h, [[0, '#120A4E'], [.45, '#2A1FA6'], [.8, '#5A3BE8'], [1, '#8E5BFF']]));
  const cx = tall ? 430 : 676, cy = tall ? 760 : 552, R = tall ? 232 : 166;
  H.fill(B, H.rad(cx, cy, tall ? 620 : 600, [[0, 'rgba(150,110,255,.75)'], [.5, 'rgba(96,70,240,.35)'], [1, 'rgba(60,40,200,0)']]));
  H.shade(B, H.lin(0, 0, w * .3, h * .62, [[0, W1(.8)], [1, W1(0)]]), '#0B0638', { mix: .55 });
  stars(H, tall ? 190 : 170, w, h * .86, '#FFF6E0', 9, 3.4);
  // the rings
  const tilt = -19, ring = (rx, wd, col, al = 1, half) => { // one band, back or front half
    const k = .285, out = rx + wd / 2, inn = rx - wd / 2, p = new Path2D(), s = half === 'back' ? Math.PI : 0, e = s + Math.PI;
    p.ellipse(0, 0, out, out * k, 0, s, e); p.ellipse(0, 0, inn, inn * k, 0, e, s, true); p.closePath(); H.fill(p, col, { alpha: al }); return p; };
  const bands = [[1.36, .1, '#C98A2B'], [1.5, .15, '#FFD466'], [1.655, .13, '#FFE9B0'], [1.86, .2, '#FFC94A'], [2.02, .06, '#E9A63A']];
  const rings = half => H.move(cx, cy, 1, tilt, () => { for (const [r, wd, c] of bands) ring(r * R, wd * R, c, 1, half);
    // light falls from the left: the far right goes into shade
    const all = new Path2D(); const s = half === 'back' ? Math.PI : 0, e = s + Math.PI; all.ellipse(0, 0, 2.06 * R, 2.06 * R * .285, 0, s, e); all.ellipse(0, 0, 1.3 * R, 1.3 * R * .285, 0, e, s, true); all.closePath();
    H.shade(all, H.lin(-2 * R, 0, 2 * R, 0, [[0, W1(0)], [.45, W1(0)], [1, W1(.8)]]), '#7A3A12', { mix: .8 });
    if (half === 'back') H.shade(all, H.rad(R * .75, -R * .3, R * 1.15, [[0, W1(1)], [.72, W1(.96)], [1, W1(0)]]), '#1A0E5A', { mix: .7 }); });
  rings('back');
  // the ball
  const ball = H.circle(0, 0, R);
  H.move(cx, cy, 1, 0, () => { H.fill(ball, '#F3E2C0'); });
  H.move(cx, cy, 1, tilt, () => {
    const belt = (y, t, c, al = 1) => { const p = new Path2D(); const f = .285; p.moveTo(-R * 1.2, y * R); p.quadraticCurveTo(0, y * R + R * f * 1.15, R * 1.2, y * R); p.lineTo(R * 1.2, (y + t) * R); p.quadraticCurveTo(0, (y + t) * R + R * f * 1.15, -R * 1.2, (y + t) * R); p.closePath(); H.fill(p, c, { clip: ball, alpha: al }); };
    belt(-1.15, .32, '#D9A765'); belt(-.83, .1, '#F8E9CB'); belt(-.73, .16, '#E9B96F'); belt(-.57, .07, '#C98A4C'); belt(-.5, .2, '#FBEFD6'); belt(-.3, .12, '#E8B570'); belt(-.18, .05, '#C07B3E'); belt(-.13, .22, '#FFF3DC'); belt(.09, .1, '#EDBE7C'); belt(.19, .06, '#CB8D4F'); belt(.25, .18, '#F6E2BD'); belt(.43, .13, '#DDA763'); belt(.56, .5, '#C98A4C');
    // the rings' shadow across it
    const sh = new Path2D(); sh.ellipse(0, -R * .1, R * 1.62, R * 1.62 * .285, 0, 0, Math.PI); sh.ellipse(0, -R * .1, R * 1.28, R * 1.28 * .285, 0, Math.PI, 0, true); sh.closePath();
    H.shade(sh, H.lin(-R, 0, R, 0, [[0, W1(.62)], [1, W1(.9)]]), '#4A1E3A', { clip: ball, mix: .5 });
  });
  H.move(cx, cy, 1, 0, () => {
    H.shade(ball, H.rad(-R * .5, -R * .52, R * 1.95, [[0, W1(0)], [.36, W1(.02)], [.62, W1(.5)], [.82, W1(.94)], [1, W1(1)]]), '#24105E', { mix: .82 });
    H.shade(ball, H.rad(-R * .45, -R * .5, R * .75, [[0, W1(.75)], [1, W1(0)]]), '#FFFDF4', { mix: .8 });
    H.line(H.circle(0, 0, R - 1.2), H.lin(-R, -R, R * .2, R * .2, [[0, 'rgba(255,252,240,.95)'], [.6, 'rgba(255,252,240,0)'], [1, 'rgba(255,252,240,0)']]), 2.4);
  });
  rings('front');
  H.move(cx, cy, 1, tilt, () => { for (const [r, c] of [[1.43, '#7A3F14'], [1.585, '#8A4A18'], [1.742, '#24105E']]) { const p = new Path2D(); p.ellipse(0, 0, r * R, r * R * .285, 0, 0, Math.PI); H.line(p, c, r > 1.7 ? 6 : 1.8, { alpha: r > 1.7 ? .95 : .55 }); } });
  // the ground and the dome
  const gy = tall ? 1062 : 838, hill = new Path2D(`M0 ${gy + 20}C${w * .18} ${gy - 26} ${w * .34} ${gy - 30} ${w * .52} ${gy - 4}S${w * .86} ${gy + 40} ${w} ${gy + 12}V${h}H0Z`);
  H.fill(hill, H.lin(0, gy - 30, 0, h, [[0, '#1B0F63'], [1, '#08042C']]));
  H.shade(hill, H.lin(0, gy - 34, 0, gy + 60, [[0, W1(.55)], [1, W1(0)]]), '#6F4BFF', { mix: .85 });
  const dx = tall ? 205 : 560, dy = gy - (tall ? 18 : 2), D = tall ? 1 : .78;
  H.move(dx, dy, D, 0, () => {
    const dome = 'M-54 -44A54 54 0 0 1 54 -44Z', base = H.rect(-60, -46, 120, 58);
    H.fill(base, H.lin(-60, 0, 60, 0, [[0, '#FFF7E6'], [.45, '#E9DDF7'], [1, '#7D68C9']])); H.fill(H.rect(-66, -50, 132, 9), H.lin(-66, 0, 66, 0, [[0, '#FFF'], [1, '#8F7BD6']]));
    H.fill(dome, H.lin(-54, 0, 54, 0, [[0, '#FFFAF0'], [.45, '#DCCFF3'], [1, '#5F49B0']]));
    H.shade(dome, H.rad(-22, -76, 92, [[0, W1(0)], [.5, W1(.1)], [1, W1(.95)]]), '#2A1880', { mix: .85 });
    const slit = 'M8 -97L30 -92L34 -45H6Z'; H.fill(slit, '#1A0E5A'); H.line('M13 -52L47 -118', '#FFD466', 10); H.line('M13 -52L47 -118', '#8A4A18', 1.5, { alpha: .6 });
    H.fill(H.rect(-10, -18, 20, 30, 2), '#FFC94A'); H.fill(H.rect(-10, -18, 20, 30, 2), H.lin(0, -18, 0, 12, [[0, 'rgba(255,255,255,.5)'], [1, 'rgba(255,255,255,0)']]));
    H.fill(H.oval(0, 20, 46, 9), 'rgba(255,201,74,.55)', { blur: 7 });
  });
};

// Get a good night's sleep: the moon, put to bed.
SCENE['body-sleep'] = (H, kind, w, h) => {
  const tall = kind === 'front', B = H.rect(0, 0, w, h);
  H.fill(B, H.lin(0, 0, 0, h, [[0, '#2E0730'], [.34, '#7A1440'], [.62, '#D9364F'], [1, '#7A1440']]));
  const cx = tall ? 400 : 655, k = tall ? 1 : .8, my = tall ? 672 : 535, R = 196;
  H.fill(B, H.rad(cx, my, 560 * k, [[0, 'rgba(255,196,150,.85)'], [.4, 'rgba(255,120,110,.5)'], [1, 'rgba(217,54,79,0)']]));
  H.shade(B, H.lin(0, 0, 0, h * .56, [[0, W1(.9)], [1, W1(0)]]), '#260528', { mix: .55 });
  stars(H, tall ? 120 : 110, w, h * .5, '#FFE9D2', 21, 3);
  H.move(cx, my, k, 0, () => {
    // the pillow
    const pillow = 'M-352 -92C-372 -150 -318 -176 -262 -166C-150 -190 150 -190 262 -166C318 -176 372 -150 352 -92C372 -10 372 60 352 142C-120 176 120 176 -352 142C-372 60 -372 -10 -352 -92Z';
    H.fill('M-352 -80C-150 -170 150 -170 352 -80V190H-352Z', 'rgba(46,7,48,.5)', { blur: 26 });
    H.fill(pillow, H.lin(0, -180, 0, 160, [[0, '#F2767F'], [.55, '#D24A66'], [1, '#9A1F4C']]));
    H.shade(pillow, H.rad(0, -20, 410, [[0, W1(0)], [.5, W1(.04)], [.78, W1(.55)], [1, W1(1)]]), '#7A1440', { mix: .8 });
    H.shade(pillow, H.rad(0, -10, 330, [[0, W1(1)], [.56, W1(.8)], [1, W1(0)]]), '#FFB59C', { mix: .8 });
    for (const d of ['M-330 -110C-292 -84 -262 -60 -236 -26', 'M-344 -40C-306 -28 -280 -14 -252 10', 'M330 -110C292 -84 262 -60 236 -26', 'M344 -40C306 -28 280 -14 252 10', 'M-262 -150C-240 -128 -226 -112 -212 -92', 'M262 -150C240 -128 226 -112 212 -92']) { H.shade(d, H.lin(0, -150, 0, 20, [[0, W1(.6)], [1, W1(.45)]]), '#7A1440', { line: 20, clip: pillow, mix: .85, blur: 5 }); H.line(d, '#6A0F3A', 2.6, { alpha: .8 }); }
    H.line(pillow, 'rgba(255,214,190,.9)', 4, { clip: pillow });
    // the hollow the moon makes, and the moon
    H.shade(H.circle(10, 14, R * 1.2), H.rad(10, 14, R * 1.2, [[0, W1(1)], [.8, W1(.85)], [1, W1(0)]]), '#8E1D48', { clip: pillow, mix: .8 });
    const moon = H.circle(0, 0, R); H.fill(H.circle(0, 0, R * 1.02), 'rgba(255,240,214,.75)', { blur: 14 }); H.fill(moon, '#FFF0CE');
    for (const [x, y, r, t] of [[-.42, -.3, .22, .55], [.16, -.56, .13, .5], [.36, -.08, .27, .55], [-.14, .16, .13, .45], [-.7, .06, .09, .42], [-.06, -.2, .08, .4], [.66, -.34, .09, .42]]) {
      H.shade(H.circle(x * R, y * R, r * R), H.rad(x * R + r * R * .35, y * R + r * R * .35, r * R * 1.5, [[0, W1(t)], [.8, W1(t * .75)], [1, W1(t * .25)]]), '#EE9A5C', { clip: moon, mix: .8 });
      H.line(H.circle(x * R, y * R, r * R), H.lin((x - r) * R, (y - r) * R, (x + r) * R, (y + r) * R, [[0, 'rgba(214,120,70,.6)'], [.5, 'rgba(214,120,70,0)'], [1, 'rgba(255,253,242,.95)']]), 2.2, { clip: moon }); }
    H.shade(moon, H.rad(-R * .36, -R * .5, R * 1.9, [[0, W1(0)], [.42, W1(.02)], [.75, W1(.5)], [1, W1(.9)]]), '#EC7F58', { mix: .85 });
    H.shade(moon, H.rad(-R * .36, -R * .46, R * .8, [[0, W1(.8)], [1, W1(0)]]), '#FFFDF2', { mix: .85 });
    // the blanket over it, its sheet turned down
    const far = 900, down = 900, top = tall ? 'M-900 252C-560 228 -400 188 -270 134C-170 92 -90 72 0 72S170 92 270 134C400 188 560 228 900 252' : 'M-900 128C-560 126 -400 124 -270 104C-170 86 -90 72 0 72S170 86 270 104C400 124 560 126 900 128', blanket = `${top}V${down}H-900Z`;
    H.fill(blanket, H.lin(0, 40, 0, 560, [[0, '#F0475C'], [.45, '#C4274A'], [1, '#5E0E38']]));
    H.shade(blanket, H.rad(0, 250, 640, [[0, W1(0)], [.42, W1(.05)], [.75, W1(.65)], [1, W1(1)]]), '#5E0E38', { mix: .85 });
    // quilted: two sets of curves over the body, each with its own soft shade
    const cl = [H.p === 0 ? '' : blanket];
    for (let i = -9; i <= 9; i++) { const x = i * 92; for (const s of [1, -1]) { const d = `M${x} 60C${x + s * 70} 200 ${x + s * 190} 330 ${x + s * 330} 560`; H.shade(d, tall ? H.lin(0, 100, 0, 560, [[0, W1(.55)], [1, W1(.42)]]) : H.lin(-520, 0, -60, 0, [[0, W1(0)], [1, W1(.5)]]), '#6E1038', { line: 15, clip: cl, mix: .85, blur: 5 }); H.line(d, tall ? '#FF9A8C' : H.lin(-560, 0, -40, 0, [[0, 'rgba(255,154,140,0)'], [.45, 'rgba(255,154,140,.12)'], [1, 'rgba(255,154,140,1)']]), 2, { clip: cl, alpha: .75, dash: [9, 8] }); } }
    H.shade(blanket, H.lin(0, 40, 0, 190, [[0, W1(.75)], [1, W1(0)]]), '#5E0E38', { mix: .85 });
    const sheet = tall ? `${top}L900 344C560 320 400 274 270 216C170 172 90 152 0 152S-170 172 -270 216C-400 274 -560 320 -900 344Z` : `${top}L900 206C560 204 400 202 270 182C170 164 90 152 0 152S-170 164 -270 182C-400 202 -560 204 -900 206Z`;
    H.fill(sheet, 'rgba(46,7,48,.55)', { blur: 16 }); H.fill(sheet, H.lin(-500, 0, 500, 0, [[0, '#E08C8C'], [.32, '#FFE9D2'], [.5, '#FFF9EC'], [.68, '#FFE3CB'], [1, '#D9777E']]));
    H.shade(sheet, H.lin(0, 78, 0, 290, [[0, W1(0)], [.4, W1(.05)], [1, W1(.8)]]), '#C44A5A', { mix: .85 });
    H.line(tall ? 'M-900 330C-560 306 -400 260 -268 202C-168 158 -90 139 0 139S168 158 268 202C400 260 560 306 900 330' : 'M-900 192C-560 190 -400 188 -268 168C-168 150 -90 138 0 138S168 150 268 168C400 188 560 190 900 192', '#D9607A', 2, { alpha: .8, dash: [7, 7] });
    for (const d of ['M-206 112C-214 138 -226 164 -240 196', 'M150 92C156 118 166 144 182 174', 'M330 162C338 186 350 210 368 238']) H.shade(d, H.lin(0, 40, 0, 200, [[0, W1(.35)], [1, W1(.75)]]), '#C44A5A', { line: 13, clip: sheet, mix: .85, blur: 4 });
  });
  if (tall) H.shade(B, H.lin(0, h * .82, 0, h, [[0, W1(0)], [1, W1(.75)]]), '#3A0A33', { mix: .55 });
  else H.shade(H.rect(0, 700, w, 240), H.lin(0, 0, 560, 0, [[0, W1(.72)], [1, W1(0)]]), '#3A0A33', { mix: .55 });
};

// How money grows: each coin the size of the last and a half.
SCENE['economics-money-grows'] = (H, kind, w, h) => {
  const tall = kind === 'front', B = H.rect(0, 0, w, h);
  H.fill(B, H.lin(0, 0, w * .4, h, [[0, '#0B7A4B'], [.5, '#0A9A58'], [1, '#0B6B4A']]));
  H.fill(B, H.rad(w * .28, h * .36, w * .95, [[0, 'rgba(120,235,150,.6)'], [1, 'rgba(10,138,80,0)']]));
  H.shade(B, H.lin(0, 0, 0, h * .5, [[0, W1(.72)], [1, W1(0)]]), '#04382B', { mix: .55 });
  H.shade(B, H.rad(w * .2, h * .4, w * 1.3, [[0, W1(0)], [.55, W1(.1)], [1, W1(.8)]]), '#04382B', { mix: .55 });
  const fy = tall ? 1070 : 694, floor = H.rect(0, fy, w, h - fy);
  H.fill(floor, H.lin(0, fy, 0, h, [[0, '#0A6B48'], [1, '#032A22']])); H.shade(floor, H.rad(w * (tall ? .3 : .72), fy, w * (tall ? .8 : .5), [[0, W1(tall ? .6 : .5)], [1, W1(0)]]), '#3FCB7E', { mix: .85 });
  const coin = (x, r) => { const y = fy - r + r * .02, t = r * .2; // thickness, seen on the right
    // the long shadow
    const s = new Path2D(); s.ellipse(x + r * .95, fy + r * .1, r * 1.75, r * .17, 0, 0, TAU); H.fill(s, 'rgba(2,24,20,.55)', { blur: r * .09 });
    H.fill(H.circle(x + t, y, r), H.lin(x + t, y - r, x + t, y + r, [[0, '#E79A1C'], [.5, '#B4620C'], [1, '#6E3306']])); H.fill(H.rect(x, y - r, t, 2 * r), H.lin(x, y - r, x, y + r, [[0, '#E79A1C'], [.5, '#B4620C'], [1, '#6E3306']]));
    for (let i = 0; i < 46; i++) { const an = -Math.PI / 2 + Math.PI * i / 45, yy = y + r * Math.sin(an), xx = x + r * Math.cos(an); H.line(`M${xx} ${yy}h${t}`, '#5A2A04', Math.max(.4, r * .006), { alpha: .5 }); }
    const face = H.circle(x, y, r); H.fill(face, '#FFC845'); H.shade(face, H.rad(x - r * .45, y - r * .5, r * 1.95, [[0, W1(0)], [.4, W1(.03)], [.75, W1(.62)], [1, W1(.95)]]), '#D9780F', { mix: .85 });
    H.shade(face, H.rad(x - r * .42, y - r * .48, r * .9, [[0, W1(.85)], [1, W1(0)]]), '#FFF1B8', { mix: .85 });
    const inn = H.circle(x, y, r * .8); H.line(inn, H.lin(x - r, y - r, x + r, y + r, [[0, '#A8590A'], [.5, '#E79A1C'], [1, '#FFF1B8']]), r * .035);
    H.shade(inn, H.rad(x + r * .3, y + r * .35, r * 1.2, [[0, W1(0)], [.6, W1(.02)], [1, W1(.65)]]), '#B4620C', { mix: .85 });
    // what is struck on it: a leaf
    H.move(x, y, r / 100, 0, () => { const leaf = 'M-34 44C-52 -2 -22 -48 46 -52C50 6 18 52 -34 44Z', vein = 'M-46 60C-24 22 2 -6 34 -38'; H.move(2.6, 3, 1, 0, () => H.fill(leaf, 'rgba(255,244,196,.9)')); H.fill(leaf, H.lin(-40, -50, 40, 50, [[0, '#B4620C'], [1, '#E08A14']])); H.shade(leaf, H.lin(-40, -40, 40, 40, [[0, W1(.7)], [1, W1(0)]]), '#8A4506', { mix: .85 }); H.line(vein, '#FFE08A', 4.4); for (const v of ['M-22 30L-26 2', 'M-6 10L-8 -20', 'M12 -12L12 -36', 'M-10 14L18 16', 'M6 -6L34 -6']) H.line(v, '#FFE08A', 2.6); });
    H.line(H.circle(x, y, r - r * .012), H.lin(x - r, y - r, x + r * .3, y + r * .3, [[0, 'rgba(255,252,230,1)'], [.65, 'rgba(255,252,230,0)'], [1, 'rgba(255,252,230,0)']]), r * .024);
  };
  const set = tall ? [[52, 13], [89, 20.5], [146, 32], [235, 51], [377, 81], [602, 178]] : [[196, 11], [224, 17], [268, 28], [339, 45], [452, 72], [664, 148]];
  for (const [x, r] of set) coin(x, r);
};

// Never fall for a price trick: the tag is the bait.
SCENE['economics-price-tricks'] = (H, kind, w, h) => {
  const tall = kind === 'front', B = H.rect(0, 0, w, h);
  H.fill(B, H.lin(0, 0, 0, h, [[0, '#A62A08'], [.4, '#E8500F'], [.72, '#C22F16'], [1, '#4A0D24']]));
  const ox = tall ? 14 : 372, oy = tall ? -18 : 156, k = tall ? 1 : .605;
  H.fill(B, H.rad(tall ? 470 : 690, tall ? 800 : 600, 560, [[0, 'rgba(255,176,84,.9)'], [.45, 'rgba(255,120,40,.45)'], [1, 'rgba(232,80,15,0)']]));
  // light coming down through the water
  for (const [x, wd, t] of [[-60, 120, .42], [150, 70, .34], [330, 150, .4], [600, 90, .3]]) { const q = w / 800, d = `M${(x + 330) * q} -20L${(x + 330 + wd * .5) * q} -20L${(x + wd * 1.5) * q} ${h}L${x * q} ${h}Z`; H.shade(d, H.lin(0, 0, 0, h * .8, [[0, W1(t * .4)], [.4, W1(t)], [1, W1(0)]]), '#FFB267', { mix: .85, blur: 9 }); }
  H.shade(B, H.lin(0, 0, 0, h * .42, [[0, W1(.72)], [1, W1(0)]]), '#7A1A0C', { mix: .55 });
  H.shade(B, H.lin(0, h * .66, 0, h, [[0, W1(0)], [1, W1(.95)]]), '#3A0A20', { mix: .55 });
  H.move(ox, oy, k, 0, () => {
    for (const [x, y, r] of tall ? [[232, 700, 9], [262, 640, 6], [214, 610, 12], [250, 548, 5], [690, 880, 8], [712, 810, 5], [680, 760, 11]] : [[-70, 560, 9], [-40, 505, 6], [-88, 470, 11], [690, 880, 8], [712, 810, 5], [680, 760, 11]]) { H.line(H.circle(x, y, r), '#FFE2BE', 2.2, { alpha: .8 }); H.fill(H.circle(x - r * .35, y - r * .35, r * .22), '#FFF6E6'); }
    // the hook, behind the tag then in front of it
    const steel = (d, wd, clip) => { H.line(d, '#4A0D24', wd + 7, { alpha: .35, blur: 5, clip }); H.line(d, H.lin(430, 0, 660, 0, [[0, '#FFF6E6'], [.45, '#D8BFAE'], [.75, '#FFF6E6'], [1, '#8E5A54']]), wd, { clip }); H.line(d, 'rgba(255,255,255,.9)', wd * .22, { clip }); H.shade(d, H.lin(600, 420, 640, 700, [[0, W1(.1)], [1, W1(.6)]]), '#6A2A3A', { line: wd, mix: .85, clip }); };
    const hook = 'M612 446V596A84 84 0 0 1 444 596V560';
    H.line(tall ? 'M612 412C676 402 748 392 764 300S782 60 782 -30' : 'M612 410C640 352 726 402 780 384S850 350 900 352', '#FFF0D8', tall ? 3.2 : 4.2, { alpha: .95 });
    const tag = 'M-118 -196L-62 -262Q-52 -274 -36 -274H36Q52 -274 62 -262L118 -196Q128 -184 128 -168V214Q128 240 102 240H-102Q-128 240 -128 214V-168Q-128 -184 -118 -196Z';
    steel(hook, 17);
    H.move(536, 900, 1.12, 9, () => {
      const hole = H.circle(0, -212, 21), T = new Path2D(tag); T.addPath(hole);
      H.move(20, 26, 1, 0, () => H.fill(tag, 'rgba(58,10,32,.6)', { blur: 14 }));
      H.move(9, 9, 1, 0, () => H.fill(T, '#A8500A', { rule: 'evenodd' }));
      H.fill(T, H.lin(-128, -270, 128, 240, [[0, '#FFE08A'], [.5, '#FFC845'], [1, '#F29A1E']]), { rule: 'evenodd' });
      H.shade(T, H.rad(-70, -190, 560, [[0, W1(0)], [.45, W1(.04)], [.8, W1(.6)], [1, W1(.9)]]), '#D9660C', { rule: 'evenodd', mix: .85 });
      H.shade(T, H.rad(-80, -200, 250, [[0, W1(.85)], [1, W1(0)]]), '#FFF6CF', { rule: 'evenodd', mix: .85 });
      H.line(H.circle(0, -212, 29), H.lin(-29, -240, 29, -184, [[0, '#FFF6E6'], [1, '#9A5A3A']]), 12); H.line(H.circle(0, -212, 22), '#5A1020', 2.4, { alpha: .8 });
      H.line('M-104 -182L-56 -240Q-48 -250 -36 -250M36 -250Q48 -250 56 -240L104 -182Q110 -174 110 -164V206Q110 222 94 222H-94Q-110 222 -110 206V-164Q-110 -174 -104 -182', '#5A1020', 3, { alpha: .9 });
      text(H, '€200', 0, -78, 58, '#7A2A24', 600, 'Fraunces', 1); H.line('M-76 -88L74 -110', '#D92B0C', 8);
      text(H, '€90', 0, 70, 112, '#5A1020', 700, 'Fraunces', 1);
      H.move(0, 0, 1, 0, () => { const r = rng(4); let x = -78; while (x < 76) { const b = 2 + Math.floor(r() * 3) * 2; H.fill(H.rect(x, 136, b, 58), '#5A1020'); x += b + 3 + Math.floor(r() * 2) * 3; } });
    });
    // the point comes back through the hole
    const near = H.rect(380, 520, 150, 170); steel(hook, 17, near);
    H.fill('M444 512L462 578L430 590Z', H.lin(430, 520, 462, 590, [[0, '#FFFDF4'], [1, '#C9A898']])); H.fill('M452 592L484 566L455 560Z', '#E8D2C2');
    H.line(H.circle(612, 428, 20), H.lin(592, 408, 632, 448, [[0, '#FFF6E6'], [1, '#8E5A54']]), 10); H.line(H.circle(612, 428, 20), 'rgba(255,255,255,.8)', 2);
    // the one who is about to fall for it
    H.move(tall ? 150 : -204, tall ? 896 : 822, tall ? 1 : 1, -7, () => {     // under a title set on the left
      const fish = 'M150 -2C120 -58 48 -84 -22 -66C-58 -56 -84 -34 -104 -14L-176 -66C-168 -30 -166 10 -182 58L-104 14C-82 36 -56 54 -20 62C50 76 118 52 150 14L122 6Z', fin = 'M-14 -66C10 -112 58 -114 86 -104C74 -86 66 -72 62 -60Z', low = 'M10 62C20 96 52 104 74 100C66 84 62 70 62 54Z';
      H.fill(fin, '#6E1024'); H.fill(low, '#4A0D24'); H.fill(fish, H.lin(0, -80, 0, 76, [[0, '#B8261E'], [.5, '#7A1230'], [1, '#3A0A20']]));
      H.shade(fish, H.lin(0, -84, 0, 30, [[0, W1(.85)], [1, W1(0)]]), '#FF7A3C', { mix: .85 }); H.shade(fish, H.rad(140, -20, 150, [[0, W1(.7)], [1, W1(0)]]), '#FFB267', { mix: .85 });
      for (let r = 0; r < 4; r++) for (let c = 0; c < 6; c++) { const x = -72 + c * 24 + (r % 2) * 12, y = -34 + r * 20; H.line(`M${x} ${y - 9}A11 11 0 0 1 ${x} ${y + 11}`, '#FF9A5C', 1.8, { alpha: .5, clip: fish }); }
      H.line('M78 -48C60 -22 60 18 76 42', '#3A0A20', 4, { alpha: .7 }); H.fill(H.circle(106, -20, 9.5), '#FFE2BE'); H.fill(H.circle(108, -20, 5.6), '#2A0618');
    });
  });
};
function text(H, s, x, y, size, col, wt = 700, face = 'Fraunces', alpha = 1, align = 'center', clip) {
  const c = H.x; c.save(); if (clip) for (const q of [].concat(clip)) c.clip(H.p(q)); const m = H.m[H.m.length - 1]; c.transform(m.a, m.b, m.c, m.d, m.e, m.f); c.globalAlpha = alpha; c.font = `${wt} ${size}px ${face}`; c.textAlign = align; c.textBaseline = 'alphabetic'; c.fillStyle = col; c.fillText(s, x, y); c.restore(); }

// Read any number: the glass over a page of them.
SCENE['maths-read-numbers'] = (H, kind, w, h) => {
  const tall = kind === 'front', B = H.rect(0, 0, w, h);
  H.fill(B, H.lin(0, 0, w * .3, h, [[0, '#0A1E8C'], [.5, '#1560EA'], [1, '#0A1F6E']]));
  const cx = tall ? 408 : 640, cy = tall ? 740 : 606, R = tall ? 222 : 192;
  H.fill(B, H.rad(cx - 60, cy - 80, 620, [[0, 'rgba(90,178,255,.8)'], [.5, 'rgba(40,120,255,.35)'], [1, 'rgba(20,90,240,0)']]));
  // the page
  const r = rng(33), row = 62, col = 47, digits = [];
  H.x.save(); for (let y = 0; y * row < h + row; y++) for (let x = 0; x * col < w + col; x++) { const d = String(Math.floor(r() * 10)), px = 18 + x * col, py = 44 + y * row; digits.push([d, px, py]);
    const up = Math.min(1, Math.max(0, (py - h * (tall ? .3 : .26)) / (h * .2))), left = tall ? 1 : Math.min(1, Math.max(.16, (px - w * .34) / (w * .22))); text(H, d, px, py, 44, '#A9CCFF', 600, 'Figtree', .5 * up * left, 'center'); } H.x.restore();
  H.shade(B, H.rad(cx - 40, cy - 60, tall ? 900 : 860, [[0, W1(0)], [.42, W1(.06)], [1, W1(.95)]]), '#071650', { mix: .55 });
  H.shade(B, H.lin(0, 0, 0, h * .4, [[0, W1(.7)], [1, W1(0)]]), '#071650', { mix: .55 });
  H.move(cx, cy, R / 222, 0, () => {
    const Q = 222, glass = H.circle(0, 0, Q - 22);
    // its shadow on the page, handle and all
    H.move(46, 60, 1, 0, () => { H.fill(H.circle(0, 0, Q + 8), 'rgba(4,14,58,.62)', { blur: 26 }); H.line('M150 150L520 520', 'rgba(4,14,58,.62)', 62, { blur: 20 }); });
    // the handle
    H.move(0, 0, 1, 45, () => { const hd = H.rect(Q + 34, -31, 560, 62, 22); H.fill(H.rect(Q - 6, -15, 60, 30), H.lin(0, -15, 0, 15, [[0, '#FFF6DC'], [.4, '#E7B451'], [1, '#7A4A12']]));
      H.fill(hd, H.lin(0, -31, 0, 31, [[0, '#2A49C8'], [.35, '#12268C'], [1, '#050F40']])); H.shade(hd, H.lin(0, -31, 0, 6, [[0, W1(.75)], [1, W1(0)]]), '#7FA6FF', { mix: .85 });
      H.fill(H.rect(Q + 26, -34, 34, 68, 8), H.lin(0, -34, 0, 34, [[0, '#FFF0C0'], [.4, '#F4BE4A'], [1, '#8A5414']])); H.shade(H.rect(Q + 26, -34, 34, 68, 8), H.lin(0, -10, 0, 34, [[0, W1(0)], [1, W1(.7)]]), '#8A4A10', { mix: .85 }); });
    // what it shows
    H.fill(glass, H.lin(-Q, -Q, Q, Q, [[0, '#FFFDF4'], [.55, '#FFF1D2'], [1, '#F6CE9A']]));
    const big = [['3', -196, 92], ['7', -4, 104], ['1', 176, 92], ['5', -96, -118], ['8', 92, -118], ['9', -100, 312], ['2', 90, 312]];
    for (const [d, x, y] of big) text(H, d, x, y, d === '7' ? 300 : 236, d === '7' ? '#E2480F' : '#12309C', 700, 'Fraunces', d === '7' ? 1 : .9, 'center', glass);
    H.shade(glass, H.rad(-40, -50, Q * 1.24, [[0, W1(0)], [.6, W1(.03)], [.84, W1(.5)], [1, W1(1)]]), '#3A6BE0', { mix: .85 });
    H.shade(glass, H.rad(-90, -110, 190, [[0, W1(.7)], [1, W1(0)]]), '#FFFFFF', { mix: .85 });
    // the ring
    const ring = new Path2D(); ring.arc(0, 0, Q + 4, 0, TAU); ring.arc(0, 0, Q - 26, 0, TAU, true);
    H.fill(ring, H.lin(-Q, -Q, Q, Q, [[0, '#FFF6DC'], [.3, '#F9CF68'], [.6, '#D9922A'], [1, '#7A4A12']])); H.shade(ring, H.lin(-Q * .2, -Q * .2, Q, Q, [[0, W1(0)], [1, W1(.9)]]), '#6A3608', { mix: .85 });
    H.line(H.circle(0, 0, Q - 25), 'rgba(60,24,4,.75)', 3); H.line(H.circle(0, 0, Q + 3), H.lin(-Q, -Q, Q, Q, [[0, 'rgba(255,255,255,1)'], [.5, 'rgba(255,255,255,.1)'], [1, 'rgba(60,24,4,.6)']]), 3); H.line(H.circle(0, 0, Q - 11), H.lin(-Q, -Q, Q * .3, Q * .3, [[0, 'rgba(255,255,255,.95)'], [1, 'rgba(255,255,255,0)']]), 4);
    const gl = new Path2D(); gl.arc(0, 0, Q - 52, Math.PI * 1.06, Math.PI * 1.42); H.line(gl, 'rgba(255,255,255,.95)', 11); const g2 = new Path2D(); g2.arc(0, 0, Q - 52, Math.PI * 1.47, Math.PI * 1.52); H.line(g2, 'rgba(255,255,255,.95)', 11);
  });
};

// Decide better: where the road divides.
SCENE['psychology-decide-better'] = (H, kind, w, h) => {
  const tall = kind === 'front', B = H.rect(0, 0, w, h), ox = tall ? 0 : 236, oy = tall ? 0 : -146;
  const hy = 716 + oy; // the horizon
  H.fill(B, H.lin(0, 0, 0, hy + 10, [[0, '#1E0A5A'], [.42, '#6A28D0'], [.74, '#C44BD0'], [.92, '#FF8C7A'], [1, '#FFC98A']]));
  H.shade(B, H.lin(0, 0, 0, hy * .72, [[0, W1(.85)], [1, W1(0)]]), '#180748', { mix: .55 });
  stars(H, 70, w, h * .3, '#F3E6FF', 41, 2.4);
  H.move(ox, oy, 1, 0, () => {
    const X0 = -260, X1 = 960, sx = 470, sy = 676, sr = 132;
    H.fill(H.circle(sx, sy, sr * 3.4), H.rad(sx, sy, sr * 3.4, [[0, 'rgba(255,214,130,.85)'], [.4, 'rgba(255,150,120,.45)'], [1, 'rgba(255,120,160,0)']]));
    H.fill(H.circle(sx, sy, sr), H.lin(0, sy - sr, 0, sy + sr, [[0, '#FFF3C4'], [.6, '#FFD466'], [1, '#FF9E4A']])); H.shade(H.circle(sx, sy, sr), H.rad(sx, sy - 40, sr * 1.3, [[0, W1(.8)], [1, W1(0)]]), '#FFFBE6', { mix: .85 });
    for (const [x, y, l] of [[250, 560, 190], [520, 598, 250], [120, 628, 120], [600, 520, 130]]) { H.shade(`M${x} ${y}h${l}`, H.lin(x, 0, x + l, 0, [[0, W1(0)], [.3, W1(.95)], [.7, W1(.95)], [1, W1(0)]]), '#FFE3C2', { line: 9, mix: .8 }); }
    // far hills
    const far = `M${X0} 700C${X0 + 130} 640 40 652 130 690S330 742 440 716S640 640 760 672S${X1 - 60} 700 ${X1} 690V1300H${X0}Z`; H.fill(far, H.lin(0, 650, 0, 800, [[0, '#A23CC8'], [1, '#5A1FA8']])); H.shade(far, H.lin(0, 640, 0, 760, [[0, W1(.8)], [1, W1(0)]]), '#FF9C9C', { mix: .85 });
    const land = `M${X0} 772C-60 742 140 744 300 752S620 752 760 738S${X1 - 40} 748 ${X1} 744V1300H${X0}Z`; H.fill(land, H.lin(0, 740, 0, 1200, [[0, '#7A2FD0'], [.4, '#4A17A0'], [1, '#1E0A5A']])); H.shade(land, H.rad(sx, 740, 560, [[0, W1(.85)], [.5, W1(.4)], [1, W1(0)]]), '#E873D8', { mix: .85 });
    // the road: one, then two
    const left = 'M196 1240C262 1096 318 1010 320 946C322 884 236 846 128 806C76 786 48 768 40 730L70 726C80 752 112 768 160 782C280 816 406 850 412 912L420 1240Z', right = 'M604 1240C548 1096 502 1010 500 946C498 884 580 842 676 800C722 780 744 762 750 722L722 720C716 744 690 762 648 780C540 824 418 850 412 912L404 1240Z';
    const road = new Path2D(left); road.addPath(new Path2D(right));
    H.move(0, 9, 1, 0, () => H.fill(road, 'rgba(24,7,72,.5)', { blur: 8, clip: land })); H.fill(road, H.lin(0, 740, 0, 1200, [[0, '#FFE9B0'], [.35, '#FFC98F'], [.7, '#D98AC0'], [1, '#7A4AC0']]), { clip: land });
    H.shade(road, H.lin(0, 860, 0, 1230, [[0, W1(0)], [1, W1(.95)]]), '#3A148A', { mix: .85, clip: land }); H.shade(road, H.lin(0, 740, 0, 900, [[0, W1(.95)], [1, W1(0)]]), '#FFF8DC', { mix: .85, clip: land });
    // who has to choose, and the shadow behind
    H.move(410, 968, 1.12, 0, () => {
      const sh = 'M-15 4C-26 80 -46 170 -78 290H62C44 170 26 80 15 4Z'; H.shade(sh, H.lin(0, 0, 0, 260, [[0, W1(.92)], [1, W1(.1)]]), '#1E0A5A', { mix: .8 });
      const coat = 'M-14 -92C-26 -88 -31 -74 -33 -54L-39 -12C-40 -6 -36 -4 -30 -4H30C36 -4 40 -6 39 -12L33 -54C31 -74 26 -88 14 -92Z', legs = 'M-20 -8H-3V8H-18ZM3 -8H20L18 8H3Z';
      H.fill(legs, '#12063A'); H.fill(coat, H.lin(-36, 0, 36, 0, [[0, '#2A0E70'], [.55, '#1A084E'], [1, '#3A148A']])); H.shade(coat, H.lin(8, 0, 38, 0, [[0, W1(0)], [1, W1(.95)]]), '#FFB07A', { mix: .85 }); H.shade(coat, H.lin(-38, 0, -20, 0, [[0, W1(.7)], [1, W1(0)]]), '#C06AF0', { mix: .85 });
      H.line('M0 -86V-6', '#0E0430', 2.4, { alpha: .8 }); H.fill(H.circle(0, -110, 17), '#1A084E'); H.shade(H.circle(0, -110, 17), H.lin(0, 0, 17, 0, [[0, W1(0)], [1, W1(.95)]]), '#FFC98A', { mix: .85 }); H.fill('M-19 -114C-20 -134 20 -134 19 -114C10 -119 -10 -119 -19 -114Z', '#12063A');
      H.fill('M-19 -96C-8 -88 8 -88 19 -96L20 -86C8 -78 -8 -78 -20 -86Z', '#FFC94A'); H.fill('M8 -86L26 -54L16 -50L2 -82Z', '#F0A93A');
    });
  });
};
