/// The one tip on a day finished early in the reader's first week
/// ([kProfileTipDay]): they picked three subjects in the first run, and
/// everything else — more subjects, the skills to build, the reminder's
/// time — is in Profile. Drawn as Apple
/// draws a sheet: the whole screen dimmed and softly blurred under it, a
/// card floating up from the bottom on a spring, a grabber, a small
/// eyebrow, the title in Fraunces, one line, three tidy tiles of what
/// Profile holds, and "Open Profile" over a quiet "Later". Shown once,
/// for good (main.dart decides when).
library;

import 'dart:math' as math;
import 'dart:ui' show FontFeature, ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/skills.dart';
import '../data/topics.dart';
import '../l10n/l10n.dart';
import '../remote/knobs.dart';
import '../state/reminder_times.dart';
import '../theme.dart';
import 'hand_glass.dart' show appleGlass;
import 'sheet_actions.dart';
import 'subject_icon.dart';
import 'ui.dart' show clockTime;

/// The finished day the tip comes on. The sixth: the first evening has the
/// reminder, the second Astute+'s page, the third the store's rating or the
/// question about usage data, the fourth What you want to learn, the fifth
/// Which parts; and a second thing asked in one evening is a thing not read.
const RemoteNumber kProfileTipDay = RemoteNumber(
  'profileTip.day',
  fallback: 6,
  min: 1,
  max: 60,
);

/// Puts the tip over everything. True for "Open Profile"; false for
/// "Later", a tap on the dim, or the system's back.
///
/// "Open Profile" answers only once the tip has gone: the shell cuts to
/// Profile on the answer, and a Profile cut to under a tip still sinking,
/// its words fading over the page through a dim still blurring it, read as
/// the screen breaking (the owner, on an iPhone, December 2026).
Future<bool> showProfileTip(
  BuildContext context, {
  List<String> subjects = const [],
  List<String> skills = const [],
  String time = kReminderDefault,
}) async {
  HapticFeedback.mediumImpact();
  final _TipRoute route = _TipRoute(
    pageBuilder: (_, _, _) =>
        ProfileTip(subjects: subjects, skills: skills, time: time),
  );
  final bool? open = await Navigator.of(
    context,
    rootNavigator: true,
  ).push<bool>(route);
  if (open ?? false) await route.completed;
  return open ?? false;
}

/// The tip's route: up on a spring in 560ms, away in 300, quick and clean,
/// as a sheet put away is.
class _TipRoute extends RawDialogRoute<bool> {
  _TipRoute({required super.pageBuilder})
    : super(
        barrierDismissible: false,
        barrierColor: Colors.transparent,
        transitionDuration: const Duration(milliseconds: 560),
        transitionBuilder: (context, animation, _, child) =>
            ProfileTipMotion(animation: animation, child: child),
      );

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 300);
}

/// Where the Profile tab sits on a screen of [size] with [foot] of safe
/// area at the bottom: the bar's right third.
Offset profileTabCentre(Size size, double foot, {bool? glass}) {
  final bool g = glass ?? appleGlass;
  final double side = g ? 22 : 18;
  final double height = g ? 64 : 62;
  final double below = g ? (foot > 20 ? foot - 12 : 12) : foot + 8;
  final double width = size.width - side * 2;
  return Offset(side + width * 5 / 6, size.height - below - height / 2);
}

/// The motion: the dim fades, the halo and the callout come up on a soft
/// spring, the callout rising a few points into place.
class ProfileTipMotion extends StatelessWidget {
  const ProfileTipMotion({
    super.key,
    required this.animation,
    required this.child,
  });

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool still = MediaQuery.disableAnimationsOf(context);
    return _TipAnimation(
      animation: still
          ? animation
          : CurvedAnimation(
              parent: animation,
              curve: const _Spring(),
              reverseCurve: Curves.easeInCubic,
            ),
      fade: animation,
      child: child,
    );
  }
}

/// Hands the tip its progress, sprung for the callout and straight for
/// the dim.
class _TipAnimation extends InheritedWidget {
  const _TipAnimation({
    required this.animation,
    required this.fade,
    required super.child,
  });

  final Animation<double> animation;
  final Animation<double> fade;

  static _TipAnimation? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TipAnimation>();

  @override
  bool updateShouldNotify(_TipAnimation old) =>
      animation != old.animation || fade != old.fade;
}

/// An underdamped spring, settled by its end: a small overshoot, once.
class _Spring extends Curve {
  const _Spring();

  @override
  double transformInternal(double t) {
    const double damping = 6.2;
    const double freq = 11.0;
    return 1 - math.exp(-damping * t) * math.cos(freq * t);
  }
}

