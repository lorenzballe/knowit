import 'dart:math' as math;

import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../legal.dart';
import '../remote/knobs.dart';
import '../state/debug_looks.dart';
import '../theme.dart';
import '../widgets/ambient.dart';
import '../widgets/fit_text.dart';
import '../analytics.dart';
import 'how_screen.dart';
import 'intro_scenes.dart';
import '../books/player_room.dart' show PlayerAway;

/// The welcome: the first thing the app shows, three scenes that say what
/// Astute is, in the subjects' own colours over a dark ground that keeps
/// moving, one look and a swipe at a time.
///
/// 1. Five cards a day, from twenty subjects; every card a question, many
///    of them drawn. The look's own picture (lib/screens/intro_scenes.dart,
///    IntroLook): the mark in orbits carrying the twenty, five real cards
///    fanned, or the twenty fanned like colour swatches, five standing out.
/// 2. Say how sure you are, and Astute shows how often you are right when
///    you are that sure: a card asks, ninety is chosen, ten answered at
///    ninety turn over and seven were right.
/// 3. Every card names its source, and the cards are written with AI and
///    checked: a card's back with its source, and the page How we write
///    the cards a tap away, under the dots.
///
/// It opened on the mark in two orbits until the first run was rebuilt in
/// November 2026, and then on plain black with a real card's question set
/// large and the promise under it, in five scenes. The owner found the
/// question less clear than it was meant to be, and the page less beautiful
/// than the orbits; the orbits alone had said nothing a tester understood
/// before playing a card. So three ways of opening are tried, each with
/// the colour and the movement of the first and the plainness of the
/// second, and fewer scenes.
///
/// Swipe left or tap for the next scene, swipe right for the previous. The
/// one way on is the button at the foot, "Start reading", and it asks for
/// nothing: no account is made here, and the question about usage data
/// waits for the end of the first day, on its shelf. A "Skip" in the corner
/// used to do exactly what the button did. A reader who already has an
/// account finds a quiet "Sign in" under the button; everyone else is
/// offered an account once there is a streak worth keeping, after the
/// first finished day, and in Profile.
///
/// It used to lead with Apple and Google, two large white buttons over a
/// faint "Continue without an account". The largest button is the one most
/// people press, and while sign-in was broken in review, the first thing
/// the app did for a new reader was fail.
///
/// Where the words sit, scene after scene: the same place.
///
/// The copy used to be anchored by its foot, above the dots, so a title set
/// larger or a subtitle a line longer started higher — and five scenes read
/// as words drifting up and down while the picture held still. Now the
/// title's box starts a fixed distance under the picture's band, is a fixed
/// height with the title centred in it, and the subtitle starts a fixed
/// distance under that; the dots follow at a fixed distance again. Named
/// here so the layout check can hold the app to them.
const double kIntroCopyGap = 14;
// Two lines of the scene title at its full size, Fraunces at 30 with lines
// 1.1 apart: a title that needs both fills the box, and one that needs one
// sits in the middle of it. (A title of two lines is hung from the top of
// the box it is given, so the box is no taller than they are.)
const double kIntroTitleBox = 66;
const double kIntroSubtitleGap = 12;
const double kIntroSubtitleSize = 17.5;
const double kIntroSubtitleLeading = 1.44;

/// The words, title box to the foot of a two-line subtitle. The audit holds
/// every language to two lines, so this is what the words take at most.
const double kIntroCopyHeight =
    kIntroTitleBox +
    kIntroSubtitleGap +
    2 * kIntroSubtitleSize * kIntroSubtitleLeading;
const double kIntroDotsGap = 18;
const double kIntroDotsHeight = 7 + 2 * 6;

/// How many scenes the welcome has.
const int kIntroScenes = 5;

/// The scene that names the source, under which the way to how the cards
/// are written stands.
const int kIntroSourceScene = 3;

