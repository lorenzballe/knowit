/// The day's challenges: Today's five at the top of Explore for every
/// subject, five questions each from another subject, and Today's three at
/// the top of each subject's page, three of that subject. The same cards
/// for everyone that day (daily_deal.dart), played one after another: a
/// pick tapped and locked in, a share set on the track. A hundred points a
/// card — a right pick, or a guess on the answer itself, three fewer for
/// every point off.
///
/// Then the result, and what everybody else did: the server counts every
/// play of the same cards that day (lib/sync/daily_crowd.dart), so the
/// score is set among today's players, and each card says how many of them
/// got it right, or where their guesses fell. Where the server has not
/// counted enough players yet, the result says so plainly, and falls back
/// on what it already publishes: how often readers get each card right,
/// over every answer it has counted (functions/src/scorecard.ts, crowdOf).
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../analytics.dart';
import '../../../data/explore_mix.dart' show subjectKeyOf;
import '../../../data/pill_bank.dart';
import '../../../data/pills_repository.dart' show dateKey;
import '../../../courses/course_catalog.dart' show CourseCatalog;
import '../../../courses/courses.dart' show Course;
import '../../../courses/courses_screen.dart' show openCourse, openCourses;
import '../../../data/books.dart' show CardBook, booksOf;
import '../../../data/topics.dart' show kTopics, topicKeyForName;
import '../../../data/video_cards.dart';
import '../../../screens/mix_screen.dart' show kMixSubjects;
import '../core/books_block.dart' show openBookPage;
import '../core/shelves.dart' show ExploreShelves;
import '../../../l10n/l10n.dart';
import '../../../models/pill.dart';
import '../../../remote/knobs.dart';
import '../../../sync/crowd.dart';
import '../../../sync/daily_crowd.dart';
import '../../../sync/served.dart';
import '../../../theme.dart';
import '../../../utils/share_link.dart';
import '../../../widgets/balanced_text.dart';
import '../../../widgets/crowd_panel.dart';
import '../../../widgets/explore/card_tiles.dart' show PageOf;
import '../../../widgets/fit_text.dart' as whole;
import '../../../widgets/sheet_actions.dart';
import '../../../widgets/subject_icon.dart';
import '../../explore_block.dart';
import 'answers.dart';
import 'bet_host.dart';
import 'bets_day.dart';
import 'block.dart';
import 'daily_deal.dart';
import 'day_others.dart';
import 'daily_slot.dart';
import 'deal.dart';
import 'five_challenge.dart';
import 'parts.dart';
import '../../../l10n/dates.dart';

part 'challenge_play.dart';
part 'slot_cover.dart';

/// What a guess is worth: a hundred for the answer itself, three fewer for
/// every point off, nothing past thirty-three; in tens, so a day's score
/// reads at a glance and falls into the crowd's tens.
int threePoints(double guess, double answer) {
  final double raw = (100 - 3 * (guess - answer).abs()).clamp(0, 100);
  return ((raw / 10).round() * 10).clamp(0, 100);
}

/// What an answer on [pill] is worth: a right pick a hundred, a wrong one
/// nothing; a share by how close it came ([threePoints]).
int dailyPoints(Pill pill, String response) {
  if (pill.challenge is PickOne) {
    return pill.challenge.accepts(response) ? 100 : 0;
  }
  final BetAnswer? a = answerOf(pill);
  final double? guess = double.tryParse(response);
  if (a == null || guess == null) return 0;
  return threePoints(guess, a.value);
}

/// The fewest players the crowd is spoken of from: below them, a share of
/// "today's players" would be a share of a handful. The build's own; the
/// server moves it (`crowd.dailyMin`, [CrowdKnobs.dailyMin]).
const int kThreeCrowdFloor = 5;

/// The fewest players in force.
int get threeCrowdFloor => CardCrowd.instance.least(CrowdScope.today);

/// The kind of bet a card of the day's games is kept under in the day's
/// bets (BetsDay): the card's answer, given in the game.
const String kDailyBet = 'daily';

/// The days the day's games were played, kept on the phone: each game's
/// score, and whether it was counted on the server — for the days in a
/// row, yesterday's score under today's, and so a play is sent once.
///
/// A game is kept as `day|game` (`2026-11-25|five`, `2026-11-25|three-art`);
/// a day alone is the Today's three Explore opened on before the five,
/// kept for the days in a row.
class ThreeDays extends ChangeNotifier {
  ThreeDays._();

  static ThreeDays instance = ThreeDays._();

  /// A fresh record, for a test.
  @visibleForTesting
  static void resetForTest() => instance = ThreeDays._();

  static const String _kKey = 'knowit.three';

  /// How many scores are kept: months of every game, and the days in a row
  /// worth saying.
  static const int _kept = 400;

  final Map<String, int> _scores = {};
  final Set<String> _counted = {};
  bool _loaded = false;
  Future<void>? _loading;

  bool get loaded => _loaded;

  /// Reads what was kept, once.
  Future<void> load() => _loading ??= () async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_kKey);
    if (raw != null) {
      try {
        final Object? data = jsonDecode(raw);
        if (data is Map) {
          final Object? s = data['s'];
          if (s is Map) {
            for (final MapEntry<Object?, Object?> e in s.entries) {
              if (e.key is String && e.value is num) {
                _scores.putIfAbsent(
                  e.key as String,
                  () => (e.value as num).round(),
                );
              }
            }
          }
          final Object? c = data['c'];
          if (c is List) _counted.addAll(c.whereType<String>());
        }
      } catch (_) {}
    }
    _loaded = true;
    notifyListeners();
  }();

  Future<void> _save() async {
    final List<String> keys = _scores.keys.toList()..sort();
    while (keys.length > _kept) {
      _scores.remove(keys.removeAt(0));
    }
    _counted.removeWhere((k) => !_scores.containsKey(k));
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kKey,
      jsonEncode({'s': _scores, 'c': _counted.toList()}),
    );
  }

  static String _keyOf(DailyGame game) => '${game.day}|${game.id}';

  /// [game]'s score, or null when it was not played.
  int? scoreOf(DailyGame game) => _scores[_keyOf(game)];

  /// Keeps [game]'s score.
  void put(DailyGame game, int score) {
    _scores[_keyOf(game)] = score;
    notifyListeners();
    unawaited(_save());
  }

  /// Whether [game]'s play is in the server's counts.
  bool counted(DailyGame game) => _counted.contains(_keyOf(game));

  /// Notes that [game]'s play is in the server's counts.
  void markCounted(DailyGame game) {
    _counted.add(_keyOf(game));
    notifyListeners();
    unawaited(_save());
  }

  /// Whether the game on Explore for every subject was played on [day]:
  /// the five, or the three it was before.
  bool _played(String day) =>
      _scores.containsKey('$day|five') || _scores.containsKey(day);

  /// The days in a row up to [today] that Today's five was played, today
  /// counted once it is played, and a run that ended yesterday still
  /// standing until today is over.
  int streak(DateTime today) {
    DateTime d = DateTime(today.year, today.month, today.day);
    if (!_played(dateKey(d))) d = DateTime(d.year, d.month, d.day - 1);
    int n = 0;
    while (_played(dateKey(d))) {
      n++;
      d = DateTime(d.year, d.month, d.day - 1);
    }
    return n;
  }

  /// This week, Monday to Sunday: whether each day's five was played.
  List<bool> week(DateTime today) {
    final DateTime monday = DateTime(
      today.year,
      today.month,
      today.day - (today.weekday - 1),
    );
    return [
      for (int i = 0; i < 7; i++)
        _played(dateKey(DateTime(monday.year, monday.month, monday.day + i))),
    ];
  }
}

/// The colours the result is drawn in: a card of paper on the night page,
/// of ink on the day one, so it stands apart from every subject's.
BetInk threeInk(BuildContext context) {
  final p = context.p;
  return BetInk(
    ground: p.inverse,
    ink: p.onInverse,
    fill: p.onInverse.withValues(alpha: 0.07),
    hair: p.onInverse.withValues(alpha: 0.16),
    sub: p.onInverse.withValues(alpha: 0.62),
    onInk: p.inverse,
    mark: p.onInverse,
  );
}

/// The block: Today's five on Explore for every subject, and each
/// subject's Today's three at the top of its page.
class ThreeBlock extends BetBlock {
  const ThreeBlock();

  @override
  String get name => 'three';

  /// On a subject's page too: its own three, at the top.
  @override
  bool get onSubjectPages => true;

  @override
  List<String> get sizes => const ['l'];

  @override
  String get defaultSize => 'l';

  @override
  int get defaultLimit => 3;

  /// Of the cards with a number for an answer, the ones a game of the day
  /// can ask: a pick of two or three, or a share set on the track. Cards
  /// whose answers are words are asked too ([dailyKindOf]).
  @override
  bool fits(BetAnswer a) => dailyKindOf(a.pill) != null;

  @override
  String title(AppLocalizations l, BetSection shelf) => l.threeTitle;

  @override
  String line(AppLocalizations l, BetSection shelf) => l.threeSame;

  /// The subject of the page [host] is showing, as a key; '' on Explore
  /// for every subject; null on a page this build has no subject for.
  String? _pageOf(ExploreHost host) {
    final String? subject = host.subject;
    if (subject == null) return '';
    return topicKeyForName(subject);
  }

  /// The game on the page [host] is showing: the five on Explore for every
  /// subject, the subject's three on its page; null on a page this build
  /// has no subject for. As many cards as the day's slot holds.
  DailyGame? gameOf(ExploreHost host, [BetSection? shelf]) {
    final String day = BetsDay.instance.today;
    final String? page = _pageOf(host);
    if (page == null) return null;
    final int? size = shelf == null ? null : dayOf(host, shelf)?.cards.length;
    return page.isEmpty
        ? DailyGame.five(day, size: size)
        : DailyGame.three(day, page, size: size);
  }

  /// The cards a section names, when it names enough of them for [game]:
  /// on Explore for every subject one a subject, on a subject's page only
  /// its own, in the order named. The server counts no other game.
  List<Pill>? _named(ExploreHost host, BetSection shelf, DailyGame game) {
    if (shelf.section.source == null) return null;
    final Set<String> subjects = {};
    final List<Pill> out = [];
    for (final Pill p in host.cardsFor(shelf.section, limit: kBetPool)) {
      if (out.length == game.size) break;
      if (dailyKindOf(p) == null) continue;
      if (game.kind == DailyGameKind.five && !subjects.add(p.topic)) continue;
      if (game.kind == DailyGameKind.three && subjectKeyOf(p) != game.subject) {
        continue;
      }
      out.add(p);
    }
    return out.length == game.size ? out : null;
  }

