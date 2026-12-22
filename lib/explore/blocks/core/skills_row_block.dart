/// Every skill in one row, the reader's own first, each a tap from its page
/// (lib/screens/skills_hub_screen.dart): the way from Explore to a skill's
/// cards, books and courses without going through Your journey (owner, 21
/// December 2026). Nothing is picked here: that is the profile's.
library;

import 'package:flutter/material.dart';

import '../../../data/skills.dart';
import '../../../l10n/l10n.dart';
import '../../../screens/skills_hub_screen.dart'
    show SkillScreen, SkillTile, SkillsPage, skillFace;
import '../../../remote/knobs.dart';
import '../../../widgets/explore/first_shelves.dart' show ShelfFrame;
import '../../../widgets/training.dart' show pickedSkills;
import '../../explore_block.dart';
import 'layout.dart';

class SkillsRowBlock extends ExploreBlock with SectionLayout {
  const SkillsRowBlock();

  /// How tall a skill's card is in the row.
  static const RemoteNumber kTall = RemoteNumber(
    'skills.rowTall',
    fallback: 164,
    min: 110,
    max: 220,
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
          itemBuilder: (context, i) => SizedBox(
            width: tall * 0.96,
            child: SkillTile(
              key: ValueKey('skills-row-${skills[i].name}'),
              skill: skills[i],
              book: skillFace(host.app, skills[i]),
              onTap: () => SkillScreen.open(
                context,
                host.app,
                skills[i],
                from: 'explore',
              ),
            ),
          ),
        ),
      ),
    );
  }
}
