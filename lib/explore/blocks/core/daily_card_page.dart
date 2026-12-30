/// The page behind a person or a number of the day (daily_card_block.dart):
/// the picture across the top, the story under it, what to take from it,
/// and where it was read.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../legal.dart' show openLink;
import '../../../models/pill.dart';
import '../../../theme.dart';
import '../../../widgets/ui.dart' show BackCircle;
import 'daily_card_art.dart';
import 'daily_card_block.dart';

class DailyCardPage extends StatelessWidget implements NamedScreen {
  const DailyCardPage({
    super.key,
    required this.item,
    required this.kind,
    required this.tag,
    required this.takeTitle,
    required this.sourceWord,
    required this.photoWord,
  });

  final DailyItem item;
  final String kind, tag, takeTitle, sourceWord, photoWord;

  static Route<void> route({
    required DailyItem item,
    required String kind,
    required String tag,
    required String takeTitle,
    required String sourceWord,
    required String photoWord,
  }) => AstuteRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 460),
    reverseTransitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (_, _, _) => DailyCardPage(
      item: item,
      kind: kind,
      tag: tag,
      takeTitle: takeTitle,
      sourceWord: sourceWord,
      photoWord: photoWord,
    ),
    transitionsBuilder: (_, a, _, child) => FadeTransition(
      opacity: CurvedAnimation(
        parent: a,
        curve: kind == 'person'
            ? const Interval(.3, 1, curve: Curves.easeOut)
            : Curves.easeOutCubic,
      ),
      child: child,
    ),
  );

  @override
  String get screenName => 'daily card';

  @override
  Widget build(BuildContext context) {
    final bool person = kind == 'person';
    final Pill? pill = item.pill;
    final Color accent = item.colour(
      'accent',
      person ? Colors.white : const Color(0xFFFFE600),
    );
    final List<String> story = item.story.isNotEmpty
        ? item.story
        : [?pill?.answer];
    final String? take = item.text('take') ?? _filled(pill?.barMove);
    final String? source = item.text('source') ?? _filled(pill?.source);
    final String? url = item.text('url');
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    // Always at night, whatever the app's own look: the picture leads.
    return Theme(
      data: buildAstutoTheme(Brightness.dark),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              ListView(
                key: const ValueKey('daily-page'),
                padding: margins(
                  context,
                  EdgeInsets.only(bottom: safe.bottom + 40),
                ),
                children: [
                  _head(context, person, accent, safe.top),
                  _middle(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final (int i, String p) in story.indexed) ...[
                          if (i > 0) const Gap(18),
                          Text(
                            p,
                            style: i == 0
                                ? AppText.body(
                                    size: 20,
                                    weight: FontWeight.w500,
                                    height: 1.45,
                                    color: Colors.white,
                                  )
                                : AppText.body(
                                    size: 17,
                                    height: 1.55,
                                    color: Colors.white.withValues(alpha: .84),
                                  ),
                          ),
                        ],
                        if (take != null) ...[
                          const Gap(36),
                          _Take(title: takeTitle, text: take, colour: accent),
                        ],
                        const Gap(28),
                        if (source != null)
                          _Small('$sourceWord: $source', url: url),
                        if (item.text('credit') case final String credit)
                          _Small('$photoWord: $credit'),
                      ],
                    ),
                  ),
                ],
              ),
              Positioned(left: 16, top: safe.top + 6, child: const _Back()),
            ],
          ),
        ),
      ),
    );
  }

  static String? _filled(String? s) => s == null || s.isEmpty ? null : s;

  static Widget _middle(Widget child) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 620),
      child: Pad(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: child,
      ),
    ),
  );

  Widget _head(BuildContext context, bool person, Color accent, double top) {
    if (!person) {
      return Container(
        margin: const EdgeInsets.only(bottom: 28),
        decoration: BoxDecoration(
          color: item.colour('colour', const Color(0xFF2047F5)),
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(34),
          ),
        ),
        padding: margins(context, EdgeInsets.fromLTRB(24, top + 56, 24, 28)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 250,
              width: double.infinity,
              child: ExcludeSemantics(child: NumberArt(item: item)),
            ),
            const Gap(18),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                item.text('figure')!,
                style: AppText.display(
                  size: 78,
                  height: 1,
                  spacing: -3.2,
                  color: Colors.white,
                ),
              ),
            ),
            const Gap(10),
            NumberLines(item: item),
          ],
        ),
      );
    }
    final double tall = (MediaQuery.sizeOf(context).height * .62).clamp(
      380,
      620,
    );
    final Widget words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          item.text('name')!,
          style: AppText.body(
            // To the title as the card's name is to its own.
            size: 18,
            weight: FontWeight.w700,
            color: Color.lerp(accent, Colors.white, .3),
          ),
        ),
        const Gap(9.5),
        DailyTitle(item.text('line')!, size: 36),
      ],
    );
    const Gradient fade = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0x00000000), Color(0xD9000000), Colors.black],
      stops: [.46, .74, .97],
    );
    return PersonFace(
      tag: tag,
      image: item.text('image')!,
      tall: tall,
      corners: 0,
      sink: Colors.black,
      fade: fade,
      words: words,
      type: 36,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: tall),
        child: Stack(
          alignment: Alignment.bottomLeft,
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: tall,
              child: ExcludeSemantics(
                child: DailyPhoto(image: item.text('image')!, moves: false),
              ),
            ),
            const Positioned.fill(
              child: DecoratedBox(decoration: BoxDecoration(gradient: fade)),
            ),
            Pad(
              padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
              child: words,
            ),
          ],
        ),
      ),
    );
  }
}

/// The way back, coming once the picture has landed under it.
class _Back extends StatelessWidget {
  const _Back();

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: CurvedAnimation(
      parent: ModalRoute.of(context)!.animation!,
      curve: const Interval(.8, 1),
    ),
    child: BackCircle(
      floating: true,
      onPressed: () => Navigator.of(context).maybePop(),
    ),
  );
}

/// What to take from it, large, on the person's own colour.
class _Take extends StatelessWidget {
  const _Take({required this.title, required this.text, required this.colour});

  final String title, text;
  final Color colour;

  @override
  Widget build(BuildContext context) {
    final Color ink = colour.computeLuminance() > .3
        ? const Color(0xFF10100C)
        : Colors.white;
    return Container(
      width: double.infinity,
      padding: margins(context, const EdgeInsets.fromLTRB(22, 22, 22, 24)),
      decoration: BoxDecoration(color: colour, borderRadius: rounded(26)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppText.body(
              size: 14,
              weight: FontWeight.w700,
              color: ink.withValues(alpha: .74),
            ),
          ),
          const Gap(10),
          Text(
            text,
            style: AppText.display(
              size: 26,
              height: 1.16,
              spacing: -.5,
              color: ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// Where it was read, or whose picture it is; a link where there is one.
class _Small extends StatelessWidget {
  const _Small(this.text, {this.url});

  final String text;
  final String? url;

  @override
  Widget build(BuildContext context) => Semantics(
    link: url != null,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: url == null ? null : () => openLink(url!),
      child: Pad(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          url == null ? text : '$text ↗',
          style: AppText.body(
            size: 13,
            height: 1.4,
            color: Colors.white.withValues(alpha: .6),
          ),
        ),
      ),
    ),
  );
}
