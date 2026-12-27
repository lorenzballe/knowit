/// A lesson heard, as the reader meets it, measured against Apple Music's
/// Now Playing, Spotify and 4books: a small glass player floating just
/// above the tab bar on every tab while a lesson plays (the course's cover,
/// the title running along if it is long, the course, play and pause, a
/// hairline along its foot in the subject's colour that fills; swiped down
/// or crossed out, it stops), a tap from the whole "Now playing" (the cover
/// large over a slow, breathing wash of its own colours, a bar that thickens
/// under the finger and shows the time, fifteen seconds back and on, speed,
/// a sleep timer, previous and next, and a queue to open in place of the
/// cover, "Playing next", to reorder and trim by hand), "Play all" for a
/// course, and "Continue listening", which picks a lesson up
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

import '../widgets/play_wait.dart';
import '../books/dock_foot.dart' show DockFoot;
import '../books/book_player.dart' show BookPlayer;
import '../books/player_room.dart';
import '../theme.dart';
import 'cover.dart';
import 'listen_controls.dart';
import 'mini_dock.dart';
import 'courses.dart';
import 'voice.dart';
import 'voice_limit_sheet.dart' show showVoiceNotice;
import '../state/app_state.dart' show AppState;
import '../data/subject_icons.dart' show kSubjectIcons;
import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../widgets/news/news_parts.dart' show NewsDesk, newsAgo;
import '../widgets/subject_icon.dart' show SubjectIcon;
import '../widgets/hand_glass.dart' show appleGlass;
import '../widgets/screen_top.dart';

