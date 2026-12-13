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

import 'dart:math' as math;
import 'dart:ui' show FontFeature, ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'brand_mark.dart';
import 'hand_glass.dart' show LiquidGlass;
import 'reminder_ask.dart'
    show ReminderMoment, habitReminderTime, reminderTimes;
import 'ui.dart' show clockTime;

/// Puts the question. Returns the time the reminder will come at ("HH:mm")
/// for "Turn on", or null for "Not now" (a sheet swiped away is one too).
Future<String?> showNotifPrePrompt(BuildContext context, AppState app) {
  HapticFeedback.lightImpact();
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: Colors.black.withValues(
      alpha: context.p.isDark ? 0.62 : 0.42,
    ),
    builder: (_) => NotifPrePrompt(app: app),
  );
}

/// The sheet itself. Public so a test and the review shots can lay it out.
///
/// A floating card from the bottom: a glimpse of the lock screen — the
/// hour in large, light figures and, dropping in under it, the
/// notification as the phone will show it, in glass — then a chip with
/// the time that opens the clock to move it, the title and the line
/// centred, "Turn on" across the sheet and a quiet "Not now" under it.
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
  late String _at = habitReminderTime(widget.app) ?? widget.app.notifyTime;

  ReminderMoment get _moment {
    final int i = reminderTimes().take(3).toList().indexOf(_at);
    return i < 0 ? ReminderMoment.other : ReminderMoment.values[i];
  }

  String _questionAt(String at) =>
      widget.question ??
      widget.app.leadOn(widget.app.firstNudgeAt(at)).question;

  late String _question = _questionAt(_at);

  void _answer(String? at) {
    HapticFeedback.selectionClick();
    Navigator.of(context).pop(at);
  }

  Future<void> _pickTime() async {
    HapticFeedback.selectionClick();
    final List<String> hm = _at.split(':');
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.tryParse(hm.first) ?? 20,
        minute: int.tryParse(hm.last) ?? 30,
      ),
    );
    if (picked == null || !mounted) return;
    final String at =
        '${picked.hour.toString().padLeft(2, '0')}:'
        '${picked.minute.toString().padLeft(2, '0')}';
    HapticFeedback.selectionClick();
    setState(() {
      _at = at;
      _question = _questionAt(at);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final double foot = math.max(MediaQuery.paddingOf(context).bottom, 12);
    final Color sheet = p.isDark ? const Color(0xFF1A1A1E) : p.surfaceRaised;
    final String time = clockTime(context, _at);
    return Padding(
      padding: EdgeInsets.fromLTRB(10, 0, 10, foot - 4),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Container(
            key: const ValueKey('reminder-ask'),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: sheet,
              borderRadius: BorderRadius.circular(38),
              border: Border.all(
                color: p.isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.black.withValues(alpha: 0.04),
                width: 0.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: p.isDark ? 0.5 : 0.18),
                  blurRadius: 40,
                  offset: const Offset(0, 16),
                ),
              ],
            ),
            child: Stack(
              children: [
                // The hour's light, soft at the top of the sheet: no box,
                // only a glow the notification floats in.
                Positioned(
                  left: 0,
                  right: 0,
                  top: -120,
                  height: 380,
                  child: IgnorePointer(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          radius: 0.75,
                          colors: [
                            _moment.ground.withValues(
                              alpha: p.isDark ? 0.2 : 0.16,
                            ),
                            _moment.ground.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    Center(
                      child: Container(
                        width: 36,
                        height: 5,
                        decoration: BoxDecoration(
                          color: p.inkFaint.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // The lock screen's hour, large and light.
                            ExcludeSemantics(
                              child: Text(
                                time,
                                key: const ValueKey('reminder-preview-time'),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                style:
                                    AppText.display(
                                      size: 58,
                                      weight: FontWeight.w300,
                                      height: 1,
                                      spacing: -1.5,
                                      color: p.ink.withValues(alpha: 0.92),
                                    ).copyWith(
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _DropIn(
                              child: _LockNotification(
                                title: l.nudgeTitle,
                                question: _question,
                                now: l.notifPreNow,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Center(
                              child: _TimeChip(
                                label: l.everyDayAt(time),
                                tone: _moment.tone(p),
                                onTap: _pickTime,
                              ),
                            ),
                            const SizedBox(height: 22),
                            Semantics(
                              header: true,
                              child: Text(
                                l.notifPreTitle,
                                textAlign: TextAlign.center,
                                style: AppText.display(
                                  size: 28,
                                  weight: FontWeight.w600,
                                  height: 1.1,
                                  spacing: -0.5,
                                  color: p.ink,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l.notifPreLine,
                              textAlign: TextAlign.center,
                              style: AppText.body(
                                size: 15,
                                height: 1.4,
                                color: p.inkMuted,
                              ),
                            ),
                            // Said only where it is true: a trial that will
                            // charge, with a warning still to come for it.
                            if (widget.app.warnsBeforeTrialEnds) ...[
                              const SizedBox(height: 6),
                              Text(
                                l.reminderAskTrialLine,
                                key: const ValueKey('reminder-ask-trial'),
                                textAlign: TextAlign.center,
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
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          GlassAnswer(
                            key: const ValueKey('reminder-yes'),
                            label: l.notifPreYes,
                            tint: _moment.ground,
                            onTap: () => _answer(_at),
                          ),
                          const SizedBox(height: 4),
                          Semantics(
                            button: true,
                            child: GestureDetector(
                              key: const ValueKey('reminder-not-now'),
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _answer(null),
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: 48,
                                ),
                                child: Center(
                                  child: Text(
                                    l.notifPreNotNow,
                                    style: AppText.body(
                                      size: 16,
                                      weight: FontWeight.w600,
                                      color: p.inkMuted,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The notification drops in from above with a soft settle, once; still
/// where the reader asks for less motion.
class _DropIn extends StatelessWidget {
  const _DropIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: const Interval(0.25, 1, curve: Curves.easeOutBack),
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, -26 * (1 - t)),
          child: Transform.scale(scale: 0.96 + 0.04 * t, child: child),
        ),
      ),
      child: child,
    );
  }
}

/// The notification as an iPhone's lock screen shows it: a rounded glass
/// panel, the app's icon, its name and "now", the title and the question.
class _LockNotification extends StatelessWidget {
  const _LockNotification({
    required this.title,
    required this.question,
    required this.now,
  });

  final String title;
  final String question;
  final String now;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final bool dark = p.isDark;
    final Color ink = dark ? Colors.white : const Color(0xFF111114);
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 14, 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: dark
                  ? [
                      Colors.white.withValues(alpha: 0.14),
                      Colors.white.withValues(alpha: 0.09),
                    ]
                  : [
                      Colors.white.withValues(alpha: 0.9),
                      Colors.white.withValues(alpha: 0.78),
                    ],
            ),
            border: Border.all(
              color: dark
                  ? Colors.white.withValues(alpha: 0.12)
                  : Colors.black.withValues(alpha: 0.05),
              width: 0.8,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: dark ? 0.25 : 0.08),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ExcludeSemantics(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: const BrandMark(size: 38),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(
                              size: 15,
                              weight: FontWeight.w600,
                              height: 1.25,
                              color: ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          now,
                          style: AppText.body(
                            size: 13,
                            height: 1.25,
                            color: ink.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 1),
                    Text(
                      question,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(
                        size: 15,
                        height: 1.28,
                        color: ink.withValues(alpha: 0.88),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Every day at 20:30", on a small chip that opens the clock.
class _TimeChip extends StatelessWidget {
  const _TimeChip({
    required this.label,
    required this.tone,
    required this.onTap,
  });

  final String label;
  final Color tone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Semantics(
      button: true,
      child: GestureDetector(
        key: const ValueKey('reminder-time-chip'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 36,
          padding: const EdgeInsets.fromLTRB(12, 0, 10, 0),
          decoration: BoxDecoration(
            color: p.ink.withValues(alpha: p.isDark ? 0.08 : 0.05),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: p.ink.withValues(alpha: p.isDark ? 0.1 : 0.07),
              width: 0.8,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.schedule_rounded, size: 16, color: tone),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(
                    size: 14,
                    weight: FontWeight.w600,
                    color: p.ink,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.unfold_more_rounded, size: 16, color: p.inkMuted),
            ],
          ),
        ),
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
