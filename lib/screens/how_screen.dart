import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme.dart';
import '../widgets/colour_panel.dart';
import '../widgets/how_scenes.dart';
import '../widgets/quick_return.dart' show BackHeaderPage;
import '../widgets/ui.dart';

/// The disclosure screen — says up front that the cards are model-written,
/// and how one reaches the reader: four panels of full colour, each a flat
/// scene (lib/widgets/how_scenes.dart) over what it says.
///
/// Every line here is a claim about how the app works, so each has to stay
/// true, and says no more than is: the cards are written ahead into a bank,
/// not the same morning; each names where its facts come from; most, not
/// all, have been read by a second model as a critic, and what it could
/// not confirm waits on a list for a person (tool/cards/UNVERIFIED.md),
/// which is not empty; the day deals cards the reader has not read, and a
/// card they got right comes back to see whether it stuck; enough readers
/// calling one untrue takes it out of the deal until a person has checked
/// it (functions/src/scorecard.ts). It used to promise that what could not
/// be backed up was cut and that the sources were checked again every
/// month, neither of which was so, and before that a card drafted on the
/// morning it was read and "the twelve you picked". When the list is empty
/// and a monthly check runs, the words can say so again.
class HowScreen extends StatelessWidget implements NamedScreen {
  const HowScreen({super.key});

  @override
  String get screenName => 'how';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final steps = [
      (
        scene: HowScene.written,
        colour: const Color(0xFF6E3AFF),
        title: l.howStep1Title,
        sub: l.howStep1Line,
      ),
      (
        scene: HowScene.checked,
        colour: const Color(0xFF00875F),
        title: l.howStep2Title,
        sub: l.howStep2Line,
      ),
      (
        scene: HowScene.dealt,
        colour: const Color(0xFFE2501C),
        title: l.howStep3Title,
        sub: l.howStep3Line,
      ),
      (
        scene: HowScene.readers,
        colour: const Color(0xFFD81F68),
        title: l.howStep4Title,
        sub: l.howStep4Line,
      ),
    ];
    return ScreenView(
      name: 'how',
      child: Scaffold(
        backgroundColor: context.p.surface,
        body: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: BackHeaderPage(
                  side: 20,
                  header: Align(
                    alignment: Alignment.centerLeft,
                    child: BackCircle(
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  builder: (context, top) => ListView(
                    padding: margins(
                      context,
                      EdgeInsets.fromLTRB(16, top + 20, 16, 28),
                    ),
                    children: [
                      Pad(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          l.howTitle,
                          style: AppText.display(
                            size: 36,
                            weight: FontWeight.w600,
                            height: 1.08,
                            spacing: -1.2,
                            color: context.p.ink,
                          ),
                        ),
                      ),
                      const Gap(14),
                      Pad(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          l.howIntro,
                          style: AppText.body(
                            size: 17,
                            height: 1.45,
                            color: context.p.ink.withValues(alpha: .7),
                          ),
                        ),
                      ),
                      const Gap(28),
                      for (final s in steps) ...[
                        ColourPanel(
                          colour: s.colour,
                          radius: 30,
                          light: const Alignment(0, -.62),
                          reach: .78,
                          padding: const EdgeInsets.fromLTRB(22, 22, 22, 26),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              HowScenePicture(s.scene),
                              const Gap(24),
                              Text(
                                s.title,
                                style: AppText.display(
                                  size: 28,
                                  weight: FontWeight.w600,
                                  height: 1.1,
                                  spacing: -.7,
                                  color: Colors.white,
                                ),
                              ),
                              const Gap(10),
                              Text(
                                s.sub,
                                style: AppText.body(
                                  size: 16,
                                  weight: FontWeight.w500,
                                  height: 1.45,
                                  color: Colors.white.withValues(alpha: .92),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Gap(12),
                      ],
                      const Gap(22),
                      Pad(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              l.howReportTitle,
                              style: AppText.display(
                                size: 26,
                                weight: FontWeight.w600,
                                height: 1.12,
                                spacing: -.6,
                                color: context.p.ink,
                              ),
                            ),
                            const Gap(8),
                            Text(
                              '${l.howReportLine}\n${l.howFoot}',
                              style: AppText.body(
                                size: 16,
                                height: 1.45,
                                color: context.p.ink.withValues(alpha: .7),
                              ),
                            ),
                            // The books' covers are their publishers' own,
                            // fetched from Open Library: said where the app
                            // says how it is made
                            // (web/cards/covers/SOURCES.json has each one's
                            // record).
                            const Gap(26),
                            Text(
                              l.howCoverCredit,
                              key: const ValueKey('how-cover-credit'),
                              style: AppText.body(
                                size: 13,
                                height: 1.45,
                                color: context.p.ink.withValues(alpha: .5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
