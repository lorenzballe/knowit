/// Things that are of one side or of the other: a deck of cards in the
/// chapter's colour, each thrown to its side, with a finger or with the two
/// buttons under it. A card thrown comes back and turns over where it lay:
/// which side it was of, and why. One that was right keeps the chapter's
/// colour; one that was not loses it.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import '../../theme.dart';
import '../../widgets/fit_text.dart';
import '../../widgets/pill_card_stack.dart' show kDeckThrow;
import '../../widgets/press_scale.dart';
import '../../widgets/scaled_text.dart';
import '../acts.dart';
import 'stage.dart';

class SortPlay extends StatefulWidget {
  const SortPlay({super.key, required this.act, required this.stage});

  final SortAct act;
  final ActStage stage;

  @override
  State<SortPlay> createState() => _SortPlayState();
}

class _SortPlayState extends State<SortPlay> with TickerProviderStateMixin {
  int _on = 0, _right = 0;

  /// The side the card in front was thrown to, once it was.
  int? _said;

  /// How far the finger has taken it, and where it was let go.
  double _drag = 0, _letGo = 0;

  /// Back to its place; over on its back; away, and the next one up.
  late final AnimationController _home = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  )..addListener(_homing);
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 560),
  );
  late final AnimationController _away = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );

  SortItem get _item => widget.act.items[_on];
  bool get _wasRight => _said == _item.side;
  bool get _still => MediaQuery.disableAnimationsOf(context);
  double get _throw => kDeckThrow.value.toDouble();

  @override
  void dispose() {
    _home.dispose();
    _turn.dispose();
    _away.dispose();
    super.dispose();
  }

  void _homing() => setState(
    () => _drag = _letGo * (1 - Curves.easeOutCubic.transform(_home.value)),
  );

  void _pull(DragUpdateDetails drag) {
    if (_away.isAnimating) return;
    final bool was = _drag.abs() > _throw;
    setState(() => _drag += drag.delta.dx);
    if (!was && _drag.abs() > _throw) HapticFeedback.selectionClick();
  }

  void _release(DragEndDetails drag) {
    if (_away.isAnimating) return;
    final double thrown = drag.velocity.pixelsPerSecond.dx;
    final bool gone = _drag.abs() > _throw || thrown.abs() > 620;
    final bool left = (thrown.abs() > 620 ? thrown : _drag) < 0;
    if (!gone) {
      _comeHome();
    } else if (_said == null) {
      _say(left ? 0 : 1);
    } else if (_on == widget.act.count - 1) {
      // The last one stays where it is: the arrow is the way on.
      _comeHome();
    } else {
      _next(toLeft: left);
    }
  }

  void _comeHome() {
    _letGo = _drag;
    if (_still) {
      setState(() => _drag = 0);
    } else {
      _home.forward(from: 0);
    }
  }

  void _say(int side) {
    if (_said != null) return;
    setState(() => _said = side);
    if (_wasRight) {
      _right++;
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.heavyImpact();
    }
    _comeHome();
    if (_still) {
      _turn.value = 1;
    } else {
      _turn.forward(from: 0);
    }
    if (_on == widget.act.count - 1) {
      widget.stage.done(_right);
    } else {
      widget.stage.at(_on + 1);
    }
  }

  /// The card goes to the side it is of, or where a finger throws it.
  Future<void> _next({bool? toLeft}) async {
    if (_away.isAnimating) return;
    if (_on == widget.act.count - 1) return widget.stage.leave();
    HapticFeedback.selectionClick();
    _home.stop();
    _letGo = (toLeft ?? _item.side == 0) ? -1 : 1;
    if (!_still) await _away.forward(from: 0);
    if (!mounted) return;
    setState(() {
      _on++;
      _said = null;
      _drag = 0;
    });
    _turn.value = 0;
    _away.value = 0;
  }

  @override
  Widget build(BuildContext context) {
    final SortAct act = widget.act;
    final ActStage stage = widget.stage;
    final bool low = MediaQuery.sizeOf(context).height < 640;
    final bool told = _said != null;
    return Pad(
      padding: EdgeInsets.fromLTRB(kActPad, low ? 12 : 24, kActPad, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ActAsk(act.ask, lines: 2),
          Gap(low ? 12 : 22),
          Expanded(child: LayoutBuilder(builder: _deck)),
          Gap(low ? 12 : 16),
          SizedBox(
            height: actFoot(context),
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedOpacity(
                  opacity: told ? 0 : 1,
                  duration: Duration(milliseconds: _still ? 0 : 220),
                  child: IgnorePointer(
                    ignoring: told,
                    child: Row(
                      children: [
                        Expanded(child: _side(context, 0)),
                        const Gap.across(10),
                        Expanded(child: _side(context, 1)),
                      ],
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: ActGo(
                    label: context.l10n.pathContinue,
                    colour: stage.look.colour,
                    ink: stage.look.ink,
                    onTap: told ? _next : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// A side's button: outlined, and filling as the card goes towards it.
  Widget _side(BuildContext context, int side) {
    final Palette p = context.p;
    final double toward = side == 0 ? -_drag : _drag;
    final double lit = _said != null
        ? 0
        : (toward / _throw).clamp(0, 1).toDouble();
    final Color ink = Color.lerp(p.ink, p.surface, lit)!;
    final Widget arrow = CustomPaint(
      size: const Size(17, 13),
      painter: _Way(ink, left: side == 0),
    );
    return Semantics(
      button: true,
      child: PressScale(
        live: _said == null,
        child: GestureDetector(
          key: ValueKey('sort-side-$side'),
          behavior: HitTestBehavior.opaque,
          onTap: () => _say(side),
          child: Container(
            height: 60,
            padding: margins(
              context,
              const EdgeInsets.symmetric(horizontal: 16),
            ),
            decoration: ShapeDecoration(
              color: Color.lerp(p.surface, p.ink, lit),
              shape: StadiumBorder(
                side: BorderSide(
                  color: Color.lerp(actLine(context), p.ink, lit)!,
                  width: 1.4,
                ),
              ),
            ),
            child: Row(
              children: [
                if (side == 0) ...[arrow, const Gap.across(8)],
                Expanded(
                  child: FitText(
                    widget.act.sides[side],
                    maxLines: 1,
                    minSize: 12,
                    textAlign: TextAlign.center,
                    style: AppText.body(
                      size: 17.5,
                      weight: FontWeight.w700,
                      height: 1.2,
                      spacing: -0.2,
                      color: ink,
                    ),
                  ),
                ),
                if (side == 1) ...[const Gap.across(8), arrow],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _deck(BuildContext context, BoxConstraints box) {
    final _Look look = _Look.of(context, widget.stage);
    final int left = widget.act.count - _on;
    // What peeks out under the card in front.
    const double peek = 9;
    final double tall = box.maxHeight - 2 * peek;
    final double wide = box.maxWidth;
    return AnimatedBuilder(
      animation: Listenable.merge([_turn, _away]),
      builder: (context, _) {
        final double gone = Curves.easeInCubic.transform(_away.value);
        final double up = Curves.easeOutCubic.transform(_away.value);
        // A card behind, `far` places from the front.
        Widget behind(double far, {Widget? face}) {
          final double s = 1 - far * 0.055;
          return Positioned(
            left: wide * (1 - s) / 2,
            top: far * peek + tall * (1 - s),
            width: wide * s,
            height: tall * s,
            child: Opacity(
              opacity: (3 - far).clamp(0, 1).toDouble(),
              child: _Card(ground: look.colour, child: face),
            ),
          );
        }

        final double angle = _turn.value * math.pi;
        final bool back = _turn.value > 0.5;
        final double x = _drag + _letGo.sign * gone * (wide * 1.35);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            if (left > 2) behind(2 - up),
            if (left > 1)
              behind(
                1 - up,
                // Its words come as it does: under the other, they are only
                // a card.
                face: up > 0
                    ? Opacity(opacity: up, child: _front(_on + 1))
                    : null,
              ),
            Positioned(
              left: 0,
              top: 0,
              width: wide,
              height: tall,
              child: GestureDetector(
                key: ValueKey('sort-card-$_on'),
                behavior: HitTestBehavior.opaque,
                onHorizontalDragUpdate: _pull,
                onHorizontalDragEnd: _release,
                onHorizontalDragCancel: _comeHome,
                onTap: _said == null ? null : _next,
                child: Transform.translate(
                  offset: Offset(x, x.abs() * 0.05),
                  child: Transform.rotate(
                    angle: x / wide * 0.16,
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0011)
                        ..rotateY(angle),
                      child: back
                          ? Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.rotationY(math.pi),
                              child: _Card(
                                ground: _wasRight ? look.colour : look.lost,
                                edge: _wasRight ? null : look.lostEdge,
                                child: _back(look),
                              ),
                            )
                          : _Card(
                              ground: look.colour,
                              child: _front(_on, hint: _on == 0),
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

  Widget _front(int i, {bool hint = false}) {
    final Color ink = widget.stage.look.ink;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ScaledText(
            text: widget.act.items[i].text,
            min: 18,
            max: 44,
            alignment: Alignment.topLeft,
            even: true,
            styleFor: (size) => AppText.display(
              size: size,
              weight: FontWeight.w600,
              height: size > 34 ? 1.05 : 1.12,
              spacing: -0.026 * size,
              color: ink,
            ),
          ),
        ),
        if (hint)
          Pad(
            padding: const EdgeInsets.only(top: 12),
            child: AnimatedOpacity(
              opacity: _drag.abs() > 12 || _said != null ? 0 : 1,
              duration: const Duration(milliseconds: 160),
              child: Text(
                widget.stage.say('sort.how', 'Swipe it to its side'),
                style: AppText.body(
                  size: 16,
                  weight: FontWeight.w600,
                  height: 1.3,
                  color: ink.withValues(alpha: 0.74),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _back(_Look look) {
    final Color ink = _wasRight ? look.ink : look.lostInk;
    final bool low = MediaQuery.sizeOf(context).height < 640;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // What was thrown, still in sight: its answer is about it.
          Text(
            _item.text,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: AppText.body(
              size: low ? 14.5 : 18,
              weight: FontWeight.w600,
              height: 1.3,
              spacing: -0.1,
              color: ink.withValues(alpha: 0.74),
            ),
          ),
          Gap(low ? 10 : 18),
          Row(
            children: [
              // A tick; or the way it should have gone, since a cross beside
              // the right answer reads as if that were the wrong one.
              CustomPaint(
                size: _wasRight
                    ? Size.square(low ? 22 : 30)
                    : Size(low ? 24 : 32, low ? 18 : 24),
                painter: _wasRight
                    ? _Tick(ink)
                    : _Way(ink, left: _item.side == 0, stroke: low ? 3 : 4),
              ),
              Gap.across(low ? 10 : 14),
              Expanded(
                child: FitText(
                  widget.act.sides[_item.side],
                  maxLines: 1,
                  minSize: 20,
                  style: AppText.display(
                    size: low ? 32 : 44,
                    weight: FontWeight.w600,
                    height: 1.05,
                    spacing: low ? -0.8 : -1.2,
                    color: ink,
                  ),
                ),
              ),
            ],
          ),
          Gap(low ? 8 : 16),
          Expanded(
            child: ScaledText(
              text: _item.why,
              min: 13,
              max: 23,
              alignment: Alignment.bottomLeft,
              styleFor: (size) => AppText.body(
                size: size,
                weight: FontWeight.w500,
                height: 1.34,
                spacing: -0.012 * size,
                color: ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The colours of a deck of a step: the chapter's, and what a card that was
/// wrong turns to.
class _Look {
  const _Look({
    required this.colour,
    required this.ink,
    required this.lost,
    required this.lostInk,
    required this.lostEdge,
  });

  factory _Look.of(BuildContext context, ActStage stage) {
    final Palette p = context.p;
    return _Look(
      colour: stage.look.colour,
      ink: stage.look.ink,
      lost: p.isDark ? const Color(0xFF1D1D22) : p.surfaceRaised,
      lostInk: p.ink,
      lostEdge: p.isDark ? null : actLine(context),
    );
  }

  final Color colour, ink, lost, lostInk;
  final Color? lostEdge;
}

class _Card extends StatelessWidget {
  const _Card({required this.ground, this.edge, this.child});

  final Color ground;
  final Color? edge;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final bool low = MediaQuery.sizeOf(context).height < 640;
    return Container(
      padding: margins(
        context,
        EdgeInsets.fromLTRB(
          low ? 18 : 24,
          low ? 18 : 24,
          low ? 18 : 24,
          low ? 16 : 22,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: ground,
        // A line of the page around each: they are all of one colour, and it
        // is what tells them apart.
        boxShadow: [
          BoxShadow(color: context.p.surface, spreadRadius: 3, blurRadius: 0),
        ],
        borderRadius: rounded(low ? 28 : 34),
        border: edge == null ? null : Border.all(color: edge!, width: 1.4),
      ),
      child: child,
    );
  }
}

/// The arrow to a side.
class _Way extends CustomPainter {
  const _Way(this.colour, {required this.left, this.stroke = 2.2});

  final Color colour;
  final bool left;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    if (left) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final double mid = size.height / 2, head = size.height * 0.42;
    canvas.drawPath(
      Path()
        ..moveTo(1, mid)
        ..lineTo(size.width - 1, mid)
        ..moveTo(size.width - 1 - head, mid - head)
        ..lineTo(size.width - 1, mid)
        ..lineTo(size.width - 1 - head, mid + head),
      Paint()
        ..color = colour
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_Way old) =>
      old.colour != colour || old.left != left || old.stroke != stroke;
}

class _Tick extends CustomPainter {
  const _Tick(this.colour);

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width;
    canvas.drawPath(
      Path()
        ..moveTo(s * 0.08, s * 0.54)
        ..lineTo(s * 0.36, s * 0.82)
        ..lineTo(s * 0.92, s * 0.2),
      Paint()
        ..color = colour
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.145
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_Tick old) => old.colour != colour;
}
