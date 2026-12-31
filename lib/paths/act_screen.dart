/// A step to read or to do (acts.dart), or the questions a chapter ends on,
/// on a screen of its own: the way out and a bar with a notch for each thing
/// in it, the thing itself (play/), and, when all of it is done, what stands
/// after every step of a path: how the chapter goes, and the way to the next.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../analytics.dart';
import '../books/dock_foot.dart' show DockFootless;
import '../data/genre_names.dart' show languageOf;
import '../data/topics.dart' show inkOn;
import '../l10n/l10n.dart';
import '../measure/screens.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/glass_round.dart';
import '../widgets/pill_card_stack.dart' show kDeckMargin;
import '../widgets/premium.dart' show requirePlus;
import 'acts.dart';
import 'chapter_end.dart' show PathCheckEnd;
import 'path_steps.dart';
import 'paths.dart';
import 'play/line_play.dart';
import 'play/match_play.dart';
import 'play/order_play.dart';
import 'play/page_play.dart';
import 'play/sort_play.dart';
import 'play/spot_play.dart';
import 'play/stage.dart';
import 'play/story_play.dart';
import 'play/talk_play.dart';
import 'sign.dart';

class ActScreen extends StatefulWidget implements NamedScreen {
  const ActScreen({
    super.key,
    required this.app,
    required this.path,
    required this.step,
    this.turn = 0,
    this.free,
    this.home = true,
  });

  final AppState app;
  final LearnPath path;

  /// Something to read or to do, or a chapter's questions, where the document
  /// has its own for it ([CheckStep.own]).
  final PathStep step;

  /// For a chapter's questions, which time this is: others each time.
  final int turn;

  /// How many of its screens are open on the reader's plan; null, all.
  final int? free;

  /// Whether the path is the page under this one.
  final bool home;

  @override
  String get screenName => 'path act';

  @override
  State<ActScreen> createState() => _ActScreenState();
}

class _ActScreenState extends State<ActScreen> {
  final ValueNotifier<double> _wash = ValueNotifier(0);
  final ValueNotifier<({Color colour, Duration turn})?> _ground = ValueNotifier(
    null,
  );
  final Stopwatch _clock = Stopwatch()..start();
  late final PathReader _reader = PathReader(widget.app);
  double _at = 0;
  bool _done = false, _over = false;
  late int? _free = widget.free;

  /// Whether each of a chapter's questions was right, once all are answered.
  List<bool> _each = const [];

  @override
  void dispose() {
    _wash.dispose();
    _ground.dispose();
    super.dispose();
  }

  void _go(num things) {
    if (mounted) setState(() => _at = things.toDouble());
  }

  /// What is played: the step's own, or the questions of its chapter.
  PathAct _act(BuildContext context) => switch (widget.step) {
    final CheckStep check => askedAct(
      check.chapter,
      languageOf(context.l10n),
      title: context.l10n.pathCheck,
      count: kPathQuestions.value,
      turn: widget.turn,
    ),
    final PathStep step => (step as ActStep).inLanguage(
      languageOf(context.l10n),
    ),
  };

  void _finish([int? right, List<bool>? each]) {
    final PathAct act = _act(context);
    _go(act.count);
    if (_done) return;
    _done = true;
    final String chapter = _reader.chapterOf(widget.path, widget.step).id;
    switch (widget.step) {
      case final ActStep step:
        _reader.finish(
          step,
          score: right == null || !act.scored
              ? null
              : (right: right, of: act.outOf),
        );
        Analytics.capture('path act done', {
          'path': widget.path.id,
          'chapter': chapter,
          'step': act.id,
          'kind': act.kind,
          'right': ?right,
          'of': act.outOf,
          'seconds': _clock.elapsed.inSeconds,
          'is_plus': widget.app.isPlus,
        });
      default:
        _each = each ?? const [];
        _reader.answered(widget.step as CheckStep, _each);
        Analytics.capture('path check taken', {
          'path': widget.path.id,
          'chapter': chapter,
          'right': right ?? 0,
          'of': act.outOf,
          'seconds': _clock.elapsed.inSeconds,
          'is_plus': widget.app.isPlus,
        });
    }
  }

  void _leave() {
    if (!mounted) return;
    HapticFeedback.lightImpact();
    if (widget.step case final CheckStep check) {
      Navigator.of(context).pushReplacement(
        AstuteRoute<void>(
          builder: (_) => PathCheckEnd(
            app: widget.app,
            path: widget.path,
            check: check,
            right: _each,
            home: widget.home,
          ),
        ),
      );
      return;
    }
    setState(() => _over = true);
  }

