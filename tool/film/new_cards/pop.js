{"id":"new-pop","topic":"pop_culture","base":"pop_culture-2","title":"The loudness war","tag":"TURN IT UP","dur":7,"vh":336,
"q":"Why did records get louder for thirty years?","aria":"A record turning, its song drawn as a ring of bars around it. Drag through the decades: the short, quiet bars grow until every bar is as loud as the loudest.",
"say":"<b>Drag</b> through the years and watch the song.","why":"<b>Louder sounds better in a first comparison,</b> so each release pushed the level up, flattening the quiet parts. Streaming ended it by playing every song at one loudness.",
"keep":"When everyone escalates to be heard, only a change in the referee ends the race.","src":"Vickers, Audio Engineering Society, 2010"}
/*---*/
  const EASE = u => ss(part(u, .06, .94)), CX = 155, CY = 152, R = 98, N = 168, r3 = rnd(5), amp = [], YE = '#ffe14d', DK = '#1a0410';
  for (let i = 0; i < N; i++) { const u = i / N, s = u < .12 ? .18 : u < .3 ? .42 : u < .42 ? .85 : u < .55 ? .3 : u < .68 ? .92 : u < .78 ? .2 : u < .92 ? 1 : .4; amp.push(cl(s * (.55 + r3() * .5) * (i % 4 === 0 ? 1.12 : .9), .06, 1)); }
  function draw(p, t) {
    const rot = t * 1.4 + p * 3;
    // the song, round the record
    for (let i = 0; i < N; i++) { const a = i / N * Math.PI * 2 - Math.PI / 2, beat = 1 + .08 * Math.sin(t * 9 + i * .5) * (1 - p), v = cl(mix(amp[i], 1, Math.pow(p, .8) * (1 - amp[i] * .0)) * beat, .05, 1), full = v > .97 && p > .5, r0 = R + 7, r1 = r0 + 40 * v; g.strokeStyle = full ? rgb([255, 255, 255], [255, 225, 77], part(p, .55, .95)) : '#fff'; g.lineWidth = 2.5; g.beginPath(); g.moveTo(CX + Math.cos(a) * r0, CY + Math.sin(a) * r0); g.lineTo(CX + Math.cos(a) * r1, CY + Math.sin(a) * r1); g.stroke(); }
    // the record
    g.fillStyle = 'rgba(120,0,50,.35)'; g.beginPath(); g.arc(CX, CY + 4, R + 1, 0, 7); g.fill(); g.fillStyle = DK; g.beginPath(); g.arc(CX, CY, R, 0, 7); g.fill();
    for (let r = 40; r < R - 3; r += 1.55) { const gap = Math.abs(r - 58) < .8 || Math.abs(r - 78) < .8; g.strokeStyle = gap ? 'rgba(0,0,0,.95)' : `rgba(255,255,255,${.05 + .05 * Math.sin(r * 2.3)})`; g.lineWidth = gap ? 2 : .6; g.beginPath(); g.arc(CX, CY, r, 0, 7); g.stroke(); }
    const cg = g.createConicGradient(-.5, CX, CY), S = (o, a) => cg.addColorStop(o, `rgba(255,214,232,${a})`); S(0, 0); S(.07, .34); S(.1, .5); S(.14, .16); S(.2, 0); S(.5, 0); S(.57, .3); S(.6, .46); S(.64, .14); S(.7, 0); S(1, 0); g.fillStyle = cg; g.beginPath(); g.arc(CX, CY, R - 2, 0, Math.PI * 2); g.arc(CX, CY, 38, 0, Math.PI * 2, true); g.fill();
    g.strokeStyle = 'rgba(255,255,255,.35)'; g.lineWidth = 1; g.beginPath(); g.arc(CX, CY, R - .8, 0, 7); g.stroke();
    // its label
    g.save(); g.translate(CX, CY); g.rotate(rot); g.fillStyle = '#fff'; g.beginPath(); g.arc(0, 0, 37, 0, 7); g.fill(); g.fillStyle = '#ff3d82'; g.beginPath(); g.arc(0, 0, 37, -.55, .55); g.arc(0, 0, 30, .55, -.55, true); g.fill(); g.beginPath(); g.arc(0, 0, 37, Math.PI - .55, Math.PI + .55); g.arc(0, 0, 30, Math.PI + .55, Math.PI - .55, true); g.fill(); g.restore();
    const y = p < .02 ? '1980' : String(Math.round(1980 + 30 * p)); txt(y, CX, CY - 5.5, '900 20px Fraunces', DK, 'center'); g.fillStyle = DK; g.beginPath(); g.arc(CX, CY + 5, 3, 0, 7); g.fill();
    // the arm
    const tr = mix(90, 46, p), ta = .62, tx = CX + Math.cos(ta) * tr, ty = CY + Math.sin(ta) * tr, bx = 288, by = 36; g.strokeStyle = 'rgba(26,4,16,.35)'; g.lineWidth = 6; g.beginPath(); g.moveTo(bx + 2, by + 6); g.quadraticCurveTo(bx - 6, 150, tx + 3, ty + 5); g.stroke(); g.strokeStyle = '#fff'; g.lineWidth = 5; g.beginPath(); g.moveTo(bx, by); g.quadraticCurveTo(bx - 8, 148, tx, ty); g.stroke(); g.strokeStyle = '#ffc3d8'; g.lineWidth = 1.4; g.beginPath(); g.moveTo(bx - 1, by); g.quadraticCurveTo(bx - 9, 147, tx - 1, ty - 1); g.stroke();
    const an = Math.atan2(ty - 148, tx - (bx - 8)); g.save(); g.translate(tx, ty); g.rotate(an); g.fillStyle = YE; g.strokeStyle = DK; g.lineWidth = 1.4; g.beginPath(); g.roundRect(-20, -6.5, 25, 13, 3); g.fill(); g.stroke(); g.restore(); g.fillStyle = '#fff'; g.beginPath(); g.arc(bx, by, 15, 0, 7); g.fill(); g.fillStyle = DK; g.beginPath(); g.arc(bx, by, 6, 0, 7); g.fill();
    // what was lost
    txt('Room between quiet and loud', 0, 318 - 6, '700 13px Figtree', '#fff'); g.fillStyle = 'rgba(255,255,255,.25)'; g.beginPath(); g.roundRect(0, 320, 310, 13, 6.5); g.fill(); g.fillStyle = YE; g.beginPath(); g.roundRect(0, 320, mix(310, 14, p), 13, 6.5); g.fill();
  }
