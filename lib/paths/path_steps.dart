/// A path's steps, taken: the cards of one, the course it is, what there is
/// to read or to do (act_screen.dart), the questions a chapter ends on, and
/// what stands after each: the way to the next.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../courses/courses.dart';
import '../courses/courses_screen.dart' show openCourse;
import '../data/genre_names.dart';
import '../data/skills.dart';
import '../data/topics.dart';
import '../explore/blocks/core/paths_block.dart' show PathMore, kPathFree;
import '../l10n/l10n.dart';
import '../analytics.dart';
import '../books/dock_foot.dart' show DockFootless;
import '../measure/screens.dart';
import '../models/pill.dart';
import '../screens/deck_viewer_screen.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/chunky.dart';
import '../widgets/fit_text.dart';
import '../widgets/premium.dart';
import '../widgets/scaled_text.dart';
import '../widgets/subject_icon.dart';
import 'act_screen.dart';
import 'acts.dart' show PageAct, actWord;
import 'path_rows.dart' show openPathPage;
import 'paths.dart';

/// A path's colour and the ink that goes on it: its subject's, or its
/// skill's.
typedef PathLook = ({Color colour, Color ink});

/// With [chapter], as that chapter's cards wear it ([shadeOf]).
PathLook lookOf(BuildContext context, LearnPath path, [PathChapter? chapter]) {
  final Skill? skill = path.skill;
  // The bright one on paper too: dark ink reads on it, as on a card.
  if (skill != null) return (colour: skill.colour, ink: inkOn(skill.colour));
  final TopicStyle style = kTopics[path.name]!;
  return (colour: shadeOf(path, chapter) ?? style.color, ink: style.ink);
}

/// The shade of its subject's colour that [chapter]'s cards wear, as much of
/// it as the remote document lays on ([kPathShade]); null where they wear the
/// colour itself.
Color? shadeOf(LearnPath path, PathChapter? chapter) {
  final Color? shade = chapter?.shade;
  if (shade == null || kPathShade.value == 0) return null;
  // Thinking by day is graphite (DayGround), and its papers are for the night.
  if (DayGround.on && path.name == 'thinking') return null;
  return Color.lerp(kTopics[path.name]!.color, shade, kPathShade.value / 100);
}

/// [cards] as they are read on [path], in [chapter]'s shade. A card of
/// another subject keeps its own colour.
List<Pill> shaded(LearnPath path, PathChapter? chapter, List<Pill> cards) {
  final Color? shade = shadeOf(path, chapter);
  if (shade == null) return cards;
  return [
    for (final Pill p in cards)
      topicKeyForName(p.topic) == path.name
          ? p.withColours(color: shade, ink: p.ink, tint: tintOf(shade))
          : p,
  ];
}

/// The mark of a path's subject, or of its skill.
class PathMark extends StatelessWidget {
  const PathMark({
    super.key,
    required this.path,
    required this.size,
    required this.ink,
  });

  final LearnPath path;
  final double size;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final Skill? skill = path.skill;
    return ExcludeSemantics(
      child: skill == null
          ? SubjectIcon(subject: kTopics[path.name]!.name, size: size, ink: ink)
          : CustomPaint(
              size: Size.square(size),
              painter: SkillGlyph(skill, ink),
            ),
    );
  }
}

/// What a path is called: its subject, or its skill.
String pathName(BuildContext context, LearnPath path) =>
    pathNameIn(context.l10n, path);

String pathNameIn(AppLocalizations l, LearnPath path) => path.skill == null
    ? l.subjectOf(kTopics[path.name]!.name)
    : l.skillName(path.name);

/// The step that is next on the path [app]'s reader took up last, in words,
/// for the reminder that names it (`{step}`, NudgeRemote); null where they
/// follow none, or none their plan would open.
NextStep? nextStepIn(AppState app, AppLocalizations l) {
  final PathReader reader = PathReader(app);
  for (final LearnPath path in yourPaths(app, const [], limit: 6)) {
    if (reader.followedAt(path) <= 0) continue;
    final PathStep? step = reader.next(path);
    if (step == null || reader.isLocked(path, step)) continue;
    return (
      step: stepTitleIn(l, step),
      chapter: chapterTitleIn(l, reader.chapterOf(path, step)),
      path: pathNameIn(l, path),
    );
  }
  return null;
}