  /// The day's deal for [game] when nothing names its cards: the five from
  /// the date alone, the same for everyone; a subject's three picked for
  /// the reader from the subject's own (DailyDeal.personal).
  List<Pill> _dealt(ExploreHost host, DailyGame game) {
    final DateTime now = BetsDay.instance.now;
    if (game.subject == null) return DailyDeal.five(now);
    final app = host.app;
    return DailyDeal.personal(
      now,
      game.subject!,
      DailyReader(
        seen: app.seenIds,
        answered: {
          for (final MapEntry<String, Answer> a in app.answers.entries)
            a.key: a.value.response,
        },
        aims: app.aims,
      ),
    );
  }

  /// The day's slot on the page [host] is showing: what the remote
  /// document picks for the page and the day (daily_slot.dart), the cards
  /// a section names, or the build's own deal; the cards kept for the day,
  /// so a bank that arrives at noon never changes a game half played, and
  /// every other shelf of bets leaves them alone. Null on a page with no
  /// subject this build knows, or with no cards.
  ({List<Pill> cards, SlotPick? pick, bool personal, SlotFormat format})? dayOf(
    ExploreHost host,
    BetSection shelf, {
    bool keep = false,
  }) {
    final String? page = _pageOf(host);
    if (page == null) return null;
    final String? subject = page.isEmpty ? null : page;
    final BetsDay day = BetsDay.instance;
    final DailySlot slot = DailySlot.of(shelf.section);
    SlotPick? pick = slot.pickFor(subject, day.now);
    if (pick != null && !pick.known) pick = null;
    final DailyGame standard = subject == null
        ? DailyGame.five(day.today)
        : DailyGame.three(day.today, subject);
    if (pick == null) return _fallback(host, shelf, standard, keep: keep);
    final String key = shelf.dealKey(host, 'daily~${pick.signature}');
    final List<String>? kept = day.deal(key);
    List<Pill>? cards;
    if (kept != null) {
      cards = [
        for (final String id in kept)
          if (slotCard(id, host.language) case final Pill p) p,
      ];
    }
    if (cards == null || cards.isEmpty) {
      cards = slotCards(
        pick,
        subject: subject,
        date: day.now,
        language: host.language,
        defaultCount: standard.size,
      );
      // A pick that comes to no card here: the build's own day.
      if (cards.isEmpty) return _fallback(host, shelf, standard, keep: keep);
      if (keep) day.keepDeal(key, [for (final Pill p in cards) p.id]);
    }
    return (
      cards: cards,
      pick: pick,
      personal: false,
      format: pick.format ?? SlotFormat.quiz,
    );
  }

  /// The build's own day: the cards the section names, else the deal.
  ({List<Pill> cards, SlotPick? pick, bool personal, SlotFormat format})?
  _fallback(
    ExploreHost host,
    BetSection shelf,
    DailyGame game, {
    required bool keep,
  }) {
    final BetsDay day = BetsDay.instance;
    final String key = shelf.dealKey(host, 'daily');
    final List<Pill>? named = _named(host, shelf, game);
    final bool personal = named == null && game.subject != null;
    final List<String>? kept = day.deal(key);
    List<Pill> cards;
    if (kept != null) {
      cards = [
        for (final String id in kept)
          if (PillBank.byId(id) case final Pill p) p,
      ];
    } else {
      cards = named ?? _dealt(host, game);
      if (keep && cards.isNotEmpty) {
        day.keepDeal(key, [for (final Pill p in cards) p.id]);
      }
    }
    // The five is five or nothing; a subject with fewer than three plays
    // what it has.
    if (cards.isEmpty) return null;
    if (game.subject == null && cards.length < game.size) return null;
    return (
      cards: cards,
      pick: null,
      personal: personal,
      format: SlotFormat.quiz,
    );
  }

  /// [game]'s cards, kept for the day (see [dayOf]).
  List<Pill> cardsOf(ExploreHost host, BetSection shelf, DailyGame game) =>
      dayOf(host, shelf, keep: true)?.cards ?? const [];

  @override
  bool canShow(ExploreHost host, BetSection shelf) =>
      dayOf(host, shelf) != null;

  /// Never asked: [shelfOf] draws the game, which plays cards that have no
  /// number for an answer as well.
  @override
  Widget body(
    BuildContext context,
    ExploreHost host,
    BetSection shelf,
    List<BetAnswer> cards,
  ) => const SizedBox.shrink();

  /// No shelf's head: the card says what it is itself. A quiz is the day's
  /// game; any other format a cover that opens its cards (slot_cover.dart).
  @override
  Widget? shelfOf(BuildContext context, ExploreHost host, BetSection shelf) {
    final today = dayOf(host, shelf, keep: true);
    if (today == null) return null;
    final String? page = _pageOf(host);
    if (page == null) return null;
    final List<Pill> cards = today.cards;
    final DailyGame game = page.isEmpty
        ? DailyGame.five(BetsDay.instance.today, size: cards.length)
        : DailyGame.three(BetsDay.instance.today, page, size: cards.length);
    unawaited(ThreeDays.instance.load());
    ExploreShelves.of(host).lay(shelf.section, cards);
    return SlotScope(
      slot: DailySlot.of(shelf.section),
      pick: today.pick,
      personal: today.personal,
      child: Padding(
        key: ValueKey('bets-${shelf.section.id}'),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
        child: today.format == SlotFormat.quiz
            ? ListenableBuilder(
                listenable: Listenable.merge([
                  BetsDay.instance,
                  ThreeDays.instance,
                  host.app,
                ]),
                builder: (context, _) => DailyCard(
                  host: host,
                  shelf: shelf,
                  game: game,
                  cards: cards,
                ),
              )
            : SlotCover(
                host: host,
                section: shelf.section,
                cards: cards,
                format: today.format,
              ),
      ),
    );
  }
}

/// The game, as far as the reader has come: the card in front of them, what
/// it came to, or the result.
class DailyCard extends StatelessWidget {
  const DailyCard({
    super.key,
    required this.host,
    required this.shelf,
    required this.game,
    required this.cards,
  });

  final ExploreHost host;
  final BetSection shelf;
  final DailyGame game;
  final List<Pill> cards;

  /// How many of the cards the reader has seen through, the answer told
  /// and moved on from.
  String get _atKey => 'daily:${game.id}:at';

  @override
  Widget build(BuildContext context) {
    final BetsDay day = BetsDay.instance;
    final int n = cards.length;
    final int at = (day.draft(_atKey) as num?)?.toInt().clamp(0, n) ?? 0;
    final List<Bet?> bets = [
      for (final Pill c in cards) day.betOn(kDailyBet, c.id),
    ];
    final bool done = at >= n && bets.every((b) => b != null);
    final int step = at.clamp(0, n - 1);
    // Today's challenge is played on a page of its own, one tap from here:
    // here, until it is done, the invitation (challenge_play.dart).
    // Today's challenge is played in its own card, at the top of Explore,
    // from the invitation to the result (challenge_play.dart).
    if (game.kind == DailyGameKind.five) {
      return FiveInline(host: host, shelf: shelf, game: game, cards: cards);
    }
    // One question gives way to the next as a calm cross-fade, held to the
    // top, while the card's height eases to the new one: no sideways slide,
    // no two cards of different heights jumping over each other.
    return AnimatedSize(
      duration: betMotion(context, 420),
      curve: Curves.easeInOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: betMotion(context, 340),
        switchInCurve: const Interval(0.35, 1, curve: Curves.easeOutCubic),
        switchOutCurve: const Interval(0.5, 1, curve: Curves.easeInCubic),
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topCenter,
          children: [...previous, ?current],
        ),
        transitionBuilder: (child, a) => FadeTransition(
          opacity: a,
          child: ScaleTransition(
            scale: Tween(begin: 0.985, end: 1.0).animate(a),
            alignment: Alignment.topCenter,
            child: child,
          ),
        ),
        child: done
            ? DailyResult(
                key: const ValueKey('three-result'),
                host: host,
                shelf: shelf,
                game: game,
                cards: cards,
                bets: [for (final Bet? b in bets) b!],
              )
            : _DailyStep(
                key: ValueKey('three-step-$step'),
                host: host,
                shelf: shelf,
                game: game,
                cards: cards,
                at: step,
                bet: bets[step],
                ink: BetInk.of(context, cards[step], BetTone.subject),
                onNext: () => day.keepDraft(_atKey, step + 1),
              ),
      ),
    );
  }
}

/// One of the cards: the answer given and locked in, or what it came to.
class _DailyStep extends StatelessWidget {
  const _DailyStep({
    super.key,
    required this.host,
    required this.shelf,
    required this.game,
    required this.cards,
    required this.at,
    required this.bet,
    required this.ink,
    required this.onNext,
    this.bare = false,
  });

  final ExploreHost host;
  final BetSection shelf;
  final DailyGame game;
  final List<Pill> cards;
  final int at;
  final Bet? bet;
  final BetInk ink;
  final VoidCallback onNext;

  /// On the challenge's own page (challenge_play.dart): no card round it,
  /// no head (the page's bar says where the reader is), and the question
  /// and the answers larger.
  final bool bare;

  bool get _last => at == cards.length - 1;

  @override
  Widget build(BuildContext context) => DayOthers(
    game: game,
    cards: cards,
    pill: cards[at],
    on: kThreeOthers.on(host.app.remoteHere),
    answered: bet != null,
    onNext: onNext,
    builder: _build,
  );

