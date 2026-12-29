import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../analytics.dart';
import '../data/pill_bank.dart';
import '../data/pills_repository.dart' show dateKey;
import '../data/topics.dart';
import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/home_widget.dart';
import '../remote/knobs.dart';
import 'give_column.dart';
import 'home_widget_face.dart';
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
  final Pill? card = _preview(app);
  final String? choice = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x8C141416),
    builder: (_) => WidgetAsk(
      card: card,
      hard: card != null && app.hardOnWidget(card),
      canPin: canPin,
      apple: apple,
      streak: math.max(1, app.liveStreak),
      read: _lastDays(app),
    ),
  );
  bool pinned = false;
  if (choice == 'pin') pinned = await pinHomeWidget();
  Analytics.capture('widget answered', {
    'choice': choice ?? 'dismissed',
    if (choice == 'pin') 'pin_asked': pinned,
  });
  return true;
}

/// The card the preview shows: tomorrow's first, as the widget will hold it
/// in the morning, which is never the one about where the reader lives
/// ([AppState.homeWidgetData]); failing that, a card with a drawing from the
/// bank.
Pill? _preview(AppState app) {
  final Pill? lead = app.tomorrowsDeck
      .where((p) => !p.isAboutAPlace)
      .firstOrNull;
  if (lead != null) return lead;
  return PillBank.live.where((p) => p.hasPage).firstOrNull ??
      PillBank.live.firstOrNull;
}

/// The six days up to today, oldest first, read through or not.
List<bool> _lastDays(AppState app) {
  final DateTime now = DateTime.now();
  final Set<String> read = app.completedDates.toSet();
  return [
    for (int i = 5; i >= 0; i--)
      read.contains(dateKey(DateTime(now.year, now.month, now.day - i))),
  ];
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
    this.hard = false,
    this.streak = 2,
    this.read,
  });

  /// How tall the phone is drawn at most, in points (`widgetAsk.phone`); on
  /// a screen without the room it gives way, so the sheet stands whole.
  static const RemoteNumber kPhone = RemoteNumber(
    'widgetAsk.phone',
    fallback: 328,
    min: 160,
    max: 420,
  );

  /// The reader's days in a row, as the streak's widget will say them.
  final int streak;

  /// The six days up to today, oldest first, read through or not, as the
  /// streak's widget will have them; without them, the streak's own.
  final List<bool>? read;

  /// The card the widget is drawn holding, or null for none to hand.
  final Pill? card;

  /// Whether the widget draws it as a hard one, dark and ringed.
  final bool hard;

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
    // Under the clock, never behind it.
    final Size screen = MediaQuery.sizeOf(context);
    final double foot = MediaQuery.viewPaddingOf(context).bottom + 10;
    final double top = MediaQueryData.fromView(View.of(context)).padding.top;
    final double room = screen.height - top - 10 - 14 - foot;
    return Container(
      key: const ValueKey('widget-ask'),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.fromLTRB(22, 14, 22, foot),
      child: GiveColumn(
        height: room,
        least: math.min(116, kPhone.value.toDouble()),
        most: kPhone.value.toDouble(),
        above: Column(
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
            const SizedBox(height: 18),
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
          ],
        ),
        picture: _WidgetPreview(
          card: card,
          hard: hard,
          streak: streak,
          read: read ?? [for (int i = 6; i > 0; i--) i <= streak],
        ),
        below: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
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
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: fill,
          // Thinking's near-white would vanish on paper without an edge.
          border: fill.computeLuminance() > 0.8
              ? Border.all(color: ink.withValues(alpha: 0.16))
              : null,
        ),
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

/// The top of a phone, standing in a light of the card's own colour:
/// tomorrow's card across its Home Screen and the streak under it, the very
/// widgets that arrive (home_widget_face.dart), made as small as the phone
/// they stand on is drawn, its foot fading into the sheet.
class _WidgetPreview extends StatelessWidget {
  const _WidgetPreview({
    required this.card,
    required this.hard,
    required this.streak,
    required this.read,
  });

  final Pill? card;
  final bool hard;
  final int streak;
  final List<bool> read;