/// What the reader can do at its end.
String pathPromise(BuildContext context, LearnPath path) => path.skill == null
    ? pathWords(path.line, languageOf(context.l10n)) ?? pathName(context, path)
    : context.l10n.skillLine(path.name);

String chapterTitle(BuildContext context, PathChapter chapter) =>
    chapterTitleIn(context.l10n, chapter);

String chapterTitleIn(AppLocalizations l, PathChapter chapter) =>
    chapter.isDeeper
    ? l.deeperTitle
    : pathWords(chapter.title, languageOf(l)) ?? '';

String stepTitle(BuildContext context, PathStep step) =>
    stepTitleIn(context.l10n, step);

String stepTitleIn(AppLocalizations l, PathStep step) => switch (step) {
  CardsStep(:final Object title) =>
    pathWords(title, languageOf(l)) ?? step.path.genre.label,
  CardsStep() => l.themeOf(step.path.genre),
  LessonsStep() => step.course.title,
  ActStep() => step.inLanguage(languageOf(l)).title,
  CheckStep() => l.pathCheck,
};

/// What a step has the reader do, in a word or two: "Match", "Read"; empty
/// where its name says it.
String stepKind(BuildContext context, PathStep step) => switch (step) {
  ActStep() when step.inLanguage(languageOf(context.l10n)) is PageAct =>
    (step.inLanguage(languageOf(context.l10n)) as PageAct).says ??
        actWord('page.kind', languageOf(context.l10n), 'Try it'),
  ActStep(:final act) => actWord(
    '${act.kind}.kind',
    languageOf(context.l10n),
    switch (act.kind) {
      'read' => 'Read',
      'match' => 'Match',
      'order' => 'Put in order',
      'sort' => 'Sort',
      'guess' => 'Guess',
      'side' => 'Take a side',
      'spot' => 'Spot it',
      _ => 'Conversation',
    },
  ),
  LessonsStep() => context.l10n.coverCourseLabel,
  _ => '',
};

/// What a step is and how long it takes; once begun, how far the reader is.
String stepLine(
  BuildContext context,
  PathReader reader,
  LearnPath path,
  PathStep step,
) {
  final l = context.l10n;
  final int read = reader.read(step), of = reader.of(step);
  final bool done = reader.isDone(step), begun = !done && read > 0;
  final String time = l.minutesLabel(step.minutes);
  return switch (step) {
    CardsStep() => [
      if (step.path.part > 1) l.learnLevel(step.path.part),
      begun ? l.pathReadOf(read, of) : l.nCards(of),
      if (!done && !begun) time,
      if (!done && !reader.app.isPlus && path.isFree(step)) l.pathFreeTag,
    ],
    LessonsStep() => [
      l.coverCourseLabel,
      begun ? l.sjLessons(read, of) : l.lessonsCount(of),
      if (!done && !begun) time,
    ],
    ActStep() => [
      stepKind(context, step),
      if (reader.score(step) case final PathScore s when done)
        l.gameShareScore(s.right, s.of),
      if (!done) time,
      if (!done && !reader.app.isPlus && path.isFree(step)) l.pathFreeTag,
    ],
    CheckStep() => [
      if (reader.score(step) case final PathScore s)
        l.gameShareScore(s.right, s.of)
      else
        l.pathQuestionsCount(of),
    ],
  }.join(' · ');
}

