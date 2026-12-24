/// Take a guess, the thing of the day that is played where it stands
/// (daily_card_block.dart): a bar to pull to a number between two ends.
/// Cards in a row; the answer is told on the card itself, and no page opens.
/// What was guessed stays guessed ([DailyPlayed]).
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../remote/knobs.dart';
import '../../../theme.dart';
import '../../../widgets/explore/parts.dart';
import '../../explore_block.dart';
import 'daily_card_art.dart';
import 'daily_card_block.dart';
import 'daily_card_rows.dart' show DailyHeadline;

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
  fallback: 332,
  min: 310,
  max: 440,
);

/// What the cards say of themselves; `{n}` is where a number goes.
typedef GuessWords = ({
  String slide,
  String lock,
  String said,
  String away,
  String exact,
});

/// What the reader guessed, by the item's name. On this phone only.
class DailyPlayed {
  DailyPlayed._();

  static const String _key = 'daily.played';
  static const int _most = 200;
  static Map<String, num>? _all;

  static Future<void> load() async {
    if (_all != null) return;
    final Map<String, num> read = {};
    try {
      final SharedPreferences kept = await SharedPreferences.getInstance();
      final Object? raw = jsonDecode(kept.getString(_key) ?? '{}');
      if (raw is Map) {
        for (final MapEntry(:key, :value) in raw.entries) {
          if (key is String && value is num) read[key] = value;
        }
      }
    } catch (_) {
      // Nothing kept, or nothing readable: played afresh.
    }
    _all ??= read;
  }

  static num? of(String id) => _all?[id];

  static Future<void> keep(String id, num what) async {
    final Map<String, num> all = _all ??= {};
    all[id] = what;
    while (all.length > _most) {
      all.remove(all.keys.first);
    }
    final SharedPreferences kept = await SharedPreferences.getInstance();
    await kept.setString(_key, jsonEncode(all));
  }

  @visibleForTesting
  static void reset() => _all = null;
}

double _more(BuildContext context) =>
    1 + (MediaQuery.textScalerOf(context).scale(16) / 16 - 1).clamp(0, 1) * .7;

double _wide(BuildContext context) =>
    math.min(420, MediaQuery.sizeOf(context).width - 56);

/// The row the cards are dealt in.
class PlayRow extends StatefulWidget {
  const PlayRow({
    super.key,
    required this.height,
    required this.items,
    required this.itemBuilder,
  });

  final RemoteNumber height;
  final List<DailyItem> items;
  final Widget Function(DailyItem item) itemBuilder;

  @override
  State<PlayRow> createState() => _PlayRowState();
}

class _PlayRowState extends State<PlayRow> {
  @override
  void initState() {
    super.initState();
    DailyPlayed.load().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) => SideRow(
    height: widget.height.value * _more(context) + 4,
    gap: 12,
    count: widget.items.length,
    itemBuilder: (context, i) => SizedBox(
      width: _wide(context),
      child: widget.itemBuilder(widget.items[i]),
    ),
  );
}

class GuessCard extends StatefulWidget {
  const GuessCard({
    super.key,
    required this.host,
    required this.section,
    required this.item,
    required this.words,
  });

  final ExploreHost host;
  final ExploreSection section;
  final DailyItem item;
  final GuessWords words;

  @override
  State<GuessCard> createState() => _GuessCardState();
}

class _GuessCardState extends State<GuessCard> {
  /// Where the bar has been pulled to, before it is locked.
  double? _at;

  DailyItem get _item => widget.item;
  double get _low => _item.number('low') ?? 0;
  double get _high => _item.number('high') ?? 100;
  double get _true => _item.number('value')!;
  double get _step => _item.number('step') ?? 1;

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

