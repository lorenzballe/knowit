/// What the two things of the day answered on a line share, Where do you
/// stand? (daily_card_stance.dart) and Take a guess (daily_card_play.dart):
/// a place is chosen, locked in, and the card says at once where everybody
/// else is, a dot for each of them on the same line; then a round arrow, in
/// the very place the lock was pressed, brings the next one in.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../../../remote/knobs.dart';
import '../../../remote/remote.dart' show RemoteContext;
import '../../../sync/daily_says.dart';
import '../../../theme.dart';
import '../../../widgets/explore/parts.dart';

/// Whether where one stands is locked in with a button; off, it is said the
/// moment the finger is lifted, as it was.
const RemoteFlag kDailyConfirm = RemoteFlag('daily.confirm', fallback: true);

/// Whether a row opens on the first of the day not answered yet.
const RemoteFlag kDailyResume = RemoteFlag('daily.resume', fallback: true);

/// After how many seconds the next one comes in by itself once the others
/// have been told; 0 waits for the arrow.
const RemoteNumber kDailyGoOn = RemoteNumber(
  'daily.goOn',
  fallback: 0,
  min: 0,
  max: 30,
);

/// How large the part of everybody that stands with the reader is set.
const RemoteNumber kDailyShareType = RemoteNumber(
  'daily.shareType',
  fallback: 40,
  min: 22,
  max: 56,
);

/// The margin everything on such a card keeps from its edges: the words, the
/// line and the button stand on one same line.
const double kDailyPad = 20;

/// "62%", as the reader's language writes it.
String percentOf(BuildContext context, double share) =>
    NumberFormat.percentPattern(Localizations.localeOf(context).toLanguageTag())
        .format(share);

/// How long the others take to come in.
const Duration kCrowdComes = Duration(milliseconds: 1300);

/// The cards of a day answered one after the other, in a row: it opens on
/// the first not answered, and each brings the next one in.
class DealtRow extends StatefulWidget {
  const DealtRow({
    super.key,
    required this.height,
    required this.count,
    required this.done,
    required this.itemBuilder,
    this.resume = true,
    this.gap = 12,
  });

  final double height, gap;
  final int count;

  /// Whether it opens on the first not answered ([kDailyResume]).
  final bool resume;

  /// Whether the card at a place has been answered.
  final bool Function(int i) done;

  /// The card at a place, and what brings the next one in; null on the last.
  final Widget Function(BuildContext context, int i, VoidCallback? next)
  itemBuilder;

  static double wide(BuildContext context) =>
      math.min(420, MediaQuery.sizeOf(context).width - 56);

  @override
  State<DealtRow> createState() => _DealtRowState();
}

class _DealtRowState extends State<DealtRow> {
  ScrollController? _row;

  double _at(int i) => i * (DealtRow.wide(context) + widget.gap);

  ScrollController _open() {
    int first = 0;
    if (widget.resume) {
      while (first < widget.count && widget.done(first)) {
        first++;
      }
      // All answered: from the start, to be looked at again.
      if (first == widget.count) first = 0;
    }
    return ScrollController(initialScrollOffset: _at(first));
  }

  void _bring(int i) {
    final ScrollController? row = _row;
    if (row == null || !row.hasClients) return;
    HapticFeedback.selectionClick();
    final double to = math.min(_at(i), row.position.maxScrollExtent);
    if (MediaQuery.disableAnimationsOf(context)) {
      row.jumpTo(to);
    } else {
      row.animateTo(
        to,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeInOutCubicEmphasized,
      );
    }
  }

  @override
  void dispose() {
    _row?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double wide = DealtRow.wide(context);
    return SideRow(
      height: widget.height,
      gap: widget.gap,
      controller: _row ??= _open(),
      count: widget.count,
      itemBuilder: (context, i) => SizedBox(
        width: wide,
        child: widget.itemBuilder(
          context,
          i,
          i + 1 < widget.count ? () => _bring(i + 1) : null,
        ),
      ),
    );
  }
}