/// Opens [step] of [path]: its cards from the first unread, its course, or
/// its questions; on the free plan a step that is Astute+'s opens on its
/// first cards, then on the card that offers the rest. [from] is where it
/// was taken; [home], whether the path itself is the page under it, so that
/// going back is going back to the path.
Future<void> openStep(
  BuildContext context,
  AppState app,
  LearnPath path,
  PathStep step, {
  String from = 'path',
  bool? home,
}) async {
  final bool atHome = home ?? from == 'path';
  final PathReader reader = PathReader(app);
  final bool locked = reader.isLocked(path, step);
  final PathChapter chapter = reader.chapterOf(path, step);
  Analytics.capture('path step opened', {
    'from': from,
    'path': path.id,
    'chapter': chapter.id,
    'step': step.id,
    'locked': locked,
    'is_plus': app.isPlus,
    'read': reader.read(step),
  });
  switch (step) {
    case LessonsStep(:final Course course):
      reader.follow(path);
      openCourse(context, course);
    case CheckStep():
      if (locked) {
        await requirePlus(
          context,
          app,
          () => _ask(context, app, path, step, home: atHome),
          source: 'path',
        );
      } else {
        await _ask(context, app, path, step, home: atHome);
      }
    case ActStep():
      Future<void> play() async {
        reader.follow(path);
        await Navigator.of(context).push(
          AstuteRoute<void>(
            builder: (_) =>
                ActScreen(app: app, path: path, step: step, home: atHome),
          ),
        );
      }
      if (locked) {
        await requirePlus(context, app, play, source: 'path');
      } else {
        await play();
      }
    case CardsStep():
      reader.follow(path);
      final int free = kPathFree;
      final List<Pill> deck = shaded(
        path,
        chapter,
        locked ? step.cards.take(free).toList() : step.cards,
      );
      final int from = deck.indexWhere((p) => !app.seenIds.contains(p.id));
      app.notePathOpened(
        step.path.genre.id,
        step.path.topicKey,
        step.path.part,
      );
      await Navigator.of(context).push(
        AstuteRoute<void>(
          builder: (context) => DeckViewerScreen(
            app: app,
            deck: deck,
            title: stepTitle(context, step),
            // All read: from the first again; the free cards all read: the
            // card that offers the rest.
            initialIndex: from >= 0
                ? from
                : locked
                ? deck.length
                : 0,
            countsAsRead: true,
            source: 'path',
            of: step.cards.length,
            end: locked
                ? PathMore(
                    app: app,
                    path: step.path,
                    name: stepTitle(context, step),
                    title: context.l10n.pathStepMore(step.cards.length - free),
                    line: context.l10n.pathStepMoreLine,
                    go: context.l10n.pathOpenAll,
                    shade: shadeOf(path, chapter),
                    onOpen: (context) =>
                        openStep(context, app, path, step, home: atHome),
                  )
                : PathStepEnd(app: app, path: path, step: step, home: atHome),
          ),
        ),
      );
  }
}

/// How many times each chapter's questions were taken since the app was
/// opened, and when: so each time asks others.
int _turn = DateTime.now().millisecondsSinceEpoch ~/ 1000;

Future<void> _ask(
  BuildContext context,
  AppState app,
  LearnPath path,
  CheckStep check, {
  required bool home,
}) {
  final PathReader reader = PathReader(app)..follow(path);
  final List<Pill> asked = shaded(
    path,
    reader.chapterOf(path, check),
    reader.questions(check, turn: _turn++),
  );
  final Map<String, bool> said = {};
  return Navigator.of(context).push(
    AstuteRoute<void>(
      builder: (context) => DeckViewerScreen(
        app: app,
        deck: asked,
        title: context.l10n.pathCheck,
        answering: true,
        records: false,
        source: 'path check',
        onAnswered: (pill, response, _) =>
            said[pill.id] = pill.challenge.accepts(response),
        onEnd: () {
          final List<bool> right = [
            for (final Pill p in asked) said[p.id] ?? false,
          ];
          final int good = right.where((r) => r).length;
          app.markPaths({'check:${check.id}': '$good/${right.length}'});
          Analytics.capture('path check taken', {
            'path': path.id,
            'chapter': reader.chapterOf(path, check).id,
            'right': good,
            'of': right.length,
            'is_plus': app.isPlus,
          });
          Navigator.of(context).pushReplacement(
            AstuteRoute<void>(
              builder: (_) => PathCheckEnd(
                app: app,
                path: path,
                check: check,
                asked: asked,
                right: right,
                home: home,
              ),
            ),
          );
        },
      ),
    ),
  );
}