import 'package:native_liquid_glass/native_liquid_glass.dart'
    show
        LiquidGlassConfig,
        LiquidGlassContainer,
        LiquidGlassEffect,
        LiquidGlassEffectShape;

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
class PlayerPress extends StatefulWidget {
  const PlayerPress({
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
  State<PlayerPress> createState() => _PlayerPressState();
}

class _PlayerPressState extends State<PlayerPress> {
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
        // With less motion asked for, the press is only the dimming.
        scale: _down && !MediaQuery.disableAnimationsOf(context)
            ? widget.scale
            : 1,
        duration: Duration(milliseconds: _down ? 90 : 260),
        curve: _down ? Curves.easeOut : Curves.easeOutCubic,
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
bool voiceMiniShown(VoicePlayer v) => v.miniShown;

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
        height: voiceMiniShown(VoicePlayer.instance) && !DockFoot.given(context)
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
  const VoicePlayerHost({super.key, required this.child, this.app});
  final Widget child;

  /// The app, for the limit sheet's way to Astute+.
  final AppState? app;

  @override
  Widget build(BuildContext context) {
    final VoicePlayer v = VoicePlayer.instance;
    return _VoiceNotices(app: app, child: _dock(context, v));
  }

  Widget _dock(BuildContext context, VoicePlayer v) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(child: VoiceDockScope(child: child)),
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
                    BookPlayerRoom.footTaken,
                  ])
                : Listenable.merge([v, BookPlayer.current]),
            builder: (context, _) {
              final bool shown = voiceMiniShown(v);
              final BookRoutes routes = BookPlayerRoom.routes;
              final bool onTabs = routes.pages <= 1;
              // Shown on Today's cards too, which step up to leave it room
              // (TodayDockRoom). Still put away over a screen of cards of its
              // own (a card's page, a challenge, a deck read again), whose
              // buttons stand at the very foot it would cover.
              // And away over a screen whose foot is its own: the paywall's
              // button to buy and its links, an offer, the opening.
              final bool hidden =
                  !shown || routes.popupOnTop || BookPlayerRoom.away;
              // A book playing too keeps its own player where this one
              // would sit; this one goes just above it.
              final double book = BookPlayer.current.value == null
                  ? 0
                  : MiniDock.heightOf(context) + MiniDock.gap;
              final bool moves = VoiceMotion.of(context);
              return Positioned(
                left: MiniDock.side(),
                right: MiniDock.side(),
                // Just over the tab bar, as wide as it, on the tabs; at the
                // foot of any other page.
                bottom: MiniDock.bottom(context, onTabs: onTabs) + book,
                child: Material(
                  type: MaterialType.transparency,
                  child: IgnorePointer(
                    ignoring: hidden,
                    child: AnimatedOpacity(
                      opacity: hidden ? 0 : 1,
                      duration: Duration(milliseconds: moves ? 220 : 160),
                      child: AnimatedSlide(
                        offset: hidden && moves
                            ? const Offset(0, 0.6)
                            : Offset.zero,
                        duration: Duration(milliseconds: moves ? 520 : 0),
                        curve: hidden
                            ? Curves.easeInCubic
                            : Curves.easeOutCubic,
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

/// Liquid Glass for the player's controls, after 4books and Apple Music:
/// on iOS 26 the system's own glass ([LiquidGlassContainer]); everywhere
/// else drawn by hand: what is under it blurred and a little richer, a
/// smoke washed with the cover's colour, a sheen along the top where the
/// lens bends most, and a rim that catches the light top left and bottom
/// right. With high contrast asked for, a solid ground with a plain edge.
class PlayerGlass extends StatelessWidget {
  const PlayerGlass({
    super.key,
    required this.radius,
    required this.child,
    this.tint,
    this.circle = false,
  });
  final double radius;
  final Widget child;
  final Color? tint;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final BorderRadius br = BorderRadius.circular(radius);
    if (appleGlass) {
      return LiquidGlassContainer(
        config: LiquidGlassConfig(
          effect: LiquidGlassEffect.regular,
          shape: circle
              ? LiquidGlassEffectShape.circle
              : LiquidGlassEffectShape.rect,
          cornerRadius: radius,
          tint: tint?.withValues(alpha: 0.18),
          interactive: true,
        ),
        child: child,
      );
    }
    if (MediaQuery.highContrastOf(context)) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFF202024),
          borderRadius: br,
          border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
        ),
        child: child,
      );
    }
    return ClipRRect(
      borderRadius: br,
      child: BackdropFilter(
        filter: ui.ImageFilter.compose(
          outer: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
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
                  const Color(0xFF3A3A40),
                  tint,
                  0.14,
                )!.withValues(alpha: 0.42),
                Color.lerp(
                  const Color(0xFF1A1A1E),
                  tint,
                  0.08,
                )!.withValues(alpha: 0.52),
              ],
            ),
          ),
          child: CustomPaint(
            foregroundPainter: GlassRim(radius: radius),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// The small player, docked above the tab bar ([MiniDockCapsule]): the
/// story's subject art or the course's cover, what is playing and where it
/// comes from, play and pause, fifteen seconds on. Swiped down it stops; a
/// tap opens "Now playing". Shows nothing when there is nothing to name.
class MiniVoicePlayer extends StatelessWidget {
  const MiniVoicePlayer({super.key, this.onOpen});
  final VoidCallback? onOpen;

  static const double height = MiniDock.height;

  @override
  Widget build(BuildContext context) {
    final VoicePlayer v = VoicePlayer.instance;
    return ListenableBuilder(
      listenable: v,
      builder: (context, _) {
        final String? title = v.displayTitle;
        if (title == null) return const SizedBox(height: height);
        final Pill? story = v.story;
        final NewsDesk? desk = story == null
            ? null
            : NewsDesk.of(context, story);
        final Color accent = desk?.color ?? v.cover.color;
        final Duration rest = v.duration - v.position;
        final String? left = v.duration > Duration.zero && rest.inSeconds > 0
            ? context.l10n.summaryMinutesLeft(
                math.max(1, (rest.inSeconds / 60).ceil()),
              )
            : null;
        final String where =
            desk?.name ??
            (v.course != null && v.course!.title != title
                ? v.course!.title
                : context.l10n.listenEntryShort);
        return KeyedSubtree(
          key: const ValueKey('mini-voice-player'),
          child: MiniDockCapsule(
            dismissKey: ValueKey('mini-voice-${v.current}'),
            art: _MiniArt(story: story, cover: v.cover, color: accent),
            title: title,
            subtitle: left == null ? where : '$where · $left',
            playing: v.playing,
            loading: v.loading,
            progress: v.progress,
            accent: accent,
            onToggle: v.playing ? v.pause : v.resume,
            onForward: () => v.skip(VoicePlayer.skipBy),
            onClose: v.stop,
            onOpen: onOpen,
            openKey: const ValueKey('mini-voice-open'),
            playKey: const ValueKey('mini-voice-play'),
            forwardKey: const ValueKey('mini-voice-forward'),
            openHint: onOpen == null ? null : context.l10n.summaryNowPlaying,
          ),
        );
      },
    );
  }
}

/// The mini player's art: a story's desk field with its subject's mark,
/// or the course's cover.
class _MiniArt extends StatelessWidget {
  const _MiniArt({
    required this.story,
    required this.cover,
    required this.color,
  });
  final Pill? story;
  final CoverSpec cover;
  final Color color;

  static const double size = 40;

  @override
  Widget build(BuildContext context) {
    final Pill? s = story;
    final Widget art;
    if (s == null && cover != CoverSpec.astute) {
      art = CourseCover(spec: cover, size: size, radius: 8);
    } else if (s == null) {
      // Nothing of a course or a story: a quiet neutral tile, never the
      // app's purple placeholder.
      final Palette p = context.p;
      art = SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: p.isDark ? const Color(0xFF3A3A3C) : const Color(0xFFE5E5EA),
          ),
          child: Icon(
            CupertinoIcons.waveform,
            size: 20,
            color: p.isDark ? Colors.white70 : Colors.black54,
          ),
        ),
      );
    } else {
      art = StoryArt(story: s, color: color, size: size, radius: 8);
    }
    return ExcludeSemantics(child: art);
  }
}

/// A story's art: its desk's colour, deepening to the corner, with its
/// subject's mark in white; the mini player's tile and the full cover.
class StoryArt extends StatelessWidget {
  const StoryArt({
    super.key,
    required this.story,
    required this.color,
    required this.size,
    required this.radius,
  });
  final Pill story;
  final Color color;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final bool drawn = kSubjectIcons.containsKey(story.topic);
    final double mark = size * (size > 100 ? 0.4 : 0.55);
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(storyTone(color), Colors.black, 0.08)!,
              Color.lerp(storyTone(color), Colors.black, 0.45)!,
            ],
          ),
        ),
        child: Center(
          child: !drawn
              ? Icon(
                  CupertinoIcons.news_solid,
                  size: mark * 0.9,
                  color: Colors.white,
                )
              : SubjectIcon(
                  subject: story.topic,
                  size: mark,
                  ink: Colors.white,
                ),
        ),
      ),
    );
  }
}

