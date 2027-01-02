/// The whole path of a subject, on a page of its own: one long landscape that
/// begins as the map on Explore does (path_road.dart) and whose road goes on
/// down through every topic, each in its own piece of the world, with its
/// lessons beside it (whole.dart).
///
/// Owner, 1 January 2027: one button on the map for the whole of the road, its
/// top the same as what Explore shows, and the objects beside it.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../analytics.dart';
import '../courses/course_progress.dart';
import '../courses/courses.dart';
import '../courses/cover_print.dart' show coursePicture;
import '../data/topics.dart' show inkOn;
import '../l10n/l10n.dart';
import '../remote/knobs.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/balanced_text.dart';
import '../widgets/fit_text.dart';
import '../widgets/hand_glass.dart' show LiquidGlass;
import '../widgets/press_scale.dart';
import '../widgets/ui.dart' show ScreenView;
import 'path_road.dart' show PathOnward, kRoadInk, kRoadPaper;
import 'path_steps.dart';
import 'paths.dart';
import 'whole.dart';

/// The size of a topic's name beside the road (`path.topicSize`), and of its
/// lessons' under it (`path.lessonSize`).
const RemoteNumber kPathTopicSize = RemoteNumber(
  'path.topicSize',
  fallback: 27,
  min: 20,
  max: 34,
);
const RemoteNumber kPathLessonSize = RemoteNumber(
  'path.lessonSize',
  fallback: 16,
  min: 14,
  max: 20,
);

/// How long the page takes, the first time, to go from the sun down to where
/// the reader is, in milliseconds for each topic it passes (`path.glideMs`);
/// at 0 it opens there.
const RemoteNumber kPathGlideMs = RemoteNumber(
  'path.glideMs',
  fallback: 260,
  min: 0,
  max: 900,
);

/// Opens the whole of [path], at the topic [chapter] where one is asked for.
Future<void> openWholePath(
  BuildContext context,
  AppState app,
  LearnPath path, {
  String? chapter,
  String from = 'path',
}) {
  Analytics.capture('whole path opened', {
    'from': from,
    'path': path.id,
    'chapter': ?chapter,
    'is_plus': app.isPlus,
  });
  return Navigator.of(
    context,
  ).push(wholePathRoute(app: app, path: path, chapter: chapter));
}

/// The way in: the page comes up out of the map, which is its own top.
Route<void> wholePathRoute({
  required AppState app,
  required LearnPath path,
  String? chapter,
  int? won,
}) => AstuteRouteBuilder<void>(
  pageBuilder: (_, _, _) =>
      WholePathPage(app: app, path: path, chapter: chapter, won: won),
  transitionDuration: const Duration(milliseconds: 420),
  reverseTransitionDuration: const Duration(milliseconds: 260),
  transitionsBuilder: (context, animation, _, child) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final Animation<double> t = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: t,
      child: ScaleTransition(
        scale: Tween(begin: 0.94, end: 1.0).animate(t),
        alignment: const Alignment(0, -0.3),
        child: child,
      ),
    );
  },
);

class WholePathPage extends StatefulWidget implements NamedScreen {
  const WholePathPage({
    super.key,
    required this.app,
    required this.path,
    this.chapter,
    this.won,
  });

  final AppState app;
  final LearnPath path;

  /// The topic it opens at; null, the one the reader is in.
  final String? chapter;

  /// The place of the topic just finished, where that is why it opens: it is
  /// marked before the reader's eyes, and the road goes on to the next.
  final int? won;

  @override
  String get screenName => 'whole path';

  @override
  State<WholePathPage> createState() => _WholePathPageState();
}

/// Where a topic's words stand, in points.
typedef _Words = ({double left, double top, double width, double high});