/// A row of short bars, one a step, the ones behind the reader full; one only
/// just begun has a whole dot at its start, and no splinter of colour.
class PathBars extends StatelessWidget {
  const PathBars({
    super.key,
    required this.shares,
    required this.colour,
    required this.track,
    this.height = 5,
  });

  /// How far each is, of 1.
  final List<double> shares;
  final Color colour;
  final Color track;
  final double height;

  @override
  Widget build(BuildContext context) {
    final BorderRadius round = rounded(height / 2);
    Widget fill() => Container(
      height: height,
      decoration: BoxDecoration(color: colour, borderRadius: round),
    );
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, room) {
          // A long chapter's bars stand closer: at most a third of the row is
          // the gaps between them.
          final int gaps = shares.length - 1;
          final double gap = gaps < 1
              ? 0
              : math.min(5, room.maxWidth / 3 / gaps);
          return Row(
            children: [
              for (final (int i, double share) in shares.indexed) ...[
                if (i > 0) SizedBox(width: gap),
                Expanded(
                  child: ClipRRect(
                    borderRadius: round,
                    child: ColoredBox(
                      color: track,
                      child: Stack(
                        children: [
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            widthFactor: 1,
                            child: FractionallySizedBox(
                              widthFactor: share.clamp(0, 1).toDouble(),
                              child: fill(),
                            ),
                          ),
                          if (share > 0) SizedBox(width: height, child: fill()),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// What a step or a chapter ends on: that it is done, how far the chapter
/// is, and the next thing, in the path's colour.
class PathStepEnd extends StatefulWidget {
  const PathStepEnd({
    super.key,
    required this.app,
    required this.path,
    required this.step,
    this.home = true,
  });

  final AppState app;
  final LearnPath path;
  final PathStep step;

  /// Whether the path is the page under this one.
  final bool home;

  @override
  State<PathStepEnd> createState() => _PathStepEndState();
}

class _PathStepEndState extends State<PathStepEnd> {
  late final PathReader _reader = PathReader(widget.app);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.app,
    builder: (context, _) {
      final LearnPath path = widget.path;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _reader.settle(path);
      });
      final PathChapter chapter = _reader.chapterOf(path, widget.step);
      final PathLook look = lookOf(context, path, chapter);
      final PathStep? next = _reader.next(path);
      final bool whole = _reader.isWhole(chapter) && !chapter.isDeeper;
      final PathStep step = widget.step;
      final PathScore? went = step is ActStep ? _reader.score(step) : null;
      // A step done is said, a chapter done is said large; after a step the
      // large thing is the question the next one opens on.
      final bool goesOn = next != null && !whole;
      return Container(
        key: const ValueKey('path-step-end'),
        decoration: BoxDecoration(
          color: look.colour,
          borderRadius: rounded(34),
        ),
        padding: margins(context, const EdgeInsets.fromLTRB(28, 28, 28, 16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: PathMark(path: path, size: 26, ink: look.ink),
            ),
            const Gap(16),
            FitText(
              whole
                  ? context.l10n.pathChapterDone
                  : went != null
                  ? context.l10n.gameShareScore(went.right, went.of)
                  : context.l10n.pathStepDone,
              maxLines: 2,
              minSize: 24,
              style: AppText.display(
                size: goesOn ? 28 : 42,
                weight: FontWeight.w600,
                height: 1.04,
                spacing: goesOn ? -0.7 : -1.3,
                color: look.ink,
              ),
            ),
            if (!chapter.isDeeper) ...[
              const Gap(16),
              PathBars(
                shares: [for (final s in chapter.steps) _reader.share(s)],
                colour: look.ink,
                track: look.ink.withValues(alpha: 0.22),
              ),
              const Gap(10),
              Text(
                chapterTitle(context, chapter),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(
                  size: 15,
                  weight: FontWeight.w600,
                  height: 1.3,
                  color: look.ink,
                ),
              ),
            ],
            const Gap(22),
            Expanded(
              child: next == null
                  ? const SizedBox.shrink()
                  : ScaledText(
                      key: const ValueKey('path-next-asks'),
                      text: stepAsks(widget.app, next),
                      min: 17,
                      max: goesOn ? 46 : 34,
                      alignment: Alignment.bottomLeft,
                      styleFor: (size) => AppText.display(
                        size: size,
                        weight: FontWeight.w600,
                        height: 1.1,
                        spacing: -0.022 * size,
                        color: look.ink,
                      ),
                    ),
            ),
            const Gap(18),
            if (next != null)
              PathGo(
                app: widget.app,
                path: path,
                step: next,
                look: look,
                home: widget.home,
              ),
            _Back(
              app: widget.app,
              path: path,
              home: widget.home,
              ink: look.ink,
            ),
          ],
        ),
      );
    },
  );
}

/// What a step opens on, put its own way: the question of the first card not
/// read, a course's own line, the line a thing to do opens on, the chapter's
/// first question.
String stepAsks(AppState app, PathStep step) => switch (step) {
  CardsStep(:final List<Pill> cards) =>
    cards
        .firstWhere(
          (p) => !app.seenIds.contains(p.id),
          orElse: () => cards.first,
        )
        .question,
  LessonsStep(:final Course course) => course.line,
  ActStep() => step.inLanguage(app.remoteHere.language).ask,
  CheckStep() => PathReader(app).questions(step).first.question,
};

/// The next step's name, how long it takes, and the button to it, in the
/// ink of the ground it is on.
class PathGo extends StatelessWidget {
  const PathGo({
    super.key,
    required this.app,
    required this.path,
    required this.step,
    required this.look,
    this.home = true,
  });

  final AppState app;
  final LearnPath path;
  final PathStep step;

  /// The ground it is on, and its ink.
  final PathLook look;

  /// Whether the path is the page under this one.
  final bool home;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          stepTitle(context, step),
          style: AppText.body(
            size: 16,
            weight: FontWeight.w700,
            height: 1.3,
            color: look.ink,
          ),
        ),
        const Gap(2),
        Text(
          stepLine(context, PathReader(app), path, step),
          style: AppText.body(
            size: 14.5,
            height: 1.35,
            color: quieter(look.ink),
          ),
        ),
        const Gap(16),
        ChunkyButton(
          key: const ValueKey('path-next'),
          label: context.l10n.nextStep,
          fill: look.ink,
          ink: look.colour,
          height: 54,
          onPressed: () {
            final NavigatorState nav = Navigator.of(context)..pop();
            openStep(
              nav.context,
              app,
              path,
              step,
              from: 'next step',
              home: home,
            );
          },
        ),
      ],
    );
  }
}

/// Back to the path's contents: the page under this one, or, where the step
/// was taken from elsewhere (Explore's row, the card after the fifth), the
/// path's own page in its place.
class _Back extends StatelessWidget {
  const _Back({
    required this.app,
    required this.path,
    required this.home,
    required this.ink,
  });

