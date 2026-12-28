import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../analytics.dart';
import '../data/topics.dart' show quieter;
import '../models/pill.dart';
import '../theme.dart';
import '../utils/share_image.dart';
import '../utils/share_link.dart';
import '../utils/share_origin.dart';
import 'scaled_text.dart';
import 'source_foot.dart';
import 'share_targets.dart';

/// Opens the share sheet for [pill]: the card as it leaves, and the ways it
/// can go.
///
/// A card leaves as a line and a link, never as its answer. It used to go
/// as a picture with the whole answer under it — the worked steps, the other
/// side, the bar move and the source — which in a chat is a wall of words
/// that spoils the one thing worth sending: the question. Now the message is
/// the question and the card's page (tool/cards/challenge_pages.py), where
/// the friend answers first and the answer comes on a tap, and where a chat
/// draws its preview from: the card's drawing, or its subject's picture.
/// The picture is still there, as a second way, for a story or a feed.
Future<void> showShareSheet(BuildContext context, Pill pill) {
  Analytics.capture('share sheet opened', {
    'kind': 'pill',
    'pill_id': pill.id,
    'topic': pill.topic,
  });
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x8C141416),
    builder: (_) => _ShareSheet(pill: pill),
  );
}

class _ShareSheet extends StatefulWidget {
  final Pill pill;
  const _ShareSheet({required this.pill});

