import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../remote/knobs.dart';
import '../remote/remote_screens.dart';
import '../analytics.dart';
import '../data/topics.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../state/personal_answers.dart';
import '../theme.dart';
import '../widgets/ambient.dart';
import '../widgets/brand_mark.dart';
import '../widgets/reminder_ask.dart' show ReminderMoment;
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
    this.after = 0,
  });

  /// How many questions come after these, for the dots.
  final int after;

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

/// A spring that passes its mark a little and comes back: for the goal's
/// sliding pick, where a touch of give reads as alive.
const Curve _bouncy = Cubic(0.34, 1.32, 0.64, 1);

/// The streak's colours, warm to hot, the way a flame burns.
const Color _ember = Color(0xFFFFC23C);
const Color _hot = Color(0xFFFF3D7F);

/// Along the flame's run: yellow at the start, orange, then hot pink.
Color _heat(double t) => t < 0.5
    ? Color.lerp(_ember, _flame, t * 2)!
    : Color.lerp(_flame, _hot, (t - 0.5) * 2)!;

extension _Look on BuildContext {
  bool get dark => p.isDark;

  /// Ink at [a] of its strength: white on the dark, near black on paper.
  Color ink([double a = 1]) => p.ink.withValues(alpha: a);
}

/// Cards a day for the minutes picked: said back on the goal.
int _cardsADay(int minutes) => minutes <= 2
    ? 1
    : minutes <= 5
    ? 3
    : 5;

class _PersonalizeScreenState extends State<PersonalizeScreen> {
  /// The pages asked, in order: the four as built, or the ones the server
  /// names (lib/remote/remote_screens.dart, OnboardingRemote), read once.
  late final List<String> _steps = OnboardingRemote.pagesFor();
  late int _page = widget.startAt.clamp(0, _steps.length - 1);

  /// The page on screen, by name.
  String get _step => _steps[_page];

