import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../analytics.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../l10n/l10n.dart';
import '../utils/share_image.dart';
import '../utils/share_link.dart';
import '../utils/share_origin.dart';
import 'share_targets.dart';

/// Opens the share sheet for the reader's own track record.
///
/// Sharing a fact competes with every other daily-learning app on the terms
/// they are already better funded at. A number about yourself is the one
/// thing this app makes that nobody else holds, so it is the one worth
/// putting in someone else's chat.
Future<void> showRecordShareSheet(BuildContext context, AppState app) {
  Analytics.capture('share sheet opened', {
    'kind': 'record',
    'streak_days': app.streak,
  });
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x8C141416),
    builder: (_) => _RecordShareSheet(app: app),
  );
}

/// The reader's record, reduced to the few numbers that fit on a card.
class RecordSummary {
  /// What they claimed on average, and how often they were actually right,
  /// both as percentages.
  final double said;
  final double wasRight;
  final int calls;
  final int streak;
  final String? weakest;

  const RecordSummary({
    required this.said,
    required this.wasRight,
    required this.calls,
    required this.streak,
    required this.weakest,
  });

  factory RecordSummary.of(AppState app) {
    final judgements = app.calibrated;
    var claimed = 0.0;
    var right = 0;
    for (final j in judgements) {
      claimed += j.confidence!;
      if (j.correct) right++;
    }
    final n = judgements.length;
    final weak = app.masteryByWeakness.where((m) => m.isWeak).toList();
    return RecordSummary(
      said: n == 0 ? 0 : claimed / n,
      wasRight: n == 0 ? 0 : right * 100 / n,
      calls: n,
      streak: app.liveStreak,
      weakest: weak.isEmpty ? null : weak.first.principle.label,
    );
  }

  /// Between the two numbers as they are shown on the card, in points.
  /// Positive means overconfident, the usual direction.
  int get gap => said.round() - wasRight.round();

  /// Inside this band, the difference is noise rather than a habit.
  static const _band = 5;

  bool get isCalibrated => gap.abs() <= _band;

  /// The one line that carries the card, in the language of [l].
  String verdict(AppLocalizations l) {
    final int points = gap.abs();
    if (isCalibrated) return l.recordEven(points);
    return gap > 0 ? l.recordOver(points) : l.recordUnder(points);
  }
}

class _RecordShareSheet extends StatefulWidget {
  final AppState app;
  const _RecordShareSheet({required this.app});

  @override
  State<_RecordShareSheet> createState() => _RecordShareSheetState();
}

class _RecordShareSheetState extends State<_RecordShareSheet> {
  final GlobalKey _cardKey = GlobalKey();
  bool _busy = false;

  RecordSummary get _summary => RecordSummary.of(widget.app);