/// The scenes after the first, by name and in order (`intro.scenes`): the
/// twenty subjects, how sure, the source, tomorrow. The first is always the
/// name over the look's picture, so it is not in the list; and the source's
/// is always one of them, as the one place in the opening that says the cards
/// are written with AI.
const RemoteParts kIntroParts = RemoteParts(
  'intro.scenes',
  fallback: ['subjects', 'sure', 'source', 'tomorrow'],
  always: ['source'],
);

/// Under the dots: the swipe hint on the first scene and the way to How we
/// write the cards on the last, with the room a line of either takes in any
/// language; and on every scene the least room there is between the dots
/// and the buttons.
const double kIntroHintSlot = 26;

/// How the room left over is shared, above the picture against below the
/// dots. Mostly above: the picture, the words and the dots stay close to
/// the buttons, and a taller phone shows more sky under its notch rather
/// than a wider gap over its buttons.
const int kIntroSpareAbove = 3;
const int kIntroSpareBelow = 1;

/// Where the column starts under the safe area.
const double kIntroTop = 14;

/// The margin down each side of the screen: the words and the buttons keep
/// it.
const double kIntroSide = 22;

/// The least height the picture is worth drawing at. At a larger text size
/// the words take the room the picture had, and a picture squeezed below
/// this is a smudge: it goes, and the words and the buttons keep their size.
const double kIntroLeastBand = 120;

/// The intro's words at the reader's text size: the box the titles are
/// centred in, and the room under it the subtitles take, each the largest
/// any of the scenes needs, so the words still sit in one place scene
/// after scene. Measured the way FitText sets them, which is how they are
/// drawn. At the default size it is the constants above to the point; it
/// only grows.
class _CopyRoom {
  const _CopyRoom({required this.titleBox, required this.subtitles});

  final double titleBox;
  final double subtitles;

  double get height => titleBox + kIntroSubtitleGap + subtitles;

  static _CopyRoom of(BuildContext context, double width) {
    final l = context.l10n;
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final TextStyle base = DefaultTextStyle.of(context).style;
    final TextDirection direction = Directionality.of(context);
    double fitted(
      String text,
      TextStyle style, {
      required int maxLines,
      required double minSize,
      required double width,
    }) {
      final TextStyle at = base.merge(style);
      TextPainter laidOut(double size, int? lines) => TextPainter(
        text: TextSpan(
          text: text,
          style: at.copyWith(fontSize: size),
        ),
        maxLines: lines,
        textAlign: TextAlign.center,
        textDirection: direction,
        textScaler: scaler,
      )..layout(maxWidth: width);
      double size = at.fontSize ?? 14;
      while (size > minSize) {
        final TextPainter painter = laidOut(size, maxLines);
        final bool fits = !painter.didExceedMaxLines;
        painter.dispose();
        if (fits) break;
        size -= 1;
      }
      final TextPainter painter = laidOut(
        size,
        size <= minSize ? null : maxLines,
      );
      final double height = painter.height;
      painter.dispose();
      return height;
    }

    double titleBox = kIntroTitleBox;
    double subtitles = 2 * kIntroSubtitleSize * kIntroSubtitleLeading;
    for (int i = 0; i < kIntroScenes; i++) {
      final (String title, String sub) = _SceneCopy.words(l, i);
      titleBox = math.max(
        titleBox,
        fitted(
          title,
          _SceneCopy.titleStyle,
          maxLines: 2,
          minSize: 24,
          width: width,
        ),
      );
      subtitles = math.max(
        subtitles,
        fitted(
          sub,
          _SceneCopy.subtitleStyle,
          maxLines: 2,
          minSize: 14,
          width: math.min(_SceneCopy.subtitleWidth, width),
        ),
      );
    }
    return _CopyRoom(titleBox: titleBox, subtitles: subtitles);
  }
}

class IntroScreen extends StatefulWidget {
  const IntroScreen({
    super.key,
    required this.onContinue,
    required this.onSignIn,
    this.look,
  });

  /// "Start reading", and where a sign-in lands once it is done.
  final VoidCallback onContinue;