  /// The rest of a step that is Astute+'s, opened where the reader stands.
  void _open() => requirePlus(context, widget.app, () {
    if (mounted) setState(() => _free = null);
  }, source: 'path');

  /// Where the step stands in its chapter, and how long it takes.
  String? _place(PathChapter chapter) {
    final l = context.l10n;
    final int at = chapter.steps.indexWhere((s) => s.id == widget.step.id);
    return [
      if (at >= 0 && !chapter.isDeeper) l.pathStepOf(at + 1, chapter.steps.length),
      l.minutesLabel(widget.step.minutes),
    ].join(' · ');
  }

  /// The step after this one, and the way to it: in this one's place, so that
  /// going back goes back to the chapter.
  ActNext? _next(BuildContext context) {
    final PathStep? next = _reader.next(widget.path);
    if (next == null) return null;
    return (
      title: stepTitle(context, next),
      go: () {
        final NavigatorState nav = Navigator.of(context)..pop();
        openStep(
          nav.context,
          widget.app,
          widget.path,
          next,
          from: 'next step',
          home: widget.home,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => ScreenView(
    name: 'path act',
    child: DockFootless(child: Builder(builder: _built)),
  );

  Widget _built(BuildContext context) {
    final Palette p = context.p;
    final PathChapter chapter = _reader.chapterOf(widget.path, widget.step);
    final PathLook look = lookOf(context, widget.path, chapter);
    final Color line = struckOn(context, look.colour);
    final bool still = MediaQuery.disableAnimationsOf(context);
    final ActStage stage = ActStage(
      app: widget.app,
      look: look,
      language: languageOf(context.l10n),
      wash: _wash,
      ground: _ground,
      at: _go,
      done: _finish,
      leave: _leave,
      title: stepTitle(context, widget.step),
      place: _place(chapter),
      sign: hasSign(widget.app, widget.path)
          ? PathSign(widget.path, chapter: chapter, colour: look.colour)
          : null,
      over: widget.step is CheckStep ? context.l10n.pathCheck : null,
      free: widget.app.isPlus ? null : _free,
      open: _open,
      next: () => _next(context),
      back: () =>
          backToPath(context, widget.app, widget.path, home: widget.home),
    );
    final PathAct act = _act(context);
    return ListenableBuilder(
      listenable: Listenable.merge([_wash, _ground]),
      builder: (context, child) {
        // What a page of ours has put the screen in, or the screen's own
        // colour on its way to the chapter's.
        final ({Color colour, Duration turn})? own = _over
            ? null
            : _ground.value;
        final double w = _over ? 0 : _wash.value;
        final Color track = p.isDark ? const Color(0xFF2A2A31) : p.line;
        _Paint mixed(Color ground, Color ink) => _Paint(
          ground: ground,
          ink: ink,
          ring: ink.withValues(alpha: 0.3),
          fill: ink,
          track: ink.withValues(alpha: 0.2),
        );
        final _Paint paint = own != null
            ? mixed(own.colour, inkOn(own.colour))
            : _Paint.lerp(
                _Paint(
                  ground: p.surface,
                  ink: p.ink,
                  ring: p.line,
                  fill: line,
                  track: track,
                ),
                mixed(look.colour, look.ink),
                w,
              );
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: paint.ground.computeLuminance() > 0.35
              ? SystemUiOverlayStyle.dark
              : SystemUiOverlayStyle.light,
          child: TweenAnimationBuilder<_Paint>(
            tween: _PaintTween(end: paint),
            duration: still ? Duration.zero : own?.turn ?? Duration.zero,
            builder: (context, now, child) => Scaffold(
              backgroundColor: now.ground,
              body: SafeArea(
                child: Column(
                  children: [
                    _Top(
                      ink: now.ink,
                      ring: now.ring,
                      fill: now.fill,
                      track: now.track,
                      count: act.count,
                      at: _over ? null : _at,
                    ),
                    Expanded(child: child!),
                  ],
                ),
              ),
            ),
            child: child,
          ),
        );
      },
      child: AnimatedSwitcher(
        duration: Duration(milliseconds: still ? 0 : 520),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeOutCubic,
        transitionBuilder: (child, t) {
          final bool end = child.key == const ValueKey('act-end');
          return SlideTransition(
            position: Tween(
              begin: Offset(end ? 1 : -0.28, 0),
              end: Offset.zero,
            ).animate(t),
            child: end ? child : FadeTransition(opacity: t, child: child),
          );
        },
        layoutBuilder: (now, before) =>
            Stack(fit: StackFit.expand, children: [...before, ?now]),
        child: _over
            ? Pad(
                key: const ValueKey('act-end'),
                padding: const EdgeInsets.fromLTRB(
                  kDeckMargin,
                  12,
                  kDeckMargin,
                  12,
                ),
                child: PathStepEnd(
                  app: widget.app,
                  path: widget.path,
                  step: widget.step,
                  home: widget.home,
                ),
              )
            : KeyedSubtree(
                key: const ValueKey('act-play'),
                child: switch (act) {
                  StoryAct(:final screens) => StoryPlay(
                    screens: screens,
                    stage: stage,
                  ),
                  MatchAct() => MatchPlay(act: act, stage: stage),
                  OrderAct() => OrderPlay(act: act, stage: stage),
                  SortAct() => SortPlay(act: act, stage: stage),
                  SpotAct() => SpotPlay(act: act, stage: stage),
                  GuessAct() || SideAct() => LinePlay(act: act, stage: stage),
                  TalkAct() => TalkPlay(act: act, stage: stage),
                  PageAct() => PagePlay(act: act, stage: stage),
                },
              ),
      ),
    );
  }
}

/// The colours the screen is in: its ground, and what is drawn on it.
@immutable
class _Paint {
  const _Paint({
    required this.ground,
    required this.ink,
    required this.ring,
    required this.fill,
    required this.track,
  });

  final Color ground, ink, ring, fill, track;

  static _Paint lerp(_Paint a, _Paint b, double t) => _Paint(
    ground: Color.lerp(a.ground, b.ground, t)!,
    ink: Color.lerp(a.ink, b.ink, t)!,
    ring: Color.lerp(a.ring, b.ring, t)!,
    fill: Color.lerp(a.fill, b.fill, t)!,
    track: Color.lerp(a.track, b.track, t)!,
  );

  @override
  bool operator ==(Object other) =>
      other is _Paint &&
      other.ground == ground &&
      other.ink == ink &&
      other.ring == ring &&
      other.fill == fill &&
      other.track == track;

  @override
  int get hashCode => Object.hash(ground, ink, ring, fill, track);
}

class _PaintTween extends Tween<_Paint> {
  _PaintTween({super.end});

  @override
  _Paint lerp(double t) => _Paint.lerp(begin!, end!, t);
}

/// The way out, where the deck has it, and the bar beside it.
class _Top extends StatelessWidget {
  const _Top({
    required this.ink,
    required this.ring,
    required this.fill,
    required this.track,
    required this.count,
    required this.at,
  });

  final Color ink, ring, fill, track;
  final int count;

  /// How many things are behind; null once it is over, and the bar goes.
  final double? at;

  @override
  Widget build(BuildContext context) {
    final bool still = MediaQuery.disableAnimationsOf(context);
    final String close = MaterialLocalizations.of(context).closeButtonTooltip;
    void leave() => Navigator.of(context).maybePop();
    return Pad(
      padding: const EdgeInsets.fromLTRB(15, 3, kActPad, 0),
      child: Row(
        children: [
          GlassRound(
            symbol: GlassRound.close,
            label: close,
            onPressed: leave,
            fallback: Semantics(
              button: true,
              label: close,
              child: GestureDetector(
                key: const ValueKey('act-close'),
                behavior: HitTestBehavior.opaque,
                onTap: leave,
                child: SizedBox.square(
                  dimension: 44,
                  child: Center(
                    child: Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: ring),
                      ),
                      child: Icon(Icons.close_rounded, size: 18, color: ink),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Gap.across(13),
          Expanded(
            child: AnimatedOpacity(
              opacity: at == null ? 0 : 1,
              duration: Duration(milliseconds: still ? 0 : 200),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: at ?? count.toDouble()),
                duration: Duration(milliseconds: still ? 0 : 420),
                curve: Curves.easeOutCubic,
                builder: (context, at, _) => PathBars(
                  shares: [
                    for (int i = 0; i < count; i++)
                      (at - i).clamp(0, 1).toDouble(),
                  ],
                  colour: fill,
                  track: track,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
