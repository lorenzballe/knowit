import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A column whose picture gives way: [above] and [below] stand at their own
/// height and [picture] takes what is left of [height], between [least] and
/// [most], so a sheet stands whole on the screen instead of scrolling by its
/// last line. Only where even [least] is too much (a short phone, large
/// letters) is it taller than [height], and scrolls.
class GiveColumn extends StatelessWidget {
  const GiveColumn({
    super.key,
    required this.height,
    required this.least,
    required this.most,
    required this.above,
    required this.picture,
    required this.below,
  });

  final double height, least, most;
  final Widget above, picture, below;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    physics: const ClampingScrollPhysics(),
    // A picture may throw its light past its own box.
    clipBehavior: Clip.none,
    child: _Give(
      height: height,
      least: least,
      most: most,
      children: [above, picture, below],
    ),
  );
}

class _Give extends MultiChildRenderObjectWidget {
  const _Give({
    required this.height,
    required this.least,
    required this.most,
    required super.children,
  });

  final double height, least, most;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderGive(height, least, most);

  @override
  void updateRenderObject(BuildContext context, _RenderGive box) => box
    ..height = height
    ..least = least
    ..most = most;
}

class _Slot extends ContainerBoxParentData<RenderBox> {}

class _RenderGive extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Slot>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Slot> {
  _RenderGive(this._height, this._least, this._most);

  double _height, _least, _most;
  set height(double v) {
    if (v == _height) return;
    _height = v;
    markNeedsLayout();
  }

  set least(double v) {
    if (v == _least) return;
    _least = v;
    markNeedsLayout();
  }

  set most(double v) {
    if (v == _most) return;
    _most = v;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Slot) child.parentData = _Slot();
  }

  @override
  void performLayout() {
    final double w = constraints.maxWidth;
    final RenderBox above = firstChild!;
    final RenderBox picture = childAfter(above)!;
    final RenderBox below = childAfter(picture)!;
    final BoxConstraints own = BoxConstraints.tightFor(width: w);
    above.layout(own, parentUsesSize: true);
    below.layout(own, parentUsesSize: true);
    final double left = _height - above.size.height - below.size.height;
    final double tall = left.clamp(_least, math.max(_least, _most));
    picture.layout(BoxConstraints.tightFor(width: w, height: tall));
    (above.parentData! as _Slot).offset = Offset.zero;
    (picture.parentData! as _Slot).offset = Offset(0, above.size.height);
    (below.parentData! as _Slot).offset = Offset(0, above.size.height + tall);
    size = constraints.constrain(
      Size(w, above.size.height + tall + below.size.height),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    // The picture first, so its light falls behind the words.
    final List<RenderBox> kids = getChildrenAsList();
    for (final RenderBox c in [kids[1], kids[0], kids[2]]) {
      context.paintChild(c, offset + (c.parentData! as _Slot).offset);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