  @override
  State<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<_ShareSheet> {
  final GlobalKey _cardKey = GlobalKey();
  bool _busy = false;

  /// What the card leaves as: a line that says what is asked of the friend
  /// — answering it, taking a side, or nothing more than the question for a
  /// card that tells — its question, and its page. Short enough for a chat,
  /// and nothing in it gives the answer away.
  String get _message {
    final Pill pill = widget.pill;
    final l = context.l10n;
    final String? ask = pill.challenge is TakeASide
        ? l.shareWhichSide
        : pill.asksSomething
        ? l.challengeLine
        : null;
    return [?ask, pill.question, cardLink(pill.id)].join('\n');
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  /// Rasterises the preview card at 3x so the export is usable at story size.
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
      final name = 'astuto-${widget.pill.id}.png'.replaceAll(
        RegExp(r'[^\w.-]'),
        '-',
      );
      // On a phone this opens the system share sheet with the image in it;
      // in a browser it downloads. It used to copy the text on a phone and
      // say the image was "web-only", which meant the one thing this sheet
      // is for did not work on the one device anybody uses it on.
      final shared = await shareCardImage(
        bytes,
        name,
        _message,
        origin: mounted ? shareOrigin(context) : null,
      );
      Analytics.capture('pill shared', {
        'pill_id': widget.pill.id,
        'topic': widget.pill.topic,
        // Whether the image reached the system sheet, or the app fell back
        // to putting the words on the clipboard.
        'as': shared ? 'image' : 'text',
      });
      if (!shared) {
        await Clipboard.setData(ClipboardData(text: _message));
        _toast(l.textCopiedInstead);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The message, to the system sheet: a chat shows it with the card's
  /// preview under it. Where there is no sheet it is copied instead.
  Future<void> _send() async {
    final l = context.l10n;
    final String text = _message;
    final bool shared = await sendText(text);
    Analytics.capture('pill shared', {
      'pill_id': widget.pill.id,
      'topic': widget.pill.topic,
      'as': shared ? 'link' : 'copied',
      'has_page': widget.pill.hasPage,
    });
    if (!shared) {
      await Clipboard.setData(ClipboardData(text: text));
      _toast(l.copiedToClipboard);
    }
  }

  /// Where the card went from a round target: counted as the message is,
  /// by the app it was handed to. The system sheet and the picture count
  /// themselves.
  void _sent(String target) {
    if (target == 'more' || target == 'image' || target == 'instagram') {
      return;
    }
    Analytics.capture('pill shared', {
      'pill_id': widget.pill.id,
      'topic': widget.pill.topic,
      'as': target == 'copy' ? 'link copied' : target,
      'has_page': widget.pill.hasPage,
    });
  }

  @override
  Widget build(BuildContext context) {
    final pill = widget.pill;
    return ShareSheetFrame(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            ShareSheetTitle(context.l10n.shareThisCard),
            const SizedBox(height: 20),
            // The card as it leaves, small, lifted off the sheet. Laid out
            // at its one size and shown shrunk, so the picture made from it
            // is the same on every phone and sharp at a story's size.
            Center(
              child: SizedBox(
                width: 212,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.28),
                        blurRadius: 24,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: FittedBox(
                    child: SizedBox(
                      width: 320,
                      child: RepaintBoundary(
                        key: _cardKey,
                        // An image, not a screen: set at one size whatever
                        // the reader's text size, or a large setting crops
                        // the question off a picture somebody else will see
                        // at theirs.
                        child: MediaQuery(
                          data: MediaQuery.of(context)
                              .copyWith(textScaler: TextScaler.noScaling),
                          child: _ShareCard(pill: pill),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              context.l10n.shareAnswerNote,
              key: const ValueKey('share-note'),
              textAlign: TextAlign.center,
              style: AppText.body(
                size: 12.5,
                height: 1.4,
                color: context.p.inkMuted,
              ),
            ),
            const SizedBox(height: 22),
            ShareTargets(
              message: _message,
              link: cardLink(pill.id),
              onMore: _send,
              onImage: _shareImage,
              imageAlways: true,
              busy: _busy,
              onSent: _sent,
              copyKey: const ValueKey('share-copy-link'),
              moreKey: const ValueKey('share-send'),
              imageKey: const ValueKey('share-image'),
            ),
            // Being tried: reporting the card from here, where a feed keeps
            // it, and the sheet closing once the report has gone
            // (source_foot.dart).
            if (sourceFoot == SourceFoot.stack) ...[
              const SizedBox(height: 8),
              ReportLine(
                key: const ValueKey('share-report'),
                pill: pill,
                closing: true,
                centred: true,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The card that leaves — four by five, the shape a phone screen and a feed
/// both take without cropping.
///
/// It is the question, because that is what makes somebody stop, and what
/// is asked of them; the answer is on the card's page, a tap away, never on
/// the picture. The subject and the mark are small: a card in someone
/// else's chat is the only free distribution this app has, and it should
/// look like a thought, not an advertisement.
class _ShareCard extends StatelessWidget {
  final Pill pill;
  const _ShareCard({required this.pill});

  @override
  Widget build(BuildContext context) {
    final onCard = pill.ink;
    return AspectRatio(
      key: const ValueKey('share-picture'),
      aspectRatio: 4 / 5,
      child: Container(
        padding: const EdgeInsets.fromLTRB(28, 26, 28, 22),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          // A soft light from the top corner and a little dusk at the foot:
          // the subject's colour with some depth to it, so the picture reads
          // as a printed card rather than a flat swatch.
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(pill.color, Colors.white, 0.12)!,
              pill.color,
              Color.lerp(pill.color, Colors.black, 0.14)!,
            ],
            stops: const [0, 0.55, 1],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: onCard.withValues(alpha: 0.7),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    context.l10n.subjectOf(pill.topic).toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.label(
                      size: 10.5,
                      spacing: 1.6,
                      color: quieter(onCard),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            // Set as large as the space above the bar move will take: the
            // card is four by five whatever the question's length, so a long
            // question comes down in size rather than running off the foot.
            Expanded(
              child: ScaledText(
                text: pill.question,
                min: 16,
                max: 40,
                alignment: Alignment.topLeft,
                styleFor: (size) => AppText.display(
                  size: size,
                  weight: FontWeight.w600,
                  height: 1.14,
                  spacing: -0.9 * size / 27,
                  color: onCard,
                ),
              ),
            ),
            const SizedBox(height: 14),
            // What is asked, and nothing of the answer: a picture in a feed
            // is a question to stop on, and the answer is a tap away on
            // the card's page.
            if (pill.asksSomething)
              Text(
                pill.challenge is TakeASide
                    ? context.l10n.shareWhichSide
                    : context.l10n.challengeLine,
                style: AppText.body(
                  size: 14.5,
                  weight: FontWeight.w700,
                  height: 1.3,
                  color: onCard.withValues(alpha: 0.85),
                ),
              ),
            const SizedBox(height: 16),
            Container(height: 1, color: onCard.withValues(alpha: 0.16)),
            const SizedBox(height: 12),
            // The name, and where to find it: a picture in a chat or a
            // story loses the link that went with it, so the address is
            // on the picture itself.
            Row(
              children: [
                Text(
                  'Astute',
                  style: AppText.display(
                    size: 15,
                    weight: FontWeight.w600,
                    spacing: -0.3,
                    color: onCard.withValues(alpha: 0.82),
                  ),
                ),
                const Spacer(),
                Text(
                  kSiteHost,
                  style: AppText.body(
                    size: 10.5,
                    weight: FontWeight.w600,
                    spacing: 0.2,
                    color: onCard.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
