import 'package:flutter/material.dart';

import '../screens/paywall_screen.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../analytics.dart';

/// The three things Astute+ is: every card of the day the reader's own,
/// the map of what they know, and the whole archive. Anything gated behind
/// one of these opens the paywall for readers on the free plan.
///
/// Runs [action] when the reader has Astute+, otherwise pushes the paywall.
///
/// [source] names the gate that was reached for, and travels to the paywall
/// so its numbers can say which perk actually sells.
Future<void> requirePlus(
  BuildContext context,
  AppState app,
  VoidCallback action, {
  required String source,
}) async {
  // Which locked door the reader walked into, and whether they came back
  // through it: the gates that sell, and the ones that only stop people.
  Analytics.capture('plus gate reached', {
    'source': source,
    'is_plus': app.isPlus,
  });
  if (app.isPlus) {
    action();
    return;
  }
  await Navigator.of(context).push(
    AstuteRoute(
      builder: (_) => PaywallScreen(app: app, source: source),
    ),
  );
  Analytics.capture('plus gate left', {
    'source': source,
    'unlocked': app.isPlus,
  });
  // Coming back with the trial started, go straight through to what they
  // were reaching for.
  if (app.isPlus && context.mounted) action();
}

/// Small lock chip that marks a gated entry point on the free plan.
class PlusLock extends StatelessWidget {
  final bool locked;
  const PlusLock({super.key, required this.locked});

  @override
  Widget build(BuildContext context) {
    if (!locked) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(left: 8),
      padding: margins(
        context,
        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      ),
      decoration: BoxDecoration(
        color: context.p.link.withValues(alpha: 0.12),
        borderRadius: rounded(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_rounded, size: 12, color: context.p.link),
          const Gap.across(4),
          Text(
            'Astute+',
            style: AppText.label(
              size: 12,
              weight: FontWeight.w600,
              spacing: 0.2,
              color: context.p.link,
            ),
          ),
        ],
      ),
    );
  }
}