  final AppState app;
  final LearnPath path;
  final bool home;
  final Color ink;

  void _go(BuildContext context) {
    final NavigatorState nav = Navigator.of(context);
    if (home) {
      nav.maybePop();
      return;
    }
    nav.pop();
    openPathPage(nav.context, app, path, from: 'step done');
  }

  @override
  Widget build(BuildContext context) => _Quiet(
    key: const ValueKey('path-back'),
    label: context.l10n.pathBack,
    ink: ink,
    onTap: () => _go(context),
  );
}

/// A way on in words alone, under the button of a page.
class _Quiet extends StatelessWidget {
  const _Quiet({
    super.key,
    required this.label,
    required this.ink,
    required this.onTap,
  });

  final String label;
  final Color ink;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        alignment: Alignment.center,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppText.body(size: 15, weight: FontWeight.w600, color: ink),
        ),
      ),
    ),
  );
}

/// A chapter's questions, answered: how many were right, which, and the way
/// on.
class PathCheckEnd extends StatelessWidget implements NamedScreen {
  const PathCheckEnd({
    super.key,
    required this.app,
    required this.path,
    required this.check,
    required this.asked,
    required this.right,
    this.home = true,
  });

  final AppState app;
  final LearnPath path;
  final CheckStep check;

  /// Whether the path is the page under this one.
  final bool home;

