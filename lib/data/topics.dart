import 'package:flutter/material.dart';

import '../remote/style.dart';

/// The ground the app is drawn on, said once by its frame (lib/main.dart):
/// true on the day paper, false on the night black.
///
/// Every subject keeps its colour on both, but Thinking's: its white is the
/// paper's own, and a card, a tile or a button in it melted into the page
/// (the owner, December 2026). By day it is written the other way round, in
/// graphite with white ink.
abstract final class DayGround {
  static bool on = false;

  static Color colour(Color c) => on && c == kThinkingWhite ? kThinkingInk : c;

  /// The ink that goes on [colour] of [ground], [ink] as given by night.
  static Color ink(Color ground, Color ink) =>
      on && ground == kThinkingWhite ? Colors.white : ink;
}

class TopicStyle {
  final String name;
  final Color _color;
  final Color _ink;
  final Color tint;

  /// The colour as it is written, whatever the ground.
  Color get written => _color;

  Color get color => DayGround.colour(_color);
  Color get ink => DayGround.ink(_color, _ink);

  const TopicStyle({
    required this.name,
    required Color color,
    required Color ink,
    required this.tint,
  }) : _color = color,
       _ink = ink;
}

/// The wheel every subject is drawn from.
///
/// These are the hues the mix screen hands the reader, in its order, so a
/// subject is the same colour wherever it turns up — the tile you dragged,
/// the card you read, the row in your record. The app has no colour of its
/// own on purpose: the colour on screen belongs to whatever you are reading.
const List<Color> kSpectrum = [
  Color(0xFFFFE600),
  Color(0xFFA6FF00),
  Color(0xFF00D451),
  Color(0xFF00E5A0),
  Color(0xFF00D9D9),
  Color(0xFF00A6FF),
  Color(0xFF2B5CFF),
  Color(0xFF4C6FFF),
  Color(0xFF6E3AFF),
  Color(0xFF9B5CFF),
  Color(0xFFC13AFF),
  Color(0xFFE040FB),
  Color(0xFFFF00A8),
  Color(0xFFFF3D7F),
  Color(0xFFFF2D5F),
  Color(0xFFFF3B30),
  Color(0xFFFF7A1A),
  Color(0xFFFFB000),
];

/// Black or white, whichever the colour can carry.
///
/// Luminance rather than a hand-kept list: a hue that changes gets the right
/// ink without anyone remembering to change it too. The threshold is the
/// canvas's own.
Color inkOn(Color colour) =>
    colour.computeLuminance() > 0.34 ? const Color(0xFF10100C) : Colors.white;

/// [ink], quieter: a label, a count, the line under a question on a card's
/// colour. White thins out on a strong colour long before black does (two
/// thirds of it on the pink of Art stood off by 2 to 1), so it is let go of
/// much less.
Color quieter(Color ink) =>
    ink.withValues(alpha: ink.computeLuminance() < 0.5 ? 0.66 : 0.92);

/// A subject colour fit to be read as text, an icon or a dot on [ground].
///
/// On a dark ground the colour is returned as it is. On a light one the pale
/// hues (yellow, lime, the near-white of Thinking) are walked towards black
/// until they stand off the ground by at least 3:1, so a mark in that colour
/// never fades into the cream. Text set small asks [min] 4.5.
Color legibleOn(Color colour, Color ground, {double min = 3.0}) {
  if (ground.computeLuminance() < 0.5) return colour;
  final double g = ground.computeLuminance();
  double contrast(Color c) => (g + 0.05) / (c.computeLuminance() + 0.05);
  Color c = colour;
  for (double t = 0.08; contrast(c) < min && t <= 0.8; t += 0.08) {
    c = Color.lerp(colour, Colors.black, t)!;
  }
  return c;
}

/// The colour laid on the black ground, faint enough to read on.
Color tintOf(Color colour) =>
    Color.alphaBlend(colour.withValues(alpha: 0.14), const Color(0xFF07070A));

TopicStyle _topic(String name, Color colour) => TopicStyle(
  name: name,
  color: colour,
  ink: inkOn(colour),
  tint: tintOf(colour),
);

/// The subjects, each in its colour: the build's, and over them whatever the
/// server says of any (`style.subjects`, lib/remote/style.dart).
Map<String, TopicStyle> get kTopics {
  final AppStyle style = AppStyle.now;
  if (!identical(style, _dressedBy)) {
    _dressedBy = style;
    _dressed = style.subjects.isEmpty
        ? kBuiltTopics
        : {
            for (final MapEntry(:key, :value) in kBuiltTopics.entries)
              key: switch (style.subjects[key]) {
                SubjectStyle(:final colour, :final ink)
                    when colour != null || ink != null =>
                  TopicStyle(
                    name: value.name,
                    color: colour ?? value._color,
                    ink: ink ?? (colour == null ? value._ink : inkOn(colour)),
                    tint: colour == null ? value.tint : tintOf(colour),
                  ),
                _ => value,
              },
          };
  }
  return _dressed;
}

