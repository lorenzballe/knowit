import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../remote/knobs.dart';
import 'web_card_page.dart';

/// How long a drawn card takes to turn over when its page answers, and at a
/// tap from then on, as a card in words does, in milliseconds
/// (`card.turnMs`). At 0 it does not turn: the answer comes in on the face
/// that asked.
const RemoteNumber kCardTurnMs = RemoteNumber(
  'card.turnMs',
  fallback: 360,
  min: 0,
  max: 900,
);

/// Turns a drawn card over when its page asks: the card narrows to its edge,
/// the page is told and changes face there, and it opens again.
///
/// It is drawn by narrowing, not in perspective: a phone clips the page of a
/// platform view with a flat transform only, and a card turned in depth would
/// lose its corners half way round.
class TurningCard extends StatefulWidget {
  const TurningCard({super.key, required this.page, required this.child});

  final WebCardPage? page;
  final Widget child;

  @override
  State<TurningCard> createState() => _TurningCardState();
}

class _TurningCardState extends State<TurningCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(vsync: this);

  /// What the page is given to paint its other face, out of sight.
  static const Duration _paint = Duration(milliseconds: 50);
  Timer? _open;

  @override
  void initState() {
    super.initState();
    widget.page?.turner = _go;
  }

  @override
  void didUpdateWidget(covariant TurningCard old) {
    super.didUpdateWidget(old);
    if (identical(old.page, widget.page)) return;
    if (old.page?.turner == _go) old.page!.turner = null;
    widget.page?.turner = _go;
    _open?.cancel();
    _turn.value = 0;
  }

  @override
  void dispose() {
    if (widget.page?.turner == _go) widget.page!.turner = null;
    _open?.cancel();
    _turn.dispose();
    super.dispose();
  }

  void _go() {
    final WebCardPage? page = widget.page;
    if (page == null) return;
    if (!mounted ||
        MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled) {
      return page.edgeOn();
    }
    final Duration half = Duration(milliseconds: kCardTurnMs.value ~/ 2);
    _open?.cancel();
    _turn.value = 0;
    _turn.animateTo(0.5, duration: half, curve: Curves.easeInCubic).then((_) {
      if (!mounted) return;
      page.edgeOn();
      _open = Timer(_paint, () {
        if (!mounted) return;
        _turn
            .animateTo(1, duration: half, curve: Curves.easeOutCubic)
            .then((_) => _turn.value = 0);
      });
    });
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _turn,
    builder: (context, child) {
      final double edge = math.sin(_turn.value * math.pi);
      return Transform.scale(
        // Never quite nothing: a card of no width cannot be laid under a
        // finger, nor a page drawn in it.
        scaleX: math.max(0.01, math.cos(_turn.value * math.pi).abs()),
        scaleY: 1 - 0.03 * edge,
        child: child,
      );
    },
    child: widget.child,
  );
}
