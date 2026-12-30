/// Where a message from the server stands (lib/remote/remote_messages.dart):
/// [RemoteMessageSlot], put once in each place a message can be — Today's
/// finished day, Explore's top, Profile under the record, the library's
/// top — draws the one due there, or nothing at all.
///
/// Three ways to draw it, all filled, none outlined, nothing under 12
/// points:
///
/// * `banner` — a slim row on a wash of the subject's colour: its mark in a
///   disc, the title, a line, and the way on; with no subject, a line of the
///   app's own, no box: its words beside a rule in the spectrum's colours;
/// * `card` — the subject's colour whole, as a cover: a kicker, the title in
///   Fraunces, a line, a button in the ink of the colour;
/// * `sheet` — the app's own sheet (lib/widgets/astute_sheet.dart), risen
///   once on a day it is due, over the place it is for;
/// * `window` — the window with a picture (lib/widgets/astute_window.dart),
///   risen the same way, or as the app opens;
/// * `page` — a page of ours over the whole screen
///   (lib/screens/remote_page_screen.dart), the same.
///
/// What its button opens is the app's one list of doors
/// (lib/widgets/remote_action.dart); a message that names a card, a book, a
/// course, a subject, a path or a page this phone has not got is never shown.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../analytics.dart';
import '../data/topics.dart';
import '../l10n/dates.dart';
import '../l10n/l10n.dart';
import '../remote/remote.dart';
import '../remote/remote_messages.dart';
import '../remote/remote_pages.dart';
import '../screens/remote_page_screen.dart' show openRemotePage;
import '../state/app_state.dart';
import '../sync/subscription.dart';
import '../theme.dart';
import 'astute_sheet.dart';
import 'astute_window.dart';
import 'press_scale.dart';
import 'remote_action.dart';
import 'subject_icon.dart';
import 'ui.dart';

/// The message due in [place] for [app]'s reader, or null; with [rises], one
/// that rises over the app, once a day.
RemoteMessage? messageDue(
  AppState app,
  String place,
  String language, {
  bool rises = false,
}) => RemoteMessages.due(
  place,
  app.remoteContext(language),
  subjects: app.pickedTopics,
  subjectKnown: kTopics.containsKey,
  known: (a) => canRun(app, a),
  pageKnown: (page) => RemotePages.ready(page) != null,
  value: (name) => messageValue(app, name, language),
  rises: rises,
);

/// What a message's words mean by [name] ([kMessageValues]), for [app]'s
/// reader; null where there is no such thing to say.
String? messageValue(AppState app, String name, String language) {
  String? more(int n) => n > 0 ? '$n' : null;
  switch (name) {
    case 'until':
      final DateTime? until = app.freeUntil;
      if (until == null) return null;
      try {
        return formatDay(DateFormat.MMMMd(language), until);
      } catch (_) {
        return formatDay(DateFormat.MMMMd('en'), until);
      }
    case 'left':
      return app.freeLeft?.toString();
    case 'streak':
      return more(app.liveStreak);
    case 'read':
      return more(app.seenIds.length);
    case 'days':
      return more(app.completedDates.length);
    case 'month':
      return Subscription.instance.monthly?.storeProduct.priceString;
    case 'year':
      return Subscription.instance.yearly?.storeProduct.priceString;
    default:
      return null;
  }
}

/// Raises [m], one that rises, over [context]'s screen, and does what its
/// button says. Put away for good once it is acted on, or closed; one with
/// `times` comes back that many days until it is.
Future<void> raiseMessage(
  BuildContext context,
  AppState app,
  RemoteMessage m,
) async {
  // With its picture already here, or with the app's own.
  final bool here =
      m.style == 'window' &&
      m.picture != null &&
      await PictureScene.ready(context, m.picture!);
  if (!context.mounted) return;
  RemoteMessages.shown(m, app.remoteHere.now);
  if (_said.add('shown:${m.id}')) {
    Analytics.capture('message shown', {
      'message': m.id,
      'place': m.place,
      'style': m.style,
    });
  }
  final bool go;
  switch (m.style) {
    case 'page':
      await openRemotePage(context, app, m.page!, from: 'message ${m.id}');
      go = false;
    case 'window':
      final TopicStyle? topic = _topicOf(m);
      go =
          await showAstuteWindow(
            context,
            AstuteWindow(
              key: ValueKey('message-${m.id}'),
              title: m.title,
              kicker: m.kicker,
              body: m.body,
              points: [
                for (final p in m.points) WindowPoint(p.title, p.line),
              ],
              // With nowhere to go, the one button closes it.
              button: m.action == null
                  ? m.later ?? context.l10n.closeLabel
                  : m.button ?? context.l10n.messageOpen,
              later: m.action == null
                  ? null
                  : m.later ?? context.l10n.messageNotNow,
              scene: here
                  ? PictureScene(url: m.picture!)
                  : topic != null
                  ? SubjectScene(topic: topic)
                  : const FanScene(),
              goKey: const ValueKey('message-go'),
              laterKey: const ValueKey('message-later'),
            ),
          ) ??
          false;
    default:
      go =
          await showAstuteSheet<bool>(
            context,
            builder: dressed('sheet message', (_) => MessageSheet(message: m)),
          ) ??
          false;
  }
  if (go) {
    if (m.style == 'window') MessageLog.dismiss(m.id);
    if (context.mounted) await runMessageAction(context, app, m);
    return;
  }
  if (m.dismissible && m.times == null) MessageLog.dismiss(m.id);
  Analytics.capture('message dismissed', {
    'message': m.id,
    'place': m.place,
    'style': m.style,
  });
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
  await runAction(
    context,
    app,
    a,
    from: 'message ${message.id}',
    title: message.title,
  );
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
      if (m.rises) {
        _riseOnce(m);
        return const SizedBox.shrink();
      }
      _seen(m);
      return Pad(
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

  /// One that rises does it once on a day it is due, and once in a sitting.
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
      await raiseMessage(context, widget.app, m);
    });
  }
}

