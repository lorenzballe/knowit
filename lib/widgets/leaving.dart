/// What a screen says as the reader leaves it.
///
/// A page that is put away is still on the screen for as long as it takes to
/// slide off, and it is only *gone* after that: `dispose` comes half a second
/// late. What a screen kept to say until then — the card that was open was
/// read, the book stopped here — reached the page under it once that page had
/// stood there, whole, with the old news on it: it was seen to change by
/// itself (29 December 2026). [Leaving] says it as the reader starts to go:
/// at the first touch of the swipe back, or as the page is popped.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Calls [onLeave] the moment the reader starts to leave the page [child] is
/// on, so the page under it is up to date by the time any of it is seen.
///
/// [onLeave] can be called more than once — a swipe back that is let go of
/// leaves the page where it was — and so must be safe to repeat. [onGone] is
/// for what must be said once: as the page is taken off, or at the latest as
/// it is disposed of, for a page that is replaced and never popped.
class Leaving extends StatefulWidget {
  const Leaving({super.key, this.onLeave, this.onGone, required this.child});

  final VoidCallback? onLeave;
  final VoidCallback? onGone;
  final Widget child;

  @override
  State<Leaving> createState() => _LeavingState();
}

class _LeavingState extends State<Leaving> {
  ModalRoute<Object?>? _route;
  ValueListenable<bool>? _swipe;
  bool _gone = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    final ValueListenable<bool>? swipe = Navigator.maybeOf(
      context,
    )?.userGestureInProgressNotifier;
    if (identical(swipe, _swipe)) return;
    _swipe?.removeListener(_swiped);
    _swipe = swipe?..addListener(_swiped);
  }

  @override
  void dispose() {
    _swipe?.removeListener(_swiped);
    if (!_gone) widget.onGone?.call();
    super.dispose();
  }

  void _swiped() {
    if ((_swipe?.value ?? false) && (_route?.isCurrent ?? false)) _say();
  }

  /// Said once the navigator has done what it was at: a listener may open or
  /// close a page of its own.
  void _say() => scheduleMicrotask(() {
    if (mounted) widget.onLeave?.call();
  });

  void _popped(bool didPop, Object? _) {
    if (!didPop) return;
    _say();
    if (_gone) return;
    _gone = true;
    final VoidCallback? gone = widget.onGone;
    if (gone != null) scheduleMicrotask(gone);
  }

  @override
  Widget build(BuildContext context) =>
      PopScope<Object?>(onPopInvokedWithResult: _popped, child: widget.child);
}
