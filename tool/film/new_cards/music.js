{"id":"new-music","topic":"music","base":"music-piano-1","title":"The stretched octave","tag":"TUNE IT","dur":7.5,"vh":336,
"q":"Why is a well-tuned piano deliberately out of tune?","aria":"The eighty-eight strings of a piano over its keyboard, a bead on each. Drag along the keys to tune them: the beads leave the straight textbook line and settle on a curve.",
"say":"<b>Drag</b> along the keys to tune every string.","why":"<b>Its strings are stiff,</b> so their overtones run slightly sharp, and tuners widen each octave to match. The stretch adds up to tens of cents at the top.",
"keep":"When the parts are imperfect, tune them to each other, not to the ideal.","src":"Railsback, J. Acoust. Soc. Am., 1938"}
/*---*/
  const EASE = u => u, AM = '#ffd35c', DK = '#2a0a3d', KY = 268, KH = 66, SB = 256;
  const ST = [[1, -32], [8, -20], [16, -10], [25, -4], [36, -1], [49, 0], [56, 1.5], [61, 3.5], [67, 7], [73, 12], [79, 19], [84, 27], [88, 34]];
  const cents = k => { for (let i = 1; i < ST.length; i++) if (k <= ST[i][0]) { const [a, b] = ST[i - 1], [c, d] = ST[i]; return mix(b, d, (k - a) / (c - a)); } return 34; };
  const W = 310 / 52, blk = k => [1, 4, 6, 9, 11].includes(k % 12), keys = []; let w = 0; for (let k = 0; k < 88; k++) { const b = blk(k); keys.push({b, x: b ? w * W : w * W + W / 2}); if (!b) w++; }
  const SX = k => 7 + (k / 87) * 296, top = k => { const u = k / 87; return 16 + 92 * ss(part(u, .12, 1)) - 10 * Math.sin(u * Math.PI); }, LINE = 176;
  function draw(p, t) {
    const at = p * 96 - 4, hit = Math.max(0, Math.floor(at / 4) * 4), vib = k => { const d = at - k; let v = d > 0 ? Math.exp(-d * .1) * (k % 4 === 0 || k % 4 === 3 ? 1 : .35) : 0; const o = at - (k - 12); if (o > 0) v = Math.max(v, .5 * Math.exp(-o * .14)); return p <= 0 || p >= 1 && 0 ? 0 : v; };
    // the case, and the iron frame the strings pull on
    const cg = g.createLinearGradient(0, 0, 0, SB); cg.addColorStop(0, 'rgba(42,10,61,.12)'); cg.addColorStop(1, 'rgba(42,10,61,.62)'); g.fillStyle = cg;
    g.beginPath(); g.moveTo(0, SB + 6); g.lineTo(0, 12); for (let k = 0; k < 88; k += 3) g.lineTo(SX(k), top(k) - 7); g.lineTo(310, top(87) - 7); g.lineTo(310, SB + 6); g.closePath(); g.fill();
    // the strings
    for (let k = 0; k < 88; k++) { const x = SX(k), y0 = top(k), v = vib(k) * mix(5.6, 2.6, k / 87), lw = mix(2, .7, Math.pow(k / 87, .6)), wound = k < 26; g.strokeStyle = wound ? '#ffbf6b' : '#fff';
      if (v > .25) { g.globalAlpha = .3; g.fillStyle = wound ? '#ffbf6b' : '#fff'; g.beginPath(); g.moveTo(x, y0); g.quadraticCurveTo(x - v * 2, (y0 + SB) / 2, x, SB); g.quadraticCurveTo(x + v * 2, (y0 + SB) / 2, x, y0); g.fill(); g.globalAlpha = 1; }
      g.globalAlpha = v > .25 ? 1 : wound ? .85 : .62; g.lineWidth = lw; const o = v * Math.sin(t * 70 + k); g.beginPath(); g.moveTo(x, y0); g.quadraticCurveTo(x + o * 2, (y0 + SB) / 2, x, SB); g.stroke(); g.globalAlpha = 1; }
    g.strokeStyle = AM; g.lineWidth = 6; g.beginPath(); for (let k = 0; k < 88; k++) g[k ? 'lineTo' : 'moveTo'](SX(k), top(k) - 4); g.stroke(); g.strokeStyle = 'rgba(255,255,255,.65)'; g.lineWidth = 1.2; g.beginPath(); for (let k = 0; k < 88; k++) g[k ? 'lineTo' : 'moveTo'](SX(k), top(k) - 5.6); g.stroke();
    g.fillStyle = DK; for (let k = 0; k < 88; k += 1) { g.beginPath(); g.arc(SX(k), top(k) - 3.6, .95, 0, 7); g.fill(); }
    // the textbook's straight line, and a bead on every string
    g.strokeStyle = 'rgba(255,255,255,.9)'; g.lineWidth = 1.3; g.setLineDash([4, 4]); g.beginPath(); g.moveTo(2, LINE); g.lineTo(308, LINE); g.stroke(); g.setLineDash([]);
    const bead = k => { const u = cl((at - k) / 7), e = u <= 0 ? 0 : 1 - Math.pow(1 - u, 3) * Math.cos(u * 7); return LINE - cents(k + 1) * 1.75 * e; };
    const lit = Math.min(87, Math.floor(at)); if (lit > 1) { g.strokeStyle = 'rgba(255,211,92,.3)'; g.lineWidth = 11; g.beginPath(); for (let k = 0; k <= lit; k++) g[k ? 'lineTo' : 'moveTo'](SX(k), bead(k)); g.stroke(); }
    for (let k = 0; k < 88; k++) { const on = at > k; g.fillStyle = on ? AM : '#fff'; g.beginPath(); g.arc(SX(k), bead(k), on ? 2.5 : 1.7, 0, 7); g.fill(); if (on) { g.strokeStyle = DK; g.lineWidth = .5; g.stroke(); } }
    g.strokeStyle = DK; const lab = (s, x, y, al, a) => { if (a <= 0) return; g.globalAlpha = a; g.font = '800 13px Figtree'; g.textAlign = al; const q = g.measureText(s).width + 16, l = al === 'right' ? x - q : x; g.fillStyle = DK; g.beginPath(); g.roundRect(l, y - 14, q, 21, 10.5); g.fill(); txt(s, l + q / 2, y + 1, '800 13px Figtree', '#fff', 'center'); g.globalAlpha = 1; };
    lab('the textbook', 100, LINE + 22, 'left', 1 - part(p, .2, .3)); lab('lower', 26, LINE + 68, 'left', part(p, .3, .4)); lab('higher', 270, LINE - 50, 'right', part(p, .92, 1));
    // the felt, and the keyboard
    g.fillStyle = '#8d0f4b'; g.fillRect(0, KY - 7, 310, 5); g.fillStyle = DK; g.fillRect(0, KY - 2, 310, 2);
    const down = k => { const d = at - k; return p > 0 && ((d >= 0 && d < 4) || (d - 12 >= 0 && d - 12 < 4 && 0)) && (k === hit || k === Math.max(0, hit - 12)) || p > 0 && p < 1 && k === hit - 12 ? 1 : 0; };
    keys.forEach((q, k) => { if (q.b) return; const d = down(k); const kg = g.createLinearGradient(0, KY, 0, KY + KH); kg.addColorStop(0, d ? '#ffc23d' : '#e9e1ef'); kg.addColorStop(.14, d ? AM : '#fff'); kg.addColorStop(1, d ? '#ffe9a8' : '#fff'); g.fillStyle = kg; g.beginPath(); g.roundRect(q.x - W / 2 + .35, KY, W - .7, KH + d * 1.6, [0, 0, 1.6, 1.6]); g.fill(); });
    keys.forEach((q, k) => { if (!q.b) return; const d = down(k); g.fillStyle = DK; g.beginPath(); g.roundRect(q.x - 1.95, KY, 3.9, KH * .62 + d, [0, 0, 1, 1]); g.fill(); g.fillStyle = d ? AM : '#6b3b8c'; g.beginPath(); g.roundRect(q.x - 1.1, KY + 1, 2.2, KH * .54 + d, .8); g.fill(); });
  }
