// Draws the covers that are ours: the book's idea in the hand of the app's posters, with a few
// small words that say it. node tool/books/covers/drawn.cjs <folder>, then each picture goes to
// remote/books/<id>/cover.jpg (docs/REMOTE.md, "Changing a cover").
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');
const K = path.join(__dirname, '../../../docs/cards/kit/fonts');
const face = (n, x) => `@font-face{font-family:${n};src:url(data:font/woff2;base64,${fs.readFileSync(path.join(K, x)).toString('base64')});font-weight:300 900}`;
const rnd = s => () => (s = (s * 16807) % 2147483647) / 2147483647;
const spray = () => { const r = rnd(91); let o = ''; for (let i = 0; i < 190; i++) { const a = r() * 6.283, d = 58 + Math.pow(r(), .7) * 62, x = 97 + Math.cos(a) * d * .92, y = 196 + Math.sin(a) * d * 1.12; if (y > 300 || y < 112) continue; o += `<circle cx="${x.toFixed(1)}" cy="${y.toFixed(1)}" r="${(0.7 + r() * 1.7).toFixed(1)}" fill="#FFE3B8" opacity="${(.25 + r() * .5).toFixed(2)}"/>`; } return o; };
const pip = (x, y, r) => `<circle cx="${x}" cy="${y}" r="${r}" fill="#04352B"/>`;
const dom = (x, w, h, rot, n) => { const g = 284, p = w * .115, c = x + w / 2; return `<g transform="rotate(${rot} ${x + w} ${g})"><rect x="${x}" y="${g - h}" width="${w}" height="${h}" rx="${w * .2}" fill="#FFF3DC"/><path d="M${x + w * .84} ${g - h + w * .2} a${w * .16} ${w * .16} 0 0 1 ${w * .16} ${w * .16}" fill="none"/>${n ? `<path d="M${x + w * .18} ${g - h / 2} H${x + w * .82}" stroke="#04352B" stroke-width="${Math.max(1.2, w * .05)}" stroke-linecap="round"/>` : ''}${n > 1 ? pip(c, g - h * .75, p) + pip(x + w * .3, g - h * .36, p) + pip(x + w * .7, g - h * .14, p) : ''}${n > 2 ? pip(x + w * .3, g - h * .87, p) + pip(x + w * .7, g - h * .63, p) : ''}</g>`; };
const dir = process.argv[2], CREAM = '#FFF3DC';
const C = {
  'sapiens': { ground: '#B5370D', au: 'Yuval Noah Harari', ti: 'Sapiens', s: 45, d: `
    <circle cx="112" cy="224" r="112" fill="#CB4D19"/><circle cx="112" cy="224" r="80" fill="#E4742F"/><g transform="translate(15 24)">${spray()}
    <g stroke="${CREAM}" stroke-linecap="round" fill="none"><path d="M79 200 L64 128" stroke-width="20"/><path d="M95 198 L92 110" stroke-width="20"/><path d="M111 198 L120 120" stroke-width="20"/><path d="M125 208 L148 148" stroke-width="18"/><path d="M76 244 L32 200" stroke-width="21"/></g>
    <path d="M69 196 C69 184 134 184 134.500 204 C136 226 133 240 128 252 C125 262 126 284 130 320 H70 C73 290 74 272 68 256 C64 246 66 214 69 196 Z" fill="${CREAM}"/></g>`,
    notes: [[16, 84, 'How one ape took<br>the whole planet']] },
  'thinking-fast-and-slow': { ground: '#5A2BE2', au: 'Daniel Kahneman', ti: 'Thinking,<br>Fast and Slow', s: 26.5, d: `
    <circle cx="118" cy="214" r="112" fill="#7446F0"/><circle cx="118" cy="214" r="78" fill="#9670FF"/>
    <g transform="translate(19 6)"><path d="M146 92 L101 160 L129 158 L113 206 L167 138 L139 140 L163 92 Z" fill="#FFC93C"/></g>
    <rect x="0" y="278" width="200" height="22" fill="#2A0B78"/><g transform="translate(18 6)">
    <path d="M24 262 H130 C146 262 148 250 149 238" fill="none" stroke="${CREAM}" stroke-width="21" stroke-linecap="round"/>
    <g stroke="${CREAM}" stroke-width="4.500" stroke-linecap="round"><path d="M147 232 L143 213M153 232 L165 215"/></g><circle cx="142.500" cy="211" r="5" fill="${CREAM}"/><circle cx="166" cy="213" r="5" fill="${CREAM}"/>
    <circle cx="82" cy="232" r="37" fill="#FF8FB8"/><path d="M82 232 m0 0 c6 -7 15 0 12 9 c-4 12 -24 10 -27 -5 c-3 -18 15 -29 31 -22 c12 5 17 18 13 31" fill="none" stroke="#2A0B78" stroke-width="5.500" stroke-linecap="round"/></g>`,
    notes: [[16, 112, '<b>Fast</b> answers<br>before you think'], [16, 170, '<b>Slow</b><br>checks it']] },
  'atomic-habits': { ground: '#079A6B', au: 'James Clear', ti: 'Atomic<br>Habits', s: 40, d: `
    <circle cx="150" cy="206" r="108" fill="#12AE7B"/><circle cx="150" cy="206" r="76" fill="#35C894"/>
    ${dom(118, 62, 158, 0, 0)}<path d="M127 199 H171" stroke="#04352B" stroke-width="3.400" stroke-linecap="round"/><g fill="#04352B"><circle cx="137" cy="219" r="5.600"/><circle cx="151" cy="240" r="5.600"/><circle cx="165" cy="261" r="5.600"/></g><clipPath id="big"><rect x="118" y="126" width="62" height="158" rx="12.400"/></clipPath><g clip-path="url(#big)"><rect x="74" y="209" width="32" height="75" rx="6.400" transform="rotate(17 106 284)" fill="#35C894" stroke="#35C894" stroke-width="6"/></g>${dom(74, 32, 75, 17, 2)}${dom(47, 19, 48, 23, 1)}${dom(29, 11, 28, 28, 0)}${dom(17, 7, 17, 33, 0)}
    <rect x="0" y="283" width="200" height="17" fill="#04352B"/>`,
    notes: [[16, 204, '<b>Tiny</b><br>today'], [127, 135, '<u>huge</u><br>in a<br>year', '#04352B']] },
};
const html = k => { const b = C[k]; return `<style>${face('Fraunces', 'Fraunces.woff2')}${face('Figtree', 'Figtree.woff2')}*{margin:0;box-sizing:border-box}body{width:200px;height:300px;overflow:hidden;background:${b.ground};color:#fff;position:relative}svg{position:absolute;inset:0}
i{position:absolute;left:16px;top:15px;font:600 12.5px/1 Figtree;opacity:.82}h2{position:absolute;left:15.500px;top:32px;white-space:nowrap;font:600 ${b.s}px/1.02 Fraunces;letter-spacing:-.025em}p{position:absolute;font:600 14.5px/1.16 Figtree;letter-spacing:-.005em;white-space:nowrap}p b{font-weight:800;color:#FFC93C}p u{font-weight:800;text-decoration:none}
.f{position:absolute;inset:0;background:linear-gradient(90deg,rgba(0,0,0,.16) 0,rgba(0,0,0,.02) 2.600%,rgba(255,255,255,.2) 3.400%,rgba(255,255,255,.05) 4.600%,rgba(0,0,0,.1) 5.400%,rgba(0,0,0,0) 7%)}</style><svg viewBox="0 0 200 300" width="200" height="300">${b.d}</svg><i>${b.au}</i><h2>${b.ti}</h2>${b.notes.map(n => `<p style="left:${n[0]}px;top:${n[1]}px;${n[3] ? 'color:' + n[3] : ''}">${n[2]}</p>`).join('')}<div class="f"></div>`; };
(async () => { const br = await chromium.launch(), p = await br.newPage({ viewport: { width: 200, height: 300 }, deviceScaleFactor: 4 }); for (const k of Object.keys(C)) { await p.setContent(html(k)); await p.evaluate(() => document.fonts.ready); await p.screenshot({ path: `${dir}/${k}.png` }); } await br.close(); console.log('ok'); })();
