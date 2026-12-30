import 'package:flutter/material.dart';

import '../data/levels.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/fit_text.dart';
import '../widgets/level_sun.dart';
import '../widgets/level_up.dart' show levelStandingOf;
import '../widgets/quick_return.dart' show BackHeaderPage;
import '../widgets/skill_score.dart' show scoreNumber;
import '../widgets/ui.dart';

/// The levels of the Astute score, from the first to the last, each with its
/// own sun, one ring wider than the one before: where the reader stands, how
/// far the next one is, and what is still to come. A tap on the sun of Your
/// journey opens it. It took the place of two pages, the path and the week,
/// that said the journey again in grey (24 December 2026).
class LevelsScreen extends StatefulWidget implements NamedScreen {
  const LevelsScreen({super.key, required this.app});

  final AppState app;

  static void open(BuildContext context, AppState app) =>
      Navigator.of(context)
          .push(AstuteRoute<void>(builder: (_) => LevelsScreen(app: app)));

  @override
  String get screenName => 'levels';

  @override
  State<LevelsScreen> createState() => _LevelsScreenState();
}

class _LevelsScreenState extends State<LevelsScreen> {
  int? _told;

  @override
  void initState() {
    super.initState();
    LevelMemory.read().then((int? told) {
      if (mounted && told != _told) setState(() => _told = told);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Color ink = context.p.ink;
    final LevelStanding s = levelStandingOf(widget.app, _told);
    return ScreenView(
      name: 'levels',
      child: Scaffold(
        backgroundColor: context.p.surface,
        body: BackHeaderPage(
          side: 20,
          header: Row(
            children: [
              BackCircle(onPressed: () => Navigator.of(context).maybePop()),
              const Gap.across(12),
              Expanded(
                child: Text(
                  l.journeyChapterLevels,
                  style: AppText.display(
                    size: 27,
                    weight: FontWeight.w600,
                    height: 1,
                    spacing: -.8,
                    color: ink,
                  ),
                ),
              ),
            ],
          ),
          builder: (context, top) => ListView(
            key: const ValueKey('levels-page'),
            padding: margins(
              context,
              EdgeInsets.fromLTRB(
                20,
                top + 18,
                20,
                32 + MediaQuery.paddingOf(context).bottom,
              ),
            ),
            children: [
              for (int i = 0; i < kScoreLevels.length; i++)
                _Level(at: i, standing: s),
            ],
          ),
        ),
      ),
    );
  }
}

class _Level extends StatelessWidget {
  const _Level({required this.at, required this.standing});

  final int at;
  final LevelStanding standing;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Color ink = context.p.ink;
    final bool here = at == standing.reached;
    final bool ahead = at > standing.reached;
    final ScoreLevel level = kScoreLevels[at];
    final ScoreLevel? next = standing.next;
    final Color hue = at == 0 ? LevelSun.disc : LevelSun.rings[at - 1];
    return Semantics(
      container: true,
      child: Pad(
        key: ValueKey('level-${level.id}'),
        padding: EdgeInsets.symmetric(vertical: here ? 14 : 9),
        child: Row(
          children: [
            // The one the reader is on stands larger, its number on it.
            SizedBox(
              width: 116,
              child: Center(
                child: Opacity(
                  opacity: ahead ? .4 : 1,
                  child: SizedBox.square(
                    dimension: here ? 116 : 78,
                    child: LevelSun(
                      reached: at,
                      ground: context.p.surface,
                      child: here
                          ? Text(
                              scoreNumber(context, standing.shown),
                              style: AppText.display(
                                size: 40,
                                weight: FontWeight.w600,
                                height: 1,
                                color: LevelSun.ink,
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ),
            const Gap.across(18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (here) ...[
                    Text(
                      l.youAreHere,
                      style: AppText.body(
                        size: 12,
                        weight: FontWeight.w700,
                        spacing: 1.4,
                        color: hue,
                      ),
                    ),
                    const Gap(5),
                  ],
                  FitText(
                    l.scoreLevel(level.id),
                    maxLines: 1,
                    minSize: 15,
                    style: AppText.display(
                      size: here ? 30 : 23,
                      weight: FontWeight.w600,
                      height: 1.15,
                      spacing: -.6,
                      color: ahead ? ink.withValues(alpha: .5) : ink,
                    ),
                  ),
                  const Gap(3),
                  Text(
                    !here
                        ? l.journeyToGoPoints(level.from)
                        : next == null
                        ? l.levelTop
                        : standing.answersShort > 0
                        ? l.levelAnswersTo(
                            standing.answersShort,
                            l.scoreLevel(next.id),
                          )
                        : l.levelPointsTo(
                            standing.pointsShort!,
                            l.scoreLevel(next.id),
                          ),
                    style: AppText.body(
                      size: 14.5,
                      weight: here ? FontWeight.w600 : FontWeight.w500,
                      height: 1.3,
                      color: ink.withValues(alpha: here ? .8 : .5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
