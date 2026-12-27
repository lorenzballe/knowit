{"id":"new-huh","topic":"language","base":"language-1","title":"The word every language shares","tag":"LISTEN IN","dur":7,"vh":336,
"q":"Is there a word every language shares?","aria":"Six speech bubbles, one a language: huh, eh, hein, he, ha. Drag to bring them together: they become one word.",
"say":"<b>Drag</b> to bring the languages together.","why":"<b>Possibly one: “Huh?”</b> Every language studied has its own, and they all sound alike, because every conversation needs a way to say: I missed that.",
"keep":"A word can be alike everywhere because every conversation needs it.","src":"Dingemanse, Torreira & Enfield, PLOS ONE, 2013"}
/*---*/
  const EASE = u => u < .55 ? .6 * u / .55 : u < .62 ? .6 : u < .9 ? .6 + .4 * ss((u - .62) / .28) : 1;
  const INK = '#10100c', back = u => { const v = u - 1; return 1 + 2.4 * v * v * v + 1.4 * v * v; };
  // word, language, centre, half-width, half-height, tail side, dark
  const B = [['Huh?', 'English', 82, 56, 72, 44, -1, 1], ['¿Eh?', 'Spanish', 236, 62, 62, 40, 1, 0], ['Hein?', 'French', 74, 164, 68, 42, -1, 0], ['Hè?', 'Dutch', 226, 168, 58, 42, 1, 1], ['Eh?', 'Italian', 86, 272, 58, 40, -1, 1], ['Ha?', 'Icelandic', 232, 276, 66, 42, 1, 0]];
  const bubble = (x, y, w, h, s, c) => { const r = Math.min(w, h) * .92; g.fillStyle = c; g.beginPath(); g.roundRect(x - w, y - h, 2 * w, 2 * h, r); g.fill(); g.beginPath(); g.moveTo(x + s * w * .28, y + h - 6); g.quadraticCurveTo(x + s * w * .5, y + h + h * .22, x + s * w * .86, y + h + h * .4); g.quadraticCurveTo(x + s * w * .72, y + h * .9, x + s * w * .72, y + h * .5); g.closePath(); g.fill(); };
  function draw(p, t) {
    const m = part(p, .62, .94), pull = ss(m);
    B.forEach(([w, l, x, y, bw, bh, s, dark], i) => {
      const a = part(p, i * .085, i * .085 + .13); if (a <= 0 && p < .01 && i) return;
      const k = i || p > .001 ? back(Math.max(a, i ? 0 : .7)) : .92, X = mix(x, 155, pull), Y = mix(y, 160, pull) + Math.sin(t * 1.6 + i * 1.9) * 2.2 * (1 - pull);
      g.save(); g.globalAlpha = 1 - part(m, .72, .96); g.translate(X, Y); g.scale(k * mix(1, .8, pull), k * mix(1, .8, pull));
      bubble(0, 0, bw, bh, s, dark ? INK : '#fff');
      txt(w, 0, 6, '900 37px Fraunces', dark ? '#fff' : INK, 'center'); txt(l, 0, 25, '700 12.5px Figtree', dark ? 'rgba(255,255,255,.72)' : 'rgba(16,16,12,.62)', 'center'); g.restore();
    });
    const f = part(m, .55, 1);
    if (f > 0) {
      const k = back(f); g.save(); g.translate(155, 150);
      for (let i = 0; i < 3; i++) { const q = ((t * .45 + i / 3) % 1); g.globalAlpha = f * (1 - q) * .3; g.strokeStyle = INK; g.lineWidth = 3; g.beginPath(); g.ellipse(0, 0, 118 + q * 46, 88 + q * 46, 0, 0, 7); g.stroke(); }
      g.globalAlpha = Math.min(1, f * 2.5); g.scale(k, k); bubble(0, 0, 132, 92, -1, INK); txt('Huh?', 0, 27, '900 92px Fraunces', '#fff', 'center'); g.restore();
    }
  }
