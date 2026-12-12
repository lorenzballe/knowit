/// The question before the system's notification prompt, put once the
/// reader has finished their first day's five (main.dart): what the one
/// notification a day will look like — today's card, its question — and
/// two answers in Liquid Glass, "Turn on" and "Not now".
///
/// "Turn on" keeps the reminder at the time the reader's habit points to
/// (or the one already set) and lets the system ask; the time can be moved
/// in Profile. "Not now" spends nothing: the system's prompt stays unasked,
/// and the question comes back some days later (AppState.shouldAskForPush).
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'hand_glass.dart' show LiquidGlass;
import 'reminder_ask.dart'
    show ReminderMoment, ReminderPreview, habitReminderTime, reminderTimes;
import 'ui.dart' show clockTime;

/// Puts the question. Returns the time the reminder will come at ("HH:mm")
/// for "Turn on", or null for "Not now" (a sheet swiped away is one too).
Future<String?> showNotifPrePrompt(BuildContext context, AppState app) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x8C141416),
    builder: (_) => NotifPrePrompt(app: app),
  );
}

/// The sheet itself. Public so a test and the review shots can lay it out.
class NotifPrePrompt extends StatefulWidget {
  const NotifPrePrompt({super.key, required this.app, this.question});

  final AppState app;

  /// The question the notification carries; by default the one the first
  /// nudge at that time will carry, from the reader's own cards.
  final String? question;

  @override
  State<NotifPrePrompt> createState() => _NotifPrePromptState();
}

class _NotifPrePromptState extends State<NotifPrePrompt> {
  late final String _at =
      habitReminderTime(widget.app) ?? widget.app.notifyTime;

  ReminderMoment get _moment {
    final int i = reminderTimes().take(3).toList().indexOf(_at);
    return i < 0 ? ReminderMoment.other : ReminderMoment.values[i];
  }

  late final String _question =
      widget.question ??
      () {
        final DateTime lands = widget.app.firstNudgeAt(_at);
        return widget.app.leadOn(lands).question;
      }();

  void _answer(String? at) {
    HapticFeedback.selectionClick();
    Navigator.of(context).pop(at);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    return Container(
      key: const ValueKey('reminder-ask'),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      padding: EdgeInsets.only(
        top: 12,
        bottom: MediaQuery.paddingOf(context).bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: p.inkMuted.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(9),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ReminderPreview(
                    moment: _moment,
                    time: clockTime(context, _at),
                    title: '\u{1F9E0} ${l.nudgeTitle}',
                    question: _question,
                  ),
                  const SizedBox(height: 24),
                  Semantics(
                    header: true,
                    child: Text(
                      l.notifPreTitle,
                      style: AppText.display(
                        size: 24,
                        weight: FontWeight.w600,
                        height: 1.15,
                        spacing: -0.3,
                        color: p.ink,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l.notifPreLine,
                    style: AppText.body(
                      size: 14,
                      height: 1.4,
                      color: p.inkMuted,
                    ),
                  ),
                  // Said only where it is true: a trial that will charge,
                  // with a warning still to come for it.
                  if (widget.app.warnsBeforeTrialEnds) ...[
                    const SizedBox(height: 6),
                    Text(
                      l.reminderAskTrialLine,
                      key: const ValueKey('reminder-ask-trial'),
                      style: AppText.body(
                        size: 14,
                        weight: FontWeight.w500,
                        height: 1.4,
                        color: p.ink,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
            child: Row(
              children: [
                Expanded(
                  child: GlassAnswer(
                    key: const ValueKey('reminder-not-now'),
                    label: l.notifPreNotNow,
                    onTap: () => _answer(null),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GlassAnswer(
                    key: const ValueKey('reminder-yes'),
                    label: l.notifPreYes,
                    tint: _moment.ground,
                    onTap: () => _answer(_at),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A button in Liquid Glass, as iOS 26 draws a sheet's answers: plain glass,
/// or glass tinted in a colour for the one that goes ahead. Where there is
/// no glass (Android, the web) the tinted one is the page's solid primary
/// and the plain one a raised outline.
class GlassAnswer extends StatelessWidget {
  const GlassAnswer({
    super.key,
    required this.label,
    required this.onTap,
    this.tint,
  });

  final String label;
  final VoidCallback onTap;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final bool primary = tint != null;
    // On glass the words are the page's ink; on the solid primary, the
    // ink of the reversed pair.
    final Color ink = primary ? p.onInverse : p.ink;
    final Widget words = Center(
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppText.body(size: 16, weight: FontWeight.w600, color: ink),
      ),
    );
    // The answer that goes ahead is solid, the page's ink reversed, as
    // Apple's own sheets set their one prominent button. Glass tinted in
    // the moment's colour read as a muddy olive over the dark sheet.
    if (primary) {
      return Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              color: p.inverse,
              borderRadius: BorderRadius.circular(26),
            ),
            child: words,
          ),
        ),
      );
    }
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: 52,
          child: LiquidGlass(
            radius: 26,
            tint: tint,
            strength: primary ? 2 : 1.2,
            solid: BoxDecoration(
              color: primary ? p.inverse : p.surfaceRaised,
              borderRadius: BorderRadius.circular(26),
              border: primary ? null : Border.all(color: p.lineStrong),
            ),
            child: words,
          ),
        ),
      ),
    );
  }
}
