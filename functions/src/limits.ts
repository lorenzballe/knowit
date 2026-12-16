// What the AI may spend, in US dollars, for every call to the model together:
// the morning's news, the questions about a card and the coach's notes
// (budget.ts keeps the count). The owner wants the least spent while the app
// only has to work: the month stops at $15, and no day may spend more than
// $1, room for thousands of answers on Claude Haiku. Once either is spent,
// the news keeps the paper it has and the rest say "not available right now".

/** The most a calendar month (UTC) may spend. */
export const MONTH_BUDGET_USD = 15;

/** The most a day (UTC) may spend. */
export const DAY_BUDGET_USD = 1;

// The voice is Google Cloud Text-to-Speech now (tts.ts), unless the server
// switch `audio.elevenlabs` says ElevenLabs: Chirp 3: HD reads the first
// million characters of every month free and charges $30 a million after
// (2026). The three months below come to 950,000 together, Listen's,
// the books' and the news' and courses', so the voice stays inside the free
// million; raising any knob costs $0.03 a thousand past it. On ElevenLabs
// the plan's own characters are the bound, and the knobs would want
// lowering to it. What follows was written for ElevenLabs' prices.
//
// What the voice may read, in characters, for Listen (listen.ts): the day's
// five read aloud by ElevenLabs, which charges by the character, $0.08 for a
// thousand on Eleven v4. Each card is read once for everybody and kept, so
// what is spent is new cards, not readers. The plan the owner buys includes
// so many characters a month (Creator: 275,000): the month stops short of
// them, so the plan is never overdrawn, and no day may spend more than a
// tenth of it. Once either is spent nothing new is read until it turns; what
// was read before still plays. A plan with more characters is a bigger
// number here, and nothing else.

/** The most a calendar month (UTC) may have read aloud. */
export const LISTEN_MONTH_CHARS = 300_000;

/** The most a day (UTC) may have read aloud. */
export const LISTEN_DAY_CHARS = 25_000;

/** The most cards one reader may have read aloud in a day: today's five,
 * tomorrow's, and a few more. What bounds a phone that lies about its plan. */
export const LISTEN_CARDS_PER_DAY = 15;

// What the voice may read for books (books.ts): a book's summary read aloud,
// a part a clip, by ElevenLabs on Eleven v4 Turbo, $0.04 for a thousand
// characters, half of what v4 costs. Each part is read once for every reader
// and kept, so what is spent is new or changed summaries, never readers: a
// summary of about 2,200 words is about 13,500 characters, some 54 cents,
// once. The plan the owner buys includes so many characters a month
// (Starter, $6 a month: 150,000 on v4 Turbo); the month stops short of them,
// so it is never overdrawn, and a book is begun only when every part of it
// still to be read fits in what the month has left, so no book is left half
// read. Once the month is spent nothing new is read until it turns; what was
// read before still plays. The book audio's characters are counted apart
// from Listen's (bookSpend/{yyyy-mm}); with Listen off, as it is, the plan is
// the books' alone, and switching Listen on means a plan that holds both.

/** The most a calendar month (UTC) may have read aloud for books. */
export const BOOK_AUDIO_MONTH_CHARS = 300_000;

// What the voice may read for the news and the courses (voice.ts): a story,
// a desk's stories, the week's briefing or a lesson, read by ElevenLabs on
// Eleven v4 Turbo, $0.04 for a thousand characters, once for every reader
// and kept. A story is about 1,200 characters (5 cents), a lesson about
// 500, a desk's day about 6,000: what is spent is new stories and lessons,
// never readers. Counted apart from Listen's and the books'
// (voiceSpend/{yyyy-mm}); the month stops here, so the plan is never
// overdrawn. Once it is spent nothing new is read until it turns.

/** The most a calendar month (UTC) may have read aloud for the news and the courses. */
export const VOICE_MONTH_CHARS = 350_000;

/** Clips of the news and the courses one reader may ask to hear in a UTC
 * day, by plan (the knobs `voice.freePerDay`, `voice.trialPerDay`,
 * `voice.plusPerDay`): a few on the free plan, plenty on Astute+. */
export const VOICE_FREE_PER_DAY = 5;
export const VOICE_TRIAL_PER_DAY = 30;
export const VOICE_PLUS_PER_DAY = 60;