  Widget _build(BuildContext context, OthersSaid others) {
    final l = context.l10n;
    final bool withOthers = kThreeOthers.on(host.app.remoteHere);
    final Pill pill = cards[at];
    final DailyKind kind = dailyKindOf(pill) ?? DailyKind.pick;
    final BetsDay day = BetsDay.instance;
    final BetNumbers n = BetNumbers(
      Localizations.localeOf(context).languageCode,
    );
    final String key = BetsDay.draftKey(kDailyBet, pill.id);
    final Map draft = day.draft(key) is Map ? day.draft(key) as Map : const {};
    final bool laid = bet != null;
    final BetAnswer? share = kind == DailyKind.share ? answerOf(pill) : null;
    final double guess = laid
        ? double.tryParse(bet!.said) ?? 50
        : (draft['g'] as num?)?.toDouble() ?? 50;
    final int? chosen = laid
        ? int.tryParse(bet!.said)
        : (draft['o'] as num?)?.toInt();

    Future<void> lockIn([int? picked]) async {
      final String response = share != null
          ? plainResponse(guess)
          : '${picked ?? chosen}';
      BetFeel.lay();
      final int points = dailyPoints(pill, response);
      // A card already answered elsewhere is played all the same, as the
      // same cards are everyone's; only its first answer is the card's.
      final bool fresh = host.app.answerFor(pill.id) == null;
      await layBet(
        host,
        shelf.section,
        Bet(
          kind: kDailyBet,
          section: shelf.id,
          pill: pill.id,
          said: response,
          right: pill.challenge.accepts(response),
          facts: {
            'pts': points,
            'step': at + 1,
            'of': cards.length,
            'game': game.id,
            if (share != null) 'off': (guess - share.value).abs(),
          },
          at: DateTime.now().millisecondsSinceEpoch,
        ),
        pill: fresh ? pill : null,
        response: fresh ? response : null,
      );
      if (bare && points >= 80) BetFeel.won();
      if (_last) finishDaily(game, cards);
    }

    // On the challenge's own page every tile is one height, whatever its
    // words: the page never moves from one question to the next.
    final double scale = MediaQuery.textScalerOf(context)
        .scale(1)
        .clamp(1.0, 1.3);
    final double? tile = bare ? BetButton.kTile.value * scale : null;
    final Widget game0 = share != null
        ? _ShareGame(
            pill: pill,
            answer: share,
            guess: guess,
            laid: laid,
            ink: ink,
            numbers: n,
            others: withOthers ? others : null,
            onChanged: (v) => day.keepDraft(key, {'g': v}),
          )
        : _PickGame(
            pill: pill,
            chosen: chosen,
            laid: laid,
            ink: ink,
            big: bare,
            tile: tile,
            others: withOthers ? others : null,
            onPick: (i) {
              // Where the server asks for no "Lock in", the tap is the
              // answer.
              if (!kThreeConfirm.on(host.app.remoteHere)) {
                unawaited(lockIn(i));
                return;
              }
              BetFeel.tick();
              day.keepDraft(key, {'o': i});
            },
          );
    // What the others said, under the verdict; its room is kept from the
    // start, so nothing moves when it comes.
    final Widget? crowd = !withOthers
        ? null
        : SizedBox(
            height: OthersLine.height * scale,
            child: laid
                ? OthersLine(
                    pill: pill,
                    others: others,
                    right: bet!.right,
                    ink: ink,
                    answer: share?.value,
                    guess: share == null ? null : guess,
                  )
                : null,
          );

    List<Widget> laidFoot(Bet bet) {
      // The card's words quoted inside the app's own, never run on into
      // them.
      final String said = switch (pill.challenge) {
        PickOne(:final correctOption) =>
          bet.right
              ? l.dailyPickRight(l.quoted(correctOption))
              : l.dailyPickWrong(l.quoted(correctOption)),
        _ =>
          '${l.betsItIs(n.percent(share?.value ?? 0))} '
              '${l.threeYouSaid(n.percent(guess))}',
      };
      return [
        Semantics(
          liveRegion: true,
          child: Text(
            said,
            key: ValueKey('three-said-${pill.id}'),
            style: AppText.display(
              size: 17,
              weight: FontWeight.w600,
              height: 1.25,
              spacing: -0.3,
              color: ink.ink,
            ),
          ),
        ),
        if (crowd != null && !bare) ...[const SizedBox(height: 4), crowd],
        SizedBox(height: bare ? 10 : 6),
        if (bare)
          Align(
            alignment: Alignment.centerLeft,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: betMotion(context, 420),
              curve: Curves.easeOutBack,
              builder: (context, v, child) => Transform.scale(
                scale: 0.7 + 0.3 * v,
                alignment: Alignment.centerLeft,
                child: child,
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: ink.ink,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  l.threePoints(dailyPoints(pill, bet.said)),
                  key: ValueKey('three-points-${pill.id}'),
                  style: AppText.body(
                    size: 14,
                    weight: FontWeight.w800,
                    color: ink.onInk,
                  ),
                ),
              ),
            ),
          )
        else
          Text(
            l.threePoints(dailyPoints(pill, bet.said)),
            key: ValueKey('three-points-${pill.id}'),
            style: AppText.body(
              size: 14,
              weight: FontWeight.w800,
              color: ink.ink,
            ),
          ),
        // Why, at a size that is read, not a small print; only where the
        // document asks for it (`three.explain`): the why is the end's.
        if (BetButton.kExplain.value == 1)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              firstLines(pill.answer, max: null),
              key: ValueKey('three-explained-${pill.id}'),
              style: AppText.body(
                size: 14.5,
                weight: FontWeight.w500,
                height: 1.42,
                color: ink.ink.withValues(alpha: 0.8),
              ),
            ),
          ),
        const SizedBox(height: 18),
        BetButton(
          key: const ValueKey('three-next'),
          label: _last ? l.threeSeeScore : l.threeNext,
          ink: ink,
          height: 50,
          expand: true,
          onTap: onNext,
        ),
      ];
    }

    List<Widget> openFoot() {
      final bool ready = share != null || chosen != null;
      return [
        BetButton(
          key: ValueKey('three-lock-${pill.id}'),
          label: ready ? l.betsLockIn : l.betsPickFirst,
          ink: ink,
          height: 48,
          expand: true,
          quiet: !ready,
          onTap: ready ? lockIn : null,
        ),
        if (!bare) const SizedBox(height: 8),
        if (!bare)
          Center(
            child: Text(
              dailyLine(context, game, cards.length),
              key: const ValueKey('three-line'),
              textAlign: TextAlign.center,
              style: AppText.body(size: 12, color: ink.sub),
            ),
          ),
      ];
    }

    final List<Widget> foot = laid ? laidFoot(bet!) : openFoot();

    if (bare) {
      return _bareStep(
        context,
        pill: pill,
        game: game0,
        scale: scale,
        laid: laid,
        lockIn: lockIn,
        crowd: crowd,
        ready: share != null || chosen != null,
      );
    }

    // The card on a subject's page: as tall as what it holds, or, where
    // the day's slot asks for more room (tall, hero), at least that tall,
    // the question set larger and balanced in the room over the answers,
    // which stay at the foot with the button. Never a band of nothing
    // under the last line: what an answer comes to grows the card, gently.
    final SlotScope? scope = SlotScope.maybeOf(context);
    final SlotHeight height = scope?.height ?? SlotHeight.standard;
    final double least = math.max(0, slotLeast(context, height) - 36);
    final bool roomy = least > 0;
    final (double qMax, int qLines) = switch (height) {
      SlotHeight.compact => (20.0, 4),
      SlotHeight.standard => (26.0, 5),
      SlotHeight.tall || SlotHeight.hero => (34.0, 7),
    };
    final String? subtitle = scope?.text('subtitle', host.language);
    final Widget top = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DailyHead(game: game, at: at, of: cards.length, ink: ink),
        if (subtitle != null) ...[
          const SizedBox(height: 10),
          Text(
            subtitle,
            key: const ValueKey('three-subtitle'),
            style: AppText.body(
              size: 14,
              weight: FontWeight.w600,
              height: 1.35,
              color: ink.sub,
            ),
          ),
        ],
        SizedBox(height: height == SlotHeight.compact ? 10 : 14),
        // The card's subject, as its own head says it.
        Row(
          children: [
            CardMark(pill: pill, size: 14, ink: ink.mark),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                PageOf.headOf(context, pill).toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.label(
                  size: 12,
                  spacing: 1.3,
                  color: ink.ink.withValues(alpha: 0.72),
                ),
              ),
            ),
          ],
        ),
      ],
    );
    final Widget question = Padding(
      padding: EdgeInsets.only(top: height == SlotHeight.compact ? 8 : 10),
      child: LayoutBuilder(
        builder: (context, box) => Text(
          pill.question,
          key: ValueKey('three-question-${pill.id}'),
          style: questionStyle(
            questionSizeFor(
              context,
              pill.question,
              box.maxWidth,
              max: qMax,
              min: 17,
              lines: qLines,
            ),
            ink.ink,
          ),
        ),
      ),
    );
    final Widget bottom = Padding(
      padding: EdgeInsets.only(top: height == SlotHeight.compact ? 14 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          game0,
          const SizedBox(height: 14),
          BetFoot(
            state: laid ? 'laid' : 'open',
            shown: Column(
              key: ValueKey('three-foot-${pill.id}'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: foot,
            ),
          ),
        ],
      ),
    );
    return AnimatedSize(
      duration: betMotion(context, 260),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: Container(
        key: ValueKey('three-card-${pill.id}'),
        decoration: BoxDecoration(
          color: ink.ground,
          borderRadius: BorderRadius.circular(26),
          border: ink.edge,
        ),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        child: SlotSpread(
          least: least,
          balance: roomy,
          children: [top, question, bottom],
        ),
      ),
    );
  }

  /// The step on the challenge's own page, laid out the same for every
  /// question: the subject, the question in a box of one height (set
  /// smaller when long), the answers in tiles of one height, what it came
  /// to in the room under them, and the one button pinned at the foot.
  int _runningScore() => cards.fold(
    0,
    (t, c) =>
        t +
        ((BetsDay.instance.betOn(kDailyBet, c.id)?.facts['pts'] as num?)
                ?.toInt() ??
            0),
  );

  Widget _bareStep(
    BuildContext context, {
    required Pill pill,
    required Widget game,
    required double scale,
    required bool laid,
    required Future<void> Function() lockIn,
    required bool ready,
    Widget? crowd,
  }) {
    final l = context.l10n;
    final BetNumbers n = BetNumbers(
      Localizations.localeOf(context).languageCode,
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: LayoutBuilder(
        builder: (context, box) {
          final double question = (box.maxHeight * 0.21).clamp(
            96.0,
            180.0 * scale,
          );
          // The least the page needs: below it, the page scrolls rather
          // than squeeze.
          final double least =
              72 +
              68 +
              (3 * BetButton.kTile.value +
                      104 +
                      (crowd == null ? 0 : OthersLine.height + 2)) *
                  scale;
          final double height = math.max(box.maxHeight, least);
          Widget? came;
          // The why waits for the end, where "See the why" tells each card in
          // full: under an answer it was cut short by the card's room
          // (owner, 20 December 2026).
          final bool explains = BetButton.kExplain.value == 1;
          Widget? verdict;
          if (laid) {
            final int points = dailyPoints(pill, bet!.said);
            // The right answer is lit and ticked right under it: said again
            // here it took three lines from the question and the answers
            // (owner, 24 December 2026). A screen reader still hears it.
            final String whole = switch (pill.challenge) {
              PickOne(:final correctOption) =>
                bet!.right
                    ? l.dailyPickRight(l.quoted(correctOption))
                    : l.dailyPickWrong(l.quoted(correctOption)),
              _ =>
                '${l.betsItIs(n.percent(answerOf(pill)?.value ?? 0))} '
                    '${l.threeYouSaid(n.percent(double.tryParse(bet!.said) ?? 0))}',
            };
            final String said = pill.challenge is PickOne && !explains
                ? (bet!.right ? l.verdictRight : l.verdictWrong)
                : whole;
            verdict = Row(
              crossAxisAlignment: explains
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      said,
                      key: ValueKey('three-said-${pill.id}'),
                      semanticsLabel: whole,
                      maxLines: explains ? 2 : 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.display(
                        size: explains
                            ? 15.5
                            : (pill.challenge is PickOne ? 20 : 17.5),
                        weight: FontWeight.w600,
                        height: 1.25,
                        spacing: -0.3,
                        color: ink.ink,
                      ),
                    ),
                  ),
                ),
                // Points are shown when there are some: none is not a prize.
                if (points > 0) const SizedBox(width: 10),
                if (points > 0)
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: betMotion(context, 420),
                    curve: Curves.easeOutBack,
                    builder: (context, v, child) =>
                        Transform.scale(scale: 0.7 + 0.3 * v, child: child),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: ink.ink,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        l.threePoints(points),
                        key: ValueKey('three-points-${pill.id}'),
                        style: AppText.body(
                          size: 14,
                          weight: FontWeight.w800,
                          color: ink.onInk,
                        ),
                      ),
                    ),
                  ),
              ],
            );
            if (explains) {
              came = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  verdict,
                  const SizedBox(height: 8),
                  Expanded(
                    child: FitText(
                      firstLines(pill.answer, max: null),
                      // As large as the room under the verdict holds.
                      max: 19,
                      min: 14,
                      floor: 14,
                      lines: 14,
                      style: (size) => AppText.body(
                        size: size,
                        weight: FontWeight.w500,
                        height: 1.38,
                        color: ink.ink.withValues(alpha: 0.78),
                      ),
                    ),
                  ),
                ],
              );
            }
          }
          final bool tight = laid && explains;
          Widget words(double max) => Align(
            alignment: Alignment.topLeft,
            heightFactor: tight ? 1 : null,
            child: FitText(
              pill.question,
              textKey: ValueKey('three-question-${pill.id}'),
              max: max,
              min: tight ? 15 : 16,
              lines: 9,
              style: (size) => questionStyle(size, ink.ink),
            ),
          );
          final Widget page = SizedBox(
            height: height,
            child: Column(
              key: ValueKey('three-card-${pill.id}'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // The card's subject, as its own head says it.
                SizedBox(
                  height: 22 * scale,
                  child: Row(
                    children: [
                      CardMark(pill: pill, size: 18, ink: ink.mark),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          PageOf.headOf(context, pill).toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.label(
                            size: 12,
                            spacing: 1.3,
                            color: ink.ink.withValues(alpha: 0.72),
                          ),
                        ),
                      ),
                      // Where the reader is, and the score so far: the
                      // card's own head, no bar over it.
                      Text(
                        l.threeStep(at + 1, cards.length),
                        key: const ValueKey('five-step-of'),
                        style: AppText.label(
                          size: 12,
                          spacing: 1.1,
                          color: ink.ink,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: ink.ink.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${_runningScore()}',
                          key: const ValueKey('five-running'),
                          style: AppText.body(
                            size: 13,
                            weight: FontWeight.w800,
                            color: ink.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                // Before it is answered, the question takes all the room
                // the answers leave it, set as large as that room holds;
                // once answered, a box of one height, the rest for what
                // it came to.
                // Once answered, the question, read already, gives the
                // explanation under the verdict room to be set at a size
                // that is read, not a small print. With no explanation
                // there, nothing moves: the question and the answers stand
                // where they stood, and the verdict comes in between, in
                // the room that was empty (owner, 22 December 2026: all of
                // it went up and left the card bare under it).
                if (tight)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: (question * 0.72).clamp(64.0, question),
                    ),
                    child: words(22),
                  )
                else
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: words(BetButton.kQuestion.value.toDouble()),
                        ),
                        // The verdict's room is kept before there is one, so
                        // the question never changes size when it comes.
                        const SizedBox(height: 10),
                        ConstrainedBox(
                          constraints: BoxConstraints(minHeight: 32 * scale),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            heightFactor: 1,
                            child: verdict,
                          ),
                        ),
                        if (crowd != null) ...[
                          SizedBox(height: 2 * scale),
                          crowd,
                        ],
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                game,
                const SizedBox(height: 12),
                if (tight)
                  Expanded(
                    child: came == null
                        ? const SizedBox.shrink()
                        // Never more than the room: what does not fit is
                        // clipped, the card never grows.
                        : LayoutBuilder(
                            builder: (context, room) => SingleChildScrollView(
                              physics: const NeverScrollableScrollPhysics(),
                              child: SizedBox(
                                height: math.max(room.maxHeight, 64),
                                child: came,
                              ),
                            ),
                          ),
                  ),
                SizedBox(height: tight ? 10 : 4),
                if (laid)
                  BetButton(
                    key: const ValueKey('three-next'),
                    label: _last ? l.threeSeeScore : l.threeNext,
                    ink: ink,
                    height: 50,
                    expand: true,
                    onTap: onNext,
                  )
                else
                  BetButton(
                    key: ValueKey('three-lock-${pill.id}'),
                    label: ready ? l.betsLockIn : l.betsPickFirst,
                    ink: ink,
                    height: 50,
                    expand: true,
                    quiet: !ready,
                    onTap: ready ? lockIn : null,
                  ),
              ],
            ),
          );
          return height > box.maxHeight
              ? SingleChildScrollView(child: page)
              : page;
        },
      ),
    );
  }
}

