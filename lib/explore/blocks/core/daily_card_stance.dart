/// Something to have a view on (daily_card_block.dart, the kind `side`):
/// wide cards in a row, each a claim and a scale from one end to the other
/// to stand anywhere on, the middle too. The reader locks their place in, and
/// stays there while everybody else comes to stand on the same line, a dot
/// each, with the part of them on the reader's side; an arrow brings the next
/// claim in (daily_card_line.dart). A page has the best that can be said each
/// way, one voice at a time and the far one first, then a question to leave
/// with; the scale stays over them, and who moves after reading sees where
/// they began.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/l10n.dart';
import '../../../models/pill.dart';
import '../../../remote/knobs.dart';
import '../../../remote/remote.dart' show RemoteContext;
import '../../../sync/daily_says.dart';
import '../../../theme.dart';
import '../../../widgets/ui.dart' show BackCircle;
import '../../explore_block.dart';
import 'daily_card_art.dart';
import 'daily_card_block.dart';
import 'daily_card_line.dart';
import 'daily_card_rows.dart' show DailyHeadline;

/// How many claims a day has.
const RemoteNumber kDailyClaims = RemoteNumber(
  'daily.claims',
  fallback: 4,
  min: 1,
  max: 8,
);

/// How tall a claim's card stands, in points; it is as wide as the screen,
/// but for a glimpse of the next.
const RemoteNumber kDailyClaim = RemoteNumber(
  'daily.claim',
  fallback: 350,
  min: 300,
  max: 460,
);

/// How large a claim is set on its card where it fits.
const RemoteNumber kDailyClaimWords = RemoteNumber(
  'daily.claimWords',
  fallback: 28,
  min: 20,
  max: 36,
);

/// How tall the scale on a claim's card stands, and the crowd in its place.
const RemoteNumber kDailyScale = RemoteNumber(
  'daily.scale',
  fallback: 80,
  min: 64,
  max: 120,
);

/// How large the page behind a claim is set where it fits: 0 the largest of
/// its six sizes, 5 the smallest. The page always goes on to a smaller one
/// by itself, on a phone or with a claim that needs it to stand whole.
const RemoteNumber kDailyClaimType = RemoteNumber(
  'daily.claimType',
  fallback: 0,
  min: 0,
  max: 5,
);

/// What the cards say of themselves, whatever the claim.
typedef StanceWords = ({
  String slide,
  List<String> places,
  String agree,
  String disagree,
  String before,
  String against,
  String ask,
  String next,
  String both,
  String now,
  String moved,
  String lock,
  String share,
  String alone,
  String first,
});

/// Where a reader stands, -1 against to 1 for: where they began, and now.
typedef Stance = ({double first, double at});

/// Which of the five words [at] is: the middle and the two ends are
/// narrow, so that "completely" is only said by going all the way.
int _place(double at) => switch (at) {
  < -.8 => 0,
  < -.16 => 1,
  <= .16 => 2,
  <= .8 => 3,
  _ => 4,
};

/// Which of the three sides a place is on: against, neither, for.
int _sideOf(double at) => (_place(at) - 2).sign;

/// A place on the scale as it is counted, 0 at one end and 100 at the other,
/// and back.
int hundredthOf(double at) => ((at.clamp(-1, 1) + 1) * 50).round();
double placeAt(int hundredth) => hundredth / 50 - 1;

Color _noOf(DailyItem item) => item.colour('left', const Color(0xFF5B8CFF));
Color _yesOf(DailyItem item) => item.colour('right', const Color(0xFFFFB23E));

class StanceRow extends StatefulWidget {
  const StanceRow({
    super.key,
    required this.host,
    required this.section,
    required this.items,
    required this.words,
  });

  final ExploreHost host;
  final ExploreSection section;
  final List<DailyItem> items;
  final StanceWords words;

  @override
  State<StanceRow> createState() => _StanceRowState();
}

class _StanceRowState extends State<StanceRow> {
  final Map<String, Stance> _said = {};

  @override
  void initState() {
    super.initState();
    DailySays.resend();
  }

  Stance? _of(Pill pill) {
    if (_said[pill.id] case final Stance s) return s;
    final Answer? given = widget.host.app.answerFor(pill.id);
    final double sure = ((given?.confidence ?? 50) / 100).clamp(0, 1);
    return switch (given?.response) {
      '0' => (first: sure, at: sure),
      '1' => (first: -sure, at: -sure),
      _ => null,
    };
  }

  void _settle(DailyItem item, double at) {
    final Pill pill = item.pill!;
    final Stance? was = _of(pill);
    if (item.sayId case final String id) {
      DailySays.say('side', id, hundredthOf(at));
    }
    if (was == null) {
      HapticFeedback.mediumImpact();
      setState(() => _said[pill.id] = (first: at, at: at));
      widget.host.lean(pill, at >= 0 ? 0 : 1, (at.abs() * 100).round());
      return;
    }
    setState(() => _said[pill.id] = (first: was.first, at: at));
    widget.host.note(widget.section, 'stance moved', {
      'pill_id': pill.id,
      'from': (was.first * 100).round(),
      'to': (at * 100).round(),
    });
  }

