/// What a free card's page and the app say to each other.
///
/// The page side is docs/cards/kit/astute-bridge.js: one JSON object a
/// message, posted through a JavaScript channel on a phone and to the parent
/// window on the web build. This is the app side of the same vocabulary —
/// what the page may say ([PageMessage]) and what the app tells it about
/// where it is shown ([PageEnv]) — so the two can be read side by side.
library;

import 'dart:convert';

import 'package:flutter/painting.dart'
    show Color, EdgeInsets, Offset, Rect, Size;

import '../../models/pill.dart';
import '../../remote/style.dart' show colourOf;
import '../small_print.dart';

/// Something the page said. A message this build does not know, or cannot
/// read, is not one: [parse] passes it over, as an older build passes over
/// anything newer than itself.
sealed class PageMessage {
  const PageMessage();

  /// Reads one message, or null for one that says nothing this build knows.
  static PageMessage? parse(String text) {
    final Object? raw;
    try {
      raw = jsonDecode(text);
    } on FormatException {
      return null;
    }
    if (raw is! Map) return null;
    double? number(Object? v) => v is num && v.isFinite ? v.toDouble() : null;
    switch (raw['t']) {
      case 'ready':
        return const PageReady();
      case 'answer':
        final Object? choice = raw['choice'];
        final Object? correct = raw['correct'];
        final Object? sure = raw['sure'];
        if (choice is! String || choice.trim().isEmpty) return null;
        return PageAnswer(
          choice: choice.trim(),
          correct: correct is bool ? correct : null,
          sure: sure is num ? sure.round() : null,
        );
      case 'deeper':
        return const PageDeeper();
      case 'why':
        return const PageWhy();
      case 'react':
        final Reaction? reaction = Reaction.of(raw['value']);
        return reaction == null ? null : PageReact(reaction);
      case 'flip':
        return const PageFlip();
      case 'turn':
        return const PageTurn();
      case 'tap':
        return const PageTap();
      case 'done':
        return PageDone(
          right: number(raw['right'])?.round(),
          foot: raw['foot'] != false,
        );
      case 'close':
        return const PageClose();
      case 'go':
        return PageGo(raw);
      case 'ground':
        return PageGround(
          colourOf(raw['colour']),
          Duration(
            milliseconds: (number(raw['ms']) ?? 0).round().clamp(0, 1200),
          ),
        );
      case 'at':
        final double? at = number(raw['at']);
        return at == null ? null : PageAt(at);
      case 'keep':
        return PageKeep(raw['value']);
      case 'get':
        final Object? n = raw['n'], what = raw['what'];
        return n is int && what is String ? PageAsks(n, what, raw) : null;
      case 'haptic':
        final Object? kind = raw['kind'];
        return PageHaptic(kind is String ? kind : 'light');
      case 'open':
        final Uri? url = Uri.tryParse('${raw['url']}');
        if (url == null || !(url.isScheme('https') || url.isScheme('http'))) {
          return null;
        }
        return PageOpen(url);
      case 'zones':
        final Object? rects = raw['rects'];
        if (rects is! List) return null;
        return PageZones([
          for (final Object? r in rects)
            if (r is List && r.length == 4 && r.every((v) => v is num))
              Rect.fromLTWH(
                (r[0] as num).toDouble(),
                (r[1] as num).toDouble(),
                (r[2] as num).toDouble(),
                (r[3] as num).toDouble(),
              ),
        ]);
      case 'pan':
        final Object? phase = raw['phase'];
        if (phase is! String ||
            !const {'start', 'update', 'end'}.contains(phase)) {
          return null;
        }
        return PagePan(
          phase,
          delta: Offset(number(raw['dx']) ?? 0, number(raw['dy']) ?? 0),
          velocity: Offset(number(raw['vx']) ?? 0, number(raw['vy']) ?? 0),
        );
      case 'error':
        return PageError('${raw['message'] ?? ''}');
      default:
        return null;
    }
  }
}

/// The response a page's answer is kept as, in the form the card's own
/// challenge reads, so it is recorded, marked and shown back exactly as a
/// native card's: what the reader said with its mark, on a card the page
/// marks ([PageJudged]); the option, the side or the number, on a card the
/// app marks itself. Null for an answer the card cannot take — a choice out
/// of range, a page that marks its card and forgot to say right or wrong,
/// anything at all on a card that only tells.
String? pageResponse(Challenge challenge, PageAnswer answer) {
  String? index(int count) {
    final int? i = int.tryParse(answer.choice);
    return i != null && i >= 0 && i < count ? '$i' : null;
  }

  return switch (challenge) {
    PageJudged(:final graded) when graded && answer.correct == null => null,
    PageJudged(:final graded) => PageJudged.encode(
      answer.choice,
      graded ? answer.correct : null,
    ),
    PickOne(:final options) => index(options.length),
    TakeASide(:final positions) => index(positions.length),
    TypeNumber() || Estimate() =>
      TypeNumber.parse(answer.choice) == null ? null : answer.choice,
    NoChallenge() => null,
  };
}

