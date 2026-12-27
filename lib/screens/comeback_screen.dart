import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

import '../data/topics.dart';
import '../state/app_state.dart';
import '../state/reminder_times.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import 'personalize_screen.dart' show MorningScene;
import '../books/player_room.dart' show PlayerAway;

/// Shown once when a streak has lapsed: glad the reader is here, what the
/// lapse did not take, and the way in.
///
/// It used to open on "You missed 3 days." at the size of a headline, and
/// count the cards that "went unread" — a bill, handed to the one reader
/// who came back. The week strip under the title already shows the gap;
/// nothing here needs to say it again.
class ComebackScreen extends StatelessWidget {
  final AppState app;
  final VoidCallback onContinue;

  const ComebackScreen({
    super.key,
    required this.app,
    required this.onContinue,
  });

  /// The topic the reader has kept the most pills from — the one they will
  /// miss noticing.
  String? get _favouriteTopic {
    if (app.savedIds.isEmpty) return null;
    final counts = <String, int>{};
    for (final id in app.savedIds) {
      final key = id.split('-').first;
      final style = kTopics[key];
      if (style != null) {
        counts[style.name] = (counts[style.name] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) return null;
    final best = counts.entries.reduce((a, b) => a.value >= b.value ? a : b);
    return best.key;
  }

  // Nothing of a small player over its foot: a button to go on stands
  // there (BookPlayerRoom).
  @override
  Widget build(BuildContext context) =>
      PlayerAway(child: Builder(builder: _built));

  Widget _built(BuildContext context) {
    final favourite = _favouriteTopic;
    final int due = app.dueReviews.length;
    final bool kept = app.keptWeeks > 0 || favourite != null || due > 0;
    // Moving the reminder is offered only where there is one to move: a
    // reader the system will not let the app reach has no reminder, and a
    // button that moves it says otherwise.
    final bool reminder = app.notificationsOn && app.notificationsAllowed;
    // The evening, or the morning where the evening is theirs already.
    final List<String> times = reminderTimes();
    final String other = app.notifyTime == times.last
        ? times.first
        : times.last;

    return Scaffold(
      backgroundColor: context.p.surface,
      body: SafeArea(
        child: FlexPage(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // A welcome, not a verdict: the counter is reset either way,
              // and the reader who came back is the one worth talking to.
              Eyebrow(context.l10n.welcomeBack),
              const SizedBox(height: 11),
              Text(
                context.l10n.comebackTitle,
                style: AppText.display(
                  size: 38,
                  weight: FontWeight.w700,
                  height: 1.05,
                  spacing: -1.5,
                  color: context.p.ink,
                ),
              ),
              const SizedBox(height: 11),
              if (app.bestStreak > 0)
                Text(
                  context.l10n.bestStreakStillRecord(app.bestStreak),
                  style: AppText.body(
                    size: 16,
                    height: 1.45,
                    color: context.p.inkMuted,
                  ),
                ),
              const SizedBox(height: 22),
              // A new morning, and the days nobody takes away standing in
              // it. The empty week drawn here before was the lapse again.
              SizedBox(
                // Less of it on a short phone, so the way in needs no scroll.
                height:
                    (MediaQuery.sizeOf(context).height * .39 -
                            (reminder ? 40 : 0))
                        .clamp(150.0, 330.0),
                width: double.infinity,
                child: MorningScene(
                  child: app.bestStreak == 0
                      ? null
                      : Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${app.bestStreak}',
                                    key: const ValueKey('comeback-days'),
                                    style: AppText.display(
                                      size: 92,
                                      weight: FontWeight.w600,
                                      height: 1,
                                      spacing: -3.4,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    context.l10n.profileInARowLabel(
                                      app.bestStreak,
                                    ),
                                    style: AppText.body(
                                      size: 17,
                                      weight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                ),
              ),
              // What the lapse did not take, when there is any: five days
              // out of seven still keep a week, and those weeks are still
              // theirs; so is the subject they keep most; and a card they
              // got right, come back to see whether it stuck, is a better
              // reason to open the app than a broken counter is.
              if (kept) ...[
                const SizedBox(height: 22),
                Eyebrow(context.l10n.comebackStillYours),
                if (app.keptWeeks > 0)
                  _KeptLine(
                    icon: Icons.calendar_today_rounded,
                    color: const Color(0xFFFFE600),
                    text: context.l10n.nWeeksKept(app.keptWeeks),
                  ),
                if (favourite != null)
                  _KeptLine(
                    icon: Icons.bookmark_rounded,
                    color: kTopics.values
                        .firstWhere((s) => s.name == favourite)
                        .color,
                    text: context.l10n.stillMostKeptTopic(
                      context.l10n.subjectOf(favourite),
                    ),
                  ),
                if (due > 0)
                  _KeptLine(
                    icon: Icons.replay_rounded,
                    color: const Color(0xFF00E5A0),
                    text: context.l10n.cardsDueBackToday(due),
                  ),
              ],
              const SizedBox(height: 22),
              const Spacer(),
              PrimaryButton(
                label: context.l10n.startAgainWithTodaysFive,
                onPressed: onContinue,
              ),
              if (reminder) ...[
                const SizedBox(height: 4),
                QuietButton(
                  label: context.l10n.moveMyReminderTo(
                    clockTime(context, other),
                  ),
                  onPressed: () async {
                    await app.setNotifyTime(other);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          context.l10n.dailyNudgeMovedTo(
                            clockTime(context, other),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _KeptLine extends StatelessWidget {
  const _KeptLine({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Icon(
            icon,
            size: 18,
            color: color.computeLuminance() > .4 ? Colors.black : Colors.white,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: AppText.body(
              size: 16,
              weight: FontWeight.w600,
              height: 1.35,
              color: context.p.ink,
            ),
          ),
        ),
      ],
    ),
  );
}
