import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import '../../models/scene.dart';
import '../../theme.dart';

/// Plays a [CluesScene]: evidence cards laid on the table one by one, and a
/// guess the reader may make whenever they dare.
///
/// From the top: what a right answer is worth now, in big figures, beside
/// one line that says what to do (pick now, or turn the next clue) — a
/// meter of one segment per clue once locked;
/// the table, where each new card lands on top of the last and the older
/// ones stay visible as edges, each with its number and short name (tap an
/// edge to bring that card back to the front); the suspects as chips; and
/// at the foot the face-down pile, labelled "Next clue" with its count,
/// beside "Tap your pick" pointing up at the suspects, which becomes the
/// lock-in button once one is picked. Nothing is drawn with an outline.
///
/// Once locked, the rest of the pile is dealt, each wrong suspect is struck
/// through and stamped with the number of the clue that ruled it out, the
/// decisive clue turns over in solid ink, and the scene's `why` line says
/// why that one settled it. The verdict is carried by words, numbers and
/// marks, never by colour or motion alone, and the end state is the same
/// with animations off.
class CluesSceneView extends StatefulWidget {
  final CluesScene scene;
  final Color ink;
  final Color ground;
  const CluesSceneView({
    super.key,
    required this.scene,
    required this.ink,
    required this.ground,
  });

  @override
  State<CluesSceneView> createState() => _CluesSceneViewState();
}