  void _open(int i, VoidCallback? next) {
    HapticFeedback.lightImpact();
    final DailyItem item = widget.items[i];
    final Pill pill = item.pill!;
    widget.host.note(widget.section, 'daily card opened', {
      'kind': 'side',
      'pill_id': pill.id,
    });
    final PageRouteBuilder<bool> page = StancePage.route(
      item: item,
      words: widget.words,
      of: () => _of(pill)!,
      onSettle: (at) => _settle(item, at),
      last: next == null,
    );
    // Both sides heard: back where the reader was, and on to the next claim.
    page.popped.then((onward) {
      if (onward == true && mounted) next?.call();
    });
    widget.host.openScreen(widget.section, page);
  }

  @override
  Widget build(BuildContext context) {
    final double more =
        (MediaQuery.textScalerOf(context).scale(16) / 16 - 1).clamp(0, 1) * .5;
    return DealtRow(
      height: kDailyClaim.value * (1 + more) + 4,
      count: widget.items.length,
      resume: kDailyResume.on(widget.host.app.remoteHere),
      done: (i) => _of(widget.items[i].pill!) != null,
      itemBuilder: (context, i, next) {
        final DailyItem item = widget.items[i];
        final Pill pill = item.pill!;
        widget.host.seen(widget.section, pill);
        return StanceTile(
          key: ValueKey('stance-${pill.id}'),
          here: widget.host.app.remoteHere,
          item: item,
          said: _of(pill),
          words: widget.words,
          onSettle: (at) => _settle(item, at),
          onOpen: () => _open(i, next),
          onNext: next,
        );
      },
    );
  }
}

/// A claim and its scale. The card is lit from its two lower corners, cold
/// on one side and warm on the other, and the side leant to comes up. Once
/// the place is locked in it stays, and the others come to stand around it.
class StanceTile extends StatefulWidget {
  const StanceTile({
    super.key,
    required this.here,
    required this.item,
    required this.said,
    required this.words,
    required this.onSettle,
    required this.onOpen,
    required this.onNext,
    this.big = 1,
  });

  /// How much larger it is set than in its row (`bigFor`, on a screen of its
  /// own).
  final double big;

  final RemoteContext here;
  final DailyItem item;
  final Stance? said;
  final StanceWords words;
  final ValueChanged<double> onSettle;
  final VoidCallback onOpen;
  final VoidCallback? onNext;

  @override
  State<StanceTile> createState() => _StanceTileState();
}

