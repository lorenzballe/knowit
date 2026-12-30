/// How a screen wears what the server says of it (lib/remote/style.dart):
/// the scope a screen is under, and the pieces every screen is spaced with.
library;

import 'package:flutter/widgets.dart';

import '../remote/style.dart';

/// What is said of the screen this is in, for whatever is drawn on it.
class Dress extends InheritedWidget {
  const Dress({super.key, required this.style, required super.child});

  final ScreenStyle style;

  /// The style of the screen [context] is in; as built outside of one.
  static ScreenStyle of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Dress>()?.style ??
      ScreenStyle.asBuilt;

  @override
  bool updateShouldNotify(Dress old) => !identical(old.style, style);
}

/// A screen, or a sheet, dressed by its [name]. `ScreenView` puts one round
/// every screen, `raiseSheet` one round every sheet.
///
/// The same widgets are here whatever is said, so that a document arriving
/// while the reader is on a screen changes how it looks and nothing it holds.
class Dressed extends StatelessWidget {
  const Dressed({super.key, required this.name, required this.child});

  final String name;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ScreenStyle style = AppStyle.now.screen(name);
    final MediaQueryData media = MediaQuery.of(context);
    return Dress(
      style: style,
      child: MediaQuery(
        data: style.letters.isSame
            ? media
            : media.copyWith(
                textScaler: LettersOf(media.textScaler, style.letters),
              ),
        child: child,
      ),
    );
  }
}

/// The room between two things, one above the other: `SizedBox(height: …)`,
/// but one the server can tell anew, for the whole app or on one screen.
class Gap extends StatelessWidget {
  const Gap(this.size, {super.key}) : _across = false;

  /// The room between two things side by side.
  const Gap.across(this.size, {super.key}) : _across = true;

  final double size;
  final bool _across;

  @override
  Widget build(BuildContext context) {
    final double room = Dress.of(context).gaps(AppStyle.now.gaps(size));
    return _across ? SizedBox(width: room) : SizedBox(height: room);
  }
}

/// [padding] as the server has it: each of its sides by the size it is.
/// Only what is written as sides can be told anew.
EdgeInsetsGeometry margins(BuildContext context, EdgeInsetsGeometry padding) {
  final Sizes here = Dress.of(context).margins, all = AppStyle.now.margins;
  if (here.by.isEmpty && all.by.isEmpty) return padding;
  // Never by a share: a side is often the room a phone's own bar takes, with
  // something added, and only a size said by itself is known to be ours.
  double side(double v) {
    final double w = all.by[v] ?? v;
    return here.by[w] ?? w;
  }

  return switch (padding) {
    EdgeInsets(:final left, :final top, :final right, :final bottom) =>
      EdgeInsets.fromLTRB(side(left), side(top), side(right), side(bottom)),
    EdgeInsetsDirectional(
      :final start,
      :final top,
      :final end,
      :final bottom,
    ) =>
      EdgeInsetsDirectional.fromSTEB(
        side(start),
        side(top),
        side(end),
        side(bottom),
      ),
    _ => padding,
  };
}

/// `Padding`, but one the server can tell anew ([margins]).
class Pad extends StatelessWidget {
  const Pad({super.key, required this.padding, this.child});

  final EdgeInsetsGeometry padding;
  final Widget? child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: margins(context, padding), child: child);
}

/// Corners [size] round, as the server has them.
BorderRadius rounded(double size) =>
    BorderRadius.circular(AppStyle.now.corners(size));
