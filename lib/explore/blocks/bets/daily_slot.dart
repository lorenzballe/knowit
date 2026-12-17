/// The top slot: the box at the top of Explore (Today's challenge, for every
/// subject) and at the top of each subject's page (Today's three), as the
/// remote document plays it, day by day and subject by subject.
///
/// The `three` section may carry a `slot` (docs/explore/daily.md):
///
/// ```json
/// "slot": {
///   "height": "standard",
///   "picks": [
///     {"subject": "nature", "date": "2026-12-24", "format": "quiz",
///      "ids": ["n1", "n2", "n3", "n4"], "title": {"en": "Christmas four"}},
///     {"subject": "history", "from": "2026-12-26", "until": "2026-12-28",
///      "format": "video", "ids": ["video-eratosthenes"], "height": "hero"},
///     {"subject": "all", "weekdays": [7], "format": "quiz",
///      "cards": [{"id": "a", "opens": "story"}, {"id": "b"}]}
///   ]
/// }
/// ```
///
/// The first pick that matches the page and the day wins. Without one, the
/// build's own: Today's five dealt from the date on Explore for every
/// subject, and on a subject's page three of its cards picked for the
/// reader. Everything here is read defensively: a format, a height or an
/// `opens` this build does not know falls back to the build's own, a card it
/// cannot find is left out, and a build that knows nothing of `slot` passes
/// over it.
library;

import 'package:flutter/widgets.dart';

import '../../../data/explore_mix.dart' show subjectKeyOf;
import '../../../data/pill_bank.dart';
import '../../../data/pills_repository.dart' show dateKey;
import '../../../data/video_cards.dart';
import '../../../models/pill.dart';
import '../../explore_block.dart';
import 'answers.dart' show betUnit;
import 'daily_deal.dart';

/// What the slot holds on a day.
enum SlotFormat {
  /// The day's game: questions answered, locked in and scored (three.dart).
  quiz,

  /// A card, or a few, on a cover: a tap opens them in the deck viewer.
  card,

  /// A card played as a story, full screen, out of its cover.
  story,

  /// A video card, played full screen out of its cover.
  video,

  /// A cover that opens another part of the app: a course, a book, a
  /// subject's page, the courses.
  link,
}

/// How much room the slot takes: [compact] and [standard] are as tall as
/// what they hold; [tall] and [hero] are at least most of the screen, or
/// all of it, the question set larger and balanced in the room, the
/// controls at the foot.
enum SlotHeight { compact, standard, tall, hero }

/// What a tap on a card of the slot opens: the card in the deck viewer, the
/// card played as a story, its film, or the slot's link.
enum SlotOpens { card, story, video, link }

/// Where a `link` goes.
enum SlotLinkKind { course, book, subject, courses }

/// A link's target: `{"course": "<id>"}`, `{"book": "<id>"}`,
/// `{"subject": "<key>"}` or `{"courses": "<subject key or all>"}`.
class SlotLink {
  const SlotLink(this.kind, this.id);

  final SlotLinkKind kind;
  final String id;

  static SlotLink? parse(Object? raw) {
    if (raw is! Map) return null;
    for (final SlotLinkKind k in SlotLinkKind.values) {
      final Object? v = raw[k.name];
      if (v is String && v.isNotEmpty) return SlotLink(k, v);
    }
    return null;
  }
}

T? _enum<T extends Enum>(List<T> values, Object? raw) {
  if (raw is! String) return null;
  for (final T v in values) {
    if (v.name == raw) return v;
  }
  return null;
}

/// A field written per language, or once for all of them.
String? slotText(Map raw, String field, String language) {
  final Object? v = raw[field];
  if (v is String) return v.isEmpty ? null : v;
  if (v is! Map) return null;
  final Object? own = v[language];
  if (own is String && own.isNotEmpty) return own;
  final Object? en = v['en'];
  return en is String && en.isNotEmpty ? en : null;
}

/// The most cards a slot holds.
const int kSlotMost = 8;

/// One pick: for which pages and days, and what the slot holds then.
class SlotPick {
  SlotPick(this.json);

  final Map json;

  /// The format; one this build does not know is null, and the slot falls
  /// back to the build's own day.
  SlotFormat? get format => json.containsKey('format')
      ? _enum(SlotFormat.values, json['format'])
      : SlotFormat.quiz;

  /// Whether the format is one this build knows (or none is said).
  bool get known => format != null;

  SlotHeight? get height => _enum(SlotHeight.values, json['height']);

