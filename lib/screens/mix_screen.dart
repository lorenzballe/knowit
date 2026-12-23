import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../widgets/fit_text.dart';

import 'package:flutter/services.dart';

import 'package:flutter_svg/flutter_svg.dart';

import '../data/subject_icons.dart';
import '../theme.dart';

/// One subject on the mix grid.
class MixSubject {
  const MixSubject(this.key, this.name, this.color);

  /// The topic key the app deals by.
  final String key;
  final String name;
  final Color color;
}

/// The subjects in the canvas's own order and hues (artboard 50a): the wheel
/// from pure yellow all the way round to amber, with the two greens kept
/// apart. Two came later and sit where their hues fall: Maths, a deeper
/// blackboard jade, between Science and Language; Life, pale peach, after
/// History at the end.
///
/// Twenty, ten rows of two, so the grid is full to its last tile.
const List<MixSubject> kMixSubjects = [
  MixSubject('economics', 'Economics', Color(0xFFFFE600)),
  MixSubject('sport', 'Sport', Color(0xFFA6FF00)),
  MixSubject('nature', 'Nature', Color(0xFF00D451)),
  MixSubject('science', 'Science', Color(0xFF00E5A0)),
  // Blackboard jade (kMathsJade), where its hue falls on the wheel.
  MixSubject('maths', 'Maths', Color(0xFF0E9A70)),
  MixSubject('language', 'Language', Color(0xFF00D9D9)),
  MixSubject('technology', 'Technology', Color(0xFF00A6FF)),
  MixSubject('space', 'Space', Color(0xFF2B5CFF)),
  MixSubject('philosophy', 'Philosophy', Color(0xFF4C6FFF)),
  MixSubject('cinema', 'Cinema', Color(0xFF6E3AFF)),
  MixSubject('psychology', 'Psychology', Color(0xFF9B5CFF)),
  MixSubject('music', 'Music', Color(0xFFC13AFF)),
  MixSubject('weird_facts', 'Weird facts', Color(0xFFE040FB)),
  MixSubject('art', 'Art', Color(0xFFFF00A8)),
  MixSubject('pop_culture', 'Pop culture', Color(0xFFFF3D7F)),
  MixSubject('human_body', 'Human body', Color(0xFFFF2D5F)),
  MixSubject('medicine', 'Medicine', Color(0xFFFF3B30)),
  MixSubject('food', 'Food', Color(0xFFFF7A1A)),
  MixSubject('history', 'History', Color(0xFFFFB000)),
  MixSubject('life', 'Life', Color(0xFFFFC49B)),
];

/// Below this a subject is out of the mix rather than merely quiet.
const int kMixFloor = 6;

/// One subject's bar: dragged sideways, it says how much of the subject;
/// tapped, it goes out of the mix or comes back. The fine-tuning under the
/// topics editor is made of these ([TuneScreen]).
///
/// The first run asked the mix too, on a page of twenty of these, before
/// the three subjects the reader loves. The owner asked why both: the three
/// say in a tap what twenty bars would, and the bars wait in Profile for
/// whoever wants them (lib/screens/loves_screen.dart).
class MixTile extends StatelessWidget {
  const MixTile({
    super.key,
    required this.subject,
    required this.value,
    required this.index,
    required this.onDragAt,
    this.onTap,
    this.duration = follow,
    this.mark,
  });

  final MixSubject subject;
  final int value;
  final int index;
  final void Function(MixSubject, double dx, double width) onDragAt;

  /// A tap: out of the mix, or back in.
  final VoidCallback? onTap;

  /// How long the bar takes to reach [value]: [follow] under a finger,
  /// [settle] after a tap, which moves it the whole way at once.
  final Duration duration;

  static const Duration follow = Duration(milliseconds: 90);
  static const Duration settle = Duration(milliseconds: 280);

  /// Where the reader last set the bar themselves, 0 to 100, when the app
  /// has since moved it: a thin line on the tile, so what was learned and
  /// what was asked for can be told apart. Null where the two agree.
  final int? mark;

