// The docked small player, as Apple Music has it: a slim capsule of glass
// floating just over the tab bar and exactly as wide, the art, what is
// playing and where from, play and pause, fifteen seconds on, and a
// hairline along its foot that fills. Swiped down it stops; a tap opens
// the whole player. Shared by the voice (lessons, stories) and the books.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart' show SpringDescription, SpringSimulation;
import 'package:flutter/rendering.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';

import '../widgets/play_wait.dart';
import '../books/player_room.dart' show BookPlayerRoom;
import '../l10n/l10n.dart';
import '../remote/knobs.dart';
import '../theme.dart';
import '../widgets/hand_glass.dart' show appleGlass;
import '../books/dock_foot.dart' show DockFoot;
import 'voice.dart';

/// How solid the small player's glass is, in hundredths (`dock.solid`): the
/// lower, the more of the page shows through it, blurred.
const RemoteNumber kDockSolid = RemoteNumber(
  'dock.solid',
  fallback: 66,
  min: 40,
  max: 100,
);

/// Where the docked players sit and how much room they take.
abstract final class MiniDock {
  /// The capsule's height, before the reader's text size grows it.
  static const double height = 56;

  /// The gap between the capsule and the tab bar, and between two capsules.
  static const double gap = 8;

  /// The capsule's sides: the tab bar's own, so the two line up.
  static double side() => appleGlass ? 22 : 18;

  /// The capsule's foot, from the screen's bottom edge: [gap] over the tab
  /// bar on the tabs (Apple's bar, set low; or the solid one), at the foot
  /// of any other page.
  static double bottom(BuildContext context, {required bool onTabs}) {
    final double foot = MediaQuery.paddingOf(context).bottom;
    if (!onTabs) return foot + gap;
    return barTop(foot) + gap;
  }

  /// The capsule's height as laid out, grown with the reader's text size.
  static double heightOf(BuildContext context) =>
      height * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4);

  /// Apple's bar: the glass's height, and the room the plugin's platform
  /// view keeps above it for the glass's glow (native_liquid_glass's
  /// _kGlassEffectOverflow). The system may draw its pill and lens into
  /// that room, so a capsule stays clear of the whole frame, as Apple
  /// Music's sits clear of its bar.
  static const double appleBarHeight = 64;
  static const double appleBarOverflow = 20;

  /// The solid bar's height, where there is no system glass.
  static const double solidBarHeight = 62;

  /// The space under Apple's bar, from the screen's bottom edge.
  static double appleBarFoot(double foot) => foot > 20 ? foot - 12 : 12;

  /// The solid bar's space under it.
  static double solidBarFoot(double foot) => foot + 8;

  /// The top of the tab bar, from the screen's bottom edge: where a capsule
  /// on the tabs starts [gap] above. main.dart lays the bar out with the
  /// same numbers.
  ///
  /// Apple's bar: its frame is [appleBarFoot] up to [appleBarHeight] and
  /// [appleBarOverflow] over it, and the system draws the glass's top edge
  /// about three points under the frame's (the owner's iPhone, 390 by 844:
  /// glass from 103 points over the bottom edge, frame to 106). Twelve
  /// under it, as this was, put the capsule's foot on the glass.
  static double barTop(double foot) => appleGlass
      ? appleBarFoot(foot) + appleBarHeight + appleBarOverflow - 3
      : solidBarFoot(foot) + solidBarHeight;

  /// Whether the voice's capsule is up, for the room pages keep under it.
  static final ValueNotifier<bool> voiceShown = () {
    final VoicePlayer v = VoicePlayer.instance;
    final ValueNotifier<bool> n = ValueNotifier<bool>(v.miniShown);
    v.addListener(() => n.value = v.miniShown);
    return n;
  }();
}

/// The room the voice's capsule takes at the foot of a page: none while it
/// is down. Pages that ask are built again as it comes and goes.
double voiceDockRoom(BuildContext context) {
  // In the page's padding already (DockFoot).
  if (DockFoot.given(context)) return 0;
  context.dependOnInheritedWidgetOfExactType<VoiceDockScope>();
  return MiniDock.voiceShown.value
      ? MiniDock.heightOf(context) + MiniDock.gap
      : 0;
}

/// What [voiceDockRoom] listens to; put over the navigator by the host.
class VoiceDockScope extends InheritedNotifier<ValueNotifier<bool>> {
  VoiceDockScope({super.key, required super.child})
    : super(notifier: MiniDock.voiceShown);
}

