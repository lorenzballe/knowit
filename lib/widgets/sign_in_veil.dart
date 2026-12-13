import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../theme.dart';
import 'ambient.dart';
import 'brand_mark.dart';
import 'hand_glass.dart';

/// Where a sign-in is, as the veil shows it.
enum SignInVeilPhase {
  /// Apple's or Google's sheet is up, or the account is being fetched.
  waiting,

  /// Signed in: a check, a tap of the phone, and then on.
  done,
}

/// What stands over the screen while Apple or Google signs the reader in.
///
/// The screen the reader tapped on stays where it is, softened behind a
/// blur and a light wash of the page's own ground — never a black page —
/// with a small glass card in the middle: the Astute mark breathing, and
/// one line saying what is happening. When it is done the mark turns into
/// a check with a gentle tap of the phone, and the veil fades away.
///
/// Driven from outside by [SignInVeil.show]; the returned handle settles it.
class SignInVeil {
  SignInVeil._(this._entry, this._key);

  final OverlayEntry _entry;
  final GlobalKey<_VeilState> _key;
  bool _removed = false;

  /// Lays the veil over everything in [context]'s root overlay, fading in.
  static SignInVeil show(
    BuildContext context, {
    required String method,
    Brightness? brightness,
  }) {
    final GlobalKey<_VeilState> key = GlobalKey<_VeilState>();
    final ThemeData? theme = brightness == null
        ? null
        : buildAstutoTheme(brightness);
    final OverlayEntry entry = OverlayEntry(
      builder: (_) {
        final Widget veil = SignInVeilView(key: key, method: method);
        return theme == null ? veil : Theme(data: theme, child: veil);
      },
    );
    Overlay.of(context, rootOverlay: true).insert(entry);
    return SignInVeil._(entry, key);
  }

  /// The sign-in worked: the check, the haptic, a beat to see it, and out.
  Future<void> succeed() async {
    await _key.currentState?.succeed();
    await dismiss();
  }

  /// Fades the veil away, back to whatever is under it.
  Future<void> dismiss() async {
    if (_removed) return;
    await _key.currentState?.fadeOut();
    if (_removed) return;
    _removed = true;
    _entry.remove();
    _entry.dispose();
  }
}

/// The veil itself. Public so a test or a screenshot can lay it out in
/// either [phase] without running a sign-in.
class SignInVeilView extends StatefulWidget {
  const SignInVeilView({
    super.key,
    required this.method,
    this.phase = SignInVeilPhase.waiting,
  });

  final String method;
  final SignInVeilPhase phase;

  @override
  State<SignInVeilView> createState() => _VeilState();
}

class _VeilState extends State<SignInVeilView> with TickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    reverseDuration: const Duration(milliseconds: 220),
  );
  late final AnimationController _check = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    value: widget.phase == SignInVeilPhase.done ? 1 : 0,
  );

  late SignInVeilPhase _phase = widget.phase;

  bool get _still => MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    _fade.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_still) _fade.value = _fade.value == 0 ? 1 : _fade.value;
  }

  Future<void> succeed() async {
    if (!mounted) return;
    setState(() => _phase = SignInVeilPhase.done);
    HapticFeedback.lightImpact();
    SemanticsService.sendAnnouncement(
      View.of(context),
      context.l10n.signInVeilDone,
      Directionality.of(context),
    );
    if (_still) {
      _check.value = 1;
    } else {
      await _check.forward().orCancel.catchError((_) {});
    }
    // A beat to see it: the reader should feel the moment, not wait on it.
    await _hold(Duration(milliseconds: _still ? 350 : 520));
  }

  Future<void> _hold(Duration d) async {
    if (!mounted) return;
    final AnimationController hold = AnimationController(
      vsync: this,
      duration: d,
    );
    try {
      await hold.forward().orCancel;
    } on TickerCanceled {
      // Gone already.
    } finally {
      hold.dispose();
    }
  }

  Future<void> fadeOut() async {
    if (!mounted) return;
    if (_still) {
      _fade.value = 0;
      return;
    }
    await _fade.reverse().orCancel.catchError((_) {});
  }

  @override
  void dispose() {
    _fade.dispose();
    _check.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    final bool done = _phase == SignInVeilPhase.done;
    final String title = done
        ? l.signInVeilDone
        : l.signingInWithMethod(widget.method);
    return FadeTransition(
      opacity: CurvedAnimation(parent: _fade, curve: Curves.easeOutCubic),
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          key: const ValueKey('sign-in-veil'),
          fit: StackFit.expand,
          children: [
            // The screen behind, softened and washed in its own ground: a
            // veil, not a curtain. Taps stop here while it is up.
            ModalBarrier(dismissible: false, color: Colors.transparent),
            IgnorePointer(
              child: ClipRect(
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: ColoredBox(
                    color: p.surface.withValues(alpha: p.isDark ? 0.3 : 0.5),
                  ),
                ),
              ),
            ),
            Center(
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.94, end: 1).animate(
                  CurvedAnimation(parent: _fade, curve: Curves.easeOutBack),
                ),
                child: Semantics(
                  liveRegion: true,
                  label: title,
                  excludeSemantics: true,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints.tightFor(width: 280),
                    child: LiquidGlass(
                      radius: 30,
                      strength: 1.6,
                      solid: BoxDecoration(
                        color: p.surfaceRaised,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: p.line),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: p.isDark ? 0.4 : 0.1,
                            ),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(28, 30, 28, 26),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 96,
                              height: 96,
                              child: _Emblem(check: _check, done: done),
                            ),
                            const SizedBox(height: 18),
                            AnimatedSwitcher(
                              duration: Duration(
                                milliseconds: _still ? 0 : 240,
                              ),
                              child: Text(
                                title,
                                key: ValueKey(title),
                                textAlign: TextAlign.center,
                                style: AppText.display(
                                  size: 20,
                                  weight: FontWeight.w600,
                                  spacing: -0.4,
                                  height: 1.2,
                                  color: p.ink,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l.signInVeilLine,
                              textAlign: TextAlign.center,
                              style: AppText.body(
                                size: 13.5,
                                height: 1.35,
                                color: p.inkMuted,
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
      ),
    );
  }
}

/// The mark breathing in a halo of light while it waits; the check that
/// takes its place when it is done.
class _Emblem extends StatelessWidget {
  const _Emblem({required this.check, required this.done});

  final Animation<double> check;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    const Color light = Color(0xFF7A5CFF);
    return AmbientLoop(
      period: const Duration(milliseconds: 1800),
      builder: (context, t) {
        final double breath = done ? 0.5 : Curves.easeInOut.transform(t);
        return AnimatedBuilder(
          animation: check,
          builder: (context, _) {
            final double c = Curves.easeOutBack.transform(check.value);
            final double fade = check.value.clamp(0.0, 1.0);
            return Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 82 + 14 * breath,
                  height: 82 + 14 * breath,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        (done ? const Color(0xFF00B083) : light).withValues(
                          alpha: (p.isDark ? 0.34 : 0.22) * (1 - breath * 0.4),
                        ),
                        light.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
                Opacity(
                  opacity: 1 - fade,
                  child: Transform.scale(
                    scale: 0.96 + 0.06 * breath,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: const ExcludeSemantics(child: BrandMark(size: 60)),
                    ),
                  ),
                ),
                if (fade > 0)
                  Transform.scale(
                    scale: 0.6 + 0.4 * c,
                    child: Opacity(
                      opacity: fade,
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: p.inverse,
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          size: 34,
                          color: p.onInverse,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}
