// The scenes of the courses' lessons, in the hand of the covers (hand.js):
// one idea each, and the lesson's own. A lesson's scene is the whole width at
// the head of its page (780 x 860 units), a square in the course's contents
// and a wide strip where the next lesson is offered, so what matters stands
// between 60 and 720 across and 170 and 700 down.
//
// The last lesson of a course, its Check, is the four others together.
// STOP: what a lesson has drawn between its paragraphs, `<lesson id>-stop`, in
// the units of the page (342 across), where the figures are the lesson's own.
const LESSON = {}, STOP = {}, LFORM = [780, 860, 1.2];
function makeLesson(id) {
  const [w, h, k] = LFORM;
  if (LESSON[id]) { const H = new Hand(w, h, k, 23); LESSON[id](H, w, h); return H.finish({ light: .03, dark: .04 }); }
  const between = STOP[id.replace(/-stop$/, '')];
  if (id.endsWith('-stop') && between) { const [sw, sh] = between.form, H = new Hand(sw, sh, 2.8, 23); between.draw(H, sw, sh); return H.finish({ light: .03, dark: .04 }); }
  const course = id.replace(/-check$/, ''), four = Object.keys(LESSON).filter(n => n.startsWith(course + '-'));
  const c = document.createElement('canvas'); c.width = Math.round(w * k); c.height = Math.round(h * k); const x = c.getContext('2d'), a = c.width / 2, b = c.height / 2; x.imageSmoothingQuality = 'high';
  four.forEach((n, i) => x.drawImage(makeLesson(n), (i % 2) * a, (i >> 1) * b, a, b)); return c;
}
// the air of a scene: its colours from top to foot, a light in it, the dark of its corners
function air(H, w, h, stops, [gx, gy, gr, near, far], dark, { top = .7, edge = .7 } = {}) {
  const B = H.rect(0, 0, w, h); H.fill(B, H.lin(0, 0, 0, h, stops)); H.fill(B, H.rad(gx, gy, gr, [[0, near], [.45, far], [1, far.replace(/[\d.]+\)$/, '0)')]]));
  H.shade(B, H.lin(0, 0, 0, h * .46, [[0, W1(top)], [1, W1(0)]]), dark, { mix: .55 }); H.shade(B, H.rad(gx, gy, Math.max(w, h) * .92, [[0, W1(0)], [.52, W1(.06)], [1, W1(edge)]]), dark, { mix: .55 });
}
const table = (H, w, h, y, a0, a1, lit, [lx, lr, lt = .7]) => { const f = H.rect(0, y, w, h - y); H.fill(f, H.lin(0, y, 0, h, [[0, a0], [1, a1]])); H.shade(f, H.rad(lx, y, lr, [[0, W1(lt)], [1, W1(0)]]), lit, { mix: .85 }); H.line(`M0 ${y}H${w}`, H.lin(0, 0, w, 0, [[0, 'rgba(255,255,255,0)'], [Math.min(.95, Math.max(.05, lx / w)), 'rgba(255,240,214,.75)'], [1, 'rgba(255,255,255,0)']]), 2.2); };
const under = (H, x, y, rx, ry, col, blur = 12) => H.fill(H.oval(x, y, rx, ry), col, { blur });

// ── Never fall for a price trick ───────────────────────────────────────────
// The first price is the dear bottle's; beside it the other looks modest.
LESSON['economics-price-tricks-anchor'] = (H, w, h) => {
  air(H, w, h, [[0, '#5A1020'], [.45, '#C23A10'], [.8, '#E8500F'], [1, '#7A1A14']], [330, 380, 560, 'rgba(255,190,96,.95)', 'rgba(255,120,40,.5)'], '#3A0A20');
  const wine = (glass, foil, label, k, { gold = false } = {}) => {
    const b = 'M-88 -14Q-88 0 -74 0H74Q88 0 88 -14V-296C88 -352 31 -356 31 -410V-506Q31 -516 21 -516H-21Q-31 -516 -31 -506V-410C-31 -356 -88 -352 -88 -296Z';
    H.fill(b, H.lin(-88, 0, 88, 0, [[0, glass[0]], [.42, glass[1]], [1, glass[2]]]));
    H.shade(b, H.lin(-88, 0, -10, 0, [[0, W1(.95)], [.5, W1(.35)], [1, W1(0)]]), glass[3], { mix: .85 }); H.shade(b, H.lin(30, 0, 88, 0, [[0, W1(0)], [1, W1(.95)]]), glass[4], { mix: .85 });
    H.line('M-68 -292V-40', W1(.9), 7, { clip: b }); H.line('M-68 -326C-62 -344 -30 -362 -21 -392', W1(.85), 6, { clip: b }); H.line('M80 -290V-20', '#FFC98A', 3, { clip: b, alpha: .9 });
    const f = 'M-33 -430V-508Q-33 -520 -22 -520H22Q33 -520 33 -508V-430Z'; H.fill(f, H.lin(-33, 0, 33, 0, [[0, foil[0]], [.35, foil[1]], [1, foil[2]]])); H.shade(f, H.lin(-6, 0, 33, 0, [[0, W1(0)], [1, W1(.85)]]), foil[3], { mix: .85 }); H.line('M-33 -446H33M-33 -492H33', foil[3], 2.4, { alpha: .6 }); H.line('M-20 -508V-440', W1(.7), 4);
    const l = H.rect(-88, -254, 176, 168); H.fill(l, H.lin(-88, 0, 88, 0, [[0, '#FFF9EA'], [.5, '#FFF1D6'], [1, '#D9A98A']])); H.shade(l, H.lin(0, 0, 88, 0, [[0, W1(0)], [1, W1(.8)]]), label, { mix: .85 });
    H.line('M-88 -242H88M-88 -98H88', label, 2.4, { alpha: .8 });
    if (gold) { H.fill(H.circle(0, -186, 31), '#E79A1C'); H.shade(H.circle(0, -186, 31), H.lin(-31, -217, 31, -155, [[0, W1(0)], [1, W1(.9)]]), '#8A4506', { mix: .85 }); H.line(H.circle(0, -186, 24), '#FFF1B8', 2); H.fill('M0 -206L5 -192L20 -192L8 -183L13 -168L0 -177L-13 -168L-8 -183L-20 -192L-5 -192Z', '#FFF1B8'); H.line('M-46 -136H46', label, 5); H.line('M-30 -118H30', label, 3); }
    else { H.line('M-46 -196H46', label, 6); H.line('M-34 -172H34M-34 -152H34', label, 3); }
  };
  // the ones behind, in the dark of the shelf
  for (const [x, s, t] of [[64, .92, .55], [722, .98, .5]]) H.move(x, 686, s, 0, () => { const b = 'M-88 0V-296C-88 -352 -31 -356 -31 -410V-516H31V-410C31 -356 88 -352 88 -296V0Z'; H.fill(b, '#6E1420', { alpha: t }); H.shade(b, H.lin(-88, 0, 88, 0, x < 300 ? [[0, W1(0)], [1, W1(.7)]] : [[0, W1(.7)], [1, W1(0)]]), '#E8500F', { mix: .85 }); });
  table(H, w, h, 700, '#7A1E1A', '#2A0618', '#FF9A4A', [330, 420]);
  under(H, 350, 716, 170, 20, 'rgba(30,4,20,.75)'); under(H, 590, 714, 96, 14, 'rgba(30,4,20,.7)');
  H.move(316, 712, 1.06, 0, () => wine(['#4A0D24', '#2A0618', '#16030E', '#D9364F', '#FF9A4A'], ['#FFE9A8', '#F4BE4A', '#A8590A', '#7A3A06'], '#A8451C', 1, { gold: true }));
  H.move(586, 712, .66, 0, () => wine(['#1E5A3A', '#0E3A2A', '#061A16', '#7AD08A', '#FFC98A'], ['#F2767F', '#C22F3A', '#5A1020', '#3A0A18'], '#7A2A24', 1));
  // what each says it costs
  const tag = (x, y, s, rot, txt, size, knot) => { H.line(knot, '#FFF1D6', 3); H.move(x, y, s, rot, () => { const t = 'M-104 -34L-72 -58H96Q108 -58 108 -46V46Q108 58 96 58H-72L-104 34Q-110 0 -104 -34Z', o = H.circle(-80, 0, 10); H.move(7, 10, 1, 0, () => H.fill(t, 'rgba(42,6,24,.6)', { blur: 8 })); H.fill(t, H.lin(-104, -58, 108, 58, [[0, '#FFFDF4'], [.6, '#FFF1D6'], [1, '#F2C79A']])); H.shade(t, H.lin(-20, -20, 108, 70, [[0, W1(0)], [1, W1(.6)]]), '#D9774A', { mix: .85 }); H.fill(o, '#5A1020'); H.line(o, '#C98A4C', 3); text(H, txt, 19, size * .345, size, '#B32A0A', 700, 'Fraunces'); }); };
  tag(436, 372, 1.14, 8, '€120', 70, 'M316 232C330 300 330 330 344 356');
  tag(660, 500, .78, 6, '€38', 76, 'M586 420C596 450 590 470 600 492');
};

// The same biscuits, and two left in the jar.
LESSON['economics-price-tricks-scarce'] = (H, w, h) => {
  air(H, w, h, [[0, '#2A0620'], [.5, '#6E1230'], [.82, '#B3261E'], [1, '#3A0A20']], [390, 470, 520, 'rgba(255,150,80,.85)', 'rgba(226,59,40,.45)'], '#22041A');
  table(H, w, h, 716, '#5A1428', '#1C0412', '#FF9A4A', [470, 330, .85]);
  under(H, 420, 734, 236, 26, 'rgba(20,2,14,.8)', 16);
  // light through the glass, on the table
  H.shade(H.oval(560, 764, 190, 30, 4), H.rad(560, 764, 190, [[0, W1(.85)], [1, W1(0)]]), '#FFC98A', { mix: .85 });
  const jar = 'M196 300C196 262 214 246 236 236H544C566 246 584 262 584 300V676Q584 724 536 724H244Q196 724 196 676Z';
  H.fill(jar, H.lin(196, 0, 584, 0, [[0, 'rgba(255,226,200,.34)'], [.2, 'rgba(255,200,170,.12)'], [.7, 'rgba(255,190,160,.1)'], [1, 'rgba(255,220,190,.36)']]));
  H.shade(jar, H.lin(0, 560, 0, 724, [[0, W1(0)], [1, W1(.55)]]), '#3A0A20', { mix: .8 });
  // the two of them
  const biscuit = (x, y, r, rot, seed) => H.move(x, y, r / 100, rot, () => {
    const rr = rng(seed), p = new Path2D(); for (let i = 0; i <= 60; i++) { const t = i / 60 * TAU, q = 98 + 3.4 * Math.sin(t * 9 + seed) + 2 * Math.sin(t * 17); p[i ? 'lineTo' : 'moveTo'](q * Math.cos(t), q * Math.sin(t)); } p.closePath();
    H.move(6, 9, 1, 0, () => H.fill(p, '#8A3E0C')); H.fill(p, '#F2AE4E'); H.shade(p, H.rad(-34, -40, 190, [[0, W1(0)], [.42, W1(.06)], [.8, W1(.75)], [1, W1(1)]]), '#A8500F', { mix: .85 }); H.shade(p, H.rad(-36, -42, 86, [[0, W1(.9)], [1, W1(0)]]), '#FFE9B0', { mix: .85 });
    for (let i = 0; i < 60; i++) { const an = rr() * TAU, d = Math.sqrt(rr()) * 88; H.fill(H.circle(d * Math.cos(an), d * Math.sin(an), 1 + rr() * 2.2), '#8A3E0C', { alpha: .5 }); }
    for (const [a1, d, s] of [[.4, 56, 17], [1.5, 30, 14], [2.5, 64, 18], [3.6, 40, 15], [4.4, 72, 16], [5.4, 34, 18], [5.9, 74, 13], [0, 4, 13]]) { const cx = d * Math.cos(a1 + seed), cy = d * Math.sin(a1 + seed); H.move(cx, cy, s / 17, a1 * 60, () => { const c = 'M-16 -6L-6 -15L9 -13L17 0L9 13L-8 14L-17 4Z'; H.move(2.5, 3.5, 1, 0, () => H.fill(c, 'rgba(122,48,10,.85)')); H.fill(c, H.lin(-16, -15, 16, 15, [[0, '#6E2430'], [1, '#2A0618']])); H.line('M-10 -6L-4 -10L5 -9', '#E8A08A', 2.6, { alpha: .9 }); }); }
  });
  under(H, 380, 704, 170, 14, 'rgba(20,2,14,.7)', 10);
  biscuit(322, 612, 92, -10, 3); biscuit(462, 624, 84, 24, 8);
  for (const [x, y, s] of [[240, 706, 6], [262, 698, 4], [396, 708, 5], [420, 700, 3], [548, 702, 5], [530, 710, 3]]) H.fill(H.circle(x, y, s), '#E9A046');
  // the glass in front of them
  H.line(jar, H.lin(196, 236, 584, 724, [[0, 'rgba(255,246,230,.95)'], [.4, 'rgba(255,226,200,.35)'], [.7, 'rgba(255,226,200,.45)'], [1, 'rgba(255,240,220,.9)']]), 5);
  H.line('M212 306V672Q212 708 248 708', 'rgba(255,255,255,.35)', 3); H.shade('M236 318V600', H.lin(0, 318, 0, 600, [[0, W1(1)], [.8, W1(.8)], [1, W1(0)]]), '#FFFFFF', { line: 22, mix: .55 }); H.shade('M270 318V440', H.lin(0, 318, 0, 440, [[0, W1(.7)], [1, W1(0)]]), '#FFFFFF', { line: 7, mix: .6 }); H.shade('M556 330V660', H.lin(0, 330, 0, 660, [[0, W1(0)], [.5, W1(.8)], [1, W1(0)]]), '#FFD9B0', { line: 9, mix: .7 });
  // its lid
  const lip = H.rect(222, 214, 336, 30, 12), lid = 'M208 214Q208 176 246 172H534Q572 176 572 214Z';
  H.fill(lip, H.lin(222, 0, 558, 0, [[0, 'rgba(255,240,220,.9)'], [.4, 'rgba(255,214,180,.5)'], [1, 'rgba(255,236,214,.85)']]));
  H.fill(lid, H.lin(208, 0, 572, 0, [[0, '#FFE08A'], [.35, '#F4BE4A'], [1, '#A8590A']])); H.shade(lid, H.lin(300, 0, 572, 0, [[0, W1(0)], [1, W1(.9)]]), '#7A3006', { mix: .85 }); H.shade(lid, H.lin(0, 172, 0, 214, [[0, W1(.7)], [1, W1(0)]]), '#FFF6CF', { mix: .85 }); H.line('M214 206H566', '#7A3006', 3, { alpha: .6 });
  H.fill(H.circle(390, 146, 30), '#F4BE4A'); H.shade(H.circle(390, 146, 30), H.rad(378, 134, 58, [[0, W1(0)], [.4, W1(.1)], [1, W1(1)]]), '#8A3E06', { mix: .85 }); H.fill(H.oval(380, 134, 9, 6, -30), '#FFFBE6');
};

// Free cheese has its place.
LESSON['economics-price-tricks-free'] = (H, w, h) => {
  air(H, w, h, [[0, '#A8590A'], [.4, '#F2A21E'], [.75, '#FFC845'], [1, '#D9780F']], [400, 360, 560, 'rgba(255,244,190,.95)', 'rgba(255,214,110,.5)'], '#8A3A06', { top: .6, edge: .65 });
  H.shade(H.rect(0, 600, w, h - 600), H.lin(0, 600, 0, h, [[0, W1(0)], [1, W1(.8)]]), '#A8450C', { mix: .7 });
  // the board
  const top = 'M176 548H604L712 700H68Z', side = 'M68 700H712V738Q712 746 704 746H76Q68 746 68 738Z';
  H.fill('M68 742H712L760 786H150Z', 'rgba(110,40,6,.7)', { blur: 16 });
  H.fill(side, H.lin(68, 0, 712, 0, [[0, '#8A3E14'], [1, '#4A1408']])); H.fill(top, H.lin(100, 560, 640, 720, [[0, '#F2B46A'], [.5, '#D98A3C'], [1, '#A8501C']])); H.shade(top, H.lin(200, 0, 712, 0, [[0, W1(0)], [1, W1(.8)]]), '#7A2E0C', { mix: .85 });
  for (const [a0, b0, t] of [[190, 108, .5], [262, 214, .35], [352, 330, .45], [440, 462, .3], [520, 584, .45], [578, 668, .4]]) H.line(`M${a0} 552C${a0 - 6} 610 ${b0 + 8} 650 ${b0} 698`, '#7A2E0C', 2.2, { alpha: t, clip: top });
  // the bar, drawn back and ready
  const steel = (d, wd) => { H.move(6, 9, 1, 0, () => H.line(d, 'rgba(90,30,6,.55)', wd + 2, { blur: 4 })); H.line(d, '#5A2418', wd + 3); H.line(d, H.lin(170, 0, 610, 0, [[0, '#FFFDF4'], [.5, '#D8C4B4'], [1, '#8E6A5A']]), wd); H.line(d, W1(.9), wd * .28); };
  steel('M206 632L196 470Q194 446 218 446H562Q586 446 584 470L574 632', 13);
  // its spring
  for (const s of [-1, 1]) for (let i = 0; i < 7; i++) { const x = 390 + s * (92 + i * 15); H.line(`M${x} 610C${x - 9} 618 ${x - 9} 650 ${x + 2} 656`, '#5A2418', 12); H.line(`M${x} 610C${x - 9} 618 ${x - 9} 650 ${x + 2} 656`, H.lin(0, 606, 0, 658, [[0, '#FFFDF4'], [.5, '#D8C4B4'], [1, '#7A5A4C']]), 8); }
  steel('M176 636H604', 7);
  // the cheese
  const front = 'M262 676V528L548 548V676Q548 684 540 684H270Q262 684 262 676Z', cap = 'M262 528L470 438Q482 434 492 442L548 548Z';
  H.fill('M262 690H560L640 720H300Z', 'rgba(90,30,6,.7)', { blur: 12 });
  H.fill(front, H.lin(262, 528, 548, 690, [[0, '#FFD866'], [.6, '#FFC02E'], [1, '#E88A10']])); H.shade(front, H.lin(330, 520, 560, 700, [[0, W1(0)], [1, W1(.85)]]), '#D9660C', { mix: .85 });
  H.fill(cap, H.lin(262, 528, 540, 450, [[0, '#FFF6CF'], [1, '#FFE08A']])); H.shade(cap, H.lin(420, 440, 548, 548, [[0, W1(0)], [1, W1(.6)]]), '#F2A21E', { mix: .85 }); H.line('M262 528L548 548', '#FFFBE6', 3);
  for (const [x, y, rx, ry] of [[330, 598, 30, 29], [430, 636, 24, 23], [470, 584, 15, 14], [512, 640, 16, 18], [372, 660, 12, 11], [300, 652, 11, 10]]) { const o = H.oval(x, y, rx, ry); H.fill(o, '#C8620A', { clip: front }); H.shade(o, H.lin(x - rx, y - ry, x + rx, y + ry, [[0, W1(.95)], [1, W1(0)]]), '#7A2E06', { mix: .85, clip: front }); H.line(o, H.lin(x - rx, y - ry, x + rx, y + ry, [[0, 'rgba(122,46,6,.7)'], [.55, 'rgba(255,240,190,0)'], [1, 'rgba(255,246,207,1)']]), 3, { clip: front }); }
  for (const [x, y, rx, ry] of [[404, 500, 26, 8], [482, 486, 15, 6]]) { H.fill(H.oval(x, y, rx, ry, 4), '#E8A82A'); H.shade(H.oval(x, y, rx, ry, 4), H.lin(0, y - ry, 0, y + ry, [[0, W1(.9)], [1, W1(0)]]), '#A8590A', { mix: .85 }); }
  // the word
  H.line('M442 484V226', '#7A2E0C', 9); H.line('M440 484V226', '#FFE9B0', 3); H.fill(H.circle(442, 222, 9), '#C22F16');
  const flag = 'M446 236C510 216 560 262 690 234L668 292L690 352C566 378 510 332 446 354Z'; H.move(8, 12, 1, 0, () => H.fill(flag, 'rgba(122,46,6,.45)', { blur: 8 }));
  H.fill(flag, H.lin(446, 0, 690, 0, [[0, '#E8500F'], [.35, '#D9340F'], [.7, '#C2260F'], [1, '#8A140F']])); H.shade(flag, H.lin(446, 0, 690, 0, [[0, W1(.55)], [.14, W1(0)], [.42, W1(.55)], [.62, W1(0)], [1, W1(.8)]]), '#6E0E10', { mix: .85 }); H.shade(flag, H.lin(0, 226, 0, 290, [[0, W1(.55)], [1, W1(0)]]), '#FFB267', { mix: .85 });
  H.move(560, 292, 1, 2, () => text(H, 'FREE', 0, 23, 68, '#FFF6E0', 700, 'Fraunces'));
};

