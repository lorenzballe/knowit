/// A path taken in its order: on the free plan a step opens once the ones
/// before it are done (`path.inOrder`). A step reached for before its turn
/// says which one comes first, on a small sheet, and the two ways on: that
/// one, or Astute+, which takes them in any order.
library;

import 'package:flutter/material.dart';

import '../analytics.dart';
import '../courses/course_progress.dart';
import '../courses/lesson_page.dart' show lessonOpen;
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/astute_sheet.dart';
import '../widgets/balanced_text.dart';
import '../widgets/chunky.dart';
import '../widgets/premium.dart';
import 'path_road.dart' show nextLine;
import 'path_steps.dart';
import 'paths.dart';

/// Where the sheet leads.
enum _Way { first, skip }

/// Whether the reader can take [step] to its end on their plan: a step the
/// free plan opens whole, a course's lesson that opens, questions whose
/// chapter is read.
bool _canFinish(PathReader reader, LearnPath path, PathStep step) =>
    !reader.isLocked(path, step) &&
    (step is! LessonsStep ||
        lessonOpen(
          step.course,
          step.course.lessons.indexWhere(
            (l) => !CourseProgress.instance.isDone(l.id),
          ),
        ));

/// Reaches for [step] of [path] before its turn. Where the step that comes
/// first can be done as things stand, a sheet says it and offers both ways;
/// where that one needs Astute+ too, there is one way on, and it is the
/// offer.
Future<void> openEarly(
  BuildContext context,
  AppState app,
  LearnPath path,
  PathStep step,
) async {
  final PathReader reader = PathReader(app);
  final PathStep? first = reader.next(path);
  final bool two = first != null && _canFinish(reader, path, first);
  Analytics.capture('path step early', {
    'path': path.id,
    'step': step.id,
    'first': first?.id,
    'can_finish_first': two,
  });
  final _Way? way = two
      ? await showAstuteSheet<_Way>(
          context,
          builder: dressed(
            'sheet path skip',
            (_) => AstuteSheet(
              glow: [lookOf(context, path).colour],
              child: _First(reader: reader, path: path, step: first),
            ),
          ),
        )
      : _Way.skip;
  if (!context.mounted) return;
  switch (way) {
    case _Way.first:
      await openStep(context, app, path, first!);
    case _Way.skip:
      await requirePlus(
        context,
        app,
        () => openStep(context, app, path, step),
        source: 'path',
      );
    case null:
      break;
  }
}

/// The step that comes first, and why.
class _First extends StatelessWidget {
  const _First({required this.reader, required this.path, required this.step});

  final PathReader reader;
  final LearnPath path;
  final PathStep step;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    final PathLook look = lookOf(context, path, reader.chapterOf(path, step));
    return SingleChildScrollView(
      key: const ValueKey('path-first'),
      padding: margins(context, const EdgeInsets.fromLTRB(24, 26, 24, 10)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: BalancedText(
              l.pathFirst(stepTitle(context, step)),
              style: AppText.display(
                size: 29,
                weight: FontWeight.w600,
                height: 1.08,
                spacing: -0.7,
                color: p.ink,
              ),
            ),
          ),
          const Gap(10),
          Text(
            l.pathFirstLine,
            style: AppText.body(size: 16, height: 1.45, color: p.inkMuted),
          ),
          const Gap(22),
          ChunkyButton(
            key: const ValueKey('path-first-go'),
            label: nextLine(context, reader, path, step),
            fill: look.colour,
            ink: look.ink,
            height: 54,
            onPressed: () => Navigator.of(context).pop(_Way.first),
          ),
          Semantics(
            button: true,
            child: GestureDetector(
              key: const ValueKey('path-first-skip'),
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).pop(_Way.skip),
              child: Container(
                constraints: const BoxConstraints(minHeight: 52),
                alignment: Alignment.center,
                child: Text(
                  l.pathSkipAhead,
                  textAlign: TextAlign.center,
                  style: AppText.body(
                    size: 15.5,
                    weight: FontWeight.w700,
                    color: p.link,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