/// The page's first frame is drawn: what it shows can replace the poster.
class PageReady extends PageMessage {
  const PageReady();
}

/// What the reader committed to on the page.
class PageAnswer extends PageMessage {
  /// What they said, in a few words; on a card whose kind the app marks
  /// itself (pickOne, number, estimate, debate), the response in that
  /// kind's own form — the option's index, the number.
  final String choice;

  /// Right or wrong, as the page marks it; null where nothing is.
  final bool? correct;

  /// How sure they said they were, 50 to 90; null where the page did not
  /// ask.
  final int? sure;

  const PageAnswer({required this.choice, this.correct, this.sure});
}

/// The reader tapped the card's source: Go deeper (deeper_sheet.dart).
class PageDeeper extends PageMessage {
  const PageDeeper();
}

/// The reader tapped the line under the card's head that says why it is in
/// today's five: Why this card (why_sheet.dart).
class PageWhy extends PageMessage {
  const PageWhy();
}

/// The reader said what the card did for them (see [Pill.reacts]).
class PageReact extends PageMessage {
  final Reaction reaction;
  const PageReact(this.reaction);
}

/// The page asks for the card to be turned over.
class PageFlip extends PageMessage {
  const PageFlip();
}

/// A tap the page did nothing with: on a native card it turns the card
/// over, and so it does here.
class PageTurn extends PageMessage {
  const PageTurn();
}

class PageTap extends PageMessage {
  const PageTap();
}

/// The page is finished with the card: it goes on, as a throw sends it. A
/// page that is a whole screen is over, and where it is a step of a path says
/// how many of its things were right.
class PageDone extends PageMessage {
  const PageDone({this.right, this.foot = true});

  final int? right;

  /// Whether the way on is the app's to give; a page that draws its own asks
  /// to be left ([PageClose]) when that is pressed.
  final bool foot;
}

/// The colour the whole screen takes from the page, behind the app's own bar
/// and to its edges, and how long the turn to it is. Null, and it is the
/// app's own again.
class PageGround extends PageMessage {
  const PageGround(this.colour, this.turn);

  final Color? colour;
  final Duration turn;
}

/// A page that is a whole screen asks to be left.
class PageClose extends PageMessage {
  const PageClose();
}

/// It asks for another place of the app: what a message's button can open,
/// written the same way (MessageAction in lib/remote/remote_messages.dart).
class PageGo extends PageMessage {
  const PageGo(this.action);

  final Object? action;
}

/// How many of its things are behind the reader.
class PageAt extends PageMessage {
  const PageAt(this.at);

  final double at;
}

/// What it wants kept on the phone, handed back to it the next time.
class PageKeep extends PageMessage {
  const PageKeep(this.value);

  final Object? value;
}

/// It asks for something of the app's: the reader's cards, the subjects, what
/// others said on it (lib/remote/page_answers.dart). Whoever has it answers
/// through [reply], once; a page that is given none goes on without it.
class PageAsks extends PageMessage {
  const PageAsks(this.number, this.what, this.of, {this.reply});

  /// Which of the page's questions this is, handed back with its answer.
  final int number;
  final String what;

  /// Everything it said with it.
  final Map<Object?, Object?> of;

  final void Function(Object? value)? reply;

  PageAsks answeredBy(void Function(Object? value) reply) =>
      PageAsks(number, what, of, reply: reply);
}

/// A tap of the phone under the finger: `light`, `medium`, `heavy`,
/// `selection`, `success`, `warning` or `error`.
class PageHaptic extends PageMessage {
  final String kind;
  const PageHaptic(this.kind);
}

/// A link, opened outside the app.
class PageOpen extends PageMessage {
  final Uri url;
  const PageOpen(this.url);
}

/// Where the page holds the finger itself, in the page's own pixels, which
/// are the card face's logical pixels: a touch that starts there is the
/// page's, every touch of it.
class PageZones extends PageMessage {
  final List<Rect> rects;
  const PageZones(this.rects);
}

