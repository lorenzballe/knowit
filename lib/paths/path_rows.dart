/// The paths in a list: the reader's own, a row each with the next thing to
/// do on it (Explore's "Your paths"), and every one there is, on a page of
/// its own.
library;

import 'package:flutter/material.dart';

import '../analytics.dart';
import '../data/topics.dart';
import '../l10n/l10n.dart';
import '../screens/skills_hub_screen.dart' show SkillScreen;
import '../screens/subject_home_screen.dart' show SubjectHomeScreen;
import '../state/app_state.dart';
import '../courses/course_progress.dart';
import '../courses/courses.dart' show CourseCatalog;
import '../theme.dart';
import '../widgets/quick_return.dart' show BackHeaderPage;
import '../widgets/ui.dart' show BackCircle;
import 'path_chapter.dart' show pathLine;
import 'path_steps.dart';
import 'paths.dart';

/// The subjects [app]'s reader asked for, the ones they want most of first;
/// Thinking, which nobody chooses, after them.
List<String> subjectsWanted(AppState app) {
  final List<String> picked = [
    for (final String k in kTopicOrder)
      if (k != 'thinking' && app.pickedTopics.contains(k)) k,
  ];
  final Map<String, int> at = {
    for (final (int i, String k) in picked.indexed) k: i,
  };
  double weight(String k) => app.topicWeights[k] ?? 0;
  picked.sort((a, b) {
    final int by = weight(b).compareTo(weight(a));
    return by != 0 ? by : at[a]!.compareTo(at[b]!);
  });
  return [...picked, 'thinking'];
}

/// The page a path has to itself: its skill's, or its subject's; on
/// [chapter], where the reader asked for one.
Future<void> openPathPage(
  BuildContext context,
  AppState app,
  LearnPath path, {
  required String from,
  String? chapter,
}) => path.skill == null
    ? SubjectHomeScreen.open(
        context,
        app,
        path.name,
        from: from,
        chapter: chapter,
      )
    : SkillScreen.open(context, app, path.skill!, from: from, chapter: chapter);

/// One of the reader's paths: whose it is, what comes next, how far they
/// are, and the way straight on to it. The rest of the row opens the path.
class YourPathRow extends StatelessWidget {
  const YourPathRow({
    super.key,
    required this.app,
    required this.path,
    required this.onTap,
    required this.onGo,
  });

  final AppState app;
  final LearnPath path;
  final VoidCallback onTap;

