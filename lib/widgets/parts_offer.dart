import 'dart:async' show unawaited;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../screens/genres_screen.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'consent_card.dart';

/// Which parts, offered once on the finished day's shelf: "Which parts? A
/// few days in, you know the cards. Inside each subject, keep the parts you
/// want and leave the rest", with the way in and "Not now".
///
/// The first run used to ask it before a single card — two hundred genres,
/// and three strands inside each — and a tester said it belonged after a
/// few days. So it comes from the fifth finished day (`parts.offerDay`),
/// to a reader who has not chosen parts already, the evening it is first
/// shown and never again (AppState.partsOfferDue); and quietly, as a card
/// among the shelf's, never a sheet over it. The parts are always in the
/// fine-tuning under the topics editor besides.
class PartsOfferCard extends StatefulWidget {
  const PartsOfferCard({
    super.key,
    required this.app,
    this.padding = EdgeInsets.zero,
  });

  final AppState app;

  /// Around the card while it is up; folded away with it once answered.
  final EdgeInsets padding;

  /// Whether the card is on the shelf now: due, and not on an evening whose
  /// reminder question is still to come over the shelf, nor on one that is
  /// something larger's (ConsentCard.eveningTaken), nor on the one What you
  /// want to learn is asked at.
  static bool due(AppState app) =>
      app.partsOfferDue &&
      !ConsentCard.reminderFirst(app) &&
      !ConsentCard.eveningTaken(app) &&
      !ConsentCard.skillsEvening(app);

  @override
  State<PartsOfferCard> createState() => _PartsOfferCardState();
}

class _PartsOfferCardState extends State<PartsOfferCard> {
  bool _answered = false;

  @override
  void initState() {
    super.initState();
    // Noted as it is put on the shelf, so it is put on no other evening.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && PartsOfferCard.due(widget.app)) {
        widget.app.notedPartsOfferShown();
      }
    });
  }

  Future<void> _choose() async {
    // Taken before anything is awaited: once the answer is kept the shelf
    // folds the card away, and the page still has to open.
    final NavigatorState navigator = Navigator.of(context);
    setState(() => _answered = true);
    final AppState app = widget.app;
    unawaited(app.notedPartsOfferAnswered(chose: true));
    await navigator.push(
      MaterialPageRoute<void>(
        builder: (route) => GenresScreen(
          app: app,
          onBack: () => Navigator.of(route).pop(),
          onDone: (genresOff, strandsOff) async {
            await app.setGenresOff(genresOff, strandsOff);
            if (route.mounted) Navigator.of(route).pop();
          },
        ),
      ),
    );
  }

  Future<void> _notNow() async {
    setState(() => _answered = true);
    await widget.app.notedPartsOfferAnswered(chose: false);
  }

  @override
  Widget build(BuildContext context) {
    final bool shown = !_answered && PartsOfferCard.due(widget.app);
    return AnimatedSize(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: shown
          ? Padding(padding: widget.padding, child: _card(context))
          : const SizedBox(width: double.infinity),
    );
  }

  /// One row, so the day's cards keep their size: as a panel with two
  /// buttons it took a third of the screen from them (22 December 2026).
  Widget _card(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    return Material(
      key: const ValueKey('parts-offer'),
      color: p.surfaceRaised,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.5,
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                key: const ValueKey('parts-offer-choose'),
                onTap: _choose,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                  child: Text(
                    l.partsOfferRow,
                    style: AppText.body(
                      size: 14.5,
                      weight: FontWeight.w600,
                      height: 1.25,
                      color: p.ink,
                    ),
                  ),
                ),
              ),
            ),
            IconButton(
              key: const ValueKey('parts-offer-not-now'),
              tooltip: l.partsOfferNotNow,
              onPressed: _notNow,
              icon: Icon(Icons.close_rounded, size: 20, color: p.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}