// Seventy a month, all the way down.
LESSON['economics-price-tricks-realcost'] = (H, w, h) => {
  air(H, w, h, [[0, '#7A1A10'], [.4, '#D9420C'], [.75, '#C22F16'], [1, '#4A0D24']], [330, 330, 560, 'rgba(255,170,84,.9)', 'rgba(255,110,40,.4)'], '#3A0A20');
  table(H, w, h, 742, '#5A1020', '#1C0412', '#FF8A3C', [330, 380, .7]);
  const strip = 'M232 168H548V690C548 742 520 770 470 770H262C214 770 196 742 200 706C204 676 232 676 232 690Z';
  H.move(30, 26, 1, 0, () => H.fill('M232 168H548V730H232Z', 'rgba(42,6,24,.62)', { blur: 22 }));
  // the roll at its foot
  under(H, 400, 780, 230, 18, 'rgba(20,2,14,.8)', 12);
  const page = 'M232 150H548V734H236Z';
  H.fill(page, H.lin(232, 0, 548, 0, [[0, '#FFFDF6'], [.6, '#FFF6E6'], [1, '#F2D2B4']])); H.shade(page, H.lin(390, 0, 548, 0, [[0, W1(0)], [1, W1(.6)]]), '#D98A64', { mix: .85 }); H.shade(page, H.lin(0, 150, 0, 230, [[0, W1(.95)], [1, W1(0)]]), '#8A3A24', { mix: .85 }); H.shade(page, H.lin(0, 640, 0, 742, [[0, W1(0)], [1, W1(.85)]]), '#C46A44', { mix: .85 });
  const roll = 'M236 728C236 706 256 696 282 696H566C596 696 612 716 612 742C612 772 592 790 562 790H282C254 790 236 776 236 752Z';
  H.fill(roll, H.lin(0, 696, 0, 790, [[0, '#FFFDF6'], [.45, '#FFEFD8'], [1, '#B3603C']])); H.shade(roll, H.lin(0, 730, 0, 790, [[0, W1(0)], [1, W1(.9)]]), '#8A3A24', { mix: .85 });
  const eye = H.oval(570, 743, 40, 46); H.fill(eye, '#F2D2B4'); H.shade(eye, H.lin(530, 700, 610, 790, [[0, W1(.2)], [1, W1(.9)]]), '#A8502C', { mix: .85 }); for (const [rx, ry] of [[29, 34], [18, 21], [8, 9]]) H.line(H.oval(570, 743, rx, ry), '#7A2E1C', 3); H.line(eye, '#FFFDF6', 3);
  // what is printed on it
  const ink = '#4A1420', months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
  months.forEach((m, i) => { const y = 212 + i * 30.6; text(H, m, 262, y, 23, ink, 600, 'Figtree', .86, 'left'); text(H, '$70', 518, y, 23, ink, 700, 'Figtree', .95, 'right'); });
  H.line('M262 566H518', ink, 2.6, { dash: [7, 7], alpha: .8 }); text(H, 'In all', 262, 634, 32, ink, 600, 'Fraunces', 1, 'left'); text(H, '$840', 520, 638, 60, '#C2260F', 700, 'Fraunces', 1, 'right');
  // the slot it comes from
  const till = H.rect(136, 84, 508, 86, 22); H.move(0, 14, 1, 0, () => H.fill(till, 'rgba(30,4,20,.7)', { blur: 14 })); H.fill(till, H.lin(0, 84, 0, 170, [[0, '#6E2038'], [.4, '#3A0A24'], [1, '#1C0412']])); H.shade(till, H.lin(136, 0, 420, 0, [[0, W1(.7)], [1, W1(0)]]), '#C2503C', { mix: .85 }); H.line('M160 88H620', '#FFB08A', 3, { alpha: .85 });
  H.fill(H.rect(206, 142, 368, 15, 7), '#0E0208'); H.fill('M232 150H548V160H232Z', '#D9A98A'); for (const [x, c] of [[582, '#FFC845'], [610, '#7AD08A']]) { H.fill(H.circle(x, 116, 8), c); H.fill(H.circle(x, 116, 17), c, { alpha: .4, blur: 7 }); }
};

// ── How money grows ────────────────────────────────────────────────────────
// Slow, and it carries its gold: the shell's spiral is the curve of growth.
LESSON['economics-money-grows-compound'] = (H, w, h) => {
  air(H, w, h, [[0, '#0A6B48'], [.45, '#12A862'], [.78, '#7CDB7A'], [1, '#0B6B4A']], [250, 300, 600, 'rgba(226,255,170,.9)', 'rgba(110,226,130,.45)'], '#04382B', { edge: .6 });
  // hills behind, and the ground it goes over
  const far = 'M0 560C130 500 260 498 380 540S640 590 780 520V860H0Z'; H.fill(far, H.lin(0, 500, 0, 720, [[0, '#2FB56A'], [1, '#0A6B48']])); H.shade(far, H.lin(0, 496, 0, 600, [[0, W1(.75)], [1, W1(0)]]), '#D6FF9A', { mix: .85 });
  const land = 'M0 700C140 660 300 648 430 654S680 676 780 650V860H0Z'; H.fill(land, H.lin(0, 650, 0, 860, [[0, '#0B7A4B'], [1, '#032A22']])); H.shade(land, H.rad(330, 652, 420, [[0, W1(.85)], [1, W1(0)]]), '#8BE07A', { mix: .85 });
  // where it has been
  H.line('M-10 704C100 672 180 662 250 658', H.lin(0, 0, 250, 0, [[0, 'rgba(255,255,240,.15)'], [1, 'rgba(255,255,240,.9)']]), 7); H.line('M-10 700C100 668 180 658 250 654', W1(.8), 1.8);
  under(H, 390, 664, 280, 15, 'rgba(2,30,22,.75)', 9);
  // the body
  const body = 'M84 664C170 650 214 626 262 606C340 580 430 590 492 572C540 556 546 506 560 460C572 416 618 398 652 420C690 446 686 500 664 542C642 584 652 616 664 642Q668 662 646 663Z';
  for (const [d, x, y] of [['M604 424C598 390 592 366 588 336', 588, 326], ['M646 424C656 392 668 370 682 344', 685, 335]]) { H.line(d, '#0E3A2A', 17); H.line(d, H.lin(580, 0, 690, 0, [[0, '#FFF1CE'], [1, '#D9B27A']]), 12); H.fill(H.circle(x, y, 14), '#0E3A2A'); H.fill(H.circle(x - 4, y - 5, 4.4), '#FFFBE6'); }
  H.fill(body, H.lin(0, 410, 0, 664, [[0, '#FFF1CE'], [.55, '#EBC58C'], [1, '#A8763C']])); H.shade(body, H.lin(560, 0, 690, 0, [[0, W1(0)], [.4, W1(.05)], [1, W1(.9)]]), '#7A4A1C', { mix: .85 }); H.shade(body, H.lin(0, 600, 0, 664, [[0, W1(0)], [1, W1(.95)]]), '#5A3A14', { mix: .85 }); H.shade(body, H.lin(556, 0, 612, 0, [[0, W1(.9)], [1, W1(0)]]), '#FFFDF0', { mix: .8 });
  for (let i = 0; i < 16; i++) { const x = 150 + i * 33; H.line(`M${x} 662C${x - 4} 654 ${x - 4} 648 ${x + 2} 642`, '#5A3A14', 3, { alpha: .55, clip: body }); }
  // the shell: a coin
  const cx = 344, cy = 420, R = 198; H.fill(H.oval(cx + 6, cy + 190, 170, 22), 'rgba(70,40,8,.75)', { blur: 9, clip: body });
  const t = 34; H.fill(H.circle(cx + t, cy + 6, R), H.lin(0, cy - R, 0, cy + R, [[0, '#E79A1C'], [.5, '#B4620C'], [1, '#5E2B04']])); H.fill(`M${cx} ${cy - R}L${cx + t} ${cy - R + 6}V${cy + R + 6}L${cx} ${cy + R}Z`, H.lin(0, cy - R, 0, cy + R, [[0, '#E79A1C'], [.5, '#B4620C'], [1, '#5E2B04']]));
  for (let i = 0; i < 64; i++) { const an = -Math.PI / 2 + Math.PI * i / 63; H.line(`M${cx + R * Math.cos(an)} ${cy + R * Math.sin(an)}l${t} 6`, '#4A2203', 1.7, { alpha: .6 }); }
  const face = H.circle(cx, cy, R); H.fill(face, '#FFC845'); H.shade(face, H.rad(cx - R * .45, cy - R * .5, R * 1.95, [[0, W1(0)], [.4, W1(.03)], [.75, W1(.62)], [1, W1(.95)]]), '#D9780F', { mix: .85 }); H.shade(face, H.rad(cx - R * .42, cy - R * .48, R * .95, [[0, W1(.9)], [1, W1(0)]]), '#FFF6CF', { mix: .85 });
  // the spiral: every turn so many times the last
  const sp = (from, to, ph) => { let d = ''; for (let a0 = from; a0 <= to; a0 += .06) { const q = 7 * Math.exp(.1965 * a0); d += `${d ? 'L' : 'M'}${(cx + 8 + q * Math.cos(a0 + ph)).toFixed(2)} ${(cy + 10 + q * Math.sin(a0 + ph)).toFixed(2)}`; } return d; }, S = sp(0, 17.05, .1);
  H.move(4, 5, 1, 0, () => H.line(S, '#FFF6CF', 7, { clip: face })); H.line(S, H.lin(cx - R, cy - R, cx + R, cy + R, [[0, '#9A4E08'], [.6, '#A85A0A'], [1, '#6E3306']]), 8.5, { clip: face });
  H.line(H.circle(cx, cy, R - 13), H.lin(cx - R, cy - R, cx + R, cy + R, [[0, '#A8590A'], [.5, '#E79A1C'], [1, '#FFF1B8']]), 5); H.line(H.circle(cx, cy, R - 2), H.lin(cx - R, cy - R, cx + R * .3, cy + R * .3, [[0, '#FFFDF0'], [.65, 'rgba(255,252,230,0)'], [1, 'rgba(255,252,230,0)']]), 5);
  // grass
  for (const [x, y, s, r] of [[70, 760, 1, -6], [104, 772, .8, 10], [700, 742, 1.1, 8], [664, 760, .8, -10], [736, 756, .9, 20]]) H.move(x, y, s, r, () => { H.fill('M-7 40C-10 -10 -4 -50 8 -86C10 -46 10 -6 7 40Z', H.lin(0, -86, 0, 40, [[0, '#D6FF9A'], [.6, '#3FB56A'], [1, '#0B6B4A']])); });
};

// Nobody has touched it, and it is not all there any more.
LESSON['economics-money-grows-inflation'] = (H, w, h) => {
  air(H, w, h, [[0, '#0A6B48'], [.5, '#0B7A4B'], [1, '#032A22']], [300, 230, 600, 'rgba(170,250,160,.9)', 'rgba(60,196,116,.45)'], '#04302A');
  // the shelf
  const y0 = 306, y1 = 398, y2 = 474; H.fill(H.rect(0, y2, w, 120), H.lin(0, y2, 0, y2 + 120, [[0, 'rgba(1,18,14,.85)'], [1, 'rgba(1,18,14,0)']]));
  H.fill(H.rect(0, y0, w, y1 - y0), H.lin(0, y0, 0, y1, [[0, '#5A2A16'], [1, '#B8713A']])); H.shade(H.rect(0, y0, w, y1 - y0), H.rad(250, y1, 420, [[0, W1(.9)], [1, W1(0)]]), '#FFD9A0', { mix: .85 }); H.shade(H.rect(0, y0, w, y1 - y0), H.lin(420, 0, w, 0, [[0, W1(0)], [1, W1(.8)]]), '#3A160C', { mix: .85 });
  H.fill(H.rect(0, y1, w, y2 - y1), H.lin(0, y1, 0, y2, [[0, '#8A4A24'], [1, '#3A160C']])); H.shade(H.rect(0, y1, w, y2 - y1), H.lin(300, 0, w, 0, [[0, W1(0)], [1, W1(.9)]]), '#22090A', { mix: .85 }); H.line(`M0 ${y1}H${w}`, H.lin(0, 0, w, 0, [[0, '#FFE9C0'], [.6, '#E0A062'], [1, '#5A2A16']]), 4);
  // the coin: the far half still lies flat, the near half has gone over the edge
  const coin = 'M172 398A220 78 0 0 1 612 398C617 446 622 500 616 548C612 590 604 612 596 640C590 664 564 664 558 640C552 612 540 600 520 606C494 614 486 644 482 692C478 738 432 738 428 692C424 650 408 630 380 632C352 634 344 646 340 664C334 686 306 686 300 662C294 630 280 610 256 602C238 596 230 606 226 618C218 638 192 634 186 606C172 548 166 446 172 398Z';
  H.move(24, 26, 1, 0, () => H.fill(coin, 'rgba(1,18,14,.75)', { blur: 15, clip: H.rect(0, y1 - 26, w, h) })); H.move(7, 10, 1, 0, () => H.fill(coin, H.lin(0, 330, 0, 730, [[0, '#D9780F'], [1, '#6E3306']]))); 
  H.fill(coin, H.lin(0, 322, 0, 730, [[0, '#FFF1B8'], [.17, '#FFE59A'], [.2, '#FFF6CF'], [.24, '#F2A92C'], [.5, '#FFC23A'], [1, '#D07A10']]));
  H.shade(coin, H.lin(400, 0, 624, 0, [[0, W1(0)], [1, W1(.95)]]), '#B4570A', { mix: .85 }); H.shade(coin, H.lin(0, 404, 0, 484, [[0, W1(.75)], [1, W1(0)]]), '#A8500A', { mix: .85 }); H.shade(coin, H.lin(0, 560, 0, 720, [[0, W1(0)], [1, W1(.7)]]), '#9A4608', { mix: .85 }); H.shade(coin, H.rad(250, 520, 120, [[0, W1(.95)], [1, W1(0)]]), '#FFFBE0', { mix: .85 }); H.shade(coin, H.rad(300, 356, 150, [[0, W1(.95)], [1, W1(0)]]), '#FFFFF4', { mix: .85 });
  // its rim, and the sign struck on it
  const rim = 'M212 398A180 55 0 0 1 572 398C577 440 578 490 573 534C569 560 556 566 536 566M212 398C206 446 212 510 224 552C232 566 248 562 262 566'; H.move(3, 4, 1, 0, () => H.line(rim, '#FFF6CF', 4.5)); H.line(rim, '#A8590A', 5);
  const e = 'M476 452C454 430 424 424 398 430C346 442 326 486 334 530C342 578 388 598 428 588C454 582 472 568 484 550', bars = 'M294 492C340 484 386 488 430 484M296 536C340 530 386 534 430 530'; H.move(4, 5, 1, 0, () => { H.line(e, '#FFF6CF', 25); H.line(bars, '#FFF6CF', 17); }); H.line(e, H.lin(300, 430, 500, 600, [[0, '#B4620C'], [1, '#7A3A06']]), 24); H.line(bars, H.lin(290, 0, 430, 0, [[0, '#B4620C'], [1, '#8A4506']]), 16);
  H.line('M177 394A215 73 0 0 1 392 325', '#FFFFF4', 4, { alpha: .95 }); H.shade('M168 404H616', H.lin(172, 0, 612, 0, [[0, W1(1)], [.6, W1(.8)], [1, W1(.2)]]), '#FFFFF0', { line: 11, blur: 3, mix: .7, clip: coin }); H.line('M178 420C176 480 180 540 192 594', '#FFFFF4', 5, { alpha: .9 }); H.line('M438 640V692', '#FFFBE0', 5, { alpha: .8 }); H.line('M308 636V660', '#FFFBE0', 4, { alpha: .8 });
  // what it has already lost
  const fall = 'M455 752C442 776 434 786 434 800A21 21 0 0 0 476 800C476 786 468 776 455 752Z'; H.fill(fall, H.lin(434, 0, 476, 0, [[0, '#FFE08A'], [.5, '#FFC845'], [1, '#C8700E']])); H.fill(H.oval(446, 798, 4, 8, 10), '#FFFFF4');
};

