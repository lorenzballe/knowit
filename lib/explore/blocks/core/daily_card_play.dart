/// Take a guess, the thing of the day that is played where it stands
/// (daily_card_block.dart): a bar to pull to a number between two ends, and
/// a button to lock it in. The answer is told on the card itself, with what
/// everybody else guessed as dots in the bar and how many the reader was
/// closer than; an arrow brings the next one in (daily_card_line.dart), and
/// no page opens. What was guessed stays guessed ([DailyPlayed]).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../../../remote/knobs.dart';
import '../../../remote/remote.dart' show RemoteContext;
import '../../../state/daily_played.dart';
import '../../../sync/daily_says.dart';
import '../../../theme.dart';
import '../../explore_block.dart';
import 'daily_card_art.dart' show Living;
import 'daily_card_block.dart';
import 'daily_card_line.dart';
import 'daily_card_rows.dart' show DailyHeadline;

export '../../../state/daily_played.dart' show DailyPlayed;

/// How many estimates a day has.
const RemoteNumber kDailyGuesses = RemoteNumber(
  'daily.guesses',
  fallback: 4,
  min: 1,
  max: 8,
);

/// How tall an estimate stands, in points.
const RemoteNumber kDailyGuess = RemoteNumber(
  'daily.guess',
  fallback: 366,
  min: 330,
  max: 460,
);

/// What the cards say of themselves; `{n}` is where a number goes.
typedef GuessWords = ({
  String slide,
  String lock,
  String said,
  String away,
  String exact,
  String closer,
  String first,
  String next,
});

double _more(BuildContext context) =>
    1 + (MediaQuery.textScalerOf(context).scale(16) / 16 - 1).clamp(0, 1) * .7;

/// The row the cards are dealt in, once it is known what was played before.
class PlayRow extends StatefulWidget {
  const PlayRow({
    super.key,
    required this.height,
    required this.items,
    required this.resume,
    required this.itemBuilder,
  });

  final RemoteNumber height;
  final List<DailyItem> items;
  final bool resume;
  final Widget Function(DailyItem item, VoidCallback? next) itemBuilder;

  @override
  State<PlayRow> createState() => _PlayRowState();
}

class _PlayRowState extends State<PlayRow> {
  @override
  void initState() {
    super.initState();
    DailySays.resend();
    if (!DailyPlayed.known) {
      DailyPlayed.load().then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final double tall = widget.height.value * _more(context) + 4;
    if (!DailyPlayed.known) return SizedBox(height: tall);
    return DealtRow(
      height: tall,
      count: widget.items.length,
      resume: widget.resume,
      done: (i) => DailyPlayed.of(widget.items[i].id) != null,
      itemBuilder: (context, i, next) =>
          widget.itemBuilder(widget.items[i], next),
    );
  }
}

class GuessCard extends StatefulWidget {
  const GuessCard({
    super.key,
    required this.host,
    required this.section,
    required this.item,
    required this.words,
    required this.onNext,
  });

  final ExploreHost host;
  final ExploreSection section;
  final DailyItem item;
  final GuessWords words;
  final VoidCallback? onNext;

