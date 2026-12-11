/// A lesson heard, as the reader meets it, the way 4books does it: a small
/// player floating just above the tab bar on every tab while a lesson
/// plays (artwork, title and course, play and pause, a thin line that
/// fills; swiped down or crossed out, it stops), a tap from the whole
/// "Now playing" screen (large artwork in a soft glow of the subject's
/// colour, a bar to seek along, fifteen seconds back and on, the speed, a
/// sleep timer, and the course's lessons still to come, which follow on
/// their own), and "Continue listening", which picks a lesson up where it
/// was left.
///
/// The small player never covers a card: like the book's
/// (lib/books/book_player_view.dart) it steps aside while Today's deck is
/// on the table, while a screen of cards is open, and under any sheet or
/// dialog ([BookPlayerRoom]).
library;

import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../books/book_player.dart' show BookPlayer;
import '../books/book_player_view.dart' show MiniBookPlayer;
import '../books/player_room.dart';
import '../theme.dart';
import 'courses.dart';
import 'voice.dart';
import 'voice_background.dart' show paintArtwork;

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

/// The artwork of a lesson: the subject's colour and the Astute A, the same
/// square the lock screen shows.
class VoiceArtwork extends StatelessWidget {
  const VoiceArtwork({
    super.key,
    required this.color,
    required this.size,
    this.radius,
  });
  final Color color;
  final double size;
  final double? radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius ?? size * 0.22),
    child: SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _ArtPainter(color)),
    ),
  );
}

class _ArtPainter extends CustomPainter {
  _ArtPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => paintArtwork(canvas, size, color);

  @override
  bool shouldRepaint(_ArtPainter old) => old.color != color;
}

