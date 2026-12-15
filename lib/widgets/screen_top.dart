import 'dart:math' as math;

import 'dart:ui' show FlutterView;

import 'package:flutter/widgets.dart';

/// How deep the status bar (and the Dynamic Island, the notch) reaches
/// from the top of the screen, even inside a modal bottom sheet.
///
/// A sheet raised with showModalBottomSheet is laid out under a
/// MediaQuery with its top padding taken away (padding and viewPadding
/// both read 0 there), so a sheet that measured its room with
/// `MediaQuery.paddingOf(context).top` grew up into the clock and the
/// battery. The window's own insets are never taken away: the larger of
/// the two is what is really covered.
double screenTopOf(BuildContext context) {
  final double here = MediaQuery.maybePaddingOf(context)?.top ?? 0;
  final FlutterView? view = View.maybeOf(context);
  if (view == null) return here;
  final double window = view.viewPadding.top / view.devicePixelRatio;
  return math.max(here, window);
}