class _StanceTileState extends State<StanceTile>
    with TickerProviderStateMixin, ToldByOthers {
  /// Where the finger is, or was lifted, before it is locked in.
  double? _held;

  @override
  String get sayKind => 'side';
  @override
  String? get sayId => widget.item.sayId;
  @override
  int? get me => switch (widget.said) {
    final Stance said => hundredthOf(said.at),
    null => null,
  };
  @override
  VoidCallback? get onNext => widget.onNext;
  @override
  RemoteContext get here => widget.here;

  void _move(double at) {
    if (widget.said != null) return;
    final double to = at.clamp(-1, 1);
    final double? was = _held;
    if (was == null || _place(was) != _place(to)) {
      HapticFeedback.selectionClick();
    }
    setState(() => _held = to);
  }

  /// The finger is lifted: the place waits to be locked in, or is said at
  /// once where the document asks for no button.
  void _lifted() {
    if (!kDailyConfirm.on(here)) _lock();
  }

  void _lock() {
    final double? at = _held;
    if (at == null || widget.said != null) return;
    widget.onSettle(at);
  }

  @override
  Widget build(BuildContext context) {
    final StanceWords words = widget.words;
    final Color no = _noOf(widget.item);
    final Color yes = _yesOf(widget.item);
    final Stance? said = widget.said;
    final double? at = said?.at ?? _held;
    final double big = widget.big, bit = 1 + (big - 1) * .4;
    final double pad = kDailyPad * bit;
    final double scale = kDailyScale.value * (1 + (big - 1) * .6);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: said == null ? null : widget.onOpen,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFF0C0C10),
          borderRadius: rounded(big > 1 ? 34 : 28),
        ),
        child: CustomPaint(
          painter: _TwoLights(at ?? 0, no, yes),
          child: AnimatedBuilder(
            animation: Listenable.merge([shut, come]),
            builder: (context, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Pad(
                    padding: EdgeInsets.fromLTRB(pad, 22 * bit, pad, 8),
                    child: DailyHeadline(
                      text: widget.item.text('question')!,
                      min: 17,
                      max: kDailyClaimWords.value * big,
                      height: 1.08,
                      low: false,
                    ),
                  ),
                ),
                Pad(
                  padding: EdgeInsets.symmetric(horizontal: pad),
                  child: _Standing(
                    at: at,
                    others: said == null ? null : others,
                    enough: enough,
                    come: come.value,
                    words: words,
                    no: no,
                    yes: yes,
                  ),
                ),
                Pad(
                  padding: EdgeInsets.symmetric(horizontal: pad),
                  child: said == null
                      ? _Scale(
                          key: const ValueKey('stance-scale'),
                          at: at,
                          first: null,
                          no: no,
                          yes: yes,
                          tall: scale,
                          says: (to) => words.places[_place(to.clamp(-1, 1))],
                          onMove: _move,
                          onSettle: _lifted,
                        )
                      : ExcludeSemantics(
                          child: SizedBox(
                            height: scale,
                            child: LayoutBuilder(
                              builder: (context, box) => CustomPaint(
                                size: Size(box.maxWidth, scale),
                                painter: StandPainter(
                                  at: said.at,
                                  first: said.first,
                                  no: no,
                                  yes: yes,
                                  crowd: others == null
                                      ? Crowd.none
                                      : Crowd.of(
                                          others!,
                                          columns: StandPainter.columns(
                                            box.maxWidth,
                                          ),
                                          rows: StandPainter.rows(scale),
                                        ),
                                  shut: Curves.easeInOutCubic.transform(
                                    shut.value,
                                  ),
                                  come: come.value,
                                ),
                              ),
                            ),
                          ),
                        ),
                ),
                Pad(
                  padding: EdgeInsets.symmetric(horizontal: pad),
                  child: Row(
                    children: [
                      Expanded(child: _end(context, words.disagree, -1, no)),
                      Expanded(child: _end(context, words.agree, 1, yes)),
                    ],
                  ),
                ),
                Pad(
                  padding: EdgeInsets.fromLTRB(pad, 12 * big, pad, pad),
                  child: SizedBox(
                    height: DailyLock.tall,
                    child: DailyLock(
                      name: 'stance',
                      label: words.lock,
                      nextLabel: words.next,
                      ready: _held != null,
                      locked: said != null,
                      at: openedTold ? 1 : null,
                      onLock: _lock,
                      onNext: widget.onNext,
                      beside: DailyButton(
                        words.both,
                        key: const ValueKey('stance-both'),
                        quiet: widget.onNext != null,
                        onTap: widget.onOpen,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// An end of the scale, and once the others are told, how many of them are
  /// on its side: not on the reader's own, which the line over the scale has
  /// just said.
  Widget _end(BuildContext context, String word, int side, Color colour) {
    final Stance? said = widget.said;
    final String? part = said != null && enough && _sideOf(said.at) != side
        ? percentOf(
            context,
            others!.share((p) => _sideOf(placeAt(p)) == side) *
                Curves.easeOutCubic.transform(come.value),
          )
        : null;
    return Text.rich(
      TextSpan(
        children: [
          if (part != null && side > 0)
            TextSpan(text: '$part  ', style: _End.figure),
          TextSpan(text: word),
          if (part != null && side < 0)
            TextSpan(text: '  $part', style: _End.figure),
        ],
      ),
      textAlign: side < 0 ? TextAlign.start : TextAlign.end,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: _End.style.copyWith(color: colour),
    );
  }
}

/// Over the scale, one line that always says what matters now: what to do,
/// then where the reader stands, in words, and once it is locked in how many
/// stand with them, the figure large and counting up as they come. Before
/// there are enough of them it says that the reader is early. The line keeps
/// its height, so nothing moves under the finger.
class _Standing extends StatelessWidget {
  const _Standing({
    required this.at,
    required this.others,
    required this.enough,
    required this.come,
    required this.words,
    required this.no,
    required this.yes,
  });

  final double? at;
  final SayCounts? others;
  final bool enough;
  final double come;
  final StanceWords words;
  final Color no, yes;

  static TextStyle get _words => AppText.body(
    size: 19,
    weight: FontWeight.w600,
    spacing: -.2,
    color: const Color(0xFFF2F1EC),
  );

  @override
  Widget build(BuildContext context) {
    final double? at = this.at;
    final bool told = others != null;
    return SizedBox(
      height:
          (kDailyShareType.value + 8) *
          (MediaQuery.textScalerOf(context).scale(16) / 16),
      width: double.infinity,
      child: AnimatedSwitcher(
        duration: Duration(
          milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 200,
        ),
        layoutBuilder: (now, before) => Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [...before, ?now],
        ),
        child: FittedBox(
          key: ValueKey(
            told
                ? 'told'
                : at == null
                ? 'asks'
                : '${_place(at)}',
          ),
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: told && enough
              ? _share(context, others!)
              : Text(
                  told
                      ? words.first
                      : at == null
                      ? words.slide
                      : words.places[_place(at)],
                  maxLines: 1,
                  style: _words.copyWith(
                    color: at == null || told ? null : stanceTone(at, no, yes),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _share(BuildContext context, SayCounts others) {
    final double at = this.at!;
    final double beside = others.share(
      (p) => _sideOf(placeAt(p)) == _sideOf(at),
    );
    if (beside == 0) return Text(words.alone, maxLines: 1, style: _words);
    final double now = math.max(
      .01,
      beside * Curves.easeOutCubic.transform(come),
    );
    final String line = words.share;
    final int cut = line.indexOf('{n}');
    return Text.rich(
      key: const ValueKey('stance-share'),
      TextSpan(
        children: [
          if (cut > 0) TextSpan(text: line.substring(0, cut)),
          TextSpan(
            text: percentOf(context, now),
            style: AppText.display(
              size: kDailyShareType.value.toDouble(),
              weight: FontWeight.w600,
              height: 1,
              spacing: -1.4,
              color: stanceTone(at.sign * math.max(.7, at.abs()), no, yes),
            ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
          TextSpan(text: cut < 0 ? ' $line' : line.substring(cut + 3)),
        ],
      ),
      maxLines: 1,
      style: _words,
    );
  }
}

/// The scale once a place on it is locked in: its marks sink to a ground, the
/// reader stays where they stood, and the others come down to stand on the
/// same line, piled where there are many; whoever stands with the reader is
/// lit, and the reader rises on them.
class StandPainter extends CustomPainter {
  const StandPainter({
    required this.at,
    required this.first,
    required this.no,
    required this.yes,
    required this.crowd,
    required this.shut,
    required this.come,
  });

  final double at, first;
  final Color no, yes;
  final Crowd crowd;
  final double shut, come;

  static const double _pitch = 6.2;
  static const double _dot = 2.55;
  static const double _me = 8.5;
  static const double _under = 5;

  static int columns(double wide) =>
      math.max(9, ((wide - 2 * _me) / _pitch).round() + 1);

  /// How many stand on one another before the piles are brought down to fit:
  /// the reader stands on top of them.
  static int rows(double tall) =>
      math.max(3, ((tall - _under - 2 * _me - 6) / _pitch).floor());

  @override
  void paint(Canvas canvas, Size size) {
    final double mid = size.height / 2;
    final double ground = size.height - _under;
    final double radius = _mix(ScalePainter.knob, _me, shut);
    // Drawing itself in, the knob keeps to the end it stands at.
    double x(double v) => ScalePainter.across(v, size.width, radius);
    final double here = x(at);
    final Color tone = stanceTone(at, no, yes);
    ScalePainter.light(canvas, Offset(here, mid), at, tone);
    // The marks sink and become what everybody stands on.
    final Paint line = Paint()
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < ScalePainter.marks; i++) {
      final double v = i / (ScalePainter.marks - 1) * 2 - 1;
      final double to = ScalePainter.across(v, size.width);
      final double near = ScalePainter.nearness(to - here);
      final double half = _mix(ScalePainter.half(near), .4, shut);
      final double y = _mix(mid, ground, shut);
      line.color = stanceTone(
        v,
        no,
        yes,
      ).withValues(alpha: _mix(.34 + .66 * near, .55, shut));
      canvas.drawLine(Offset(to, y - half), Offset(to, y + half), line);
    }
    // The others, each to their place.
    final int count = crowd.piles.length;
    final int mine = count < 2 ? 0 : ((at + 1) / 2 * (count - 1)).round();
    final double floor = ground - _dot - 3.6;
    if (count > 1 && come > 0) {
      final int side = _sideOf(at);
      final Paint dot = Paint();
      for (final CrowdDot d in crowd.dots(mine)) {
        final double t = ((come - d.when * .6) / .4).clamp(0, 1).toDouble();
        if (t <= 0) continue;
        final double v = d.column / (count - 1) * 2 - 1;
        final double to = floor - d.row * _pitch;
        dot.color = stanceTone(v, no, yes).withValues(
          alpha: (_sideOf(v) == side ? 1.0 : .42) * math.min(1, t * 2.5),
        );
        canvas.drawCircle(
          Offset(x(v), _mix(-12, to, Curves.easeOutBack.transform(t))),
          _dot,
          dot,
        );
      }
    }
    if ((first - at).abs() > .06) {
      canvas
        ..drawCircle(
          Offset(x(first), ground - 7),
          6.5,
          Paint()..color = const Color(0xFF0C0C10),
        )
        ..drawCircle(
          Offset(x(first), ground - 7),
          4,
          Paint()
            ..color = stanceTone(first, no, yes)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
    }
    // The reader, lifted by whoever comes to stand where they do.
    final int under = [
      crowd.pile(mine - 1),
      crowd.pile(mine),
      crowd.pile(mine + 1),
    ].reduce(math.max);
    final double lifted =
        under *
        _pitch *
        Curves.easeInOut.transform(((come - .1) / .55).clamp(0, 1));
    final Offset stands = Offset(
      here,
      _mix(mid, ground - _me - 2 - lifted, shut),
    );
    canvas
      ..drawCircle(
        stands,
        radius + 3 * shut,
        Paint()..color = const Color(0xFF0C0C10).withValues(alpha: shut),
      )
      ..drawCircle(stands, radius, Paint()..color = Colors.white);
    if (shut < .4) {
      ScalePainter.ways(canvas, stands, 1 - shut * 2.5);
    }
  }

  static double _mix(double a, double b, double t) => a + (b - a) * t;

  @override
  bool shouldRepaint(StandPainter old) =>
      old.at != at ||
      old.first != first ||
      old.crowd != crowd ||
      old.shut != shut ||
      old.come != come ||
      old.no != no ||
      old.yes != yes;
}

/// Where the reader stands, in words, over the scale.
class _PlaceWord extends StatelessWidget {
  const _PlaceWord({
    required this.at,
    required this.words,
    required this.no,
    required this.yes,
    this.asks,
  });

  final double? at;
  final StanceWords words;
  final Color no, yes;

  /// What is asked in its place, when the scale asks again.
  final String? asks;

  static TextStyle get style => AppText.body(size: 16, weight: FontWeight.w600);

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: AnimatedSwitcher(
      duration: Duration(
        milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 160,
      ),
      child: Text(
        asks ?? (at == null ? words.slide : words.places[_place(at!)]),
        key: ValueKey(asks ?? (at == null ? -1 : _place(at!))),
        textAlign: TextAlign.center,
        style: style.copyWith(
          color: asks != null || at == null
              ? const Color(0xE6FFFFFF)
              : stanceTone(at!, no, yes),
        ),
      ),
    ),
  );
}

/// A cold light and a warm one, from the card's lower corners.
class _TwoLights extends CustomPainter {
  const _TwoLights(this.at, this.no, this.yes);

  final double at;
  final Color no, yes;

  @override
  void paint(Canvas canvas, Size size) {
    void light(Offset from, Color colour, double much) {
      final double radius = size.width * (.6 + .5 * much);
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = RadialGradient(
            colors: [
              colour.withValues(alpha: .7 * much),
              colour.withValues(alpha: .2 * much),
              colour.withValues(alpha: 0),
            ],
            stops: const [0, .5, 1],
          ).createShader(Rect.fromCircle(center: from, radius: radius)),
      );
    }

    light(Offset(0, size.height), no, (.42 - .75 * at).clamp(0, 1));
    light(Offset(size.width, size.height), yes, (.42 + .75 * at).clamp(0, 1));
  }

  @override
  bool shouldRepaint(_TwoLights old) =>
      old.at != at || old.no != no || old.yes != yes;
}

/// A claim's page, whole on a phone without scrolling, for who has said where
/// they stand. The claim and its scale stay at the top; under them the
/// reasons come one at a time, the far side's first, then the near one's,
/// then a question to leave with. Whoever speaks lights the page from its own
/// edge, the case against from the left and the case for from the right, as
/// they stand on the scale. The scale can be moved at any moment, and who
/// moves sees where they began. Heard to the end, it closes on the row it
/// came from, true for the next claim to come in.
class StancePage extends StatefulWidget implements NamedScreen {
  const StancePage({
    super.key,
    required this.item,
    required this.words,
    required this.of,
    required this.onSettle,
    required this.last,
  });

  final DailyItem item;
  final StanceWords words;
  final Stance Function() of;
  final ValueChanged<double> onSettle;

  /// Whether no claim comes after this one.
  final bool last;

  /// The way to it: it comes up over the card it belongs to, and gives back
  /// whether the next claim is to come in.
  static PageRouteBuilder<bool> route({
    required DailyItem item,
    required StanceWords words,
    required Stance Function() of,
    required ValueChanged<double> onSettle,
    required bool last,
  }) => AstuteRouteBuilder<bool>(
    transitionDuration: const Duration(milliseconds: 460),
    reverseTransitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (_, _, _) => StancePage(
      item: item,
      words: words,
      of: of,
      onSettle: onSettle,
      last: last,
    ),
    transitionsBuilder: (_, a, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: a, curve: Curves.easeOutCubic),
      child: child,
    ),
  );

  @override
  String get screenName => 'stance';

  @override
  State<StancePage> createState() => _StancePageState();
}

class _StancePageState extends State<StancePage> {
  @override
  Widget build(BuildContext context) => Theme(
    // Always at night, as the card it comes from.
    data: buildAstutoTheme(Brightness.dark),
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            _StanceWhole(
              item: widget.item,
              said: widget.of(),
              words: widget.words,
              onSettle: (at) {
                widget.onSettle(at);
                setState(() {});
              },
              onNext: widget.last
                  ? null
                  : () => Navigator.of(context).pop(true),
            ),
            Positioned(
              left: 16,
              top: MediaQuery.paddingOf(context).top + 6,
              child: BackCircle(
                floating: true,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// What one voice says: its label, its headline, its reasons.
typedef _Voice = ({String label, String title, String? text, double side});

/// The type a claim's page is set in, from the largest: a phone takes the
/// first that leaves nothing out.
typedef _Set = ({
  double claim,
  double title,
  double body,
  double scale,
  double gap,
});
const List<_Set> _sets = [
  (claim: 31, title: 37, body: 19, scale: 86, gap: 36),
  (claim: 29, title: 35, body: 18.5, scale: 82, gap: 32),
  (claim: 27, title: 32, body: 18, scale: 78, gap: 28),
  (claim: 25, title: 29, body: 17, scale: 70, gap: 20),
  (claim: 23, title: 26, body: 16, scale: 60, gap: 14),
  (claim: 22, title: 24, body: 15.5, scale: 54, gap: 10),
];

class _StanceWhole extends StatefulWidget {
  const _StanceWhole({
    required this.item,
    required this.said,
    required this.words,
    required this.onSettle,
    required this.onNext,
  });

  final DailyItem item;
  final Stance said;
  final StanceWords words;
  final ValueChanged<double> onSettle;
  final VoidCallback? onNext;

  @override
  State<_StanceWhole> createState() => _StanceWholeState();
}

class _StanceWholeState extends State<_StanceWhole> {
  final PageController _pages = PageController();
  double? _finger;
  int _page = 0;

  /// Whether the scale was taken again once the last question was asked.
  bool _again = false;

  /// The page's own sizes, on a phone with the room and on a low one.
  static const double _side = 22;
  static const double _button = 54;
  static const double _foot = 16;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _move(double at) {
    final double to = at.clamp(-1, 1);
    if (_place(_finger ?? widget.said.at) != _place(to)) {
      HapticFeedback.selectionClick();
    }
    setState(() {
      _finger = to;
      if (_page > 1) _again = true;
    });
  }

  void _settle() {
    final double? at = _finger;
    if (at == null) return;
    _finger = null;
    widget.onSettle(at);
  }

  void _turn(int to) {
    HapticFeedback.selectionClick();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(to);
    } else {
      _pages.animateToPage(
        to,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  /// The far side first: it is the one worth hearing.
  List<_Voice> _voices(Stance said) => [
    for (final int i in said.first > 0 ? const [1, 0] : const [0, 1])
      (
        label: i == 0 ? widget.words.before : widget.words.against,
        title: widget.item.sides[i].title,
        text: widget.item.sides[i].text,
        side: i == 0 ? 1 : -1,
      ),
    if (widget.item.text('ask') case final String ask)
      (label: widget.words.ask, title: ask, text: null, side: 0),
  ];

  /// How strongly each edge is lit: the left one, the right one.
  (double, double) _lit(List<_Voice> voices) {
    double left(double side) => side < 0 ? 1 : (side > 0 ? 0 : .5);
    final double page =
        _pages.hasClients && _pages.position.hasContentDimensions
        ? (_pages.page ?? _page.toDouble())
        : _page.toDouble();
    final int from = page.floor().clamp(0, voices.length - 1);
    final int to = page.ceil().clamp(0, voices.length - 1);
    final double t = Curves.easeInOut.transform(
      (page - from).clamp(0, 1).toDouble(),
    );
    final double l =
        left(voices[from].side) * (1 - t) + left(voices[to].side) * t;
    final double r =
        left(-voices[from].side) * (1 - t) + left(-voices[to].side) * t;
    return (l, r);
  }

  @override
  Widget build(BuildContext context) {
    final StanceWords words = widget.words;
    final Color no = _noOf(widget.item);
    final Color yes = _yesOf(widget.item);
    final Stance said = widget.said;
    final double at = _finger ?? said.at;
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final List<_Voice> voices = _voices(said);
    return LayoutBuilder(
      builder: (context, box) {
        final double top = safe.top + 64;
        final double room = box.maxHeight - top - safe.bottom - _foot;
        final double wide = math.min(box.maxWidth, 560);
        Widget scale(double tall) => _Scale(
          key: const ValueKey('stance-scale'),
          at: at,
          first: said.first,
          no: no,
          yes: yes,
          tall: tall,
          says: (to) => words.places[_place(to.clamp(-1, 1))],
          onMove: _move,
          onSettle: _settle,
        );
        final Widget ends = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _End(words.disagree, no, TextAlign.start)),
            Expanded(child: _End(words.agree, yes, TextAlign.end)),
          ],
        );
        // At the end the scale asks again, until it is taken.
        final bool asks = voices[_page].side == 0 && _finger == null && !_again;
        final Widget place = _PlaceWord(
          at: at,
          words: words,
          no: no,
          yes: yes,
          asks: asks ? words.now : null,
        );
        return Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: AnimatedBuilder(
                animation: _pages,
                builder: (context, _) {
                  final (double, double) lit = _lit(voices);
                  return CustomPaint(
                    painter: _EdgeLights(
                      left: lit.$1,
                      right: lit.$2,
                      no: no,
                      yes: yes,
                      // Beside whoever speaks, under the scale.
                      at: .68,
                    ),
                  );
                },
              ),
            ),
            Positioned.fill(
              top: top,
              child: SingleChildScrollView(
                key: const ValueKey('stance-page'),
                physics: const ClampingScrollPhysics(),
                padding: margins(
                  context,
                  EdgeInsets.only(bottom: safe.bottom + _foot),
                ),
                child: Center(
                  child: SizedBox(
                    width: wide,
                    child: _heard(
                      context,
                      voices: voices,
                      room: room,
                      wide: wide,
                      moved:
                          _finger == null &&
                          _place(said.first) != _place(said.at),
                      place: place,
                      scale: scale,
                      ends: ends,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _heard(
    BuildContext context, {
    required List<_Voice> voices,
    required double room,
    required double wide,
    required bool moved,
    required Widget place,
    required Widget Function(double tall) scale,
    required Widget ends,
  }) {
    final StanceWords words = widget.words;
    final String claim = widget.item.text('question')!;
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final TextStyle base = DefaultTextStyle.of(context).style;
    double tall(String text, TextStyle style) {
      final TextPainter p = TextPainter(
        text: TextSpan(text: text, style: base.merge(style)),
        textDirection: Directionality.of(context),
        textScaler: scaler,
      )..layout(maxWidth: wide - 2 * _side);
      final double h = p.height;
      p.dispose();
      return h;
    }

    // What stands over the voices and under them, and the most any of them
    // needs, in the largest type that leaves nothing out: the voices take
    // what is left of the page, never less than that.
    const double under = 14 + 6 + 16 + _button;
    double most(Iterable<String> texts, TextStyle style) =>
        texts.map((t) => tall(t, style)).reduce(math.max);
    final double standing = most([
      ...words.places,
      if (voices.last.side == 0) words.now,
    ], _PlaceWord.style);
    final double edges = most([words.disagree, words.agree], _End.style);
    final double label = most([
      for (final _Voice v in voices) v.label,
    ], _VoicePage.labelStyle);
    late _Set set;
    double over = 0;
    double need = 0;
    for (set in _sets.skip(kDailyClaimType.value)) {
      over =
          tall(claim, _VoicePage.titleOf(set.claim)) +
          set.gap * .6 +
          standing +
          set.scale +
          edges +
          set.gap;
      need = 0;
      for (final _Voice v in voices) {
        need = math.max(
          need,
          label +
              _VoicePage.gap +
              tall(v.title, _VoicePage.titleOf(set.title)) +
              _VoicePage.under +
              tall(v.text ?? words.moved, _VoicePage.bodyOf(set.body)),
        );
      }
      if (over + need + under <= room) break;
    }
    final int last = voices.length - 1;
    final String next = _page < last
        ? voices[_page + 1].label
        : widget.onNext != null
        ? words.next
        : context.l10n.skillsDone;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Pad(
          padding: const EdgeInsets.symmetric(horizontal: _side),
          child: DailyTitle(claim, size: set.claim),
        ),
        SizedBox(height: set.gap * .6),
        place,
        Pad(
          padding: const EdgeInsets.symmetric(horizontal: _side),
          child: Column(children: [scale(set.scale), ends]),
        ),
        SizedBox(height: set.gap),
        SizedBox(
          height: math.max(need, room - over - under),
          child: PageView(
            key: const ValueKey('stance-voices'),
            controller: _pages,
            onPageChanged: (i) => setState(() => _page = i),
            children: [
              for (final _Voice v in voices)
                _VoicePage(
                  voice: v,
                  set: set,
                  tone: v.side == 0
                      ? null
                      : v.side < 0
                      ? _noOf(widget.item)
                      : _yesOf(widget.item),
                  text: v.text ?? (moved ? words.moved : null),
                ),
            ],
          ),
        ),
        const Gap(14),
        _VoiceDots(pages: _pages, count: voices.length, on: _page),
        const Gap(16),
        Pad(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: DailyButton(
            next,
            key: ValueKey(
              _page < last
                  ? 'stance-voice'
                  : widget.onNext != null
                  ? 'stance-next'
                  : 'stance-done',
            ),
            onTap: _page < last
                ? () => _turn(_page + 1)
                : widget.onNext ?? () => Navigator.of(context).maybePop(),
          ),
        ),
      ],
    );
  }
}

/// One voice, under the scale: who it is, in its own colour, the headline
/// of its case, and its reasons.
class _VoicePage extends StatelessWidget {
  const _VoicePage({
    required this.voice,
    required this.set,
    required this.tone,
    required this.text,
  });

  final _Voice voice;
  final _Set set;

  /// Its side's colour, or null for the question, which takes none.
  final Color? tone;
  final String? text;

  static const double gap = 10;
  static const double under = 14;

  static TextStyle get labelStyle =>
      AppText.body(size: 16, weight: FontWeight.w700);

  static TextStyle titleOf(double size) => AppText.display(
    size: size,
    weight: FontWeight.w600,
    height: DailyTitle.leading,
    spacing: -size * .027,
  );

  static TextStyle bodyOf(double size) => AppText.body(
    size: size,
    weight: FontWeight.w500,
    height: 1.44,
    color: const Color(0xE6FFFFFF),
  );

  @override
  Widget build(BuildContext context) => Pad(
    padding: const EdgeInsets.symmetric(horizontal: _StanceWholeState._side),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          voice.label,
          style: labelStyle.copyWith(
            // Lighter than the light it stands in.
            color: tone == null
                ? const Color(0xB8FFFFFF)
                : Color.lerp(tone, Colors.white, .3),
          ),
        ),
        const SizedBox(height: gap),
        DailyTitle(
          voice.title,
          size: set.title,
          color: const Color(0xFFF7F6F2),
        ),
        if (text case final String text) ...[
          const SizedBox(height: under),
          Text(text, style: bodyOf(set.body)),
        ],
      ],
    ),
  );
}

/// Which voice is speaking, of how many.
class _VoiceDots extends StatelessWidget {
  const _VoiceDots({
    required this.pages,
    required this.count,
    required this.on,
  });

  final PageController pages;
  final int count;
  final int on;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AnimatedBuilder(
      animation: pages,
      builder: (context, _) {
        final double page =
            pages.hasClients && pages.position.hasContentDimensions
            ? (pages.page ?? on.toDouble())
            : on.toDouble();
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < count; i++)
              Container(
                width: 6 + 16 * (1 - (page - i).abs()).clamp(0, 1),
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: Color.lerp(
                    const Color(0x4DFFFFFF),
                    const Color(0xFFF2F1EC),
                    (1 - (page - i).abs()).clamp(0, 1),
                  ),
                  borderRadius: rounded(3),
                ),
              ),
          ],
        );
      },
    ),
  );
}

/// A light from each edge of the page, the cold one on the left and the
/// warm one on the right, as strong as its side is speaking: a bright line
/// on the edge itself, and the glow it throws across the dark.
class _EdgeLights extends CustomPainter {
  const _EdgeLights({
    required this.left,
    required this.right,
    required this.no,
    required this.yes,
    required this.at,
  });

  final double left, right;
  final Color no, yes;

  /// How far down the page the light is brightest.
  final double at;

  @override
  void paint(Canvas canvas, Size size) {
    void light(double x, Color colour, double much) {
      if (much <= .01) return;
      final double y = size.height * at;
      final Rect all = Offset.zero & size;
      // The glow: taller than wide, so it reads as an edge and not a ball.
      final double rx = size.width * (.66 + .3 * much);
      final double ry = size.height * .5;
      canvas
        ..save()
        ..clipRect(all)
        ..translate(x, y)
        ..scale(rx, ry)
        ..drawCircle(
          Offset.zero,
          1,
          Paint()
            ..shader = RadialGradient(
              colors: [
                for (final double a in const [.62, .44, .25, .1, .025, 0])
                  colour.withValues(alpha: a * much),
              ],
              stops: const [0, .22, .44, .66, .84, 1],
            ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1)),
        )
        ..restore()
        // The line on the edge.
        ..drawRect(
          Rect.fromCenter(center: Offset(x, y), width: 5, height: ry * 1.7),
          Paint()
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5)
            ..shader =
                LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colour.withValues(alpha: 0),
                    Color.lerp(
                      colour,
                      Colors.white,
                      .5,
                    )!.withValues(alpha: .95 * much),
                    colour.withValues(alpha: 0),
                  ],
                ).createShader(
                  Rect.fromCenter(
                    center: Offset(x, y),
                    width: 5,
                    height: ry * 1.7,
                  ),
                ),
        );
    }

    light(0, no, left);
    light(size.width, yes, right);
  }

  @override
  bool shouldRepaint(_EdgeLights old) =>
      old.left != left ||
      old.right != right ||
      old.no != no ||
      old.yes != yes ||
      old.at != at;
}

/// The colour of standing at [at]: one end's, the other's, pale between.
Color stanceTone(double at, Color no, Color yes) => Color.lerp(
  const Color(0xFFF2F1EC),
  at < 0 ? no : yes,
  Curves.easeOut.transform(at.abs().clamp(0, 1)),
)!;

class _End extends StatelessWidget {
  const _End(this.word, this.colour, this.align);

  final String word;
  final Color colour;
  final TextAlign align;

  static TextStyle get style => AppText.body(size: 14, weight: FontWeight.w600);

  /// How many are on its side, beside its word.
  static TextStyle get figure =>
      const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFFF2F1EC));

  @override
  Widget build(BuildContext context) => Text(
    word,
    textAlign: align,
    style: style.copyWith(color: colour),
  );
}

/// The scale: fine marks that rise and light where the finger is.
class _Scale extends StatelessWidget {
  const _Scale({
    super.key,
    required this.at,
    required this.first,
    required this.no,
    required this.yes,
    required this.says,
    required this.onMove,
    required this.onSettle,
    this.tall = 108,
  });

  final double tall;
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
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) {
            onMove(from(d.localPosition));
            onSettle();
          },
          onHorizontalDragStart: (d) => onMove(from(d.localPosition)),
          onHorizontalDragUpdate: (d) => onMove(from(d.localPosition)),
          onHorizontalDragEnd: (_) => onSettle(),
          child: SizedBox(
            height: tall,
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
    final double mid = size.height / 2;
    double x(double v) => across(v, size.width, knob);
    final double here = x(at);
    final Color tone = stanceTone(at, no, yes);
    light(canvas, Offset(here, mid), at, tone);
    final Paint line = Paint()
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < marks; i++) {
      final double v = i / (marks - 1) * 2 - 1;
      final double to = across(v, size.width);
      final double near = nearness(to - here);
      final double tall = half(near);
      line.color = stanceTone(v, no, yes).withValues(alpha: .34 + .66 * near);
      canvas.drawLine(Offset(to, mid - tall), Offset(to, mid + tall), line);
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
    ways(canvas, Offset(here, mid), 1);
  }

  /// Where a place stands across a line [wide] long, for a thing that takes
  /// [half] on either side of it: whole at both ends. The marks run from one
  /// end of the line to the other.
  static double across(double v, double wide, [double half = 1.2]) =>
      half + (v + 1) / 2 * (wide - 2 * half);

  /// The light standing at [at] throws on the page.
  static void light(Canvas canvas, Offset here, double at, Color tone) =>
      canvas.drawCircle(
        here,
        150,
        Paint()
          ..shader = RadialGradient(
            colors: [
              tone.withValues(alpha: .1 + .22 * at.abs()),
              tone.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: here, radius: 150)),
      );

  /// How near a mark [off] points away is, 1 being under the finger, and how
  /// tall it stands for it.
  static double nearness(double off) => math.exp(-off * off / (46 * 46));
  static double half(double near) => 7 + 25 * near;

  /// Which way the knob goes.
  static void ways(Canvas canvas, Offset at, double alpha) {
    final Paint arrow = Paint()
      ..color = Color.fromRGBO(10, 10, 12, alpha.clamp(0, 1))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final int way in const [-1, 1]) {
      canvas.drawPath(
        Path()
          ..moveTo(at.dx + way * 5, at.dy - 5)
          ..lineTo(at.dx + way * 10, at.dy)
          ..lineTo(at.dx + way * 5, at.dy + 5),
        arrow,
      );
    }
  }

  @override
  bool shouldRepaint(ScalePainter old) =>
      old.at != at || old.first != first || old.no != no || old.yes != yes;
}