// So little at a time, and it never stops.
LESSON['economics-money-grows-fees'] = (H, w, h) => {
  air(H, w, h, [[0, '#04382B'], [.5, '#0A7A50'], [1, '#032A22']], [500, 380, 560, 'rgba(120,235,150,.8)', 'rgba(20,160,96,.4)'], '#021F1A');
  // the pool, larger than the drop would have you think
  const fy = 734, pool = H.oval(452, fy, 300, 74); H.fill(H.oval(452, fy + 12, 316, 80), 'rgba(1,20,16,.75)', { blur: 12 }); H.fill(pool, H.lin(152, 0, 752, 0, [[0, '#FFE08A'], [.45, '#FFC845'], [1, '#B4620C']])); H.shade(pool, H.lin(0, fy - 74, 0, fy + 74, [[0, W1(.85)], [.6, W1(.1)], [1, W1(0)]]), '#A8560A', { mix: .85 }); H.shade(pool, H.rad(330, fy + 34, 230, [[0, W1(.95)], [1, W1(0)]]), '#FFFBE0', { mix: .85 });
  for (const [r, a0] of [[46, .95], [92, .8], [146, .6], [206, .4]]) { H.line(H.oval(452, fy - 6, r, r * .245), '#8A4506', 4.4, { alpha: a0 * .8, clip: pool }); H.line(H.oval(452, fy - 2, r, r * .245), '#FFFBE0', 3, { alpha: a0, clip: pool }); } H.line(pool, H.lin(152, fy - 60, 752, fy + 70, [[0, '#FFFBE0'], [.5, 'rgba(255,240,180,.3)'], [1, 'rgba(255,240,180,.8)']]), 3);
  // the tap
  const met = ['#FFFFFA', '#DCEFE4', '#6FA88E', '#0E4A38'], pipe = (d, y0, y1) => { H.move(8, 14, 1, 0, () => H.fill(d, 'rgba(1,22,18,.55)', { blur: 12 })); H.fill(d, H.lin(0, y0, 0, y1, [[0, met[1]], [.18, met[0]], [.5, met[1]], [.78, met[2]], [1, met[3]]])); H.shade(d, H.lin(0, (y0 + y1) / 2, 0, y1, [[0, W1(0)], [1, W1(.9)]]), '#063A2C', { mix: .85 }); };
  pipe('M-10 306H150V402H-10Z', 306, 402); pipe('M150 286H190Q198 286 198 294V414Q198 422 190 422H150Z', 286, 422);
  const arm = 'M196 312H398C492 312 528 360 528 452V486H420V452C420 424 410 412 384 412H196Z'; H.move(8, 14, 1, 0, () => H.fill(arm, 'rgba(1,22,18,.55)', { blur: 12 })); H.fill(arm, H.lin(0, 312, 0, 486, [[0, met[1]], [.12, met[0]], [.5, '#E4F4EA'], [1, '#B8D8C6']]));
  H.shade('M190 416H384C408 416 418 426 418 452V500', H.lin(190, 0, 420, 0, [[0, W1(.95)], [1, W1(.95)]]), '#0B4A38', { line: 70, blur: 13, mix: .85, clip: arm }); H.shade('M534 500V452C534 396 514 356 470 332', H.lin(0, 330, 0, 420, [[0, W1(.2)], [1, W1(.95)]]), '#0B4A38', { line: 50, blur: 11, mix: .85, clip: arm }); H.line('M204 328H396C462 328 500 352 508 414', '#FFFFFF', 7, { alpha: .95 });
  pipe('M408 480H540Q548 480 548 488V512Q548 520 540 520H408Q400 520 400 512V488Q400 480 408 480Z', 480, 520); H.fill(H.oval(474, 520, 60, 8), '#04261E');
  pipe('M268 252H340V316H268Z', 252, 316); H.shade('M268 252H340V316H268Z', H.lin(268, 0, 340, 0, [[0, W1(0)], [1, W1(.9)]]), '#063A2C', { mix: .85 });
  // its handle, a cross
  const hand = H.rect(172, 186, 264, 54, 27); H.move(8, 14, 1, 0, () => H.fill(hand, 'rgba(1,22,18,.5)', { blur: 10 })); H.fill(hand, H.lin(0, 186, 0, 240, [[0, '#FFE9A8'], [.3, '#FFC845'], [1, '#A8590A']])); H.shade(hand, H.lin(280, 0, 436, 0, [[0, W1(0)], [1, W1(.9)]]), '#8A3E06', { mix: .85 }); H.line('M200 200H400', '#FFFBE0', 6, { alpha: .9 }); H.fill(H.rect(282, 168, 44, 90, 14), H.lin(282, 0, 326, 0, [[0, '#FFE9A8'], [.4, '#F4BE4A'], [1, '#8A4506']]));
  // the drop, about to land
  H.move(0, -10, 1, 0, () => { const drop = 'M474 546C450 590 432 612 432 642A42 42 0 0 0 516 642C516 612 498 590 474 546Z'; H.fill(H.circle(474, 636, 70), 'rgba(255,214,110,.45)', { blur: 22 }); H.fill(drop, H.lin(432, 0, 516, 0, [[0, '#FFF1B8'], [.4, '#FFC845'], [1, '#D9780F']])); H.shade(drop, H.rad(458, 626, 84, [[0, W1(0)], [.5, W1(.08)], [1, W1(1)]]), '#A8500A', { mix: .85 }); H.fill(H.oval(454, 640, 7, 16, 14), '#FFFFF6'); }); H.fill('M466 520H482L478 540H470Z', '#FFC845');
};

// A storm sinks one, and never all of them.
LESSON['economics-money-grows-risk'] = (H, w, h) => {
  const hy = 268, B = H.rect(0, 0, w, h);
  H.fill(B, H.lin(0, 0, 0, hy, [[0, '#0A5A46'], [.55, '#3FB57A'], [.86, '#E8E28A'], [1, '#FFE9A8']])); H.fill(B, H.rad(214, hy, 420, [[0, 'rgba(255,246,190,1)'], [.4, 'rgba(255,226,120,.5)'], [1, 'rgba(255,220,110,0)']])); H.shade(B, H.lin(0, 0, 0, hy, [[0, W1(.8)], [1, W1(0)]]), '#04382B', { mix: .6 });
  H.fill(H.circle(214, hy - 8, 54), '#FFFBE0');
  const sea = H.rect(0, hy, w, h - hy); H.fill(sea, H.lin(0, hy, 0, h, [[0, '#8FD690'], [.12, '#3FB57A'], [.5, '#0B7A54'], [1, '#032A26']])); H.shade(sea, H.rad(214, hy, 520, [[0, W1(.95)], [.5, W1(.3)], [1, W1(0)]]), '#FFF1A8', { mix: .85 }); H.shade(sea, H.lin(330, 0, w, 0, [[0, W1(0)], [1, W1(.75)]]), '#04302A', { mix: .75 });
  const r = rng(12); for (let i = 0; i < 90; i++) { const q = Math.pow(r(), 1.5), y = hy + 8 + q * (h - hy), x = r() * w, l = 14 + q * 74; H.shade(`M${x} ${y}h${l}`, H.lin(x, 0, x + l, 0, [[0, W1(0)], [.5, W1(.75)], [1, W1(0)]]), x < 420 ? '#FFF6C4' : '#6FD09A', { line: 1.4 + q * 3.4, mix: .55 }); }
  for (let i = 0; i < 16; i++) { const y = hy + 6 + i * i * .9, l = 30 + i * 9 + r() * 30; H.line(`M${214 - l + r() * 22} ${y}h${l * 2}`, '#FFFBE0', 1.6 + i * .28, { alpha: .75 - i * .035 }); }
  const boat = (x, y, s, dir = 1, heel = 0, wrecked = false) => {
    H.move(x, y, s, 0, () => { H.shade('M-66 6H66L44 74H-44Z', H.lin(0, 6, 0, 74, [[0, W1(.85)], [1, W1(0)]]), '#04302A', { mix: .8 }); H.shade('M-10 8H48L20 120H0Z', H.lin(0, 8, 0, 120, [[0, W1(.55)], [1, W1(0)]]), wrecked ? '#8AA89A' : '#FFF6C4', { mix: .85 }); });
    H.at(new DOMMatrix().translate(x, y).scale(s * dir, s).rotate(heel), () => {
      const main = 'M-2 -18V-196C44 -150 72 -90 76 -26Z', jib = 'M-14 -20V-168C-46 -120 -66 -70 -74 -26Z', hull = 'M-84 -14H88C80 8 64 18 40 18H-46C-66 18 -78 4 -84 -14Z';
      H.line('M-8 -206V-10', '#3A1A10', 5); H.fill(main, wrecked ? H.lin(0, -196, 76, -26, [[0, '#C8D6C4'], [1, '#6E8A7C']]) : H.lin(0, -196, 76, -26, [[0, '#FFFDF0'], [1, '#FFE9B8']])); H.shade(main, H.lin(-2, 0, 84, 0, [[0, W1(0)], [1, W1(.9)]]), wrecked ? '#2A4A40' : '#E08A2A', { mix: .85 });
      H.fill(jib, wrecked ? '#8AA89A' : H.lin(-74, 0, -14, 0, [[0, '#FFD466'], [1, '#F2A21E']])); H.shade(jib, H.lin(-74, 0, -14, 0, [[0, W1(0)], [1, W1(.85)]]), wrecked ? '#2A4A40' : '#C2500E', { mix: .85 }); H.fill(hull, H.lin(0, -14, 0, 18, [[0, '#D9602A'], [.4, '#8A2A1C'], [1, '#3A0E14']])); H.line('M-82 -12H86', '#FFE9B8', 4, { alpha: .9 }); }); };
  // the storm, over one of them
  H.shade('M520 250H780V560H560Z', H.lin(0, 250, 0, 560, [[0, W1(.95)], [1, W1(.25)]]), '#032A26', { mix: .8, blur: 14 });
  for (let i = 0; i < 26; i++) { const x = 540 + r() * 220, y = 262 + r() * 170; H.line(`M${x} ${y}l-16 54`, '#CFEFDC', 2, { alpha: .5 }); }
  boat(664, 486, .74, 1, 27, true);
  const cloud = 'M494 252C470 214 500 172 546 178C556 128 624 108 666 140C700 108 772 118 796 160V258C740 284 540 286 494 252Z'; H.fill(cloud, H.lin(0, 116, 0, 280, [[0, '#4A7A6A'], [.5, '#1E4A40'], [1, '#06201C']])); H.shade(cloud, H.lin(494, 120, 640, 280, [[0, W1(.95)], [.5, W1(.2)], [1, W1(0)]]), '#F2E6A0', { mix: .85 }); H.shade(cloud, H.lin(0, 200, 0, 280, [[0, W1(0)], [1, W1(.95)]]), '#021A16', { mix: .85 });
  const bolt = 'M634 262L604 338H632L612 412L672 318H640L662 262Z'; H.fill(bolt, 'rgba(255,240,150,.8)', { blur: 14 }); H.fill(bolt, H.lin(0, 262, 0, 412, [[0, '#FFFBE0'], [1, '#FFC845']]));
  for (const [x, y, s, d, a0] of [[96, 326, .2, 1, 0], [330, 318, .18, -1, 0], [430, 346, .26, 1, -2], [38, 392, .32, -1, 0], [250, 404, .36, 1, 3], [430, 456, .46, -1, 0], [120, 520, .58, 1, -3], [330, 590, .74, -1, 3], [620, 660, .92, 1, -4], [142, 742, 1.12, 1, 4]]) boat(x, y, s, d, a0);
};

// ── Read any number ────────────────────────────────────────────────────────
// Out of how many? Turn it into people: two of them, in a square full.
LESSON['maths-read-numbers-double'] = (H, w, h) => {
  air(H, w, h, [[0, '#1560EA'], [.5, '#2F7BFF'], [1, '#0E3FC0']], [300, 300, 640, 'rgba(150,210,255,.95)', 'rgba(84,160,255,.5)'], '#0A1E8C', { top: .5, edge: .7 });
  // the paving
  for (let i = -8; i < 20; i++) { H.line(`M${i * 78 - 60} -20L${i * 78 + 200} 900`, '#DCEBFF', 1.6, { alpha: .22 }); H.line(`M-20 ${i * 78}L800 ${i * 78 - 220}`, '#DCEBFF', 1.6, { alpha: .22 }); }
  const r = rng(77), P = [], coats = ['#0A1F6E', '#12309C', '#F3F7FF', '#A9CCFF', '#0E1540', '#5C8FF0', '#E6EEFF', '#1B48C8'], hair = ['#0B0F2E', '#1A1446', '#3A2A5A', '#C9A27A', '#0B0F2E'];
  for (let y = 0; y < 17; y++) for (let x = 0; x < 15; x++) { const px = 8 + x * 54 + (y % 2) * 27 + (r() - .5) * 24, py = 14 + y * 52 + (r() - .5) * 24; P.push([px, py, r() * 360, coats[Math.floor(r() * coats.length)], hair[Math.floor(r() * hair.length)], .92 + r() * .2]); }
  const near = (x, y) => P.reduce((b, q, i) => Math.hypot(q[0] - x, q[1] - y) < Math.hypot(P[b][0] - x, P[b][1] - y) ? i : b, 0), one = near(352, 400), two = P.reduce((b, q, i) => i !== one && Math.hypot(q[0] - P[one][0] - 56, q[1] - P[one][1] - 4) < Math.hypot(P[b][0] - P[one][0] - 56, P[b][1] - P[one][1] - 4) ? i : b, one ? 0 : 1);
  for (const [x, y] of P) H.shade(`M${x} ${y}L${x + 30} ${y + 38}`, H.lin(x, y, x + 32, y + 40, [[0, W1(.95)], [1, W1(.25)]]), '#071650', { line: 15, mix: .6 });
  H.fill(H.circle((P[one][0] + P[two][0]) / 2, (P[one][1] + P[two][1]) / 2, 120), H.rad((P[one][0] + P[two][0]) / 2, (P[one][1] + P[two][1]) / 2, 120, [[0, 'rgba(255,214,102,.75)'], [1, 'rgba(255,214,102,0)']]));
  P.forEach(([x, y, a0, coat, hr, s0], i) => { const lit = i === one || i === two, c = lit ? '#FFC21E' : coat; H.move(x, y, s0 * (lit ? 1.24 : 1), a0, () => { const b = H.oval(0, 0, 16.5, 9.5); H.fill(b, c); H.fill(H.oval(-13.5, 4, 4.6, 6.4, 20), c); H.fill(H.oval(13.5, 4, 4.6, 6.4, -20), c); });
    H.move(x, y, s0 * (lit ? 1.24 : 1), 0, () => { H.shade(H.circle(0, 0, 17), H.lin(-10, -12, 12, 14, [[0, W1(0)], [.5, W1(.12)], [1, W1(.75)]]), lit ? '#C2500E' : '#071650', { mix: .8, clip: H.circle(0, 0, 14) }); H.fill(H.circle(0, -.5, 7.4), lit ? '#7A2E0C' : hr); H.fill(H.circle(-2.2, -3, 2.5), 'rgba(255,255,255,.5)'); }); });
};

// One of them is up there, and the line passes over everybody else.
LESSON['maths-read-numbers-average'] = (H, w, h) => {
  const gy = 722, B = H.rect(0, 0, w, h);
  H.fill(B, H.lin(0, 0, 0, gy, [[0, '#071650'], [.45, '#1547D8'], [.8, '#5FA8FF'], [1, '#FFD9A8']])); H.fill(B, H.rad(170, gy, 520, [[0, 'rgba(255,224,170,.95)'], [.4, 'rgba(160,206,255,.45)'], [1, 'rgba(90,150,255,0)']])); H.shade(B, H.lin(0, 0, 0, 430, [[0, W1(.85)], [1, W1(0)]]), '#040E3A', { mix: .55 });
  stars(H, 60, w, 330, '#E6F0FF', 14, 2.2);
  // the town, far
  const r = rng(6); let far = `M-10 ${gy}`; for (let x = -10; x < w + 20;) { const bw = 30 + r() * 46, bh = 40 + r() * 92; far += `V${gy - bh}H${x + bw}`; x += bw; } far += `V${gy}Z`; H.fill(far, H.lin(0, gy - 130, 0, gy, [[0, '#3F74E0'], [1, '#7FA8F0']]), { alpha: .7 });
  // the tower
  const T = [452, 84, 196], tw = H.rect(T[0], T[1], T[2], gy - T[1]), sd = `M${T[0] + T[2]} ${T[1]}L${T[0] + T[2] + 74} ${T[1] + 34}V${gy}H${T[0] + T[2]}Z`;
  H.line('M550 84V-20', '#0A1F6E', 7); H.fill(H.circle(550, 40, 6), '#FF5A3C'); H.fill(H.circle(550, 40, 16), 'rgba(255,90,60,.6)', { blur: 7 });
  H.fill(sd, H.lin(0, T[1], 0, gy, [[0, '#04103F'], [1, '#0A1F6E']])); H.fill(tw, H.lin(0, T[1], 0, gy, [[0, '#2A5BE0'], [.6, '#1A3FB8'], [1, '#12309C']])); H.shade(tw, H.lin(T[0], 0, T[0] + T[2], 0, [[0, W1(.85)], [.6, W1(.1)], [1, W1(0)]]), '#A9CCFF', { mix: .85 }); H.shade(tw, H.lin(0, 480, 0, gy, [[0, W1(0)], [1, W1(.7)]]), '#071650', { mix: .85 });
  for (let i = 0; i < 21; i++) for (let j = 0; j < 6; j++) { const on = r() < .74, x = T[0] + 17 + j * 28, y = T[1] + 24 + i * 29; H.fill(H.rect(x, y, 18, 18, 2), on ? (r() < .5 ? '#FFD466' : '#FFE9A8') : '#0A1F6E'); if (j < 4 && r() < .55) H.fill(`M${T[0] + T[2] + 10 + j * 16} ${y + 6 + j * 7}l10 4.6v17l-10 -4.6Z`, '#E8A53A', { alpha: .8 }); }
  H.fill(H.rect(T[0] - 8, T[1] - 12, T[2] + 16, 14, 3), '#7FA6FF');
  // the ground and everybody else
  H.fill(H.rect(0, gy, w, h - gy), H.lin(0, gy, 0, h, [[0, '#12309C'], [1, '#040E3A']])); H.shade(H.rect(0, gy, w, h - gy), H.rad(220, gy, 420, [[0, W1(.8)], [1, W1(0)]]), '#FFC98A', { mix: .85 });
  const house = (x, s, wall, roof, lit) => H.move(x, gy + 4, s, 0, () => { under(H, 14, 4, 74, 8, 'rgba(4,10,50,.7)', 6); H.fill(H.rect(26, -140, 18, 44), roof[1]); H.fill(H.rect(-54, -78, 108, 80), H.lin(-54, 0, 54, 0, [[0, wall[0]], [1, wall[1]]])); H.shade(H.rect(-54, -78, 108, 80), H.lin(0, 0, 54, 0, [[0, W1(0)], [1, W1(.8)]]), '#12309C', { mix: .85 }); const rf = 'M-68 -74L0 -138L68 -74Z'; H.fill(rf, H.lin(-68, 0, 68, 0, [[0, roof[0]], [1, roof[1]]])); H.shade(rf, H.lin(0, 0, 68, 0, [[0, W1(0)], [1, W1(.85)]]), '#4A0D24', { mix: .85 }); H.fill(H.rect(-36, -54, 26, 26, 2), lit); H.line('M-23 -54V-28M-36 -41H-10', wall[1], 2.4); H.fill(H.rect(10, -46, 24, 48, 2), roof[1]); H.fill(H.rect(-36, -54, 26, 26, 2), 'rgba(255,212,102,.5)', { blur: 9 }); });
  house(70, 1, ['#FFFDF4', '#C9D8F6'], ['#F2663A', '#9A2414'], '#FFD466'); house(196, .92, ['#FFF1D6', '#B8C8EE'], ['#E8500F', '#8A1F14'], '#FFE08A'); house(314, 1.06, ['#FFFDF4', '#C9D8F6'], ['#F2663A', '#9A2414'], '#FFD466'); house(716, .96, ['#E6EEFF', '#8FA6DC'], ['#C2380F', '#6E1A14'], '#FFD466');
  // where the average falls
  const ay = 470; H.line(`M0 ${ay}H${w}`, 'rgba(7,22,80,.5)', 9, { dash: [22, 17], blur: 4 }); H.line(`M0 ${ay}H${w}`, '#FFC21E', 6.5, { dash: [22, 17] });
  const tg = H.rect(46, ay - 25, 176, 50, 25); H.move(4, 7, 1, 0, () => H.fill(tg, 'rgba(7,22,80,.5)', { blur: 7 })); H.fill(tg, '#FFC21E'); text(H, 'average', 134, ay + 10.5, 31, '#12206E', 700, 'Figtree');
};

