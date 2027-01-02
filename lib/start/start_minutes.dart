/// How much time a day? What fits in the minutes, shown with the real things:
/// the five of today, and from behind them, as the minutes go up, the book
/// and the path the reader would begin with.
///
/// What they say is kept (PersonalAnswers.minutes): the goal counts in those
/// minutes, and the card after the fifth brings the book, or the lesson
/// (lib/widgets/sixth_invite.dart).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/books.dart' show CardBook;
import '../explore/blocks/core/books_block.dart' show BookCover;
import '../l10n/l10n.dart';
import '../models/pill.dart' show Pill;
import '../paths/path_road.dart' show PathCrop;
import '../paths/paths.dart' show LearnPath;
import '../theme.dart';
import '../widgets/fit_text.dart';
import 'start_look.dart';
import 'start_model.dart';
import 'start_rhythm.dart' show startPath;
import 'start_tastes.dart' show StartCardFace;

/// The minutes offered.
const List<int> kStartMinutes = [2, 5, 10];

class StartMinutes extends StatelessWidget {
  const StartMinutes({super.key, required this.model});

  final StartModel model;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final int m = model.minutes;
    final (String said, String line) = m >= 10
        ? (l.startMinutesCourse, l.startMinutesCourseLine)
        : m >= 5
        ? (l.startMinutesBook, l.startMinutesBookLine)
        : (l.startMinutesCards, l.startMinutesCardsLine);
    return StartPageFrame(
      title: StartTitle(l.startMinutesTitle),
      sub: StartSub(l.personalTimeLine),
      needs: geo.pick(470, middle: 430, small: 350),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: geo.pick(20, middle: 14, small: 8)),
          Expanded(
            child: Rise(
              2,
              child: _Pile(model: model, minutes: m),
            ),
          ),
          SizedBox(height: geo.pick(18, middle: 12, small: 8)),
          Rise(
            3,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: Column(
                key: ValueKey(m),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  FitText(
                    said,
                    maxLines: 1,
                    minSize: 15,
                    textAlign: TextAlign.center,
                    style: AppText.display(
                      size: geo.pick(22, small: 19),
                      height: 1.25,
                      spacing: -0.3,
                      color: kStartInk,
                    ),
                  ),
                  const SizedBox(height: 3),
                  FitText(
                    line,
                    maxLines: 1,
                    minSize: 13,
                    textAlign: TextAlign.center,
                    style: AppText.body(
                      size: geo.pick(16, small: 14),
                      height: 1.35,
                      color: kStartMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: geo.pick(24, middle: 18, small: 12)),
          Rise(
            4,
            child: StartScale(
              key: const ValueKey('start-minutes'),
              names: [for (final int n in kStartMinutes) l.personalMinutes(n)],
              at: kStartMinutes.indexOf(m),
              height: geo.pick(60, small: 52),
              radius: 18,
              size: 17,
              onPick: (i) => model.sayMinutes(kStartMinutes[i]),
            ),
          ),
        ],
      ),
    );
  }
}

/// The five in front; the book comes out at their right, and the path at
/// their left.
class _Pile extends StatelessWidget {
  const _Pile({required this.model, required this.minutes});

  final StartModel model;
  final int minutes;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LayoutBuilder(
      builder: (context, box) {
        final List<Pill> five = model.app.todaysDeck.take(5).toList();
        final CardBook? book = model.startBook;
        final LearnPath? path = startPath(model);
        // Measured on a stage 342 by 300, and no larger than that.
        final double u = math.min(
          1.16,
          math.min(box.maxWidth / 342, box.maxHeight / 300),
        );
        return Center(
          child: SizedBox(
            width: 342 * u,
            height: 300 * u,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (path != null)
                  _Comes(
                    on: minutes >= 10,
                    left: 16 * u,
                    top: 2 * u,
                    turn: -9,
                    from: Offset(70 * u, 60 * u),
                    child: StartPicture(
                      width: 142 * u,
                      height: 213 * u,
                      radius: 14 * u,
                      child: PathCrop(path, top: 0.02),
                    ),
                  ),
                if (book != null)
                  _Comes(
                    on: minutes >= 5,
                    left: 184 * u,
                    top: 2 * u,
                    turn: 9,
                    from: Offset(-70 * u, 60 * u),
                    child: StartPicture(
                      width: 142 * u,
                      height: 213 * u,
                      radius: 8 * u,
                      child: BookCover(book: book, width: 142 * u),
                    ),
                  ),
                // Alone they are larger and stand in the middle; they step
                // back to let the others out from behind them.
                Positioned.fill(
                  child: AnimatedScale(
                    scale: minutes >= 5 ? 1 : 1.16,
                    duration: const Duration(milliseconds: 520),
                    curve: const Cubic(0.2, 1.1, 0.36, 1),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        for (final (int i, Pill p) in five.indexed)
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 520),
                            curve: const Cubic(0.2, 1.1, 0.36, 1),
                            left: (342 / 2 - 52 + (i - 2) * 45) * u,
                            top:
                                ((minutes >= 5 ? 112 : 62) +
                                    (i - 2) * (i - 2) * 5) *
                                u,
                            child: Transform.rotate(
                              angle: (i - 2) * 5.2 * math.pi / 180,
                              child: StartPicture(
                                width: 104 * u,
                                height: 104 * u / StartCardFace.ratio,
                                radius: 10 * u,
                                child: StartCardFace(pill: p),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

/// One that comes out from behind the cards, and goes back.
class _Comes extends StatelessWidget {
  const _Comes({
    required this.on,
    required this.left,
    required this.top,
    required this.turn,
    required this.from,
    required this.child,
  });

  final bool on;
  final double left, top, turn;
  final Offset from;
  final Widget child;

  @override
  Widget build(BuildContext context) => Positioned(
    left: left,
    top: top,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: on ? 1 : 0),
      duration: Duration(milliseconds: on ? 640 : 320),
      curve: on ? const Cubic(0.2, 1.3, 0.36, 1) : Curves.easeInOutCubic,
      builder: (context, k, child) => Opacity(
        opacity: (k * 2.4).clamp(0, 1),
        child: Transform.translate(
          offset: from * (1 - k),
          child: Transform.rotate(
            angle: turn * k * math.pi / 180,
            child: Transform.scale(scale: 0.7 + 0.3 * k, child: child),
          ),
        ),
      ),
      child: child,
    ),
  );
}
