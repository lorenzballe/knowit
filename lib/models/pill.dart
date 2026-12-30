import 'package:flutter/material.dart';

import '../data/topics.dart' show DayGround, TopicStyle, changedTopic;

import 'package:intl/intl.dart' show NumberFormat;

import 'diagram.dart';
import 'place.dart';
import 'scene.dart';

export 'diagram.dart';
export 'scene.dart';

/// What a card asks of the reader before it will turn over.
///
/// Modelled as a sealed hierarchy rather than a kind flag with a drawer of
/// nullable fields: a card either asks nothing, asks you to pick, or asks you
/// to work out a number, and each of those carries exactly the data it needs.
/// Adding a new way to ask means a new subclass, and the switches that render
/// and grade cards stop compiling until they handle it.
sealed class Challenge {
  const Challenge();

  /// Whether [response] — the raw string the reader committed to — is right.
  bool accepts(String response);

  /// Whether being right is even a thing here. A debate card asks the reader
  /// to take a side; scoring that would be telling them their opinion is
  /// wrong. Ungraded cards stay out of the tally entirely.
  bool get isGraded => true;

  /// How the reader's own answer should read back to them on the reveal.
  String describe(String response) => response;
}

/// Nothing to answer. Turn it over and read.
class NoChallenge extends Challenge {
  const NoChallenge();

  @override
  bool accepts(String response) => false;

  @override
  bool get isGraded => false;
}

/// Pick one of the options. The response is the option's index.
class PickOne extends Challenge {
  final List<String> options;
  final int correct;

  const PickOne({required this.options, required this.correct});

  int? _index(String response) => int.tryParse(response);

  @override
  bool accepts(String response) => _index(response) == correct;

  @override
  String describe(String response) {
    final i = _index(response);
    return (i != null && i >= 0 && i < options.length) ? options[i] : response;
  }

  String get correctOption => options[correct];
}

/// Work it out and type the number — the shape a competition problem takes.
class TypeNumber extends Challenge {
  final num answer;

  /// What the number counts, for the reveal: "days", "handshakes".
  final String unit;

  /// Allowed slack, for the rare answer that is not a whole number.
  final num tolerance;

  const TypeNumber({required this.answer, this.unit = '', this.tolerance = 0});

  /// Reads a kept answer, tolerating spaces and either decimal separator.
  ///
  /// What the reader types is put into plain form by [read] before it is
  /// kept, so this only meets the plain form, and the answers kept before
  /// there was a [read].
  static num? parse(String response) {
    final cleaned = response.trim().replaceAll(' ', '').replaceAll(',', '.');
    return cleaned.isEmpty ? null : num.tryParse(cleaned);
  }

  /// What the reader typed, read the way their language writes numbers,
  /// in the plain form an answer is kept in; null when it is no number.
  ///
  /// "9,455" is nine thousand four hundred and fifty-five in English and
  /// nine point four five five in Italian, which writes the first "9.455".
  /// Reading every comma as a decimal point marked an English reader who
  /// was right as wrong. So the language's own decimal mark is a decimal
  /// mark; the other one groups thousands where three digits follow it,
  /// and is a decimal point where they do not ("0,5" typed anywhere is a
  /// half). A mark written twice, or both marks together, can only mean
  /// one thing. Spaces of any width group thousands, as French does.
  static String? read(String typed, {required String locale}) {
    String s = typed.trim().replaceAll(RegExp(r"[\s'’]"), '');
    String sign = '';
    if (s.startsWith('-') || s.startsWith('−')) {
      sign = '-';
      s = s.substring(1);
    } else if (s.startsWith('+')) {
      s = s.substring(1);
    }
    if (!RegExp(r'^[\d.,]*\d[\d.,]*$').hasMatch(s)) return null;
    final String point = _decimalMark(locale);
    bool grouped(String digits, String mark) =>
        RegExp('^\\d{1,3}(${RegExp.escape(mark)}\\d{3})+\$').hasMatch(digits);

    String whole = s;
    String fraction = '';
    final bool dots = s.contains('.');
    final bool commas = s.contains(',');
    if (dots && commas) {
      // Both: the one written last is the decimal point.
      final String last = s.lastIndexOf('.') > s.lastIndexOf(',') ? '.' : ',';
      final String group = last == '.' ? ',' : '.';
      final List<String> parts = s.split(last);
      if (parts.length != 2 || !grouped(parts[0], group)) return null;
      whole = parts[0].replaceAll(group, '');
      fraction = parts[1];
    } else if (dots || commas) {
      final String mark = dots ? '.' : ',';
      final List<String> parts = s.split(mark);
      if (parts.length > 2) {
        if (!grouped(s, mark)) return null;
        whole = s.replaceAll(mark, '');
      } else if (mark != point &&
          parts[1].length == 3 &&
          parts[0].isNotEmpty &&
          parts[0].length <= 3) {
        whole = parts[0] + parts[1];
      } else {
        whole = parts[0];
        fraction = parts[1];
      }
    }
    if (whole.isEmpty) whole = '0';
    final String plain = fraction.isEmpty
        ? '$sign$whole'
        : '$sign$whole.$fraction';
    return num.tryParse(plain) == null ? null : plain;
  }

