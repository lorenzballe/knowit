import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../theme.dart';
import '../astute_sheet.dart';
import '../sheet_actions.dart';

/// "Where you live", for a reader who has not said: one tile in place of
/// the shelf's cards, with what switching it on gives and the promise about
/// what is kept, and the one button that asks.
///
/// The asking itself is not here. It is the place capture's own sheet
/// (docs/PLACES.md §2), handed in as [onSwitchOn], so this shelf and every
/// other door to it ask the same way and say the same thing.
class WhereYouLiveAsk extends StatelessWidget {
  const WhereYouLiveAsk({super.key, required this.onSwitchOn});

  final VoidCallback onSwitchOn;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: AstuteSurface(
        key: const ValueKey('where-you-live-ask'),
        radius: 26,
        glowHeight: 220,
        rim: false,
        glow: const [Color(0xFF00D451), Color(0xFF00A6FF), Color(0xFFFF2D5F)],
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const PlaceGlyph(size: 62),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      l.whereYouLiveAsk,
                      style: AppText.body(
                        size: 14,
                        weight: FontWeight.w500,
                        height: 1.4,
                        color: p.inkMuted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SheetPrimary(
                key: const ValueKey('where-you-live-switch-on'),
                label: l.whereYouLiveSwitchOn,
                leading: const Icon(Icons.near_me_rounded),
                onTap: onSwitchOn,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
