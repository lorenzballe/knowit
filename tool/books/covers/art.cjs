// The pictures on Astute's own book covers (tool/books/covers/render.cjs),
// one per book, by its id: a bold, simple drawing of the book's idea, in
// flat shapes and no outlines, on a 600 x 900 cover whose top is kept for
// the title. Every picture is the app's own: none recreates a publisher's
// cover art.
//
// Colours are classes the cover sets from the subject's colour:
//   .d  deep     the subject's colour, darkened
//   .m  middle   between the two
//   .l  light    the subject's colour, lightened
//   .w  white    near white
//   .k  ink      the cover's ink (black on a light subject, white on a dark one)
//   .g  ground   the subject's colour itself
//   .s  shadow   a soft dark, half see-through
//
// The picture may use the whole cover, but anything above y = 430 sits
// under the title and is kept faint.

const stars = (pts) =>
  pts.map(([x, y, r]) => `<circle class="w" cx="${x}" cy="${y}" r="${r}"/>`).join('');

const ART = {
  // A black hole: the dark disc, its lit ring, and stars bent round it.
  'a-brief-history-of-time': `
    <circle class="m" cx="300" cy="680" r="230" opacity=".35"/>
    <path class="w" fill-rule="evenodd" d="M300 520a160 160 0 1 1 0 320a160 160 0 1 1 0-320zm0 34a126 126 0 1 0 0 252a126 126 0 1 0 0-252z" opacity=".9"/>
    <ellipse class="l" cx="300" cy="680" rx="270" ry="34"/>
    <circle class="s2" cx="300" cy="680" r="122"/>
    <ellipse class="s2" cx="300" cy="690" rx="122" ry="20"/>
    ${stars([[92, 520, 5], [520, 560, 4], [470, 470, 3], [120, 820, 4], [530, 820, 6], [60, 660, 3]])}`,

  // The earth in layers, from the core out, and a small sun.
  'a-short-history-of-nearly-everything': `
    <circle class="w" cx="300" cy="1010" r="420"/>
    <circle class="l" cx="300" cy="1010" r="350"/>
    <circle class="m" cx="300" cy="1010" r="280"/>
    <circle class="d" cx="300" cy="1010" r="205"/>
    <circle class="k" cx="300" cy="1010" r="120" opacity=".85"/>
    <circle class="w" cx="478" cy="520" r="46"/>`,

  // A clapperboard, its arm open.
  'adventures-in-the-screen-trade': `
    <g transform="rotate(-8 300 700)">
      <rect class="k" x="120" y="610" width="360" height="230" rx="14"/>
      <rect class="w" x="150" y="650" width="300" height="20" rx="6" opacity=".9"/>
      <rect class="w" x="150" y="700" width="200" height="20" rx="6" opacity=".55"/>
      <rect class="w" x="150" y="750" width="240" height="20" rx="6" opacity=".55"/>
    </g>
    <g transform="rotate(-26 128 590)">
      <rect class="k" x="120" y="540" width="370" height="56" rx="10"/>
      <path class="w" d="M170 540h44l-30 56h-44zM262 540h44l-30 56h-44zM354 540h44l-30 56h-44zM446 540h44l-30 56h-44z"/>
    </g>`,

  // A television, smiling.
  'amusing-ourselves-to-death': `
    <path class="k" d="M240 470l60 70 60-70" fill="none" stroke-width="16" stroke-linecap="round" style="stroke:var(--k)"/>
    <rect class="k" x="100" y="540" width="400" height="300" rx="44"/>
    <rect class="l" x="132" y="572" width="300" height="236" rx="30"/>
    <circle class="w" cx="470" cy="610" r="14"/>
    <circle class="w" cx="470" cy="660" r="14"/>
    <circle class="k" cx="235" cy="660" r="16"/>
    <circle class="k" cx="330" cy="660" r="16"/>
    <path class="k" d="M220 710q62 70 125 0z"/>`,

  // Small blocks that grow into a staircase.
  'atomic-habits': `
    ${[0, 1, 2, 3, 4, 5, 6].map((i) => {
      const h = 22 + Math.round(Math.pow(1.52, i) * 18);
      return `<rect class="${i === 6 ? 'w' : i % 2 ? 'd' : 'k'}" x="${70 + i * 66}" y="${860 - h}" width="54" height="${h}" rx="8"/>`;
    }).join('')}
    <circle class="w" cx="97" cy="790" r="10"/>`,

  // A capsule split open, and what is in it: nothing much.
  'bad-science': `
    <g transform="rotate(-32 300 690)">
      <path class="w" d="M130 640h170v110H130a55 55 0 0 1 0-110z"/>
      <path class="k" d="M318 640h150a55 55 0 0 1 0 110H318z"/>
    </g>
    <circle class="l" cx="290" cy="560" r="12"/>
    <circle class="l" cx="330" cy="520" r="8"/>
    <circle class="l" cx="262" cy="500" r="6"/>
    <circle class="d" cx="470" cy="820" r="20"/>
    <circle class="d" cx="140" cy="840" r="14"/>`,

  // Two speech bubbles, the newer one typing.
  'because-internet': `
    <path class="k" d="M80 520h300a40 40 0 0 1 40 40v130a40 40 0 0 1-40 40H170l-60 50v-50h-30a40 40 0 0 1-40-40V560a40 40 0 0 1 40-40z"/>
    <path class="w" d="M240 650h280a40 40 0 0 1 40 40v110a40 40 0 0 1-40 40h-30v44l-54-44H240a40 40 0 0 1-40-40V690a40 40 0 0 1 40-40z"/>
    <circle class="k" cx="320" cy="745" r="17"/>
    <circle class="k" cx="380" cy="745" r="17" opacity=".6"/>
    <circle class="k" cx="440" cy="745" r="17" opacity=".3"/>
    <rect class="w" x="90" y="580" width="220" height="22" rx="11" opacity=".8"/>
    <rect class="w" x="90" y="620" width="150" height="22" rx="11" opacity=".5"/>`,

  // A market's bars, up and down.
  'business-adventures': `
    ${[150, 210, 120, 260, 190, 300, 230, 340].map((h, i) =>
      `<rect class="${i === 7 ? 'w' : i % 2 ? 'd' : 'k'}" x="${60 + i * 62}" y="${860 - h}" width="42" height="${h}" rx="6"/>`).join('')}
    <circle class="w" cx="81" cy="680" r="12"/>`,

  // A ringed planet, a moon, and the stars.
  cosmos: `
    <circle class="l" cx="300" cy="680" r="150"/>
    <path class="d" d="M150 680a150 150 0 0 0 300 0c-40 30-260 30-300 0z" opacity=".55"/>
    <path class="w" fill-rule="evenodd" d="M300 610c170 0 270 32 270 70s-100 70-270 70S30 718 30 680s100-70 270-70zm0 30c-150 0-220 22-220 40s70 40 220 40 220-22 220-40-70-40-220-40z"/>
    <path class="l" d="M150 680a150 150 0 0 1 300 0c-40-30-260-30-300 0z"/>
    <circle class="w" cx="490" cy="500" r="26"/>
    ${stars([[90, 480, 5], [140, 560, 3], [520, 820, 4], [80, 850, 5], [420, 470, 3]])}`,

  // A single point, and the quiet round it.
  'deep-work': `
    <circle class="l" cx="300" cy="690" r="230" opacity=".55"/>
    <circle class="m" cx="300" cy="690" r="172" opacity=".7"/>
    <circle class="d" cx="300" cy="690" r="114"/>
    <circle class="k" cx="300" cy="690" r="58"/>
    <circle class="w" cx="300" cy="690" r="16"/>`,

  // Bubbles of many sizes, climbing together.
  factfulness: `
    <circle class="d" cx="120" cy="800" r="44"/>
    <circle class="k" cx="210" cy="730" r="64"/>
    <circle class="m" cx="300" cy="790" r="30"/>
    <circle class="w" cx="350" cy="640" r="92"/>
    <circle class="d" cx="470" cy="560" r="56"/>
    <circle class="k" cx="500" cy="740" r="34"/>
    <circle class="m" cx="140" cy="620" r="22"/>`,

  // An ear of wheat, a germ and a blade: what made the difference.
  'guns-germs-and-steel': `
    <rect class="k" x="146" y="560" width="12" height="300" rx="6"/>
    ${[0, 1, 2, 3, 4].map((i) => `
      <ellipse class="k" cx="132" cy="${580 + i * 42}" rx="16" ry="30" transform="rotate(-24 132 ${580 + i * 42})"/>
      <ellipse class="k" cx="172" cy="${580 + i * 42}" rx="16" ry="30" transform="rotate(24 172 ${580 + i * 42})"/>`).join('')}
    <circle class="w" cx="300" cy="740" r="58"/>
    ${[0, 45, 90, 135, 180, 225, 270, 315].map((a) =>
      `<circle class="w" cx="${300 + 82 * Math.cos(a * Math.PI / 180)}" cy="${740 + 82 * Math.sin(a * Math.PI / 180)}" r="14"/>`).join('')}
    <path class="d" d="M470 520l36 30-40 280-34 0z"/>
    <rect class="k" x="420" y="820" width="80" height="22" rx="8"/>
    <rect class="k" x="448" y="838" width="26" height="50" rx="8"/>`,

  // The gut, folding on itself.
  gut: `
    <path d="M120 520c-60 0-60 100 0 100h300c80 0 80 110 0 110H190c-70 0-70 110 0 110h330"
      fill="none" style="stroke:var(--w)" stroke-width="64" stroke-linecap="round" stroke-linejoin="round"/>
    <path d="M120 520c-60 0-60 100 0 100h300c80 0 80 110 0 110H190c-70 0-70 110 0 110h330"
      fill="none" style="stroke:var(--l)" stroke-width="22" stroke-linecap="round" stroke-dasharray="2 46"/>`,

  // Work in, more out: three blocks into one wide arrow.
  'high-output-management': `
    <rect class="d" x="60" y="560" width="110" height="80" rx="12"/>
    <rect class="d" x="60" y="660" width="110" height="80" rx="12"/>
    <rect class="d" x="60" y="760" width="110" height="80" rx="12"/>
    <path class="k" d="M200 560h170v-60l180 200-180 200v-60H200z"/>
    <rect class="w" x="240" y="680" width="150" height="40" rx="10"/>`,

  // A record, and the light that falls on a hit.
  'hit-makers': `
    <path class="w" d="M300 420l40 200 160-110-120 160 200 40-200 40 120 160-160-110-40 200-40-200-160 110 120-160-200-40 200-40-120-160 160 110z" opacity=".35"/>
    <circle class="k" cx="300" cy="700" r="170"/>
    <circle class="d" cx="300" cy="700" r="130" opacity=".5"/>
    <circle class="g" cx="300" cy="700" r="60"/>
    <circle class="k" cx="300" cy="700" r="12"/>`,

  // A plane with its holes: where the ones that came home were hit.
  'how-not-to-be-wrong': `
    <path class="w" d="M300 470c20 0 30 30 30 70v110l210 90v50l-210-40v110l60 40v40l-90-24-90 24v-40l60-40V750l-210 40v-50l210-90V540c0-40 10-70 30-70z"/>
    ${[[300, 560], [292, 610], [312, 690], [180, 735], [210, 728], [420, 735], [460, 755], [300, 860], [380, 742]].map(([x, y]) =>
      `<circle class="k" cx="${x}" cy="${y}" r="9"/>`).join('')}`,

  // A pie, a slice short.
  'humble-pi': `
    <circle class="s" cx="310" cy="712" r="190"/>
    <path class="w" d="M300 700V510a190 190 0 1 0 164.5 285z"/>
    <path class="l" d="M300 700l164.5 95a190 190 0 0 0 0-190z" opacity=".0"/>
    <path class="k" d="M352 660V470a190 190 0 0 1 164.5 95z"/>
    <circle class="d" cx="230" cy="640" r="14"/>
    <circle class="d" cx="200" cy="740" r="14"/>
    <circle class="d" cx="290" cy="790" r="14"/>`,

  // An eye at the instant it closes: the cut.
  'in-the-blink-of-an-eye': `
    <path class="w" d="M60 700c120-150 360-150 480 0-120 150-360 150-480 0z"/>
    <circle class="k" cx="300" cy="700" r="92"/>
    <circle class="w" cx="330" cy="670" r="22"/>
    <path class="d" d="M50 700c120-150 380-150 500 0V470H50z"/>
    <path class="k" d="M60 700c120-108 360-108 480 0-120-60-360-60-480 0z"/>`,

  // One large circle, and the small ones turning to it.
  influence: `
    <circle class="k" cx="300" cy="680" r="96"/>
    ${[...Array(12).keys()].map((i) => {
      const a = (i / 12) * Math.PI * 2;
      const r = i % 2 ? 190 : 165;
      const x = 300 + r * Math.cos(a);
      const y = 680 + r * Math.sin(a) * 0.9;
      return `<circle class="w" cx="${x.toFixed(1)}" cy="${y.toFixed(1)}" r="${i % 3 ? 22 : 28}"/>`;
    }).join('')}`,

  // A balance, level.
  justice: `
    <rect class="k" x="288" y="500" width="24" height="320" rx="10"/>
    <path class="k" d="M210 860h180l-40-48h-100z"/>
    <rect class="k" x="90" y="540" width="420" height="20" rx="10"/>
    <circle class="k" cx="300" cy="516" r="26"/>
    <path class="w" d="M60 700h170a85 85 0 0 1-170 0z"/>
    <path class="w" d="M370 700h170a85 85 0 0 1-170 0z"/>
    <path class="d" d="M145 560l-72 140h12l60-118 60 118h12zM455 560l-72 140h12l60-118 60 118h12z"/>`,

  // A door of light in a dark wall.
  'mans-search-for-meaning': `
    <rect class="d" x="0" y="470" width="600" height="430"/>
    <path class="w" d="M230 900V600a70 70 0 0 1 140 0v300z"/>
    <path class="l" d="M230 900h140l170 0-80 0z" opacity=".5"/>
    <path class="l" d="M230 900L120 900 230 860z" opacity=".0"/>
    <path class="w" d="M230 900h140l120 0H110z" opacity=".25"/>`,

  // A ball, and the numbers that picked the team.
  moneyball: `
    ${[110, 170, 140, 230, 200, 290].map((h, i) =>
      `<rect class="d" x="${60 + i * 52}" y="${860 - h}" width="36" height="${h}" rx="6"/>`).join('')}
    <circle class="w" cx="410" cy="670" r="140"/>
    <path d="M320 560c40 40 40 180 0 220M500 560c-40 40-40 180 0 220" fill="none" style="stroke:var(--k)" stroke-width="10" stroke-dasharray="2 18" stroke-linecap="round"/>`,

  // Notes rising from a head in profile.
  musicophilia: `
    <path class="d" d="M150 900V780c-40-20-60-70-50-120 16-90 100-150 200-150 110 0 190 80 190 180 0 60-30 110-80 140v70z"/>
    <circle class="w" cx="300" cy="650" r="20"/>
    <path class="w" d="M330 560h10v110a30 24 0 1 1-10-20zM400 520h10v110a30 24 0 1 1-10-20z"/>
    <rect class="w" x="330" y="520" width="80" height="16" rx="6"/>`,

  // A gentle push: a finger's touch moves the ball the right way.
  nudge: `
    <path class="d" d="M0 900V820L600 640V900z"/>
    <circle class="w" cx="360" cy="618" r="92"/>
    <path class="k" d="M40 560h150a44 44 0 0 1 0 88H40z"/>
    <rect class="k" x="40" y="520" width="84" height="40" rx="18"/>
    <rect class="k" x="40" y="648" width="84" height="40" rx="18"/>
    <path class="w" d="M260 520l20 18M250 600h26M262 676l20-18" style="stroke:var(--w)" stroke-width="10" stroke-linecap="round" opacity=".7"/>`,

  // One figure, apart from the crowd.
  quiet: `
    ${[...Array(18).keys()].map((i) =>
      `<circle class="d" cx="${360 + (i % 6) * 38}" cy="${560 + Math.floor(i / 6) * 38}" r="14"/>`).join('')}
    <circle class="k" cx="160" cy="700" r="40"/>
    <path class="k" d="M100 860c0-70 30-110 60-110s60 40 60 110z"/>`,

  // Many paths that meet in one place.
  range: `
    ${[90, 180, 270, 360, 450, 540].map((x, i) =>
      `<path d="M${x} 870C${x} 760 300 700 300 560" fill="none" style="stroke:var(--${i % 2 ? 'w' : 'k'})" stroke-width="18" stroke-linecap="round"/>`).join('')}
    <circle class="w" cx="300" cy="540" r="34"/>`,

  // The wheel the salary turns, and the pile that pays for itself.
  'rich-dad-poor-dad': `
    <circle class="k" cx="210" cy="700" r="150"/>
    <circle class="g" cx="210" cy="700" r="118"/>
    ${[...Array(12).keys()].map((i) => {
      const a = (i / 12) * Math.PI * 2;
      return `<rect class="k" x="204" y="582" width="12" height="118" rx="6" transform="rotate(${(i * 30)} 210 700)" opacity=".18"/>`;
    }).join('')}
    <circle class="k" cx="210" cy="700" r="22"/>
    <path class="k" d="M190 860h40l-20-60z"/>
    ${[0, 1, 2, 3, 4, 5].map((i) =>
      `<rect class="${i % 2 ? 'd' : 'w'}" x="${400 + (i % 2) * 6}" y="${830 - i * 44}" width="140" height="36" rx="18"/>`).join('')}`,

  // Salt, fat, acid, heat: a crystal, a drop, a lemon, a flame.
  'salt-fat-acid-heat': `
    <rect class="w" x="110" y="510" width="130" height="130" rx="14" transform="rotate(12 175 575)"/>
    <path class="k" d="M425 500c40 60 72 104 72 140a72 72 0 0 1-144 0c0-36 32-80 72-140z"/>
    <path class="w" d="M100 800a80 80 0 0 1 160 0z"/>
    <path class="d" d="M120 800a60 60 0 0 1 120 0z"/>
    <path class="w" d="M180 800V748M152 800l14-40M208 800l-14-40" fill="none" style="stroke:var(--w)" stroke-width="6"/>
    <path class="k" d="M425 870c-60 0-90-40-80-90 8-40 40-60 40-100 30 30 40 60 34 90 20-10 30-30 30-50 30 30 46 60 46 90 0 40-30 60-70 60z"/>`,

  // Strangers round one fire, held together by a story.
  sapiens: `
    <path class="w" d="M300 640c34 40 56 80 56 120a56 56 0 0 1-112 0c0-40 22-80 56-120z"/>
    <path class="l" d="M300 720c16 20 26 36 26 52a26 26 0 0 1-52 0c0-16 10-32 26-52z"/>
    ${[...Array(9).keys()].map((i) => {
      const a = Math.PI * (0.05 + (i / 8) * 0.9) + Math.PI;
      const x = 300 + 210 * Math.cos(a);
      const y = 800 + 150 * Math.sin(a) * -1 * -1;
      return `<circle class="k" cx="${x.toFixed(1)}" cy="${(800 - 150 * Math.abs(Math.sin(a))).toFixed(1)}" r="24"/>
        <path class="k" d="M${(x - 30).toFixed(1)} ${(860 - 150 * Math.abs(Math.sin(a)) + 20).toFixed(1)}a30 34 0 0 1 60 0z"/>`;
    }).join('')}
    <rect class="d" x="200" y="820" width="200" height="22" rx="11"/>`,

  // The lanes of a track, and a runner's stride.
  'shoe-dog': `
    ${[0, 1, 2, 3].map((i) =>
      `<path d="M-20 ${900 - i * 70}C200 ${780 - i * 70} 400 ${760 - i * 60} 640 ${560 - i * 40}" fill="none" style="stroke:var(--w)" stroke-width="10" opacity="${0.9 - i * 0.18}"/>`).join('')}
    <path class="k" d="M140 760c30-20 60-50 80-80l40 10c10 20 40 30 90 30 60 0 110 20 110 50v20H140z"/>
    <rect class="w" x="140" y="820" width="320" height="16" rx="8"/>`,

  // A branch in spring, and no bird singing on it.
  'silent-spring': `
    <path class="k" d="M600 640C440 660 300 700 120 820l-10-14c160-120 300-170 490-188z"/>
    <path class="k" d="M380 694c-20-40-10-80 20-110l10 6c-24 30-30 64-14 100z"/>
    <ellipse class="w" cx="420" cy="560" rx="34" ry="18" transform="rotate(-30 420 560)"/>
    <ellipse class="w" cx="240" cy="740" rx="30" ry="16" transform="rotate(30 240 740)"/>
    <ellipse class="w" cx="520" cy="610" rx="30" ry="16" transform="rotate(-20 520 610)"/>
    <ellipse class="d" cx="320" cy="690" rx="26" ry="14" transform="rotate(-40 320 690)"/>`,

  // A smile reached by stepping stones that do not quite line up.
  'stumbling-on-happiness': `
    <circle class="w" cx="420" cy="590" r="100"/>
    <path class="k" d="M360 610a60 60 0 0 0 120 0z"/>
    <circle class="k" cx="388" cy="570" r="12"/>
    <circle class="k" cx="452" cy="570" r="12"/>
    <ellipse class="k" cx="110" cy="850" rx="70" ry="22"/>
    <ellipse class="d" cx="250" cy="800" rx="62" ry="20"/>
    <ellipse class="k" cx="160" cy="740" rx="52" ry="18"/>`,

  // A dial that reads a probability, not a yes.
  superforecasting: `
    <path class="w" d="M70 800a230 230 0 0 1 460 0z"/>
    <path class="l" d="M300 800L130 640a230 230 0 0 1 170-70z" opacity=".9"/>
    <path class="d" d="M300 800V570a230 230 0 0 1 162 67z"/>
    <path class="k" d="M292 806l130-170 16 12-130 170z"/>
    <circle class="k" cx="300" cy="800" r="26"/>`,

  // Many white, and one that is not.
  'the-black-swan': `
    ${[...Array(20).keys()].map((i) => {
      const x = 90 + (i % 5) * 105, y = 520 + Math.floor(i / 5) * 95;
      return `<circle class="${i === 13 ? 'k' : 'w'}" cx="${x}" cy="${y}" r="${i === 13 ? 40 : 32}"/>`;
    }).join('')}`,

  // A candle in the dark.
  'the-demon-haunted-world': `
    <circle class="l" cx="300" cy="620" r="230" opacity=".35"/>
    <circle class="l" cx="300" cy="620" r="140" opacity=".45"/>
    <path class="w" d="M300 500c40 50 60 90 60 120a60 60 0 0 1-120 0c0-30 20-70 60-120z"/>
    <rect class="k" x="250" y="700" width="100" height="200" rx="10"/>
    <rect class="d" x="296" y="680" width="8" height="24"/>`,

  // A table of the elements, one of them running.
  'the-disappearing-spoon': `
    ${[...Array(24).keys()].map((i) => {
      const x = 70 + (i % 6) * 80, y = 500 + Math.floor(i / 6) * 80;
      return i === 15 ? '' : `<rect class="${i % 5 === 0 ? 'w' : 'k'}" x="${x}" y="${y}" width="66" height="66" rx="10" opacity="${i % 5 === 0 ? 1 : 0.85}"/>`;
    }).join('')}
    <path class="w" d="M310 660h66v40c0 20-6 30-14 30s-12-10-12-24c0 30-8 60-18 60s-14-20-14-46c0 10-4 20-8 20z"/>
    <ellipse class="w" cx="340" cy="868" rx="56" ry="12"/>`,

  // The double helix, its rungs.
  'the-double-helix': `
    ${[...Array(16).keys()].map((i) => {
      const y = 480 + i * 26;
      const s = Math.sin(i * 0.55);
      const x1 = 300 + 150 * s, x2 = 300 - 150 * s;
      return `<rect class="${i % 2 ? 'l' : 'w'}" x="${Math.min(x1, x2)}" y="${y - 5}" width="${Math.abs(x1 - x2)}" height="10" rx="5" opacity=".75"/>
        <circle class="k" cx="${x1.toFixed(1)}" cy="${y}" r="16"/><circle class="d" cx="${x2.toFixed(1)}" cy="${y}" r="16"/>`;
    }).join('')}`,

  // A dish of cells that go on dividing.
  'the-immortal-life-of-henrietta-lacks': `
    <circle class="w" cx="300" cy="690" r="200"/>
    <circle class="l" cx="300" cy="690" r="176"/>
    ${[[230, 620, 42], [320, 600, 36], [380, 680, 46], [270, 720, 40], [350, 770, 34], [200, 700, 26], [420, 600, 22], [240, 800, 24]].map(([x, y, r]) =>
      `<circle class="g" cx="${x}" cy="${y}" r="${r}"/><circle class="k" cx="${x + r * 0.2}" cy="${y - r * 0.1}" r="${r * 0.32}"/>`).join('')}`,

  // A weight carried with room to spare: the margin of safety.
  'the-intelligent-investor': `
    <rect class="k" x="120" y="780" width="360" height="80" rx="10"/>
    <rect class="k" x="160" y="620" width="70" height="170"/>
    <rect class="k" x="370" y="620" width="70" height="170"/>
    <rect class="k" x="120" y="590" width="360" height="40" rx="10"/>
    <rect class="w" x="250" y="530" width="100" height="60" rx="10"/>`,

  // A sentence grown like a tree.
  'the-language-instinct': `
    <path d="M300 510L170 640M300 510L430 640M170 640L100 770M170 640L240 770M430 640L380 770M430 640L500 770" fill="none" style="stroke:var(--k)" stroke-width="14" stroke-linecap="round"/>
    <circle class="k" cx="300" cy="510" r="30"/>
    <circle class="w" cx="170" cy="640" r="26"/><circle class="w" cx="430" cy="640" r="26"/>
    ${[100, 240, 380, 500].map((x, i) => `<rect class="${i % 2 ? 'w' : 'd'}" x="${x - 44}" y="770" width="88" height="56" rx="14"/>`).join('')}`,

  // The whole haystack, and the needle nobody needs to find.
  'the-little-book-of-common-sense-investing': `
    <defs><clipPath id="stack"><path d="M60 880C60 690 150 548 300 548S540 690 540 880z"/></clipPath></defs>
    <ellipse class="s" cx="300" cy="884" rx="270" ry="22"/>
    <path class="w" d="M60 880C60 690 150 548 300 548S540 690 540 880z"/>
    <g clip-path="url(#stack)">
      <path class="m" d="M0 660q75 26 150 0t150 0 150 0 150 0v34q-75 26-150 0t-150 0-150 0-150 0z" opacity=".55"/>
      <path class="m" d="M0 750q75 26 150 0t150 0 150 0 150 0v34q-75 26-150 0t-150 0-150 0-150 0z" opacity=".55"/>
      <path class="m" d="M0 840q75 26 150 0t150 0 150 0 150 0v60H0z" opacity=".55"/>
    </g>
    ${[[250, 548, -24], [285, 540, -8], [318, 540, 10], [350, 548, 26]].map(([x, y, r]) =>
      `<rect class="m" x="${x - 4}" y="${y - 34}" width="8" height="44" rx="4" transform="rotate(${r} ${x} ${y})"/>`).join('')}
    <g transform="rotate(-30 470 610)">
      <path class="k" d="M465 520h10l3 150-8 16-8-16z"/>
      <ellipse class="w" cx="470" cy="536" rx="2.6" ry="9"/>
    </g>`,

  // A hat, and a face where its crown should be.
  'the-man-who-mistook-his-wife-for-a-hat': `
    <ellipse class="k" cx="300" cy="790" rx="250" ry="56"/>
    <path class="k" d="M170 790V610c0-60 60-90 130-90s130 30 130 90v180z"/>
    <rect class="w" x="170" y="720" width="260" height="34"/>
    <circle class="w" cx="260" cy="640" r="14"/><circle class="w" cx="340" cy="640" r="14"/>
    <path class="w" d="M270 680a30 22 0 0 0 60 0z"/>`,

  // A plate in four: what we choose to eat.
  'the-omnivores-dilemma': `
    <circle class="w" cx="300" cy="690" r="210"/>
    <circle class="l" cx="300" cy="690" r="170"/>
    <path class="k" d="M300 690V520a170 170 0 0 1 170 170z"/>
    <path class="d" d="M300 690H130a170 170 0 0 0 170 170z"/>
    ${[...Array(8).keys()].map((i) => `<ellipse class="w" cx="${190 + (i % 2) * 34}" cy="${580 + Math.floor(i / 2) * 26}" rx="14" ry="11"/>`).join('')}
    <ellipse class="w" cx="388" cy="790" rx="52" ry="26" transform="rotate(-30 388 790)"/>`,

  // A head in profile with a coin where the thinking is.
  'the-psychology-of-money': `
    <path class="k" d="M170 900V790c-50-30-70-80-60-140 14-90 96-150 196-150 110 0 190 76 190 176 0 20-4 40-10 56l40 54-50 10v40c0 30-20 46-50 46h-70v58z"/>
    <circle class="w" cx="310" cy="660" r="72"/>
    <circle class="g" cx="310" cy="660" r="52"/>
    <rect class="w" x="298" y="626" width="24" height="68" rx="8"/>`,

  // An egg with the code of what will hatch.
  'the-selfish-gene': `
    <path class="w" d="M300 500c100 0 170 150 170 250 0 90-76 140-170 140s-170-50-170-140c0-100 70-250 170-250z"/>
    ${[...Array(9).keys()].map((i) => {
      const y = 600 + i * 26, s = Math.sin(i * 0.8);
      return `<circle class="k" cx="${(300 + 50 * s).toFixed(1)}" cy="${y}" r="10"/><circle class="d" cx="${(300 - 50 * s).toFixed(1)}" cy="${y}" r="10"/>`;
    }).join('')}`,

  // Ripples on a shallow surface, and the pointer skimming them.
  'the-shallows': `
    ${[0, 1, 2, 3, 4].map((i) =>
      `<path d="M0 ${620 + i * 60}q75-30 150 0t150 0 150 0 150 0" fill="none" style="stroke:var(--${i % 2 ? 'l' : 'w'})" stroke-width="16" stroke-linecap="round" opacity="${1 - i * 0.12}"/>`).join('')}
    <path class="k" d="M380 470l0 140 34-30 26 56 24-10-26-56 46-4z"/>`,

  // Noise, and the line that runs through it.
  'the-signal-and-the-noise': `
    ${[...Array(60).keys()].map((i) => {
      const x = 40 + ((i * 97) % 520), y = 520 + ((i * 53) % 340);
      return `<circle class="${i % 3 ? 'd' : 'l'}" cx="${x}" cy="${y}" r="${4 + (i % 4) * 2}"/>`;
    }).join('')}
    <path d="M30 700c90-150 180-150 270 0s180 150 270 0" fill="none" style="stroke:var(--k)" stroke-width="20" stroke-linecap="round"/>`,

  // A track's bend, its lanes a ladder of code.
  'the-sports-gene': `
    <path d="M600 520H330a180 180 0 0 0 0 360H600" fill="none" style="stroke:var(--k)" stroke-width="110"/>
    ${[...Array(9).keys()].map((i) => {
      const a = Math.PI / 2 + (i / 8) * Math.PI;
      const x = 330 + 180 * Math.cos(a), y = 700 - 180 * Math.sin(a);
      return `<circle class="w" cx="${x.toFixed(1)}" cy="${y.toFixed(1)}" r="10"/>`;
    }).join('')}
    <rect class="w" x="440" y="512" width="12" height="16" /><rect class="w" x="440" y="872" width="12" height="16"/>`,

  // A frame, and the strokes of paint in it.
  'the-story-of-art': `
    <rect class="k" x="90" y="500" width="420" height="360" rx="8"/>
    <rect class="l" x="126" y="536" width="348" height="288" rx="4"/>
    <circle class="w" cx="380" cy="610" r="42"/>
    <path class="d" d="M126 824V720c60-40 120-50 180-20s110 20 168-20v144z"/>
    <path class="g" d="M126 824v-50c70-30 130-30 200 0s100 20 148 0v50z"/>`,

  // A tower of blocks, one turning over: a revolution.
  'the-structure-of-scientific-revolutions': `
    <rect class="k" x="160" y="780" width="280" height="80" rx="8"/>
    <rect class="d" x="180" y="700" width="240" height="80" rx="8"/>
    <rect class="k" x="200" y="620" width="200" height="80" rx="8"/>
    <rect class="w" x="260" y="500" width="200" height="80" rx="8" transform="rotate(28 360 540)"/>`,

  // The quick and the slow: a bolt and a spiral.
  'thinking-fast-and-slow': `
    <path class="k" d="M200 480l-110 220h90l-60 180 170-240h-96l70-160z"/>
    <path d="M430 700m-8 0a8 8 0 1 1 16 0a24 24 0 1 1-48 0a40 40 0 1 1 80 0a56 56 0 1 1-112 0a72 72 0 1 1 144 0a88 88 0 1 1-176 0"
      fill="none" style="stroke:var(--w)" stroke-width="16" stroke-linecap="round"/>`,

  // A card in the hand and a die in the air.
  'thinking-in-bets': `
    <g transform="rotate(-12 220 700)">
      <rect class="w" x="110" y="560" width="220" height="300" rx="20"/>
      <path class="k" d="M220 650c30 40 60 60 60 90a30 30 0 0 1-50 20l14 40h-48l14-40a30 30 0 0 1-50-20c0-30 30-50 60-90z"/>
    </g>
    <g transform="rotate(18 440 620)">
      <rect class="k" x="370" y="550" width="140" height="140" rx="22"/>
      <circle class="w" cx="404" cy="584" r="12"/><circle class="w" cx="440" cy="620" r="12"/><circle class="w" cx="476" cy="656" r="12"/>
    </g>`,

  // Headphones round a mind.
  'this-is-your-brain-on-music': `
    <path d="M140 760V680a160 160 0 0 1 320 0v80" fill="none" style="stroke:var(--k)" stroke-width="30" stroke-linecap="round"/>
    <rect class="k" x="100" y="700" width="80" height="150" rx="30"/>
    <rect class="k" x="420" y="700" width="80" height="150" rx="30"/>
    <path class="w" d="M240 820c-40 0-50-40-30-60-20-30 10-70 40-60 10-30 60-30 70 0 30-10 60 20 40 50 30 20 10 70-30 70z"/>`,

  // An eye looking out of a frame.
  'ways-of-seeing': `
    <rect class="k" x="80" y="520" width="440" height="330" rx="10"/>
    <rect class="d" x="110" y="550" width="380" height="270" rx="4"/>
    <path class="w" d="M140 685c80-100 240-100 320 0-80 100-240 100-320 0z"/>
    <circle class="k" cx="300" cy="685" r="58"/>
    <circle class="w" cx="320" cy="665" r="14"/>`,

  // The tree of descent: one stem, branching, most branches ending, a few
  // going on to the present. (The example of a book from the server.)
  'on-the-origin-of-species': `
    <path d="M300 880V780M300 780L180 690M300 780L420 700M180 690L120 600M180 690L230 610M420 700L360 610M420 700L490 560M230 610L260 520M360 610L330 540M490 560L520 480"
      fill="none" style="stroke:var(--k)" stroke-width="16" stroke-linecap="round"/>
    <circle class="w" cx="260" cy="510" r="22"/><circle class="w" cx="520" cy="470" r="22"/>
    <circle class="d" cx="120" cy="596" r="14"/><circle class="d" cx="330" cy="536" r="14"/>
    <ellipse class="w" cx="440" cy="820" rx="70" ry="38"/>
    <circle class="w" cx="500" cy="790" r="30"/>
    <path class="k" d="M526 784l30 8-30 8z"/>
    <circle class="k" cx="508" cy="784" r="5"/>
    <path class="d" d="M372 812l-40-14 46-6z"/>`,

  // A model with a fuse lit.
  'weapons-of-math-destruction': `
    <circle class="k" cx="280" cy="720" r="150"/>
    <rect class="k" x="350" y="550" width="70" height="60" rx="10" transform="rotate(40 385 580)"/>
    <path d="M410 545c30-40 60-40 80-70" fill="none" style="stroke:var(--k)" stroke-width="10" stroke-linecap="round"/>
    <path class="w" d="M500 440l10 30 30 8-30 10-10 30-10-30-30-10 30-8z"/>
    <rect class="w" x="200" y="680" width="56" height="12" rx="6"/><rect class="w" x="222" y="658" width="12" height="56" rx="6"/>
    <rect class="w" x="290" y="690" width="60" height="12" rx="6"/><rect class="w" x="290" y="716" width="60" height="12" rx="6"/>`,

  // Nothing, and then the one thing.
  'zero-to-one': `
    <path class="w" fill-rule="evenodd" d="M200 520c80 0 130 80 130 180s-50 180-130 180S70 800 70 700s50-180 130-180zm0 60c-36 0-60 50-60 120s24 120 60 120 60-50 60-120-24-120-60-120z"/>
    <path class="k" d="M450 520h60v360h-70V610l-50 30v-70z"/>`,
};

module.exports = { ART };
