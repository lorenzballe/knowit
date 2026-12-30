/// The pages of the paths with a goal: every one, one path's steps, and the
/// marks it ends on.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../courses/course_box.dart';
import '../courses/course_page.dart';
import '../data/topics.dart';
import '../analytics.dart';
import '../data/genre_names.dart' show languageOf;
import '../l10n/l10n.dart';
import '../remote/remote_screens.dart' show remoteText;
import '../screens/deck_viewer_screen.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/chunky.dart';
import '../widgets/premium.dart';
import '../widgets/ui.dart' show ScreenView;
import 'goal_progress.dart';
import 'goal_run.dart';
import 'goals.dart';

/// The steps whose question [goal]'s reader had right before starting.
Set<int> firstRight(GoalPath goal) {
  final List<int> said = GoalProgress.instance.of(goal.id).first;
  return {
    for (int i = 0; i < goal.steps.length && i < said.length; i++)
      if (said[i] == goal.steps[i].open.answer) i,
  };
}

/// How many things a path has done of all there are: the questions before,
/// each step, the questions after.
({int done, int of}) goalCount(GoalPath goal) {
  final GoalStand s = GoalProgress.instance.of(goal.id);
  return (
    done:
        (s.begun ? 1 : 0) +
        s.steps.where((i) => i < goal.steps.length).length +
        (s.reached ? 1 : 0),
    of: goal.steps.length + 2,
  );
}

/// One course with a goal, in the box every course comes in.
class GoalTile extends StatelessWidget {
  const GoalTile({super.key, required this.goal, required this.onTap});

  final GoalPath goal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final GoalStand stand = GoalProgress.instance.of(goal.id);
    final ({int done, int of}) count = goalCount(goal);
    final GoalArt? art = goal.art;
    return CourseBox(
      title: goal.title(languageOf(l)),
      color: goal.color,
      seed: goal.id,
      shape: art == null ? 1 : art.size.width / art.size.height,
      object: art == null
          ? SubjectObject(
              subject: kTopics[goal.topicKey]!.name,
              ink: Colors.white,
            )
          : GoalPicture(goal: goal, printed: true),
      progress: stand.begun ? count.done / count.of : null,
      done: stand.reached,
      onTap: onTap,
    );
  }
}

/// A goal's object, as large as the room it is given.
class GoalPicture extends StatelessWidget {
  const GoalPicture({
    super.key,
    required this.goal,
    this.art,
    this.printed = false,
  });

  /// Printed on the course's cover: white, what was white on it dark.
  final bool printed;

  final GoalPath goal;

  /// A step's own object, in the course's colours; null, the course's.
  final GoalArt? art;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.infinite,
      painter: _ArtPainter(
        (art ?? goal.art)!,
        printed ? Colors.white : goal.ink,
        printed ? _dark : goal.color,
        printed: printed,
      ),
    ),
  );
}

const Color _dark = Color(0xFF10100C);

class _ArtPainter extends CustomPainter {
  const _ArtPainter(this.art, this.ink, this.ground, {this.printed = false});

  final bool printed;

  final GoalArt art;
  final Color ink;
  final Color ground;

