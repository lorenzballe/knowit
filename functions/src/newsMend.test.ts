import assert from 'node:assert/strict';
import { test } from 'node:test';

import { cardProblems, type NewsCard } from './news.js';
import { cutOut, fitted, LENGTHS, placesOf, sentencesOf, words } from './newsMend.js';

/** One of the two stories printed on 31 December 2026, as the writer gave it. */
const card = (over: Record<string, unknown> = {}, scene: Record<string, unknown> = {}): NewsCard =>
  ({
    id: 'news-2026-12-31-meta',
    topic: 'technology',
    question: 'Why would a top AI boss say humans are stupid, and why does he now say sorry?',
    answer:
      "At a private retreat, Wang was asked to explore provocative scenarios about AI's future. He argued AI could become better than humans at making money, and that a few AI firms might dominate the economy. After the recording leaked, he called his words 'totally dumb and wrong' and said they were taken out of context. The host, Neil Mehta, said he had deliberately challenged him to be provocative, and critics want the full audio released so listeners can judge for themselves.",
    move: 'Context changes how a statement reads, but it does not undo what was actually said.',
    ask: 'What have I said that would read badly without its context?',
    keywords: ['artificial intelligence', 'leaks', 'a phrase of five whole words'],
    ...over,
    scene: {
      type: 'news',
      headline: "Meta's AI chief apologises for calling humans 'stupid' in leaked audio",
      outlet: 'BBC News',
      reported: ['BBC News', 'The Guardian'],
      date: '2026-12-31',
      expires: '2027-01-03',
      summary: "Alexandr Wang said AI would outdo humans at business. He calls the remarks 'totally dumb' and 'wrong'.",
      points: [
        "Alexandr Wang, Meta's chief AI officer, apologised after leaked audio of a private event was published.",
        "In the recording he called humans 'stupid' and used an offensive slur about human intelligence.",
        'He said AI would be better at making money and building businesses than humans.',
        "Wang says his remarks were 'clearly taken out of context'.",
      ],
      sides: [
        { who: 'Wang and Meta', view: "The remarks were asked-for provocative scenarios about AI's future, and the risks can be managed." },
        { who: 'Critics', view: "The remarks show the AI boss's real opinions, and some say he should release the full audio." },
      ],
      simply:
        "Meta's top AI boss was recorded at a private event saying humans are stupid and AI will do better than people at business. He has said sorry.",
      context: [
        { when: 'Jun 2025', text: "Wang leads Meta's AI research lab after Meta bought a 49% stake in his data company, Scale AI." },
        { when: 'Summer', text: 'Wang made the remarks at a 45-minute private retreat for Silicon Valley start-up founders.' },
      ],
      panels: [
        { label: 'What happened', text: "Meta's chief AI officer apologised after leaked audio of a private event. In it he called humans stupid." },
        { label: 'Why', figure: '45', text: 'At a 45-minute retreat he was asked for provocative scenarios. Wang says the excerpts were taken out of context.' },
        { label: 'What it means', text: 'His remarks raised concerns about who might control the economy.' },
      ],
      sources: [],
      rank: 1,
      world: false,
      ...scene,
    },
  }) as unknown as NewsCard;

const fault = (quote: string, c = card()) => ({ words: quote, at: placesOf(c, quote), why: 'the articles do not say it' });

test('sentences end where a reader would end them', () => {
  assert.deepEqual(sentencesOf('Shares fell 3.5% to €145.46. Mr. Trump met St. Petersburg’s mayor at 6 p.m. on Friday! Why? “It was wrong.” He left.'), [
    'Shares fell 3.5% to €145.46.',
    'Mr. Trump met St. Petersburg’s mayor at 6 p.m. on Friday!',
    'Why?',
    '“It was wrong.”',
    'He left.',
  ]);
  assert.deepEqual(sentencesOf('U.S. Treasury yields rose'), ['U.S. Treasury yields rose']);
  assert.deepEqual(sentencesOf(''), []);
});

test('a quote is found in the parts that say it, however it is copied; what the story does not say is nowhere', () => {
  const c = card();
  assert.deepEqual(placesOf(c, "called his words ‘totally dumb and wrong’"), ['answer']);
  assert.deepEqual(placesOf(c, 'Jun 2025: Wang leads Meta’s AI research lab'), ['context[0]']);
  // A word left out by the copying hand.
  assert.deepEqual(placesOf(c, 'He said AI would be better at making money and building businesses'), ['points[2]']);
  assert.deepEqual(placesOf(c, 'Wang made remarks at a private retreat for Silicon Valley founders'), ['context[1]']);
  // From the checker's own notes of that morning: neither is in the story.
  assert.deepEqual(placesOf(c, "The story omits that Meta's board was told"), []);
  assert.deepEqual(placesOf(c, 'Wang resigned on Tuesday'), []);
  assert.deepEqual(placesOf(c, ''), []);
});

