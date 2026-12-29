/// A card that is a picture with its words on the foot of it, and the way on
/// in a disc: a step of a path, a lesson, a book left halfway. A row of them
/// is a row of pictures, each of its own thing, where three grey lines with
/// an arrow each said the same and showed nothing.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../paths/path_steps.dart' show PathBars;
import '../remote/knobs.dart';
import '../theme.dart';
import 'fit_text.dart';

/// How wide and how tall a card of the row is, in points (`going.wide`,
/// `going.tall`): wide enough for a name in two lines, narrow enough for the
/// next card to show that the row goes on.
const RemoteNumber kGoingWide = RemoteNumber(
  'going.wide',
  fallback: 300,
  min: 220,
  max: 360,
);
const RemoteNumber kGoingTall = RemoteNumber(
  'going.tall',
  fallback: 236,
  min: 180,
  max: 320,
);

/// The paper of what is pressed on a picture, and its ink.
const Color kPicturePaper = Color(0xFFFFF7EA);
const Color kPictureInk = Color(0xFF10100C);

class PictureCard extends StatelessWidget {
  const PictureCard({
    super.key,
    required this.picture,
    required this.kicker,
    required this.title,
    required this.line,
    this.short,
    this.shares = const [],
    this.colour = Colors.white,
    this.ground = Colors.black,
    this.solid = false,
    required this.onTap,
    required this.onGo,
    this.goKey,
  });

  /// What fills it, edge to edge.
  final Widget picture;

  /// Whose it is, what comes next, and how far or how long.
  final String kicker;
  final String title;
  final String line;

  /// What [line] says where there is no room for all of it; null, it is cut.
  final String? short;

  /// How far each part of it is, of 1, and the colour of what is done; none,
  /// no bars.
  final List<double> shares;
  final Color colour;

  /// What the picture darkens to under the words. [solid], the picture ends
  /// there: one too short for the card goes into the dark of its own colour.
  final Color ground;
  final bool solid;

  final VoidCallback onTap;

  /// The disc: straight on, without the page in between.
  final VoidCallback onGo;
  final Key? goKey;

  static const double _title = 22, _small = 13.5;

  /// How tall it is at the reader's text size: what larger words take more
  /// is added, and the picture keeps its own room.
  static double heightFor(BuildContext context) {
    final TextScaler t = MediaQuery.textScalerOf(context);
    double words(double title, double small) =>
        title * 1.14 * 2 + small * 1.3 * 2;
    return kGoingTall.value +
        math.max(
          0,
          words(t.scale(_title), t.scale(_small)) - words(_title, _small),
        );
  }

  @override
  Widget build(BuildContext context) {
    const Color quiet = Color(0xD6FFFFFF);
    final TextStyle small = AppText.body(
      size: _small,
      weight: FontWeight.w600,
      height: 1.3,
      color: quiet,
    );
    return Semantics(
      button: true,
      container: true,
      label: '$kicker. $title. $line',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ExcludeSemantics(child: picture),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: solid
                        ? const [0.3, 0.56, 0.8]
                        : const [0.34, 0.62, 1],
                    colors: [
                      ground.withValues(alpha: 0),
                      ground.withValues(alpha: solid ? 0.72 : 0.54),
                      ground.withValues(alpha: solid ? 1 : 0.88),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 16, 18),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: ExcludeSemantics(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  kicker,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: small,
                                ),
                                const SizedBox(height: 3),
                                FitText(
                                  title,
                                  maxLines: 2,
                                  minSize: 15,
                                  wholeWords: true,
                                  balanced: true,
                                  style: AppText.display(
                                    size: _title,
                                    weight: FontWeight.w600,
                                    height: 1.14,
                                    spacing: -0.5,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                _Line(
                                  line,
                                  short: short,
                                  style: small.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        PictureGo(
                          key: goKey,
                          label: '${context.l10n.pathContinue}: $title',
                          onTap: onGo,
                        ),
                      ],
                    ),
                    if (shares.isNotEmpty) ...[
                      const SizedBox(height: 13),
                      PathBars(
                        shares: shares,
                        colour: colour,
                        track: const Color(0x47FFFFFF),
                        height: 3.5,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A line that is never cut in the middle of what it says: a hair smaller
/// where that is enough for all of it, else [short] in its place (a small
/// phone, German).
class _Line extends StatelessWidget {
  const _Line(this.text, {required this.short, required this.style});

  final String text;
  final String? short;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final double full = style.fontSize!;
      for (final double size in [full, full - 0.5, full - 1]) {
        final TextStyle at = style.copyWith(fontSize: size);
        final TextPainter painter = TextPainter(
          text: TextSpan(
            text: text,
            style: DefaultTextStyle.of(context).style.merge(at),
          ),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout(maxWidth: box.maxWidth);
        final bool whole = !painter.didExceedMaxLines;
        painter.dispose();
        if (whole) return Text(text, maxLines: 1, style: at);
      }
      return Text(
        short ?? text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style,
      );
    },
  );
}

/// The way on: an arrow on a disc of paper, over a picture.
class PictureGo extends StatelessWidget {
  const PictureGo({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: const SizedBox.square(
        dimension: 44,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: kPicturePaper,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.arrow_forward_rounded,
            size: 22,
            color: kPictureInk,
          ),
        ),
      ),
    ),
  );
}