  static const double _phone = 296;
  static const double _shown = 328;
  static const Color _night = Color(0xFF0B0A12);

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final Color glow = _colours(card).$1;
    return ExcludeSemantics(
      child: LayoutBuilder(
        key: const ValueKey('widget-ask-preview'),
        builder: (context, box) {
          // The phone is drawn whole and then made as small as the room it
          // is given asks; under two thirds it is cut lower instead.
          final double shown = box.maxHeight;
          final double k = (shown / _shown).clamp(0.66, 1.2);
          return Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: -22,
                right: -22,
                top: -56,
                bottom: -56,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      radius: 0.54,
                      colors: [
                        glow.withValues(alpha: p.isDark ? 0.34 : 0.42),
                        glow.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
              ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (r) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.95, 1],
                  colors: [Colors.white, Color(0x00FFFFFF)],
                ).createShader(r),
                child: ClipRect(
                  child: SizedBox(
                    width: _phone * k,
                    height: shown,
                    child: OverflowBox(
                      alignment: Alignment.topCenter,
                      minWidth: _phone,
                      maxWidth: _phone,
                      maxHeight: 600,
                      child: Transform.scale(
                        scale: k,
                        alignment: Alignment.topCenter,
                        child: _phoneOf(context, glow),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _phoneOf(BuildContext context, Color glow) => Container(
    width: _phone,
    height: 600,
    padding: const EdgeInsets.all(2.5),
    // The metal's edge, then the glass, then the screen.
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(50),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: [0, 0.25, 0.6, 1],
        colors: [
          Color(0xFFB9B7B2),
          Color(0xFF5B5A5E),
          Color(0xFF8E8C89),
          Color(0xFF4A494D),
        ],
      ),
    ),
    child: Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(47.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(41.5),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: _night),
            // The wallpaper: the card's light and the app's own violet and
            // teal, low on the night.
            for (final (Alignment at, Color c) in [
              (const Alignment(-1, -0.9), glow.withValues(alpha: 0.42)),
              (const Alignment(1.1, -0.45), const Color(0x808B6CFF)),
              (const Alignment(-0.6, 0.15), const Color(0x4D2DE0D2)),
            ])
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: at,
                    radius: 0.95,
                    colors: [c, c.withValues(alpha: 0)],
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 11, 14, 0),
              child: Column(
                children: [
                  _status(),
                  const SizedBox(height: 16),
                  _homeScreen(context),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _status() {
    const Color ink = Colors.white;
    return SizedBox(
      height: 24,
      child: Row(
        children: [
          Expanded(
            child: Text(
              '9:41',
              textAlign: TextAlign.center,
              textScaler: TextScaler.noScaling,
              style: AppText.body(
                size: 13,
                weight: FontWeight.w700,
                color: ink,
              ),
            ),
          ),
          Container(
            width: 78,
            height: 23,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.signal_cellular_alt_rounded, size: 13, color: ink),
                SizedBox(width: 3),
                Icon(Icons.wifi_rounded, size: 13, color: ink),
                SizedBox(width: 3),
                RotatedBox(
                  quarterTurns: 1,
                  child: Icon(Icons.battery_full_rounded, size: 15, color: ink),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The widgets where the phone puts them, at the size it gives them, and
  /// then as small as this phone is drawn.
  Widget _homeScreen(BuildContext context) {
    final l = context.l10n;
    final Size screen = MediaQuery.sizeOf(context);
    final Size wide = HomeWidgetSize.medium(screen);
    final Size square = HomeWidgetSize.small(screen);
    final double between = wide.width - 2 * square.width;
    // The week as it stands tomorrow morning, tomorrow the open one.
    final List<String> initials = MaterialLocalizations.of(context)
        .narrowWeekdays;
    final int tomorrow = DateTime.now().weekday + 1;
    final Pill? c = card;
    return FittedBox(
      child: SizedBox(
        width: wide.width,
        height: wide.height + between + square.height,
        child: Column(
          children: [
            if (c == null)
              SizedBox.fromSize(size: wide)
            else
              HomeCardFace(
                card: c,
                subject: l.subjectOf(c.topic),
                size: wide,
                foot: l.widgetFootStreak(streak),
                dots: const [false, false, false, false, false],
                hard: hard,
              ),
            SizedBox(height: between),
            Row(
              children: [
                HomeStreakFace(
                  streak: streak,
                  title: l.widgetStreakTitle,
                  week: [
                    for (int i = 0; i < 7; i++)
                      (i < 6 && read[i], initials[(tomorrow + 1 + i) % 7]),
                  ],
                  size: square,
                ),
                SizedBox(width: between),
                SizedBox.fromSize(size: square, child: _apps()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// The reader's own apps, as four tiles of glass.
  Widget _apps() => Column(
    children: [
      for (int r = 0; r < 2; r++) ...[
        if (r > 0) const SizedBox(height: 20),
        Expanded(
          child: Row(
            children: [
              for (int c = 0; c < 2; c++) ...[
                if (c > 0) const SizedBox(width: 20),
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0x47FFFFFF), Color(0x1AFFFFFF)],
                      ),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ],
  );
}
