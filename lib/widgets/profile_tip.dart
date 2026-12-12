/// The one tip after the reader's first finished day: they picked three
/// subjects in the first run, and everything else — more subjects, some
/// turned down, the reminder's time — is in Profile. A coach mark, as the
/// pro apps draw one: the screen dimmed, a soft halo cut out of the dim
/// around the Profile tab in the bar, and a glass callout above it, with
/// "Open Profile" and "Later". Shown once, for good (main.dart decides
/// when: on Today, after the celebration and the reminder's sheet).
library;

import 'dart:math' as math;
import 'dart:ui' show FontFeature, lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/skills.dart';
import '../data/topics.dart';
import '../l10n/l10n.dart';
import '../theme.dart';
import 'hand_glass.dart' show LiquidGlass, appleGlass;
import 'notif_preprompt.dart' show GlassAnswer;
import 'subject_icon.dart';
import 'ui.dart' show clockTime;

/// Puts the tip over everything. True for "Open Profile"; false for
/// "Later", a tap on the dim, or the system's back.
Future<bool> showProfileTip(
  BuildContext context, {
  List<String> subjects = const [],
  List<String> skills = const [],
  String time = '08:30',
}) async {
  HapticFeedback.lightImpact();
  final bool? open = await showGeneralDialog<bool>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: false,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 520),
    pageBuilder: (_, _, _) =>
        ProfileTip(subjects: subjects, skills: skills, time: time),
    transitionBuilder: (context, animation, _, child) =>
        ProfileTipMotion(animation: animation, child: child),
  );
  return open ?? false;
}

/// Where the Profile tab sits on a screen of [size] with [foot] of safe
/// area at the bottom: the bar's right third. The bar is three equal tabs
/// in a floating capsule (main.dart, `_bar`): Apple's set 22 in from the
/// sides and 64 tall, the solid one 18 in and 62 tall.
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
///
/// Not a paragraph but a glance at what Profile holds: the reader's own
/// subjects as discs in their colours, the skills as their badges, the
/// reminder's time on its pill — three small things, one word under each,
/// rising one after another — while a soft light breathes on the Profile
/// tab below.
class ProfileTip extends StatefulWidget {
  const ProfileTip({
    super.key,
    this.glass,
    this.subjects = const [],
    this.skills = const [],
    this.time = '08:30',
  });

  /// Whether the bar under it is Apple's; by default, whether the system
  /// draws glass. The review shot asks for Apple's.
  final bool? glass;

  /// The reader's subjects, by key; three of them are shown.
  final List<String> subjects;

  /// The reader's skills, by key; a few stand in when none is picked.
  final List<String> skills;

  /// The reminder's time, "HH:MM".
  final String time;

  @override
  State<ProfileTip> createState() => _ProfileTipState();
}

