/// The pieces Explore is built from, and what each one is given to build
/// itself.
///
/// Explore is a list of sections, each drawn by a block. The list comes
/// from the server (the `explore` part of the remote document, see
/// docs/REMOTE.md) or, when the server says nothing, from the build's own
/// list; the engine reads it, aims each section at its audience, and asks
/// the section's block to draw it. A block never reaches into the Explore
/// screen: everything it may do — find its cards, open one, record an
/// answer, say what it showed — goes through the [ExploreHost] it is
/// handed, which is what lets the same block sit anywhere in the list, and
/// lets a test hand it a fake one.
///
/// The blocks themselves live in `lib/explore/blocks/`, one file per family,
/// and are listed in `lib/explore/catalogue.dart`.
library;

import 'package:flutter/widgets.dart';

import '../models/pill.dart';
import '../state/app_state.dart';

/// One section of Explore, as the remote document or the build's own list
/// gives it: which block draws it, and whatever that block reads.
@immutable
class ExploreSection {
  /// The section's own name: what its cards are noted under, and what tells
  /// two sections drawn by the same block apart.
  final String id;

  /// The block that draws it.
  final String block;

  /// Everything the section says, as it came. Each block reads its own
  /// fields from here, defensively.
  final Map<String, Object?> json;

  const ExploreSection({
    required this.id,
    required this.block,
    this.json = const {},
  });

  /// Reads a section. Throws [FormatException] on one without an id or a
  /// block, which the engine then leaves out.
  factory ExploreSection.fromJson(Map<String, Object?> json) {
    final Object? id = json['id'];
    final Object? block = json['block'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('a section has an id');
    }
    if (block is! String || block.isEmpty) {
      throw FormatException('section $id has no block');
    }
    return ExploreSection(id: id, block: block, json: json);
  }

  /// A field written per language — `{"en": "…", "it": "…"}` — or as one
  /// plain string for every language: the reader's language, English when
  /// it has none, null when the section says nothing.
  String? text(String field, String language) {
    final Object? raw = json[field];
    if (raw is String) return raw.isEmpty ? null : raw;
    if (raw is! Map) return null;
    final Object? own = raw[language];
    if (own is String && own.isNotEmpty) return own;
    final Object? english = raw['en'];
    return english is String && english.isNotEmpty ? english : null;
  }

  /// The section's title, when the document gives one; otherwise the block
  /// uses its own.
  String? title(String language) => text('title', language);

  /// The line under the title, likewise; none where the section is [quiet].
  String? subtitle(String language) =>
      quiet ? null : text('subtitle', language);

  /// Whether it stands under its name alone (`"quiet": true`): a grey line
  /// under every name of a page says little and makes it a fifth longer.
  /// Builds that do not read it go on showing the line.
  bool get quiet => json['quiet'] == true;

  /// Where the section's cards come from (see [ExploreHost.cardsFor]).
  Object? get source => json['source'];

  /// The size of its tiles, in the block's own words: `xs` … `xl`, and so
  /// on.
  String? get size => _string('size');

  /// How it looks beyond its size: colours, tone, density — each block says
  /// which keys it reads.
  Map<String, Object?> get style {
    final Object? raw = json['style'];
    return raw is Map<String, Object?> ? raw : const {};
  }

  /// The most cards it shows.
  int? get limit {
    final Object? raw = json['limit'];
    return raw is num && raw > 0 ? raw.toInt() : null;
  }

  /// Who it is for, and when (Audience.allows in lib/remote/remote.dart).
  Object? get audience => json['audience'];

  /// Whether it is drawn on a subject's page too, when the section says:
  /// `"subjectPages": false` keeps it to Explore for every subject. Null
  /// leaves it to the block ([ExploreBlock.onSubjectPages]).
  bool? get subjectPages => get<bool>('subjectPages');

  /// The block that took this section's place: a build that knows it
  /// leaves this section out, and draws that block's section instead. A
  /// build from before reads no such field and keeps the section, so a
  /// new block never takes an old one away from builds that cannot draw
  /// it (the `paths` and `courses` rows, replaced by `learn`).
  ///
  /// One name takes its place everywhere; `{"all": "…", "subject": "…"}`
  /// takes it on Explore for every subject, or on a subject's page
  /// ([subjectPage]), alone: the line of the day stands on the first and
  /// gives way to the subject's path on the second. A build that knows one
  /// name only reads nothing there, and keeps the section.
  String? replacedBy({required bool subjectPage}) {
    final Object? raw = json['replacedBy'];
    final Object? by = raw is Map ? raw[subjectPage ? 'subject' : 'all'] : raw;
    return by is String && by.isNotEmpty ? by : null;
  }

  /// A field of the type the block expects, or null.
  T? get<T>(String key) {
    final Object? raw = json[key];
    return raw is T ? raw : null;
  }

  String? _string(String key) {
    final Object? raw = json[key];
    return raw is String && raw.isNotEmpty ? raw : null;
  }
}

/// A page of Explore of its own, with its chip in the row at the top: the
/// chip stays lit and the page changes under it, as with a subject's. Books
/// & courses is one; the document can give others, or none.
@immutable
class ExplorePage {
  const ExplorePage({
    required this.id,
    required this.sections,
    this.json = const {},
  });

  /// Its name: what [ExploreHost.page] and a door of the row know it by.
  final String id;

  /// Its sections, in order, read as Explore's own are.
  final List<ExploreSection> sections;