// It says yes. How many others would it have said yes to?
LESSON['maths-read-numbers-baserate'] = (H, w, h) => {
  air(H, w, h, [[0, '#0E3FC0'], [.5, '#1F6BF5'], [1, '#0A1F8C']], [300, 300, 620, 'rgba(140,200,255,.95)', 'rgba(70,150,255,.5)'], '#071650', { edge: .75 });
  const kit = (lines, detail) => {
    const body = H.rect(-92, -250, 184, 500, 40); H.move(20, 28, 1, 0, () => H.fill(body, 'rgba(4,14,58,.62)', { blur: detail ? 24 : 12 }));
    H.move(5, 9, 1, 0, () => H.fill(body, '#6F92DC')); H.fill(body, H.lin(-92, -250, 92, 250, [[0, '#FFFFFF'], [.55, '#F1F6FF'], [1, '#BCD2FA']])); H.shade(body, H.lin(-10, -40, 110, 240, [[0, W1(0)], [1, W1(.8)]]), '#6F92DC', { mix: .85 });
    if (detail) { H.line(H.rect(-78, -236, 156, 472, 30), H.lin(-78, -236, 78, 236, [[0, 'rgba(120,150,220,.7)'], [1, 'rgba(255,255,255,.9)']]), 3.4); for (let i = 0; i < 6; i++) H.line(`M-40 ${190 + i * 7}H40`, '#8FAAE4', 2.4, { alpha: .8 }); }
    // the window
    const win = H.rect(-34, -176, 68, 190, 24); H.fill(H.rect(-44, -186, 88, 210, 32), H.lin(-44, -186, 44, 24, [[0, '#A9C2F2'], [1, '#FFFFFF']])); H.fill(win, '#FFFDF6'); H.shade(win, H.lin(-34, -176, 20, -100, [[0, W1(.95)], [1, W1(0)]]), '#8FAAE4', { mix: .8 });
    H.fill(H.rect(-34, -128, 68, 15), '#E22A2A', { clip: win }); if (lines > 1) H.fill(H.rect(-34, -56, 68, 15), '#E22A2A', { clip: win, alpha: .92 });
    if (detail) { text(H, 'C', -62, -112, 27, '#5C7CC8', 700, 'Figtree'); text(H, 'T', -62, -40, 27, '#5C7CC8', 700, 'Figtree'); H.shade(H.rect(-34, -128, 68, 15), H.lin(-34, 0, 34, 0, [[0, W1(.6)], [1, W1(0)]]), '#8A0E18', { mix: .8, clip: win }); H.shade(H.rect(-34, -56, 68, 15), H.lin(-34, 0, 34, 0, [[0, W1(.6)], [1, W1(0)]]), '#8A0E18', { mix: .8, clip: win }); }
    // the well
    const well = H.circle(0, 108, 36); H.fill(H.circle(0, 108, 46), H.lin(-46, 62, 46, 154, [[0, '#A9C2F2'], [1, '#FFFFFF']])); H.fill(well, H.lin(-36, 72, 36, 144, [[0, '#5C7CC8'], [1, '#DCE8FF']])); if (detail) { H.fill(H.oval(2, 112, 25, 22), '#1B48C8'); H.shade(H.oval(2, 112, 25, 22), H.lin(-20, 92, 24, 130, [[0, W1(0)], [1, W1(.9)]]), '#071650', { mix: .85 }); H.fill(H.oval(-6, 104, 6, 4, -30), W1(.95)); }
  };
  // the others, by the hundred
  const r = rng(19); H.x.save(); H.x.globalAlpha = 1; for (let y = -1; y < 6; y++) for (let x = -1; x < 7; x++) { const px = 40 + x * 132 + (y % 2) * 66, py = 60 + y * 172; H.move(px, py, .3, 18, () => kit((x * 3 + y * 5 + 40) % 13 === 0 ? 2 : 1, false)); } H.x.restore();
  H.fill(H.rect(0, 0, w, h), 'rgba(18,72,214,.58)'); H.shade(H.rect(0, 0, w, h), H.rad(390, 430, 620, [[0, W1(0)], [.4, W1(.1)], [1, W1(.85)]]), '#071650', { mix: .6 }); H.fill(H.circle(390, 430, 380), H.rad(390, 430, 380, [[0, 'rgba(150,205,255,.75)'], [1, 'rgba(90,160,255,0)']]));
  H.move(390, 430, 1.13, 18, () => kit(2, true));
};

// What brings them both out: the heat.
LESSON['maths-read-numbers-cause'] = (H, w, h) => {
  air(H, w, h, [[0, '#0E4FD8'], [.5, '#3F95FF'], [1, '#BFE4FF']], [536, 268, 620, 'rgba(255,246,200,.95)', 'rgba(190,226,255,.45)'], '#0A2FA8', { top: .55, edge: .45 });
  H.fill(H.circle(538, 262, 222), H.rad(538, 262, 222, [[0, 'rgba(255,240,170,.95)'], [.55, 'rgba(255,226,130,.5)'], [1, 'rgba(255,226,130,0)']])); H.fill(H.circle(538, 262, 118), H.lin(450, 154, 624, 366, [[0, '#FFF6CF'], [.5, '#FFD54A'], [1, '#FF9A1E']])); H.shade(H.circle(538, 262, 118), H.rad(504, 228, 214, [[0, W1(0)], [.5, W1(.06)], [1, W1(.95)]]), '#F2700F', { mix: .85 });
  // the cone
  const cone = 'M236 540H544L402 838Q390 860 378 838Z'; H.move(16, 10, 1, 0, () => H.fill(cone, 'rgba(10,47,140,.45)', { blur: 15 })); H.fill(cone, H.lin(236, 0, 544, 0, [[0, '#FFD98A'], [.45, '#F2A93A'], [1, '#B8600F']])); for (let i = -7; i < 12; i++) { for (const s of [1, -1]) { const x = 390 + i * 44 * s; H.line(`M${x + 2} 533L${x + 2 - s * 180} 873`, '#FFE9B0', 4, { clip: cone, alpha: .8 }); H.line(`M${x} 530L${x - s * 180} 870`, '#A8500F', 5, { clip: cone, alpha: .85 }); } } H.shade(cone, H.lin(370, 0, 544, 0, [[0, W1(0)], [1, W1(.9)]]), '#7A2E0C', { mix: .85 }); H.shade(cone, H.lin(0, 540, 0, 640, [[0, W1(.95)], [1, W1(0)]]), '#7A2E0C', { mix: .85 });
  // the scoop is the sea, and it melts
  const sea = 'M202 516C176 392 262 292 394 292S608 392 580 516C584 548 560 566 540 556C532 590 498 592 490 560C472 582 444 580 434 562C424 618 380 622 372 566C352 584 326 580 318 558C300 588 262 582 258 550C232 566 204 548 202 516Z';
  // the fin
  const fin = 'M300 352C334 262 380 168 470 100C450 176 456 274 500 352Z'; H.fill(fin, H.lin(330, 120, 480, 330, [[0, '#5C7CC8'], [.4, '#2A4796'], [1, '#0A1A5A']])); H.shade(fin, H.lin(300, 200, 440, 260, [[0, W1(.95)], [.5, W1(.2)], [1, W1(0)]]), '#C9DCFF', { mix: .85 }); H.shade(fin, H.lin(420, 0, 492, 0, [[0, W1(0)], [1, W1(.95)]]), '#050F40', { mix: .85 }); H.line('M308 338C340 258 384 172 466 104', '#EAF2FF', 3.6, { alpha: .9 });
  H.move(6, 12, 1, 0, () => H.fill(sea, 'rgba(110,40,8,.55)', { blur: 8, clip: cone })); H.fill(sea, H.lin(200, 290, 590, 590, [[0, '#6FD0FF'], [.4, '#1F86F5'], [1, '#0A2FA8']])); H.shade(sea, H.rad(290, 380, 330, [[0, W1(0)], [.5, W1(.08)], [1, W1(.95)]]), '#0A1F8C', { mix: .85 }); H.shade(sea, H.rad(288, 384, 130, [[0, W1(.85)], [1, W1(0)]]), '#D6F2FF', { mix: .85 });
  for (const [d, a0] of [['M222 436C262 416 292 416 326 434S392 452 430 434S510 416 566 440', .95], ['M214 492C258 474 290 476 322 492S396 508 436 490S520 474 580 494', .75], ['M226 396C240 388 252 386 266 390', .8], ['M524 392C540 386 554 390 564 400', .8]]) { H.move(0, 5, 1, 0, () => H.line(d, '#0A2FA8', 5, { clip: sea, alpha: .5 })); H.line(d, '#EAF8FF', 5, { clip: sea, alpha: a0 }); }
  // the foam where it cuts the water
  H.fill('M300 352C334 262 380 168 470 100C450 176 456 274 500 352Q400 372 300 352Z', H.lin(330, 120, 480, 350, [[0, '#5C7CC8'], [.4, '#2A4796'], [1, '#0A1A5A']])); H.shade(fin, H.lin(300, 200, 440, 260, [[0, W1(.95)], [.5, W1(.2)], [1, W1(0)]]), '#C9DCFF', { mix: .85 }); H.shade(fin, H.lin(420, 0, 492, 0, [[0, W1(0)], [1, W1(.95)]]), '#050F40', { mix: .85 }); H.line('M308 338C340 258 384 172 466 104', '#EAF2FF', 3.6, { alpha: .9 });
  const foam = new Path2D(), fr = rng(5); for (let i = 0; i <= 26; i++) { const u = i / 13 - 1, big = 5 + 17 * Math.pow(fr(), 1.6) * (1 - .55 * u * u); foam.addPath(H.circle(400 + u * 146 + (fr() - .5) * 10, 350 + 26 * (1 - u * u) + (fr() - .5) * 14, big)); }
  for (const [x, y, q] of [[272, 322, 5.5], [254, 340, 3.6], [288, 300, 3.2], [536, 326, 5], [552, 344, 3.2], [520, 304, 3.4], [330, 414, 4], [470, 412, 3.4], [430, 420, 2.6]]) foam.addPath(H.circle(x, y, q));
  H.move(3, 9, 1, 0, () => H.fill(foam, 'rgba(10,31,140,.55)', { blur: 6, clip: sea })); H.fill(foam, H.lin(0, 334, 0, 392, [[0, '#FFFFFF'], [1, '#D6ECFF']])); H.shade(foam, H.lin(0, 358, 0, 396, [[0, W1(0)], [1, W1(.85)]]), '#5FA8FF', { mix: .85 });
};

// ── How we know the universe ───────────────────────────────────────────────
const SKY = [[0, '#0D0740'], [.45, '#2A1FA6'], [.82, '#6A45F0'], [1, '#A06CFF']];
// The Moon is a second old, that star two hundred years: the sky is a clock.
LESSON['space-how-we-know-oldlight'] = (H, w, h) => {
  air(H, w, h, SKY, [410, 340, 620, 'rgba(160,124,255,.9)', 'rgba(96,70,240,.4)'], '#0B0638'); stars(H, 170, w, 640, '#FFF6E0', 9, 3.4);
  const cx = 420, cy = 330, R = 206, moon = H.circle(cx, cy, R); H.fill(H.circle(cx, cy, R * 1.5), H.rad(cx, cy, R * 1.5, [[0, 'rgba(255,240,206,.9)'], [.62, 'rgba(255,224,170,.5)'], [1, 'rgba(255,214,150,0)']])); H.fill(moon, '#FFF3D6');
  for (const [x, y, r0, t] of [[-.36, -.3, .17, .5], [.3, -.34, .12, .42], [.38, .2, .2, .5], [-.2, .36, .13, .45], [-.52, .12, .09, .4], [.06, .56, .1, .42]]) { const a0 = x * R + cx, b0 = y * R + cy, q = r0 * R; H.shade(H.circle(a0, b0, q), H.rad(a0 + q * .35, b0 + q * .35, q * 1.5, [[0, W1(t)], [.8, W1(t * .75)], [1, W1(t * .25)]]), '#E9B46A', { mix: .8 }); H.line(H.circle(a0, b0, q), H.lin(a0 - q, b0 - q, a0 + q, b0 + q, [[0, 'rgba(190,120,60,.55)'], [.5, 'rgba(190,120,60,0)'], [1, 'rgba(255,253,242,.9)']]), 2); }
  H.shade(moon, H.rad(cx - R * .36, cy - R * .46, R * 1.85, [[0, W1(0)], [.42, W1(.02)], [.74, W1(.5)], [1, W1(.92)]]), '#C07A3E', { mix: .85 }); H.shade(moon, H.rad(cx - R * .36, cy - R * .46, R * .8, [[0, W1(.85)], [1, W1(0)]]), '#FFFFF6', { mix: .85 });
  // the dial
  for (let i = 0; i < 60; i++) { const an = i / 60 * TAU, big = i % 15 === 0, five = i % 5 === 0, a0 = R * .93, b0 = R * (big ? .77 : five ? .82 : .895); H.line(`M${cx + a0 * Math.sin(an)} ${cy - a0 * Math.cos(an)}L${cx + b0 * Math.sin(an)} ${cy - b0 * Math.cos(an)}`, '#2A1880', big ? 12 : five ? 7 : 2.4, { alpha: five ? 1 : .55 }); }
  const hand = (deg, len, wd) => { H.move(cx + 5, cy + 8, 1, deg, () => H.fill(`M${-wd} 26L${-wd * .55} ${-len}H${wd * .55}L${wd} 26Z`, 'rgba(110,60,20,.5)', { blur: 5 })); H.move(cx, cy, 1, deg, () => { const d = `M${-wd} 26L${-wd * .5} ${-len + 10}L0 ${-len}L${wd * .5} ${-len + 10}L${wd} 26Q0 34 ${-wd} 26Z`; H.fill(d, H.lin(-wd, 0, wd, 0, [[0, '#4A2FD0'], [1, '#1A0E5A']])); }); };
  hand(-52, 116, 9); hand(62, 162, 7); H.fill(H.circle(cx, cy, 15), '#1A0E5A'); H.fill(H.circle(cx, cy, 6.5), '#FFC94A');
  // who is looking
  const hill = 'M0 724C120 664 250 660 390 700S640 758 780 716V860H0Z'; H.fill(hill, H.lin(0, 664, 0, h, [[0, '#24148A'], [1, '#08042C']])); H.shade(hill, H.rad(300, 676, 420, [[0, W1(.85)], [1, W1(0)]]), '#8E6BFF', { mix: .85 });
  H.move(214, 688, 1.16, 0, () => {
    H.shade('M-20 4H26L-60 120H-150Z', H.lin(0, 4, 0, 120, [[0, W1(.8)], [1, W1(0)]]), '#08042C', { mix: .8 });
    H.line('M70 -78L44 6M70 -78L98 8M70 -78L74 10', '#0D0740', 6); H.line('M70 -78L98 8', '#6A45F0', 2);
    H.move(70, -84, 1, -40, () => { const tb = H.rect(-52, -12, 118, 24, 5); H.fill(tb, H.lin(0, -12, 0, 12, [[0, '#FFE9A8'], [.35, '#FFC94A'], [1, '#8A4A18']])); H.fill(H.rect(60, -17, 22, 34, 5), H.lin(0, -17, 0, 17, [[0, '#FFF6E0'], [.4, '#F4BE4A'], [1, '#7A3F14']])); H.fill(H.rect(-72, -7, 24, 14, 3), '#1A0E5A'); });
    const coat = 'M-22 -86C-32 -80 -34 -62 -34 -44L-38 -4H26L22 -48C22 -66 18 -82 6 -88Z'; H.fill('M-26 -6H-6V10H-24ZM2 -6H20V10H4Z', '#08042C'); H.fill(coat, H.lin(-38, 0, 26, 0, [[0, '#5A3BE8'], [.5, '#3A1FB0'], [1, '#1A0E5A']])); H.shade(coat, H.lin(-6, -80, 26, -20, [[0, W1(0)], [1, W1(.8)]]), '#FFD9A0', { mix: .85 }); H.line('M4 -70L26 -70L34 -84', '#3A1FB0', 11); H.fill(H.circle(-3, -103, 16.5), '#1A0E5A'); H.shade(H.circle(-3, -103, 16.5), H.lin(-6, -114, 14, -100, [[0, W1(0)], [1, W1(.95)]]), '#FFD9A0', { mix: .85 }); H.fill('M-22 -92C-12 -84 6 -84 14 -92L15 -82C4 -75 -12 -75 -23 -82Z', '#FFC94A');
  });
};

