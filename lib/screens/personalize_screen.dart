import 'dart:async';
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
/// One question a page, each answered with a tap that moves on by itself;
/// the goal is the one with a button, a small promise made out loud. Dark,
/// as the welcome is, with the options on glass.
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

class _PersonalizeScreenState extends State<PersonalizeScreen> {
  late int _page = widget.startAt;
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
    _next = Timer(const Duration(milliseconds: 320), () {
      if (mounted) setState(() => _page++);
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

  @override
  Widget build(BuildContext context) {
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    return Theme(
      data: buildAstutoTheme(Brightness.dark),
      child: Scaffold(
        key: const ValueKey('personalize-page'),
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            const Positioned.fill(child: _Glow()),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                safe.top > 14 ? safe.top : 14,
                20,
                22 + (safe.bottom > 34 ? safe.bottom - 34 : 0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: SkipCorner.heightOf(context),
                    child: Row(
                      children: [
                        if (_page > 0)
                          _BackArrow(
                            onTap: () {
                              _next?.cancel();
                              HapticFeedback.selectionClick();
                              setState(() => _page--);
                            },
                          ),
                        const Spacer(),
                        SkipCorner(
                          key: const ValueKey('personalize-skip'),
                          onTap: () => _finish(skipped: true),
                          color: Colors.white,
                          inset: 0,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  _Steps(at: _page),
                  const SizedBox(height: 26),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 380),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, a) => FadeTransition(
                        opacity: a,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.06, 0),
                            end: Offset.zero,
                          ).animate(a),
                          child: child,
                        ),
                      ),
                      layoutBuilder: (current, previous) => Stack(
                        alignment: Alignment.topCenter,
                        children: [...previous, if (current != null) current],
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
          options: [
            for (final (LearnWhy w, IconData icon, Color c, String t, String s)
                in [
                  (
                    LearnWhy.work,
                    Icons.work_outline_rounded,
                    const Color(0xFF00A6FF),
                    l.personalWhyWork,
                    l.personalWhyWorkLine,
                  ),
                  (
                    LearnWhy.curiosity,
                    Icons.explore_outlined,
                    const Color(0xFF00D451),
                    l.personalWhyCuriosity,
                    l.personalWhyCuriosityLine,
                  ),
                  (
                    LearnWhy.impress,
                    Icons.auto_awesome_outlined,
                    const Color(0xFFFF3D7F),
                    l.personalWhyImpress,
                    l.personalWhyImpressLine,
                  ),
                ])
              _Option(
                key: ValueKey('personal-why-${w.name}'),
                icon: icon,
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
          options: [
            for (final (int m, Color c, String s) in [
              (2, const Color(0xFFFFE600), l.personalTime2Line),
              (5, const Color(0xFFFFB000), l.personalTime5Line),
              (10, const Color(0xFFFF7A1A), l.personalTime10Line),
            ])
              _Option(
                key: ValueKey('personal-minutes-$m'),
                number: '$m',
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
            for (final (ReadWhen w, IconData icon, Color c, String t) in [
              (
                ReadWhen.morning,
                Icons.wb_twilight_rounded,
                const Color(0xFFFFC49B),
                l.personalWhenMorning,
              ),
              (
                ReadWhen.lunch,
                Icons.coffee_outlined,
                const Color(0xFF00E5A0),
                l.personalWhenLunch,
              ),
              (
                ReadWhen.evening,
                Icons.nightlight_outlined,
                const Color(0xFF6E3AFF),
                l.personalWhenEvening,
              ),
            ])
              _Option(
                key: ValueKey('personal-when-${w.name}'),
                icon: icon,
                colour: c,
                title: t,
                line: PersonalAnswers.timeOf(w),
                picked: _when == w,
                onTap: () => _picked(() => _when = w),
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
}

/// A question: its title in the display face, a line under it, and its
/// options, coming in one after another.
class _Question extends StatelessWidget {
  const _Question({required this.title, required this.options, this.line});

  final String title;
  final String? line;
  final List<Widget> options;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          key: const ValueKey('personalize-title'),
          style: AppText.display(
            size: 32,
            weight: FontWeight.w600,
            height: 1.05,
            spacing: -1.1,
            color: Colors.white,
          ),
        ),
        if (line != null) ...[
          const SizedBox(height: 8),
          Text(
            line!,
            style: AppText.body(
              size: 14,
              height: 1.4,
              color: Colors.white.withValues(alpha: 0.55),
            ),
          ),
        ],
        const SizedBox(height: 26),
        for (int i = 0; i < options.length; i++) ...[
          _In(
            delay: Duration(milliseconds: 90 + 70 * i),
            child: options[i],
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

/// One option on glass: its mark in its colour, its words, and a ring of
/// the colour once picked.
class _Option extends StatefulWidget {
  const _Option({
    super.key,
    required this.colour,
    required this.title,
    required this.line,
    required this.picked,
    required this.onTap,
    this.icon,
    this.number,
  });

  final IconData? icon;
  final String? number;
  final Color colour;
  final String title;
  final String line;
  final bool picked;
  final VoidCallback onTap;

  @override
  State<_Option> createState() => _OptionState();
}

class _OptionState extends State<_Option> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final Color c = widget.colour;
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
          scale: _down ? 0.975 : 1,
          duration: const Duration(milliseconds: 120),
          child: _Glass(
            picked: widget.picked,
            colour: c,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.withValues(alpha: 0.16),
                    ),
                    child: widget.number != null
                        ? Text(
                            widget.number!,
                            style: AppText.display(
                              size: 19,
                              weight: FontWeight.w600,
                              height: 1,
                              color: c,
                            ),
                          )
                        : Icon(widget.icon, size: 21, color: c),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: AppText.body(
                            size: 16.5,
                            weight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.line,
                          style: AppText.body(
                            size: 13,
                            height: 1.3,
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedOpacity(
                    opacity: widget.picked ? 1 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: Icon(Icons.check_circle_rounded, size: 22, color: c),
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

/// Glass, drawn by hand: the black under it blurred, a breath of white,
/// a hairline lit along its top; picked, a ring in [colour].
class _Glass extends StatelessWidget {
  const _Glass({
    required this.child,
    required this.colour,
    this.picked = false,
    this.radius = 22,
  });

  final Widget child;
  final Color colour;
  final bool picked;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final BorderRadius r = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: r,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: r,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: picked ? 0.16 : 0.10),
                Colors.white.withValues(alpha: picked ? 0.08 : 0.04),
              ],
            ),
            border: Border.all(
              color: picked
                  ? colour.withValues(alpha: 0.85)
                  : Colors.white.withValues(alpha: 0.12),
              width: picked ? 1.4 : 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// The goal: days in a row, seven picked, and the promise made with a
/// button.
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
        Text(
          l.personalGoalTitle,
          key: const ValueKey('personalize-title'),
          style: AppText.display(
            size: 32,
            weight: FontWeight.w600,
            height: 1.05,
            spacing: -1.1,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l.personalGoalLine(minutes),
          style: AppText.body(
            size: 14,
            height: 1.4,
            color: Colors.white.withValues(alpha: 0.55),
          ),
        ),
        const Spacer(),
        _In(
          delay: const Duration(milliseconds: 80),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              transitionBuilder: (child, a) => FadeTransition(
                opacity: a,
                child: ScaleTransition(
                  scale: Tween(begin: 0.85, end: 1.0).animate(a),
                  child: child,
                ),
              ),
              child: Column(
                key: ValueKey(goal),
                children: [
                  Text(
                    '$goal',
                    key: const ValueKey('personal-goal-number'),
                    style: AppText.display(
                      size: 112,
                      weight: FontWeight.w600,
                      height: 1,
                      spacing: -4,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l.personalGoalUnit,
                    style: AppText.body(
                      size: 15,
                      weight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        _In(
          delay: const Duration(milliseconds: 160),
          child: _Flames(goal: goal),
        ),
        const Spacer(),
        _In(
          delay: const Duration(milliseconds: 220),
          child: Row(
            children: [
              for (final int g in kStreakGoals) ...[
                if (g != kStreakGoals.first) const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    key: ValueKey('personal-goal-$g'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onPick(g),
                    child: _Glass(
                      picked: g == goal,
                      colour: const Color(0xFFFFB000),
                      radius: 18,
                      child: SizedBox(
                        height: 64,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$g',
                              style: AppText.display(
                                size: 22,
                                weight: FontWeight.w600,
                                height: 1,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              g == kDefaultStreakGoal
                                  ? l.personalGoalPopular
                                  : '',
                              maxLines: 1,
                              overflow: TextOverflow.fade,
                              softWrap: false,
                              style: AppText.body(
                                size: 10.5,
                                weight: FontWeight.w600,
                                color: g == kDefaultStreakGoal
                                    ? const Color(0xFFFFB000)
                                    : Colors.white.withValues(alpha: 0.45),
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
        const SizedBox(height: 18),
        FirstRunButton(
          key: const ValueKey('personal-commit'),
          label: l.personalGoalCommit(goal),
          onTap: onCommit,
        ),
      ],
    );
  }
}

/// The goal's days as a row of small marks, the first lit: a streak to be.
class _Flames extends StatelessWidget {
  const _Flames({required this.goal});

  final int goal;

  @override
  Widget build(BuildContext context) {
    final int shown = goal > 14 ? 15 : goal;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (int i = 0; i < shown; i++)
          AnimatedContainer(
            duration: Duration(milliseconds: 160 + 20 * i),
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i == 0
                  ? const Color(0xFFFFB000)
                  : Colors.white.withValues(alpha: 0.12),
              border: Border.all(
                color: i == 0
                    ? const Color(0xFFFFB000)
                    : Colors.white.withValues(alpha: 0.18),
              ),
            ),
          ),
        if (goal > shown)
          Text(
            '+${goal - shown}',
            style: AppText.body(
              size: 11,
              weight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.45),
            ),
          ),
      ],
    );
  }
}

/// Where the reader is in the four, as short bars across the top.
class _Steps extends StatelessWidget {
  const _Steps({required this.at});

  final int at;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < PersonalizeScreen.pages; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 3,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                color: Colors.white.withValues(alpha: i <= at ? 0.9 : 0.16),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _BackArrow extends StatelessWidget {
  const _BackArrow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: MaterialLocalizations.of(context).backButtonTooltip,
      child: GestureDetector(
        key: const ValueKey('personalize-back'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: const SizedBox(
          width: 44,
          height: 44,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 18,
              color: Colors.white70,
            ),
          ),
        ),
      ),
    );
  }
}

/// A soft light in the wheel's blue, high on the black, as the welcome has.
class _Glow extends StatelessWidget {
  const _Glow();

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: Align(
        alignment: Alignment(0.6, -0.75),
        child: SizedBox(
          width: 420,
          height: 420,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Color(0x332B4BFF), Color(0x00000000)],
              ),
            ),
          ),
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
    duration: const Duration(milliseconds: 420),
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
      curve: Curves.easeOutCubic,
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
