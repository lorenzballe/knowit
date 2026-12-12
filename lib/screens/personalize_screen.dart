import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../analytics.dart';
import '../data/topics.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../state/personal_answers.dart';
import '../theme.dart';
import '../widgets/ambient.dart';
import '../widgets/reminder_ask.dart' show ReminderMoment, ReminderPreview;
import '../widgets/subject_icon.dart';
import '../widgets/ui.dart' show SkipCorner, clockTime;

/// The first run's few questions, right after the welcome: only those that
/// change the app. Why (the subjects leaned to, and the paywall's
/// headline), how long a day (said back on the goal), when (the reminder's
/// default time), and a days-in-a-row goal for the streak, seven picked.
///
/// The welcome goes on here rather than a quiz starting: the same black and
/// drifting light, the same dots, the same white button. And the answers
/// are the app's own object, the card: why is three cards in their
/// subjects' colours to pick from a deck, how long a deck that grows, when
/// the nudge itself as it will arrive, and the goal a row of cards to come,
/// the first one today's.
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

/// The subject each reason to learn is drawn as.
const Map<LearnWhy, String> _whySubject = {
  LearnWhy.work: 'economics',
  LearnWhy.curiosity: 'science',
  LearnWhy.impress: 'pop_culture',
};

Color _subject(String key) => kTopics[key]!.color;

const Color _flame = Color(0xFFFF7A1A);

/// A duration, or none when the reader has asked for less motion.
Duration _ms(BuildContext context, int ms) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: ms);