  @override
  State<GuessCard> createState() => _GuessCardState();
}

class _GuessCardState extends State<GuessCard>
    with TickerProviderStateMixin, ToldByOthers {
  /// Where the bar has been pulled to, before it is locked.
  double? _at;

  DailyItem get _item => widget.item;
  double get _low => _item.number('low') ?? 0;
  double get _high => _item.number('high') ?? 100;
  double get _true => _item.number('value')!;
  double get _step => _item.number('step') ?? 1;

  double? get _said => DailyPlayed.of(_item.id)?.toDouble();

  @override
  String get sayKind => 'guess';
  @override
  String? get sayId => _item.sayId;
  @override
  int? get me => switch (_said) {
    final double said => (_part(said) * 100).round(),
    null => null,
  };
  @override
  VoidCallback? get onNext => widget.onNext;
  @override
  RemoteContext get here => widget.host.app.remoteHere;

  double _part(double value) =>
      ((value - _low) / (_high - _low)).clamp(0, 1).toDouble();

  double _value(double part) {
    final double raw = _low + part.clamp(0, 1) * (_high - _low);
    return ((raw / _step).round() * _step).clamp(_low, _high).toDouble();
  }

  /// The unit: a sign stands by the figure, a word after it and smaller.
  String get _unit => _item.text('unit') ?? '';
  bool get _word => _unit.length > 1;

  String _say(double value) => '${_count(value)}${_word ? ' ' : ''}$_unit';

  /// The bare number; how far off is one too, since points are not percent.
  String _count(double value) => NumberFormat.decimalPattern(
    Localizations.localeOf(context).toLanguageTag(),
  ).format(value == value.roundToDouble() ? value.round() : value);

  void _move(double part) {
    final double to = _value(part);
    if (to == _at) return;
    HapticFeedback.selectionClick();
    setState(() => _at = to);
  }

  void _lifted() {
    if (!kDailyConfirm.on(here)) _lock();
  }

  void _lock() {
    final double? at = _at;
    if (at == null || _said != null) return;
    HapticFeedback.mediumImpact();
    DailyPlayed.keep(_item.id, at);
    if (sayId case final String id) DailySays.say(sayKind, id, me!);
    setState(told);
    widget.host.note(widget.section, 'daily played', {
      'kind': 'estimate',
      'item': _item.id,
      'guess': at,
      'value': _true,
    });
  }

  @override
  Widget build(BuildContext context) {
    final Color ground = _item.colour('colour', const Color(0xFF2047F5));
    final bool light = ground.computeLuminance() > .27;
    final Color ink = light ? const Color(0xFF0A0A0C) : Colors.white;
    final double? said = _said;
    final bool still = MediaQuery.disableAnimationsOf(context);
    final double shown = said != null ? _true : _at ?? _value(.5);
    final double more = _more(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: ground,
        borderRadius: BorderRadius.circular(28),
      ),
      child: TweenAnimationBuilder<double>(
        // Under the finger it follows at once; the answer takes its time.
        tween: Tween(end: shown),
        duration: Duration(milliseconds: said == null || still ? 0 : 1100),
        curve: Curves.easeInOutCubic,
        builder: (context, value, _) => AnimatedBuilder(
          animation: Listenable.merge([shut, come]),
          builder: (context, _) {
            // The answer needs more room under the bar than the button: the
            // number gives up the air it stood in.
            final double t = Curves.easeInOutCubic.transform(shut.value);
            final double air = (_told - _lockRoom) * more * (1 - t);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      kDailyPad,
                      22,
                      kDailyPad,
                      0,
                    ),
                    child: DailyHeadline(
                      text: _item.text('question')!,
                      min: 16,
                      max: 25,
                      height: 1.1,
                      low: false,
                      color: ink,
                    ),
                  ),
                ),
                SizedBox(height: 4 + air * .45),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: kDailyPad),
                  child: _number(
                    value,
                    ink,
                    more,
                    waits: said == null && _at == null,
                  ),
                ),
                SizedBox(height: 6 + air * .55),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: kDailyPad),
                  child: _Bar(
                    part: _part(value),
                    guess: said == null ? null : _part(said),
                    touched: said != null || _at != null,
                    ink: ink,
                    ground: ground,
                    others: others,
                    come: come.value,
                    says: (part) => _say(_value(part)),
                    onMove: said == null ? _move : null,
                    onLift: _lifted,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    kDailyPad,
                    7,
                    kDailyPad,
                    0,
                  ),
                  child: _under(said, ink, more),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    kDailyPad,
                    9,
                    kDailyPad,
                    kDailyPad,
                  ),
                  child: SizedBox(
                    height: (_lockRoom + (_told - _lockRoom) * t) * more,
                    child: DailyLock(
                      name: 'guess',
                      label: widget.words.lock,
                      nextLabel: widget.words.next,
                      ready: _at != null,
                      locked: said != null,
                      at: openedTold ? 1 : null,
                      ink: light ? ink : const Color(0xFFF2F1EC),
                      ground: light
                          ? const Color(0xFFF2F1EC)
                          : const Color(0xFF0A0A0C),
                      onLock: _lock,
                      onNext: widget.onNext,
                      beside: _answer(ink),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// How tall the foot stands with the button, and with the answer in it.
  static const double _lockRoom = DailyLock.tall;
  static const double _told = 84;

  Widget _number(double value, Color ink, double more, {required bool waits}) =>
      ExcludeSemantics(
        child: SizedBox(
          height: 78 * more,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: _count(value == _true ? _true : _value(_part(value))),
                  ),
                  TextSpan(
                    text: _word ? '  $_unit' : _unit,
                    style: _word
                        ? TextStyle(fontSize: 30 * more, letterSpacing: -.8)
                        : null,
                  ),
                ],
              ),
              textScaler: TextScaler.noScaling,
              style: AppText.display(
                size: 80 * more,
                weight: FontWeight.w600,
                height: 1,
                spacing: -4,
                color: ink.withValues(alpha: waits ? .56 : 1),
              ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
            ),
          ),
        ),
      );

  /// Under the bar: its two ends, with what to do between them; and once
  /// told, what was guessed and how far it was.
  Widget _under(double? said, Color ink, double more) {
    final double off = said == null ? 0 : (said - _true).abs();
    final bool near = off <= (_high - _low) * .015;
    return SizedBox(
      height: 20 * more,
      child: AnimatedSwitcher(
        duration: Duration(
          milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 320,
        ),
        layoutBuilder: (now, before) => Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [...before, ?now],
        ),
        child: said == null
            ? Row(
                key: const ValueKey('ends'),
                children: [
                  Text(_word ? _count(_low) : _say(_low), style: _small(ink)),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: AnimatedOpacity(
                        opacity: _at == null ? 1 : 0,
                        duration: const Duration(milliseconds: 180),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            widget.words.slide,
                            style: AppText.body(
                              size: 15,
                              weight: FontWeight.w600,
                              color: ink.withValues(alpha: .92),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Text(_word ? _count(_high) : _say(_high), style: _small(ink)),
                ],
              )
            : FittedBox(
                key: const ValueKey('said'),
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  '${widget.words.said.replaceFirst('{n}', _say(said))} · '
                  '${near ? widget.words.exact : widget.words.away.replaceFirst('{n}', _count(off))}',
                  maxLines: 1,
                  style: AppText.body(
                    size: 15,
                    weight: FontWeight.w600,
                    color: ink.withValues(alpha: .92),
                  ),
                ),
              ),
      ),
    );
  }

  /// Beside the arrow: how the reader did among everybody, then why the
  /// answer is what it is.
  Widget _answer(Color ink) {
    final String? among = _among();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (among != null) ...[
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              among,
              key: const ValueKey('guess-among'),
              maxLines: 1,
              style: AppText.body(
                size: 17,
                weight: FontWeight.w700,
                spacing: -.2,
                color: ink,
              ),
            ),
          ),
          const SizedBox(height: 3),
        ],
        Expanded(
          child: DailyHeadline(
            text: _item.text('line')!,
            min: 12.5,
            max: 16,
            height: 1.32,
            low: false,
            plain: true,
            color: ink.withValues(alpha: .94),
          ),
        ),
      ],
    );
  }

  /// "Closer than 62% of people", or that the reader is early; null when it
  /// is not known, or when hardly anybody was further off.
  String? _among() {
    final SayCounts? others = this.others;
    if (others == null) return null;
    if (!enough) return widget.words.first;
    final double truth = _part(_true) * 100;
    final double mine = (me! - truth).abs();
    final double closer = others.share((p) => (p - truth).abs() > mine);
    // Hardly anybody further off: it is not said, there is nothing in it.
    if (closer < .1) return null;
    return widget.words.closer.replaceFirst('{n}', percentOf(context, closer));
  }

  static TextStyle _small(Color ink) => AppText.body(
    size: 14,
    weight: FontWeight.w600,
    color: ink.withValues(alpha: .7),
  );
}

