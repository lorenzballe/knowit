/// A step that is told, a screen at a time: each has its notch at the top of
/// the page, as many as the document likes, and there can be anything on it.
/// A picture, a headline and a few lines; a figure; somebody's own words; how
/// a whole divides; a card of the app's; a question, asked before the answer
/// is told; what to keep of it all.
///
/// The document writes every one (`remote/steps.json`, docs/REMOTE.md,
/// "Steps that are told"): their number, their order, their words, their
/// pictures and their colours change without a build. The questions a
/// chapter ends on are written there too ([asksOf]), under the chapter's own
/// name.
library;

import 'package:flutter/foundation.dart' show immutable;

import '../data/pill_bank.dart';
import '../explore/blocks/core/daily_card_block.dart' show wordsOf;
import '../models/pill.dart';

/// A question on a screen, and its answers.
@immutable
class StoryAsk {
  const StoryAsk({
    required this.question,
    this.then,
    required this.answers,
    required this.right,
    this.why,
    this.source,
  });

  final String question;

  /// What it goes on to ask, on lines of its own: "Now add one at $470. How
  /// many still take the $170 one?"
  final String? then;
  final List<String> answers;

  /// Which of [answers] it is.
  final int right;

  /// Why, told where it was asked. Null, the screen after it tells.
  final String? why;
  final String? source;
}

/// A part of a whole: what it is, what is said of it, and how much of 100.
typedef StoryPart = ({String label, String value, double share, bool lit});

/// A picture of a screen's: only light, to be given the chapter's colour, or
/// in its [own]; and the one for the day, where it has another.
typedef StoryPicture = ({String ref, String? light, bool own});

@immutable
class StoryScreen {
  const StoryScreen({
    this.kicker,
    this.title,
    this.yes,
    this.no,
    this.text = const [],
    this.figure,
    this.quote,
    this.by,
    this.picture,
    this.art,
    this.parts = const [],
    this.points = const [],
    this.card,
    this.ask,
    this.source,
    this.go,
    this.coloured = false,
  });

  /// A small line over the title.
  final String? kicker;
  final String? title;

  /// The title after a question, for who had it right and for who had not.
  final String? yes, no;

  /// Its paragraphs.
  final List<String> text;

  /// A number, or a word, as large as the page takes.
  final String? figure;

  /// Somebody's own words, and whose they are.
  final String? quote, by;
  final StoryPicture? picture;

  /// A drawing written in the document itself, as an SVG.
  final String? art;
  final List<StoryPart> parts;

  /// What to keep, one under the other.
  final List<String> points;

  /// A card of the app's, to be turned where it is.
  final Pill? card;
  final StoryAsk? ask;

  /// Where what it says can be checked.
  final String? source;

  /// What its button says; null, that it goes on.
  final String? go;

  /// Whether all of it is in the chapter's colour.
  final bool coloured;

  /// How many words there are to read on it.
  int get words {
    int n = 0;
    for (final String? said in [
      title ?? yes ?? no,
      ...text,
      quote,
      ...points,
      ask?.question,
      ask?.then,
      ...?ask?.answers,
    ]) {
      n += said?.split(' ').length ?? 0;
    }
    return n;
  }

  /// How long it takes: two hundred words a minute, a breath at each screen,
  /// and a longer one before an answer or a card.
  int get seconds =>
      words * 60 ~/ 200 + (ask != null ? 10 : 4) + (card != null ? 20 : 0);
}

/// The screens of [raw], a step as the document writes it, or null where one
/// of them cannot be taken: a story with a hole in it is told by another
/// step.
List<StoryScreen>? readScreens(Object? raw, String language) {
  if (raw is! List || raw.isEmpty) return null;
  final List<StoryScreen> out = [
    for (final Object? one in raw) ?_screen(one, language),
  ];
  return out.length == raw.length ? out : null;
}

/// The screens of a short read (`kind: read`), which the document writes as
/// `pages`: each is a screen, and so is what one goes on to say (`more`);
/// what it asks (`asks`) stands `before` the page that tells; the last page,
/// where it comes down to something to do, wears the chapter's colour, unless
/// it says otherwise; and what there is to keep (`points`) closes it. Null
/// where one of its pages cannot be taken.
List<StoryScreen>? readPages(Map<Object?, Object?> raw, String language) {
  final Object? pages = raw['pages'], asks = raw['asks'];
  if (pages is! List || pages.length < 2) return null;
  final List<StoryScreen> out = [];
  for (final (int i, Object? page) in pages.indexed) {
    if (page is! Map) return null;
    if (asks is List) {
      for (final Object? a in asks) {
        if (a is! Map || a['before'] != i + 1) continue;
        if (readAsk(a, language) case final StoryAsk ask) {
          out.add(StoryScreen(ask: ask));
        }
      }
    }
    final bool last = i == pages.length - 1;
    final StoryScreen? screen = _screen({
      if (last) ...{'coloured': true, 'source': raw['source']},
      ...page,
    }, language);
    if (screen == null) return null;
    out.add(screen);
    if (_lines(page['more'], language) case final List<String> more
        when more.isNotEmpty) {
      out.add(StoryScreen(text: more, coloured: screen.coloured));
    }
  }
  final List<String> points = _lines(raw['points'], language);
  if (points.isNotEmpty) out.add(StoryScreen(points: points));
  return out;
}

