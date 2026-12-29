/// Things to put in their order, dragged up and down between what the top is
/// and what the bottom is. Locked in, they glide to where they belong: the
/// ones that were there turn to the chapter's colour, and each shows what
/// its place is told by.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import '../../theme.dart';
import '../../widgets/scaled_text.dart';
import '../acts.dart';
import 'stage.dart';

class OrderPlay extends StatefulWidget {
  const OrderPlay({super.key, required this.act, required this.stage});

  final OrderAct act;
  final ActStage stage;

  @override
  State<OrderPlay> createState() => _OrderPlayState();
}

class _OrderPlayState extends State<OrderPlay> {
  /// The things as they stand, by their place in the document.
  late List<int> _order;

  /// The one under the finger: where it was taken, and how far it has come.
  int? _held;
  double _from = 0, _by = 0;

  /// The ones that stood where they belong when it was locked in.
  Set<int>? _right;

  @override
  void initState() {
    super.initState();
    final int n = widget.act.count;
    final math.Random dice = math.Random(widget.act.id.hashCode);
    _order = [for (int i = 0; i < n; i++) i];
    // As far from the end as it can be left: at most one in its place.
    do {
      _order.shuffle(dice);
    } while (_order.indexed.where((e) => e.$1 == e.$2).length > (n > 4 ? 1 : 0));
  }

  void _move(int item, int to) {
    final int at = _order.indexOf(item);
    if (to == at || to < 0 || to >= _order.length) return;
    HapticFeedback.selectionClick();
    setState(() {
      _order
        ..removeAt(at)
        ..insert(to, item);
    });
  }

  void _lock() {
    final int n = widget.act.count;
    final Set<int> right = {
      for (int i = 0; i < n; i++)
        if (_order[i] == i) i,
    };
    HapticFeedback.mediumImpact();
    setState(() {
      _right = right;
      _held = null;
      _order = [for (int i = 0; i < n; i++) i];
    });
    widget.stage.done(right.length);
  }