/// A share set on the track: the guess in large figures over it, and once
/// locked in, the answer marked on it.
class _ShareGame extends StatelessWidget {
  const _ShareGame({
    required this.pill,
    required this.answer,
    required this.guess,
    required this.laid,
    required this.ink,
    required this.numbers,
    required this.onChanged,
    this.others,
  });

  final Pill pill;
  final BetAnswer answer;
  final double guess;
  final bool laid;
  final BetInk ink;
  final BetNumbers numbers;
  final ValueChanged<double> onChanged;

  /// What the others guessed, along the track once the reader's own is
  /// locked in; null where they are not shown.
  final OthersSaid? others;

  @override
  Widget build(BuildContext context) {
    final List<int>? hill = laid && (others?.stats?.hasShares ?? false)
        ? others!.stats!.shares
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The reader's figure gives its place to everybody's guesses once it
        // is locked in: the line above says what it was.
        Stack(
          children: [
            AnimatedOpacity(
              duration: betMotion(context, 260),
              opacity: hill == null ? 1 : 0,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SizedBox(
                  width: double.infinity,
                  child: Text(
                    numbers.percent(guess),
                    style: AppText.display(
                      size: 40,
                      weight: FontWeight.w600,
                      height: 1,
                      spacing: -1,
                      color: ink.ink,
                    ),
                  ),
                ),
              ),
            ),
            if (hill != null)
              Positioned.fill(
                child: GuessHill(guesses: hill, answer: answer.value, ink: ink),
              ),
          ],
        ),
        BetTrack(
          key: ValueKey('three-track-${pill.id}'),
          ink: ink,
          value: guess,
          filled: true,
          label: context.l10n.betsYourGuess,
          say: numbers.percent,
          answer: laid ? (answer.value, answer.value) : null,
          onChanged: laid ? null : onChanged,
        ),
      ],
    );
  }
}

/// A pick: the card's options one under another, the one chosen lit; once
/// locked in, the right one lit and ticked, a wrong pick ringed, the rest
/// stepped back.
class _PickGame extends StatelessWidget {
  const _PickGame({
    required this.pill,
    required this.chosen,
    required this.laid,
    required this.ink,
    required this.onPick,
    this.big = false,
    this.tile,
    this.others,
  });

  final Pill pill;
  final int? chosen;
  final bool laid;
  final BetInk ink;
  final ValueChanged<int> onPick;

  /// Every option this tall, its words fitted inside: on the challenge's
  /// own page, so no question moves the page.
  final double? tile;

  /// On the challenge's own page: taller targets, each with its letter.
  final bool big;

  /// What the others picked, on each option once the reader's own is locked
  /// in; null where they are not shown.
  final OthersSaid? others;

  /// The share of the others who picked the option [i], once it may be said.
  double? _share(int i) => laid ? others?.stats?.pickShare(i) : null;

  /// Whether two short answers (true or false, yes or no) stand side by side.
  bool _pair(BuildContext context) {
    final List<String> options = (pill.challenge as PickOne).options;
    return options.length == 2 &&
        options.every((o) => o.characters.length <= 12) &&
        MediaQuery.textScalerOf(context).scale(1) <= 1.3;
  }

