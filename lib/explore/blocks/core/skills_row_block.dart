/// Every skill in one row, the reader's own first, each a tap from its page
/// (lib/screens/skills_hub_screen.dart): the way from Explore to a skill's
/// cards, books and courses without going through Your journey (owner, 21
/// December 2026). Nothing is picked here: that is the profile's.
library;

import 'package:flutter/material.dart';

import '../../../data/skill_scores.dart';
import '../../../data/skills.dart';
import '../../../l10n/l10n.dart';
import '../../../screens/skills_hub_screen.dart'
    show SkillScreen, SkillPlate, SkillStanding, SkillTile, SkillsPage;
import '../../../remote/knobs.dart';
import '../../../widgets/skill_score.dart' show scoreBookOf;
import '../../../widgets/explore/first_shelves.dart' show ShelfFrame;
import '../../../widgets/training.dart' show pickedSkills;
import '../../explore_block.dart';
import 'layout.dart';

class SkillsRowBlock extends ExploreBlock with SectionLayout {
  const SkillsRowBlock();

  /// How tall a skill's card is in the row.
  static const RemoteNumber kTall = RemoteNumber(
    'skills.rowTall',
    fallback: 196,
    min: 110,
    max: 260,
  );

  /// How the row's cards are drawn: 0 in the skill's full colour, 1 on a
  /// deep shade of it, 2 on the page's own panel.
  static const RemoteNumber kLook = RemoteNumber(
    'skills.rowLook',
    fallback: 2,
    min: 0,
    max: 2,
  );

  @override
  String get name => 'skills';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    if (host.subject != null) return null;
    final List<Skill> skills = <Skill>{
      ...pickedSkills(host.app),
      ...Skill.values,
    }.toList();
    final ScoreBook scores = scoreBookOf(host.app);
    final double tall =
        kTall.value * MediaQuery.textScalerOf(context).scale(10) / 10;
    return ShelfFrame(
      title: section.title(host.language) ?? context.l10n.skillsHubTitle,
      line: section.subtitle(host.language) ?? '',
      // The name opens the page of them all: no See all beside a row that
      // already holds every skill (owner, 22 December 2026).
      onTitle: SkillsPage.kOn.on(host.app.remoteHere)
          ? () => SkillsPage.open(context, host.app, from: 'explore')
          : null,
      child: SizedBox(
        height: tall,
        child: ListView.separated(
          key: const ValueKey('skills-row'),
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: skills.length,
          separatorBuilder: (_, _) => const SizedBox(width: 10),
          itemBuilder: (context, i) {
            final Skill skill = skills[i];
            final ValueKey<String> key = ValueKey('skills-row-${skill.name}');
            final SkillStanding standing = SkillStanding(
              skill,
              scores.of(skill),
            );
            void open() =>
                SkillScreen.open(context, host.app, skill, from: 'explore');
            return SizedBox(
              width: tall * 0.84,
              child: kLook.value == 0
                  ? SkillTile(
                      key: key,
                      skill: skill,
                      lined: false,
                      standing: standing,
                      onTap: open,
                    )
                  : SkillPlate(
                      key: key,
                      standing: standing,
                      deep: kLook.value == 1,
                      onTap: open,
                    ),
            );
          },
        ),
      ),
    );
  }
}