  /// The decimal mark [locale] writes: a comma across most of Europe, a
  /// point in English and in Chinese, Japanese and Korean.
  static String _decimalMark(String locale) {
    try {
      return NumberFormat.decimalPattern(locale).symbols.DECIMAL_SEP;
    } catch (_) {
      return '.';
    }
  }

  @override
  bool accepts(String response) {
    final given = parse(response);
    if (given == null) return false;
    return (given - answer).abs() <= tolerance;
  }

  String get answerLabel => unit.isEmpty ? '$answer' : '$answer $unit';
}

/// Work out roughly how big something is. Being close is the skill — a Fermi
/// estimate is judged on order of magnitude, not on hitting the number.
class Estimate extends Challenge {
  final num answer;
  final String unit;

  /// Anything between answer/[withinFactor] and answer×[withinFactor] counts.
  final num withinFactor;

  const Estimate({required this.answer, this.unit = '', this.withinFactor = 3});

  @override
  bool accepts(String response) {
    final given = TypeNumber.parse(response);
    if (given == null || given <= 0) return false;
    return given >= answer / withinFactor && given <= answer * withinFactor;
  }

  String get answerLabel => unit.isEmpty ? '$answer' : '$answer $unit';

  /// The least that counted as close enough, for the reveal.
  int get low => (answer / withinFactor).round();

  /// The most that counted as close enough, for the reveal.
  int get high => (answer * withinFactor).round();
}

/// Take a side. There is no right answer — the point is to commit, then meet
/// the strongest version of the case against you.
class TakeASide extends Challenge {
  final List<String> positions;

  const TakeASide({required this.positions});

  @override
  bool accepts(String response) => false;

  @override
  bool get isGraded => false;

  @override
  String describe(String response) {
    final i = int.tryParse(response);
    return (i != null && i >= 0 && i < positions.length)
        ? positions[i]
        : response;
  }
}

/// Asked and marked by the card's own page: a free card (see [WebFace]),
/// whose answer can be anything the page makes of it — a pin dropped on a
/// map, chips stacked on a table, a line drawn — which only the page can
/// tell right from wrong.
///
/// So the page says both, what the reader did and whether it was right,
/// and the two are kept together as the response. The card can then be
/// marked again without its page: on its back, on the journey, when it
/// comes back for review, on a phone that cannot show the page at all.
class PageJudged extends Challenge {
  /// Whether the page says right or wrong. A page that asks for a guess
  /// with nothing right about it is not marked, as a debate is not.
  final bool graded;

  const PageJudged({this.graded = true});

  /// The response a page's answer is kept as: what the reader said, after
  /// `1|` when it was right, `0|` when it was wrong, `-|` when nothing is.
  static String encode(String choice, bool? correct) =>
      '${correct == null ? '-' : (correct ? '1' : '0')}|$choice';

  @override
  bool accepts(String response) => graded && response.startsWith('1|');

  @override
  bool get isGraded => graded;

  @override
  String describe(String response) => response.length > 1 && response[1] == '|'
      ? response.substring(2)
      : response;
}

/// What the reader committed to: the answer, and how sure they were.
///
/// Confidence is the whole point of calibration — being right matters less
/// than knowing how likely you are to be right. Null where the card never
/// asked, so old answers and debate cards stay valid.
class Answer {
  final String response;
  final int? confidence;

  /// On an ungraded card, the line the reader wrote before they were shown
  /// the other side. Committing to a reason first is what makes the
  /// counter-argument land instead of being explained away on sight.
  final String? reason;

  /// How far up the review ladder this card has climbed. A wrong answer
  /// knocks it back to the bottom.
  final int stage;

  /// The day this card comes back, as a date key. Null once it has been
  /// answered right often enough to retire.
  final String? dueOn;

  const Answer(
    this.response, {
    this.confidence,
    this.reason,
    this.stage = 0,
    this.dueOn,
  });

  bool get hasReason => (reason ?? '').trim().isNotEmpty;

  Answer copyWith({
    String? response,
    int? confidence,
    String? reason,
    int? stage,
    String? dueOn,
    bool clearDue = false,
  }) => Answer(
    response ?? this.response,
    confidence: confidence ?? this.confidence,
    reason: reason ?? this.reason,
    stage: stage ?? this.stage,
    dueOn: clearDue ? null : (dueOn ?? this.dueOn),
  );

  Map<String, dynamic> toJson() => {
    'r': response,
    if (confidence != null) 'c': confidence,
    if (hasReason) 'w': reason,
    if (stage != 0) 's': stage,
    if (dueOn != null) 'd': dueOn,
  };

  static Answer? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final response = raw['r'];
    if (response is! String) return null;
    final confidence = raw['c'];
    final reason = raw['w'];
    final stage = raw['s'];
    final due = raw['d'];
    return Answer(
      response,
      confidence: confidence is int ? confidence : null,
      reason: reason is String ? reason : null,
      stage: stage is int ? stage : 0,
      dueOn: due is String ? due : null,
    );
  }
}

/// One judgement the reader made, kept for as long as the app lives.
///
/// Calibration is a track record, not a property of a card: answering the
/// same card again months later is another data point, not a correction of
/// the first. So judgements are appended, never rewritten.
class Judgement {
  /// How sure the reader said they were, 50 to 90; null where they were
  /// not asked — how sure is asked on some cards, by chance, and right or
  /// wrong is kept on every one, for the levels and the subjects.
  final int? confidence;
  final bool correct;