/// The capsule itself. Knows nothing of what plays: it is handed the art,
/// the words, the state and what each control does.
class MiniDockCapsule extends StatelessWidget {
  const MiniDockCapsule({
    super.key,
    required this.dismissKey,
    required this.art,
    required this.title,
    required this.subtitle,
    required this.playing,
    required this.progress,
    required this.accent,
    required this.onToggle,
    required this.onClose,
    this.loading = false,
    this.onForward,
    this.onOpen,
    this.openKey,
    this.playKey,
    this.forwardKey,
    this.openHint,
  });

  final Key dismissKey;
  final Widget art;
  final String title;
  final String subtitle;
  final bool playing;
  final bool loading;
  final double progress;
  final Color accent;
  final VoidCallback onToggle;
  final VoidCallback onClose;
  final VoidCallback? onForward;
  final VoidCallback? onOpen;
  final Key? openKey, playKey, forwardKey;
  final String? openHint;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final bool dark = p.isDark;
    final l = context.l10n;
    final double scale = MediaQuery.textScalerOf(context)
        .scale(1)
        .clamp(1, 1.4);
    final double h = MiniDock.height * scale;
    // Asked for high contrast, no page shows through.
    final double solid = MediaQuery.highContrastOf(context)
        ? 1
        : kDockSolid.value / 100;
    final Color ink = p.ink;
    final Color secondary = dark
        ? Colors.white.withValues(alpha: 0.55)
        : Colors.black.withValues(alpha: 0.50);
    // The tab bar's own corners, so the two read as one family.
    final BorderRadius br = BorderRadius.circular(appleGlass ? h / 2 : 26);