  /// The cards named, in order, each with what a tap on it opens.
  List<(String, SlotOpens?)> get named {
    final List<(String, SlotOpens?)> out = [];
    final Object? ids = json['ids'];
    if (ids is List) {
      for (final Object? id in ids) {
        if (id is String && id.isNotEmpty) out.add((id, null));
      }
    }
    final Object? cards = json['cards'];
    if (cards is List) {
      for (final Object? c in cards) {
        if (c is Map && c['id'] is String && (c['id'] as String).isNotEmpty) {
          out.add((c['id'] as String, _enum(SlotOpens.values, c['opens'])));
        }
      }
    }
    return out;
  }

  /// How many cards, when the pick says: 1 to [kSlotMost].
  int? get count {
    final Object? raw = json['count'];
    if (raw is! num || raw < 1) return null;
    return raw.toInt().clamp(1, kSlotMost);
  }

  /// The filter cards are dealt through when none are named.
  Map? get filter => json['filter'] is Map ? json['filter'] as Map : null;

  SlotOpens? get opens => _enum(SlotOpens.values, json['opens']);

  SlotLink? get link => SlotLink.parse(json['link']);

  String? text(String field, String language) =>
      slotText(json, field, language);

  /// Names the pick, so a pick changed on the server deals afresh.
  String get signature =>
      (betUnit(json.toString()) * 0xFFFFFFF).round().toRadixString(36);

  /// Whether the pick is for the page of [subject] (a key; null on Explore
  /// for every subject) on [date].
  bool matches(String? subject, DateTime date) {
    final Object? s = json['subject'];
    bool forPage(Object? s) => switch (s) {
      null || '*' => subject != null,
      'all' => subject == null,
      final String key => key == subject,
      _ => false,
    };
    if (s is List ? !s.any(forPage) : !forPage(s)) return false;
    final String day = dateKey(date);
    final Object? on = json['date'];
    if (on is String && on != day) return false;
    if (on is List && !on.contains(day)) return false;
    final Object? from = json['from'];
    if (from is String && day.compareTo(from) < 0) return false;
    final Object? until = json['until'];
    if (until is String && day.compareTo(until) > 0) return false;
    final Object? weekdays = json['weekdays'];
    if (weekdays is List && !weekdays.contains(date.weekday)) return false;
    return true;
  }
}

/// The slot as a section says it.
class DailySlot {
  const DailySlot(this.json);

  final Map json;

  static const DailySlot none = DailySlot({});

  static DailySlot of(ExploreSection section) {
    final Object? raw = section.json['slot'];
    return raw is Map ? DailySlot(raw) : none;
  }

  /// The first pick for the page of [subject] on [date], or null.
  SlotPick? pickFor(String? subject, DateTime date) {
    final Object? picks = json['picks'];
    if (picks is! List) return null;
    for (final Object? p in picks) {
      if (p is! Map) continue;
      final SlotPick pick = SlotPick(p);
      if (pick.matches(subject, date)) return pick;
    }
    return null;
  }

  SlotHeight? get height => _enum(SlotHeight.values, json['height']);

  String? text(String field, String language) =>
      slotText(json, field, language);
}

/// A card the slot can name: one of the bank's, or a video card.
Pill? slotCard(String id, String language) {
  final Pill? p = PillBank.byId(id);
  if (p != null) return p;
  if (videoCardById(id) == null) return null;
  for (final Pill v in videoPills(language)) {
    if (v.id == id) return v;
  }
  return null;
}

