/* The ribbon of cards behind the page.

   Twenty cards, one for each subject, in its colour and with its mark, in
   the order of the rainbow, ride one curve that belongs to the screen, not
   to the page: scrolling moves them along it, scrolling back brings them
   back, and the curve itself changes shape from one section to the next.
   In the river (#river) the curve crosses the whole screen, then stops, and
   five cards step out and stand in a row.

   Everything is worked out from the scroll alone (nothing is kept from one
   frame to the next but an easing towards where the scroll says to be), so
   it is the same up and down, and it draws only while something moves. For a
   reader who asked for less motion the cards of the first screen stand
   still, and the river is its two lines. */
(() => {
  'use strict';
  const river = document.getElementById('river');
  if (!river) return;
  const N = 20, PICKED = 5;
  const still = matchMedia('(prefers-reduced-motion: reduce)').matches;
  const pin = river.querySelector('.river-pin');
  const many = river.querySelector('.river-many');
  const five = river.querySelector('.river-five');

  // The subjects in the order of the rainbow, red to rose and round again,
  // each in its colour; 1 for a colour that takes dark ink.
  const SUBJECTS = [
    ['medicine', '#FF3B30'], ['food', '#FF7A1A', 1], ['life', '#FFC49B', 1], ['history', '#FFB000', 1],
    ['economics', '#FFE600', 1], ['sport', '#A6FF00', 1], ['nature', '#00D451', 1], ['maths', '#0E9A70'],
    ['science', '#00E5A0', 1], ['language', '#00D9D9', 1], ['technology', '#00A6FF', 1], ['philosophy', '#4C6FFF'],
    ['space', '#2B5CFF'], ['cinema', '#6E3AFF'], ['psychology', '#9B5CFF'], ['music', '#C13AFF'],
    ['weird-facts', '#E040FB'], ['art', '#FF00A8'], ['pop-culture', '#FF3D7F'], ['human-body', '#FF2D5F'],
  ];
  // The day's five, a rainbow too: once they stand apart each turns over to
  // its question, one of the app's own.
  const FIVE = [0, 4, 8, 12, 14];
  const ASKED = {
    0: ['Medicine', 'What does a cigarette filter actually stop?'],
    4: ['Economics', 'Does foreign aid make poor countries grow faster?'],
    8: ['Science', 'When a truck hits a car, which one pushes harder?'],
    12: ['Space', 'Why does the Moon turn red during a lunar eclipse?'],
    14: ['Psychology', 'Why does a downhill road appear to be uphill?'],
  };
  const layer = document.createElement('div');
  layer.className = 'ribbon' + (still ? ' still' : '');
  layer.setAttribute('aria-hidden', 'true');
  const cards = Array.from({ length: N }, (_, i) => {
    const el = document.createElement('div');
    el.className = 'rcard';
    const [name, colour, dark] = SUBJECTS[i];
    el.style.backgroundColor = colour;
    el.style.setProperty('--ink', dark ? '16 16 12' : '255 255 255');
    const mark = '<svg class="mark"><use href="#subject-' + name + '"/></svg>';
    el.innerHTML = '<div class="rfront">' + mark + '</div>';
    if (ASKED[i]) {
      const back = document.createElement('div');
      back.className = 'rback';
      back.innerHTML = mark + '<p class="rname"></p><p class="rq"></p>';
      back.children[1].textContent = ASKED[i][0];
      back.children[2].textContent = ASKED[i][1];
      el.appendChild(back);
    }
    layer.appendChild(el);
    return el;
  });
  document.body.insertBefore(layer, document.body.firstChild);
  if (still) document.documentElement.classList.add('no-ribbon');

  const clamp = (v, a = 0, b = 1) => Math.min(b, Math.max(a, v));
  const mix = (a, b, t) => a + (b - a) * t;
  const ease = t => { t = clamp(t); return t * t * (3 - 2 * t); };
  const span = (v, a, b) => ease((v - a) / (b - a));

  // A pose: the curve's four points in hundredths of the screen (w, h), the
  // cards' tilt and size at its start, middle and end, their width in
  // hundredths of the screen, how much of the night lies over them (d) and
  // how much of the whole is there (o); low, the marks at the cards' feet, for
  // the arch, whose heads are under the menu.
  const WIDE = {
    hero: { p: [[122, 24], [36, 17], [36, 92], [122, 82]], r: [24, -7, -30], s: [.9, 1, .9], w: 12.5, d: 0, o: 1 },
    river: { p: [[-16, 78], [28, 6], [72, 150], [116, 48]], r: [-26, 16, -26], s: [1, 1.12, 1], w: 14, d: 0, o: 1 },
    right: { p: [[118, -20], [66, 10], [66, 90], [118, 120]], r: [28, -6, -30], s: [.9, 1, .9], w: 11, d: .5, o: 1 },
    left: { p: [[-18, -20], [34, 10], [34, 90], [-18, 120]], r: [-28, 6, 30], s: [.9, 1, .9], w: 11, d: .5, o: 1 },
    arch: { p: [[-14, 122], [12, -30], [88, -34], [114, 122]], r: [-52, 0, 52], s: [1.05, .92, 1.05], w: 10.8, d: 0, o: 1, low: 1 },
  };
  const TALL = {
    hero: { p: [[-40, 78], [20, 48], [80, 108], [140, 70]], r: [-16, 10, -16], s: [1, 1, 1], w: 31, d: 0, o: 1 },
    river: { p: [[-95, 80], [10, 34], [90, 100], [195, 50]], r: [-18, 12, -18], s: [1, 1.1, 1], w: 38, d: 0, o: 1 },
    right: { p: [[150, 0], [105, 20], [105, 80], [150, 100]], r: [20, 0, -20], s: [1, 1, 1], w: 30, d: .6, o: 0 },
    left: { p: [[150, 0], [105, 20], [105, 80], [150, 100]], r: [20, 0, -20], s: [1, 1, 1], w: 30, d: .6, o: 0 },
    arch: { p: [[-80, 70], [6, -14], [94, -14], [180, 70]], r: [-34, 0, 34], s: [1, .95, 1], w: 27, d: 0, o: 1, low: 1 },
  };
  // Where on the page each pose is reached; `off` is the pose before it,
  // gone. Between two the curve goes from one to the other.
  const PLACES = [['#hero', 'hero', 1], ['#explore', 'right', 1], ['#learn', 'left', 1], ['#journey', 'right', 1], ['#subjects', 'right', 0], ['#faq', 'arch', 0], ['#download', 'arch', 1]];

  let vw = 0, vh = 0, tall = false, stops = [], rTop = 0, rLen = 1, slotW = 0;
  function measure() {
    vw = document.documentElement.clientWidth; vh = pin.clientHeight && !still ? pin.clientHeight : innerHeight;
    const topOf = el => el.getBoundingClientRect().top + scrollY;
    const copy = document.querySelector('.hero-copy'), stage = document.querySelector('.hero-device');
    // One column: the phone under the words instead of beside them.
    tall = vw < 900 || topOf(stage) > topOf(copy) + copy.offsetHeight - 40;
    const set = tall ? TALL : WIDE;
    if (tall) {
      // The cards pass behind the phone and never over the words above it.
      const c = topOf(stage) / vh * 100;
      set.hero.p = [[-95, c + 26], [10, c + 4], [90, c + 36], [195, c + 14]];
    }
    rTop = topOf(river); rLen = Math.max(1, river.offsetHeight - vh);
    stops = [];
    for (const [sel, name, on] of PLACES) {
      const el = document.querySelector(sel);
      if (!el || !el.offsetHeight) continue;
      stops.push({ y: Math.max(0, topOf(el) + el.offsetHeight / 2 - vh / 2), pose: set[name], on });
      if (sel === '#hero') {
        stops[0].y = 0;
        stops.push({ y: rTop, pose: set.river, on: 1 }, { y: rTop + rLen + vh * 1.05, pose: set.river, on: 1 }, { y: rTop + rLen + vh * 1.1, pose: set.right, on: 0 });
      }
    }
    // The last is where the page ends, or as near as it can be scrolled.
    const last = stops[stops.length - 1];
    last.y = Math.min(last.y, document.documentElement.scrollHeight - innerHeight - 1);
    slotW = tall ? Math.min(vw * .8, vh * .38, 340) : Math.min(vw * .168, vh * .36);
    layer.classList.toggle('tall', tall);
    // Laid out at the largest it is drawn, so that its words stay sharp.
    const base = Math.max(slotW, widthOf(set.river.w));
    for (const c of cards) c.style.width = base.toFixed(1) + 'px';
    layer.dataset.base = base;
  }

  // On a wide screen of one column a card is no taller than half of it.
  const widthOf = w => Math.min(w / 100 * vw, vh * .3);

  // One column: how much of a card the next one leaves in sight.
  const stepOf = () => Math.min(slotW * .31, vh * .125);

  // How far along the curve the cards have gone, in cards: with the scroll,
  // but at rest from when the five step out until they have left.
  // By then
  // the first card is a tenth of the way along (START + INTRO + RIVER = 22 of
  // 20), so the five stand from red to violet on any screen.
  const HOLD = .42, START = 10, INTRO = 3, RIVER = 9;
  function flowAt(y) {
    const start = rTop + rLen * HOLD, end = rTop + rLen + vh * 1.05;
    let f = START + Math.min(y, rTop) / rTop * INTRO;
    if (y > rTop) f += (Math.min(y, start) - rTop) / (start - rTop) * RIVER;
    if (y > end) f += (y - end) / vh * 1.7;
    return f;
  }

  const poseAt = y => {
    let a = stops[0], b = stops[0];
    for (let i = 0; i < stops.length; i++) { if (stops[i].y <= y) { a = stops[i]; b = stops[i + 1] || a; } }
    return [a, b, a === b ? 0 : ease((y - a.y) / Math.max(1, b.y - a.y))];
  };
  const cubic = (p, t) => { const u = 1 - t; return u * u * u * p[0] + 3 * u * u * t * p[1] + 3 * u * t * t * p[2] + t * t * t * p[3]; };
  const three = (v, t) => (t < .5 ? mix(v[0], v[1], ease(t * 2)) : mix(v[1], v[2], ease(t * 2 - 1)));

  const place = [];
  function draw(y, drift) {
    const [a, b, k] = poseAt(y);
    const A = a.pose, B = b.pose;
    const shown = mix(A.o * a.on, B.o * b.on, k);
    layer.style.opacity = shown.toFixed(3);
    layer.style.visibility = shown < .005 ? 'hidden' : 'visible';
    const r = still ? 0 : (y - rTop) / rLen;
    if (!still) {
      const inMany = span(r, -.12, .06) * (1 - span(r, .3, .4)), inFive = span(r, .5, .62);
      many.style.opacity = inMany.toFixed(3);
      many.style.transform = `translate3d(0,${((1 - span(r, -.12, .06)) * 40 - span(r, .3, .4) * 40).toFixed(1)}px,0)`;
      five.style.opacity = inFive.toFixed(3);
      five.style.transform = `translate3d(0,${((1 - inFive) * 40).toFixed(1)}px,0)`;
    }
    if (shown < .005) return;
    const flow = flowAt(y) + drift * (1 - span(y, 0, rTop * .8));
    const base = +layer.dataset.base, w = mix(widthOf(A.w), widthOf(B.w), k), d = mix(A.d, B.d, k);
    layer.style.setProperty('--low', mix(A.low || 0, B.low || 0, k).toFixed(3));
    const g = r > 0 && y < rTop + rLen + vh * 1.05 ? span(r, HOLD, .68) : 0;
    const lift = Math.min(0, rTop + rLen - y);           // the row leaves with the page
    for (let i = 0; i < N; i++) place[i] = (((i + flow) / N) % 1 + 1) % 1;
    const row = g > 0 ? FIVE : null;
    for (let i = 0; i < N; i++) {
      const t = place[i], el = cards[i];
      const xs = [0, 1, 2, 3].map(j => mix(A.p[j][0], B.p[j][0], k)), ys = [0, 1, 2, 3].map(j => mix(A.p[j][1], B.p[j][1], k));
      let centred = 0, x = cubic(xs, t) / 100 * vw, yy = cubic(ys, t) / 100 * vh;
      let rot = mix(three(A.r, t), three(B.r, t), k), size = mix(three(A.s, t), three(B.s, t), k) * w / base, o = 1, turn = 0;
      if (g > 0) {
        const at = row.indexOf(i);
        if (at >= 0) {
          const m = at - (PICKED - 1) / 2;
          // Each a little after the one before it: held like a hand of cards;
          // in one column, one under the other, each with its question clear.
          const own = ease(clamp(g * 1.4 - at * .1));
          const high = slotW * 758 / 458;
          x = mix(x, vw / 2 + (tall ? 0 : m * slotW * 1.045), own);
          yy = mix(yy, tall ? vh * .28 + high / 2 + at * stepOf() : vh * .6 + m * m * slotW * .055, own);
          rot = mix(rot, tall ? 0 : m * 3.2, own);
          size = mix(size, slotW / base, own);
          centred = own;                            // the mark goes to its place
          turn = 180 * span(r, .68 + at * .035, .8 + at * .035);
        } else { yy += span(g, 0, .8) * vh * 1.15; o = g > .98 ? 0 : 1; }
        yy += lift;
      }
      el.style.opacity = o.toFixed(3);
      el.style.zIndex = Math.round(t * 100) + (row && row.includes(i) ? 200 : 0);
      el.style.setProperty('--m', centred.toFixed(3));
      el.style.setProperty('--shade', d.toFixed(3));
      const over = turn > 90;                       // past the edge, the other face
      if (el.classList.contains('over') !== over) el.classList.toggle('over', over);
      el.style.transform = `translate3d(${x.toFixed(1)}px,${yy.toFixed(1)}px,0) translate(-50%,-50%) rotate(${rot.toFixed(2)}deg) scale(${size.toFixed(4)})`
        + (!tall && turn > 0 && turn < 180 ?     // one under the other, only the words come
           ` perspective(1400px) rotateY(${(over ? turn - 180 : turn).toFixed(1)}deg)` : '');
    }
  }

  measure();
  if (still) { draw(0, 0); addEventListener('resize', () => { measure(); draw(0, 0); }); return; }

  // The scroll as it is drawn: a little behind the finger, never past it.
  let shownY = scrollY, last = 0, frame = 0, born = 0;
  function tick(now) {
    frame = 0;
    if (!born) born = now;
    const dt = Math.min(.05, last ? (now - last) / 1000 : .016); last = now;
    const gap = scrollY - shownY;
    shownY = Math.abs(gap) < .3 ? scrollY : Math.abs(gap) > vh * 3 ? scrollY - Math.sign(gap) * vh : shownY + gap * (1 - Math.exp(-dt * 9));
    // On the first screen the cards come in along the curve, then drift.
    const t = (now - born) / 1000, inn = Math.exp(-t * 1.5) * -3.2;
    const top = shownY < rTop * .8;
    draw(shownY, inn + Math.sin(t * .22) * .7);
    if (top || shownY !== scrollY) wake();
    else last = 0;
  }
  const wake = () => { if (!frame && !document.hidden) frame = requestAnimationFrame(tick); };
  addEventListener('scroll', wake, { passive: true });
  document.addEventListener('visibilitychange', () => { last = 0; wake(); });
  const again = () => { measure(); wake(); };
  addEventListener('resize', again);
  if ('ResizeObserver' in window) new ResizeObserver(again).observe(document.querySelector('main'));
  wake();
})();