  @override
  void paint(Canvas canvas, Size size) {
    final double k = math.min(
      size.width / art.size.width,
      size.height / art.size.height,
    );
    canvas
      ..save()
      ..translate(
        size.width - art.size.width * k / 2,
        size.height - art.size.height * k / 2,
      )
      ..rotate(art.tilt * math.pi / 180)
      ..scale(k)
      ..translate(-art.size.width / 2, -art.size.height / 2);
    for (final (Path path, Color? fill) in art.shapes) {
      canvas.drawPath(
        path,
        Paint()
          ..color = fill == null
              ? ink
              : fill == Colors.transparent
              ? ground
              : printed && fill.computeLuminance() > 0.8
              ? _dark
              : fill,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ArtPainter old) =>
      old.art != art || old.ink != ink || old.ground != ground;
}

/// One path: what it gives, its steps, and the way on.
class GoalScreen extends StatelessWidget implements NamedScreen {
  const GoalScreen({super.key, required this.app, required this.goal});

  final AppState app;
  final GoalPath goal;

  static Future<void> open(
    BuildContext context,
    AppState app,
    GoalPath goal, {
    required String from,
  }) {
    Analytics.capture('goal opened', {
      'goal': goal.id,
      'from': from,
      'done': goalCount(goal).done,
      'is_plus': app.isPlus,
    });
    return Navigator.of(context).push(
      AstuteRoute<void>(
        builder: (_) => GoalScreen(app: app, goal: goal),
      ),
    );
  }

  static GoalProgress get _progress => GoalProgress.instance;

  /// [asks] one after the other; null when left half way: nothing is
  /// counted, and they are asked again.
  Future<List<int>?> _ask(
    BuildContext context,
    List<GoalAsk> asks, {
    required bool verdict,
  }) async {
    final List<int> said = [];
    final bool whole = await GoalRun.open(context, [
      for (final (int i, GoalAsk a) in asks.indexed)
        (_, next) => GoalAskPage(
          key: ValueKey('ask-page-$i'),
          goal: goal,
          ask: a,
          at: i,
          of: asks.length,
          verdict: verdict,
          onDone: (o) {
            said.add(o);
            next();
          },
        ),
    ]);
    return whole && said.length == asks.length ? said : null;
  }

  /// The question each step opens on, before any of them: only taken, as
  /// each step answers its own.
  Future<void> _first(BuildContext context) async {
    final List<int>? said = await _ask(context, [
      for (final GoalStep s in goal.steps) s.open,
    ], verdict: false);
    if (said == null) return;
    await _progress.put(goal.id, _progress.of(goal.id).copyWith(first: said));
    Analytics.capture('goal begun', {
      'goal': goal.id,
      'right': firstRight(goal).length,
      'of': said.length,
    });
  }

  /// The steps not proven yet, each in a case not seen: another each try.
  Future<void> _prove(BuildContext context) async {
    final NavigatorState nav = Navigator.of(context);
    final GoalStand stand = _progress.of(goal.id);
    final List<int> open = [
      for (int i = 0; i < goal.steps.length; i++)
        if (!stand.proven.contains(i)) i,
    ];
    final List<GoalAsk> asks = [
      for (final int i in open)
        goal.steps[i].prove[stand.tries % goal.steps[i].prove.length],
    ];
    final List<int>? said = await _ask(context, asks, verdict: true);
    if (said == null) return;
    final Set<int> right = {
      for (final (int n, int i) in open.indexed)
        if (said[n] == asks[n].answer) i,
    };
    final Set<int> proven = {...stand.proven, ...right};
    await _progress.put(
      goal.id,
      stand.copyWith(
        proven: proven,
        tries: stand.tries + 1,
        // A step missed is opened again: only that one.
        steps: stand.steps.intersection(proven),
        provedOn: proven.length == goal.steps.length ? DateTime.now() : null,
      ),
    );
    Analytics.capture('goal proved', {
      'goal': goal.id,
      'right': proven.length,
      'of': goal.steps.length,
      'before': firstRight(goal).length,
      'reached': _progress.of(goal.id).reached,
    });
    await _marks(nav);
  }

  Future<void> _later(BuildContext context) async {
    final NavigatorState nav = Navigator.of(context);
    final List<GoalAsk> asks = [for (final GoalStep s in goal.steps) s.later];
    final List<int>? said = await _ask(context, asks, verdict: true);
    if (said == null) return;
    final Set<int> kept = {
      for (final (int i, int o) in said.indexed)
        if (o == asks[i].answer) i,
    };
    await _progress.put(goal.id, _progress.of(goal.id).copyWith(kept: kept));
    Analytics.capture('goal kept', {
      'goal': goal.id,
      'right': kept.length,
      'of': asks.length,
    });
    await _marks(nav);
  }

  Future<void> _marks(NavigatorState nav) =>
      nav.push(AstuteRoute<void>(builder: (_) => GoalDoneScreen(goal: goal)));

  /// A step, on one screen from end to end: the answer to its opening
  /// question, why through a few cards, the rule, and the rule tried.
  Future<void> _step(BuildContext context, int i) async {
    if (!goalOpen(app, goal)) {
      await requirePlus(context, app, () => _step(context, i), source: 'goal');
      return;
    }
    final GoalStep step = goal.steps[i];
    final List<int> first = _progress.of(goal.id).first;
    final String title = remoteText(step.title, languageOf(context.l10n)) ?? '';
    final bool whole = await GoalRun.open(context, [
      if (i < first.length)
        (_, next) => GoalAskPage(
          goal: goal,
          ask: step.open,
          given: first[i],
          onDone: (_) => next(),
        ),
      (_, next) => DeckViewerScreen(
        app: app,
        deck: step.cards,
        title: title,
        countsAsRead: true,
        source: 'goal',
        onEnd: next,
      ),
      (_, next) => GoalRulePage(goal: goal, step: i, onNext: next),
      (_, next) => GoalAskPage(
        goal: goal,
        ask: step.practice,
        verdict: true,
        onDone: (_) => next(),
      ),
    ]);
    if (!whole) return;
    final GoalStand now = _progress.of(goal.id);
    await _progress.put(goal.id, now.copyWith(steps: {...now.steps, i}));
    Analytics.capture('goal step done', {'goal': goal.id, 'step': i + 1});
  }

  @override
  String get screenName => 'goal';

  @override
  Widget build(BuildContext context) => ScreenView(
    name: 'goal',
    child: Scaffold(
      backgroundColor: context.p.surface,
      body: ListenableBuilder(
        listenable: Listenable.merge([app, _progress]),
        builder: (context, _) => _page(context),
      ),
    ),
  );

  Widget _page(BuildContext context) {
    final l = context.l10n;
    final String lang = languageOf(l);
    final GoalStand stand = _progress.of(goal.id);
    final bool open = goalOpen(app, goal);
    final int last = goal.steps.length + 1;
    bool done(int at) => at == 0
        ? stand.begun
        : at == last
        ? stand.reached
        : stand.steps.contains(at - 1);
    int next = 0;
    while (next < last && done(next)) {
      next++;
    }
    final bool all = next == last && done(last);

    final DateTime? later = laterOn(goal);
    final bool due = later != null && !DateTime.now().isBefore(later);

    void go(int at) {
      if (at == 0) {
        if (!stand.begun) _first(context);
      } else if (at > last) {
        due ? _later(context) : _marks(Navigator.of(context));
      } else if (at == last) {
        all ? _marks(Navigator.of(context)) : _prove(context);
      } else {
        _step(context, at - 1);
      }
    }

    // The steps are taken in order; one done can be gone over again.
    bool reach(int at) => at > last
        ? due || stand.kept != null
        : at == next || (done(at) && at != 0);
    final bool shut = next > 0 && !all && !open;

    Widget row(int at) {
      final String title = at == 0
          ? l.goalFirst
          : at > last
          ? l.goalLater
          : at == last
          ? l.goalProve
          : remoteText(goal.steps[at - 1].title, lang) ?? '';
      final int all3 = goal.steps.length;
      final String line = at == 0
          ? (stand.begun
                ? l.goalScore(firstRight(goal).length, all3)
                : l.goalFirstLine)
          : at > last
          ? (stand.kept != null
                ? l.goalScore(stand.kept!.length, all3)
                : later != null && !due
                ? MaterialLocalizations.of(context).formatMediumDate(later)
                : l.goalLaterLine)
          : at == last
          ? (stand.tries == 0
                ? l.goalProveLine
                : l.goalScore(stand.proven.length, all3))
          // Gone through, a step is its rule: what there is to keep.
          : remoteText(
                  stand.steps.contains(at - 1)
                      ? goal.steps[at - 1].rule
                      : goal.steps[at - 1].line,
                  lang,
                ) ??
                '';
      return CourseStep(
        key: ValueKey('goal-row-$at'),
        title: title,
        line: line,
        number: at,
        icon: at == 0
            ? Icons.question_mark_rounded
            : at > last
            ? Icons.schedule_rounded
            : at == last
            ? Icons.flag_rounded
            : null,
        color: goal.color,
        ink: goal.ink,
        now: at > last ? due : at == next && !all,
        done: at > last ? stand.kept != null : done(at),
        locked: !open && at > 0 && at <= last,
        first: at == 0,
        last: at == last + 1,
        onTap: reach(at) ? () => go(at) : null,
      );
    }

    final GoalArt? art = goal.art;
    final ({int done, int of}) count = goalCount(goal);
    return CoursePage(
      title: goal.title(lang),
      line: goal.can(lang),
      color: goal.color,
      seed: goal.id,
      shape: art == null ? 1 : art.size.width / art.size.height,
      object: art == null
          ? SubjectObject(
              subject: kTopics[goal.topicKey]!.name,
              ink: Colors.white,
            )
          : GoalPicture(goal: goal, printed: true),
      done: count.done,
      of: count.of,
      rows: [for (int i = 0; i <= last + 1; i++) row(i)],
      action: ChunkyButton(
        key: const ValueKey('goal-go'),
        label: due
            ? l.goalLater
            : all
            ? l.goalReached
            : shut
            ? l.goalUnlock
            : next == 0
            ? l.goalStart
            : l.goalGoOn,
        fill: goal.color,
        ink: goal.ink,
        height: 54,
        onPressed: () => shut && next == last
            ? requirePlus(context, app, () => go(next), source: 'goal')
            : go(due ? last + 1 : next),
      ),
      note: !app.isPlus && open && !all ? l.goalFreeLine : null,
    );
  }
}

/// The end of a course, and of its check a week later: each rule, and
/// whether the reader had it before, has it now, and kept it.
class GoalDoneScreen extends StatelessWidget implements NamedScreen {
  const GoalDoneScreen({super.key, required this.goal});

  final GoalPath goal;

  @override
  String get screenName => 'goal done';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final String lang = languageOf(l);
    final GoalStand s = GoalProgress.instance.of(goal.id);
    final Color ink = goal.ink;
    final bool reached = s.reached;
    final bool kept = s.kept?.length == goal.steps.length;
    final List<(String, Set<int>)> marks = [
      (l.goalBefore, firstRight(goal)),
      // A week on, every rule was proven: what is new is what stayed.
      s.kept == null ? (l.goalNow, s.proven) : (l.goalLater, s.kept!),
    ];
    double wide(int n) => n == 1 && s.kept != null ? 82 : 60;
    final TextStyle head = AppText.body(
      size: 14,
      weight: FontWeight.w700,
      height: 1.15,
      color: ink,
    );
    return ScreenView(
      name: 'goal done',
      child: Scaffold(
        backgroundColor: goal.color,
        body: SafeArea(
          child: Pad(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) => SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: box.maxHeight),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                kept
                                    ? l.goalKept
                                    : reached
                                    ? goal.done(lang)
                                    : l.goalNotYet,
                                style: AppText.display(
                                  size: box.maxHeight < 560 ? 36 : 50,
                                  weight: FontWeight.w600,
                                  height: 1.02,
                                  spacing: -1.7,
                                  color: ink,
                                ),
                              ),
                            ),
                            Pad(
                              padding: const EdgeInsets.symmetric(vertical: 26),
                              child: Column(
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      const Spacer(),
                                      for (final (int n, m) in marks.indexed)
                                        SizedBox(
                                          width: wide(n),
                                          child: Text(
                                            m.$1,
                                            textAlign: TextAlign.center,
                                            style: head,
                                          ),
                                        ),
                                    ],
                                  ),
                                  for (int i = 0; i < goal.steps.length; i++)
                                    Pad(
                                      padding: const EdgeInsets.only(top: 20),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              remoteText(
                                                    goal.steps[i].rule,
                                                    lang,
                                                  ) ??
                                                  '',
                                              style: AppText.body(
                                                size: 18,
                                                weight: FontWeight.w600,
                                                height: 1.28,
                                                color: ink,
                                              ),
                                            ),
                                          ),
                                          for (final (int n, m)
                                              in marks.indexed)
                                            SizedBox(
                                              width: wide(n),
                                              child: _Mark(
                                                key: ValueKey('mark-$i-$n'),
                                                good: m.$2.contains(i),
                                                goal: goal,
                                                after: n == 0
                                                    ? null
                                                    : i * 180 + 250,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Text(
                              reached ? goal.doneLine(lang) : l.goalNotYetLine,
                              style: AppText.body(
                                size: 18,
                                weight: FontWeight.w500,
                                height: 1.4,
                                color: ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const Gap(22),
                ChunkyButton(
                  key: const ValueKey('goal-done-go'),
                  label: reached ? l.goalNext : l.goalAgain,
                  fill: ink,
                  ink: goal.color,
                  height: 54,
                  onPressed: () {
                    final NavigatorState nav = Navigator.of(context);
                    nav.pop();
                    if (reached) nav.maybePop();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A rule known, a full disc with its tick; not known, a disc faint enough
/// to read as empty. [after], in milliseconds, it lands in its turn.
class _Mark extends StatelessWidget {
  const _Mark({
    super.key,
    required this.good,
    required this.goal,
    required this.after,
  });

  final bool good;
  final GoalPath goal;
  final int? after;

  @override
  Widget build(BuildContext context) {
    final Widget disc = Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: good ? goal.ink : goal.ink.withValues(alpha: 0.14),
      ),
      child: good
          ? Icon(Icons.check_rounded, size: 24, color: goal.color)
          : null,
    );
    final int? wait = after;
    return Center(
      child: wait == null || !good || MediaQuery.disableAnimationsOf(context)
          ? disc
          : TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: Duration(milliseconds: wait + 420),
              curve: Interval(
                wait / (wait + 420),
                1,
                curve: Curves.easeOutBack,
              ),
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: disc,
            ),
    );
  }
}
