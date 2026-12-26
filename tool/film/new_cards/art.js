{"id":"new-art","topic":"art","base":"art-florence-5","title":"The hoist that reversed","tag":"RAISE THE DOME","dur":8,
"q":"How do you raise Florence's dome when oxen only walk forward?","aria":"Florence's dome in section, built course by course while a pair of oxen walk in a ring and drive a hoist. Drag to walk them.",
"say":"<b>Drag</b> to walk the oxen and raise the dome.","why":"<b>The hoist could reverse.</b> Brunelleschi’s gearing could be shifted to wind the rope the other way, so oxen walking the same circle raised or lowered a load.",
"keep":"Before speeding up the work, look at the time lost between jobs.","src":"Ross King, Brunelleschi’s Dome (Chatto &amp; Windus, 2000)"}
/*---*/
  const EASE = u => u < .1 ? u * u * 5 : u > .92 ? 1 - (1 - u) * (1 - u) / .08 * .5 * 1.0 - 0 : mix(.05, .96, (u - .1) / .82);
  const DK = '#7d0054', MD = '#c10082', PK = '#ffa9dc', CR = '#ffe9f4', BY = 212, GY = 326, R0 = 158, N = 15, CYC = 7.5, AM = '#ffd86b';
  const L = [214, BY], RR = [96, BY], A0 = Math.PI, A1 = Math.acos(-59 / R0);
  const ox = (x, y, k, sx, step, far) => {
    g.save(); g.translate(x, y); g.scale(k * sx, k); g.fillStyle = far ? PK : '#fff'; g.strokeStyle = g.fillStyle;
    [[-.78, 1], [-.58, -1], [.26, -1], [.44, 1]].forEach(([lx, ph]) => { const a = Math.sin(step) * .42 * ph, b = a + Math.max(0, Math.cos(step) * ph) * -.5; g.lineWidth = .15; g.beginPath(); g.moveTo(lx, -.5); const kx = lx + Math.sin(a) * .26, ky = -.5 + Math.cos(a) * .26; g.lineTo(kx, ky); g.lineTo(kx + Math.sin(b) * .24, ky + Math.cos(b) * .24); g.stroke(); });
    g.beginPath(); g.moveTo(-1, -.62); g.bezierCurveTo(-1.02, -.92, -.75, -1, -.45, -.97); g.bezierCurveTo(-.1, -.94, .1, -1, .28, -1.1); g.bezierCurveTo(.45, -1.17, .6, -1.08, .66, -.95); g.lineTo(.94, -.7); g.bezierCurveTo(1.06, -.6, 1.06, -.46, .97, -.44); g.bezierCurveTo(.88, -.42, .8, -.46, .7, -.54); g.bezierCurveTo(.62, -.44, .56, -.38, .48, -.35); g.bezierCurveTo(.2, -.28, -.4, -.3, -.7, -.38); g.bezierCurveTo(-.88, -.42, -.99, -.48, -1, -.62); g.fill();
    g.lineWidth = .085; g.beginPath(); g.moveTo(.68, -.92); g.quadraticCurveTo(.72, -1.18, .94, -1.2); g.stroke(); g.lineWidth = .06; g.beginPath(); g.moveTo(-.98, -.8); g.quadraticCurveTo(-1.14, -.6, -1.06, -.36); g.stroke();
    g.fillStyle = DK; g.beginPath(); g.arc(.8, -.72, .04, 0, 7); g.fill(); g.restore();
  };
  const wedge = (c, r0, r1, a, b, m) => { const f = v => m ? Math.PI - v : v; g.beginPath(); g.arc(c[0], c[1], r1, -f(a), -f(b), !!m); g.arc(c[0], c[1], r0, -f(b), -f(a), !m); g.closePath(); };
  const man = (x, y, a, c = '#fff') => { g.strokeStyle = g.fillStyle = c; g.lineWidth = 2.6; g.beginPath(); g.moveTo(x, y - 8); g.lineTo(x, y - 4); g.stroke(); g.lineWidth = 1.5; g.beginPath(); g.moveTo(x - 1.6, y); g.lineTo(x, y - 4.5); g.lineTo(x + 1.6, y); g.moveTo(x, y - 8.2); g.lineTo(x + Math.cos(a) * 4.6, y - 8.2 - Math.sin(a) * 4.6); g.stroke(); g.beginPath(); g.arc(x, y - 11.4, 1.75, 0, 7); g.fill(); };
  function draw(p, t) {
    const built = p * N, a = mix(A0, A1, cl(p)), topY = BY - Math.sin(Math.PI - a) * R0, inL = L[0] + Math.cos(a) * R0;
    // the finished shape, waiting
    g.strokeStyle = 'rgba(255,255,255,.55)'; g.lineWidth = 1; g.setLineDash([2, 4]);
    for (const [c, m] of [[L, 0], [RR, 1]]) { g.beginPath(); m ? g.arc(c[0], c[1], R0 + 20, 0, -(Math.PI - Math.acos(-59 / (R0 + 20))), true) : g.arc(c[0], c[1], R0 + 20, -A0, -Math.acos(-59 / (R0 + 20)), false); g.stroke(); }
    g.setLineDash([]);
    // the air inside
    const gr = g.createLinearGradient(0, 60, 0, GY); gr.addColorStop(0, '#a3006e'); gr.addColorStop(1, '#d10090'); g.fillStyle = gr;
    g.beginPath(); g.moveTo(56, GY); g.lineTo(56, BY); g.arc(L[0], L[1], R0, -A0, -a, false); g.lineTo(310 - inL, topY); g.arc(RR[0], RR[1], R0, -(Math.PI - a), 0, false); g.lineTo(254, GY); g.closePath(); g.fill();
    // ribs of the far side, and the round windows of the drum
    g.save(); g.clip(); g.strokeStyle = 'rgba(255,255,255,.2)'; g.lineWidth = 1.4;
    for (const x of [84, 118, 155, 192, 226]) { g.beginPath(); g.moveTo(x, BY); g.quadraticCurveTo(mix(x, 155, .06) , 118, mix(x, 155, .86), 62); g.stroke(); }
    g.restore();
    for (const x of [88, 222]) { g.fillStyle = DK; g.beginPath(); g.arc(x, 238, 13, 0, 7); g.fill(); g.strokeStyle = '#fff'; g.lineWidth = 2; g.stroke(); g.lineWidth = 1; g.beginPath(); g.arc(x, 238, 8.5, 0, 7); g.stroke(); g.globalAlpha = .85; g.fillStyle = AM; g.fill(); g.globalAlpha = 1; }
    g.strokeStyle = 'rgba(255,255,255,.5)'; g.lineWidth = 1.2; g.beginPath(); g.moveTo(56, 217); g.lineTo(254, 217); g.stroke();
    // the drum's walls, cut through
    for (const x of [34, 254]) { g.fillStyle = CR; g.fillRect(x, BY, 22, GY - BY); g.strokeStyle = MD; g.lineWidth = .9; for (let y = BY + 9.5, i = 0; y < GY; y += 9.5, i++) { g.beginPath(); g.moveTo(x, y); g.lineTo(x + 22, y); g.moveTo(x + (i % 2 ? 7 : 15), y); g.lineTo(x + (i % 2 ? 7 : 15), y - 9.5); g.stroke(); } }
    g.fillStyle = '#fff'; for (const x of [28, 248]) g.fillRect(x, BY - 4, 34, 6);
    // the two shells, stone by stone
    for (let k = 0; k < N; k++) { const u = cl(built - k); if (u <= 0) break; const b0 = mix(A0, A1, k / N), b1 = mix(A0, A1, (k + 1) / N) , e = 1 - Math.pow(1 - u, 3);
      for (const [c, m] of [[L, 0], [RR, 1]]) { g.save(); g.globalAlpha = cl(u * 2); g.translate(0, -16 * (1 - e)); g.fillStyle = PK; wedge(c, R0, R0 + 8, b0, b1 + .004, m); g.fill(); g.fillStyle = k % 2 ? '#fff' : CR; wedge(c, R0 + 11, R0 + 20, b0, b1 + .004, m); g.fill(); g.strokeStyle = MD; g.lineWidth = .8; const f = v => m ? Math.PI - v : v; g.beginPath(); g.moveTo(c[0] + Math.cos(f(b1)) * R0, c[1] - Math.sin(f(b1)) * R0); g.lineTo(c[0] + Math.cos(f(b1)) * (R0 + 20), c[1] - Math.sin(f(b1)) * (R0 + 20)); g.stroke(); g.restore(); } }
    // the floor the masons work from
    const cy = p * CYC, f = cy % 1, lift = f < .62, plat = topY + 5, end = part(p, .93, 1);
    g.globalAlpha = 1 - end; g.strokeStyle = CR; g.lineWidth = 1.4; for (const s of [-1, 1]) { const x = 155 + s * (155 - inL - 2); g.beginPath(); g.moveTo(x - s * 26, plat); g.lineTo(x, plat + 20); g.stroke(); }
    g.fillStyle = '#fff'; g.fillRect(inL + 1, plat - 1.5, 308 - inL * 2, 3);
    const hw = 155 - inL; if (hw > 26) { man(inL + 12, plat - 1.5, 1.2 + Math.sin(t * 5) * .5); man(298 - inL, plat - 1.5, 2 + Math.sin(t * 5 + 2) * .5); if (hw > 60) man(inL + 34, plat - 1.5, -.6 + Math.sin(t * 4) * .3, PK); }
    // the hoist's rope, over two pulleys, and what hangs on it
    const pu = plat - 20, rx = 178, fx = 206, foot = 296, uy = lift ? mix(foot, plat + 14, ss(f / .62)) : mix(plat + 14, foot, ss((f - .62) / .38));
    if (hw > 54) { g.strokeStyle = '#fff'; g.lineWidth = 2; g.beginPath(); g.moveTo(rx - 9, plat); g.lineTo(rx, pu); g.lineTo(fx + 3, pu); g.moveTo(rx + 9, plat); g.lineTo(rx, pu); g.stroke(); }
    const q = hw > 54 ? pu : plat; g.lineWidth = 1.3; g.strokeStyle = '#fff'; g.beginPath(); g.moveTo(rx, 256); g.lineTo(rx, q); g.lineTo(fx, q); g.lineTo(fx, uy); g.stroke();
    g.fillStyle = MD; for (const x of [rx, fx]) { g.beginPath(); g.arc(x, q, 3.4, 0, 7); g.fill(); g.stroke(); }
    if (lift) { g.beginPath(); g.moveTo(fx, uy); g.lineTo(fx - 7, uy + 7); g.moveTo(fx, uy); g.lineTo(fx + 7, uy + 7); g.stroke(); g.fillStyle = AM; g.fillRect(fx - 9, uy + 7, 18, 11); g.fillStyle = 'rgba(125,0,84,.28)'; g.fillRect(fx - 9, uy + 14, 18, 4); }
    else { g.lineWidth = 1.8; g.beginPath(); g.moveTo(fx, uy); g.arc(fx - 2.6, uy + 5, 2.8, 0, 3.6); g.stroke(); }
    g.globalAlpha = 1;
    // the machine
    const cx = 124, ry = 309, th = Math.PI * .75 - p * Math.PI * 2 * 5.5, sh = lift ? 0 : -9, near = Math.sin(th) > 0;
    g.fillStyle = 'rgba(125,0,84,.55)'; g.beginPath(); g.ellipse(cx, ry, 66, 12.5, 0, 0, 7); g.fill(); g.strokeStyle = '#fff'; g.lineWidth = 1; g.setLineDash([1.5, 4]); g.beginPath(); g.ellipse(cx, ry, 58, 10, 0, 0, 7); g.stroke(); g.setLineDash([]);
    const team = () => { const s = Math.sin(th), c = Math.cos(th), face = near ? 1 : -1, sq = Math.max(.36, Math.abs(s)), st = p * 130; g.strokeStyle = '#fff'; g.lineWidth = 3; g.beginPath(); g.moveTo(cx, ry - 19); g.lineTo(cx + 58 * c, ry + 10 * s - 21); g.stroke(); const it = [[.62, true], [1, false]]; (near ? it : it.reverse()).forEach(([r, far]) => ox(cx + 58 * r * c - face * 6 * sq, ry + 10 * r * s + 2, 21 + 2.5 * s, face * sq, st + r * 2, far)); };
    if (!near) team();
    g.fillStyle = '#fff'; g.fillRect(cx - 3.2, 240 + sh, 6.4, ry - 240 - sh);
    [[243, 1, lift], [270, -1, !lift]].forEach(([y, d, on]) => { y += sh; g.fillStyle = on ? '#fff' : MD; g.strokeStyle = '#fff'; g.lineWidth = 1.5; for (let i = 0; i < 18; i++) { const v = p * 30 + i * Math.PI / 9; if (Math.sin(v) < -.1) continue; g.lineWidth = 2.2; g.beginPath(); g.moveTo(cx + 25 * Math.cos(v), y + 6 * Math.sin(v)); g.lineTo(cx + 25 * Math.cos(v), y + 6 * Math.sin(v) + d * 5); g.stroke(); } g.lineWidth = 1.5; g.beginPath(); g.ellipse(cx, y, 25, 6, 0, 0, 7); g.fill(); g.stroke(); });
    g.fillStyle = '#fff'; g.fillRect(148, 254, 18, 3.4); g.fillStyle = MD; g.lineWidth = 1.5; g.strokeStyle = '#fff'; g.beginPath(); g.roundRect(145, 248.5, 7, 14, 2); g.fill(); g.stroke(); g.beginPath(); g.roundRect(164, 244, 28, 23, 4); g.fill(); g.stroke();
    const dr = (lift ? 1 : -1) * p * 40; for (let i = 0; i < 6; i++) { const x = 167 + (((dr + i / 6) % 1 + 1) % 1) * 21; g.lineWidth = 1.5; g.beginPath(); g.moveTo(x - 2, 265); g.lineTo(x + 2, 246); g.stroke(); }
    if (near) team();
    g.strokeStyle = '#fff'; g.lineWidth = 2; g.beginPath(); g.moveTo(8, GY); g.lineTo(302, GY); g.stroke();
    if (built > N - 1) { g.globalAlpha = cl(built - N + 1); g.fillStyle = '#fff'; g.beginPath(); g.moveTo(142, 46); g.lineTo(168, 46); g.lineTo(161, 68); g.lineTo(149, 68); g.fill(); g.globalAlpha = 1; }
    // the lantern on top, when the dome closes
    if (end > 0) { const e = 1 - Math.pow(1 - end, 3); g.save(); g.globalAlpha = end; g.translate(0, -18 * (1 - e)); g.fillStyle = '#fff'; g.fillRect(140, 40, 30, 5); g.fillRect(145, 22, 20, 18); g.fillStyle = MD; for (const x of [148, 153.5, 159]) { g.beginPath(); g.roundRect(x, 26, 3, 12, 1.5); g.fill(); } g.fillStyle = '#fff'; g.beginPath(); g.moveTo(142, 22); g.lineTo(168, 22); g.lineTo(155, 6); g.fill(); g.fillStyle = AM; g.beginPath(); g.arc(155, 5, 3.6, 0, 7); g.fill(); g.restore(); }
  }
