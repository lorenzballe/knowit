import 'package:flutter/material.dart';

import '../../../data/goals.dart';
import '../../../data/learn_reading.dart';
import '../../../data/skills.dart';
import '../../../l10n/l10n.dart';
import '../../../models/pill.dart';
import '../../../screens/skills_hub_screen.dart' show SkillScreen;
import '../../../state/app_state.dart';
import '../../../state/debug_looks.dart';
import '../../../widgets/explore/card_tiles.dart';
import '../../../widgets/explore/first_shelves.dart';
import '../../explore_block.dart';
import 'layout.dart';
import 'learn_for_block.dart' show SkillShelfEnd;

/// The week's skill on Explore, in What to learn's look E as the developer
/// tools try it (lib/widgets/learn_looks.dart): cards that train it, not
/// read yet, the closest first, under its name and the mark its cards
/// carry. Among the first shelves, over the reader's goal's
/// (withAimShelf), for every subject; in every other look, and on a
/// subject's page, nothing.
class FocusBlock extends ExploreBlock with SectionLayout {
  const FocusBlock();

  @override
  String get name => 'focus';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    if (host.subject != null) return null;
    if (DebugLooks.learnPicked != LearnLook.weekly) return null;
    final AppState app = host.app;
    final l = context.l10n;
    final Skill skill = weekFocusOf(app).skill;
    // Not the cards the goal's shelf under it shows: the week's skill and
    // the goal often share cards, and one card twice in two rows reads as
    // a slip.
    final Set<String> aimShows = {
      if (app.aims.isNotEmpty)
        for (final Pill p in Goal.ofDayAmong(
          app.aims,
          app.today,
        ).cardsFor(app.today, app.seenIds))
          p.id,
    };
    final List<Pill> cards = [
      for (final Pill p in practiceCards(app, skill, count: 20))
        if (!aimShows.contains(p.id)) p,
    ].take(10).toList();
    if (cards.isEmpty) return null;
    return ShelfFrame(
      title: l.focusShelf(l.skillName(skill.name)),
      line: l.focusShelfLine,
      // The mark its cards carry, in the skill's colour: what the shelf is
      // of, at a glance.
      onTitle: () => SkillScreen.open(context, app, skill, from: 'shelf'),
      trailing: SkillShelfEnd(
        key: const ValueKey('focus-shelf-mark'),
        app: app,
        skill: skill,
      ),
      child: TileRow(
        size: TileSize.m,
        pills: cards,
        isRead: host.isRead,
        onShown: (pill) => host.seen(section, pill),
        onOpen: (shelf, pill) => host.open(section, shelf, pill),
      ),
    );
  }
}