/// The wash behind "Now playing" for a story: its desk's colour, deep at
/// the foot where the controls are read.
class StoryWash extends StatelessWidget {
  const StoryWash({super.key, required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF0B0B0D),
        gradient: RadialGradient(
          center: const Alignment(0, -0.45),
          radius: 1.25,
          colors: [
            Color.lerp(color, Colors.black, 0.4)!,
            Color.lerp(color, Colors.black, 0.7)!,
            Color.lerp(color, Colors.black, 0.9)!,
          ],
          stops: const [0, 0.55, 1],
        ),
      ),
    );
  }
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
/// to a field of its own colours, turning and swelling slowly; behind a
/// course whose cover is a picture, the course's own colour ([_CourseWash]).
class CoverWash extends StatefulWidget {
  const CoverWash({super.key, required this.cover});
  final CoverSpec cover;

  @override
  State<CoverWash> createState() => _CoverWashState();
}

class _CoverWashState extends State<CoverWash>
    with SingleTickerProviderStateMixin {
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
    final Course? course = courseById(widget.cover.seed);
    if (course?.front != null) return _CourseWash(color: course!.color);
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

/// Behind a course's lesson: the course's colour, lit where the cover stands
/// and falling to the dark. A drawn cover, blurred, mixes gold into blue and
/// comes out grey.
class _CourseWash extends StatelessWidget {
  const _CourseWash({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(color, Colors.black, 0.22)!,
              Color.lerp(color, Colors.black, 0.45)!,
              Color.lerp(color, Colors.black, 0.86)!,
            ],
            stops: const [0, 0.5, 1],
          ),
        ),
      ),
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.35),
            radius: 0.95,
            colors: [
              Color.lerp(color, Colors.white, 0.16)!.withValues(alpha: 0.55),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    ],
  );
}

/// The whole player, after Apple Music and Particle: the cover large over
/// a wash of its own colours, or, with the queue open, what plays now in a
/// line at the top and "Playing next" under it (covers, titles, lengths,
/// a "…" for play next and remove, a handle to drag them into order); the
/// bar to seek along, then previous, fifteen back, play, next in glass,
/// and along the foot speed, the sleep timer and the queue.
class NowPlayingSheet extends StatefulWidget {
  const NowPlayingSheet({super.key, this.queue = false});

  /// Whether it opens on the queue.
  final bool queue;

  @override
  State<NowPlayingSheet> createState() => _NowPlayingSheetState();
}

