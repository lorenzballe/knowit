//@ topic: weird_facts
//@ kind: Crowd
//@ tag: CALL THE ROLL
//@ q: 1944. No animals on the ship to Italy, say the rules. But a Polish company has raised a bear. What do they do?
//@ head: They make him a soldier.
//@ hint: Walk down the line.
//@ hintclass: on-dark
//@ sum: Some accounts say he was enlisted as Private Wojtek. He sailed, and the company’s badge became a bear carrying a shell.
//@ keep: People bend a rule for the one they can’t leave behind.
//@ src: HistoryNet, Private Wojtek
//@ aria: A line of big black soldiers with rifles, going on past the edge of the card
const N = ['Nowak', 'Kowalski', 'Zielinski', 'Wojtek'], Q = 3;
Due({
  s: {k: 0, up: 0}, over: 'PRIVATE WOJTEK', choice: 'a soldier', floor: 78, wait: .6, long: 3000,
  draw(d, s) {
    const {x, W, H} = d, e = s.up, top = d.mix(d.top, d.top2, e), floor = d.mix(d.bot, d.bot2 - 4, e), room = floor - top, h = d.mix(Math.min(room * .7, W * .82), room * .5, e), gap = d.mix(W * .4, W * .215, e), deck = floor - room * .22 * e, pan = d.mix(s.k * gap * 3, -W * .06, e);
    x.save(); x.beginPath(); x.rect(0, 0, W, floor + 1); x.clip(); d.disc(W * d.mix(.5, .72, e), deck - room * .33, d.mix(Math.min(W * .46, room * .48), room * .42, e), '#F08BFF');
    for (let i = 0; i < 4; i++) { const X = W * d.mix(.1, .12, e) + i * gap - pan * d.mix(.5, 1, e); if (X < -W || X > W * 1.8) continue; i < 3 ? d.fig('soldato', X, deck + 2, h * [1, .96, 1.02][i], {flip: true, rim: '#F08BFF', rimW: 2.2}) : d.fig('orsoinpiedi', X + W * d.mix(-.04, .03, e), deck + 2, h * 1.34, {}); }
    if (e > 0) { d.shape(p => { const y = deck; p.moveTo(-4, y); p.lineTo(W * .93, y); p.lineTo(W * .995, y - 9); p.lineTo(W * .9, floor + 4); p.lineTo(-4, floor + 4); }); for (let i = 0; i < 9; i++) d.disc(W * (.08 + i * .09), deck + (floor - deck) * .48, 5.5, '#FFF6C9'); }
    x.restore(); d.box(0, floor, W, d.mix(H, Math.max(0, d.bot2 + 5 - floor), e));
    if (!d.done) { const i = Math.min(3, Math.round(s.k * 3)); d.text(i === 3 ? 'Wojtek?' : N[i] + '. Here.', 28, top + 32, 30, {align: 'left', color: '#fff'}); d.grip(W * .5, floor - h * .16, 'h'); }
  },
  drag(d, s, X, Y, from, how) { if (how === 'down') { s.k0 = s.k; return; } const w = Math.round(s.k * 3); s.k = d.clamp(s.k0 + (from[0] - X) / (d.W * .7)); if (Math.round(s.k * 3) !== w) Kit.haptic('light'); if (s.k > .985) return true; },
  half(d, s) { s.k = .5; }, play(d, s) { s.k = 1; },
  end(d, s) { s.k = 1; return [['up', 1, 1.2, 'power3.inOut', .6]]; }
});
