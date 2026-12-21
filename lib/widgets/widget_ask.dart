import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../analytics.dart';
import '../data/pill_bank.dart';
import '../data/topics.dart';
import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/home_widget.dart';
import 'less_more.dart' show SubjectTile;
import 'scaled_text.dart';
import 'subject_icon.dart';
import 'sheet_actions.dart';

/// Shows how to put Astute on the home screen, once, at the app's own
/// moment: a day just finished, the second or later
/// (AppState.shouldAskForWidget, chosen in lib/main.dart).
///
/// The widgets were built — the day's card, the five, the shelf, the streak,
/// on the home screen and on an iPhone's Lock Screen — and never offered:
/// a reader found them only by going to look. A widget is the day's first
/// card seen without opening anything, every morning, which is the whole
/// of what a daily app needs to be remembered.
///
/// Only to a reader with no widget placed, and only on a phone that says
/// what it has placed: where nothing answers, a test or a desktop, nothing
/// is shown. On Android, where the launcher puts a widget down when asked,
/// the sheet's button asks it; on an iPhone, which never lets an app do
/// that, the sheet says the three steps. True when the sheet was put.
Future<bool> offerWidget(BuildContext context, AppState app) async {
  if (kIsWeb) return false;
  final List<String>? placed = await placedHomeWidgets();
  if (placed == null || !context.mounted) return false;
  if (placed.isNotEmpty) {
    // One is already there: nothing to show, and nothing to show later.
    await app.notedWidgetAsked();
    return false;
  }
  final bool canPin = await canPinHomeWidget();
  if (!context.mounted) return false;
  await app.notedWidgetAsked();
  final bool apple = defaultTargetPlatform == TargetPlatform.iOS;
  Analytics.capture('widget asked', {'can_pin': canPin, 'apple': apple});
  if (!context.mounted) return false;
  final String? choice = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x8C141416),
    builder: (_) =>
        WidgetAsk(card: _preview(app), canPin: canPin, apple: apple),
  );
  bool pinned = false;
  if (choice == 'pin') pinned = await pinHomeWidget();
  Analytics.capture('widget answered', {
    'choice': choice ?? 'dismissed',
    if (choice == 'pin') 'pin_asked': pinned,
  });
  return true;
}

/// The card the preview shows: tomorrow's first, which is what the widget
/// will hold when the reader next looks; failing that, a card with a
/// drawing from the bank.
Pill? _preview(AppState app) {
  final Pill? lead = app.tomorrowsDeck.firstOrNull;
  if (lead != null) return lead;
  return PillBank.live.where((p) => p.hasPage).firstOrNull ??
      PillBank.live.firstOrNull;
}

/// The sheet: the widget as it will look, what it gives, how to put it
/// there, and the answers. Public so a test can lay it out in every
/// language, on both phones.
class WidgetAsk extends StatelessWidget {
  const WidgetAsk({
    super.key,
    required this.card,
    required this.canPin,
    required this.apple,
  });

  /// The card the widget is drawn holding, or null for none to hand.
  final Pill? card;

  /// Whether the phone's launcher puts the widget down when asked.
  final bool canPin;