// Each rung measures the next one up.
LESSON['space-how-we-know-ladder'] = (H, w, h) => {
  air(H, w, h, SKY, [510, 190, 640, 'rgba(255,226,170,.75)', 'rgba(130,96,255,.5)'], '#0B0638'); stars(H, 190, w, 660, '#FFF6E0', 31, 3.2);
  const sx = 508, sy = 190;
  // the star
  H.fill(H.circle(sx, sy, 190), H.rad(sx, sy, 190, [[0, 'rgba(255,244,210,.95)'], [.3, 'rgba(255,220,140,.55)'], [1, 'rgba(255,214,130,0)']])); for (const [len, wd, rot, a0] of [[176, 13, 0, 1], [176, 13, 90, 1], [84, 9, 45, .9], [84, 9, 135, .9]]) H.move(sx, sy, 1, rot, () => H.fill(`M0 ${-len}C${wd * .22} ${-wd * 1.6} ${wd * .5} ${-wd} ${wd} 0C${wd * .5} ${wd} ${wd * .22} ${wd * 1.6} 0 ${len}C${-wd * .22} ${wd * 1.6} ${-wd * .5} ${wd} ${-wd} 0C${-wd * .5} ${-wd} ${-wd * .22} ${-wd * 1.6} 0 ${-len}Z`, '#FFF6D6', { alpha: a0 })); H.fill(H.circle(sx, sy, 40), '#FFFDF0'); H.shade(H.circle(sx, sy, 41), H.rad(sx - 12, sy - 12, 66, [[0, W1(0)], [.5, W1(.1)], [1, W1(.95)]]), '#FFB52E', { mix: .85 });
  // the hills
  const far = 'M0 700C160 640 300 656 420 690S660 716 780 660V860H0Z'; H.fill(far, H.lin(0, 640, 0, 780, [[0, '#4A2FD0'], [1, '#1A0E5A']])); H.shade(far, H.lin(0, 640, 0, 740, [[0, W1(.8)], [1, W1(0)]]), '#B08CFF', { mix: .85 });
  const hill = 'M0 774C120 720 260 716 400 748S650 804 780 770V860H0Z'; H.fill(hill, H.lin(0, 716, 0, h, [[0, '#24148A'], [1, '#08042C']])); H.shade(hill, H.rad(240, 726, 400, [[0, W1(.85)], [1, W1(0)]]), '#9A78FF', { mix: .85 });
  // the ladder: its rungs marked like a ruler
  const A = [112, 792], B = [244, 780], C = [472, 218], D = [504, 236], q = t => 1 - Math.pow(1 - t, 1.55), L = t => [A[0] + (C[0] - A[0]) * t, A[1] + (C[1] - A[1]) * t], Rr = t => [B[0] + (D[0] - B[0]) * t, B[1] + (D[1] - B[1]) * t];
  H.shade(`M${A[0]} ${A[1]}L${B[0]} ${B[1]}L392 846L212 860Z`, H.lin(162, 786, 302, 856, [[0, W1(.85)], [1, W1(0)]]), '#08042C', { mix: .8 });
  const rail = (p0, p1, w0, w1) => `M${p0[0] - w0} ${p0[1]}L${p1[0] - w1} ${p1[1]}H${p1[0] + w1}L${p0[0] + w0} ${p0[1] + 3}Z`;
  for (let i = 1; i < 19; i++) { const t = q(i / 19), a0 = L(t), b0 = Rr(t), wd = 13 * (1 - t) + 2.6; H.line(`M${a0[0]} ${a0[1] + wd * .4}L${b0[0]} ${b0[1] + wd * .4}`, '#7A3F14', wd); H.line(`M${a0[0]} ${a0[1]}L${b0[0]} ${b0[1]}`, H.lin(a0[0], 0, b0[0], 0, [[0, '#FFF1C4'], [.6, '#FFC94A'], [1, '#D98A20']]), wd * .74); }
  for (const [p0, p1, dark] of [[A, C, false], [B, D, true]]) { const d = rail(p0, p1, 11, 2.6); H.move(4, 3, 1, 0, () => H.fill(d, '#7A3F14')); H.fill(d, H.lin(0, 790, 0, 210, dark ? [[0, '#D98A20'], [1, '#FFE08A']] : [[0, '#FFD466'], [1, '#FFF6D6']])); H.shade(d, H.lin(0, 800, 0, 560, [[0, W1(.8)], [1, W1(0)]]), '#A8560A', { mix: .85 }); }
  for (let i = 0; i < 110; i++) { const t = q(i / 110), a0 = L(t), wd = 11 * (1 - t) + 2.6, big = i % 5 === 0; H.line(`M${a0[0] - wd} ${a0[1]}h${wd * (big ? 1.5 : .8)}`, '#4A1E0A', Math.max(.7, 2.6 * (1 - t)), { alpha: .85 }); }
  // who climbs it
  const at = L(q(6.1 / 19)), bt = Rr(q(6.1 / 19)); H.move((at[0] + bt[0]) / 2 - 2, (at[1] + bt[1]) / 2, .92, 10, () => {
    H.line('M-8 -30L-16 -2M12 -34L14 -12', '#0D0740', 15); H.line('M-18 0h14M8 -10h14', '#08042C', 9); const coat = 'M-22 -88C-28 -70 -28 -46 -24 -26H24C28 -46 26 -72 18 -90Z'; H.fill(coat, H.lin(-26, 0, 26, 0, [[0, '#6A45F0'], [.5, '#3A1FB0'], [1, '#1A0E5A']])); H.shade(coat, H.lin(-4, 0, 26, 0, [[0, W1(0)], [1, W1(.95)]]), '#FFD9A0', { mix: .85 });
    H.line('M-16 -80L-28 -108L-22 -128M14 -82L30 -100L28 -122', '#2A1880', 11); H.fill(H.circle(-22, -132, 6), '#FFD9A0'); H.fill(H.circle(28, -126, 6), '#FFD9A0'); H.fill(H.circle(-1, -108, 16), '#1A0E5A'); H.shade(H.circle(-1, -108, 16), H.lin(0, -116, 15, -108, [[0, W1(0)], [1, W1(.95)]]), '#FFD9A0', { mix: .85 }); H.fill('M-19 -98C-8 -90 8 -90 17 -98L18 -88C7 -81 -9 -81 -20 -88Z', '#FF6A3C'); });
};

// Cut open: the light is made in the middle.
LESSON['space-how-we-know-stars'] = (H, w, h) => {
  air(H, w, h, SKY, [390, 430, 620, 'rgba(255,150,90,.85)', 'rgba(150,70,220,.55)'], '#0B0638'); stars(H, 130, w, h, '#FFF6E0', 51, 3);
  const cx = 384, cy = 438, R = 262, r = rng(8);
  H.fill(H.circle(cx, cy, R * 1.42), H.rad(cx, cy, R * 1.42, [[0, 'rgba(255,190,90,1)'], [.68, 'rgba(255,130,50,.62)'], [1, 'rgba(255,90,60,0)']]));
  // the flame all round it
  for (const [n, len, col, a0] of [[46, .3, '#FF7A2A', .85], [58, .19, '#FFC23A', .95]]) { const p = new Path2D(); for (let i = 0; i < n; i++) { const a1 = (i + r() * .7) / n * TAU, l = R * (1 + len * (.35 + .65 * r())), b0 = .075, bend = (r() - .5) * .16; p.moveTo(cx + R * .97 * Math.cos(a1 - b0), cy + R * .97 * Math.sin(a1 - b0)); p.quadraticCurveTo(cx + (R + l) / 2 * Math.cos(a1 - b0 * .1), cy + (R + l) / 2 * Math.sin(a1 - b0 * .1), cx + l * Math.cos(a1 + bend), cy + l * Math.sin(a1 + bend)); p.quadraticCurveTo(cx + (R + l) / 2 * Math.cos(a1 + b0 * .7), cy + (R + l) / 2 * Math.sin(a1 + b0 * .7), cx + R * .97 * Math.cos(a1 + b0), cy + R * .97 * Math.sin(a1 + b0)); p.closePath(); } H.fill(p, H.rad(cx, cy, R * (1 + len), [[0, col], [.78, col], [1, '#FF5A2A']]), { alpha: a0 }); }
  const sun = H.circle(cx, cy, R); H.fill(sun, H.lin(cx - R, cy - R, cx + R, cy + R, [[0, '#FFE08A'], [.35, '#FFB52E'], [.7, '#FF7A1E'], [1, '#D9340F']]));
  for (let i = 0; i < 520; i++) { const an = r() * TAU, d = Math.sqrt(r()) * R * .985, x = cx + d * Math.cos(an), y = cy + d * Math.sin(an), q = (7 + r() * 13) * (1 - .45 * d / R), sq = Math.sqrt(Math.max(.08, 1 - (d / R) ** 2)); H.move(x, y, 1, an * 180 / Math.PI, () => H.shade(H.oval(0, 0, q * sq + 1.5, q), H.rad(0, 0, q, [[0, W1(.42)], [1, W1(0)]]), r() < .5 ? '#FFF1B8' : '#C2300C', { mix: .85 })); }
  H.shade(sun, H.rad(cx - R * .38, cy - R * .42, R * 1.8, [[0, W1(0)], [.45, W1(.05)], [.78, W1(.6)], [1, W1(1)]]), '#8E1430', { mix: .85 }); H.shade(sun, H.rad(cx - R * .4, cy - R * .44, R * .74, [[0, W1(.85)], [1, W1(0)]]), '#FFFBE0', { mix: .85 });
  for (const [x, y, a0] of [[-96, 128, 13], [-70, 140, 7], [-150, -6, 9]]) { H.fill(H.oval(cx + x, cy + y, a0 * 1.3, a0, -12), '#A8260C'); H.fill(H.oval(cx + x, cy + y, a0 * .8, a0 * .55, -12), '#4A0D24'); }
  // the slice taken out: from the skin to the heart
  const wedge = q => { const p = new Path2D(); p.moveTo(cx, cy); p.arc(cx, cy, q, -Math.PI * .43, Math.PI * .1); p.closePath(); return p; }, cut = wedge(R + 2);
  H.fill(cut, '#8E1430'); for (const [q, c0, c1] of [[1, '#D9420C', '#FF8A2A'], [.72, '#FF9A2E', '#FFC23A'], [.42, '#FFD866', '#FFF1B8']]) { const p = wedge(R * q); H.fill(p, H.rad(cx, cy, R * q, [[0, c1], [.6, c1], [1, c0]])); H.shade(p, H.rad(cx, cy, R * q, [[0, W1(0)], [.7, W1(.1)], [1, W1(.8)]]), c0, { mix: .85 }); }
  const core = H.circle(cx, cy, R * .24); H.fill(H.circle(cx, cy, R * .5), H.rad(cx, cy, R * .5, [[0, 'rgba(255,255,244,1)'], [.4, 'rgba(255,250,214,.7)'], [1, 'rgba(255,240,170,0)']]), { clip: cut }); H.fill(core, '#FFFFFA', { clip: cut });
  const e1 = [cx + (R + 2) * Math.cos(-Math.PI * .43), cy + (R + 2) * Math.sin(-Math.PI * .43)], e2 = [cx + (R + 2) * Math.cos(Math.PI * .1), cy + (R + 2) * Math.sin(Math.PI * .1)]; H.line(`M${e1[0]} ${e1[1]}L${cx} ${cy}L${e2[0]} ${e2[1]}`, '#FFFBE0', 4.5);
};

// The antenna at Holmdel, and the two who were blamed for the noise.
LESSON['space-how-we-know-bigbang'] = (H, w, h) => {
  air(H, w, h, SKY, [250, 330, 600, 'rgba(180,140,255,.85)', 'rgba(110,80,245,.45)'], '#0B0638', { top: .6 }); stars(H, 150, w, 600, '#FFF6E0', 63, 3);
  // the hiss, from everywhere
  H.shade(H.rect(0, 0, w, 760), H.rad(210, 400, 600, [[0, W1(.34)], [.5, W1(.14)], [1, W1(.03)]]), '#FFE9B0', { mix: 1, cell: 2 });
  const hill = 'M0 712C170 676 330 690 470 700S690 712 780 690V860H0Z'; H.fill(hill, H.lin(0, 680, 0, h, [[0, '#24148A'], [1, '#08042C']])); H.shade(hill, H.rad(330, 690, 430, [[0, W1(.85)], [1, W1(0)]]), '#9A78FF', { mix: .85 });
  under(H, 390, 724, 300, 18, 'rgba(8,4,44,.85)', 12);
  // what it turns on
  for (const d of ['M190 588L120 712M190 588L262 712M420 560L372 712M420 560L486 712']) { H.line(d, '#0D0740', 15); H.line(d, '#8E6BFF', 4, { alpha: .9 }); } H.line('M92 712H690', '#0D0740', 16); H.line('M92 707H690', '#A98CFF', 4); for (const x of [118, 262, 372, 486, 660]) { H.fill(H.circle(x, 720, 12), '#0D0740'); H.fill(H.circle(x - 2, 718, 4), '#A98CFF'); }
  // the cabin at its ear
  const cab = H.rect(576, 458, 128, 196, 6); H.fill(cab, H.lin(576, 0, 704, 0, [[0, '#F3E6D6'], [.5, '#CDB8E6'], [1, '#5F49B0']])); H.shade(cab, H.lin(620, 0, 704, 0, [[0, W1(0)], [1, W1(.95)]]), '#2A1880', { mix: .85 }); H.fill('M564 462L584 430H700L718 462Z', H.lin(564, 0, 718, 0, [[0, '#6A45F0'], [1, '#1A0E5A']])); H.fill(H.rect(602, 498, 40, 46, 3), '#FFD466'); H.fill(H.rect(602, 498, 40, 46, 3), 'rgba(255,212,102,.7)', { blur: 14 }); H.line('M622 498V544M602 521H642', '#7A3F14', 3); H.fill(H.rect(656, 560, 34, 94, 3), '#1A0E5A'); H.line('M612 654V700M676 654V700', '#0D0740', 12);
  // the horn: narrow at the cabin, as wide as a house where it listens
  const horn = 'M592 476L356 236C322 200 262 174 200 176C122 180 76 236 74 318V596H336L592 566Z'; H.move(14, 18, 1, 0, () => H.fill(horn, 'rgba(8,4,44,.6)', { blur: 16 })); H.fill(horn, H.lin(80, 180, 590, 560, [[0, '#FFF7E6'], [.4, '#E9DAF0'], [.75, '#A48CE0'], [1, '#5F49B0']])); H.shade(horn, H.lin(300, 260, 420, 590, [[0, W1(0)], [.4, W1(.2)], [1, W1(.95)]]), '#2A1880', { mix: .85 }); H.shade(horn, H.rad(180, 200, 220, [[0, W1(.9)], [1, W1(0)]]), '#FFFFFA', { mix: .85 });
  for (const d of ['M592 496L348 330', 'M592 516L342 424', 'M592 538L338 512']) H.line(d, '#3A249A', 3.4, { alpha: .7 }); for (const t of [.25, .5, .75]) { const x = 350 + 242 * t, y0 = 236 + 240 * t, y1 = 596 - 30 * t; H.line(`M${x} ${y0}V${y1}`, '#3A249A', 3.4, { alpha: .7 }); }
  // where it is open to the sky
  const mouth = 'M106 568V330C108 262 142 214 206 212C262 210 306 234 322 256V568Z'; H.fill(mouth, H.lin(106, 212, 322, 568, [[0, '#0B0638'], [.6, '#24148A'], [1, '#4A2FD0']])); H.shade(mouth, H.rad(230, 520, 260, [[0, W1(.75)], [1, W1(0)]]), '#8E6BFF', { mix: .85 }); H.shade(mouth, H.rad(214, 400, 180, [[0, W1(.6)], [1, W1(.1)]]), '#FFE9B0', { mix: 1, cell: 2 }); H.shade(mouth, H.lin(106, 0, 190, 0, [[0, W1(.95)], [1, W1(0)]]), '#0B0638', { mix: .85 }); H.line(mouth, H.lin(100, 212, 330, 568, [[0, '#FFFFFA'], [.5, '#CDB8E6'], [1, '#FFF7E6']]), 9); H.line('M74 596H336', '#1A0E5A', 7);
  // the two
  const bird = (x, y, s0, dir) => H.at(new DOMMatrix().translate(x, y).scale(s0 * dir, s0), () => { H.line('M-4 -6V4M8 -6V4', '#FF6A3C', 3.6); const b = 'M-58 -8L-30 -26C-20 -44 2 -50 18 -48C20 -66 30 -76 44 -76C58 -76 66 -66 64 -54L74 -50L63 -46C60 -24 40 -4 12 -4C-14 -4 -34 -6 -58 -8Z'; H.fill(b, H.lin(0, -76, 0, 0, [[0, '#FFFFFA'], [.6, '#D8C8EE'], [1, '#7D68C9']])); H.shade(b, H.lin(0, -40, 0, 0, [[0, W1(0)], [1, W1(.85)]]), '#3A249A', { mix: .85 }); H.fill('M-56 -10C-34 -34 -6 -42 18 -34C10 -16 -14 -8 -56 -10Z', '#6A45F0'); H.fill('M62 -56L76 -50L62 -46Z', '#FF9A3C'); H.fill(H.circle(50, -60, 3.6), '#1A0E5A'); H.line('M24 -48C32 -40 46 -38 56 -42', '#6FD0C0', 5, { alpha: .9 }); });
  bird(190, 176, .84, 1); bird(306, 212, .74, -1);
};

// ── Decide better ──────────────────────────────────────────────────────────
const DUSK = [[0, '#1E0A5A'], [.42, '#5A22C0'], [.78, '#B044D0'], [1, '#FF8C7A']];
// The film is bad, the way out is lit, and still there is somebody.
LESSON['psychology-decide-better-sunk'] = (H, w, h) => {
  const B = H.rect(0, 0, w, h); H.fill(B, H.lin(0, 0, 0, h, [[0, '#14063C'], [.6, '#2E1080'], [1, '#0E0430']]));
  // the screen
  const scr = H.rect(84, 232, 420, 238, 10); H.fill(H.circle(294, 350, 460), H.rad(294, 350, 460, [[0, 'rgba(190,150,255,.95)'], [.5, 'rgba(120,60,230,.5)'], [1, 'rgba(60,20,150,0)']])); H.fill(H.rect(71, 219, 446, 264, 14), '#0E0430'); H.fill(scr, H.lin(84, 232, 504, 470, [[0, '#FFFFFF'], [.5, '#F0E4FF'], [1, '#C6A6F6']]));
  H.shade(scr, H.rad(266, 330, 316, [[0, W1(0)], [.5, W1(.1)], [1, W1(.9)]]), '#8A54E0', { mix: .85 });
  // what is on: a man asleep in his chair
  H.move(290, 362, .94, 0, () => { const ink = '#5A22C0'; H.fill('M-150 116H150V96H-150Z', ink, { clip: 'M-219 -138H227V114H-219Z', alpha: .5 }); H.fill('M-62 98V-6C-62 -44 -34 -60 0 -60H22C50 -60 66 -40 66 -10V98Z', H.lin(-62, 0, 66, 0, [[0, '#8A54E0'], [1, '#4A17A0']])); H.fill('M-84 98V26C-84 8 -56 8 -56 26V52H60V26C60 8 88 8 88 26V98Z', '#3A128E'); H.fill('M-34 52C-34 20 -20 6 4 6S42 20 42 52Z', '#1E0A5A'); H.move(14, -12, 1, 24, () => { H.fill(H.circle(0, 0, 22), '#F2C79A'); H.fill('M-23 -4C-22 -30 22 -30 23 -4C10 -14 -10 -14 -23 -4Z', '#1E0A5A'); H.line('M-12 6q5 4 10 0M6 6q5 4 10 0', '#5A2A5A', 2.6); }); text(H, 'z', 78, -34, 30, ink, 700, 'Fraunces'); text(H, 'z', 102, -56, 40, ink, 700, 'Fraunces'); text(H, 'z', 134, -78, 52, ink, 700, 'Fraunces'); });
  // the way out
  const door = 'M600 300H712V560H600Z'; H.fill(H.rect(586, 286, 140, 278, 5), '#0E0430'); H.fill(door, H.lin(0, 300, 0, 560, [[0, '#FFE08A'], [.6, '#FFC23A'], [1, '#FF9A3C']])); H.shade(door, H.rad(656, 390, 190, [[0, W1(.9)], [1, W1(0)]]), '#FFFBE0', { mix: .85 }); H.fill('M600 300L634 322V600L600 560Z', H.lin(600, 0, 634, 0, [[0, '#7A2FD0'], [1, '#2A0E70']])); H.fill(H.circle(626, 442, 4.5), '#FFE08A');
  H.fill(H.circle(656, 420, 250), H.rad(656, 420, 250, [[0, 'rgba(255,196,90,.5)'], [1, 'rgba(255,160,80,0)']])); const sg = H.rect(598, 232, 116, 42, 8); H.fill(sg, '#FF6A3C'); H.fill(sg, 'rgba(255,106,60,.8)', { blur: 14 }); H.fill(sg, H.lin(0, 232, 0, 274, [[0, '#FF8A4A'], [1, '#E8400F']])); text(H, 'EXIT', 656, 263, 29, '#FFF6E0', 800, 'Figtree');
  H.shade('M600 560H712L764 730H514Z', H.lin(0, 556, 0, 740, [[0, W1(.95)], [1, W1(0)]]), '#FFC23A', { mix: .85 });
  // the rows
  const seat = (x, y, s0, c, lit) => H.move(x, y, s0, 0, () => { const d = 'M-50 130V-14C-50 -46 -34 -58 0 -58S50 -46 50 -14V130Z'; H.fill(d, H.lin(0, -58, 0, 110, [[0, c[0]], [1, c[1]]])); H.shade(d, H.lin(0, -60, 0, -8, [[0, W1(lit)], [1, W1(0)]]), '#E2C2FF', { mix: .85 }); H.line('M-47 0V-14C-47 -43 -33 -55 0 -55S47 -43 47 -14V0', '#E2C2FF', 2.6, { alpha: lit * .9 }); });
  for (let i = -1; i < 8; i++) seat(46 + i * 88, 548, .8, ['#5A22C0', '#22087A'], .75);
  // the one who stays
  for (let i = -1; i < 7; i++) if (i !== 2) seat(70 + i * 118, 650, 1.08, ['#4A17A0', '#170550'], .62);
  H.move(306, 612, 1.28, 0, () => { const sh = 'M-62 96C-62 40 -40 22 0 22S62 40 62 96Z'; H.fill(sh, H.lin(0, 20, 0, 96, [[0, '#FF8A4A'], [1, '#7A1E3A']])); H.shade(sh, H.lin(0, 18, 0, 60, [[0, W1(.9)], [1, W1(0)]]), '#FFE0C0', { mix: .85 }); H.fill('M-14 4H14V30H-14Z', '#C98A6A'); const hd = 'M-31 -18C-31 -46 -16 -58 0 -58S31 -46 31 -18C31 6 16 18 0 18S-31 6 -31 -18Z'; H.fill(hd, '#22085A'); H.shade(hd, H.lin(0, -60, 0, -20, [[0, W1(.85)], [1, W1(0)]]), '#C9A2FF', { mix: .85 }); H.fill(H.oval(-32, -14, 6, 9), '#C98A6A'); H.fill(H.oval(32, -14, 6, 9), '#C98A6A'); });
  seat(306, 650 + 26, 1.08, ['#4A17A0', '#170550'], .62);
  for (let i = -1; i < 6; i++) seat(6 + i * 156, 796, 1.42, ['#34108A', '#0E0430'], .42);
};

