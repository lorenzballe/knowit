/// The sign of what a step has the reader do: cards to turn, something to
/// read, things to join, to put in order, to throw to a side, a number to
/// guess, a side to take, a text to look into, a talk; a course; the
/// questions a chapter ends on. Drawn on the subjects' own grid, at their
/// weight (subject_icons.dart), so that a row of them is one hand.
library;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'paths.dart';

/// By what a step is ([stepSign]).
const Map<String, String> kStepSigns = {
  'cards':
      'M6 7.5h7.5a2 2 0 0 1 2 2V19a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V9.5a2 2 0 0 1 2-2z '
      'M8.5 3.5H18a2 2 0 0 1 2 2V16',
  'course':
      'M12 5L2.5 9.75 12 14.5l9.5-4.75z '
      'M6.5 11.9v4.35c1.5 1.35 3.4 2 5.5 2s4-.65 5.5-2V11.9 M21.5 9.75v5',
  'check':
      'M12 3.5a8.5 8.5 0 1 0 0 17 8.5 8.5 0 1 0 0-17z '
      'M9.5 9.7a2.5 2.5 0 1 1 3.7 2.2c-.8.45-1.2.95-1.2 1.9 M12 16.7h.01',
  'read':
      'M12 6.6C10 5.1 7 4.6 3.5 4.9v13c3.5-.3 6.5.2 8.5 1.7 '
      '2-1.5 5-2 8.5-1.7v-13C17 4.6 14 5.1 12 6.6z M12 6.6v13',
  'match':
      'M7.4 6a2.4 2.4 0 1 1-4.8 0 2.4 2.4 0 0 1 4.8 0z '
      'M21.4 18a2.4 2.4 0 1 1-4.8 0 2.4 2.4 0 0 1 4.8 0z '
      'M7.2 6h3a2.5 2.5 0 0 1 2.5 2.5v7a2.5 2.5 0 0 0 2.5 2.5h1.4 '
      'M21.4 6h-4.8 M7.4 18H2.6',
  'order':
      'M3.5 6h5 M3.5 12h8 M3.5 18h11 M18.5 5v14 M15.3 15.8l3.2 3.2 3.2-3.2',
  'sort':
      'M12 4v16 M8.2 12H2.8 M5.6 8.8L2.5 12l3.1 3.2 '
      'M15.8 12h5.4 M18.4 8.8l3.1 3.2-3.1 3.2',
  'guess': 'M2.8 12h5.4 M15.8 12h5.4 M12 8.2a3.8 3.8 0 1 0 0 7.6 3.8 3.8 0 1 0 0-7.6z',
  'side':
      'M12 3.8v16.4 M8 20.2h8 M4.8 7h14.4 '
      'M4.8 7l-2.6 6.4a2.8 2.8 0 0 0 5.2 0z M19.2 7l-2.6 6.4a2.8 2.8 0 0 0 5.2 0z',
  'spot':
      'M2.5 12S6 5.6 12 5.6 21.5 12 21.5 12 18 18.4 12 18.4 2.5 12 2.5 12z '
      'M12 9.2a2.8 2.8 0 1 0 0 5.6 2.8 2.8 0 1 0 0-5.6z',
  'page': 'M12 3.2l2.2 6.6 6.6 2.2-6.6 2.2-2.2 6.6-2.2-6.6L3.2 12l6.6-2.2z',
  'talk':
      'M6.5 4h11A2.5 2.5 0 0 1 20 6.5v7a2.5 2.5 0 0 1-2.5 2.5H11l-4.5 4v-4'
      'A2.5 2.5 0 0 1 4 13.5v-7A2.5 2.5 0 0 1 6.5 4z',
};

/// Which of [kStepSigns] says what [step] is.
String stepSign(PathStep step) => switch (step) {
  CardsStep() => 'cards',
  LessonsStep() => 'course',
  ActStep(:final act) => act.sign,
  ReadStep() => 'read',
  CheckStep() => 'check',
};

class StepIcon extends StatelessWidget {
  const StepIcon({
    super.key,
    required this.sign,
    required this.size,
    required this.ink,
    this.stroke = 1.9,
  });

  /// One of [kStepSigns].
  final String sign;
  final double size;
  final Color ink;
  final double stroke;

  @override
  Widget build(BuildContext context) {
    final String? d = kStepSigns[sign];
    return SizedBox.square(
      dimension: size,
      child: d == null
          ? null
          : SvgPicture.string(
              '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
              'fill="none" stroke="#000" stroke-width="$stroke" '
              'stroke-linecap="round" stroke-linejoin="round">'
              '<path d="$d"/></svg>',
              colorFilter: ColorFilter.mode(ink, BlendMode.srcIn),
            ),
    );
  }
}
