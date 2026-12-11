/// A lesson heard, as the reader meets it, measured against Apple Music's
/// Now Playing, Spotify and 4books: a small glass player floating just
/// above the tab bar on every tab while a lesson plays (the course's cover,
/// the title running along if it is long, the course, play and pause, a
/// hairline along its foot in the subject's colour that fills; swiped down
/// or crossed out, it stops), a tap from the whole "Now playing" (the cover
/// large over a slow, breathing wash of its own colours, a bar that thickens
/// under the finger and shows the time, fifteen seconds back and on, speed,
/// a sleep timer, the output, and the course's lessons still to come, which
/// follow on their own), and "Continue listening", which picks a lesson up
/// where it was left.
///
/// The small player never covers a card: like the book's
/// (lib/books/book_player_view.dart) it steps aside while Today's deck is
/// on the table, while a screen of cards is open, and under any sheet or
/// dialog ([BookPlayerRoom]).
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../books/book_player.dart' show BookPlayer;
import '../books/book_player_view.dart' show MiniBookPlayer;
import '../books/player_room.dart';
import '../theme.dart';
import 'cover.dart';
import 'courses.dart';
import 'voice.dart';

export 'cover.dart' show CourseCover, CoverSpec;

/// Whether the player's slow motions run (the breathing wash, a long title
/// running along). Off in the tests and the screenshots, which settle; off
/// too when the reader has asked the phone for less motion.
abstract final class VoiceMotion {
  static bool enabled = true;

  static bool of(BuildContext context) =>
      enabled && !MediaQuery.disableAnimationsOf(context);
}

/// `1×`, `0.8×`, `1.25×`.
String speedLabel(double s) {
  final String n = s == s.roundToDouble()
      ? s.toStringAsFixed(0)
      : s.toString().replaceFirst(RegExp(r'0+$'), '');
  return '$n×';
}

String voiceTime(Duration d) {
  final int s = d.inSeconds.abs();
  final String t = '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  return d.isNegative ? '-$t' : t;
}

TextStyle _tabular(TextStyle s) =>
    s.copyWith(fontFeatures: const [ui.FontFeature.tabularFigures()]);

/// Fifteen seconds back or on, as the system draws it.
class Skip15Icon extends StatelessWidget {
  const Skip15Icon({
    super.key,
    required this.forward,
    required this.size,
    required this.color,
  });
  final bool forward;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Icon(
    forward ? CupertinoIcons.goforward_15 : CupertinoIcons.gobackward_15,
    size: size,
    color: color,
  );
}

/// A control that gives under the finger: it shrinks a little while held,
/// springs back, and ticks.
class _Press extends StatefulWidget {
  const _Press({
    super.key,
    required this.label,
    required this.onTap,
    required this.child,
    this.scale = 0.86,
  });
  final String label;
  final VoidCallback? onTap;
  final Widget child;
  final double scale;

  @override
  State<_Press> createState() => _PressState();
}

class _PressState extends State<_Press> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: widget.label,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => _set(true),
      onTapCancel: () => _set(false),
      onTapUp: (_) => _set(false),
      onTap: widget.onTap == null
          ? null
          : () {
              HapticFeedback.lightImpact();
              widget.onTap!();
            },
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: Duration(milliseconds: _down ? 90 : 260),
        curve: _down ? Curves.easeOut : Curves.easeOutBack,
        child: AnimatedOpacity(
          opacity: _down ? 0.7 : 1,
          duration: const Duration(milliseconds: 120),
          child: widget.child,
        ),
      ),
    ),
  );
}

/// One line of text that runs along, slowly, when it is too long to fit,
/// and stops at its start between runs.
class _Marquee extends StatefulWidget {
  const _Marquee({required this.text, required this.style});
  final String text;
  final TextStyle style;

  @override
  State<_Marquee> createState() => _MarqueeState();
}

