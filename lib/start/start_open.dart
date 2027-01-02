/// The way back in, for a reader with an account.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../sync/account.dart';
import '../theme.dart';
import '../widgets/fit_text.dart';
import 'start_flame.dart';
import 'start_icons.dart';
import 'start_look.dart';
import 'start_pass.dart';
import 'start_tastes.dart';

export 'start_welcome.dart' show StartWelcome, StartWelcomeState;

/// The way back in, for a reader who has an account: no question asked, and
/// everything as it was left.
class StartBack extends StatelessWidget {
  const StartBack({
    super.key,
    required this.app,
    required this.account,
    required this.onBack,
    required this.onIn,
  });

  final AppState app;
  final Account account;
  final VoidCallback onBack;
  final VoidCallback onIn;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final double buttons = geo.button * 2 + 10;
    return Stack(
      fit: StackFit.expand,
      children: [
        StartPageFrame(
          title: StartTitle(l.startBackTitle),
          sub: StartSub(l.startBackLine),
          needs: 300,
          bottom: geo.foot + buttons,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Expanded(child: _Hand()),
              Rise(
                3,
                child: Row(
                  children: [
                    Expanded(
                      child: _Safe(
                        picture: const StartFlame(width: 24, halo: 0),
                        name: l.startBackStreak,
                        line: l.startBackStreakSafe,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _Safe(
                        picture: const StartSign(
                          'book-open',
                          size: 22,
                          ink: kStartInk,
                        ),
                        name: l.startBackBooks,
                        line: l.startBackBooksHere,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: geo.pick(22, middle: 16, small: 12)),
            ],
          ),
        ),
        Positioned(
          left: geo.side,
          right: geo.side,
          bottom: geo.foot,
          child: Rise(
            3,
            child: StartSignIn(
              app: app,
              account: account,
              from: 'intro',
              onIn: onIn,
            ),
          ),
        ),
        PositionedDirectional(
          start: geo.side - 14,
          top: geo.inset.top + 21,
          child: Semantics(
            button: true,
            label: MaterialLocalizations.of(context).backButtonTooltip,
            child: GestureDetector(
              key: const ValueKey('start-back'),
              behavior: HitTestBehavior.opaque,
              onTap: onBack,
              child: const SizedBox.square(
                dimension: 44,
                child: Center(
                  child: StartSign(
                    'chevron-left',
                    size: 24,
                    ink: kStartInk,
                    weight: 2,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A day's five as a hand of real cards, the middle one in front: they open
/// out as the page comes up, and then breathe.
class _Hand extends StatefulWidget {
  const _Hand();

  /// Left to right, the outer ones first under the rest.
  static const List<String> cards = [
    'nature-longest-straw',
    'space-gravity-delay',
    'art-turn-the-ambassadors',
    'food-cut-the-farmland',
    'history-caesar-cipher-wheel',
  ];

  @override
  State<_Hand> createState() => _HandState();
}

class _HandState extends State<_Hand> with TickerProviderStateMixin {
  late final AnimationController _out = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1150),
  );
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _out.value = 1;
    } else if (!_out.isAnimating && _out.value == 0) {
      _out.forward();
      _breath.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _out.dispose();
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LayoutBuilder(
      builder: (context, box) {
        // The middle one as tall as the room lets it be, the others a little
        // further off, and none past the phone's sides.
        final double wide = MediaQuery.sizeOf(context).width;
        final double w = math.min(
          (box.maxHeight - 30) * 0.86 * StartCardFace.ratio,
          wide * 0.36,
        );
        final double h = w / StartCardFace.ratio;
        final double arm = h * 1.04;
        return AnimatedBuilder(
          animation: Listenable.merge([_out, _breath]),
          builder: (context, _) {
            final double open = const Cubic(
              0.2,
              1.1,
              0.3,
              1,
            ).transform(((_out.value - 0.16) / 0.84).clamp(0, 1));
            final double sway = Curves.easeInOut.transform(_breath.value);
            return Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                for (final int i in const [0, 4, 1, 3, 2])
                  Opacity(
                    opacity: (_out.value * 4).clamp(0, 1),
                    child: Transform.translate(
                      // Turned about a point under the hand, as one holds it.
                      offset: Offset(
                        arm *
                            math.sin(
                              (i - 2) * (10.6 + 0.9 * sway) * math.pi / 180,
                            ) *
                            open,
                        arm *
                                (1 -
                                    math.cos(
                                      (i - 2) * 10.6 * math.pi / 180 * open,
                                    )) +
                            26 * (1 - open) -
                            6 +
                            (i == 2 ? -5 - 3 * sway : 0),
                      ),
                      child: Transform.rotate(
                        angle:
                            (i - 2) *
                            (10.6 + 0.9 * sway) *
                            math.pi /
                            180 *
                            open,
                        child: Container(
                          width: w * (1 - 0.08 * (i - 2).abs()),
                          height: h * (1 - 0.08 * (i - 2).abs()),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(w * 0.11),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x8C000000),
                                blurRadius: 26,
                                offset: Offset(0, 12),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: StartCardFace(id: _Hand.cards[i]),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    ),
  );
}

/// Something of theirs, and that it is still there.
class _Safe extends StatelessWidget {
  const _Safe({required this.picture, required this.name, required this.line});

  final Widget picture;
  final String name;
  final String line;

  @override
  Widget build(BuildContext context) => StartGlass(
    radius: 18,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          SizedBox(width: 26, child: Center(child: picture)),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FitText(
                  name,
                  maxLines: 1,
                  minSize: 12,
                  style: AppText.body(
                    size: 13,
                    height: 17 / 13,
                    color: kStartMuted,
                  ),
                ),
                const SizedBox(height: 1),
                FitText(
                  line,
                  maxLines: 1,
                  minSize: 13,
                  style: AppText.body(
                    size: 16,
                    height: 20 / 16,
                    weight: FontWeight.w600,
                    color: kStartInk,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
