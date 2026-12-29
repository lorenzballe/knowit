// due.js: what these cards share. A drawing over the whole card, one gesture, one end.
//   Due({s, tag, draw(d, s), drag(d, s, X, Y, down), tap(d, s, X, Y), end(d, s), choice, half, play})
//   s: the numbers the drawing is made of. drag/tap return true when the card is over; end returns tweens [name, to, seconds, ease, delay].
(() => {
  const INK = '#10100c', made = {}, SUN = '#FFF6C9';
  const shape = n => made[n] || (made[n] = new Path2D(window.SAGOME[n].d));
  window.Due = o => {
    const $ = Kit.$, cv = $('scene'), s = o.s || {}; let done = false, raf = 0, down = null, x = null, moved = 0;
    const card = $('card'), css = n => getComputedStyle(card).getPropertyValue(n).trim();
    const d = {
      INK, SUN, s, W: 0, H: 0, get x() { return x; }, get done() { return done; }, get c() { return css('--c') || '#fff'; }, get k() { return css('--k') || INK; }, low: false, top: 0, bot: 0, top2: 0, bot2: 0,
      // a figure: its feet at X, Y, h tall
      fig(n, X, Y, h, a = {}) { x.save(); x.translate(X, Y); if (a.rot) x.rotate(a.rot); const k = h / 1000; x.scale(a.flip ? -k : k, k * (a.sy ?? 1)); if (a.alpha != null) x.globalAlpha *= a.alpha; const p = shape(n); if (a.rim) { x.strokeStyle = a.rim; x.lineWidth = (a.rimW || 2.4) / k; x.lineJoin = 'round'; x.stroke(p); } x.fillStyle = a.color || INK; x.fill(p); x.restore(); },
      wide: n => window.SAGOME[n].w / 1000,
      disc(X, Y, r, c = SUN) { x.fillStyle = c; x.beginPath(); x.arc(X, Y, Math.max(0, r), 0, 7); x.fill(); },
      box(X, Y, w, h, c = INK, r = 0) { x.fillStyle = c; x.beginPath(); r ? x.roundRect(X, Y, w, h, r) : x.rect(X, Y, w, h); x.fill(); },
      line(pts, w = 2, c = INK, dash) { x.save(); x.strokeStyle = c; x.lineWidth = w; x.lineCap = x.lineJoin = 'round'; if (dash) x.setLineDash(dash); x.beginPath(); pts.forEach((p, i) => i ? x.lineTo(p[0], p[1]) : x.moveTo(p[0], p[1])); x.stroke(); x.restore(); },
      shape(f, c = INK) { x.fillStyle = c; x.beginPath(); f(x); x.fill(); },
      text(t, X, Y, size, a = {}) { x.save(); x.font = `${a.w || 900} ${size}px ${a.sans ? 'Figtree' : 'Fraunces'}`; if (a.track) x.letterSpacing = a.track; x.textAlign = a.align || 'center'; x.textBaseline = a.base || 'alphabetic'; x.fillStyle = a.color || INK; if (a.alpha != null) x.globalAlpha *= a.alpha; if (a.rot) { x.translate(X, Y); x.rotate(a.rot); X = Y = 0; } if (a.max) { const w = x.measureText(t).width; if (w > a.max) { x.translate(X, Y); x.scale(a.max / w, a.max / w); X = Y = 0; } } x.fillText(t, X, Y); const w = x.measureText(t).width; x.restore(); return w; },
      // the white knob a finger takes: 'h', 'v', 'r' or any angle
      grip(X, Y, dir = 'h', r = 19) { const a = dir === 'v' ? Math.PI / 2 : typeof dir === 'number' ? dir : 0; x.save(); x.translate(X, Y); x.fillStyle = '#fff'; x.shadowColor = 'rgba(16,16,12,.28)'; x.shadowBlur = 9; x.shadowOffsetY = 2; x.beginPath(); x.arc(0, 0, r, 0, 7); x.fill(); x.shadowColor = 'transparent'; x.rotate(a); x.strokeStyle = INK; x.lineWidth = 2.6; x.lineCap = x.lineJoin = 'round'; x.beginPath(); x.moveTo(-9, 0); x.lineTo(9, 0); x.moveTo(4, -5); x.lineTo(9, 0); x.lineTo(4, 5); if (dir !== 'one' && !d.one) { x.moveTo(-4, -5); x.lineTo(-9, 0); x.lineTo(-4, 5); } x.stroke(); x.restore(); },
      rnd: seed => () => (seed = (seed * 16807) % 2147483647) / 2147483647, clamp: (v, a = 0, b = 1) => Math.max(a, Math.min(b, v)), mix: (a, b, t) => a + (b - a) * t, ease: t => t * t * (3 - 2 * t),
      redraw() { if (!raf) raf = requestAnimationFrame(paint); }, to(name, v, sec, ease = 'power2.out', delay = 0, then) { if (Kit.calm || typeof gsap === 'undefined') { s[name] = v; d.redraw(); then && then(); return; } gsap.to(s, {[name]: v, duration: sec, ease, delay, overwrite: 'auto', onUpdate: d.redraw, onComplete: then}); }, finish, tag(t) { $('tag').textContent = t; }, hint(t) { $('hint').innerHTML = t; }
    };
    function room() { d.low = d.H < 540; d.top = $('q').offsetTop + $('q').offsetHeight + 12; d.bot = d.H - (o.floor ?? 78); d.top2 = $('head').offsetTop + $('head').offsetHeight + 10; const f = ['sum', 'keep'].map($).filter(e => e && !e.hidden)[0]; d.bot2 = f.offsetTop - 14; }
    function paint() { raf = 0; if (!x) return; x.clearRect(0, 0, d.W, d.H); x.save(); o.draw(d, s); x.restore(); }
    const at = e => { const r = cv.getBoundingClientRect(); return [e.clientX - r.left, e.clientY - r.top]; };
    cv.addEventListener('pointerdown', e => { if (done) return; const [X, Y] = at(e); try { cv.setPointerCapture(e.pointerId); } catch (_) {} down = [X, Y]; moved = 0; if (o.press) o.press(d, s, X, Y); if (o.drag && !o.lazy && o.drag(d, s, X, Y, down, 'down')) return finish(); d.redraw(); });
    cv.addEventListener('pointermove', e => { if (!down || done) return; const [X, Y] = at(e); moved = Math.max(moved, Math.hypot(X - down[0], Y - down[1])); if (o.drag && o.drag(d, s, X, Y, down, 'move')) return finish(); d.redraw(); });
    const up = e => { if (!down || done) return; const [X, Y] = at(e), from = down; down = null; if (o.lift && o.lift(d, s, X, Y, from)) return finish(); if (o.tap && moved < 12 && o.tap(d, s, X, Y)) return finish(); d.redraw(); };
    cv.addEventListener('pointerup', up); cv.addEventListener('pointercancel', () => { if (down && o.lift && !done) o.lift(d, s, down[0], down[1], down); down = null; d.redraw(); });
    function finish() {
      if (done) return; done = true; down = null; Kit.haptic('success'); Kit.answer({choice: String(o.choice || 'done'), correct: null}); if (o.over) d.tag(o.over); $('hint').classList.add('gone');
      const rows = ['sum', 'keep', 'foot'].map($).filter(Boolean); rows.forEach(e => e.classList.remove('gone')); room(); const tw = o.end ? o.end(d, s) || [] : [];
      if (Kit.calm || typeof gsap === 'undefined') { tw.forEach(t => s[t[0]] = t[1]); $('q').style.opacity = 0; $('head').style.opacity = 1; paint(); return; }
      for (const [n, v, sec, ease, delay] of tw) gsap.to(s, {[n]: v, duration: sec, ease: ease || 'power2.inOut', delay: delay || 0, overwrite: 'auto', onUpdate: d.redraw});
      const w = o.wait || .35; gsap.to('#q', {opacity: 0, duration: .25, delay: w}); gsap.fromTo('#head', {opacity: 0, y: 12}, {opacity: 1, y: 0, duration: .5, delay: w + .25}); gsap.fromTo(rows, {opacity: 0, y: 14}, {opacity: 1, y: 0, duration: .5, delay: w + .6, stagger: .1, ease: 'power2.out'});
    }
    Kit.onShow.card = () => { const f = Kit.fitCanvas(cv); x = f.x; d.W = f.W; d.H = f.H; room(); if (o.fit) o.fit(d, s); paint(); if (o.idle && !Kit.calm && typeof gsap !== 'undefined' && !d.idling) { d.idling = true; o.idle(d, s); } };
    const ends = async () => { if (o.play) await o.play(d, s); finish(); return Kit.calm ? 200 : (o.long || 2600); };
    Kit.play.card = async () => { const ms = await ends(); await new Promise(r => setTimeout(r, ms)); };
    window.tappe = [async () => { if (o.half) o.half(d, s); paint(); return 350; }, ends]; window.due = d;
    document.fonts && document.fonts.ready.then(() => { if (x) { room(); paint(); } });
    Kit.single();
  };
})();
