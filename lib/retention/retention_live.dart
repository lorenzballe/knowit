/// The retention designs (retention_v5.dart), live: the level on each card,
/// the day's end in rings, "you're answering better" once there is a week
/// of answers to say it from, and the week's goal with its jollies. Every
/// one is counted from what the app writes down and switched and tuned
/// from the server (`retention.*`, `weekGoal*`).
library;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/pill_bank.dart';
import '../data/pills_repository.dart' show dateKey;
import '../data/topics.dart';
import '../explore/blocks/core/subject_levels_block.dart'
    show SubjectLevel, subjectLevels;
import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../remote/knobs.dart';
import '../remote/remote.dart';
import '../screens/paywall_screen.dart' show trialOfferDue;
import '../state/app_state.dart';
import '../state/first_offers.dart' show firstOfferDue;
import '../state/gift.dart' show lateGiftDue;
import '../widgets/colour_panel.dart';
import '../widgets/consent_card.dart' show ConsentCard;
import '../widgets/first_day.dart' show isFirstDayDone;
import '../theme.dart';
import '../widgets/subject_icon.dart';
import 'fx.dart' show fitRing;
import 'levels_live.dart'
    show SeenLevels, SubjectPathScreen, tierName, titleShare;
import 'retention_screens.dart' show Chunky, darker;
import 'weekly_goal.dart';

abstract final class RetentionKnobs {
  /// "SCIENZA · LIV. 3" on the cards of the day. Off: a subject has a
  /// title, and the one number is the reader's own level.
  static const RemoteFlag cardLevel = RemoteFlag(
    'retention.cardLevel',
    fallback: false,
  );

  /// The day's end in rings, once each finished day.
  static const RemoteFlag dayEnd = RemoteFlag(
    'retention.dayEnd',
    fallback: true,
  );

  /// "You're answering better", once, when the answers say so.
  static const RemoteFlag improving = RemoteFlag(
    'retention.improving',
    fallback: true,
  );

  /// A subject's new title (Keen, Expert, Scholar, Master), as a screen of
  /// its own: four times a subject at most.
  static const RemoteFlag subjectUp = RemoteFlag(
    'retention.subjectUp',
    fallback: true,
  );

  /// The week's page rises by itself for a full week alone; off, also the
  /// first time and when a day off is spent, as it did.
  static const RemoteFlag weekFullOnly = RemoteFlag(
    'retention.weekFullOnly',
    fallback: true,
  );

  /// How many of the evening's screens may rise one after the other.
  static const RemoteNumber mostInARow = RemoteNumber(
    'retention.mostInARow',
    fallback: 1,
    min: 0,
    max: 3,
  );

  /// Days with answers before "you're answering better" can be said.
  static const RemoteNumber improvingDays = RemoteNumber(
    'retention.improvingDays',
    fallback: 7,
    min: 3,
    max: 60,
  );
}

RemoteContext _at(AppState app) => app.remoteHere;

/// A subject's key (`history`) from the name a card carries.
final Map<String, String> _keyOfName = {
  for (final MapEntry<String, TopicStyle> e in kTopics.entries)
    e.value.name: e.key,
};

String? subjectKeyOf(String topic) => _keyOfName[topic];

/// The reader's level in each subject, by the name a card carries: what
/// the card's subject line shows. Empty while `retention.cardLevel` is off.
Map<String, int> cardLevels(AppState app) {
  if (!RetentionKnobs.cardLevel.on(_at(app))) return const {};
  return {
    for (final TopicStyle t in kTopics.values) t.name: 1,
    for (final SubjectLevel s in subjectLevels(app))
      kTopics[s.key]!.name: s.level,
  };
}

/// A subject's own mark on a disc of its colour, with the button lip.
Widget markDisc(String subject, Color c, double d, {bool lip = true}) =>
    Container(
      width: d,
      height: d,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: c,
        boxShadow: lip
            ? [BoxShadow(color: darker(c, 0.3), offset: Offset(0, d * 0.07))]
            : null,
      ),
      child: SubjectIcon(subject: subject, size: d * 0.5, ink: inkOn(c)),
    );