  /// The card it was made on, and the day it was made, as a date key.
  ///
  /// Both are missing on judgements recorded before the app kept them: a
  /// run of confidences is enough to say how calibrated somebody is, but
  /// not which card they were sure and wrong about, nor whether that was
  /// this week. Everything that reads them treats absent as unknown rather
  /// than as a reason to throw the judgement away.
  final String? pillId;
  final String? on;

  const Judgement(
    this.confidence, {
    required this.correct,
    this.pillId,
    this.on,
  });

  Map<String, dynamic> toJson() => {
    'c': confidence,
    'k': correct,
    if (pillId != null) 'p': pillId,
    if (on != null) 'd': on,
  };

  static Judgement? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final confidence = raw['c'];
    final correct = raw['k'];
    if ((confidence != null && confidence is! int) || correct is! bool) {
      return null;
    }
    final pill = raw['p'];
    final on = raw['d'];
    return Judgement(
      confidence as int?,
      correct: correct,
      pillId: pill is String ? pill : null,
      on: on is String ? on : null,
    );
  }
}

/// How long a card waits before it comes back, once it has been got right
/// that many times in a row. Past the end of the ladder it retires.
const List<int> kReviewLadder = [2, 7, 21];

/// The confidence levels the app offers. Five is enough to see a pattern
/// without turning every card into a form.
const List<int> kConfidenceLevels = [50, 60, 70, 80, 90];

/// Whether a card asks how sure the reader is, this time.
///
/// A card that gives no odds ([Pill.sureOdds] null) asks always, as every
/// card did. One that gives odds asks that share of the time, drawn for this
/// reader, this card and this day: the same all day however often the card
/// is opened, and not the same for two readers, so the answers given with a
/// confidence and the ones given without can be compared card by card.
abstract final class SureAsk {
  /// This install's own draw, set once the app has read it (AppState.init).
  static String seed = '';

  /// Whether [pill] asks how sure every time today, whatever odds it gives:
  /// a card of a new reader's opening days, whose first answers are what
  /// the calibration record starts from (AppState.init sets it).
  static bool Function(Pill pill) always = _never;
  static bool _never(Pill _) => false;

  /// The most, out of a hundred, a card asks how sure: a hundred, as built
  /// (`cards.surePct`, handed over by AppState.init). It lowers the odds of
  /// the cards that give none, and never raises a card's own; not on the
  /// days [always] asks.
  static int Function() most = _hundred;
  static int _hundred() => 100;

  static bool of(Pill pill, {DateTime? on}) {
    if (!pill.isGraded) return false;
    if (always(pill)) return true;
    final double own = pill.sureOdds ?? 1, cap = most() / 100;
    final double odds = own < cap ? own : cap;
    if (odds >= 1) return true;
    if (odds <= 0) return false;
    final DateTime d = on ?? DateTime.now();
    return unit('$seed|${pill.id}|${d.year}-${d.month}-${d.day}') < odds;
  }

  /// A number from 0 up to 1 that [text] always gives. Kept under 2^53 at
  /// every step, so the app on the web draws what the phone does.
  static double unit(String text) {
    const int prime = 4294967291;
    var h = 2166136261;
    for (final int c in text.codeUnits) {
      h = (h * 131 + c) % prime;
    }
    h = (h * 2654435 + 1013904223) % prime;
    return h / prime;
  }
}

/// A video a card's story is told in at more length: where it is, and who
/// made it, with where and when ("Geopop (YouTube, 2018)").
@immutable
class PillWatch {
  const PillWatch({required this.url, required this.by});

  final String url;
  final String by;

  /// Read from the bank's `{"url": …, "by": …}`; null for anything else,
  /// or for an address that is not a secure page.
  static PillWatch? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final Object? url = raw['url'], by = raw['by'];
    if (url is! String || by is! String) return null;
    if (!url.startsWith('https://') || by.trim().isEmpty) return null;
    return PillWatch(url: url, by: by.trim());
  }

  Map<String, Object?> toJson() => {'url': url, 'by': by};
}

/// Where a card's idea came from, on a card from a video (tool/leads): the
/// platform, the channel, the video's own id, and the seconds the claim
/// spans when known. A pointer, never the source: the card cites its page.
@immutable
class PillOrigin {
  const PillOrigin({
    required this.platform,
    required this.channel,
    required this.videoId,
    this.startS,
    this.endS,
  });

  static const platforms = ['youtube', 'instagram', 'tiktok'];

  final String platform;
  final String channel;
  final String videoId;
  final num? startS;
  final num? endS;

  /// Read from the bank's object; null for anything this build cannot read.
  static PillOrigin? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final Object? platform = raw['platform'];
    final Object? channel = raw['channel'];
    final Object? videoId = raw['video_id'];
    if (platform is! String || !platforms.contains(platform)) return null;
    if (channel is! String || videoId is! String || videoId.isEmpty) {
      return null;
    }
    final Object? start = raw['start_s'], end = raw['end_s'];
    return PillOrigin(
      platform: platform,
      channel: channel,
      videoId: videoId,
      startS: start is num && start >= 0 ? start : null,
      endS: end is num && start is num && end > start ? end : null,
    );
  }

  Map<String, Object?> toJson() => {
    'platform': platform,
    'channel': channel,
    'video_id': videoId,
    if (startS != null) 'start_s': startS,
    if (endS != null) 'end_s': endS,
  };
}