/// The cards [pick] holds on the page of [subject] (a key, or null for
/// Explore for every subject), as [format] plays them: the cards it names
/// that are found, of the page's subject on a subject's page, and that a
/// quiz can ask; else dealt through its filter from the subject's own.
/// Empty when it comes to none, and the slot falls back to the build's own.
List<Pill> slotCards(
  SlotPick pick, {
  required String? subject,
  required DateTime date,
  required String language,
  required int defaultCount,
  List<Pill>? bank,
}) {
  final SlotFormat format = pick.format ?? SlotFormat.quiz;
  final bool quiz = format == SlotFormat.quiz;
  bool fits(Pill p) =>
      (subject == null || subjectKeyOf(p) == subject) &&
      (!quiz || dailyKindOf(p) != null) &&
      (format != SlotFormat.video || videoCardOf(p) != null);
  final List<(String, SlotOpens?)> named = pick.named;
  final int most = pick.count ?? (named.isNotEmpty ? kSlotMost : defaultCount);
  if (named.isNotEmpty) {
    final List<Pill> out = [];
    for (final (String id, _) in named) {
      final Pill? p = slotCard(id, language);
      if (p == null || !fits(p) || out.any((o) => o.id == id)) continue;
      out.add(p);
      if (out.length == most) break;
    }
    return out;
  }
  if (format == SlotFormat.video) {
    return [
      for (final Pill p in videoPills(language))
        if (fits(p)) p,
    ].take(most).toList();
  }
  final Map filter = pick.filter ?? const {};
  final Object? kinds = filter['kinds'];
  final Object? difficulty = filter['difficulty'];
  bool through(Pill p) {
    if (kinds is List && !kinds.contains(slotKindOf(p))) return false;
    if (difficulty is String && p.difficulty.name != difficulty) return false;
    if (difficulty is List && !difficulty.contains(p.difficulty.name)) {
      return false;
    }
    return true;
  }

  final List<String> subjects = subject != null
      ? [subject]
      : (filter['subjects'] is List
            ? [
                for (final Object? s in filter['subjects'] as List)
                  if (s is String) s,
              ]
            : const []);
  final List<Pill> out = [];
  if (subjects.isEmpty) {
    // On Explore for every subject with no subjects said: the day's five,
    // through the filter, else the whole bank round the day.
    final List<Pill> all =
        [
          for (final Pill p in bank ?? PillBank.cards)
            if (fits(p) && through(p) && !p.mature) p,
        ]..sort(
          (a, b) =>
              betUnit('slot:${dateKey(date)}:${a.id}')
                  .compareTo(betUnit('slot:${dateKey(date)}:${b.id}')),
        );
    return all.take(most).toList();
  }
  for (int round = 0; out.length < most && round < most; round++) {
    bool added = false;
    for (final String s in subjects) {
      final List<Pill> run = DailyDeal.run(s, date, 40, bank: bank);
      final List<Pill> left = [
        for (final Pill p in run)
          if (through(p) && !out.contains(p)) p,
      ];
      if (left.isNotEmpty) {
        out.add(left.first);
        added = true;
        if (out.length == most) break;
      }
    }
    if (!added) break;
  }
  return out;
}

/// The kind a filter's `kinds` names [p] by: `trueOrFalse`, `pickOne`,
/// `number`, `estimate`.
String slotKindOf(Pill p) => switch (p.challenge) {
  PickOne(:final options)
      when options.length == 2 &&
          options.map((o) => o.toLowerCase()).toSet().containsAll({
            'true',
            'false',
          }) =>
    'trueOrFalse',
  PickOne() => 'pickOne',
  TypeNumber() => 'number',
  Estimate() => 'estimate',
  _ => 'read',
};

/// The slot as it is today on the page in view, handed down the card: its
/// words, its height, and what a tap on each card opens.
class SlotScope extends InheritedWidget {
  const SlotScope({
    super.key,
    required this.slot,
    required this.pick,
    required this.personal,
    required super.child,
  });

  final DailySlot slot;
  final SlotPick? pick;

  /// Whether the cards were picked for this reader, rather than the same
  /// for everyone.
  final bool personal;

  static SlotScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SlotScope>();

  /// A word the pick says, else the slot, else null (the build's own).
  String? text(String field, String language) =>
      pick?.text(field, language) ?? slot.text(field, language);

  SlotHeight get height => pick?.height ?? slot.height ?? SlotHeight.standard;

  /// What a tap on [pill] opens.
  SlotOpens opensFor(Pill pill) {
    for (final (String id, SlotOpens? o) in pick?.named ?? const []) {
      if (id == pill.id && o != null) return o;
    }
    return pick?.opens ?? SlotOpens.card;
  }

  @override
  bool updateShouldNotify(SlotScope old) =>
      old.slot != slot || old.pick != pick || old.personal != personal;
}

/// How tall the slot is at least, on a screen of [context]: nothing for
/// [SlotHeight.compact] and [SlotHeight.standard], which are as tall as
/// what they hold; most of the screen for [SlotHeight.tall]; the whole of
/// it under the status bar for [SlotHeight.hero].
double slotLeast(BuildContext context, SlotHeight height) {
  // The screen's own bars, whatever a SafeArea above took off already.
  final MediaQueryData q = MediaQuery.of(context);
  final EdgeInsets bars = EdgeInsets.fromViewPadding(
    View.of(context).padding,
    View.of(context).devicePixelRatio,
  );
  final double room = q.size.height - bars.top - bars.bottom - 24;
  return switch (height) {
    SlotHeight.compact || SlotHeight.standard => 0,
    SlotHeight.tall => room * 0.66,
    SlotHeight.hero => room - 48,
  };
}