class _CluesSceneViewState extends State<CluesSceneView>
    with TickerProviderStateMixin {
  /// Cards turned face up during play.
  int _seen = 1;

  /// The card at the front of the table.
  int _focus = 0;
  int? _pick;

  /// Cards that had been seen when the reader locked in; null before.
  int? _lockedAt;

  /// The reader chose a card to read after locking in: the reveal stops
  /// pulling the decisive one to the front.
  bool _refocused = false;

  /// One card landing, and the meter draining a segment with it.
  late final AnimationController _lay = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  /// Deal the rest, strike the suspects, turn the decisive card: one clock,
  /// so it stays in step and a test can run it to the end.
  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  // On arrival the face-down pile lifts twice, so it is seen to be
  // something to tap. The first part of the controller is the wait; no
  // Timer, which would outlive a disposed widget and hang a test.
  late final AnimationController _nudge = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  );
  bool _started = false;

  CluesScene get _s => widget.scene;
  int get _n => _s.clues.length;
  bool get _locked => _lockedAt != null;
  bool get _still => MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (_still) {
      _lay.value = 1;
    } else {
      _lay.forward();
      _nudge.forward();
    }
  }

  /// A different card in the same place starts over.
  @override
  void didUpdateWidget(CluesSceneView old) {
    super.didUpdateWidget(old);
    if (old.scene.raw != widget.scene.raw) {
      _seen = 1;
      _focus = 0;
      _pick = null;
      _lockedAt = null;
      _refocused = false;
      _reveal.value = 0;
      _lay.value = 1;
    }
  }

  @override
  void dispose() {
    _lay.dispose();
    _reveal.dispose();
    _nudge.dispose();
    super.dispose();
  }

  // ---- moves ----

  void _draw() {
    if (_locked || _seen >= _n) return;
    HapticFeedback.selectionClick();
    _nudge.stop();
    setState(() {
      _seen++;
      _focus = _seen - 1;
    });
    if (_still) {
      _lay.value = 1;
    } else {
      _lay.forward(from: 0);
    }
  }

  void _choose(int option) {
    if (_locked) return;
    HapticFeedback.selectionClick();
    setState(() => _pick = _pick == option ? null : option);
  }

  void _bringForward(int card) {
    if (card == _frontCard) return;
    HapticFeedback.selectionClick();
    setState(() {
      _focus = card;
      if (_locked) _refocused = true;
    });
  }

  void _lock() {
    if (_locked || _pick == null) return;
    HapticFeedback.lightImpact();
    _nudge.stop();
    _lay.value = 1;
    setState(() => _lockedAt = _seen);
    if (_still) {
      _reveal.value = 1;
    } else {
      _reveal.forward();
    }
  }

  // ---- the reveal's clock ----

  double _span(double from, double length, [Curve curve = Curves.easeOut]) =>
      curve.transform(((_reveal.value - from) / length).clamp(0.0, 1.0));

  /// How far card [c] has landed, 0 (still in the pile) to 1.
  double _landed(int c) {
    final at = _lockedAt;
    if (at == null || c < at) {
      if (c > _seen - 1) return 0;
      return c == _seen - 1 ? Curves.easeOutCubic.transform(_lay.value) : 1;
    }
    return _span((c - at) * 0.09, 0.2, Curves.easeOutCubic);
  }

  /// When the reveal pulls the decisive card forward.
  static const _turnAt = 0.66;

  int get _frontCard {
    if (!_locked) return _focus;
    if (_refocused) return _focus;
    if (_reveal.value >= _turnAt) return _s.decisive;
    var last = 0;
    for (var c = 0; c < _n; c++) {
      if (_landed(c) > 0) last = c;
    }
    return last;
  }

  /// The decisive card turning over to solid ink.
  double get _turn => _span(_turnAt, 0.16, Curves.easeInOut);

  /// The `why` line arriving.
  double get _noteIn => _span(0.82, 0.18);

  /// Strike-through progress for each option: wrong ones in the order the
  /// clues ruled them out.
  double _strike(int option) {
    if (!_locked || option == _s.answer) return 0;
    final wrong = [
      for (var o = 0; o < _s.options.length; o++)
        if (o != _s.answer) o,
    ]..sort((a, b) => _s.outBy(a).compareTo(_s.outBy(b)));
    return _span(0.46 + wrong.indexOf(option) * 0.07, 0.16);
  }

  bool get _right => _pick == _s.answer;

  // ---- score ----

  /// Points on the counter and filled segments of the meter, as reals so
  /// both can drain smoothly.
  (double, double) get _score {
    final at = _lockedAt;
    if (at != null) {
      final kept = _s.pointsAfter(at).toDouble();
      final segs = (_n - at + 1).toDouble();
      if (_right) return (kept, segs);
      final d = _span(0.12, 0.4, Curves.easeInOut);
      return (kept * (1 - d), segs * (1 - d));
    }
    final now = _s.pointsAfter(_seen).toDouble();
    final segs = (_n - _seen + 1).toDouble();
    if (_seen == 1) return (now, segs);
    final g = Curves.easeInOut.transform(_lay.value);
    final before = _s.pointsAfter(_seen - 1).toDouble();
    return (before + (now - before) * g, segs + 1 - g);
  }

  // ---- build ----

  @override
  Widget build(BuildContext context) {
    final ink = widget.ink;
    final l10n = context.l10n;

    return LayoutBuilder(
      builder: (context, box) {
        final h = box.maxHeight;
        final tight = h < 400;
        final rows = _oneRow(box.maxWidth, 48)
            ? 1
            : (_s.options.length + 1) ~/ 2;
        final headerH = h < 320 ? 30.0 : (tight ? 34.0 : 40.0);
        // Once locked the suspects are no longer buttons: they give the
        // evidence some of their height back.
        final chipH = _locked ? (tight ? 34.0 : 40.0) : (tight ? 44.0 : 48.0);
        final chipGap = tight ? 6.0 : 8.0;
        final footerH = h < 320 ? 48.0 : (tight ? 52.0 : 56.0);
        final gap = h < 320 ? 6.0 : (tight ? 8.0 : 12.0);
        final chipsH = rows * chipH + (rows - 1) * chipGap;
        final tableH = math.max(0.0, h - headerH - chipsH - footerH - gap * 3);

        return GestureDetector(
          // A tap that misses a control is still a tap at the evidence, not
          // a request to turn the card over; once locked, the card is free.
          behavior: HitTestBehavior.opaque,
          onTap: _locked ? null : () {},
          child: AnimatedBuilder(
            animation: Listenable.merge([_lay, _reveal, _nudge]),
            builder: (context, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: headerH, child: _header(headerH)),
                SizedBox(height: gap),
                SizedBox(
                  height: tableH,
                  width: box.maxWidth,
                  child: _table(box.maxWidth, tableH, tight),
                ),
                SizedBox(height: gap),
                SizedBox(height: chipsH, child: _chips(chipH, chipGap)),
                SizedBox(height: gap),
                SizedBox(
                  height: footerH,
                  child: _locked
                      ? Opacity(
                          opacity: _noteIn,
                          child: _CluesNote(
                            text: _s.why,
                            ink: ink,
                            size: tight ? 13 : 14,
                          ),
                        )
                      : _footer(l10n),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _header(double height) {
    final (points, segs) = _score;
    final shown = points.round();
    return Semantics(
      label: context.l10n.sceneNOfM(math.min(_seen, _n), _n),
      value: '$shown',
      child: ExcludeSemantics(
        child: Row(
          children: [
            _CluesTiles(
              value: shown,
              height: height,
              ink: widget.ink,
              ground: widget.ground,
            ),
            SizedBox(width: height * 0.4),
            Expanded(
              // Before the lock: what to do, in one line beside what a
              // right answer is worth now. After: the meter of what it kept.
              child: _locked
                  ? SizedBox(
                      height: height * 0.36,
                      child: CustomPaint(
                        painter: _CluesMeterPainter(
                          segments: _n,
                          filled: segs,
                          ink: widget.ink,
                        ),
                      ),
                    )
                  : Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        context.l10n.sceneCluesHint,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          size: height < 38 ? 13 : 14,
                          weight: FontWeight.w700,
                          height: 1.15,
                          color: widget.ink,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _table(double width, double height, bool tight) {
    final ink = widget.ink;
    final ground = widget.ground;
    final reduce = _still;
    final rowH = tight ? 24.0 : 32.0;
    final front = _frontCard;

    final laid = [
      for (var c = 0; c < _n; c++)
        if (_landed(c) > 0) c,
    ];
    final behind = [...laid]..remove(front);

    // The edges of the cards behind take a fixed band each, so the front
    // card keeps one size for the whole game; on a short table they give
    // way first, down to a sliver.
    final minFront = math.max(56.0, height * 0.5);
    var edge = _n > 1 ? ((height - minFront) / (_n - 1)).clamp(6.0, rowH) : 0.0;
    // An edge too thin for its name is a sliver, not a blank band: the
    // front card takes the room.
    if (edge < 18) edge = 7;
    // The front card takes whatever the edges behind it leave, so the first
    // clue is set large and each new card makes room for one more edge.
    final frontH = math.max(0.0, height - edge * behind.length);
    final cardW = width - 8;

    final children = <Widget>[];
    for (final c in [...behind, front]) {
      final isFront = c == front;
      final top = isFront
          ? height - frontH
          : height - frontH - (behind.length - behind.indexOf(c)) * edge;
      final land = _landed(c);
      // Each card lies a few points off true, as a hand would leave it.
      const jitter = [0.0, 6.0, 2.0, 7.0, 4.0];
      final decisive = _locked && c == _s.decisive ? _turn : 0.0;
      final card = _CluesCard(
        number: c + 1,
        tag: _s.clues[c].tag,
        text: _s.clues[c].text,
        outs: _locked && _reveal.value >= 0.46
            ? _s.clues[c].rulesOut.length
            : 0,
        rowH: rowH,
        // A sliver too thin for its name shows only the card's edge.
        named: isFront || edge >= 18,
        turned: decisive,
        front: isFront,
        ink: ink,
        ground: ground,
      );
      final l10n = context.l10n;
      final label = l10n.sceneNOfM(c + 1, _n);
      children.add(
        AnimatedPositioned(
          key: ValueKey(c),
          duration: reduce ? Duration.zero : const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          left: jitter[c],
          width: cardW,
          top: top,
          height: frontH,
          child: Transform.translate(
            // Landing: in from the pile at the bottom left, turning flat.
            offset: Offset(
              -(1 - land) * width * 0.3,
              (1 - land) * (frontH * 0.8 + 60),
            ),
            child: Transform.rotate(
              angle: -(1 - land) * 0.14,
              child: Opacity(
                opacity: land.clamp(0.0, 1.0),
                child: isFront
                    ? Semantics(
                        liveRegion: true,
                        label: label,
                        value: _s.clues[c].text,
                        child: ExcludeSemantics(child: card),
                      )
                    : Semantics(
                        button: true,
                        label: '$label, ${_s.clues[c].tag}',
                        onTap: () => _bringForward(c),
                        child: ExcludeSemantics(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _bringForward(c),
                            child: card,
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ),
      );
    }
    return Stack(clipBehavior: Clip.none, children: children);
  }

  /// Whether every suspect fits on one row at a readable size, which
  /// leaves the table a row's height more for the evidence.
  bool _oneRow(double width, double chipH) {
    final n = _s.options.length;
    if (n > 3) return false;
    final gap = 8.0;
    final room = (width - gap * (n - 1)) / n - chipH * 0.64 - 4;
    for (final o in _s.options) {
      final tp = TextPainter(
        text: TextSpan(
          text: o,
          style: AppText.display(
            size: 15,
            weight: FontWeight.w700,
            spacing: -0.2,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      final w = tp.width;
      tp.dispose();
      if (w > room) return false;
    }
    return true;
  }

  Widget _chips(double chipH, double gap) {
    final l10n = context.l10n;
    final opts = _s.options;
    return LayoutBuilder(
      builder: (context, box) {
        final single = _oneRow(box.maxWidth, 48);
        final half = single
            ? (box.maxWidth - gap * (opts.length - 1)) / opts.length
            : (box.maxWidth - gap) / 2;
        // One size for every suspect: the largest at which each fits its
        // chip on one line, with room for a tick.
        var font = (chipH * 0.4).clamp(14.0, 18.0);
        for (var o = 0; o < opts.length; o++) {
          final full = !single && o == opts.length - 1 && opts.length.isOdd;
          final room = (full ? box.maxWidth : half) - chipH * 0.64 - font - 8;
          final tp = TextPainter(
            text: TextSpan(
              text: opts[o],
              style: AppText.display(
                size: font,
                weight: FontWeight.w700,
                spacing: -0.2,
              ),
            ),
            textDirection: TextDirection.ltr,
            maxLines: 1,
          )..layout();
          if (tp.width > room) font = font * room / tp.width;
          tp.dispose();
        }
        font = font.clamp(12.0, 18.0);
        final chips = <Widget>[];
        for (var o = 0; o < opts.length; o++) {
          final full = !single && o == opts.length - 1 && opts.length.isOdd;
          final strike = _strike(o);
          final truth = _locked && o == _s.answer ? _span(0.62, 0.2) : 0.0;
          final out = _s.outBy(o);
          final chip = _CluesChip(
            label: opts[o],
            picked: _pick == o,
            locked: _locked,
            strike: strike,
            truth: truth,
            outBy: out >= 0 ? out + 1 : null,
            you: _locked ? l10n.sceneYou : null,
            height: chipH,
            font: font,
            ink: widget.ink,
            ground: widget.ground,
          );
          String value;
          if (!_locked) {
            value = '';
          } else if (o == _s.answer) {
            value = l10n.sceneTruth;
          } else {
            value = '✕ ${l10n.sceneNOfM(out + 1, _n)}';
          }
          chips.add(
            SizedBox(
              width: full ? box.maxWidth : half,
              height: chipH,
              child: Semantics(
                button: !_locked,
                selected: _pick == o,
                label: opts[o],
                value: value.isEmpty ? null : value,
                onTap: _locked ? null : () => _choose(o),
                child: ExcludeSemantics(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _locked ? null : () => _choose(o),
                    child: chip,
                  ),
                ),
              ),
            ),
          );
        }
        return Wrap(spacing: gap, runSpacing: gap, children: chips);
      },
    );
  }

  Widget _footer(AppLocalizations l10n) {
    final ink = widget.ink;
    final ground = widget.ground;
    final left = _n - _seen;
    // The pile lifts at 30% and 65% of the nudge: two small breaths.
    double lift(double at) =>
        math.sin(((_nudge.value - at) / 0.18).clamp(0.0, 1.0) * math.pi);
    final breath = (lift(0.3) + lift(0.65)) * 5;

    return Row(
      children: [
        Expanded(
          flex: 5,
          child: Semantics(
            button: left > 0,
            enabled: left > 0,
            label: l10n.sceneNOfM(math.min(_seen + 1, _n), _n),
            onTap: left > 0 ? _draw : null,
            child: ExcludeSemantics(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _draw,
                child: CustomPaint(
                  painter: _CluesPilePainter(
                    left: left,
                    lift: breath,
                    ink: ink,
                    ground: ground,
                  ),
                  // What the pile is for, in words, and which clue is next.
                  child: Transform.translate(
                    offset: Offset(0, -breath),
                    child: Pad(
                      padding: const EdgeInsets.fromLTRB(14, 0, 18, 0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (left > 0)
                            Text(
                              l10n.sceneNextClue,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.body(
                                size: 15,
                                weight: FontWeight.w800,
                                height: 1.15,
                                color: ground,
                              ),
                            ),
                          Text(
                            left > 0
                                ? l10n.sceneNOfM(_seen + 1, _n).toUpperCase()
                                : l10n.sceneNOfM(_n, _n).toUpperCase(),
                            maxLines: 1,
                            style: AppText.label(
                              size: 12,
                              weight: FontWeight.w800,
                              spacing: 1.4,
                              height: 1.2,
                              color: left > 0
                                  ? ground.withValues(alpha: 0.78)
                                  : ink.withValues(alpha: 0.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const Gap.across(10),
        Expanded(
          flex: 5,
          child: _pick == null
              // Until a suspect is picked, the place of the lock says how
              // to get it: a pointer up at the suspects, and the words.
              ? Row(
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CustomPaint(painter: _CluesUpPainter(ink)),
                    ),
                    const Gap.across(8),
                    Expanded(
                      child: Text(
                        l10n.sceneTapToPick,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          size: 15,
                          weight: FontWeight.w800,
                          height: 1.15,
                          color: ink,
                        ),
                      ),
                    ),
                  ],
                )
              : _CluesLockButton(
                  label: l10n.sceneLockIn,
                  ink: ink,
                  ground: ground,
                  onTap: _lock,
                ),
        ),
      ],
    );
  }
}

/// The counter, in three tiles like a station clock, leading zeros dimmed.
class _CluesTiles extends StatelessWidget {
  final int value;
  final double height;
  final Color ink;
  final Color ground;
  const _CluesTiles({
    required this.value,
    required this.height,
    required this.ink,
    required this.ground,
  });

  @override
  Widget build(BuildContext context) {
    final digits = value.clamp(0, 999).toString().padLeft(3, '0');
    final lead = value <= 0 ? 2 : 3 - value.toString().length;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++) ...[
          SizedBox(
            width: height * 0.62,
            height: height,
            child: Center(
              child: Text(
                digits[i],
                style: AppText.display(
                  size: height * 0.9,
                  weight: FontWeight.w800,
                  height: 1,
                  color: i < lead ? ink.withValues(alpha: 0.28) : ink,
                ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// One segment per clue: what a right answer is still worth.
class _CluesMeterPainter extends CustomPainter {
  final int segments;
  final double filled;
  final Color ink;
  _CluesMeterPainter({
    required this.segments,
    required this.filled,
    required this.ink,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const gap = 4.0;
    final w = (size.width - gap * (segments - 1)) / segments;
    final r = Radius.circular(size.height / 2);
    final empty = Paint()..color = ink.withValues(alpha: 0.16);
    final full = Paint()..color = ink;
    for (var i = 0; i < segments; i++) {
      final x = i * (w + gap);
      canvas.drawRRect(RRect.fromLTRBR(x, 0, x + w, size.height, r), empty);
      final f = (filled - i).clamp(0.0, 1.0);
      if (f > 0) {
        canvas.drawRRect(
          RRect.fromLTRBR(x, 0, x + w * f, size.height, r),
          full,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_CluesMeterPainter old) =>
      old.filled != filled || old.segments != segments || old.ink != ink;
}

/// One evidence card: its number and short name along the top edge, which
/// is all that shows once another card lies over it, and the clue itself
/// set as large as the card allows.
class _CluesCard extends StatelessWidget {
  final int number;
  final String tag;
  final String text;

  /// Options this card ruled out, marked once the reveal has struck them.
  final int outs;
  final double rowH;
  final bool named;

  /// 0 → 1: the decisive card turning to solid ink.
  final double turned;
  final bool front;
  final Color ink;
  final Color ground;
  const _CluesCard({
    required this.number,
    required this.tag,
    required this.text,
    required this.outs,
    required this.rowH,
    required this.named,
    required this.turned,
    required this.front,
    required this.ink,
    required this.ground,
  });

  @override
  Widget build(BuildContext context) {
    // A slab a shade off the card, on a darker edge, with no rule round
    // it; the front card a shade lighter than those under it.
    final tint = front ? 0.13 : 0.2;
    final paper = Color.lerp(
      Color.alphaBlend(ink.withValues(alpha: tint), ground),
      ink,
      turned,
    )!;
    final face = Color.lerp(ink, ground, turned)!;
    const pad = 14.0;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: paper,
        borderRadius: rounded(16),
        boxShadow: [
          BoxShadow(
            color: Color.alphaBlend(ink.withValues(alpha: 0.34), ground),
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: rounded(16),
        child: LayoutBuilder(
          builder: (context, box) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: math.min(rowH, box.maxHeight),
                child: !named
                    ? null
                    : Pad(
                        padding: const EdgeInsets.symmetric(horizontal: pad),
                        child: Row(
                          children: [
                            Text(
                              '$number',
                              style: AppText.display(
                                size: rowH * 0.6,
                                weight: FontWeight.w800,
                                height: 1,
                                color: face,
                              ),
                            ),
                            SizedBox(width: rowH * 0.32),
                            Expanded(
                              child: Text(
                                tag,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.body(
                                  size: math.max(12, rowH * 0.46),
                                  weight: FontWeight.w800,
                                  height: 1,
                                  color: face.withValues(alpha: 0.78),
                                ),
                              ),
                            ),
                            for (var i = 0; i < outs; i++)
                              Pad(
                                padding: const EdgeInsets.only(left: 4),
                                child: SizedBox.square(
                                  dimension: rowH * 0.36,
                                  child: CustomPaint(
                                    painter: _CluesCrossPainter(face, 2),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
              ),
              if (box.maxHeight > rowH + 20)
                Expanded(
                  child: Pad(
                    padding: const EdgeInsets.fromLTRB(pad, 0, pad, 12),
                    child: _CluesFit(
                      text: text,
                      min: 13,
                      max: 32,
                      style: (s) => AppText.display(
                        size: s,
                        weight: FontWeight.w600,
                        height: 1.18,
                        spacing: -0.1 - s * 0.01,
                        color: face,
                      ),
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

/// Text set at the largest size between [min] and [max] that fits its box;
/// below [min] it keeps [min] and ends in an ellipsis rather than spill.
class _CluesFit extends StatelessWidget {
  final String text;
  final double min;
  final double max;
  final TextStyle Function(double) style;
  const _CluesFit({
    required this.text,
    required this.min,
    required this.max,
    required this.style,
  });

  bool _fits(double s, double w, double h) {
    final st = style(s);
    for (final word in text.split(' ')) {
      final p = TextPainter(
        text: TextSpan(text: word, style: st),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      if (p.width > w) return false;
    }
    final p = TextPainter(
      text: TextSpan(text: text, style: st),
      textDirection: TextDirection.ltr,
      // A little narrower than the box: the widget below breaks its lines
      // a hair sooner than this painter, and a clue that fitted here by a
      // point lost its last words to an ellipsis there (owner's photo, 21
      // December 2026).
    )..layout(maxWidth: w * 0.96);
    final fits = p.height <= h - 1;
    p.dispose();
    return fits;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      var size = min;
      if (w.isFinite && h.isFinite && w > 0 && h > 0) {
        if (_fits(max, w, h)) {
          size = max;
        } else {
          var lo = min, hi = max;
          while (hi - lo > 0.5) {
            final mid = (lo + hi) / 2;
            if (_fits(mid, w, h)) {
              lo = mid;
            } else {
              hi = mid;
            }
          }
          size = lo;
        }
      }
      final st = style(size);
      final probe = TextPainter(
        text: TextSpan(text: 'Ag', style: st),
        textDirection: TextDirection.ltr,
      )..layout();
      final lineH = probe.height;
      probe.dispose();
      final lines = math.max(1, (h / lineH).floor());
      return Align(
        alignment: Alignment.topLeft,
        child: Text(
          text,
          maxLines: lines,
          overflow: TextOverflow.ellipsis,
          textScaler: TextScaler.noScaling,
          style: st,
        ),
      );
    },
  );
}

/// A suspect. Before the lock: outlined, solid when picked. After: the
/// answer solid with a tick, every other struck through, faded, and stamped
/// with the number of the clue that ruled it out; the reader's own pick
/// carries a "you" tab on its top edge.
class _CluesChip extends StatelessWidget {
  final String label;
  final bool picked;
  final bool locked;
  final double strike;
  final double truth;
  final int? outBy;
  final String? you;
  final double height;
  final double font;
  final Color ink;
  final Color ground;
  const _CluesChip({
    required this.font,
    required this.label,
    required this.picked,
    required this.locked,
    required this.strike,
    required this.truth,
    required this.outBy,
    required this.you,
    required this.height,
    required this.ink,
    required this.ground,
  });

  @override
  Widget build(BuildContext context) {
    // Before the lock, the pick is solid. After, solidity belongs to the
    // truth alone; the pick keeps a heavy outline and its tab.
    final solid = locked ? truth : (picked ? 1.0 : 0.0);
    final fill = Color.lerp(
      ink.withValues(alpha: locked ? 0.08 : 0.13),
      ink,
      solid,
    )!;
    final face = Color.lerp(ink, ground, solid)!;
    final fade = 1 - strike * 0.6;
    final r = rounded(height * 0.32);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: Opacity(
            opacity: fade,
            child: Container(
              decoration: BoxDecoration(color: fill, borderRadius: r),
              padding: margins(
                context,
                EdgeInsets.symmetric(horizontal: height * 0.32),
              ),
              child: Row(
                children: [
                  Flexible(
                    child: CustomPaint(
                      foregroundPainter: strike > 0
                          ? _CluesStrikePainter(strike, face)
                          : null,
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.display(
                          size: font,
                          weight: FontWeight.w700,
                          height: 1.1,
                          spacing: -0.2,
                          color: face,
                        ),
                      ),
                    ),
                  ),
                  if (truth > 0) ...[
                    const Gap.across(8),
                    Opacity(
                      opacity: truth,
                      child: SizedBox.square(
                        dimension: font * 0.9,
                        child: CustomPaint(painter: _CluesTickPainter(face)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        // The stamp: which clue struck this one off.
        if (outBy != null && strike > 0)
          Positioned(
            right: -5,
            top: -7,
            child: Opacity(
              opacity: strike,
              child: Transform.scale(
                scale: 1.4 - 0.4 * strike,
                child: _CluesStamp(
                  number: outBy!,
                  size: (height * 0.5).clamp(20.0, 24.0),
                  ink: ink,
                  ground: ground,
                ),
              ),
            ),
          ),
        if (locked && picked && you != null)
          Positioned(
            left: height * 0.3,
            top: -8,
            child: Container(
              padding: margins(
                context,
                const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              ),
              decoration: BoxDecoration(
                color: truth > 0.5 ? ground : ink,
                borderRadius: rounded(6),
              ),
              child: Text(
                you!,
                style: AppText.label(
                  size: 12,
                  weight: FontWeight.w800,
                  height: 1.1,
                  color: truth > 0.5 ? ink : ground,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A round ink stamp: a cross and the clue's number.
class _CluesStamp extends StatelessWidget {
  final int number;
  final double size;
  final Color ink;
  final Color ground;
  const _CluesStamp({
    required this.number,
    required this.size,
    required this.ink,
    required this.ground,
  });

  @override
  Widget build(BuildContext context) => Container(
    height: size,
    padding: margins(context, EdgeInsets.symmetric(horizontal: size * 0.26)),
    decoration: BoxDecoration(color: ink, borderRadius: rounded(size / 2)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: size * 0.34,
          child: CustomPaint(painter: _CluesCrossPainter(ground, 1.8)),
        ),
        SizedBox(width: size * 0.16),
        Text(
          '$number',
          style: AppText.display(
            size: size * 0.6,
            weight: FontWeight.w800,
            height: 1,
            color: ground,
          ),
        ),
      ],
    ),
  );
}

class _CluesCrossPainter extends CustomPainter {
  final Color color;
  final double width;
  _CluesCrossPainter(this.color, this.width);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset.zero, Offset(size.width, size.height), p);
    canvas.drawLine(Offset(size.width, 0), Offset(0, size.height), p);
  }

  @override
  bool shouldRepaint(_CluesCrossPainter old) =>
      old.color != color || old.width != width;
}

class _CluesTickPainter extends CustomPainter {
  final Color color;
  _CluesTickPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.08, h * 0.55)
        ..lineTo(w * 0.38, h * 0.84)
        ..lineTo(w * 0.94, h * 0.18),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CluesTickPainter old) => old.color != color;
}

/// A line drawn through a struck-off name, left to right.
class _CluesStrikePainter extends CustomPainter {
  final double t;
  final Color color;
  _CluesStrikePainter(this.t, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * 0.56;
    canvas.drawLine(
      Offset(-2, y),
      Offset(-2 + (size.width + 4) * t, y),
      Paint()
        ..color = color
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_CluesStrikePainter old) =>
      old.t != t || old.color != color;
}

/// The face-down pile: one card back per clue still to come, stacked a
/// little offset, solid ink, the ones under it a shade lighter. Empty, a
/// faint slab where it was.
class _CluesPilePainter extends CustomPainter {
  final int left;
  final double lift;
  final Color ink;
  final Color ground;
  _CluesPilePainter({
    required this.left,
    required this.lift,
    required this.ink,
    required this.ground,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final r = Radius.circular(math.min(18, size.height * 0.34));
    const step = 3.0;
    final depth = math.min(left, 4);
    final base = Rect.fromLTWH(
      0,
      depth > 1 ? step * (depth - 1) / 2 : 0,
      size.width - step * math.max(0, depth - 1),
      size.height - step * math.max(0, depth - 1),
    );
    if (left == 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Offset.zero & size, r),
        Paint()..color = ink.withValues(alpha: 0.08),
      );
      return;
    }
    // From the bottom card up; the top one breathes with the nudge.
    for (var i = depth - 1; i >= 0; i--) {
      final dy = i == 0 ? -lift : 0.0;
      final rect = base.shift(Offset(step * i, -step * i / 2 + dy));
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, r),
        Paint()
          ..color = i == 0
              ? ink
              : Color.alphaBlend(ink.withValues(alpha: 0.55), ground),
      );
    }
  }

  @override
  bool shouldRepaint(_CluesPilePainter old) =>
      old.left != left ||
      old.lift != lift ||
      old.ink != ink ||
      old.ground != ground;
}

/// A small arrow pointing up at the suspects.
class _CluesUpPainter extends CustomPainter {
  final Color color;
  _CluesUpPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawLine(Offset(w / 2, h * 0.9), Offset(w / 2, h * 0.12), p);
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.18, h * 0.42)
        ..lineTo(w / 2, h * 0.1)
        ..lineTo(w * 0.82, h * 0.42),
      p,
    );
  }

  @override
  bool shouldRepaint(_CluesUpPainter old) => old.color != color;
}

class _CluesLockButton extends StatelessWidget {
  final String label;
  final Color ink;
  final Color ground;
  final VoidCallback onTap;
  const _CluesLockButton({
    required this.label,
    required this.ink,
    required this.ground,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    onTap: onTap,
    child: ExcludeSemantics(
      child: Material(
        color: ink,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashColor: ground.withValues(alpha: 0.2),
          highlightColor: ground.withValues(alpha: 0.1),
          child: SizedBox.expand(
            child: Center(
              child: Text(
                label,
                style: AppText.label(
                  size: 14,
                  weight: FontWeight.w800,
                  spacing: 1.4,
                  color: ground,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _CluesNote extends StatelessWidget {
  final String text;
  final Color ink;
  final double size;
  const _CluesNote({required this.text, required this.ink, required this.size});

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Align(
      alignment: Alignment.topLeft,
      child: Text(
        text,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: AppText.body(
          size: size,
          weight: FontWeight.w600,
          height: 1.25,
          color: ink.withValues(alpha: 0.92),
        ),
      ),
    ),
  );
}
