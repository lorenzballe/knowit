// Shared by the six cards: a ghost finger that does the gesture once, and a guard so a finger on
// the stage never scrolls or zooms the page (iOS Safari inside an iframe included).
const W = (() => {
  const calm = () => matchMedia('(prefers-reduced-motion: reduce)').matches;
  // pts: [[x, y], ...] in the stage's pixels. step(x, y, phase) lets the card react as if a finger were there.
  function ghost(stage, plan, step, o = {}) {
    const g = document.createElement('div'); g.className = 'ghost'; stage.appendChild(g);
    let tl = null, dead = false;
    return {
      run() {
        if (dead || calm() || typeof gsap === 'undefined') return;
        const pts = plan(); if (!pts || pts.length < 1) return;
        const p = {x: pts[0][0], y: pts[0][1]};
        gsap.set(g, {x: p.x, y: p.y, scale: 1.3, opacity: 0});
        tl = gsap.timeline({delay: o.delay ?? .8, repeat: o.repeat ?? 1, repeatDelay: 1.1, onUpdate: () => gsap.set(g, {x: p.x, y: p.y})});
        tl.set(p, {x: pts[0][0], y: pts[0][1]}).call(() => step && step(p.x, p.y, 'down')).to(g, {opacity: 1, scale: 1, duration: .3});
        const seg = (o.dur ?? 1.1) / Math.max(1, pts.length - 1);
        pts.slice(1).forEach(([x, y]) => tl.to(p, {x, y, duration: seg, ease: pts.length > 3 ? 'none' : 'sine.inOut', onUpdate: () => step && step(p.x, p.y, 'move')}));
        if (pts.length === 1) tl.to(g, {scale: .8, duration: .12}).to(g, {scale: 1, duration: .2});
        tl.to(g, {opacity: 0, scale: 1.3, duration: .3}).call(() => step && step(p.x, p.y, 'up'));
      },
      kill() { if (dead) return; dead = true; if (tl) tl.kill(); g.remove(); step && step(0, 0, 'kill'); }
    };
  }
  function hold(el) {
    ['touchstart', 'touchmove'].forEach(t => el.addEventListener(t, e => { if (e.cancelable) e.preventDefault(); }, {passive: false}));
    el.addEventListener('contextmenu', e => e.preventDefault());
  }
  const wait = ms => new Promise(r => setTimeout(r, ms));
  return {ghost, hold, wait, calm};
})();
