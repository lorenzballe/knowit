/// Explore's shelf of paths with a goal: one tile each, the one under way
/// first, and See all to the page with every one.
library;

import 'package:flutter/material.dart';

import '../explore/blocks/core/layout.dart';
import '../explore/explore_block.dart';
import '../data/topics.dart';
import '../l10n/l10n.dart';
import '../widgets/explore/first_shelves.dart' show ShelfLink;
import 'goal_progress.dart';
import 'goals.dart';
import 'goals_screens.dart';

class GoalsBlock extends ExploreBlock with SectionLayout {
  const GoalsBlock();

  @override
  String get name => 'goals';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    GoalProgress.instance.load();
    final String? subject = host.subject;
    final String? key = subject == null
        ? null
        : (topicKeyForName(subject) ?? subject);
    if (goalsFor(topicKey: key).isEmpty) return null;
    final l = context.l10n;
    void all() => GoalsScreen.open(context, host.app);
    return SectionFrame(
      title: section.title(host.language) ?? l.goalsTitle,
      line: section.subtitle(host.language) ?? l.goalsLine,
      trailing: key != null
          ? null
          : ShelfLink(
              key: const ValueKey('goals-all'),
              label: l.learnSeeAll,
              onTap: all,
            ),
      child: ListenableBuilder(
        listenable: GoalProgress.instance,
        builder: (context, _) {
          final List<GoalPath> goals = goalsFor(topicKey: key)
              .take(section.limit ?? 8)
              .toList();
          final double tall =
              kGoalsTall.value *
              MediaQuery.textScalerOf(context).scale(10) /
              10;
          return SizedBox(
            height: tall,
            child: ListView.separated(
              key: const ValueKey('goals-row'),
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: goals.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, i) => SizedBox(
                width: tall * 1.12,
                child: GoalTile(
                  key: ValueKey('goal-${goals[i].id}'),
                  goal: goals[i],
                  onTap: () => GoalScreen.open(
                    context,
                    host.app,
                    goals[i],
                    from: 'explore',
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
