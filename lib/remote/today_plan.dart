/// Today, from the server: which cards a day's deck holds, in what order,
/// and how each one is shown — the `today` part of the remote document
/// (remote/today.json, docs/REMOTE.md "`today`").
///
/// With nothing said for a day, the day is the reader's own deal, exactly
/// as the build deals it. A day the part names can be played by hand:
///
/// ```json
/// {"days": [
///   {"date": "2026-12-24",
///    "audience": {"languages": ["it"]},
///    "subjects": ["history"],
///    "cards": [
///      {"id": "video-eratosthenes", "present": "video"},
///      {"dealt": true},
///      {"id": "history-xyz", "present": "story"},
///      {"dealt": true, "present": "full"},
///      {"dealt": true}]}]}
/// ```
///
/// A slot is a card of the bank by id, or `{"dealt": true}`: the next card
/// of the reader's own deal. A card's `present` says how it is shown:
///
/// * `card` — the card, as every card is (the default);
/// * `full` — a cover in the deck, and on a tap the card on the whole
///   screen, to be answered and turned there;
/// * `story` — a cover, and on a tap the card played as a story, a beat at
///   a time, full screen (lib/widgets/explore/story_player.dart);
/// * `video` — a cover, and on a tap a film on the whole screen
///   (lib/widgets/video_card.dart): the card's own film when it is a video
///   card, or the one its `film` names. Without a film, `full`.
///
/// A `cover` can say the cover's words: its `title`, its `kicker` (the
/// chip above it) and its `button`, by language.
///
/// Everything is read defensively, and refused a slot at a time: a card
/// this build does not have, or one that is not for this reader, is the
/// next card of their own deal in its place, shown as a card; a mode this
/// build does not know is a card; a day with fewer than [kPlanLeast] slots
/// is filled out from the deal, one with more than [kPlanMost] cut. Keys it
/// has never heard of are passed over. A build from before this part never
/// reads it, and deals as it always did.
library;

import 'package:flutter/foundation.dart';

import '../data/pills_repository.dart' show dateKey;
import '../data/video_cards.dart';
import '../models/pill.dart';
import 'remote.dart';

/// The fewest cards a day played by hand holds.
const int kPlanLeast = 3;

/// The most: the day's five. Much of the app counts the day as five (the
/// read again, Listen, the five as squares), so a day is never longer.
const int kPlanMost = 5;

/// How a card of the day is shown.
enum CardPresent {
  /// As every card is.
  card,

  /// A cover, then the card on the whole screen.
  full,

  /// A cover, then the card played as a story, full screen.
  story,

  /// A cover, then a film, full screen.
  video;

  /// The mode [raw] names, or null for one this build does not know.
  static CardPresent? named(Object? raw) {
    for (final CardPresent m in values) {
      if (m.name == raw) return m;
    }
    return null;
  }
}

/// How one card of the day is shown, and what its cover says.
@immutable
class TodayPresent {
  const TodayPresent(
    this.mode, {
    this.film,
    this.title = const {},
    this.kicker = const {},
    this.button = const {},
  });

  final CardPresent mode;

  /// The film a `video` card plays.
  final VideoCard? film;

  /// The cover's words, by language: in place of the card's question, of
  /// the kind's chip, and of the button's word.
  final Map<String, String> title;
  final Map<String, String> kicker;
  final Map<String, String> button;

  /// Whether the card is shown under a cover.
  bool get covered => mode != CardPresent.card;

  /// The word for [language] in [words]: the language's own, English, or
  /// none.
  static String? wordIn(Map<String, String> words, String language) =>
      words[language] ?? words['en'];

  Map<String, Object?> toJson() => {
    'present': mode.name,
    if (film != null) 'film': filmToJson(film!),
    if (title.isNotEmpty) 'title': title,
    if (kicker.isNotEmpty) 'kicker': kicker,
    if (button.isNotEmpty) 'button': button,
  };