// Ten years late, and the crane is still up.
LESSON['psychology-decide-better-outside'] = (H, w, h) => {
  const wy = 622; H.fill(H.rect(0, 0, w, wy), H.lin(0, 0, 0, wy, DUSK)); H.shade(H.rect(0, 0, w, wy), H.lin(0, 0, 0, 380, [[0, W1(.85)], [1, W1(0)]]), '#180748', { mix: .55 }); stars(H, 60, w, 240, '#F3E6FF', 41, 2.2);
  const sx = 566, sy = 470; H.fill(H.circle(sx, sy, 420), H.rad(sx, sy, 420, [[0, 'rgba(255,214,130,.95)'], [.4, 'rgba(255,150,120,.45)'], [1, 'rgba(255,120,160,0)']])); const sun = H.circle(sx, sy, 118); H.fill(sun, H.lin(0, sy - 118, 0, sy + 118, [[0, '#FFF3C4'], [.55, '#FFD466'], [1, '#FF8E4A']]));
  for (const [x, y, l] of [[60, 350, 210], [470, 330, 180], [250, 262, 150], [620, 392, 200]]) H.shade(`M${x} ${y}h${l}`, H.lin(x, 0, x + l, 0, [[0, W1(0)], [.3, W1(.9)], [.7, W1(.9)], [1, W1(0)]]), '#FFD9C2', { line: 8, mix: .8 });
  // the crane
  const ink = '#1A084E', cr = d => { H.line(d, ink, 5); }; const mx = 642; H.fill(H.rect(mx - 14, 150, 28, wy - 150), 'rgba(26,8,78,.16)'); H.line(`M${mx - 14} 150V${wy}M${mx + 14} 150V${wy}`, ink, 6); for (let y = 160; y < wy; y += 32) cr(`M${mx - 14} ${y}L${mx + 14} ${y + 32}M${mx + 14} ${y}L${mx - 14} ${y + 32}`);
  H.line(`M252 150H736M286 128H${mx - 14}`, ink, 6); for (let x = 266; x < mx - 14; x += 32) cr(`M${x} 150L${x + 16} 128L${x + 32} 150`); H.line(`M${mx} 84L286 128M${mx} 84L730 150`, ink, 3.4); H.fill(`M${mx - 16} 150V96L${mx} 80L${mx + 16} 96V150Z`, ink); H.fill(H.rect(696, 150, 40, 40, 3), ink); H.fill(H.rect(mx - 34, 152, 30, 34, 3), '#FFC94A'); H.line('M516 150V246', ink, 3.4);
  // what it is lifting: the piece still missing
  H.move(516, 246, 1, 0, () => { H.line('M0 0L-34 34M0 0L34 34', ink, 3.4); const d = 'M-40 34C-20 30 20 30 40 34C36 62 20 92 -10 112C-32 90 -42 62 -40 34Z'; H.fill(d, H.lin(-40, 0, 40, 0, [[0, '#FFF6E6'], [1, '#E8A0B0']])); H.line(d, '#8A3A9A', 2.4); });
  // the sails
  const sail = (x, y, s0, dir, { bare = false } = {}) => H.at(new DOMMatrix().translate(x, y).scale(s0 * dir, s0), () => { const d = 'M0 0C6 -120 66 -236 196 -296C182 -190 190 -92 226 0Z', inn = 'M196 -296C182 -190 190 -92 226 0H252C222 -92 212 -190 196 -296Z';
    if (bare) { for (let i = 0; i <= 7; i++) { const t = i / 7; H.line(`M${226 * t} 0C${6 + 184 * t} ${-120 + 28 * t} ${66 + 116 * t} ${-236 + 46 * t} 196 -296`, i === 0 || i === 7 ? '#5A1E9A' : '#7A3AC0', i === 0 || i === 7 ? 7 : 4.4); } for (const y1 of [-70, -140, -206]) H.line(`M${10 + (y1 * y1) / 700} ${y1}H${204 + y1 * .06}`, '#7A3AC0', 3.4); return; }
    H.fill(inn, '#2A0E70'); H.fill(d, H.lin(0, -200, 226, -40, [[0, '#FFFFFA'], [.5, '#FFF0E0'], [1, '#F0A6A6']])); H.shade(d, H.lin(60, -160, 226, -20, [[0, W1(0)], [1, W1(.95)]]), '#A03CC0', { mix: .85 }); for (let i = 1; i < 7; i++) { const t = i / 7; H.line(`M${226 * t} 0C${6 + 184 * t} ${-120 + 28 * t} ${66 + 116 * t} ${-236 + 46 * t} 196 -296`, '#C98AC8', 2.2, { alpha: .75, clip: d }); } H.line('M3 -20C16 -136 78 -236 192 -292', '#FFFFFF', 4, { alpha: .95 }); });
  const base = wy - 34; sail(196, base, .52, -1); sail(150, base, 1.12, 1); sail(330, base, .84, 1); sail(476, base, .56, 1, { bare: true });
  const pod = `M50 ${base}H640L668 ${wy}H22Z`; H.fill(pod, H.lin(0, base, 0, wy, [[0, '#F2B0B0'], [.3, '#A85AC0'], [1, '#3A128E']])); H.shade(pod, H.lin(300, 0, 660, 0, [[0, W1(0)], [1, W1(.85)]]), '#22087A', { mix: .85 }); H.line(`M52 ${base}H640`, '#FFF0E0', 4); for (let x = 70; x < 640; x += 26) H.line(`M${x} ${base + 12}V${wy - 6}`, '#2A0E70', 3, { alpha: .6 });
  // the harbour
  const sea = H.rect(0, wy, w, h - wy); H.fill(sea, H.lin(0, wy, 0, h, [[0, '#8A3AC8'], [.35, '#4A17A0'], [1, '#14063C']])); H.shade(sea, H.rad(sx, wy, 330, [[0, W1(.95)], [.5, W1(.35)], [1, W1(0)]]), '#FFC98A', { mix: .85 });
  for (const [x, wd, t] of [[318, 150, .55], [470, 90, .4], [182, 46, .3]]) for (let i = 0; i < 9; i++) { const y = wy + 12 + i * i * 2.1 + i * 7, l = wd * (1 - i * .075); H.shade(`M${x - l / 2 + (i % 2) * 12} ${y}h${l}`, H.lin(x - l / 2, 0, x + l / 2, 0, [[0, W1(0)], [.5, W1(t)], [1, W1(0)]]), '#FFE3E6', { line: 5 + i, mix: .7 }); }
  const r = rng(9); for (let i = 0; i < 54; i++) { const q = Math.pow(r(), 1.3), y = wy + 8 + q * (h - wy), x = r() * w, l = 20 + q * 90; H.shade(`M${x} ${y}h${l}`, H.lin(x, 0, x + l, 0, [[0, W1(0)], [.5, W1(.85)], [1, W1(0)]]), Math.abs(x - sx) < 170 ? '#FFE9B0' : '#D08AF0', { line: 1.8 + q * 4, mix: .55 }); }
};

// One lets you walk back out; the other shuts behind you.
LESSON['psychology-decide-better-doors'] = (H, w, h) => {
  const fy = 648, wall = H.rect(0, 0, w, fy); H.fill(wall, H.lin(0, 0, 0, fy, [[0, '#2A0E78'], [.6, '#5A22C0'], [1, '#6E2AD0']])); H.fill(wall, H.rad(250, 400, 470, [[0, 'rgba(255,190,120,.6)'], [.5, 'rgba(180,90,230,.35)'], [1, 'rgba(120,50,210,0)']])); H.shade(wall, H.lin(0, 0, 0, 330, [[0, W1(.8)], [1, W1(0)]]), '#14063C', { mix: .55 }); H.shade(wall, H.lin(380, 0, w, 0, [[0, W1(0)], [1, W1(.75)]]), '#14063C', { mix: .55 });
  const floor = H.rect(0, fy, w, h - fy); H.fill(floor, H.lin(0, fy, 0, h, [[0, '#3A128E'], [1, '#0E0430']])); H.fill(H.rect(0, fy - 18, w, 18), H.lin(0, fy - 18, 0, fy, [[0, '#7A3AE0'], [1, '#2A0E70']]));
  // the light it lets in
  const glow = 'M132 648H346L470 860H-10Z'; H.fill(glow, H.lin(0, fy, 0, h, [[0, '#FFD98A'], [.5, 'rgba(255,160,100,.75)'], [1, 'rgba(255,140,110,.2)']])); H.shade(glow, H.lin(0, fy, 0, 790, [[0, W1(.9)], [1, W1(0)]]), '#FFFBE0', { mix: .85 });
  // the open one, with a morning behind it
  const op = 'M132 252H346V648H132Z'; H.fill(H.rect(112, 232, 254, 416, 6), H.lin(112, 0, 366, 0, [[0, '#8E54F0'], [1, '#3A128E']])); H.fill(op, H.lin(0, 252, 0, 648, [[0, '#FF9A7A'], [.45, '#FFC98A'], [.72, '#FFF3C4'], [1, '#FFE08A']])); H.fill(H.circle(262, 452, 46), '#FFFDF0', { clip: op }); H.fill(H.circle(262, 452, 130), H.rad(262, 452, 130, [[0, 'rgba(255,253,230,.95)'], [1, 'rgba(255,240,190,0)']]), { clip: op }); const hl = 'M132 540C180 500 230 506 262 526S320 540 346 516V648H132Z'; H.fill(hl, H.lin(0, 500, 0, 648, [[0, '#E8787A'], [1, '#A83CA8']]), { clip: op }); H.shade(hl, H.lin(0, 500, 0, 580, [[0, W1(.85)], [1, W1(0)]]), '#FFD98A', { mix: .85, clip: op }); H.fill('M214 648C226 600 256 576 250 552C246 540 236 534 240 528L252 526C254 538 266 544 270 558C278 586 270 610 280 648Z', '#FFF3C4', { clip: op });
  const leaf = 'M132 252L44 212V722L132 648Z'; H.fill(leaf, H.lin(44, 0, 132, 0, [[0, '#7A3AE0'], [1, '#B07AFF']])); H.shade(leaf, H.lin(44, 0, 132, 0, [[0, W1(.7)], [1, W1(0)]]), '#2A0E70', { mix: .85 }); for (const d of ['M60 250L118 276V416L60 420Z', 'M60 466L118 458V604L60 640Z']) { H.fill(d, 'rgba(42,14,112,.28)'); H.line(d, '#E2C2FF', 2.4, { alpha: .75 }); } H.line('M44 212L132 252V648', '#F0DCFF', 3.6); H.fill(H.circle(64, 442, 11), '#FFC94A'); H.fill(H.circle(61, 439, 3.6), '#FFFBE0');
  // the other: iron, bolted, with nothing to hold on this side
  const fr = H.rect(452, 232, 254, 416, 6), dr = H.rect(472, 252, 214, 396); H.fill(fr, H.lin(452, 0, 706, 0, [[0, '#4A17A0'], [1, '#1A084E']])); H.fill(dr, H.lin(472, 252, 686, 648, [[0, '#4A2AA0'], [.5, '#2A1070'], [1, '#12053A']])); H.shade(dr, H.lin(472, 0, 600, 0, [[0, W1(.85)], [1, W1(0)]]), '#9A6AF0', { mix: .85 }); H.shade(dr, H.lin(560, 0, 686, 0, [[0, W1(0)], [1, W1(.9)]]), '#0A0224', { mix: .85 });
  for (const y of [288, 394, 506, 604]) { const b = H.rect(472, y, 214, 26); H.move(0, 6, 1, 0, () => H.fill(b, 'rgba(10,2,36,.6)', { blur: 5 })); H.fill(b, H.lin(0, y, 0, y + 26, [[0, '#8A5AE8'], [.4, '#4A1EA8'], [1, '#1E0A5A']])); H.shade(b, H.lin(540, 0, 686, 0, [[0, W1(0)], [1, W1(.9)]]), '#12053A', { mix: .85 }); for (const x of [490, 536, 580, 624, 668]) { H.fill(H.circle(x, y + 13, 6), '#C9A2FF'); H.shade(H.circle(x, y + 13, 6), H.lin(x - 5, y + 8, x + 6, y + 20, [[0, W1(0)], [1, W1(.95)]]), '#1E0A5A', { mix: .8 }); } }
  const pl = H.circle(579, 463, 34); H.fill(H.circle(582, 470, 36), 'rgba(10,2,36,.7)', { blur: 8 }); H.fill(pl, H.lin(545, 429, 613, 497, [[0, '#FFE9A8'], [.45, '#F4BE4A'], [1, '#8A4506']])); H.shade(pl, H.lin(562, 447, 613, 497, [[0, W1(0)], [1, W1(.9)]]), '#7A2E0C', { mix: .85 }); H.line(H.circle(579, 463, 27), '#8A4506', 2.4, { alpha: .8 }); H.fill('M579 445A10 10 0 0 1 585 462L591 482H567L573 462A10 10 0 0 1 579 445Z', '#1A084E');
  H.shade('M452 648H706L760 720H420Z', H.lin(0, fy, 0, 720, [[0, W1(.9)], [1, W1(0)]]), '#0A0224', { mix: .8 });
};

// Thrown well, and it came up ones.
function die(H, cx, cy, s, [rx, ry, rz], val, pal) {
  const R = Math.PI / 180, [a0, b0, c0] = [rx * R, ry * R, rz * R], rot = ([x, y, z]) => { let X = x * Math.cos(b0) + z * Math.sin(b0), Z = -x * Math.sin(b0) + z * Math.cos(b0), Y = y; [Y, Z] = [Y * Math.cos(a0) - Z * Math.sin(a0), Y * Math.sin(a0) + Z * Math.cos(a0)]; [X, Y] = [X * Math.cos(c0) - Y * Math.sin(c0), X * Math.sin(c0) + Y * Math.cos(c0)]; return [X, Y, Z]; };
  const F = [[[0, -1, 0], [1, 0, 0], [0, 0, 1]], [[0, 0, 1], [1, 0, 0], [0, 1, 0]], [[1, 0, 0], [0, 0, -1], [0, 1, 0]], [[-1, 0, 0], [0, 0, 1], [0, 1, 0]], [[0, 0, -1], [-1, 0, 0], [0, 1, 0]], [[0, 1, 0], [1, 0, 0], [0, 0, -1]]];
  const pips = { 1: [[0, 0]], 2: [[-.45, -.45], [.45, .45]], 3: [[-.5, -.5], [0, 0], [.5, .5]], 4: [[-.45, -.45], [.45, -.45], [-.45, .45], [.45, .45]], 5: [[-.48, -.48], [.48, -.48], [0, 0], [-.48, .48], [.48, .48]], 6: [[-.45, -.52], [-.45, 0], [-.45, .52], [.45, -.52], [.45, 0], [.45, .52]] };
  const seen = F.map(([n, u, v], i) => ({ n: rot(n), u: rot(u), v: rot(v), i })).filter(f => f.n[2] > .02), on = (f, fn) => H.at(new DOMMatrix([f.u[0] * s, f.u[1] * s, f.v[0] * s, f.v[1] * s, cx + f.n[0] * s, cy + f.n[1] * s]), fn);
  for (const f of seen) on(f, () => { H.fill(H.rect(-.965, -.965, 1.93, 1.93, .1), pal.edge); });
  for (const f of seen) { const up = -f.n[1], left = -f.n[0], l = up * .75 + left * .45 + f.n[2] * .2; const c = l > .6 ? pal.top : l > .1 ? pal.mid : pal.low; on(f, () => { const q = H.rect(-.97, -.97, 1.94, 1.94, .24); H.fill(q, H.lin(-1, -1, 1, 1, [[0, c[0]], [1, c[1]]])); H.shade(q, H.lin(-.4, -.4, 1.1, 1.1, [[0, W1(0)], [1, W1(l > .6 ? .5 : .85)]]), c[2], { mix: .85 }); H.line(q, H.lin(-1, -1, .4, .4, [[0, 'rgba(255,255,255,.95)'], [1, 'rgba(255,255,255,0)']]), .035);
    for (const [x, y] of pips[val[f.i]]) { const big = val[f.i] === 1 ? .27 : .185, o = H.circle(x, y, big); H.fill(o, val[f.i] === 1 ? pal.one : pal.pip); H.shade(o, H.lin(x - big, y - big, x + big, y + big, [[0, W1(.85)], [.7, W1(0)]]), '#14063C', { mix: .85 }); H.line(o, H.lin(x - big, y - big, x + big, y + big, [[0, 'rgba(20,6,60,.6)'], [.5, 'rgba(255,255,255,0)'], [1, 'rgba(255,255,255,.95)']]), .04); } }); }
}
LESSON['psychology-decide-better-luck'] = (H, w, h) => {
  air(H, w, h, [[0, '#1E0A5A'], [.45, '#5A22C0'], [1, '#2A0E78']], [300, 420, 600, 'rgba(214,120,255,.85)', 'rgba(150,70,235,.45)'], '#14063C');
  // the light they fall in
  H.shade(H.oval(400, 640, 420, 170), H.rad(400, 640, 420, [[0, W1(.95)], [.6, W1(.5)], [1, W1(0)]]), '#FF9A7A', { mix: .85 }); H.shade(H.oval(330, 610, 230, 90), H.rad(330, 610, 230, [[0, W1(.8)], [1, W1(0)]]), '#FFE3B0', { mix: .85 });
  H.shade('M190 610C300 560 470 600 640 700C700 740 640 790 560 780C400 760 250 720 190 610Z', H.lin(200, 600, 660, 780, [[0, W1(.95)], [1, W1(.15)]]), '#14063C', { mix: .75, blur: 8 }); H.shade('M500 700C580 690 690 730 770 790L640 830C560 800 500 760 500 700Z', H.lin(500, 700, 760, 820, [[0, W1(.95)], [1, W1(0)]]), '#14063C', { mix: .75, blur: 6 });
  // how they came
  for (const [d, a0] of [['M70 150C160 210 210 280 236 348', .8], ['M130 120C230 190 280 250 310 316', .5], ['M610 300C640 370 640 430 624 486', .7], ['M666 316C690 380 688 440 672 492', .4]]) H.shade(d, H.lin(0, 120, 0, 480, [[0, W1(0)], [1, W1(a0)]]), '#FFD9F0', { line: 7, mix: .7 });
  const cream = { edge: '#E0B0C8', top: ['#FFFFFA', '#FFF0DC', '#F0A890'], mid: ['#F2DDF6', '#CFA8EE', '#7A2FD0'], low: ['#8A54D8', '#5A22B0', '#22087A'], pip: '#3A128E', one: '#E8400F' }, gold = { edge: '#C8700E', top: ['#FFF1B8', '#FFD25A', '#F2860F'], mid: ['#FFC23A', '#EE8A1E', '#A8360F'], low: ['#C2500E', '#8A2A1A', '#3A0A2A'], pip: '#4A0D24', one: '#8E0F2A' };
  die(H, 318, 470, 128, [-34, 33, -8], [1, 4, 2, 5, 3, 6], cream); die(H, 592, 642, 72, [-36, 60, 10], [1, 5, 3, 4, 2, 6], gold);
};

