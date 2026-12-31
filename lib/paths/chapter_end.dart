/// What a chapter ends on, once its questions are answered: its sign, which
/// lights up; a disc for each question, with how it went; and the chapter
/// after it, open as its first step will be, so that the way on is one tap.
/// Where few were right it offers others to try first ([kPathPass]).
///
/// Its sizes are the chapter page's (docs/REMOTE.md, `path.sign*`,
/// `path.chapterTitle`, `path.stepTitle`).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../books/dock_foot.dart' show DockFootless;
import '../data/genre_names.dart' show languageOf;
import '../l10n/l10n.dart';
import '../measure/screens.dart';
import '../models/pill.dart';
import '../screens/deck_viewer_screen.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/fit_text.dart';
import '../widgets/press_scale.dart';
import '../widgets/spare_page.dart';
import '../widgets/ui.dart' show BackCircle;
import 'acts.dart' show actWord;
import 'chapter_page.dart';
import 'path_steps.dart';
import 'paths.dart';
import 'play/stage.dart' show ActButton;
import 'sign.dart';
import 'thread.dart';

class PathCheckEnd extends StatefulWidget implements NamedScreen {
  const PathCheckEnd({
    super.key,
    required this.app,
    required this.path,
    required this.check,
    required this.right,
    this.asked = const [],
    this.home = true,
  });

  final AppState app;
  final LearnPath path;
  final CheckStep check;

  /// Whether each of its questions was right, in their order.
  final List<bool> right;

  /// The cards they were asked from, where they were: a disc opens its own.
  final List<Pill> asked;

  /// Whether the path is the page under this one.
  final bool home;

  @override
  String get screenName => 'path check done';

  @override
  State<PathCheckEnd> createState() => _PathCheckEndState();
}

