/// Every card of one thing, a row each under its name: a skill's cards, or
/// those of one of the moves it trains, the unread first. A tap opens the
/// card, the rest of the list a swipe away.
library;

import 'package:flutter/material.dart';

import '../models/pill.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/explore/first_shelves.dart' show CardRow;
import '../widgets/quick_return.dart' show BackHeaderPage;
import '../widgets/ui.dart' show BackCircle, ScreenView;
import 'deck_viewer_screen.dart';

class PillListScreen extends StatefulWidget {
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
              padding: EdgeInsets.fromLTRB(
                20,
                top + 18,
                20,
                MediaQuery.paddingOf(context).bottom + 30,
              ),
              itemCount: _pills.length + 1,
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            widget.title,
                            style: AppText.display(
                              size: 30,
                              weight: FontWeight.w600,
                              height: 1.12,
                              spacing: -0.5,
                              color: p.ink,
                            ),
                          ),
                        ),
                        if (widget.line case final String line) ...[
                          const SizedBox(height: 8),
                          Text(
                            line,
                            style: AppText.body(
                              size: 14.5,
                              height: 1.4,
                              color: p.inkMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }
                final Pill pill = _pills[i - 1];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: CardRow(
                    pill: pill,
                    read: widget.app.seenIds.contains(pill.id),
                    onTap: () => openDeckViewer(
                      context,
                      widget.app,
                      _pills,
                      widget.title,
                      initialIndex: i - 1,
                      countsAsRead: true,
                      source: widget.source,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
