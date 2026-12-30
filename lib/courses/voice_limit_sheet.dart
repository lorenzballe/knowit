/// What the reader is told when a story or a lesson cannot be heard
/// ([VoiceNotice], raised by the player, lib/courses/voice.dart):
///
/// * on the free plan, past the day's clips (`voice.freePerDay` on the
///   server): today's free listening is heard, and Astute+ keeps it going
///   (the paywall, source `voice limit`);
/// * on Astute+ or a trial, past theirs: when listening is back, and
///   nothing to buy;
/// * when it is not available right now (the voice's month spent, no
///   credit, no network): calmly, to try again in a while.
///
/// The app's own sheet (lib/widgets/astute_sheet.dart): a card floating
/// above the bottom edge, lit by the subjects' colours, the title in
/// Fraunces and the words in Figtree, a medallion of glass, and the answers
/// as the app sets them everywhere (SheetActions). It never reaches into the
/// status bar ([screenTopOf]).
library;

import 'package:flutter/material.dart';

import '../analytics.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../sync/voice_clip_client.dart' show VoiceLimit;
import '../theme.dart';
import '../widgets/astute_sheet.dart';
import '../widgets/hand_glass.dart' show LiquidGlass;
import '../widgets/premium.dart' show requirePlus;
import '../widgets/screen_top.dart';
import '../widgets/sheet_actions.dart';
import 'voice.dart' show VoiceNotice;

/// The paywall's source for a reader sent there by the limit.
const String kVoiceLimitSource = 'voice limit';

/// Shows [notice] over [context]. With [app], a free reader's button opens
/// the paywall.
Future<void> showVoiceNotice(
  BuildContext context,
  VoiceNotice notice, {
  AppState? app,
  DateTime Function() now = DateTime.now,
}) async {
  final VoiceLimit? limit = notice.limit;
  final bool upsell = limit != null && !limit.plus && !(app?.isPlus ?? false);
  Analytics.capture('voice notice', {
    'kind': limit == null
        ? (notice.offline
              ? 'offline'
              : notice.tomorrow
              ? 'tomorrow'
              : 'unavailable')
        : (upsell ? 'free limit' : 'plus limit'),
  });
  final String? choice = await showAstuteSheet<String>(
    context,
    builder: dressed(
      'sheet voice limit',
      (_) => VoiceNoticeSheet(notice: notice, upsell: upsell, now: now()),
    ),
  );
  if (choice == 'plus' && app != null && context.mounted) {
    await requirePlus(context, app, () {}, source: kVoiceLimitSource);
  }
}

/// The sheet. Public so a test can lay it out, in every language and both
/// themes.
class VoiceNoticeSheet extends StatelessWidget {
  const VoiceNoticeSheet({
    super.key,
    required this.notice,
    required this.upsell,
    required this.now,
  });

  final VoiceNotice notice;

  /// A free reader past the day's clips: Astute+ is offered.
  final bool upsell;

  /// The moment it is shown: when listening is back is said from it.
  final DateTime now;

  /// When listening is back, in the reader's words: "at 4:00 PM" today, or
  /// "tomorrow at 01:00".
  static String backAt(BuildContext context, DateTime resets, DateTime now) {
    final l = context.l10n;
    final DateTime at = resets.toLocal();
    final String time = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(at),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime day = DateTime(at.year, at.month, at.day);
    return day.isAfter(today)
        ? l.voiceLimitTomorrowAt(time)
        : l.voiceLimitAtTime(time);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final VoiceLimit? limit = notice.limit;
    final String title;
    final String body;
    if (limit == null && notice.offline) {
      title = l.voiceOfflineTitle;
      body = l.voiceOfflineBody;
    } else if (limit == null && notice.tomorrow) {
      title = l.voiceTomorrowTitle;
      body = l.voiceTomorrowBody;
    } else if (limit == null) {
      title = l.voiceUnavailableTitle;
      body = l.voiceUnavailableBody;
    } else if (upsell) {
      title = l.voiceLimitFreeTitle;
      body = l.voiceLimitFreeBody;
    } else {
      title = l.voiceLimitPlusTitle;
      body = l.voiceLimitPlusBody(backAt(context, limit.resets, now));
    }
    final Size screen = MediaQuery.sizeOf(context);
    // Never into the clock: the sheet's room ends below the status bar.
    final double room = screen.height - screenTopOf(context) - 12;
    return AstuteSheet(
      key: ValueKey(
        limit == null
            ? 'voice-unavailable'
            : (upsell ? 'voice-limit-free' : 'voice-limit-plus'),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: room),
        child: SingleChildScrollView(
          padding: margins(context, const EdgeInsets.fromLTRB(26, 22, 26, 18)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: _Medallion(resting: limit == null)),
              const Gap(18),
              Text(
                l.voiceLimitEyebrow.toUpperCase(),
                textAlign: TextAlign.center,
                style: AppText.label(size: 12, color: p.inkFaint),
              ),
              const Gap(8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppText.display(
                  size: 25,
                  height: 1.14,
                  spacing: -0.6,
                  color: p.ink,
                ),
              ),
              const Gap(10),
              Text(
                body,
                textAlign: TextAlign.center,
                style: AppText.body(size: 15, height: 1.45, color: p.inkMuted),
              ),
              const Gap(26),
              if (upsell)
                SheetActions(
                  primaryKey: const ValueKey('voice-limit-plus-button'),
                  primary: l.voiceLimitFreeAction,
                  onPrimary: () => Navigator.of(context).pop('plus'),
                  secondaryKey: const ValueKey('voice-limit-not-now'),
                  secondary: l.voiceLimitNotNow,
                  onSecondary: () => Navigator.of(context).pop('later'),
                )
              else
                SheetActions(
                  primaryKey: const ValueKey('voice-limit-ok'),
                  primary: l.voiceLimitOk,
                  onPrimary: () => Navigator.of(context).pop('ok'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A round of glass holding the voice's mark: headphones, lit by the
/// subjects' colours; resting (a moon) when it is not available.
class _Medallion extends StatelessWidget {
  const _Medallion({required this.resting});

  final bool resting;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return SizedBox(
      width: 84,
      height: 84,
      child: Stack(
        alignment: Alignment.center,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: SweepGradient(
                colors: [
                  for (final Color c in [...kSheetGlow, kSheetGlow.first])
                    c.withValues(alpha: p.isDark ? 0.55 : 0.4),
                ],
              ),
            ),
            child: const SizedBox(width: 84, height: 84),
          ),
          LiquidGlass(
            circle: true,
            shadow: false,
            child: SizedBox(
              width: 68,
              height: 68,
              child: Icon(
                resting ? Icons.nightlight_round : Icons.headphones_rounded,
                size: 30,
                color: p.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