/// The subject [m] wears, if the build has it.
TopicStyle? _topicOf(RemoteMessage m) =>
    m.subject == null ? null : kTopics[m.subject];

/// The small round way to put a message away: a cross in a soft disc, a
/// 44-point target around it.
class _Dismiss extends StatelessWidget {
  const _Dismiss({required this.onTap, required this.ink, this.bare = false});

  final VoidCallback onTap;
  final Color ink;

  /// The cross on its own, on a message with no ground of its own.
  final bool bare;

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
          child: bare
              ? Icon(Icons.close_rounded, size: 18, color: ink)
              : Container(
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
    final bool acts = message.action != null;
    final Widget said = Column(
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
          const Gap(2),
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
          const Gap(3),
          Text(
            message.body!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppText.body(size: 13, height: 1.3, color: p.inkMuted),
          ),
        ],
      ],
    );
    final List<Widget> after = [
      if (acts && onDismiss == null) ...[
        const Gap.across(8),
        Icon(Icons.chevron_right_rounded, size: 22, color: p.inkMuted),
      ],
      if (onDismiss != null)
        _Dismiss(
          onTap: onDismiss!,
          ink: topic == null ? p.inkMuted : p.ink,
          bare: topic == null,
        ),
    ];
    return PressScale(
      live: acts,
      child: Semantics(
        button: acts,
        container: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: acts ? onTap : null,
          child: topic == null
              // The rule is as tall as what it stands beside.
              ? IntrinsicHeight(
                  key: ValueKey('message-${message.id}'),
                  child: Row(
                    children: [
                      Container(
                        width: 3,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: kSpectrum,
                          ),
                          borderRadius: rounded(2),
                        ),
                      ),
                      const Gap.across(14),
                      Expanded(
                        child: Pad(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: said,
                        ),
                      ),
                      ...after,
                    ],
                  ),
                )
              : Container(
                  key: ValueKey('message-${message.id}'),
                  padding: margins(
                    context,
                    EdgeInsets.fromLTRB(14, 12, onDismiss == null ? 16 : 2, 12),
                  ),
                  decoration: BoxDecoration(
                    color: Color.alphaBlend(
                      hue.withValues(alpha: p.isDark ? 0.22 : 0.13),
                      p.surfaceRaised,
                    ),
                    borderRadius: rounded(20),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: hue,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: SubjectIcon(
                          subject: topic.name,
                          size: 20,
                          ink: inkOn(hue),
                        ),
                      ),
                      const Gap.across(12),
                      Expanded(child: said),
                      ...after,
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
          borderRadius: rounded(26),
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
            Pad(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Pad(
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
                  const Gap(10),
                  Text(
                    message.title,
                    style: AppText.display(
                      size: 24,
                      height: 1.12,
                      color: ink,
                    ),
                  ),
                  if (message.body != null) ...[
                    const Gap(8),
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
                    const Gap(16),
                    Container(
                      padding: margins(context, const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 11,
                      )),
                      decoration: BoxDecoration(
                        color: ink,
                        borderRadius: rounded(999),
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
      child: Pad(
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
              const Gap(14),
            ],
            if (message.kicker != null) ...[
              Text(
                message.kicker!.toUpperCase(),
                textAlign: TextAlign.center,
                style: AppText.label(size: 12, color: p.inkMuted),
              ),
              const Gap(8),
            ],
            Text(
              message.title,
              textAlign: TextAlign.center,
              style: AppText.display(size: 26, height: 1.12, color: p.ink),
            ),
            if (message.body != null) ...[
              const Gap(10),
              Text(
                message.body!,
                textAlign: TextAlign.center,
                style: AppText.body(size: 15, height: 1.4, color: p.inkMuted),
              ),
            ],
            const Gap(22),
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
