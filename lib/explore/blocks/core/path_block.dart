/// The paths on Explore (lib/paths/): a subject's own, first on its page;
/// and the reader's, on Explore for every subject, a row each with the next
/// thing to do on it (owner, 28 December 2026: a path for everything, clear,
/// where one could tell what to do).
library;

import 'package:flutter/material.dart';

import '../../../data/topics.dart';
import '../../../l10n/l10n.dart';
import '../../../paths/path_rows.dart';
import '../../../paths/path_steps.dart' show openStep;
import '../../../paths/path_view.dart';
import '../../../paths/paths.dart';
import '../../../screens/skills_hub_screen.dart' show SkillScreen;
import '../../../theme.dart';
import '../../../widgets/explore/first_shelves.dart' show ShelfLink;
import '../../explore_block.dart';
import 'layout.dart';

/// The path of the subject in view: what the reader can do at its end, where
/// they are, the next step, and every chapter. On a subject's page only.
class PathBlock extends ExploreBlock with SectionLayout {
  const PathBlock();

  @override
  String get name => 'path';

  @override
  double get gap => 8;

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final String? subject = host.subject;
    final String? key = subject == null ? null : topicKeyForName(subject);
    final LearnPath? path = key == null ? null : subjectPath(key);
    if (path == null || path.chapters.isEmpty) return null;
    // The room of a chapter under it: the shelves after it are the day's,
    // not one more step.
    return Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: PathView(
        key: ValueKey('path-of-${path.id}'),
        app: host.app,
        path: path,
      ),
    );
  }
}

/// The reader's own paths, [ExploreSection.limit] of them (three): the ones
/// taken up, the latest first, then those of the skills and the subjects
/// they asked for. A row opens the path, its arrow goes on with it at once.
class YourPathsBlock extends ExploreBlock with SectionLayout {
  const YourPathsBlock();

  @override
  String get name => 'your-paths';

  @override
  bool get onSubjectPages => false;

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final app = host.app;
    final List<LearnPath> paths = yourPaths(
      app,
      subjectsWanted(app),
      limit: section.limit ?? 3,
    );
    if (paths.isEmpty) return null;
    void open(LearnPath path) {
      host.note(section, 'path opened', {'path': path.id});
      if (path.skill case final skill?) {
        SkillScreen.open(context, app, skill, from: 'your paths');
      } else {
        host.openSubject(kTopics[path.name]!.name);
      }
    }

    return SectionFrame(
      title: section.title(host.language) ?? context.l10n.yourPaths,
      line: section.subtitle(host.language),
      trailing: ShelfLink(
        key: const ValueKey('your-paths-all'),
        label: context.l10n.learnSeeAll,
        onTap: () => EveryPathScreen.open(context, app, from: 'explore'),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (int i, LearnPath path) in paths.indexed) ...[
              if (i > 0)
                Container(
                  height: 1,
                  color: context.p.ink.withValues(alpha: 0.1),
                ),
              YourPathRow(
                app: app,
                path: path,
                onTap: () => open(path),
                onGo: (step) => openStep(
                  context,
                  app,
                  path,
                  step,
                  from: 'your paths',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