/// Settles without passing its mark: the spring the app uses, critically
/// damped.
const Curve _spring = Curves.easeOutCubic;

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

  void _picked(VoidCallback set, {int hold = 460}) {
    HapticFeedback.selectionClick();
    setState(set);
    _next?.cancel();
    _next = Timer(Duration(milliseconds: hold), () {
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

  /// The welcome's three lights, leaning to what this page is about.
  List<Color> get _blooms => switch (_page) {
    0 => [
      _why == null ? const Color(0xFF2B4BFF) : _subject(_whySubject[_why]!),
      _subject('economics'),
      _subject('pop_culture'),
    ],
    1 => [const Color(0xFF2B4BFF), const Color(0xFFFFC93C), _flame],
    2 => [
      (_moment(_when ?? ReadWhen.evening)).ground,
      const Color(0xFF2B4BFF),
      const Color(0xFFC24BE0),
    ],
    _ => [_flame, const Color(0xFFFFC93C), const Color(0xFFFF2E9C)],
  };

  @override
  Widget build(BuildContext context) {
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final Size screen = MediaQuery.sizeOf(context);
    final double side = screen.width < 380 ? 20 : 24;
    return Theme(
      data: buildAstutoTheme(Brightness.dark),
      child: Scaffold(
        key: const ValueKey('personalize-page'),
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            Positioned.fill(child: AmbientBlooms(colors: _blooms)),
            const Positioned.fill(child: Bokeh()),
            // The light goes dark under the words, as on the welcome.
            const Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x33000000),
                        Color(0x99000000),
                        Color(0xE6000000),
                      ],
                      stops: [0, 0.45, 1],
                    ),
                  ),
                ),
              ),
            ),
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
                    side: side,
                    onBack: _page > 0 ? _back : null,
                    onSkip: () => _finish(skipped: true),
                  ),
                  SizedBox(height: screen.height < 700 ? 20 : 28),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: _ms(context, 480),
                      reverseDuration: _ms(context, 240),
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
        final List<(LearnWhy, String, String, double)> whys = [
          (LearnWhy.work, l.personalWhyWork, l.personalWhyWorkLine, -1.4),
          (
            LearnWhy.curiosity,
            l.personalWhyCuriosity,
            l.personalWhyCuriosityLine,
            1.1,
          ),
          (
            LearnWhy.impress,
            l.personalWhyImpress,
            l.personalWhyImpressLine,
            -0.8,
          ),
        ];
        return _Question(
          title: l.personalWhyTitle,
          line: l.personalWhyLine,
          options: [
            for (final (LearnWhy w, String t, String s, double tilt) in whys)
              _WhyCard(
                key: ValueKey('personal-why-${w.name}'),
                subject: _whySubject[w]!,
                title: t,
                line: s,
                tilt: tilt,
                picked: _why == w,
                dimmed: _why != null && _why != w,
                onTap: () => _picked(() => _why = w),
              ),
          ],
        );
      case 1:
        return _Question(
          title: l.personalTimeTitle,
          line: l.personalTimeLine,
          options: [
            for (final (int m, int cards, String s) in [
              (2, 1, l.personalTime2Line),
              (5, 3, l.personalTime5Line),
              (10, 5, l.personalTime10Line),
            ])
              _TimeOption(
                key: ValueKey('personal-minutes-$m'),
                cards: cards,
                title: l.personalMinutes(m),
                line: s,
                picked: _minutes == m,
                dimmed: _minutes != null && _minutes != m,
                onTap: () => _picked(() => _minutes = m),
              ),
          ],
        );
      case 2:
        final ReadWhen shown = _when ?? ReadWhen.evening;
        return _Question(
          title: l.personalWhenTitle,
          line: l.personalWhenLine,
          staggered: false,
          options: [
            _In(
              delay: const Duration(milliseconds: 80),
              child: AnimatedOpacity(
                opacity: _when == null ? 0.82 : 1,
                duration: _ms(context, 260),
                child: ReminderPreview(
                  moment: _moment(shown),
                  time: clockTime(context, PersonalAnswers.timeOf(shown)),
                  title: l.nudgeTitle,
                  question: _nudgeQuestion(shown),
                ),
              ),
            ),
            _In(
              delay: const Duration(milliseconds: 170),
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    for (final (int i, (ReadWhen w, _Mark mark, String t)) in [
                      (ReadWhen.morning, _Mark.sunrise, l.personalWhenMorning),
                      (ReadWhen.lunch, _Mark.coffee, l.personalWhenLunch),
                      (ReadWhen.evening, _Mark.moon, l.personalWhenEvening),
                    ].indexed) ...[
                      if (i > 0) const SizedBox(width: 10),
                      Expanded(
                        child: _WhenChoice(
                          key: ValueKey('personal-when-${w.name}'),
                          mark: mark,
                          colour: _moment(w).ground,
                          title: t,
                          time: clockTime(context, PersonalAnswers.timeOf(w)),
                          picked: _when == w,
                          onTap: () => _picked(() => _when = w, hold: 820),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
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

  /// The question the first nudge at [when] would carry, as the reminder
  /// sheet shows it.
  String _nudgeQuestion(ReadWhen when) {
    try {
      final DateTime lands = widget.app.firstNudgeAt(
        PersonalAnswers.timeOf(when),
      );
      return widget.app.leadOn(lands).question;
    } catch (_) {
      return context.l10n.personalWhenLine;
    }
  }
}

ReminderMoment _moment(ReadWhen w) => switch (w) {
  ReadWhen.morning => ReminderMoment.morning,
  ReadWhen.lunch => ReminderMoment.lunch,
  ReadWhen.evening => ReminderMoment.evening,
};

/// What stays at the top through the four: a glass back button, the
/// welcome's dots, and Skip in words.
class _Header extends StatelessWidget {
  const _Header({
    required this.page,
    required this.side,
    required this.onBack,
    required this.onSkip,
  });

  final int page;
  final double side;
  final VoidCallback? onBack;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final double h = math.max(40, SkipCorner.heightOf(context));
    return SizedBox(
      height: h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _Dots(count: PersonalizeScreen.pages, active: page),
          Row(
            children: [
              AnimatedOpacity(
                opacity: onBack == null ? 0 : 1,
                duration: _ms(context, 220),
                child: IgnorePointer(
                  ignoring: onBack == null,
                  child: _GlassBack(
                    key: onBack == null
                        ? null
                        : const ValueKey('personalize-back'),
                    onTap: onBack ?? () {},
                  ),
                ),
              ),
              const Spacer(),
              SkipCorner(
                key: const ValueKey('personalize-skip'),
                onTap: onSkip,
                color: Colors.white,
                inset: SkipCorner.edge - 2,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The welcome's dots: the one here white, the rest faint.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.active});

  final int count;
  final int active;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < count; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: AnimatedContainer(
              duration: _ms(context, 350),
              curve: _spring,
              width: i == active ? 18 : 7,
              height: 7,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: i == active
                    ? Colors.white
                    : Colors.white.withValues(alpha: i < active ? 0.6 : 0.26),
              ),
            ),
          ),
      ],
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
        child: ClipOval(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.1),
                border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
              ),
              alignment: Alignment.center,
              // Optically centred: a chevron's weight sits to its left.
              child: const Padding(
                padding: EdgeInsets.only(right: 1.5),
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CustomPaint(painter: _ChevronPainter()),
                ),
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

/// Text set the way a headline is: its lines as even as they will go, so
/// that no word is left alone on the last.
class _Balanced extends StatelessWidget {
  const _Balanced(this.text, {required this.style, super.key});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final TextStyle full = DefaultTextStyle.of(context).style.merge(style);
    return LayoutBuilder(
      builder: (context, box) {
        final double max = box.maxWidth;
        int lines(double w) {
          final TextPainter t = TextPainter(
            text: TextSpan(text: text, style: full),
            textDirection: Directionality.of(context),
            textScaler: scaler,
          )..layout(maxWidth: w);
          final int n = t.computeLineMetrics().length;
          t.dispose();
          return n;
        }

        double width = max;
        final int n = lines(max);
        if (n > 1 && n < 4) {
          double lo = max * 0.5, hi = max;
          for (int i = 0; i < 12; i++) {
            final double mid = (lo + hi) / 2;
            if (lines(mid) > n) {
              lo = mid;
            } else {
              hi = mid;
            }
          }
          width = math.min(max, hi + 6);
        }
        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox(
            width: width,
            child: Text(text, style: full),
          ),
        );
      },
    );
  }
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
      clipBehavior: Clip.none,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Title(title),
          if (line != null) ...[const SizedBox(height: 10), _Subline(line!)],
          SizedBox(height: small ? 20 : 28),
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
    final double size = MediaQuery.sizeOf(context).width < 380 ? 32 : 35;
    return Semantics(
      header: true,
      child: _Balanced(
        text,
        key: const ValueKey('personalize-title'),
        style: AppText.display(
          size: size,
          weight: FontWeight.w600,
          height: 1.06,
          spacing: -1.1,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _Subline extends StatelessWidget {
  const _Subline(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return _Balanced(
      text,
      style: AppText.body(
        size: 15.5,
        height: 1.4,
        color: Colors.white.withValues(alpha: 0.62),
      ),
    );
  }
}

/// Give under the finger, and the picked card's lift: the card straightens
/// from its [tilt], rises a little and comes forward; the others recede.
class _Lift extends StatefulWidget {
  const _Lift({
    required this.onTap,
    required this.child,
    required this.picked,
    this.dimmed = false,
    this.tilt = 0,
  });

  final VoidCallback onTap;
  final Widget child;
  final bool picked;
  final bool dimmed;

  /// Degrees, as the card lies in the deck before it is picked.
  final double tilt;

  @override
  State<_Lift> createState() => _LiftState();
}

class _LiftState extends State<_Lift> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final double scale = _down
        ? 0.975
        : widget.picked
        ? 1.015
        : widget.dimmed
        ? 0.965
        : 1;
    return Semantics(
      button: true,
      selected: widget.picked,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedSlide(
          offset: Offset(0, widget.picked ? -0.03 : 0),
          duration: _ms(context, 360),
          curve: _spring,
          child: AnimatedRotation(
            turns: widget.picked ? 0 : widget.tilt / 360,
            duration: _ms(context, 360),
            curve: _spring,
            child: AnimatedScale(
              scale: scale,
              duration: _ms(context, _down ? 90 : 360),
              curve: _spring,
              child: AnimatedOpacity(
                opacity: widget.dimmed ? 0.5 : 1,
                duration: _ms(context, 260),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A reason to learn as an Astute card in miniature: its subject's colour
/// whole, the subject's mark and name in small capitals along the top, the
/// reason in the display face, a line under it.
class _WhyCard extends StatelessWidget {
  const _WhyCard({
    super.key,
    required this.subject,
    required this.title,
    required this.line,
    required this.tilt,
    required this.picked,
    required this.dimmed,
    required this.onTap,
  });

  final String subject;
  final String title;
  final String line;
  final double tilt;
  final bool picked;
  final bool dimmed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TopicStyle s = kTopics[subject]!;
    final Color ink = s.ink;
    return _Lift(
      onTap: onTap,
      picked: picked,
      dimmed: dimmed,
      tilt: tilt,
      child: AnimatedContainer(
        duration: _ms(context, 360),
        curve: _spring,
        padding: const EdgeInsets.fromLTRB(20, 16, 16, 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(s.color, Colors.white, 0.1)!,
              s.color,
              Color.lerp(s.color, Colors.black, 0.08)!,
            ],
            stops: const [0, 0.5, 1],
          ),
          boxShadow: [
            BoxShadow(
              color: picked
                  ? s.color.withValues(alpha: 0.38)
                  : Colors.black.withValues(alpha: 0.45),
              blurRadius: picked ? 30 : 16,
              spreadRadius: picked ? -8 : -4,
              offset: Offset(0, picked ? 10 : 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SubjectIcon(subject: s.name, size: 16, ink: ink),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.l10n.subjectName(subject).toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.label(
                      size: 11,
                      weight: FontWeight.w700,
                      spacing: 1.4,
                      color: ink.withValues(alpha: 0.72),
                    ),
                  ),
                ),
                _Tick(picked: picked, ink: ink, ground: s.color),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: AppText.display(
                size: 23,
                weight: FontWeight.w600,
                height: 1.1,
                spacing: -0.5,
                color: ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              line,
              style: AppText.body(
                size: 14.5,
                height: 1.35,
                color: ink.withValues(alpha: 0.74),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The picked sign in a card's own ink: a ring, filling.
class _Tick extends StatelessWidget {
  const _Tick({required this.picked, required this.ink, required this.ground});

  final bool picked;
  final Color ink;
  final Color ground;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: _ms(context, 240),
      curve: _spring,
      width: 24,
      height: 24,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: picked ? ink : Colors.transparent,
        border: Border.all(
          color: ink.withValues(alpha: picked ? 1 : 0.35),
          width: 1.5,
        ),
      ),
      child: AnimatedOpacity(
        opacity: picked ? 1 : 0,
        duration: _ms(context, 200),
        child: CustomPaint(painter: _CheckPainter(ground)),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  const _CheckPainter(this.colour);

  final Color colour;

  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawPath(
      Path()
        ..moveTo(s.width * 0.08, s.height * 0.52)
        ..lineTo(s.width * 0.38, s.height * 0.8)
        ..lineTo(s.width * 0.92, s.height * 0.2),
      Paint()
        ..color = colour
        ..style = PaintingStyle.stroke
        ..strokeWidth = s.width * 0.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CheckPainter old) => old.colour != colour;
}

/// Glass, drawn by hand: the black under it blurred, a breath of white, a
/// hairline; picked, a white ring.
class _Glass extends StatelessWidget {
  const _Glass({required this.child, this.picked = false, this.radius = 24});

  final Widget child;
  final bool picked;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final BorderRadius r = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: r,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: AnimatedContainer(
          duration: _ms(context, 260),
          curve: _spring,
          foregroundDecoration: BoxDecoration(
            borderRadius: r,
            border: Border.all(
              color: Colors.white.withValues(alpha: picked ? 0.95 : 0.12),
              width: picked ? 1.6 : 1,
            ),
          ),
          decoration: BoxDecoration(
            borderRadius: r,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: picked ? 0.15 : 0.09),
                Colors.white.withValues(alpha: picked ? 0.07 : 0.035),
              ],
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// The colours a small deck is dealt in.
const List<String> _deckSubjects = [
  'economics',
  'science',
  'space',
  'pop_culture',
  'history',
];

/// Minutes a day as a deck of real cards, one, three or five, fanned.
class _TimeOption extends StatelessWidget {
  const _TimeOption({
    super.key,
    required this.cards,
    required this.title,
    required this.line,
    required this.picked,
    required this.dimmed,
    required this.onTap,
  });

  final int cards;
  final String title;
  final String line;
  final bool picked;
  final bool dimmed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _Lift(
      onTap: onTap,
      picked: picked,
      dimmed: dimmed,
      child: _Glass(
        picked: picked,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
          child: Row(
            children: [
              SizedBox(width: 92, height: 72, child: _Deck(cards: cards)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppText.display(
                        size: 24,
                        weight: FontWeight.w600,
                        height: 1.05,
                        spacing: -0.6,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _Balanced(
                      line,
                      style: AppText.body(
                        size: 14,
                        height: 1.3,
                        color: Colors.white.withValues(alpha: 0.62),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _Tick(picked: picked, ink: Colors.white, ground: Colors.black),
            ],
          ),
        ),
      ),
    );
  }
}

/// A fan of [cards] mini Astute cards, the front one straight.
class _Deck extends StatelessWidget {
  const _Deck({required this.cards});

  final int cards;

  @override
  Widget build(BuildContext context) {
    const double w = 40, h = 54;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        for (int i = cards - 1; i >= 0; i--)
          Transform.translate(
            offset: Offset(i * (cards > 3 ? 7.0 : 10.0) - (cards - 1) * 3.0, 0),
            child: Transform.rotate(
              angle: i * (cards > 3 ? 0.11 : 0.15),
              alignment: Alignment.bottomCenter,
              child: _MiniCard(subject: _deckSubjects[i], width: w, height: h),
            ),
          ),
      ],
    );
  }
}

/// An Astute card at the size of a stamp: its colour, its mark at the top,
/// two lines of question.
class _MiniCard extends StatelessWidget {
  const _MiniCard({
    required this.subject,
    required this.width,
    required this.height,
  });

  final String subject;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final TopicStyle s = kTopics[subject]!;
    final Color ink = s.ink.withValues(alpha: 0.55);
    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(width * 0.14),
      decoration: BoxDecoration(
        color: s.color,
        borderRadius: BorderRadius.circular(width * 0.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 6,
            offset: const Offset(-1, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SubjectIcon(subject: s.name, size: width * 0.24, ink: ink),
          const Spacer(),
          Container(height: 3, width: width * 0.66, color: ink),
          const SizedBox(height: 3),
          Container(height: 3, width: width * 0.44, color: ink),
        ],
      ),
    );
  }
}

/// A time of day under the nudge's picture: its mark, the hour, its name.
/// Picked, it takes the hour's colour whole.
class _WhenChoice extends StatelessWidget {
  const _WhenChoice({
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
    final Color ink = picked ? inkOn(colour) : Colors.white;
    return _Lift(
      onTap: onTap,
      picked: picked,
      child: AnimatedContainer(
        duration: _ms(context, 300),
        curve: _spring,
        padding: const EdgeInsets.fromLTRB(8, 16, 8, 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: picked ? colour : Colors.white.withValues(alpha: 0.07),
          border: Border.all(
            color: picked ? colour : Colors.white.withValues(alpha: 0.12),
          ),
          boxShadow: [
            BoxShadow(
              color: colour.withValues(alpha: picked ? 0.4 : 0),
              blurRadius: 24,
              spreadRadius: -8,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            SizedBox(
              width: 28,
              height: 28,
              child: CustomPaint(
                painter: _MarkPainter(mark, picked ? ink : colour),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              time,
              style: AppText.display(
                size: 21,
                weight: FontWeight.w600,
                height: 1,
                spacing: -0.4,
                color: ink,
              ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: AppText.body(
                size: 13,
                weight: FontWeight.w600,
                height: 1.2,
                color: ink.withValues(alpha: picked ? 0.8 : 0.62),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The goal, as the streak's own moment draws a streak: the days as a big
/// number, and under it the cards to come, today's dealt and lit.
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
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedSwitcher(
                        duration: _ms(context, 280),
                        switchInCurve: _spring,
                        transitionBuilder: (child, a) => FadeTransition(
                          opacity: a,
                          child: SlideTransition(
                            position: Tween(
                              begin: const Offset(0, 0.12),
                              end: Offset.zero,
                            ).animate(a),
                            child: child,
                          ),
                        ),
                        child: KeyedSubtree(
                          key: ValueKey(goal),
                          child: Text(
                            '$goal',
                            key: const ValueKey('personal-goal-number'),
                            style: AppText.display(
                              size: 112,
                              weight: FontWeight.w500,
                              height: 1,
                              spacing: -4,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        l.personalGoalUnit,
                        style: AppText.display(
                          size: 26,
                          weight: FontWeight.w400,
                          height: 1.2,
                          color: Colors.white.withValues(alpha: 0.86),
                        ),
                      ),
                      const SizedBox(height: 28),
                      _Days(goal: goal),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        _In(
          delay: const Duration(milliseconds: 160),
          child: Row(
            children: [
              for (final int g in kStreakGoals) ...[
                if (g != kStreakGoals.first) const SizedBox(width: 10),
                Expanded(
                  child: _GoalChoice(
                    key: ValueKey('personal-goal-$g'),
                    days: g,
                    popular: g == kDefaultStreakGoal
                        ? l.personalGoalPopular
                        : null,
                    picked: g == goal,
                    onTap: () => onPick(g),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        _WhiteButton(
          key: const ValueKey('personal-commit'),
          label: l.personalGoalCommit(goal),
          onTap: onCommit,
        ),
      ],
    );
  }
}

class _GoalChoice extends StatelessWidget {
  const _GoalChoice({
    super.key,
    required this.days,
    required this.picked,
    required this.onTap,
    this.popular,
  });

  final int days;
  final String? popular;
  final bool picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _Lift(
      onTap: onTap,
      picked: picked,
      child: _Glass(
        picked: picked,
        radius: 18,
        child: SizedBox(
          height: 64,
          child: Stack(
            children: [
              Align(
                alignment: Alignment(0, popular == null ? 0 : -0.34),
                child: Text(
                  '$days',
                  style: AppText.display(
                    size: 24,
                    weight: FontWeight.w600,
                    height: 1,
                    color: Colors.white,
                  ),
                ),
              ),
              if (popular != null)
                Positioned(
                  left: 4,
                  right: 4,
                  bottom: 10,
                  child: Text(
                    popular!,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(
                      size: 10.5,
                      weight: FontWeight.w700,
                      color: const Color(0xFFFFB000),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The days of the goal as cards to come, seven to a row: today's dealt
/// face up in the flame's colour, the rest their outlines.
class _Days extends StatelessWidget {
  const _Days({required this.goal});

  final int goal;

  static const double w = 22, h = 30, gap = 9;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: _ms(context, 360),
      curve: _spring,
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: 7 * w + 6 * gap,
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: gap,
          runSpacing: gap,
          children: [
            for (int i = 0; i < goal; i++)
              _Deal(
                key: ValueKey('day-$i'),
                delay: Duration(milliseconds: 14 * (i % 30)),
                child: i == 0 ? const _Today() : const _Ghost(),
              ),
          ],
        ),
      ),
    );
  }
}

class _Today extends StatelessWidget {
  const _Today();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _Days.w,
      height: _Days.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFB000), _flame],
        ),
        boxShadow: [
          BoxShadow(color: _flame.withValues(alpha: 0.6), blurRadius: 14),
        ],
      ),
      padding: const EdgeInsets.all(4),
      child: const CustomPaint(
        painter: _MarkPainter(_Mark.flame, Colors.white),
      ),
    );
  }
}

class _Ghost extends StatelessWidget {
  const _Ghost();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _Days.w,
      height: _Days.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: Colors.white.withValues(alpha: 0.05),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.22),
          width: 1.2,
        ),
      ),
    );
  }
}

/// Dealt into place once, after [delay]: up and in, no overshoot.
class _Deal extends StatefulWidget {
  const _Deal({super.key, required this.delay, required this.child});

  final Duration delay;
  final Widget child;

  @override
  State<_Deal> createState() => _DealState();
}

class _DealState extends State<_Deal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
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
    final Animation<double> a = CurvedAnimation(parent: _c, curve: _spring);
    return FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.35),
          end: Offset.zero,
        ).animate(a),
        child: widget.child,
      ),
    );
  }
}

/// The welcome's white button: the same height, corner and words.
class _WhiteButton extends StatefulWidget {
  const _WhiteButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_WhiteButton> createState() => _WhiteButtonState();
}

class _WhiteButtonState extends State<_WhiteButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? 0.985 : 1,
          duration: const Duration(milliseconds: 120),
          child: AnimatedOpacity(
            opacity: _down ? 0.86 : 1,
            duration: const Duration(milliseconds: 120),
            child: Container(
              constraints: const BoxConstraints(minHeight: 57),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Text(
                widget.label,
                textAlign: TextAlign.center,
                style: AppText.body(
                  size: 17,
                  weight: FontWeight.w600,
                  spacing: -0.2,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The marks for the times of day and the streak, drawn on a 24-unit grid
/// the way the subjects' are: round caps, one weight.
enum _Mark { sunrise, coffee, moon, flame }

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.mark, this.colour);

  final _Mark mark;
  final Color colour;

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
        canvas.drawLine(const Offset(7, 20.8), const Offset(17, 20.8), stroke);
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
      case _Mark.flame:
        canvas.drawPath(
          Path()
            ..moveTo(12, 1.5)
            ..cubicTo(13, 5.5, 19.5, 8.5, 19.5, 14.5)
            ..cubicTo(19.5, 19, 16, 22.5, 12, 22.5)
            ..cubicTo(8, 22.5, 4.5, 19, 4.5, 14.5)
            ..cubicTo(4.5, 11, 6.5, 9, 7.5, 7.5)
            ..cubicTo(8, 9.5, 9, 10.8, 10, 11)
            ..cubicTo(9.6, 7.5, 10.5, 4, 12, 1.5)
            ..close(),
          fill,
        );
    }
    canvas.restore();
  }

  static Path _star(Offset c, double r) => Path()
    ..moveTo(c.dx, c.dy - r)
    ..quadraticBezierTo(c.dx + r * 0.14, c.dy - r * 0.14, c.dx + r, c.dy)
    ..quadraticBezierTo(c.dx + r * 0.14, c.dy + r * 0.14, c.dx, c.dy + r)
    ..quadraticBezierTo(c.dx - r * 0.14, c.dy + r * 0.14, c.dx - r, c.dy)
    ..quadraticBezierTo(c.dx - r * 0.14, c.dy - r * 0.14, c.dx, c.dy - r)
    ..close();

  @override
  bool shouldRepaint(covariant _MarkPainter old) =>
      old.mark != mark || old.colour != colour;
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
          begin: const Offset(0, 0.12),
          end: Offset.zero,
        ).animate(a),
        child: widget.child,
      ),
    );
  }
}