StoryScreen? _screen(Object? raw, String language) {
  if (raw is! Map) return null;
  String? say(String key) => _said(raw[key], language);
  final Object? asked = raw['ask'];
  final StoryAsk? ask = readAsk(asked, language);
  final Object? card = raw['card'];
  final Pill? pill = card is String ? PillBank.byId(card) : null;
  // A question or a card that is there and cannot be shown is a hole.
  if (asked != null && ask == null || card != null && pill == null) return null;
  final StoryScreen screen = StoryScreen(
    kicker: say('kicker'),
    title: say('title'),
    yes: say('yes'),
    no: say('no'),
    text: _lines(raw['text'], language),
    figure: say('figure'),
    quote: say('quote'),
    by: say('by'),
    picture: pictureOf(raw),
    art: switch (raw['art']) {
      final String svg when svg.startsWith('<svg') => svg,
      _ => null,
    },
    parts: [
      if (raw['parts'] case final List<Object?> parts)
        for (final Object? p in parts) ?_part(p, language),
    ],
    points: _lines(raw['points'], language),
    card: pill,
    ask: ask,
    source: say('source'),
    go: say('go'),
    coloured: raw['coloured'] == true,
  );
  return screen.words == 0 &&
          screen.figure == null &&
          screen.picture == null &&
          screen.art == null &&
          pill == null
      ? null
      : screen;
}

/// What [raw] says in [language], a number kept by its unit: no line ends in
/// "140" and leaves the "°C" to the next.
String? _said(Object? raw, String language) => wordsOf(
  raw,
  language,
)?.replaceAllMapped(_unit, (m) => '${m[1]}\u00a0${m[2]}');

final RegExp _unit = RegExp(
  r'(\d) (°[CF]|[ckm]?m|[km]?g|lb|million|billion|trillion)(?![A-Za-z])',
);

/// One paragraph or several.
List<String> _lines(Object? raw, String language) => [
  if (raw is List)
    for (final Object? one in raw) ?_said(one, language)
  else
    ?_said(raw, language),
];

/// `["$170 camera", "22%", 22, true]`.
StoryPart? _part(Object? raw, String language) {
  if (raw is! List || raw.length < 3 || raw[2] is! num) return null;
  final String? label = _said(raw[0], language);
  final String? value = _said(raw[1], language);
  return label == null || value == null
      ? null
      : (
          label: label,
          value: value,
          share: ((raw[2]! as num) / 100).clamp(0, 1).toDouble(),
          lit: raw.length > 3 && raw[3] == true,
        );
}

/// A question as the document writes it, or null for anything this build
/// cannot ask.
StoryAsk? readAsk(Object? raw, String language) {
  if (raw is! Map) return null;
  final String? question = _said(raw['question'], language);
  final Object? list = raw['answers'], right = raw['right'];
  if (question == null || list is! List || right is! int) return null;
  final List<String> answers = [
    for (final Object? a in list) ?_said(a, language),
  ];
  if (answers.length != list.length ||
      answers.length < 2 ||
      answers.length > 4 ||
      right < 0 ||
      right >= answers.length) {
    return null;
  }
  return StoryAsk(
    question: question,
    then: _said(raw['then'], language),
    answers: answers,
    right: right,
    why: _said(raw['why'], language),
    source: _said(raw['source'], language),
  );
}

/// The picture of a screen as the document names it: `picture`, `light` for
/// the day's where it has another, and `own` where it is in its own colours.
/// The ones made for the steps and the signs are only light.
StoryPicture? pictureOf(Map<Object?, Object?> raw) {
  final String? ref = pictureRef(raw['picture']);
  return ref == null
      ? null
      : (
          ref: ref,
          light: pictureRef(raw['light']),
          own:
              raw['own'] == true ||
              !(ref.startsWith('steps/') || ref.startsWith('signs/')),
        );
}

/// Any picture of the site's folder of them, or null for anything else.
String? pictureRef(Object? raw) =>
    raw is String && _picture.hasMatch(raw) ? raw : null;

final RegExp _picture = RegExp(r'^[a-z0-9-]+(/[a-z0-9-]+)+\.webp$');

/// Every picture that [steps], the document's part of them, shows.
Iterable<String> storyPictures(Map<String, Object?> steps) sync* {
  if (steps['steps'] case final Map<Object?, Object?> all) {
    for (final Object? step in all.values) {
      if (step is! Map) continue;
      final Object? screens = step['screens'] ?? step['pages'];
      if (screens is! List) continue;
      for (final Object? s in screens) {
        if (s is Map)
          yield* [?pictureRef(s['picture']), ?pictureRef(s['light'])];
      }
    }
  }
}
