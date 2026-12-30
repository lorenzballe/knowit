// Astute card kit: the deck around the cards and the helpers every card uses.
// Each card registers what to do when it is shown: Kit.onShow[cardId] = () => { ... }.
//
// Two ways to run. Kit.deck() is the page of prototypes, several cards with arrows between them.
// Kit.single() is one card that fills its window: a free card, shown in the app inside the native
// card frame (the app speaks to it through window.Astute, astute-bridge.js), or opened in a browser
// and by tool/cards/card_check.cjs, which stand in for the app.
const Kit = (() => {
  const $ = id => document.getElementById(id);
  const has = () => typeof gsap !== 'undefined';
  // Reveal a hidden element (class "gone") with a short rise.
  // Shows an element, with a fade. A card that fades the same element in itself, as it shows it
  // (Kit.show('keep'); gsap.from('#keep', {opacity: 0})), used to meet this fade halfway: its
  // gsap.from took the kit's opacity 0 as where to end, and the box stood in its place invisible,
  // the drawing shrunk to make room for it — 154 cards of the bank. So the kit's own fade waits a
  // frame, out of sight, and runs only if the card has not started one of its own.
  const show = id => {
    const e = $(id); if (!e.classList.contains('gone')) return; e.classList.remove('gone');
    // On a card the app turns over, what comes with the answer is there when the back is: nothing fades in on it.
    if (!has() || calm() || (turns() && id === 'keep')) return;
    e.style.visibility = 'hidden';
    requestAnimationFrame(() => {
      e.style.visibility = '';
      if (!gsap.isTweening(e)) gsap.fromTo(e, {opacity: 0, y: 12}, {opacity: 1, y: 0, duration: .5, ease: 'power2.out'});
    });
    // Whatever fades meet on it, it ends in sight: a card whose own fade starts a frame or two
    // later (requestAnimationFrame(() => gsap.from('#keep', ...))) still took the kit's opacity 0
    // as where to end.
    setTimeout(() => {
      if (!e.classList.contains('gone') && !gsap.isTweening(e) && +getComputedStyle(e).opacity < .05) gsap.to(e, {opacity: 1, y: 0, duration: .3, ease: 'power2.out'});
    }, 1000);
  };
  const hide = id => $(id).classList.add('gone');
  // A canvas or an SVG sized to its real box, so drawings and text never stretch.
  const fitCanvas = cv => { const r = cv.getBoundingClientRect(), W = Math.max(1, r.width), H = Math.max(1, r.height); cv.width = W * devicePixelRatio; cv.height = H * devicePixelRatio; const x = cv.getContext('2d'); x.setTransform(devicePixelRatio, 0, 0, devicePixelRatio, 0, 0); watchFit(cv, W, H); return {x, W, H}; };
  // A drawing fitted once and then given another room (the answer coming in, not the window) is drawn again
  // by the card's own onShow, as a resize draws it: else it is shown shrunk whole, labels and all.
  // A page that watches its own room (its own ResizeObserver) draws itself again; the kit leaves it to it.
  let refitQueued = false, pageWatches = false; const fitted = new WeakMap();
  const RO = typeof ResizeObserver === 'undefined' ? null : ResizeObserver;
  if (RO) window.ResizeObserver = class extends RO { constructor(...a) { super(...a); pageWatches = true; refit && refit.disconnect(); } };
  const refit = !RO ? null : new RO(es => {
    if (pageWatches) return;
    const moved = es.filter(e => { const was = fitted.get(e.target), r = e.contentRect; return was && r.width > 1 && r.height > 1 && (Math.abs(r.width - was[0]) > 2 || Math.abs(r.height - was[1]) > 2); });
    if (!moved.length || refitQueued) return;
    // A drawing whose box follows what is drawn in it would chase itself: after a few it is left as it is.
    for (const e of moved) { const was = fitted.get(e.target); if (++was[2] > 3) { refit.unobserve(e.target); return; } }
    refitQueued = true; setTimeout(() => { refitQueued = false; const c = document.querySelector('.card'); c && onShow[c.id]?.(); }, 30);
  });
  const watchFit = (e, W, H) => { const was = fitted.get(e); fitted.set(e, [W, H, was ? was[2] : 0]); if (refit && !pageWatches && !e.dataset.kitRefit) { e.dataset.kitRefit = 1; refit.observe(e); } };
  const fitSvg = svg => { const r = svg.getBoundingClientRect(), W = Math.max(1, r.width), H = Math.max(1, r.height); svg.setAttribute('viewBox', `0 0 ${W} ${H}`); watchFit(svg, W, H); return {W, H, f: Math.max(10, Math.min(H / 18, W / 22))}; };
  const mk = (tag, attrs, parent) => { const e = document.createElementNS('http://www.w3.org/2000/svg', tag); for (const k in attrs) e.setAttribute(k, attrs[k]); parent && parent.appendChild(e); return e; };
  // Seeded randomness, so a card looks the same on every phone.
  let seed = 7; const rnd = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
  const gauss = () => { let u = 0, v = 0; while (!u) u = rnd(); while (!v) v = rnd(); return Math.sqrt(-2 * Math.log(u)) * Math.cos(2 * Math.PI * v); };
  // Kit.play[cardId] = async () => {...} plays the card through (taps, drags) so the checker can photograph the end state too.
  // Kit.onEnter[cardId] runs when the card is first in front of the reader: in the app that can be well after it was drawn.
  const onShow = {}, onHide = {}, play = {}, onEnter = {};
  function deck() {
    const cards = [...document.querySelectorAll('.card')]; let at = 0; const dots = $('dots');
    if (dots) cards.forEach(() => dots.appendChild(document.createElement('span')));
    function go(i) { onHide[cards[at].id]?.(); at = (i + cards.length) % cards.length; cards.forEach((c, k) => c.classList.toggle('on', k === at)); if (dots) [...dots.children].forEach((d, k) => d.classList.toggle('on', k <= at)); if ($('kind')) $('kind').textContent = (at + 1) + ' / ' + cards.length + ' · ' + (cards[at].dataset.kind || ''); if (has()) gsap.fromTo(cards[at], {opacity: 0, scale: .985}, {opacity: 1, scale: 1, duration: .45, ease: 'power3.out'}); requestAnimationFrame(() => { onShow[cards[at].id]?.(); onEnter[cards[at].id]?.(); }); }
    $('prev') && ($('prev').onclick = () => go(at - 1)); $('next') && ($('next').onclick = () => go(at + 1));
    addEventListener('keydown', e => { if (e.target.tagName === 'INPUT') return; if (e.key === 'ArrowRight') go(at + 1); if (e.key === 'ArrowLeft') go(at - 1); });
    addEventListener('resize', () => onShow[cards[at].id]?.());
    go(0); return go;
  }

  // ---------- one card, in the app or standing in for it ----------

  // The subjects as the app draws them (lib/data/topics.dart, lib/data/subject_icons.dart; a test in
  // test/web/ keeps the two in step): name, colour, ink, edge, mark. In the app the same come in
  // Astute.env.subject, the name in the reader's language.
  const SUBJECTS = {
    thinking: ['Thinking', '#F2F1EC', '#10100c', '#8f8d84', 'M9 18h6 M10 21h4 M12 3a6 6 0 0 0-3.5 10.9c.6.5 1 1.3 1 2.1h5c0-.8.4-1.6 1-2.1A6 6 0 0 0 12 3z'],
    economics: ['Economics', '#FFE600', '#10100c', '#9c8d00', 'M3 17l6-6 4 4 8-8 M15 7h6v6'],
    sport: ['Sport', '#A6FF00', '#10100c', '#5f9400', 'M7 4h10v4a5 5 0 0 1-10 0V4z M7 5H4.42v2a3 3 0 0 0 3 3 M17 5h2.58v2a3 3 0 0 1-3 3 M12 13v4 M9 20h6l-1-3h-4z'],
    nature: ['Nature', '#00D451', '#10100c', '#007a2f', 'M6 18C6 10 12 4 20 4c0 8-6 14-14 14z M4 20L15 9'],
    science: ['Science', '#00E5A0', '#10100c', '#00835b', 'M9 3h6 M10 3v6l-5.54 8.95A2 2 0 0 0 6.16 21h11.68a2 2 0 0 0 1.7-3.05L14 9V3 M6.29 15h11.42'],
    maths: ['Maths', '#0E9A70', '#ffffff', '#085941', 'M4.5 8c1.2-1.6 2.6-2.4 4.6-2.4H19.5 M9.4 5.6c0 5.2-.9 9.9-3.4 13.4 M15 5.6v10.9c0 1.6.7 2.4 2 2.4.9 0 1.5-.4 1.8-1.2'],
    language: ['Language', '#00D9D9', '#10100c', '#007f80', 'M4 6a2 2 0 0 1 2-2h12a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H9l-5 4V6z M9 13l3-6 3 6 M10 11h4'],
    technology: ['Technology', '#00A6FF', '#10100c', '#005e91', 'M7 5h10a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2z M10 9h4a1 1 0 0 1 1 1v4a1 1 0 0 1-1 1h-4a1 1 0 0 1-1-1v-4a1 1 0 0 1 1-1z M9 5V3 M15 5V3 M9 21v-2 M15 21v-2 M5 9H3 M5 15H3 M21 9h-2 M21 15h-2'],
    space: ['Space', '#2B5CFF', '#ffffff', '#152f8f', 'M12 5.5a6.5 6.5 0 1 0 0 13 6.5 6.5 0 1 0 0-13z M15.48 6.51A10.5 3.6 -30 1 1 5.51 12.27'],
    philosophy: ['Philosophy', '#4C6FFF', '#ffffff', '#2a3fa3', 'M3 9h18L12 3 3 9z M5.5 9v12 M9.83 9v12 M14.17 9v12 M18.5 9v12 M3 21h18'],
    cinema: ['Cinema', '#6E3AFF', '#ffffff', '#3d1e99', 'M3 9h18v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V9z M3 9V6a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2v3 M8 4l-2 5 M13 4l-2 5 M18 4l-2 5'],
    psychology: ['Psychology', '#9B5CFF', '#ffffff', '#5a2ea6', 'M20 11a8 8 0 1 0-4 6.93V21 M12 8a3 3 0 1 0 2.12 5.12'],
    music: ['Music', '#C13AFF', '#ffffff', '#6e1a99', 'M9.5 17.75V5.75l10-2v12 M9.5 17.75a2.5 2.5 0 1 1-5 0 2.5 2.5 0 0 1 5 0z M19.5 15.75a2.5 2.5 0 1 1-5 0 2.5 2.5 0 0 1 5 0z M9.5 8.75l10-2'],
    weird_facts: ['Weird facts', '#E040FB', '#ffffff', '#82208f', 'M10 6.5l1.9 5.1 5.1 1.9-5.1 1.9-1.9 5.1-1.9-5.1-5.1-1.9 5.1-1.9z M18.5 3.5l.65 1.85 1.85.65-1.85.65-.65 1.85-.65-1.85-1.85-.65 1.85-.65z'],
    art: ['Art', '#FF00A8', '#ffffff', '#990066', 'M12 3a9 9 0 1 0 0 18 2 2 0 0 0 1.6-3.2 2 2 0 0 1 1.6-3.2H18a3 3 0 0 0 3-3c0-4.9-4-8.6-9-8.6z M6.83 13.88h.01 M7.02 9.68h.01 M10.12 6.83h.01 M14.32 7.02h.01'],
    pop_culture: ['Pop culture', '#FF3D7F', '#ffffff', '#a3204d', 'M12 3.86l2.65 5.36 5.91.86-4.28 4.17 1.01 5.89L12 17.36l-5.29 2.78 1.01-5.89-4.28-4.17 5.91-.86z'],
    human_body: ['Human body', '#FF2D5F', '#ffffff', '#9e1638', 'M12 19.63s-8-5.25-8-10.74A4.57 4.57 0 0 1 12 5.92a4.57 4.57 0 0 1 8 2.97c0 5.49-8 10.74-8 10.74z'],
    medicine: ['Medicine', '#FF3B30', '#ffffff', '#9e1c14', 'M11 3h2a1 1 0 0 1 1 1v6h6a1 1 0 0 1 1 1v2a1 1 0 0 1-1 1h-6v6a1 1 0 0 1-1 1h-2a1 1 0 0 1-1-1v-6H4a1 1 0 0 1-1-1v-2a1 1 0 0 1 1-1h6V4a1 1 0 0 1 1-1z'],
    food: ['Food', '#FF7A1A', '#10100c', '#a3470a', 'M6 3v7a2 2 0 0 0 4 0V3 M8 12v9 M18 3v18 M18 3c-2.5 1.5-3.5 4.5-3.5 7.5a1.5 1.5 0 0 0 1.5 1.5H18'],
    history: ['History', '#FFB000', '#10100c', '#a06c00', 'M5 3h14 M5 21h14 M7 3c0 6 10 12 10 18 M17 3c0 6-10 12-10 18'],
    life: ['Life', '#FFC49B', '#10100c', '#a8714a', 'M12 21v-9 M12 12c0-4 3-6 7-6 0 4-3 6-7 6z M12 15c0-3-2.5-5-6-5 0 3 2.5 5 6 5z']
  };
  const bridge = () => (typeof window !== 'undefined' && window.Astute) || null;
  // What the app says about where the card is shown. Standing alone, a dark phone that plays sound.
  const env = () => Object.assign({theme: 'dark', lang: 'en', calm: matchMedia('(prefers-reduced-motion: reduce)').matches, sound: true, touch: 'taps', platform: 'browser', corner: null}, bridge() ? bridge().env : {});
  const calm = () => env().calm;
  let card = null, shown = false, isReady = false, answered = null;

  // The clock waits for the reader. In the app the next card is drawn while the reader is still on
  // this one, so its first frame is ready the moment it comes up; but anything that moves would have
  // moved for nobody. After the first frame GSAP's timeline, CSS animations and requestAnimationFrame
  // (held by the bridge, which runs before any library can keep its own copy) all stand still until
  // the app says the card is in front of the reader, and again whenever it leaves.
  const nativeFrame = fn => (bridge() ? bridge().frame : window.requestAnimationFrame)(fn);
  let holding = false;
  function hold() { if (holding || !bridge()) return; holding = true; if (has()) gsap.globalTimeline.pause(); document.documentElement.classList.add('kit-held'); bridge().hold(); }
  function release() { if (!holding) return; holding = false; if (has()) gsap.globalTimeline.resume(); document.documentElement.classList.remove('kit-held'); bridge().release(); }

  // A tap the page did nothing with turns the card over, as a tap on a native card does. Anything a
  // finger is meant to press (a button, a link, something drawn with a pointer cursor or held with
  // touch-action:none, or marked data-tap) keeps its tap.
  const PRESSABLE = 'a,button,input,select,textarea,label,summary,[role=button],[role=link],[role=slider],[role=checkbox],[role=radio],[role=tab],[data-tap],[onclick]';
  const TOUCHED = new Set(['pointer', 'grab', 'grabbing', 'move', 'crosshair', 'ew-resize', 'ns-resize', 'col-resize', 'row-resize', 'text']);
  function pressable(el) {
    for (; el && el.nodeType === 1 && el !== document.body; el = el.parentElement) {
      if (el.matches(PRESSABLE)) return true;
      const s = getComputedStyle(el);
      if (TOUCHED.has(s.cursor) || s.touchAction === 'none') return true;
      if (el.classList.contains('card')) return false;
    }
    return false;
  }

  // Where the page wants every touch, for a card that declares touch "drags": whatever is marked
  // data-drag, and whatever holds the finger itself (touch-action:none). The app gives a touch that
  // starts there to the page, and keeps every other drag for throwing the card.
  let lastZones = '';
  function zones() {
    if (env().touch !== 'drags' || !card) return;
    const rects = [];
    for (const el of card.querySelectorAll('*')) {
      if (el.closest('svg') && el.tagName.toLowerCase() !== 'svg') continue;
      if (!el.hasAttribute('data-drag') && getComputedStyle(el).touchAction !== 'none') continue;
      if (el.closest('.gone') || el.getAttribute('data-drag') === 'off') continue;
      const s = getComputedStyle(el); if (s.display === 'none' || s.visibility === 'hidden') continue;
      const b = el.getBoundingClientRect(); if (b.width < 1 || b.height < 1) continue;
      rects.push([Math.round(b.left), Math.round(b.top), Math.round(b.width), Math.round(b.height)]);
    }
    const key = JSON.stringify(rects); if (key === lastZones) return; lastZones = key;
    bridge() ? bridge().zones(rects) : (Kit.zoneRects = rects);
  }
  let zonesQueued = false;
  const zonesSoon = () => { if (zonesQueued) return; zonesQueued = true; nativeFrame(() => { zonesQueued = false; zones(); }); };

  // On the web build the card is an iframe, and the app never sees a finger on it: a drag that is
  // not the page's own is handed out to the app, which throws the card with it.
  function forwardPans() {
    let pan = null;
    const inZone = e => { const r = JSON.parse(lastZones || '[]'); return r.some(([x, y, w, h]) => e.clientX >= x && e.clientX <= x + w && e.clientY >= y && e.clientY <= y + h); };
    addEventListener('pointerdown', e => { pan = inZone(e) ? null : {id: e.pointerId, x: e.screenX, y: e.screenY, lx: e.screenX, ly: e.screenY, on: false, trail: [[e.timeStamp, e.screenX, e.screenY]]}; }, true);
    addEventListener('pointermove', e => {
      if (!pan || e.pointerId !== pan.id) return;
      if (!pan.on && Math.hypot(e.screenX - pan.x, e.screenY - pan.y) > 8) { pan.on = true; bridge().send({t: 'pan', phase: 'start'}); }
      if (!pan.on) return;
      e.preventDefault();
      bridge().send({t: 'pan', phase: 'update', dx: e.screenX - pan.lx, dy: e.screenY - pan.ly});
      pan.lx = e.screenX; pan.ly = e.screenY; pan.trail.push([e.timeStamp, e.screenX, e.screenY]); if (pan.trail.length > 8) pan.trail.shift();
    }, {capture: true, passive: false});
    const end = e => {
      if (!pan || e.pointerId !== pan.id) return;
      if (pan.on) {
        const [t0, x0, y0] = pan.trail[0], dt = Math.max(1, e.timeStamp - t0) / 1000;
        bridge().send({t: 'pan', phase: 'end', vx: (e.screenX - x0) / dt, vy: (e.screenY - y0) / dt});
        // the click a drag ends on is not a tap
        addEventListener('click', ev => { ev.stopPropagation(); ev.preventDefault(); }, {capture: true, once: true});
      }
      pan = null;
    };
    addEventListener('pointerup', end, true); addEventListener('pointercancel', end, true);
  }

  // A hard card ringed (env.hard, every hard card in the app from November 2026; lib/widgets/hard_ring.dart): the page
  // draws itself in the colours the app says in place of its subject's — its ground (c), its ink (k: the drawing,
  // the subject's name, what it asks), its question's ink (q) — and the app draws the ring (edge) round it, as
  // Explore's shelf of the hardest draws those cards. The page's own colours are kept, and given back when the app
  // stops saying so. Without env.hard nothing here runs, and every page draws as it always has. A page draws in
  // var(--k), var(--c) and var(--edge), read as it paints; a colour of its own that would not read on the ring's
  // ground it lights up, or takes down, under .kit-hard[data-theme=dark] or [data-theme=light] (both on <html>).
  const HARD_VARS = ['--c', '--k', '--edge'];
  function ring(h) {
    const st = card.style, root = document.documentElement;
    if (h && h.c && h.k) {
      if (card.dataset.kitOwn === undefined) card.dataset.kitOwn = JSON.stringify(HARD_VARS.map(v => st.getPropertyValue(v)));
      st.setProperty('--c', h.c); st.setProperty('--k', h.k); st.setProperty('--edge', h.edge || h.k);
      root.style.setProperty('--kit-q', h.q || h.k);
      root.classList.add('kit-hard');
    } else if (card.dataset.kitOwn !== undefined) {
      const own = JSON.parse(card.dataset.kitOwn); delete card.dataset.kitOwn;
      HARD_VARS.forEach((v, i) => own[i] ? st.setProperty(v, own[i]) : st.removeProperty(v));
      root.style.removeProperty('--kit-q');
      root.classList.remove('kit-hard');
    }
  }

  // The card's ground, its subject's mark and name, and in the app the line and the chip a native
  // card carries under its head.
  function dress() {
    const e = env(), key = (e.subject && e.subject.key) || card.dataset.topic || '', own = SUBJECTS[key];
    const s = Object.assign(own ? {key, name: own[0], c: own[1], k: own[2], edge: own[3], icon: own[4]} : {}, e.subject || {});
    if (!s.c) return;
    const st = card.style;
    ring(null);
    if (!st.getPropertyValue('--c')) { st.setProperty('--c', s.c); st.setProperty('--k', s.k); st.setProperty('--edge', s.edge); }
    if (e.hard) ring(e.hard);
    document.documentElement.style.setProperty('--ground', st.getPropertyValue('--c') || s.c);
    const label = card.querySelector('.label');
    if (!label) return;
    const svg = label.querySelector('svg');
    if (svg && !svg.childElementCount && s.icon) { svg.setAttribute('viewBox', '0 0 24 24'); svg.setAttribute('aria-hidden', 'true'); mk('path', {d: s.icon, fill: 'none', stroke: 'currentColor', 'stroke-width': 1.9, 'stroke-linecap': 'round', 'stroke-linejoin': 'round'}, svg); }
    // A card read back (env.past: right, wrong, said, skipped): the line under the head says how it went, as a
    // native card says it over its question, marked with a tick, a soft cross or a turn. From December 2026.
    const name = label.querySelector('.t'); if (name && s.name) name.textContent = s.name;
    label.querySelector('.kit-chip')?.remove(); label.querySelector('.kit-hard-tag')?.remove(); card.querySelector('.kit-note')?.remove();
    if (e.chip && name) { const c = document.createElement('span'); c.className = 'kit-chip'; c.textContent = e.chip; name.after(c); }
    if (e.hard && e.hard.label && name) { const t = document.createElement('span'); t.className = 'kit-hard-tag'; t.textContent = e.hard.label; name.after(t); }
    // Answered again here, the card no longer says how it went the last time: "You got it" over "wrong" (the owner, 21
    // December 2026).
    if (e.note && !(e.past && answered)) { const n = document.createElement('p'); n.className = 'kit-note'; if (e.past) n.classList.add('kit-past', 'kit-past-' + e.past); else if (bridge() && bridge().why) n.classList.add('kit-why'); n.textContent = e.note; label.after(n); }
    fitLabel();
  }
  // The page's own tag gives way when the subject's name and the app's chip leave it no room.
  function fitLabel() {
    const label = card && card.querySelector('.label'), tag = label && label.querySelector('.tag');
    if (!tag) return;
    tag.style.display = '';
    if (label.scrollWidth > label.clientWidth + 1) tag.style.display = 'none';
  }
  function apply() {
    const e = env(), root = document.documentElement;
    root.classList.toggle('kit-calm', !!e.calm);
    root.dataset.theme = e.theme; root.dataset.platform = e.platform;
    const c = e.corner; root.style.setProperty('--kit-corner-w', c ? c.w + 'px' : '0px'); root.style.setProperty('--kit-corner-h', c ? c.h + 'px' : '0px');
    // How strongly a white card's small prints are set, when the app says (from December 2026).
    if (e.small > 0) root.style.setProperty('--kit-small', String(e.small));
    if (!card) return;
    // A drawing reads its colours as it draws: ringed or given back, it is drawn again in them.
    const was = card.style.getPropertyValue('--c');
    dress();
    if (isReady && card.style.getPropertyValue('--c') !== was) onShow[card.id]?.();
  }

  // A video is cited by its channel, not by a title that can run to a sentence: "Source · Veritasium,
  // “Spinning Tube Trick Explained” (YouTube, 2012)." reads "Source · Veritasium, YouTube, 2012.", the
  // full stop most pages end it on kept. Go deeper keeps the whole citation (lib/models/pill.dart,
  // shortSource, does the same on a native card). A page that writes its video in another form is held to
  // the same by the bank's gate (tool/cards/check.py, check_shown_source), which reads what this cannot.
  function shortSources() {
    document.querySelectorAll('.foot .src').forEach(el => {
      const m = el.textContent.match(/^(.*?·\s*)?([^,“”·]+?),\s*“.*”\s*\(YouTube(?:,\s*(\d{4}))?\)(\.?)\s*$/);
      if (m) el.textContent = (m[1] || '') + m[2].trim() + ', YouTube' + (m[3] ? ', ' + m[3] : '') + m[4];
    });
  }

  // In the app the source is the way into Go deeper, and says so (lib/widgets/source_foot.dart sets a native card
  // the same way). Go deeper's name leads, firmer, with a chevron; the source follows, quieter, without the
  // "Source ·" the page wrote before it, for what follows is plainly where the facts come from. A tap on any of it is
  // a tap on the source (the listener below), and says deeper. Standing alone, with no Go deeper to open, the source
  // stays as the page wrote it.
  // The app says how (env.foot, the native card's way: line, the two run together; stack, the name on a line of its
  // own over the source; pill, the name in a small pill of the card's wash; links, the name a size up as on stack)
  // and Go deeper's name in the reader's language (env.deeper); where it does not (the pictures, the checker), the
  // two run together, in English.
  // Why this card (env.why, its name, sent on a card of the day only) is beside it with line, pill and links: under
  // the source on a line, a second, outlined pill on pill, a second door in plain words on Go deeper's own line on
  // links; the source then under the two doors. The foot's last row stands beside the native save and share, as tall
  // as reaches past them; what is above it has the card's whole width. A tap on it says why. With stack the app says
  // why on the front instead, as the line under the head (env.note). From November 2026.
  const FOOT = 'line', DEEPER = 'Go deeper';
  function deeperFoot() {
    if (!bridge() || !bridge().deeper) return;
    // A picture of the card (env.preview: the finished day's shelf, the saved and liked shelves, Explore's feed,
    // tool/cards/thumbs.cjs) is not the card played: Go deeper and the source wait for the card itself, and the foot
    // says what a native card's picture says there, Tap to flip, in the same small capitals (today_done_view.dart).
    if (env().preview) {
      document.documentElement.classList.add('kit-preview');
      document.querySelectorAll('.foot').forEach(foot => {
        let flip = foot.querySelector(':scope > .kit-flip');
        if (!flip) { flip = document.createElement('span'); flip.className = 'kit-flip'; foot.prepend(flip); }
        flip.textContent = env().flip || tr('TAP TO FLIP');
      });
      // A page of two faces whose foot is on its back alone said it on the back's picture and not on the front's
      // (68 pages, December 2026): the front is given a foot of its own for the picture.
      document.querySelectorAll('.card .face.front').forEach(face => {
        if (face.querySelector('.foot')) return;
        const foot = document.createElement('div'), flip = document.createElement('span');
        foot.className = 'foot'; foot.style.marginTop = 'auto'; foot.style.flex = 'none'; flip.className = 'kit-flip'; flip.textContent = env().flip || tr('TAP TO FLIP');
        foot.appendChild(flip); face.appendChild(foot);
      });
      return;
    }
    const e = env(), style = e.foot || FOOT, lead = e.deeper || DEEPER;
    const why = style === 'stack' || !bridge().why ? null : e.why || null;
    if (!['line', 'stack', 'pill', 'links'].includes(style)) return;
    document.querySelectorAll('.foot .src').forEach(el => {
      let go = el.querySelector(':scope > .kit-go'), from = el.querySelector(':scope > .kit-from');
      if (!go) {
        // The page's own words, moved whole into the source's part: the first loses "Source · ", the last its full
        // stop, and a year ending them stays on the line of the word before it ("YouTube, 2021").
        from = document.createElement('span'); from.className = 'kit-from';
        while (el.firstChild) from.appendChild(el.firstChild);
        const texts = []; const walk = document.createTreeWalker(from, NodeFilter.SHOW_TEXT);
        for (let n = walk.nextNode(); n; n = walk.nextNode()) if (n.textContent.trim()) texts.push(n);
        if (!texts.length) { el.appendChild(from); return; }
        texts[0].textContent = texts[0].textContent.replace(/^\s*Sources?\s*·\s*/, '');
        const last = texts[texts.length - 1];
        last.textContent = last.textContent.replace(/\.\s*$/, '').replace(/,\s+(\d{4})$/, ',\u00a0$1');
        go = document.createElement('span'); go.className = 'kit-go';
        el.append(go, from);
      }
      go.textContent = lead;
      el.classList.remove('kit-line', 'kit-stack', 'kit-pill', 'kit-links', 'kit-with-why', 'kit-flat'); el.classList.add('kit-door', 'kit-' + style);
      // From here the foot is the kit's to lay out (kit-foot): whatever a page set for it, the corner is kept once,
      // by the kit, as on a native card.
      const foot = el.closest('.foot');
      foot.classList.add('kit-foot');
      foot.querySelectorAll('.kit-why-door, .kit-gap').forEach(d => d.remove());
      foot.classList.remove('kit-short', 'kit-bare', 'kit-across');
      foot.classList.toggle('kit-two', !!why);
      if (!why) return;
      el.classList.add('kit-with-why');
      const door = document.createElement('span'); door.className = 'kit-why-door'; door.textContent = why;
      door.setAttribute('role', 'button');
      if (besideGo(el)) el.insertBefore(door, from); else foot.appendChild(door);
    });
    fitFoot();
  }
  // Where Why this card stands beside Go deeper, before the source (pill, links), rather than on a row of its own.
  const besideGo = src => src.classList.contains('kit-pill') || src.classList.contains('kit-links');
  // Why this card on a row of its own costs the back a line. On a back with no line to give the row goes (kit-short):
  // Why this card follows the source on Go deeper's line, and the whole foot keeps to the side of the save and share,
  // as a native card's does, as high as the source alone always was. A card as short as a 375 by 667 phone's (475
  // high: every page was drawn to fit it under a foot one row high) has no line to give, whatever is on it; nor has
  // one whose column runs past it. Looked at again whenever the page changes.
  const SHORT_CARD = 500;
  const TOLD = 130;   // a drawing lower than this, on such a phone, has the question's room (fitTight)
  // The most lines a source takes at the foot (lib/widgets/reveal_body.dart, _Foot.sourceLines). Squeezed beside the
  // save and share it once ran to eight, a column of its own (the owner, on build 5): a source that would take more
  // there is set across the card's width, the row under it left to the save and share (kit-across), as a native card
  // sets it (_Foot.acrossOf).
  const SOURCE_LINES = 2;
  // How many lines what is inside [el] is set on.
  const linesOf = el => {
    const range = document.createRange(); range.selectNodeContents(el);
    const tops = [];
    for (const b of range.getClientRects()) if (b.width >= 1 && b.height >= 1 && !tops.some(t => Math.abs(t - b.top) < b.height / 2)) tops.push(b.top);
    return tops.length;
  };
  // What of a foot is set beside the save and share, where it is the source: the whole line where Go deeper's name
  // shares its paragraph (line, or links run together), else the source's own words; nothing on a line with Why this
  // card, which holds that row while the line has the card's width.
  const besideOf = f => {
    const src = f.querySelector(':scope > .src.kit-door'); if (!src) return null;
    if (f.classList.contains('kit-two')) return besideGo(src) ? src.querySelector(':scope > .kit-from') : null;
    return src.classList.contains('kit-line') || src.classList.contains('kit-flat') ? src : src.querySelector(':scope > .kit-from');
  };
  let watching = null, footQueued = false;
  // An answer that leaves the drawing a strip (under a quarter of the card) sets its rows closer (kit-tight), once
  // for as long as the line to keep shows: the drawing gets back the room the gaps and the keep's label took. On a
  // small phone, where that still leaves it too low for its own words to be read, the question steps aside as well
  // (kit-told): it has been read, and answered.
  function fitTight() {
    const inn = card && card.querySelector('.in'); if (!inn) return;
    const keep = inn.querySelector(':scope > .keep'), on = !!keep && !keep.classList.contains('gone');
    if (!on) { inn.classList.remove('kit-tight', 'kit-told'); return; }
    if (inn.classList.contains('kit-tight')) return;
    const pics = [...inn.querySelectorAll('svg, canvas')].filter(e => !e.closest(innerHeight < SHORT_CARD ? '.gone, .foot, .label' : '.gone, .foot, .label, .grade, .react, .kit-note') && !e.parentElement.closest('svg'));
    const tall = () => Math.max(0, ...pics.map(e => e.getBoundingClientRect().height)), h = tall();
    const small = innerHeight < SHORT_CARD;
    if (h && h < Math.max(inn.clientHeight * .25, small ? TOLD : 0)) inn.classList.add('kit-tight');
    if (h && small && tall() < TOLD) inn.classList.add('kit-told');
  }
  function fitFoot() {
    fitTight();
    const inn = card && card.querySelector('.in'), doors = [...document.querySelectorAll('.foot.kit-foot')];
    if (!inn || !doors.length) return;
    const feet = doors.filter(f => f.classList.contains('kit-two')), lone = doors.filter(f => !f.classList.contains('kit-two'));
    const over = () => inn.scrollHeight > inn.clientHeight + 1, short = innerHeight < SHORT_CARD;
    // Short, the door follows the source; else it is the row beside the save and share, or the second pill. Between
    // the source and the door, a space a line may break at (kit-gap): a door with no room left on the source's last
    // line starts the next one, at its start, rather than running on under the save and share.
    const shorten = on => feet.forEach(f => {
      f.classList.toggle('kit-short', on); f.classList.remove('kit-bare');
      if (on) f.classList.remove('kit-across');
      const src = f.querySelector('.src.kit-door'), door = f.querySelector('.kit-why-door');
      if (!src || !door) return;
      f.querySelectorAll('.kit-gap').forEach(g => g.remove());
      if (on) { const gap = document.createElement('span'); gap.className = 'kit-gap'; gap.textContent = ' '; src.append(gap, door); }
      else if (besideGo(src)) src.insertBefore(door, src.querySelector(':scope > .kit-from'));
      else f.appendChild(door);
    });
    // Every foot in its full form first, the source beside the save and share.
    shorten(false);
    doors.forEach(f => f.classList.remove('kit-across', 'kit-bare'));
    // Links on a card with no Why this card to open: Go deeper's name on a line of its own over the source, a line more
    // than the source alone. On a back short of room they run together, as a line sets them (kit-flat), as on a
    // native card.
    const flat = lone.map(f => f.querySelector(':scope > .src.kit-links')).filter(Boolean);
    flat.forEach(s => s.classList.remove('kit-flat'));
    if (flat.length && (short || over())) flat.forEach(s => s.classList.add('kit-flat'));
    // A source past its two lines beside the save and share goes across the card's width.
    doors.forEach(f => { const part = besideOf(f); if (part && linesOf(part) > SOURCE_LINES) f.classList.add('kit-across'); });
    if (feet.length && (short || over())) shorten(true);
    // A foot with no Why this card, set across, on a page with no room for the row it takes: its source's words give
    // way, Go deeper alone opening on them, as the last a foot gives.
    lone.forEach(f => { if (f.classList.contains('kit-across') && over()) { f.classList.remove('kit-across'); f.classList.add('kit-bare'); } });
    // The last a short back's foot gives (kit-bare): the source's words, where with them it would be taller than the
    // row beside the save and share that every page was drawn to leave it. The two doors stand alone, and Go deeper
    // opens on the source, as on a native card (lib/widgets/reveal_body.dart, _FootForm.doors).
    const row = (env().corner || {}).h || 0;
    if (row) feet.forEach(f => {
      const src = f.querySelector('.src.kit-door');
      if (f.classList.contains('kit-short') && src && src.getBoundingClientRect().height > row + 1) f.classList.add('kit-bare');
    });
    // What this changed is the foot's own doing, not the page's: nothing to look at again for it.
    if (watching) watching.takeRecords();
  }
  const footSoon = () => { if (footQueued) return; footQueued = true; nativeFrame(() => { footQueued = false; fitFoot(); }); };

  // The turn. Most cards answer on the face they ask on: the line to keep comes out (.keep loses .gone), or the
  // back takes the front's place (.turn.over). An app that turns a page's card (env.turns) turns it then, as it turns
  // a card in words: what the answer changed on the page is undone before it is ever painted, the app is told to turn
  // the card, and at its edge it says so ('half') and the answer is put in. A tap then turns it to its question and
  // back again. Told nothing, the page puts the answer in by itself. From December 2026.
  const turns = () => !!bridge() && env().turns === true;
  const TURN_WAIT = 700;
  let answerSeen = false, faces = null, atBack = false, midTurn = null, turnTimer = 0, seeing = null, pressedAt = null;
  const tokens = v => new Set((v || '').split(/\s+/).filter(Boolean));
  const onBack = () => !!card.querySelector('.turn.over') || [...card.querySelectorAll('.keep')].some(k => !k.classList.contains('gone') && !k.closest('.turn'));
  const wear = (list, back) => { for (const {e, add, cut} of list) { e.classList.remove(...(back ? cut : add)); e.classList.add(...(back ? add : cut)); } seeing.takeRecords(); };
  function edge() {
    if (!midTurn) return;
    clearTimeout(turnTimer);
    const {list, back} = midTurn; midTurn = null; atBack = answerSeen = back; wear(list, back); footSoon(); zonesSoon();
  }
  function turnTo(list, back) {
    midTurn = {list, back};
    turnTimer = setTimeout(edge, TURN_WAIT);
    bridge().send({t: 'turn'});
  }
  function changed(records) {
    const now = onBack();
    if (midTurn || now === answerSeen) return;
    answerSeen = now;
    // A page that starts again has its answer put away with no turn of ours to undo.
    if (!now) { faces = null; atBack = false; return; }
    if (!shown) return;
    const first = new Map();
    for (const r of records) if (!first.has(r.target)) first.set(r.target, r.oldValue);
    const list = [];
    for (const [e, was] of first) {
      const a = tokens(was), b = tokens(e.getAttribute('class')), add = [...b].filter(x => !a.has(x)), cut = [...a].filter(x => !b.has(x));
      if (add.length || cut.length) list.push({e, add, cut});
    }
    if (!list.length) return;
    faces = list; wear(list, false); turnTo(list, true);
  }
  function watchTurn() {
    if (!turns()) return;
    document.documentElement.classList.add('kit-turns');
    answerSeen = onBack();
    seeing = new MutationObserver(changed);
    seeing.observe(card, {subtree: true, attributes: true, attributeOldValue: true, attributeFilter: ['class']});
    document.addEventListener('pointerdown', e => { pressedAt = [e.clientX, e.clientY]; }, true);
  }
  // A tap once the card has answered: anywhere but on something to press. A drawing that is dragged is not pressed.
  function turnTap(e) {
    if (!faces || midTurn || !pressedAt || Math.hypot(e.clientX - pressedAt[0], e.clientY - pressedAt[1]) > 8) return false;
    const held = e.target.closest('[data-drag],canvas');
    if (pressable(e.target) && !(held && !e.target.closest('a,button,[data-tap],[onclick]'))) return false;
    haptic('selection'); turnTo(faces, !atBack);
    return true;
  }

  function single() {
    card = document.querySelector('.card');
    if (!card) return;
    const root = document.documentElement, app = !!bridge();
    root.classList.add('kit-single'); if (app) root.classList.add('kit-app');
    card.classList.add('on');
    shortSources();
    deeperFoot();
    apply();
    if (app) {
      bridge().on(msg => {
        if (msg.t === 'env') { apply(); deeperFoot(); localize(); zonesSoon(); Kit.onEnv?.(env()); }
        else if (msg.t === 'show') enter();
        else if (msg.t === 'half') edge();
        else if (msg.t === 'hide') { shown && onHide[card.id]?.(); hold(); }
      });
      document.addEventListener('click', e => { if (e.defaultPrevented || turnTap(e)) return; if (!pressable(e.target)) bridge().tap(); });
      watchTurn();
      // A finger on the page is the surest sign its card is in front of the reader: a page left held
      // still (a 'show' the app never got to say) starts its clock at the touch, so what a choice
      // brings on (the next row, the answer) never waits on a stopped clock, the choices looking
      // live and answering nothing.
      document.addEventListener('pointerdown', e => { if (e.isTrusted && holding) enter(); }, true);
      if (env().platform === 'web') forwardPans();
    }
    new MutationObserver(zonesSoon).observe(card, {subtree: true, childList: true, attributes: true, attributeFilter: ['class', 'style', 'data-drag']});
    // The foot is looked at again when what is on the page changes, not at every frame of what moves on it.
    watching = new MutationObserver(footSoon);
    watching.observe(card, {subtree: true, childList: true, attributes: true, attributeFilter: ['class']});
    addEventListener('resize', () => { fitLabel(); footSoon(); onShow[card.id]?.(); zonesSoon(); });
    const first = () => {
      fitLabel(); fitFoot(); onShow[card.id]?.();
      nativeFrame(() => nativeFrame(() => {
        isReady = true; zones();
        if (app) { bridge().ready(); if (!bridge().env.shown) hold(); else enter(); } else enter();
      }));
    };
    // The faces are in the page itself, but a first frame drawn before they are read would be
    // measured in the fallback font and drawn again.
    (document.fonts && document.fonts.ready ? document.fonts.ready : Promise.resolve()).then(first, first);
  }
  function enter() {
    release();
    if (shown || !isReady) return;
    shown = true; onEnter[card.id]?.();
  }

  // What was just taken, locked in as a native card locks it (lib/widgets/pill_card.dart, _PickGroup), so a
  // card that asks how sure before it answers still says what was taken: the option the card marked picked
  // (class on, the one so marked in its row) gets a small press and a tick where the tick clears its words,
  // the others in its row dim, nothing in the row takes a tap, and a light tap is felt if the card sent none.
  // It comes with the row of how sure (on()). Once the answer is in (grade(), Kit.answer()) the row takes taps
  // again, its look kept until the card turns or hides it; reset() undoes it all. A pick the card does not
  // mark, a slider, a drag, a set of several is left as the card has it. From November 2026.
  let tapped = null, tappedAt = 0, felt = -1e9, locked = null;
  document.addEventListener('click', e => { tapped = e.target; tappedAt = performance.now(); }, true);
  function took() {
    if (!tapped || !card || performance.now() - tappedAt > 900 || !tapped.closest) return null;
    const b = tapped.closest('button,[role=button],[role=radio]');
    if (!b || !card.contains(b) || b.closest('.sure,.grade') || !b.parentElement) return null;
    const kind = x => (x.getAttribute('class') || '').trim().split(/\s+/)[0];
    const row = [...b.parentElement.children].filter(x => x.tagName === b.tagName && kind(x) === kind(b));
    const marked = row.filter(x => x.classList.contains('on'));
    return row.length > 1 && marked.length === 1 && marked[0] === b ? {b, row} : null;
  }
  // Room at the end of the option for the tick, clear of its words, and no ::after of the card's own there.
  function tickFits(b) {
    const own = getComputedStyle(b, '::after').content;
    if (own && own !== 'none' && own !== 'normal') return false;
    const r = b.getBoundingClientRect(), range = document.createRange(); range.selectNodeContents(b);
    const words = range.getBoundingClientRect(), size = Math.max(14, Math.min(20, r.height * .4));
    b.style.setProperty('--kit-tick', size + 'px');
    return r.height >= size + 6 && r.right - words.right >= size + 16;
  }
  function lock() {
    if (locked) return;
    const t = took(); if (!t) return;
    const {b, row} = t, moves = has() && !calm();
    locked = row.map(x => ({x, op: x.style.opacity, pe: x.style.pointerEvents, pos: x.style.position}));
    for (const x of row) {
      x.style.pointerEvents = 'none';
      if (x === b) continue;
      if (moves) gsap.to(x, {opacity: .38, duration: .14, ease: 'power1.out', overwrite: 'auto'}); else x.style.opacity = '.38';
    }
    if (getComputedStyle(b).position === 'static') b.style.position = 'relative';
    b.classList.add('kit-took'); if (tickFits(b)) b.classList.add('kit-tick');
    const tf = b.style.transform;
    if (moves) gsap.fromTo(b, {scale: .95}, {scale: 1, duration: .34, ease: 'back.out(3)', overwrite: 'auto', onComplete: () => { if (!tf) gsap.set(b, {clearProps: 'transform'}); }});
    if (performance.now() - felt > 150) haptic('light');
  }
  // The answer is in: the row takes taps again, as the card left it, and keeps its look.
  function freeRow() { if (locked) for (const {x, pe} of locked) x.style.pointerEvents = pe; }
  // Undone, for a row asked again.
  function unlock() {
    if (!locked) return;
    for (const {x, op, pe, pos} of locked) {
      x.classList.remove('kit-took', 'kit-tick');
      x.style.pointerEvents = pe; x.style.position = pos;
      if (has()) gsap.killTweensOf(x, 'opacity');
      x.style.opacity = op;
    }
    locked = null;
  }

  // ---------- the app's own words on a page, in the reader's language ----------

  // A card's own words are the card's, as written. The words around them are the app's: how sure, tap to flip,
  // what to keep, drag me, your guess. Written in English by every card, they came out in English inside an app
  // read in Italian or German. So the kit says them in the reader's language (env.lang), wherever a page puts
  // them: a whole line of the page (a text node, in HTML or SVG) that is one of them, a number before it
  // ('2 · How sure are you?'), "drag me" inside a line, and what a canvas draws. Back in English, they come back.
  const PHRASES = {
    sure: ['How sure are you?', 'Now: how sure are you?'], sayNow: ['Now say how sure you are.'],
    sayHappy: ['Happy with it? Say how sure you are.'], pickSay: ['Pick one, then say how sure you are.', 'Pick one. Then say how sure you are.', 'Pick one, then say how sure.'],
    flip: ['Tap to flip'], keep: ['What to keep'], guess: ['Your guess'], dragUp: ['Drag up'], dragGuess: ['Drag to guess'],
    letGo: ['Let go'], tapAgain: ['Tap again.'], keepGoing: ['Keep going.'], holding: ['Keep holding…', 'Keep holding...'],
    reveal: ['Reveal'], lock: ['Lock in my guess', 'Lock my guess'], mine: ["That's my guess", 'That’s my guess'], pick: ['Pick one'],
    order: ['Put in order'], ask: ['Ask yourself'], view: ['Point of view'], side: ['This is my side'], stand: ['This is where I stand'],
    paused: ['Paused']};
  // In each language: the phrases above, then right, wrong and "you said N%" (the verdict of how sure), and
  // "drag me" and "drag me round" (inside a line).
  const CHROME = {
    it: {sure: 'Quanto sei sicuro?', sayNow: 'Ora di’ quanto sei sicuro.', sayHappy: 'Ti convince? Di’ quanto sei sicuro.', pickSay: 'Scegline una, poi di’ quanto sei sicuro.',
      flip: 'Tocca per girare', keep: 'Da portare con te', guess: 'La tua stima', dragUp: 'Trascina su', dragGuess: 'Trascina per indovinare',
      letGo: 'Lascia andare', tapAgain: 'Tocca ancora.', keepGoing: 'Continua.', holding: 'Tieni premuto…', reveal: 'Scopri', lock: 'Conferma la mia stima',
      mine: 'Questa è la mia stima', pick: 'Scegline una', order: 'Metti in ordine', ask: 'Chiediti', view: 'Punto di vista', side: 'Sto da questa parte',
      stand: 'Io la penso così', paused: 'In pausa', right: 'Giusto', wrong: 'Sbagliato', said: 'avevi detto {n}%', drag: 'trascinami', dragRound: 'fammi girare'},
    de: {sure: 'Wie sicher bist du?', sayNow: 'Jetzt sag, wie sicher du bist.', sayHappy: 'Zufrieden? Sag, wie sicher du bist.', pickSay: 'Wähle eine, dann sag, wie sicher du bist.',
      flip: 'Tippen zum Umdrehen', keep: 'Zum Mitnehmen', guess: 'Deine Schätzung', dragUp: 'Nach oben ziehen', dragGuess: 'Ziehen zum Schätzen',
      letGo: 'Loslassen', tapAgain: 'Noch mal tippen.', keepGoing: 'Weiter so.', holding: 'Gedrückt halten…', reveal: 'Aufdecken', lock: 'Schätzung festlegen',
      mine: 'Das ist meine Schätzung', pick: 'Wähle eine', order: 'In Reihenfolge bringen', ask: 'Frag dich selbst', view: 'Standpunkt', side: 'Auf dieser Seite stehe ich',
      stand: 'Hier stehe ich', paused: 'Pausiert', right: 'Richtig', wrong: 'Falsch', said: 'du sagtest {n} %', drag: 'zieh mich', dragRound: 'dreh mich'},
    es: {sure: '¿Cómo de seguro estás?', sayNow: 'Ahora di cómo de seguro estás.', sayHappy: '¿Te convence? Di cómo de seguro estás.', pickSay: 'Elige una y di cómo de seguro estás.',
      flip: 'Toca para girar', keep: 'Lo que te llevas', guess: 'Tu estimación', dragUp: 'Arrastra hacia arriba', dragGuess: 'Arrastra para adivinar',
      letGo: 'Suelta', tapAgain: 'Toca otra vez.', keepGoing: 'Sigue.', holding: 'Mantén pulsado…', reveal: 'Descubrir', lock: 'Fijar mi estimación',
      mine: 'Esa es mi estimación', pick: 'Elige una', order: 'Ordénalos', ask: 'Pregúntate', view: 'Punto de vista', side: 'Estoy de este lado',
      stand: 'Aquí me sitúo', paused: 'En pausa', right: 'Acierto', wrong: 'Fallo', said: 'dijiste {n} %', drag: 'arrástrame', dragRound: 'gírame'},
    fr: {sure: 'À quel point es-tu sûr ?', sayNow: 'Dis maintenant à quel point tu es sûr.', sayHappy: 'Ça te va ? Dis à quel point tu es sûr.', pickSay: 'Choisis, puis dis à quel point tu es sûr.',
      flip: 'Touche pour retourner', keep: 'À retenir', guess: 'Ton estimation', dragUp: 'Fais glisser vers le haut', dragGuess: 'Fais glisser pour deviner',
      letGo: 'Lâche', tapAgain: 'Touche encore.', keepGoing: 'Continue.', holding: 'Maintiens…', reveal: 'Révéler', lock: 'Valider mon estimation',
      mine: 'C’est mon estimation', pick: 'Choisis', order: 'Remets dans l’ordre', ask: 'Demande-toi', view: 'Point de vue', side: 'Je suis de ce côté',
      stand: 'Voilà ma position', paused: 'En pause', right: 'Juste', wrong: 'Faux', said: 'tu as dit {n} %', drag: 'fais-moi glisser', dragRound: 'fais-moi tourner'},
    pt: {sure: 'Quão seguro estás?', sayNow: 'Agora diz quão seguro estás.', sayHappy: 'Convence-te? Diz quão seguro estás.', pickSay: 'Escolhe uma e diz quão seguro estás.',
      flip: 'Toca para virar', keep: 'Para levar contigo', guess: 'O teu palpite', dragUp: 'Arrasta para cima', dragGuess: 'Arrasta para adivinhar',
      letGo: 'Larga', tapAgain: 'Toca outra vez.', keepGoing: 'Continua.', holding: 'Mantém premido…', reveal: 'Revelar', lock: 'Confirmar o meu palpite',
      mine: 'É o meu palpite', pick: 'Escolhe uma', order: 'Põe por ordem', ask: 'Pergunta-te', view: 'Ponto de vista', side: 'Estou deste lado',
      stand: 'É aqui que fico', paused: 'Em pausa', right: 'Certo', wrong: 'Errado', said: 'disseste {n}%', drag: 'arrasta-me', dragRound: 'roda-me'},
    nl: {sure: 'Hoe zeker ben je?', sayNow: 'Zeg nu hoe zeker je bent.', sayHappy: 'Tevreden? Zeg hoe zeker je bent.', pickSay: 'Kies er een en zeg hoe zeker je bent.',
      flip: 'Tik om te draaien', keep: 'Om te onthouden', guess: 'Jouw schatting', dragUp: 'Sleep omhoog', dragGuess: 'Sleep om te raden',
      letGo: 'Loslaten', tapAgain: 'Tik nog eens.', keepGoing: 'Ga door.', holding: 'Blijf vasthouden…', reveal: 'Onthullen', lock: 'Mijn schatting vastleggen',
      mine: 'Dit is mijn schatting', pick: 'Kies er een', order: 'Zet op volgorde', ask: 'Vraag jezelf af', view: 'Standpunt', side: 'Dit is mijn kant',
      stand: 'Hier sta ik', paused: 'Gepauzeerd', right: 'Goed', wrong: 'Fout', said: 'je zei {n}%', drag: 'sleep mij', dragRound: 'draai mij rond'},
    pl: {sure: 'Jak bardzo jesteś pewien?', sayNow: 'Teraz powiedz, jak bardzo jesteś pewien.', sayHappy: 'Pasuje? Powiedz, jak bardzo jesteś pewien.', pickSay: 'Wybierz jedną, potem powiedz, jak bardzo jesteś pewien.',
      flip: 'Dotknij, by odwrócić', keep: 'Do zapamiętania', guess: 'Twój typ', dragUp: 'Przeciągnij w górę', dragGuess: 'Przeciągnij, by zgadnąć',
      letGo: 'Puść', tapAgain: 'Dotknij jeszcze raz.', keepGoing: 'Dalej.', holding: 'Trzymaj dalej…', reveal: 'Odkryj', lock: 'Zatwierdź mój typ',
      mine: 'To mój typ', pick: 'Wybierz jedną', order: 'Ułóż po kolei', ask: 'Zapytaj siebie', view: 'Punkt widzenia', side: 'Jestem po tej stronie',
      stand: 'Tu stoję', paused: 'Wstrzymano', right: 'Dobrze', wrong: 'Źle', said: 'mówiłeś {n}%', drag: 'przeciągnij mnie', dragRound: 'obróć mnie'},
    ru: {sure: 'Насколько ты уверен?', sayNow: 'Теперь скажи, насколько ты уверен.', sayHappy: 'Устраивает? Скажи, насколько ты уверен.', pickSay: 'Выбери один, потом скажи, насколько уверен.',
      flip: 'Нажми, чтобы перевернуть', keep: 'Что запомнить', guess: 'Твоя оценка', dragUp: 'Потяни вверх', dragGuess: 'Потяни, чтобы угадать',
      letGo: 'Отпусти', tapAgain: 'Нажми ещё раз.', keepGoing: 'Дальше.', holding: 'Держи…', reveal: 'Показать', lock: 'Зафиксировать оценку',
      mine: 'Это моя оценка', pick: 'Выбери один', order: 'Расставь по порядку', ask: 'Спроси себя', view: 'Точка зрения', side: 'Я на этой стороне',
      stand: 'Вот моя позиция', paused: 'Пауза', right: 'Верно', wrong: 'Неверно', said: 'ты сказал {n} %', drag: 'потяни меня', dragRound: 'покрути меня'},
    tr: {sure: 'Ne kadar eminsin?', sayNow: 'Şimdi ne kadar emin olduğunu söyle.', sayHappy: 'Tamam mı? Ne kadar emin olduğunu söyle.', pickSay: 'Birini seç, sonra ne kadar emin olduğunu söyle.',
      flip: 'Çevirmek için dokun', keep: 'Akılda kalan', guess: 'Tahminin', dragUp: 'Yukarı sürükle', dragGuess: 'Tahmin için sürükle',
      letGo: 'Bırak', tapAgain: 'Tekrar dokun.', keepGoing: 'Devam et.', holding: 'Basılı tut…', reveal: 'Göster', lock: 'Tahminimi onayla',
      mine: 'Tahminim bu', pick: 'Birini seç', order: 'Sıraya koy', ask: 'Kendine sor', view: 'Bakış açısı', side: 'Bu taraftayım',
      stand: 'Benim yerim burası', paused: 'Duraklatıldı', right: 'Doğru', wrong: 'Yanlış', said: '%{n} dedin', drag: 'beni sürükle', dragRound: 'beni döndür'},
    ja: {sure: 'どのくらい自信がありますか？', sayNow: 'では、どのくらい自信があるか選んでください。', sayHappy: 'これでいい？どのくらい自信があるか選んでください。', pickSay: '1つ選んで、どのくらい自信があるか答えてください。',
      flip: 'タップでめくる', keep: '持ち帰ること', guess: 'あなたの予想', dragUp: '上にドラッグ', dragGuess: 'ドラッグして予想',
      letGo: '離す', tapAgain: 'もう一度タップ。', keepGoing: 'その調子。', holding: '押し続けて…', reveal: '答えを見る', lock: '予想を確定',
      mine: 'これが私の予想', pick: '1つ選ぶ', order: '順番に並べる', ask: '自分に問う', view: '視点', side: '私はこちら側',
      stand: 'これが私の立場', paused: '一時停止中', right: '正解', wrong: '不正解', said: '自信{n}%', drag: 'ドラッグしてね', dragRound: '回してね'},
    ko: {sure: '얼마나 확신하나요?', sayNow: '이제 얼마나 확신하는지 고르세요.', sayHappy: '괜찮나요? 얼마나 확신하는지 고르세요.', pickSay: '하나를 고르고 얼마나 확신하는지 답하세요.',
      flip: '탭하여 뒤집기', keep: '기억할 것', guess: '내 추측', dragUp: '위로 끌기', dragGuess: '끌어서 추측하기',
      letGo: '놓기', tapAgain: '한 번 더 탭.', keepGoing: '계속하세요.', holding: '계속 누르세요…', reveal: '공개', lock: '내 추측 확정',
      mine: '이게 내 추측', pick: '하나 고르기', order: '순서대로 놓기', ask: '스스로 묻기', view: '관점', side: '나는 이쪽',
      stand: '내 입장은 여기', paused: '일시정지됨', right: '맞음', wrong: '틀림', said: '확신 {n}%', drag: '끌어 보세요', dragRound: '돌려 보세요'},
    zh: {sure: '你有多确定？', sayNow: '现在说说你有多确定。', sayHappy: '满意吗？说说你有多确定。', pickSay: '选一个，再说说你有多确定。',
      flip: '点按翻面', keep: '值得记住', guess: '你的猜测', dragUp: '向上拖动', dragGuess: '拖动来猜',
      letGo: '松开', tapAgain: '再点一下。', keepGoing: '继续。', holding: '继续按住…', reveal: '揭晓', lock: '确定我的猜测',
      mine: '这就是我的猜测', pick: '选一个', order: '排好顺序', ask: '问问自己', view: '观点', side: '我站这一边',
      stand: '这是我的立场', paused: '已暂停', right: '答对', wrong: '答错', said: '你说 {n}%', drag: '拖我', dragRound: '转我'}};
  const LOOKUP = new Map(Object.entries(PHRASES).flatMap(([id, ens]) => ens.map(en => [en.toLowerCase(), id])));
  const tongue = () => String(env().lang || 'en').slice(0, 2).toLowerCase();
  const chrome = () => CHROME[tongue()] || null;
  // In the case the page wrote it in: small capitals stay capitals, a line begun small stays small (German keeps
  // its nouns' capitals).
  const cased = (orig, t) => {
    const letters = orig.replace(/[^A-Za-z]/g, '');
    if (letters.length > 1 && letters === letters.toUpperCase()) return t.toLocaleUpperCase(tongue());
    if (/^[a-z]/.test(orig) && tongue() !== 'de') return t.charAt(0).toLocaleLowerCase(tongue()) + t.slice(1);
    return t;
  };
  // A phrase the page closed with a full stop of its own ('Pick one.') keeps it, in the reader's own full stop.
  const whole = (core, w) => {
    const id = LOOKUP.get(core.toLowerCase()); if (id) return w[id] ? cased(core, w[id]) : null;
    const bare = core.endsWith('.') && LOOKUP.get(core.slice(0, -1).toLowerCase());
    return bare && w[bare] ? cased(core, w[bare]) + (/^(ja|zh)$/.test(tongue()) ? '。' : '.') : null;
  };
  // The app's words for [text], or [text] itself.
  function tr(text) {
    const w = chrome(); if (!w || typeof text !== 'string' || text.length > 80) return text;
    const m = /^(\s*)([\s\S]*?)(\s*)$/.exec(text), core = m[2]; if (!core) return text;
    const t = whole(core, w); if (t != null) return m[1] + t + m[3];
    const dot = core.indexOf(' · ');
    if (dot > 0 && dot < 6) { const rest = whole(core.slice(dot + 3), w); if (rest != null) return m[1] + core.slice(0, dot + 3) + rest + m[3]; }
    if (/drag me/i.test(core)) return text.replace(/drag me( round)?/gi, (s, round) => cased(s, w[round ? 'dragRound' : 'drag']));
    return text;
  }
  // Each line of the page as written, and as it is shown, so a page that writes it again is read again and a
  // reader who goes back to English gets the page's own.
  const written = new WeakMap();
  let localized = false;
  function localLine(node) {
    const p = node.parentNode; if (!p || p.nodeName === 'SCRIPT' || p.nodeName === 'STYLE') return;
    const was = written.get(node), orig = was && node.data === was[1] ? was[0] : node.data, t = tr(orig);
    if (t !== node.data) node.data = t;
    if (t !== orig || was) written.set(node, [orig, t]);
  }
  function localize(root) {
    if (!chrome() && !localized) return;
    localized = true;
    const r = root || document.body; if (!r) return;
    if (r.nodeType === 3) { localLine(r); return; }
    const walk = document.createTreeWalker(r, NodeFilter.SHOW_TEXT);
    for (let n = walk.nextNode(); n; n = walk.nextNode()) localLine(n);
  }
  function watchWords() {
    if (!document.body) { addEventListener('DOMContentLoaded', watchWords, {once: true}); return; }
    localize();
    new MutationObserver(rs => {
      if (!chrome() && !localized) return;
      for (const r of rs) {
        if (r.type === 'characterData') localLine(r.target);
        else r.addedNodes.forEach(n => localize(n));
      }
    }).observe(document.body, {subtree: true, childList: true, characterData: true});
  }
  // What a canvas draws, said the same way.
  if (typeof CanvasRenderingContext2D !== 'undefined') {
    const C = CanvasRenderingContext2D.prototype;
    for (const k of ['fillText', 'strokeText', 'measureText']) {
      const was = C[k]; C[k] = function (text, ...rest) { return was.call(this, chrome() ? tr(String(text)) : text, ...rest); };
    }
  }
  watchWords();

  // A finger still on the glass. A guess that is dragged is given when the finger lets go, never at its first touch,
  // and never before the page has said its own words on it: letGo(f) runs f then, or at once when nothing is held.
  const held = new Set(); let lifts = [];
  const letGo = f => { if (held.size) lifts.push(f); else setTimeout(f); };
  const lift = e => { held.delete(e.pointerId); if (held.size || !lifts.length) return; const fs = lifts; lifts = []; setTimeout(() => fs.forEach(f => f())); };
  addEventListener('pointerdown', e => {
    if (e.isPrimary) held.clear();
    held.add(e.pointerId);
    // A drawing drawn again under the finger takes away what was touched, and its events may never reach the window.
    for (const up of ['pointerup', 'pointercancel']) e.target.addEventListener(up, lift, {once: true});
  }, true);
  for (const up of ['pointerup', 'pointercancel']) addEventListener(up, lift, true);

  // How sure: a row of the app's five levels under the reader's answer, off until there is an answer
  // to be sure of (on()), then the verdict in its place (grade()). From the new formats of October 2026.
  const LEVELS = [50, 60, 70, 80, 90];
  const MARK = {yes: '<svg viewBox="0 0 24 24" width="62%" height="62%" aria-hidden="true"><path d="M5 12.5l4.5 4.5L19 7.5" fill="none" stroke="currentColor" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round"/></svg>',
    no: '<svg viewBox="0 0 24 24" width="56%" height="56%" aria-hidden="true"><path d="M6.5 6.5l11 11M17.5 6.5l-11 11" fill="none" stroke="currentColor" stroke-width="3.2" stroke-linecap="round"/></svg>'};
  // A card whose file gives odds (`sure`, kit 2) is asked how sure only some of the time: the app says
  // which (env.sure false). The row then never shows, on() hands the card no number (onPick(null)) once the
  // finger is off the glass, and grade() says right or wrong alone, in the row's place. So a page may call on()
  // at the first touch of a drag, as it does when it asks. A card made for kit 2 handles a null pct.
  function sure(host, question, onPick, words = {}) {
    const c = chrome() || {};
    const w = Object.assign({right: c.right || 'Right', wrong: c.wrong || 'Wrong', said: n => c.said ? c.said.replace('{n}', n) : `you said ${n}%`}, words);
    const asks = () => env().sure !== false; let given = false;
    // A row kept hidden until the answer is in (class gone) stays hidden when it is built.
    const build = () => { host.className = 'sure off' + (host.classList.contains('gone') ? ' gone' : '') + (asks() ? '' : ' skip'); host.innerHTML = `<span class="sq">${tr(question)}</span><div class="row">${LEVELS.map(v => `<button class="sb" data-v="${v}">${v}%</button>`).join('')}</div>`; };
    build();
    host.addEventListener('click', e => {
      const b = e.target.closest('.sb'); if (!b || !host.classList.contains('sure') || host.classList.contains('off')) return;
      host.querySelectorAll('.sb').forEach(x => x.classList.toggle('on', x === b)); haptic('selection'); onPick(+b.dataset.v);
    });
    return {
      get asks() { return asks(); },
      on() { lock(); if (asks()) { host.classList.remove('off'); return; } if (given) return; given = true; letGo(() => { if (given) { given = false; onPick(null); } }); },
      ask(q) { const e = host.querySelector('.sq'); if (e) e.textContent = tr(q); },
      reset() { given = false; unlock(); build(); },
      grade(ok, pct, note) {
        freeRow();
        host.className = 'grade ' + (ok ? 'ok' : 'no');
        const verdict = note || (ok ? w.right : w.wrong);
        host.innerHTML = `<i>${ok ? MARK.yes : MARK.no}</i><span>${pct == null ? verdict : verdict + ' · ' + w.said(pct)}</span>`;
        // A quick reader grades the row while it is still coming in: its own entrance gives way.
        if (has()) { gsap.killTweensOf(host); gsap.set(host, {opacity: 1, y: 0}); }
        if (has() && !calm()) gsap.from(host, {opacity: 0, y: 6, duration: .35, ease: 'power3.out'});
      }
    };
  }

  // What the card did for the reader, on a card with nothing right or wrong in it (`reacts: true` in its
  // file, kit 2): three words, the reader's own, under what it taught: new to me, changed my mind, knew it.
  // Told the app at each tap (the latest stands); kept on Kit.reacted standing alone. From November 2026.
  const REACTIONS = ['new', 'changed', 'knew'];
  const REACT_WORDS = {
    en: ['New to me', 'Changed my mind', 'Knew it'], it: ['Nuovo per me', 'Mi ha fatto cambiare idea', 'Lo sapevo già'],
    de: ['Neu für mich', 'Hat meine Meinung geändert', 'Wusste ich schon'], es: ['Nuevo para mí', 'Me hizo cambiar de idea', 'Ya lo sabía'],
    fr: ['Nouveau pour moi', "M'a fait changer d'avis", 'Je le savais'], pt: ['Novo para mim', 'Fez-me mudar de ideias', 'Já sabia'],
    nl: ['Nieuw voor mij', 'Ik ben van mening veranderd', 'Wist ik al'], pl: ['Nowość dla mnie', 'Zmienia moje zdanie', 'To już znam'],
    ru: ['Новое для меня', 'Изменило моё мнение', 'Уже знакомо'], tr: ['Benim için yeni', 'Fikrimi değiştirdi', 'Zaten biliyordum'],
    ja: ['初めて知った', '考えが変わった', '知っていた'], ko: ['처음 알았어요', '생각이 바뀌었어요', '이미 알았어요'], zh: ['对我是新知', '改变了我的看法', '我早就知道']};
  function react(host, words) {
    const w = words || REACT_WORDS[String(env().lang || 'en').slice(0, 2)] || REACT_WORDS.en;
    host.className = 'react';
    host.innerHTML = REACTIONS.map((r, i) => `<button class="rb" data-r="${r}">${w[i]}</button>`).join('');
    host.addEventListener('click', e => {
      const b = e.target.closest('.rb'); if (!b) return;
      host.querySelectorAll('.rb').forEach(x => x.classList.toggle('on', x === b)); haptic('selection');
      Kit.reacted = b.dataset.r; if (bridge() && bridge().react) bridge().react(b.dataset.r);
    });
    return {get value() { return Kit.reacted ?? null; }};
  }

  // A tap on Why this card beside the source opens it in the app (see deeperFoot).
  document.addEventListener('click', e => {
    const door = e.target && e.target.closest ? e.target.closest('.kit-why-door') : null;
    if (!door || !bridge() || !bridge().why) return;
    e.preventDefault(); e.stopImmediatePropagation(); haptic('selection'); bridge().why();
  }, true);

  // A tap on the source opens Go deeper in the app (the source, the way to the original, what the card file
  // adds), as on a native card; standing alone, the source stays as the page drew it. From November 2026.
  document.addEventListener('click', e => {
    const src = e.target && e.target.closest ? e.target.closest('.foot .src') : null;
    if (!src || e.target.closest('.kit-why-door') || !bridge() || !bridge().deeper) return;
    e.preventDefault(); e.stopPropagation(); haptic('selection'); bridge().deeper();
  }, true);

  // A tap on the line under the head that says why the card is in today's five opens Why this card in the app,
  // as on a native card. From November 2026.
  document.addEventListener('click', e => {
    const why = e.target && e.target.closest ? e.target.closest('.kit-note.kit-why') : null;
    if (!why || !bridge() || !bridge().why) return;
    e.preventDefault(); e.stopPropagation(); haptic('selection'); bridge().why();
  }, true);

  // What the card tells the app. Standing alone they are kept on Kit, for the checker to read.
  // answer: {choice: what the reader said, in a few words (or the option's index on a card whose
  // kind is pickOne or debate); correct: true, false, or null where nothing is right or wrong;
  // sure: how sure they said they were, 50 to 90, or null}.
  function answer(a) { freeRow(); card?.querySelector('.kit-past')?.remove(); answered = {choice: String(a.choice ?? ''), correct: a.correct ?? null, sure: a.sure ?? null}; if (bridge()) bridge().answer(answered); Kit.answered = answered; }
  const flip = () => bridge() ? bridge().flip() : (Kit.flipped = true);
  const done = () => bridge() ? bridge().done() : (Kit.finished = true);
  const haptic = kind => { felt = performance.now(); bridge()?.haptic(kind || 'light'); };
  const open = url => bridge() ? bridge().open(url) : window.open(url, '_blank', 'noopener');
  // A file of the kit's own, as a URL this page can load: beside the kit standing alone, and in the
  // app the bytes the app put inside the page (data-kit-url, lib/widgets/web/card_kit.dart).
  const urls = {};
  function url(path) {
    if (urls[path]) return urls[path];
    const kept = document.querySelector(`script[data-kit-url="${path}"]`);
    if (kept) { const bin = atob(kept.textContent.trim()), bytes = new Uint8Array(bin.length); for (let i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i); return (urls[path] = URL.createObjectURL(new Blob([bytes], {type: kept.dataset.mime || 'application/octet-stream'}))); }
    return (urls[path] = (base || 'kit/') + path);
  }
  const base = (() => { const s = document.currentScript && document.currentScript.src; return s ? s.slice(0, s.lastIndexOf('/') + 1) : ''; })();

  return {$, show, hide, fitCanvas, fitSvg, mk, rnd, gauss, onShow, onHide, onEnter, play, deck, single, sure, react, tr, answer, flip, done, haptic, open, url, SUBJECTS, LEVELS, REACTIONS,
    get app() { return !!bridge(); }, get env() { return env(); }, get calm() { return calm(); }, get sound() { return env().sound; }, get ready() { return isReady; }};
})();
