/* The ribbon of cards behind the page.

   Twenty cards, one for each subject, in its colour and with its mark, in
   the order of the rainbow, ride one curve that belongs to the screen, not
   to the page: scrolling moves them along it, scrolling back brings them
   back. They are on the first screen, in the river under it and, an arch,
   on the last; the page between has none.
   In the river (#river) the curve crosses the whole screen, then stops, and
   as in the app's own welcome five cards rise from it, lit: the day.

   Everything is worked out from the scroll alone (nothing is kept from one
   frame to the next but an easing towards where the scroll says to be), so
   it is the same up and down, and it draws only while something moves. For a
   reader who asked for less motion the cards of the first screen stand
   still, and the river is its two lines. */
(() => {
  'use strict';
  const river = document.getElementById('river');
  if (!river) return;
  const N = 20;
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
    el.innerHTML = mark;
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
  // hundredths of the screen, how much of the night lies over them (d);
  // low, the marks at the cards' feet, for the arch, whose heads are under
  // the menu.
  const WIDE = {
    hero: { p: [[122, 24], [36, 17], [36, 92], [122, 82]], r: [24, -7, -30], s: [.9, 1, .9], w: 12.5, d: 0 },
    river: { p: [[-16, 78], [28, 6], [72, 150], [116, 48]], r: [-26, 16, -26], s: [1, 1.12, 1], w: 14, d: 0 },
    arch: { p: [[-14, 122], [12, -30], [88, -34], [114, 122]], r: [-52, 0, 52], s: [1.05, .92, 1.05], w: 10.8, d: 0, low: 1 },
  };
  const TALL = {
    hero: { p: [[-40, 78], [20, 48], [80, 108], [140, 70]], r: [-16, 10, -16], s: [1, 1, 1], w: 31, d: 0 },
    river: { p: [[-34, 72], [10, 40], [90, 92], [134, 56]], r: [-18, 10, -18], s: [1, 1.06, 1], w: 29, d: 0 },
    arch: { p: [[-80, 70], [6, -14], [94, -14], [180, 70]], r: [-34, 0, 34], s: [1, .95, 1], w: 27, d: 0, low: 1 },
  };
  // Where on the page each pose is reached; `off` is the pose before it,
  // gone. Between two the curve goes from one to the other.
  const PLACES = [['#hero', 'hero', 1], ['#faq', 'arch', 0], ['#download', 'arch', 1]];

  let vw = 0, vh = 0, tall = false, stops = [], rTop = 0, rLen = 1, rEnd = 1;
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
    rTop = topOf(river); rLen = Math.max(1, river.offsetHeight - vh); rEnd = rTop + rLen + vh * 1.05;
    stops = [];
    for (const [sel, name, on] of PLACES) {
      const el = document.querySelector(sel);
      if (!el || !el.offsetHeight) continue;
      stops.push({ y: Math.max(0, topOf(el) + el.offsetHeight / 2 - vh / 2), pose: set[name], on });
      if (sel === '#hero') {
        stops[0].y = 0;
        stops.push({ y: rTop, pose: set.river, on: 1 }, { y: rEnd, pose: set.river, on: 1 }, { y: rEnd + 1, pose: set.arch, on: 0 });
      }
    }
    // The last is where the page ends, or as near as it can be scrolled.
    const last = stops[stops.length - 1];
    last.y = Math.min(last.y, document.documentElement.scrollHeight - innerHeight - 1);
    layer.classList.toggle('tall', tall);
    const base = widthOf(set.river.w);
    for (const c of cards) c.style.width = base.toFixed(1) + 'px';
    layer.dataset.base = base;
  }

  // On a wide screen of one column a card is kept to a third of it.
  const widthOf = w => Math.min(w / 100 * vw, vh * .22);

  // How far along the curve the cards have gone, in cards: with the scroll,
  // but at rest from when the five rise until they have left. By then the
  // seventh card is at the middle (START + INTRO + RIVER = 24 of 20). The
  // first time the five are it and two to each side, two or three cards
  // apart; every time after, any five of those on the screen, as every
  // morning brings another five.
  const HOLD = .5, START = 12, INTRO = 3, RIVER = 9;
  function flowAt(y) {
    const start = rTop + rLen * HOLD, end = rEnd;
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

  let lit = null, seen = false;
  function pick() {
    const apart = tall ? 2 : 3;
    if (!lit) { lit = [-2, -1, 0, 1, 2].map(k => 6 + k * apart); return; }
    const pool = tall ? [2, 3, 4, 5, 6, 7, 8, 9, 10] : [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];
    const before = lit.join();
    do {
      for (let i = pool.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [pool[i], pool[j]] = [pool[j], pool[i]]; }
      lit = pool.slice(0, 5).sort((a, b) => a - b);
    } while (lit.join() === before);
  }

  const place = [];
  let alpha = 0;
  function draw(y, drift, dt) {
    const [a, b, k] = poseAt(y);
    const A = a.pose, B = b.pose;
    // Past the river the ribbon is gone at once, being off the screen by then;
    // it never comes up at once, wherever a jump lands.
    const want = y >= rEnd && b.on === 0 ? 0 : mix(a.on, b.on, k), off = y > rTop + rLen + vh * .9 && y < rEnd;
    alpha = want < alpha || off || still ? want : want - alpha < .01 ? want : alpha + (want - alpha) * (1 - Math.exp(-dt * 4));
    const shown = alpha;
    layer.style.opacity = shown.toFixed(3);
    layer.style.visibility = shown < .005 ? 'hidden' : 'visible';
    const r = still ? 0 : (y - rTop) / rLen;
    if (!still) {
      const inMany = span(r, -.12, .06) * (1 - span(r, .36, .47)), inFive = span(r, .54, .68);
      many.style.opacity = inMany.toFixed(3);
      many.style.transform = `translate3d(0,${((1 - span(r, -.12, .06)) * 40 - span(r, .36, .47) * 40).toFixed(1)}px,0)`;
      five.style.opacity = inFive.toFixed(3);
      five.style.transform = `translate3d(0,${((1 - inFive) * 40).toFixed(1)}px,0)`;
    }
    const g = !still && r > 0 && y < rEnd ? span(r, HOLD, .78) : 0;
    if (g > .3) seen = true;
    else if (g === 0 && seen) { seen = false; pick(); }
    if (shown < .005) return want;
    const flow = flowAt(y) + drift * (1 - span(y, 0, rTop * .8));
    const base = +layer.dataset.base, w = mix(widthOf(A.w), widthOf(B.w), k), d = mix(A.d, B.d, k);
    layer.style.setProperty('--low', mix(A.low || 0, B.low || 0, k).toFixed(3));
    const lift = g > 0 ? Math.min(0, rTop + rLen - scrollY) : 0;   // it leaves with the page
    const REST = tall ? [70, 55, 74, 62] : [66, 50, 78, 58];
    for (let i = 0; i < N; i++) place[i] = (((i + flow) / N) % 1 + 1) % 1;
    for (let i = 0; i < N; i++) {
      const t = place[i], el = cards[i];
      const xs = [0, 1, 2, 3].map(j => mix(A.p[j][0], B.p[j][0], k)), ys = [0, 1, 2, 3].map(j => mix(A.p[j][1], B.p[j][1], k));
      let dim = d, x = cubic(xs, t) / 100 * vw, yy = cubic(ys, t) / 100 * vh;
      let rot = mix(three(A.r, t), three(B.r, t), k), size = mix(three(A.s, t), three(B.s, t), k) * w / base;
      if (g > 0) {
        yy = mix(yy, cubic(REST, t) / 100 * vh, g) + lift;
        const nth = lit.indexOf(i);
        if (nth >= 0) {
          // One of the five: up out of the ribbon, along its own length, each
          // a little after the one before it.
          const up = ease(clamp(g * 1.6 - nth * .15)) * base * size * (tall ? .5 : .46);
          x += Math.sin(rot * Math.PI / 180) * up; yy -= Math.cos(rot * Math.PI / 180) * up;
        } else dim = mix(d, .95, g);
      }
      el.style.zIndex = Math.round(t * 100);
      el.style.setProperty('--shade', dim.toFixed(3));
      el.style.transform = `translate3d(${x.toFixed(1)}px,${yy.toFixed(1)}px,0) translate(-50%,-50%) rotate(${rot.toFixed(2)}deg) scale(${size.toFixed(4)})`;
    }
    return want;
  }

  measure();
  pick();
  if (still) { draw(0, 0, 0); addEventListener('resize', () => { measure(); draw(0, 0, 0); }); return; }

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
    const want = draw(shownY, inn + Math.sin(t * .22) * .7, dt);
    if (top || shownY !== scrollY || alpha !== want) wake();
    else last = 0;
  }
  let begun = false;
  const wake = () => { if (begun && !frame && !document.hidden) frame = requestAnimationFrame(tick); };
  addEventListener('scroll', wake, { passive: true });
  document.addEventListener('visibilitychange', () => { last = 0; wake(); });
  const again = () => { measure(); wake(); };
  addEventListener('resize', again);
  if ('ResizeObserver' in window) new ResizeObserver(again).observe(document.querySelector('main'));
  // Not before the words have their faces and the phone its place: the page
  // moving under the cards showed them all at once, and then elsewhere.
  const begin = () => { if (!begun) { begun = true; measure(); shownY = scrollY; wake(); } };
  const settled = new Promise(done => (document.readyState === 'complete' ? done() : addEventListener('load', done, { once: true })));
  Promise.all([settled, document.fonts ? document.fonts.ready : 0]).then(() => requestAnimationFrame(begin));
  setTimeout(begin, 1200);
})();