/// Whether a card's done mark means anything where it shows: only where
/// progress matters, a book's ideas (paths, series and courses keep their
/// own count). An ordinary Explore card is not marked seen, the way a feed
/// never marks a post seen: the eye goes to the card, not to a checklist.
bool marksProgress(Pill pill) => pill.book != null;

/// The book a card is one big idea of (Books in pills, explore/blocks/core/
/// books_block.dart): which book, and which of its ideas, in order. The
/// words are the card's own: an idea retold, never the book's pages.
class PillBook {
  const PillBook({
    required this.id,
    required this.title,
    required this.author,
    required this.year,
    required this.part,
    this.isbn = '',
    this.badge = '',
  });

  final String id;
  final String title;
  final String author;
  final int year;

  /// Which of the book's ideas, from 1.
  final int part;

  /// The edition the cover is of, and why the book is worth the reader's
  /// minutes, as a fact anyone can check (a prize, a bestseller list).
  final String isbn;
  final String badge;

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'author': author,
    'year': year,
    'part': part,
    if (isbn.isNotEmpty) 'isbn': isbn,
    if (badge.isNotEmpty) 'badge': badge,
  };

  static PillBook? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final Object? id = raw['id'], title = raw['title'], author = raw['author'];
    final Object? year = raw['year'], part = raw['part'];
    if (id is! String || title is! String || author is! String) return null;
    if (year is! int || part is! int || part < 1) return null;
    final Object? isbn = raw['isbn'], badge = raw['badge'];
    return PillBook(
      id: id,
      title: title,
      author: author,
      year: year,
      part: part,
      isbn: isbn is String ? isbn : '',
      badge: badge is String ? badge : '',
    );
  }
}

/// What a card did for the reader, in their own word, on a card that asks
/// ([Pill.reacts]).
enum Reaction {
  /// Something they did not know.
  fresh('new'),

  /// It moved what they thought.
  changed('changed'),

  /// They knew it already.
  knew('knew');

  const Reaction(this.key);

  /// How it is kept and said: in the backup, to analytics, from a page.
  final String key;

  static Reaction? of(Object? key) =>
      values.where((r) => r.key == key).firstOrNull;
}

/// The level [sure] is nearest, for how sure a reader said they were
/// somewhere the app did not draw the five: on a free card's page.
int nearestConfidence(int sure) => kConfidenceLevels.reduce(
  (a, b) => (a - sure).abs() <= (b - sure).abs() ? a : b,
);

/// How far a reader leant to a side of a debate, from 1 to 4, kept as how
/// sure they are of that side on the same scale: a step past the middle is
/// 60, the end of the track 90, the most sure the app lets anyone say they
/// are. The middle itself, 50, is no side at all, so it is never kept.
int leanConfidence(int level) => 50 + 10 * level.clamp(1, 4);

/// The lean a side was taken with, from 1 to 4, or null when it was taken
/// with a button, which says nothing of how far.
int? leanLevel(Answer answer) => switch (answer.confidence) {
  final int c => ((c - 50) / 10).round().clamp(1, 4),
  null => null,
};

/// The thing a card is actually training.
///
/// A card is one instance; the principle is what should survive it. This
/// distinction is the whole point: meeting base-rate neglect once, in a
/// medical test, teaches medical tests. Meeting it in hiring, in crime
/// figures and in a sales pitch teaches base rates — and transfer to a
/// context you have not seen is the only outcome worth claiming.
///
/// Evidence: a single interactive debiasing session reduced confirmation
/// bias, the bias blind spot and the fundamental attribution error for
/// 8-12 weeks (Morewedge et al., 2015), and transferred to an unannounced
/// business case months later (Sellier, Scopelliti & Morewedge, 2019).
/// Naming the bias and practising it across varied contexts are the parts
/// that carry.
enum Principle {
  none('', ''),
  baseRate('Base rates', 'How accurate a test is, is not how likely you are'),
  survivorship('Survivorship', 'The data you have is the data that survived'),
  regression('Regression to the mean', 'Extremes drift back on their own'),
  confirmation('Confirmation', 'Looking for a yes is not a test'),
  anchoring('Anchoring', 'The first number said moves every number after'),
  sampling('Sampling', 'Who ended up in the sample decides what it can say'),
  confounding('Confounding', 'Something else may be causing both'),
  counterfactual(
    'Compared to what',
    'A change means nothing without a control',
  ),
  multipleComparisons('Multiple looks', 'Test enough things and one will pass'),
  availability('Availability', 'Easy to picture is not the same as common'),
  sunkCost('Sunk cost', 'Spent is spent; only what is left can be decided'),
  conjunction('Conjunction', 'Detail makes a story likelier and less probable'),
  conditional('Conditional odds', 'What you were told changes the odds'),
  independence('Independence', 'Chance has no memory'),
  coincidence(
    'Coincidence',
    'Rare things are common when there are many tries',
  ),
  exponential('Exponential growth', 'Nobody has intuition for doubling'),
  reflection(
    'The quick answer',
    'The answer that arrives first is the one to check',
  ),
  simpson('Aggregates', 'A whole can lean the way no part of it does'),
  estimation('Estimation', 'Break the unanswerable into things you can guess'),
  computation('Working it out', 'A problem you can actually finish');