    final Widget row = Row(
      children: [
        Expanded(
          child: Semantics(
            button: onOpen != null,
            hint: openHint,
            child: GestureDetector(
              key: openKey,
              behavior: HitTestBehavior.opaque,
              onTap: onOpen,
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: SizedBox.square(
                      dimension: 40,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: art,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(
                            size: 15,
                            weight: FontWeight.w600,
                            height: 1.15,
                            color: ink,
                          ).copyWith(letterSpacing: -0.2),
                        ),
                        if (subtitle.isNotEmpty)
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(
                              size: 13,
                              weight: FontWeight.w400,
                              height: 1.2,
                              color: secondary,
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
        _Tap(
          key: playKey,
          label: playing ? l.summaryPause : l.videoPlay,
          onTap: onToggle,
          child: loading
              ? PlayWait(size: 30, color: ink)
              : Icon(
                  playing
                      ? CupertinoIcons.pause_fill
                      : CupertinoIcons.play_fill,
                  size: 24,
                  color: ink,
                ),
        ),
        if (onForward != null)
          _Tap(
            key: forwardKey,
            label: '+15s',
            onTap: onForward!,
            child: Icon(CupertinoIcons.goforward_15, size: 23, color: ink),
          ),
      ],
    );

    // Swiped away to either side, it stops and goes, as Apple Music's and
    // Podcasts' do. Pulled down it follows the finger, and let go far
    // enough or with a flick it carries on down off the screen at the speed
    // it was thrown, and only then stops; short of that it springs back.
    // Held, a menu with Close.
    return Dismissible(
      key: ValueKey(('side', dismissKey)),
      direction: DismissDirection.horizontal,
      onDismissed: (_) {
        HapticFeedback.lightImpact();
        onClose();
      },
      child: DownToClose(
        key: dismissKey,
        onClose: onClose,
        builder: (context, leave) => GestureDetector(
          onLongPressStart: (d) => _menu(context, d.globalPosition, leave),
          child: Semantics(
            container: true,
            label: '$title, $subtitle',
            customSemanticsActions: {
              CustomSemanticsAction(label: l.closeLabel): onClose,
            },
            child: Container(
              height: h,
              decoration: BoxDecoration(
                borderRadius: br,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: dark ? 0.35 : 0.10),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: br,
                child: BackdropFilter(
                  // Blurred, and its colours a little richer, as Apple's
                  // glass takes on what passes under it.
                  filter: ui.ImageFilter.compose(
                    outer: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                    inner: const ColorFilter.matrix(<double>[
                      1.35, -0.25, -0.10, 0, 0, //
                      -0.11, 1.21, -0.10, 0, 0, //
                      -0.11, -0.25, 1.36, 0, 0, //
                      0, 0, 0, 1, 0,
                    ]),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: br,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: dark
                            ? [
                                const Color(0xFF2C2C2E)
                                    .withValues(alpha: solid),
                                const Color(
                                  0xFF1C1C1E,
                                ).withValues(alpha: math.min(1, solid + 0.04)),
                              ]
                            : [
                                Colors.white.withValues(
                                  alpha: math.min(1, solid + 0.04),
                                ),
                                const Color(0xFFF6F6F8)
                                    .withValues(alpha: solid),
                              ],
                      ),
                    ),
                    child: CustomPaint(
                      // The edge catches the light, as the tab bar's does.
                      foregroundPainter: GlassRim(
                        radius: br.topLeft.x,
                        light: dark ? 0.55 : 1,
                        paper: !dark,
                      ),
                      child: Stack(
                        children: [
                          Padding(
                            padding: EdgeInsets.fromLTRB((h - 40) / 2, 0, 6, 0),
                            child: row,
                          ),
                          // The hairline: inside the capsule, clear of its
                          // rounded ends.
                          Positioned(
                            left: h / 2,
                            right: h / 2,
                            bottom: 3,
                            height: 1.5,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(1),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  ColoredBox(
                                    color: dark
                                        ? Colors.white.withValues(alpha: 0.10)
                                        : Colors.black.withValues(alpha: 0.07),
                                  ),
                                  FractionallySizedBox(
                                    alignment: Alignment.centerLeft,
                                    widthFactor: progress.clamp(0.0, 1.0),
                                    child: ColoredBox(
                                      color: dark
                                          ? Colors.white.withValues(alpha: 0.85)
                                          : Colors.black.withValues(
                                              alpha: 0.72,
                                            ),
                                    ),
                                  ),
                                ],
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
        ),
      ),
    );
  }

  /// Held: a small menu by the finger with Close, as a long press on
  /// Apple Music's player offers. Opened on the app's navigator, since the
  /// capsule sits above it.
  Future<void> _menu(
    BuildContext context,
    Offset at,
    VoidCallback leave,
  ) async {
    final BuildContext? under = BookPlayerRoom.navigator.currentContext;
    final RenderObject? room = BookPlayerRoom
        .navigator
        .currentState
        ?.overlay
        ?.context
        .findRenderObject();
    if (under == null || room is! RenderBox) return;
    HapticFeedback.mediumImpact();
    final l = context.l10n;
    // Laid in the navigator's own room: on a tablet, the column in the middle.
    final Offset here = room.globalToLocal(at);
    final bool? close = await showMenu<bool>(
      context: under,
      position: RelativeRect.fromLTRB(
        here.dx,
        here.dy - 56,
        room.size.width - here.dx,
        room.size.height - here.dy,
      ),
      items: [
        PopupMenuItem<bool>(
          key: const ValueKey('mini-dock-close'),
          value: true,
          child: Row(
            children: [
              const Icon(CupertinoIcons.xmark, size: 18),
              const SizedBox(width: 10),
              Text(l.closeLabel),
            ],
          ),
        ),
      ],
    );
    if (close == true) {
      HapticFeedback.lightImpact();
      // Down and away, as a swipe sends it, rather than gone in a frame.
      leave();
    }
  }
}

/// Lets its child be pulled down and thrown off the foot of the screen.
///
/// The child follows the finger down (and gives only a little upward). Let
/// go past a third of its height, or flicked down, it carries on at the
/// speed it was let go with, easing out, until it is wholly under the
/// screen's foot, fading as it goes; then [onClose] is called, once. Let
/// go short of that, it springs back to its place without overshooting.
///
/// [builder] is handed a `leave` that sends it down the same way without a
/// finger, for a Close picked from a menu. For a reader who asked for less
/// motion it goes at once.
class DownToClose extends StatefulWidget {
  const DownToClose({super.key, required this.onClose, required this.builder});

  final VoidCallback onClose;
  final Widget Function(BuildContext context, VoidCallback leave) builder;

  /// A flick down at least this fast, in logical pixels a second, sends it
  /// whatever the distance.
  static const double flick = 550;

  @override
  State<DownToClose> createState() => _DownToCloseState();
}

class _DownToCloseState extends State<DownToClose>
    with SingleTickerProviderStateMixin {
  /// How far down it is, in logical pixels.
  late final AnimationController _y = AnimationController.unbounded(
    vsync: this,
  );

  bool _leaving = false;
  bool _closed = false;

  @override
  void dispose() {
    _y.dispose();
    super.dispose();
  }

  /// From where it stands to wholly under the foot of the screen.
  double _offScreen() {
    final RenderObject? box = context.findRenderObject();
    final double screen = MediaQuery.sizeOf(context).height;
    if (box is! RenderBox || !box.hasSize) return screen;
    final double top = box.localToGlobal(Offset.zero).dy - _y.value;
    return math.max(screen - top, box.size.height) + 8;
  }

  double _height() {
    final RenderObject? box = context.findRenderObject();
    return box is RenderBox && box.hasSize ? box.size.height : 56;
  }

  void _drag(DragUpdateDetails d) {
    if (_leaving) return;
    _y.stop();
    final double next = _y.value + d.delta.dy;
    // Down as far as it is pulled; up only a little, and stiffly.
    _y.value = next >= 0 ? next : math.max(next * 0.5, -10);
  }

  void _end(DragEndDetails d) {
    if (_leaving) return;
    final double v = d.velocity.pixelsPerSecond.dy;
    final bool away =
        v > DownToClose.flick || (_y.value > _height() / 3 && v > -200);
    if (away) {
      HapticFeedback.lightImpact();
      _leave(velocity: v);
    } else {
      // Back, critically damped: carried by the throw, never past home.
      _y.animateWith(
        SpringSimulation(
          SpringDescription.withDampingRatio(mass: 1, stiffness: 420, ratio: 1),
          _y.value,
          0,
          v,
        ),
      );
    }
  }

  /// Down off the screen, then closed.
  Future<void> _leave({double velocity = 0}) async {
    if (_leaving) return;
    _leaving = true;
    if (!MediaQuery.disableAnimationsOf(context)) {
      final double to = _offScreen();
      final double left = math.max(0, to - _y.value);
      // Eased out from the speed it was let go with: an ease-out cubic
      // starts at three times its average speed, so the time is the one
      // that makes its first speed the finger's, held between a fast
      // flick's and an unhurried close's.
      final double speed = math.max(velocity, 700);
      final int ms = (3 * left / speed * 1000).clamp(220, 420).round();
      await _y.animateTo(
        to,
        duration: Duration(milliseconds: ms),
        curve: Curves.easeOutCubic,
      );
    }
    if (!mounted || _closed) return;
    _closed = true;
    widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget child = widget.builder(context, () => _leave());
    return GestureDetector(
      onVerticalDragUpdate: _drag,
      onVerticalDragEnd: _end,
      child: AnimatedBuilder(
        animation: _y,
        builder: (context, child) {
          final double y = _y.value;
          // Whole while it is held and as it sets off; only on the last of
          // its way, going under the tab bar and the screen's edge, does
          // it fade, so it reads as carried away rather than switched off.
          final double far = y <= 0 ? 0 : (y / _offScreen()).clamp(0.0, 1.0);
          return Opacity(
            opacity: 1 - 0.7 * far * far,
            child: Transform.translate(offset: Offset(0, y), child: child),
          );
        },
        child: child,
      ),
    );
  }
}

/// A round control that gives under the finger, unless motion is reduced.
class _Tap extends StatefulWidget {
  const _Tap({
    super.key,
    required this.label,
    required this.onTap,
    required this.child,
  });
  final String label;
  final VoidCallback onTap;
  final Widget child;

  @override
  State<_Tap> createState() => _TapState();
}

class _TapState extends State<_Tap> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final bool still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onTap();
        },
        child: AnimatedScale(
          scale: _down && !still ? 0.84 : 1,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          child: SizedBox.square(
            dimension: 44,
            child: Center(child: ExcludeSemantics(child: widget.child)),
          ),
        ),
      ),
    );
  }
}

/// The edge of hand-drawn glass: a sheen inside along the top, and a rim
/// bright where the light falls (top left, a little bottom right) and all
/// but gone between.
class GlassRim extends CustomPainter {
  const GlassRim({required this.radius, this.light = 1, this.paper = false});
  final double radius;

  /// How bright the rim and sheen are: 1 for glass over a dark wash.
  final double light;

  /// Glass over paper: the rim is drawn as a faint dark line under the
  /// light one, so it holds against a light page.
  final bool paper;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = Offset.zero & size;
    final RRect rr = RRect.fromRectAndRadius(
      r.deflate(0.5),
      Radius.circular(math.min(radius, size.shortestSide / 2)),
    );
    canvas.save();
    canvas.clipRRect(rr);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height * 0.5),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.10 * light),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.5)),
    );
    canvas.restore();
    if (paper) {
      canvas.drawRRect(
        rr,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5
          ..color = Colors.black.withValues(alpha: 0.08),
      );
    }
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.42 * light),
            Colors.white.withValues(alpha: 0.08 * light),
            Colors.white.withValues(alpha: 0.05 * light),
            Colors.white.withValues(alpha: 0.22 * light),
          ],
          stops: const [0, 0.35, 0.65, 1],
        ).createShader(r),
    );
  }

  @override
  bool shouldRepaint(GlassRim old) =>
      old.radius != radius || old.light != light || old.paper != paper;
}