  /// The one size the answers of a question are set at, [width] across: the
  /// largest at which every one keeps to two lines and breaks no word, so
  /// no two differ. On a narrow phone at a large text size, three lines
  /// before words too small to read.
  double _size(BuildContext context, double width) {
    final List<String> options = (pill.challenge as PickOne).options;
    double size = BetButton.kAnswer.value.toDouble();
    final double room = _pair(context)
        ? (width - 10) / 2 - _Option.beside - 24
        : width - _Option.beside - (others == null ? 0 : _Option.figure);
    if (!room.isFinite || room <= 0) return size;
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final TextDirection direction = Directionality.of(context);
    final TextStyle base = DefaultTextStyle.of(context).style;
    bool fits(int lines) => options.every((o) {
      // With the page's own text style under it, as it will be drawn.
      final TextStyle style = base.merge(_Option.words(size, null));
      final TextPainter tp = TextPainter(
        text: TextSpan(text: o, style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: lines,
      )..layout(maxWidth: room);
      final bool ok = !tp.didExceedMaxLines && tp.height <= tile! - 8;
      tp.dispose();
      return ok && whole.FitText.wordsFit(o, style, scaler, direction, room);
    });
    while (size > 12 && !fits(2)) {
      size -= 0.5;
    }
    while (size > 8 && !fits(3)) {
      size -= 0.5;
    }
    return size;
  }

  @override
  Widget build(BuildContext context) => tile == null
      ? _answers(context, null)
      : LayoutBuilder(
          builder: (context, box) =>
              _answers(context, _size(context, box.maxWidth)),
        );

  Widget _answers(BuildContext context, double? size) {
    final l = context.l10n;
    final PickOne pick = pill.challenge as PickOne;
    final bool letters = big && BetButton.kLetters.value == 1;
    Widget option(int i, {bool? centred}) => _Option(
      key: ValueKey('three-option-${pill.id}-$i'),
      label: pick.options[i],
      ink: ink,
      big: big,
      // Two short words side by side stand in the middle of their halves.
      centred: centred ?? !letters,
      letter: letters ? String.fromCharCode(65 + i) : null,
      height: tile,
      size: size,
      figures: others != null && !_pair(context),
      share: _share(i),
      mine: i == chosen,
      state: !laid
          ? (i == chosen ? _OptionState.chosen : _OptionState.idle)
          : i == pick.correct
          ? _OptionState.right
          : i == chosen
          ? _OptionState.wrong
          : _OptionState.out,
      said: !laid
          ? null
          : i == pick.correct
          ? l.betsRight
          : i == chosen
          ? l.betsYourPick
          : null,
      onTap: laid ? null : () => onPick(i),
    );
    // Two short answers (true or false, yes or no) side by side: the same
    // targets in half the height, so the day's challenge stays compact.
    if (_pair(context)) {
      if (tile != null) {
        return SizedBox(
          height: tile,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: option(0)),
              const SizedBox(width: 10),
              Expanded(child: option(1)),
            ],
          ),
        );
      }
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: option(0)),
            const SizedBox(width: 8),
            Expanded(child: option(1)),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < pick.options.length; i++) ...[
          if (i > 0) SizedBox(height: big ? 10 : 8),
          option(i, centred: false),
        ],
      ],
    );
  }
}

enum _OptionState { idle, chosen, right, wrong, out }

/// One option of a pick, a row the width of the card in its ink: at rest a
/// step off the card, chosen filled, right filled and ticked, a wrong pick
/// ringed and crossed, the others faded.
class _Option extends StatelessWidget {
  const _Option({
    super.key,
    required this.label,
    required this.ink,
    required this.state,
    this.said,
    this.onTap,
    this.letter,
    this.height,
    this.size,
    this.big = false,
    this.centred = false,
    this.figures = false,
    this.share,
    this.mine = false,
  });

  final String label;
  final BetInk ink;
  final _OptionState state;

  /// On the challenge's own page: a taller target, larger words.
  final bool big;

  /// The words in the middle of the option, the tick's room kept either
  /// side: two short answers side by side.
  final bool centred;

  /// A fixed height, the words fitted inside it; null grows with them.
  final double? height;

  /// The size of its words where the height is fixed: the same on every
  /// answer of the question.
  final double? size;

  /// What stands either side of the words at a fixed height: the margins
  /// and the tick's room.
  static const double beside = 18 + 14 + 8 + 20;

  /// The room a share of the others takes at the option's end, before the
  /// tick.
  static const double figure = 44;

  /// Whether the option keeps [figure]'s room from the start, so its words
  /// never rewrap when the others come.
  final bool figures;

  /// The share of the others who picked it, 0 to 1; null while the question
  /// is open, or where it is not known.
  final double? share;

  /// Whether the reader picked it.
  final bool mine;

  static TextStyle words(double size, Color? color) => AppText.body(
    size: size,
    weight: FontWeight.w600,
    height: 1.2,
    color: color,
  );

  static TextStyle _figures(Color color) => AppText.body(
    size: 15,
    weight: FontWeight.w700,
    height: 1.2,
    color: color,
  ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  /// The option's letter in a round mark at its left, on the challenge's
  /// own page; null on a shelf.
  final String? letter;

  /// What a screen reader adds once the pick is locked in: the right
  /// answer, the reader's pick.
  final String? said;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Duration motion = betMotion(context, 180);
    final bool lit =
        state == _OptionState.chosen || state == _OptionState.right;
    final Color fg = lit ? ink.onInk : ink.ink;
    final IconData? icon = switch (state) {
      _OptionState.right => Icons.check_rounded,
      _OptionState.wrong => Icons.close_rounded,
      _ => null,
    };
    final double? share = this.share;
    final String? percent = share == null
        ? null
        : BetNumbers(Localizations.localeOf(context).languageCode).percent(
            (share * 100).roundToDouble(),
          );
    final EdgeInsets insets = height != null
        ? const EdgeInsets.fromLTRB(18, 3, 14, 3)
        : letter != null
        ? const EdgeInsets.fromLTRB(12, 12, 16, 12)
        : big
        ? const EdgeInsets.fromLTRB(18, 12, 14, 12)
        : const EdgeInsets.fromLTRB(16, 12, 14, 12);

    // What stands on the option, in [fg]: once the others' share is known it
    // is drawn on two grounds, the fill's and the option's.
    Widget row(Color fg) => Padding(
      padding: insets,
      child: Row(
        children: [
          // As much room as the tick's, so the words stand in the option's
          // own middle.
          if (centred) SizedBox(width: height == null ? 30 : 24),
          if (letter case final String mark) ...[
            AnimatedContainer(
              duration: motion,
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: lit && share == null
                    ? ink.onInk.withValues(alpha: 0.16)
                    : fg.withValues(alpha: 0.1),
              ),
              child: Text(
                mark,
                style: AppText.body(
                  size: 14,
                  weight: FontWeight.w800,
                  color: fg,
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              // As tall as its words, so they stand in the middle.
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (height != null)
                  BalancedText(
                    label,
                    textAlign: centred ? TextAlign.center : TextAlign.start,
                    style: words(size ?? 16, fg),
                  )
                else
                  Text(
                    label,
                    textAlign: centred ? TextAlign.center : null,
                    style: AppText.body(
                      size: big ? 17 : 15,
                      weight: FontWeight.w600,
                      height: 1.3,
                      color: fg,
                    ),
                  ),
                // Two short answers side by side have no room at their end:
                // the share stands under the word.
                if (percent != null && centred)
                  Text(
                    percent,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: _figures(fg),
                  ),
              ],
            ),
          ),
          if (figures || (percent != null && !centred))
            SizedBox(
              width: figure,
              child: percent == null
                  ? null
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerEnd,
                      child: Text(percent, maxLines: 1, style: _figures(fg)),
                    ),
            ),
          // The tick's room kept from the start, so the words never rewrap,
          // nor the option grow, once the pick is locked in.
          const SizedBox(width: 8),
          SizedBox(
            width: 20,
            child: icon == null ? null : Icon(icon, size: 20, color: fg),
          ),
        ],
      ),
    );
    return Semantics(
      button: onTap != null,
      selected: state == _OptionState.chosen,
      label: [label, ?said, ?percent].join('. '),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedOpacity(
          duration: motion,
          // Stepped back, but still read where it says who picked it.
          opacity: state != _OptionState.out ? 1 : (share == null ? 0.45 : 0.8),
          child: AnimatedContainer(
            duration: motion,
            curve: Curves.easeOutCubic,
            height: height,
            constraints: height != null
                ? null
                : BoxConstraints(minHeight: big ? 60 : 48),
            clipBehavior: share == null ? Clip.none : Clip.antiAlias,
            decoration: BoxDecoration(
              color: share != null
                  ? ink.fill
                  : lit
                  ? ink.ink
                  : state == _OptionState.wrong
                  // The wrong pick is a deeper fill, never a line.
                  ? ink.ink.withValues(alpha: 0.16)
                  : ink.fill,
              borderRadius: BorderRadius.circular(big ? 18 : 14),
            ),
            child: share == null
                ? row(fg)
                : OptionShare(
                    share: share,
                    right: state == _OptionState.right,
                    mine: mine,
                    ink: ink,
                    words: (context, color) => row(color),
                  ),
          ),
        ),
      ),
    );
  }
}

/// The card's head: what it is, which of the cards, and a mark a card.
class _DailyHead extends StatelessWidget {
  const _DailyHead({
    required this.game,
    required this.at,
    required this.of,
    required this.ink,
  });

