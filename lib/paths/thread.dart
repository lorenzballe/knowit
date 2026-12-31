/// The thread a path is walked along, wherever it is shown: its line and its
/// discs, the rows behind the reader and ahead of them, and the one card that
/// is open, lit, for what there is to do now. A path's chapters are on it on
/// its subject's page (sign_card.dart), a chapter's steps on the chapter's
/// (chapter_page.dart).
library;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme.dart';
import '../widgets/balanced_text.dart';
import '../widgets/fit_text.dart';
import '../widgets/press_scale.dart';
import 'path_steps.dart';
import 'sign.dart';

/// How far in the thread stands, the width of a disc on it, and how far from
/// the disc's near side the words beside it begin.
const double kThreadSide = 24;
const double kThreadDisc = 30;
const double kThreadWords = 50;

/// The thread as far as a row goes: down to its disc in one colour, and on
/// from it in another.
class ThreadLine extends CustomPainter {
  const ThreadLine({
    this.above,
    this.below,
    this.disc,
    this.side = kThreadSide,
  });

  final Color? above, below;

  /// How far down the row its disc stands; null, half way.
  final double? disc;
  final double side;

  @override
  void paint(Canvas canvas, Size size) {
    final double x = side + kThreadDisc / 2;
    final double y = disc ?? size.height / 2;
    final Paint paint = Paint()..strokeWidth = 2.5;
    if (above case final Color c) {
      canvas.drawLine(Offset(x, 0), Offset(x, y), paint..color = c);
    }
    if (below case final Color c) {
      canvas.drawLine(Offset(x, y), Offset(x, size.height), paint..color = c);
    }
  }

  @override
  bool shouldRepaint(ThreadLine old) =>
      old.above != above ||
      old.below != below ||
      old.disc != disc ||
      old.side != side;
}

/// The thread's colour where nobody has walked it yet.
Color threadAhead(Palette p) =>
    p.isDark ? const Color(0xFF3B3A36) : p.lineStrong;

/// A disc of the thread: full, with its tick, once what it stands for is
/// done; until then its number.
class ThreadDisc extends StatelessWidget {
  const ThreadDisc({
    super.key,
    this.number,
    this.sign,
    required this.fill,
    required this.ink,
    this.ring,
  });

  final int? number;
  final IconData? sign;

  /// What it is full of: the thread passes behind it, and never shows
  /// through.
  final Color fill;
  final Color? ring;
  final Color ink;

  @override
  Widget build(BuildContext context) => Container(
    width: kThreadDisc,
    height: kThreadDisc,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: fill,
      border: ring == null ? null : Border.all(color: ring!, width: 1.6),
    ),
    child: sign != null
        ? Icon(sign, size: 18, color: ink)
        : Text(
            number == null ? '' : '$number',
            textScaler: TextScaler.noScaling,
            style: AppText.display(size: 14.5, height: 1, color: ink),
          ),
  );
}

/// What is behind the reader, or ahead of them: on one line, a tap from being
/// opened.
class ThreadRow extends StatelessWidget {
  const ThreadRow({
    super.key,
    required this.title,
    required this.look,
    this.done = false,
    this.now = false,
    this.number,
    this.sign,
    this.end,
    this.above,
    this.below,
    this.side = kThreadSide,
    this.size = 21,
    this.ground,
    required this.onTap,
  });

  final String title;
  final PathLook look;

  /// Whether it is done, or the one the reader is in.
  final bool done, now;
  final int? number;

  /// What its disc has in place of a number.
  final IconData? sign;

  /// What the row ends on.
  final Widget? end;
  final Color? above, below;
  final double side, size;