/// Fifteen seconds back or on: the round arrow with the number in it.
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
  Widget build(BuildContext context) {
    final Widget arrow = Icon(Icons.replay_rounded, size: size, color: color);
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (forward) Transform.flip(flipX: true, child: arrow) else arrow,
          Padding(
            padding: EdgeInsets.only(top: size * 0.1),
            child: Text(
              '15',
              style: AppText.body(
                size: size * 0.27,
                weight: FontWeight.w800,
                height: 1,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Color _colorOf(VoicePlayer v) => v.course?.color ?? const Color(0xFF6E6AF7);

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
      duration: const Duration(milliseconds: 220),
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
            // The rooms are listened to only while something plays: a screen
            // of cards says it has opened from its initState, mid-build.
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
              // A book playing too keeps its own player where this one would
              // sit; this one goes just above it.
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
                      duration: const Duration(milliseconds: 200),
                      child: AnimatedSlide(
                        offset: hidden ? const Offset(0, 0.5) : Offset.zero,
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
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

/// The small player: the artwork, the lesson and its course, play and
/// pause, a cross; a thin line along its foot that fills. Swiped down it
/// stops; a tap anywhere else opens "Now playing".
class MiniVoicePlayer extends StatelessWidget {
  const MiniVoicePlayer({super.key, this.onOpen});
  final VoidCallback? onOpen;

  static const double height = 64;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final VoicePlayer v = VoicePlayer.instance;
    return ListenableBuilder(
      listenable: v,
      builder: (context, _) {
        final Color c = _colorOf(v);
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
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: p.isDark ? 0.5 : 0.14,
                    ),
                    blurRadius: 28,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Color.lerp(
                        p.surfaceRaised,
                        c,
                        0.06,
                      )!.withValues(alpha: p.isDark ? 0.84 : 0.9),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: p.ink.withValues(alpha: p.isDark ? 0.09 : 0.07),
                      ),
                    ),
                    child: Stack(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(8, 8, 6, 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  key: const ValueKey('mini-voice-open'),
                                  behavior: HitTestBehavior.opaque,
                                  onTap: onOpen,
                                  child: Row(
                                    children: [
                                      VoiceArtwork(
                                        color: c,
                                        size: 46,
                                        radius: 12,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              v.title ?? 'Playing',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppText.body(
                                                size: 14.5,
                                                weight: FontWeight.w700,
                                                color: p.ink,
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
                                                color: p.ink.withValues(
                                                  alpha: 0.56,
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
                              const SizedBox(width: 6),
                              _MiniButton(
                                key: const ValueKey('mini-voice-play'),
                                label: v.playing ? 'Pause' : 'Play',
                                onTap: v.playing ? v.pause : v.resume,
                                child: v.loading
                                    ? SizedBox.square(
                                        dimension: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: p.ink,
                                        ),
                                      )
                                    : Icon(
                                        v.playing
                                            ? Icons.pause_rounded
                                            : Icons.play_arrow_rounded,
                                        size: 30,
                                        color: p.ink,
                                      ),
                              ),
                              _MiniButton(
                                key: const ValueKey('mini-voice-stop'),
                                label: 'Stop',
                                onTap: v.stop,
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 21,
                                  color: p.ink.withValues(alpha: 0.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          left: 18,
                          right: 18,
                          bottom: 0,
                          child: _Line(share: v.progress, color: c, back: p),
                        ),
                      ],
                    ),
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

class _Line extends StatelessWidget {
  const _Line({required this.share, required this.color, required this.back});
  final double share;
  final Color color;
  final Palette back;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 2.5,
    child: LayoutBuilder(
      builder: (context, box) => Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: back.ink.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Container(
            width: box.maxWidth * share,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    ),
  );
}

class _MiniButton extends StatelessWidget {
  const _MiniButton({
    super.key,
    required this.label,
    required this.onTap,
    required this.child,
  });
  final String label;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: SizedBox.square(dimension: 44, child: Center(child: child)),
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
  barrierColor: Colors.black.withValues(alpha: 0.6),
  builder: (_) => const NowPlayingSheet(),
);

/// Plays [lesson] of [course] and opens "Now playing".
Future<void> listenTo(BuildContext context, Course course, Lesson lesson) {
  unawaited(VoicePlayer.instance.playLesson(course, lesson));
  return showNowPlaying(context);
}

/// The whole player.
class NowPlayingSheet extends StatefulWidget {
  const NowPlayingSheet({super.key});

  @override
  State<NowPlayingSheet> createState() => _NowPlayingSheetState();
}

class _NowPlayingSheetState extends State<NowPlayingSheet> {
  /// Where the finger is on the bar while it drags, so the bar follows it
  /// rather than the player.
  double? _drag;
  Timer? _tick;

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

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final MediaQueryData mq = MediaQuery.of(context);
    final VoicePlayer v = VoicePlayer.instance;
    return ListenableBuilder(
      listenable: v,
      builder: (context, _) {
        final Color c = _colorOf(v);
        final Course? course = v.course;
        final Lesson? lesson = v.lesson;
        final List<Lesson> upNext = course == null || lesson == null
            ? const []
            : upNextOf(course, lesson);
        final int index = course == null || lesson == null
            ? 0
            : course.lessons.indexWhere((l) => l.id == lesson.id) + 1;
        final double art = (mq.size.width - 84).clamp(200.0, 318.0);
        final double share = _drag ?? v.progress;
        final Duration at = _drag == null ? v.position : v.duration * share;
        return Container(
          key: const ValueKey('now-playing'),
          height: mq.size.height - mq.padding.top - 8,
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              // The glow: the subject's colour, soft, behind the artwork.
              Positioned(
                top: -art * 0.35,
                left: -art * 0.4,
                right: -art * 0.4,
                height: art * 2.0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        c.withValues(alpha: p.isDark ? 0.46 : 0.26),
                        c.withValues(alpha: p.isDark ? 0.14 : 0.08),
                        c.withValues(alpha: 0),
                      ],
                      stops: const [0, 0.5, 1],
                    ),
                  ),
                ),
              ),
              CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 26),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 8),
                          Center(
                            child: Container(
                              width: 38,
                              height: 5,
                              decoration: BoxDecoration(
                                color: p.ink.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              _RoundIcon(
                                key: const ValueKey('now-playing-close'),
                                icon: Icons.keyboard_arrow_down_rounded,
                                label: 'Close',
                                onTap: () => Navigator.of(context).maybePop(),
                              ),
                              Expanded(
                                child: Column(
                                  children: [
                                    Text(
                                      'NOW PLAYING',
                                      style: AppText.label(
                                        size: 10.5,
                                        spacing: 1.8,
                                        color: p.ink.withValues(alpha: 0.5),
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      course == null
                                          ? 'Astute'
                                          : 'Lesson $index of '
                                                '${course.lessons.length}',
                                      style: AppText.body(
                                        size: 13,
                                        weight: FontWeight.w600,
                                        color: p.ink.withValues(alpha: 0.82),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 40),
                            ],
                          ),
                          const SizedBox(height: 26),
                          Center(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(26),
                                boxShadow: [
                                  BoxShadow(
                                    color: c.withValues(alpha: 0.42),
                                    blurRadius: 70,
                                    spreadRadius: -6,
                                    offset: const Offset(0, 26),
                                  ),
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.35),
                                    blurRadius: 24,
                                    offset: const Offset(0, 12),
                                  ),
                                ],
                              ),
                              child: AnimatedScale(
                                scale: v.playing ? 1 : 0.9,
                                duration: const Duration(milliseconds: 380),
                                curve: Curves.easeOutBack,
                                child: VoiceArtwork(
                                  color: c,
                                  size: art,
                                  radius: 26,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 34),
                          Text(
                            v.title ?? 'Playing',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.display(
                              size: 27,
                              height: 1.12,
                              color: p.ink,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: c,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  course == null
                                      ? 'Astute'
                                      : '${course.subject.name} · '
                                            '${course.title}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.body(
                                    size: 15,
                                    weight: FontWeight.w500,
                                    color: p.ink.withValues(alpha: 0.6),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          SliderTheme(
                            data: SliderThemeData(
                              trackHeight: 4,
                              activeTrackColor: p.ink,
                              inactiveTrackColor: p.ink.withValues(alpha: 0.14),
                              thumbColor: p.ink,
                              overlayColor: p.ink.withValues(alpha: 0.08),
                              thumbShape: RoundSliderThumbShape(
                                enabledThumbRadius: _drag == null ? 6 : 9,
                                elevation: 0,
                                pressedElevation: 0,
                              ),
                              overlayShape: const RoundSliderOverlayShape(
                                overlayRadius: 18,
                              ),
                              trackShape: const _FlushTrack(),
                            ),
                            child: Slider(
                              key: const ValueKey('now-playing-seek'),
                              value: share,
                              onChanged: v.duration == Duration.zero
                                  ? null
                                  : (s) => setState(() => _drag = s),
                              onChangeEnd: (s) {
                                v.seekTo(s);
                                setState(() => _drag = null);
                              },
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Text(voiceTime(at), style: _timeStyle(p)),
                              const Spacer(),
                              Text(
                                v.duration == Duration.zero
                                    ? '--:--'
                                    : voiceTime(at - v.duration),
                                style: _timeStyle(p),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _Chip(
                                key: const ValueKey('now-playing-speed'),
                                label: 'Speed ${speedLabel(v.speed)}',
                                onTap: () => v.setSpeed(v.nextSpeed),
                                child: Text(
                                  speedLabel(v.speed),
                                  style: AppText.body(
                                    size: 15,
                                    weight: FontWeight.w700,
                                    color: p.ink,
                                  ),
                                ),
                              ),
                              _Tap(
                                key: const ValueKey('now-playing-back'),
                                label: 'Back 15 seconds',
                                onTap: () => v.skip(-VoicePlayer.skipBy),
                                child: Skip15Icon(
                                  forward: false,
                                  size: 36,
                                  color: p.ink,
                                ),
                              ),
                              _Tap(
                                key: const ValueKey('now-playing-play'),
                                label: v.playing ? 'Pause' : 'Play',
                                onTap: v.playing ? v.pause : v.resume,
                                child: Container(
                                  width: 78,
                                  height: 78,
                                  decoration: BoxDecoration(
                                    color: p.ink,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: c.withValues(alpha: 0.35),
                                        blurRadius: 30,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    v.playing
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    size: 44,
                                    color: p.surface,
                                  ),
                                ),
                              ),
                              _Tap(
                                key: const ValueKey('now-playing-forward'),
                                label: 'Forward 15 seconds',
                                onTap: () => v.skip(VoicePlayer.skipBy),
                                child: Skip15Icon(
                                  forward: true,
                                  size: 36,
                                  color: p.ink,
                                ),
                              ),
                              _Chip(
                                key: const ValueKey('now-playing-sleep'),
                                label: 'Sleep timer',
                                lit: v.sleepAt != null || v.sleepAtEnd,
                                color: c,
                                onTap: () => showSleepTimer(context),
                                child: _SleepBadge(v: v, color: c),
                              ),
                            ],
                          ),
                          const SizedBox(height: 38),
                          if (course != null && lesson != null)
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    upNext.isEmpty ? 'Last lesson' : 'Up next',
                                    style: AppText.display(
                                      size: 21,
                                      color: p.ink,
                                    ),
                                  ),
                                ),
                                Text(
                                  'Autoplay',
                                  style: AppText.body(
                                    size: 13,
                                    weight: FontWeight.w600,
                                    color: p.ink.withValues(alpha: 0.55),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Transform.scale(
                                  scale: 0.78,
                                  child: Switch.adaptive(
                                    key: const ValueKey('now-playing-auto'),
                                    value: v.autoContinue,
                                    activeTrackColor: c,
                                    thumbColor: const WidgetStatePropertyAll(
                                      Colors.white,
                                    ),
                                    onChanged: v.setAutoContinue,
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: 6),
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
                        first: i == 0,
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

  TextStyle _timeStyle(Palette p) => AppText.body(
    size: 12,
    weight: FontWeight.w600,
    color: p.ink.withValues(alpha: 0.5),
  ).copyWith(fontFeatures: const [ui.FontFeature.tabularFigures()]);
}

/// The slider's track drawn edge to edge, so it lines up with the words.
class _FlushTrack extends RoundedRectSliderTrackShape {
  const _FlushTrack();

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final double h = sliderTheme.trackHeight ?? 4;
    final double top = offset.dy + (parentBox.size.height - h) / 2;
    return Rect.fromLTWH(offset.dx, top, parentBox.size.width, h);
  }
}

class _SleepBadge extends StatelessWidget {
  const _SleepBadge({required this.v, required this.color});
  final VoicePlayer v;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final Duration? left = v.sleepLeft;
    final String? text = v.sleepAtEnd
        ? 'End'
        : left == null
        ? null
        : "${(left.inSeconds / 60).ceil()}'";
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.bedtime_rounded,
          size: 19,
          color: text == null ? p.ink : color,
        ),
        if (text != null) ...[
          const SizedBox(width: 4),
          Text(
            text,
            style: AppText.body(
              size: 13,
              weight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ],
    );
  }
}

class _UpNextRow extends StatelessWidget {
  const _UpNextRow({
    required this.course,
    required this.lesson,
    required this.number,
    required this.first,
  });
  final Course course;
  final Lesson lesson;
  final int number;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final Duration kept = VoiceMemory.instance.positionOf(lesson.id);
    return InkWell(
      key: ValueKey('up-next-${lesson.id}'),
      onTap: () {
        HapticFeedback.selectionClick();
        VoicePlayer.instance.playLesson(course, lesson);
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(26, 11, 18, 11),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: first
                    ? course.color.withValues(alpha: 0.18)
                    : p.ink.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$number',
                style: AppText.display(
                  size: 16,
                  color: first ? course.color : p.ink.withValues(alpha: 0.7),
                ),
              ),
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
                      color: p.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    kept > Duration.zero
                        ? '${lesson.minutes} min · started'
                        : '${lesson.minutes} min',
                    style: AppText.body(
                      size: 12.5,
                      weight: FontWeight.w500,
                      color: p.ink.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.play_arrow_rounded,
              size: 24,
              color: p.ink.withValues(alpha: 0.42),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return _Tap(
      label: label,
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: p.ink.withValues(alpha: 0.07),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 28, color: p.ink),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.label,
    required this.onTap,
    required this.child,
    this.lit = false,
    this.color,
  });
  final String label;
  final VoidCallback onTap;
  final Widget child;
  final bool lit;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return _Tap(
      label: label,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minWidth: 54),
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 11),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: lit && color != null
              ? color!.withValues(alpha: 0.16)
              : p.ink.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(18),
        ),
        child: child,
      ),
    );
  }
}

class _Tap extends StatelessWidget {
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
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Padding(padding: const EdgeInsets.all(4), child: child),
    ),
  );
}

// ── Sleep timer ─────────────────────────────────────────────────────────

/// The sleep timer's choices: off, minutes, or the end of the lesson.
Future<void> showSleepTimer(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  barrierColor: Colors.black.withValues(alpha: 0.45),
  builder: (_) => const SleepTimerSheet(),
);

class SleepTimerSheet extends StatelessWidget {
  const SleepTimerSheet({super.key});

  static const List<int> minutes = [5, 10, 15, 30, 45, 60];

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final VoicePlayer v = VoicePlayer.instance;
    final Color c = _colorOf(v);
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

        Widget row(String text, bool on, VoidCallback tap, {String? key}) =>
            InkWell(
              key: key == null ? null : ValueKey(key),
              onTap: tap,
              child: Container(
                height: 54,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        text,
                        style: AppText.body(
                          size: 16.5,
                          weight: on ? FontWeight.w700 : FontWeight.w500,
                          color: on ? p.ink : p.ink.withValues(alpha: 0.82),
                        ),
                      ),
                    ),
                    AnimatedOpacity(
                      opacity: on ? 1 : 0,
                      duration: const Duration(milliseconds: 160),
                      child: Icon(Icons.check_rounded, color: c, size: 22),
                    ),
                  ],
                ),
              ),
            );

        return Container(
          key: const ValueKey('sleep-timer'),
          decoration: BoxDecoration(
            color: Color.lerp(p.surfaceRaised, c, 0.03),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom + 10,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              Center(
                child: Container(
                  width: 38,
                  height: 5,
                  decoration: BoxDecoration(
                    color: p.ink.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 10),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: c.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(Icons.bedtime_rounded, color: c, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sleep timer',
                            style: AppText.display(size: 22, color: p.ink),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            v.sleepAtEnd
                                ? 'Stops when this lesson ends'
                                : left != null
                                ? 'Stops in ${voiceTime(left)}'
                                : 'The voice stops on its own',
                            style: AppText.body(
                              size: 13.5,
                              weight: FontWeight.w500,
                              color: left != null || v.sleepAtEnd
                                  ? c
                                  : p.ink.withValues(alpha: 0.55),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: p.ink.withValues(alpha: 0.07)),
              row('Off', off, () => pick(), key: 'sleep-off'),
              for (final int m in minutes)
                row(
                  m == 60 ? '1 hour' : '$m minutes',
                  left != null && v.sleepFor == Duration(minutes: m),
                  () => pick(after: Duration(minutes: m)),
                  key: 'sleep-$m',
                ),
              row(
                'End of this lesson',
                v.sleepAtEnd,
                () => pick(atEnd: true),
                key: 'sleep-end',
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Continue listening ──────────────────────────────────────────────────

/// The lesson last heard, to pick up where it was left: artwork, title,
/// course, how much is left, a line that shows how far; play goes on from
/// there and a tap opens "Now playing" too. Nothing when there is none.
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
        final Color c = last.course.color;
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
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
          child: Material(
            color: Color.lerp(p.surfaceRaised, c, 0.07),
            borderRadius: BorderRadius.circular(20),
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
                    VoiceArtwork(color: c, size: 64, radius: 14),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CONTINUE LISTENING',
                            style: AppText.label(
                              size: 10.5,
                              spacing: 1.4,
                              color: c,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            last.lesson.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.display(size: 17, color: p.ink),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${last.course.title} · $minutesLeft min left',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(
                              size: 12.5,
                              weight: FontWeight.w500,
                              color: p.ink.withValues(alpha: 0.56),
                            ),
                          ),
                          const SizedBox(height: 8),
                          _Line(share: share, color: c, back: p),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _Tap(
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
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          on && v.playing
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 28,
                          color: Colors.black,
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
    );
  }
}
