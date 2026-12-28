// Which words on the screen cannot be told from what is behind them.
//
// Every paragraph (an icon is one too) is looked for in the picture the
// screen really makes: its letters against the pixels round them. It knows
// nothing of themes or palettes, so it finds a white line left on paper, a
// colour that fades into its ground, words under a sheet of the same colour.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Some words, how far they stand off what is behind them (1 not at all, 21
/// black on white), and where they are, in points.
class FaintWords {
  FaintWords(
    this.text,
    this.contrast,
    this.size,
    this.colour,
    this.on,
    this.at,
  );

  final String text;
  final double contrast, size;
  final Color? colour;

  /// What is behind them.
  final Color on;
  final Rect at;

  @override
  String toString() =>
      '${contrast.toStringAsFixed(2)}  ${size.toStringAsFixed(1)}pt  '
      '${colour == null ? '-' : '#${colour!.toARGB32().toRadixString(16)}'} on '
      '#${on.toARGB32().toRadixString(16)}  '
      '(${at.left.round()},${at.top.round()} ${at.width.round()}x'
      '${at.height.round()})  $text';
}

double _contrast(double a, double b) =>
    (math.max(a, b) + .05) / (math.min(a, b) + .05);

/// The words of the screen as it stands that stand off their ground by less
/// than [least]. Where the words are is read at once, their pixels as soon
/// as the picture is there: to be called where real time runs
/// (tester.runAsync, or a golden comparator).
Future<List<FaintWords>> faintWords({double least = 2.2}) async {
  final RenderView view = WidgetsBinding.instance.renderViews.first;
  final double dpr = view.flutterView.devicePixelRatio;
  const double sharp = 2;
  // ignore: invalid_use_of_protected_member
  final OffsetLayer layer = view.layer! as OffsetLayer;
  final Future<ui.Image> taken = layer.toImage(
    view.paintBounds,
    pixelRatio: sharp / dpr,
  );
  final List<(String, TextStyle, Rect)> words = [];
  final Rect screen = Offset.zero & view.size;

  void look(RenderParagraph p) {
    final String all = p.text.toPlainText(includePlaceholders: true);
    if (all.trim().isEmpty) return;
    final Matrix4 to = p.getTransformTo(null);
    // What the ancestors let through.
    Rect seen = screen;
    RenderObject child = p;
    while (child.parent != null) {
      final RenderObject up = child.parent!;
      final Rect? clip = up.describeApproximatePaintClip(child);
      if (clip != null) {
        seen = seen.intersect(
          MatrixUtils.transformRect(up.getTransformTo(null), clip),
        );
      }
      if (seen.isEmpty) return;
      child = up;
    }
    int at = 0;
    p.text.visitChildren((InlineSpan span) {
      if (span is! TextSpan) {
        at += 1;
        return true;
      }
      final String own = span.text ?? '';
      final int from = at;
      at += own.length;
      if (own.trim().isEmpty) return true;
      final TextStyle style = (p.text.style ?? const TextStyle()).merge(
        span.style,
      );
      for (final TextBox box in p.getBoxesForSelection(
        TextSelection(baseOffset: from, extentOffset: at),
      )) {
        final Rect whole = MatrixUtils.transformRect(to, box.toRect());
        final Rect r = whole.intersect(seen);
        if (r.width < whole.width * .6 || r.height < whole.height * .7) {
          continue;
        }
        if (r.width < 4 || r.height < 6) continue;
        words.add((own.replaceAll('\n', ' ').trim(), style, r));
      }
      return true;
    });
  }

  void walk(RenderObject o) {
    if (o is RenderOffstage && o.offstage) return;
    if (o is RenderOpacity && o.opacity < .3) return;
    if (o is RenderAnimatedOpacity && o.opacity.value < .3) return;
    if (o is RenderParagraph && o.hasSize) look(o);
    // These two keep children nobody sees.
    if (o is RenderSliverMultiBoxAdaptor ||
        o is RenderIndexedStack ||
        o.runtimeType.toString() == '_RenderTheater') {
      o.visitChildrenForSemantics(walk);
    } else {
      o.visitChildren(walk);
    }
  }

  walk(view);

  final ui.Image image = await taken;
  final int wide = image.width, tall = image.height;
  final Uint8List px = (await image.toByteData())!.buffer.asUint8List();
  image.dispose();
  double lumAt(int x, int y) {
    final int i = (y * wide + x) * 4;
    return Color.fromARGB(255, px[i], px[i + 1], px[i + 2]).computeLuminance();
  }

  final List<FaintWords> out = [];
  for (final (String text, TextStyle style, Rect r) in words) {
    final Rect e = r.inflate(1.5).intersect(screen);
    final int x0 = (e.left * sharp).floor().clamp(0, wide - 1);
    final int x1 = (e.right * sharp).ceil().clamp(0, wide);
    final int y0 = (e.top * sharp).floor().clamp(0, tall - 1);
    final int y1 = (e.bottom * sharp).ceil().clamp(0, tall);
    final int step = (x1 - x0) * (y1 - y0) > 60000 ? 2 : 1;
    final List<(double, int)> lums = [
      for (int y = y0; y < y1; y += step)
        for (int x = x0; x < x1; x += step) (lumAt(x, y), (y * wide + x) * 4),
    ];
    if (lums.length < 24) continue;
    lums.sort((a, b) => a.$1.compareTo(b.$1));
    final double c = _contrast(
      lums[(lums.length * .015).floor()].$1,
      lums[(lums.length * .985).floor()].$1,
    );
    if (c >= least) continue;
    final int mid = lums[lums.length ~/ 2].$2;
    final Color on = Color.fromARGB(255, px[mid], px[mid + 1], px[mid + 2]);
    final Color? own = style.color;
    // Words covered by something else are not faint, they are not there:
    // their own colour would stand off what is in their place.
    if (own != null &&
        _contrast(
              Color.alphaBlend(own, on).computeLuminance(),
              on.computeLuminance(),
            ) >=
            least) {
      continue;
    }
    out.add(FaintWords(text, c, style.fontSize ?? 14, own, on, r));
  }
  return out;
}
