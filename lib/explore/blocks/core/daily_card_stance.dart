/// Something to have a view on (daily_card_block.dart, the kind `side`):
/// wide cards in a row, each a claim and a scale from one end to the other
/// to stand anywhere on, the middle too. Once the reader has said, a page
/// has the best that can be said each way, one voice at a time and the far
/// one first, then a question to leave with; the scale stays over them, and
/// who moves after reading sees where they began.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/l10n.dart';
import '../../../models/pill.dart';
import '../../../remote/knobs.dart';
import '../../../theme.dart';
import '../../../widgets/explore/parts.dart';
import '../../../widgets/ui.dart' show BackCircle;
import '../../explore_block.dart';
import 'daily_card_art.dart';
import 'daily_card_block.dart';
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
  fallback: 302,
  min: 264,
  max: 400,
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

  void _settle(Pill pill, double at) {
    final Stance? was = _of(pill);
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

  void _open(int i) {
    HapticFeedback.lightImpact();
    widget.host.note(widget.section, 'daily card opened', {
      'kind': 'side',
      'pill_id': widget.items[i].pill!.id,
    });
    widget.host.openScreen(
      widget.section,
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 460),
        reverseTransitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (_, _, _) => StancePage(
          items: widget.items,
          start: i,
          words: widget.words,
          of: _of,
          onSettle: _settle,
        ),
        transitionsBuilder: (_, a, _, child) => FadeTransition(
          opacity: CurvedAnimation(parent: a, curve: Curves.easeOutCubic),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double more =
        (MediaQuery.textScalerOf(context).scale(16) / 16 - 1).clamp(0, 1) * .5;
    final double wide = math.min(420, MediaQuery.sizeOf(context).width - 56);
    return SideRow(
      height: kDailyClaim.value * (1 + more) + 4,
      gap: 12,
      count: widget.items.length,
      itemBuilder: (context, i) {
        final DailyItem item = widget.items[i];
        final Pill pill = item.pill!;
        widget.host.seen(widget.section, pill);
        return SizedBox(
          width: wide,
          child: _StanceTile(
            key: ValueKey('stance-${pill.id}'),
            item: item,
            said: _of(pill),
            words: widget.words,
            onSettle: (at) => _settle(pill, at),
            onOpen: () => _open(i),
          ),
        );
      },
    );
  }
}

/// A claim and its scale. The card is lit from its two lower corners, cold
/// on one side and warm on the other, and the side leant to comes up.
class _StanceTile extends StatefulWidget {
  const _StanceTile({
    super.key,
    required this.item,
    required this.said,
    required this.words,
    required this.onSettle,
    required this.onOpen,
  });

  final DailyItem item;
  final Stance? said;
  final StanceWords words;
  final ValueChanged<double> onSettle;
  final VoidCallback onOpen;

  @override
  State<_StanceTile> createState() => _StanceTileState();
}

class _StanceTileState extends State<_StanceTile> {
  /// Where the finger is, while it is down.
  double? _finger;

  void _move(double at) {
    final double to = at.clamp(-1, 1);
    final double? was = _finger ?? widget.said?.at;
    if (was == null || _place(was) != _place(to)) {
      HapticFeedback.selectionClick();
    }
    setState(() => _finger = to);
  }

  void _settle() {
    final double? at = _finger;
    if (at == null) return;
    _finger = null;
    widget.onSettle(at);
  }

  @override
  Widget build(BuildContext context) {
    final StanceWords words = widget.words;
    final Color no = _noOf(widget.item);
    final Color yes = _yesOf(widget.item);
    final double? at = _finger ?? widget.said?.at;
    final double lean = at ?? 0;
    final bool still = MediaQuery.disableAnimationsOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.said == null ? null : widget.onOpen,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFF0C0C10),
          borderRadius: BorderRadius.circular(28),
        ),
        child: CustomPaint(
          painter: _TwoLights(lean, no, yes),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 22, 18, 10),
                  child: DailyHeadline(
                    text: widget.item.text('question')!,
                    min: 18,
                    max: 28,
                    height: 1.08,
                    low: false,
                  ),
                ),
              ),
              _PlaceWord(at: at, words: words, no: no, yes: yes),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: _Scale(
                  key: const ValueKey('stance-scale'),
                  at: at,
                  first: widget.said?.first,
                  no: no,
                  yes: yes,
                  tall: 78,
                  says: (to) => words.places[_place(to.clamp(-1, 1))],
                  onMove: _move,
                  onSettle: _settle,
                ),
              ),
              SizedBox(
                height: 70,
                child: AnimatedSwitcher(
                  duration: Duration(milliseconds: still ? 0 : 320),
                  child: widget.said == null
                      ? Padding(
                          key: const ValueKey('ends'),
                          padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _End(
                                  words.disagree,
                                  no,
                                  TextAlign.start,
                                ),
                              ),
                              Expanded(
                                child: _End(words.agree, yes, TextAlign.end),
                              ),
                            ],
                          ),
                        )
                      : Padding(
                          key: const ValueKey('both'),
                          padding: const EdgeInsets.fromLTRB(14, 2, 14, 14),
                          child: DailyButton(words.both, onTap: widget.onOpen),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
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

/// A claim's page, whole on a phone without scrolling. The claim and its
/// scale stay at the top; under them the reasons come one at a time, the
/// far side's first, then the near one's, then a question to leave with.
/// Whoever speaks lights the page from its own edge, the case against from
/// the left and the case for from the right, as they stand on the scale.
/// The scale can be moved at any moment, and who moves sees where they
/// began.
class StancePage extends StatefulWidget {
  const StancePage({
    super.key,
    required this.items,
    required this.start,
    required this.words,
    required this.of,
    required this.onSettle,
  });

  final List<DailyItem> items;
  final int start;
  final StanceWords words;
  final Stance? Function(Pill pill) of;
  final void Function(Pill pill, double at) onSettle;

  @override
  State<StancePage> createState() => _StancePageState();
}

class _StancePageState extends State<StancePage> {
  late int _on = widget.start;

  void _next() {
    HapticFeedback.selectionClick();
    setState(() => _on++);
  }

  @override
  Widget build(BuildContext context) {
    final Pill pill = widget.items[_on].pill!;
    final bool last = _on == widget.items.length - 1;
    final bool still = MediaQuery.disableAnimationsOf(context);
    // Always at night, as the card it comes from.
    return Theme(
      data: buildAstutoTheme(Brightness.dark),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedSwitcher(
                duration: Duration(milliseconds: still ? 0 : 420),
                child: _StanceWhole(
                  key: ValueKey('whole-${pill.id}'),
                  item: widget.items[_on],
                  said: widget.of(pill),
                  words: widget.words,
                  onSettle: (at) {
                    widget.onSettle(pill, at);
                    setState(() {});
                  },
                  onNext: last ? null : _next,
                ),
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
    super.key,
    required this.item,
    required this.said,
    required this.words,
    required this.onSettle,
    required this.onNext,
  });

  final DailyItem item;
  final Stance? said;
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
    final double? was = _finger ?? widget.said?.at;
    if (was == null || _place(was) != _place(to)) {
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
    if (voices.isEmpty) {
      final double at = _finger ?? 0;
      return (
        (.34 - .66 * at).clamp(0, 1).toDouble(),
        (.34 + .66 * at).clamp(0, 1).toDouble(),
      );
    }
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
    final Stance? said = widget.said;
    final double? at = _finger ?? said?.at;
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final bool still = MediaQuery.disableAnimationsOf(context);
    final List<_Voice> voices = said == null ? const [] : _voices(said);
    return LayoutBuilder(
      builder: (context, box) {
        final double top = safe.top + 64;
        final double room = box.maxHeight - top - safe.bottom - _foot;
        final bool low = room < 640;
        final double wide = math.min(box.maxWidth, 560);
        Widget scale(double tall) => _Scale(
          key: const ValueKey('stance-scale'),
          at: at,
          first: said?.first,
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
        final bool asks =
            said != null &&
            voices[_page].side == 0 &&
            _finger == null &&
            !_again;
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
                      // Beside whoever speaks: under the scale, or level
                      // with it while the claim waits for an answer.
                      at: said == null ? .62 : .68,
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
                padding: EdgeInsets.only(bottom: safe.bottom + _foot),
                child: Center(
                  child: SizedBox(
                    width: wide,
                    child: AnimatedSwitcher(
                      duration: Duration(milliseconds: still ? 0 : 560),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: const Interval(.6, 1),
                      transitionBuilder: (child, a) => FadeTransition(
                        opacity: a,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, .03),
                            end: Offset.zero,
                          ).animate(a),
                          child: child,
                        ),
                      ),
                      child: said == null
                          ? _asked(room, low, place, scale, ends)
                          : _heard(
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
            ),
          ],
        );
      },
    );
  }

  /// A claim met here first: say where you stand, then hear both. The
  /// scale stands where a thumb reaches it.
  Widget _asked(
    double room,
    bool low,
    Widget place,
    Widget Function(double tall) scale,
    Widget ends,
  ) => ConstrainedBox(
    key: const ValueKey('asked'),
    constraints: BoxConstraints(minHeight: room),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(_side, low ? 10 : 24, _side, 24),
          child: DailyTitle(widget.item.text('question')!, size: low ? 34 : 42),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _side),
          child: Column(
            children: [place, const SizedBox(height: 4), scale(108), ends],
          ),
        ),
        const SizedBox(height: 24),
      ],
    ),
  );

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
      key: const ValueKey('heard'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _side),
          child: DailyTitle(claim, size: set.claim),
        ),
        SizedBox(height: set.gap * .6),
        place,
        Padding(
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
        const SizedBox(height: 14),
        _VoiceDots(pages: _pages, count: voices.length, on: _page),
        const SizedBox(height: 16),
        Padding(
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
  Widget build(BuildContext context) => Padding(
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
                  borderRadius: BorderRadius.circular(3),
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
