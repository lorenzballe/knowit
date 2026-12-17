import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../sync/crowd.dart';
import '../theme.dart';

/// What the crowd did with a card, as the back of the card shows it once
/// the reader has answered: the stats, the card, and what the reader said,
/// so their own choice can be picked out among everybody's.
@immutable
class CrowdShown {
  const CrowdShown({
    required this.pill,
    required this.stats,
    required this.response,
    required this.least,
  });

  final Pill pill;
  final CrowdStats stats;

  /// The reader's own answer, as the card keeps it.
  final String response;

  /// The fewest answers the breakdown is shown from (CardCrowd.least).
  final int least;

  /// For [pill] now: what CardCrowd knows, or null when there is nothing
  /// to show — the switches off, nothing counted, or under the line with
  /// "too few" not to be said.
  static CrowdShown? of(Pill pill, String? response) {
    if (response == null) return null;
    final CardCrowd crowd = CardCrowd.instance;
    final CrowdStats? stats = crowd.of(pill);
    if (stats == null || stats.n <= 0) return null;
    final CrowdShown shown = CrowdShown(
      pill: pill,
      stats: stats,
      response: response,
      least: crowd.least(stats.scope),
    );
    if (!shown.enough && !crowd.saysFew) return null;
    return shown;
  }

  CrowdKind? get kind => crowdKindOf(pill);

  /// Whether enough answered for the breakdown, and there is one.
  bool get enough {
    if (stats.n < least) return false;
    return switch (kind) {
      CrowdKind.pick => stats.hasPicks || stats.right != null,
      CrowdKind.side => stats.hasPicks,
      CrowdKind.number =>
        stats.hasPlaces || stats.hasShares || stats.right != null,
      null => false,
    };
  }

  /// The option or side the reader took.
  int? get picked => int.tryParse(response);

  /// The number the reader gave.
  num? get given => TypeNumber.parse(response);

  /// The card's own answer, on a number.
  num? get answer => switch (pill.challenge) {
    TypeNumber(:final answer) => answer,
    Estimate(:final answer) => answer,
    _ => null,
  };

  String get unit => switch (pill.challenge) {
    TypeNumber(:final unit) => unit,
    Estimate(:final unit) => unit,
    _ => '',
  };

  List<String> get options => switch (pill.challenge) {
    PickOne(:final options) => options,
    TakeASide(:final positions) => positions,
    _ => const [],
  };

  int? get correct => switch (pill.challenge) {
    PickOne(:final correct) => correct,
    _ => null,
  };

  /// The line on the back that opens the panel.
  String title(AppLocalizations l) => kind == CrowdKind.side
      ? l.crowdSidesTitle
      : stats.scope == CrowdScope.today
      ? l.crowdTodayTitle
      : l.crowdTitle;
}

/// The crowd, set on a card's own colour: filled bars, never outlined, the
/// reader's own choice and the right one picked out. Drawn in the answer's
/// place on the back (reveal_body.dart), and at the end of the day's
/// challenge, question by question.
class CrowdPanel extends StatelessWidget {
  const CrowdPanel({
    super.key,
    required this.shown,
    required this.ink,
    this.titled = true,
  });

  final CrowdShown shown;

  /// Whether the panel says over itself whose answers these are: not where
  /// a heading over all of them has said it once.
  final bool titled;

  /// The card's ink: everything is drawn in it, at strengths of it.
  final Color ink;

  static const double _rowMin = 38;
  static const double _rowGap = 6;
  static const double _barsHeight = 64;

  static TextStyle _head(Color ink) => AppText.body(
    size: 13,
    weight: FontWeight.w700,
    height: 1.25,
    color: ink.withValues(alpha: 0.66),
  );
  static TextStyle _big(Color ink) => AppText.display(
    size: 20,
    weight: FontWeight.w600,
    height: 1.15,
    spacing: -0.4,
    color: ink,
  );
  static TextStyle _small(Color ink) => AppText.body(
    size: 13,
    weight: FontWeight.w600,
    height: 1.3,
    color: ink.withValues(alpha: 0.66),
  );
  static TextStyle _option(Color ink, {bool strong = false}) => AppText.body(
    size: 14.5,
    weight: strong ? FontWeight.w700 : FontWeight.w500,
    height: 1.25,
    color: ink,
  );
  static TextStyle _pct(Color ink) => AppText.display(
    size: 17,
    weight: FontWeight.w600,
    height: 1.1,
    color: ink,
  );
  static TextStyle _tag(Color ink) =>
      AppText.body(size: 12, weight: FontWeight.w800, height: 1.2, color: ink);