  /// Which of the welcome's three ways it opens: as the server gives this
  /// reader, or the developer tools picked (introLookFor); null, the one
  /// that ships.
  final IntroLook? look;

  /// Offers Apple and Google on a sheet of their own, for a reader who
  /// already has an account. True once they are signed in; anything else —
  /// "Not now", a sheet swiped away, a sign-in that did not work — leaves
  /// them exactly where they were.
  final Future<bool> Function(BuildContext context) onSignIn;

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  /// The scenes this welcome turns through, each by its number as built: as
  /// it opened, like the look.
  late final List<int> _scenes = [
    0,
    for (final String name in kIntroParts.value)
      1 + kIntroParts.fallback.indexOf(name),
  ];

  /// The look, as the welcome opened: one that arrives from the server
  /// while it is up waits for the next welcome rather than redraw this one.
  late final IntroLook _look = widget.look ?? DebugLooks.introShips;

  /// Where in [_scenes] the welcome stands, and the scene there.
  int _at = 0;
  int get _scene => _scenes[_at];
  double _dragX = 0;
  double _moved = 0;

  List<Color> get _blooms => kSceneBlooms[_scene % kSceneBlooms.length];

  /// When the scene now showing came up, for how long it held the reader.
  final Stopwatch _sceneClock = Stopwatch()..start();

  void _go(int i, {required String by}) {
    final int to = i % _scenes.length;
    // The intro, scene by scene: which one was left for which, how, and
    // after how long, in which look. Each by its number as built, so it is
    // the same scene in any order.
    Analytics.capture('intro scene changed', {
      'from': _scene + 1,
      'to': _scenes[to] + 1,
      'by': by,
      'ms_on_scene': _sceneClock.elapsedMilliseconds,
      'look': _look.name,
    });
    _sceneClock
      ..reset()
      ..start();
    setState(() => _at = to);
  }

  void _next({String by = 'tap'}) => _go(_at + 1, by: by);

  void _prev() =>
      _go(_at == 0 ? _scenes.length - 1 : _at - 1, by: 'swipe back');

  /// The way on, "Start reading": said with the scene it left from.
  void _start() {
    Analytics.capture('intro skipped', {
      'at_scene': _scene + 1,
      'ms_on_scene': _sceneClock.elapsedMilliseconds,
      'by': 'start reading',
      'look': _look.name,
    });
    widget.onContinue();
  }

  /// How the cards are written, from the scene that says they are written
  /// with AI: the page that says how, over the intro, and back.
  void _openHow() {
    Analytics.capture('intro how opened', {
      'at_scene': _scene + 1,
      'look': _look.name,
    });
    Navigator.of(context)
        .push(AstuteRoute<void>(builder: (_) => const HowScreen()));
  }

  // Nothing of a small player over its foot: a button to go on stands
  // there (BookPlayerRoom).
  @override
  Widget build(BuildContext context) =>
      PlayerAway(child: Builder(builder: _built));

