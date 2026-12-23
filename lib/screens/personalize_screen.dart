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
import '../widgets/ui.dart' show SkipCorner, clockTime;

/// 1: a grey line stands under the titles of the first run's last two pages
/// (the subjects, the skills); 0: none, and
/// the choices have its room.
const RemoteNumber kFirstRunLines = RemoteNumber(
  'firstRun.lines',
  fallback: 0,
  min: 0,
  max: 1,
);

/// A panel of the first run on black: solid, with no edge drawn round it.
const Color _panel = Color(0xFF141416);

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
            if (FirstRunLights.kQuestions.value == 1)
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
        final List<(LearnWhy, String, String)> whys = [
          (LearnWhy.work, l.personalWhyWork, l.personalWhyWorkLine),
          (
            LearnWhy.curiosity,
            l.personalWhyCuriosity,
            l.personalWhyCuriosityLine,
          ),
          (
            LearnWhy.impress,
            l.personalWhyImpress,
            l.personalWhyImpressLine,
          ),
        ];
        return _Question(
          title: l.personalWhyTitle,
          line: l.personalWhyLine,
          optionMin: 112,
          optionMax: 176,
          options: [
            for (final (int i, (LearnWhy w, String t, String s)) in whys.indexed)
              _WhyCard(
                key: ValueKey('personal-why-${w.name}'),
                why: w,
                title: t,
                line: s,
                order: i,
                picked: _why == w,
                dimmed: _why != null && _why != w,
                onTap: () => _picked(() => _why = w),
              ),
          ],
        );
      case 'time':
        final int shownMinutes = _minutes ?? 5;
        const List<(int, String)> lengths = [
          (2, 'technology'),
          (5, 'cinema'),
          (10, 'food'),
        ];
        final Widget dial = _TimeDial(
          minutes: shownMinutes,
          colour:
              kTopics[lengths.firstWhere((e) => e.$1 == shownMinutes).$2]!.color,
          title: l.personalMinutes(shownMinutes),
          line: switch (shownMinutes) {
            2 => l.personalTime2Line,
            5 => l.personalTime5Line,
            _ => l.personalTime10Line,
          },
        );
        final Widget picks = IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (int i, (int m, String subject))
                  in lengths.indexed) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: _TimeChoice(
                    key: ValueKey('personal-minutes-$m'),
                    colour: kTopics[subject]!.color,
                    title: l.personalMinutes(m),
                    picked: _minutes == m,
                    onTap: () => _picked(() => _minutes = m, hold: 900),
                  ),
                ),
              ],
            ],
          ),
        );
        return _Question(
          title: l.personalTimeTitle,
          line: l.personalTimeLine,
          staggered: false,
          bodyMin: 330,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: FirstRunIn(
                  delay: const Duration(milliseconds: 80),
                  child: dial,
                ),
              ),
              const SizedBox(height: 14),
              FirstRunIn(delay: const Duration(milliseconds: 170), child: picks),
            ],
          ),
          options: [
            FirstRunIn(
              delay: const Duration(milliseconds: 80),
              child: SizedBox(height: 300, child: dial),
            ),
            FirstRunIn(delay: const Duration(milliseconds: 170), child: picks),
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

/// Give under the finger, and the picked card's lift: the card rises
/// a little and comes forward; the others recede.
class _Lift extends StatefulWidget {
  const _Lift({
    required this.onTap,
    required this.child,
    required this.picked,
    this.dimmed = false,
  });

  final VoidCallback onTap;
  final Widget child;
  final bool picked;
  final bool dimmed;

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
    );
  }
}

/// A choice of the first run as a panel of colour: straight, whole, lit
/// softly from its top corner, with nothing round it.
class _ColourCard extends StatelessWidget {
  const _ColourCard({
    required this.colours,
    required this.picked,
    required this.dimmed,
    required this.onTap,
    required this.child,
  });