  @override
  Widget build(BuildContext context) {
    final OrderAct act = widget.act;
    final ActStage stage = widget.stage;
    final bool low = MediaQuery.sizeOf(context).height < 640;
    final bool locked = _right != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(kActPad, low ? 14 : 26, kActPad, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ActAsk(act.ask, lines: 3),
          SizedBox(height: low ? 8 : 18),
          _End(act.from),
          SizedBox(height: low ? 5 : 9),
          Expanded(child: LayoutBuilder(builder: _board)),
          SizedBox(height: low ? 5 : 9),
          _End(act.to),
          SizedBox(height: low ? 4 : 10),
          SizedBox(
            height: actFoot(context),
            child: AnimatedSwitcher(
              duration: Duration(
                milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 360,
              ),
              child: locked
                  ? ActFoot(
                      key: const ValueKey('order-told'),
                      text: act.why,
                      next: context.l10n.pathContinue,
                      colour: stage.look.colour,
                      ink: stage.look.ink,
                      onNext: stage.leave,
                    )
                  : Align(
                      key: const ValueKey('order-lock'),
                      child: ActButton(
                        name: 'order-lock',
                        label: stage.say('order.lock', 'Lock it in'),
                        colour: stage.look.colour,
                        ink: stage.look.ink,
                        onTap: _lock,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _board(BuildContext context, BoxConstraints box) {
    final int n = widget.act.count;
    final bool still = MediaQuery.disableAnimationsOf(context);
    final double gap = box.maxHeight < 330 ? 6 : 9;
    final double tall = ((box.maxHeight - gap * (n - 1)) / n).clamp(38, 112);
    final double pace = tall + gap;
    final double most = pace * (n - 1);
    Widget row(int slot, int item) {
      final bool held = _held == item;
      return AnimatedPositioned(
        key: ValueKey('order-$item'),
        // The one held goes with the finger; the others make room.
        duration: Duration(
          milliseconds: held || still
              ? 0
              : _right != null
              ? 620
              : 260,
        ),
        curve: Curves.easeInOutCubicEmphasized,
        top: held ? (_from + _by).clamp(-6, most + 6) : slot * pace,
        left: 0,
        right: 0,
        height: tall,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragStart: _right != null
              ? null
              : (_) {
                  HapticFeedback.lightImpact();
                  setState(() {
                    _held = item;
                    _from = slot * pace;
                    _by = 0;
                  });
                },
          onVerticalDragUpdate: _right != null
              ? null
              : (drag) {
                  _by += drag.delta.dy;
                  final int to = ((_from + _by) / pace).round().clamp(0, n - 1);
                  if (to != _order.indexOf(item)) {
                    _move(item, to);
                  } else {
                    setState(() {});
                  }
                },
          onVerticalDragEnd: _right != null
              ? null
              : (_) => setState(() => _held = null),
          onVerticalDragCancel: () {
            if (_held != null) setState(() => _held = null);
          },
          child: _tile(context, slot, item, held: held),
        ),
      );
    }

    // The one held is drawn over the others.
    final List<Widget> rows = [
      for (final (int slot, int item) in _order.indexed)
        if (item != _held) row(slot, item),
      if (_held case final int item) row(_order.indexOf(item), item),
    ];
    return Stack(clipBehavior: Clip.none, children: rows);
  }

  Widget _tile(BuildContext context, int slot, int item, {required bool held}) {
    final Palette p = context.p;
    final ActStage stage = widget.stage;
    final bool still = MediaQuery.disableAnimationsOf(context);
    final OrderItem said = widget.act.items[item];
    final bool locked = _right != null;
    final bool right = _right?.contains(item) ?? false;
    final Color ground = right
        ? stage.look.colour
        : held
        ? p.ink
        : p.surface;
    final Color ink = right
        ? stage.look.ink
        : held
        ? p.surface
        : p.ink;
    final double most = kActTile.value.toDouble();
    final MaterialLocalizations words = MaterialLocalizations.of(context);
    return Semantics(
      container: true,
      label: said.text,
      value: locked ? said.value : '${slot + 1}',
      customSemanticsActions: locked
          ? null
          : {
              if (slot > 0)
                CustomSemanticsAction(label: words.reorderItemUp): () =>
                    _move(item, slot - 1),
              if (slot < widget.act.count - 1)
                CustomSemanticsAction(label: words.reorderItemDown): () =>
                    _move(item, slot + 1),
            },
      excludeSemantics: true,
      child: AnimatedScale(
        scale: held ? 1.03 : 1,
        duration: Duration(milliseconds: still ? 0 : 180),
        child: AnimatedContainer(
          duration: Duration(milliseconds: still ? 0 : 320),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.fromLTRB(16, 4, 14, 4),
          decoration: BoxDecoration(
            color: ground,
            border: Border.all(
              color: right || held ? ground : actLine(context),
              width: 1.4,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: TweenAnimationBuilder<Color?>(
            tween: ColorTween(end: ink),
            duration: Duration(milliseconds: still ? 0 : 320),
            builder: (context, ink, _) => Row(
              children: [
                Expanded(
                  child: ScaledText(
                    text: said.text,
                    min: 12,
                    max: most,
                    alignment: Alignment.centerLeft,
                    even: true,
                    styleFor: (size) => AppText.body(
                      size: size,
                      weight: FontWeight.w600,
                      height: 1.22,
                      spacing: -0.2,
                      color: ink,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                if (locked && said.value != null)
                  Text(
                    said.value!,
                    maxLines: 1,
                    textScaler: MediaQuery.textScalerOf(
                      context,
                    ).clamp(maxScaleFactor: 1.3),
                    style: AppText.display(
                      size: tall(context) ? 24 : 20,
                      weight: FontWeight.w600,
                      height: 1,
                      spacing: -0.6,
                      color: ink,
                    ),
                  )
                else if (!locked)
                  CustomPaint(
                    size: const Size(20, 12),
                    painter: _Grip(ink!.withValues(alpha: held ? 0.9 : 0.5)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool tall(BuildContext context) => MediaQuery.sizeOf(context).height >= 640;
}

/// What the top of the board is, or the bottom of it.
class _End extends StatelessWidget {
  const _End(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: AppText.body(
      size: 15.5,
      weight: FontWeight.w600,
      height: 1.3,
      spacing: -0.1,
      color: context.p.inkMuted,
    ),
  );
}

/// The three lines a thing is taken by.
class _Grip extends CustomPainter {
  const _Grip(this.colour);

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint line = Paint()
      ..color = colour
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (final double y in [1, size.height / 2, size.height - 1]) {
      canvas.drawLine(Offset(1, y), Offset(size.width - 1, y), line);
    }
  }

  @override
  bool shouldRepaint(_Grip old) => old.colour != colour;
}
