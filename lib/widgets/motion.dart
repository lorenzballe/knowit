import 'package:flutter/material.dart';

/// Fades and lifts a widget into place, after a delay.
///
/// A list that appears all at once reads as a screenshot; the same list
/// arriving in sequence reads as a screen being built for you. The delay is
/// what carries that, so it is the first argument rather than an option.
class RiseIn extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;

  /// How far it travels, in logical pixels. Small: this is a settle, not an
  /// entrance.
  final double distance;

  const RiseIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 420),
    this.distance = 14,
  });

  /// The nth item in a staggered run.
  factory RiseIn.staggered(
    int index, {
    required Widget child,
    Duration step = const Duration(milliseconds: 60),
    Duration from = Duration.zero,
    Key? key,
  }) => RiseIn(key: key, delay: from + step * index, child: child);

  @override
  State<RiseIn> createState() => _RiseInState();
}

class _RiseInState extends State<RiseIn> with SingleTickerProviderStateMixin {
  // The delay is an interval inside one controller rather than a Timer.
  // A pending Timer outlives a disposed widget and hangs a widget test, and
  // anything that only works outside tests is a thing nobody can check.
  late final Duration _total = widget.delay + widget.duration;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _total,
  )..forward();

  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      _total.inMicroseconds == 0
          ? 0
          : widget.delay.inMicroseconds / _total.inMicroseconds,
      1,
      curve: Curves.easeOutCubic,
    ),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Someone who asked for less motion gets the finished state.
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;

    final curve = _curve;
    return AnimatedBuilder(
      animation: curve,
      builder: (context, child) => Opacity(
        opacity: curve.value,
        child: Transform.translate(
          offset: Offset(0, widget.distance * (1 - curve.value)),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}

/// Counts up to a number rather than printing it.
///
/// A streak that lands already at seven is information. A streak that climbs
/// to seven is the reason to come back tomorrow.
class CountUp extends StatelessWidget {
  final int value;
  final TextStyle style;
  final Duration duration;
  final Duration delay;

  const CountUp({
    super.key,
    required this.value,
    required this.style,
    this.duration = const Duration(milliseconds: 900),
    this.delay = Duration.zero,
  });

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context) || value == 0) {
      return Text('$value', style: style);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text('${v.round()}', style: style),
    );
  }
}

/// A one-shot pulse, for the instant something lands: a right answer, a
/// finished day. Overshoots then settles, so it reads as weight rather than
/// as a size change.
class PopIn extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final double strength;

  const PopIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.strength = 0.35,
  });

  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  static const _pop = Duration(milliseconds: 520);

  late final Duration _total = widget.delay + _pop;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _total,
  )..forward();

  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      _total.inMicroseconds == 0
          ? 0
          : widget.delay.inMicroseconds / _total.inMicroseconds,
      1,
      curve: Curves.elasticOut,
    ),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;

    return AnimatedBuilder(
      animation: _curve,
      builder: (context, child) => Transform.scale(
        scale: (1 - widget.strength) + widget.strength * _curve.value,
        child: child,
      ),
      child: widget.child,
    );
  }
}

/// The app's one set of timings for a change on screen: something that
/// comes, goes, or is swapped for something else after the reader did
/// something. One duration and one curve everywhere, so every change moves
/// alike — quick, eased out, never bouncing.
abstract final class Motion {
  /// A small change: a line, a button, a row.
  static const Duration quick = Duration(milliseconds: 220);

  /// A change of content in place: a shelf filling, a panel swapped.
  static const Duration change = Duration(milliseconds: 320);

  /// A whole screen's worth changing: the day's deck giving way to its
  /// shelf.
  static const Duration scene = Duration(milliseconds: 420);

  /// In, and settling.
  static const Curve curve = Curves.easeOutCubic;

  /// Whether the reader asked the phone for less motion.
  static bool still(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [d], or nothing for a reader who asked for less motion.
  static Duration of(BuildContext context, [Duration d = change]) =>
      still(context) ? Duration.zero : d;

  /// What comes in fades up from a touch smaller and a little lower; what
  /// goes fades as it is. For [AnimatedSwitcher.transitionBuilder].
  static Widget transition(
    Widget child,
    Animation<double> animation, {
    double rise = 8,
  }) {
    return FadeTransition(
      opacity: animation,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          // Only what is arriving moves; the one going just fades, so the
          // two never slide across each other.
          final bool arriving =
              animation.status == AnimationStatus.forward ||
              animation.status == AnimationStatus.completed;
          // The same widgets either way, only at rest when going: a change
          // of shape here would build what is going again from nothing.
          final double t = arriving ? animation.value : 1;
          return Transform.translate(
            offset: Offset(0, rise * (1 - t)),
            child: Transform.scale(scale: 0.985 + 0.015 * t, child: child),
          );
        },
        child: child,
      ),
    );
  }
}

/// Swaps one child for another with [Motion.transition] rather than in one
/// frame: give each child its own key. Children are stacked from
/// [alignment] while they cross, so the one coming does not jump.
class SmoothSwitcher extends StatelessWidget {
  const SmoothSwitcher({
    super.key,
    required this.child,
    this.duration = Motion.change,
    this.alignment = Alignment.topCenter,
    this.rise = 8,
  });

  final Widget child;
  final Duration duration;
  final AlignmentGeometry alignment;
  final double rise;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: Motion.of(context, duration),
      switchInCurve: Motion.curve,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (current, previous) =>
          Stack(alignment: alignment, children: [...previous, ?current]),
      transitionBuilder: (child, animation) =>
          Motion.transition(child, animation, rise: rise),
      child: child,
    );
  }
}

/// Grows and shrinks to its child's size over [Motion.change] instead of
/// jumping, from the top; at once for a reader who asked for less motion.
class SmoothSize extends StatelessWidget {
  const SmoothSize({
    super.key,
    required this.child,
    this.duration = Motion.change,
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final Duration duration;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: Motion.of(context, duration),
      curve: Motion.curve,
      alignment: alignment,
      child: child,
    );
  }
}
