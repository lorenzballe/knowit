import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../data/subject_icons.dart';
import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../remote/knobs.dart';

/// The subject's own mark, recoloured to whatever ink it sits on.
///
/// One widget for every place a subject is named with its mark beside it —
/// the shelf, the chips, the line about tomorrow — so the marks cannot come
/// out at two weights or two sizes depending on which screen drew them.
class SubjectIcon extends StatelessWidget {
  const SubjectIcon({
    super.key,
    required this.subject,
    required this.size,
    required this.ink,
    this.stroke = 1.9,
  });

  final String subject;
  final double size;
  final Color ink;

  /// The line's weight on the 24-unit grid. The one weight everywhere, except
  /// where the mark is drawn large behind a card as its signature.
  final double stroke;

  @override
  Widget build(BuildContext context) {
    final String svg = subjectIconSvg(subject, stroke: stroke);
    if (svg.isEmpty) return SizedBox(width: size, height: size);
    return SizedBox(
      width: size,
      height: size,
      child: SvgPicture.string(
        svg,
        colorFilter: ColorFilter.mode(ink, BlendMode.srcIn),
      ),
    );
  }
}

/// A subject at a glance: its mark on a disc of its own colour.
///
/// Where a list names a subject in passing — a kept card, a day in the
/// archive, a chip to narrow a shelf — it used to be a square of colour, a
/// few pixels that said "some subject" and left the reader to remember which
/// colour was which. The mark says which. The disc keeps the colour, so the
/// two ways of knowing a subject are on the same spot.
class SubjectBadge extends StatelessWidget {
  const SubjectBadge({
    super.key,
    required this.subject,
    required this.color,
    required this.ink,
    this.size = 20,
  });

  /// The subject's name as the cards carry it ('Space', 'Weird facts').
  final String subject;
  final Color color;
  final Color ink;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        // Thinking's near-white would vanish on paper without an edge.
        border: color.computeLuminance() > 0.8
            ? Border.all(color: ink.withValues(alpha: 0.16), width: 0.8)
            : null,
      ),
      child: SubjectIcon(subject: subject, size: size * 0.6, ink: ink),
    );
  }
}

/// A card's mark in its head: its subject's, and, on a card of another
/// subject that trains a reasoning move too ([Pill.thinksToo]), Thinking's
/// lightbulb beside it, the same size and ink. The card stays its subject's:
/// the lightbulb only says it is thinking as well.
class CardMark extends StatelessWidget {
  const CardMark({
    super.key,
    required this.pill,
    required this.size,
    required this.ink,
  });

  final Pill pill;
  final double size;
  final Color ink;

  /// 1: the lightbulb beside the subject's mark; 0: the subject's alone
  /// (`cards.secondMark`). Off since 23 December 2026: on a wall of cards
  /// two signs on some and one on others read as noise, with nothing there
  /// to say what the second meant. "Why this card" still says it.
  static const RemoteNumber kSecondMark = RemoteNumber(
    'cards.secondMark',
    fallback: 0,
    min: 0,
    max: 1,
  );

  @override
  Widget build(BuildContext context) {
    final Widget own = SubjectIcon(subject: pill.topic, size: size, ink: ink);
    if (!pill.thinksToo || kSecondMark.value == 0) return own;
    return Row(
      key: ValueKey('thinks-too-${pill.id}'),
      mainAxisSize: MainAxisSize.min,
      children: [
        own,
        SizedBox(width: (size * 0.28).roundToDouble()),
        Semantics(
          label: context.l10n.subjectOf('Thinking'),
          child: SubjectIcon(subject: 'Thinking', size: size, ink: ink),
        ),
      ],
    );
  }
}