  const Principle(this.label, this.oneLine);

  /// What it is called, and the one line that names the move.
  final String label;
  final String oneLine;

  bool get isReal => this != Principle.none;
}

/// The card kit this build carries (docs/cards/kit, shipped as assets). A
/// page made with a later kit may use what this one does not have, so it is
/// never dealt here; a card that reaches the phone anyway — saved on
/// another one, say — is drawn natively instead.
const int kCardKit = 2;

/// How a free card's page shares the finger with the deck.
enum WebTouch {
  /// Taps go to the page; a drag throws the card, as on any card.
  taps,

  /// The page also takes every touch that starts on the parts it holds the
  /// finger itself — a slider, a canvas to draw on, a game — and the deck
  /// keeps every drag that starts anywhere else.
  drags,
}

/// The face of a free card: a web page made with the card kit, drawn
/// inside the native card frame, where anything at all can be on a card.
///
/// The card keeps everything else a card has — its question, answer, line
/// to keep, source and tags — because search, the widgets, notifications,
/// sharing, the journey and screen readers read those, and because a phone
/// that cannot show the page shows them instead.
class WebFace {
  /// The page, whole, when the card carries it: a bank from before pages
  /// travelled alone, or a test. It links the kit as `kit/…` and nothing
  /// else; the app puts the kit, its libraries and its fonts inside it
  /// before it is shown (lib/widgets/web/card_kit.dart). Null on a card
  /// that names its page instead ([page]).
  final String? html;

  /// Where the page is published, beside the bank: its file and the hash of
  /// what is in it, `pages/<id>.html?v=<hash>`. The phone fetches it when
  /// the card is about to be shown and keeps it (lib/data/card_pages.dart).
  final String? page;

  /// How big the page is, in bytes, as the bundle measured it; 0 when it
  /// did not say.
  final int bytes;

  /// The version of the kit the page was made with (see [kCardKit]).
  final int kit;

  /// How it shares the finger with the deck.
  final WebTouch touch;

  /// What the face shows and asks, said in words, for a reader who cannot
  /// see it.
  final String label;

  /// The colour the page is drawn on, where it is not its subject's: a
  /// night card, dark with the subject only as an accent. The frame and the
  /// poster under the page take it, so nothing flashes when the page is up.
  final Color? ground;

  /// Small pictures of the page, its front and its back, published beside
  /// it; null on a card not photographed yet, or whose page changed since
  /// it was. Wherever the card is shown outside the deck — the day's shelf,
  /// the reader's own shelves, Explore's feed — it is shown by these, the
  /// whole card with its drawing, rather than as words about it.
  final WebThumbs? thumbs;

  /// The face to show when this one's page cannot be had in time: on a card
  /// the server published in place of one of the bank's
  /// (lib/remote/remote_cards.dart), the bank's own page, so a phone that
  /// cannot fetch the new one shows the card as the build knew it rather
  /// than no drawing at all. Null on every other card.
  final WebFace? fallback;

  const WebFace({
    this.html,
    this.page,
    this.bytes = 0,
    this.kit = 1,
    this.touch = WebTouch.taps,
    this.label = '',
    this.ground,
    this.thumbs,
    this.fallback,
  }) : assert(html != null || page != null, 'a free card has a page');

  /// Whether the page was published from the server, beside the remote
  /// document, rather than with the bank (`remote/<id>.html?v=<hash>`).
  bool get remote => page?.startsWith('remote/') ?? false;

  /// Whether this build carries the kit the page needs.
  bool get showable => kit <= kCardKit;
}

/// Where a free card's two pictures are published, beside the bank:
/// `thumbs/<id>-front.webp?v=<hash>` and `-back`, the hash the page's own
/// (tool/cards/bundle.py names them only while they were taken from the page
/// as it is now). The front is the card as it is first shown, its question
/// and drawing, nothing answered; the back is the card once played, its
/// answer, its drawing, the line to keep and the source. Each is the card at
/// 366 by 606 points, edge to edge, with its foot-right corner left empty
/// for the app's own save and share.
///
/// A hard card has two more pairs, taken as it is drawn ringed
/// (lib/widgets/hard_ring.dart): on the night paper, `-ringed-front` and
/// `-ringed-back`, and on the day one, `-ringed-day-front` and
/// `-ringed-day-back`, named with a hash of their own that changes with the
/// page and with the ring's look (bundle.py, RINGED). Its own pair stays as
/// it was, for the builds that draw it as it was.
@immutable
class WebThumbs {
  const WebThumbs({this.front, this.back, this.ringed, this.ringedDay});

  /// The card as first shown, or null when only the back was taken.
  final String? front;

  /// The card once played, or null when only the front was taken.
  final String? back;

  /// A hard card's pictures taken ringed on the night paper, or null.
  final WebThumbs? ringed;

  /// A hard card's pictures taken ringed on the day paper, or null.
  final WebThumbs? ringedDay;

