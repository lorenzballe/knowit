/// What the card after the fifth says, on the free plan: one true thing a
/// day, from the reader's own state, and beside it what Astute+ would have
/// done with that day. The same sale every evening, word for word, was a
/// card the reader learnt to throw unread; a sentence about their own day
/// is one they read.
///
/// The rules, all here, where the tests hold them:
///
/// - **True tonight.** Each thing is read off the day as it was dealt and
///   answered: the cards of the five that came at random ([SixthKind.today])
///   and of tomorrow's five that will ([SixthKind.tomorrow]); a card missed
///   at 80% sure or more today ([SixthKind.sure]); cards the reader got
///   wrong that are back and waiting in Explore, where Astute+ would deal
///   them in the five, one a day ([SixthKind.misses]); a subject whose
///   answers have measured the reader a level above the one the free plan
///   deals them at ([SixthKind.level]). A thing that is not true tonight is
///   not said.
/// - **One a day.** Said once, it is the day's: the shelf and the deck say
///   the same, and a relaunch does too (AppState.sixthSaid).
/// - **Never what the last day said.** The kinds come round in a turn, and
///   each day says the first true one after the last day's.
/// - **Three evenings in seven.** A card that asks every evening is soon not
///   looked at (the owner, 27 December 2026): it offers Astute+ on the
///   first evening and on three of every seven ([sixthOffersOn],
///   `sixth.sellNights`), and never on the evening Astute+ has a page of
///   its own (lib/state/first_offers.dart). On the others it stays, and
///   invites the reader to something to open ([sixthInviteOn]).
library;

import '../data/pill_bank.dart' show PillBank;
import '../data/pills_repository.dart' show dateKey;
import '../data/topics.dart' show topicKeyForName;
import '../models/pill.dart';
import '../remote/knobs.dart';
import 'app_state.dart';
import 'first_offers.dart' show firstOfferDue;
import 'journey_record.dart' show kSureFrom;

/// How many evenings in seven the card offers Astute+ (`sixth.sellNights`):
/// three, as built; 7 is every evening, 0 none.
const RemoteNumber kSixthSellNights = RemoteNumber(
  'sixth.sellNights',
  fallback: 3,
  min: 0,
  max: 7,
);

/// Whether the reader's [evening]th evening, the first being 1, is one of
/// the [nights] in seven the card offers on: the first always, the others
/// spread over the seven. Three are the first, the fourth and the sixth.
bool sixthOffersOn(int evening, int nights) =>
    (evening - 1) * nights % 7 < nights;

/// Whether the card offers Astute+ tonight.
bool sixthOffersTonight(AppState app) =>
    !app.isPlus &&
    !app.firstOfferRoseToday &&
    firstOfferDue(app) == null &&
    sixthOffersOn(app.sixthEvening, kSixthSellNights.value);

/// What the card invites to on an evening it does not offer.
enum SixthInvite {
  /// A course: the one under way, or one the free plan opens.
  course,

  /// The week's book, free for everybody.
  book,

  /// Explore, at its top.
  explore,
}

/// The turn the invitations come round in, one an evening: with three
/// evenings of offers, a week's four.
const List<SixthInvite> kSixthInvites = [
  SixthInvite.course,
  SixthInvite.book,
  SixthInvite.course,
  SixthInvite.explore,
];

/// The turn as the server sets it (`sixth.invites`), one an evening, any of
/// the three as many times as it likes; [kSixthInvites] as built.
const RemoteParts kSixthInviteTurn = RemoteParts(
  'sixth.invites',
  fallback: ['course', 'book', 'course', 'explore'],
  of: ['course', 'book', 'explore'],
  repeats: true,
);

/// What the reader's [evening]th evening invites to, where the card offers
/// on [nights] in seven, and how many invitations came before it.
(SixthInvite, int) sixthInviteOn(int evening, int nights) {
  final List<SixthInvite> turn = [
    for (final String to in kSixthInviteTurn.value)
      SixthInvite.values.byName(to),
  ];
  int before = 0;
  for (int e = 1; e < evening; e++) {
    if (!sixthOffersOn(e, nights)) before++;
  }
  return (turn[before % turn.length], before);
}

/// The things the card can say.
enum SixthKind {
  /// Tomorrow's five, how many at random.
  tomorrow,

  /// A card missed today at 80% sure or more.
  sure,

  /// Cards got wrong, back and waiting in Explore.
  misses,

  /// Today's five, how many came at random.
  today,

  /// A subject measured a level above the one the free plan deals.
  level,
}

/// One thing the card says, with what it is made of.
class SixthLine {
  const SixthLine(this.kind, {this.n = 0, this.of = 0, this.subject});

  final SixthKind kind;

  /// The count it says: cards at random, cards waiting, how sure (in
  /// percent), or a subject's answers right.
  final int n;

  /// For [SixthKind.level], the answers [n] is of.
  final int of;

  /// For [SixthKind.level], the subject's key.
  final String? subject;

  /// How it is kept for the day, beside the day: `date|kind`.
  String keptAs(DateTime day) => '${dateKey(day)}|${kind.name}';

  @override
  bool operator ==(Object other) =>
      other is SixthLine &&
      other.kind == kind &&
      other.n == n &&
      other.of == of &&
      other.subject == subject;

