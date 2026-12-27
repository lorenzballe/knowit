// Shared by the four gesture cards: a ghost finger that does the gesture once, a soft thump, and a guard so a
// finger on the stage never scrolls the page (iOS Safari in an iframe included).
const G = (() => {
  const HAND = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 11V5a2 2 0 0 1 4 0v5l4.2.9a2 2 0 0 1 1.6 2.2l-.6 4.6A3 3 0 0 1 15.2 20H11a3 3 0 0 1-2.4-1.2L5.4 14.6a1.6 1.6 0 0 1 2.3-2.2L9 13.5" fill="#fff" stroke="#111" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/></svg>';
  // The ghost: points are [x, y] in the stage's pixels, or a function giving them at play time.
  // step(x, y, down) is called on every frame so the card can react as if a finger were there.
  function ghost(stage, plan, step, opts = {}) {
    const g = document.createElement('div'); g.className = 'ghost'; g.innerHTML = '<i></i>' + HAND; stage.appendChild(g);
    let tl = null, dead = false;
    const run = () => {
      if (dead || typeof gsap === 'undefined' || Kit.calm) return;
      const pts = plan(); if (!pts || !pts.length) return;
      const p = {x: pts[0][0], y: pts[0][1], down: 0};
      gsap.set(g, {x: p.x, y: p.y, scale: 1.25, opacity: 0});
      tl = gsap.timeline({delay: opts.delay ?? .9, onUpdate: () => { gsap.set(g, {x: p.x, y: p.y}); step && step(p.x, p.y, p.down > .5); }});
      tl.to(g, {opacity: 1, duration: .3}).to(g, {scale: 1, duration: .18}).set(p, {down: 1});
      if (opts.taps) for (let i = 0; i < opts.taps; i++) tl.to(g, {scale: .82, duration: .1}).call(() => step && step(p.x, p.y, 'tap')).to(g, {scale: 1, duration: .22}).to({}, {duration: opts.gap ?? .45});
      pts.slice(1).forEach(([x, y], i) => tl.to(p, {x, y, duration: opts.dur ? opts.dur / (pts.length - 1) : .55, ease: opts.ease || 'sine.inOut'}));
      tl.set(p, {down: 0}).to(g, {scale: 1.25, opacity: 0, duration: .35}).call(() => step && step(p.x, p.y, 'end'));
    };
    return {run, kill() { dead = true; if (tl) tl.kill(); g.remove(); }};
  }
  // A finger on the stage never scrolls or zooms the page.
  function hold(el) {
    ['touchstart', 'touchmove'].forEach(t => el.addEventListener(t, e => { if (e.cancelable) e.preventDefault(); }, {passive: false}));
    el.addEventListener('contextmenu', e => e.preventDefault());
  }
  let ac = null;
  function thump(freq = 62, len = .16, vol = .5) {
    if (!Kit.sound) return;
    try {
      ac = ac || new (window.AudioContext || window.webkitAudioContext)(); if (ac.state === 'suspended') ac.resume();
      const o = ac.createOscillator(), v = ac.createGain(), t = ac.currentTime;
      o.type = 'sine'; o.frequency.setValueAtTime(freq * 1.6, t); o.frequency.exponentialRampToValueAtTime(freq, t + .05);
      v.gain.setValueAtTime(0, t); v.gain.linearRampToValueAtTime(vol, t + .008); v.gain.exponentialRampToValueAtTime(.0001, t + len);
      o.connect(v).connect(ac.destination); o.start(t); o.stop(t + len + .02);
    } catch (e) {}
  }
  const wait = ms => new Promise(r => setTimeout(r, ms));
  return {ghost, hold, thump, wait, HAND};
})();