  final List<Color> colours;
  final bool picked;
  final bool dimmed;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => _Lift(
    onTap: onTap,
    picked: picked,
    dimmed: dimmed,
    child: AnimatedContainer(
      duration: _ms(context, 360),
      curve: _spring,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colours,
          stops: const [0, 0.45, 1],
        ),
        boxShadow: [
          BoxShadow(
            color: colours[1].withValues(alpha: picked ? 0.45 : 0),
            blurRadius: 44,
            spreadRadius: -8,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: child,
    ),
  );
}

/// A reason to learn: the reason large in the display face, a line under it,
/// and its drawing at the card's end, large enough to run off its edge.
class _WhyCard extends StatefulWidget {
  const _WhyCard({
    super.key,
    required this.why,
    required this.title,
    required this.line,
    required this.order,
    required this.picked,
    required this.dimmed,
    required this.onTap,
  });

  final LearnWhy why;
  final String title;
  final String line;

  /// Its place on the page: its drawing draws itself a beat after the one
  /// above.
  final int order;
  final bool picked;
  final bool dimmed;
  final VoidCallback onTap;

  @override
  State<_WhyCard> createState() => _WhyCardState();
}

class _WhyCardState extends State<_WhyCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drawn = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 1100 + 140 * widget.order),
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
    final List<Color> ground = _WhyPainter.grounds[widget.why]!;
    const Color ink = Colors.white;
    final double wait = 0.2 + 0.12 * widget.order;
    return _ColourCard(
      colours: ground,
      picked: widget.picked,
      dimmed: widget.dimmed,
      onTap: widget.onTap,
      child: CustomPaint(
        painter: _WhyPainter(
          widget.why,
          CurvedAnimation(
            parent: _drawn,
            curve: Interval(wait, 1, curve: Curves.easeOutCubic),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 20, 22),
          child: Row(
            children: [
              Expanded(
                flex: 58,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.title,
                      maxLines: 2,
                      style: AppText.display(
                        size: 32,
                        weight: FontWeight.w600,
                        height: 1.02,
                        spacing: -1.1,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.line,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(
                        size: 15,
                        height: 1.35,
                        color: ink.withValues(alpha: 0.76),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 42,
                child: Align(
                  alignment: Alignment.topRight,
                  child: _Tick(
                    shown: widget.picked,
                    ink: ink,
                    ground: ground[1],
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

/// The tick a picked card takes.
class _Tick extends StatelessWidget {
  const _Tick({required this.shown, required this.ink, required this.ground});

  final bool shown;
  final Color ink;
  final Color ground;

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: shown ? 1 : 0,
    duration: _ms(context, 320),
    curve: _bouncy,
    child: Container(
      width: 34,
      height: 34,
      padding: const EdgeInsets.all(9.5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ink,
        boxShadow: const [
          BoxShadow(color: Color(0x40000000), blurRadius: 16),
        ],
      ),
      child: CustomPaint(painter: _CheckPainter(ground)),
    ),
  );
}

/// The three reasons as three small scenes at the card's end, in the hand of
/// the hours' skies (_SkyPainter): flat shapes, clean edges, a light in each.
/// Work, a city at first light with one tower over the others; curiosity, a
/// keyhole with a whole sky behind it; to impress, two glasses meeting.
class _WhyPainter extends CustomPainter {
  _WhyPainter(this.why, this.shown) : super(repaint: shown);

  final LearnWhy why;
  final Animation<double> shown;

  static const Map<LearnWhy, List<Color>> grounds = {
    LearnWhy.work: [Color(0xFF0B2FB8), Color(0xFF1F63F5), Color(0xFF4A9BFF)],
    LearnWhy.curiosity: [
      Color(0xFF3A17B0),
      Color(0xFF5B2BE0),
      Color(0xFF7D4BFF),
    ],
    LearnWhy.impress: [Color(0xFFB0104F), Color(0xFFE8246B), Color(0xFFFF5B7F)],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final double h = size.height, w = size.width, t = shown.value;
    double part(int i, int n) => Curves.easeOutCubic.transform(
      ((t * (1 + 0.12 * n)) - 0.12 * i).clamp(0.0, 1.0),
    );
    Paint fill(int c) => Paint()..color = Color(c);
    switch (why) {
      case LearnWhy.work:
        // The sun behind the towers, in two clean discs.
        final Offset sun = Offset(w * 0.75, h * (0.72 - 0.3 * part(0, 3)));
        canvas.drawCircle(sun, h * 0.46, fill(0xFF5FA8FF));
        canvas.drawCircle(sun, h * 0.33, fill(0xFF8CC4FF));
        canvas.drawCircle(sun, h * 0.2, fill(0xFFFFE27A));
        void tower(double x, double wide, double tall, int c, int i,
            {bool lit = false}) {
          final double top = h * tall * part(i, 4);
          final Rect r = Rect.fromLTWH(w * x, h - top, w * wide, top + 1);
          canvas.drawRRect(
            RRect.fromRectAndCorners(
              r,
              topLeft: const Radius.circular(3),
              topRight: const Radius.circular(3),
            ),
            fill(c),
          );
          if (!lit) return;
          final double cell = r.width / 7;
          for (double y = r.top + cell * 1.4; y < h - cell; y += cell * 2) {
            for (int k = 0; k < 3; k++) {
              canvas.drawRect(
                Rect.fromLTWH(r.left + cell * (1 + 2 * k), y, cell, cell * 1.1),
                fill((k + (y / cell).round()) % 4 == 0 ? 0xFF2350C8 : 0xFFFFD84A),
              );
            }
          }
        }

        tower(0.52, 0.1, 0.24, 0xFF1D4FD8, 1);
        tower(0.6, 0.085, 0.38, 0xFF1D4FD8, 1);
        tower(0.87, 0.14, 0.44, 0xFF1D4FD8, 1);
        tower(0.565, 0.075, 0.18, 0xFF0F2F9E, 2);
        tower(0.665, 0.085, 0.31, 0xFF0F2F9E, 2);
        tower(0.83, 0.09, 0.28, 0xFF0F2F9E, 2);
        tower(0.925, 0.09, 0.2, 0xFF0F2F9E, 2);
        // The one over the others.
        tower(0.742, 0.098, 0.78, 0xFF071C66, 3, lit: true);
        final double tip = h - h * 0.78 * part(3, 4);
        canvas.drawRect(
          Rect.fromLTWH(w * 0.791 - 1, tip - h * 0.1, 2, h * 0.1),
          fill(0xFF071C66),
        );
        canvas.drawCircle(Offset(w * 0.791, tip - h * 0.1), 3, fill(0xFFFFD84A));
      case LearnWhy.curiosity:
        final Offset c = Offset(w * 0.8, h * 0.5);
        final double u = h * 0.0098 * (0.6 + 0.4 * part(0, 2));
        Path hole(double k) {
          Offset at(double x, double y) => c + Offset(x, y) * (u * k);
          return Path.combine(
            PathOperation.union,
            Path()..addOval(
              Rect.fromCircle(center: at(0, -12), radius: 21 * u * k),
            ),
            Path()
              ..moveTo(at(-9, -2).dx, at(-9, -2).dy)
              ..lineTo(at(9, -2).dx, at(9, -2).dy)
              ..lineTo(at(17.5, 34).dx, at(17.5, 34).dy)
              ..lineTo(at(-17.5, 34).dx, at(-17.5, 34).dy)
              ..close(),
          );
        }

        // The door's plate, then the sky through it.
        final Rect plate = Rect.fromCenter(
          center: c,
          width: 76 * u,
          height: 116 * u,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(plate, Radius.circular(38 * u)),
          fill(0xFFFFC93C),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            plate.deflate(5 * u),
            Radius.circular(33 * u),
          ),
          fill(0xFFF2A81D),
        );
        canvas.save();
        canvas.clipPath(hole(1.12));
        canvas.drawRect(plate, fill(0xFF0B0633));
        final math.Random rnd = math.Random(5);
        for (int i = 0; i < 26; i++) {
          canvas.drawCircle(
            c + Offset(rnd.nextDouble() * 50 - 25, rnd.nextDouble() * 82 - 42) * u,
            (0.5 + rnd.nextDouble()) * 0.8,
            fill(0xFFFFFFFF),
          );
        }
        // A ringed world, seen through it.
        final Offset world = c + Offset(0, -12) * u;
        void ring(bool front) {
          canvas.save();
          canvas.translate(world.dx, world.dy);
          canvas.rotate(-0.38);
          canvas.drawArc(
            Rect.fromCenter(center: Offset.zero, width: 38 * u, height: 11 * u),
            front ? 0 : math.pi,
            math.pi,
            false,
            Paint()
              ..color = const Color(0xFFFFD98A)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.6 * u,
          );
          canvas.restore();
        }

        ring(false);
        canvas.drawCircle(world, 10.5 * u, fill(0xFFFF5D8F));
        canvas.drawArc(
          Rect.fromCircle(center: world, radius: 10.5 * u),
          -0.6,
          2.6,
          false,
          Paint()
            ..color = const Color(0xFFD63A73)
            ..style = PaintingStyle.fill,
        );
        ring(true);
        canvas.drawPath(
          Path()
            ..addOval(Rect.fromCenter(
              center: c + Offset(0, 46) * u,
              width: 70 * u,
              height: 36 * u,
            )),
          fill(0xFF2FD6A3),
        );
        canvas.restore();
      default:
        // Two glasses leaning in, and the spark where they meet.
        final Offset meet = Offset(w * 0.775, h * 0.36);
        final double near = part(0, 2);
        void glass(double side) {
          canvas.save();
          canvas.translate(meet.dx + side * (h * 0.035 + (1 - near) * 40), meet.dy);
          canvas.rotate(side * 0.2);
          canvas.scale(side * h / 176, h / 176);
          // The bowl, its wine, its stem and its foot, from the rim down.
          final Path bowl = Path()
            ..moveTo(0, -24)
            ..lineTo(48, -24)
            ..cubicTo(52, 14, 46, 38, 24, 40)
            ..cubicTo(2, 38, -4, 14, 0, -24)
            ..close();
          canvas.drawPath(bowl, fill(0xFFFFD9E3));
          canvas.save();
          canvas.clipPath(bowl);
          canvas.rotate(-0.2);
          canvas.drawRect(
            const Rect.fromLTWH(-30, 6, 110, 60),
            fill(side < 0 ? 0xFFFFC93C : 0xFF7A0B3A),
          );
          canvas.restore();
          canvas.drawRect(const Rect.fromLTWH(22, 38, 4, 40), fill(0xFFFFD9E3));
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(6, 76, 36, 5),
              const Radius.circular(3),
            ),
            fill(0xFFFFD9E3),
          );
          canvas.restore();
        }

        glass(-1);
        glass(1);
        final double spark = part(2, 2);
        for (int i = 0; i < 5; i++) {
          final double a = -math.pi / 2 + (i - 2) * 0.5;
          final Offset d = Offset(math.cos(a), math.sin(a));
          final Offset from = meet + Offset(0, -h * 0.15);
          canvas.drawLine(
            from + d * (h * 0.05),
            from + d * (h * (0.05 + (i.isEven ? 0.08 : 0.12) * spark)),
            Paint()
              ..color = const Color(0xFFFFE27A)
              ..strokeWidth = 3.4
              ..strokeCap = StrokeCap.round,
          );
        }
    }
  }

  @override
  bool shouldRepaint(covariant _WhyPainter old) => old.why != why;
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

/// Minutes a day on the face of an hour: sixty fine marks, the few that day
/// takes lit in one stroke, and the number large in the middle. How little
/// it asks is seen before it is read.
class _TimeDial extends StatelessWidget {
  const _TimeDial({
    required this.minutes,
    required this.colour,
    required this.title,
    required this.line,
  });

  final int minutes;
  final Color colour;
  final String title;
  final String line;

  @override
  Widget build(BuildContext context) {
    // The number apart from its unit, wherever the language puts it.
    final RegExpMatch? m = RegExp(r'^(\d+)\s*(.*)$').firstMatch(title);
    final Duration turn = _ms(context, 380);
    Widget swap(Widget child, Animation<double> a) => FadeTransition(
      opacity: a,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.86, end: 1).animate(a),
        child: child,
      ),
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: LayoutBuilder(
        builder: (context, box) {
          final double d = math.min(
            box.maxWidth,
            math.min(box.maxHeight - 8, 360.0),
          );
          return Center(
            child: SizedBox.square(
              dimension: d,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: minutes.toDouble()),
                duration: _ms(context, 900),
                curve: Curves.easeOutCubic,
                builder: (context, at, child) =>
                    TweenAnimationBuilder<Color?>(
                      tween: ColorTween(end: colour),
                      duration: turn,
                      builder: (context, c, child) => CustomPaint(
                        painter: _DialPainter(at, c ?? colour, context.ink()),
                        child: child,
                      ),
                      child: child,
                    ),
                child: Padding(
                  padding: EdgeInsets.all(d * 0.17),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 5,
                        child: FittedBox(
                          child: AnimatedSwitcher(
                            duration: turn,
                            transitionBuilder: swap,
                            child: Row(
                              key: ValueKey(title),
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  m?.group(1) ?? title,
                                  style: AppText.display(
                                    size: m == null ? 44 : 132,
                                    weight: FontWeight.w600,
                                    height: 1,
                                    spacing: -6,
                                    color: context.ink(),
                                  ),
                                ),
                                if (m != null) ...[
                                  const SizedBox(width: 10),
                                  Text(
                                    m.group(2)!,
                                    style: AppText.display(
                                      size: 24,
                                      weight: FontWeight.w600,
                                      height: 1,
                                      spacing: -0.2,
                                      color: context.ink(0.55),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 46,
                        child: AnimatedSwitcher(
                          duration: turn,
                          child: Text(
                            line,
                            key: ValueKey(line),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(
                              size: 16,
                              height: 1.35,
                              color: context.ink(0.66),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The hour's face: sixty marks, the longer ones the fives, and the slice
/// [minutes] takes lit in [colour] in one round stroke, its light on the
/// ground inside it.
class _DialPainter extends CustomPainter {
  const _DialPainter(this.minutes, this.colour, this.ink);

  final double minutes;
  final Color colour;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2 - 10;
    final double sweep = minutes / 60 * 2 * math.pi;
    const double from = -math.pi / 2;
    final Rect ring = Rect.fromCircle(center: c, radius: r);
    // The light the slice throws in, fading before the number.
    canvas.drawArc(
      ring,
      from,
      sweep,
      true,
      Paint()
        ..shader = RadialGradient(
          colors: [
            colour.withValues(alpha: 0),
            colour.withValues(alpha: 0),
            colour.withValues(alpha: 0.42),
          ],
          stops: const [0, 0.5, 1],
        ).createShader(ring),
    );
    for (int i = 0; i < 60; i++) {
      final double a = i / 60 * 2 * math.pi;
      if (a > 0.02 && a < sweep - 0.02) continue;
      final bool five = i % 5 == 0;
      final Offset d = Offset(math.sin(a), -math.cos(a));
      canvas.drawLine(
        c + d * (r - (five ? 15 : 9)),
        c + d * r,
        Paint()
          ..color = ink.withValues(alpha: five ? 0.5 : 0.2)
          ..strokeWidth = five ? 2.4 : 1.8
          ..strokeCap = StrokeCap.round,
      );
    }
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      ring,
      from,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16
        ..strokeCap = StrokeCap.round
        ..color = colour.withValues(alpha: 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    canvas.drawArc(ring, from, sweep, false, stroke..color = colour);
  }

  @override
  bool shouldRepaint(covariant _DialPainter old) =>
      old.minutes != minutes || old.colour != colour || old.ink != ink;
}

/// A length of time to pick, under the dial: the number and its unit; picked,
/// it takes its colour whole.
class _TimeChoice extends StatelessWidget {
  const _TimeChoice({
    super.key,
    required this.colour,
    required this.title,
    required this.picked,
    required this.onTap,
  });

  final Color colour;
  final String title;
  final bool picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color ink = picked ? inkOn(colour) : context.ink();
    final RegExpMatch? m = RegExp(r'^(\d+)\s*(.*)$').firstMatch(title);
    return _Lift(
      onTap: onTap,
      picked: picked,
      child: AnimatedContainer(
        duration: _ms(context, 300),
        curve: _spring,
        padding: const EdgeInsets.fromLTRB(8, 18, 8, 17),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: picked
              ? colour
              : context.dark
              ? _panel
              : Colors.white.withValues(alpha: 0.85),
        ),
        child: Semantics(
          label: title,
          child: ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text.rich(
                TextSpan(
                  text: m?.group(1) ?? title,
                  children: [
                    if (m != null)
                      TextSpan(
                        text: ' ${m.group(2)}',
                        style: AppText.body(
                          size: 15,
                          weight: FontWeight.w600,
                          color: ink.withValues(alpha: picked ? 0.85 : 0.62),
                        ),
                      ),
                  ],
                ),
                maxLines: 1,
                style: AppText.display(
                  size: m == null ? 22 : 34,
                  weight: FontWeight.w600,
                  height: 1,
                  spacing: -1,
                  color: ink,
                ),
              ),
            ),
          ),
        ),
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

  /// Where on the day's arc the hour stands.
  double get _sky => switch (moment) {
    ReminderMoment.morning => 0,
    ReminderMoment.lunch => 1,
    _ => 2,
  };

  @override
  Widget build(BuildContext context) {
    // The sky is deep at every hour: white on it always.
    const Color on = Colors.white;
    final Duration turn = _ms(context, 420);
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
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: _skies[moment] ?? _skies[ReminderMoment.evening]!,
                stops: const [0, 0.55, 1],
              ),
            ),
            child: Stack(
              children: [
                // The sun or the moon at that hour, over the hills; it
                // travels as another hour is picked.
                Positioned.fill(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: _sky),
                    duration: _ms(context, 700),
                    curve: Curves.easeInOutCubic,
                    builder: (context, at, _) => CustomPaint(
                      painter: _SkyPainter(at),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Spacer(flex: 5),
                      Expanded(
                        flex: 6,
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
                                          size: 92,
                                          weight: FontWeight.w600,
                                          height: 1,
                                          spacing: -3.4,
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

/// The sky at each hour, from its top to the horizon.
const Map<ReminderMoment, List<Color>> _skies = {
  ReminderMoment.morning: [
    Color(0xFF6A2BD9),
    Color(0xFFF0386B),
    Color(0xFFFF8A2B),
  ],
  ReminderMoment.lunch: [
    Color(0xFF0B5CFF),
    Color(0xFF1E90FF),
    Color(0xFF3FB4FF),
  ],
  ReminderMoment.evening: [
    Color(0xFF07062A),
    Color(0xFF2A1A86),
    Color(0xFF6A35F0),
  ],
};

/// What stands in the sky, [at] 0 in the morning, 1 at noon, 2 at night, all
/// in flat shapes with clean edges: the sun coming up behind the hills in
/// rings of light, then high among clouds, then a moon and its stars.
class _SkyPainter extends CustomPainter {
  const _SkyPainter(this.at);

  final double at;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width, h = size.height;
    final double night = (at - 1).clamp(0.0, 1.0);
    final double noon = 1 - (at - 1).abs().clamp(0.0, 1.0);
    final double dawn = 1 - at.clamp(0.0, 1.0);
    Color three(int a, int b, int c) => Color.lerp(
      Color.lerp(Color(a), Color(b), at.clamp(0.0, 1.0)),
      Color(c),
      night,
    )!;
    // The stars, coming out with the night: always the same ones, a few of
    // them four-pointed.
    if (night > 0) {
      final math.Random rnd = math.Random(7);
      for (int i = 0; i < 46; i++) {
        final Offset p = Offset(
          rnd.nextDouble() * w,
          math.pow(rnd.nextDouble(), 1.3) * h * 0.6,
        );
        final Paint light = Paint()
          ..color = Colors.white.withValues(
            alpha: night * (0.45 + rnd.nextDouble() * 0.55),
          );
        final double s = 0.6 + rnd.nextDouble() * 0.9;
        if (i % 11 == 0) {
          _star(canvas, p, s * 4.2, light);
        } else {
          canvas.drawCircle(p, s, light);
        }
      }
    }
    // The sun of the morning sits on the hills; at noon it is high, and at
    // night the moon stands where it went.
    final Offset c = Offset(
      w * (0.5 + 0.0 * dawn + 0.27 * night),
      h * (0.42 * dawn + 0.19 * noon + 0.22 * night),
    );
    final double r = w * (0.15 * dawn + 0.105 * noon + 0.1 * night);
    // Rings of light, each a clean step.
    final Color halo = three(0xFFFFC24A, 0xFFFFFFFF, 0xFF9B7BFF);
    for (final (double k, double a) in const [
      (2.5, 0.12),
      (1.95, 0.16),
      (1.45, 0.24),
    ]) {
      canvas.drawCircle(
        c,
        r * k,
        Paint()..color = halo.withValues(alpha: a * (1 - 0.35 * night)),
      );
    }
    final Path disc = Path()..addOval(Rect.fromCircle(center: c, radius: r));
    canvas.drawPath(
      night == 0
          ? disc
          : Path.combine(
              PathOperation.difference,
              disc,
              Path()..addOval(
                Rect.fromCircle(
                  center: c + Offset(r * (2.2 - 1.7 * night), -r * 0.36),
                  radius: r * 0.94,
                ),
              ),
            ),
      Paint()..color = three(0xFFFFE07A, 0xFFFFE35C, 0xFFF7F1FF),
    );
    // Clouds, white and whole, at noon.
    if (noon > 0) {
      final double drift = (1 - noon) * w * 0.3;
      _cloud(canvas, Offset(w * 0.2 - drift, h * 0.2), w * 0.26, noon);
      _cloud(canvas, Offset(w * 0.82 + drift, h * 0.12), w * 0.2, noon);
      _cloud(canvas, Offset(w * 0.86 + drift, h * 0.36), w * 0.24, noon);
    }
    // Three rows of hills, solid, the nearer the darker.
    Path hill(double y, double lift, double phase) {
      final Path p = Path()..moveTo(0, h);
      for (double x = 0; x <= 1.001; x += 0.02) {
        p.lineTo(
          x * w,
          y -
              lift * math.sin(x * 4.2 + phase) -
              lift * 0.4 * math.sin(x * 9.1 + phase * 2),
        );
      }
      return p
        ..lineTo(w, h)
        ..close();
    }

    canvas.drawPath(
      hill(h * 0.64, h * 0.045, 0.6),
      Paint()..color = three(0xFFC42A6E, 0xFF35C98B, 0xFF4A25C4),
    );
    canvas.drawPath(
      hill(h * 0.72, h * 0.04, 2.6),
      Paint()..color = three(0xFF8E1F6B, 0xFF17A673, 0xFF321796),
    );
    canvas.drawPath(
      hill(h * 0.8, h * 0.035, 4.4),
      Paint()..color = three(0xFF5A1658, 0xFF0B7F5C, 0xFF1E0D66),
    );
  }

  static void _star(Canvas canvas, Offset p, double r, Paint paint) {
    final Path s = Path()..moveTo(p.dx, p.dy - r);
    for (int i = 1; i < 8; i++) {
      final double a = i * math.pi / 4, k = i.isEven ? r : r * 0.26;
      s.lineTo(p.dx + math.sin(a) * k, p.dy - math.cos(a) * k);
    }
    canvas.drawPath(s..close(), paint);
  }

  static void _cloud(Canvas canvas, Offset c, double w, double a) {
    final Paint white = Paint()..color = Colors.white.withValues(alpha: a);
    final double h = w * 0.26;
    Path p = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: c, width: w, height: h),
          Radius.circular(h / 2),
        ),
      );
    for (final (double x, double y, double r) in const [
      (-0.14, -0.1, 0.16),
      (0.1, -0.15, 0.2),
    ]) {
      p = Path.combine(
        PathOperation.union,
        p,
        Path()..addOval(
          Rect.fromCircle(center: c + Offset(x, y) * w, radius: r * w),
        ),
      );
    }
    canvas.drawPath(p, white);
  }

  @override
  bool shouldRepaint(covariant _SkyPainter old) => old.at != at;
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
      padding: const EdgeInsets.fromLTRB(12, 12, 14, 13),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: glass.withValues(alpha: 0.34),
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
              ? _panel
              : Colors.white.withValues(alpha: 0.85),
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
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.3,
    child: LayoutBuilder(
      builder: (context, box) {
        // The words keep their room; the ring takes the rest.
        const double words = 92;
        final double d = math.min(
          box.maxWidth,
          math.max(150.0, box.maxHeight - words),
        );
        return AnimatedBuilder(
          animation: Listenable.merge([_fill, _breath]),
          builder: (context, _) => FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: box.maxWidth,
              height: math.max(box.maxHeight, 150 + words),
              child: _stage(context, d, _lit, _reach(math.max(_lit, 3))),
            ),
          ),
        );
      },
    ),
  );

  Widget _stage(BuildContext context, double d, double lit, double reach) {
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
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Semantics(
          label: '$goal / 30',
          child: SizedBox.square(
            dimension: d,
            child: CustomPaint(
              painter: _DaysRing(lit: lit, reach: reach, ink: context.ink()),
              child: Center(
                child: SizedBox.square(
                  dimension: d * 0.56,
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
                        style: AppText.display(
                          size: d * 0.17,
                          weight: FontWeight.w600,
                          height: 1,
                          spacing: -2,
                          color: const Color(0xFF1B0B02),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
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
                  size: 27,
                  weight: FontWeight.w600,
                  height: 1.1,
                  spacing: -0.7,
                  color: context.ink(),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                line,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(
                  size: 15,
                  height: 1.35,
                  color: context.ink(0.64),
                ),
              ),
            ],
          ),
        ),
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
    final double size = 0.8 + 0.2 * reach;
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
          Align(alignment: const Alignment(0, 0.56), child: number),
        ],
      ),
    );
  }
}

class _FlamePainter extends CustomPainter {
  const _FlamePainter(this.reach);

  final double reach;

  static Path shape(double u, Offset o) => Path()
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
    // Three flat flames one in the other, each with a clean edge: hotter
    // outside the further the goal reaches, always gold at the heart.
    final Color outer = Color.lerp(
      const Color(0xFFFF7A1A),
      const Color(0xFFFF2E4C),
      reach,
    )!;
    canvas.drawPath(
      shape(u, o),
      Paint()
        ..color = outer.withValues(alpha: 0.5)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2 * u),
    );
    canvas.drawPath(shape(u, o), Paint()..color = outer);
    canvas.drawPath(
      shape(u * 0.8, o + Offset(2.4 * u, 4.7 * u)),
      Paint()
        ..color = Color.lerp(
          const Color(0xFFFFA62B),
          const Color(0xFFFF7A1F),
          reach,
        )!,
    );
    canvas.drawPath(
      shape(u * 0.6, o + Offset(4.8 * u, 9.4 * u)),
      Paint()..color = const Color(0xFFFFD84A),
    );
  }

  @override
  bool shouldRepaint(covariant _FlamePainter old) => old.reach != reach;
}

/// The month as a ring of thirty days round the flame: those up to the goal
/// light up one after another in the flame's run of colour, its last day
/// brightest; the days of the other goals wait a little lighter.
class _DaysRing extends CustomPainter {
  const _DaysRing({required this.lit, required this.reach, required this.ink});

  final double lit;
  final double reach;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double side = size.shortestSide;
    final double r = side / 2 - side * 0.045;
    // The flame's warmth on the black behind it.
    final Rect warm = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _heat(0.2 + 0.8 * reach).withValues(alpha: 0.26 + 0.12 * reach),
            _heat(0.2 + 0.8 * reach).withValues(alpha: 0),
          ],
        ).createShader(warm),
    );
    final double thick = side * 0.036, long = side * 0.066;
    for (int i = 0; i < 30; i++) {
      final double a = (i + 0.5) / 30 * 2 * math.pi;
      final double on = (lit - i).clamp(0.0, 1.0);
      final bool head = on > 0 && lit - i <= 1.001;
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(a);
      final RRect day = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(0, -r),
          width: thick,
          height: long * (head ? 1.25 : 1),
        ),
        Radius.circular(thick / 2),
      );
      canvas.drawRRect(
        day,
        Paint()
          ..color = ink.withValues(
            alpha: kStreakGoals.contains(i + 1) ? 0.3 : 0.13,
          ),
      );
      if (on > 0) {
        final Color heat = Color.lerp(
          const Color(0xFFFFC21F),
          const Color(0xFFFF2E4C),
          i / 29,
        )!;
        if (head) {
          canvas.drawRRect(
            day.inflate(2),
            Paint()
              ..color = heat.withValues(alpha: 0.8 * on)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
          );
        }
        canvas.drawRRect(
          day,
          Paint()
            ..color = Color.lerp(
              heat,
              const Color(0xFFFFFFFF),
              head ? 0.25 : 0,
            )!.withValues(alpha: on),
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _DaysRing old) =>
      old.lit != lit || old.reach != reach || old.ink != ink;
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
            height: h + 15,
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
                          ? _panel
                          : Colors.white,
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

  /// 1: the questions have them behind; 0, the plain black the subjects and
  /// the skills stand on, so the first run is one ground from end to end.
  static const RemoteNumber kQuestions = RemoteNumber(
    'firstRun.questionLights',
    fallback: 0,
    min: 0,
    max: 1,
  );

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