class _ProfileTipState extends State<ProfileTip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.stop();
      _pulse.value = 0.35;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _answer(bool open) {
    HapticFeedback.selectionClick();
    Navigator.of(context).pop(open);
  }

  List<String> get _subjects {
    final List<String> known = [
      for (final String k in kTopicOrder)
        if (widget.subjects.contains(k)) k,
    ];
    return (known.isEmpty ? const ['science', 'history', 'space'] : known)
        .take(3)
        .toList();
  }

  List<Skill> get _skills {
    final List<Skill> known = [
      for (final String k in widget.skills) ?Skill.of(k),
    ];
    return (known.isEmpty
            ? const [Skill.critical, Skill.money, Skill.people]
            : known)
        .take(3)
        .toList();
  }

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
    final Offset tab = profileTabCentre(
      mq.size,
      mq.padding.bottom,
      glass: widget.glass,
    );
    const double halo = 31;
    final double cardWidth = math.min(mq.size.width - 32, 360);
    final double cardBottom = mq.size.height - tab.dy + halo + 14;
    final double maxHeight = tab.dy - halo - 14 - mq.padding.top - 12;

    // Each of the three rises after the one before it.
    Widget staggered(int i, Widget child) {
      final Animation<double> step = CurvedAnimation(
        parent: fade,
        curve: Interval(
          0.3 + i * 0.14,
          0.78 + i * 0.07,
          curve: Curves.easeOutBack,
        ),
      );
      return AnimatedBuilder(
        animation: step,
        builder: (context, child) => Opacity(
          opacity: step.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - step.value)),
            child: Transform.scale(
              scale: lerpDouble(0.82, 1, step.value)!,
              child: child,
            ),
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
          // The dim, with the light cut out of it; a tap on it is "Later".
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _answer(false),
              child: AnimatedBuilder(
                animation: Listenable.merge([spring, fade]),
                builder: (context, _) => CustomPaint(
                  painter: _DimPainter(
                    centre: tab,
                    radius: halo * lerpDouble(1.6, 1, spring.value)!,
                    fade: fade.value.clamp(0.0, 1.0),
                    dark: p.isDark,
                  ),
                ),
              ),
            ),
          ),
          // The light on the tab, breathing: a glow and two soft rings
          // spreading out of it.
          Positioned(
            left: tab.dx - halo * 2.2,
            top: tab.dy - halo * 2.2,
            width: halo * 4.4,
            height: halo * 4.4,
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: Listenable.merge([_pulse, fade]),
                builder: (context, _) => CustomPaint(
                  painter: _SpotlightPainter(
                    t: _pulse.value,
                    fade: fade.value.clamp(0.0, 1.0),
                    radius: halo,
                    dark: p.isDark,
                  ),
                ),
              ),
            ),
          ),
          // The card, rising into place over the bar.
          Positioned(
            right: 16,
            bottom: cardBottom,
            width: cardWidth,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: math.max(maxHeight, 200)),
              child: AnimatedBuilder(
                animation: spring,
                builder: (context, child) => Opacity(
                  opacity: fade.value.clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(0, 24 * (1 - spring.value)),
                    child: Transform.scale(
                      scale: lerpDouble(0.92, 1, spring.value)!,
                      alignment: Alignment.bottomRight,
                      child: child,
                    ),
                  ),
                ),
                child: Semantics(
                  container: true,
                  explicitChildNodes: true,
                  child: LiquidGlass(
                    radius: 30,
                    strength: 1.6,
                    solid: BoxDecoration(
                      color: p.surfaceRaised,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: p.line),
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(18, 20, 18, 10),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              l.profileTipTitle,
                              textAlign: TextAlign.center,
                              style: AppText.display(
                                size: 24,
                                weight: FontWeight.w600,
                                height: 1.12,
                                spacing: -0.4,
                                color: p.ink,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l.profileTipShort,
                            textAlign: TextAlign.center,
                            style: AppText.body(
                              size: 14.5,
                              height: 1.35,
                              color: p.inkMuted,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: staggered(
                                  0,
                                  _Glance(
                                    label: l.profileTipSubjects,
                                    child: _SubjectDiscs(subjects: _subjects),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: staggered(
                                  1,
                                  _Glance(
                                    label: l.profileTipSkills,
                                    child: _SkillFan(skills: _skills),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: staggered(
                                  2,
                                  _Glance(
                                    label: l.profileTipReminder,
                                    child: _ReminderPill(
                                      time: clockTime(context, widget.time),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          GlassAnswer(
                            key: const ValueKey('profile-tip-open'),
                            label: l.profileTipOpen,
                            tint: p.ink,
                            onTap: () => _answer(true),
                          ),
                          const SizedBox(height: 2),
                          Semantics(
                            button: true,
                            child: GestureDetector(
                              key: const ValueKey('profile-tip-later'),
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _answer(false),
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: 44,
                                ),
                                child: Center(
                                  child: Text(
                                    l.profileTipLater,
                                    style: AppText.body(
                                      size: 15,
                                      weight: FontWeight.w600,
                                      color: p.inkMuted,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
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

/// One of the three: a small picture on a faint tile, a word under it.
class _Glance extends StatelessWidget {
  const _Glance({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 12, 6, 10),
      decoration: BoxDecoration(
        color: p.ink.withValues(alpha: p.isDark ? 0.06 : 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: p.ink.withValues(alpha: p.isDark ? 0.08 : 0.06),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 40,
            child: FittedBox(fit: BoxFit.scaleDown, child: child),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: AppText.body(
              size: 13,
              weight: FontWeight.w600,
              color: p.ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// The reader's subjects, as overlapping discs in their colours, with a
/// faint "+" for the ones still to add.
class _SubjectDiscs extends StatelessWidget {
  const _SubjectDiscs({required this.subjects});

  final List<String> subjects;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    const double d = 34;
    const double step = 22;
    final int n = subjects.length + 1;
    Widget disc(Color colour, Widget child) => Container(
      width: d,
      height: d,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(colour, Colors.white, 0.14)!, colour],
        ),
        border: Border.all(color: p.surfaceRaised, width: 2),
        boxShadow: [
          BoxShadow(
            color: colour.withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: child,
    );
    return SizedBox(
      width: d + step * (n - 1),
      height: d,
      child: Stack(
        children: [
          for (var i = 0; i < subjects.length; i++)
            Positioned(
              left: step * i,
              child: disc(
                kTopics[subjects[i]]?.color ?? p.inkFaint,
                SubjectIcon(
                  subject: kTopics[subjects[i]]?.name ?? subjects[i],
                  size: 16,
                  ink: kTopics[subjects[i]]?.ink ?? Colors.white,
                ),
              ),
            ),
          Positioned(
            left: step * subjects.length,
            child: Container(
              width: d,
              height: d,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: p.surfaceRaised,
                border: Border.all(
                  color: p.ink.withValues(alpha: 0.22),
                  width: 1.5,
                ),
              ),
              child: Icon(Icons.add_rounded, size: 18, color: p.ink),
            ),
          ),
        ],
      ),
    );
  }
}

/// The skills, as their badges fanned like a small hand of cards.
class _SkillFan extends StatelessWidget {
  const _SkillFan({required this.skills});

  final List<Skill> skills;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    const double s = 32;
    final int n = skills.length;
    return SizedBox(
      width: s + 20.0 * (n - 1) + 8,
      height: s + 8,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (var i = 0; i < n; i++)
            Positioned(
              left: 4 + 20.0 * i,
              top: i == (n - 1) / 2 ? 0 : 6,
              child: Transform.rotate(
                angle: (i - (n - 1) / 2) * 0.22,
                child: Container(
                  width: s,
                  height: s,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(s * 0.3),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: skills[i].hues,
                    ),
                    border: Border.all(color: p.surfaceRaised, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: skills[i].hues.last.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: CustomPaint(
                    size: const Size.square(s * 0.6),
                    painter: SkillGlyph(skills[i], skills[i].onHues),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The reminder's time on a small pill, a bell beside it.
class _ReminderPill extends StatelessWidget {
  const _ReminderPill({required this.time});

  final String time;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Container(
      height: 34,
      padding: const EdgeInsets.fromLTRB(6, 0, 12, 0),
      decoration: BoxDecoration(
        color: p.ink.withValues(alpha: p.isDark ? 0.1 : 0.06),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFD000), Color(0xFFFF8A00)],
              ),
              boxShadow: [BoxShadow(color: Color(0x55FF9F0A), blurRadius: 8)],
            ),
            child: const Icon(
              Icons.notifications_rounded,
              size: 14,
              color: Color(0xFF15130F),
            ),
          ),
          const SizedBox(width: 7),
          Text(
            time,
            maxLines: 1,
            style: AppText.body(
              size: 15,
              weight: FontWeight.w700,
              color: p.ink,
            ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ],
      ),
    );
  }
}

/// The light on the Profile tab: a soft glow, and two rings spreading out
/// of it and fading, a breath apart.
class _SpotlightPainter extends CustomPainter {
  _SpotlightPainter({
    required this.t,
    required this.fade,
    required this.radius,
    required this.dark,
  });

  final double t;
  final double fade;
  final double radius;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    if (fade <= 0) return;
    final Offset c = size.center(Offset.zero);
    final Color light = Colors.white;
    // The glow, swelling gently with the breath.
    final double breath = 0.5 - 0.5 * math.cos(t * 2 * math.pi);
    canvas.drawCircle(
      c,
      radius * (1.15 + 0.08 * breath),
      Paint()
        ..shader = RadialGradient(
          colors: [
            light.withValues(alpha: (dark ? 0.16 : 0.18) * fade),
            light.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: radius * 1.25)),
    );
    // The steady edge of the light.
    canvas.drawCircle(
      c,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = light.withValues(alpha: (dark ? 0.5 : 0.95) * fade),
    );
    // Two rings, spreading.
    for (final double offset in const [0.0, 0.5]) {
      final double u = (t + offset) % 1;
      final double eased = Curves.easeOutCubic.transform(u);
      final double a = (1 - u) * (dark ? 0.4 : 0.65) * fade;
      canvas.drawCircle(
        c,
        radius * (1 + 0.95 * eased),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2 * (1 - u) + 0.5
          ..color = light.withValues(alpha: a),
      );
    }
  }

  @override
  bool shouldRepaint(_SpotlightPainter old) =>
      t != old.t || fade != old.fade || dark != old.dark;
}

/// The dim over the screen, with a soft-edged hole around the tab.
class _DimPainter extends CustomPainter {
  _DimPainter({
    required this.centre,
    required this.radius,
    required this.fade,
    required this.dark,
  });

  final Offset centre;
  final double radius;
  final double fade;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final double a = (dark ? 0.62 : 0.48) * fade;
    final Color dim = const Color(0xFF0B0B0F).withValues(alpha: a);
    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawRect(Offset.zero & size, Paint()..color = dim);
    // The halo: clear at the middle, feathered into the dim.
    final Paint hole = Paint()
      ..blendMode = BlendMode.dstOut
      ..shader = RadialGradient(
        colors: const [Color(0xFF000000), Color(0xFF000000), Color(0x00000000)],
        stops: const [0, 0.62, 1],
      ).createShader(Rect.fromCircle(center: centre, radius: radius * 1.5));
    canvas.drawCircle(centre, radius * 1.5, hole);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DimPainter old) =>
      centre != old.centre ||
      radius != old.radius ||
      fade != old.fade ||
      dark != old.dark;
}