class _PathCheckEndState extends State<PathCheckEnd>
    with SingleTickerProviderStateMixin {
  /// The sign lighting, then the discs, one after the other.
  late final AnimationController _comes = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 1100 + 120 * widget.right.length),
  );

  static const int _light = 900;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_comes.isAnimating || _comes.isCompleted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _comes.value = 1;
      return;
    }
    // Once the page has come in.
    Future<void>.delayed(const Duration(milliseconds: 260), () {
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      _comes.forward();
    });
  }

  @override
  void dispose() {
    _comes.dispose();
    super.dispose();
  }

  /// A part of the coming, from [from] for [ms] milliseconds.
  Animation<double> _part(int from, int ms, [Curve curve = Curves.easeOut]) {
    final double whole = _comes.duration!.inMilliseconds.toDouble();
    return CurvedAnimation(
      parent: _comes,
      curve: Interval(
        from / whole,
        math.min(1, (from + ms) / whole),
        curve: curve,
      ),
    );
  }

  int get _good => widget.right.where((r) => r).length;

  /// Whether most of them were right, as the words say it.
  bool get _most => _good * 5 >= widget.right.length * 3;

  @override
  Widget build(BuildContext context) => ScreenView(
    name: 'path check done',
    child: DockFootless(child: Builder(builder: _built)),
  );

  Widget _built(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    final AppState app = widget.app;
    final LearnPath path = widget.path;
    final PathReader reader = PathReader(app);
    final PathChapter chapter = reader.chapterOf(path, widget.check);
    final PathLook look = lookOf(context, path, chapter);
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final PathStep? next = reader.next(path);
    final bool passed = _good * 100 >= widget.right.length * kPathPass.value;
    final bool walked = reader.isFinished(path),
        whole = reader.isWhole(chapter);
    final String score = l.gameShareScore(_good, widget.right.length);
    final double size = kPathChapterTitle.value.toDouble();
    final Color button = p.isDark ? const Color(0xFFF7F4EC) : p.ink;
    final Color onButton = p.isDark ? const Color(0xFF111110) : p.surface;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: p.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: p.surface,
        body: Stack(
          fit: StackFit.expand,
          children: [
            SparePage(
              least: safe.top + kPathSignLeast.value,
              // Larger than over its steps: it is all there is to see.
              most: safe.top + kPathSignTall.value * 1.3,
              head: _LitSign(
                path: path,
                chapter: chapter,
                colour: look.colour,
                top: safe.top + 8,
                lit: whole
                    ? _part(0, _light, Curves.easeInOutCubic)
                    : const AlwaysStoppedAnimation(0),
              ),
              body: [
                Pad(
                  padding: const EdgeInsets.symmetric(horizontal: kThreadSide),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        chapterTitle(context, chapter),
                        style: AppText.body(
                          size: 16,
                          height: 1.3,
                          color: p.inkMuted,
                        ),
                      ),
                      const Gap(2),
                      Semantics(
                        header: true,
                        child: FitText(
                          walked
                              ? l.pathWalked
                              : whole
                              ? l.pathChapterDone
                              : score,
                          maxLines: 2,
                          minSize: size * 0.72,
                          balanced: true,
                          style: AppText.display(
                            size: size,
                            height: 1.08,
                            spacing: -0.032 * size,
                            color: p.ink,
                          ),
                        ),
                      ),
                      const Gap(18),
                      Semantics(
                        label: score,
                        child: Wrap(
                          spacing: 9,
                          runSpacing: 9,
                          children: [
                            for (final (int i, bool r) in widget.right.indexed)
                              ScaleTransition(
                                scale: _part(
                                  _light ~/ 2 + 120 * i,
                                  420,
                                  Curves.easeOutBack,
                                ),
                                child: _Disc(
                                  right: r,
                                  look: look,
                                  onTap: i < widget.asked.length
                                      ? () => _show(widget.asked[i])
                                      : null,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const Gap(14),
                      Text(
                        [
                          // Said once: where the title is not the score.
                          if (walked || whole) '$score.',
                          _good == widget.right.length
                              ? l.pathCheckAll
                              : _most
                              ? l.pathCheckMost
                              : l.pathCheckSome,
                        ].join(' '),
                        key: const ValueKey('path-score'),
                        style: AppText.body(
                          size: 17,
                          height: 1.42,
                          color: p.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              foot: Pad(
                padding: EdgeInsets.fromLTRB(
                  12,
                  22,
                  12,
                  math.max(safe.bottom, 16),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!passed)
                      // Few of them right: others to try come first.
                      Pad(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: ActButton(
                          name: 'path-again',
                          label: l.pathCheckAgain,
                          colour: button,
                          ink: onButton,
                          onTap: _again,
                        ),
                      )
                    else if (next != null)
                      _Onward(
                        app: app,
                        path: path,
                        chapter: reader.chapterOf(path, next),
                        from: chapter,
                        step: next,
                        home: widget.home,
                      )
                    else
                      Pad(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: ActButton(
                          name: 'path-home',
                          label: l.pathBack,
                          colour: button,
                          ink: onButton,
                          onTap: _back,
                        ),
                      ),
                    if (passed && _good < widget.right.length)
                      _Quiet(
                        name: 'path-again',
                        label: l.pathCheckAgain,
                        onTap: _again,
                      )
                    else if (!passed && next != null)
                      // Never held back: others to try come first, and the
                      // way on is still there, in words alone.
                      _Quiet(
                        name: 'path-on',
                        label: _nextIs(context, reader.chapterOf(path, next)),
                        onTap: () => _goOn(
                          context,
                          app,
                          path,
                          from: chapter,
                          chapter: reader.chapterOf(path, next),
                          step: next,
                          home: widget.home,
                        ),
                      )
                    else
                      const Gap(12),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 17,
              top: safe.top + 6,
              child: BackCircle(
                key: const ValueKey('path-back'),
                floating: true,
                onPressed: _back,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The way on by its name: [on], the chapter that comes next, or the step
  /// still to take in this one.
  String _nextIs(BuildContext context, PathChapter on) {
    final PathReader reader = PathReader(widget.app);
    final PathChapter here = reader.chapterOf(widget.path, widget.check);
    return actWord(
      'story.next',
      languageOf(context.l10n),
      'Next: {step}',
    ).replaceAll(
      '{step}',
      on.id != here.id
          ? chapterTitle(context, on)
          : stepTitle(context, reader.next(widget.path)!),
    );
  }

  void _back() =>
      backToPath(context, widget.app, widget.path, home: widget.home);

  void _again() {
    final NavigatorState nav = Navigator.of(context)..pop();
    openStep(
      nav.context,
      widget.app,
      widget.path,
      widget.check,
      home: widget.home,
    );
  }

  /// The card a question was asked from, to see why.
  void _show(Pill pill) => Navigator.of(context).push(
    AstuteRoute<void>(
      builder: (context) => DeckViewerScreen(
        app: widget.app,
        deck: [pill],
        title: context.l10n.pathCheck,
        source: 'path check',
      ),
    ),
  );
}

/// The chapter's sign in the dark, and the light that comes to it.
class _LitSign extends StatelessWidget {
  const _LitSign({
    required this.path,
    required this.chapter,
    required this.colour,
    required this.top,
    required this.lit,
  });

  final LearnPath path;
  final PathChapter chapter;
  final Color colour;
  final double top;

  /// How far it is lit, of 1.
  final Animation<double> lit;

  @override
  Widget build(BuildContext context) {
    final Color out = context.p.isDark
        ? const Color(0xFF55534F)
        : const Color(0xFFB5B1A8);
    return AnimatedBuilder(
      animation: lit,
      builder: (context, _) => Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 620,
            child: Opacity(
              opacity: lit.value,
              child: SignGlow(colour: colour, radius: 1.25),
            ),
          ),
          Positioned.fill(
            top: top,
            left: 22,
            right: 22,
            bottom: 8,
            child: Transform.scale(
              scale: 0.94 + 0.06 * lit.value,
              child: PathSign(
                path,
                chapter: chapter,
                colour: Color.lerp(out, colour, lit.value),
                alignment: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// How one of the questions went: a full disc with its tick, or an open one.
class _Disc extends StatelessWidget {
  const _Disc({required this.right, required this.look, this.onTap});

  final bool right;
  final PathLook look;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color ink = context.p.ink;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: right ? look.colour : null,
          border: right
              ? null
              : Border.all(color: ink.withValues(alpha: 0.34), width: 1.6),
        ),
        child: Icon(
          right ? Icons.check_rounded : Icons.close_rounded,
          size: 22,
          color: right ? look.ink : ink.withValues(alpha: 0.7),
        ),
      ),
    );
  }
}

/// Leaves the page for [step]: for the page of its chapter where that is
/// another than the one just answered.
void _goOn(
  BuildContext context,
  AppState app,
  LearnPath path, {
  required PathChapter from,
  required PathChapter chapter,
  required PathStep step,
  required bool home,
}) {
  final NavigatorState nav = Navigator.of(context)..pop();
  chapter.id != from.id
      ? openChapterPage(nav.context, app, path, chapter)
      : openStep(nav.context, app, path, step, from: 'next step', home: home);
}

/// The way on: the chapter that comes next, with its sign, or, where a step
/// of this one is still to take, that step.
class _Onward extends StatelessWidget {
  const _Onward({
    required this.app,
    required this.path,
    required this.chapter,
    required this.from,
    required this.step,
    required this.home,
  });

  final AppState app;
  final LearnPath path;

  /// Where [step] is, and the chapter that was just answered.
  final PathChapter chapter, from;
  final PathStep step;
  final bool home;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final bool other = chapter.id != from.id;
    final PathLook look = lookOf(context, path, chapter);
    final int at = path.chapters.indexWhere((c) => c.id == chapter.id);
    final double size = kPathStepTitle.value.toDouble();
    return Semantics(
      button: true,
      child: PressScale(
        live: true,
        child: GestureDetector(
          key: const ValueKey('path-next'),
          behavior: HitTestBehavior.opaque,
          onTap: () => _goOn(
            context,
            app,
            path,
            from: from,
            chapter: chapter,
            step: step,
            home: home,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: litCard(look.colour),
              borderRadius: rounded(26),
            ),
            child: Pad(
              padding: const EdgeInsets.fromLTRB(20, 18, 16, 20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          other && at >= 0
                              ? [
                                  l.pathChapterOf(at + 1, path.chapters.length),
                                  l.minutesLabel(chapter.minutes),
                                ].join(' · ')
                              : l.minutesLabel(step.minutes),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(
                            size: 15,
                            weight: FontWeight.w600,
                            height: 1.3,
                            color: look.ink,
                          ),
                        ),
                        const Gap(4),
                        FitText(
                          other
                              ? chapterTitle(context, chapter)
                              : stepTitle(context, step),
                          maxLines: 2,
                          minSize: size * 0.8,
                          balanced: true,
                          style: AppText.display(
                            size: size,
                            height: 1.12,
                            spacing: -0.024 * size,
                            color: look.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Gap.across(12),
                  ExcludeSemantics(
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: look.ink,
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 23,
                        color: look.colour,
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
  }
}

/// A way on in words alone.
class _Quiet extends StatelessWidget {
  const _Quiet({required this.name, required this.label, required this.onTap});

  final String name, label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      key: ValueKey(name),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 48),
        alignment: Alignment.center,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppText.body(
            size: 15,
            weight: FontWeight.w600,
            color: context.p.inkMuted,
          ),
        ),
      ),
    ),
  );
}