/// The subject named [name] as the server has changed it, or null where it is
/// as built: what a card asks before it wears the colours it was read with.
TopicStyle? changedTopic(String name) {
  if (AppStyle.now.subjects.isEmpty) return null;
  final String? key = topicKeyForName(name);
  final TopicStyle? now = kTopics[key];
  return identical(now, kBuiltTopics[key]) ? null : now;
}

AppStyle? _dressedBy;
Map<String, TopicStyle> _dressed = kBuiltTopics;

/// The subjects as built, whatever the server says: the colours the cards'
/// pages have written in them (lib/widgets/web/web_card_page.dart).
final Map<String, TopicStyle> kBuiltTopics = {
  'space': _topic('Space', kSpectrum[6]),
  'technology': _topic('Technology', kSpectrum[5]),
  'language': _topic('Language', kSpectrum[4]),
  'nature': _topic('Nature', kSpectrum[2]),
  'economics': _topic('Economics', kSpectrum[0]),
  'pop_culture': _topic('Pop culture', kSpectrum[13]),
  'science': _topic('Science', kSpectrum[3]),
  // Came after the eighteen, like Life, but sits inside the wheel rather
  // than at its pale end: between Science and Language, deeper and bluer
  // than both, so it reads as its own green and carries white ink as the
  // saturated subjects do.
  'maths': _topic('Maths', kMathsJade),
  'history': _topic('History', kSpectrum[17]),
  'psychology': _topic('Psychology', kSpectrum[9]),
  'weird_facts': _topic('Weird facts', kSpectrum[11]),
  'human_body': _topic('Human body', kSpectrum[14]),
  // Thinking is not a subject. Its cards are not economics or space applied
  // to reasoning — they are the reasoning itself, which is the app's own
  // voice, so they carry no hue at all. White is the one card that is not a
  // colour, and it happens to solve what a single hue could not: more than
  // half the deck lives here, and any colour would have made the whole app
  // that colour.
  'thinking': TopicStyle(
    name: 'Thinking',
    color: kThinkingWhite,
    ink: Color(0xFF10100C),
    tint: Color(0xFF16161A),
  ),
  'philosophy': _topic('Philosophy', kSpectrum[7]),
  // Offered, and with nothing written for them yet. They are switchable
  // because a subject the onboarding puts in front of you and then refuses
  // is worse than one that is simply quiet: picking one costs nothing, and
  // the day still fills, because Thinking is never off the deck.
  'sport': _topic('Sport', kSpectrum[1]),
  'cinema': _topic('Cinema', kSpectrum[8]),
  'music': _topic('Music', kSpectrum[10]),
  'art': _topic('Art', kSpectrum[12]),
  'medicine': _topic('Medicine', kSpectrum[15]),
  'food': _topic('Food', kSpectrum[16]),
  // One that came after the wheel was drawn. Its eighteen saturated hues
  // are all spoken for, so it takes the pale end instead: close to none of
  // them, and still a colour rather than Thinking's white.
  'life': _topic('Life', kLateSubjects[0]),
};

/// The hues of the subjects added after the eighteen: peach, for Life.
const List<Color> kLateSubjects = [Color(0xFFFFC49B)];

/// Blackboard jade, for Maths: a school blackboard's green, lit to glow like
/// the rest of the wheel. White on it is 3.6:1, between Pop culture's and
/// Psychology's.
const Color kMathsJade = Color(0xFF0E9A70);

/// The paper a reasoning card is printed on.
const Color kThinkingWhite = Color(0xFFF2F1EC);

/// Thinking by day ([DayGround]).
const Color kThinkingInk = Color(0xFF2B2B34);

/// Display order used by the topic picker and the profile chips: the
/// server's (`style.order`), then whatever it leaves out, as built.
List<String> get kTopicOrder {
  final List<String> said = AppStyle.now.order;
  if (said.isEmpty) return _order;
  return {...said.where(_order.contains), ..._order}.toList();
}

const List<String> _order = [
  'thinking',
  'science',
  'maths',
  'space',
  'psychology',
  'economics',
  'technology',
  'history',
  'human_body',
  'philosophy',
  'pop_culture',
  'nature',
  'language',
  'weird_facts',
  'sport',
  'cinema',
  'music',
  'art',
  'medicine',
  'food',
  'life',
];

/// Reverse lookup, display name -> key.
String? topicKeyForName(String name) {
  for (final e in kTopics.entries) {
    if (e.value.name == name) return e.key;
  }
  return null;
}