  /// An iPhone: its own steps, and the Lock Screen beside them.
  final bool apple;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final List<String> steps = apple
        ? [
            l.widgetAskStepHold,
            l.widgetAskStepAppleAdd,
            l.widgetAskStepApplePick,
          ]
        : [
            l.widgetAskStepHold,
            l.widgetAskStepAndroidAdd,
            l.widgetAskStepAndroidPick,
          ];
    return Container(
      key: const ValueKey('widget-ask'),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      padding: EdgeInsets.fromLTRB(
        22,
        14,
        22,
        MediaQuery.paddingOf(context).bottom + 18,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: p.lineStrong,
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l.widgetAskTitle,
              style: AppText.display(
                size: 26,
                weight: FontWeight.w600,
                height: 1.12,
                spacing: -0.7,
                color: p.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l.widgetAskLine,
              style: AppText.body(size: 15, height: 1.4, color: p.inkMuted),
            ),
            const SizedBox(height: 18),
            _WidgetPreview(card: card),
            const SizedBox(height: 20),
            if (!canPin) ...[
              for (int i = 0; i < steps.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                _Step(
                  number: i + 1,
                  text: steps[i],
                  fill: _colours(card).$1,
                  ink: _colours(card).$2,
                ),
              ],
              if (apple) ...[
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 28,
                      child: Icon(
                        Icons.lock_outline_rounded,
                        size: 18,
                        color: p.inkMuted,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l.widgetAskLockScreen,
                        key: const ValueKey('widget-ask-lock'),
                        style: AppText.body(
                          size: 13.5,
                          height: 1.4,
                          color: p.inkMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 18),
            ],
            SheetActions(
              primaryKey: const ValueKey('widget-yes'),
              primary: canPin ? l.widgetAskPin : l.widgetAskGotIt,
              onPrimary: () =>
                  Navigator.of(context).pop(canPin ? 'pin' : 'got it'),
              secondaryKey: const ValueKey('widget-not-now'),
              secondary: l.widgetAskNotNow,
              onSecondary: () => Navigator.of(context).pop('not now'),
            ),
          ],
        ),
      ),
    );
  }
}

/// The colour the sheet is drawn in, the card's own, and what is written on
/// it.
(Color, Color) _colours(Pill? card) {
  final TopicStyle science = kTopics['science']!;
  return (card?.color ?? science.color, card?.ink ?? science.ink);
}

/// One step, its number on a disc of the card's colour.
class _Step extends StatelessWidget {
  const _Step({
    required this.number,
    required this.text,
    required this.fill,
    required this.ink,
  });

  final int number;
  final String text;
  final Color fill;
  final Color ink;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, color: fill),
        child: Text(
          '$number',
          style: AppText.body(size: 14, weight: FontWeight.w800, color: ink),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            text,
            style: AppText.body(
              size: 15,
              weight: FontWeight.w600,
              height: 1.35,
              color: context.p.ink,
            ),
          ),
        ),
      ),
    ],
  );
}

/// The widget on a Home Screen: a wallpaper lit in the card's own colour,
/// the widget across it as an iPhone's medium one stands, its name under
/// it, and a row of the subjects' marks where the apps are.
class _WidgetPreview extends StatelessWidget {
  const _WidgetPreview({required this.card});

  final Pill? card;

  @override
  Widget build(BuildContext context) {
    final Pill? c = card;
    final (Color ground, Color ink) = _colours(c);
    final String subject = c?.topic ?? kTopics['science']!.name;
    final double turn = HSLColor.fromColor(ground).hue;
    Color wall(double by, double light) =>
        HSLColor.fromAHSL(1, (turn + by) % 360, 0.62, light).toColor();
    final List<String> marks = [
      for (final String k in ['music', 'nature', 'history', 'space', 'art'])
        if (kTopics[k] case final TopicStyle t when t.color != ground) k,
    ].take(4).toList();
    return ExcludeSemantics(
      child: Container(
        key: const ValueKey('widget-ask-preview'),
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [wall(200, 0.34), wall(250, 0.42), wall(310, 0.5)],
          ),
        ),
        child: Column(
          children: [
            Container(
              height: 132,
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: BoxDecoration(
                color: ground,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x38000000),
                    blurRadius: 22,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SubjectIcon(subject: subject, size: 16, ink: ink),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          context.l10n.subjectOf(subject),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(
                            size: 12.5,
                            weight: FontWeight.w700,
                            color: ink.withValues(alpha: 0.75),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // As large as the box takes and never cut, as the
                  // widget itself sets it.
                  Expanded(
                    child: ScaledText(
                      text: c?.question ?? '',
                      min: 12,
                      max: 21,
                      alignment: Alignment.topLeft,
                      styleFor: (size) => AppText.display(
                        size: size,
                        weight: FontWeight.w600,
                        height: 1.15,
                        spacing: -0.3,
                        color: ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Astute',
              style: AppText.body(
                size: 12,
                weight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final String k in marks) SubjectTile(subject: k, size: 50),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