test('what runs over is brought to length by whole sentences, and nothing else is touched', () => {
  const c = card({}, {
    sides: ['A', 'B', 'C'].map((who) => ({ who, view: 'A view.' })),
    context: Array.from({ length: 6 }, (_, i) => ({ when: `202${i}`, text: 'A step.' })),
    points: Array.from({ length: 6 }, (_, i) => `Point ${i}.`),
    then: { label: 'It happened before', year: 2003, headline: 'Before', line: 'The same.' },
  });
  c.scene.panels[2].text = `${'A sentence of the panel that goes on. '.repeat(6)}`.trim();
  const f = fitted(c, 0.2);
  assert.equal(words(c.answer), 81);
  assert.equal(words(f.answer), 55);
  assert.ok(f.answer.endsWith('taken out of context.'));
  assert.deepEqual(f.scene.sides.map((s) => s.who), ['A', 'B']);
  assert.deepEqual(f.scene.context!.map((s) => s.when), ['2022', '2023', '2024', '2025']);
  assert.equal(f.scene.points.length, 4);
  assert.ok(f.scene.panels[2].text.length <= LENGTHS.panel * 1.2 && f.scene.panels[2].text.endsWith('goes on.'));
  // Three panels and a past case are four steps: the past case goes.
  assert.equal(f.scene.then, undefined);
  assert.deepEqual(f.keywords, ['artificial intelligence', 'leaks']);
  assert.deepEqual(cardProblems(f, 0.2), []);
  assert.equal(f.scene.headline, c.scene.headline);
  assert.equal(f.scene.panels[0].text, c.scene.panels[0].text);
  // One long sentence is the writer's to mend, not to be broken here; and
  // an answer is never cut to less than its least.
  const long = `${'word '.repeat(70).trim()}.`;
  assert.equal(fitted(card({ answer: long })).answer, long);
  assert.equal(fitted(card({ answer: `Too short to stand alone. ${long}` })).answer, `Too short to stand alone. ${long}`);
  // A side alone is no side; a figure with no number is no figure.
  const odd = fitted(card({}, { sides: [{ who: 'A', view: 'A view.' }], panels: [{ label: 'Why', figure: 'many', text: 'Text.' }] }));
  assert.deepEqual(odd.scene.sides, []);
  assert.equal(odd.scene.panels[0].figure, undefined);
});

test('a fault is cut out where it stands: a point, a step, both sides, a sentence, with the number it gave', () => {
  const c = card();
  const cut = (quote: string) => cutOut(c, [fault(quote)]);
  assert.equal(cut('used an offensive slur')!.scene.points.length, 3);
  assert.deepEqual(cut('49% stake in his data company')!.scene.context!.map((s) => s.when), ['Summer']);
  assert.deepEqual(cut('the risks can be managed')!.scene.sides, []);
  assert.equal(cut('He has said sorry')!.scene.simply, "Meta's top AI boss was recorded at a private event saying humans are stupid and AI will do better than people at business.");
  assert.equal(cut('was recorded at a private event')!.scene.simply, '');
  const answer = cut('a few AI firms might dominate the economy')!.answer;
  assert.ok(!answer.includes('dominate') && answer.startsWith('At a private retreat') && answer.includes('After the recording leaked'));
  const retreat = cut('45-minute')!;
  assert.equal(retreat.scene.context!.length, 1);
  assert.equal(retreat.scene.panels[1].figure, undefined);
  assert.equal(retreat.scene.panels[1].text, 'Wang says the excerpts were taken out of context.');
  // "In it he called…" leans on the sentence cut and would hang from
  // nothing: that panel cannot do without it.
  assert.equal(cut('apologised after leaked audio of a private event'), null);
  // The story cannot do without these: its headline, its question, how its
  // answer opens.
  assert.equal(cut("apologises for calling humans 'stupid'"), null);
  assert.equal(cut('humans are stupid, and why does he now say sorry'), null);
  assert.equal(cut('asked to explore provocative scenarios'), null);
  // Several at once; and the card handed over is left as it was.
  const all = cutOut(c, [fault('used an offensive slur'), fault('45-minute'), fault('a few AI firms might dominate')])!;
  assert.deepEqual([all.scene.points.length, all.scene.context!.length], [3, 1]);
  assert.deepEqual(c, card());
});