  /// The questions, in order, and whether each was right.
  final List<Pill> asked;
  final List<bool> right;

  @override
  String get screenName => 'path check done';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final PathReader reader = PathReader(app);
    final PathChapter chapter = reader.chapterOf(path, check);
    final PathLook look = lookOf(context, path, chapter);
    final PathStep? next = reader.next(path);
    final int good = right.where((r) => r).length;
    final bool passed = good * 100 >= right.length * kPathPass.value;
    void again() {
      final NavigatorState nav = Navigator.of(context);
      nav.pop();
      openStep(nav.context, app, path, check, home: home);
    }

    return ScreenView(
      name: 'path check done',
      child: Scaffold(
        backgroundColor: look.colour,
        body: DockFootless(
          child: Builder(
            builder: (context) => SafeArea(
              child: Pad(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _head(context, reader, chapter, look, good),
                    const Gap(14),
                    Expanded(
                      child: _Answers(
                        app: app,
                        asked: asked,
                        right: right,
                        look: look,
                      ),
                    ),
                    const Gap(14),
                    if (passed && next != null) ...[
                      PathGo(
                        app: app,
                        path: path,
                        step: next,
                        look: look,
                        home: home,
                      ),
                      // The way on with few of them right, as the server may
                      // have it ([kPathPass]): the words over it ask for
                      // others to try, so they are here too.
                      if (!_mostRight(good))
                        _Quiet(
                          key: const ValueKey('path-again'),
                          label: l.pathCheckAgain,
                          ink: look.ink,
                          onTap: again,
                        ),
                    ] else
                      ChunkyButton(
                        key: const ValueKey('path-again'),
                        label: l.pathCheckAgain,
                        fill: look.ink,
                        ink: look.colour,
                        height: 54,
                        onPressed: again,
                      ),
                    _Back(app: app, path: path, home: home, ink: look.ink),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Whether [good] of them right is most of them, as the words say it.
  bool _mostRight(int good) => good * 5 >= right.length * 3;

  Widget _head(
    BuildContext context,
    PathReader reader,
    PathChapter chapter,
    PathLook look,
    int good,
  ) {
    final l = context.l10n;
    final bool most = _mostRight(good);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PathMark(path: path, size: 26, ink: look.ink),
        const Gap(14),
        Semantics(
          header: true,
          child: FitText(
            reader.isFinished(path)
                ? l.pathWalked
                : reader.isWhole(chapter)
                ? l.pathChapterDone
                : l.gameShareScore(good, right.length),
            maxLines: 2,
            minSize: 26,
            style: AppText.display(
              size: 44,
              weight: FontWeight.w600,
              height: 1.04,
              spacing: -1.4,
              color: look.ink,
            ),
          ),
        ),
        const Gap(12),
        Text(
          [
            // Said once: where the title is not the score already.
            if (reader.isFinished(path) || reader.isWhole(chapter))
              '${l.gameShareScore(good, right.length)}.',
            good == right.length
                ? l.pathCheckAll
                : most
                ? l.pathCheckMost
                : l.pathCheckSome,
          ].join(' '),
          key: const ValueKey('path-score'),
          style: AppText.body(
            size: 17,
            weight: FontWeight.w500,
            height: 1.4,
            color: look.ink,
          ),
        ),
      ],
    );
  }
}

/// The questions one under the other, all of them in view: as large as the
/// room allows, cut to three lines and then to two where they must be (a tap
/// opens the card), and the room left over shared between them. Only where
/// even that does not fit, a small phone at a large text size, they move
/// under the finger.
class _Answers extends StatelessWidget {
  const _Answers({
    required this.app,
    required this.asked,
    required this.right,
    required this.look,
  });

  final AppState app;
  final List<Pill> asked;
  final List<bool> right;
  final PathLook look;

  /// The sizes tried, the largest first, and the lines each may take.
  static const List<(double, int)> _tries = [
    (15, 4),
    (14.5, 4),
    (14, 4),
    (13.5, 4),
    (13.5, 3),
    (13, 3),
    (14, 2),
    (13, 2),
  ];

  static TextStyle _style(double size, Color ink) => AppText.body(
    size: size,
    weight: FontWeight.w600,
    height: 1.3,
    color: ink,
  );

  /// How tall the questions stand at [size] in [width], none of them over
  /// [lines], the rules between them counted and no room around them.
  double _tall(BuildContext context, double size, int lines, double width) {
    final TextStyle style = DefaultTextStyle.of(context).style
        .merge(_style(size, look.ink));
    double sum = asked.length - 1;
    for (final Pill q in asked) {
      final TextPainter painter = TextPainter(
        text: TextSpan(text: q.question, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: lines,
      )..layout(maxWidth: width);
      sum += math.max(_Answered.disc, painter.height);
      painter.dispose();
    }
    return sum;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final double width = box.maxWidth - _Answered.disc - _Answered.gap;
      double size = 0, room = 0;
      int lines = 0;
      for (final (double s, int most) in _tries) {
        (size, lines) = (s, most);
        room =
            (box.maxHeight - _tall(context, s, most, width)) /
            (asked.length * 2);
        if (room >= 8) break;
      }
      return SingleChildScrollView(
        child: Column(
          children: [
            for (final (int i, Pill q) in asked.indexed)
              _Answered(
                app: app,
                pill: q,
                right: right[i],
                look: look,
                at: i,
                last: i == asked.length - 1,
                style: _style(size, look.ink),
                lines: lines,
                room: room.clamp(7, 20).toDouble(),
              ),
          ],
        ),
      );
    },
  );
}

/// One of the questions: a full disc with its tick when right, a faint one
/// when not, each landing in its turn; a tap opens its card, to see why.
class _Answered extends StatelessWidget {
  const _Answered({
    required this.app,
    required this.pill,
    required this.right,
    required this.look,
    required this.at,
    required this.last,
    required this.style,
    required this.lines,
    required this.room,
  });

  /// The disc's side, and the gap to the words.
  static const double disc = 30, gap = 14;

  final AppState app;
  final Pill pill;
  final bool right;
  final PathLook look;
  final TextStyle style;
  final int lines;

  /// The room over it and under it.
  final double room;
  final int at;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final Widget mark = Container(
      width: disc,
      height: disc,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: right ? look.ink : look.ink.withValues(alpha: 0.16),
      ),
      child: Icon(
        right ? Icons.check_rounded : Icons.close_rounded,
        size: 19,
        color: right ? look.colour : look.ink,
      ),
    );
    final int wait = 200 + at * 140;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).push(
          AstuteRoute<void>(
            builder: (context) => DeckViewerScreen(
              app: app,
              deck: [pill],
              title: context.l10n.pathCheck,
              source: 'path check',
            ),
          ),
        ),
        child: Container(
          padding: margins(context, EdgeInsets.symmetric(vertical: room)),
          decoration: BoxDecoration(
            border: last
                ? null
                : Border(
                    bottom: BorderSide(color: look.ink.withValues(alpha: 0.16)),
                  ),
          ),
          child: Row(
            children: [
              if (MediaQuery.disableAnimationsOf(context))
                mark
              else
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(milliseconds: wait + 420),
                  curve: Interval(
                    wait / (wait + 420),
                    1,
                    curve: Curves.easeOutBack,
                  ),
                  builder: (_, v, child) =>
                      Transform.scale(scale: v, child: child),
                  child: mark,
                ),
              const SizedBox(width: gap),
              Expanded(
                child: Text(
                  pill.question,
                  maxLines: lines,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