// ── Get a good night's sleep ───────────────────────────────────────────────
// All day it runs down, and the night fills up.
LESSON['body-sleep-twoforces'] = (H, w, h) => {
  air(H, w, h, [[0, '#4A0A34'], [.45, '#C22A48'], [.8, '#F0566A'], [1, '#7A1440']], [390, 380, 600, 'rgba(255,196,150,.95)', 'rgba(255,120,110,.5)'], '#2E0730');
  table(H, w, h, 742, '#7A1440', '#22041F', '#FFB59C', [330, 420, .75]); H.shade('M250 748H540L770 860H420Z', H.lin(280, 748, 700, 860, [[0, W1(.9)], [1, W1(0)]]), '#22041F', { mix: .8, blur: 5 });
  // the glass, and what is in it: the day above, the night below
  const g = 'M246 176H534C534 292 508 352 426 412C410 424 410 440 426 452C508 512 534 572 534 690H246C246 572 272 512 354 452C370 440 370 424 354 412C272 352 246 292 246 176Z', up = 'M226 170H554V432H226Z', lo = 'M226 432H554V700H226Z';
  H.fill(g, H.lin(0, 176, 0, 430, [[0, '#FF9A6A'], [.5, '#FFC98A'], [1, '#FFE9C0']]), { clip: up }); H.fill(H.circle(390, 290, 47), '#FFFDF0', { clip: [up, g] }); H.fill(H.circle(390, 290, 130), H.rad(390, 290, 130, [[0, 'rgba(255,253,235,.95)'], [1, 'rgba(255,240,200,0)']]), { clip: [up, g] });
  H.fill(g, H.lin(0, 440, 0, 690, [[0, '#4A1050'], [.5, '#2A0638'], [1, '#17021F']]), { clip: lo }); H.x.save(); H.x.clip(H.p(g)); H.x.clip(H.p(lo)); H.move(230, 470, 1, 0, () => stars(H, 60, 320, 170, '#FFF1DC', 17, 2.6)); H.x.restore();
  const m = new Path2D(); m.arc(326, 562, 30, 0, TAU); H.fill(m, '#FFF0CE', { clip: [g, lo] }); H.fill(H.circle(340, 554, 27), '#33083F', { clip: [g, lo] });
  // the sand: what is left of the day, what has gathered
  const top = 'M268 330C312 318 348 342 390 336S470 318 512 330C492 372 466 392 426 418C414 428 402 436 398 444H382C378 436 366 428 354 418C314 392 288 372 268 330Z', heap = 'M246 690V668C292 660 330 628 356 600C374 580 382 572 390 572S406 580 424 600C450 628 488 660 534 668V690Z';
  for (const [d, x0, y0] of [[top, 310, 340], [heap, 330, 610]]) { H.fill(d, H.lin(246, 0, 534, 0, [[0, '#FFE08A'], [.45, '#FFC23A'], [1, '#D9780F']]), { clip: g }); H.shade(d, H.lin(380, 0, 534, 0, [[0, W1(0)], [1, W1(.9)]]), '#A8450C', { mix: .85, clip: g }); H.shade(d, H.rad(x0, y0, 130, [[0, W1(.85)], [1, W1(0)]]), '#FFFBE0', { mix: .85, clip: g }); }
  H.line('M390 440V580', '#FFD466', 7); H.line('M388 440V580', '#FFFBE0', 2);
  H.line(g, H.lin(246, 0, 534, 0, [[0, 'rgba(255,255,255,.95)'], [.5, 'rgba(255,240,220,.4)'], [1, 'rgba(255,230,210,.85)']]), 6); H.shade('M272 200C274 290 300 344 352 392', H.lin(0, 200, 0, 392, [[0, W1(1)], [1, W1(.2)]]), '#FFFFFF', { line: 13, mix: .5 }); H.shade('M270 668C272 588 296 534 340 494', H.lin(0, 494, 0, 668, [[0, W1(.2)], [1, W1(.95)]]), '#FFFFFF', { line: 11, mix: .5 });
  // the frame
  const bar = (y, y1) => { const b = H.rect(196, y, 388, y1 - y, 14); H.move(0, 10, 1, 0, () => H.fill(b, 'rgba(46,7,48,.6)', { blur: 9 })); H.fill(b, H.lin(196, 0, 584, 0, [[0, '#8A2A4E'], [.3, '#5A1240'], [1, '#22041F']])); H.shade(b, H.lin(0, y, 0, y1, [[0, W1(.8)], [.5, W1(0)]]), '#FF9A8C', { mix: .85 }); H.line(`M210 ${y + 3}H560`, '#FFD9C2', 3, { alpha: .9 }); };
  for (const x of [220, 548]) { H.fill(H.rect(x, 172, 13, 522), H.lin(x, 0, x + 13, 0, [[0, '#D9607A'], [.4, '#7A1C48'], [1, '#22041F']])); H.fill(H.circle(x + 6.5, 432, 12), H.lin(x - 5, 420, x + 18, 444, [[0, '#FF9A8C'], [1, '#5A1240']])); }
  bar(128, 180); bar(688, 746);
};

// Still there at three in the morning, with the moon in it.
LESSON['body-sleep-caffeine'] = (H, w, h) => {
  air(H, w, h, [[0, '#8E1D48'], [.5, '#C9304E'], [1, '#6A0F3A']], [250, 250, 640, 'rgba(255,170,140,.9)', 'rgba(255,110,110,.45)'], '#3A0A33', { top: .5, edge: .75 });
  const cx = 372, cy = 442;
  // the moon through the window, on the table
  const pane = (u, v) => { const P = (a0, b0) => [-150 + a0 * 372 + b0 * 176, 250 - a0 * 214 + b0 * 330], q = [P(u, v), P(u + 1, v), P(u + 1, v + 1), P(u, v + 1)]; return `M${q.map(z => z.map(n => n.toFixed(1)).join(' ')).join('L')}Z`; };
  for (const [u, v, t] of [[0, 0, .5], [1.06, 0, .42], [0, 1.07, .36], [1.06, 1.07, .3]]) H.shade(pane(u, v), H.rad(200, 260, 640, [[0, W1(t)], [1, W1(0)]]), '#FFE3CC', { mix: .75 });
  H.fill(H.circle(cx + 44, cy + 58, 294), 'rgba(46,4,34,.72)', { blur: 26 });
  // the saucer
  const sc = H.circle(cx, cy, 284); H.move(5, 9, 1, 0, () => H.fill(sc, '#B4566A')); H.fill(sc, H.lin(cx - 200, cy - 200, cx + 200, cy + 200, [[0, '#FFFDF6'], [.55, '#FFEFE0'], [1, '#EBA9A6']])); H.shade(sc, H.rad(cx - 80, cy - 90, 430, [[0, W1(0)], [.55, W1(.04)], [1, W1(.95)]]), '#C44A5A', { mix: .85 }); H.line(H.circle(cx, cy, 262), '#D9364F', 5); H.line(H.circle(cx, cy, 250), '#D9364F', 1.8, { alpha: .8 }); const wl = H.circle(cx, cy, 204); H.shade(wl, H.rad(cx - 24, cy - 28, 214, [[0, W1(.9)], [.8, W1(.6)], [1, W1(0)]]), '#C44A5A', { mix: .85 }); H.line(wl, H.lin(cx - 150, cy - 150, cx + 150, cy + 150, [[0, 'rgba(196,74,90,.8)'], [1, 'rgba(255,255,255,.95)']]), 3);
  // the cup
  H.fill(H.circle(cx + 26, cy + 36, 176), 'rgba(90,14,50,.6)', { blur: 16 }); const ear = 'M500 334C540 262 630 262 640 330C648 388 590 426 536 422L528 390C570 392 606 372 602 336C598 304 548 308 526 356Z'; H.move(12, 20, 1, 0, () => H.fill(ear, 'rgba(90,14,50,.6)', { blur: 9 })); H.fill(ear, H.lin(500, 270, 640, 430, [[0, '#FFFDF6'], [.5, '#FFE9DA'], [1, '#D9777E']])); H.shade(ear, H.lin(540, 330, 640, 420, [[0, W1(0)], [1, W1(.85)]]), '#A82A4E', { mix: .85 });
  const cup = H.circle(cx, cy, 176); H.fill(cup, H.lin(cx - 130, cy - 130, cx + 130, cy + 130, [[0, '#FFFFFA'], [.5, '#FFF1E4'], [1, '#E89A9C']])); H.shade(cup, H.lin(cx, cy, cx + 150, cy + 150, [[0, W1(0)], [1, W1(.9)]]), '#C44A5A', { mix: .85 }); const inn = H.circle(cx, cy, 157); H.fill(inn, H.lin(cx - 120, cy - 120, cx + 120, cy + 120, [[0, '#B4405A'], [.5, '#E8A0A0'], [1, '#FFF6EA']])); H.shade(inn, H.lin(cx - 150, cy - 150, cx + 20, cy + 20, [[0, W1(.95)], [1, W1(0)]]), '#5E0E38', { mix: .85 });
  // the coffee, and the night in it
  const cf = H.circle(cx + 5, cy + 6, 146); H.fill(cf, H.lin(cx - 120, cy - 120, cx + 120, cy + 140, [[0, '#2A0826'], [.6, '#3A0F28'], [1, '#6E2A24']])); H.shade(cf, H.rad(cx - 30, cy - 30, 200, [[0, W1(0)], [.6, W1(.05)], [1, W1(.85)]]), '#C8683C', { mix: .85 }); H.line(cf, H.lin(cx - 100, cy - 100, cx + 110, cy + 110, [[0, 'rgba(232,140,80,.4)'], [1, 'rgba(255,196,130,.95)']]), 6);
  H.x.save(); H.x.clip(H.p(H.circle(cx + 5, cy + 6, 132))); H.move(cx - 126, cy - 124, 1, 0, () => stars(H, 34, 262, 262, '#FFF1DC', 4, 2.6)); H.x.restore();
  const mx = cx - 4, my = cy - 4; H.fill(H.circle(mx, my, 118), H.rad(mx, my, 118, [[0, 'rgba(255,226,170,.55)'], [1, 'rgba(255,200,140,0)']]), { clip: cf }); const cr = 'M20 -76A78 78 0 1 0 70 40A64 64 0 1 1 20 -76Z'; H.move(mx, my, 1, 0, () => { H.fill(cr, H.lin(-78, -70, 60, 70, [[0, '#FFFBE6'], [.6, '#FFE3A0'], [1, '#FFB84A']])); H.shade(cr, H.lin(-40, 0, 40, 84, [[0, W1(0)], [1, W1(.8)]]), '#E8803A', { mix: .85 }); });
  for (const [q, a1, a2] of [[122, 2.5, 3.5], [104, 5.5, 6.2], [134, .5, 1]]) { const p = new Path2D(); p.arc(cx + 5, cy + 6, q, a1, a2); H.line(p, '#FFD9B0', 2.6, { alpha: .5 }); }
  // the spoon
  H.move(cx + 116, cy + 236, 1, -24, () => { const d = 'M-150 -7C-120 -9 40 -7 84 -8C100 -28 150 -30 172 -8C188 6 172 28 148 28C116 30 100 16 84 7C40 7 -120 8 -150 7Q-160 0 -150 -7Z'; H.move(7, 13, 1, 0, () => H.fill(d, 'rgba(90,14,50,.6)', { blur: 7 })); H.fill(d, H.lin(0, -28, 0, 28, [[0, '#FFFFFA'], [.45, '#F2D2C4'], [1, '#A8566A']])); H.shade(H.oval(134, 0, 32, 19, 5), H.lin(100, -18, 168, 18, [[0, W1(.95)], [1, W1(0)]]), '#8E2A4E', { mix: .85 }); H.line('M-146 -4H76', '#FFFFFF', 2.6, { alpha: .9 }); });
};

// A week outside, and the night came two hours earlier.
LESSON['body-sleep-light'] = (H, w, h) => {
  H.fill(H.rect(0, 0, w, h), H.lin(0, 0, 0, 560, [[0, '#5A0F48'], [.4, '#C92C52'], [.75, '#FF8A5C'], [1, '#FFD98A']])); H.shade(H.rect(0, 0, w, h), H.lin(0, 0, 0, 330, [[0, W1(.8)], [1, W1(0)]]), '#33062F', { mix: .55 }); stars(H, 46, w, 210, '#FFE9D2', 21, 2.4);
  const sx = 474, sy = 400; H.fill(H.circle(sx, sy, 470), H.rad(sx, sy, 470, [[0, 'rgba(255,246,200,1)'], [.35, 'rgba(255,206,130,.6)'], [1, 'rgba(255,140,100,0)']])); const sun = H.circle(sx, sy, 112); H.fill(sun, H.lin(0, sy - 112, 0, sy + 112, [[0, '#FFFFF4'], [1, '#FFE08A']]));
  // the light, reaching out
  for (let i = 0; i < 20; i++) { const an = -Math.PI + (i + .5) / 20 * Math.PI, a0 = 146, b0 = 190 + (i % 2) * 34; H.line(`M${sx + a0 * Math.cos(an)} ${sy + a0 * Math.sin(an)}L${sx + b0 * Math.cos(an)} ${sy + b0 * Math.sin(an)}`, '#FFF3C4', 6, { alpha: .9 }); }
  // the Rockies
  const peak = (d, snow, a0, a1, lit, x0, x1) => { H.fill(d, H.lin(0, 330, 0, 640, [[0, a0], [1, a1]])); H.shade(d, H.lin(x0, 0, x1, 0, [[0, W1(.8)], [1, W1(0)]]), lit, { mix: .85 }); if (snow) { H.fill(snow, '#FFF1E0'); H.shade(snow, H.lin(0, 340, 0, 470, [[0, W1(0)], [1, W1(.6)]]), '#F08A8C', { mix: .85 }); } };
  peak('M-20 640L90 432L142 484L236 340L340 492L392 452L470 548L560 440L640 520L800 392V640Z', 'M236 340L198 398L218 392L232 416L250 394L268 410L278 402ZM560 440L532 474L548 470L560 484L574 468L590 470Z', '#D9527A', '#8E1D5A', '#FFC98A', 600, 100);
  peak('M-20 690L60 560L150 632L250 520L372 640L470 560L590 640L700 540L800 610V720H-20Z', null, '#8E1D5A', '#4A0F48', '#FF9A7A', 560, 160);
  // the pines
  const pine = (x, y, s0, c) => H.move(x, y, s0, 0, () => { H.fill('M-6 0H6V-22H-6Z', '#22041F'); for (const [y0, wd] of [[-14, 44], [-50, 36], [-84, 27], [-114, 18]]) H.fill(`M${-wd} ${y0}L0 ${y0 - 58}L${wd} ${y0}Z`, c); H.shade('M0 -14H44L36 -50L27 -84L0 -172Z', H.lin(0, 0, 40, 0, [[0, W1(0)], [1, W1(.8)]]), '#FF9A7A', { mix: .85 }); });
  for (const [x, y, q] of [[-6, 724, 1.2], [58, 716, .9], [104, 726, 1.1], [664, 722, 1], [716, 716, 1.3], [776, 726, 1.1]]) pine(x, y, q, '#3A0A3A');
  // the ground
  const land = 'M0 712C160 686 330 682 450 694S680 712 780 696V860H0Z'; H.fill(land, H.lin(0, 684, 0, h, [[0, '#7A1C4E'], [1, '#22041F']])); H.shade(land, H.rad(440, 690, 420, [[0, W1(.95)], [1, W1(0)]]), '#FFC98A', { mix: .85 });
  H.shade('M190 748H470L560 860H60Z', H.lin(0, 744, 0, 860, [[0, W1(.95)], [1, W1(0)]]), '#22041F', { mix: .8, blur: 4 });
  // the tent
  const tl = 'M318 528L142 762H352Z', tr = 'M318 528L352 762H512Z'; H.fill(tl, H.lin(142, 762, 318, 528, [[0, '#C2380F'], [1, '#FFB04A']])); H.shade(tl, H.lin(150, 0, 318, 0, [[0, W1(.85)], [1, W1(0)]]), '#8E1430', { mix: .85 }); H.fill(tr, H.lin(330, 0, 512, 0, [[0, '#FFE9A8'], [1, '#FFB04A']])); H.shade(tr, H.rad(500, 560, 260, [[0, W1(.95)], [1, W1(0)]]), '#FFFBE0', { mix: .85 }); H.shade(tr, H.lin(0, 660, 0, 762, [[0, W1(0)], [1, W1(.6)]]), '#D9660C', { mix: .85 });
  const flap = 'M318 540L258 762H346Z'; H.fill(flap, H.lin(0, 540, 0, 762, [[0, '#5E0E38'], [1, '#22041F']])); H.shade(flap, H.rad(306, 740, 90, [[0, W1(.95)], [1, W1(0)]]), '#FF8A4A', { mix: .85 }); H.fill('M318 540L346 762L326 700Z', '#FFD98A'); H.line('M318 528L142 762M318 528L512 762', '#FFF1C4', 4); H.line('M318 528L330 506M318 528L306 506', '#22041F', 5); H.line('M142 762L92 786M512 762L560 784', '#FFE9C0', 2.6, { alpha: .9 });
};

