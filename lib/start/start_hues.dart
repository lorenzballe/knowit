/// The colours the start is lit by. White until the reader has said
/// something; then the colour of what they said, and, from the three
/// subjects they love on, those three: every page after it is lit by them,
/// and so are the glass they choose on and their pass.
///
/// Each is two colours, from its heart to its edge: an edge warmer or deeper
/// than the heart, because a colour that only darkens turns to mud (a dark
/// yellow is olive, a dark fire is not).
library;

import 'package:flutter/painting.dart';

import '../screens/mix_screen.dart' show kMixSubjects;
import '../state/personal_answers.dart';

typedef StartHue = (Color heart, Color edge);

/// Every subject's light.
const Map<String, StartHue> kSubjectLight = {
  'economics': (Color(0xFFFFD400), Color(0xFFFF5C00)),
  'sport': (Color(0xFF9BFF1F), Color(0xFF00B35C)),
  'nature': (Color(0xFF2BE86B), Color(0xFF008F6B)),
  'science': (Color(0xFF1FF0B4), Color(0xFF008C8C)),
  'maths': (Color(0xFF1CCB92), Color(0xFF00707A)),
  'language': (Color(0xFF24E6E6), Color(0xFF0078C8)),
  'technology': (Color(0xFF1FB0FF), Color(0xFF1450E0)),
  'space': (Color(0xFF3F6DFF), Color(0xFF3A1FD0)),
  'philosophy': (Color(0xFF6A86FF), Color(0xFF4A2FE0)),
  'cinema': (Color(0xFF8A5CFF), Color(0xFF5A18D8)),
  'psychology': (Color(0xFFA86BFF), Color(0xFF6A22E0)),
  'music': (Color(0xFFCC4DFF), Color(0xFF7A1FE0)),
  'weird_facts': (Color(0xFFEA5CFF), Color(0xFF9A1FD8)),
  'art': (Color(0xFFFF2FB4), Color(0xFFB0109A)),
  'pop_culture': (Color(0xFFFF5A94), Color(0xFFD0186A)),
  'human_body': (Color(0xFFFF4A72), Color(0xFFC8143F)),
  'medicine': (Color(0xFFFF5A48), Color(0xFFD0142F)),
  'food': (Color(0xFFFF8A2A), Color(0xFFE8281F)),
  'history': (Color(0xFFFFB01A), Color(0xFFF0361A)),
  'life': (Color(0xFFFFC4A0), Color(0xFFF05A6E)),
};

/// The yellows and the oranges as they light a whole page: spread over the
/// dark they would go brown, so from far away they are a sunset.
const Map<String, StartHue> _far = {
  'history': (Color(0xFFFF7A4A), Color(0xFFE0262A)),
  'economics': (Color(0xFFFF8F5A), Color(0xFFF0402A)),
  'food': (Color(0xFFFF6A4A), Color(0xFFD01C34)),
  'life': (Color(0xFFFF9A8A), Color(0xFFD83A74)),
  'sport': (Color(0xFF4BE86A), Color(0xFF0A9A68)),
};

/// The light of each reason.
const Map<LearnWhy, StartHue> kReasonLight = {
  LearnWhy.curiosity: (Color(0xFF9A6BFF), Color(0xFF5A22E8)),
  LearnWhy.work: (Color(0xFF4C8AFF), Color(0xFF1C3FE0)),
  LearnWhy.impress: (Color(0xFFFF5A8A), Color(0xFFD01858)),
  LearnWhy.social: (Color(0xFF22DDB4), Color(0xFF00807E)),
};

/// The whole colour of a reason once it is picked, flat as the subjects'
/// tiles are.
const Map<LearnWhy, Color> kReasonColour = {
  LearnWhy.curiosity: Color(0xFF6E3AFF),
  LearnWhy.work: Color(0xFF2B5CFF),
  LearnWhy.impress: Color(0xFFFF2D5F),
  LearnWhy.social: Color(0xFF0E9A70),
};

/// The goal's and the promise's: the flame's own.
const List<StartHue> kFireLight = [
  (Color(0xFFFF7A2A), Color(0xFFF0301C)),
  (Color(0xFFFF5A24), Color(0xFFD81C28)),
  (Color(0xFFFF3B45), Color(0xFFA80C4A)),
];

/// The three a page is lit by where the reader has not picked theirs: the
/// pass of who comes back, and every page of who passed the subjects over.
const List<String> kStartPlainThree = ['history', 'space', 'psychology'];

/// The three colours of [loved]: fewer than three are said again in turn,
/// and none are [kStartPlainThree].
List<StartHue> startThree(List<String> loved) {
  final List<String> all = [
    for (final String k in loved)
      if (kSubjectLight.containsKey(k)) k,
  ];
  final List<String> of = all.isEmpty ? kStartPlainThree : all;
  return [for (int i = 0; i < 3; i++) kSubjectLight[of[i % of.length]]!];
}

/// The same three as they light a page from above.
List<StartHue> startFar(List<String> loved) {
  final List<String> all = [
    for (final String k in loved)
      if (kSubjectLight.containsKey(k)) k,
  ];
  final List<String> of = all.isEmpty ? kStartPlainThree : all;
  return [
    for (int i = 0; i < 3; i++)
      _far[of[i % of.length]] ?? kSubjectLight[of[i % of.length]]!,
  ];
}

/// The gift's: three cool ones, for a page with its own ring of colours.
final List<StartHue> kGiftLight = startFar(const [
  'technology',
  'psychology',
  'art',
]);

/// The whole colour of the [i]th subject loved, flat as its tile is; of the
/// plain three where none is.
Color startFlat(List<String> loved, int i) {
  final List<String> of = [
    for (final String k in loved)
      if (kSubjectLight.containsKey(k)) k,
  ];
  final List<String> from = of.isEmpty ? kStartPlainThree : of;
  final String key = from[i % from.length];
  return kMixSubjects.firstWhere((s) => s.key == key).color;
}
