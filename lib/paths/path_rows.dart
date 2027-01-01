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
import 'path_chapter.dart' show pathLine, wayTitle;
import '../widgets/segmented.dart';
import 'path_cards.dart';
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
        child: Pad(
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
                        const Gap.across(8),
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
                    const Gap(5),
                    Text(
                      wayTitle(context, reader, path, next),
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
                    const Gap(12),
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
              const Gap.across(18),
              Semantics(
                button: true,
                label: context.l10n.pathNextStep,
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

/// Every path there is, each by its own picture: the skills' or the
/// subjects', by a switch over them, the reader's own first in each.
class EveryPathScreen extends StatefulWidget implements NamedScreen {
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
    return Navigator.of(context)
        .push(AstuteRoute<void>(builder: (_) => EveryPathScreen(app: app)));
  }

  @override
  String get screenName => 'every path';

  @override
  State<EveryPathScreen> createState() => _EveryPathScreenState();
}

class _EveryPathScreenState extends State<EveryPathScreen> {
  /// Which of the two: 0 the skills, 1 the subjects.
  int _side = 0;

  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _pick(int side) {
    if (side == _side) return;
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() => _side = side);
  }

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    final AppState app = widget.app;
    return Scaffold(
      backgroundColor: p.surface,
      body: ListenableBuilder(
        listenable: Listenable.merge([
          app,
          CourseProgress.instance,
          CourseCatalog.revision,
        ]),
        builder: (context, _) {
          final PathReader reader = PathReader(app);
          final List<String> own = _side == 0
              ? [for (final String k in app.skills) 'skill.$k']
              : subjectsWanted(app);
          final List<LearnPath> every = _side == 0
              ? everySkillPath()
              : everySubjectPath();
          final List<LearnPath> paths = [
            for (final String id in own)
              for (final LearnPath q in every)
                if (q.id == id) q,
            for (final LearnPath q in every)
              if (!own.contains(q.id)) q,
          ];
          return BackHeaderPage(
            header: Row(
              children: [
                BackCircle(onPressed: () => Navigator.of(context).pop()),
              ],
            ),
            builder: (context, top) => LayoutBuilder(
              builder: (context, box) {
                const double side = 20, gap = 12;
                final int across = box.maxWidth >= 600 ? 4 : 2;
                final double width =
                    (box.maxWidth - side * 2 - gap * (across - 1)) / across;
                return CustomScrollView(
                  key: const ValueKey('every-path'),
                  controller: _scroll,
                  slivers: [
                    SliverPadding(
                      padding: margins(
                        context,
                        EdgeInsets.fromLTRB(side, top + 14, side, 18),
                      ),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                l.everyPath,
                                style: AppText.display(
                                  size: 34,
                                  weight: FontWeight.w600,
                                  height: 1.05,
                                  spacing: -1,
                                  color: p.ink,
                                ),
                              ),
                            ),
                            const Gap(18),
                            AppSegmented(
                              labels: [l.skillsHubTitle, l.profileTipSubjects],
                              selected: _side,
                              onPick: _pick,
                              keyOf: (i) => ValueKey('every-path-side-$i'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: margins(
                        context,
                        EdgeInsets.fromLTRB(
                          side,
                          0,
                          side,
                          MediaQuery.paddingOf(context).bottom + 28,
                        ),
                      ),
                      sliver: SliverGrid.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: across,
                          mainAxisSpacing: gap,
                          crossAxisSpacing: gap,
                          mainAxisExtent: PathPoster.heightFor(context, width),
                        ),
                        itemCount: paths.length,
                        itemBuilder: (context, i) => PathPoster(
                          key: ValueKey('every-path-${paths[i].id}'),
                          path: paths[i],
                          reader: reader,
                          onTap: () => openPathPage(
                            context,
                            app,
                            paths[i],
                            from: 'every path',
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}