  Widget _built(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: (_) {
          _dragX = 0;
          _moved = 0;
        },
        onHorizontalDragUpdate: (d) {
          _dragX += d.delta.dx;
          _moved = math.max(_moved, _dragX.abs());
        },
        onHorizontalDragEnd: (_) {
          if (_dragX < -50) {
            _next(by: 'swipe');
          } else if (_dragX > 50) {
            _prev();
          }
        },
        onTap: () {
          if (_moved < 8) _next();
        },
        child: Stack(
          children: [
            // The subjects' colours, drifting, from the first scene on: the
            // page of plain black that opened it before was the one the
            // owner found less alive than the orbits it replaced.
            Positioned.fill(
              child: Stack(
                key: const ValueKey('intro-ambient'),
                children: [
                  Positioned.fill(child: AmbientBlooms(colors: _blooms)),
                  const Positioned.fill(child: Bokeh()),
                  const Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: LightSweep(),
                  ),
                ],
              ),
            ),

            // What makes the words readable: the blooms go dark under them.
            const Positioned.fill(child: _Scrim()),

            SafeArea(
              child: Pad(
                padding: const EdgeInsets.fromLTRB(0, kIntroTop, 0, 26),
                child: LayoutBuilder(
                  builder: (context, page) => Column(
                    children: [
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, room) {
                            // The words at the reader's text size, and the
                            // hint's line with them: at the default size the
                            // constants above, and larger only where a larger
                            // size needs it.
                            final _CopyRoom copy = _CopyRoom.of(
                              context,
                              room.maxWidth - 2 * kIntroSide,
                            );
                            final double hintSlot = math.max(
                              kIntroHintSlot,
                              6 +
                                  MediaQuery.textScalerOf(context).scale(12.5) *
                                      1.4,
                            );
                            // The picture's band is as tall as the screen's
                            // width wants it, or as tall as the room above the
                            // buttons allows once the words, the dots and the
                            // hint have taken theirs: a short phone gets a
                            // smaller picture, never a picture over the words.
                            // Squeezed below what it is worth drawing at — the
                            // larger text sizes — it gives its room to the
                            // words rather than shrink to a dot.
                            final double wanted =
                                room.maxWidth * _SceneStage.ratio;
                            final double spare =
                                room.maxHeight -
                                kIntroCopyGap -
                                copy.height -
                                kIntroDotsGap -
                                kIntroDotsHeight -
                                hintSlot;
                            final double fits = math.max(
                              0,
                              math.min(wanted, spare),
                            );
                            final double band = fits < kIntroLeastBand
                                ? 0
                                : fits;
                            final List<Widget> words = [
                              Pad(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: kIntroSide,
                                ),
                                // Pinned by the top: the copy going out and the
                                // copy coming in share a top edge, so nothing
                                // jumps.
                                child: _Swap(
                                  scene: _scene,
                                  alignment: Alignment.topCenter,
                                  child: _SceneCopy(
                                    index: _scene,
                                    titleBox: copy.titleBox,
                                  ),
                                ),
                              ),
                              const SizedBox(height: kIntroDotsGap),
                              _Dots(
                                key: const ValueKey('intro-dots'),
                                count: _scenes.length,
                                active: _at,
                                onTap: (i) => _go(i, by: 'dot'),
                              ),
                              // Under the dots, one line: on the first scene
                              // that there is more to swipe to, on the
                              // source's the way to how the cards are
                              // written, which that scene says are written
                              // with AI.
                              SizedBox(
                                height: hintSlot,
                                child: _scene == kIntroSourceScene
                                    ? _HowLink(onTap: _openHow)
                                    : AnimatedOpacity(
                                        opacity: _moved == 0 && _scene == 0
                                            ? 1
                                            : 0,
                                        duration: const Duration(
                                          milliseconds: 350,
                                        ),
                                        child: Pad(
                                          padding: const EdgeInsets.only(
                                            top: 6,
                                          ),
                                          child: Text(
                                            context.l10n.swipeToSeeMore,
                                            textAlign: TextAlign.center,
                                            style: AppText.body(
                                              size: 12.5,
                                              weight: FontWeight.w500,
                                              color: Colors.white.withValues(
                                                alpha: 0.4,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                              ),
                            ];
                            // The words alone, at the very largest sizes, can
                            // be taller than the room: they scroll then, under
                            // the buttons, rather than run into them.
                            if (spare + kIntroCopyGap < 0) {
                              return SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: words,
                                ),
                              );
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Spacer(flex: kIntroSpareAbove),
                                // The picture runs off both sides, so there
                                // is nothing to see the end of, and keeps the
                                // same size whatever the words under it say.
                                // A drawing, not words to read: its few words
                                // are part of the picture, drawn at the size
                                // the picture is, and the title and the line
                                // under it say what it shows.
                                if (band > 0) ...[
                                  SizedBox(
                                    height: band,
                                    // Pictures: the title and the line under
                                    // them say what they show, and are what
                                    // a screen reader reads.
                                    child: ExcludeSemantics(
                                      child: MediaQuery.withNoTextScaling(
                                        child: _SceneStage(
                                          key: const ValueKey('intro-stage'),
                                          child: _Swap(
                                            scene: _scene,
                                            child: KeyedSubtree(
                                              key: ValueKey(
                                                'intro-${_look.name}-$_scene',
                                              ),
                                              child: introScene(_look, _scene),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: kIntroCopyGap),
                                ],
                                ...words,
                                const Spacer(flex: kIntroSpareBelow),
                              ],
                            );
                          },
                        ),
                      ),
                      // The foot never takes more than three quarters of the
                      // page: past that — the largest text sizes in the
                      // longest languages — it scrolls within itself rather
                      // than push the page off the screen.
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: page.maxHeight * 0.75,
                        ),
                        child: SingleChildScrollView(
                          child: Pad(
                            padding: const EdgeInsets.symmetric(
                              horizontal: kIntroSide,
                            ),
                            child: _StartBlock(
                              onStart: _start,
                              onSignIn: () async {
                                if (await widget.onSignIn(context)) {
                                  widget.onContinue();
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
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

/// Darkens the lower half of the blooms, so the words sit on black rather
/// than on a wash of colour.
class _Scrim extends StatelessWidget {
  const _Scrim();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0),
              Colors.black.withValues(alpha: 0),
              Colors.black.withValues(alpha: 0.86),
              Colors.black.withValues(alpha: 0.96),
              Colors.black.withValues(alpha: 0.98),
            ],
            // Fully dark by the row the copy starts on.
            stops: const [0, 0.30, 0.42, 0.56, 1],
          ),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

/// Gives a scene the whole width of the screen.
///
/// The scenes are drawn on a band 344 by 252, and the stage is given a band
/// of the same shape as wide as the screen. The drawing is laid out at the
/// size it was drawn for and then fitted to the stage, so it lands exactly
/// on it: the top of the drawing on the top of the band, the bottom on the
/// bottom. On a phone too short for that band the stage is shallower, and
/// the drawing is fitted to its height instead, smaller and centred.
///
/// It used to be scaled in place instead, and the box it was scaled from
/// took the stage's size, not the drawing's — so the drawing sat at the top
/// of a box larger than itself and the scale, running from the middle of
/// that box, pushed it twenty points above the band on every phone. Cards
/// ran off under the notch, and the mark rode high.
class _SceneStage extends StatelessWidget {
  const _SceneStage({super.key, required this.child});

  /// The band the scenes are drawn for.
  static const double width = kIntroBandWidth;
  static const double bandHeight = kIntroBandHeight;
  static const double ratio = bandHeight / width;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      // Contain, not fill: the stage is the band's shape to within a
      // rounding, or shallower on a short phone, and contain never
      // stretches a drawing over either.
      fit: BoxFit.contain,
      child: SizedBox(width: width, height: bandHeight, child: child),
    );
  }
}

/// Fades and lifts whatever changes when the scene does.
class _Swap extends StatelessWidget {
  const _Swap({
    required this.scene,
    required this.child,
    this.alignment = Alignment.center,
  });

  final int scene;
  final Widget child;

  /// Where the one going out and the one coming in are held together. The
  /// drawings sit in the middle of their band, and the words hang from the
  /// top of theirs.
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 700),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.965, end: 1).animate(animation),
          child: child,
        ),
      ),
      // Unclipped: the cards' shadows fall past the band's edge, and the
      // words never reach the edge of theirs.
      layoutBuilder: (current, previous) => Stack(
        alignment: alignment,
        clipBehavior: Clip.none,
        children: [...previous, ?current],
      ),
      child: KeyedSubtree(key: ValueKey(scene), child: child),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({
    super.key,
    required this.count,
    required this.active,
    required this.onTap,
  });

  final int count;
  final int active;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < count; i++)
          GestureDetector(
            onTap: () => onTap(i),
            child: Pad(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == active
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.26),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SceneCopy extends StatelessWidget {
  const _SceneCopy({required this.index, this.titleBox = kIntroTitleBox});

  final int index;

  /// The box the title is centred in: [kIntroTitleBox], or what the largest
  /// title takes at the reader's text size (see [_CopyRoom]).
  final double titleBox;

  /// The widest a subtitle runs.
  static const double subtitleWidth = 302;

  /// Each scene's title and line, from the translations: what Astute is,
  /// one thing a scene — five cards a day from twenty subjects; how sure,
  /// against how often right; and the source every card names.
  static (String, String) words(AppLocalizations l, int index) =>
      switch (index) {
        0 => (l.introFiveTitle, l.introFiveLine),
        1 => (l.introTopicsTitle, l.introMixLine),
        2 => (l.introSureTitle, l.introSureLine),
        3 => (l.introSourceTitle, l.introSourceLine),
        _ => (l.introThirtyTitle, l.introThirtyLine),
      };

  /// Fraunces at 30, every scene's, as the name over the first picture is
  /// set and as the app sets a card's question: the welcome reads as a page
  /// of the magazine it opens. It was Figtree at 700, standing in for the
  /// canvas's Outfit, which the app does not ship.
  static final TextStyle titleStyle = AppText.display(
    size: 30,
    weight: FontWeight.w600,
    height: 1.1,
    spacing: -1,
    color: Colors.white,
  );

  static final TextStyle subtitleStyle = AppText.body(
    size: kIntroSubtitleSize,
    height: kIntroSubtitleLeading,
    color: Colors.white.withValues(alpha: 0.58),
  );

  @override
  Widget build(BuildContext context) {
    final (String title, String sub) = words(context.l10n, index);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // A box of one height with the title centred in it: centred in the
        // same box, every title's middle lands on the same line. A title
        // takes two lines when it needs them, and a size smaller before a
        // third.
        SizedBox(
          height: titleBox,
          child: Center(
            child: FitText(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              minSize: 24,
              balanced: true,
              style: titleStyle,
            ),
          ),
        ),
        const SizedBox(height: kIntroSubtitleGap),
        // Two lines, in whatever size two lines take: the same style on
        // every scene, so the second line lands where it did on the last.
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: subtitleWidth),
          child: FitText(
            sub,
            maxLines: 2,
            minSize: 14,
            textAlign: TextAlign.center,
            balanced: true,
            style: subtitleStyle,
          ),
        ),
      ],
    );
  }
}

/// The foot of every scene: "Start reading", the way in for a reader who
/// already has an account, and the terms.
class _StartBlock extends StatelessWidget {
  const _StartBlock({required this.onStart, required this.onSignIn});

  final VoidCallback onStart;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      children: [
        _WhiteButton(
          key: const ValueKey('intro-start'),
          label: l.startReading,
          onTap: onStart,
        ),
        const Gap(4),
        // Quiet, and the whole line is the target: a reader with an
        // account looks for it, and nobody else trips on it.
        Semantics(
          button: true,
          label: '${l.haveAnAccount} ${l.signInLink}',
          excludeSemantics: true,
          child: GestureDetector(
            key: const ValueKey('intro-sign-in'),
            behavior: HitTestBehavior.opaque,
            onTap: onSignIn,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Pad(
                padding: const EdgeInsets.fromLTRB(0, 10, 0, 8),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: l.haveAnAccount),
                      const TextSpan(text: ' '),
                      TextSpan(
                        text: l.signInLink,
                        style: AppText.body(
                          size: 15,
                          weight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.92),
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: AppText.body(
                    size: 15,
                    weight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ),
          ),
        ),
        // The small print grows with the text size up to half as large
        // again, and no further: past that it would take the screen from
        // the way in.
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.5,
          child: const TermsLine(),
        ),
      ],
    );
  }
}

/// Under the dots on the scene that says the cards are written with AI:
/// the way to the page that says how ("How cards are written"), a quiet
/// line in the hint's place, which is the same height on every scene, so
/// nothing moves for it.
class _HowLink extends StatelessWidget {
  const _HowLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String label = context.l10n.howPillsAreWritten;
    final Color ink = Colors.white.withValues(alpha: 0.62);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        key: const ValueKey('intro-how'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Pad(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      AppText.body(
                        size: 12.5,
                        weight: FontWeight.w600,
                        color: ink,
                      ).copyWith(
                        decoration: TextDecoration.underline,
                        decorationColor: Colors.white.withValues(alpha: 0.28),
                      ),
                ),
              ),
              const Gap.across(2),
              Icon(Icons.chevron_right_rounded, size: 16, color: ink),
            ],
          ),
        ),
      ),
    );
  }
}