/// What a card on a line needs to tell the reader of everybody else: their
/// counts asked for before they are needed, the moment the place is locked
/// in, and the others coming in after it.
mixin ToldByOthers<T extends StatefulWidget>
    on State<T>, TickerProviderStateMixin<T> {
  /// What the server counts it as: `side`, `guess` or `poll`, and the card's
  /// name, null for a thing it does not count.
  String get sayKind;
  String? get sayId;

  /// Where the reader is, 0 to 100, once they have said.
  int? get me;

  /// What brings the next card in; null on the last.
  VoidCallback? get onNext;

  /// Who is looking, for the server's switches.
  RemoteContext get here;

  /// Whether the card was built answered: then nothing on it moves.
  late final bool openedTold = me != null;

  /// How far the place is locked in, and how far the others have come.
  late final AnimationController shut = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 460),
    value: openedTold ? 1 : 0,
  );
  late final AnimationController come = AnimationController(
    vsync: this,
    duration: kCrowdComes,
  );

  /// Everybody else, once the reader has said and they are known.
  SayCounts? others;

  /// Whether they are enough to be told as a part of everybody.
  bool get enough => (others?.n ?? 0) >= kDailyOthersMin.value;

  Timer? _soon, _live;
  int _looks = 0;
  bool _said = false;

  /// How many times a card asks again: a phone left lying on it stops.
  static const int _mostLooks = 30;

  static bool get _still => WidgetsBinding
      .instance
      .platformDispatcher
      .accessibilityFeatures
      .disableAnimations;

  bool get _on => kDailyOthers.on(here);

  @override
  void initState() {
    super.initState();
    _said = openedTold;
    DailySays.revision.addListener(_look);
    if (sayId case final String id when _on) {
      DailySays.want(sayKind, id, me: me);
    }
    others = _now();
    if (others != null) come.value = 1;
    if (openedTold) _keepLooking();
  }

  @override
  void didUpdateWidget(T old) {
    super.didUpdateWidget(old);
    if (me != null && !_said) told();
    others = _now();
  }

  @override
  void dispose() {
    _soon?.cancel();
    _live?.cancel();
    DailySays.revision.removeListener(_look);
    shut.dispose();
    come.dispose();
    super.dispose();
  }

  SayCounts? _now() {
    final String? id = sayId;
    if (id == null || me == null || !_on) return null;
    return DailySays.others(DailySays.keyOf(sayKind, id));
  }

  /// The others go on answering: asked again every so often, while the card
  /// is on the screen and the app is open.
  void _keepLooking() {
    final int every = kDailyLive.value;
    if (every <= 0 || sayId == null || !_on) return;
    _live ??= Timer.periodic(Duration(seconds: every), (timer) {
      if (++_looks > _mostLooks) return timer.cancel();
      if (!TickerMode.valuesOf(context).enabled) return;
      if (!(ModalRoute.isCurrentOf(context) ?? true)) return;
      if (WidgetsBinding.instance.lifecycleState case final AppLifecycleState s
          when s != AppLifecycleState.resumed) {
        return;
      }
      DailySays.again(DailySays.keyOf(sayKind, sayId!));
    });
  }

  void _look() {
    if (!mounted) return;
    final SayCounts? now = _now();
    if (now == others) return;
    setState(() => others = now);
    if (_said) _bringThem();
  }

  /// The reader has said: the place shuts, and the others come.
  void told() {
    _said = true;
    if (_still) {
      shut.value = 1;
    } else {
      shut.forward();
    }
    others = _now();
    _bringThem();
    _keepLooking();
    final int after = kDailyGoOn.value;
    if (after > 0) {
      _soon = Timer(Duration(seconds: after), () => onNext?.call());
    }
  }

  void _bringThem() {
    if (others == null || !come.isDismissed) return;
    if (_still || openedTold) {
      come.value = 1;
    } else {
      come.forward();
    }
  }
}

/// The button a place is locked in with: there from the start, and lit once
/// there is a place to lock in. Pressed, it draws itself in to a round arrow
/// on the right, under the same thumb, and what the card has to say comes in
/// beside it; on the last card nothing comes next, and it goes.
class DailyLock extends StatelessWidget {
  const DailyLock({
    super.key,
    required this.name,
    required this.label,
    required this.nextLabel,
    required this.ready,
    required this.locked,
    required this.onLock,
    required this.onNext,
    required this.beside,
    this.ink = const Color(0xFFF2F1EC),
    this.ground = const Color(0xFF0A0A0C),
    this.at,
  });

  /// What its keys are made of: `name-lock`, `name-next`.
  final String name;
  final String label, nextLabel;

  /// Whether there is a place to lock in.
  final bool ready;
  final bool locked;
  final VoidCallback onLock;
  final VoidCallback? onNext;

  /// The button's own colour, and its words'.
  final Color ink, ground;

  /// What stands beside the arrow once locked, given the room it leaves.
  final Widget beside;

  /// How far it is already, for a card that opens answered: no motion.
  final double? at;

  static const double tall = 54;
  static const double gap = 12;

