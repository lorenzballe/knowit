/// Where a message from the server stands (lib/remote/remote_messages.dart):
/// [RemoteMessageSlot], put once in each place a message can be — Today's
/// finished day, Explore's top, Profile under the record, the library's
/// top — draws the one due there, or nothing at all.
///
/// Three ways to draw it, all filled, none outlined, nothing under 12
/// points:
///
/// * `banner` — a slim row on a wash of the subject's colour: its mark in a
///   disc, the title, a line, and the way on;
/// * `card` — the subject's colour whole, as a cover: a kicker, the title in
///   Fraunces, a line, a button in the ink of the colour;
/// * `sheet` — the app's own sheet (lib/widgets/astute_sheet.dart), risen
///   once on a day it is due, over the place it is for.
///
/// What its button opens is done here ([runMessageAction]); a message that
/// names a card, a book, a course or a subject this phone has not got is
/// never shown.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../analytics.dart';
import '../courses/courses.dart';
import '../courses/courses_screen.dart';
import '../data/books.dart';
import '../data/pill_bank.dart';
import '../data/topics.dart';
import '../explore/blocks/core/books_block.dart' show openBookPage;
import '../l10n/l10n.dart';
import '../legal.dart';
import '../models/pill.dart';
import '../remote/remote.dart';
import '../remote/remote_messages.dart';
import '../screens/deck_viewer_screen.dart';
import '../screens/journey_screen.dart' show openJourney;
import '../screens/paywall_screen.dart';
import '../screens/reader_library_screen.dart';
import '../screens/subject_home_screen.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'astute_sheet.dart';
import 'press_scale.dart';
import 'subject_icon.dart';
import 'ui.dart';

/// The message due in [place] for [app]'s reader, or null.
RemoteMessage? messageDue(AppState app, String place, String language) =>
    RemoteMessages.due(
      place,
      app.remoteContext(language),
      subjects: app.pickedTopics,
      subjectKnown: kTopics.containsKey,
      known: (a) => _has(app, a),
    );

/// Whether the phone has what [action] names.
bool _has(AppState app, MessageAction action) => switch (action.open) {
  'card' => PillBank.byId(action.id!) != null,
  'book' => _book(app, action.id!) != null,
  'course' => kCourses.any((c) => c.id == action.id),
  'subject' => kTopics.containsKey(action.id),
  _ => true,
};

CardBook? _book(AppState app, String id) {
  for (final CardBook b in booksOf(PillBank.live, today: app.today)) {
    if (b.id == id) return b;
  }
  return null;
}

/// Does what [message]'s button says.
Future<void> runMessageAction(
  BuildContext context,
  AppState app,
  RemoteMessage message,
) async {
  final MessageAction? a = message.action;
  Analytics.capture('message tapped', {
    'message': message.id,
    'place': message.place,
    'style': message.style,
    'action': a?.open,
  });
  if (a == null) return;
  switch (a.open) {
    case 'card':
      final Pill? pill = PillBank.byId(a.id!);
      if (pill == null) return;
      await openDeckViewer(
        context,
        app,
        [pill],
        message.title,
        countsAsRead: true,
        source: 'message',
      );
    case 'book':
      final CardBook? book = _book(app, a.id!);
      if (book == null) return;
      await openBookPage(context, app, book, from: 'message');
    case 'course':
      for (final Course c in kCourses) {
        if (c.id == a.id) return openCourse(context, c);
      }
    case 'courses':
      openCourses(context, subject: a.id);
    case 'subject':
      await SubjectHomeScreen.open(context, app, a.id!, from: 'message');
    case 'library':
      await openReaderLibrary(context, app, from: 'message');
    case 'journey':
      openJourney(context, app);
    case 'paywall':
      if (app.paidPlus) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              PaywallScreen(app: app, source: 'message ${message.id}'),
        ),
      );
    case 'url':
      await openLink(a.url!);
  }
}

/// The place a message can stand in: the one due there, drawn as it says,
/// or nothing. Redrawn when the server's document changes.
class RemoteMessageSlot extends StatefulWidget {
  const RemoteMessageSlot({
    super.key,
    required this.app,
    required this.place,
    this.padding = EdgeInsets.zero,
  });

  final AppState app;

  /// One of [kMessagePlaces].
  final String place;

  /// Around the message, when there is one; nothing takes room otherwise.
  final EdgeInsets padding;

  @override
  State<RemoteMessageSlot> createState() => _RemoteMessageSlotState();
}

/// The messages said to PostHog in this sitting, and the sheets risen.
final Set<String> _said = {};