  /// The proportion of every picture, width to height: the card's.
  static const double aspect = 366 / 606;

  /// The finished day's shelf's pictures: taken on the 324 by 452 its cards
  /// in words are drawn on (tool/cards/thumbs.cjs, thumbs/shelf/).
  static const double shelfAspect = 324 / 452;

  /// The finished day's own pictures (thumbs/poster/): the front as a poster,
  /// its question large and its drawing in the room its dead answers took, on
  /// 366 by 566, the shape the day's card stands in on a phone.
  static const double posterAspect = 366 / 566;

  @override
  bool operator ==(Object other) =>
      other is WebThumbs &&
      other.front == front &&
      other.back == back &&
      other.ringed == ringed &&
      other.ringedDay == ringedDay;

  @override
  int get hashCode => Object.hash(front, back, ringed, ringedDay);
}

/// How much work a card expects.
enum Difficulty {
  easy('Easy'),
  medium('Medium'),
  hard('Hard');

  const Difficulty(this.label);
  final String label;
}

class Pill {
  final String id;
  final String topic;
  final Color _color;
  final Color _ink;

  /// The card's colour and what is written on it, as the ground the app is
  /// on wants them ([DayGround]). A card drawn by its own page keeps the
  /// colour its page is painted in. Where the server says another for its
  /// subject ([changedTopic]) that is the card's, its page's too, unless it
  /// wears a colour of its own ([withColours]).
  Color get color =>
      _said?.color ?? (web != null ? _color : DayGround.colour(_color));
  Color get ink =>
      _said?.ink ?? (web != null ? _ink : DayGround.ink(_color, _ink));
  Color get tint => _said?.tint ?? _tint;
  final Color _tint;
  TopicStyle? get _said => _own ? null : changedTopic(topic);

  /// Whether its colours are its own and not its subject's.
  final bool _own;
  final String question;
  final String answer;
  final String barMove;

  /// The question the reader takes away and asks of their own life: what
  /// the card is for. Empty on a card not yet given one.
  final String ask;

  /// Whether the back shows both boxes, what to keep and the question to
  /// ask yourself. One box is the rule — the back is a card, not a form, and
  /// two panels of take-aways read as homework — so this is off unless the
  /// card itself opts in, when it truly needs the two.
  final bool both;

  /// Whether the one box the back ends on is the question to ask yourself
  /// rather than what to keep: chosen card by card, for the ending that is
  /// stronger on this card. The line to keep is still the card's, and goes
  /// wherever the card is quoted.
  final bool endsOnAsk;
  final String source;

  /// What the card asks before it turns over.
  final Challenge challenge;

  /// A nudge that points at the idea without giving the answer away.
  final String hint;

  /// The line naming the trap most people fall into.
  final String trap;

  /// The reasoning, worked through. Shown as numbered steps under the answer
  /// so a long solution stays readable.
  final List<String> steps;

  /// A second way in, for the ideas that genuinely have one — a concrete
  /// image rather than the same explanation with smaller words. Left empty
  /// where the main explanation is already the simplest true version.
  final String simply;

  /// Debate only: the strongest case against whichever side you took.
  final String counterpoint;

  /// Where the source can be read: the page the card's facts came from.
  /// Empty on a card that names a source without one.
  final String reference;

  /// What kind of thing the source is, as the bank names it (source_kind in
  /// tool/cards/schema.json): paper, book, institution, primary_document,
  /// statistics, reference_work, news_archive, company, standard or
  /// arithmetic. Empty when the card does not say.
  final String sourceKind;

  /// A video that tells the card's story at more length, offered under Go
  /// deeper as Watch more beside the source, never as it: the source is the
  /// paper, the agency or the book that states the claim (`watch` in
  /// tool/cards/schema.json). Null where the card has none.
  final PillWatch? watch;

  /// Why it matters, under Go deeper: what the idea changes in the reader's
  /// own world. Empty on a card written before November 2026.
  final String why;

  /// The two views of a contested question at their strongest, each as
  /// "Label: one or two sentences", under Go deeper. Empty everywhere else.
  final List<String> views;

  /// The book this card is one big idea of (Books in pills), or null.
  final PillBook? book;

  final Difficulty difficulty;

  /// What this card is an instance of. Cards sharing a principle are the
  /// varied contexts that make it stick.
  final Principle principle;

  // ── The tags ──────────────────────────────────────────────────────────
  //
  // What the card is about and like, beyond what it asks — the levers the
  // dealer pulls for one reader and not another. Kept as plain strings
  // rather than enums: the bank is the authority on the vocabulary, and a
  // value this build has not heard of must be dealt, not refused.

  /// The genre under the topic and the strand under the genre, by id
  /// (`space.the_moon`, `space.the_moon.tides`). Empty on a Thinking card.
  final String genre;
  final String strand;

  /// Other strands the card is genuinely about, in any subject: a card on
  /// tides is the Moon and also Gravity. A reader who turned the strand
  /// off and one of these on still meets it.
  final List<String> also;

  /// Three to six lowercase handles for what is in the card.
  final List<String> keywords;

  /// When and where the matter is set.
  final String era;
  final String region;

  /// What pulls the reader in, and the register it is read in.
  final String hook;
  final String mood;

  /// How much number-sense the card asks for, 0 to 3.
  final int numeracy;