  /// Everything the page says, as it came.
  final Map<String, Object?> json;

  /// What its chip says, in [language], when the document gives it.
  String? title(String language) =>
      ExploreSection(id: id, block: 'page', json: json).title(language);

  /// The line it opens with, in [language]: what its first section says.
  String? line(String language) => sections.firstOrNull?.text('line', language);

  /// What a search finds it by besides its [title], in [language] and in
  /// English (`find`, by language).
  List<String> find(String language) => switch (json['find']) {
    final Map<Object?, Object?> by => [
      for (final String l in {language, 'en'})
        if (by[l] case final List<Object?> words) ...words.whereType<String>(),
    ],
    _ => const [],
  };

  /// The mark on its chip, by name.
  String? get icon {
    final Object? raw = json['icon'];
    return raw is String ? raw : null;
  }

  /// Who it is for, and when.
  Object? get audience => json['audience'];
}

/// What Explore hands a block: the reader, the cards, and every way a shelf
/// passes a card on. The Explore screen is the real one; tests and cameras
/// use a fake.
abstract class ExploreHost {
  /// The reader's state: what they read, saved, answered, their plan.
  AppState get app;

  /// The language Explore is shown in: `en`, `it`, …
  String get language;

  /// The subject Explore is narrowed to by its chips, or null for all.
  String? get subject;

  /// The page of its own Explore stands on (`explore.pages`: Books &
  /// courses), or null on Explore itself, for all or for a [subject].
  String? get page;

  /// The cards [section] asks for through its `source`, in order, at most
  /// [limit] (the section's own `limit` when it has one), already narrowed
  /// to [subject]. Empty when there are none, and the block then usually
  /// has nothing to show.
  List<Pill> cardsFor(ExploreSection section, {int? limit});

  /// Whether the reader has read [pill].
  bool isRead(Pill pill);

  /// Opens [pill] the way every shelf does: the deck viewer over the tabs,
  /// the rest of [shelf] a swipe away, the card counted as read.
  void open(ExploreSection section, List<Pill> shelf, Pill pill);

  /// Reads a game's own [cards] back from its result — "See the why", a
  /// card tapped on the result of the day's challenge, of a round of bets,
  /// of a game played on its screen — from [pill], in the order they were
  /// played. Unlike [open], nothing is dealt after them: the viewer counts
  /// them out of how many ("2/5") and ends on the card that says they are
  /// done, as a round does. Each answered card shows on its face what the
  /// reader said and what was right.
  void review(ExploreSection section, List<Pill> cards, Pill pill);

  /// A true story played full screen out of the tile at [from].
  void playStory(
    ExploreSection section,
    List<Pill> shelf,
    Pill pill,
    Rect? from,
  );

  /// An answer given on the shelf itself, recorded as the card would record
  /// it, and the card counted as read.
  Future<void> commit(Pill pill, String response);

  /// A side taken on a debate from the shelf, and how sure, 0 to 100.
  Future<void> lean(Pill pill, int side, int confidence);

  /// A card [section] showed: counted once, for the shelf's own numbers.
  void seen(ExploreSection section, Pill pill);

  /// Wraps a section so Explore can tell when it is on screen, and how far
  /// down the reader went.
  Widget watch(ExploreSection section, Widget child);

  /// The Astute+ plans, opened from [from] (a paywall source).
  void openPlans(String from);

  /// Narrows Explore to [subject], as its chip does.
  void openSubject(String subject);

  /// Puts Explore on its page named [page], as that page's chip does.
  void openPage(String page);

  /// Takes the reader to Today, the tab with the day's five: where a panel
  /// that counts the day's cards sends a tap.
  void openToday();

  /// Shows [section] alone, on a page of its own over Explore, drawn by the
  /// engine for this same host: a game picked from a row of games is played
  /// there, with the room a game needs, rather than somewhere down a page
  /// it may not be on.
  void openSection(ExploreSection section);

  /// Shows [route], a screen [section] draws for itself over Explore — a
  /// game played on the whole screen, its tile flying open into it — and
  /// counts it as a page opened from the section, as [openSection] does.
  void openScreen(ExploreSection section, Route<void> route);

  /// Notes something a reader did in a section that the app has no other
  /// record of — a reaction, a bet, a stance — under [event], with [facts].
  void note(ExploreSection section, String event, Map<String, Object?> facts);
}

/// A block whose section, standing last on the page, goes on for as long as
/// the reader scrolls: the engine draws it as a sliver of its own after the
/// other sections, rather than as one more of them ([ExploreSliver]).
abstract interface class EndlessBlock {
  /// [section] as a sliver.
  Widget sliver(BuildContext context, ExploreHost host, ExploreSection section);
}

/// One kind of section.
abstract class ExploreBlock {
  const ExploreBlock();

  /// The `block` the document names it by.
  String get name;

  /// Draws [section], or returns null when there is nothing to show — no
  /// cards for it, nothing for this reader — and Explore leaves it out
  /// altogether, title and all.
  Widget? build(BuildContext context, ExploreHost host, ExploreSection section);

  /// Whether the block is also drawn on a subject's page, Explore narrowed
  /// by a chip: a shelf of cards is, narrowed to the subject; what is one
  /// thing for every reader and every subject (the day's challenge, the
  /// challenges, the reader's subjects) is not, since on Sport it is no
  /// more about Sport than on Nature. A section says otherwise with
  /// `subjectPages`.
  bool get onSubjectPages => true;
}
