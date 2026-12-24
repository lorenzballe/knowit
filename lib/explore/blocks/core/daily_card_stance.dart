/// Something to have a view on (daily_card_block.dart, the kind `side`): a
/// claim, and a scale from one end to the other to stand anywhere on, the
/// middle too. Only then the best that can be said each way, the far side
/// first, and a question to leave with. The scale stays: who moves after
/// reading sees where they began.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../models/pill.dart';
import '../../../theme.dart';
import '../../explore_block.dart';
import 'daily_card_art.dart';
import 'daily_card_block.dart';

/// What the card says of itself, whatever the claim.
typedef StanceWords = ({
  String slide,
  List<String> places,
  String agree,
  String disagree,
  String before,
  String against,
  String ask,
});

class StanceCard extends StatefulWidget {
  const StanceCard({
    super.key,
    required this.host,
    required this.section,
    required this.item,
    required this.words,
  });

  final ExploreHost host;
  final ExploreSection section;
  final DailyItem item;
  final StanceWords words;

  @override
  State<StanceCard> createState() => _StanceCardState();
}

class _StanceCardState extends State<StanceCard> {
  /// Where the reader stands, -1 against to 1 for; null until they say.
  double? _at;

  /// Where they first let go: the reasons are read after it.
  double? _first;
  bool _far = false;

  Pill get _pill => widget.item.pill!;

  @override
  void initState() {
    super.initState();
    _recall();
  }

  @override
  void didUpdateWidget(StanceCard old) {
    super.didUpdateWidget(old);
    if (old.item.pill?.id != _pill.id) _recall();
  }

  void _recall() {
    final Answer? given = widget.host.app.answerFor(_pill.id);
    final double? at = switch (given?.response) {
      '0' => (given!.confidence ?? 50) / 100,
      '1' => -(given!.confidence ?? 50) / 100,
      _ => null,
    };
    _at = _first = at?.clamp(-1, 1).toDouble();
    _far = (_first ?? 0) > 0;
  }

  /// Which of the five words [at] is: the middle and the two ends are
  /// narrow, so that "completely" is only said by going all the way.
  static int _place(double at) => switch (at) {
    < -.8 => 0,
    < -.16 => 1,
    <= .16 => 2,
    <= .8 => 3,
    _ => 4,
  };

  void _move(double at) {
    final double to = at.clamp(-1, 1);
    if (_at == null || _place(_at!) != _place(to)) {
      HapticFeedback.selectionClick();
    }
    setState(() => _at = to);
  }