  /// What it is laid on; null, the page.
  final Color? ground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final bool lit = done || now;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: CustomPaint(
          painter: ThreadLine(above: above, below: below, side: side),
          child: Row(
            children: [
              SizedBox(width: side),
              ThreadDisc(
                number: number,
                sign: done
                    ? Icons.check_rounded
                    : number == null
                    ? sign
                    : null,
                fill: lit ? look.colour : ground ?? p.surface,
                ink: lit ? look.ink : p.inkMuted,
                ring: lit ? null : p.inkFaint,
              ),
              const SizedBox(width: kThreadWords - kThreadDisc),
              Expanded(
                child: Pad(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: BalancedText(
                    title,
                    style: AppText.display(
                      size: size,
                      height: 1.16,
                      spacing: -0.02 * size,
                      color: lit ? p.ink : p.ink.withValues(alpha: 0.72),
                    ),
                  ),
                ),
              ),
              if (end != null) ...[
                const Gap.across(12),
                // Large type goes on two lines there, not over the name.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.34,
                  ),
                  child: end,
                ),
              ],
              SizedBox(width: side),
            ],
          ),
        ),
      ),
    );
  }
}

/// What there is to do now, open: a card in the chapter's colour, lit from
/// above as its sign is, and all of it is the way on.
class ThreadCard extends StatelessWidget {
  const ThreadCard({
    super.key,
    required this.name,
    required this.look,
    this.number,
    this.sign,
    required this.kicker,
    required this.title,
    this.ask,
    this.shut = false,
    this.above,
    this.below,
    this.side = kThreadSide,
    this.margin = const EdgeInsets.fromLTRB(12, 8, 12, 12),
    this.size = 27,
    required this.onTap,
  });

  /// The name it is known by (its key).
  final String name;
  final PathLook look;

  /// What its disc says; none, and it has no disc: its words begin where the
  /// card does.
  final int? number;
  final IconData? sign;
  final String kicker, title;

  /// What it answers: the reason to take it.
  final String? ask;

  /// Whether it waits for the ones before it.
  final bool shut;
  final Color? above, below;
  final double side;
  final EdgeInsets margin;

  /// How large its title is.
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool disc = number != null || sign != null;
    final EdgeInsetsDirectional under = EdgeInsetsDirectional.only(
      start: disc ? kThreadWords : 0,
    );
    final Widget kind = FitText(
      kicker,
      maxLines: 1,
      minSize: 12.5,
      ellipsis: true,
      style: AppText.body(
        size: 15,
        weight: FontWeight.w600,
        height: 1.3,
        color: look.ink,
      ),
    );
    return CustomPaint(
      painter: ThreadLine(above: above, below: below, disc: 60, side: side),
      child: Pad(
        padding: margin,
        child: Semantics(
          button: true,
          child: PressScale(
            live: true,
            child: GestureDetector(
              key: ValueKey(name),
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: litCard(look.colour),
                  borderRadius: rounded(disc ? 26 : 20),
                ),
                child: Pad(
                  padding: EdgeInsets.fromLTRB(
                    disc ? side - margin.left : 18,
                    disc ? 18 : 14,
                    disc ? 16 : 14,
                    disc ? 20 : 16,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (disc)
                              Row(
                                children: [
                                  ThreadDisc(
                                    number: number,
                                    sign: number == null ? sign : null,
                                    fill: look.ink,
                                    ink: look.colour,
                                  ),
                                  const SizedBox(
                                    width: kThreadWords - kThreadDisc,
                                  ),
                                  Expanded(child: kind),
                                ],
                              )
                            else
                              kind,
                            Gap(disc ? 5 : 3),
                            Pad(
                              padding: under,
                              child: FitText(
                                title,
                                maxLines: 2,
                                minSize: size * 0.82,
                                balanced: true,
                                style: AppText.display(
                                  size: size,
                                  height: 1.12,
                                  spacing: -0.024 * size,
                                  color: look.ink,
                                ),
                              ),
                            ),
                            if (ask case final String ask)
                              Pad(
                                padding: under.copyWith(top: 5),
                                child: Text(
                                  countsHeld(ask),
                                  style: AppText.body(
                                    size: 16,
                                    height: 1.32,
                                    color: look.ink.withValues(alpha: .8),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const Gap.across(12),
                      Semantics(
                        label: shut ? context.l10n.lessonLockedA11y : null,
                        child: ExcludeSemantics(
                          child: Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: look.ink,
                            ),
                            child: Icon(
                              shut
                                  ? Icons.lock_rounded
                                  : Icons.arrow_forward_rounded,
                              size: shut ? 20 : 23,
                              color: look.colour,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