  /// A thing you can picture, an idea, or one through the other.
  final String abstraction;

  /// How soon the answer could go stale: evergreen, years, months.
  final String shelfLife;

  /// Sex, drugs, violence, gambling or death in detail.
  final bool mature;

  /// How good the card is against the owner's bar, from the pass that
  /// judged every card in the bank (docs/cards/ESEMPI.md): 2 the best, fit
  /// for a first day, 1 good, 0 any other. A picked card is dealt sooner
  /// inside its subject (cardWeights, lib/data/pills_repository.dart). It
  /// travels with the bank, so a card can be raised or lowered with no build.
  final int pick;

  /// The language the card is written in.
  final String language;

  /// Cards a reader is better off having met first, by id.
  final List<String> buildsOn;

  /// The picture that would help, if one would.
  final String figure;

  /// The picture itself, as data the app draws and animates, when the card
  /// has one (see [Diagram]).
  final Diagram? diagram;

  /// Something to play with before the answer, when the card has one (see
  /// [Scene]).
  final Scene? scene;

  /// Where the card belongs, for a card about a place: a country, a region,
  /// or a city with the reach around it. Such a card is dealt only to the
  /// readers who live there (lib/data/local_cards.dart, docs/PLACES.md) and
  /// never to anybody else, by any road. Null on a card for everybody.
  final CardPlace? place;

  /// The card's face as a web page, on a free card (see [WebFace]): the
  /// page is the front, and the back is the card's own, as on any card.
  final WebFace? web;

  /// How often a graded card asks how sure the reader is, from 0 to 1, or
  /// null on a card written before a card could ask only now and then: that
  /// one asks every time, as it always did. A card that always asks teaches
  /// the reader to answer the row of percentages instead of the question;
  /// one that asks some of the time still says how calibrated they are,
  /// from fewer answers ([SureAsk]).
  final double? sureOdds;

  /// Whether the card asks, once read, what it did for the reader: new to
  /// them, changed their mind, or known already ([Reaction]). For a card
  /// with nothing right or wrong in it, where that is the only word on how
  /// it went, and the reader's own.
  final bool reacts;

  /// The skills of the skills hub the card trains, by id (at most three).
  final List<String> skills;

  /// Where the card's idea came from, on a card from a video.
  final PillOrigin? origin;

  /// A news card's last day, `YYYY-MM-DD`; empty on every other card. After
  /// it the card is no longer dealt ([isExpiredOn]).
  final String expires;

  /// How strong the idea was when it was picked up (views over the channel's
  /// median, times the channels that made it); null when unknown.
  final double? signal;

  /// The critic's score, 1 to 5, for the card as filed; null on older cards.
  final int? score;

  const Pill({
    required this.id,
    required this.topic,
    required Color color,
    required Color ink,
    required Color tint,
    required this.question,
    required this.answer,
    required this.barMove,
    this.ask = '',
    this.both = false,
    this.endsOnAsk = false,
    required this.source,
    this.challenge = const NoChallenge(),
    this.hint = '',
    this.trap = '',
    this.steps = const [],
    this.simply = '',
    this.counterpoint = '',
    this.difficulty = Difficulty.easy,
    this.principle = Principle.none,
    this.genre = '',
    this.strand = '',
    this.also = const [],
    this.keywords = const [],
    this.era = '',
    this.region = '',
    this.hook = '',
    this.mood = '',
    this.numeracy = 0,
    this.abstraction = '',
    this.shelfLife = '',
    this.mature = false,
    this.pick = 0,
    this.language = 'en',
    this.buildsOn = const [],
    this.figure = '',
    this.diagram,
    this.scene,
    this.place,
    this.web,
    this.sureOdds,
    this.reacts = false,
    this.reference = '',
    this.sourceKind = '',
    this.watch,
    this.why = '',
    this.views = const [],
    this.book,
    this.skills = const [],
    this.origin,
    this.expires = '',
    this.signal,
    this.score,
    bool own = false,
  }) : _own = own,
       _tint = tint,
       _color = color,
       _ink = ink;

  /// Whether a news card's last day ([expires]) is before [day].
  bool isExpiredOn(DateTime day) {
    if (expires.isEmpty) return false;
    final DateTime? last = DateTime.tryParse(expires);
    if (last == null) return false;
    return DateTime(day.year, day.month, day.day).isAfter(last);
  }

  /// The same card drawn in other colours: [color] its ground, [ink] what is
  /// written and drawn on it, [tint] its colour laid on black. A hard card
  /// ringed (lib/widgets/hard_ring.dart) is drawn so, dark, and everything
  /// a card draws in its own colours follows. Every other field is the
  /// card's own; one added to the card is added here too.
  Pill withColours({required Color color, required Color ink, Color? tint}) =>
      Pill(
        id: id,
        topic: topic,
        own: true,
        color: color,
        ink: ink,
        tint: tint ?? this.tint,
        question: question,
        answer: answer,
        barMove: barMove,
        ask: ask,
        both: both,
        endsOnAsk: endsOnAsk,
        source: source,
        challenge: challenge,
        hint: hint,
        trap: trap,
        steps: steps,
        simply: simply,
        counterpoint: counterpoint,
        difficulty: difficulty,
        principle: principle,
        genre: genre,
        strand: strand,
        also: also,
        keywords: keywords,
        era: era,
        region: region,
        hook: hook,
        mood: mood,
        numeracy: numeracy,
        abstraction: abstraction,
        shelfLife: shelfLife,
        mature: mature,
        pick: pick,
        language: language,
        buildsOn: buildsOn,
        figure: figure,
        diagram: diagram,
        scene: scene,
        place: place,
        web: web,
        sureOdds: sureOdds,
        reacts: reacts,
        reference: reference,
        sourceKind: sourceKind,
        watch: watch,
        why: why,
        views: views,
        book: book,
        skills: skills,
        origin: origin,
        expires: expires,
        signal: signal,
        score: score,
      );

