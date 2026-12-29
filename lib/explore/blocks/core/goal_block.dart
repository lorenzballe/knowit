import 'package:flutter/material.dart';

import '../../../analytics.dart';
import '../../../data/goals.dart';
import '../../../l10n/l10n.dart';
import '../../../models/pill.dart';
import '../../../remote/knobs.dart';
import '../../../state/app_state.dart';
import '../../../state/debug_looks.dart';
import '../../../widgets/area_marks.dart';
import '../../../widgets/explore/first_shelves.dart';
import '../../../widgets/explore/form_shelves.dart';
import '../../explore_block.dart';
import 'layout.dart';
import '../../../screens/area_screen.dart';
import '../../../theme.dart';
import 'held.dart';

/// Where a card pays off in a life (lib/data/goals.dart), on Explore for
/// every subject, under the same words its cards carry on their backs:
/// "Useful for: Money and shopping". For a reader who aims somewhere
/// (AppState.aims: the areas picked on the profile, read from what they
/// want to learn, or, with neither, from why they said they learn), one of
/// their areas a day, each in turn, so two or three never show the same
/// one two days running, and Explore puts it among the first shelves
/// ([withAimShelf]); for a reader who aims nowhere, every area in turn, an
/// area a day, the same for everybody (Goal.ofDayAmong).
class GoalBlock extends ExploreBlock with SectionLayout {
  const GoalBlock();

  /// "Useful for: …" on Explore (`explore.usefulFor`): off as it ships, the
  /// owner having found it out of place until its paths are made richer
  /// (21 December 2026); the document brings it back.
  static const RemoteFlag kShown = RemoteFlag(
    'explore.usefulFor',
    fallback: false,
  );

  /// A test's own answer, over the document's.
  static bool? shownForTests;

  @override
  String get name => 'goal';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    if (host.subject != null) return null;
    if (!(shownForTests ?? kShown.on(host.app.remoteHere))) return null;
    final AppState app = host.app;
    // A reader who has said what they want to learn has "To learn: …" for
    // it (learn_for_block.dart), named as they named it. The area that
    // skill belongs to, under a name they never picked ("Useful for:
    // People" for one who picked Persuasion), read as a second shelf of
    // the same thing with cards beside the point (owner, 20 December
    // 2026). The document brings it back with `"withSkills": true`.
    if (app.skills.isNotEmpty && section.json['withSkills'] != true) {
      return null;
    }
    final l = context.l10n;
    final Goal area = Goal.ofDayAmong(app.aims, app.today);
    // Held for the day: a card read and come back from stays in its place.
    final List<Pill> cards = held(
      app,
      'goal:${area.key}',
      () => area.cardsFor(app.today, app.seenIds),
    );
    if (cards.isEmpty) return null;
    return ShelfFrame(
      title: l.goalShelf(goalName(l, area)),
      line: goalLine(l, area),
      // The area's own page: its paths, the moves it trains, more of it.
      trailing: TextButton(
        key: const ValueKey('goal-see-all'),
        onPressed: () => AreaScreen.open(context, app, area, from: 'shelf'),
        style: TextButton.styleFrom(
          foregroundColor: context.p.ink,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          visualDensity: VisualDensity.compact,
        ),
        child: Text(
          l.booksSeeAll,
          style: AppText.body(size: 13.5, weight: FontWeight.w700),
        ),
      ),
      child: EditorialRow(
        pills: cards,
        isRead: host.isRead,
        onShown: (pill) => host.seen(section, pill),
        onOpen: (shelf, pill) {
          Analytics.capture('area opened', {
            'area': area.key,
            'rank': shelf.indexOf(pill) + 1,
          });
          host.open(section, shelf, pill);
        },
      ),
    );
  }
}

/// Explore's sections with the shelf of the reader's goal among the first,
/// after Today's five and what to continue: a reader who said on the profile
/// where they want to see more clearly was told there would be cards for it
/// every day, and this is where they are. With no goal, or with the block
/// already placed by the server, the sections as the server sent them.
///
/// In What to learn's look E, as the developer tools try it, the week's
/// skill has its shelf there too, over the goal's (FocusBlock).
List<ExploreSection> withAimShelf(AppState app, List<ExploreSection> sections) {
  final bool aim =
      app.aims.isNotEmpty && !sections.any((s) => s.block == 'goal');
  final bool focus =
      DebugLooks.learnPicked == LearnLook.weekly &&
      !sections.any((s) => s.block == 'focus');
  if (!aim && !focus) return sections;
  var at = 0;
  for (final (int i, ExploreSection s) in sections.indexed) {
    if (const {'your-five', 'going', 'continue'}.contains(s.id)) at = i + 1;
  }
  return [
    ...sections.take(at),
    if (focus) const ExploreSection(id: 'focus', block: 'focus'),
    if (aim) const ExploreSection(id: 'goal', block: 'goal'),
    ...sections.skip(at),
  ];
}
