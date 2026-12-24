/// Something to have a view on (daily_card_block.dart, the kind `side`):
/// wide cards in a row, each a claim and a scale from one end to the other
/// to stand anywhere on, the middle too. Once the reader has said, a page
/// has the best that can be said each way, the far side first, each on its
/// own colour, a question to leave with, and the scale again: who moves
/// after reading sees where they began.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
  });

  final double? at;
  final StanceWords words;
  final Color no, yes;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: AnimatedSwitcher(
      duration: Duration(
        milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 160,
      ),
      child: Text(
        at == null ? words.slide : words.places[_place(at!)],
        key: ValueKey(at == null ? -1 : _place(at!)),
        textAlign: TextAlign.center,
        style: AppText.body(
          size: 16,
          weight: FontWeight.w600,
          color: at == null
              ? const Color(0xCCFFFFFF)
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

/// A claim's page: the scale, both cases and the question to leave with,
/// then the next claim.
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
  final ScrollController _list = ScrollController();

  @override
  void dispose() {
    _list.dispose();
    super.dispose();
  }

  void _next() {
    HapticFeedback.selectionClick();
    setState(() => _on++);
    _list.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final Pill pill = widget.items[_on].pill!;
    final bool last = _on == widget.items.length - 1;
    // Always at night, as the card it comes from.
    return Theme(
      data: buildAstutoTheme(Brightness.dark),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              ListView(
                key: const ValueKey('stance-page'),
                controller: _list,
                padding: EdgeInsets.only(
                  top: safe.top + 76,
                  bottom: safe.bottom + 32,
                ),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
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
                  ),
                ],
              ),
              // What scrolls by goes dark under the clock and the way back.
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: safe.top + 74,
                child: const IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black,
                          Color(0xE6000000),
                          Color(0x00000000),
                        ],
                        stops: [0, .55, 1],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 16,
                top: safe.top + 6,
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
    final Stance? said = widget.said;
    final double? at = _finger ?? said?.at;
    final sides = widget.item.sides;
    final bool still = MediaQuery.disableAnimationsOf(context);
    final Widget scale = _Scale(
      key: const ValueKey('stance-scale'),
      at: at,
      first: said?.first,
      no: no,
      yes: yes,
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
    final Widget claim = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: DailyTitle(widget.item.text('question')!, size: 40),
    );
    if (said == null) {
      // A claim met here first: say where you stand, then hear both.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          claim,
          const SizedBox(height: 60),
          Center(
            child: _PlaceWord(at: at, words: words, no: no, yes: yes),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Column(children: [scale, ends]),
          ),
        ],
      );
    }
    final bool moved = _place(said.first) != _place(said.at);
    // The far side first: it is the one worth hearing.
    final List<int> order = said.first > 0 ? const [1, 0] : const [0, 1];
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: still ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 620),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 22 * (1 - t)),
          child: child,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          claim,
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: stanceTone(said.first, no, yes),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    words.places[_place(said.first)],
                    style: AppText.body(
                      size: 18,
                      weight: FontWeight.w600,
                      color: stanceTone(said.first, no, yes),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          for (final int i in order) ...[
            _Case(
              label: i == 0 ? words.before : words.against,
              colour: i == 0 ? yes : no,
              title: sides[i].title,
              text: sides[i].text,
            ),
            const SizedBox(height: 10),
          ],
          if (widget.item.text('ask') case final String ask)
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 46, 22, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    words.ask,
                    style: AppText.body(
                      size: 16,
                      weight: FontWeight.w600,
                      color: const Color(0x99FFFFFF),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DailyTitle(ask, size: 34),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 52, 22, 0),
            child: Column(
              children: [
                Text(
                  moved && _finger == null ? words.moved : words.now,
                  textAlign: TextAlign.center,
                  style: AppText.body(
                    size: 16,
                    weight: FontWeight.w600,
                    color: const Color(0x99FFFFFF),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  words.places[_place(at!)],
                  textAlign: TextAlign.center,
                  style: AppText.display(
                    size: 28,
                    weight: FontWeight.w600,
                    height: 1.1,
                    color: stanceTone(at, no, yes),
                  ),
                ),
                scale,
                ends,
              ],
            ),
          ),
          if (widget.onNext case final VoidCallback next)
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 44, 22, 0),
              child: DailyButton(
                words.next,
                key: const ValueKey('stance-next'),
                onTap: next,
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

class _End extends StatelessWidget {
  const _End(this.word, this.colour, this.align);

  final String word;
  final Color colour;
  final TextAlign align;

  @override
  Widget build(BuildContext context) => Text(
    word,
    textAlign: align,
    style: AppText.body(size: 14, weight: FontWeight.w600, color: colour),
  );
}

/// The best that can be said one way, on a page of that way's own colour.
class _Case extends StatelessWidget {
  const _Case({
    required this.label,
    required this.colour,
    required this.title,
    required this.text,
  });

  final String label, title, text;
  final Color colour;

  static const Color _ink = Color(0xFF0A0A0C);

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 10),
    constraints: const BoxConstraints(minHeight: 340),
    padding: const EdgeInsets.fromLTRB(22, 22, 22, 26),
    decoration: BoxDecoration(
      color: colour,
      borderRadius: BorderRadius.circular(32),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppText.body(
                size: 16,
                weight: FontWeight.w700,
                color: _ink.withValues(alpha: .66),
              ),
            ),
            const SizedBox(height: 12),
            DailyTitle(title, size: 38, color: _ink),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 34),
          child: Text(
            text,
            style: AppText.body(
              size: 18,
              weight: FontWeight.w500,
              height: 1.42,
              color: _ink,
            ),
          ),
        ),
      ],
    ),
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