class _WholePathPageState extends State<WholePathPage>
    with TickerProviderStateMixin {
  final ScrollController _scroll = ScrollController();

  /// The ring that goes out from where the reader is: a few times, then it
  /// rests.
  late final AnimationController _ring = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  PathWhole get whole => widget.path.whole!;
  List<PathChapter> get topics => widget.path.chapters;

  /// The topic shown as the one the reader is in, and those shown as done:
  /// they follow what was read a moment later, so that it is seen.
  int _shown = 0;
  final Set<int> _ticked = {};
  bool _moving = false;

  /// The pieces near enough to be drawn.
  (int, int) _near = (0, 1);
  bool _down = false;

  /// 1 where the reader is further down than the page, −1 further up, 0 in
  /// sight.
  int _away = 0;

  // What the page measures, kept between a scroll and the next.
  double _unit = 390 / kWholeGrid;
  double _head = 97;
  double _tall = 844;

  int get _now {
    final PathReader reader = PathReader(widget.app);
    final PathStep? next = reader.next(widget.path);
    if (next == null) return topics.length - 1;
    return math.max(0, topics.indexOf(reader.chapterOf(widget.path, next)));
  }

  Set<int> get _done {
    final PathReader reader = PathReader(widget.app);
    return {
      for (final (int i, PathChapter c) in topics.indexed)
        if (reader.isWhole(c)) i,
    };
  }

  @override
  void initState() {
    super.initState();
    _shown = widget.won ?? _now;
    _ticked.addAll(_done.where((i) => i != widget.won));
    _scroll.addListener(_moved);
    WidgetsBinding.instance.addPostFrameCallback((_) => _arrive());
  }

  @override
  void dispose() {
    _scroll.dispose();
    _ring.dispose();
    super.dispose();
  }

  bool get _still => MediaQuery.disableAnimationsOf(context);

  /// How far down the page is scrolled to have the stop of topic [i] a little
  /// under its middle, with its words over and beside it.
  double _eye(int i) {
    final double most = _scroll.hasClients
        ? _scroll.position.maxScrollExtent
        : double.infinity;
    final PathTopic topic = topics[i].topic!;
    return (_head + topic.y * _unit - _tall * 0.52).clamp(0, most).toDouble();
  }

  Future<void> _glide(double to, int ms) async {
    if (!mounted || !_scroll.hasClients) return;
    if (_still || ms <= 0) return _scroll.jumpTo(to);
    await _scroll.animateTo(
      to,
      duration: Duration(milliseconds: ms),
      curve: Curves.easeInOutCubic,
    );
  }

  Future<void> _wait(int ms) => Future<void>.delayed(
    Duration(milliseconds: _still ? 0 : ms),
  );

  /// Opens where it was asked to, or, the first time the reader sees it, at
  /// the sun, and goes down the whole road to where they are.
  Future<void> _arrive() async {
    if (!mounted) return;
    final String mark = 'seen:${widget.path.id}';
    final int asked = topics.indexWhere((c) => c.id == widget.chapter);
    final bool first =
        widget.won == null &&
        asked < 0 &&
        !_still &&
        kPathGlideMs.value > 0 &&
        !widget.app.pathMarks.containsKey(mark);
    if (!first) {
      _scroll.jumpTo(_eye(asked >= 0 ? asked : _shown));
      _moved();
      if (widget.won == null) return _rest();
      return _onward();
    }
    widget.app.markPaths({mark: '1'});
    // The road is there before it is walked; no longer than a moment.
    await Future.any([
      Future.wait([
        for (final String p in whole.pictures)
          precacheImage(coursePicture(p), context, onError: (_, _) {}),
      ]),
      _wait(1100),
    ]);
    await _wait(250);
    if (!mounted || _scroll.offset > 1) return _rest();
    await _glide(
      _eye(_shown),
      900 + kPathGlideMs.value * (topics.length - _shown),
    );
    _rest();
  }

  void _rest() {
    if (!mounted || _still) return;
    _ring.repeat(count: 6);
  }

  /// The topic just finished is marked, then the road goes on to the next.
  Future<void> _onward() async {
    if (_moving) return;
    _moving = true;
    await _wait(450);
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _ticked
        ..clear()
        ..addAll(_done);
    });
    final int now = _now;
    if (now != _shown) {
      await _wait(650);
      await _glide(_eye(now), 1100);
      if (!mounted) return;
      setState(() => _shown = now);
    }
    _moving = false;
    _rest();
  }

  void _moved() {
    if (!_scroll.hasClients) return;
    final double at = _scroll.offset, piece = kWholePiece * _unit;
    final int last = whole.pictures.length - 1;
    int of(double y) => ((y - _head) / piece).floor().clamp(0, last);
    final (int, int) near = (of(at - 500), of(at + _tall + 700));
    final bool down = at > 12;
    final double by = _eye(_shown) - at;
    final int away = by.abs() < _tall * 0.5 ? 0 : by.sign.toInt();
    if (near == _near && down == _down && away == _away) return;
    setState(() {
      _near = near;
      _down = down;
      _away = away;
    });
  }

  void _open(PathStep step) {
    HapticFeedback.lightImpact();
    openStep(
      context,
      widget.app,
      widget.path,
      step,
      from: 'whole path',
      home: true,
    );
  }

  /// A topic's name opens what is left of it, or its first lesson again.
  void _openTopic(PathChapter topic) {
    final PathReader reader = PathReader(widget.app);
    _open(
      topic.steps.firstWhere(
        (s) => !reader.isDone(s),
        orElse: () => topic.steps.first,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Back from a lesson that closed its topic.
    if ((ModalRoute.isCurrentOf(context) ?? true) &&
        !_moving &&
        (_now != _shown || _done.length != _ticked.length) &&
        widget.won == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && (_now != _shown || _done.length != _ticked.length)) {
          _onward();
        }
      });
    }
    return ScreenView(
      name: 'whole path',
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: widget.path.tone?.first ?? Colors.black,
          body: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.2,
            child: ListenableBuilder(
              listenable: Listenable.merge([
                widget.app,
                CourseProgress.instance,
                CourseCatalog.revision,
              ]),
              builder: (context, _) => LayoutBuilder(
                builder: (context, box) => _page(context, box.biggest),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _page(BuildContext context, Size size) {
    final l = context.l10n;
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final PathReader reader = PathReader(widget.app);
    final LearnPath path = widget.path;
    final Color sky = path.tone?.first ?? Colors.black;
    final Color colour = nightOf(context, path);
    _unit = size.width / kWholeGrid;
    _head = safe.top + 50;
    _tall = size.height;
    final double land = whole.tall * _unit;
    final double under = 118 + safe.bottom;
    final PathStep? next = reader.next(path);
    final PathOnward onward = PathOnward(
      line: wholeLine(context, reader, path, next),
      title: next == null ? null : stepTitle(context, next),
    );
    final double card = onward.heightFor(context, size.width - 24);
    final double bar = safe.bottom > 0 ? safe.bottom - 6 : 14;

    return Stack(
      children: [
        Positioned.fill(
          child: SingleChildScrollView(
            key: const ValueKey('whole-path'),
            controller: _scroll,
            physics: const ClampingScrollPhysics(),
            child: SizedBox(
              height: _head + land + under,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: _head,
                    height: land,
                    child: _Land(whole: whole, near: _near, unit: _unit),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: _head - 1,
                    height: 61,
                    child: _Fade(from: sky, to: sky.withValues(alpha: 0)),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: _head + land - 150,
                    height: 151,
                    child: _Fade(
                      from: whole.foot.withValues(alpha: 0),
                      to: whole.foot,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: _head + land,
                    height: under,
                    child: ColoredBox(color: whole.foot),
                  ),
                  Positioned(
                    left: 24,
                    right: 24,
                    top: _head + 22,
                    child: Semantics(
                      header: true,
                      child: FitText(
                        pathPromise(context, path),
                        key: const ValueKey('whole-promise'),
                        maxLines: 2,
                        minSize: 22,
                        balanced: true,
                        style: AppText.display(
                          size: 30,
                          weight: FontWeight.w600,
                          height: 1.1,
                          spacing: -0.6,
                          color: Colors.white,
                        ).copyWith(shadows: _kShade),
                      ),
                    ),
                  ),
                  for (final (int i, PathChapter c) in topics.indexed) ...[
                    _stop(i, c, colour),
                    _beside(context, size, i, c, reader, colour),
                  ],
                ],
              ),
            ),
          ),
        ),
        // What passes under the clock and the way out goes into the sky.
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: safe.top + 104,
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: _down ? 1 : 0,
              duration: const Duration(milliseconds: 180),
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xE6000000),
                      Color(0x99000000),
                      Color(0x00000000),
                    ],
                    stops: [0, 0.5, 1],
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 190,
          child: IgnorePointer(
            child: _Fade(
              from: whole.foot.withValues(alpha: 0),
              to: whole.foot,
            ),
          ),
        ),
        Positioned(
          left: 20,
          top: safe.top + 8,
          child: _Round(
            key: const ValueKey('whole-close'),
            label: MaterialLocalizations.of(context).closeButtonTooltip,
            icon: Icons.close_rounded,
            onTap: () => Navigator.of(context).maybePop(),
          ),
        ),
        Positioned(
          right: 16,
          bottom: bar + card + 16,
          child: IgnorePointer(
            ignoring: _away == 0,
            child: AnimatedScale(
              scale: _away == 0 ? 0.6 : 1,
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              child: AnimatedOpacity(
                opacity: _away == 0 ? 0 : 1,
                duration: const Duration(milliseconds: 240),
                child: Semantics(
                  button: true,
                  label: l.pathWhereYouAre,
                  child: GestureDetector(
                    key: const ValueKey('whole-here'),
                    onTap: () => _glide(_eye(_shown), 700),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: kRoadPaper,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x80000000),
                            blurRadius: 20,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Icon(
                        _away < 0
                            ? Icons.arrow_upward_rounded
                            : Icons.arrow_downward_rounded,
                        size: 23,
                        color: kRoadInk,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 12,
          right: 12,
          bottom: bar,
          height: card,
          child: Semantics(
            button: next != null,
            child: GestureDetector(
              key: const ValueKey('whole-go'),
              behavior: HitTestBehavior.opaque,
              onTap: next == null ? null : () => _open(next),
              child: onward,
            ),
          ),
        ),
      ],
    );
  }

  /// A topic's stop on the road: its number, the way in where the reader is,
  /// or its tick.
  Widget _stop(int i, PathChapter chapter, Color colour) {
    final PathTopic topic = chapter.topic!;
    final bool done = _ticked.contains(i);
    final bool now = !done && i == _shown;
    const double wide = 46, room = 90;
    return Positioned(
      left: topic.x * _unit - room / 2,
      top: _head + topic.y * _unit - room / 2,
      width: room,
      height: room,
      child: Semantics(
        button: true,
        label: '${i + 1}. ${chapterTitle(context, chapter)}',
        child: GestureDetector(
          key: ValueKey('whole-stop-${topic.id}'),
          behavior: HitTestBehavior.opaque,
          onTap: () => _openTopic(chapter),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (now)
                AnimatedBuilder(
                  animation: _ring,
                  builder: (context, _) {
                    final double t = Curves.easeOut.transform(
                      math.min(1, _ring.value / 0.7),
                    );
                    return Container(
                      width: wide * 1.26 * (1 + 0.5 * t),
                      height: wide * 1.26 * (1 + 0.5 * t),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(
                            alpha: _ring.isAnimating ? 0.85 * (1 - t) : 0,
                          ),
                          width: 3,
                        ),
                      ),
                    );
                  },
                ),
              AnimatedScale(
                scale: now ? 1.26 : 1,
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutBack,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  width: wide,
                  height: wide,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: done
                        ? colour
                        : now
                        ? Colors.white
                        : _kNight,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: done || now ? _kNight : const Color(0xCCFFFFFF),
                      width: now
                          ? 4
                          : done
                          ? 3
                          : 2,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x73000000),
                        blurRadius: 14,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: done
                      ? Icon(
                          Icons.check_rounded,
                          size: 24,
                          color: inkOn(colour),
                        )
                      : now
                      ? const Icon(
                          Icons.play_arrow_rounded,
                          size: 26,
                          color: _kNight,
                        )
                      : Text(
                          '${i + 1}',
                          textScaler: TextScaler.noScaling,
                          style: AppText.display(
                            size: 20,
                            weight: FontWeight.w600,
                            height: 1,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// A topic's name and its lessons, in the half the road leaves free.
  Widget _beside(
    BuildContext context,
    Size size,
    int i,
    PathChapter chapter,
    PathReader reader,
    Color colour,
  ) {
    final String name = chapterTitle(context, chapter);
    final _Words at = _place(context, size, chapter, name);
    final PathStep? next = reader.next(widget.path);
    return Positioned(
      left: at.left,
      top: _head + at.top,
      width: at.width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            key: ValueKey('whole-topic-${chapter.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _openTopic(chapter),
            child: BalancedText(name, style: _name(size.width)),
          ),
          const SizedBox(height: 5),
          for (final PathStep s in chapter.steps)
            _LessonLine(
              key: ValueKey('whole-${s.id}'),
              title: stepTitle(context, s),
              done: reader.isDone(s),
              now: s.id == next?.id,
              locked: reader.isLocked(widget.path, s),
              colour: colour,
              onTap: () => _open(s),
            ),
        ],
      ),
    );
  }

  static TextStyle _name(double width) {
    final double size = math.min(kPathTopicSize.value.toDouble(), width * 0.069);
    return AppText.display(
      size: size,
      weight: FontWeight.w600,
      height: 1.06,
      spacing: -0.015 * size,
      color: Colors.white,
    ).copyWith(shadows: _kShade);
  }

  // Where the words of each topic stand, for the width and the words they
  // were measured with.
  final Map<String, (Object, _Words)> _placed = {};

  /// Where a topic's words go: level with its stop, under the thing that
  /// stands for it, clear of the road all the way down; a little lower where
  /// the road leaves more room there.
  _Words _place(
    BuildContext context,
    Size size,
    PathChapter chapter,
    String name,
  ) {
    final PathTopic topic = chapter.topic!;
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final List<String> lines = [
      for (final PathStep s in chapter.steps) stepTitle(context, s),
    ];
    final Object measured = Object.hash(
      size.width,
      scaler.scale(100),
      name,
      Object.hashAll(lines),
      kPathTopicSize.value,
      kPathLessonSize.value,
    );
    if (_placed[topic.id] case (final Object was, final _Words at)
        when was == measured) {
      return at;
    }
    final TextStyle base = DefaultTextStyle.of(context).style;
    final TextPainter painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: scaler,
      locale: Localizations.maybeLocaleOf(context),
    );
    double high(String text, TextStyle style, double width) {
      painter
        ..text = TextSpan(text: text, style: base.merge(style))
        ..layout(maxWidth: math.max(20, width));
      return painter.height;
    }

    double tall(double width) =>
        high(name, _name(size.width), width) +
        5 +
        lines.fold<double>(
          0,
          (sum, t) =>
              sum +
              _LessonLine.pad * 2 +
              math.max(
                _LessonLine.ring,
                high(t, _LessonLine.style, width - _LessonLine.beside),
              ),
        );
    // The stop on the right has its words on the left, and the other way.
    final bool right = topic.x > kWholeGrid / 2;
    double? least;
    late _Words best;
    for (double down = 0; down <= 170; down += 10) {
      double left = 22, wide = 230;
      final double top = (topic.y - 203 + down) * _unit;
      for (int pass = 0; pass < 2; pass++) {
        final double foot = top + tall(wide);
        final double from = top / _unit - 24, to = foot / _unit + 24;
        final double edge = right
            ? (whole.leftOf(from, to) ?? kWholeGrid) * _unit
            : (whole.rightOf(from, to) ?? 0) * _unit;
        left = right ? 22 : math.max(size.width - 266, edge + 14);
        wide = right
            ? math.min(250, edge - 34)
            : size.width - 16 - left;
        wide = math.max(60, wide);
      }
      final double h = tall(wide);
      final double cost = h + down * 0.12 + (wide < 120 ? 400 : 0);
      if (least == null || cost < least - 0.5) {
        least = cost;
        best = (left: left, top: top, width: wide, high: h);
      }
    }
    painter.dispose();
    _placed[topic.id] = (measured, best);
    return best;
  }
}

const Color _kNight = Color(0xFF101013);

const List<Shadow> _kShade = [
  Shadow(color: Color(0x80000000), blurRadius: 2, offset: Offset(0, 1)),
  Shadow(color: Color(0x80000000), blurRadius: 16),
];

/// What the way on is called at a whole path's foot: where the reader is in
/// the topic, once begun or before.
String wholeLine(
  BuildContext context,
  PathReader reader,
  LearnPath path,
  PathStep? next,
) {
  final l = context.l10n;
  if (next == null) return l.pathWalked;
  return [
    reader.isBegun(path) ? l.pathContinue : l.goalStart,
    lessonWhere(context, reader, next),
  ].join(' · ');
}

/// Which of its topic's lessons [step] is: "Lesson 1 of 4"; how many
/// questions, where it asks.
String lessonWhere(BuildContext context, PathReader reader, PathStep step) =>
    step is ReadStep
    ? context.l10n.lessonOfTotal(step.at + 1, step.topic.lessons.length)
    : context.l10n.pathQuestionsCount(reader.of(step));

/// A lesson beside the road: whether it is done, and its name.
class _LessonLine extends StatelessWidget {
  const _LessonLine({
    super.key,
    required this.title,
    required this.done,
    required this.now,
    required this.locked,
    required this.colour,
    required this.onTap,
  });

  final String title;
  final bool done, now, locked;
  final Color colour;
  final VoidCallback onTap;

  static const double ring = 22, beside = 32, pad = 8;

  static TextStyle get style => AppText.body(
    size: kPathLessonSize.value.toDouble(),
    weight: FontWeight.w600,
    height: 1.18,
    color: Colors.white,
  ).copyWith(shadows: _kShade);

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: PressScale(
        live: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: pad),
          child: Row(
            children: [
              Container(
                width: ring,
                height: ring,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done
                      ? colour
                      : now
                      ? Colors.white
                      : const Color(0x33000000),
                  border: done || now
                      ? null
                      : Border.all(color: const Color(0xB3FFFFFF), width: 1.7),
                  boxShadow: now
                      ? const [
                          BoxShadow(color: Color(0x44FFFFFF), spreadRadius: 4),
                        ]
                      : null,
                ),
                child: done
                    ? Icon(Icons.check_rounded, size: 15, color: inkOn(colour))
                    : now
                    ? const Icon(
                        Icons.play_arrow_rounded,
                        size: 16,
                        color: _kNight,
                      )
                    : locked
                    ? const Icon(
                        Icons.lock_rounded,
                        size: 11,
                        color: Colors.white,
                      )
                    : null,
              ),
              const SizedBox(width: beside - ring),
              Expanded(child: Text(title, style: style)),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The landscape: its light in its own colours until its pieces are there,
/// then the pieces near what the reader looks at.
class _Land extends StatelessWidget {
  const _Land({required this.whole, required this.near, required this.unit});

  final PathWhole whole;
  final (int, int) near;
  final double unit;

  @override
  Widget build(BuildContext context) {
    final int many = whole.pictures.length;
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: whole.tones,
                stops: [
                  for (int i = 0; i < many; i++)
                    math.min(1, (i + 0.5) * kWholePiece / whole.tall),
                ],
              ),
            ),
          ),
        ),
        for (int i = near.$1; i <= near.$2 && i < many; i++)
          Positioned(
            key: ValueKey('whole-piece-$i'),
            left: 0,
            right: 0,
            top: i * kWholePiece * unit,
            child: LandPiece(whole: whole, at: i, unit: unit),
          ),
      ],
    );
  }
}

