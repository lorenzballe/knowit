/// The one tip after the reader's first finished day: they picked three
/// subjects in the first run, and everything else — more subjects, some
/// turned down, the reminder's time — is in Profile. A coach mark, as the
/// pro apps draw one: the screen dimmed, a soft halo cut out of the dim
/// around the Profile tab in the bar, and a glass callout above it, with
/// "Open Profile" and "Later". Shown once, for good (main.dart decides
/// when: on Today, after the celebration and the reminder's sheet).
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../theme.dart';
import 'hand_glass.dart' show LiquidGlass, appleGlass;
import 'notif_preprompt.dart' show GlassAnswer;

/// Puts the tip over everything. True for "Open Profile"; false for
/// "Later", a tap on the dim, or the system's back.
Future<bool> showProfileTip(BuildContext context) async {
  HapticFeedback.lightImpact();
  final bool? open = await showGeneralDialog<bool>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: false,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 520),
    pageBuilder: (_, _, _) => const ProfileTip(),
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
class ProfileTip extends StatelessWidget {
  const ProfileTip({super.key, this.glass});

  /// Whether the bar under it is Apple's; by default, whether the system
  /// draws glass. The review shot asks for Apple's.
  final bool? glass;

  void _answer(BuildContext context, bool open) {
    HapticFeedback.selectionClick();
    Navigator.of(context).pop(open);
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
      glass: glass,
    );
    const double halo = 31;
    final double cardWidth = math.min(mq.size.width - 32, 340);
    final double cardBottom = mq.size.height - tab.dy + halo + 8;
    // The caret sits over the tab; the card hugs the right edge.
    final double cardRight = 16;
    final double caretX =
        tab.dx - (mq.size.width - cardRight - cardWidth); // within the card

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        key: const ValueKey('profile-tip'),
        children: [
          // The dim, with the halo cut out of it; a tap on it is "Later".
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _answer(context, false),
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
          // A ring around the tab, the light's edge.
          AnimatedBuilder(
            animation: spring,
            builder: (context, child) {
              final double r = halo * lerpDouble(1.35, 1, spring.value)!;
              return Positioned(
                left: tab.dx - r,
                top: tab.dy - r,
                width: r * 2,
                height: r * 2,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: fade.value.clamp(0.0, 1.0),
                    child: child,
                  ),
                ),
              );
            },
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: p.isDark ? 0.4 : 0.9),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withValues(alpha: p.isDark ? .12 : .1),
                    blurRadius: 12,
                  ),
                ],
              ),
            ),
          ),
          // The callout, rising into place over the bar's right third.
          Positioned(
            right: cardRight,
            bottom: cardBottom,
            width: cardWidth,
            child: AnimatedBuilder(
              animation: spring,
              builder: (context, child) => Opacity(
                opacity: fade.value.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, 18 * (1 - spring.value)),
                  child: Transform.scale(
                    scale: lerpDouble(0.94, 1, spring.value.clamp(0.0, 1.2)),
                    alignment: Alignment((caretX / cardWidth) * 2 - 1, 1),
                    child: child,
                  ),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    container: true,
                    explicitChildNodes: true,
                    child: LiquidGlass(
                      radius: 28,
                      strength: 1.6,
                      solid: BoxDecoration(
                        color: p.surfaceRaised,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: p.line),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: p.ink.withValues(alpha: 0.08),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.tune_rounded,
                                    size: 17,
                                    color: p.ink,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Semantics(
                                    header: true,
                                    child: Text(
                                      l.profileTipTitle,
                                      style: AppText.display(
                                        size: 21,
                                        weight: FontWeight.w600,
                                        height: 1.15,
                                        spacing: -0.3,
                                        color: p.ink,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              l.profileTipLine,
                              style: AppText.body(
                                size: 15,
                                height: 1.4,
                                color: p.inkMuted,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: GlassAnswer(
                                    key: const ValueKey('profile-tip-later'),
                                    label: l.profileTipLater,
                                    onTap: () => _answer(context, false),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: GlassAnswer(
                                    key: const ValueKey('profile-tip-open'),
                                    label: l.profileTipOpen,
                                    tint: p.ink,
                                    onTap: () => _answer(context, true),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // The caret, pointing down at the tab.
                  SizedBox(
                    height: 10,
                    child: CustomPaint(
                      painter: _CaretPainter(
                        x: caretX,
                        color: appleGlass
                            ? Colors.white.withValues(
                                alpha: p.isDark ? 0.22 : 0.8,
                              )
                            : p.surfaceRaised,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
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

class _CaretPainter extends CustomPainter {
  _CaretPainter({required this.x, required this.color});

  final double x;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double cx = x.clamp(30.0, size.width - 30);
    final Path path = Path()
      ..moveTo(cx - 10, 0)
      ..quadraticBezierTo(cx - 3, 0, cx - 1.5, size.height - 2)
      ..quadraticBezierTo(cx, size.height, cx + 1.5, size.height - 2)
      ..quadraticBezierTo(cx + 3, 0, cx + 10, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_CaretPainter old) => x != old.x || color != old.color;
}
