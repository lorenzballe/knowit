import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../analytics.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../state/personal_answers.dart';
import '../theme.dart';
import '../widgets/ui.dart' show SkipCorner;
import 'mix_screen.dart' show FirstRunButton;

/// The first run's few questions, right after the welcome: only those that
/// change the app. Why (the subjects leaned to, and the paywall's
/// headline), how long a day (said back on the goal), when (the reminder's
/// default time), and a days-in-a-row goal for the streak, seven picked.
///
/// One question a page under a header that stays put (glass back, a thin
/// bar of progress, Skip); each answered with a tap that moves on by
/// itself, the goal with a button, a small promise made out loud. Black,
/// as the welcome is, whatever the theme, with the options on glass and
/// each drawn mark in its subject's colour.
class PersonalizeScreen extends StatefulWidget {
  const PersonalizeScreen({
    super.key,
    required this.app,
    required this.onDone,
    this.startAt = 0,
  });

  final AppState app;
  final VoidCallback onDone;

  /// The page to open on: for the camera (tool/personalize_shots.dart).
  final int startAt;

  static const int pages = 4;

  @override
  State<PersonalizeScreen> createState() => _PersonalizeScreenState();
}

// The subject colours the marks are drawn in.
const Color _blue = Color(0xFF3D8BFF);
const Color _green = Color(0xFF00D451);
const Color _pink = Color(0xFFFF3D7F);
const Color _yellow = Color(0xFFFFD400);
const Color _amber = Color(0xFFFFB000);
const Color _orange = Color(0xFFFF7A1A);
const Color _dawn = Color(0xFFFFB37A);
const Color _mint = Color(0xFF00E5A0);
const Color _violet = Color(0xFF8C6BFF);

class _PersonalizeScreenState extends State<PersonalizeScreen> {
  late int _page = widget.startAt;
  bool _forward = true;
  LearnWhy? _why;
  int? _minutes;
  ReadWhen? _when;
  int _goal = kDefaultStreakGoal;
  Timer? _next;
  bool _done = false;

  @override
  void dispose() {
    _next?.cancel();
    super.dispose();
  }

  void _picked(VoidCallback set) {
    HapticFeedback.selectionClick();
    setState(set);
    _next?.cancel();
    _next = Timer(const Duration(milliseconds: 420), () {
      if (!mounted) return;
      HapticFeedback.lightImpact();
      setState(() {
        _forward = true;
        _page++;
      });
    });
  }

  void _back() {
    _next?.cancel();
    HapticFeedback.selectionClick();
    setState(() {
      _forward = false;
      _page--;
    });
  }

  Future<void> _finish({bool skipped = false}) async {
    if (_done) return;
    _done = true;
    HapticFeedback.mediumImpact();
    if (skipped) {
      Analytics.capture('onboarding personalize skipped', {'page': _page});
    }
    await PersonalAnswers.keep(
      widget.app,
      why: _why,
      minutes: _minutes,
      when: _when,
      goal: _goal,
    );
    widget.onDone();
  }

  /// The light behind the page: the colour of what's picked, or the page's.
  Color get _accent => switch (_page) {
    0 => switch (_why) {
      LearnWhy.work => _blue,
      LearnWhy.curiosity => _green,
      LearnWhy.impress => _pink,
      null => const Color(0xFF2B4BFF),
    },
    1 => _amber,
    2 => switch (_when) {
      ReadWhen.morning => _dawn,
      ReadWhen.lunch => _mint,
      ReadWhen.evening || null => _violet,
    },
    _ => _orange,
  };