/// On the web build only, where the card is an iframe the app never sees a
/// finger on: a drag the page left to the deck, handed out to it.
class PagePan extends PageMessage {
  /// `start`, `update` or `end`.
  final String phase;
  final Offset delta;
  final Offset velocity;
  const PagePan(
    this.phase, {
    this.delta = Offset.zero,
    this.velocity = Offset.zero,
  });
}

/// Something on the page broke.
class PageError extends PageMessage {
  final String message;
  const PageError(this.message);
}

/// The subject a card is dressed in, as the page draws it: the colour and
/// ink of the card, its mark, its name in the reader's language.
class PageSubject {
  final String key;
  final String name;
  final Color colour;
  final Color ink;

  /// The mark, as SVG path data on a 24-unit grid (lib/data/subject_icons.dart).
  final String icon;

  const PageSubject({
    required this.key,
    required this.name,
    required this.colour,
    required this.ink,
    required this.icon,
  });

  Map<String, Object?> toJson() => {
    'key': key,
    'name': name,
    'c': _hex(colour),
    'k': _hex(ink),
    if (icon.isNotEmpty) 'icon': icon,
  };
}

/// A hard card drawn ringed (lib/widgets/hard_ring.dart), as its page is
/// told it: the colours it draws itself in, in place of its subject's —
/// its ground, its ink (its drawing, its name, what it asks), its
/// question's ink, and the ring the app draws round it — and the tag it
/// carries beside its subject's name.
class PageHard {
  const PageHard({
    required this.ground,
    required this.ink,
    required this.question,
    required this.ring,
    required this.label,
  });

  final Color ground;
  final Color ink;
  final Color question;
  final Color ring;
  final String label;

  Map<String, Object?> toJson() => {
    'c': _hex(ground),
    'k': _hex(ink),
    'q': _hex(question),
    'edge': _hex(ring),
    'label': label,
  };
}

/// How far the reader is, for a page that is a whole screen: what it might
/// want to speak to them by, and nothing that says who they are.
class PageReader {
  const PageReader({
    this.plus = false,
    this.trial = false,
    this.days = 0,
    this.streak = 0,
    this.read = 0,
    this.subjects = const {},
  });

  /// Whether they are on Astute+, and whether it is a trial or a gift.
  final bool plus;
  final bool trial;

  /// Days since the app was first opened on this phone.
  final int days;
  final int streak;

  /// How many cards they have read, in all and by subject.
  final int read;
  final Map<String, int> subjects;

  Map<String, Object?> toJson() => {
    'plus': plus,
    'trial': trial,
    'days': days,
    'streak': streak,
    'read': read,
    'subjects': subjects,
  };
}

/// Where the page is shown, as the app tells it: everything a card might
/// want to know about the reader and the phone, and nothing about who they
/// are.
class PageEnv {
  /// The app's theme, light or dark.
  final bool dark;

  /// The language the app is shown in: `en`, `it`, …
  final String language;

  /// Whether the reader asked for less motion.
  final bool calm;

  /// Whether sound is on (lib/state/music_sound.dart). Off, a card still
  /// shows and captions everything it would have played.
  final bool sound;

  /// How the page shares the finger with the deck.
  final WebTouch touch;

  /// `ios`, `android` or `web`: on the web build the page hands the deck
  /// its drags itself.
  final String platform;

  /// Whether the page is in front of the reader now.
  final bool shown;

  /// The size it is drawn at, in logical pixels.
  final Size size;

  /// The room the native save and share take in the bottom corner, inside
  /// the face's padding, which the page keeps clear; null where there are
  /// none.
  final Size? corner;

  /// The card's subject, for a card.
  final PageSubject? subject;

  /// The line a native card carries under its head (why it is here today),
  /// and the chip beside its subject (`AGAIN`, `FOR YOU`).
  final String? note;
  final String? chip;

  /// On a card read back, how it went, which [note] then says: `right`,
  /// `wrong`, `said` (nothing right or wrong in it) or `skipped`. The kit
  /// marks the line so. Null on a card being answered.
  final String? past;

  /// Whether the card asks how sure, this time ([SureAsk]): false tells the
  /// kit's row of percentages to stand aside and hand the card no number.
  final bool sure;

  /// Whether the card turns over when its page answers
  /// (lib/widgets/web/page_turn.dart).
  final bool turns;

