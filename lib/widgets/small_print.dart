import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../remote/knobs.dart';

/// How strongly the small prints of a card with white ink are set, out of a
/// hundred: the source, the doors at the foot, the notes under an answer.
/// The card kit's pages take the same number (`small`, in their settings;
/// docs/cards/kit/astute-card.css).
const RemoteNumber kCardSmallPrint = RemoteNumber(
  'cards.smallPrint',
  fallback: 95,
  min: 60,
  max: 100,
);

/// [ink] a step quieter, for a card's small prints.
///
/// A dark ink can fade to [alpha] and still be read: on the palest of the
/// subjects' colours it keeps 4 to 1. White has nothing to spare. At full
/// strength it stands 3.3 to 1 on pink and red and 5.7 on violet, and at the
/// six tenths these prints were set in it fell to 2. So white fades no
/// further than [kCardSmallPrint], and is quieter by its size alone.
///
/// A difficult card's ink is the page's own (off-white on black) and has the
/// room to fade: only a pure white is a subject's.
Color quietInk(Color ink, double alpha) => ink.withValues(
  alpha: ink.computeLuminance() > .97
      ? math.max(alpha, kCardSmallPrint.value / 100)
      : alpha,
);