  @override
  Widget build(BuildContext context) {
    final bool live = value > kMixFloor;
    return LayoutBuilder(
      builder: (context, box) {
        void at(Offset local) => onDragAt(subject, local.dx, box.maxWidth);
        // Only a sideways drag moves the bar to the finger. It used to
        // follow the finger from the moment it touched, so a reader tapping
        // a subject's name to choose it quietly turned that subject down to
        // a quarter: the first decision in the app, undone by the gesture
        // every other picker uses to say yes. Then a tap did nothing at
        // all, which a tester read as broken. Now a tap is out or in, the
        // whole way and plainly — the bar empties, the name dims, the count
        // under the grid says so — and once the finger has travelled
        // sideways the bar follows it, wherever it goes, the whole way to
        // zero.
        return Semantics(
          slider: true,
          label: subject.name,
          value: '$value%',
          increasedValue: '${(value + 20).clamp(0, 100)}%',
          decreasedValue: '${(value - 20).clamp(0, 100)}%',
          onIncrease: () => at(Offset((value + 20) / 100 * box.maxWidth, 0)),
          onDecrease: () => at(Offset((value - 20) / 100 * box.maxWidth, 0)),
          onTap: onTap,
          onTapHint: onTap == null
              ? null
              : live
              ? context.l10n.mixLeaveOut
              : context.l10n.mixPutBack,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: onTap,
            onHorizontalDragStart: (d) => HapticFeedback.selectionClick(),
            onHorizontalDragUpdate: (d) => at(d.localPosition),
            child: _TileIn(
              delay: Duration(milliseconds: 30 + index * 20),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  // Opaque, not translucent white. A CSS outer glow is clipped
                  // out from under its own element; Flutter paints the shadow
                  // straight through a see-through fill, which washed the empty
                  // half of a turned-down tile in a dim version of its colour.
                  // The canvas leaves that half black.
                  color: Color.alphaBlend(
                    Colors.white.withValues(alpha: live ? 0.055 : 0.028),
                    Colors.black,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: live
                      ? [
                          BoxShadow(
                            color: subject.color.withValues(alpha: 0.27),
                            blurRadius: 22,
                          ),
                        ]
                      : null,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    children: [
                      // The inset top highlight. It sits under the fill, the
                      // way an inset shadow sits under an element's children,
                      // so it shows on whatever part of the tile is still empty.
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        height: 1,
                        child: ColoredBox(
                          color: Colors.white.withValues(
                            alpha: live ? 0.28 : 0.05,
                          ),
                        ),
                      ),
                      // How much of this subject, as a length rather than a
                      // number: there is nothing to read, only something to see.
                      Align(
                        alignment: Alignment.centerLeft,
                        child: AnimatedFractionallySizedBox(
                          duration: duration,
                          curve: duration == settle
                              ? Curves.easeOutCubic
                              : Curves.linear,
                          widthFactor: value / 100,
                          heightFactor: 1,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              // Its end as round as the tile, so it reads as
                              // a bar and not as a tile cut short.
                              borderRadius: BorderRadius.circular(16),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  subject.color,
                                  subject.color.withValues(alpha: 0.851),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      // What the reader asked for, where the app has since
                      // moved the bar away from it.
                      // Two notches, at the tile's top and bottom edges,
                      // rather than a line through it: a line crossed the
                      // subject's name.
                      if (mark != null)
                        for (final bool top in const [true, false])
                          Positioned(
                            left: (mark! / 100 * box.maxWidth - 1.5).clamp(
                              0.0,
                              box.maxWidth - 3,
                            ),
                            top: top ? 0 : null,
                            bottom: top ? null : 0,
                            width: 3,
                            height: 8,
                            child: DecoratedBox(
                              key: ValueKey(
                                'mix-mark-${subject.key}-${top ? 'top' : 'bottom'}',
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(1.5),
                              ),
                            ),
                          ),
                      // inset:0 — the row has to fill the tile, or an
                      // unpositioned Stack child takes only the height it needs
                      // and the label rides at the top instead of the middle.
                      Positioned.fill(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 13),
                          child: Row(
                            children: [
                              // The subject's own mark, not a tick. Every
                              // tile carried the same check, which told you a
                              // tile was on and nothing about what it was.
                              AnimatedOpacity(
                                duration: const Duration(milliseconds: 150),
                                opacity: live ? 0.92 : 0.34,
                                child: SizedBox(
                                  width: 17,
                                  height: 17,
                                  child: SvgPicture.string(
                                    subjectIconSvg(subject.name),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 9),
                              Expanded(
                                child: FitText(
                                  context.l10n.subjectOf(subject.name),
                                  maxLines: 1,
                                  minSize: 10,
                                  style: AppText.body(
                                    size: 13.5,
                                    weight: FontWeight.w700,
                                    height: 1.1,
                                    spacing: -0.3,
                                    // Dark on a pale fill, but only once the
                                    // fill is under it; a dimmed tile's label
                                    // sits on black either way.
                                    color:
                                        (live &&
                                                    kPaleSubjects.contains(
                                                      subject.name,
                                                    )
                                                ? const Color(0xFF10100C)
                                                : Colors.white)
                                            .withValues(
                                              alpha: live ? 0.95 : 0.3,
                                            ),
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
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Rises and settles as the grid fills in.
class _TileIn extends StatefulWidget {
  const _TileIn({required this.child, required this.delay});

  final Widget child;
  final Duration delay;

  @override
  State<_TileIn> createState() => _TileInState();
}

class _TileInState extends State<_TileIn> with SingleTickerProviderStateMixin {
  late final Duration _total = widget.delay + const Duration(milliseconds: 500);
  late final double _start =
      widget.delay.inMicroseconds / _total.inMicroseconds;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: _total,
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final double raw = ((_c.value - _start) / (1 - _start)).clamp(0, 1);
        final double t = Curves.easeOutCubic.transform(raw);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - t)),
            child: Transform.scale(scale: 0.96 + 0.04 * t, child: child),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// The white button at the foot of the first run's question: the loves'
/// Start reading, and their Save when they are changed from Profile.
class FirstRunButton extends StatefulWidget {
  const FirstRunButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<FirstRunButton> createState() => _FirstRunButtonState();
}

class _FirstRunButtonState extends State<FirstRunButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.985 : 1,
        duration: const Duration(milliseconds: 120),
        child: Container(
          height: 58,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            // The questions' own button (personalize_screen.dart).
            color: Palette.dark.inverse,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            widget.label,
            style: AppText.body(
              size: 17,
              weight: FontWeight.w600,
              spacing: -0.2,
              color: Palette.dark.onInverse,
            ),
          ),
        ),
      ),
    );
  }
}