  @override
  int get hashCode => Object.hash(kind, n, of, subject);

  @override
  String toString() => 'SixthLine(${kind.name}, $n of $of, $subject)';
}

/// The turn the kinds come round in: the clearest first, and the ones that
/// are true most evenings far apart, so most weeks say all of them.
const List<SixthKind> kSixthTurn = [
  SixthKind.tomorrow,
  SixthKind.sure,
  SixthKind.misses,
  SixthKind.today,
  SixthKind.level,
];

/// The turn as the server sets it (`sixth.says`): in another order, or with
/// some of them left out, which are then said only on an evening nothing
/// else on the list is true; [kSixthTurn] as built.
const RemoteParts kSixthSays = RemoteParts(
  'sixth.says',
  fallback: ['tomorrow', 'sure', 'misses', 'today', 'level'],
);

/// What is true tonight for [app]'s reader, by kind.
Map<SixthKind, SixthLine> sixthLinesOf(AppState app) {
  final Map<SixthKind, SixthLine> out = {};
  final int tomorrow = app.randomTomorrow;
  if (tomorrow > 0) {
    out[SixthKind.tomorrow] = SixthLine(SixthKind.tomorrow, n: tomorrow);
  }
  final int today = app.randomToday;
  if (today > 0) out[SixthKind.today] = SixthLine(SixthKind.today, n: today);
  final String day = dateKey(app.today);
  int? sure;
  for (final Judgement j in app.judgements) {
    final int? c = j.confidence;
    if (j.on != day || j.correct || c == null || c < kSureFrom) continue;
    if (sure == null || c > sure) sure = c;
  }
  if (sure != null) out[SixthKind.sure] = SixthLine(SixthKind.sure, n: sure);
  final int misses = [
    for (final r in app.reviewsWaitingWithAnswers)
      if (r.last.stage == 0) r,
  ].length;
  if (misses > 0) {
    out[SixthKind.misses] = SixthLine(SixthKind.misses, n: misses);
  }
  final SixthLine? level = levelAboveOf(app);
  if (level != null) out[SixthKind.level] = level;
  return out;
}

/// The subject [app]'s answers measure a level above the one the free plan
/// deals it at, among the reader's subjects — the one with the most
/// answers, then the most right — and how its latest answers went; null
/// when there is none. The level is measured as Astute+ measures it
/// (AppState.measuredLevels): of a subject's latest [AppState.kLevelSample]
/// answers, once there are [AppState.kLevelFloor], three in four right is
/// solid, two in five or fewer is starting out, and between is some.
SixthLine? levelAboveOf(AppState app) {
  final Map<String, int> free = app.profile.levelsUnder(app.topicLevels);
  final Map<String, List<bool>> recent = {};
  for (final Judgement j in app.judgements.reversed) {
    final String? id = j.pillId;
    final String? topic = id == null ? null : PillBank.byId(id)?.topic;
    final String? key = topic == null ? null : topicKeyForName(topic);
    if (key == null) continue;
    final List<bool> list = recent.putIfAbsent(key, () => []);
    if (list.length < AppState.kLevelSample) list.add(j.correct);
  }
  SixthLine? best;
  for (final MapEntry<String, List<bool>> e in recent.entries) {
    final List<bool> run = e.value;
    if (run.length < AppState.kLevelFloor) continue;
    if (!app.pickedTopics.contains(e.key)) continue;
    final int right = run.where((c) => c).length;
    final double share = right / run.length;
    final int measured = share >= 0.75
        ? 2
        : share <= 0.4
        ? 0
        : 1;
    if (measured <= (free[e.key] ?? 0)) continue;
    final SixthLine line = SixthLine(
      SixthKind.level,
      n: right,
      of: run.length,
      subject: e.key,
    );
    if (best == null ||
        line.of > best.of ||
        (line.of == best.of && line.n > best.n)) {
      best = line;
    }
  }
  return best;
}

/// What the card says today: what it said earlier today, while that is
/// still true; otherwise the first true thing after what it said the last
/// day it spoke, in the turn in force ([kSixthSays]). Null only on an evening
/// with nothing true to say, which a day on the free plan never is.
SixthLine? sixthLineOf(AppState app) {
  final Map<SixthKind, SixthLine> lines = sixthLinesOf(app);
  if (lines.isEmpty) return null;
  final List<String> said = (app.sixthSaid ?? '').split('|');
  final SixthKind? last = said.length == 2
      ? SixthKind.values.asNameMap()[said[1]]
      : null;
  if (last != null && said[0] == dateKey(app.today)) {
    final SixthLine? kept = lines[last];
    if (kept != null) return kept;
  }
  final List<SixthKind> turn = [
    for (final String kind in kSixthSays.value) SixthKind.values.byName(kind),
  ];
  final int from = last == null ? -1 : turn.indexOf(last);
  for (int step = 1; step <= turn.length; step++) {
    final SixthKind kind = turn[(from + step) % turn.length];
    if (kind == last && said[0] != dateKey(app.today)) continue;
    final SixthLine? line = lines[kind];
    if (line != null) return line;
  }
  // Of the turn only the last day's is true: that again, before one the
  // server left out.
  return (turn.contains(last) ? lines[last] : null) ?? lines.values.first;
}