/// The tip itself. Public so a test and the review shot can lay it out.
class ProfileTip extends StatelessWidget {
  const ProfileTip({
    super.key,
    this.glass,
    this.subjects = const [],
    this.skills = const [],
    this.time = kReminderDefault,
  });

  /// Kept for the callers that name the bar's look; the sheet is the same
  /// on both.
  final bool? glass;

  /// The reader's subjects, by key, in their own order; the first three of
  /// them are shown.
  final List<String> subjects;

  /// The reader's skills, by key; none picked is shown as none picked.
  final List<String> skills;

  /// The reminder's time, "HH:MM".
  final String time;

  List<String> get _subjects {
    final List<String> known = [
      for (final String k in subjects)
        if (kTopics.containsKey(k)) k,
    ];
    return (known.isEmpty ? const ['science', 'history', 'space'] : known)
        .take(3)
        .toList();
  }

  List<Skill> get _skills =>
      [for (final String k in skills) ?Skill.of(k)].take(3).toList();

  @override
  Widget build(BuildContext context) {
    final _TipAnimation? motion = _TipAnimation.of(context);
    final Animation<double> spring =
        motion?.animation ?? const AlwaysStoppedAnimation<double>(1);
    final Animation<double> fade =
        motion?.fade ?? const AlwaysStoppedAnimation<double>(1);
    final Palette p = context.p;
    final l = context.l10n;
    final MediaQueryData mq = MediaQuery.of(context);
    final double foot = math.max(mq.padding.bottom, 12);
    final Color sheet = p.isDark ? const Color(0xFF1A1A1E) : p.surfaceRaised;

    void answer(bool open) {
      Navigator.of(context).pop(open);
    }

    // Each tile rises a beat after the one before it.
    Widget staggered(int i, Widget child) {
      final Animation<double> step = CurvedAnimation(
        parent: fade,
        curve: Interval(
          0.35 + i * 0.1,
          0.8 + i * 0.07,
          curve: Curves.easeOutCubic,
        ),
      );
      return AnimatedBuilder(
        animation: step,
        builder: (context, child) => Opacity(
          opacity: step.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - step.value)),
            child: child,
          ),
        ),
        child: child,
      );
    }

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        key: const ValueKey('profile-tip'),
        children: [
          // The scrim: the whole screen, bar and buttons included, dimmed
          // and softly blurred. A tap on it is "Later".
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => answer(false),
              child: AnimatedBuilder(
                animation: fade,
                builder: (context, _) {
                  final double t = fade.value.clamp(0.0, 1.0);
                  return BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 8 * t, sigmaY: 8 * t),
                    child: ColoredBox(
                      color: Colors.black.withValues(
                        alpha: (p.isDark ? 0.62 : 0.42) * t,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Positioned(
            left: 10,
            right: 10,
            bottom: foot - 4,
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 440,
                  maxHeight: mq.size.height - mq.padding.top - foot - 24,
                ),
                child: AnimatedBuilder(
                  animation: spring,
                  builder: (context, child) => Transform.translate(
                    offset: Offset(0, 260 * (1 - spring.value)),
                    child: Opacity(
                      opacity: fade.value.clamp(0.0, 1.0),
                      child: child,
                    ),
                  ),
                  child: Semantics(
                    container: true,
                    explicitChildNodes: true,
                    scopesRoute: true,
                    namesRoute: true,
                    label: l.profileTipTitle,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: sheet,
                        borderRadius: BorderRadius.circular(38),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: p.isDark ? 0.5 : 0.18,
                            ),
                            blurRadius: 40,
                            offset: const Offset(0, 16),
                          ),
                        ],
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(
                              child: Container(
                                width: 36,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: p.inkFaint.withValues(alpha: 0.45),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),
                            Text(
                              l.profileTipEyebrow.toUpperCase(),
                              textAlign: TextAlign.center,
                              style: AppText.label(
                                size: 12,
                                spacing: 1.6,
                                color: p.inkMuted,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Semantics(
                              header: true,
                              child: Text(
                                l.profileTipTitle,
                                textAlign: TextAlign.center,
                                style: AppText.display(
                                  size: 30,
                                  weight: FontWeight.w600,
                                  height: 1.08,
                                  spacing: -0.6,
                                  color: p.ink,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l.profileTipShort,
                              textAlign: TextAlign.center,
                              style: AppText.body(
                                size: 15.5,
                                height: 1.35,
                                color: p.inkMuted,
                              ),
                            ),
                            const SizedBox(height: 24),
                            IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: staggered(
                                      0,
                                      _Tile(
                                        ground: sheet,
                                        label: l.profileTipSubjects,
                                        child: _SubjectRow(
                                          subjects: _subjects,
                                          ground: sheet,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: staggered(
                                      1,
                                      _Tile(
                                        ground: sheet,
                                        label: l.profileTipSkills,
                                        child: _SkillRow(
                                          skills: _skills,
                                          ground: sheet,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: staggered(
                                      2,
                                      _Tile(
                                        ground: sheet,
                                        label: l.profileTipReminder,
                                        child: _ReminderChip(
                                          time: clockTime(context, time),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 26),
                            SheetActions(
                              primaryKey: const ValueKey('profile-tip-open'),
                              primary: l.profileTipOpen,
                              onPrimary: () => answer(true),
                              secondaryKey: const ValueKey('profile-tip-later'),
                              secondary: l.profileTipLater,
                              onSecondary: () => answer(false),
                            ),
                          ],
                        ),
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
  }
}

/// The colour a tile is filled with on [ground]: a breath of ink, solid,
/// so the rings around the little marks melt into it.
Color _tileFill(Palette p, Color ground) =>
    Color.alphaBlend(p.ink.withValues(alpha: p.isDark ? 0.06 : 0.04), ground);

/// One of the three: a small picture centred in a fixed well, a word under.
class _Tile extends StatelessWidget {
  const _Tile({required this.ground, required this.label, required this.child});

  final Color ground;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 16, 6, 13),
      decoration: BoxDecoration(
        color: _tileFill(p, ground),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 34,
            child: Center(
              child: FittedBox(fit: BoxFit.scaleDown, child: child),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            maxLines: 1,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: AppText.body(
              size: 13.5,
              weight: FontWeight.w600,
              color: p.ink,
            ),
          ),
        ],
      ),
    );
  }
}

const double _mark = 28;
const double _gap = 5;

/// Three marks in a neat row, evenly spaced.
Widget _stack(List<Widget> marks) => SizedBox(
  height: _mark,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < marks.length; i++) ...[
        if (i > 0) const SizedBox(width: _gap),
        marks[i],
      ],
    ],
  ),
);

class _SubjectRow extends StatelessWidget {
  const _SubjectRow({required this.subjects, required this.ground});

  final List<String> subjects;
  final Color ground;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return _stack([
      for (final String k in subjects)
        Container(
          width: _mark,
          height: _mark,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(
                    kTopics[k]?.color ?? p.inkFaint,
                    Colors.white,
                    0.16,
                  )!,
                  kTopics[k]?.color ?? p.inkFaint,
                ],
              ),
            ),
            child: Center(
              child: SubjectIcon(
                subject: kTopics[k]?.name ?? k,
                size: 14,
                ink: kTopics[k]?.ink ?? Colors.white,
              ),
            ),
          ),
        ),
    ]);
  }
}

