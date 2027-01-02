/// The answers of a page that asks what the reader is like: each a card of
/// its own colour with its own drawing, and together the whole page. Picked,
/// one stays a card, the others become lines over and under it, and what the
/// app does with the answer comes out below (owner, 2 January 2027: "all of
/// them big, the whole page, with the drawing there was; then, when you
/// press one, the others get smaller and the cards come out underneath").
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/balanced_text.dart';
import '../widgets/fit_text.dart';
import 'start_look.dart';

/// One of them.
class BigAnswer {
  const BigAnswer({
    required this.id,
    required this.title,
    required this.line,
    required this.ground,
    required this.ink,
    required this.drawing,
  });

  final Key id;
  final String title;
  final String line;
  final Color ground;
  final Color ink;

  /// What is drawn at its end, coming in as its animation goes from 0 to 1;
  /// it follows the card's height, so a line has it small.
  final CustomPainter Function(Animation<double> shown) drawing;
}

class StartBig extends StatelessWidget {
  const StartBig({
    super.key,
    required this.answers,
    required this.picked,
    required this.onPick,
    required this.open,
    required this.shut,
    this.below,
    this.inside,
    this.foot = 0,
    this.size = 27,
  });

  final List<BigAnswer> answers;

  /// The one picked, by its place; null until one is.
  final int? picked;
  final ValueChanged<int> onPick;

  /// How tall the one picked stays, and each of the others.
  final double open;
  final double shut;

  /// What comes out under them, on the page.
  final Widget? below;

  /// What comes out of the one picked, under its words, on its own colour:
  /// the card then opens as far as the page goes.
  final Widget? inside;

  /// What is left free at the foot once one is picked, for the line over the
  /// button.
  final double foot;

  /// The size the answers are set in.
  final double size;

  static const Duration turn = Duration(milliseconds: 520);
  static const Cubic ease = Cubic(0.2, 0.86, 0.25, 1);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final int n = math.max(1, answers.length);
      final int? picked = this.picked;
      final double gap = picked == null ? 10 : 8;
      final double each = math.min(190, (box.maxHeight - gap * (n - 1)) / n);
      double tall(int i) => picked == null
          ? each
          : i == picked
          ? inside == null
                ? math.min(open, box.maxHeight)
                : math.max(
                    each,
                    box.maxHeight - (n - 1) * (shut + gap) - foot,
                  )
          : shut;
      double top = 0;
      final List<(double, double)> at = [
        for (int i = 0; i < answers.length; i++)
          () {
            final (double, double) one = (top, tall(i));
            top += one.$2 + gap;
            return one;
          }(),
      ];
      final double under = top - gap;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedPositioned(
            duration: turn,
            curve: ease,
            left: 0,
            right: 0,
            top: picked == null ? math.min(under, box.maxHeight - 60) : under,
            bottom: foot,
            child: AnimatedOpacity(
              duration: Duration(milliseconds: picked == null ? 120 : 320),
              opacity: picked == null ? 0 : 1,
              child: picked == null ? const SizedBox.shrink() : below,
            ),
          ),
          for (final (int i, BigAnswer a) in answers.indexed)
            AnimatedPositioned(
              duration: turn,
              curve: ease,
              left: 0,
              right: 0,
              top: at[i].$1,
              height: at[i].$2,
              child: Rise(
                1,
                after: i * 50,
                child: _BigCard(
                  key: a.id,
                  answer: a,
                  order: i,
                  size: size,
                  rest: each,
                  inside: picked == i ? inside : null,
                  under: picked == i ? at[i].$2 - each : 0,
                  picked: picked == i,
                  shut: picked != null && picked != i,
                  onTap: () => onPick(i),
                ),
              ),
            ),
        ],
      );
    },
  );
}

class _BigCard extends StatefulWidget {
  const _BigCard({
    super.key,
    required this.answer,
    required this.order,
    required this.size,
    required this.rest,
    required this.inside,
    required this.under,
    required this.picked,
    required this.shut,
    required this.onTap,
  });

  final BigAnswer answer;
  final int order;
  final double size;

  /// How tall it is while nothing is picked: its words are set for that.
  final double rest;

  /// What comes out of it once picked, and how tall that is.
  final Widget? inside;
  final double under;
  final bool picked;
  final bool shut;
  final VoidCallback onTap;

  @override
  State<_BigCard> createState() => _BigCardState();
}

