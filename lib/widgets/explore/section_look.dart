/// How big a shelf's cards are, and the colour it is drawn in, as the
/// remote document says (a section's `size` and `style`, docs/explore/
/// core.md "Size and style").
///
/// Most card blocks read `size` themselves (a carousel's `xs` … `xl`). The
/// shelves Explore always had — the themed rows, the news, the month, the
/// moves — drew one size only; for them the engine puts a [ShelfScale]
/// over the section, and their rows grow or shrink with it: `s`, `m` (the
/// size they always had) or `l`. Every section, whatever its block, may
/// also say `style.accent` (the colour its name and marks are drawn in)
/// and `style.tint` (a soft panel of that colour behind the whole
/// section, a fill and never an outline), each a colour as `#RRGGBB`.
library;

import 'package:flutter/material.dart';

import '../../explore/explore_block.dart';
import '../dress.dart' show Pad;

/// The shelves the engine sizes with a [ShelfScale]: the ones that draw a
/// single size of their own and read no `size` themselves.
const Set<String> kScaledBlocks = {
  'stories',
  'debates',
  'did-you-know',
  'origins',
  'true-false',
  'practical',
  'sharpest',
  'what-if',
  'series',
  'unmask',
  'how-sure',
  'sixty',
  'surprise',
  'numbers',
  'month',
  'came-back',
  'move-sampling',
  'move-compared',
  'work',
  'news-today',
};

/// What each `size` makes of a scaled shelf's rows.
const Map<String, double> kShelfSizes = {'s': 0.86, 'm': 1.0, 'l': 1.2};

/// How much bigger than they always were a shelf's rows are drawn: 1 when
/// nothing says.
class ShelfScale extends InheritedWidget {
  const ShelfScale({super.key, required this.factor, required super.child});

  final double factor;

  /// The factor over [context], 1 with none.
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShelfScale>()?.factor ?? 1;

  @override
  bool updateShouldNotify(ShelfScale old) => old.factor != factor;
}

/// The colour a section's name and marks are drawn in, when it says.
class ShelfAccent extends InheritedWidget {
  const ShelfAccent({super.key, required this.colour, required super.child});

  final Color colour;

  static Color? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShelfAccent>()?.colour;

  @override
  bool updateShouldNotify(ShelfAccent old) => old.colour != colour;
}

/// A colour written `#RRGGBB` (or `RRGGBB`), or null.
Color? colourOf(Object? raw) {
  if (raw is! String) return null;
  final String hex = raw.startsWith('#') ? raw.substring(1) : raw;
  if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(hex)) return null;
  return Color(0xFF000000 | int.parse(hex, radix: 16));
}

/// [child], the drawing of [section], with what the section says of its
/// size and its colours laid over it; [child] itself when it says nothing.
Widget sectionLook(ExploreSection section, Widget child) {
  Widget out = child;
  final double? factor = kScaledBlocks.contains(section.block)
      ? kShelfSizes[section.size]
      : null;
  if (factor != null && factor != 1) {
    out = ShelfScale(factor: factor, child: out);
  }
  final Map<String, Object?> style = section.style;
  final Color? accent = colourOf(style['accent']);
  if (accent != null) out = ShelfAccent(colour: accent, child: out);
  final Color? tint = colourOf(style['tint']);
  if (tint != null) out = _Tinted(tint: tint, child: out);
  return out;
}

/// A soft fill of [tint] behind a section, deeper at night so it reads on
/// the dark page as on paper.
class _Tinted extends StatelessWidget {
  const _Tinted({required this.tint, required this.child});

  final Color tint;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool night = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            tint.withValues(alpha: night ? 0.16 : 0.10),
            tint.withValues(alpha: night ? 0.06 : 0.04),
          ],
        ),
      ),
      child: Pad(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: child,
      ),
    );
  }
}