  void _settle() {
    final double? at = _at;
    if (at == null) return;
    final double? first = _first;
    if (first == null) {
      HapticFeedback.mediumImpact();
      setState(() {
        _first = at;
        _far = at > 0;
      });
      widget.host.lean(_pill, at >= 0 ? 0 : 1, (at.abs() * 100).round());
      return;
    }
    widget.host.note(widget.section, 'stance moved', {
      'pill_id': _pill.id,
      'from': (first * 100).round(),
      'to': (at * 100).round(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final DailyItem item = widget.item;
    final Color no = item.colour('left', const Color(0xFF5B8CFF));
    final Color yes = item.colour('right', const Color(0xFFFFB23E));
    final double? at = _at;
    final Color tone = at == null ? Colors.white : stanceTone(at, no, yes);
    final bool still = MediaQuery.disableAnimationsOf(context);
    final sides = item.sides;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DailyTitle(
            item.text('question')!,
            size: kDailyTitle.value.toDouble() + 6,
          ),
          const SizedBox(height: 26),
          SizedBox(
            width: double.infinity,
            child: AnimatedSwitcher(
              duration: Duration(milliseconds: still ? 0 : 160),
              child: Text(
                at == null
                    ? widget.words.slide
                    : widget.words.places[_place(at)],
                key: ValueKey(at == null ? -1 : _place(at)),
                textAlign: TextAlign.center,
                style: AppText.body(
                  size: 17,
                  weight: FontWeight.w600,
                  color: at == null ? const Color(0xB3FFFFFF) : tone,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          _Scale(
            at: at,
            first: _first,
            no: no,
            yes: yes,
            says: (double to) =>
                widget.words.places[_place(to.clamp(-1, 1).toDouble())],
            onMove: _move,
            onSettle: _settle,
          ),
          Row(
            children: [
              for (final (int i, String word) in [
                widget.words.disagree,
                widget.words.agree,
              ].indexed)
                Expanded(
                  child: Text(
                    word,
                    textAlign: i == 0 ? TextAlign.start : TextAlign.end,
                    style: AppText.body(
                      size: 14,
                      weight: FontWeight.w600,
                      color: i == 0 ? no : yes,
                    ),
                  ),
                ),
            ],
          ),
          _Grow(
            still: still,
            child: _first == null
                ? const SizedBox(width: double.infinity)
                : TweenAnimationBuilder<double>(
                    tween: Tween(begin: still ? 1 : 0, end: 1),
                    duration: const Duration(milliseconds: 700),
                    curve: const Interval(.3, 1, curve: Curves.easeOut),
                    builder: (context, t, child) =>
                        Opacity(opacity: t, child: child),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 12),
                        // The far side first: it is the one worth hearing.
                        for (final int i in _far ? const [1, 0] : const [0, 1])
                          _Reason(
                            label: i == 0
                                ? widget.words.before
                                : widget.words.against,
                            colour: i == 0 ? yes : no,
                            title: sides[i].title,
                            text: sides[i].text,
                          ),
                        if (item.text('ask') case final String ask) ...[
                          const SizedBox(height: 34),
                          Text(
                            widget.words.ask,
                            style: AppText.body(
                              size: 14,
                              weight: FontWeight.w600,
                              color: const Color(0x99FFFFFF),
                            ),
                          ),
                          const SizedBox(height: 8),
                          DailyTitle(ask, size: 24),
                        ],
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// The colour of standing at [at]: one end's, the other's, pale between.
Color stanceTone(double at, Color no, Color yes) => Color.lerp(
  const Color(0xFFF2F1EC),
  at < 0 ? no : yes,
  Curves.easeOut.transform(at.abs().clamp(0, 1)),
)!;

class _Reason extends StatelessWidget {
  const _Reason({
    required this.label,
    required this.colour,
    required this.title,
    required this.text,
  });

  final String label, title, text;
  final Color colour;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 28),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppText.body(size: 14, weight: FontWeight.w700, color: colour),
        ),
        const SizedBox(height: 7),
        DailyTitle(title, size: 24),
        const SizedBox(height: 9),
        Text(
          text,
          style: AppText.body(
            size: 17,
            weight: FontWeight.w400,
            height: 1.5,
            color: const Color(0xDBFFFFFF),
          ),
        ),
      ],
    ),
  );
}

/// The scale: fine marks that rise and light where the finger is.
class _Scale extends StatelessWidget {
  const _Scale({
    required this.at,
    required this.first,
    required this.no,
    required this.yes,
    required this.says,
    required this.onMove,
    required this.onSettle,
  });

  final double? at, first;
  final Color no, yes;
  final String Function(double at) says;
  final ValueChanged<double> onMove;
  final VoidCallback onSettle;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      double from(Offset p) =>
          (p.dx - ScalePainter.knob) /
              (box.maxWidth - 2 * ScalePainter.knob) *
              2 -
          1;
      return Semantics(
        slider: true,
        value: says(at ?? 0),
        increasedValue: says((at ?? 0) + .4),
        decreasedValue: says((at ?? 0) - .4),
        onIncrease: () {
          onMove((at ?? 0) + .4);
          onSettle();
        },
        onDecrease: () {
          onMove((at ?? 0) - .4);
          onSettle();
        },
        child: GestureDetector(
          key: const ValueKey('stance-scale'),
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) {
            onMove(from(d.localPosition));
            onSettle();
          },
          onHorizontalDragStart: (d) => onMove(from(d.localPosition)),
          onHorizontalDragUpdate: (d) => onMove(from(d.localPosition)),
          onHorizontalDragEnd: (_) => onSettle(),
          child: SizedBox(
            height: 108,
            width: double.infinity,
            child: at != null
                ? CustomPaint(painter: ScalePainter(at!, first, no, yes))
                // Not touched yet: it leans a little each way, to be taken.
                : Living(
                    period: const Duration(milliseconds: 4200),
                    builder: (context, t) => CustomPaint(
                      painter: ScalePainter(
                        .16 * math.sin(2 * math.pi * t),
                        null,
                        no,
                        yes,
                      ),
                    ),
                  ),
          ),
        ),
      );
    },
  );
}

class ScalePainter extends CustomPainter {
  const ScalePainter(this.at, this.first, this.no, this.yes);

  final double at;
  final double? first;
  final Color no, yes;

  static const double knob = 22;
  static const int marks = 49;

  @override
  void paint(Canvas canvas, Size size) {
    final double wide = size.width - 2 * knob;
    final double mid = size.height / 2;
    double x(double v) => knob + (v + 1) / 2 * wide;
    final double here = x(at);
    final Color tone = stanceTone(at, no, yes);
    // The light it throws on the page.
    canvas.drawCircle(
      Offset(here, mid),
      150,
      Paint()
        ..shader = RadialGradient(
          colors: [
            tone.withValues(alpha: .1 + .22 * at.abs()),
            tone.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: Offset(here, mid), radius: 150)),
    );
    final Paint line = Paint()
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < marks; i++) {
      final double v = i / (marks - 1) * 2 - 1;
      final double off = (x(v) - here) / 46;
      final double near = math.exp(-off * off);
      final double half = 7 + 25 * near;
      line.color = stanceTone(v, no, yes).withValues(alpha: .34 + .66 * near);
      canvas.drawLine(Offset(x(v), mid - half), Offset(x(v), mid + half), line);
    }
    if (first case final double began when (began - at).abs() > .06) {
      canvas.drawCircle(
        Offset(x(began), mid),
        knob * .62,
        Paint()..color = Colors.black,
      );
      canvas.drawCircle(
        Offset(x(began), mid),
        knob * .34,
        Paint()..color = stanceTone(began, no, yes),
      );
    }
    canvas
      ..drawCircle(
        Offset(here, mid + 3),
        knob,
        Paint()
          ..color = const Color(0x99000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      )
      ..drawCircle(Offset(here, mid), knob, Paint()..color = Colors.white);
    // Which way it goes.
    final Paint arrow = Paint()
      ..color = const Color(0xFF0A0A0C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final int way in const [-1, 1]) {
      canvas.drawPath(
        Path()
          ..moveTo(here + way * 5, mid - 5)
          ..lineTo(here + way * 10, mid)
          ..lineTo(here + way * 5, mid + 5),
        arrow,
      );
    }
  }

  @override
  bool shouldRepaint(ScalePainter old) =>
      old.at != at || old.first != first || old.no != no || old.yes != yes;
}

/// Its child, growing into its place; at once for a reader who asked for
/// less motion.
class _Grow extends StatelessWidget {
  const _Grow({required this.still, required this.child});

  final bool still;
  final Widget child;

  @override
  Widget build(BuildContext context) => still
      ? child
      : AnimatedSize(
          duration: const Duration(milliseconds: 520),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: child,
        );
}
