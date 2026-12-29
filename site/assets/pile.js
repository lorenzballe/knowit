// Today's pile, on the phone at the top of the page: five of the app's drawn
// cards, and the one that stands after the fifth. They are played as the app
// plays them, and thrown as the app throws them: the numbers of the pile (how
// far, how fast, how the next one rises) are lib/widgets/pill_card_stack.dart's
// and how a card's page is woken, held and let go is
// lib/widgets/web/web_card_page.dart's.
//
// Each card is the bank's own page (/cards/pages/<id>.html) in a frame of its
// own, told by the bridge that it is in the app. Until its page is drawn the
// card is its colour, its subject and its question, set where the page sets
// them. Which five is chance, at every visit, among the drawn cards the owner
// kept (tool/site/hero_pool.py writes them between the two marks below).
//
// Whose finger it is: the page's where it starts on something the page lets a
// finger move (what the page itself marks, touch-action:none or data-drag),
// the pile's everywhere else, once it goes sideways. On a touch screen a
// finger going up or down scrolls the page, as anywhere on it.
//
// /?card=<id>,<id> deals those, in that order.
(() => {
  'use strict';
  const pile = document.querySelector('[data-pile]');
  if (!pile) return;

  const PINK = 0, ORANGE = 1, GREEN = 2, BLUE = 3, PURPLE = 4, PAPER = 5;
  const DARK = '16 16 12', LIGHT = '255 255 255';
  // A subject's name, colour and ink, as the app has them, and which of six
  // families of colour it is in: a day's five never look alike.
  const SUBJECTS = {
    art: ['Art', '#FF00A8', LIGHT, PINK],
    human_body: ['Human body', '#FF2D5F', LIGHT, PINK],
    medicine: ['Medicine', '#FF3B30', LIGHT, PINK],
    food: ['Food', '#FF7A1A', DARK, ORANGE],
    history: ['History', '#FFB000', DARK, ORANGE],
    life: ['Life', '#FFC49B', DARK, ORANGE],
    economics: ['Economics', '#FFE600', DARK, GREEN],
    sport: ['Sport', '#A6FF00', DARK, GREEN],
    nature: ['Nature', '#00D451', DARK, GREEN],
    science: ['Science', '#00E5A0', DARK, GREEN],
    maths: ['Maths', '#0E9A70', LIGHT, GREEN],
    technology: ['Technology', '#00A6FF', DARK, BLUE],
    space: ['Space', '#2B5CFF', LIGHT, BLUE],
    philosophy: ['Philosophy', '#4C6FFF', LIGHT, BLUE],
    psychology: ['Psychology', '#9B5CFF', LIGHT, PURPLE],
    music: ['Music', '#C13AFF', LIGHT, PURPLE],
    weird_facts: ['Weird facts', '#E040FB', LIGHT, PURPLE],
    thinking: ['Thinking', '#F2F1EC', DARK, PAPER],
  };
  // id, subject, question; m, what a finger moves on its page: nothing but
  // taps, along the line (x), or any way (xy); c, a ground of the page's own;
  // first, one that can open the five.
  const POOL = [
    // @pool
    { id: "art-turn-the-ambassadors", s: "art", m: "x", first: 1, q: "Two powerful men, painted in 1533. And a smear across the floor. Turn the picture until you see what it is." },
    { id: "economics-home-or-office", s: "economics", m: "tap", first: 1, q: "Where do people do their best work?" },
    { id: "food-cut-the-farmland", s: "food", m: "xy", first: 1, q: "This is all the farmland on Earth. Cut off the share that feeds animals." },
    { id: "food-shark-fin-soup", s: "food", m: "tap", q: "How much can a bowl of shark-fin soup cost in Asia?" },
    { id: "history-caesar-cipher-wheel", s: "history", m: "xy", first: 1, q: "Caesar wrote his secrets like this. Can you read it?" },
    { id: "human_body-dream-switch", s: "human_body", m: "x", q: "Which part of the brain switches on every time you dream?" },
    { id: "human_body-egg-breaks-spell", s: "human_body", m: "tap", q: "What happens to the egg’s chemical signals once one sperm gets in?" },
    { id: "human_body-radiation-breaks-dna", s: "human_body", m: "x", q: "What does radiation actually do to the cells in your body?" },
    { id: "life-jerks-dont-climb", s: "life", m: "tap", q: "Do jerks get ahead? Bet: who holds more power at work 14 years after university?" },
    { id: "maths-knot-tricolorability", s: "maths", m: "tap", q: "What simple test can prove two knots are different?" },
    { id: "maths-mercator-russia", s: "maths", m: "xy", q: "Russia looks bigger than Africa. Laid on Africa at true size, how big?" },
    { id: "maths-sandpile-any-size", s: "maths", m: "tap", q: "Why can one grain of sand set off an avalanche of any size?" },
    { id: "maths-stack-the-books", s: "maths", m: "x", first: 1, q: "Slide the books out over the edge. Can the top one hang wholly in mid-air?" },
    { id: "maths-two-tiles-never", s: "maths", m: "tap", q: "Can just two tiles be forced never to repeat?" },
    { id: "medicine-eclipse-blind-spot", s: "medicine", m: "x", q: "A woman looked up at the 2017 eclipse. How long was each look that scarred her eye?" },
    { id: "medicine-headline-18-percent", s: "medicine", m: "tap", c: "#DC2318", first: 1, q: "One word in this headline misleads you. Which?" },
    { id: "music-piano-1", s: "music", m: "x", q: "Why is a well-tuned piano deliberately out of tune?" },
    { id: "nature-glass-co2-savings", s: "nature", m: "tap", q: "How much CO₂ is avoided by recycling six tons of glass?" },
    { id: "nature-longest-straw", s: "nature", m: "xy", q: "How long can a drinking straw be?" },
    { id: "philosophy-erase-the-dream", s: "philosophy", m: "xy", c: "#3E5DF2", first: 1, q: "This could all be a dream. Erase it. What is left?" },
    { id: "philosophy-zeno-4", s: "philosophy", m: "tap", q: "True or false: checking often enough on an atom that is poised to change state can stop it from changing?" },
    { id: "psychology-e-on-forehead", s: "psychology", m: "tap", q: "Draw a capital E on your forehead with a finger. Which way does it face?" },
    { id: "psychology-effort-means-learning", s: "psychology", m: "tap", q: "Which science video made students learn more?" },
    { id: "psychology-midas-touch", s: "psychology", m: "xy", first: 1, q: "Does a light touch from your waiter change how much you tip?" },
    { id: "psychology-seven-percent", s: "psychology", m: "tap", q: "Is 93% of what we say really non-verbal?" },
    { id: "psychology-spotlight", s: "psychology", m: "x", q: "You walk into a room in an embarrassing T-shirt. How many people noticed?" },
    { id: "psychology-status-leverage", s: "psychology", m: "x", q: "Does fame or wealth, by itself, give someone power over you?" },
    { id: "psychology-the-open-door", s: "psychology", m: "x", q: "One view: show what makes you odd, even if most people leave?" },
    { id: "psychology-who-holds-wheel", s: "psychology", m: "x", q: "Does a steady character prove you’re the one steering?" },
    { id: "science-gravel-third-friction", s: "science", m: "tap", c: "#EEE3C7", q: "On gravel, why does a rally driver let the car slide into corners?" },
    { id: "science-kepler-water-units", s: "science", m: "tap", c: "#E8EEF2", q: "Before atoms were known, where did Kepler suspect a snowflake’s six sides come from?" },
    { id: "science-knotted-molecule", s: "science", m: "x", q: "When was the first synthetic knotted molecule created?" },
    { id: "science-quasi-crystal-icosahedrons", s: "science", m: "x", q: "What is the 3D version of a Penrose tiling called?" },
    { id: "science-rock-restoration", s: "science", m: "xy", q: "Why do geologists undo the faults in a broken rock section?" },
    { id: "space-gps-relativity-clocks", s: "space", m: "xy", q: "Why must GPS satellite clocks be corrected for Einstein’s relativity?" },
    { id: "space-graphene-space-elevator", s: "space", m: "x", q: "What is a potential application of graphene in space?" },
    { id: "space-gravity-delay", s: "space", m: "tap", q: "If the Sun vanished, when would Earth stop feeling its pull?" },
    { id: "sport-ancient-2", s: "sport", m: "tap", first: 1, q: "Why did ancient Olympic long jumpers take off holding stone or lead weights in their hands?" },
    { id: "technology-induction-magnetic-field", s: "technology", m: "xy", q: "How does an induction hob heat a pot with no flame?" },
    { id: "technology-louvre-blind-spots", s: "technology", m: "tap", q: "How many rooms in the Louvre’s Richelieu wing have no camera?" },
    { id: "technology-messina-record-span", s: "technology", m: "x", c: "#E6F0EF", q: "The Messina Bridge would hang in one span. How long, against today’s record?" },
    { id: "technology-micromouse-diagonal-cut-15", s: "technology", m: "xy", q: "What is the Micromouse equivalent of the Fosbury flop?" },
    { id: "technology-micromouse-navigation-speed", s: "technology", m: "x", q: "What is the true challenge of Micromouse?" },
    { id: "technology-rotor-sail", s: "technology", m: "tap", q: "Why do some cargo ships carry giant spinning cylinders?" },
    { id: "thinking-confusion-helps-memory", s: "thinking", m: "x", q: "What good comes from feeling confused while learning?" },
    { id: "thinking-eyes-dont-tell", s: "thinking", m: "tap", q: "Do eyes that glance up and to the right give a liar away?" },
    { id: "thinking-random-end-cooperation", s: "thinking", m: "tap", q: "Why does not knowing when a game ends keep players cooperating?" },
    { id: "thinking-the-blame-trap", s: "thinking", m: "x", q: "One view: does blaming others for your problems hand away your power?" },
    { id: "weird_facts-air-holds-you-up", s: "weird_facts", m: "x", q: "How much of your weight is the air holding up right now?" },
    { id: "weird_facts-covered-ferris-wheel", s: "weird_facts", m: "x", q: "Ashgabat has a record-breaking Ferris wheel. What record does it hold?" },
    { id: "weird_facts-marble-football-fields", s: "weird_facts", m: "xy", q: "Ashgabat’s marble, laid flat: how many football fields would it cover?" },    // /@pool
  ];

  const demo = pile.closest('[data-demo]');
  const float = pile.closest('.float');
  const count = demo.querySelector('[data-app-count]');
  const spoken = document.querySelector('[data-pile-live]');
  const last = pile.querySelector('[data-pile-last]');
  const words = pile.dataset;
  const still = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  const touch = window.matchMedia('(hover: none)').matches;
  const wire = navigator.connection || {};
  const thrifty = !!wire.saveData || /2g$/.test(wire.effectiveType || '');

  // ── The five ─────────────────────────────────────────────────────────

  const shuffled = list => {
    const a = list.slice();
    for (let i = a.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [a[i], a[j]] = [a[j], a[i]];
    }
    return a;
  };
  const familyOf = c => (c.c ? PAPER : SUBJECTS[c.s][3]);
  let seen = new Set();
  const fiveOf = () => {
    const free = () => shuffled(POOL.filter(c => !seen.has(c.id)));
    let mix = free();
    // Everything shown: round again.
    if (mix.length < 12) { seen = new Set(); mix = free(); }
    const five = [mix.find(c => c.first) || mix[0]];
    mix.forEach(c => {
      if (five.length < 5 && !five.some(f => familyOf(f) === familyOf(c))) five.push(c);
    });
    five.forEach(c => seen.add(c.id));
    return five;
  };
  const asked = (new URLSearchParams(window.location.search).get('card') || '').split(',')
    .map(id => POOL.find(c => c.id === id)).filter(Boolean);

  // ── A card ───────────────────────────────────────────────────────────

  const el = (tag, cls, text) => {
    const e = document.createElement(tag);
    if (cls) e.className = cls;
    if (text) e.textContent = text;
    return e;
  };
  const mark = subject => '<svg class="mark" aria-hidden="true"><use href="#subject-' + subject.replace('_', '-') + '"/></svg>';
  const SAVE = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M7 3.6h10a1.4 1.4 0 0 1 1.4 1.4v15.6L12 17.3l-6.4 3.3V5A1.4 1.4 0 0 1 7 3.6z"/></svg>';
  const SHARE = '<svg viewBox="0 0 24 24" aria-hidden="true"><path class="up" d="M12 15V3.4M8.3 7 12 3.3 15.7 7M8 10.2H6.6a1.3 1.3 0 0 0-1.3 1.3v7.9a1.3 1.3 0 0 0 1.3 1.3h10.8a1.3 1.3 0 0 0 1.3-1.3v-7.9a1.3 1.3 0 0 0-1.3-1.3H16"/><path class="ok" d="M5.5 12.5l4.3 4.3 8.7-9.3"/></svg>';
  const say = text => { if (spoken) spoken.textContent = text; };

  const make = c => {
    const [name, colour, ink] = SUBJECTS[c.s];
    const card = { c, el: el('article', 'pcard'), frame: null, ready: false };
    card.el.style.setProperty('--c', c.c || colour);
    card.el.style.setProperty('--ink', ink);
    const face = el('div', 'pcard-face');
    face.lang = 'en';
    const label = el('p', 'pcard-label');
    label.innerHTML = mark(c.s);
    label.appendChild(el('span', '', name));
    face.append(label, el('p', 'pcard-q', c.q));
    // The bookmark and the share, in the corner every page keeps clear.
    const keep = el('div', 'pcard-keep');
    const save = el('button', 'pcard-save');
    save.type = 'button';
    save.innerHTML = SAVE;
    save.setAttribute('aria-pressed', 'false');
    save.setAttribute('aria-label', words.tSave);
    save.addEventListener('click', () => save.setAttribute('aria-pressed', String(save.getAttribute('aria-pressed') !== 'true')));
    const share = el('button', 'pcard-share');
    share.type = 'button';
    share.innerHTML = SHARE;
    share.setAttribute('aria-label', words.tShare);
    share.addEventListener('click', () => {
      const url = 'https://astutetheapp.com/c/' + c.id;
      if (touch && navigator.share) { navigator.share({ title: 'Astute', text: c.q, url }).catch(() => {}); return; }
      if (!navigator.clipboard) return;
      navigator.clipboard.writeText(url).then(() => {
        share.classList.add('done');
        say(words.tCopied);
        setTimeout(() => share.classList.remove('done'), 1800);
      }, () => {});
    });
    keep.append(save, share);
    card.el.append(face, keep, el('i', 'pcard-shade'));
    listen(card, card.el);
    return card;
  };

  // The card after the fifth: written in the page, and given the colours of
  // the five it follows.
  const makeLast = five => {
    const card = { last: true, el: last.cloneNode(true) };
    card.el.hidden = false;
    card.el.removeAttribute('data-pile-last');
    const fan = card.el.querySelector('.last-fan');
    five.forEach((c, i) => {
      const [, colour, ink] = SUBJECTS[c.s];
      const little = el('i');
      little.style.cssText = '--c:' + (c.c || colour) + ';--ink:' + ink + ';--i:' + (i - 2);
      little.innerHTML = mark(c.s);
      fan.appendChild(little);
    });
    listen(card, card.el);
    return card;
  };

  // ── Its page ─────────────────────────────────────────────────────────

  const pages = new Map();
  const pageOf = id => {
    if (!pages.has(id)) {
      pages.set(id, fetch('/cards/pages/' + id + '.html').then(r => {
        if (!r.ok) throw new Error(String(r.status));
        return r.text();
      }));
    }
    return pages.get(id);
  };
  // The page as the app hands it to its own web view: first who it is
  // speaking to and the bridge, then the page itself. What it marks as a
  // finger's keeps the mark (--own) where the finger may also scroll past.
  const dressed = (html, c) => {
    const env = {
      mode: 'app', theme: 'dark', lang: 'en', calm: still, sound: false, touch: 'drags', platform: 'ios', shown: false,
      size: { w: 366, h: 630 }, safe: { top: 0, right: 0, bottom: 0, left: 0 }, corner: { w: 88, h: 37 },
      subject: { key: c.s }, foot: 'line', sure: false,
    };
    const head = '<style>html{touch-action:pan-y;cursor:grab;-webkit-user-select:none;user-select:none;-webkit-touch-callout:none;-webkit-tap-highlight-color:transparent}'
      + 'img,svg,a{-webkit-user-drag:none}.pile-held,.pile-held *{cursor:grabbing!important}'
      + '.kit-go,.kit-why-door{display:none!important}'
      + 'html.kit-app body .card .foot .src{text-decoration:none!important;cursor:inherit!important}</style>'
      + '<script>window.ASTUTE_ENV=' + JSON.stringify(env) + ';window.ASTUTE_SEND=function(m){frameElement.heard(m)};frameElement.met(window)</script>'
      + '<script src="/cards/pages/kit/astute-bridge.js"></script>';
    return html
      .replace(/((?:src|href)=["'])kit\//g, '$1/cards/pages/kit/')
      .replace(/touch-action\s*:\s*none/g, 'touch-action:' + (c.m === 'xy' ? 'none' : 'pan-y') + ';--own:1')
      .replace(/touch-action\s*:\s*auto/g, 'touch-action:pan-y;--own:0')
      .replace(/<meta[^>]*charset[^>]*>/i, m => m + head);
  };
  const tell = (card, word) => {
    try { card.frame.contentWindow.Astute.receive({ t: word }); } catch (e) { /* a page not there yet has nothing to hear */ }
  };
  // Its picture, where the page is not to come: it did not load, or the
  // reader is saving data and has not touched it.
  const picture = card => {
    if (card.poster || card.ready) return;
    card.poster = el('img', 'pcard-poster');
    card.poster.alt = '';
    card.poster.src = '/cards/thumbs/large/' + card.c.id + '-front.webp';
    card.el.querySelector('.pcard-face').after(card.poster);
  };
  const load = (card, wanted) => {
    if (!card || card.last || card.frame || card.asked) return;
    if (thrifty && !wanted) { picture(card); return; }
    card.asked = true;
    card.late = setTimeout(() => picture(card), 9000);
    pageOf(card.c.id).then(html => {
      if (card.gone) return;
      const frame = card.frame = el('iframe', 'pcard-page');
      frame.title = card.c.q;
      frame.lang = 'en';
      frame.setAttribute('scrolling', 'no');
      frame.met = w => {
        listen(card, w, target => {
          const at = target && target.closest ? target : null;
          if (!at) return false;
          if (at.closest('input')) return true;
          const zone = at.closest('[data-drag]');
          if (zone) return zone.getAttribute('data-drag') !== 'off';
          return w.getComputedStyle(at).getPropertyValue('--own').trim() === '1';
        });
      };
      frame.heard = text => { try { heard(card, JSON.parse(text)); } catch (e) { /* not a word of the bridge's */ } };
      frame.srcdoc = dressed(html, card.c);
      card.el.querySelector('.pcard-keep').before(frame);
    }, () => { clearTimeout(card.late); picture(card); look(); });
  };
  const heard = (card, m) => {
    if (m.t === 'ready') {
      card.ready = true;
      clearTimeout(card.late);
      card.el.classList.add('live');
      look();
    } else if (m.t === 'answer' && card === hand[0]) {
      leanIn(4000);
    } else if (m.t === 'done' && card === hand[0]) {
      away(-1, -0.08);
    } else if (m.t === 'open' && /^https?:/i.test(m.url || '')) {
      window.open(m.url, '_blank', 'noopener');
    }
  };

  // ── The pile ─────────────────────────────────────────────────────────

  const hand = [];
  let at = 0;                       // how many of the five are behind
  let x = 0, y = 0;                 // where the card in front is, in points
  let insight = false, begun = false, thrown = false, aloud = false;

  const deal = () => {
    const five = asked.length ? asked.splice(0, 5) : fiveOf();
    five.forEach(c => { seen.add(c.id); hand.push(make(c)); });
    hand.push(makeLast(five));
  };
  // Three cards on the table: the one in front where the finger has it, each
  // under it risen as far as the front one has gone (220 points is all the
  // way), smaller by three and a half in a hundred and six points lower.
  const lay = () => {
    const far = Math.min(Math.hypot(x, y) / 220, 1);
    hand.slice(0, 3).forEach((card, i) => {
      const deep = i === 0 ? 0 : i - far, s = card.el.style;
      s.transform = i === 0
        ? 'translate3d(' + x.toFixed(2) + 'px,' + y.toFixed(2) + 'px,0) rotate(' + (x * 0.035).toFixed(3) + 'deg)'
        : 'translate3d(0,' + (deep * 17.025).toFixed(2) + 'px,0) scale(' + (1 - deep * 0.035).toFixed(4) + ')';
      s.setProperty('--shade', (Math.min(deep, 1) * 0.4).toFixed(3));
      // Under the last of the day there is nothing until it goes.
      s.opacity = (hand[0].last && i > 0 ? Math.max(0, far - (i - 1)) : deep <= 1 ? 1 : 2 - deep).toFixed(3);
    });
  };
  const look = () => {
    const [front, second] = hand;
    if (!begun) return;
    if (!front.last) {
      load(front);
      if (front.ready) tell(front, insight && !document.hidden ? 'show' : 'hide');
    }
    // The next one is drawn before it is needed, and then held still.
    if (front.last || front.ready || front.poster) load(second);
    if (second.ready && !second.primed) {
      second.primed = true;
      tell(second, 'show');
      setTimeout(() => { if (second !== hand[0]) tell(second, 'hide'); }, 2500);
    }
  };
  const stand = () => {
    hand.slice(0, 3).forEach((card, i) => {
      if (!card.el.isConnected) pile.appendChild(card.el);
      card.el.classList.toggle('front', i === 0);
      card.el.inert = i !== 0;
      card.el.style.zIndex = 9 - i;
    });
    count.textContent = Math.min(at + 1, 5) + '/5';
    // How a card is sent on is said in the header, as the app says it to who
    // has read none: until the first one has gone.
    demo.classList.toggle('new', !thrown);
    // Sent on with the button: what is in front is read out.
    const front = hand[0];
    if (aloud) say(front.last ? front.el.textContent.replace(/\s+/g, ' ').trim() : words.tOf.replace('{n}', String(at + 1)) + ': ' + front.c.q);
    aloud = false;
    lay();
    look();
  };
  const next = () => {
    const card = hand.shift();
    card.gone = true;
    clearTimeout(card.late);
    card.el.remove();
    x = y = 0;
    at = card.last ? 0 : at + 1;
    if (hand.length < 3) deal();
    stand();
  };

  // ── Moving it ────────────────────────────────────────────────────────

  const outCubic = p => 1 - Math.pow(1 - p, 3);
  const inOutCubic = p => (p < 0.5 ? 4 * p * p * p : 1 - Math.pow(-2 * p + 2, 3) / 2);
  let going = 0, landing = null;
  const glide = (ms, step, end) => {
    const me = ++going, from = performance.now();
    landing = end || null;
    const tick = now => {
      if (me !== going) return;
      const p = Math.min(1, Math.max(0, (now - from) / ms));
      step(p);
      lay();
      if (p < 1) { requestAnimationFrame(tick); return; }
      landing = null;
      if (end) end();
    };
    requestAnimationFrame(tick);
  };
  const home = () => {
    const x0 = x, y0 = y;
    glide(300, p => { x = x0 * (1 - outCubic(p)); y = y0 * (1 - outCubic(p)); });
  };
  const away = (hx, hy) => {
    // Sent on while another is still flying: that one has gone.
    if (landing) { const land = landing; going++; landing = null; land(); }
    clearTimeout(leaning);
    thrown = true;
    finger = null;
    if (still) { next(); return; }
    const n = Math.hypot(hx, hy) || 1, x0 = x, y0 = y, x1 = hx / n * 1100, y1 = hy / n * 1100;
    glide(300, p => { x = x0 + (x1 - x0) * outCubic(p); y = y0 + (y1 - y0) * outCubic(p); }, next);
  };
  // The card leans the way a throw would take it, twice, and settles: the
  // app's own hint. After an answer, or when nobody has touched the phone.
  let leaning = 0, leans = 0;
  const leanIn = ms => {
    clearTimeout(leaning);
    if (still || thrown || leans > 1) return;
    leaning = setTimeout(() => {
      if (finger || landing || document.hidden || !insight || hand[0].last) return;
      leans += 1;
      const legs = [[0, -34, 0, 0.3, outCubic], [-34, 0, 0.3, 0.62, inOutCubic], [0, -14, 0.62, 0.8, outCubic], [-14, 0, 0.8, 1, inOutCubic]];
      glide(1400, p => {
        const [a, b, from, to, ease] = legs.find(leg => p <= leg[3]) || legs[3];
        x = a + (b - a) * ease((p - from) / (to - from));
        y = 0;
      });
    }, ms);
  };

  // ── The finger ───────────────────────────────────────────────────────

  // One at a time, measured on the screen: a card's page moves with the card,
  // so what the page would measure moves with it too.
  let finger = null, swallow = false;
  const eat = e => { e.stopImmediatePropagation(); if (e.cancelable) e.preventDefault(); };
  function listen(card, on, own) {
    const hear = (type, fn) => on.addEventListener(type, fn, { capture: true });
    hear('pointerdown', e => {
      swallow = false;
      if (!e.isTrusted || !e.isPrimary || card !== hand[0] || landing || (e.pointerType === 'mouse' && e.button !== 0)) return;
      clearTimeout(leaning);
      if (float) float.classList.add('facing');
      if (thrifty) load(card, true);
      const mine = !!own && own(e.target);
      // Caught on its way home, or leaning: from where it is.
      if (!mine) going++; else if (x || y) home();
      finger = { id: e.pointerId, mouse: e.pointerType === 'mouse', mine, target: e.target, x: e.screenX, y: e.screenY, x0: x, y0: y, trail: [], drag: false, side: false };
    });
    hear('pointermove', e => {
      const f = finger;
      if (!f || !e.isTrusted || e.pointerId !== f.id) return;
      const dx = e.screenX - f.x, dy = e.screenY - f.y;
      if (!f.drag) {
        // Sideways is settled at five points, up or down at eight: an iPhone
        // starts scrolling the page at ten, and from then on it keeps the
        // finger, whichever way it goes.
        const along = Math.abs(dx) >= Math.abs(dy);
        if (Math.hypot(dx, dy) < (along ? 5 : 8)) return;
        // The page's own finger: it is only kept from scrolling the page
        // under it, once it has set off along the line.
        if (f.mine) { f.side = f.side || along; return; }
        // Up or down, on a touch screen: the page is being scrolled.
        if (!f.mouse && !along) { finger = null; if (x || y) home(); return; }
        f.drag = true;
        f.k = pile.getBoundingClientRect().width / 402 || 1;
        f.held = [document.documentElement, f.target.ownerDocument.documentElement];
        f.held.forEach(root => root.classList.add('pile-held'));
        try { f.target.setPointerCapture(e.pointerId); } catch (err) { /* gone from the page */ }
        // Whatever the press had begun on the page is called off.
        const Cancel = (f.target.ownerDocument.defaultView || window).PointerEvent;
        f.target.dispatchEvent(new Cancel('pointercancel', { pointerId: e.pointerId, pointerType: e.pointerType, isPrimary: true, bubbles: true }));
      }
      x = f.x0 + dx / f.k;
      y = f.y0 + dy / f.k;
      f.trail.push([e.timeStamp, x, y]);
      while (f.trail.length > 2 && e.timeStamp - f.trail[0][0] > 90) f.trail.shift();
      lay();
      eat(e);
    });
    const drop = e => {
      const f = finger;
      if (!f || !e.isTrusted || e.pointerId !== f.id) return;
      if (e.type === 'lostpointercapture' && (!f.drag || e.target !== f.target)) return;
      finger = null;
      if (f.held) f.held.forEach(root => root.classList.remove('pile-held'));
      if (!f.drag) { if (x || y) home(); return; }
      eat(e);
      swallow = true;
      if (e.type !== 'pointerup') { home(); return; }
      const [t0, a, b] = f.trail[0], [t1, c, d] = f.trail[f.trail.length - 1];
      const dt = Math.max(e.timeStamp - t0, 8) / 1000;
      const vx = t1 > t0 ? (c - a) / dt : 0, vy = t1 > t0 ? (d - b) / dt : 0, fast = Math.hypot(vx, vy);
      const flung = fast > 220;
      if (Math.hypot(x, y) > 78 || fast > 620) away(flung ? vx : x, flung ? vy : y);
      else home();
    };
    ['pointerup', 'pointercancel', 'lostpointercapture'].forEach(type => hear(type, drop));
    hear('click', e => { if (swallow) { swallow = false; eat(e); } });
    hear('dragstart', e => e.preventDefault());
    const passes = !!own && card.c.m !== 'xy';
    on.addEventListener('touchmove', e => {
      if (finger && (finger.drag || finger.side) && e.cancelable) e.preventDefault();
      // A page that holds every touch on its drawing would hold the scroll.
      if (passes) e.stopImmediatePropagation();
    }, { capture: true, passive: false });
    if (passes) on.addEventListener('touchstart', e => e.stopImmediatePropagation(), { capture: true, passive: true });
  }

  // ── Around it ────────────────────────────────────────────────────────

  document.querySelectorAll('[data-pile-next]').forEach(b => b.addEventListener('click', () => { aloud = true; away(-1, -0.08); }));
  document.addEventListener('visibilitychange', look);

  deal();
  stand();
  // The pages wait for the site's own.
  const begin = () => { begun = true; look(); };
  if (document.readyState === 'complete') begin(); else window.addEventListener('load', begin);

  // In sight, the card in front is awake; on a touch screen the phone turns
  // to face whoever has come to it, and once it has it stands flat.
  let flat = 0;
  const met = shown => {
    insight = shown > 0.2;
    look();
    if (insight) { if (!leans) leanIn(9000); } else clearTimeout(leaning);
    if (!touch || !float) return;
    if (shown > 0.42) float.classList.add('facing');
    else if (shown < 0.12) float.classList.remove('facing');
    clearTimeout(flat);
    if (float.classList.contains('facing')) flat = setTimeout(() => float.classList.add('flat'), 1000);
    else float.classList.remove('flat');
  };
  if ('IntersectionObserver' in window) {
    new IntersectionObserver(entries => met(entries[entries.length - 1].intersectionRatio), { threshold: [0, 0.12, 0.21, 0.43, 0.6] }).observe(demo);
  } else met(1);
})();