class _MarqueeState extends State<_Marquee>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool moves = VoiceMotion.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final TextPainter tp = TextPainter(
          text: TextSpan(text: widget.text, style: widget.style),
          textDirection: TextDirection.ltr,
          maxLines: 1,
          textScaler: MediaQuery.textScalerOf(context),
        )..layout();
        final double over = tp.width - box.maxWidth;
        if (over <= 0 || !moves) {
          if (_c.isAnimating) _c.stop();
          return Text(
            widget.text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: widget.style,
          );
        }
        const double gap = 36;
        final double run = tp.width + gap;
        final Duration d = Duration(milliseconds: (run * 32).round() + 2600);
        if (_c.duration != d || !_c.isAnimating) {
          _c
            ..duration = d
            ..repeat();
        }
        final double share = 2600 / d.inMilliseconds;
        return ShaderMask(
          shaderCallback: (r) => const LinearGradient(
            colors: [Colors.white, Colors.white, Colors.transparent],
            stops: [0, 0.88, 1],
          ).createShader(r),
          blendMode: BlendMode.dstIn,
          child: ClipRect(
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) {
                final double t = _c.value <= share
                    ? 0
                    : Curves.easeInOut.transform(
                        (_c.value - share) / (1 - share),
                      );
                return OverflowBox(
                  alignment: Alignment.centerLeft,
                  maxWidth: double.infinity,
                  child: Transform.translate(
                    offset: Offset(-run * t, 0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(widget.text, maxLines: 1, style: widget.style),
                        const SizedBox(width: gap),
                        Text(widget.text, maxLines: 1, style: widget.style),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

// ── Room on the pages ───────────────────────────────────────────────────

/// Whether the small player is showing (something loaded).
bool voiceMiniShown(VoicePlayer v) => v.current != null;

/// The room the small player takes at the foot of a page, so the page's
/// own last button stays clear of it: none while nothing plays.
class VoicePlayerRoom extends StatelessWidget {
  const VoicePlayerRoom({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: VoicePlayer.instance,
    builder: (context, _) => AnimatedSize(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      child: SizedBox(
        height: voiceMiniShown(VoicePlayer.instance)
            ? MiniVoicePlayer.height + 14
            : 0,
        width: double.infinity,
      ),
    ),
  );
}

// ── The small player, over every screen ─────────────────────────────────

/// Puts the small player over the app while a lesson plays: above the tab
/// bar on the tabs, at the foot of any other page; never over a card, a
/// sheet or a dialog. Sits above the navigator (MaterialApp's builder).
class VoicePlayerHost extends StatelessWidget {
  const VoicePlayerHost({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final VoicePlayer v = VoicePlayer.instance;
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(child: child),
        ListenableBuilder(
          listenable: v,
          builder: (context, _) => ListenableBuilder(
            // The rooms are listened to only while something plays: a
            // screen of cards says it has opened from its initState,
            // mid-build.
            listenable: voiceMiniShown(v)
                ? Listenable.merge([
                    v,
                    BookPlayer.current,
                    BookPlayerRoom.routes.revision,
                    BookPlayerRoom.todayDeck,
                    BookPlayerRoom.cards,
                  ])
                : Listenable.merge([v, BookPlayer.current]),
            builder: (context, _) {
              final bool shown = voiceMiniShown(v);
              final BookRoutes routes = BookPlayerRoom.routes;
              final bool onTabs = routes.pages <= 1;
              final bool hidden =
                  !shown ||
                  routes.popupOnTop ||
                  BookPlayerRoom.cards.value > 0 ||
                  (onTabs && BookPlayerRoom.todayDeck.value);
              final double foot = MediaQuery.paddingOf(context).bottom;
              // A book playing too keeps its own player where this one
              // would sit; this one goes just above it.
              final double book = BookPlayer.current.value == null
                  ? 0
                  : MiniBookPlayer.height + 8;
              return Positioned(
                left: 10,
                right: 10,
                // Above the floating tab bar on the tabs (its 58 points and
                // the gap under it), at the foot of any other page.
                bottom: foot + (onTabs ? 76 : 10) + book,
                child: Material(
                  type: MaterialType.transparency,
                  child: IgnorePointer(
                    ignoring: hidden,
                    child: AnimatedOpacity(
                      opacity: hidden ? 0 : 1,
                      duration: const Duration(milliseconds: 240),
                      child: AnimatedSlide(
                        offset: hidden ? const Offset(0, 1.3) : Offset.zero,
                        duration: const Duration(milliseconds: 420),
                        curve: hidden
                            ? Curves.easeInCubic
                            : Curves.easeOutQuint,
                        child: shown
                            ? MiniVoicePlayer(
                                onOpen: () {
                                  final BuildContext? under =
                                      BookPlayerRoom.navigator.currentContext;
                                  if (under != null) showNowPlaying(under);
                                },
                              )
                            : const SizedBox(height: MiniVoicePlayer.height),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Liquid glass: what is under it blurred and a little richer, a dark tint,
/// a highlight along its top edge.
class _Glass extends StatelessWidget {
  const _Glass({required this.radius, required this.child, this.tint});
  final double radius;
  final Widget child;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final BorderRadius br = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: br,
      child: BackdropFilter(
        filter: ui.ImageFilter.compose(
          outer: ui.ImageFilter.blur(sigmaX: 28, sigmaY: 28),
          inner: const ColorFilter.matrix(<double>[
            1.25, -0.18, -0.07, 0, 0, //
            -0.08, 1.15, -0.07, 0, 0, //
            -0.08, -0.18, 1.26, 0, 0, //
            0, 0, 0, 1, 0,
          ]),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: br,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.lerp(
                  const Color(0xFF2A2A30),
                  tint,
                  0.10,
                )!.withValues(alpha: 0.62),
                Color.lerp(
                  const Color(0xFF16161A),
                  tint,
                  0.06,
                )!.withValues(alpha: 0.72),
              ],
            ),
          ),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: br,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.11),
                width: 0.6,
              ),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.center,
                colors: [
                  Colors.white.withValues(alpha: 0.07),
                  Colors.white.withValues(alpha: 0),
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

/// The small player: the cover, the lesson (running along if it is long)
/// and its course, play and pause, a cross; a hairline along its foot in
/// the subject's colour that fills. Swiped down it stops; a tap anywhere
/// else opens "Now playing".
class MiniVoicePlayer extends StatelessWidget {
  const MiniVoicePlayer({super.key, this.onOpen});
  final VoidCallback? onOpen;

  static const double height = 64;

  @override
  Widget build(BuildContext context) {
    final VoicePlayer v = VoicePlayer.instance;
    return ListenableBuilder(
      listenable: v,
      builder: (context, _) {
        final CoverSpec cover = v.cover;
        final Color c = cover.color;
        final String course = v.course?.title ?? 'Astute';
        return Dismissible(
          key: ValueKey('mini-voice-${v.current}'),
          direction: DismissDirection.down,
          onDismissed: (_) {
            HapticFeedback.lightImpact();
            v.stop();
          },
          child: Semantics(
            container: true,
            label: '${v.title ?? 'Playing'}, $course',
            child: Container(
              key: const ValueKey('mini-voice-player'),
              height: height,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.45),
                    blurRadius: 30,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: _Glass(
                radius: 22,
                tint: c,
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 4, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              key: const ValueKey('mini-voice-open'),
                              behavior: HitTestBehavior.opaque,
                              onTap: onOpen,
                              child: Row(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.35,
                                          ),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: CourseCover(
                                      spec: cover,
                                      size: 48,
                                      radius: 10,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _Marquee(
                                          text: v.title ?? 'Playing',
                                          style: AppText.body(
                                            size: 14.5,
                                            weight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          course,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppText.body(
                                            size: 12.5,
                                            weight: FontWeight.w500,
                                            color: Colors.white.withValues(
                                              alpha: 0.58,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          _Press(
                            key: const ValueKey('mini-voice-play'),
                            label: v.playing ? 'Pause' : 'Play',
                            onTap: v.playing ? v.pause : v.resume,
                            child: SizedBox.square(
                              dimension: 44,
                              child: Center(
                                child: v.loading
                                    ? const SizedBox.square(
                                        dimension: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Icon(
                                        v.playing
                                            ? CupertinoIcons.pause_fill
                                            : CupertinoIcons.play_fill,
                                        size: 24,
                                        color: Colors.white,
                                      ),
                              ),
                            ),
                          ),
                          _Press(
                            key: const ValueKey('mini-voice-stop'),
                            label: 'Stop',
                            onTap: v.stop,
                            child: SizedBox.square(
                              dimension: 40,
                              child: Icon(
                                CupertinoIcons.xmark,
                                size: 17,
                                color: Colors.white.withValues(alpha: 0.5),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: _Hairline(share: v.progress, color: c),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Hairline extends StatelessWidget {
  const _Hairline({required this.share, required this.color});
  final double share;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 2,
    child: Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: Colors.white.withValues(alpha: 0.07)),
        FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: share.clamp(0.0, 1.0),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.7), blurRadius: 4),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

// ── Now playing ─────────────────────────────────────────────────────────

/// Opens "Now playing" over [context].
Future<void> showNowPlaying(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: false,
  backgroundColor: Colors.transparent,
  barrierColor: Colors.black.withValues(alpha: 0.55),
  builder: (_) => const NowPlayingSheet(),
);

/// Plays [lesson] of [course] and opens "Now playing".
Future<void> listenTo(BuildContext context, Course course, Lesson lesson) {
  unawaited(VoicePlayer.instance.playLesson(course, lesson));
  return showNowPlaying(context);
}

/// The wash behind "Now playing": the cover itself, enlarged and blurred
/// to a field of its own colours, turning and swelling slowly.
class _Wash extends StatefulWidget {
  const _Wash({required this.cover});
  final CoverSpec cover;

  @override
  State<_Wash> createState() => _WashState();
}

class _WashState extends State<_Wash> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (VoiceMotion.of(context)) {
      if (!_c.isAnimating) _c.repeat();
    } else if (_c.isAnimating) {
      _c.stop();
    }
    return LayoutBuilder(
      builder: (context, box) {
        final double side = math.max(box.maxWidth, box.maxHeight) * 1.25;
        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(color: Color(0xFF0B0B0D)),
              AnimatedBuilder(
                animation: _c,
                builder: (context, child) {
                  final double t = _c.value * 2 * math.pi;
                  return Transform.rotate(
                    angle: math.sin(t) * 0.12,
                    child: Transform.scale(
                      scale: 1.05 + 0.08 * math.sin(t * 2),
                      child: child,
                    ),
                  );
                },
                child: OverflowBox(
                  maxWidth: side,
                  maxHeight: side,
                  alignment: const Alignment(0, -0.6),
                  child: ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(
                      sigmaX: 70,
                      sigmaY: 70,
                      tileMode: TileMode.mirror,
                    ),
                    child: CourseCover(
                      spec: widget.cover,
                      size: side,
                      radius: 0,
                    ),
                  ),
                ),
              ),
              // Deep at the foot, where the list is read; lighter behind
              // the cover.
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.18),
                      Colors.black.withValues(alpha: 0.38),
                      Colors.black.withValues(alpha: 0.78),
                    ],
                    stops: const [0, 0.5, 1],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The whole player.
class NowPlayingSheet extends StatefulWidget {
  const NowPlayingSheet({super.key});

  @override
  State<NowPlayingSheet> createState() => _NowPlayingSheetState();
}

class _NowPlayingSheetState extends State<NowPlayingSheet> {
  Timer? _tick;
  final ScrollController _scroll = ScrollController();
  final GlobalKey _upNext = GlobalKey();

  @override
  void initState() {
    super.initState();
    // The sleep timer's minutes go down while the sheet is open.
    _tick = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted && VoicePlayer.instance.sleepAt != null) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _toUpNext() {
    final BuildContext? at = _upNext.currentContext;
    if (at == null) return;
    Scrollable.ensureVisible(
      at,
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final MediaQueryData mq = MediaQuery.of(context);
    final VoicePlayer v = VoicePlayer.instance;
    const Color ink = Colors.white;
    final Color soft = Colors.white.withValues(alpha: 0.62);
    return ListenableBuilder(
      listenable: v,
      builder: (context, _) {
        final CoverSpec cover = v.cover;
        final Course? course = v.course;
        final Lesson? lesson = v.lesson;
        final List<Lesson> upNext = course == null || lesson == null
            ? const []
            : upNextOf(course, lesson);
        final int index = course == null || lesson == null
            ? 0
            : course.lessons.indexWhere((l) => l.id == lesson.id) + 1;
        final double art = (mq.size.width - 64).clamp(200.0, 340.0);
        final Duration? left = v.sleepLeft;
        return Container(
          key: const ValueKey('now-playing'),
          height: mq.size.height - mq.padding.top - 6,
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned.fill(child: _Wash(cover: cover)),
              CustomScrollView(
                controller: _scroll,
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 7),
                          Center(
                            child: Container(
                              width: 36,
                              height: 5,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.32),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _Press(
                                key: const ValueKey('now-playing-close'),
                                label: 'Close',
                                onTap: () => Navigator.of(context).maybePop(),
                                child: const _GlassDot(
                                  icon: CupertinoIcons.chevron_down,
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  children: [
                                    Text(
                                      'PLAYING FROM COURSE',
                                      style: AppText.label(
                                        size: 9.5,
                                        spacing: 1.6,
                                        weight: FontWeight.w700,
                                        color: Colors.white.withValues(
                                          alpha: 0.55,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      course?.title ?? 'Astute',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppText.body(
                                        size: 13.5,
                                        weight: FontWeight.w700,
                                        color: ink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _Press(
                                label: 'Up next',
                                onTap: _toUpNext,
                                child: const _GlassDot(
                                  icon: CupertinoIcons.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),
                          Center(
                            child: AnimatedScale(
                              scale: v.playing ? 1 : 0.82,
                              duration: const Duration(milliseconds: 520),
                              curve: v.playing
                                  ? Curves.easeOutBack
                                  : Curves.easeOutCubic,
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: v.playing ? 0.5 : 0.3,
                                      ),
                                      blurRadius: v.playing ? 50 : 24,
                                      offset: Offset(0, v.playing ? 26 : 12),
                                    ),
                                  ],
                                ),
                                child: CourseCover(
                                  spec: cover,
                                  size: art,
                                  radius: 14,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 36),
                          Text(
                            v.title ?? 'Playing',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.display(
                              size: 25,
                              height: 1.12,
                              color: ink,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            course == null
                                ? 'Astute'
                                : 'Lesson $index of ${course.lessons.length}'
                                      ' · ${course.subject.name}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(
                              size: 15,
                              weight: FontWeight.w500,
                              color: soft,
                            ),
                          ),
                          const SizedBox(height: 22),
                          _Scrubber(v: v),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _Press(
                                key: const ValueKey('now-playing-back'),
                                label: 'Back 15 seconds',
                                onTap: () => v.skip(-VoicePlayer.skipBy),
                                child: const SizedBox.square(
                                  dimension: 60,
                                  child: Skip15Icon(
                                    forward: false,
                                    size: 34,
                                    color: ink,
                                  ),
                                ),
                              ),
                              _Press(
                                key: const ValueKey('now-playing-play'),
                                label: v.playing ? 'Pause' : 'Play',
                                scale: 0.8,
                                onTap: v.playing ? v.pause : v.resume,
                                child: SizedBox.square(
                                  dimension: 84,
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 180),
                                    transitionBuilder: (c, a) =>
                                        ScaleTransition(scale: a, child: c),
                                    child: Icon(
                                      v.playing
                                          ? CupertinoIcons.pause_fill
                                          : CupertinoIcons.play_fill,
                                      key: ValueKey(v.playing),
                                      size: 54,
                                      color: ink,
                                    ),
                                  ),
                                ),
                              ),
                              _Press(
                                key: const ValueKey('now-playing-forward'),
                                label: 'Forward 15 seconds',
                                onTap: () => v.skip(VoicePlayer.skipBy),
                                child: const SizedBox.square(
                                  dimension: 60,
                                  child: Skip15Icon(
                                    forward: true,
                                    size: 34,
                                    color: ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _Labelled(
                                key: const ValueKey('now-playing-speed'),
                                label: 'Speed',
                                onTap: () => v.setSpeed(v.nextSpeed),
                                top: Text(
                                  speedLabel(v.speed),
                                  style: _tabular(
                                    AppText.body(
                                      size: 17,
                                      weight: FontWeight.w700,
                                      color: v.speed == 1 ? soft : ink,
                                    ),
                                  ),
                                ),
                              ),
                              _Labelled(
                                key: const ValueKey('now-playing-sleep'),
                                label: v.sleepAtEnd
                                    ? 'End of lesson'
                                    : left != null
                                    ? '${(left.inSeconds / 60).ceil()} min'
                                    : 'Sleep',
                                lit: v.sleepAtEnd || left != null,
                                onTap: () => showSleepTimer(context),
                                top: Icon(
                                  v.sleepAtEnd || left != null
                                      ? CupertinoIcons.moon_zzz_fill
                                      : CupertinoIcons.moon_zzz,
                                  size: 21,
                                  color: v.sleepAtEnd || left != null
                                      ? ink
                                      : soft,
                                ),
                              ),
                              _Labelled(
                                label: 'iPhone',
                                onTap: () {},
                                top: Icon(
                                  Icons.airplay_rounded,
                                  size: 21,
                                  color: soft,
                                ),
                              ),
                              _Labelled(
                                label: 'Up next',
                                onTap: _toUpNext,
                                top: Icon(
                                  CupertinoIcons.list_bullet,
                                  size: 21,
                                  color: soft,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 40),
                          if (course != null && lesson != null)
                            Row(
                              key: _upNext,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        upNext.isEmpty
                                            ? 'Last lesson'
                                            : 'Up next',
                                        style: AppText.display(
                                          size: 22,
                                          color: ink,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        upNext.isEmpty
                                            ? 'The course ends here'
                                            : '${upNext.length} lessons · '
                                                  '${upNext.fold<int>(0, (s, l) => s + l.minutes)} min',
                                        style: AppText.body(
                                          size: 13,
                                          weight: FontWeight.w500,
                                          color: Colors.white.withValues(
                                            alpha: 0.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  'Autoplay',
                                  style: AppText.body(
                                    size: 13,
                                    weight: FontWeight.w600,
                                    color: soft,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Transform.scale(
                                  scale: 0.8,
                                  child: Switch.adaptive(
                                    key: const ValueKey('now-playing-auto'),
                                    value: v.autoContinue,
                                    activeTrackColor: cover.color,
                                    inactiveTrackColor: Colors.white.withValues(
                                      alpha: 0.16,
                                    ),
                                    thumbColor: const WidgetStatePropertyAll(
                                      Colors.white,
                                    ),
                                    trackOutlineColor:
                                        const WidgetStatePropertyAll(
                                          Colors.transparent,
                                        ),
                                    onChanged: v.setAutoContinue,
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),
                  if (course != null)
                    SliverList.builder(
                      itemCount: upNext.length,
                      itemBuilder: (context, i) => _UpNextRow(
                        course: course,
                        lesson: upNext[i],
                        number: index + i + 1,
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: SizedBox(height: mq.padding.bottom + 28),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A round glass button, for the sheet's corners.
class _GlassDot extends StatelessWidget {
  const _GlassDot({required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 38,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.12),
      shape: BoxShape.circle,
      border: Border.all(
        color: Colors.white.withValues(alpha: 0.1),
        width: 0.6,
      ),
    ),
    child: Icon(icon, size: 18, color: Colors.white),
  );
}

/// A control with its name under it: speed, sleep, output, up next.
class _Labelled extends StatelessWidget {
  const _Labelled({
    super.key,
    required this.label,
    required this.onTap,
    required this.top,
    this.lit = false,
  });
  final String label;
  final VoidCallback onTap;
  final Widget top;
  final bool lit;

  @override
  Widget build(BuildContext context) => _Press(
    label: label,
    onTap: onTap,
    child: SizedBox(
      width: 74,
      height: 52,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 24, child: Center(child: top)),
          const SizedBox(height: 5),
          Text(
            label,
            maxLines: 1,
            style: AppText.body(
              size: 11.5,
              weight: FontWeight.w600,
              color: Colors.white.withValues(alpha: lit ? 0.95 : 0.55),
            ),
          ),
        ],
      ),
    ),
  );
}

/// The bar to seek along: thin while heard, thicker under the finger, the
/// time it would go to in a bubble over it.
class _Scrubber extends StatefulWidget {
  const _Scrubber({required this.v});
  final VoicePlayer v;

  @override
  State<_Scrubber> createState() => _ScrubberState();
}

class _ScrubberState extends State<_Scrubber> {
  double? _drag;

  void _to(double x, double w) =>
      setState(() => _drag = (x / w).clamp(0.0, 1.0));

  void _end() {
    final double? d = _drag;
    if (d != null) widget.v.seekTo(d);
    setState(() => _drag = null);
  }

  @override
  Widget build(BuildContext context) {
    final VoicePlayer v = widget.v;
    final bool on = _drag != null;
    final double share = _drag ?? v.progress;
    final Duration at = on ? v.duration * share : v.position;
    final TextStyle time = _tabular(
      AppText.body(
        size: 12,
        weight: FontWeight.w600,
        color: Colors.white.withValues(alpha: on ? 0.85 : 0.5),
      ),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final double w = box.maxWidth;
        final bool can = v.duration > Duration.zero;
        return Column(
          children: [
            GestureDetector(
              key: const ValueKey('now-playing-seek'),
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: can
                  ? (d) {
                      HapticFeedback.selectionClick();
                      _to(d.localPosition.dx, w);
                    }
                  : null,
              onHorizontalDragUpdate: can
                  ? (d) => _to(d.localPosition.dx, w)
                  : null,
              onHorizontalDragEnd: can ? (_) => _end() : null,
              onTapDown: can ? (d) => _to(d.localPosition.dx, w) : null,
              onTapUp: can ? (_) => _end() : null,
              child: SizedBox(
                height: 30,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.centerLeft,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      height: on ? 11 : 5,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      height: on ? 11 : 5,
                      width: math.max(on ? 11 : 5, w * share),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: on ? 1 : 0.88),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    if (on)
                      Positioned(
                        left: (w * share - 32).clamp(0.0, w - 64),
                        bottom: 28,
                        child: Container(
                          width: 64,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Text(
                            voiceTime(at),
                            style: _tabular(
                              AppText.body(
                                size: 13,
                                weight: FontWeight.w700,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                Text(voiceTime(at), style: time),
                const Spacer(),
                Text(can ? voiceTime(at - v.duration) : '--:--', style: time),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _UpNextRow extends StatelessWidget {
  const _UpNextRow({
    required this.course,
    required this.lesson,
    required this.number,
  });
  final Course course;
  final Lesson lesson;
  final int number;

  @override
  Widget build(BuildContext context) {
    final Duration kept = VoiceMemory.instance.positionOf(lesson.id);
    return InkWell(
      key: ValueKey('up-next-${lesson.id}'),
      onTap: () {
        HapticFeedback.selectionClick();
        VoicePlayer.instance.playLesson(course, lesson);
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 8, 24, 8),
        child: Row(
          children: [
            Stack(
              children: [
                CourseCover(spec: CoverSpec.of(course), size: 48, radius: 8),
                Positioned(
                  right: 3,
                  bottom: 3,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '$number',
                      style: _tabular(
                        AppText.body(
                          size: 10.5,
                          weight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(
                      size: 15.5,
                      weight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Lesson $number · ${lesson.minutes} min'
                    '${kept > Duration.zero ? ' · started' : ''}',
                    style: AppText.body(
                      size: 12.5,
                      weight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              CupertinoIcons.play_fill,
              size: 16,
              color: Colors.white.withValues(alpha: 0.45),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Sleep timer ─────────────────────────────────────────────────────────

/// The sleep timer's choices: off, minutes, or the end of the lesson.
Future<void> showSleepTimer(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  barrierColor: Colors.black.withValues(alpha: 0.35),
  builder: (_) => const SleepTimerSheet(),
);

class SleepTimerSheet extends StatelessWidget {
  const SleepTimerSheet({super.key});

  static const List<int> minutes = [5, 10, 15, 30, 45, 60];

  @override
  Widget build(BuildContext context) {
    final VoicePlayer v = VoicePlayer.instance;
    final Color c = v.cover.color;
    return ListenableBuilder(
      listenable: v,
      builder: (context, _) {
        final Duration? left = v.sleepLeft;
        final bool off = left == null && !v.sleepAtEnd;
        void pick({Duration? after, bool atEnd = false}) {
          HapticFeedback.selectionClick();
          if (after == null && !atEnd) {
            v.cancelSleep();
          } else {
            v.setSleep(after: after, atEnd: atEnd);
          }
          Navigator.of(context).maybePop();
        }

        Widget tile(int m) {
          final bool on = left != null && v.sleepFor == Duration(minutes: m);
          return _Press(
            key: ValueKey('sleep-$m'),
            label: m == 60 ? '1 hour' : '$m minutes',
            scale: 0.94,
            onTap: () => pick(after: Duration(minutes: m)),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 84,
              decoration: BoxDecoration(
                color: on ? Colors.white : Colors.white.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withValues(alpha: on ? 0 : 0.08),
                  width: 0.6,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    m == 60 ? '1' : '$m',
                    style: AppText.display(
                      size: 30,
                      height: 1,
                      color: on ? Colors.black : Colors.white,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    m == 60 ? 'hour' : 'min',
                    style: AppText.body(
                      size: 12,
                      weight: FontWeight.w600,
                      color: on
                          ? Colors.black.withValues(alpha: 0.6)
                          : Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Container(
          key: const ValueKey('sleep-timer'),
          margin: EdgeInsets.fromLTRB(
            8,
            0,
            8,
            MediaQuery.paddingOf(context).bottom + 4,
          ),
          child: _Glass(
            radius: 34,
            tint: c,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.28),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Icon(
                        CupertinoIcons.moon_zzz_fill,
                        color: Colors.white.withValues(alpha: 0.9),
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Sleep timer',
                          style: AppText.display(size: 24, color: Colors.white),
                        ),
                      ),
                      if (!off)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            v.sleepAtEnd
                                ? 'At the end'
                                : 'Stops in ${voiceTime(left!)}',
                            style: _tabular(
                              AppText.body(
                                size: 12.5,
                                weight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'The voice fades out and stops; the lesson keeps your place.',
                    style: AppText.body(
                      size: 13.5,
                      weight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.55),
                    ),
                  ),
                  const SizedBox(height: 18),
                  for (int row = 0; row < 2; row++) ...[
                    Row(
                      children: [
                        for (int i = 0; i < 3; i++) ...[
                          if (i > 0) const SizedBox(width: 10),
                          Expanded(child: tile(minutes[row * 3 + i])),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                  _Press(
                    key: const ValueKey('sleep-end'),
                    label: 'End of this lesson',
                    scale: 0.97,
                    onTap: () => pick(atEnd: true),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 56,
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      decoration: BoxDecoration(
                        color: v.sleepAtEnd
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.white.withValues(
                            alpha: v.sleepAtEnd ? 0 : 0.08,
                          ),
                          width: 0.6,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            CupertinoIcons.flag_fill,
                            size: 17,
                            color: v.sleepAtEnd ? Colors.black : Colors.white,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'End of this lesson',
                            style: AppText.body(
                              size: 15.5,
                              weight: FontWeight.w700,
                              color: v.sleepAtEnd ? Colors.black : Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _Press(
                    key: const ValueKey('sleep-off'),
                    label: 'Off',
                    onTap: () => pick(),
                    child: SizedBox(
                      height: 44,
                      child: Center(
                        child: Text(
                          off ? 'Off' : 'Turn off',
                          style: AppText.body(
                            size: 15,
                            weight: FontWeight.w700,
                            color: Colors.white.withValues(
                              alpha: off ? 0.4 : 0.9,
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
        );
      },
    );
  }
}

// ── Continue listening ──────────────────────────────────────────────────

/// The lesson last heard, to pick up where it was left: the cover, title,
/// course, the minutes left, and a ring round the play button that shows
/// how far; play goes on from there and a tap opens "Now playing" too.
/// Nothing when there is none.
class ContinueListeningCard extends StatelessWidget {
  const ContinueListeningCard({super.key, this.onPlay});

  /// Told when the reader picks the lesson up (for measurement).
  final VoidCallback? onPlay;

  @override
  Widget build(BuildContext context) {
    final VoiceMemory memory = VoiceMemory.instance;
    memory.load();
    return ListenableBuilder(
      listenable: Listenable.merge([memory, VoicePlayer.instance]),
      builder: (context, _) {
        final ListenedLesson? last = memory.last;
        if (last == null) return const SizedBox.shrink();
        final Palette p = context.p;
        final VoicePlayer v = VoicePlayer.instance;
        final bool on = v.isOn(last.lesson.id);
        final CoverSpec cover = CoverSpec.of(last.course);
        final Color c = cover.color;
        final Duration at = on ? v.position : last.position;
        final Duration length = on && v.duration > Duration.zero
            ? v.duration
            : last.length;
        final double share = length.inMilliseconds == 0
            ? 0
            : (at.inMilliseconds / length.inMilliseconds).clamp(0.0, 1.0);
        final int minutesLeft = ((length - at).inSeconds / 60).ceil().clamp(
          1,
          999,
        );
        final int index =
            last.course.lessons.indexWhere((l) => l.id == last.lesson.id) + 1;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color.lerp(p.surfaceRaised, c, 0.2)!,
                  Color.lerp(p.surfaceRaised, c, 0.05)!,
                ],
              ),
              border: Border.all(color: c.withValues(alpha: 0.22), width: 0.8),
            ),
            child: Material(
              type: MaterialType.transparency,
              borderRadius: BorderRadius.circular(22),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: const ValueKey('continue-listening'),
                onTap: () {
                  onPlay?.call();
                  listenTo(context, last.course, last.lesson);
                },
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.4),
                              blurRadius: 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: CourseCover(spec: cover, size: 92, radius: 12),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  CupertinoIcons.headphones,
                                  size: 13,
                                  color: c,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'CONTINUE LISTENING',
                                  style: AppText.label(
                                    size: 10,
                                    spacing: 1.3,
                                    weight: FontWeight.w700,
                                    color: c,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              last.lesson.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.display(
                                size: 18,
                                height: 1.15,
                                color: p.ink,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Lesson $index · ${last.course.title}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.body(
                                size: 12.5,
                                weight: FontWeight.w500,
                                color: p.ink.withValues(alpha: 0.56),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '$minutesLeft min left',
                              style: _tabular(
                                AppText.body(
                                  size: 12.5,
                                  weight: FontWeight.w700,
                                  color: p.ink.withValues(alpha: 0.85),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      _Press(
                        key: const ValueKey('continue-listening-play'),
                        label: on && v.playing ? 'Pause' : 'Play',
                        onTap: () {
                          if (on && v.playing) {
                            v.pause();
                          } else {
                            onPlay?.call();
                            v.playLesson(last.course, last.lesson);
                          }
                        },
                        child: SizedBox.square(
                          dimension: 54,
                          child: CustomPaint(
                            painter: _Ring(
                              share: share,
                              color: c,
                              track: p.ink.withValues(alpha: 0.12),
                            ),
                            child: Center(
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: p.ink,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  on && v.playing
                                      ? CupertinoIcons.pause_fill
                                      : CupertinoIcons.play_fill,
                                  size: 19,
                                  color: p.surface,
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
        );
      },
    );
  }
}

class _Ring extends CustomPainter {
  _Ring({required this.share, required this.color, required this.track});
  final double share;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const double w = 3;
    final Rect r = (Offset.zero & size).deflate(w / 2);
    canvas.drawArc(
      r,
      0,
      2 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..color = track,
    );
    canvas.drawArc(
      r,
      -math.pi / 2,
      2 * math.pi * share,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_Ring old) => old.share != share || old.color != color;
}