  /// How the foot of the card is set, being tried (lib/widgets/
  /// source_foot.dart): `line`, `stack` or `pill`; and Go deeper's name in
  /// the reader's language, to lead it. A kit that has the three draws the
  /// page's source as the way into Go deeper, as a card in words does; one
  /// that has not, or is given no name, leaves the source as the page set
  /// it. [why] is Why this card's name, for the way to it beside Go deeper
  /// (the page says `why`, as its line under the head does); null where
  /// there is none to open.
  final String? foot;
  final String? deeper;
  final String? why;

  /// A hard card ringed, being tried (lib/widgets/hard_ring.dart): the
  /// colours the page draws itself in, and its tag. Null for every other
  /// card, and a page given none draws itself as it always has.
  final PageHard? hard;

  /// What the phone's own bars and corners cover, for a page as large as the
  /// screen; the app's own way out counts as one of them.
  final EdgeInsets safe;

  /// For a page that is a whole screen: how far its reader is, and what it
  /// asked to have kept ([PageKeep]).
  final PageReader? reader;
  final Object? kept;

  /// For a page that is not a card: where it stands, `screen`, `step` or
  /// `section`; the app's colours as they are now, by the names the server
  /// gives them (lib/remote/style.dart); the colour and ink of the place, a
  /// step's chapter's; and how large the reader has the phone's letters.
  final String? place;
  final Map<String, Color>? look;
  final Color? colour;
  final Color? onColour;
  final double text;

  const PageEnv({
    this.dark = true,
    this.language = 'en',
    this.calm = false,
    this.sound = false,
    this.touch = WebTouch.taps,
    this.platform = 'ios',
    this.shown = false,
    this.size = Size.zero,
    this.corner,
    this.subject,
    this.note,
    this.chip,
    this.past,
    this.sure = true,
    this.turns = false,
    this.foot,
    this.deeper,
    this.why,
    this.hard,
    this.safe = EdgeInsets.zero,
    this.reader,
    this.kept,
    this.place,
    this.look,
    this.colour,
    this.onColour,
    this.text = 1,
  });

  PageEnv copyWith({bool? shown, Size? size}) => PageEnv(
    dark: dark,
    language: language,
    calm: calm,
    sound: sound,
    touch: touch,
    platform: platform,
    shown: shown ?? this.shown,
    size: size ?? this.size,
    corner: corner,
    subject: subject,
    note: note,
    chip: chip,
    past: past,
    sure: sure,
    turns: turns,
    foot: foot,
    deeper: deeper,
    why: why,
    hard: hard,
    safe: safe,
    reader: reader,
    kept: kept,
    place: place,
    look: look,
    colour: colour,
    onColour: onColour,
    text: text,
  );

  Map<String, Object?> toJson() => {
    'mode': 'app',
    'theme': dark ? 'dark' : 'light',
    'lang': language,
    'calm': calm,
    'sound': sound,
    'touch': touch.name,
    'platform': platform,
    'shown': shown,
    'size': {'w': size.width.round(), 'h': size.height.round()},
    'safe': {
      'top': safe.top.round(),
      'right': safe.right.round(),
      'bottom': safe.bottom.round(),
      'left': safe.left.round(),
    },
    'corner': corner == null
        ? null
        : {'w': corner!.width.round(), 'h': corner!.height.round()},
    'subject': subject?.toJson(),
    'note': note,
    'chip': chip,
    'sure': sure,
    if (turns) 'turns': true,
    // How strongly a white card's small prints are set, as on a card in
    // words (quietInk).
    'small': kCardSmallPrint.value / 100,
    if (past != null) 'past': past,
    if (foot != null) 'foot': foot,
    if (deeper != null) 'deeper': deeper,
    if (why != null) 'why': why,
    if (hard != null) 'hard': hard!.toJson(),
    if (reader != null) 'reader': reader!.toJson(),
    if (kept != null) 'kept': kept,
    if (place != null) 'place': place,
    if (look != null) ...{
      'look': {for (final e in look!.entries) e.key: _hex(e.value)},
      'text': (text * 100).round() / 100,
    },
    if (colour != null) 'colour': _hex(colour!),
    if (onColour != null) 'onColour': _hex(onColour!),
  };

  /// What changed from [old] that the page should be told, or null when
  /// nothing did.
  Map<String, Object?>? since(PageEnv? old) {
    final Map<String, Object?> now = toJson()..remove('shown');
    if (old == null) return now;
    final Map<String, Object?> was = old.toJson()..remove('shown');
    return jsonEncode(now) == jsonEncode(was) ? null : now;
  }
}

String _hex(Color c) =>
    '#${(c.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0')}';