/// The bar: full to where it has been pulled, and once the answer is told,
/// full to the answer, with everybody's guesses piled in it and the reader's
/// own over them.
class _Bar extends StatelessWidget {
  const _Bar({
    required this.part,
    required this.guess,
    required this.touched,
    required this.ink,
    required this.ground,
    required this.others,
    required this.come,
    required this.says,
    required this.onMove,
    required this.onLift,
  });

  final double part;
  final double? guess;
  final bool touched;
  final Color ink, ground;
  final SayCounts? others;
  final double come;
  final String Function(double part) says;
  final ValueChanged<double>? onMove;
  final VoidCallback onLift;

  static const double tall = 52;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      double from(Offset p) => (p.dx / box.maxWidth).clamp(0, 1).toDouble();
      final ValueChanged<double>? move = onMove;
      final Crowd crowd = others == null || guess == null
          ? Crowd.none
          : Crowd.of(
              others!,
              columns: _BarPainter.columns(box.maxWidth),
              rows: _BarPainter.rows,
            );
      Widget drawn(double at) => CustomPaint(
        size: const Size(double.infinity, tall),
        painter: _BarPainter(at, guess, ink, ground, crowd, come),
      );
      return Semantics(
        slider: true,
        value: says(part),
        increasedValue: says((part + .05).clamp(0, 1)),
        decreasedValue: says((part - .05).clamp(0, 1)),
        onIncrease: move == null
            ? null
            : () {
                move(part + .05);
                onLift();
              },
        onDecrease: move == null
            ? null
            : () {
                move(part - .05);
                onLift();
              },
        child: GestureDetector(
          key: const ValueKey('guess-bar'),
          behavior: HitTestBehavior.opaque,
          onTapUp: move == null
              ? null
              : (d) {
                  move(from(d.localPosition));
                  onLift();
                },
          onHorizontalDragStart: move == null
              ? null
              : (d) => move(from(d.localPosition)),
          onHorizontalDragUpdate: move == null
              ? null
              : (d) => move(from(d.localPosition)),
          onHorizontalDragEnd: move == null ? null : (_) => onLift(),
          child: SizedBox(
            height: tall,
            width: double.infinity,
            child: touched
                ? drawn(part)
                // Not touched yet: it breathes, to be taken.
                : Living(
                    period: const Duration(milliseconds: 3800),
                    builder: (context, t) =>
                        drawn(part + .035 * math.sin(2 * math.pi * t)),
                  ),
          ),
        ),
      );
    },
  );
}

