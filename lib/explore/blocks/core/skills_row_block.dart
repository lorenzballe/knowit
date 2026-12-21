/// Every skill in one row, the reader's own first, each a tap from its page
/// (lib/screens/skills_hub_screen.dart): the way from Explore to a skill's
/// cards, books and courses without going through Your journey (owner, 21
/// December 2026). Nothing is picked here: that is the profile's.
library;

import 'package:flutter/material.dart';

import '../../../data/skills.dart';
import '../../../l10n/l10n.dart';
import '../../../screens/skills_hub_screen.dart'
    show SkillDisc, SkillScreen, SkillsPage;
import '../../../theme.dart';
import '../../../widgets/explore/first_shelves.dart' show ShelfLink;
import '../../../widgets/training.dart' show pickedSkills;
import '../../explore_block.dart';
import 'layout.dart';

class SkillsRowBlock extends ExploreBlock with SectionLayout {
  const SkillsRowBlock();

  static const double _width = 88;
  static const double _disc = 64;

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
    final double words = MediaQuery.textScalerOf(context).scale(13) * 1.2 * 3;
    return SectionFrame(
      title: section.title(host.language) ?? context.l10n.skillsHubTitle,
      line: section.subtitle(host.language),
      trailing: SkillsPage.kOn.on(host.app.remoteHere)
          ? ShelfLink(
              key: const ValueKey('skills-row-all'),
              label: context.l10n.learnSeeAll,
              onTap: () => SkillsPage.open(context, host.app, from: 'explore'),
            )
          : null,
      child: SizedBox(
        height: _disc + 8 + words + 2,
        child: ListView.separated(
          key: const ValueKey('skills-row'),
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: skills.length,
          separatorBuilder: (_, _) => const SizedBox(width: 10),
          itemBuilder: (context, i) {
            final Skill s = skills[i];
            final String name = context.l10n.skillName(s.name);
            return Semantics(
              button: true,
              label: name,
              excludeSemantics: true,
              child: GestureDetector(
                key: ValueKey('skills-row-${s.name}'),
                behavior: HitTestBehavior.opaque,
                onTap: () =>
                    SkillScreen.open(context, host.app, s, from: 'explore'),
                child: SizedBox(
                  width: _width,
                  child: Column(
                    children: [
                      SkillDisc(skill: s, size: _disc),
                      const SizedBox(height: 8),
                      Text(
                        name,
                        maxLines: 3,
                        textAlign: TextAlign.center,
                        style: AppText.body(
                          size: 13,
                          weight: FontWeight.w600,
                          height: 1.2,
                          color: context.p.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