/// Forgets the sitting: every sheet may rise again. Tests, and nothing else.
@visibleForTesting
void resetMessageSittingForTest() => _said.clear();

class _RemoteMessageSlotState extends State<RemoteMessageSlot> {
  /// Put away while on screen: gone at once, whatever the log says next.
  final Set<String> _away = {};

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: Remote.revision,
    builder: (context, _, _) {
      final String language = Localizations.localeOf(context).languageCode;
      final RemoteMessage? m = messageDue(widget.app, widget.place, language);
      if (m == null || _away.contains(m.id)) return const SizedBox.shrink();
      if (m.style == 'sheet') {
        _riseOnce(m);
        return const SizedBox.shrink();
      }
      _seen(m);
      return Padding(
        padding: widget.padding,
        child: m.style == 'banner'
            ? MessageBanner(
                message: m,
                onTap: () => runMessageAction(context, widget.app, m),
                onDismiss: m.dismissible ? () => _dismiss(m) : null,
              )
            : MessageCard(
                message: m,
                onTap: () => runMessageAction(context, widget.app, m),
                onDismiss: m.dismissible ? () => _dismiss(m) : null,
              ),
      );
    },
  );

  void _seen(RemoteMessage m) {
    RemoteMessages.shown(m, widget.app.remoteContext('en').now);
    if (_said.add('shown:${m.id}')) {
      Analytics.capture('message shown', {
        'message': m.id,
        'place': m.place,
        'style': m.style,
      });
    }
  }

  void _dismiss(RemoteMessage m) {
    HapticFeedback.selectionClick();
    MessageLog.dismiss(m.id);
    Analytics.capture('message dismissed', {
      'message': m.id,
      'place': m.place,
      'style': m.style,
    });
    setState(() => _away.add(m.id));
  }

  /// A sheet rises once on a day it is due, and once in a sitting.
  void _riseOnce(RemoteMessage m) {
    final DateTime now = widget.app.remoteContext('en').now;
    final String today =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    if (MessageLog.last(m.id) == today || !_said.add('sheet:${m.id}')) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      // Never over another screen pushed on top of the place.
      if (ModalRoute.of(context)?.isCurrent == false) {
        _said.remove('sheet:${m.id}');
        return;
      }
      _seen(m);
      final bool? go = await showAstuteSheet<bool>(
        context,
        builder: (_) => MessageSheet(message: m),
      );
      if (!mounted) return;
      if (go ?? false) {
        await runMessageAction(context, widget.app, m);
      } else if (m.dismissible) {
        MessageLog.dismiss(m.id);
        Analytics.capture('message dismissed', {
          'message': m.id,
          'place': m.place,
          'style': m.style,
        });
      }
    });
  }
}

/// The subject [m] wears, if the build has it.
TopicStyle? _topicOf(RemoteMessage m) =>
    m.subject == null ? null : kTopics[m.subject];

/// The small round way to put a message away: a cross in a soft disc, a
/// 44-point target around it.
class _Dismiss extends StatelessWidget {
  const _Dismiss({required this.onTap, required this.ink});

  final VoidCallback onTap;
  final Color ink;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: context.l10n.messageHide,
    excludeSemantics: true,
    child: GestureDetector(
      key: const ValueKey('message-dismiss'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: ink.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.close_rounded, size: 15, color: ink),
          ),
        ),
      ),
    ),
  );
}

/// A slim row on a wash of the subject's colour.
class MessageBanner extends StatelessWidget {
  const MessageBanner({
    super.key,
    required this.message,
    required this.onTap,
    this.onDismiss,
  });