  /// The width the percentage on a bar takes, set to its widest.
  static const double _pctRoom = 52;

  /// How tall the panel is at [width]: [measure] sets text as the back
  /// does, at the reader's text size.
  static double heightFor(
    CrowdShown shown,
    double width,
    AppLocalizations l,
    String locale,
    double Function(String text, TextStyle style, double width) measure,
    TextScaler scaler, {
    bool titled = true,
  }) {
    const Color ink = Color(0xFF000000);
    final _Words w = _Words(shown, l, locale);
    double h = titled ? measure(shown.title(l), _head(ink), width) : 0;
    if (!shown.enough) {
      h +=
          (titled ? 6 : 0) +
          measure(l.dailyItemFew, _big(ink).copyWith(fontSize: 18), width);
      h += 4 + measure(w.soFar, _small(ink), width);
      return h;
    }
    final String? big = w.big;
    if (big != null) h += (titled ? 6 : 0) + measure(big, _big(ink), width);
    h += 2 + measure(w.count, _small(ink), width);
    switch (_form(shown)) {
      case _Form.bars:
        h += 12;
        final double inner = width - 24 - _pctRoom - 22;
        for (final (int i, String o) in shown.options.indexed) {
          final double text = measure(
            w.optionLine(i, o),
            _option(ink, strong: true),
            inner,
          );
          h += math.max(scaler.scale(_rowMin), text + 16);
          if (i < shown.options.length - 1) h += _rowGap;
        }
      case _Form.histogram:
        h += 12 + measure(l.crowdYou, _tag(ink), width) + 4;
        h += _barsHeight + 6 + measure(l.crowdAnswerMark, _tag(ink), width);
      case _Form.summary:
        break;
    }
    final String? after = w.after;
    if (after != null) h += 10 + measure(after, _small(ink), width);
    return h;
  }

  /// The panel in one line, for a screen reader where it is read as part
  /// of something larger.
  static String describe(CrowdShown shown, AppLocalizations l, String locale) {
    final _Words w = _Words(shown, l, locale);
    if (!shown.enough) return '${l.dailyItemFew} ${w.soFar}';
    return [?w.big, w.count, ?w.after].join('. ');
  }

  static _Form _form(CrowdShown shown) => switch (shown.kind) {
    CrowdKind.pick || CrowdKind.side when shown.stats.hasPicks => _Form.bars,
    CrowdKind.number
        when shown.stats.hasShares ||
            (shown.stats.hasPlaces && shown.answer != null) =>
      _Form.histogram,
    _ => _Form.summary,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final _Words w = _Words(
      shown,
      l,
      Localizations.localeOf(context).toString(),
    );
    final List<Widget> out = [
      if (titled) Text(shown.title(l), style: _head(ink)),
    ];
    if (!shown.enough) {
      out
        ..add(SizedBox(height: titled ? 6 : 0))
        ..add(
          Text(
            l.dailyItemFew,
            key: const ValueKey('crowd-few'),
            style: _big(ink).copyWith(fontSize: 18),
          ),
        )
        ..add(const SizedBox(height: 4))
        ..add(Text(w.soFar, style: _small(ink)));
      return Semantics(
        container: true,
        child: Column(
          key: const ValueKey('crowd-panel'),
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: out,
        ),
      );
    }
    final String? big = w.big;
    if (big != null) {
      out
        ..add(SizedBox(height: titled ? 6 : 0))
        ..add(Text(big, key: const ValueKey('crowd-big'), style: _big(ink)));
    }
    out
      ..add(const SizedBox(height: 2))
      ..add(Text(w.count, style: _small(ink)));
    switch (_form(shown)) {
      case _Form.bars:
        out.add(const SizedBox(height: 12));
        final int? picked = shown.picked;
        final int? correct = shown.correct;
        for (final (int i, String o) in shown.options.indexed) {
          if (i > 0) out.add(const SizedBox(height: _rowGap));
          out.add(
            _Bar(
              key: ValueKey('crowd-bar-$i'),
              label: w.optionLine(i, o),
              you: picked == i ? l.crowdYou : null,
              share: shown.stats.pickShare(i) ?? 0,
              pct: w.pct(shown.stats.pickShare(i) ?? 0),
              right: correct == i,
              mine: picked == i,
              ink: ink,
            ),
          );
        }
      case _Form.histogram:
        out
          ..add(const SizedBox(height: 12))
          ..add(_Histogram(shown: shown, ink: ink, words: w));
      case _Form.summary:
        break;
    }
    final String? after = w.after;
    if (after != null) {
      out
        ..add(const SizedBox(height: 10))
        ..add(
          Text(after, key: const ValueKey('crowd-after'), style: _small(ink)),
        );
    }
    return Column(
      key: const ValueKey('crowd-panel'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: out,
    );
  }
}

enum _Form { bars, histogram, summary }

/// Every line the panel says, worked out once.
class _Words {
  _Words(this.shown, this.l, this.locale)
    : _count = NumberFormat.decimalPattern(_safe(locale));

