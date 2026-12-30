/// Every card of one thing, laid two by two in their own colours, each
/// question whole: a skill's cards, those of one of the moves it trains, or
/// a shelf's, the unread first. A tap opens the
/// card, the rest of the list a swipe away.
library;

import 'package:flutter/material.dart';

import '../models/pill.dart';
import '../remote/knobs.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/explore/card_tiles.dart'
    show BoxTile, TileLook, questionFits;
import '../widgets/quick_return.dart' show BackHeaderPage;
import '../widgets/ui.dart' show BackCircle, ScreenView;
import 'deck_viewer_screen.dart';

class PillListScreen extends StatefulWidget implements NamedScreen {
  const PillListScreen({
    super.key,
    required this.app,
    required this.title,
    required this.pills,
    required this.source,
    this.line,
  });

  final AppState app;
  final String title;
  final String? line;
  final List<Pill> pills;

  /// Where its cards are said to be opened from.
  final String source;

  /// How tall a pair of cards is laid; one with a longer question grows.
  static const RemoteNumber kTall = RemoteNumber(
    'list.tileTall',
    fallback: 184,
    min: 150,
    max: 280,
  );

  @override
  String get screenName => source;

  @override
  State<PillListScreen> createState() => _PillListScreenState();
}

class _PillListScreenState extends State<PillListScreen> {
  /// In the order the page opened with: a card read does not jump away
  /// under the finger.
  late final List<Pill> _pills = [
    for (final Pill p in widget.pills)
      if (!widget.app.seenIds.contains(p.id)) p,
    for (final Pill p in widget.pills)
      if (widget.app.seenIds.contains(p.id)) p,
  ];

  static const double _gap = 10;

  /// Two cards side by side, as tall as the longer question needs: a
  /// question cut with dots asks nothing.
  Widget _pair(BuildContext context, int at) {
    final double wide = (MediaQuery.sizeOf(context).width - 40 - _gap) / 2;
    final List<Pill> two = _pills.skip(at).take(2).toList();
    bool read(Pill c) => widget.app.seenIds.contains(c.id);
    double tall = PillListScreen.kTall.value.toDouble();
    while (tall < wide * 2.2 &&
        !two.every((c) {
          final Size box = Size(wide, tall);
          return questionFits(
            context,
            c,
            box,
            TileLook.forBox(box),
            read: read(c),
          );
        })) {
      tall += 14;
    }
    return Pad(
      padding: const EdgeInsets.only(bottom: _gap),
      child: Row(
        children: [
          for (final (int k, Pill c) in two.indexed) ...[
            if (k > 0) const SizedBox(width: _gap),
            Semantics(
              button: true,
              child: GestureDetector(
                onTap: () {
                  noteOpened(widget.app, c, widget.source);
                  openDeckViewer(
                    context,
                    widget.app,
                    _pills,
                    widget.title,
                    initialIndex: at + k,
                    countsAsRead: true,
                    source: widget.source,
                  );
                },
                child: BoxTile(pill: c, box: Size(wide, tall), read: read(c)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return ScreenView(
      name: widget.source,
      child: Scaffold(
        backgroundColor: p.surface,
        body: BackHeaderPage(
          header: Row(
            children: [
              BackCircle(onPressed: () => Navigator.of(context).maybePop()),
            ],
          ),
          builder: (context, top) => ListenableBuilder(
            listenable: widget.app,
            builder: (context, _) => ListView.builder(
              padding: margins(
                context,
                EdgeInsets.fromLTRB(
                  20,
                  top + 18,
                  20,
                  MediaQuery.paddingOf(context).bottom + 30,
                ),
              ),
              itemCount: (_pills.length + 1) ~/ 2 + 1,
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Pad(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            widget.title,
                            style: AppText.display(
                              size: 36,
                              weight: FontWeight.w600,
                              height: 1.12,
                              spacing: -1,
                              color: p.ink,
                            ),
                          ),
                        ),
                        if (widget.line case final String line) ...[
                          const Gap(8),
                          Text(
                            line,
                            style: AppText.body(
                              size: 16,
                              height: 1.4,
                              color: p.inkMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }
                return _pair(context, (i - 1) * 2);
              },
            ),
          ),
        ),
      ),
    );
  }
}