class _NowPlayingSheetState extends State<NowPlayingSheet> {
  Timer? _tick;
  late bool _queue = widget.queue;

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
    super.dispose();
  }

  void _toggleQueue() => setState(() => _queue = !_queue);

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
        final Duration? left = v.sleepLeft;
        final Pill? story = v.story;
        final Color? deskColor = story == null
            ? null
            : storyTone(NewsDesk.of(context, story).color);
        final bool showQueue = _queue || v.hasNext || v.queueSet;
        return Container(
          key: const ValueKey('now-playing'),
          // Below the status bar and the Dynamic Island, with a little of
          // the page left in sight over it, as iOS raises a card. The
          // sheet's own MediaQuery reads no top padding (a modal sheet's
          // is taken away), so the window's own is asked.
          height: mq.size.height - screenTopOf(context) - 10,
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned.fill(
                child: deskColor != null
                    ? StoryWash(color: deskColor)
                    : CoverWash(cover: cover),
              ),
              Column(
                children: [
                  const SizedBox(height: 7),
                  Container(
                    width: 36,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.32),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      children: [
                        PlayerPress(
                          key: const ValueKey('now-playing-close'),
                          label: context.l10n.closeLabel,
                          onTap: () => Navigator.of(context).maybePop(),
                          child: const PlayerGlassDot(
                            icon: CupertinoIcons.chevron_down,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                v.queueSet
                                    ? context.l10n.playerPlayingFromQueue
                                    : course != null
                                    ? context.l10n.playerPlayingFromCourse
                                    : context.l10n.playerPlaying,
                                style: AppText.label(
                                  size: 12,
                                  spacing: 1.6,
                                  weight: FontWeight.w700,
                                  color: Colors.white.withValues(alpha: 0.55),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                story != null
                                    ? context.l10n.newsTodaysNews
                                    : course?.title ??
                                          context.l10n.listenEntryShort,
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
                        PlayerPress(
                          label: context.l10n.playerOptions,
                          onTap: () {
                            final VoiceItem? it = v.currentItem;
                            if (it != null) {
                              _itemMenu(context, it, index: null);
                            }
                          },
                          child: const PlayerGlassDot(
                            icon: CupertinoIcons.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: Duration(
                        milliseconds: VoiceMotion.of(context) ? 320 : 0,
                      ),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (c, a) => FadeTransition(
                        opacity: a,
                        child: ScaleTransition(
                          scale: Tween(begin: 0.97, end: 1.0).animate(a),
                          child: c,
                        ),
                      ),
                      child: _queue
                          ? _QueueView(key: const ValueKey('q'), v: v)
                          : _ArtView(key: const ValueKey('art'), v: v),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: _Scrubber(v: v),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        PlayerPress(
                          key: const ValueKey('now-playing-prev'),
                          label: context.l10n.storyPrevious,
                          onTap: v.skipToPrevious,
                          child: const PlayerGlassButton(
                            size: 58,
                            child: Icon(
                              CupertinoIcons.backward_fill,
                              size: 24,
                              color: ink,
                            ),
                          ),
                        ),
                        PlayerPress(
                          key: const ValueKey('now-playing-back'),
                          label: context.l10n.playerBack15,
                          onTap: () => v.skip(-VoicePlayer.skipBy),
                          child: const PlayerGlassButton(
                            size: 58,
                            child: Skip15Icon(
                              forward: false,
                              size: 32,
                              color: ink,
                            ),
                          ),
                        ),
                        PlayerPress(
                          key: const ValueKey('now-playing-play'),
                          label: v.playing
                              ? context.l10n.videoPause
                              : context.l10n.videoPlay,
                          scale: 0.84,
                          onTap: v.playing ? v.pause : v.resume,
                          child: _PlayDisc(
                            size: 78,
                            child: v.loading
                                ? const PlayWait(size: 66, color: ink)
                                : AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 180),
                                    transitionBuilder: (c, a) =>
                                        ScaleTransition(scale: a, child: c),
                                    child: Padding(
                                      key: ValueKey(v.playing),
                                      padding: EdgeInsets.only(
                                        left: v.playing ? 0 : 5,
                                      ),
                                      child: Icon(
                                        v.playing
                                            ? CupertinoIcons.pause_fill
                                            : CupertinoIcons.play_fill,
                                        size: 52,
                                        color: ink,
                                        shadows: [
                                          Shadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.25,
                                            ),
                                            blurRadius: 14,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                        PlayerPress(
                          key: const ValueKey('now-playing-forward'),
                          label: context.l10n.playerForward15,
                          onTap: () => v.skip(VoicePlayer.skipBy),
                          child: const PlayerGlassButton(
                            size: 58,
                            child: Skip15Icon(
                              forward: true,
                              size: 32,
                              color: ink,
                            ),
                          ),
                        ),
                        PlayerPress(
                          key: const ValueKey('now-playing-next'),
                          label: context.l10n.next,
                          onTap: v.hasNext ? v.skipToNext : null,
                          child: PlayerGlassButton(
                            size: 58,
                            child: Icon(
                              CupertinoIcons.forward_fill,
                              size: 24,
                              color: v.hasNext
                                  ? ink
                                  : Colors.white.withValues(alpha: 0.3),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _Labelled(
                          key: const ValueKey('now-playing-speed'),
                          label: context.l10n.playerSpeed,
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
                              ? context.l10n.playerAtEnd
                              : left != null
                              ? context.l10n.minutesLabel(
                                  (left.inSeconds / 60).ceil(),
                                )
                              : context.l10n.playerSleep,
                          lit: v.sleepAtEnd || left != null,
                          onTap: () => showSleepTimer(context),
                          top: Icon(
                            v.sleepAtEnd || left != null
                                ? CupertinoIcons.moon_zzz_fill
                                : CupertinoIcons.moon_zzz,
                            size: 21,
                            color: v.sleepAtEnd || left != null ? ink : soft,
                          ),
                        ),
                        if (showQueue)
                          _Labelled(
                            key: const ValueKey('now-playing-queue'),
                            label: context.l10n.playerQueue,
                            lit: _queue,
                            onTap: _toggleQueue,
                            top: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: _queue
                                    ? Colors.white.withValues(alpha: 0.9)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                CupertinoIcons.list_bullet,
                                size: 19,
                                color: _queue ? Colors.black : soft,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(height: mq.padding.bottom + 14),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The cover large, the title and where it is from.
class _ArtView extends StatelessWidget {
  const _ArtView({super.key, required this.v});
  final VoicePlayer v;

  @override
  Widget build(BuildContext context) {
    final Course? course = v.course;
    final Lesson? lesson = v.lesson;
    final Pill? story = v.story;
    String? storyLine;
    if (story != null) {
      final Scene? scene = story.scene;
      final List<String> parts = [NewsDesk.of(context, story).name];
      if (scene is NewsScene) {
        final String? ago = newsAgo(context, scene);
        if (scene.outlets.length > 1) {
          parts.add(context.l10n.newsOutlets(scene.outlets.length));
        } else if (ago != null) {
          parts.add(ago);
        }
      }
      storyLine = parts.join(' · ');
    }
    final int index = course == null || lesson == null
        ? 0
        : course.lessons.indexWhere((l) => l.id == lesson.id) + 1;
    return LayoutBuilder(
      builder: (context, box) {
        // The whole title, never cut: a long headline steps its size down
        // and takes up to four lines, and the cover gives it the room.
        final String title = v.title ?? context.l10n.summaryNowPlaying;
        final TextScaler scaler = MediaQuery.textScalerOf(context);
        final double textWidth = box.maxWidth - 64;
        TextStyle titleStyle = _titleStyle(25);
        double titleHeight = 0;
        for (final (double size, int lines) in const [
          (25.0, 2),
          (23.0, 3),
          (21.0, 3),
          (19.0, 4),
        ]) {
          titleStyle = _titleStyle(size);
          final TextPainter tp = TextPainter(
            text: TextSpan(text: title, style: titleStyle),
            textDirection: Directionality.of(context),
            textScaler: scaler,
          )..layout(maxWidth: textWidth);
          titleHeight = tp.height;
          final int used = tp.computeLineMetrics().length;
          tp.dispose();
          if (used <= lines) break;
        }
        final double art = math
            .min(box.maxWidth - 64, box.maxHeight - 72 - titleHeight)
            .clamp(110.0, 340.0);
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Center(
                child: AnimatedScale(
                  scale: v.playing ? 1 : 0.84,
                  duration: const Duration(milliseconds: 520),
                  curve: v.playing ? Curves.easeOutBack : Curves.easeOutCubic,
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
                    child: story != null
                        ? StoryArt(
                            story: story,
                            color: NewsDesk.of(context, story).color,
                            size: art,
                            radius: 14,
                          )
                        : CourseCover(spec: v.cover, size: art, radius: 14),
                  ),
                ),
              ),
              const Spacer(),
              Text(
                title,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: titleStyle,
              ),
              const SizedBox(height: 5),
              Text(
                storyLine ??
                    (course == null
                        ? context.l10n.listenEntryShort
                        : '${context.l10n.lessonOfTotal(index, course.lessons.length)}'
                              ' · ${context.l10n.subjectOf(course.subject.name)}'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(
                  size: 15,
                  weight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.62),
                ),
              ),
              const SizedBox(height: 14),
            ],
          ),
        );
      },
    );
  }
}

TextStyle _titleStyle(double size) =>
    AppText.display(size: size, height: 1.12, color: Colors.white);

/// What plays now in a line, then "Playing next": the queue, in order,
/// to change by hand.
class _QueueView extends StatelessWidget {
  const _QueueView({super.key, required this.v});
  final VoicePlayer v;

  @override
  Widget build(BuildContext context) {
    final List<VoiceItem> next = v.upcoming;
    final VoiceItem? now = v.currentItem;
    final Color faint = Colors.white.withValues(alpha: 0.5);
    final int minutes = next.fold<int>(0, (s, i) => s + (i.minutes ?? 0));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 18),
        if (now != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 12, 0),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: CourseCover(spec: now.cover, size: 76, radius: 10),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _Bars(on: v.playing, color: v.cover.color),
                          const SizedBox(width: 7),
                          Text(
                            v.playing || v.loading
                                ? context.l10n.summaryNowPlaying.toUpperCase()
                                : context.l10n.playerPaused,
                            style: AppText.label(
                              size: 12,
                              spacing: 1.8,
                              weight: FontWeight.w700,
                              color: faint,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        now.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.display(
                          size: 19,
                          height: 1.15,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.playerUpNext,
                      style: AppText.display(size: 21, color: Colors.white),
                    ),
                    Text(
                      next.isEmpty
                          ? context.l10n.playerNothingNext
                          : [
                              context.l10n.playerItems(next.length),
                              if (minutes > 0)
                                context.l10n.minutesLabel(minutes),
                            ].join(' · '),
                      style: AppText.body(
                        size: 12.5,
                        weight: FontWeight.w500,
                        color: faint,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                context.l10n.playerAutoplay,
                style: AppText.body(
                  size: 13,
                  weight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.62),
                ),
              ),
              Transform.scale(
                scale: 0.8,
                child: Switch.adaptive(
                  key: const ValueKey('now-playing-auto'),
                  value: v.autoContinue,
                  activeTrackColor: v.cover.color,
                  inactiveTrackColor: Colors.white.withValues(alpha: 0.16),
                  thumbColor: const WidgetStatePropertyAll(Colors.white),
                  trackOutlineColor: const WidgetStatePropertyAll(
                    Colors.transparent,
                  ),
                  onChanged: v.setAutoContinue,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ShaderMask(
            shaderCallback: (r) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.white,
                Colors.white,
                Colors.transparent,
              ],
              stops: [0, 0.04, 0.9, 1],
            ).createShader(r),
            blendMode: BlendMode.dstIn,
            child: next.isEmpty
                ? Center(
                    child: Text(
                      v.course == null
                          ? context.l10n.playerQueueEmpty
                          : context.l10n.playerCourseEnds,
                      textAlign: TextAlign.center,
                      style: AppText.body(size: 14, color: faint),
                    ),
                  )
                : ReorderableListView.builder(
                    key: const ValueKey('now-playing-queue-list'),
                    padding: const EdgeInsets.only(top: 6, bottom: 20),
                    buildDefaultDragHandles: false,
                    itemCount: next.length,
                    onReorderItem: v.moveInQueue,
                    proxyDecorator: (child, i, a) => Material(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                      child: child,
                    ),
                    itemBuilder: (context, i) => _QueueRow(
                      key: ValueKey('queue-${next[i].id}'),
                      item: next[i],
                      index: i,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

/// Three bars that dance while it plays, still when paused.
class _Bars extends StatelessWidget {
  const _Bars({required this.on, required this.color});
  final bool on;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      for (final double h
          in on ? const [7.0, 11.0, 5.0] : const [3.0, 3.0, 3.0])
        Container(
          width: 2.6,
          height: h,
          margin: const EdgeInsets.only(right: 1.6),
          decoration: BoxDecoration(
            color: Color.lerp(color, Colors.white, 0.35),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
    ],
  );
}

/// One in the queue: its cover, title, how long, a "…" and a handle.
class _QueueRow extends StatelessWidget {
  const _QueueRow({super.key, required this.item, required this.index});
  final VoiceItem item;
  final int index;

  @override
  Widget build(BuildContext context) {
    final int? m = item.minutes;
    final Duration kept = VoiceMemory.instance.positionOf(item.id);
    final Color faint = Colors.white.withValues(alpha: 0.5);
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        VoicePlayer.instance.playFromQueue(index);
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 7, 6, 7),
        child: Row(
          children: [
            CourseCover(spec: item.cover, size: 54, radius: 8),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(
                      size: 15,
                      height: 1.25,
                      weight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Text(
                        m == null ? '-:--' : context.l10n.minutesLabel(m),
                        style: _tabular(
                          AppText.body(
                            size: 12.5,
                            weight: FontWeight.w500,
                            color: faint,
                          ),
                        ),
                      ),
                      if (m == null) ...[
                        const SizedBox(width: 8),
                        SizedBox.square(
                          dimension: 11,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.6,
                            color: faint,
                          ),
                        ),
                      ],
                      if (kept > Duration.zero)
                        Text(
                          ' · ${context.l10n.playerStarted}',
                          style: AppText.body(
                            size: 12.5,
                            weight: FontWeight.w500,
                            color: faint,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            PlayerPress(
              key: ValueKey('queue-more-${item.id}'),
              label: context.l10n.playerOptions,
              onTap: () => _itemMenu(context, item, index: index),
              child: SizedBox(
                width: 40,
                height: 44,
                child: Icon(
                  CupertinoIcons.ellipsis,
                  size: 20,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
            ),
            ReorderableDragStartListener(
              index: index,
              child: SizedBox(
                width: 36,
                height: 44,
                child: Icon(
                  CupertinoIcons.line_horizontal_3,
                  size: 20,
                  color: Colors.white.withValues(alpha: 0.4),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What can be done with [item]: from the queue (at [index]) play it now,
/// next, or take it out; what is playing, go to its course's lessons.
Future<void> _itemMenu(
  BuildContext context,
  VoiceItem item, {
  required int? index,
}) {
  final VoicePlayer v = VoicePlayer.instance;
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.4),
    builder: (context) {
      Widget action(
        String key,
        IconData icon,
        String label,
        VoidCallback go, {
        bool danger = false,
      }) => PlayerPress(
        key: ValueKey('queue-action-$key'),
        label: label,
        onTap: () {
          Navigator.of(context).pop();
          go();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: danger ? const Color(0xFFFF6B6B) : Colors.white,
              ),
              const SizedBox(width: 14),
              Text(
                label,
                style: AppText.body(
                  size: 16,
                  weight: FontWeight.w600,
                  color: danger ? const Color(0xFFFF6B6B) : Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: PlayerGlass(
            radius: 26,
            tint: item.cover.color,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    children: [
                      CourseCover(spec: item.cover, size: 44, radius: 7),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(
                            size: 14.5,
                            weight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (index != null) ...[
                  action(
                    'now',
                    CupertinoIcons.play_fill,
                    context.l10n.playerPlayNow,
                    () => v.playFromQueue(index),
                  ),
                  action(
                    'next',
                    CupertinoIcons.text_insert,
                    context.l10n.playerPlayNext,
                    () {
                      v.removeFromQueue(index);
                      v.playNext(item);
                    },
                  ),
                  action(
                    'remove',
                    CupertinoIcons.minus_circle,
                    context.l10n.playerRemove,
                    () => v.removeFromQueue(index),
                    danger: true,
                  ),
                ] else
                  action(
                    'restart',
                    CupertinoIcons.backward_end_fill,
                    context.l10n.playerRestart,
                    () => v.seek(Duration.zero),
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Play and pause: the largest glyph, bare, with a soft shadow for contrast.
class _PlayDisc extends StatelessWidget {
  const _PlayDisc({required this.size, required this.child});
  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Center(child: child),
  );
}

/// A bare glyph with room around it for the finger, for the transport:
/// no ground under it, as Apple Music and 4books have it.
class PlayerGlassButton extends StatelessWidget {
  const PlayerGlassButton({
    super.key,
    required this.size,
    required this.child,
    this.tint,
  });
  final double size;
  final Widget child;
  final Color? tint;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Center(child: child),
  );
}

/// A plain glyph, for the sheet's corners.
class PlayerGlassDot extends StatelessWidget {
  const PlayerGlassDot({super.key, required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) => PlayerGlassButton(
    size: 38,
    child: Icon(icon, size: 22, color: Colors.white.withValues(alpha: 0.92)),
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
  Widget build(BuildContext context) => PlayerPress(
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
              size: 12,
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

// ── Sleep timer ─────────────────────────────────────────────────────────

/// The sleep timer's choices: off, minutes, or the end of the lesson.
Future<void> showSleepTimer(
  BuildContext context, {
  ListenControls? controls,
  Color? tint,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  barrierColor: Colors.black.withValues(alpha: 0.35),
  builder: (_) => SleepTimerSheet(controls: controls, tint: tint),
);

class SleepTimerSheet extends StatelessWidget {
  const SleepTimerSheet({super.key, this.controls, this.tint});

  /// What the timer stops: the lesson's voice unless a book's is given.
  final ListenControls? controls;

  /// The colour of what plays, when it is not the lesson's cover.
  final Color? tint;

  static const List<int> minutes = [5, 10, 15, 30, 45, 60];

  @override
  Widget build(BuildContext context) {
    final ListenControls v = controls ?? VoicePlayer.instance;
    final Color c = tint ?? VoicePlayer.instance.cover.color;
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
          return PlayerPress(
            key: ValueKey('sleep-$m'),
            label: m == 60
                ? context.l10n.playerHourSaid
                : context.l10n.playerMinutesSaid(m),
            scale: 0.94,
            onTap: () => pick(after: Duration(minutes: m)),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 84,
              decoration: BoxDecoration(
                color: on ? Colors.white : Colors.white.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(20),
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
                    m == 60
                        ? context.l10n.playerHourUnit
                        : context.l10n.playerMinUnit,
                    maxLines: 1,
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
          child: PlayerGlass(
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
                          context.l10n.playerSleepTimer,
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
                                ? context.l10n.playerAtTheEnd
                                : context.l10n.playerStopsIn(voiceTime(left!)),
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
                    context.l10n.playerSleepLine,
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
                  PlayerPress(
                    key: const ValueKey('sleep-end'),
                    label: v.endLabel(context.l10n),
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
                      ),
                      child: Row(
                        children: [
                          Icon(
                            CupertinoIcons.flag_fill,
                            size: 17,
                            color: v.sleepAtEnd ? Colors.black : Colors.white,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              v.endLabel(context.l10n),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.body(
                                size: 15.5,
                                weight: FontWeight.w700,
                                color: v.sleepAtEnd
                                    ? Colors.black
                                    : Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  PlayerPress(
                    key: const ValueKey('sleep-off'),
                    label: off
                        ? context.l10n.playerSleepOff
                        : context.l10n.playerSleepTurnOff,
                    onTap: () => pick(),
                    child: SizedBox(
                      height: 44,
                      child: Center(
                        child: Text(
                          off
                              ? context.l10n.playerSleepOff
                              : context.l10n.playerSleepTurnOff,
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
                                Flexible(
                                  child: Text(
                                    context.l10n.playerContinueListening,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.label(
                                      size: 12,
                                      spacing: 1.1,
                                      weight: FontWeight.w700,
                                      color: c,
                                    ),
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
                              context.l10n.playerLessonIn(
                                index,
                                last.course.title,
                              ),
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
                              context.l10n.summaryMinutesLeft(minutesLeft),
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
                      PlayerPress(
                        key: const ValueKey('continue-listening-play'),
                        label: on && v.playing
                            ? context.l10n.videoPause
                            : context.l10n.videoPlay,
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

// ── Play all ────────────────────────────────────────────────────────────

/// "Play all", after Particle's: a pill with a small waveform and play,
/// for a course's or a row's header. It queues [items] and plays the
/// first; while one of them plays it pauses, and the waveform moves.
class PlayAllButton extends StatelessWidget {
  const PlayAllButton({
    super.key,
    required this.items,
    this.color = Colors.black,
    this.fill,
    this.label = 'Play all',
  });
  final List<VoiceItem> items;

  /// The ink: the play mark, the waveform and the words.
  final Color color;

  /// The pill behind; a veil of [color] when not given.
  final Color? fill;
  final String label;

  @override
  Widget build(BuildContext context) {
    final VoicePlayer v = VoicePlayer.instance;
    return ListenableBuilder(
      listenable: v,
      builder: (context, _) {
        final bool mine = items.any((i) => v.isOn(i.id));
        final bool on = mine && v.playing;
        return PlayerPress(
          key: const ValueKey('play-all'),
          label: on ? 'Pause' : label,
          onTap: items.isEmpty
              ? null
              : on
              ? v.pause
              : mine
              ? v.resume
              : () => v.playAll(items),
          child: Container(
            padding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
            decoration: BoxDecoration(
              color: fill ?? color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    on ? CupertinoIcons.pause_fill : CupertinoIcons.play_fill,
                    size: 12,
                    color: fill ?? Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                _Wavelet(color: color, on: on),
                const SizedBox(width: 8),
                Text(
                  on ? 'Playing' : label,
                  style: AppText.body(
                    size: 13.5,
                    weight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A short waveform of five bars; taller while it plays.
class _Wavelet extends StatelessWidget {
  const _Wavelet({required this.color, required this.on});
  final Color color;
  final bool on;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 14,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (final double h in const [5.0, 10.0, 14.0, 8.0, 11.0])
          AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            width: 2.4,
            height: on ? h : h * 0.6,
            margin: const EdgeInsets.symmetric(horizontal: 1),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
      ],
    ),
  );
}

/// A desk whose colour is the page's ink (the World desk, near-white at
/// night) would draw a pale cover; it takes a deep slate instead.
Color storyTone(Color c) =>
    c.computeLuminance() > 0.85 ? const Color(0xFF39404F) : c;

/// Shows the player's notices as they come ([VoicePlayer.notice]): the
/// day's listening heard, or a clip not available. The host sits above the
/// navigator, so the sheet is raised in the navigator's own overlay.
class _VoiceNotices extends StatefulWidget {
  const _VoiceNotices({required this.child, this.app});
  final Widget child;
  final AppState? app;

  @override
  State<_VoiceNotices> createState() => _VoiceNoticesState();
}

class _VoiceNoticesState extends State<_VoiceNotices> {
  final ValueNotifier<VoiceNotice?> _notice = VoicePlayer.instance.notice;
  bool _showing = false;

  @override
  void initState() {
    super.initState();
    _notice.addListener(_heard);
  }

  @override
  void dispose() {
    _notice.removeListener(_heard);
    super.dispose();
  }

  Future<void> _heard() async {
    final VoiceNotice? n = _notice.value;
    if (n == null || _showing) return;
    final BuildContext? at =
        BookPlayerRoom.navigator.currentState?.overlay?.context;
    if (at == null) {
      _notice.value = null;
      return;
    }
    _showing = true;
    try {
      await showVoiceNotice(at, n, app: widget.app);
    } finally {
      _showing = false;
      _notice.value = null;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
