/// A drawn card as a poster: its question and its drawing, whole, in the
/// card's own proportion, with its subject over them in the app's type.
///
/// Explore said every card in words, and the cards the owner loves most are
/// the drawn ones: the best the app has could not be seen anywhere on it
/// (the study of 29 December 2026). The pictures are those of the finished
/// day's shelf (tool/cards/thumbs.cjs, thumbs/poster/): the front with what
/// is only to be tapped taken out, so nothing is new on the site. What is
/// too small to read on them, the subject's name and the card's tag, is cut
/// off with the head of the picture, and the name set again over it at a
/// size of its own.
///
/// Only the cards marked best (`pick` 2) are shown so, never a hard one (the
/// owner had those pictures taken off Explore on 18 December), and none of
/// those named in `explore.posterOff`: a drawing that says nothing small.
library;

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../models/pill.dart';
import '../../remote/knobs.dart';
import '../../theme.dart';
import '../card_edge.dart';
import '../hard_ring.dart';
import '../scaled_text.dart';
import '../subject_icon.dart';
import '../web/card_thumb.dart';

/// Whether Explore shows its best drawn cards as posters: on the top list
/// and in the feed. Off, every card there is in words.
const RemoteFlag kPosters = RemoteFlag('explore.posters', fallback: true);

/// The cards never shown as posters: a drawing that is a grid of dots, an
/// empty chart or an empty road waiting for a finger, or a screen of small
/// labels, says nothing at this size.
const RemoteCardList kPosterOff = RemoteCardList(
  'explore.posterOff',
  fallback: [
    'life-death-penalty-homosexuality',
    'philosophy-zeno-4',
    'technology-louvre-blind-spots',
    'maths-two-tiles-never',
    'psychology-who-holds-wheel',
    'technology-messina-record-span',
    'thinking-airport-tells',
  ],
);

/// [pills] with the ones that can stand as posters first, else as they were:
/// a list numbered from one opens on the best that can be seen of it.
List<Pill> drawnFirst(List<Pill> pills) => [
  for (final bool drawn in const [true, false])
    ...pills.where((p) => PosterCard.fits(p) == drawn),
];

class PosterCard extends StatelessWidget {
  const PosterCard({
    super.key,
    required this.pill,
    required this.width,
    this.named = true,
    this.read = false,
    this.radius = 20,
    this.readKey,
  });

  final Pill pill;

  /// How wide it stands; its height follows ([heightFor]).
  final double width;

  /// Whether the subject's name is by its mark: not on the subject's page.
  final bool named;

  /// Read already: a tick at the end of its head.
  final bool read;

  final double radius;

  /// The tick's key, where a place names it.
  final Key? readKey;

  /// Whether [pill] can stand as a poster.
  static bool fits(Pill pill) =>
      pill.pick >= 2 &&
      pill.difficulty != Difficulty.hard &&
      !HardRing.on(pill) &&
      CardThumb.has(pill, CardSide.front) &&
      !kPosterOff.value.contains(pill.id);

  /// The picture as it was taken, and the band of it that is shown: from
  /// under its own head, over its question, to the foot of its drawing. The
  /// same on every one of them (web/cards/thumbs/poster/, measured on the
  /// sixty-one: heads end at 47, questions begin at 59, drawings end by 501).
  static const double _of = 366;
  static const double _tall = 566;
  static const double _from = 53;
  static const double _to = 506;

  /// The picture's own margin, which the head keeps to.
  static const double _margin = 28;

  /// The head's words and the room under them, in points at any width.
  static const double _head = 23;

  /// The room under the drawing.
  static const double _foot = 6;

  static double _scale(double width) => width / _of;

  /// How tall a poster [width] wide stands.
  static double heightFor(double width) =>
      _scale(width) * (25 + _to - _from) + _head + _foot;

  /// How wide a poster as tall as [height] is.
  static double widthFor(double height) =>
      (height - _head - _foot) / (25 + _to - _from) * _of;

  @override
  Widget build(BuildContext context) {
    final double s = _scale(width);
    final double head = 25 * s + _head;
    final Color ground = CardThumb.groundFor(pill, context.p);
    final Color ink = _inkOn(ground);
    return Semantics(
      container: true,
      image: true,
      label:
          '${context.l10n.subjectOf(pill.topic)}. ${pill.question}'
          '${read ? '. ${context.l10n.readMark}' : ''}',
      excludeSemantics: true,
      child: Container(
        width: width,
        height: heightFor(width),
        clipBehavior: Clip.antiAlias,
        decoration: cardFace(context, ground, radius: radius),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: head - _from * s,
              width: width,
              height: _tall * s,
              child: CardThumb(
                pill: pill,
                side: CardSide.front,
                shelf: true,
                fallback: _words(s, ground, ink),
              ),
            ),
            // The picture's own head, under the ground it is on.
            Positioned(
              left: 0,
              top: 0,
              right: 0,
              height: head,
              child: ColoredBox(
                color: ground,
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    _margin * s,
                    25 * s,
                    _margin * s * .8,
                    0,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: SizedBox(height: 16, child: _title(context, ink)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _title(BuildContext context, Color ink) => Row(
    children: [
      CardMark(pill: pill, size: 14, ink: ink),
      if (named) ...[
        const SizedBox(width: 6),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              context.l10n.subjectOf(pill.topic).toUpperCase(),
              maxLines: 1,
              style: AppText.label(
                size: 12,
                weight: FontWeight.w700,
                spacing: 1.1,
                color: ink.withValues(alpha: ink == Colors.white ? .86 : .78),
              ),
            ),
          ),
        ),
      ],
      if (read) ...[
        if (!named) const Spacer(),
        const SizedBox(width: 6),
        Icon(
          Icons.check_circle_rounded,
          key: readKey,
          size: 14,
          color: ink.withValues(alpha: .8),
        ),
      ],
    ],
  );

  /// The card in words, where its picture will not come.
  Widget _words(double s, Color ground, Color ink) => ColoredBox(
    color: ground,
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        _margin * s,
        _from * s + 4,
        _margin * s,
        (_tall - _to) * s + 6,
      ),
      child: ScaledText(
        text: pill.question,
        min: 12,
        max: (34 * s).clamp(15, 30),
        alignment: Alignment.topLeft,
        styleFor: (size) => AppText.display(
          size: size,
          weight: FontWeight.w600,
          height: 1.14,
          spacing: -0.4 * size / 15,
          color: ink,
        ),
      ),
    ),
  );

  /// What is written on the ground a card's page is painted in: the card's
  /// own ink, or, on a page with a ground of its own, black or white.
  Color _inkOn(Color ground) => ground == pill.color
      ? pill.ink
      : ground.computeLuminance() > .36
      ? const Color(0xFF10100C)
      : Colors.white;
}
