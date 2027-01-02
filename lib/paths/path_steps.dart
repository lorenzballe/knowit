/// A path's steps, taken: the cards of one, the course it is, what there is
/// to read or to do (act_screen.dart), the questions a chapter ends on, and
/// what stands after each: the way to the next.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../courses/courses.dart';
import '../courses/courses_screen.dart' show openCourse;
import '../courses/lesson_page.dart' show openLesson;
import '../data/genre_names.dart';
import '../data/skills.dart';
import '../data/topics.dart';
import '../explore/blocks/core/paths_block.dart' show PathMore, kPathFree;
import '../l10n/l10n.dart';
import '../analytics.dart';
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
import 'acts.dart' show PageAct, PathAct, StoryAct, actWord, asksOf;
import 'chapter_end.dart' show PathCheckEnd;
import 'path_rows.dart' show openPathPage;
import 'paths.dart';
import 'whole.dart' show PathTopic;
import 'whole_page.dart' show wholePathRoute;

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

/// The colour of [path] on what is dark by day as by night: the one it has by
/// night. Thinking is graphite on paper, and would be black on black.
Color nightOf(BuildContext context, LearnPath path, [PathChapter? chapter]) {
  final Color c = lookOf(context, path, chapter).colour;
  return c == DayGround.colour(kThinkingWhite) ? kThinkingWhite : c;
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
  ReadStep(:final topic, :final at) => topic.titleOf(at, languageOf(l)),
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
      'read' || 'story' => 'Read',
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
    ReadStep(:final topic, :final at) => [
      l.lessonOfTotal(at + 1, topic.lessons.length),
      if (!done) time,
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
    case ReadStep(:final PathTopic topic, :final int at):
      if (!topic.opens(at)) return;
      reader.follow(path);
      final int place = path.chapters.indexOf(chapter);
      final PathChapter? after = path.chapters.elementAtOrNull(place + 1);
      final CheckStep? check = chapter.steps.whereType<CheckStep>().firstOrNull;
      openLesson(
        context,
        topic.courseIn(languageOf(context.l10n)),
        at,
        // Read to its last lesson, a topic asks its questions where it has
        // some; then the road goes on, on the page of the whole path.
        end: (
          line: check != null
              ? context.l10n.pathQuestionsCount(reader.of(check))
              : after == null
              ? context.l10n.pathWalked
              : context.l10n.pathNextTopic,
          title: check != null
              ? stepTitle(context, check)
              : after == null
              ? context.l10n.pathBack
              : chapterTitle(context, after),
          go: (context) {
            final NavigatorState nav = Navigator.of(context);
            if (check != null) {
              nav.pop();
              _ask(nav.context, app, path, check, home: atHome);
            } else if (atHome) {
              nav.pop();
            } else {
              nav.pushReplacement(
                wholePathRoute(app: app, path: path, won: place),
              );
            }
          },
        ),
      );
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
    case ActStep(:final PathAct act):
      Future<void> play([int? free]) async {
        reader.follow(path);
        await Navigator.of(context).push(
          AstuteRoute<void>(
            builder: (_) => ActScreen(
              app: app,
              path: path,
              step: step,
              free: free,
              home: atHome,
            ),
          ),
        );
      }
      if (!locked) {
        await play();
      } else if (act is StoryAct && kPathFreeScreens.value > 0) {
        // What is told opens on its first screens, then on the way to the
        // rest; there is always some of it left to open.
        await play(math.min(kPathFreeScreens.value, act.count - 1));
      } else {
        await requirePlus(context, app, play, source: 'path');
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
  if (check.own > 0) {
    return Navigator.of(context).push(
      AstuteRoute<void>(
        builder: (_) => ActScreen(
          app: app,
          path: path,
          step: check,
          turn: reader.score(check) == null ? 0 : _turn++,
          home: home,
        ),
      ),
    );
  }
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
          reader.answered(check, right);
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
  ReadStep(:final topic, :final at) => topic.titleOf(
    at,
    app.remoteHere.language,
  ),
  CheckStep(:final int own, :final String chapter) when own > 0 => asksOf(
    chapter,
    app.remoteHere.language,
  ).first.question,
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
          label: context.l10n.pathNextStep,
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
void backToPath(
  BuildContext context,
  AppState app,
  LearnPath path, {
  required bool home,
}) {
  final NavigatorState nav = Navigator.of(context);
  if (home) {
    nav.maybePop();
    return;
  }
  nav.pop();
  openPathPage(nav.context, app, path, from: 'step done');
}

/// [backToPath], in words.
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

  @override
  Widget build(BuildContext context) => _Quiet(
    key: const ValueKey('path-back'),
    label: context.l10n.pathBack,
    ink: ink,
    onTap: () => backToPath(context, app, path, home: home),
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