  String get _shareText {
    final AppLocalizations l = context.l10n;
    final RecordSummary s = _summary;
    final String words = l.recordShareWords(
      l.recordCalls(s.calls),
      s.said.round(),
      s.wasRight.round(),
      s.verdict(l),
    );
    return '$words\n— Astute · ${ShareRef.record.link}';
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  Future<Uint8List?> _capture() async {
    final boundary =
        _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final image = await boundary.toImage(pixelRatio: 3);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data?.buffer.asUint8List();
  }

  Future<void> _shareImage() async {
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      final bytes = await _capture();
      if (bytes == null) {
        _toast(l.couldNotRenderCard);
        return;
      }
      // The system share sheet, with the image in it, on a phone; a
      // download in a browser. It used to save to a file only in a
      // browser, and on a phone copied the words and said the image was
      // "web-only": the record, the most shareable thing the app makes,
      // never left the phone as a picture.
      final shared = await shareCardImage(
        bytes,
        'astute-record.png',
        _shareText,
        origin: mounted ? shareOrigin(context) : null,
      );
      Analytics.capture('record shared', {
        'streak_days': widget.app.streak,
        'as': shared ? 'image' : 'copied',
      });
      if (!shared) {
        await Clipboard.setData(ClipboardData(text: _shareText));
        _toast(l.textCopiedInstead);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ShareSheetFrame(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            ShareSheetTitle(context.l10n.recordShareTitle),
            const SizedBox(height: 20),
            Center(
              child: SizedBox(
                width: 260,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x40000000),
                        blurRadius: 30,
                        offset: Offset(0, 12),
                      ),
                    ],
                  ),
                  child: FittedBox(
                    child: SizedBox(
                      width: 358,
                      child: RepaintBoundary(
                        key: _cardKey,
                        // An image, not a screen: one size whatever the
                        // reader's text size, so a large setting cannot push
                        // it off its card.
                        child: MediaQuery(
                          data: MediaQuery.of(context)
                              .copyWith(textScaler: TextScaler.noScaling),
                          child: RecordCard(summary: _summary),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.recordSharePrivate,
              textAlign: TextAlign.center,
              style: AppText.body(size: 12.5, color: context.p.inkMuted),
            ),
            const SizedBox(height: 22),
            ShareTargets(
              message: _shareText,
              link: ShareRef.record.link,
              onMore: _shareImage,
              onImage: _shareImage,
              busy: _busy,
              copyKey: const ValueKey('record-copy-link'),
              onSent: (target) {
                if (target == 'more' || target == 'instagram') return;
                Analytics.capture('record shared', {
                  'streak_days': widget.app.streak,
                  'as': target == 'copy' ? 'link copied' : target,
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// The card that gets exported. Fixed colours: it leaves the app as an
/// image, so it should not arrive in someone's chat wearing that reader's
/// theme.
class RecordCard extends StatelessWidget {
  final RecordSummary summary;
  const RecordCard({super.key, required this.summary});

  // Black, with the reader's own spectrum on it. This leaves as an image
  // into a feed of other images, where being recognisable is the whole job,
  // and what makes Astute recognisable is no longer one accent colour: it is
  // the wheel of subjects, which nobody else's card carries.
  static const _ground = Color(0xFF08080A);
  static const _ink = Color(0xFFF2F1EC);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    return AspectRatio(
      aspectRatio: 4 / 5,
      child: Container(
        padding: const EdgeInsets.fromLTRB(28, 24, 28, 22),
        decoration: BoxDecoration(
          color: _ground,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color(0x29000000),
              blurRadius: 36,
              offset: Offset(0, 16),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.recordCardHead,
              style: AppText.label(
                size: 10.5,
                spacing: 1.6,
                color: _ink.withValues(alpha: 0.55),
              ),
            ),
            const Spacer(flex: 2),
            _Claim(
              words: l.recordSaid,
              value: l.crowdPct(summary.said.round()),
            ),
            const SizedBox(height: 16),
            _Claim(
              words: l.recordRight,
              value: l.crowdPct(summary.wasRight.round()),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: _ink,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                summary.verdict(l),
                style: AppText.body(
                  size: 13,
                  weight: FontWeight.w600,
                  color: _ground,
                ),
              ),
            ),
            const Spacer(flex: 3),
            Container(height: 1, color: _ink.withValues(alpha: 0.18)),
            const SizedBox(height: 13),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    _footline(l),
                    style: AppText.body(
                      size: 12.5,
                      height: 1.45,
                      color: _ink.withValues(alpha: 0.62),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // The name, and the address a picture needs to be found by.
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Astute',
                      style: AppText.display(
                        size: 14,
                        weight: FontWeight.w600,
                        color: _ink.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      kSiteHost,
                      style: AppText.body(
                        size: 10.5,
                        weight: FontWeight.w600,
                        spacing: 0.2,
                        color: _ink.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _footline(AppLocalizations l) {
    final String head = [
      l.recordCalls(summary.calls),
      if (summary.streak > 0) l.widgetFootStreak(summary.streak),
    ].join(' · ');
    final String? weak = summary.weakest;
    return weak == null ? head : '$head\n${l.recordMissing(weak)}';
  }
}

/// One sentence with its number set large: the words before it stand above,
/// the words after it beside. Many languages have none after.
class _Claim extends StatelessWidget {
  /// The sentence, given what to write where its number goes.
  final String Function(String pct) words;
  final String value;

  const _Claim({required this.words, required this.value});

  @override
  Widget build(BuildContext context) {
    const String here = '\u0000';
    final List<String> around = words(here).split(here);
    final String lead = around.first.trim();
    final String tail = around.skip(1).join().trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (lead.isNotEmpty) ...[
          Text(
            lead,
            style: AppText.body(
              size: 14,
              color: RecordCard._ink.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 2),
        ],
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: AppText.display(
                  size: 44,
                  weight: FontWeight.w700,
                  height: 1,
                  spacing: -2,
                  color: RecordCard._ink,
                ),
              ),
              if (tail.isNotEmpty) ...[
                const SizedBox(width: 8),
                Text(
                  tail,
                  style: AppText.display(
                    size: 19,
                    weight: FontWeight.w500,
                    spacing: -0.5,
                    color: RecordCard._ink.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