  /// Whether the card carries its tags. Every card in the bank does; a card
  /// built in a test, or from a bundle older than the tags, may not.
  bool get isTagged => era.isNotEmpty;

  /// Every strand the card is dealt under: its own, then the others.
  List<String> get strands => [if (strand.isNotEmpty) strand, ...also];

  /// The tag values a reader can lean towards or away from, as
  /// `dimension:value`, which is how the taste map keys them. A like on a
  /// card nudges every one of these; a card sharing several with what was
  /// liked is dealt sooner.
  List<String> get traits => [
    if (genre.isNotEmpty) 'genre:$genre',
    if (strand.isNotEmpty) 'strand:$strand',
    for (final s in also) 'strand:$s',
    if (era.isNotEmpty) 'era:$era',
    if (region.isNotEmpty && region != 'none') 'region:$region',
    if (hook.isNotEmpty) 'hook:$hook',
    if (mood.isNotEmpty) 'mood:$mood',
    if (isTagged) 'numeracy:$numeracy',
    if (abstraction.isNotEmpty) 'abstraction:$abstraction',
  ];

  /// Whether the card is about a place, and so goes only to the readers who
  /// live there.
  bool get isAboutAPlace => place != null;

  /// Whether the card's face is a page this build can show.
  bool get hasPage => web?.showable ?? false;

  /// Whether the card's page needs a later kit than this build carries: it
  /// is never dealt here (see [kCardKit]).
  bool get needsLaterKit => web != null && !web!.showable;

  bool get asksSomething => challenge is! NoChallenge;

  /// Whether Go deeper has more than the source to show.
  bool get goesDeeper =>
      simply.isNotEmpty ||
      why.isNotEmpty ||
      views.length == 2 ||
      counterpoint.isNotEmpty;
  bool get hasHint => hint.isNotEmpty;
  bool get hasTrap => trap.isNotEmpty;

  /// The boxes the back of the card ends on. What to keep, when the card has
  /// one; the question to ask yourself only in its place, or beside it on a
  /// card marked [both].
  bool get showsMove =>
      barMove.isNotEmpty && (both || !endsOnAsk || ask.isEmpty);
  bool get showsAsk => ask.isNotEmpty && (both || endsOnAsk || barMove.isEmpty);
  bool get hasSteps => steps.isNotEmpty;
  bool get hasSimply => simply.isNotEmpty;
  bool get hasCounterpoint => counterpoint.isNotEmpty;
  bool get isGraded => challenge.isGraded;

  /// The source as the card itself says it: a video by its channel, not by a
  /// title that can run to a sentence ([shortSource]). Go deeper keeps the
  /// whole citation.
  String get sourceShort => shortSource(source);

  /// Whether the card, of a subject other than Thinking, trains one of
  /// Thinking's named reasoning moves: an economics card about anchoring, a
  /// medicine card about base rates. It stays its subject's card, in its
  /// subject's colour and under its subject's chip, and carries Thinking's
  /// lightbulb beside its own mark (lib/widgets/subject_icon.dart,
  /// [CardMark]). The quick answer, which many cards of every kind are
  /// filed under, is not one of those moves.
  bool get thinksToo =>
      principle.isReal &&
      principle != Principle.reflection &&
      topic != 'Thinking';

  /// A panel fill that shows up on this card. Tinting with white works on a
  /// saturated card and disappears on a pale one, so follow the ink.
  Color get wash => ink.withValues(alpha: 0.09);

  /// The matching hairline for a panel edge.
  Color get washEdge => ink.withValues(alpha: 0.16);
}

/// [source] as a card says it: a video cited as `Channel, “Title” (YouTube,
/// 2012)` becomes `Channel, YouTube, 2012`, its title, which can run to a
/// sentence, left to Go deeper; any other source as it is. Said with commas,
/// as every other source is, so the dot is left to part the kind of a source
/// from it ("Study · Johnson, Science, 2019"). The card kit does the same on a
/// drawn card (docs/cards/kit/astute-card.js, shortSources), and the bank's
/// gate holds every source to it (tool/cards/check.py, shown_source).
String shortSource(String source) {
  final RegExpMatch? m = _video.firstMatch(source);
  if (m == null) return source;
  final String year = m.group(2) ?? '';
  return '${m.group(1)!.trim()}, YouTube${year.isEmpty ? '' : ', $year'}';
}

final RegExp _video = RegExp(
  r'^([^,“”·]+?),\s*“.*”\s*\(YouTube(?:,\s*(\d{4}))?\)\s*$',
);