  final CrowdShown shown;
  final AppLocalizations l;
  final String locale;
  final NumberFormat _count;

  static String _safe(String locale) {
    try {
      NumberFormat.decimalPattern(locale);
      return locale;
    } catch (_) {
      return 'en';
    }
  }

  String pct(double share) => l.crowdPct((share * 100).round());

  /// How many answered, in the scope's words.
  String get count => shown.stats.scope == CrowdScope.today
      ? l.crowdPlayers(shown.stats.n, _count.format(shown.stats.n))
      : l.crowdAnswers(shown.stats.n, _count.format(shown.stats.n));

  String get soFar =>
      l.crowdFewSoFar(shown.stats.n, _count.format(shown.stats.n));

  /// The line in large: the share who were right, or on a debate the
  /// share who took the reader's side.
  String? get big {
    if (shown.kind == CrowdKind.side) {
      final int? side = shown.picked;
      final double? same = side == null ? null : shown.stats.pickShare(side);
      return same == null ? null : l.crowdSameSide((same * 100).round());
    }
    final double? right = shown.stats.rightShare;
    return right == null ? null : l.crowdRight((right * 100).round());
  }

  /// An option as its bar says it: its letter and its words.
  String optionLine(int i, String option) => option;

  /// The line under it: the middle guess, on a number.
  String? get after {
    if (shown.kind != CrowdKind.number) return null;
    final double? middle = shown.stats.middle;
    if (middle == null) return null;
    final String value = number(middle);
    return shown.stats.hasShares ? l.crowdAverage(value) : l.crowdMedian(value);
  }

  /// A number as the panel says it: two figures that matter, and the unit.
  String number(num v) {
    final String unit = shown.unit;
    final bool share = shown.stats.hasShares || unit == '%';
    final num shown2 = share ? v.round() : _twoFigures(v);
    final String n = NumberFormat.decimalPattern(_safe(locale)).format(shown2);
    if (share) return l.crowdPct(shown2.round());
    return unit.isEmpty ? n : '$n $unit';
  }

  static num _twoFigures(num v) {
    if (v == 0) return 0;
    final double a = v.abs().toDouble();
    if (a < 10) return (v * 10).round() / 10;
    final int digits = (math.log(a) / math.ln10).floor();
    final num step = math.pow(10, digits - 1);
    return (v / step).round() * step;
  }
}

/// One option or side: its share as a fill across the row, its words over
/// it, and the share at the end.
class _Bar extends StatelessWidget {
  const _Bar({
    super.key,
    required this.label,
    required this.share,
    required this.pct,
    required this.right,
    required this.mine,
    required this.ink,
    this.you,
  });