/// The line under the intro's buttons, with the terms and the privacy
/// policy in it as links that open them: Apple's licence on an iPhone, the
/// site's own terms everywhere else (termsUrlFor), and the site's policy.
/// A line saying the reader agrees to pages they cannot open is a line
/// nobody can hold them to.
class TermsLine extends StatefulWidget {
  const TermsLine({super.key});

  @override
  State<TermsLine> createState() => _TermsLineState();
}

class _TermsLineState extends State<TermsLine> {
  late final TapGestureRecognizer _terms = TapGestureRecognizer()
    ..onTap = () => _open('terms', termsUrlFor(Theme.of(context).platform));
  late final TapGestureRecognizer _privacy = TapGestureRecognizer()
    ..onTap = () => _open('privacy', kPrivacyUrl);

  void _open(String page, String url) {
    Analytics.capture('legal page opened', {'page': page, 'from': 'intro'});
    openLink(url);
  }

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final TextStyle link =
        AppText.body(
          size: 12.5,
          height: 1.5,
          weight: FontWeight.w600,
          color: Colors.white.withValues(alpha: 0.6),
        ).copyWith(
          decoration: TextDecoration.underline,
          decorationColor: Colors.white.withValues(alpha: 0.3),
        );
    // The sentence is asked for with a mark where each link goes, so that
    // every language puts them where its own grammar wants them, and the
    // links are laid in where the marks are.
    const String terms = '\u0001', privacy = '\u0002';
    final String line = l.termsLine(terms, privacy);
    final List<InlineSpan> spans = [];
    final StringBuffer words = StringBuffer();
    void flush() {
      if (words.isEmpty) return;
      spans.add(TextSpan(text: words.toString()));
      words.clear();
    }