  final DailyGame game;
  final int at;
  final int of;
  final BetInk ink;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Row(
      children: [
        Expanded(
          child: BetKicker(
            dailyTitle(context, game, of),
            color: ink.ink,
            size: 12,
          ),
        ),
        BetKicker(l.threeStep(at + 1, of), color: ink.ink, size: 12),
        const SizedBox(width: 8),
        ExcludeSemantics(
          child: Row(
            children: [
              for (int i = 0; i < of; i++)
                Container(
                  margin: EdgeInsets.only(left: i == 0 ? 0 : 4),
                  width: i == at ? 16 : 10,
                  height: 4,
                  decoration: BoxDecoration(
                    color: i <= at ? ink.ink : ink.ink.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The slot's title: the remote document's for the page and the day, else
/// Today's challenge or Today's three, and Today's pick for any other
/// number of cards.
String dailyTitle(BuildContext context, DailyGame game, int count) {
  final l = context.l10n;
  final SlotScope? scope = SlotScope.maybeOf(context);
  final String? remote = scope?.text(
    'title',
    Localizations.localeOf(context).languageCode,
  );
  if (remote != null) return remote;
  if (game.kind == DailyGameKind.five) return l.fiveTitle;
  return count == 3 ? l.threeTitle : l.slotTitle;
}

/// The line under the slot's button: the remote document's, else whether
/// the cards are the same for everyone today (a remote pick, the five) or
/// picked for this reader (a subject's own three, by default).
String dailyLine(BuildContext context, DailyGame game, int count) {
  final l = context.l10n;
  final SlotScope? scope = SlotScope.maybeOf(context);
  final String? remote = scope?.text(
    'line',
    Localizations.localeOf(context).languageCode,
  );
  if (remote != null) return remote;
  final bool personal = scope?.personal ?? false;
  if (personal) return count == 3 ? l.threePicked : l.slotPicked;
  if (game.kind == DailyGameKind.five && count == 5) return l.fiveSame;
  if (game.kind == DailyGameKind.three && count == 3) return l.threeSame;
  return l.slotSame;
}

/// The last card is in: the score kept, the play sent to be counted, and
/// noted.
void finishDaily(DailyGame game, List<Pill> cards) {
  final BetsDay day = BetsDay.instance;
  int total = 0;
  int right = 0;
  for (final Pill c in cards) {
    final Bet? b = day.betOn(kDailyBet, c.id);
    total += (b?.facts['pts'] as num?)?.toInt() ?? 0;
    if (b?.right == true) right++;
  }
  final ThreeDays days = ThreeDays.instance;
  days.put(game, total);
  Analytics.capture('three done', {
    'game': game.name,
    'subject': game.subject ?? 'all',
    'score': total,
    'of': game.max,
    'right': right,
    'streak': days.streak(day.now),
  });
  sendDaily(game, cards);
}

/// Sends [game]'s play to be counted, unless it is already: once a run,
/// so one the server could not take is tried again at the next.
void sendDaily(DailyGame game, List<Pill> cards) {
  if (ThreeDays.instance.counted(game)) return;
  // A slot of another number, or of cards the server would not take as
  // the game, is scored on the phone alone (DailyGame.countable).
  if (!game.countable(cards)) return;
  final BetsDay day = BetsDay.instance;
  final List<(String, String)> said = [
    for (final Pill c in cards)
      if (day.betOn(kDailyBet, c.id) case final Bet b) (c.id, b.said),
  ];
  if (said.length != cards.length) return;
  unawaited(
    DailyCrowd.send(
      game.keyFor([for (final Pill c in cards) c.id]),
      DailyPlay(
        day: game.day,
        game: game.name,
        said: said,
        tz: day.now.timeZoneOffset.inMinutes,
      ),
      onCounted: () => ThreeDays.instance.markCounted(game),
      onError: (error) => Analytics.error(error, null, where: 'daily crowd'),
    ),
  );
}

/// How many of today's five the reader got right, as a challenge carries
/// it (five_challenge.dart): once all five are locked in today, and only
/// when they are the five the site has for the day — null before then, or
/// for a five the server named instead. Read from the day's bets, which
/// are read once Explore has shown a shelf of bets; [BetsDay.load] first
/// where that may not have happened yet.
int? fiveRightToday() {
  final BetsDay day = BetsDay.instance;
  final List<Pill> five = DailyDeal.five(day.now);
  if (five.length != 5) return null;
  int right = 0;
  for (final Pill p in five) {
    final Bet? b = day.betOn(kDailyBet, p.id);
    if (b == null || b.facts['game'] != DailyGameKind.five.name) return null;
    if (b.right) right++;
  }
  return right;
}

/// The result: the score, where it stands among today's players, and card
/// by card what the reader said, what it is, and how everybody did.
class DailyResult extends StatefulWidget {
  const DailyResult({
    super.key,
    required this.host,
    required this.shelf,
    required this.game,
    required this.cards,
    required this.bets,
    this.compact = false,
  });

  final ExploreHost host;
  final BetSection shelf;
  final DailyGame game;
  final List<Pill> cards;
  final List<Bet> bets;

  /// Today's challenge's result: one card of the invitation's height, the
  /// verdict, the score with the five, where it stands in a line, and the
  /// two answers; question by question a tap away ([FiveFrame]).
  final bool compact;

  @override
  State<DailyResult> createState() => _DailyResultState();
}

class _DailyResultState extends State<DailyResult> {
  /// The game's counts as last read: listened to once for as long as the
  /// result is shown, not again at every rebuild.
  StreamSubscription<DailyCounts?>? _watch;
  DailyCounts? _read;
  late String _key;

  /// Whether the five are open question by question. Folded at first, as
  /// the owner asked: the result is the score, the squares and where it
  /// stands, and the questions are a tap away rather than a long list.
  bool _each = false;

  @override
  void initState() {
    super.initState();
    _listen();
    DailyCrowd.revision.addListener(_heard);
    // A play the server could not take when the last card was locked in,
    // on an earlier day of the app's life or a moment ago: tried again,
    // once a run.
    sendDaily(widget.game, widget.cards);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _share(DailyCrowd.countedWith(_key)),
    );
  }

  void _listen() {
    _key = widget.game.keyFor([for (final Pill c in widget.cards) c.id]);
    unawaited(_watch?.cancel());
    _watch = DailyCrowd.store?.watch(_key).listen(
      (counts) {
        if (mounted && counts != null) setState(() => _read = counts);
        _share(counts);
      },
      // A document the phone may not read yet: the counts the play came
      // back with stand, or the lines that say there are none.
      onError: (Object _) {},
    );
  }

  @override
  void didUpdateWidget(DailyResult old) {
    super.didUpdateWidget(old);
    if (old.game.keyFor([for (final Pill c in old.cards) c.id]) !=
        widget.game.keyFor([for (final Pill c in widget.cards) c.id])) {
      _read = null;
      _listen();
    }
  }

  void _heard() {
    if (mounted) setState(() {});
    _share(_read ?? DailyCrowd.countedWith(_key));
  }

  /// How today's players answered each card, handed to the cards
  /// themselves (CardCrowd.putToday): read back after the result ("See the
  /// why"), each card's back says how today's players answered it. Only
  /// once enough have played, and the card enough answered; until then a
  /// card says what every reader did, as it does anywhere.
  void _share(DailyCounts? counts) {
    if (counts == null || counts.players < threeCrowdFloor) return;
    for (final Pill c in widget.cards) {
      final DailyItemCounts? item = counts.items[c.id];
      if (item == null || item.n < threeCrowdFloor) continue;
      CardCrowd.instance.putToday(c.id, CrowdStats.fromDaily(item));
    }
  }

  @override
  void dispose() {
    DailyCrowd.revision.removeListener(_heard);
    unawaited(_watch?.cancel());
    super.dispose();
  }

  int _points(Bet b) => (b.facts['pts'] as num?)?.toInt() ?? 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final BetInk ink = threeInk(context);
    final BetNumbers n = BetNumbers(
      Localizations.localeOf(context).languageCode,
    );
    final DailyGame game = widget.game;
    final List<Bet> bets = widget.bets;
    final ThreeDays days = ThreeDays.instance;
    final int total = bets.fold(0, (s, b) => s + _points(b));
    final int right = bets.where((b) => b.right).length;
    final DailyCounts? counts = _read ?? DailyCrowd.countedWith(_key);
    final DateTime now = BetsDay.instance.now;
    final String yesterday = dateKey(
      DateTime(now.year, now.month, now.day - 1),
    );
    final int? before = days.scoreOf(
      game.subject == null
          ? DailyGame.five(yesterday)
          : DailyGame.three(yesterday, game.subject!),
    );

    if (widget.compact) {
      return _compact(context, total: total, right: right, counts: counts);
    }

    Widget square(int points) => Container(
      width: 20,
      height: 20,
      margin: const EdgeInsets.only(left: 5),
      decoration: BoxDecoration(
        color: points >= 80
            ? ink.ink
            : points >= 40
            ? ink.ink.withValues(alpha: 0.45)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: ink.ink, width: 1.8),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            color: ink.ground,
            borderRadius: BorderRadius.circular(26),
          ),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BetKicker(
                game.kind == DailyGameKind.five ? l.fiveDone : l.threeDone,
                color: ink.ink,
              ),
              const SizedBox(height: 10),
              // The score as large as the card allows, a square a card at
              // its right whatever the text size.
              Semantics(
                label:
                    '${l.betsScoreSentence(right, game.size)} '
                    '$total ${l.dailyOf(game.max)}',
                excludeSemantics: true,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.bottomLeft,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '$total',
                              key: const ValueKey('three-score'),
                              style: AppText.display(
                                size: 64,
                                weight: FontWeight.w600,
                                height: 0.95,
                                spacing: -2,
                                color: ink.ink,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                l.dailyOf(game.max),
                                style: AppText.body(
                                  size: 15,
                                  weight: FontWeight.w600,
                                  color: ink.sub,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          for (final Bet b in bets) square(_points(b)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _Standing(
                counts: counts,
                pending: DailyCrowd.isSending(_key),
                game: game,
                cards: widget.cards,
                score: total,
                right: right,
                ink: ink,
                numbers: n,
              ),
              const SizedBox(height: 12),
              _EachToggle(
                key: const ValueKey('three-each'),
                open: _each,
                label: l.dailyEach,
                ink: ink,
                onTap: () => setState(() => _each = !_each),
              ),
              if (_each) ...[
                const SizedBox(height: 6),
                for (final (int i, Pill c) in widget.cards.indexed)
                  _DailyRow(
                    pill: c,
                    bet: bets[i],
                    points: _points(bets[i]),
                    at: i,
                    of: widget.cards.length,
                    counts: counts,
                    ink: ink,
                    numbers: n,
                    onTap: () => openSlotCard(
                      context,
                      widget.host,
                      widget.shelf.section,
                      widget.cards,
                      c,
                    ),
                  ),
              ],
              const SizedBox(height: 12),
              // Today's five, where the server says so, goes on as a
              // challenge: the same five for a friend, on the site, with
              // the score to beat. Each button on a line of its own, as
              // "Challenge a friend" is long in most languages and is never
              // cut. Otherwise, and for a subject's three, the score as
              // squares.
              if (_challenges)
                _OutlineButton(
                  key: const ValueKey('three-challenge'),
                  label: l.challengeFriend,
                  ink: ink,
                  filled: true,
                  onTap: () => _challenge(context, right),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: BetButton(
                        key: const ValueKey('three-send'),
                        label: l.threeSend,
                        ink: ink,
                        height: 50,
                        expand: true,
                        onTap: () => _send(context, total),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: _why(l, ink)),
                  ],
                ),
              if (_challenges) ...[const SizedBox(height: 10), _why(l, ink)],
            ],
          ),
        ),
        if (before != null) ...[
          const SizedBox(height: 10),
          Text(
            game.kind == DailyGameKind.five
                ? l.fiveYesterday(before)
                : l.threeYesterday(before),
            key: const ValueKey('three-yesterday'),
            style: AppText.body(
              size: 13,
              weight: FontWeight.w600,
              color: context.p.ink.withValues(alpha: 0.55),
            ),
          ),
        ],
      ],
    );
  }

  /// Today's challenge's result in one card the invitation's height: the
  /// verdict, the score with the five, where it stands in one line (none
  /// while it cannot be said), sending it on and the why; question by
  /// question, the spread and yesterday behind "Review".
  Widget _compact(
    BuildContext context, {
    required int total,
    required int right,
    required DailyCounts? counts,
  }) {
    final l = context.l10n;
    final BetInk ink = threeInk(context);
    final DailyGame game = widget.game;
    final BetNumbers n = BetNumbers(
      Localizations.localeOf(context).languageCode,
    );
    final String? standing = _Standing(
      counts: counts,
      pending: DailyCrowd.isSending(_key),
      game: game,
      cards: widget.cards,
      score: total,
      right: right,
      ink: ink,
      numbers: n,
    ).line(l, full: false);
    return FiveFrame(
      ink: ink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: BetKicker(l.fiveDone, color: ink.ink)),
              Semantics(
                button: true,
                label: l.dailyEach,
                excludeSemantics: true,
                child: InkWell(
                  key: const ValueKey('three-each'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _review(context, counts),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 0, 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l.fiveReview,
                          style: AppText.body(
                            size: 13,
                            weight: FontWeight.w700,
                            color: ink.ink,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: ink.ink,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: MediaQuery.textScalerOf(context).scale(28) * 2.2,
            child: Align(
              alignment: Alignment.topLeft,
              child: FitText(
                l.fiveVerdict('$right'),
                textKey: const ValueKey('five-verdict'),
                max: 28,
                min: 18,
                lines: 2,
                style: (size) => AppText.display(
                  size: size,
                  weight: FontWeight.w600,
                  height: 1.08,
                  spacing: -0.027 * size,
                  color: ink.ink,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Semantics(
            label:
                '${l.betsScoreSentence(right, game.size)} '
                '$total ${l.dailyOf(game.max)}',
            excludeSemantics: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$total',
                          key: const ValueKey('three-score'),
                          style: AppText.display(
                            size: 46,
                            weight: FontWeight.w600,
                            height: 1,
                            spacing: -1.4,
                            color: ink.ink,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l.dailyOf(game.max),
                          style: AppText.body(
                            size: 15,
                            weight: FontWeight.w600,
                            color: ink.sub,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Where it stands, in one line; the line kept empty while it
          // cannot be said, so nothing under it moves.
          SizedBox(
            height: MediaQuery.textScalerOf(context).scale(14) * 1.35,
            child: standing == null
                ? null
                : Semantics(
                    liveRegion: true,
                    child: Text(
                      standing,
                      key: const ValueKey('three-crowd'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(
                        size: 14,
                        weight: FontWeight.w700,
                        height: 1.3,
                        color: ink.sub,
                      ),
                    ),
                  ),
          ),
          // The five, each in its subject's colour, ticked or crossed, with
          // its points: the room the card has, given to the game itself.
          Expanded(
            child: Center(
              child: ExcludeSemantics(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    children: [
                      for (final (int i, Pill p) in widget.cards.indexed) ...[
                        if (i > 0) const SizedBox(width: 12),
                        Column(
                          children: [
                            _Verdict(
                              pill: p,
                              bet: widget.bets[i],
                              delay: i,
                              size: 50,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${_points(widget.bets[i])}',
                              style: AppText.body(
                                size: 13,
                                weight: FontWeight.w800,
                                color: ink.sub,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_challenges)
            SheetPrimary(
              key: const ValueKey('three-challenge'),
              label: l.challengeFriend,
              onTap: () => _challenge(context, right),
            )
          else
            SheetPrimary(
              key: const ValueKey('three-send'),
              label: l.threeSend,
              onTap: () => _send(context, total),
            ),
          SheetSecondary(
            key: const ValueKey('three-why'),
            label: l.threeWhy,
            onTap: _openWhy,
          ),
        ],
      ),
    );
  }

  void _openWhy() => openSlotCard(
    context,
    widget.host,
    widget.shelf.section,
    widget.cards,
    widget.cards.first,
  );

  /// Question by question, on a sheet: where the score stands in full,
  /// with the spread of today's players, yesterday's, and the five.
  Future<void> _review(BuildContext context, DailyCounts? counts) {
    BetFeel.tick();
    final DailyGame game = widget.game;
    final ThreeDays days = ThreeDays.instance;
    final DateTime now = BetsDay.instance.now;
    final int? before = days.scoreOf(
      DailyGame.five(dateKey(DateTime(now.year, now.month, now.day - 1))),
    );
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.p.surfaceRaised,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheet) {
        final l = sheet.l10n;
        final Palette p = sheet.p;
        final BetInk ink = BetInk(
          ground: p.surfaceRaised,
          ink: p.ink,
          fill: p.ink.withValues(alpha: 0.06),
          hair: p.line,
          sub: p.inkMuted,
          onInk: p.surfaceRaised,
          mark: p.ink,
        );
        final BetNumbers n = BetNumbers(
          Localizations.localeOf(sheet).languageCode,
        );
        final List<Bet> bets = widget.bets;
        final int total = bets.fold(0, (s, b) => s + _points(b));
        final int right = bets.where((b) => b.right).length;
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.8,
          maxChildSize: 0.95,
          builder: (sheet, scroll) => ListView(
            controller: scroll,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.lineStrong,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              BetKicker(l.dailyEach, color: ink.ink),
              const SizedBox(height: 12),
              _Standing(
                counts: counts,
                pending: DailyCrowd.isSending(_key),
                game: game,
                cards: widget.cards,
                score: total,
                right: right,
                ink: ink,
                numbers: n,
                textKey: const ValueKey('three-crowd-all'),
                full: false,
              ),
              if (before != null) ...[
                const SizedBox(height: 10),
                Text(
                  l.fiveYesterday(before),
                  key: const ValueKey('three-yesterday'),
                  style: AppText.body(
                    size: 13,
                    weight: FontWeight.w600,
                    color: ink.sub,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              for (final (int i, Pill c) in widget.cards.indexed)
                _DailyRow(
                  pill: c,
                  bet: bets[i],
                  points: _points(bets[i]),
                  at: i,
                  of: widget.cards.length,
                  counts: counts,
                  ink: ink,
                  numbers: n,
                  onTap: () {
                    Navigator.of(sheet).pop();
                    openSlotCard(
                      context,
                      widget.host,
                      widget.shelf.section,
                      widget.cards,
                      c,
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  /// The cards again, from the first, where each answer is explained.
  Widget _why(AppLocalizations l, BetInk ink) => _OutlineButton(
    key: const ValueKey('three-why'),
    label: l.threeWhy,
    ink: ink,
    onTap: () => openSlotCard(
      context,
      widget.host,
      widget.shelf.section,
      widget.cards,
      widget.cards.first,
    ),
  );

  /// Whether the result sends the game on as a challenge: today's five,
  /// while the server says so, and only the five the site has for the day,
  /// which the friend will be played.
  bool get _challenges =>
      widget.game.kind == DailyGameKind.five &&
      widget.host.app.shareChallengeOn &&
      isSitesFive(BetsDay.instance.now, widget.cards);

  /// Sent on as a challenge: a line with how many of the five were right,
  /// and the site's page where a friend plays the same five. Never the
  /// answers.
  Future<void> _challenge(BuildContext context, int right) async {
    final l = context.l10n;
    final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(
      context,
    );
    final bool shared = await sendFiveChallenge(
      l,
      from: 'five result',
      day: widget.game.day,
      right: right,
    );
    if (!shared) {
      messenger?.showSnackBar(
        SnackBar(
          content: Text(l.copiedToClipboard),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  /// Sent on: the game, the day, the score, a square for each card, and
  /// the way in. How it went, never the answers.
  Future<void> _send(BuildContext context, int total) async {
    final l = context.l10n;
    final DailyGame game = widget.game;
    final String locale = Localizations.localeOf(context).toString();
    final DateTime now = BetsDay.instance.now;
    String date;
    try {
      date = formatDay(DateFormat.MMMd(locale), now);
    } catch (_) {
      date = DateFormat.MMMd('en').format(now);
    }
    String square(int points) => points >= 80
        ? '🟩'
        : points >= 40
        ? '🟨'
        : '⬜';
    final int streak = ThreeDays.instance.streak(now);
    final String text = [
      if (game.kind == DailyGameKind.five)
        l.fiveShareHead(date)
      else
        l.threeShareHeadIn(l.subjectOf(widget.cards.first.topic), date),
      if (game.kind == DailyGameKind.five && streak > 0)
        l.dailyShareScore(total, game.max, streak)
      else
        l.dailyShareScoreAlone(total, game.max),
      [for (final Bet b in widget.bets) square(_points(b))].join(),
      ShareRef.three.link,
    ].join('\n');
    final bool shared = await sendText(text);
    Analytics.capture('three shared', {
      'game': game.name,
      'score': total,
      'as': shared ? 'link' : 'copied',
    });
    if (!shared) {
      await Clipboard.setData(ClipboardData(text: text));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l.copiedToClipboard),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }
}

/// Where the score stands, said as plainly as the numbers allow: among
/// today's players with the spread of their scores, the reader's own band
/// marked, once there are enough of them; among the first few, without a
/// share of a handful; while the play is on its way, that it is; and with
/// no count of today at all, how often readers get these cards right where
/// the server has said, or that today's players cannot be counted.
class _Standing extends StatelessWidget {
  const _Standing({
    required this.counts,
    required this.pending,
    required this.game,
    required this.cards,
    required this.score,
    required this.right,
    required this.ink,
    required this.numbers,
    this.textKey = const ValueKey('three-crowd'),
    this.full = true,
  });

  /// False: nothing said while today's players cannot be counted.
  final bool full;

  final Key textKey;
  final DailyCounts? counts;
  final bool pending;
  final DailyGame game;
  final List<Pill> cards;
  final int score;
  final int right;
  final BetInk ink;
  final BetNumbers numbers;

  /// How many of these cards a reader gets right on average, from what the
  /// server publishes of every card (scorecard.ts, crowdOf): null unless it
  /// says it of every one.
  double? _average() {
    final ServedExplore? served = Served.instance.lastExplore;
    if (served == null) return null;
    double sum = 0;
    for (final Pill c in cards) {
      final double? wrong = served.wrongShare(c.id);
      if (wrong == null) return null;
      sum += 1 - wrong;
    }
    return sum;
  }

  /// The standing in words; with [full] false, only what is said of
  /// today's players (or that the play is being counted), null otherwise.
  String? line(AppLocalizations l, {bool full = true}) {
    final ({int players, int beaten})? at = counts?.place(score);
    final int players = at?.players ?? 0;
    if (at != null && players >= threeCrowdFloor) {
      return at.beaten >= 50
          ? l.elided(l.dailyBetter(at.beaten, players))
          : l.dailyPlayers(players);
    }
    if (players > 0) return l.dailyFirst(players);
    if (pending) return l.dailyCounting;
    if (!full) return null;
    final double? average = _average();
    return average == null
        ? l.dailyUncounted
        : l.dailyAverage(
            right,
            cards.length,
            NumberFormat.decimalPatternDigits(
              locale: numbers.locale,
              decimalDigits: 1,
            ).format(average),
          );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final DailyCounts? c = counts;
    final int players = c?.place(score).players ?? 0;
    final String? said = line(l, full: true);
    if (said == null || (!full && said == l.dailyUncounted)) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            said,
            key: textKey,
            style: AppText.body(
              size: 15,
              weight: FontWeight.w700,
              height: 1.3,
              color: ink.ink,
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (c != null && players >= threeCrowdFloor)
          _Spread(
            key: const ValueKey('three-spread'),
            scores: c.scores,
            score: score,
            max: game.max,
            ink: ink,
          )
        else
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: score / game.max,
                minHeight: 8,
                backgroundColor: ink.ink.withValues(alpha: 0.12),
                valueColor: AlwaysStoppedAnimation(ink.ink),
              ),
            ),
          ),
      ],
    );
  }
}

/// Today's players by score, in ten bands from none to the most, each bar
/// as tall as its share of the busiest: the reader's band in full ink with
/// "You" under it, the rest faint. The bars grow as players come in.
class _Spread extends StatelessWidget {
  const _Spread({
    super.key,
    required this.scores,
    required this.score,
    required this.max,
    required this.ink,
  });

  /// How many came to each score, in tens.
  final List<int> scores;
  final int score;
  final int max;
  final BetInk ink;

  static const int _bands = 10;
  static const double _tall = 48;
  static const double _gap = 4;

  /// The band a score in tens falls in: the most in the last.
  int _bandOf(int bucket) => (bucket * 100 ~/ max).clamp(0, _bands - 1);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final List<int> n = List.filled(_bands, 0);
    for (int b = 0; b < scores.length; b++) {
      n[_bandOf(b)] += scores[b];
    }
    final int busiest = n.fold(0, (a, b) => b > a ? b : a);
    final int mine = _bandOf(score ~/ 10);
    final TextStyle small = AppText.body(
      size: 11,
      weight: FontWeight.w600,
      color: ink.sub,
    );
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) {
          final double w = box.maxWidth;
          final double bar = (w - _gap * (_bands - 1)) / _bands;
          final double centre = mine * (bar + _gap) + bar / 2;
          const double label = 56;
          final double left = (centre - label / 2).clamp(0, w - label);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: _tall,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (int i = 0; i < _bands; i++) ...[
                      if (i > 0) const SizedBox(width: _gap),
                      Expanded(
                        child: AnimatedContainer(
                          duration: betMotion(context, 420),
                          curve: Curves.easeOutCubic,
                          // The reader's own band never thinner than a
                          // mark: they are in it, however few beside them.
                          height: busiest == 0
                              ? (i == mine ? 8 : 3)
                              : (_tall * n[i] / busiest).clamp(
                                  i == mine ? 8 : 3,
                                  _tall,
                                ),
                          decoration: BoxDecoration(
                            color: i == mine
                                ? ink.ink
                                : ink.ink.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: MediaQuery.textScalerOf(context).scale(16),
                child: Stack(
                  children: [
                    if (mine > 1)
                      Positioned(left: 0, child: Text('0', style: small)),
                    if (mine < _bands - 2)
                      Positioned(right: 0, child: Text('$max', style: small)),
                    Positioned(
                      left: left,
                      width: label,
                      child: Text(
                        l.threeYou,
                        key: const ValueKey('three-you'),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: small.copyWith(
                          color: ink.ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// One card on the result: its subject and question, what the reader said
/// against the answer, the points, and how everybody else did — the share
/// of today's players who got it right, or on a share where their guesses
/// came to on average; failing today's, how often readers get it right
/// over every answer counted; failing both, that too few have answered
/// yet. A tap opens the card.
class _DailyRow extends StatelessWidget {
  const _DailyRow({
    required this.pill,
    required this.bet,
    required this.points,
    required this.at,
    required this.of,
    required this.counts,
    required this.ink,
    required this.numbers,
    required this.onTap,
  });

  final Pill pill;
  final Bet bet;
  final int points;
  final int at;
  final int of;
  final DailyCounts? counts;
  final BetInk ink;
  final BetNumbers numbers;
  final VoidCallback onTap;

  /// What the reader said, against the answer: the right answer, and
  /// above it on a line of its own the reader's, when it was another. A
  /// card's words are quoted, so they never run on into the app's.
  String _said(AppLocalizations l) {
    switch (pill.challenge) {
      case PickOne(:final options, :final correctOption):
        final String right = l.dailyPickRight(l.quoted(correctOption));
        if (bet.right) return right;
        final int? i = int.tryParse(bet.said);
        final String given = i != null && i >= 0 && i < options.length
            ? options[i]
            : bet.said;
        return '${l.dailyYourPick(l.quoted(given))}\n$right';
      default:
        final BetAnswer? a = answerOf(pill);
        return '${l.dailyYourPick(numbers.percent(double.tryParse(bet.said) ?? 0))}'
            '\n${l.dailyPickRight(numbers.percent(a?.value ?? 0))}';
    }
  }

  /// How everybody did, and how much of the bar it fills, if a bar says it;
  /// nothing while nobody can be counted, which the standing above the
  /// questions already says once for all five.
  ({String text, double? share})? _crowd(AppLocalizations l) {
    final DailyItemCounts? today = counts?.items[pill.id];
    if (!CardCrowd.instance.dailyOn) return null;
    if (today != null &&
        (counts?.players ?? 0) >= threeCrowdFloor &&
        today.n >= threeCrowdFloor) {
      final double? guess = pill.challenge is PickOne ? null : today.meanGuess;
      if (guess != null) {
        return (text: l.dailyItemGuess(numbers.percent(guess)), share: null);
      }
      return (
        text: l.elided(l.dailyItemRight((today.rightShare * 100).round())),
        share: today.rightShare,
      );
    }
    final double? wrong = Served.instance.lastExplore?.wrongShare(pill.id);
    if (wrong != null) {
      return (
        text: l.elided(l.crowdGotRight(((1 - wrong) * 100).round())),
        share: 1 - wrong,
      );
    }
    return null;
  }

  /// How today's players answered, drawn in full — which option each took,
  /// where the guesses fell — once enough have played; null until then.
  CrowdShown? _panel() {
    final DailyItemCounts? today = counts?.items[pill.id];
    if (today == null ||
        !CardCrowd.instance.dailyOn ||
        (counts?.players ?? 0) < threeCrowdFloor ||
        today.n < threeCrowdFloor) {
      return null;
    }
    final CrowdShown shown = CrowdShown(
      pill: pill,
      stats: CrowdStats.fromDaily(today),
      response: bet.said,
      least: threeCrowdFloor,
    );
    return shown.enough ? shown : null;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final String said = _said(l);
    final CrowdShown? panel = _panel();
    final ({String text, double? share})? crowd = panel == null
        ? _crowd(l)
        : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: true,
        label: [
          l.threeStep(at + 1, of),
          pill.question,
          said,
          l.threePoints(points),
          ?crowd?.text,
          if (panel != null)
            CrowdPanel.describe(
              panel,
              l,
              Localizations.localeOf(context).toString(),
            ),
        ].join('. '),
        excludeSemantics: true,
        child: Material(
          color: ink.fill,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            key: ValueKey('three-row-${pill.id}'),
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CardMark(pill: pill, size: 11, ink: ink.sub),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    PageOf.headOf(context, pill).toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.label(
                                      size: 9.5,
                                      spacing: 1.2,
                                      color: ink.sub,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            // The whole question, however many lines it
                            // takes: nothing in the game is cut.
                            Text(
                              pill.question,
                              style: AppText.body(
                                size: 13.5,
                                weight: FontWeight.w700,
                                height: 1.25,
                                color: ink.ink,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              said,
                              style: AppText.body(
                                size: 12.5,
                                height: 1.3,
                                color: ink.sub,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '$points',
                        key: ValueKey('three-pts-${pill.id}'),
                        style: AppText.display(
                          size: 20,
                          weight: FontWeight.w700,
                          color: ink.ink,
                        ),
                      ),
                    ],
                  ),
                  if (panel != null) ...[
                    const SizedBox(height: 12),
                    CrowdPanel(
                      key: ValueKey('three-row-panel-${pill.id}'),
                      shown: panel,
                      ink: ink.ink,
                      titled: false,
                    ),
                  ],
                  if (crowd != null) ...[
                    const SizedBox(height: 10),
                    if (crowd.share case final double share) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: share,
                          minHeight: 4,
                          backgroundColor: ink.hair,
                          valueColor: AlwaysStoppedAnimation(ink.ink),
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                    Text(
                      crowd.text,
                      key: ValueKey('three-row-crowd-${pill.id}'),
                      style: AppText.body(
                        size: 12,
                        weight: FontWeight.w600,
                        height: 1.3,
                        color: ink.ink.withValues(alpha: 0.78),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Question by question", folded or open: the label in the result's small
/// capitals and a chevron that turns, the whole row a target of a thumb's
/// height.
class _EachToggle extends StatelessWidget {
  const _EachToggle({
    super.key,
    required this.open,
    required this.label,
    required this.ink,
    required this.onTap,
  });

  final bool open;
  final String label;
  final BetInk ink;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    expanded: open,
    label: label,
    excludeSemantics: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          children: [
            Expanded(child: BetKicker(label, color: ink.sub)),
            AnimatedRotation(
              turns: open ? 0.5 : 0,
              duration: const Duration(milliseconds: 180),
              child: Icon(Icons.expand_more_rounded, size: 22, color: ink.sub),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A button drawn in an outline of the card's ink: the second of two.
class _OutlineButton extends StatelessWidget {
  const _OutlineButton({
    super.key,
    required this.label,
    required this.ink,
    required this.onTap,
    this.filled = false,
  });

  final String label;
  final BetInk ink;
  final VoidCallback onTap;

  /// Filled in the ink, as the first of the two: "Challenge a friend",
  /// whose words, long in most languages, go onto a second line at a large
  /// text size rather than be cut.
  final bool filled;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(
          minHeight: math.max(
            filled ? 50 : 0,
            MediaQuery.textScalerOf(context).scale(12.5) + 34,
          ),
        ),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: filled ? ink.ink : ink.ink.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppText.body(
            size: 14,
            weight: FontWeight.w700,
            color: filled ? ink.onInk : ink.ink,
          ),
        ),
      ),
    ),
  );
}
