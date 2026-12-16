/// Pull to refresh on an iPhone, as iOS draws it: the list itself comes
/// down under the finger, and in the room it opens between the status bar
/// and the top of the page a small spinner ticks in, spoke by spoke; let go
/// far enough, it turns while the list waits a little lower, and the list
/// slides back up when the page has come again.
///
/// Material's pull (a disc dropped over the page) was the other look, and
/// on an iPhone it was both at once: the list bounced down under the finger
/// as iOS lists do, a dark disc came down from under the status bar with
/// it, and on the way back up the disc was cut in half by the soft edge
/// under the time while the list sprang back on its own (the owner, on an
/// iPhone, December 2026: "when you pull down, everything is buggy").
/// Android keeps Material's, which is its own.
library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;

/// Whether pulling the page down refreshes it the iOS way: on an iPhone or
/// an iPad, where lists bounce.
bool pullsTheIosWay(BuildContext context) =>
    switch (Theme.of(context).platform) {
      TargetPlatform.iOS || TargetPlatform.macOS => true,
      _ => false,
    };

/// The first sliver of a list that refreshes when pulled down from its
/// top, on a page that runs on under the status bar: the spinner stands in
/// the room the pull opens under [top] (the status bar's height), never
/// under the time, and never over the top of the page as it comes down.
class PagePullSliver extends StatelessWidget {
  const PagePullSliver({
    super.key,
    required this.onRefresh,
    required this.top,
    required this.color,
  });

  /// Brings the page again; the spinner turns until it is done.
  final Future<void> Function() onRefresh;

  /// How far down the page's own top stands: the status bar's room.
  final double top;

  /// The spinner's colour.
  final Color color;

  /// How far the list has to come down before letting go refreshes it.
  static const double trigger = 92;

  /// How much lower the list waits while the page comes again.
  static const double hold = 52;

  /// The spinner's radius.
  static const double radius = 10;

  @override
  Widget build(BuildContext context) => CupertinoSliverRefreshControl(
    refreshTriggerPullDistance: trigger,
    refreshIndicatorExtent: hold,
    onRefresh: onRefresh,
    builder: (context, mode, pulled, triggerDistance, holdExtent) => PullMark(
      mode: mode,
      pulled: pulled,
      trigger: triggerDistance,
      top: top,
      color: color,
    ),
  );
}

/// The spinner of a pull, laid out in the box the pull opens above the
/// page ([pulled] tall, from the top of the list) and drawn centred in the
/// room between [top] and the page's top as it comes down: the page's top
/// is [pulled] + [top] down, the room is [pulled] tall.
class PullMark extends StatelessWidget {
  const PullMark({
    super.key,
    required this.mode,
    required this.pulled,
    required this.trigger,
    required this.top,
    required this.color,
  });

  final RefreshIndicatorMode mode;
  final double pulled;
  final double trigger;
  final double top;
  final Color color;

  /// How far the room has to open before the spinner shows: it is never
  /// drawn over the page's top, nor cut by the room's edges.
  static const double _from = PagePullSliver.radius * 2 + 4;

  @override
  Widget build(BuildContext context) {
    if (mode == RefreshIndicatorMode.inactive || pulled <= 0) {
      return const SizedBox.shrink();
    }
    final double shown = ((pulled - _from) / 18).clamp(0.0, 1.0);
    final Widget spinner = switch (mode) {
      RefreshIndicatorMode.drag => CupertinoActivityIndicator.partiallyRevealed(
        radius: PagePullSliver.radius,
        color: color,
        progress: (pulled / trigger).clamp(0.0, 1.0),
      ),
      _ => CupertinoActivityIndicator(
        radius: PagePullSliver.radius,
        color: color,
      ),
    };
    // Drawn past the foot of its box: the list paints its first sliver
    // last, so the spinner stands over the page's empty top, not under it.
    return SizedBox.expand(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            key: const ValueKey('pull-mark'),
            left: 0,
            right: 0,
            top: top + pulled / 2 - PagePullSliver.radius,
            height: PagePullSliver.radius * 2,
            child: IgnorePointer(
              child: Opacity(
                opacity: shown,
                child: Center(child: spinner),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