  /// One kept by [toJson], or null for what cannot be read back.
  static TodayPresent? fromJson(Object? raw, {String? cardId}) {
    if (raw is! Map) return null;
    final CardPresent? mode = CardPresent.named(raw['present']);
    if (mode == null) return null;
    final VideoCard? film = filmOf(raw['film'], cardId ?? '', const {});
    if (mode == CardPresent.video && film == null) return null;
    return TodayPresent(
      mode,
      film: film,
      title: _words(raw['title']),
      kicker: _words(raw['kicker']),
      button: _words(raw['button']),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TodayPresent &&
      other.mode == mode &&
      other.film?.id == film?.id &&
      mapEquals(other.title, title) &&
      mapEquals(other.kicker, kicker) &&
      mapEquals(other.button, button);

  @override
  int get hashCode => Object.hash(mode, film?.id);
}

/// Words by language, as a map of strings; anything else in it is passed
/// over.
Map<String, String> _words(Object? raw) => raw is Map
    ? {
        for (final MapEntry<Object?, Object?> e in raw.entries)
          if (e.key is String && e.value is String && '${e.value}'.isNotEmpty)
            e.key! as String: e.value! as String,
      }
    : const {};

/// A film as the part can name it: a video card's id (`"video-…"`), or a
/// film on the site, `{"file", "languages", "seconds", "ground",
/// "posterAt"}`, played as the card [cardId] with [title] as its question.
/// Null for anything this build cannot play.
VideoCard? filmOf(Object? raw, String cardId, Map<String, String> title) {
  if (raw is String) return videoCardById(raw);
  if (raw is! Map) return null;
  final Object? file = raw['file'];
  final Object? languages = raw['languages'];
  final Object? seconds = raw['seconds'];
  if (file is! String || !RegExp(r'^[a-z0-9-]{1,60}$').hasMatch(file)) {
    return null;
  }
  if (languages is! List || languages.isEmpty) return null;
  final List<String> told = [
    for (final Object? l in languages)
      if (l is String && RegExp(r'^[a-z]{2}$').hasMatch(l)) l,
  ];
  if (told.length != languages.length) return null;
  if (seconds is! num || seconds <= 0 || seconds > 600) return null;
  final int? ground = _colour(raw['ground']);
  final Object? at = raw['posterAt'];
  return VideoCard(
    id: cardId,
    subject: '${raw['subject'] ?? ''}',
    title: {...title, ..._words(raw['title'])},
    file: file,
    languages: told,
    length: Duration(milliseconds: (seconds * 1000).round()),
    ground: ground ?? 0xFF10100C,
    posterAt: at is num && at >= 0 && at < seconds
        ? Duration(milliseconds: (at * 1000).round())
        : Duration.zero,
  );
}

/// A film as [filmOf] reads it back.
Object filmToJson(VideoCard film) {
  if (videoCardById(film.id) case final VideoCard known
      when identical(known, film)) {
    return film.id;
  }
  return {
    'file': film.file,
    'languages': film.languages,
    'seconds': film.length.inMilliseconds / 1000,
    'ground': '#${(film.ground & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}',
    'posterAt': film.posterAt.inMilliseconds / 1000,
    'subject': film.subject,
    'title': film.title,
  };
}

int? _colour(Object? raw) {
  if (raw is! String) return null;
  final RegExpMatch? m = RegExp(r'^#([0-9a-fA-F]{6})$').firstMatch(raw);
  if (m == null) return null;
  return 0xFF000000 | int.parse(m.group(1)!, radix: 16);
}

/// One slot of a day played by hand.
@immutable
class PlanSlot {
  const PlanSlot({this.id, this.present, this.raw = const {}});

  /// The card's id; null for the next card of the reader's own deal.
  final String? id;

  /// How it is shown, as the part said it; null for as every card is.
  final CardPresent? present;

  /// The slot as it came, for its film and its cover.
  final Map<Object?, Object?> raw;
}

/// A day of the `today` part, chosen for this reader.
@immutable
class TodayPlan {
  const TodayPlan(this.slots, {this.label});

  final List<PlanSlot> slots;

  /// What the part calls the day, said with the day's start.
  final String? label;

  /// The day the document in use plays by hand for [date], for the reader
  /// [at] measures, who keeps [subjects] (keys) on; null for none.
  ///
  /// The first entry that names the date and lets the reader in wins.
  static TodayPlan? of(
    RemoteConfig config,
    DateTime date,
    RemoteContext at, {
    required Set<String> subjects,
  }) => fromPart(config['today'], date, at, subjects: subjects);

  /// As [of], from the part itself.
  static TodayPlan? fromPart(
    Object? part,
    DateTime date,
    RemoteContext at, {
    required Set<String> subjects,
  }) {
    if (part is! Map) return null;
    final Object? days = part['days'];
    if (days is! List) return null;
    final String day = dateKey(date);
    for (final Object? entry in days) {
      if (entry is! Map) continue;
      if (!_names(entry, day)) continue;
      final Object? wanted = entry['subjects'];
      if (wanted != null) {
        if (wanted is! List || !wanted.any(subjects.contains)) continue;
      }
      if (!Audience.allows(entry['audience'], at, salt: 'today.$day')) {
        continue;
      }
      final Object? cards = entry['cards'];
      if (cards is! List) continue;
      final List<PlanSlot> slots = [for (final Object? c in cards) ?_slot(c)];
      if (slots.isEmpty) continue;
      final Object? label = entry['name'];
      return TodayPlan(slots, label: label is String ? label : null);
    }
    return null;
  }

  static bool _names(Map<Object?, Object?> entry, String day) {
    final Object? one = entry['date'];
    if (one is String && one == day) return true;
    final Object? many = entry['dates'];
    return many is List && many.contains(day);
  }

  static PlanSlot? _slot(Object? raw) {
    if (raw is String) return raw.isEmpty ? null : PlanSlot(id: raw);
    if (raw is! Map) return null;
    final Object? id = raw['id'];
    final CardPresent? present = CardPresent.named(raw['present']);
    if (id is String && id.isNotEmpty) {
      return PlanSlot(id: id, present: present, raw: raw);
    }
    if (raw['dealt'] == true) return PlanSlot(present: present, raw: raw);
    return null;
  }

  /// The day: [dealt], the reader's own deal, played as this plan says.
  ///
  /// [lookup] finds a card by id, and says null for one this build does
  /// not have or that is not for this reader. A slot whose card cannot be
  /// had takes the next dealt card, shown as a card. The deck is never
  /// shorter than [kPlanLeast] nor longer than [kPlanMost], and never holds
  /// a card twice.
  PlannedDay apply(List<Pill> dealt, Pill? Function(String id) lookup) {
    final List<Pill?> placed = [];
    final List<TodayPresent?> shown = [];
    final Set<String> taken = {};
    for (final PlanSlot slot in slots.take(kPlanMost)) {
      final Pill? p = slot.id == null || taken.contains(slot.id)
          ? null
          : lookup(slot.id!);
      if (p == null || taken.contains(p.id)) {
        // Mark the slot for a dealt card. A slot whose own card was
        // missing is shown as a card: its mode was meant for that card.
        placed.add(null);
        shown.add(slot.id == null ? _present(slot, null) : null);
        continue;
      }
      taken.add(p.id);
      placed.add(p);
      shown.add(_present(slot, p));
    }
    while (placed.length < kPlanLeast) {
      placed.add(null);
      shown.add(null);
    }
    final Iterator<Pill> rest = dealt
        .where((p) => !taken.contains(p.id))
        .iterator;
    final List<Pill> cards = [];
    final Map<String, TodayPresent> presents = {};
    for (int i = 0; i < placed.length; i++) {
      Pill? p = placed[i];
      if (p == null) {
        while (rest.moveNext()) {
          if (!taken.contains(rest.current.id)) {
            p = rest.current;
            break;
          }
        }
        if (p == null) continue;
        taken.add(p.id);
      }
      cards.add(p);
      TodayPresent? how = shown[i];
      // A film's mode for a dealt card with no film of its own: full.
      if (how != null && how.mode == CardPresent.video && how.film == null) {
        final VideoCard? own = videoCardOf(p);
        how = own == null
            ? TodayPresent(
                CardPresent.full,
                title: how.title,
                kicker: how.kicker,
                button: how.button,
              )
            : TodayPresent(
                CardPresent.video,
                film: own,
                title: how.title,
                kicker: how.kicker,
                button: how.button,
              );
      }
      if (how != null) presents[p.id] = how;
    }
    return PlannedDay(cards, presents);
  }

  /// How [slot] shows [p] (null: a dealt card, not known yet).
  static TodayPresent? _present(PlanSlot slot, Pill? p) {
    final CardPresent? mode = slot.present;
    final Map<Object?, Object?> cover = slot.raw['cover'] is Map
        ? slot.raw['cover']! as Map<Object?, Object?>
        : const {};
    final Map<String, String> title = _words(cover['title']);
    final Map<String, String> kicker = _words(cover['kicker']);
    final Map<String, String> button = _words(cover['button']);
    // A video card is a film whatever is said of it: it has no card to show.
    final VideoCard? own = p == null ? null : videoCardOf(p);
    if (own != null) {
      return TodayPresent(
        CardPresent.video,
        film: own,
        title: title,
        kicker: kicker,
        button: button,
      );
    }
    if (mode == null) return null;
    if (mode == CardPresent.video) {
      final VideoCard? film = p == null
          ? null
          : filmOf(slot.raw['film'], p.id, {
              'en': p.question,
              p.language: p.question,
            });
      if (p != null && film == null) {
        return TodayPresent(
          CardPresent.full,
          title: title,
          kicker: kicker,
          button: button,
        );
      }
      return TodayPresent(
        CardPresent.video,
        film: film,
        title: title,
        kicker: kicker,
        button: button,
      );
    }
    return TodayPresent(mode, title: title, kicker: kicker, button: button);
  }
}

/// A day played by hand: its cards, and how the ones that are not shown as
/// cards are shown, by id.
@immutable
class PlannedDay {
  const PlannedDay(this.cards, this.presents);

  final List<Pill> cards;
  final Map<String, TodayPresent> presents;
}

/// How each of [deck] is shown on Today: as [planned] says, and otherwise a
/// video card as its film and a card written as a story as a story — so a
/// day nobody played by hand is shown as it always was.
Map<String, TodayPresent> presentsOf(
  List<Pill> deck,
  Map<String, TodayPresent> planned, {
  required bool Function(Pill) isStory,
}) => {
  for (final Pill p in deck)
    if (planned[p.id] case final TodayPresent how)
      p.id: how
    else if (videoCardOf(p) case final VideoCard film)
      p.id: TodayPresent(CardPresent.video, film: film)
    else if (isStory(p))
      p.id: const TodayPresent(CardPresent.story),
};