  final String label;
  final String? you;
  final double share;
  final String pct;
  final bool right;
  final bool mine;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final double strength = right
        ? 0.30
        : mine
        ? 0.22
        : 0.13;
    final l = context.l10n;
    return Semantics(
      label: [
        label,
        pct,
        if (right) l.crowdRightAnswer,
        if (mine) l.crowdYou,
      ].join(', '),
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.textScalerOf(context).scale(CrowdPanel._rowMin),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              Positioned.fill(
                child: ColoredBox(color: ink.withValues(alpha: 0.07)),
              ),
              Positioned.fill(
                child: FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: share.clamp(0.0, 1.0),
                  child: ColoredBox(color: ink.withValues(alpha: strength)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: Row(
                  children: [
                    if (right) ...[
                      Icon(Icons.check_rounded, size: 16, color: ink),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: label),
                            if (you != null)
                              TextSpan(
                                text: '  ·  $you',
                                style: CrowdPanel._tag(ink),
                              ),
                          ],
                        ),
                        style: CrowdPanel._option(ink, strong: right || mine),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: CrowdPanel._pctRoom,
                      child: Text(
                        pct,
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        style: CrowdPanel._pct(ink),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Where the numbers fell: columns from too low to too high, the right
/// answer's column marked under it, the reader's over it.
class _Histogram extends StatelessWidget {
  const _Histogram({
    required this.shown,
    required this.ink,
    required this.words,
  });

  final CrowdShown shown;
  final Color ink;
  final _Words words;

  /// The columns, and which hold the answer and the reader's guess. On a
  /// share, eleven: a ten each, 0 to 100. On any other number, nine, by
  /// how far from the answer in tenths of a power of ten: the middle one
  /// within a quarter either way, the ends ten times off or more.
  ({List<int> counts, int? answer, int? mine}) _columns() {
    final CrowdStats s = shown.stats;
    final num? given = shown.given;
    if (s.hasShares) {
      final List<int> counts = List.generate(
        11,
        (i) => i < s.shares.length ? s.shares[i] : 0,
      );
      int? at(num? v) => v == null ? null : (v / 10).floor().clamp(0, 10);
      return (counts: counts, answer: at(shown.answer), mine: at(given));
    }
    final num answer = shown.answer!;
    final int centre = CrowdStats.placeOf(answer);
    int column(int place) {
      final int d = place == CrowdStats.zero ? -1000 : place - centre;
      if (d.abs() <= 1) return 4;
      if (d < -7) return 0;
      if (d > 7) return 8;
      return d < 0 ? 4 - ((d.abs() + 0) ~/ 2) : 4 + (d ~/ 2);
    }

    final List<int> counts = List.filled(9, 0);
    s.places.forEach((place, n) => counts[column(place)] += n);
    return (
      counts: counts,
      answer: 4,
      mine: given == null ? null : column(CrowdStats.placeOf(given)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cols = _columns();
    final int most = cols.counts.fold(1, math.max);
    final TextStyle tag = CrowdPanel._tag(ink);
    final bool share = shown.stats.hasShares;
    final String low = share ? l.crowdPct(0) : l.crowdTooLow;
    final String high = share ? l.crowdPct(100) : l.crowdTooHigh;
    final String? middle = words.after;
    return Semantics(
      label: [
        ?middle,
        if (shown.answer != null)
          '${l.crowdAnswerMark}: ${words.number(shown.answer!)}',
      ].join('. '),
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, box) {
          final int n = cols.counts.length;
          const double gap = 4;
          final double colW = (box.maxWidth - gap * (n - 1)) / n;
          double centreOf(int i) => i * (colW + gap) + colW / 2;
          Widget over(int? i, String text) => SizedBox(
            height: MediaQuery.textScalerOf(context).scale(12) * 1.2,
            child: i == null
                ? null
                : Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: (centreOf(i) - 40).clamp(0, box.maxWidth - 80),
                        width: 80,
                        child: Text(
                          text,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          style: tag,
                        ),
                      ),
                    ],
                  ),
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              over(cols.mine, l.crowdYou),
              const SizedBox(height: 4),
              SizedBox(
                height: CrowdPanel._barsHeight,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (int i = 0; i < n; i++) ...[
                      if (i > 0) const SizedBox(width: gap),
                      SizedBox(
                        width: colW,
                        height: CrowdPanel._barsHeight,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: ink.withValues(alpha: 0.07),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: SizedBox(
                              width: colW,
                              height: cols.counts[i] == 0
                                  ? 0
                                  : CrowdPanel._barsHeight *
                                        math.max(0.06, cols.counts[i] / most),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: ink.withValues(
                                    alpha: i == cols.answer
                                        ? 0.92
                                        : i == cols.mine
                                        ? 0.6
                                        : 0.34,
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: MediaQuery.textScalerOf(context).scale(12) * 1.2,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 0,
                      child: Text(
                        low,
                        style: tag.copyWith(color: ink.withValues(alpha: 0.6)),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      child: Text(
                        high,
                        style: tag.copyWith(color: ink.withValues(alpha: 0.6)),
                      ),
                    ),
                    if (cols.answer != null)
                      Positioned(
                        left: (centreOf(cols.answer!) - 45).clamp(
                          0,
                          box.maxWidth - 90,
                        ),
                        width: 90,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_rounded, size: 13, color: ink),
                            const SizedBox(width: 2),
                            Flexible(
                              child: Text(
                                l.crowdAnswerMark,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tag,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
