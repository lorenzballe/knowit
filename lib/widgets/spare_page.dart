import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A page as tall as the screen at the least: [head] takes what [body] and
/// [foot] leave, between [least] and [most], and [foot] stands at its end.
///
/// The parts of the [body] in a [SpareRow] stand [rowMost] tall where there
/// is room, and draw in as far as [rowLeast] where the head would have less
/// than its [least]. Where a little is still missing the head gives that
/// too, down to [tight], then the [foot] its place to [bare], where there is
/// one: a page never moves for a line. Past that it is taller than the
/// screen, and goes under the finger whole.
class SparePage extends StatelessWidget {
  const SparePage({
    super.key,
    required this.head,
    required this.body,
    required this.foot,
    this.bare,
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

  /// What stands at the end where the foot would not leave the page whole:
  /// for a foot that can be done without.
  final Widget? bare;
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
        yields: bare != null,
        children: [head, foot, bare ?? const SizedBox.shrink(), ...body],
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
    required this.yields,
    required super.children,
  });

  final double tall, tight;
  final _Span head, row;

  /// Whether the foot gives its place to what comes after it.
  final bool yields;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPage(tall, tight, head, row, yields);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderPage).measure(tall, tight, head, row, yields);
}

class _Part extends ContainerBoxParentData<RenderBox> {
  bool gives = false;

  /// Whether it is not on the page: the foot or what stands in its place.
  bool out = false;
}

class _RenderPage extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Part>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Part> {
  _RenderPage(this._tall, this._tight, this._head, this._row, this._yields);

  double _tall, _tight;
  _Span _head, _row;
  bool _yields;

  void measure(double tall, double tight, _Span head, _Span row, bool yields) {
    if (tall == _tall &&
        tight == _tight &&
        head == _head &&
        row == _row &&
        yields == _yields) {
      return;
    }
    _tall = tall;
    _tight = tight;
    _head = head;
    _row = row;
    _yields = yields;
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
    final RenderBox bare = childAfter(foot)!;
    final List<RenderBox> body = [], rows = [];
    for (RenderBox? c = childAfter(bare); c != null; c = childAfter(c)) {
      body.add(c);
      if ((c.parentData! as _Part).gives) rows.add(c);
    }
    // None shorter than what is written in it.
    double still = 0, drawn = 0;
    for (final RenderBox c in body) {
      if (!rows.contains(c)) still += lay(c);
    }
    final List<double> held = [for (final RenderBox c in rows) lay(c, _row.$1)]
      ..sort((a, b) => b.compareTo(a));
    for (final double one in held) {
      drawn += one;
    }
    // The foot, unless the page stands whole without it alone.
    final double foremost = _tall - still - drawn - _tight;
    final double said = lay(foot), silent = lay(bare);
    final bool out = _yields && said > foremost && silent <= foremost;
    (foot.parentData! as _Part).out = out;
    (bare.parentData! as _Part).out = !out;
    final RenderBox last = out ? bare : foot;
    // As tall as the room lets the rows all be.
    double room = _tall - last.size.height - _head.$1 - still;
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
    final double spare = _tall - all - last.size.height;
    final double top = spare >= _tight && spare < _head.$1
        ? spare
        : spare.clamp(_head.$1, _head.$2).toDouble();
    head.layout(BoxConstraints.tightFor(width: width, height: top));
    double y = top;
    for (final RenderBox c in body) {
      (c.parentData! as _Part).offset = Offset(0, y);
      y += c.size.height;
    }
    final double end = math.max(y, _tall - last.size.height);
    (last.parentData! as _Part).offset = Offset(0, end);
    // Whole is whole: a sum of parts is out by less than a dot.
    final double sum = end + last.size.height;
    size = Size(width, (sum - _tall).abs() < 0.01 ? _tall : sum);
  }

  /// What is on the page, from its last part to its first.
  Iterable<RenderBox> get _there sync* {
    for (RenderBox? c = lastChild; c != null; c = childBefore(c)) {
      if (!(c.parentData! as _Part).out) yield c;
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final RenderBox c in _there.toList().reversed) {
      context.paintChild(c, (c.parentData! as _Part).offset + offset);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      _there.any(
        (c) => result.addWithPaintOffset(
          offset: (c.parentData! as _Part).offset,
          position: position,
          hitTest: (result, at) => c.hitTest(result, position: at),
        ),
      );

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) =>
      _there.toList().reversed.forEach(visitor);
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