/// The page every moment here is set on.
class _Page extends StatelessWidget {
  const _Page({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.p.surface,
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );
}

Widget _button(BuildContext context, String text, String key, {Color? color}) =>
    GestureDetector(
      key: ValueKey(key),
      onTap: () => Navigator.of(context).maybePop(),
      child: Chunky(text, color: color),
    );

String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

const List<String> _words = [
  'zero',
  'one',
  'two',
  'three',
  'four',
  'five',
  'six',
  'seven',
];

String _word(int n) => n >= 0 && n < _words.length ? _words[n] : 'other';

// ============================================================ the day's end

/// The day's end: what was read, and how far each of its subjects now
/// stands, as rings; and the next level, already in sight.
class DayEndScreen extends StatelessWidget {
  const DayEndScreen({super.key, required this.app});
  final AppState app;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.p;
    final List<Pill> deck = app.todaysDeck;
    final int n = deck.length;
    final int read = app.todayIndex.clamp(0, n);
    // The day's subjects, the most cards first, at most three rings.
    final Map<String, int> count = {};
    for (final Pill c in deck) {
      final String? k = subjectKeyOf(c.topic);
      if (k != null) count[k] = (count[k] ?? 0) + 1;
    }
    final List<String> keys = count.keys.toList()
      ..sort((a, b) => count[b]!.compareTo(count[a]!));
    final Map<String, SubjectLevel> all = {
      for (final SubjectLevel s in subjectLevels(app)) s.key: s,
    };
    final List<SubjectLevel> subs = [
      for (final String k in keys.take(3))
        all[k] ?? SubjectLevel(key: k, read: 0, right: 0),
    ];
    // The next level closest to hand.
    SubjectLevel? next;
    int nextPts = 1 << 30;
    for (final SubjectLevel s in subs) {
      if (s.level >= 10) continue;
      final int left = SubjectLevel.pointsFor(s.level + 1) - s.points;
      if (left < nextPts) {
        nextPts = left;
        next = s;
      }
    }
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final String day = _cap(DateFormat.EEEE(locale).format(app.today));
    const double ring = 212, step = 50, width = 19;
    return _Page(
      children: [
        const SizedBox(height: 30),
        Text(
          l.dayEndKicker(day, n),
          style: AppText.body(
            size: 15,
            weight: FontWeight.w600,
            color: p.inkMuted,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          read >= n ? l.dayEndAll(_word(n), n) : l.dayEndSome(read, n),
          style: AppText.display(
            size: 34,
            height: 1.05,
            spacing: -1,
            color: p.ink,
          ),
        ),
        const SizedBox(height: 30),
        Center(
          child: SizedBox(
            width: ring,
            height: ring,
            child: Stack(
              alignment: Alignment.center,
              children: [
                for (int i = 0; i < subs.length; i++)
                  fitRing(
                    ring - i * step,
                    subs[i].toNext.clamp(0.02, 1.0),
                    [_hue(subs[i]), _hue(subs[i])],
                    width,
                    _hue(subs[i]).withValues(alpha: p.isDark ? 0.18 : 0.16),
                  ),
                Text(
                  '$read/$n',
                  style: AppText.display(size: 30, color: p.ink),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 30),
        for (final SubjectLevel s in subs) ...[
          Row(
            children: [
              markDisc(kTopics[s.key]!.name, _hue(s), 34, lip: false),
              const SizedBox(width: 14),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        l.subjectName(s.key),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          size: 16,
                          weight: FontWeight.w700,
                          color: p.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l.dayEndRowLevel(s.level),
                      style: AppText.body(size: 14, color: p.inkMuted),
                    ),
                  ],
                ),
              ),
              Text(
                '${(s.toNext * 100).round()}%',
                style: AppText.body(
                  size: 14,
                  weight: FontWeight.w600,
                  color: p.inkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
        ],
        const Spacer(),
        if (next case final SubjectLevel s) ...[
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              color: _hue(s).withValues(alpha: p.isDark ? 0.16 : 0.14),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                markDisc(kTopics[s.key]!.name, _hue(s), 40),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.dayEndNextLine(nextPts, l.subjectName(s.key)),
                        style: AppText.body(
                          size: 15,
                          weight: FontWeight.w700,
                          color: p.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        (s.level + 1 - 1) ~/ 2 != (s.level - 1) ~/ 2
                            ? l.dayEndNextTier(tierName(context, s.level + 1))
                            : l.dayEndNextLevel(s.level + 1),
                        style: AppText.body(size: 15, color: p.inkMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        _button(context, l.dayEndGo, 'day-end-go'),
        const SizedBox(height: 6),
      ],
    );
  }

  static Color _hue(SubjectLevel s) => kTopics[s.key]!.color;
}

// ===================================================== answering better

/// What a week of answers says: the subject (or, with none clear, all of
/// them) answered better lately than at its start, out of ten.
class Improvement {
  const Improvement({
    required this.subject,
    required this.now,
    required this.delta,
    required this.since,
    required this.bars,
    required this.others,
    required this.first,
  });

  /// The subject's key, or null for every subject together.
  final String? subject;

  /// Right answers out of ten lately, and how many more than at the start.
  final int now;
  final int delta;

  /// The span's first day.
  final DateTime since;

  /// The span's days, oldest first, each with its right answers of ten.
  final List<(DateTime, int)> bars;

  /// Other subjects that got better: key, then, now.
  final List<(String, int, int)> others;

  /// True in the reader's first weeks.
  final bool first;
}

/// Reads [app]'s answers: null until there are `retention.improvingDays`
/// days of them, and when they do not show the reader getting better.
///
/// The span is the last seven days with answers; its first three are
/// weighed against its last three, per subject where each side has three
/// answers or more, and across every subject otherwise.
Improvement? improvementOf(AppState app) {
  final List<Judgement> js = [
    for (final Judgement j in app.judgements)
      if (j.on != null) j,
  ];
  final List<String> days = {for (final j in js) j.on!}.toList()..sort();
  if (days.length < RetentionKnobs.improvingDays.value || days.length < 7) {
    return null;
  }
  final List<String> span = days.sublist(days.length - 7);
  final Set<String> early = span.take(3).toSet();
  final Set<String> late = span.skip(4).toSet();
  final Map<String, List<int>> e = {}, lt = {}; // key → [right, asked]
  final List<int> eAll = [0, 0], lAll = [0, 0];
  final Map<String, List<int>> byDay = {};
  for (final Judgement j in js) {
    final String d = j.on!;
    if (!span.contains(d)) continue;
    final List<int> b = byDay.putIfAbsent(d, () => [0, 0]);
    b[1]++;
    if (j.correct) b[0]++;
    final String? key = j.pillId == null
        ? null
        : subjectKeyOf(PillBank.byId(j.pillId!)?.topic ?? '');
    void add(Map<String, List<int>> m, List<int> all) {
      all[1]++;
      if (j.correct) all[0]++;
      if (key == null) return;
      final List<int> s = m.putIfAbsent(key, () => [0, 0]);
      s[1]++;
      if (j.correct) s[0]++;
    }

    if (early.contains(d)) add(e, eAll);
    if (late.contains(d)) add(lt, lAll);
  }
  int ten(List<int> x) => (x[0] * 10 / x[1]).round();
  final List<(String, int, int)> better = [
    for (final String k in e.keys)
      if (lt[k] != null && e[k]![1] >= 3 && lt[k]![1] >= 3)
        if (ten(lt[k]!) - ten(e[k]!) >= 1) (k, ten(e[k]!), ten(lt[k]!)),
  ]..sort((a, b) => (b.$3 - b.$2).compareTo(a.$3 - a.$2));
  String? subject;
  int then, now;
  if (better.isNotEmpty) {
    subject = better.first.$1;
    then = better.first.$2;
    now = better.first.$3;
  } else {
    if (eAll[1] < 3 || lAll[1] < 3) return null;
    then = ten(eAll);
    now = ten(lAll);
    if (now - then < 1) return null;
  }
  DateTime dateOf(String k) => DateTime.parse(k);
  return Improvement(
    subject: subject,
    now: now,
    delta: now - then,
    since: dateOf(span.first),
    bars: [
      for (final String d in span)
        (dateOf(d), byDay[d] == null ? 0 : ten(byDay[d]!)),
    ],
    others: better.skip(1).take(2).toList(),
    first: app.today.difference(dateOf(days.first)).inDays < 21,
  );
}

class ImprovingScreen extends StatelessWidget {
  const ImprovingScreen({super.key, required this.app, required this.data});
  final AppState app;
  final Improvement data;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.p;
    final Improvement d = data;
    final Color hue = d.subject == null ? p.ink : kTopics[d.subject]!.color;
    final Color c = d.subject == null ? p.ink : legibleOn(hue, p.surfaceRaised);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final DateFormat narrow = DateFormat.E(locale);
    final String today = dateKey(app.today);
    final int top = d.bars.fold(0, (m, b) => b.$2 > m ? b.$2 : m);
    final int floor = d.bars.fold(10, (m, b) => b.$2 < m ? b.$2 : m);
    final int base = (floor - 2).clamp(0, 8);
    final int span = (top - base).clamp(1, 10);
    return _Page(
      children: [
        const SizedBox(height: 30),
        Text(
          d.first ? l.improvingKickerFirst : l.improvingKicker,
          style: AppText.body(
            size: 15,
            weight: FontWeight.w600,
            color: p.inkMuted,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          d.subject == null
              ? l.improvingTitleAll
              : l.improvingTitle(l.subjectName(d.subject!)),
          style: AppText.display(
            size: 36,
            height: 1.05,
            spacing: -1,
            color: p.ink,
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
          decoration: BoxDecoration(
            color: p.surfaceRaised,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${d.now}',
                    style: AppText.display(size: 56, height: 0.9, color: c),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 6, bottom: 6),
                    child: Text(
                      l.improvingOutOf,
                      style: AppText.body(
                        size: 16,
                        weight: FontWeight.w600,
                        color: p.ink,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: hue.withValues(
                        alpha: d.subject == null ? 0.08 : 0.18,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      l.improvingDelta(d.delta, narrow.format(d.since)),
                      style: AppText.body(
                        size: 13,
                        weight: FontWeight.w700,
                        color: c,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                l.improvingCaption,
                style: AppText.body(size: 14, color: p.inkMuted),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 130,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (int i = 0; i < d.bars.length; i++)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: i == d.bars.length - 1 ? 0 : 8,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                height:
                                    8 +
                                    92 *
                                        ((d.bars[i].$2 - base).clamp(0, 10) /
                                            span),
                                decoration: BoxDecoration(
                                  color: i == d.bars.length - 1
                                      ? hue
                                      : hue.withValues(
                                          alpha: p.isDark ? 0.28 : 0.22,
                                        ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                dateKey(d.bars[i].$1) == today
                                    ? l.improvingToday
                                    : _cap(narrow.format(d.bars[i].$1)),
                                maxLines: 1,
                                overflow: TextOverflow.fade,
                                softWrap: false,
                                style: AppText.body(
                                  size: 12,
                                  weight: i == d.bars.length - 1
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                  color: i == d.bars.length - 1
                                      ? p.ink
                                      : p.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (d.others.isNotEmpty) ...[
          const SizedBox(height: 28),
          Text(
            l.improvingAlso,
            style: AppText.body(
              size: 15,
              weight: FontWeight.w600,
              color: p.inkMuted,
            ),
          ),
          const SizedBox(height: 12),
          for (final (String k, int a, int b) in d.others) ...[
            Row(
              children: [
                markDisc(kTopics[k]!.name, kTopics[k]!.color, 34, lip: false),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    l.subjectName(k),
                    style: AppText.body(
                      size: 16,
                      weight: FontWeight.w600,
                      color: p.ink,
                    ),
                  ),
                ),
                Text('$a', style: AppText.body(size: 16, color: p.inkFaint)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 14,
                    color: p.inkFaint,
                  ),
                ),
                Text(
                  l.improvingRowOutOf(b),
                  style: AppText.body(
                    size: 16,
                    weight: FontWeight.w700,
                    color: p.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],
        ],
        const Spacer(),
        _button(context, l.improvingGo, 'improving-go'),
        const SizedBox(height: 6),
      ],
    );
  }
}

// ============================================================ the week

/// The seven days of the week as cells: a tick for a day read, the jolly's
/// mark for one it covered, today raised.
class WeekCells extends StatelessWidget {
  const WeekCells({super.key, required this.week, this.height = 50});
  final WeekGoal week;
  final double height;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.p;
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final DateFormat narrow = DateFormat.E(locale);
    final List<WeekDay> days = week.days;
    return Row(
      children: [
        for (int i = 0; i < 7; i++)
          Expanded(
            child: Column(
              children: [
                Container(
                  height: height,
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: switch (days[i]) {
                      WeekDay.done => p.ink,
                      WeekDay.jolly => p.ink.withValues(alpha: 0.14),
                      WeekDay.today => p.surfaceRaised,
                      _ => p.line,
                    },
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: days[i] == WeekDay.today
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: p.isDark ? 0.5 : 0.08,
                              ),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: switch (days[i]) {
                    WeekDay.done => Icon(
                      Icons.check_rounded,
                      color: p.surface,
                      size: 20,
                    ),
                    WeekDay.jolly => Icon(
                      Icons.ac_unit_rounded,
                      color: p.ink,
                      size: 18,
                    ),
                    // One line in every language: a long word for today
                    // gives a little on a small phone, and never breaks.
                    WeekDay.today => Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          l.weekGoalToday,
                          maxLines: 1,
                          style: AppText.body(
                            size: 12,
                            weight: FontWeight.w700,
                            color: p.ink,
                          ),
                        ),
                      ),
                    ),
                    _ => null,
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  _cap(narrow.format(week.start.add(Duration(days: i))))
                      .characters
                      .first,
                  style: AppText.body(
                    size: 12,
                    weight: days[i] == WeekDay.today
                        ? FontWeight.w700
                        : FontWeight.w400,
                    color: days[i] == WeekDay.today ? p.ink : p.inkMuted,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

String _weekLine(BuildContext context, WeekGoal w) {
  final l = context.l10n;
  if (w.full) return l.weekGoalFull;
  if (!w.reachable) return l.weekGoalMissed;
  return l.weekGoalNeed(w.needed);
}

/// The jollies held and what they are, in a line.
Widget _jollyLine(BuildContext context, WeekGoal w) {
  final l = context.l10n;
  final p = context.p;
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(Icons.ac_unit_rounded, size: 20, color: p.ink),
      const SizedBox(width: 12),
      Expanded(
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: l.weekGoalJollies(w.jollies),
                style: AppText.body(
                  size: 15,
                  weight: FontWeight.w700,
                  color: p.ink,
                ),
              ),
              TextSpan(
                text: l.weekGoalJollyHow,
                style: AppText.body(size: 15, height: 1.4, color: p.inkMuted),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

/// The past weeks as bars, oldest first, and this one filling.
Widget _weekBars(BuildContext context, WeekGoal w) {
  final p = context.p;
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (int back = 4; back >= 1; back--)
        Container(
          width: 22,
          height: 34,
          margin: const EdgeInsets.only(left: 5),
          decoration: BoxDecoration(
            color: w.pastWeekFull(back) ? p.ink : p.line,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      Container(
        width: 22,
        height: 34,
        margin: const EdgeInsets.only(left: 5),
        alignment: Alignment.bottomCenter,
        decoration: BoxDecoration(
          color: p.line,
          borderRadius: BorderRadius.circular(6),
        ),
        child: FractionallySizedBox(
          heightFactor: (w.count / w.goal).clamp(0.0, 1.0),
          widthFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: p.ink.withValues(alpha: w.full ? 1 : 0.45),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
      ),
    ],
  );
}

class WeekGoalScreen extends StatelessWidget {
  const WeekGoalScreen({super.key, required this.app});
  final AppState app;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.p;
    final WeekGoal w = app.weekGoal;
    final int run = w.fullWeeksBefore();
    return _Page(
      children: [
        const SizedBox(height: 30),
        Text(
          l.weekGoalKicker,
          style: AppText.body(
            size: 15,
            weight: FontWeight.w600,
            color: p.inkMuted,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Text(
                _weekLine(context, w),
                style: AppText.display(
                  size: 36,
                  height: 1.05,
                  spacing: -1,
                  color: p.ink,
                ),
              ),
            ),
            const SizedBox(width: 12),
            fitRing(
              92,
              (w.count / w.goal).clamp(0.0, 1.0),
              [p.ink, p.ink],
              11,
              p.line,
              child: Text(
                '${w.count}/${w.goal}',
                style: AppText.display(size: 26, color: p.ink),
              ),
            ),
          ],
        ),
        const SizedBox(height: 26),
        WeekCells(week: w),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          decoration: BoxDecoration(
            color: p.surfaceRaised,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.weekGoalRun(run),
                          style: AppText.body(
                            size: 16,
                            weight: FontWeight.w700,
                            color: p.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l.weekGoalRunNext,
                          style: AppText.body(size: 14, color: p.inkMuted),
                        ),
                      ],
                    ),
                  ),
                  _weekBars(context, w),
                ],
              ),
              const SizedBox(height: 14),
              Container(height: 1, color: p.line),
              const SizedBox(height: 14),
              _jollyLine(context, w),
            ],
          ),
        ),
        const Spacer(),
        _button(context, l.weekGoalGo, 'week-goal-go'),
        const SizedBox(height: 6),
      ],
    );
  }
}

/// The week in Journey: the count and its ring, the days, the jollies.
class WeekGoalPanel extends StatelessWidget {
  const WeekGoalPanel({super.key, required this.app});
  final AppState app;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final WeekGoal w = app.weekGoal;
    const Color ground = Color(0xFF5A22E0);
    final DateFormat narrow = DateFormat.E(
      Localizations.localeOf(context).toLanguageTag(),
    );
    // Seven small suns: the days kept shine, a day off is a cold one, the
    // rest are still to rise.
    Widget day(int i) {
      final WeekDay d = w.days[i];
      final bool done = d == WeekDay.done, today = d == WeekDay.today;
      return Column(
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done
                    ? const Color(0xFFFFE07A)
                    : d == WeekDay.jolly
                    ? const Color(0xFFBFE4FF)
                    : Colors.black.withValues(alpha: .24),
                border: today
                    ? Border.all(color: const Color(0xFFFFE07A), width: 2.5)
                    : null,
              ),
              child: done || d == WeekDay.jolly
                  ? Icon(
                      done ? Icons.check_rounded : Icons.ac_unit_rounded,
                      size: 21,
                      color: const Color(0xFF2B0B70),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            _cap(narrow.format(w.start.add(Duration(days: i))))
                .characters
                .first,
            style: AppText.body(
              size: 13,
              weight: today ? FontWeight.w800 : FontWeight.w600,
              color: Colors.white.withValues(alpha: today ? 1 : .74),
            ),
          ),
        ],
      );
    }

    return ColourPanel(
      key: const ValueKey('journey-week-goal'),
      colour: ground,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _weekLine(context, w),
            style: AppText.display(
              size: 28,
              weight: FontWeight.w600,
              height: 1.1,
              spacing: -.7,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < 7; i++) ...[
                if (i > 0) const SizedBox(width: 7),
                Expanded(child: day(i)),
              ],
            ],
          ),
          const SizedBox(height: 18),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: l.weekGoalJollies(w.jollies),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: l.weekGoalJollyHow),
              ],
            ),
            style: AppText.body(
              size: 14.5,
              height: 1.4,
              color: Colors.white.withValues(alpha: .84),
            ),
          ),
        ],
      ),
    );
  }
}

/// The subjects' levels in Journey, a row each: a tap opens the subject's
/// path of levels.
class SubjectLevelRows extends StatefulWidget {
  const SubjectLevelRows({super.key, required this.app, this.first});
  final AppState app;

  /// How many stand before See all; null for every one.
  final int? first;

  @override
  State<SubjectLevelRows> createState() => _SubjectLevelRowsState();
}

class _SubjectLevelRowsState extends State<SubjectLevelRows> {
  AppState get app => widget.app;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.p;
    final List<SubjectLevel> every = subjectLevels(app);
    final List<SubjectLevel> levels = _all || widget.first == null
        ? every
        : every.take(widget.first!).toList();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          for (int i = 0; i < levels.length; i++) ...[
            if (i > 0) Container(height: 1, color: p.line),
            _row(context, levels[i], l, p),
          ],
          if (levels.length < every.length) ...[
            Container(height: 1, color: p.line),
            Semantics(
              button: true,
              child: GestureDetector(
                key: const ValueKey('journey-levels-all'),
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _all = true),
                child: SizedBox(
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      l.learnSeeAll,
                      textAlign: TextAlign.center,
                      style: AppText.body(
                        size: 15,
                        weight: FontWeight.w600,
                        color: p.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    SubjectLevel s,
    AppLocalizations l,
    Palette p,
  ) {
    final TopicStyle t = kTopics[s.key]!;
    return GestureDetector(
      key: ValueKey('journey-level-${s.key}'),
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => SubjectPathScreen(app: app, subject: s.key),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            markDisc(t.name, t.color, 36, lip: false),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          l.subjectName(s.key),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(
                            size: 16,
                            weight: FontWeight.w700,
                            color: p.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        tierName(context, s.level),
                        style: AppText.body(size: 14, color: p.inkMuted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: SizedBox(
                      height: 6,
                      child: LinearProgressIndicator(
                        value: titleShare(s),
                        backgroundColor: t.color.withValues(
                          alpha: p.isDark ? 0.18 : 0.16,
                        ),
                        valueColor: AlwaysStoppedAnimation(t.color),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(Icons.chevron_right_rounded, size: 22, color: p.inkFaint),
          ],
        ),
      ),
    );
  }
}

// ====================================================== the evening

/// What rises after the day's cards, in order, each once when it is due:
/// the day's end, a subject's level crossed, "you're answering better",
/// and the week.
abstract final class RetentionEvening {
  static const String _kDayEnd = 'retention.dayEndOn';
  static const String _kImproving = 'retention.improvingShown';
  static const String _kWeekFull = 'retention.weekFullShown';
  static const String _kWeekIntro = 'retention.weekIntroShown';
  static const String _kJollySeen = 'retention.jollySeen';

  static Future<void> _push(BuildContext context, Widget page) =>
      Navigator.of(context).push(
        PageRouteBuilder<void>(
          opaque: true,
          transitionDuration: const Duration(milliseconds: 380),
          pageBuilder: (_, _, _) => page,
          transitionsBuilder: (_, a, _, child) => FadeTransition(
            opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
            child: child,
          ),
        ),
      );

  /// Switched off by the tests that watch the plain shelf for longer than
  /// the evening waits (the points told, then the day's end over them).
  static bool enabled = true;

  static bool _claimed = false;
  static bool _busy = false;

  /// The evening's own chain has started in this sitting: [resume] leaves
  /// it alone until the app is opened again.
  static void claim() => _claimed = true;

  /// A new sitting, for tests that open the app more than once.
  @visibleForTesting
  static void resetForTest() {
    _claimed = false;
    _busy = false;
  }

  /// On opening Today with the day closed, in a sitting that did not finish
  /// it: whatever was left waiting earlier this evening.
  static Future<void> resume(BuildContext context, AppState app) async {
    if (_claimed || _busy || !app.dayClosed) return;
    _claimed = true;
    await run(context, app);
  }

  /// Shows what is due, in order, [RetentionKnobs.mostInARow] at most; anything past that
  /// stays due for the next open.
  static Future<void> run(BuildContext context, AppState app) async {
    if (_busy || !enabled) return;
    _busy = true;
    try {
      await _run(context, app);
    } finally {
      _busy = false;
    }
  }

  /// Whether another of the evening's moments has this evening: the
  /// first finished day (its celebration and the reminder's question),
  /// the reminder sheet, the usage-data card, the parts offer, the first
  /// week's or month's page, the gift or the trial offer, the points or
  /// the streak told, the place asked, or anything already over Today.
  /// The retention screens then stay due for a later open.
  static bool yields(BuildContext context, AppState app) {
    if (app.completedDates.length <= 1 || isFirstDayDone(app)) return true;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return true;
    if (app.shouldAskForPush || ConsentCard.due(app)) return true;
    if (app.partsOfferDue || app.shouldAskForPlace) return true;
    if (app.streakMomentDue) return true;
    if (app.trialOfferedToday || app.firstOfferRoseToday) return true;
    if (lateGiftDue(app) || trialOfferDue(app)) return true;
    return firstOfferDue(app) != null;
  }

  static Future<void> _run(BuildContext context, AppState app) async {
    int left = RetentionKnobs.mostInARow.value;
    if (left == 0) return;
    if (!app.dayClosed || yields(context, app)) return;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final RemoteContext at = _at(app);
    final String today = dateKey(app.today);
    if (!context.mounted) return;
    if (RetentionKnobs.dayEnd.on(at) && prefs.getString(_kDayEnd) != today) {
      await prefs.setString(_kDayEnd, today);
      if (!context.mounted) return;
      await _push(context, DayEndScreen(app: app));
      left--;
    }
    if (!context.mounted || left == 0) return;
    if (RetentionKnobs.subjectUp.on(at) &&
        await SeenLevels.crossed(app) != null) {
      if (!context.mounted) return;
      await SeenLevels.showIfCrossed(context, app);
      left--;
    }
    if (!context.mounted || left == 0) return;
    if (RetentionKnobs.improving.on(at) &&
        !(prefs.getBool(_kImproving) ?? false)) {
      final Improvement? d = improvementOf(app);
      if (d != null) {
        await prefs.setBool(_kImproving, true);
        if (!context.mounted) return;
        await _push(context, ImprovingScreen(app: app, data: d));
        left--;
      }
    }
    if (!context.mounted || left == 0 || !app.weekGoalOn) return;
    final WeekGoal w = app.weekGoal;
    final String week = weekKeyOf(app.today);
    final String lastJolly = app.jollyDays.isEmpty ? '' : app.jollyDays.last;
    final bool intro = !(prefs.getBool(_kWeekIntro) ?? false);
    final bool full = w.full && prefs.getString(_kWeekFull) != week;
    final bool jolly =
        lastJolly.isNotEmpty && prefs.getString(_kJollySeen) != lastJolly;
    if (RetentionKnobs.weekFullOnly.on(at)) {
      if (!full) return;
    } else if (!intro && !full && !jolly) {
      return;
    }
    await prefs.setBool(_kWeekIntro, true);
    if (w.full) await prefs.setString(_kWeekFull, week);
    await prefs.setString(_kJollySeen, lastJolly);
    if (!context.mounted) return;
    await _push(context, WeekGoalScreen(app: app));
  }
}