  final RemoteMessage message;
  final VoidCallback onTap;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final TopicStyle? topic = _topicOf(message);
    final Color hue = topic?.color ?? p.inverse;
    final Color wash = Color.alphaBlend(
      hue.withValues(alpha: p.isDark ? 0.22 : 0.13),
      p.surfaceRaised,
    );
    final bool acts = message.action != null;
    return PressScale(
      live: acts,
      child: Semantics(
        button: acts,
        container: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: acts ? onTap : null,
          child: Container(
          key: ValueKey('message-${message.id}'),
          padding: EdgeInsets.fromLTRB(14, 12, onDismiss == null ? 16 : 2, 12),
          decoration: BoxDecoration(
            color: wash,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: hue, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: topic == null
                    ? Icon(Icons.auto_awesome_rounded, size: 19, color: p.onInverse)
                    : SubjectIcon(
                        subject: topic.name,
                        size: 20,
                        ink: inkOn(hue),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (message.kicker != null) ...[
                      Text(
                        message.kicker!.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.label(size: 12, color: p.inkMuted),
                      ),
                      const SizedBox(height: 2),
                    ],
                    Text(
                      message.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(
                        size: 15,
                        weight: FontWeight.w600,
                        height: 1.25,
                        color: p.ink,
                      ),
                    ),
                    if (message.body != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        message.body!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          size: 13,
                          height: 1.3,
                          color: p.inkMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (acts && onDismiss == null) ...[
                const SizedBox(width: 8),
                Icon(Icons.chevron_right_rounded, size: 22, color: p.inkMuted),
              ],
              if (onDismiss != null) _Dismiss(onTap: onDismiss!, ink: p.ink),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

/// The subject's colour whole, as a cover.
class MessageCard extends StatelessWidget {
  const MessageCard({
    super.key,
    required this.message,
    required this.onTap,
    this.onDismiss,
  });

  final RemoteMessage message;
  final VoidCallback onTap;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final TopicStyle? topic = _topicOf(message);
    final Color ground = topic?.color ?? p.inverse;
    final Color ink = topic == null ? p.onInverse : inkOn(ground);
    final bool acts = message.action != null;
    return PressScale(
      live: acts,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: acts ? onTap : null,
        child: Container(
        key: ValueKey('message-${message.id}'),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: ground,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: ground.withValues(alpha: p.isDark ? 0.0 : 0.28),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            // The subject's mark, large and faint in the corner, as a
            // cover carries it.
            if (topic != null)
              Positioned(
                right: -18,
                bottom: -22,
                child: SubjectIcon(
                  subject: topic.name,
                  size: 130,
                  ink: ink.withValues(alpha: 0.13),
                  stroke: 1.4,
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsets.only(right: onDismiss == null ? 0 : 30),
                    child: Text(
                      (message.kicker ??
                              (topic == null
                                  ? 'Astute'
                                  : context.l10n.subjectOf(topic.name)))
                          .toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.label(
                        size: 12,
                        color: ink.withValues(alpha: 0.78),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    message.title,
                    style: AppText.display(
                      size: 24,
                      height: 1.12,
                      color: ink,
                    ),
                  ),
                  if (message.body != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      message.body!,
                      style: AppText.body(
                        size: 14.5,
                        height: 1.38,
                        color: ink.withValues(alpha: 0.86),
                      ),
                    ),
                  ],
                  if (acts) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: ink,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        message.button ?? context.l10n.messageOpen,
                        style: AppText.body(
                          size: 14,
                          weight: FontWeight.w600,
                          color: ground,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (onDismiss != null)
              Positioned(
                top: 4,
                right: 4,
                child: _Dismiss(onTap: onDismiss!, ink: ink),
              ),
          ],
        ),
      ),
      ),
    );
  }
}

/// The app's own sheet, with the message in it: the button pops true.
class MessageSheet extends StatelessWidget {
  const MessageSheet({super.key, required this.message});

  final RemoteMessage message;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final TopicStyle? topic = _topicOf(message);
    return AstuteSheet(
      glow: topic == null
          ? kSheetGlow
          : [topic.color, topic.color.withValues(alpha: 0.6), topic.color],
      child: Padding(
        padding: const EdgeInsets.fromLTRB(26, 18, 26, 10),
        child: Column(
          key: ValueKey('message-${message.id}'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (topic != null) ...[
              Center(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: topic.color,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: SubjectIcon(
                    subject: topic.name,
                    size: 28,
                    ink: inkOn(topic.color),
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
            if (message.kicker != null) ...[
              Text(
                message.kicker!.toUpperCase(),
                textAlign: TextAlign.center,
                style: AppText.label(size: 12, color: p.inkMuted),
              ),
              const SizedBox(height: 8),
            ],
            Text(
              message.title,
              textAlign: TextAlign.center,
              style: AppText.display(size: 26, height: 1.12, color: p.ink),
            ),
            if (message.body != null) ...[
              const SizedBox(height: 10),
              Text(
                message.body!,
                textAlign: TextAlign.center,
                style: AppText.body(size: 15, height: 1.4, color: p.inkMuted),
              ),
            ],
            const SizedBox(height: 22),
            if (message.action != null)
              PrimaryButton(
                key: const ValueKey('message-go'),
                label: message.button ?? context.l10n.messageOpen,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            QuietButton(
              label: message.action != null
                  ? context.l10n.messageNotNow
                  : context.l10n.closeLabel,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}