  @override
  Widget build(BuildContext context) {
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final double side = MediaQuery.sizeOf(context).width < 380 ? 20 : 24;
    return Theme(
      data: buildAstutoTheme(Brightness.dark),
      child: Scaffold(
        key: const ValueKey('personalize-page'),
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            Positioned.fill(child: _Glow(colour: _accent)),
            Padding(
              padding: EdgeInsets.fromLTRB(
                side,
                math.max(safe.top, 12) + 4,
                side,
                math.max(safe.bottom, 16) + 4,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(
                    page: _page,
                    accent: _accent,
                    onBack: _page > 0 ? _back : null,
                    onSkip: () => _finish(skipped: true),
                  ),
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height < 700 ? 20 : 30,
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 460),
                      reverseDuration: const Duration(milliseconds: 260),
                      switchInCurve: Curves.easeOutQuart,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, a) {
                        final bool incoming =
                            child.key == ValueKey('personalize-$_page');
                        final double dx =
                            (_forward ? 1 : -1) * (incoming ? 0.08 : -0.05);
                        return FadeTransition(
                          opacity: a,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: Offset(dx, 0),
                              end: Offset.zero,
                            ).animate(a),
                            child: child,
                          ),
                        );
                      },
                      layoutBuilder: (current, previous) => Stack(
                        alignment: Alignment.topCenter,
                        children: [...previous, ?current],
                      ),
                      child: KeyedSubtree(
                        key: ValueKey('personalize-$_page'),
                        child: _question(context),
                      ),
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

  Widget _question(BuildContext context) {
    final l = context.l10n;
    switch (_page) {
      case 0:
        return _Question(
          title: l.personalWhyTitle,
          line: l.personalWhyLine,
          options: [
            for (final (LearnWhy w, _Mark mark, Color c, String t, String s)
                in [
                  (
                    LearnWhy.work,
                    _Mark.briefcase,
                    _blue,
                    l.personalWhyWork,
                    l.personalWhyWorkLine,
                  ),
                  (
                    LearnWhy.curiosity,
                    _Mark.compass,
                    _green,
                    l.personalWhyCuriosity,
                    l.personalWhyCuriosityLine,
                  ),
                  (
                    LearnWhy.impress,
                    _Mark.sparkles,
                    _pink,
                    l.personalWhyImpress,
                    l.personalWhyImpressLine,
                  ),
                ])
              _Option(
                key: ValueKey('personal-why-${w.name}'),
                mark: mark,
                colour: c,
                title: t,
                line: s,
                picked: _why == w,
                onTap: () => _picked(() => _why = w),
              ),
          ],
        );
      case 1:
        return _Question(
          title: l.personalTimeTitle,
          line: l.personalTimeLine,
          options: [
            for (final (int m, int cards, Color c, String s) in [
              (2, 1, _yellow, l.personalTime2Line),
              (5, 2, _amber, l.personalTime5Line),
              (10, 3, _orange, l.personalTime10Line),
            ])
              _Option(
                key: ValueKey('personal-minutes-$m'),
                mark: _Mark.stack,
                cards: cards,
                colour: c,
                title: l.personalMinutes(m),
                line: s,
                picked: _minutes == m,
                onTap: () => _picked(() => _minutes = m),
              ),
          ],
        );
      case 2:
        return _Question(
          title: l.personalWhenTitle,
          line: l.personalWhenLine,
          options: [
            _In(
              delay: const Duration(milliseconds: 90),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (
                          int i,
                          (ReadWhen w, _Mark mark, Color c, String t),
                        )
                        in [
                          (
                            ReadWhen.morning,
                            _Mark.sunrise,
                            _dawn,
                            l.personalWhenMorning,
                          ),
                          (
                            ReadWhen.lunch,
                            _Mark.coffee,
                            _mint,
                            l.personalWhenLunch,
                          ),
                          (
                            ReadWhen.evening,
                            _Mark.moon,
                            _violet,
                            l.personalWhenEvening,
                          ),
                        ].indexed) ...[
                      if (i > 0) const SizedBox(width: 10),
                      Expanded(
                        child: _When(
                          key: ValueKey('personal-when-${w.name}'),
                          mark: mark,
                          colour: c,
                          title: t,
                          time: PersonalAnswers.timeOf(w),
                          picked: _when == w,
                          onTap: () => _picked(() => _when = w),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
          staggered: false,
        );
      default:
        return _Goal(
          goal: _goal,
          minutes: _minutes ?? 5,
          onPick: (g) {
            HapticFeedback.selectionClick();
            setState(() => _goal = g);
          },
          onCommit: _finish,
        );
    }
  }
}

/// What stays at the top through the four: a glass back button, a thin bar
/// filling as the reader goes, and Skip in words.
class _Header extends StatelessWidget {
  const _Header({
    required this.page,
    required this.accent,
    required this.onBack,
    required this.onSkip,
  });

  final int page;
  final Color accent;
  final VoidCallback? onBack;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final double h = math.max(40, SkipCorner.heightOf(context));
    return SizedBox(
      height: h,
      child: Row(
        children: [
          AnimatedOpacity(
            opacity: onBack == null ? 0 : 1,
            duration: const Duration(milliseconds: 220),
            child: IgnorePointer(
              ignoring: onBack == null,
              child: _GlassBack(
                key: onBack == null ? null : const ValueKey('personalize-back'),
                onTap: onBack ?? () {},
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: _Progress(
              value: (page + 1) / PersonalizeScreen.pages,
              colour: accent,
            ),
          ),
          const SizedBox(width: 4),
          SkipCorner(
            key: const ValueKey('personalize-skip'),
            onTap: onSkip,
            color: Colors.white,
            inset: 24,
          ),
        ],
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.value, required this.colour});

  final double value;
  final Color colour;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Container(
        height: 4,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(2),
        ),
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: v,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              gradient: LinearGradient(
                colors: [Colors.white, Color.lerp(Colors.white, colour, 0.55)!],
              ),
              boxShadow: [
                BoxShadow(color: colour.withValues(alpha: 0.45), blurRadius: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassBack extends StatelessWidget {
  const _GlassBack({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: MaterialLocalizations.of(context).backButtonTooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: _Glass(
            radius: 20,
            colour: Colors.white,
            child: const Center(
              child: SizedBox(
                width: 16,
                height: 16,
                child: CustomPaint(painter: _ChevronPainter()),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  const _ChevronPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double u = size.width / 16;
    canvas.drawPath(
      Path()
        ..moveTo(10 * u, 2.5 * u)
        ..lineTo(4.5 * u, 8 * u)
        ..lineTo(10 * u, 13.5 * u),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2 * u
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// A question: its title in the display face, a line under it, and its
/// options, coming in one after another.
class _Question extends StatelessWidget {
  const _Question({
    required this.title,
    required this.options,
    this.line,
    this.staggered = true,
  });

  final String title;
  final String? line;
  final List<Widget> options;
  final bool staggered;

  @override
  Widget build(BuildContext context) {
    final bool small = MediaQuery.sizeOf(context).height < 700;
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Title(title),
          if (line != null) ...[const SizedBox(height: 10), _Subline(line!)],
          SizedBox(height: small ? 24 : 34),
          for (int i = 0; i < options.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            staggered
                ? _In(
                    delay: Duration(milliseconds: 90 + 70 * i),
                    child: options[i],
                  )
                : options[i],
          ],
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final double size = MediaQuery.sizeOf(context).width < 380 ? 33 : 36;
    return Text(
      text,
      key: const ValueKey('personalize-title'),
      style: AppText.display(
        size: size,
        weight: FontWeight.w600,
        height: 1.06,
        spacing: -1.2,
        color: Colors.white,
      ),
    );
  }
}

class _Subline extends StatelessWidget {
  const _Subline(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppText.body(
        size: 15.5,
        height: 1.4,
        color: Colors.white.withValues(alpha: 0.58),
      ),
    );
  }
}

/// Press feedback shared by the options: a little give under the finger.
class _Press extends StatefulWidget {
  const _Press({
    super.key,
    required this.onTap,
    required this.child,
    this.picked = false,
  });

  final VoidCallback onTap;
  final Widget child;
  final bool picked;

  @override
  State<_Press> createState() => _PressState();
}

class _PressState extends State<_Press> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: widget.picked,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? 0.97 : 1,
          duration: Duration(milliseconds: _down ? 90 : 340),
          curve: _down ? Curves.easeOut : Curves.elasticOut,
          child: widget.child,
        ),
      ),
    );
  }
}

/// One option on glass: its drawn mark on a tile of its colour, its words,
/// and once picked a ring, a glow and a check of the colour.
class _Option extends StatelessWidget {
  const _Option({
    super.key,
    required this.mark,
    required this.colour,
    required this.title,
    required this.line,
    required this.picked,
    required this.onTap,
    this.cards = 1,
  });

  final _Mark mark;
  final int cards;
  final Color colour;
  final String title;
  final String line;
  final bool picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _Press(
      onTap: onTap,
      picked: picked,
      child: _Glass(
        picked: picked,
        colour: colour,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 86),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 18, 14),
            child: Row(
              children: [
                _Tile(mark: mark, colour: colour, cards: cards, picked: picked),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppText.body(
                          size: 17.5,
                          weight: FontWeight.w600,
                          height: 1.2,
                          spacing: -0.2,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        line,
                        style: AppText.body(
                          size: 14,
                          height: 1.3,
                          color: Colors.white.withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _Check(picked: picked, colour: colour),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The square the mark sits on: a wash of its colour, lit from the top.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.mark,
    required this.colour,
    required this.picked,
    this.cards = 1,
  });

  static const double size = 54;

  final _Mark mark;
  final Color colour;
  final bool picked;
  final int cards;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.32),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colour.withValues(alpha: picked ? 0.34 : 0.22),
            colour.withValues(alpha: picked ? 0.14 : 0.07),
          ],
        ),
        border: Border.all(color: colour.withValues(alpha: 0.28), width: 0.8),
      ),
      child: Center(
        child: SizedBox(
          width: size * 0.54,
          height: size * 0.54,
          child: CustomPaint(painter: _MarkPainter(mark, colour, cards: cards)),
        ),
      ),
    );
  }
}

/// The picked sign: an empty ring, filling with the colour on a spring.
class _Check extends StatelessWidget {
  const _Check({required this.picked, required this.colour, this.size = 26});

  final bool picked;
  final Color colour;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: picked ? 0 : 0.22),
                width: 1.5,
              ),
            ),
          ),
          AnimatedScale(
            scale: picked ? 1 : 0.2,
            duration: Duration(milliseconds: picked ? 520 : 160),
            curve: picked ? Curves.elasticOut : Curves.easeIn,
            child: AnimatedOpacity(
              opacity: picked ? 1 : 0,
              duration: const Duration(milliseconds: 140),
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colour,
                  boxShadow: [
                    BoxShadow(
                      color: colour.withValues(alpha: 0.6),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.all(size * 0.24),
                  child: const CustomPaint(painter: _CheckPainter()),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  const _CheckPainter();

  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawPath(
      Path()
        ..moveTo(s.width * 0.08, s.height * 0.52)
        ..lineTo(s.width * 0.38, s.height * 0.8)
        ..lineTo(s.width * 0.92, s.height * 0.2),
      Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = s.width * 0.18
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// A time of day as a tall tile: its mark in a pool of its light, its
/// name, and the hour the nudge will come.
class _When extends StatelessWidget {
  const _When({
    super.key,
    required this.mark,
    required this.colour,
    required this.title,
    required this.time,
    required this.picked,
    required this.onTap,
  });

  final _Mark mark;
  final Color colour;
  final String title;
  final String time;
  final bool picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool small = MediaQuery.sizeOf(context).height < 700;
    return _Press(
      onTap: onTap,
      picked: picked,
      child: _Glass(
        picked: picked,
        colour: colour,
        radius: 26,
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                8,
                small ? 20 : 26,
                8,
                small ? 18 : 22,
              ),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          colour.withValues(alpha: 0.34),
                          colour.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                    child: Center(
                      child: SizedBox(
                        width: 38,
                        height: 38,
                        child: CustomPaint(painter: _MarkPainter(mark, colour)),
                      ),
                    ),
                  ),
                  SizedBox(height: small ? 10 : 14),
                  Text(
                    time,
                    style:
                        AppText.display(
                          size: 25,
                          weight: FontWeight.w600,
                          height: 1,
                          spacing: -0.6,
                          color: Colors.white,
                        ).copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: AppText.body(
                      size: 14,
                      weight: FontWeight.w600,
                      height: 1.25,
                      color: Colors.white.withValues(
                        alpha: picked ? 0.92 : 0.62,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: _Check(picked: picked, colour: colour, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}

/// Glass, drawn by hand: the black under it blurred, a breath of white, a
/// hairline lit along its top; picked, a ring, a tint and a glow of
/// [colour].
class _Glass extends StatelessWidget {
  const _Glass({
    required this.child,
    required this.colour,
    this.picked = false,
    this.radius = 24,
  });

  final Widget child;
  final Color colour;
  final bool picked;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final BorderRadius r = BorderRadius.circular(radius);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: [
          BoxShadow(
            color: colour.withValues(alpha: picked ? 0.28 : 0),
            blurRadius: 28,
            spreadRadius: -4,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            foregroundDecoration: BoxDecoration(
              borderRadius: r,
              border: Border.all(
                color: picked
                    ? colour.withValues(alpha: 0.9)
                    : Colors.white.withValues(alpha: 0.11),
                width: picked ? 1.6 : 1,
              ),
            ),
            decoration: BoxDecoration(
              borderRadius: r,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: picked
                    ? [
                        Color.alphaBlend(
                          colour.withValues(alpha: 0.16),
                          Colors.white.withValues(alpha: 0.08),
                        ),
                        colour.withValues(alpha: 0.06),
                      ]
                    : [
                        Colors.white.withValues(alpha: 0.085),
                        Colors.white.withValues(alpha: 0.035),
                      ],
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// The goal: a flame, the days as a big number and as a calendar of dots
/// that grows with the pick, four choices and the promise made with a
/// button pinned at the bottom.
class _Goal extends StatelessWidget {
  const _Goal({
    required this.goal,
    required this.minutes,
    required this.onPick,
    required this.onCommit,
  });

  final int goal;
  final int minutes;
  final ValueChanged<int> onPick;
  final VoidCallback onCommit;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(l.personalGoalTitle),
        const SizedBox(height: 10),
        _Subline(l.personalGoalLine(minutes)),
        Expanded(
          child: _In(
            delay: const Duration(milliseconds: 80),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const _Flame(size: 64),
                          const SizedBox(width: 10),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 320),
                            switchInCurve: Curves.easeOutBack,
                            transitionBuilder: (child, a) => FadeTransition(
                              opacity: a,
                              child: ScaleTransition(
                                scale: Tween(begin: 0.8, end: 1.0).animate(a),
                                child: child,
                              ),
                            ),
                            child: KeyedSubtree(
                              key: ValueKey(goal),
                              child: Text(
                                '$goal',
                                key: const ValueKey('personal-goal-number'),
                                style: AppText.display(
                                  size: 104,
                                  weight: FontWeight.w600,
                                  height: 1,
                                  spacing: -4,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l.personalGoalUnit,
                        style: AppText.body(
                          size: 16,
                          weight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                      const SizedBox(height: 26),
                      _Calendar(goal: goal),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        _In(
          delay: const Duration(milliseconds: 180),
          child: Row(
            children: [
              for (final int g in kStreakGoals) ...[
                if (g != kStreakGoals.first) const SizedBox(width: 10),
                Expanded(
                  child: _Press(
                    key: ValueKey('personal-goal-$g'),
                    picked: g == goal,
                    onTap: () => onPick(g),
                    child: _Glass(
                      picked: g == goal,
                      colour: _orange,
                      radius: 20,
                      child: SizedBox(
                        height: 66,
                        child: Stack(
                          children: [
                            Align(
                              alignment: const Alignment(0, -0.32),
                              child: Text(
                                '$g',
                                style: AppText.display(
                                  size: 24,
                                  weight: FontWeight.w600,
                                  height: 1,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            if (g == kDefaultStreakGoal)
                              Positioned(
                                left: 4,
                                right: 4,
                                bottom: 9,
                                child: Text(
                                  l.personalGoalPopular,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.body(
                                    size: 11,
                                    weight: FontWeight.w700,
                                    spacing: 0.2,
                                    color: _amber,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        FirstRunButton(
          key: const ValueKey('personal-commit'),
          label: l.personalGoalCommit(goal),
          onTap: onCommit,
        ),
      ],
    );
  }
}

/// A flame with its own warm halo.
class _Flame extends StatelessWidget {
  const _Flame({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size * 1.3,
      height: size * 1.3,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [Color(0x55FF7A1A), Color(0x00FF7A1A)],
        ),
      ),
      child: Center(
        child: SizedBox(
          width: size,
          height: size,
          child: const CustomPaint(painter: _MarkPainter(_Mark.flame, _orange)),
        ),
      ),
    );
  }
}

/// The goal's days as a calendar of dots, seven to a row: the first lit,
/// today; the rest rings to fill.
class _Calendar extends StatelessWidget {
  const _Calendar({required this.goal});

  final int goal;

  static const double dot = 24;
  static const double gap = 10;

  @override
  Widget build(BuildContext context) {
    const double width = 7 * dot + 6 * gap;
    return _Glass(
      colour: _orange,
      radius: 24,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: AnimatedSize(
          duration: const Duration(milliseconds: 360),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: width,
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: gap,
              runSpacing: gap,
              children: [
                for (int i = 0; i < goal; i++)
                  _Pop(
                    key: ValueKey('day-$i'),
                    delay: Duration(milliseconds: 12 * (i % 30)),
                    child: _Day(today: i == 0),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.today});

  final bool today;

  @override
  Widget build(BuildContext context) {
    if (today) {
      return Container(
        width: _Calendar.dot,
        height: _Calendar.dot,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_amber, _orange],
          ),
          boxShadow: [
            BoxShadow(color: _orange.withValues(alpha: 0.6), blurRadius: 10),
          ],
        ),
        padding: const EdgeInsets.all(6),
        child: const CustomPaint(painter: _CheckPainter()),
      );
    }
    return Container(
      width: _Calendar.dot,
      height: _Calendar.dot,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.05),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1.3,
        ),
      ),
    );
  }
}

/// Pops into place once, after [delay], on a spring.
class _Pop extends StatefulWidget {
  const _Pop({super.key, required this.delay, required this.child});

  final Duration delay;
  final Widget child;

  @override
  State<_Pop> createState() => _PopState();
}

class _PopState extends State<_Pop> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 480),
  );
  Timer? _t;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.isAnimating || _c.value > 0 || _t != null) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else {
      _t = Timer(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _t?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: CurvedAnimation(parent: _c, curve: Curves.easeOutBack),
      child: FadeTransition(opacity: _c, child: widget.child),
    );
  }
}

/// The marks, drawn on a 24-unit grid the way system glyphs are: round
/// caps, one stroke weight, a filled accent where it helps.
enum _Mark { briefcase, compass, sparkles, stack, sunrise, coffee, moon, flame }

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.mark, this.colour, {this.cards = 1});

  final _Mark mark;
  final Color colour;
  final int cards;

  @override
  void paint(Canvas canvas, Size size) {
    final double u = size.width / 24;
    canvas.save();
    canvas.scale(u);
    final Paint stroke = Paint()
      ..color = colour
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Paint fill = Paint()..color = colour;
    switch (mark) {
      case _Mark.briefcase:
        canvas.drawRRect(
          RRect.fromLTRBR(3, 7.5, 21, 20, const Radius.circular(3)),
          stroke,
        );
        canvas.drawPath(
          Path()
            ..moveTo(9, 7.5)
            ..lineTo(9, 5.5)
            ..quadraticBezierTo(9, 4, 10.5, 4)
            ..lineTo(13.5, 4)
            ..quadraticBezierTo(15, 4, 15, 5.5)
            ..lineTo(15, 7.5),
          stroke,
        );
        canvas.drawLine(const Offset(3.5, 13), const Offset(20.5, 13), stroke);
        canvas.drawRRect(
          RRect.fromLTRBR(10.25, 11.25, 13.75, 14.75, const Radius.circular(1)),
          fill,
        );
      case _Mark.compass:
        canvas.drawCircle(const Offset(12, 12), 9, stroke);
        canvas.drawPath(
          Path()
            ..moveTo(17, 7)
            ..lineTo(13.7, 13.7)
            ..lineTo(7, 17)
            ..lineTo(10.3, 10.3)
            ..close(),
          fill,
        );
        canvas.drawCircle(
          const Offset(12, 12),
          1.1,
          Paint()..color = Colors.black.withValues(alpha: 0.55),
        );
      case _Mark.sparkles:
        canvas.drawPath(_star(const Offset(10, 13.5), 8), fill);
        canvas.drawPath(_star(const Offset(18.5, 5.5), 3.6), fill);
        canvas.drawPath(
          _star(const Offset(19.5, 17.5), 2.2),
          Paint()..color = colour.withValues(alpha: 0.7),
        );
      case _Mark.stack:
        final int n = cards.clamp(1, 3);
        for (int i = 0; i < n; i++) {
          final double t = n == 1 ? 0 : i / (n - 1) - 0.5;
          final bool front = i == n - 1;
          canvas.save();
          canvas.translate(12 + t * 7, 12.5);
          canvas.rotate(t * 0.42);
          final RRect card = RRect.fromLTRBR(
            -5.5,
            -8,
            5.5,
            8,
            const Radius.circular(2.2),
          );
          canvas.drawRRect(
            card,
            Paint()
              ..color = front
                  ? colour
                  : Color.alphaBlend(
                      colour.withValues(alpha: 0.35),
                      const Color(0xFF1A1A1A),
                    ),
          );
          if (!front) {
            canvas.drawRRect(
              card,
              Paint()
                ..color = Colors.black.withValues(alpha: 0.6)
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.2,
            );
          } else {
            final Paint ink = Paint()
              ..color = Colors.black.withValues(alpha: 0.45)
              ..strokeWidth = 1.3
              ..strokeCap = StrokeCap.round;
            canvas.drawLine(
              const Offset(-2.8, -3.5),
              const Offset(2.8, -3.5),
              ink,
            );
            canvas.drawLine(
              const Offset(-2.8, -0.5),
              const Offset(1.2, -0.5),
              ink,
            );
          }
          canvas.restore();
        }
      case _Mark.sunrise:
        canvas.drawPath(
          Path()..addArc(
            Rect.fromCircle(center: const Offset(12, 17), radius: 5.5),
            math.pi,
            math.pi,
          ),
          stroke,
        );
        for (final double a in [-150.0, -115.0, -90.0, -65.0, -30.0]) {
          final double r = a * math.pi / 180;
          canvas.drawLine(
            Offset(12 + 8.2 * math.cos(r), 17 + 8.2 * math.sin(r)),
            Offset(12 + 10.4 * math.cos(r), 17 + 10.4 * math.sin(r)),
            stroke,
          );
        }
        canvas.drawLine(const Offset(2.5, 17), const Offset(21.5, 17), stroke);
        canvas.drawLine(
          const Offset(7, 20.8),
          const Offset(17, 20.8),
          stroke..color = colour.withValues(alpha: 0.5),
        );
      case _Mark.coffee:
        canvas.drawPath(
          Path()
            ..moveTo(4.5, 10)
            ..lineTo(17, 10)
            ..lineTo(17, 15)
            ..quadraticBezierTo(17, 20, 12, 20)
            ..lineTo(9.5, 20)
            ..quadraticBezierTo(4.5, 20, 4.5, 15)
            ..close(),
          stroke,
        );
        canvas.drawPath(
          Path()
            ..moveTo(17, 11.5)
            ..quadraticBezierTo(20.8, 11.2, 20.8, 13.6)
            ..quadraticBezierTo(20.8, 16, 17, 16),
          stroke,
        );
        for (final double x in [8.5, 12.5]) {
          canvas.drawPath(
            Path()
              ..moveTo(x, 7.5)
              ..cubicTo(x - 1.4, 6.2, x + 1.4, 4.8, x, 3),
            stroke,
          );
        }
      case _Mark.moon:
        canvas.drawPath(
          Path.combine(
            PathOperation.difference,
            Path()..addOval(
              Rect.fromCircle(center: const Offset(11, 13), radius: 8.5),
            ),
            Path()..addOval(
              Rect.fromCircle(center: const Offset(16, 8.5), radius: 7.5),
            ),
          ),
          fill,
        );
        canvas.drawPath(_star(const Offset(18.5, 4.5), 2.6), fill);
        canvas.drawPath(
          _star(const Offset(21, 11), 1.6),
          Paint()..color = colour.withValues(alpha: 0.7),
        );
      case _Mark.flame:
        final Path outer = Path()
          ..moveTo(12, 1.5)
          ..cubicTo(13, 5.5, 19.5, 8.5, 19.5, 14.5)
          ..cubicTo(19.5, 19, 16, 22.5, 12, 22.5)
          ..cubicTo(8, 22.5, 4.5, 19, 4.5, 14.5)
          ..cubicTo(4.5, 11, 6.5, 9, 7.5, 7.5)
          ..cubicTo(8, 9.5, 9, 10.8, 10, 11)
          ..cubicTo(9.6, 7.5, 10.5, 4, 12, 1.5)
          ..close();
        canvas.drawPath(
          outer,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_yellow, _orange, Color(0xFFFF3D1A)],
            ).createShader(const Rect.fromLTRB(0, 1.5, 24, 22.5)),
        );
        final Path inner = Path()
          ..moveTo(12, 11)
          ..cubicTo(13, 13.5, 15.5, 15, 15.5, 17.8)
          ..cubicTo(15.5, 19.9, 13.9, 21.3, 12, 21.3)
          ..cubicTo(10.1, 21.3, 8.5, 19.9, 8.5, 17.8)
          ..cubicTo(8.5, 15, 11, 13.5, 12, 11)
          ..close();
        canvas.drawPath(inner, Paint()..color = const Color(0xFFFFF1B8));
    }
    canvas.restore();
  }

  /// A four-pointed sparkle, its sides drawn in toward the middle.
  static Path _star(Offset c, double r) => Path()
    ..moveTo(c.dx, c.dy - r)
    ..quadraticBezierTo(c.dx + r * 0.14, c.dy - r * 0.14, c.dx + r, c.dy)
    ..quadraticBezierTo(c.dx + r * 0.14, c.dy + r * 0.14, c.dx, c.dy + r)
    ..quadraticBezierTo(c.dx - r * 0.14, c.dy + r * 0.14, c.dx - r, c.dy)
    ..quadraticBezierTo(c.dx - r * 0.14, c.dy - r * 0.14, c.dx, c.dy - r)
    ..close();

  @override
  bool shouldRepaint(covariant _MarkPainter old) =>
      old.mark != mark || old.colour != colour || old.cards != cards;
}

/// A soft light high on the black, in the colour of the page or the pick.
class _Glow extends StatelessWidget {
  const _Glow({required this.colour});

  final Color colour;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: colour),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, c, _) => Stack(
          children: [
            Align(
              alignment: const Alignment(0.9, -1.05),
              child: SizedBox(
                width: 520,
                height: 520,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        c!.withValues(alpha: 0.22),
                        c.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Comes up into place after [delay], once; at once for less motion.
class _In extends StatefulWidget {
  const _In({required this.delay, required this.child});

  final Duration delay;
  final Widget child;

  @override
  State<_In> createState() => _InState();
}

class _InState extends State<_In> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  Timer? _t;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.isAnimating || _c.value > 0 || _t != null) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else {
      _t = Timer(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _t?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Animation<double> a = CurvedAnimation(
      parent: _c,
      curve: Curves.easeOutQuart,
    );
    return FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.14),
          end: Offset.zero,
        ).animate(a),
        child: widget.child,
      ),
    );
  }
}