// The end of it is what gets cut.
LESSON['body-sleep-stages'] = (H, w, h) => {
  air(H, w, h, [[0, '#F0566A'], [.5, '#FF8A7A'], [1, '#C22A48']], [330, 330, 620, 'rgba(255,224,190,.95)', 'rgba(255,170,150,.5)'], '#7A1440', { top: .5, edge: .65 });
  // the night, a length of cloth: blue where it is deep, gold where the dreams are
  const T = 232, F = 604, wave = (y, k) => `M-20 ${y}C90 ${y - 26 * k} 170 ${y + 24 * k} 280 ${y}S470 ${y - 22 * k} 566 ${y + 4}`, cloth = `${wave(T, 1)}L574 ${T + 8}V${F + 6}L566 ${F + 4}C470 ${F - 20} 390 ${F + 24} 280 ${F}S90 ${F - 26} -20 ${F}Z`;
  H.move(18, 30, 1, 0, () => H.fill(cloth, 'rgba(90,10,50,.6)', { blur: 20 })); H.fill(cloth, H.lin(-20, 0, 574, 0, [[0, '#1A0438'], [.45, '#3A0A5A'], [.72, '#8E1D6A'], [.9, '#F0665A'], [1, '#FFC24A']]));
  H.x.save(); H.x.clip(H.p(cloth)); H.move(0, T, 1, 0, () => stars(H, 120, 470, F - T, '#FFF1DC', 33, 3)); H.x.restore();
  for (const [x, t] of [[96, .7], [214, .8], [352, .7], [470, .6]]) H.shade(`M${x} ${T - 20}C${x + 16} ${T + 110} ${x - 14} ${T + 250} ${x + 6} ${F + 20}`, H.lin(0, T, 0, F, [[0, W1(t)], [1, W1(t * .7)]]), '#0E0220', { line: 34, mix: .85, blur: 13, clip: cloth }); for (const x of [150, 286, 414, 528]) H.shade(`M${x} ${T - 20}C${x + 16} ${T + 110} ${x - 14} ${T + 250} ${x + 6} ${F + 20}`, H.lin(0, T, 0, F, [[0, W1(.55)], [1, W1(.3)]]), x > 400 ? '#FFF1B8' : '#A86AE0', { line: 15, mix: .85, blur: 8, clip: cloth });
  H.fill(H.circle(146, 356, 56), H.lin(100, 306, 200, 410, [[0, '#FFFBE6'], [1, '#FFD98A']]), { clip: cloth }); H.fill(H.circle(172, 340, 48), '#26064A', { clip: cloth }); H.x.save(); H.x.clip(H.p(H.circle(146, 356, 56))); H.x.restore();
  for (const y of [T + 14, F - 14]) { H.line(wave(y, y < 400 ? 1 : -1).replace(/^M/, 'M'), '#FFD98A', 2.6, { dash: [10, 8], alpha: .85, clip: cloth }); }
  // the piece that falls
  H.move(672, 452, 1, 11, () => { const d = 'M-62 -196C-30 -206 14 -186 56 -196V176C16 190 -26 168 -62 182Z'; H.move(18, 30, 1, 0, () => H.fill(d, 'rgba(90,10,50,.55)', { blur: 17 })); H.fill(d, H.lin(-62, 0, 56, 0, [[0, '#FFC24A'], [1, '#FFF1B8']])); H.shade(d, H.lin(-10, 0, 56, 0, [[0, W1(0)], [1, W1(.75)]]), '#F08A2A', { mix: .85 }); H.shade('M-16 -210C0 -80 -28 50 -10 190', H.lin(0, -200, 0, 190, [[0, W1(.7)], [1, W1(.5)]]), '#E0641E', { line: 22, mix: .85, blur: 9, clip: d }); for (const [x, y, q] of [[-24, -104, 10], [20, -20, 14], [-20, 70, 11], [26, 118, 8]]) H.move(x, y, q / 10, 0, () => H.fill('M0 -12C1.6 -3 3 -1.6 12 0C3 1.6 1.6 3 0 12C-1.6 3 -3 1.6 -12 0C-3 -1.6 -1.6 -3 0 -12Z', '#FFFFFA')); H.line('M-62 -182C-30 -192 14 -172 56 -182M-62 168C-26 154 16 176 56 162', '#C2500E', 2.6, { dash: [10, 8], alpha: .85, clip: d }); });
  // the scissors
  const blade = 'M0 0C-7 -70 -9 -190 4 -330C20 -240 26 -90 20 0Z', steel = (m) => { H.fill(blade, H.lin(-8, 0, 24, 0, [[0, '#FFFFFA'], [.5, '#F2DCD6'], [1, '#A86A7E']])); H.shade(blade, H.lin(8, 0, 24, 0, [[0, W1(0)], [1, W1(.95)]]), '#5E1A48', { mix: .85 }); H.line('M8 -10V-280', '#FFFFFF', 2.6, { alpha: .9 }); };
  const arm = (rot, side) => H.move(604, 548, .98, rot, () => { H.move(16, 22, 1, 0, () => { H.fill(blade, 'rgba(70,8,44,.5)', { blur: 9 }); }); steel(); const hnd = new Path2D(); hnd.ellipse(side * 44, 178, 56, 84, side * -.12, 0, TAU); hnd.ellipse(side * 44, 178, 32, 58, side * -.12, 0, TAU, true); const nk = `M-6 -10C-10 40 ${side * 6 - 8} 70 ${side * 20 - 8} 104L${side * 20 + 24} 104C${side * 8 + 24} 66 26 40 24 -10Z`; H.move(12, 18, 1, 0, () => { H.fill(hnd, 'rgba(70,8,44,.5)', { blur: 9 }); }); H.fill(nk, H.lin(-10, 0, 40, 0, [[0, '#7A1C48'], [1, '#33062F']])); H.fill(hnd, H.lin(side * 44 - 56, 94, side * 44 + 56, 262, [[0, '#A82A5A'], [.5, '#6A0F3A'], [1, '#2A0428']])); H.shade(hnd, H.rad(side * 44 - 40, 116, 110, [[0, W1(.9)], [1, W1(0)]]), '#FF9A8C', { mix: .85 }); });
  arm(16, -1); arm(-15, 1); H.fill(H.circle(606, 546, 15), H.lin(592, 532, 620, 560, [[0, '#FFF1B8'], [.5, '#F4BE4A'], [1, '#8A4506']])); H.line('M599 552L613 540', '#7A3A06', 3.4);
};

// ── What is drawn between the paragraphs: every figure is the lesson's ─────
// A ball with the light on one side.
function ball(H, x, y, r, [c0, c1, c2], [lx, ly] = [-.5, -.6]) { const b = H.circle(x, y, r); H.fill(b, H.rad(x + lx * r * .8, y + ly * r * .8, r * 2, [[0, c0], [.5, c1], [1, c2]])); H.shade(b, H.rad(x + lx * r * .8, y + ly * r * .8, r * 1.9, [[0, W1(0)], [.5, W1(.1)], [1, W1(.95)]]), c2, { mix: .85 }); }

// A thousand tests: 949 clear, 51 that say yes, one of them ill.
STOP['maths-read-numbers-baserate'] = { form: [342, 305], draw(H, w, h) {
  const B = H.rect(0, 0, w, h), foot = 224; H.fill(B, H.lin(0, 0, 0, foot, [[0, '#0A2380'], [1, '#0F3FC0']])); H.shade(B, H.rad(228, 108, 230, [[0, W1(0)], [1, W1(.85)]]), '#06154F', { mix: .6 });
  const r = rng(77), all = [...Array(1000).keys()]; for (let i = 999; i > 0; i--) { const j = Math.floor(r() * (i + 1)); [all[i], all[j]] = [all[j], all[i]]; } const yes = new Set(all.slice(0, 50)), at = i => [18 + (i % 40) * 7.846, 18 + Math.floor(i / 40) * 7.846]; const ill = 11 * 40 + 27; yes.delete(ill); for (let i = 50; yes.size < 50; i++) if (all[i] !== ill) yes.add(all[i]);
  if (yes.size !== 50) throw new Error(`${yes.size} wrong yeses, not the lesson's fifty`);
  const no = new Path2D(), lit = new Path2D(); for (let i = 0; i < 1000; i++) { if (i === ill) continue; const [x, y] = at(i); (yes.has(i) ? lit : no).addPath(H.circle(x, y, yes.has(i) ? 3.1 : 2.2)); }
  H.fill(no, H.lin(0, 0, w, 220, [[0, '#4C8BFF'], [1, '#2C62E8']])); H.fill(lit, 'rgba(234,248,255,.85)', { blur: 2.6 }); H.fill(lit, '#FFFFFF');
  const [gx, gy] = at(ill); H.fill(H.circle(gx, gy, 24), H.rad(gx, gy, 24, [[0, 'rgba(255,214,90,1)'], [.35, 'rgba(255,190,60,.55)'], [1, 'rgba(255,190,60,0)']])); H.fill(H.circle(gx, gy, 4.8), '#FFD54A'); H.fill(H.circle(gx - 1.2, gy - 1.4, 1.5), '#FFFBE0');
  // on their own
  const f = H.rect(0, foot, w, h - foot); H.move(0, -3, 1, 0, () => H.fill(f, 'rgba(4,14,60,.6)', { blur: 5 })); H.fill(f, H.lin(0, foot, 0, h, [[0, '#3F8CFF'], [1, '#1456E8']])); H.shade(f, H.rad(228, 250, 240, [[0, W1(0)], [1, W1(.8)]]), '#0A2FA8', { mix: .8 }); H.line(`M0 ${foot + .5}H${w}`, 'rgba(210,232,255,.9)', 1);
  for (let i = 0; i < 51; i++) { const x = 21.5 + (i % 17) * 18.69, y = 246 + Math.floor(i / 17) * 18.7, one = i === 17 + 11; H.fill(H.oval(x + 1.6, y + 3, 6, 5.6), 'rgba(6,24,100,.55)', { blur: 1.8 }); if (one) H.fill(H.circle(x, y, 22), H.rad(x, y, 22, [[0, 'rgba(255,220,110,.95)'], [.4, 'rgba(255,200,70,.45)'], [1, 'rgba(255,200,70,0)']])); ball(H, x, y, one ? 6.6 : 6, one ? ['#FFF6CF', '#FFD04A', '#E07A0F'] : ['#FFFFFF', '#F3F8FF', '#7FA8E8']); }
} };

// January, July: the near star seems to jump against the far ones.
STOP['space-how-we-know-ladder'] = { form: [342, 344], draw(H, w, h) {
  const B = H.rect(0, 0, w, h); H.fill(B, H.lin(0, 0, 0, h, [[0, '#0B0638'], [.34, '#1C1070'], [.7, '#4A2FD0'], [1, '#2A1880']])); H.fill(B, H.rad(171, 284, 230, [[0, 'rgba(255,190,110,.6)'], [.4, 'rgba(160,110,255,.4)'], [1, 'rgba(90,60,220,0)']])); H.shade(B, H.rad(171, 200, 290, [[0, W1(0)], [.5, W1(.06)], [1, W1(.85)]]), '#0B0638', { mix: .6 });
  H.move(0, 0, .5, 0, () => stars(H, 90, w * 2, 250, '#FFF6E0', 12, 3)); H.move(0, 120, .5, 0, () => stars(H, 26, w * 2, 160, '#CDBBFF', 5, 2));
  // the way round the Sun: what is behind it first
  const E = [51, 284], F = [291, 284], O = [171, 284], N = [192, 150]; const ring = (from, to, al) => { const p = new Path2D(); p.ellipse(O[0], O[1], 120, 33, 0, from, to); H.line(p, H.lin(51, 0, 291, 0, [[0, '#C9B6FF'], [.5, '#9A7CFF'], [1, '#C9B6FF']]), 1.6, { alpha: al, dash: [3.2, 4] }); }; ring(Math.PI, TAU, .75);
  H.fill(H.circle(O[0], O[1], 66), H.rad(O[0], O[1], 66, [[0, 'rgba(255,214,120,1)'], [.42, 'rgba(255,170,70,.65)'], [1, 'rgba(255,140,60,0)']])); ball(H, O[0], O[1], 27, ['#FFFBE0', '#FFC93A', '#F2700F'], [-.3, -.4]); ring(0, Math.PI, 1);
  // each line of sight, and where it lands
  for (const [from, to] of [[E, [290.9, 56]], [F, [122.6, 56]]]) { const dx = to[0] - from[0], dy = to[1] - from[1], l = Math.hypot(dx, dy), end = [to[0] - dx / l * 12, to[1] - dy / l * 12]; H.line(`M${from.join(' ')}L${N.join(' ')}`, 'rgba(255,246,224,.35)', 5, { blur: 2 }); H.line(`M${from.join(' ')}L${N.join(' ')}`, H.lin(...from, ...N, [[0, '#CDBBFF'], [1, '#FFF6E0']]), 1.9); H.line(`M${N.join(' ')}L${end.join(' ')}`, '#FFE3A0', 1.7, { dash: [5.4, 5], alpha: .95 }); H.fill(H.circle(...to, 19), H.rad(...to, 19, [[0, 'rgba(255,214,110,.5)'], [1, 'rgba(255,214,110,0)']])); H.line(H.circle(...to, 9.4), '#FFD466', 1.9, { dash: [3.4, 2.5] }); }
  // the near star
  H.fill(H.circle(...N, 46), H.rad(...N, 46, [[0, 'rgba(255,248,220,1)'], [.3, 'rgba(255,222,140,.6)'], [1, 'rgba(255,214,130,0)']])); for (const [len, wd, rot] of [[30, 2.6, 0], [30, 2.6, 90], [14, 1.8, 45], [14, 1.8, 135]]) H.move(...N, 1, rot, () => H.fill(`M0 ${-len}C${wd * .2} ${-wd * 1.6} ${wd * .5} ${-wd} ${wd} 0C${wd * .5} ${wd} ${wd * .2} ${wd * 1.6} 0 ${len}C${-wd * .2} ${wd * 1.6} ${-wd * .5} ${wd} ${-wd} 0C${-wd * .5} ${-wd} ${-wd * .2} ${-wd * 1.6} 0 ${-len}Z`, '#FFF9E4')); ball(H, ...N, 9.5, ['#FFFFFA', '#FFE9A0', '#F2A33A']);
  // the Earth, lit by its Sun
  for (const [[x, y], s] of [[E, 1], [F, -1]]) { const b = H.circle(x, y, 13.5); H.fill(H.circle(x, y, 26), H.rad(x, y, 26, [[0, 'rgba(120,190,255,.75)'], [1, 'rgba(110,150,255,0)']])); H.fill(b, H.lin(x - 13 * s, 0, x + 13 * s, 0, [[0, '#0F2A9A'], [1, '#6FD0FF']])); H.move(x, y, .5, 0, () => H.fill(s > 0 ? 'M-6 -24C4 -28 16 -22 20 -14C14 -10 12 -2 2 -4C-4 -8 -10 -16 -6 -24ZM4 6C14 2 24 6 24 12C18 20 10 24 6 22C2 16 0 10 4 6Z' : 'M-20 -14C-14 -24 0 -28 6 -22C6 -12 -2 -8 -8 -2C-14 -2 -22 -6 -20 -14ZM-22 8C-14 4 -4 8 -2 14C-6 22 -12 24 -16 20C-20 16 -24 12 -22 8Z', '#7FE0A8', { clip: H.circle(0, 0, 27) })); H.shade(b, H.lin(x + 4 * s, 0, x - 13 * s, 0, [[0, W1(0)], [1, W1(1)]]), '#080330', { mix: .8 }); }
} };

// A night, from eleven to seven, down and up.
STOP['body-sleep-stages'] = { form: [342, 240], draw(H, w, h) {
  const B = H.rect(0, 0, w, h); H.fill(B, H.lin(0, 0, 0, h, [[0, '#3A0A3E'], [.5, '#5A1040'], [.74, '#8E1D42'], [1, '#E23B52']])); H.shade(B, H.lin(0, 0, 0, 120, [[0, W1(.85)], [1, W1(0)]]), '#1E0424', { mix: .55 }); H.shade(B, H.rad(120, 250, 250, [[0, W1(.55)], [1, W1(0)]]), '#FF6A6A', { mix: .8 }); H.move(0, 0, .5, 0, () => stars(H, 46, w * 2, 60, '#FFE9D2', 8, 2.4));
  // the deep
  const deep = H.rect(0, 180, w, 60); H.fill(deep, H.lin(0, 180, 0, h, [[0, 'rgba(240,86,106,.55)'], [1, 'rgba(217,54,79,.9)']])); H.shade(deep, H.lin(0, 180, 0, 204, [[0, W1(.7)], [1, W1(0)]]), '#FFA08C', { mix: .85 });
  // the hours
  ['11', '12', '1', '2', '3', '4', '5', '6', '7'].forEach((t, i) => { const x = 30 + i * 35.25; H.line(`M${x} 40V233`, 'rgba(255,190,170,.17)', .9); text(H, t, x, 30, 12.6, '#FFD9C8', 600, 'Figtree', .92); });
  const night = 'M-6 48H30C39 48 30 212 55 212S70.9 61 79.9 61H84C92.3 61 84 201.4 107 201.4S121.6 61 129.9 61H138.7C146.7 61 138.7 151.6 161 151.6S175.3 61 183.3 61H196.3C203.7 61 196.3 127.4 216.8 127.4S230 61 237.4 61H254.4C261.1 61 254.4 110.8 272.9 110.8S284.8 61 291.4 61H312C321 61 317 48 326 48H348', dreams = ['M79.9 61H84', 'M129.9 61H138.7', 'M183.3 61H196.3', 'M237.4 61H254.4', 'M291.4 61H312'];
  H.move(2.4, 5, 1, 0, () => H.line(night, 'rgba(24,2,28,.65)', 7, { blur: 3.4 })); H.line(night, H.lin(0, 48, 0, 212, [[0, '#FFF6E6'], [.45, '#FFE0D0'], [.8, '#FFC2B4'], [1, '#FFF1E6']]), 6.4); H.shade(night, H.lin(0, 70, 0, 170, [[0, W1(0)], [.5, W1(.55)], [1, W1(0)]]), '#D9607A', { line: 6.4, mix: .85 }); H.move(-1.3, -1, 1, 0, () => H.line(night, 'rgba(255,255,255,.85)', 1));
  for (const d of dreams) { H.line(d, 'rgba(255,196,70,.95)', 15, { blur: 6 }); H.line(d, '#FFC73A', 7.4); H.move(0, -1.3, 1, 0, () => H.line(d, '#FFF3C4', 1.6)); }
} };