  void _lock() {
    final double? at = _at;
    if (at == null) return;
    HapticFeedback.mediumImpact();
    DailyPlayed.keep(_item.id, at);
    setState(() {});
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
    final Color ink = ground.computeLuminance() > .26
        ? const Color(0xFF0A0A0C)
        : Colors.white;
    final double? said = DailyPlayed.of(_item.id)?.toDouble();
    final bool still = MediaQuery.disableAnimationsOf(context);
    final double shown = said != null ? _true : _at ?? _value(.5);
    final double off = said == null ? 0 : (said - _true).abs();
    final bool near = off <= (_high - _low) * .015;
    return Container(
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(
        color: ground,
        borderRadius: BorderRadius.circular(28),
      ),
      child: TweenAnimationBuilder<double>(
        // Under the finger it follows at once; the answer takes its time.
        tween: Tween(end: shown),
        duration: Duration(milliseconds: said == null || still ? 0 : 1100),
        curve: Curves.easeInOutCubic,
        builder: (context, value, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: DailyHeadline(
                text: _item.text('question')!,
                min: 16,
                max: 25,
                height: 1.1,
                low: false,
                color: ink,
              ),
            ),
            const SizedBox(height: 6),
            ExcludeSemantics(
              child: SizedBox(
                height: 78 * _more(context),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: _count(
                            value == _true ? _true : _value(_part(value)),
                          ),
                        ),
                        TextSpan(
                          text: _word ? '  $_unit' : _unit,
                          style: _word
                              ? TextStyle(
                                  fontSize: 30 * _more(context),
                                  letterSpacing: -.8,
                                )
                              : null,
                        ),
                      ],
                    ),
                    textScaler: TextScaler.noScaling,
                    style:
                        AppText.display(
                          size: 80 * _more(context),
                          weight: FontWeight.w600,
                          height: 1,
                          spacing: -4,
                          color: ink.withValues(
                            alpha: said == null && _at == null ? .38 : 1,
                          ),
                        ).copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            _Bar(
              part: _part(value),
              guess: said == null ? null : _part(said),
              touched: said != null || _at != null,
              ink: ink,
              ground: ground,
              says: (part) => _say(_value(part)),
              onMove: said == null ? _move : null,
            ),
            const SizedBox(height: 7),
            SizedBox(
              height: 88 * _more(context),
              child: AnimatedSwitcher(
                duration: Duration(milliseconds: still ? 0 : 420),
                layoutBuilder: (now, before) =>
                    Stack(fit: StackFit.expand, children: [...before, ?now]),
                child: said != null
                    ? Column(
                        key: const ValueKey('told'),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${widget.words.said.replaceFirst('{n}', _say(said))} · '
                            '${near ? widget.words.exact : widget.words.away.replaceFirst('{n}', _count(off))}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(
                              size: 16,
                              weight: FontWeight.w700,
                              color: ink,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Expanded(
                            child: DailyHeadline(
                              text: _item.text('line')!,
                              min: 12.5,
                              max: 16,
                              height: 1.35,
                              low: false,
                              plain: true,
                              color: ink.withValues(alpha: .94),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        key: const ValueKey('asked'),
                        children: [
                          Row(
                            children: [
                              Text(
                                _word ? _count(_low) : _say(_low),
                                style: _small(ink),
                              ),
                              const Spacer(),
                              Text(
                                _word ? _count(_high) : _say(_high),
                                style: _small(ink),
                              ),
                            ],
                          ),
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: SizedBox(
                                height: 54 * _more(context),
                                width: double.infinity,
                                child: _at == null
                                    ? Center(
                                        child: Text(
                                          widget.words.slide,
                                          textAlign: TextAlign.center,
                                          style: AppText.body(
                                            size: 16,
                                            weight: FontWeight.w600,
                                            color: ink.withValues(alpha: .8),
                                          ),
                                        ),
                                      )
                                    : DailyButton(
                                        widget.words.lock,
                                        key: const ValueKey('guess-lock'),
                                        onTap: _lock,
                                      ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static TextStyle _small(Color ink) => AppText.body(
    size: 13,
    weight: FontWeight.w600,
    color: ink.withValues(alpha: .7),
  );
}

/// The bar: full to where it has been pulled, and once the answer is told,
/// full to the answer, with a line where the guess was.
class _Bar extends StatelessWidget {
  const _Bar({
    required this.part,
    required this.guess,
    required this.touched,
    required this.ink,
    required this.ground,
    required this.says,
    required this.onMove,
  });

  final double part;
  final double? guess;
  final bool touched;
  final Color ink, ground;
  final String Function(double part) says;
  final ValueChanged<double>? onMove;

  static const double tall = 52;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      double from(Offset p) => (p.dx / box.maxWidth).clamp(0, 1).toDouble();
      final ValueChanged<double>? move = onMove;
      Widget drawn(double at) => CustomPaint(
        size: const Size(double.infinity, tall),
        painter: _BarPainter(at, guess, ink, ground),
      );
      return Semantics(
        slider: true,
        value: says(part),
        increasedValue: says((part + .05).clamp(0, 1)),
        decreasedValue: says((part - .05).clamp(0, 1)),
        onIncrease: move == null ? null : () => move(part + .05),
        onDecrease: move == null ? null : () => move(part - .05),
        child: GestureDetector(
          key: const ValueKey('guess-bar'),
          behavior: HitTestBehavior.opaque,
          onTapUp: move == null ? null : (d) => move(from(d.localPosition)),
          onHorizontalDragStart: move == null
              ? null
              : (d) => move(from(d.localPosition)),
          onHorizontalDragUpdate: move == null
              ? null
              : (d) => move(from(d.localPosition)),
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
  const _BarPainter(this.part, this.guess, this.ink, this.ground);

  final double part;
  final double? guess;
  final Color ink, ground;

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
      final double x = (size.width * at).clamp(5.0, size.width - 5);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x, size.height / 2),
            width: 4,
            height: size.height - 20,
          ),
          const Radius.circular(2),
        ),
        Paint()..color = x < here ? ground : ink,
      );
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
      old.part != part || old.guess != guess || old.ink != ink;
}