    for (final String char in line.split('')) {
      if (char == terms || char == privacy) {
        flush();
        final bool isTerms = char == terms;
        spans.add(
          TextSpan(
            text: isTerms ? l.termsLineTerms : l.termsLinePrivacy,
            style: link,
            recognizer: isTerms ? _terms : _privacy,
          ),
        );
      } else {
        words.write(char);
      }
    }
    flush();
    // One line, always (owner, 11 December 2026): where a language or a
    // narrow phone would wrap it, the line is set a touch smaller instead.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text.rich(
        TextSpan(children: spans),
        key: const ValueKey('intro-terms'),
        textAlign: TextAlign.center,
        maxLines: 1,
        softWrap: false,
        style: AppText.body(
          size: 12.5,
          height: 1.5,
          color: Colors.white.withValues(alpha: 0.34),
        ),
      ),
    );
  }
}

/// The white button the intro's foot is built on: a finger and a half
/// high, and taller when a longer language or a larger text size needs a
/// second line — the words wrap rather than end in dots.
class _WhiteButton extends StatefulWidget {
  const _WhiteButton({super.key, required this.label, required this.onTap});

  final String label;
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
              constraints: const BoxConstraints(minHeight: 57),
              padding: margins(
                context,
                const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              ),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: rounded(15),
              ),
              child: Text(
                widget.label,
                textAlign: TextAlign.center,
                style: AppText.body(
                  size: 17,
                  weight: FontWeight.w600,
                  spacing: -0.2,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
