{"id":"new-language","topic":"language","base":"language-alphabets-3","title":"The ox in the A","tag":"TURN IT","dur":7,"vh":336,
"q":"Which animal is hiding inside the letter A?","aria":"An ox's head carved in stone. Drag to turn it through the centuries: it becomes three strokes, lies on its side, then stands as the letter A.",
"say":"<b>Drag</b> to turn the stone through the centuries.","why":"<b>An ox.</b> Workers at turquoise mines in Sinai took hieroglyph pictures for the first sound of each word in their own language. An ox head, alp, wrote a.",
"keep":"A tool used by outsiders can be simpler than any expert would design.","src":"Goldwasser, Biblical Archaeology Review, 2010"}
/*---*/
  const EASE = u => { const S = [[0, 0], [.1, 0], [.3, .33], [.4, .36], [.58, .66], [.66, .68], [.86, 1], [1, 1]]; for (let i = 1; i < S.length; i++) if (u <= S[i][0]) return mix(S[i - 1][1], S[i][1], ss((u - S[i - 1][0]) / (S[i][0] - S[i - 1][0]))); return 1; };
  const INK = '#10100c', ST = '#f6e3bd', CX = 155, CY = 132, r2 = rnd(11), edge = [], pits = [], cracks = [];
  for (let i = 0; i < 64; i++) edge.push(r2()); for (let i = 0; i < 420; i++) pits.push([r2(), r2(), r2(), r2()]);
  const slab = o => { g.beginPath(); const q = 4.2; for (let i = 0; i <= 64; i++) { const a = i / 64 * Math.PI * 2, c = Math.cos(a), s = Math.sin(a), k = 1 / Math.pow(Math.pow(Math.abs(c), q) + Math.pow(Math.abs(s), q), 1 / q), j = 1 + (edge[i % 64] - .5) * .035; g[i ? 'lineTo' : 'moveTo'](CX + c * k * (134 + o) * j, CY + s * k * (124 + o) * j); } g.closePath(); };
  // the three strokes, as points: horn-and-cheek left, right, and the brow
  const lerpP = (a, b, u) => a.map((v, i) => [mix(v[0], b[i][0], u), mix(v[1], b[i][1], u)]);
  const OXL = [[-88, -66], [-96, -28], [-66, -20], [-44, -14], [-34, 8], [-26, 40], [-14, 82]], AL = [[-56, -86], [-49, -58], [-42, -30], [-35, -4], [-25, 32], [-14, 62], [0, 92]];
  const path = q => { g.beginPath(); g.moveTo(...q[0]); for (let i = 1; i < q.length - 1; i++) { const e = i === q.length - 2 ? q[i + 1] : [(q[i][0] + q[i + 1][0]) / 2, (q[i][1] + q[i + 1][1]) / 2]; g.quadraticCurveTo(q[i][0], q[i][1], e[0], e[1]); } };
  const carve = (f, w) => { g.save(); g.translate(1.6, 2.2); g.strokeStyle = 'rgba(255,255,255,.95)'; g.lineWidth = w; f(); g.stroke(); g.restore(); g.strokeStyle = INK; g.lineWidth = w; f(); g.stroke(); };
  function head(a) { // the drawn ox, fading into its three strokes
    if (a <= 0) return; g.save(); g.globalAlpha = a; g.fillStyle = INK;
    for (const s of [-1, 1]) { g.save(); g.scale(s, 1);
      g.beginPath(); g.moveTo(22, -36); g.bezierCurveTo(52, -34, 84, -40, 82, -92); g.bezierCurveTo(100, -58, 96, -14, 40, -14); g.lineTo(22, -14); g.fill();                         // horn
      g.beginPath(); g.moveTo(34, -10); g.bezierCurveTo(60, -16, 82, -8, 92, 8); g.bezierCurveTo(76, 20, 52, 16, 36, 6); g.fill(); g.fillStyle = ST; g.beginPath(); g.moveTo(46, -3); g.bezierCurveTo(60, -6, 74, -1, 82, 7); g.bezierCurveTo(70, 12, 56, 9, 46, 3); g.fill(); g.fillStyle = INK; // ear
      g.restore(); }
    g.beginPath(); g.moveTo(-38, -30); g.bezierCurveTo(-18, -44, 18, -44, 38, -30); g.bezierCurveTo(46, -8, 36, 22, 28, 46); g.bezierCurveTo(38, 66, 30, 94, 0, 96); g.bezierCurveTo(-30, 94, -38, 66, -28, 46); g.bezierCurveTo(-36, 22, -46, -8, -38, -30); g.fill();
    g.fillStyle = ST; for (const s of [-1, 1]) { g.save(); g.scale(s, 1); g.beginPath(); g.moveTo(17, -2); g.quadraticCurveTo(25, -12, 34, -4); g.quadraticCurveTo(26, 5, 17, -2); g.fill(); g.fillStyle = INK; g.beginPath(); g.arc(25.5, -3.6, 3.3, 0, 7); g.fill(); g.fillStyle = ST; g.beginPath(); g.ellipse(14, 73, 6.2, 4, -.5, 0, 7); g.fill(); g.restore(); }
    g.strokeStyle = ST; g.lineWidth = 2.6; g.beginPath(); g.moveTo(-14, 86); g.quadraticCurveTo(0, 91, 14, 86); g.moveTo(-24, 54); g.quadraticCurveTo(0, 46, 24, 54); g.stroke(); g.lineWidth = 2; for (const x of [-9, -3, 3, 9]) { g.beginPath(); g.moveTo(x, -33); g.quadraticCurveTo(x * 1.3, -20, x * .5, -10 + Math.abs(x)); g.stroke(); } // forelock
    g.restore();
  }
  function draw(p, t) {
    // the stone
    g.save(); g.translate(0, 5); g.fillStyle = '#0b7f80'; slab(1); g.fill(); g.restore(); g.fillStyle = '#c9a971'; g.save(); g.translate(0, 3); slab(0); g.fill(); g.restore();
    const sg = g.createLinearGradient(30, 0, 280, 270); sg.addColorStop(0, '#fff2d6'); sg.addColorStop(1, '#ecd1a0'); g.fillStyle = sg; slab(-1); g.fill(); g.save(); g.clip();
    for (const [a, b, c, d] of pits) { g.fillStyle = d > .5 ? 'rgba(150,108,50,.2)' : 'rgba(255,255,255,.55)'; g.beginPath(); g.ellipse(a * 310, b * 270, .5 + c * 1.6, .4 + c * .9, d * 6, 0, 7); g.fill(); }
    g.strokeStyle = 'rgba(150,108,50,.45)'; g.lineWidth = 1.1; g.beginPath(); g.moveTo(262, 4); g.lineTo(250, 26); g.lineTo(258, 42); g.lineTo(246, 62); g.moveTo(20, 226); g.lineTo(44, 214); g.lineTo(52, 224); g.stroke(); g.restore();
    // the shape
    const u = ss(part(p, .06, .3)), rot = (ss(part(p, .36, .66)) + ss(part(p, .68, .94))) * Math.PI / 2, fin = ss(part(p, .92, 1));
    g.save(); g.translate(CX, CY); g.rotate(rot); const pulse = 1 + Math.sin(p * Math.PI) * .03; g.scale(pulse, pulse);
    g.translate(0, mix(0, -3, u)); const sw = mix(9, 13, u);
    if (u > 0 && fin < 1) { g.save(); g.globalAlpha = cl(u * 1.6) * (1 - fin); const l = lerpP(OXL, AL, u), r = l.map(([x, y]) => [-x, y]); carve(() => path(l), sw); carve(() => path(r), sw); carve(() => { g.beginPath(); g.moveTo(-mix(40, 62, u), -22); g.lineTo(mix(40, 62, u), -22); }, sw); g.restore(); }
    head(1 - ss(part(p, .08, .26))); g.restore();
    if (fin > 0) { g.globalAlpha = fin; txt('A', CX + 1.6, CY + 80 + 2.2, '900 232px Fraunces', 'rgba(255,255,255,.95)', 'center'); txt('A', CX, CY + 80, '900 232px Fraunces', INK, 'center'); g.globalAlpha = 1; }
    // the road it took
    const X = [30, 113, 197, 280], N = [['Egypt', 'an ox'], ['Sinai', 'c. 1800 BC'], ['Phoenicia', 'c. 1000 BC'], ['Greece', 'c. 800 BC']], at = p < .33 ? p / .33 : p < .66 ? 1 + part(p, .36, .66) : 2 + part(p, .68, .94), px = mix(X[0], X[3], cl(at / 3));
    g.strokeStyle = 'rgba(16,16,12,.28)'; g.lineWidth = 4; g.beginPath(); g.moveTo(X[0], 284); g.lineTo(X[3], 284); g.stroke(); g.strokeStyle = INK; g.beginPath(); g.moveTo(X[0], 284); g.lineTo(px, 284); g.stroke();
    N.forEach(([a, b], i) => { const on = at >= i - .02; g.fillStyle = on ? INK : '#00dcdc'; g.strokeStyle = INK; g.lineWidth = 2; g.beginPath(); g.arc(X[i], 284, 5, 0, 7); g.fill(); g.stroke(); g.globalAlpha = on ? 1 : .55; txt(a, X[i], 307, '800 13.5px Figtree', INK, 'center'); txt(b, X[i], 322, '600 11.5px Figtree', INK, 'center'); g.globalAlpha = 1; });
    g.fillStyle = '#fff'; g.strokeStyle = INK; g.lineWidth = 3; g.beginPath(); g.arc(px, 284, 8, 0, 7); g.fill(); g.stroke();
  }
