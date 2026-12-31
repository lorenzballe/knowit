import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A page as tall as the screen at the least: [head] takes what [body] and
/// [foot] leave, between [least] and [most], and [foot] stands at its end.
///
/// The parts of the [body] in a [SpareRow] stand [rowMost] tall where there
/// is room, and draw in as far as [rowLeast] where the head would have less
/// than its [least]. Where a little is still missing the head gives that
/// too, down to [tight]: a page never moves for a line. Past that it is
/// taller than the screen, and goes under the finger whole.
class SparePage extends StatelessWidget {
  const SparePage({
    super.key,
    required this.head,
    required this.body,
    required this.foot,
    required this.least,
    required this.most,
    double? tight,
    this.rowLeast = 0,
    this.rowMost = 0,
    this.controller,
  }) : tight = tight ?? least;

  /// It takes the room it is given, and asks for none.
  final Widget head;

  /// One under the other, each as wide as the page.
  final List<Widget> body;
  final Widget foot;
  final double least, most, tight, rowLeast, rowMost;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => SingleChildScrollView(
      controller: controller,
      child: _Page(
        tall: box.maxHeight,
        tight: math.min(tight, least),
        head: (least, math.max(least, most)),
        row: (rowLeast, math.max(rowLeast, rowMost)),
        children: [head, foot, ...body],
      ),
    ),
  );
}

/// A part of a [SparePage] that draws in where the others need the room.
class SpareRow extends ParentDataWidget<_Part> {
  const SpareRow({super.key, required super.child});

  @override
  void applyParentData(RenderObject renderObject) {
    final _Part part = renderObject.parentData! as _Part;
    if (part.gives) return;
    part.gives = true;
    renderObject.parent?.markNeedsLayout();
  }

  @override
  Type get debugTypicalAncestorWidgetClass => SparePage;
}

typedef _Span = (double least, double most);

class _Page extends MultiChildRenderObjectWidget {
  const _Page({
    required this.tall,
    required this.tight,
    required this.head,
    required this.row,
    required super.children,
  });

  final double tall, tight;
  final _Span head, row;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPage(tall, tight, head, row);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderPage).measure(tall, tight, head, row);
}

class _Part extends ContainerBoxParentData<RenderBox> {
  bool gives = false;
}

class _RenderPage extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Part>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Part> {
  _RenderPage(this._tall, this._tight, this._head, this._row);

  double _tall, _tight;
  _Span _head, _row;

  void measure(double tall, double tight, _Span head, _Span row) {
    if (tall == _tall && tight == _tight && head == _head && row == _row) {
      return;
    }
    _tall = tall;
    _tight = tight;
    _head = head;
    _row = row;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Part) child.parentData = _Part();
  }

  @override
  void performLayout() {
    final double width = constraints.maxWidth;
    double lay(RenderBox child, [double least = 0]) {
      child.layout(
        BoxConstraints(minWidth: width, maxWidth: width, minHeight: least),
        parentUsesSize: true,
      );
      return child.size.height;
    }

    final RenderBox head = firstChild!, foot = childAfter(head)!;
    final List<RenderBox> body = [], rows = [];
    for (RenderBox? c = childAfter(foot); c != null; c = childAfter(c)) {
      body.add(c);
      if ((c.parentData! as _Part).gives) rows.add(c);
    }
    double room = _tall - lay(foot) - _head.$1;
    for (final RenderBox c in body) {
      if (!rows.contains(c)) room -= lay(c);
    }
    // As tall as the room lets them all be, and none shorter than what is
    // written in it.
    final List<double> held = [for (final RenderBox c in rows) lay(c, _row.$1)]
      ..sort((a, b) => b.compareTo(a));
    double level = _row.$2;
    int left = held.length;
    for (final double one in held) {
      final double each = room / left;
      if (one <= each) {
        level = math.min(level, each);
        break;
      }
      room -= one;
      left--;
      level = _row.$1;
    }
    if (level > _row.$1) {
      for (final RenderBox c in rows) {
        lay(c, level);
      }
    }
    double all = 0;
    for (final RenderBox c in body) {
      all += c.size.height;
    }
    final double spare = _tall - all - foot.size.height;
    final double top = spare >= _tight && spare < _head.$1
        ? spare
        : spare.clamp(_head.$1, _head.$2).toDouble();
    head.layout(BoxConstraints.tightFor(width: width, height: top));
    double y = top;
    for (final RenderBox c in body) {
      (c.parentData! as _Part).offset = Offset(0, y);
      y += c.size.height;
    }
    final double end = math.max(y, _tall - foot.size.height);
    (foot.parentData! as _Part).offset = Offset(0, end);
    size = Size(width, end + foot.size.height);
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// [child] in whatever height there is, asking for none: the head of a page
/// that measures it before giving it its place (SheetPage).
class NoHeight extends SingleChildRenderObjectWidget {
  const NoHeight({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderNoHeight();
}

class _RenderNoHeight extends RenderProxyBox {
  @override
  void performLayout() {
    if (constraints.hasBoundedHeight) return super.performLayout();
    size = Size(constraints.maxWidth, 0);
  }

  @override
  double computeMinIntrinsicHeight(double width) => 0;

  @override
  double computeMaxIntrinsicHeight(double width) => 0;
}