class _BigCardState extends State<_BigCard>
    with SingleTickerProviderStateMixin {
  /// The drawing draws itself a beat after the one above.
  late final AnimationController _drawn = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 1240 + 140 * widget.order),
  );
  late final Animation<double> _shown = CurvedAnimation(
    parent: _drawn,
    curve: Interval(0.26 + 0.1 * widget.order, 1, curve: Curves.easeOutCubic),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_drawn.value > 0 || _drawn.isAnimating) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _drawn.value = 1;
    } else {
      _drawn.forward();
    }
  }

  @override
  void dispose() {
    _drawn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final BigAnswer a = widget.answer;
    return StartTap(
      onTap: widget.onTap,
      picked: widget.picked,
      label: '${a.title}. ${a.line}',
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: widget.shut ? 1 : 0),
        duration: StartBig.turn,
        curve: StartBig.ease,
        builder: (context, c, _) => ClipRRect(
          borderRadius: BorderRadius.circular(28 - 10 * c),
          child: ColoredBox(
            color: a.ground,
            child: LayoutBuilder(
              builder: (context, box) {
                // Its own part stays as it is when it opens.
                final double head = math.min(box.maxHeight, widget.rest);
                return Stack(
                  children: [
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: head,
                      child: ClipRect(
                        child: RepaintBoundary(
                          child: CustomPaint(painter: a.drawing(_shown)),
                        ),
                      ),
                    ),
                    if (widget.inside case final Widget inside)
                      Positioned(
                        top: widget.rest,
                        left: 0,
                        right: 0,
                        height: widget.under,
                        child: ColoredBox(
                          color: const Color(0x1F000000),
                          child: TweenAnimationBuilder<double>(
                            key: inside.key,
                            tween: Tween(begin: 0, end: 1),
                            duration: const Duration(milliseconds: 620),
                            builder: (context, k, child) {
                              final double v = const Interval(
                                0.3,
                                1,
                                curve: Curves.easeOutCubic,
                              ).transform(k);
                              return Opacity(
                                opacity: v,
                                child: Transform.translate(
                                  offset: Offset(0, 14 * (1 - v)),
                                  child: child,
                                ),
                              );
                            },
                            child: inside,
                          ),
                        ),
                      ),
                    // The ones not picked step back into the dark.
                    if (c > 0)
                      Positioned.fill(
                        child: ColoredBox(
                          color: Colors.black.withValues(alpha: 0.46 * c),
                        ),
                      ),
                    // Its words, as tall as the card was: they fade rather
                    // than squeeze as it becomes a line.
                    if (c < 0.5)
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: head,
                        child: Opacity(
                          opacity: 1 - c * 2,
                          child: OverflowBox(
                            minHeight: 0,
                            maxHeight: math.max(widget.rest, 96),
                            child: _words(a),
                          ),
                        ),
                      ),
                    if (c > 0.5)
                      Positioned.fill(
                        child: Opacity(
                          opacity: c * 2 - 1,
                          child: _line(context, a),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _words(BigAnswer a) => Padding(
    padding: const EdgeInsets.fromLTRB(22, 10, 16, 11),
    child: Row(
      children: [
        Expanded(
          flex: 59,
          child: LayoutBuilder(
            builder: (context, box) => FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: box.maxWidth,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FitText(
                      a.title,
                      maxLines: 2,
                      minSize: widget.size * 0.66,
                      wholeWords: true,
                      balanced: true,
                      style: AppText.display(
                        size: widget.size,
                        weight: FontWeight.w600,
                        height: 1.04,
                        spacing: -0.03 * widget.size,
                        color: a.ink,
                      ),
                    ),
                    const SizedBox(height: 5),
                    BalancedText(
                      a.line,
                      style: AppText.body(
                        size: 14,
                        height: 1.3,
                        color: a.ink.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const Spacer(flex: 41),
      ],
    ),
  );

  Widget _line(BuildContext context, BigAnswer a) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 112, 0),
    child: Align(
      alignment: Alignment.centerLeft,
      child: FitText(
        a.title,
        maxLines: 1,
        minSize: 14,
        style: AppText.display(
          size: 17,
          weight: FontWeight.w600,
          height: 1.15,
          spacing: -0.3,
          color: Color.lerp(a.ink, Colors.white, 0.9)!.withValues(alpha: 0.86),
        ),
      ),
    ),
  );
}