  /// The arrow: on with the next step.
  final void Function(PathStep step) onGo;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final PathReader reader = PathReader(app);
    final PathLook look = lookOf(context, path);
    final PathStep? next = reader.next(path);
    if (next == null) return const SizedBox.shrink();
    final Color mark = legibleOn(look.colour, p.surface);
    return Semantics(
      button: true,
      child: GestureDetector(
        key: ValueKey('your-path-${path.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 17),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        PathMark(path: path, size: 16, ink: mark),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            pathName(context, path),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(
                              size: 14,
                              weight: FontWeight.w600,
                              height: 1.3,
                              color: p.inkMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      stepTitle(context, next),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.display(
                        size: 21,
                        weight: FontWeight.w600,
                        height: 1.14,
                        spacing: -0.4,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    PathBars(
                      shares: [
                        for (final c in path.chapters) reader.shareOf(c),
                      ],
                      colour: pathLine(context, path),
                      track: p.ink.withValues(alpha: p.isDark ? 0.16 : 0.12),
                      height: 4,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Semantics(
                button: true,
                label: context.l10n.nextStep,
                child: GestureDetector(
                  key: ValueKey('your-path-go-${path.id}'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onGo(next),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: look.colour,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 23,
                      color: look.ink,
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
}

/// Every path there is: the skills', then the subjects', the reader's own
/// first in each.
class EveryPathScreen extends StatelessWidget {
  const EveryPathScreen({super.key, required this.app});

  final AppState app;

  static Future<void> open(
    BuildContext context,
    AppState app, {
    required String from,
  }) {
    Analytics.capture('every path opened', {
      'from': from,
      'is_plus': app.isPlus,
    });
    return Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => EveryPathScreen(app: app)));
  }

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    return Scaffold(
      backgroundColor: p.surface,
      body: ListenableBuilder(
        listenable: Listenable.merge([
          app,
          CourseProgress.instance,
          CourseCatalog.revision,
        ]),
        builder: (context, _) {
          final Set<String> own = {
            ...app.skills.map((k) => 'skill.$k'),
            ...subjectsWanted(app),
          };
          List<LearnPath> ownFirst(List<LearnPath> paths) => [
            for (final String id in own)
              for (final LearnPath q in paths)
                if (q.id == id) q,
            for (final LearnPath q in paths)
              if (!own.contains(q.id)) q,
          ];
          final List<Object> items = [
            l.skillsHubTitle,
            ...ownFirst(everySkillPath()),
            l.profileTipSubjects,
            ...ownFirst(everySubjectPath()),
          ];
          return BackHeaderPage(
            header: Row(
              children: [
                BackCircle(onPressed: () => Navigator.of(context).pop()),
                const SizedBox(width: 12),
                Expanded(
                  child: Center(
                    child: Text(
                      l.everyPath,
                      style: AppText.body(
                        size: 17,
                        weight: FontWeight.w700,
                        color: p.ink,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 56),
              ],
            ),
            builder: (context, top) => ListView.builder(
              key: const ValueKey('every-path'),
              padding: EdgeInsets.fromLTRB(
                20,
                top + 6,
                20,
                MediaQuery.paddingOf(context).bottom + 28,
              ),
              itemCount: items.length,
              itemBuilder: (context, i) {
                final Object item = items[i];
                if (item is String) {
                  return Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 10 : 34, bottom: 4),
                    child: Semantics(
                      header: true,
                      child: Text(
                        item,
                        style: AppText.display(
                          size: 26,
                          weight: FontWeight.w600,
                          spacing: -0.6,
                          color: p.ink,
                        ),
                      ),
                    ),
                  );
                }
                return _PathLine(
                  app: app,
                  path: item as LearnPath,
                  first: items[i - 1] is String,
                );
              },
            ),
          );
        },
      ),
    );
  }
}

/// A path in the list of all: its mark, its name, what the reader can do at
/// its end, and how far they are once they have begun.
class _PathLine extends StatelessWidget {
  const _PathLine({required this.app, required this.path, required this.first});

  final AppState app;
  final LearnPath path;

  /// Whether it stands right under its group's name, where no line parts it
  /// from what is above.
  final bool first;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final PathReader reader = PathReader(app);
    final PathLook look = lookOf(context, path);
    return Semantics(
      button: true,
      child: GestureDetector(
        key: ValueKey('every-path-${path.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => openPathPage(context, app, path, from: 'every path'),
        child: Container(
          decoration: BoxDecoration(
            border: first
                ? null
                : Border(top: BorderSide(color: p.ink.withValues(alpha: 0.1))),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                child: PathMark(
                  path: path,
                  size: 24,
                  ink: legibleOn(look.colour, p.surface),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pathName(context, path),
                      style: AppText.body(
                        size: 17,
                        weight: FontWeight.w700,
                        height: 1.25,
                        spacing: -0.3,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      pathPromise(context, path),
                      style: AppText.body(
                        size: 14,
                        height: 1.35,
                        color: p.inkMuted,
                      ),
                    ),
                    if (reader.isBegun(path)) ...[
                      const SizedBox(height: 11),
                      PathBars(
                        shares: [
                          for (final c in path.chapters) reader.shareOf(c),
                        ],
                        colour: pathLine(context, path),
                        track: p.ink.withValues(alpha: p.isDark ? 0.16 : 0.12),
                        height: 4,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(Icons.chevron_right_rounded, size: 22, color: p.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}