  /// To the next page, or the end after the last.
  void _onward() {
    if (_page + 1 >= _steps.length) {
      _finish();
      return;
    }
    HapticFeedback.lightImpact();
    setState(() {
      _forward = true;
      _page++;
    });
  }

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
      _onward();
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
  List<Color> get _blooms => switch (_step) {
    'why' => [
      _why == null ? const Color(0xFF2B4BFF) : _subject(_whySubject[_why]!),
      _subject('economics'),
      _subject('pop_culture'),
    ],
    'time' => [const Color(0xFF2B4BFF), const Color(0xFFFFC93C), _flame],
    'when' => [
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
    final Brightness b = Theme.of(context).brightness;
    final bool dark = b == Brightness.dark;
    final Color ground = dark ? Colors.black : Palette.light.surface;
    return Theme(
      data: buildAstutoTheme(b),
      child: Scaffold(
        key: const ValueKey('personalize-page'),
        backgroundColor: ground,
        body: Stack(
          children: [
            Positioned.fill(child: FirstRunLights(colors: _blooms)),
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
                  FirstRunHeader(
                    page: _page,
                    count: _steps.length + widget.after,
                    onBack: _page > 0 ? _back : null,
                    onSkip: () => _finish(skipped: true),
                  ),
                  SizedBox(height: screen.height < 700 ? 6 : 12),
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
    switch (_step) {
      case 'why':
        final List<(LearnWhy, String, String, double)> whys = [
          (LearnWhy.work, l.personalWhyWork, l.personalWhyWorkLine, -0.7),
          (
            LearnWhy.curiosity,
            l.personalWhyCuriosity,
            l.personalWhyCuriosityLine,
            0.6,
          ),
          (
            LearnWhy.impress,
            l.personalWhyImpress,
            l.personalWhyImpressLine,
            -0.4,
          ),
        ];
        return _Question(
          title: l.personalWhyTitle,
          line: l.personalWhyLine,
          optionMin: 112,
          optionMax: 176,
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
      case 'time':
        return _Question(
          title: l.personalTimeTitle,
          line: l.personalTimeLine,
          optionMin: 96,
          optionMax: 176,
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
      case 'when':
        final ReadWhen shown = _when ?? ReadWhen.evening;
        final Widget scene = _NudgeScene(
          moment: _moment(shown),
          time: clockTime(context, PersonalAnswers.timeOf(shown)),
          title: l.nudgeTitle,
          question: _nudgeQuestion(shown),
          settled: _when != null,
        );
        final Widget choices = IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
        );
        return _Question(
          title: l.personalWhenTitle,
          line: l.personalWhenLine,
          staggered: false,
          bodyMin: 330,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: FirstRunIn(
                  delay: const Duration(milliseconds: 80),
                  child: Center(child: scene),
                ),
              ),
              const SizedBox(height: 14),
              FirstRunIn(delay: const Duration(milliseconds: 170), child: choices),
            ],
          ),
          options: [
            FirstRunIn(
              delay: const Duration(milliseconds: 80),
              child: SizedBox(height: 250, child: scene),
            ),
            FirstRunIn(delay: const Duration(milliseconds: 170), child: choices),
          ],
        );
      default:
        return _Goal(
          goal: _goal,
          minutes: _minutes ?? 5,
          onPick: (g) {
            if (g == _goal) return;
            // The biggest goal lands harder: the pick is a promise.
            g == kStreakGoals.last
                ? HapticFeedback.mediumImpact()
                : HapticFeedback.selectionClick();
            setState(() => _goal = g);
          },
          onCommit: _page + 1 >= _steps.length ? _finish : _onward,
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

/// What stays at the top through the first run: a glass back button, the
/// welcome's dots, one a question to the last, and Skip in words.
class FirstRunHeader extends StatelessWidget {
  const FirstRunHeader({
    super.key,
    required this.page,
    required this.count,
    this.onBack,
    this.onSkip,
    this.skipKey = const ValueKey('personalize-skip'),
  });

  final int page;

  /// How many pages there are: the dots.
  final int count;
  final VoidCallback? onBack;

  /// Null once something is picked: Skip would throw it away.
  final VoidCallback? onSkip;
  final Key skipKey;

  @override
  Widget build(BuildContext context) {
    final double h = math.max(40, SkipCorner.heightOf(context));
    return SizedBox(
      height: h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _Dots(count: count, active: page),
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
              AnimatedOpacity(
                opacity: onSkip == null ? 0 : 1,
                duration: _ms(context, 200),
                child: IgnorePointer(
                  ignoring: onSkip == null,
                  child: Semantics(
                    button: true,
                    child: SkipCorner(
                      key: skipKey,
                      onTap: onSkip ?? () {},
                      color: context.ink(),
                      inset: SkipCorner.edge - 2,
                    ),
                  ),
                ),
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
                color: context.ink(
                  i == active
                      ? 1
                      : i < active
                      ? 0.55
                      : 0.2,
                ),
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
                color: context.ink(context.dark ? 0.1 : 0.06),
                border: Border.all(color: context.ink(0.14)),
              ),
              alignment: Alignment.center,
              // Optically centred: a chevron's weight sits to its left.
              child: Padding(
                padding: const EdgeInsets.only(right: 1.5),
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CustomPaint(painter: _ChevronPainter(context.ink())),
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
  const _ChevronPainter(this.colour);

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final double u = size.width / 16;
    canvas.drawPath(
      Path()
        ..moveTo(10 * u, 2.5 * u)
        ..lineTo(4.5 * u, 8 * u)
        ..lineTo(10 * u, 13.5 * u),
      Paint()
        ..color = colour
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2 * u
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _ChevronPainter old) => old.colour != colour;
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
///
/// The words stay at the top; the choices take the rest of the screen.
/// With [fill], each option is given an equal share of what is left (no
/// less than [optionMin], no more than [optionMax]) so the page reads as a
/// whole rather than a cluster floating in the middle; [body], when given,
/// is laid in that space instead. Only when large text leaves no room does
/// it fall back to the options at their own height, scrolling.
class _Question extends StatelessWidget {
  const _Question({
    required this.title,
    required this.options,
    this.line,
    this.staggered = true,
    this.optionMin = 96,
    this.optionMax = 168,
    this.body,
    this.bodyMin = 360,
  });

  final String title;
  final String? line;
  final List<Widget> options;
  final bool staggered;
  final double optionMin;
  final double optionMax;
  final Widget? body;
  final double bodyMin;

  Widget _head(bool small) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Title(title),
      if (line != null) ...[const SizedBox(height: 10), _Subline(line!)],
    ],
  );

  Widget _option(int i) => staggered
      ? FirstRunIn(
          delay: Duration(milliseconds: 90 + 70 * i),
          child: options[i],
        )
      : options[i];

  @override
  Widget build(BuildContext context) {
    final bool small = MediaQuery.sizeOf(context).height < 700;
    final bool bigText = MediaQuery.textScalerOf(context).scale(1) > 1.15;
    final double gap = small ? 10 : 14;
    final double foot = small ? 6 : 12;
    return LayoutBuilder(
      builder: (context, box) {
        Widget scrolling() => SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          clipBehavior: Clip.none,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _head(small),
                SizedBox(height: small ? 18 : 24),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (int i = 0; i < options.length; i++) ...[
                      if (i > 0) SizedBox(height: gap),
                      _option(i),
                    ],
                  ],
                ),
                SizedBox(height: foot),
              ],
            ),
          ),
        );
        if (bigText) return scrolling();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _head(small),
            SizedBox(height: small ? 18 : 24),
            Expanded(
              child: LayoutBuilder(
                builder: (context, area) {
                  final double room = area.maxHeight - foot;
                  // Too little room: the options at their own height,
                  // scrolling under the words.
                  Widget tight() => SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    clipBehavior: Clip.none,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: foot),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (int i = 0; i < options.length; i++) ...[
                            if (i > 0) SizedBox(height: gap),
                            _option(i),
                          ],
                        ],
                      ),
                    ),
                  );
                  if (body != null) {
                    if (room < bodyMin) return tight();
                    return Padding(
                      padding: EdgeInsets.only(bottom: foot),
                      child: body,
                    );
                  }
                  final int n = options.length;
                  final double per = (room - gap * (n - 1)) / n;
                  if (per < optionMin) return tight();
                  final double h = math.min(per, optionMax);
                  return Align(
                    // The choices follow the words straight on, so the page
                    // reads as one column; what height is left over falls
                    // under them, not in a gap between.
                    alignment: Alignment.topCenter,
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      clipBehavior: Clip.none,
                      child: Padding(
                        padding: EdgeInsets.only(bottom: foot),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (int i = 0; i < n; i++) ...[
                              if (i > 0) SizedBox(height: gap),
                              ConstrainedBox(
                                constraints: BoxConstraints(minHeight: h),
                                child: _option(i),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final Size screen = MediaQuery.sizeOf(context);
    final double size = screen.width < 380 || screen.height < 700 ? 33 : 38;
    return Semantics(
      header: true,
      child: _Balanced(
        text,
        key: const ValueKey('personalize-title'),
        style: AppText.display(
          size: size,
          weight: FontWeight.w600,
          height: 1.04,
          spacing: -1.3,
          color: context.ink(),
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
      style: AppText.body(size: 16.5, height: 1.4, color: context.ink(0.62)),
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
        ? 0.985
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
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          color: s.color,
          boxShadow: [
            // The lip: hard, a shade deeper, pressed further when picked.
            BoxShadow(
              color: Color.lerp(s.color, Colors.black, 0.22)!,
              offset: Offset(0, picked ? 6 : 4),
            ),
            if (picked)
              BoxShadow(
                color: s.color.withValues(alpha: 0.35),
                blurRadius: 30,
                offset: const Offset(0, 14),
              ),
          ],
        ),
        child: Stack(
          children: [
            // Soft light from the top left: depth without a border.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(-0.9, -1.2),
                    radius: 1.3,
                    colors: [
                      Colors.white.withValues(alpha: 0.22),
                      Colors.white.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            // The subject's mark, large and faint in the corner.
            Positioned(
              right: -18,
              bottom: -22,
              child: ExcludeSemantics(
                child: Opacity(
                  opacity: 0.13,
                  child: SubjectIcon(subject: s.name, size: 120, ink: ink),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 18, 20),
              child: _whyBody(context, s, ink),
            ),
          ],
        ),
      ),
    );
  }

  Widget _whyBody(BuildContext context, TopicStyle s, Color ink) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      // Given a share of the screen, the subject at the top and the
      // reason at the foot, as on a real card.
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                  size: 12,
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
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              maxLines: 2,
              style: AppText.display(
                size: 27,
                weight: FontWeight.w600,
                height: 1.08,
                spacing: -0.6,
                color: ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              line,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(
                size: 15,
                height: 1.35,
                color: ink.withValues(alpha: 0.74),
              ),
            ),
          ],
        ),
      ],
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
      width: 26,
      height: 26,
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: picked ? ink : ink.withValues(alpha: 0.14),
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
  const _Glass({required this.child, this.picked = false});

  final Widget child;
  final bool picked;
  static const double radius = 24;

  @override
  Widget build(BuildContext context) {
    final BorderRadius r = BorderRadius.circular(radius);
    final bool dark = context.dark;
    if (!dark) {
      // On paper there is nothing to blur: a raised white card instead,
      // a soft shadow under it, and the ink ring when picked.
      return AnimatedContainer(
        duration: _ms(context, 260),
        curve: _spring,
        foregroundDecoration: BoxDecoration(
          borderRadius: r,
          border: Border.all(
            color: context.ink(picked ? 0.9 : 0.07),
            width: picked ? 1.6 : 1,
          ),
        ),
        decoration: BoxDecoration(
          borderRadius: r,
          color: Colors.white.withValues(alpha: picked ? 1 : 0.82),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: picked ? 0.1 : 0.05),
              blurRadius: picked ? 24 : 14,
              offset: Offset(0, picked ? 8 : 4),
            ),
          ],
        ),
        child: ClipRRect(borderRadius: r, child: child),
      );
    }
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
        child: LayoutBuilder(
          builder: (context, box) {
            // Given a share of the screen, the deck grows into it.
            final double k = ((box.minHeight - 40) / 78).clamp(1.0, 1.35);
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 20, 18),
              child: Row(
                children: [
                  SizedBox(
                    width: 100 * k,
                    height: 78 * k,
                    child: FittedBox(
                      child: SizedBox(
                        width: 100,
                        height: 78,
                        child: _Deck(cards: cards),
                      ),
                    ),
                  ),
                  SizedBox(width: 12 + 6 * (k - 1)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppText.display(
                            size: 28,
                            weight: FontWeight.w600,
                            height: 1.05,
                            spacing: -0.6,
                            color: context.ink(),
                          ),
                        ),
                        const SizedBox(height: 4),
                        _Balanced(
                          line,
                          style: AppText.body(
                            size: 14.5,
                            height: 1.3,
                            color: context.ink(0.62),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  _Tick(
                    picked: picked,
                    ink: context.ink(),
                    ground: context.p.surface,
                  ),
                ],
              ),
            );
          },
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

/// The nudge as it will arrive, at the hour picked: a lock screen in the
/// hour's own colour, the time large in the display face, and the
/// notification on frosted glass at its foot. The same at night and on
/// paper, as a card's colour is; the glass is the colour seen through,
/// never a white slab.
class _NudgeScene extends StatelessWidget {
  const _NudgeScene({
    required this.moment,
    required this.time,
    required this.title,
    required this.question,
    required this.settled,
  });

  final ReminderMoment moment;
  final String time;
  final String title;
  final String question;
  final bool settled;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Color hue = moment.ground;
    final Color on = inkOn(hue);
    final Duration turn = _ms(context, 320);
    // The hour and its suffix apart, so the hour can be set large.
    final RegExpMatch? m = RegExp(r'^(\S+)\s*(.*)$').firstMatch(time);
    final String hour = m?.group(1) ?? time;
    final String suffix = m?.group(2) ?? '';
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: MergeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 400),
          child: AnimatedContainer(
            key: const ValueKey('personal-when-scene'),
            duration: turn,
            curve: Curves.easeOutCubic,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: moment.shades,
                stops: const [0, 0.55, 1],
              ),
              boxShadow: [
                BoxShadow(
                  color: hue.withValues(alpha: context.dark ? 0.32 : 0.26),
                  blurRadius: 48,
                  spreadRadius: -18,
                  offset: const Offset(0, 22),
                ),
              ],
            ),
            child: Stack(
              children: [
                // A low sun or moon of light behind the hour.
                Positioned(
                  right: -60,
                  top: -70,
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.32),
                          Colors.white.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(moment.glyph, size: 15, color: on),
                          const SizedBox(width: 7),
                          Flexible(
                            child: Text(
                              l.everyDayAt(time).toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.label(
                                size: 12,
                                weight: FontWeight.w700,
                                spacing: 1.3,
                                color: on.withValues(alpha: 0.8),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Expanded(
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: AnimatedSwitcher(
                              duration: turn,
                              child: Row(
                                key: ValueKey(time),
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    hour,
                                    style:
                                        AppText.display(
                                          size: 76,
                                          weight: FontWeight.w600,
                                          height: 1,
                                          spacing: -2.5,
                                          color: on,
                                        ).copyWith(
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                  ),
                                  if (suffix.isNotEmpty) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      suffix,
                                      style: AppText.display(
                                        size: 24,
                                        weight: FontWeight.w600,
                                        color: on.withValues(alpha: 0.8),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      AnimatedOpacity(
                        opacity: settled ? 1 : 0.9,
                        duration: turn,
                        child: _GlassNote(
                          on: on,
                          time: time,
                          title: title,
                          question: question,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The notification on the scene: frosted in the scene's own colour, the
/// app's mark, its name and the time, the nudge and its question.
class _GlassNote extends StatelessWidget {
  const _GlassNote({
    required this.on,
    required this.time,
    required this.title,
    required this.question,
  });

  final Color on;
  final String time;
  final String title;
  final String question;

  @override
  Widget build(BuildContext context) {
    final bool lightInk = on.computeLuminance() > 0.5;
    final Color glass = lightInk ? Colors.black : Colors.white;
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 11, 14, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: glass.withValues(alpha: lightInk ? 0.2 : 0.3),
        border: Border.all(color: on.withValues(alpha: 0.18), width: 0.8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: const BrandMark(size: 36),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.appName,
                        style: AppText.body(
                          size: 13,
                          weight: FontWeight.w600,
                          color: on.withValues(alpha: 0.72),
                        ),
                      ),
                    ),
                    Text(
                      time,
                      style: AppText.body(
                        size: 12.5,
                        color: on.withValues(alpha: 0.62),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(
                    size: 15,
                    weight: FontWeight.w700,
                    height: 1.25,
                    color: on,
                  ),
                ),
                Text(
                  question,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(
                    size: 14,
                    height: 1.3,
                    color: on.withValues(alpha: 0.86),
                  ),
                ),
              ],
            ),
          ),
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
    final Color ink = picked ? inkOn(colour) : context.ink();
    return _Lift(
      onTap: onTap,
      picked: picked,
      child: AnimatedContainer(
        duration: _ms(context, 300),
        curve: _spring,
        padding: const EdgeInsets.fromLTRB(8, 16, 8, 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: picked
              ? colour
              : context.dark
              ? Colors.white.withValues(alpha: 0.07)
              : Colors.white.withValues(alpha: 0.85),
          border: Border.all(
            color: picked ? colour : context.ink(context.dark ? 0.12 : 0.07),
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 28,
              height: 28,
              child: CustomPaint(
                painter: _MarkPainter(mark, picked ? ink : colour),
              ),
            ),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                time,
                maxLines: 1,
                style: AppText.display(
                  size: 21,
                  weight: FontWeight.w600,
                  height: 1,
                  spacing: -0.4,
                  color: ink,
                ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              ),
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

/// The goal: a flame that grows with the days picked, what that many days
/// mean in plain words, the month as a trail of days that lights up to the
/// goal, and what it adds up to. Then the pick, and the promise.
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
    final bool small = MediaQuery.sizeOf(context).height < 700;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(l.personalGoalTitle),
        const SizedBox(height: 10),
        _Subline(l.personalGoalLine(minutes)),
        SizedBox(height: small ? 14 : 22),
        Expanded(
          child: FirstRunIn(
            delay: const Duration(milliseconds: 80),
            child: _GoalStage(goal: goal, cardsADay: _cardsADay(minutes)),
          ),
        ),
        SizedBox(height: small ? 16 : 22),
        FirstRunIn(
          delay: const Duration(milliseconds: 160),
          child: _GoalPicker(goal: goal, onPick: onPick),
        ),
        SizedBox(height: small ? 12 : 16),
        FirstRunIn(
          delay: const Duration(milliseconds: 220),
          child: _WhiteButton(
            key: const ValueKey('personal-commit'),
            label: l.personalGoalCommit(goal),
            leading: const SizedBox(
              width: 18,
              height: 18,
              child: CustomPaint(painter: _MarkPainter(_Mark.flame, _flame)),
            ),
            onTap: onCommit,
          ),
        ),
      ],
    );
  }
}

/// How far along the goals [days] is, 0 at three days and 1 at thirty, in
/// even steps between the four: the flame grows as much from 3 to 7 as
/// from 14 to 30.
double _reach(double days) {
  if (days <= 7) return ((days - 3) / 4 * 0.33).clamp(0, 0.33);
  if (days <= 14) return 0.33 + (days - 7) / 7 * 0.33;
  return (0.66 + (days - 14) / 16 * 0.34).clamp(0, 1);
}

/// The goal's colour: warmer the further it reaches.
Color _goalHeat(int days) => _heat(0.2 + 0.8 * _reach(days.toDouble()));

/// What a number of days means, said plainly.
(String, String) _meaning(BuildContext context, int days) {
  final l = context.l10n;
  return switch (days) {
    3 => (l.personalGoalMeaning3, l.personalGoalMeaning3Line),
    7 => (l.personalGoalMeaning7, l.personalGoalMeaning7Line),
    14 => (l.personalGoalMeaning14, l.personalGoalMeaning14Line),
    _ => (l.personalGoalMeaning30, l.personalGoalMeaning30Line),
  };
}

class _GoalStage extends StatefulWidget {
  const _GoalStage({required this.goal, required this.cardsADay});

  final int goal;
  final int cardsADay;

  @override
  State<_GoalStage> createState() => _GoalStageState();
}

class _GoalStageState extends State<_GoalStage> with TickerProviderStateMixin {
  /// The days lit, run from [_from] to [_to] each time the goal changes.
  late final AnimationController _fill = AnimationController(vsync: this);

  /// The flame's breath, for as long as the page is open.
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  double _from = 0;
  late double _to = widget.goal.toDouble();
  bool _started = false;

  double get _lit =>
      _from + (_to - _from) * Curves.easeOutCubic.transform(_fill.value);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _fill.value = 1;
    } else {
      _fill.duration = const Duration(milliseconds: 900);
      Future<void>.delayed(const Duration(milliseconds: 260), () {
        if (mounted) _fill.forward(from: 0);
      });
      _breath.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant _GoalStage old) {
    super.didUpdateWidget(old);
    if (old.goal == widget.goal) return;
    final bool up = widget.goal > old.goal;
    _from = _lit;
    _to = widget.goal.toDouble();
    final int span = (_to - _from).abs().round();
    _fill.duration = _ms(context, (300 + 24 * span).clamp(300, 900));
    _fill.forward(from: 0).then((_) {
      // The last day lit lands under the finger.
      if (mounted && up) HapticFeedback.lightImpact();
    });
  }

  @override
  void dispose() {
    _fill.dispose();
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = context.dark;
    final BorderRadius r = BorderRadius.circular(30);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: r,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: dark
                ? [
                    Colors.white.withValues(alpha: 0.075),
                    Colors.white.withValues(alpha: 0.03),
                  ]
                : [Colors.white.withValues(alpha: 1), const Color(0xFFFCFBF8)],
          ),
          border: Border.all(color: context.ink(dark ? 0.1 : 0.06)),
          boxShadow: dark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.07),
                    blurRadius: 28,
                    spreadRadius: -8,
                    offset: const Offset(0, 12),
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: r,
          child: LayoutBuilder(
            builder: (context, box) {
              const double pad = 20;
              final double w = box.maxWidth - 2 * pad;
              // On a short phone the flame and words come down a size
              // rather than the whole stage shrinking.
              final bool compact = box.maxHeight < 420;
              final double h = math.max(
                box.maxHeight - 2 * pad,
                compact ? 352 : 400,
              );
              return AnimatedBuilder(
                animation: Listenable.merge([_fill, _breath]),
                builder: (context, _) {
                  final double lit = _lit;
                  final double reach = _reach(math.max(lit, 3));
                  return Stack(
                    children: [
                      // The flame's warmth on the panel, stronger as the
                      // goal grows.
                      Positioned(
                        left: 0,
                        right: 0,
                        top: -box.maxWidth * 0.35,
                        child: Center(
                          child: Container(
                            width: box.maxWidth * 1.1,
                            height: box.maxWidth * 1.1,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  _heat(0.2 + 0.8 * reach).withValues(
                                    alpha: (dark ? 0.22 : 0.16) + 0.18 * reach,
                                  ),
                                  _heat(0.2 + 0.8 * reach).withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(pad),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                            width: w,
                            height: h,
                            child: _stage(context, w, lit, reach, compact),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _stage(
    BuildContext context,
    double w,
    double lit,
    double reach,
    bool compact,
  ) {
    final l = context.l10n;
    final int goal = widget.goal;
    final (String name, String line) = _meaning(context, goal);
    final Duration swap = _ms(context, 320);
    Widget swapIn(Widget child, Animation<double> a) => FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.18),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: a, curve: _spring)),
        child: child,
      ),
    );
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        SizedBox(
          width: compact ? 124 : 146,
          height: compact ? 128 : 151,
          child: _LiveFlame(
            reach: reach,
            breath: _breath.value,
            number: AnimatedSwitcher(
              key: const ValueKey('personal-goal-number'),
              duration: swap,
              transitionBuilder: swapIn,
              child: Text(
                '$goal',
                key: ValueKey(goal),
                style:
                    AppText.display(
                      size: 54,
                      weight: FontWeight.w600,
                      height: 1,
                      spacing: -2,
                      color: Colors.white,
                    ).copyWith(
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
              ),
            ),
          ),
        ),
        Text(
          l.personalGoalUnit.toUpperCase(),
          textAlign: TextAlign.center,
          style: AppText.label(
            size: 12,
            weight: FontWeight.w700,
            spacing: 1.6,
            color: context.ink(0.55),
          ),
        ),
        AnimatedSwitcher(
          duration: swap,
          transitionBuilder: swapIn,
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topCenter,
            children: [...previous, ?current],
          ),
          child: Column(
            key: ValueKey('meaning-$goal'),
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.display(
                  size: compact ? 23 : 27,
                  weight: FontWeight.w600,
                  height: 1.1,
                  spacing: -0.7,
                  color: context.ink(),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 42,
                child: Text(
                  line,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(
                    size: 15,
                    height: 1.35,
                    color: context.ink(0.64),
                  ),
                ),
              ),
            ],
          ),
        ),
        _Trail(width: w, lit: lit, goal: goal),
        _Adds(count: goal * widget.cardsADay, swap: swap, swapIn: swapIn),
      ],
    );
  }
}

/// The streak's flame, drawn: its tip warm yellow, its body hotter the
/// further the goal reaches, a bright core, and the days in it. It grows
/// with the goal and breathes while it waits.
class _LiveFlame extends StatelessWidget {
  const _LiveFlame({
    required this.reach,
    required this.breath,
    required this.number,
  });

  final double reach;
  final double breath;
  final Widget number;

  @override
  Widget build(BuildContext context) {
    final double size = 0.66 + 0.34 * reach;
    final double b = Curves.easeInOut.transform(breath);
    return Transform.scale(
      scale: size,
      alignment: Alignment.bottomCenter,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: Transform(
              alignment: Alignment.bottomCenter,
              transform: Matrix4.diagonal3Values(
                1 - 0.012 * b,
                1 + 0.035 * b,
                1,
              ),
              child: CustomPaint(painter: _FlamePainter(reach)),
            ),
          ),
          Align(alignment: const Alignment(0, 0.62), child: number),
        ],
      ),
    );
  }
}

class _FlamePainter extends CustomPainter {
  const _FlamePainter(this.reach);

  final double reach;

  static Path _shape(double u, Offset o) => Path()
    ..moveTo(o.dx + 12 * u, o.dy + 0.5 * u)
    ..cubicTo(
      o.dx + 13.2 * u,
      o.dy + 5.5 * u,
      o.dx + 20.5 * u,
      o.dy + 8.5 * u,
      o.dx + 20.5 * u,
      o.dy + 15 * u,
    )
    ..cubicTo(
      o.dx + 20.5 * u,
      o.dy + 20 * u,
      o.dx + 16.6 * u,
      o.dy + 23.5 * u,
      o.dx + 12 * u,
      o.dy + 23.5 * u,
    )
    ..cubicTo(
      o.dx + 7.4 * u,
      o.dy + 23.5 * u,
      o.dx + 3.5 * u,
      o.dy + 20 * u,
      o.dx + 3.5 * u,
      o.dy + 15 * u,
    )
    ..cubicTo(
      o.dx + 3.5 * u,
      o.dy + 11 * u,
      o.dx + 5.8 * u,
      o.dy + 8.6 * u,
      o.dx + 7 * u,
      o.dy + 7 * u,
    )
    ..cubicTo(
      o.dx + 7.6 * u,
      o.dy + 9.2 * u,
      o.dx + 8.7 * u,
      o.dy + 10.6 * u,
      o.dx + 9.8 * u,
      o.dy + 11 * u,
    )
    ..cubicTo(
      o.dx + 9.3 * u,
      o.dy + 7.2 * u,
      o.dx + 10.4 * u,
      o.dy + 3.4 * u,
      o.dx + 12 * u,
      o.dy + 0.5 * u,
    )
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final double u = math.min(size.width, size.height) / 24;
    final Offset o = Offset((size.width - 24 * u) / 2, size.height - 24 * u);
    final Rect box = o & Size.square(24 * u);
    final Color body = _heat(0.45 + 0.55 * reach);
    // The glow it throws.
    canvas.drawPath(
      _shape(u, o),
      Paint()
        ..color = body.withValues(alpha: 0.55)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 8 * u / 6),
    );
    canvas.drawPath(
      _shape(u, o),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_ember, Color.lerp(_ember, body, 0.6)!, body],
          stops: const [0, 0.45, 1],
        ).createShader(box),
    );
    // The core: the same flame, smaller and brighter, low in the body.
    final double k = 0.46;
    final Offset co = Offset(
      o.dx + 12 * u * (1 - k),
      o.dy + 24 * u * (1 - k) - 0.6 * u,
    );
    canvas.drawPath(
      _shape(u * k, co),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFFFF1B8).withValues(alpha: 0.6),
            _ember.withValues(alpha: 0.0),
          ],
        ).createShader(co & Size.square(24 * u * k)),
    );
  }

  @override
  bool shouldRepaint(covariant _FlamePainter old) => old.reach != reach;
}

/// The month as thirty days, ten to a row: those up to the goal light up
/// one after another, in the flame's run of colour, the first with the
/// flame and the goal's own day with a star. The days of the other goals
/// wait as faint stars, so that the next one is always in sight.
class _Trail extends StatelessWidget {
  const _Trail({required this.width, required this.lit, required this.goal});

  final double width;
  final double lit;
  final int goal;

  @override
  Widget build(BuildContext context) {
    const int perRow = 10;
    final double gap = width < 300 ? 5 : 7;
    final double cell = math.min(26, (width - (perRow - 1) * gap) / perRow);
    final bool dark = context.dark;
    return Semantics(
      label: '$goal / 30',
      child: SizedBox(
        width: perRow * cell + (perRow - 1) * gap,
        child: Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (int i = 0; i < 30; i++)
              _day(context, i, cell, (lit - i).clamp(0.0, 1.0), dark),
          ],
        ),
      ),
    );
  }

  Widget _day(BuildContext context, int i, double cell, double a, bool dark) {
    final bool milestone = kStreakGoals.contains(i + 1);
    final bool head = i == goal - 1;
    final Color c = _heat(i / 29);
    final BorderRadius r = BorderRadius.circular(cell * 0.3);
    final _Mark? mark = i == 0
        ? _Mark.flame
        : head
        ? _Mark.star
        : null;
    return SizedBox(
      width: cell,
      height: cell,
      child: Stack(
        alignment: Alignment.center,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: r,
              color: context.ink(dark ? 0.07 : 0.05),
              border: Border.all(color: context.ink(dark ? 0.1 : 0.08)),
            ),
            child: SizedBox.square(
              dimension: cell,
              child: milestone && a < 1
                  ? Padding(
                      padding: EdgeInsets.all(cell * 0.3),
                      child: CustomPaint(
                        painter: _MarkPainter(_Mark.star, context.ink(0.28)),
                      ),
                    )
                  : null,
            ),
          ),
          if (a > 0)
            Opacity(
              opacity: a,
              child: Transform.scale(
                scale: 0.55 + 0.45 * Curves.easeOutBack.transform(a),
                child: Container(
                  width: cell,
                  height: cell,
                  padding: EdgeInsets.all(
                    cell * (mark == _Mark.star ? 0.24 : 0.2),
                  ),
                  decoration: BoxDecoration(
                    borderRadius: r,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color.lerp(c, Colors.white, 0.25)!, c],
                    ),
                    boxShadow: head || i == 0
                        ? [
                            BoxShadow(
                              color: c.withValues(alpha: 0.6 * a),
                              blurRadius: 12,
                            ),
                          ]
                        : null,
                  ),
                  child: mark == null
                      ? null
                      : CustomPaint(painter: _MarkPainter(mark, Colors.white)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// What the goal adds up to: a little fan of cards, and the count.
class _Adds extends StatelessWidget {
  const _Adds({required this.count, required this.swap, required this.swapIn});

  final int count;
  final Duration swap;
  final AnimatedSwitcherTransitionBuilder swapIn;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 7, 14, 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        color: context.ink(context.dark ? 0.07 : 0.05),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 30,
            height: 22,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                for (int i = 2; i >= 0; i--)
                  Transform.translate(
                    offset: Offset(i * 5.0 - 5, 0),
                    child: Transform.rotate(
                      angle: (i - 1) * 0.2,
                      child: _MiniCard(
                        subject: _deckSubjects[i],
                        width: 15,
                        height: 20,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: AnimatedSwitcher(
              duration: swap,
              transitionBuilder: swapIn,
              child: Text(
                context.l10n.personalGoalCards(count),
                key: ValueKey(count),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(
                  size: 14,
                  weight: FontWeight.w600,
                  color: context.ink(0.82),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The four goals on one track, the pick a flame-coloured pill that springs
/// from one to the next; "Popular" rides on the seven.
class _GoalPicker extends StatelessWidget {
  const _GoalPicker({required this.goal, required this.onPick});

  final int goal;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final bool dark = context.dark;
    final int at = kStreakGoals.indexOf(goal).clamp(0, kStreakGoals.length);
    final double h = math.max(
      62,
      MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4).scale(26) +
          30,
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.4,
      child: LayoutBuilder(
        builder: (context, box) {
          final double seg = box.maxWidth / kStreakGoals.length;
          final Color heat = _goalHeat(goal);
          return SizedBox(
            height: h + 10,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: h,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      color: dark
                          ? Colors.white.withValues(alpha: 0.07)
                          : Colors.white,
                      border: Border.all(color: context.ink(dark ? 0.1 : 0.06)),
                      boxShadow: dark
                          ? null
                          : [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 18,
                                spreadRadius: -6,
                                offset: const Offset(0, 6),
                              ),
                            ],
                    ),
                  ),
                ),
                AnimatedPositioned(
                  duration: _ms(context, 460),
                  curve: _bouncy,
                  left: at * seg + 5,
                  width: seg - 10,
                  bottom: 5,
                  height: h - 10,
                  child: AnimatedContainer(
                    duration: _ms(context, 360),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(17),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color.lerp(heat, _ember, 0.55)!, heat],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: heat.withValues(alpha: 0.45),
                          blurRadius: 18,
                          spreadRadius: -4,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: h,
                  child: Row(
                    children: [
                      for (final int g in kStreakGoals)
                        Expanded(
                          child: Semantics(
                            button: true,
                            selected: g == goal,
                            child: GestureDetector(
                              key: ValueKey('personal-goal-$g'),
                              behavior: HitTestBehavior.opaque,
                              onTap: () => onPick(g),
                              child: Center(
                                child: AnimatedDefaultTextStyle(
                                  duration: _ms(context, 240),
                                  style: AppText.display(
                                    size: g == goal ? 27 : 24,
                                    weight: FontWeight.w600,
                                    height: 1,
                                    spacing: -0.6,
                                    color: g == goal
                                        ? Colors.white
                                        : context.ink(0.86),
                                  ),
                                  child: Text('$g'),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Positioned(
                  left: seg * kStreakGoals.indexOf(kDefaultStreakGoal) - 12,
                  width: seg + 24,
                  top: 0,
                  child: IgnorePointer(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: dark
                                ? Colors.white
                                : const Color(0xFF131316),
                          ),
                          child: Text(
                            context.l10n.personalGoalPopular.toUpperCase(),
                            maxLines: 1,
                            softWrap: false,
                            style: AppText.label(
                              size: 12,
                              weight: FontWeight.w800,
                              spacing: 0.8,
                              color: dark ? Colors.black : Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The welcome's white button: the same height, corner and words.
class _WhiteButton extends StatefulWidget {
  const _WhiteButton({
    super.key,
    required this.label,
    required this.onTap,
    this.leading,
  });

  final String label;
  final Widget? leading;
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
              constraints: const BoxConstraints(minHeight: 58),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.p.inverse,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.leading != null) ...[
                    widget.leading!,
                    const SizedBox(width: 9),
                  ],
                  Flexible(
                    child: Text(
                      widget.label,
                      textAlign: TextAlign.center,
                      style: AppText.body(
                        size: 17,
                        weight: FontWeight.w600,
                        spacing: -0.2,
                        color: context.p.onInverse,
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
  }
}

/// The marks for the times of day and the streak, drawn on a 24-unit grid
/// the way the subjects' are: round caps, one weight.
enum _Mark { sunrise, coffee, moon, flame, star }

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
      case _Mark.star:
        canvas.drawPath(_star(const Offset(12, 12), 10), fill);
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

/// The welcome's own lights and motes behind every question of the first
/// run, so none of them is another app's page: three lights that lean to
/// what the page is about, settling into the ground where the choices are.
class FirstRunLights extends StatelessWidget {
  const FirstRunLights({super.key, required this.colors});

  /// Three, as [AmbientBlooms] takes them.
  final List<Color> colors;

  /// Whether the subjects and the skills have them too, as the questions.
  static const RemoteFlag kEverywhere = RemoteFlag(
    'firstRun.lights',
    fallback: false,
  );

  /// The lights of what is picked, in the order it was, and the welcome's
  /// own where there is less than three.
  static List<Color> of(List<Color> picked) => [
    for (final (int i, Color own) in const [
      Color(0xFF2B4BFF),
      Color(0xFFFFC93C),
      Color(0xFFFF2E9C),
    ].indexed)
      i < picked.length ? picked[i] : own,
  ];

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color ground = dark ? Colors.black : Palette.light.surface;
    return Stack(
      fit: StackFit.expand,
      children: [
        Opacity(
          opacity: dark ? 1 : 0.55,
          child: AmbientBlooms(colors: colors),
        ),
        if (dark) const Bokeh(),
        // The light settles under the words, as on the welcome: it stays at
        // the top, where the page is about it, and gives way to the ground
        // where the choices are.
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  ground.withValues(alpha: 0.1),
                  ground.withValues(alpha: 0.55),
                  ground.withValues(alpha: 0.9),
                ],
                stops: const [0, 0.5, 1],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Comes up into place after [delay], once; at once for less motion.
class FirstRunIn extends StatefulWidget {
  const FirstRunIn({super.key, required this.delay, required this.child});

  final Duration delay;
  final Widget child;

  @override
  State<FirstRunIn> createState() => _FirstRunInState();
}

class _FirstRunInState extends State<FirstRunIn> with SingleTickerProviderStateMixin {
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
