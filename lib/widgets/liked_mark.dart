import 'package:flutter/material.dart';

import '../data/card_pages.dart';
import '../l10n/l10n.dart';
import '../models/pill.dart';
import 'skill_mark.dart';

/// A liked card's mark: a heart in the card's ink, in the card's head on the
/// right, at the height of its subject — before the number a card on the
/// shelf prints there, or the tag a drawn card does.
class LikedMark extends StatelessWidget {
  const LikedMark({super.key, required this.ink, this.scale = 1});

  final Color ink;

  /// The card's size against the deck's own.
  final double scale;

  /// The heart's size on a card being read.
  static const double size = 15;

  @override
  Widget build(BuildContext context) {
    final bool still = MediaQuery.disableAnimationsOf(context);
    return KeyedSubtree(
      key: const ValueKey('liked-heart'),
      child: Semantics(
        label: context.l10n.liked,
        // It comes in as the hold's heart in the middle swells and goes.
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: still ? 1 : 0, end: 1),
          duration: Duration(milliseconds: still ? 0 : 320),
          curve: Curves.easeOut,
          builder: (context, t, heart) => Opacity(
            opacity: t,
            child: Transform.scale(scale: 0.6 + 0.4 * t, child: heart),
          ),
          child: Icon(
            Icons.favorite_rounded,
            size: size * scale,
            color: ink.withValues(alpha: 0.9),
          ),
        ),
      ),
    );
  }
}

/// The tag a drawn card prints on the right of its head ("RIGID?"), read from
/// its page, so a heart laid over the page can stand just before it.
abstract final class CardTags {
  static final Map<String, String?> _of = {};
  static final Map<String, Future<void>> _asked = {};
  static final Set<String> _unread = {};

  /// Ticks each time a card's page is read for its tag, so what is laid over
  /// a page's head can stand where it belongs as soon as that is known.
  static final ValueNotifier<int> changes = ValueNotifier<int>(0);
  static final RegExp _tag = RegExp(
    r'<span class="tag"[^>]*>(.*?)</span>',
    dotAll: true,
  );

  /// Whether the card's page has been read for its tag, or given up on.
  static bool knows(String id) => _of.containsKey(id);

  /// Whether the card's page has truly been read for its tag: a page that
  /// could not be had says nothing of whether it prints one.
  static bool read(String id) => _of.containsKey(id) && !_unread.contains(id);

  /// The card's tag, or null when it has none or it is not known yet.
  static String? of(String id) => _of[id];

  /// Reads the tag from the card's page, as it is loaded.
  static void remember(String id, String html) {
    final Match? found = _tag.firstMatch(html);
    _of[id] = found == null ? null : _plain(found.group(1)!);
    _unread.remove(id);
    changes.value++;
  }

  /// Reads the tag of [pill] from its page, fetching the page if it is not in
  /// hand. Done once per card however often it is asked.
  static Future<void> learn(Pill pill) {
    final WebFace? web = pill.web;
    if (web == null || knows(pill.id)) return Future<void>.value();
    return _asked[pill.id] ??= () async {
      try {
        remember(pill.id, await CardPages.instance.html(web));
      } catch (_) {
        _of[pill.id] = null;
        _unread.add(pill.id);
      }
    }();
  }

  static String _plain(String html) => html
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&amp;', '&')
      .trim();

  /// How far in from a drawn card's right edge the heart's right side
  /// stands, in the page's points: past the card's margin and, on a card
  /// with a tag, the tag and the gap after it. The tag is measured as the
  /// kit sets it in the app (`.kit-app .tag` in docs/cards/kit/astute-card.css:
  /// 11.5 points, a tenth of that between letters, 10 either side), and
  /// the head stands 26 down, 22 high.
  static double heartRight(String? tag) {
    if (tag == null || tag.isEmpty) return margin;
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: tag.toUpperCase(),
        style: const TextStyle(
          fontFamily: 'Figtree',
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.15,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final double width = painter.width;
    painter.dispose();
    return margin + width + 20 + 8;
  }

  /// Whether a drawn card's head, [width] across in the page's points, has
  /// room for the heart before its [tag], after the subject's name, the
  /// [chip] and, on a [hard] card ringed, HARD. Where it has none the heart
  /// stands at the card's foot, beside its save and share
  /// ([footRight], [footBottom]), never on the head's words.
  static bool heartFits({
    required double width,
    required String subject,
    String? tag,
    String? chip,
    bool hard = false,
  }) => SkillMark.fits(
    width: width,
    middle: heartRight(tag) + LikedMark.size / 2,
    subject: subject,
    chip: chip,
    extra: hard ? 9 + 52 : 0,
  );

  /// Where the heart stands at a card's foot: in from the right past the
  /// pair of 44, 17 in and 4 apart, and up from the foot at their middle.
  static const double footRight = 17 + 44 + 4 + 44 + 8;
  static const double footBottom = 15 + (44 - LikedMark.size) / 2;

  /// The page's side margin, and the middle of its head, from the top.
  static const double margin = 28;
  static const double headMiddle = 37;
}