class _SkillRow extends StatelessWidget {
  const _SkillRow({required this.skills, required this.ground});

  final List<Skill> skills;
  final Color ground;

  @override
  Widget build(BuildContext context) {
    if (skills.isEmpty) return const _NoSkills();
    return _stack([
      for (final Skill s in skills)
        Container(
          width: _mark,
          height: _mark,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              // The skill's colour, faint, laid on the row's ground so the
              // marks that overlap still cover one another.
              color: Color.alphaBlend(
                s.mark(context.p.isDark).withValues(alpha: 0.18),
                ground,
              ),
            ),
            child: Center(
              child: CustomPaint(
                size: const Size.square(16),
                painter: SkillGlyph(s, s.mark(context.p.isDark), weight: 1.75),
              ),
            ),
          ),
        ),
    ]);
  }
}

/// No skill picked yet: three places waiting, a plus on the first. Three
/// skills nobody had chosen used to stand here, in a sheet called "Make it
/// yours".
class _NoSkills extends StatelessWidget {
  const _NoSkills();

  @override
  Widget build(BuildContext context) {
    final Color ink = context.p.ink;
    return _stack([
      for (final double on in const [0.55, 0.26, 0.26])
        Container(
          key: on > 0.5 ? const ValueKey('profile-tip-no-skills') : null,
          width: _mark,
          height: _mark,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: ink.withValues(alpha: on), width: 1.4),
          ),
          child: on > 0.5
              ? Icon(
                  Icons.add_rounded,
                  size: 17,
                  color: ink.withValues(alpha: 0.8),
                )
              : null,
        ),
    ]);
  }
}

/// The reminder's time beside a small bell, at the marks' height.
class _ReminderChip extends StatelessWidget {
  const _ReminderChip({required this.time});

  final String time;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: _mark,
          height: _mark,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFC93C), Color(0xFFFF8A00)],
            ),
          ),
          child: const Icon(
            Icons.notifications_rounded,
            size: 17,
            color: Color(0xFF1A1408),
          ),
        ),
        const SizedBox(width: 7),
        Text(
          time,
          maxLines: 1,
          style: AppText.body(
            size: 15,
            weight: FontWeight.w700,
            spacing: -0.2,
            color: p.ink,
          ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      ],
    );
  }
}