class _BarPainter extends CustomPainter {
  const _BarPainter(
    this.part,
    this.guess,
    this.ink,
    this.ground,
    this.crowd,
    this.come,
  );

  final double part;
  final double? guess;
  final Color ink, ground;
  final Crowd crowd;
  final double come;

  static const double _pitch = 6.2;
  static const double _dot = 2.4;
  static const double _side = 11;
  static const double _me = 8;

  static int columns(double wide) =>
      math.max(9, ((wide - 2 * _side) / _pitch).round() + 1);
  static const int rows = 5;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect rail = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(18),
    );
    canvas
      ..save()
      ..clipRRect(rail)
      ..drawRect(
        Offset.zero & size,
        Paint()..color = ink.withValues(alpha: .2),
      );
    final double here = (size.width * part).clamp(6.0, size.width);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, here, size.height),
      Paint()..color = ink,
    );
    if (guess case final double at) {
      final double wide = size.width - 2 * _side;
      final int count = crowd.piles.length;
      final int mine = count < 2 ? 0 : (at * (count - 1)).round();
      if (count > 1 && come > 0) {
        final Paint dot = Paint();
        for (final CrowdDot d in crowd.dots(mine)) {
          final double t = ((come - d.when * .6) / .4).clamp(0, 1).toDouble();
          if (t <= 0) continue;
          final double x = _side + d.column / (count - 1) * wide;
          final double y = size.height - 8 - _dot - d.row * _pitch;
          dot.color = (x < here ? ground : ink).withValues(
            alpha: .9 * math.min(1, t * 2.5),
          );
          canvas.drawCircle(
            Offset(x, -6 + (y + 6) * Curves.easeOutBack.transform(t)),
            _dot,
            dot,
          );
        }
      }
      final int under = [
        crowd.pile(mine - 1),
        crowd.pile(mine),
        crowd.pile(mine + 1),
      ].reduce(math.max);
      final double lifted = Curves.easeInOut.transform(
        ((come - .1) / .55).clamp(0, 1),
      );
      final double x = _side + at * wide;
      final double y =
          size.height / 2 +
          (math.max(_me + 5, size.height - 8 - _me - under * _pitch - 2) -
                  size.height / 2) *
              (under == 0 ? 0 : lifted);
      final Color on = x < here ? ground : ink;
      final Color off = x < here ? ink : ground;
      canvas
        ..drawCircle(Offset(x, y), _me + 3, Paint()..color = off)
        ..drawCircle(Offset(x, y), _me, Paint()..color = on);
    } else if (here > 24) {
      // What to pull it by.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(here - 13, size.height / 2 - 12, 4, 24),
          const Radius.circular(2),
        ),
        Paint()..color = ground,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.part != part ||
      old.guess != guess ||
      old.ink != ink ||
      old.crowd != crowd ||
      old.come != come;
}