/// Piece [at] of a landscape, [unit] points to its grid.
class LandPiece extends StatelessWidget {
  const LandPiece({
    super.key,
    required this.whole,
    required this.at,
    required this.unit,
  });

  final PathWhole whole;
  final int at;
  final double unit;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: kWholeGrid * unit,
    child: Image(
      image: coursePicture(whole.pictures[at]),
      width: kWholeGrid * unit,
      fit: BoxFit.fitWidth,
      alignment: Alignment.topCenter,
      gaplessPlayback: true,
      excludeFromSemantics: true,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
      frameBuilder: (_, child, frame, sync) => sync
          ? child
          : AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: const Duration(milliseconds: 260),
              child: child,
            ),
    ),
  );
}

/// The piece of the world a topic stands in, over the whole room it is given:
/// what a lesson of it opens on until it has a picture of its own.
class TopicScene extends StatelessWidget {
  const TopicScene(this.topic, {super.key, this.zoom = 1.3});

  final PathTopic topic;
  final double zoom;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final PathWhole whole = topic.whole;
      final double wide = kWholeGrid / zoom;
      final double unit = box.maxWidth / wide;
      final double high = box.maxHeight / unit;
      // The thing that stands for the topic is over its words, on the side
      // the road leaves free (tool/paths/art).
      final double x = topic.x < kWholeGrid / 2 ? 633 : 167;
      final double y = topic.y - 337;
      final double left = (x - wide * 0.56).clamp(0, kWholeGrid - wide);
      final double top = (y - high * 0.5).clamp(0, whole.tall - high);
      final int first = (top / kWholePiece).floor();
      final int last = ((top + high) / kWholePiece).floor();
      return ClipRect(
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: topic.light.deep)),
            for (int i = first; i <= last && i < whole.pictures.length; i++)
              Positioned(
                left: -left * unit,
                top: (i * kWholePiece - top) * unit,
                child: LandPiece(whole: whole, at: i, unit: unit),
              ),
          ],
        ),
      );
    },
  );
}

class _Fade extends StatelessWidget {
  const _Fade({required this.from, required this.to});

  final Color from, to;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [from, to],
        ),
      ),
    ),
  );
}

/// A round button of dark glass, over a picture.
class _Round extends StatelessWidget {
  const _Round({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox.square(
        dimension: 46,
        child: LiquidGlass(
          circle: true,
          tint: const Color(0xFF101013),
          strength: 2,
          solid: const BoxDecoration(
            color: Color(0xB3000000),
            shape: BoxShape.circle,
          ),
          child: Center(child: Icon(icon, size: 22, color: Colors.white)),
        ),
      ),
    ),
  );
}