  @override
  Widget build(BuildContext context) {
    final bool still = MediaQuery.disableAnimationsOf(context);
    final bool last = onNext == null;
    return LayoutBuilder(
      builder: (context, box) => TweenAnimationBuilder<double>(
        tween: Tween(begin: at ?? 0, end: locked ? 1 : 0),
        duration: Duration(milliseconds: still ? 0 : 520),
        curve: Curves.easeInOutCubicEmphasized,
        builder: (context, t, _) {
          final double told = ((t - .4) / .6).clamp(0, 1).toDouble();
          final double shown = last ? 1 - (t * 1.8).clamp(0, 1).toDouble() : 1;
          return Stack(
            children: [
              if (told > 0)
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  right: last ? 0 : tall + gap,
                  child: Opacity(
                    opacity: told,
                    child: IgnorePointer(ignoring: told < 1, child: beside),
                  ),
                ),
              if (shown > 0)
                Positioned(
                  right: 0,
                  bottom: 0,
                  height: tall,
                  width: tall + (box.maxWidth - tall) * (1 - t),
                  child: Opacity(opacity: shown, child: _face(context, t)),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _face(BuildContext context, double t) => Semantics(
    button: true,
    enabled: ready || locked,
    label: locked ? nextLabel : label,
    excludeSemantics: true,
    child: GestureDetector(
      key: ValueKey(locked ? '$name-next' : '$name-lock'),
      behavior: HitTestBehavior.opaque,
      onTap: locked
          ? onNext
          : ready
          ? onLock
          : null,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: ready || locked ? 1 : 0),
        duration: const Duration(milliseconds: 220),
        builder: (context, lit, _) => DecoratedBox(
          decoration: BoxDecoration(
            // Sunk into the card until there is a place to lock in: a veil
            // of the button's own colour took its words' contrast away.
            color: Color.lerp(ground.withValues(alpha: .16), ink, lit),
            borderRadius: BorderRadius.circular(tall / 2),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (t < .5)
                Opacity(
                  opacity: (1 - t * 2.4).clamp(0, 1),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        style: AppText.body(
                          size: 16.5,
                          weight: FontWeight.w700,
                          height: 1.15,
                          spacing: -.2,
                          color: Color.lerp(
                            ink.withValues(alpha: .78),
                            ground,
                            lit,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (t > .5)
                Opacity(
                  opacity: ((t - .5) * 2).clamp(0, 1),
                  child: CustomPaint(
                    size: const Size(20, 16),
                    painter: _Arrow(ground),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// An arrow to what comes next.
class _Arrow extends CustomPainter {
  const _Arrow(this.colour);

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final double mid = size.height / 2;
    canvas.drawPath(
      Path()
        ..moveTo(1, mid)
        ..lineTo(size.width - 1, mid)
        ..moveTo(size.width - 7.5, mid - 6.5)
        ..lineTo(size.width - 1, mid)
        ..lineTo(size.width - 7.5, mid + 6.5),
      Paint()
        ..color = colour
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_Arrow old) => old.colour != colour;
}

/// A dot of the crowd: its column, how high in it, and when it comes, 0 to 1.
typedef CrowdDot = ({int column, int row, double when});

/// Everybody else on a line, as dots piled where they stand. While they are
/// few each dot is one of them; once they are more than fit, the piles keep
/// their proportions.
@immutable
class Crowd {
  const Crowd._(this.piles);

  factory Crowd.of(
    SayCounts others, {
    required int columns,
    required int rows,
  }) {
    final List<double> raw = List.filled(columns, 0);
    final bool many = others.n > columns * rows ~/ 4;
    others.at.forEach((place, n) {
      final double x = place / 100 * (columns - 1);
      if (!many) {
        raw[x.round()] += n;
        return;
      }
      // A hundred places on fewer columns: shared out between the two each
      // falls between, or every other column would stand higher.
      final int left = x.floor();
      final double over = x - left;
      raw[left] += n * (1 - over);
      if (left + 1 < columns) raw[left + 1] += n * over;
    });
    List<double> piles = raw;
    if (many) {
      piles = [
        for (int i = 0; i < columns; i++)
          (raw[math.max(0, i - 1)] +
                  2 * raw[i] +
                  raw[math.min(columns - 1, i + 1)]) /
              4,
      ];
    }
    final double most = piles.fold(0, math.max);
    if (most <= rows && !many) {
      return Crowd._([for (final double v in piles) v.round()]);
    }
    final double by = most == 0 ? 0 : rows / most;
    return Crowd._([
      for (final double v in piles)
        v * by < .25 ? 0 : math.max(1, (v * by).round()),
    ]);
  }

  static const Crowd none = Crowd._([]);

  /// How many dots stand in each column.
  final List<int> piles;

  int pile(int column) =>
      column >= 0 && column < piles.length ? piles[column] : 0;

  /// The dots in the order they come: from beside column [from] outwards,
  /// and from the ground up, each a little off the beat of the last.
  Iterable<CrowdDot> dots(int from) sync* {
    final int wide = math.max(1, piles.length - 1);
    for (int c = 0; c < piles.length; c++) {
      final double far = (c - from).abs() / wide;
      for (int r = 0; r < piles[c]; r++) {
        final double odd = ((c * 37 + r * 61) % 17) / 17;
        yield (
          column: c,
          row: r,
          when: (far * .62 + r * .022 + odd * .1).clamp(0, 1).toDouble(),
        );
      }
    }
  }
}
