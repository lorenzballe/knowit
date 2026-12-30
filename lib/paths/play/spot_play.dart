/// A text with something wrong in it, laid out as the thing itself: an ad, a
/// message, a post, a piece of news, a letter. The reader taps what gives it
/// away, and it is struck through with a marker in the chapter's colour; why
/// is told at the foot. An eye at the foot shows whatever is left.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import '../../theme.dart';
import '../../widgets/press_scale.dart';
import '../act_icon.dart';
import '../acts.dart';
import 'stage.dart';

class SpotPlay extends StatefulWidget {
  const SpotPlay({super.key, required this.act, required this.stage});

  final SpotAct act;
  final ActStage stage;

  @override
  State<SpotPlay> createState() => _SpotPlayState();
}

class _SpotPlayState extends State<SpotPlay> with TickerProviderStateMixin {
  /// The marks struck, by the reader's finger or by the eye.
  final Set<int> _found = {}, _shown = {};

  /// The mark the foot is telling of; -1 for a tap where there was nothing.
  int? _told;

  /// How far each mark is struck.
  late final List<AnimationController> _struck = [
    for (int i = 0; i < widget.act.count; i++)
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 380),
      ),
  ];

  bool _isStruck(int i) => _found.contains(i) || _shown.contains(i);
  bool get _whole => _found.length + _shown.length == widget.act.count;

  @override
  void dispose() {
    for (final AnimationController c in _struck) {
      c.dispose();
    }
    super.dispose();
  }

  void _strike(int i) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _struck[i].value = 1;
    } else {
      _struck[i].forward();
    }
  }

  void _say() {
    if (_whole) {
      widget.stage.done(_found.length);
    } else {
      widget.stage.at(_found.length + _shown.length);
    }
  }

  void _tap(int? mark) {
    if (mark == null) {
      if (_whole) return;
      HapticFeedback.lightImpact();
      setState(() => _told = -1);
      return;
    }
    if (_isStruck(mark)) {
      HapticFeedback.selectionClick();
    } else {
      HapticFeedback.mediumImpact();
      _found.add(mark);
      _strike(mark);
    }
    setState(() => _told = mark);
    _say();
  }

  /// The ones not found, one after the other.
  Future<void> _show() async {
    HapticFeedback.selectionClick();
    final List<int> left = [
      for (int i = 0; i < widget.act.count; i++)
        if (!_isStruck(i)) i,
    ];
    for (final int i in left) {
      if (!mounted) return;
      _strike(i);
      setState(() {
        _shown.add(i);
        _told = i;
      });
      _say();
      if (i != left.last && !MediaQuery.disableAnimationsOf(context)) {
        await Future<void>.delayed(const Duration(milliseconds: 260));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final SpotAct act = widget.act;
    final ActStage stage = widget.stage;
    final bool low = MediaQuery.sizeOf(context).height < 640;
    final SpotMark? told = switch (_told) {
      final int i when i >= 0 => act.marks[i],
      _ => null,
    };
    return Pad(
      padding: EdgeInsets.fromLTRB(kActPad, low ? 12 : 24, kActPad, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ActAsk(act.ask, lines: 2),
          Gap(low ? 12 : 22),
          Expanded(
            child: _Paper(
              act: act,
              colour: stage.look.colour,
              struck: _struck,
              onTap: _tap,
            ),
          ),
          Gap(low ? 6 : 14),
          ActFoot(
            text:
                told?.why ??
                (_told == -1
                    ? stage.say('spot.miss', 'Nothing wrong there')
                    : stage.say('spot.how', 'Tap what gives it away')),
            lead: told == null ? null : '“${told.words}”',
            quiet: told == null,
            next: context.l10n.pathContinue,
            colour: stage.look.colour,
            ink: stage.look.ink,
            onNext: _whole ? stage.leave : null,
            aside: _whole
                ? null
                : _Eye(
                    label: stage.say('spot.show', 'Show me the rest'),
                    onTap: _show,
                  ),
          ),
        ],
      ),
    );
  }
}

/// Shows what is left to find, where the way on will be.
class _Eye extends StatelessWidget {
  const _Eye({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: PressScale(
      live: true,
      child: GestureDetector(
        key: const ValueKey('spot-show'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: ActGo.size,
          height: ActGo.size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: actLine(context), width: 1.4),
          ),
          child: StepIcon(sign: 'spot', size: 25, ink: context.p.ink),
        ),
      ),
    ),
  );
}

/// A piece of the paper: words, or a line drawn across it.
class _Piece {
  const _Piece(
    this.text,
    this.style, {
    this.over = 0,
    this.inset = 0,
    this.align = TextAlign.left,
    this.rule = 0,
    this.even = false,
  });

  final String text;
  final TextStyle Function(double s) style;

  /// The room over it, and how far it stands in from the left.
  final double over, inset;
  final TextAlign align;

  /// How thick a line is drawn under it, 0 for none.
  final double rule;

  /// A title: its lines come out alike, never a last word on its own.
  final bool even;
}

/// The marker is the chapter's colour, or a yellow one where that is as pale
/// as the paper (Thinking's).
Color spotMarker(Color colour) =>
    HSVColor.fromColor(colour).saturation < .15 &&
        colour.computeLuminance() > .5
    ? const Color(0xFFFFE14A)
    : colour;

/// The paper: every piece laid out by hand, at the largest size that keeps
/// all of it in sight, so that a finger can be told which words it is on.
class _Paper extends StatelessWidget {
  const _Paper({
    required this.act,
    required this.colour,
    required this.struck,
    required this.onTap,
  });

  final SpotAct act;
  final Color colour;
  final List<Animation<double>> struck;

  /// The mark a finger landed on, or null for anywhere else on the words.
  final ValueChanged<int?> onTap;

  static const Color ink = Color(0xFF131316);
  static const Color faint = Color(0xFF5C5C62);
  static const Color sheet = Color(0xFFFBF9F3);

  static TextStyle _plain(double size, {FontWeight? weight, Color? color}) =>
      AppText.body(
        size: size,
        weight: weight ?? FontWeight.w500,
        height: 1.36,
        spacing: -0.008 * size,
        color: color ?? ink,
      );

  static TextStyle _serif(
    double size, {
    FontWeight? weight,
    double height = 1.06,
  }) => AppText.display(
    size: size,
    weight: weight ?? FontWeight.w600,
    height: height,
    spacing: -0.022 * size,
    color: ink,
  );

  /// What stands on it, top to bottom, by what it is.
  List<_Piece> _pieces() {
    final String? from = act.from, head = act.head;
    return switch (act.look) {
      SpotLook.ad => [
        if (from != null)
          _Piece(from, (s) => _plain(17 * s, weight: FontWeight.w700)),
        if (head != null)
          _Piece(head, (s) => _serif(50 * s, height: 1), over: 14, even: true),
        for (final (int i, String line) in act.lines.indexed)
          _Piece(
            line,
            // The first says it loud; an asterisk's own line says it low, as
            // it does in the shops.
            (s) => i == 0
                ? _plain(25 * s, weight: FontWeight.w700)
                : line.startsWith('*')
                ? _plain(14.5 * s, color: faint)
                : _plain(19.5 * s),
            over: i == 0 ? 20 : 13,
          ),
      ],
      SpotLook.mail => [
        if (from != null)
          _Piece(
            from,
            (s) => _plain(16.5 * s, weight: FontWeight.w700),
            inset: 52,
            over: 9,
          ),
        if (head != null)
          _Piece(
            head,
            (s) => _plain(25 * s, weight: FontWeight.w700),
            over: 22,
            even: true,
          ),
        for (final (int i, String line) in act.lines.indexed)
          _Piece(line, (s) => _plain(18.5 * s), over: i == 0 ? 12 : 12),
      ],
      SpotLook.post => [
        if (from != null)
          _Piece(
            from,
            (s) => _plain(16.5 * s, weight: FontWeight.w700),
            inset: 52,
            over: 9,
          ),
        if (head != null)
          _Piece(head, (s) => _serif(33 * s), over: 22, even: true),
        for (final (int i, String line) in act.lines.indexed)
          _Piece(line, (s) => _plain(22 * s), over: i == 0 ? 20 : 13),
      ],
      SpotLook.news => [
        if (from != null)
          _Piece(
            from,
            (s) => _serif(19 * s, weight: FontWeight.w700),
            align: TextAlign.center,
            rule: 1.6,
          ),
        if (head != null)
          _Piece(
            head,
            (s) => _serif(38 * s, height: 1.02),
            over: 24,
            even: true,
          ),
        for (final (int i, String line) in act.lines.indexed)
          _Piece(
            line,
            (s) => _serif(
              (i == 0 ? 20 : 17.5) * s,
              weight: FontWeight.w400,
              height: 1.36,
            ),
            over: i == 0 ? 15 : 11,
          ),
      ],
      SpotLook.letter => [
        if (head != null) _Piece(head, (s) => _serif(29 * s), even: true),
        for (final (int i, String line) in act.lines.indexed)
          _Piece(
            line,
            (s) => _serif(19.5 * s, weight: FontWeight.w400, height: 1.4),
            over: i == 0 ? 16 : 12,
          ),
        if (from != null)
          _Piece(
            from,
            (s) => _serif(22 * s, weight: FontWeight.w600),
            over: 20,
            align: TextAlign.right,
          ),
      ],
    };
  }

  bool get _faced =>
      act.from != null &&
      (act.look == SpotLook.mail || act.look == SpotLook.post);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final bool low = MediaQuery.sizeOf(context).height < 640;
      final double pad = low ? 16 : 22;
      final double wide = box.maxWidth - 2 * pad;
      final double room = box.maxHeight - 2 * pad;
      final TextScaler scaler = MediaQuery.textScalerOf(context);
      final TextStyle base = DefaultTextStyle.of(context).style;
      // Down from a little over its own size to what fits.
      double s = 1.16;
      _Laid laid = _Laid(_pieces(), s, wide, scaler, base);
      while (laid.height > room && s > 0.56) {
        laid.dispose();
        s -= 0.03;
        laid = _Laid(_pieces(), s, wide, scaler, base);
      }
      final double tall = math.min(box.maxHeight, laid.height + 2 * pad);
      return Align(
        alignment: Alignment.topCenter,
        child: _PaperOf(
          laid: laid,
          act: act,
          size: Size(box.maxWidth, tall),
          pad: pad,
          initial: _faced ? act.from!.trim().characters.first : null,
          colour: colour,
          struck: struck,
          onTap: onTap,
        ),
      );
    },
  );
}

/// The pieces of a paper at one size: where each stands.
class _Laid {
  _Laid(this.pieces, double s, this.wide, TextScaler scaler, TextStyle base) {
    double y = 0;
    for (final _Piece piece in pieces) {
      final TextPainter painter = TextPainter(
        text: TextSpan(text: piece.text, style: base.merge(piece.style(s))),
        textAlign: piece.align,
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout(minWidth: wide - piece.inset, maxWidth: wide - piece.inset);
      if (piece.even) _even(painter, wide - piece.inset);
      y += y == 0 && piece.inset == 0 ? 0 : piece.over * s;
      painters.add(painter);
      at.add(Offset(piece.inset, y));
      y += painter.height;
      if (piece.rule > 0) y += 12 * s;
    }
    height = y;
  }

  /// Lays [painter] out again at the narrowest width that keeps its count of
  /// lines, and no narrower than its longest word: a title of two lines is
  /// two lines alike.
  static void _even(TextPainter painter, double wide) {
    int linesAt(double w) {
      painter.layout(maxWidth: w);
      return painter.computeLineMetrics().length;
    }

    final int lines = linesAt(wide);
    if (lines < 2) return;
    final double word = painter.minIntrinsicWidth;
    if (word >= wide) return;
    double fits = wide, fails = math.max(wide / lines, word) - 1;
    while (fits - fails > 1) {
      final double at = (fits + fails) / 2;
      linesAt(at) > lines ? fails = at : fits = at;
    }
    painter.layout(maxWidth: math.max(fits, word));
  }

  final List<_Piece> pieces;
  final double wide;
  final List<TextPainter> painters = [];
  final List<Offset> at = [];
  late final double height;

  /// Where the words of a mark stand: a box a line.
  List<Rect> boxesOf(String words) {
    for (final (int i, _Piece piece) in pieces.indexed) {
      final int from = piece.text.indexOf(words);
      if (from < 0) continue;
      return [
        for (final TextBox b in painters[i].getBoxesForSelection(
          TextSelection(baseOffset: from, extentOffset: from + words.length),
        ))
          b.toRect().shift(at[i]),
      ];
    }
    return const [];
  }

  void dispose() {
    for (final TextPainter p in painters) {
      p.dispose();
    }
  }
}

class _PaperOf extends StatefulWidget {
  const _PaperOf({
    required this.laid,
    required this.act,
    required this.size,
    required this.pad,
    required this.initial,
    required this.colour,
    required this.struck,
    required this.onTap,
  });

  final _Laid laid;
  final SpotAct act;
  final Size size;
  final double pad;

  /// The first letter of who wrote it, on its round.
  final String? initial;
  final Color colour;
  final List<Animation<double>> struck;
  final ValueChanged<int?> onTap;

  @override
  State<_PaperOf> createState() => _PaperOfState();
}

class _PaperOfState extends State<_PaperOf> {
  @override
  void didUpdateWidget(_PaperOf old) {
    super.didUpdateWidget(old);
    if (!identical(old.laid, widget.laid)) old.laid.dispose();
  }

  @override
  void dispose() {
    widget.laid.dispose();
    super.dispose();
  }

  void _tapped(TapUpDetails tap) {
    final Offset at = tap.localPosition - Offset(widget.pad, widget.pad);
    // The nearest of the marks a thumb is on: words are smaller than it.
    int? nearest;
    double best = 15;
    for (final (int i, SpotMark mark) in widget.act.marks.indexed) {
      for (final Rect box in widget.laid.boxesOf(mark.words)) {
        final double dx = math.max(
          0,
          math.max(box.left - at.dx, at.dx - box.right),
        );
        final double dy = math.max(
          0,
          math.max(box.top - at.dy, at.dy - box.bottom),
        );
        final double off = math.sqrt(dx * dx + dy * dy);
        if (off < best) {
          best = off;
          nearest = i;
        }
      }
    }
    widget.onTap(nearest);
  }

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Semantics(
      container: true,
      label: [
        ?widget.act.from,
        ?widget.act.head,
        ...widget.act.lines,
      ].join('\n'),
      customSemanticsActions: {
        for (final (int i, SpotMark mark) in widget.act.marks.indexed)
          if (widget.struck[i].isDismissed)
            CustomSemanticsAction(label: mark.words): () => widget.onTap(i),
      },
      child: GestureDetector(
        key: const ValueKey('spot-paper'),
        behavior: HitTestBehavior.opaque,
        onTapUp: _tapped,
        child: CustomPaint(
          size: widget.size,
          painter: _PaperPainter(
            laid: widget.laid,
            marks: widget.act.marks,
            struck: widget.struck,
            pad: widget.pad,
            initial: widget.initial,
            colour: widget.colour,
            edge: p.isDark ? null : actLine(context),
            family: DefaultTextStyle.of(context).style,
          ),
        ),
      ),
    );
  }
}

class _PaperPainter extends CustomPainter {
  _PaperPainter({
    required this.laid,
    required this.marks,
    required this.struck,
    required this.pad,
    required this.initial,
    required this.colour,
    required this.edge,
    required this.family,
  }) : super(repaint: Listenable.merge(struck));

  final _Laid laid;
  final List<SpotMark> marks;
  final List<Animation<double>> struck;
  final double pad;
  final String? initial;
  final Color colour;
  final Color? edge;
  final TextStyle family;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect sheet = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(22),
    );
    canvas.drawRRect(sheet, Paint()..color = _Paper.sheet);
    if (edge case final Color edge) {
      canvas.drawRRect(
        sheet.deflate(0.7),
        Paint()
          ..color = edge
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }
    canvas.translate(pad, pad);
    // The marker goes under the words, from the left, a line after the other.
    for (final (int i, SpotMark mark) in marks.indexed) {
      final double t = Curves.easeInOutCubic.transform(struck[i].value);
      if (t == 0) continue;
      final List<Rect> boxes = laid.boxesOf(mark.words);
      for (final (int n, Rect box) in boxes.indexed) {
        final double here = (t * boxes.length - n).clamp(0, 1).toDouble();
        if (here == 0) continue;
        final Rect line = Rect.fromLTRB(
          box.left - 4,
          box.top + box.height * 0.06,
          box.left - 4 + (box.width + 8) * here,
          box.bottom - box.height * 0.04,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(line, const Radius.circular(5)),
          Paint()..color = spotMarker(colour),
        );
      }
    }
    if (initial case final String letter) {
      canvas.drawCircle(const Offset(20, 20), 20, Paint()..color = _Paper.ink);
      final TextPainter face = TextPainter(
        text: TextSpan(
          text: letter.toUpperCase(),
          style: family.merge(
            AppText.display(
              size: 20,
              weight: FontWeight.w600,
              height: 1,
              color: _Paper.sheet,
            ),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      face.paint(canvas, Offset(20 - face.width / 2, 20 - face.height / 2));
      face.dispose();
    }
    for (final (int i, TextPainter words) in laid.painters.indexed) {
      words.paint(canvas, laid.at[i]);
      final double rule = laid.pieces[i].rule;
      if (rule > 0) {
        final double y = laid.at[i].dy + words.height + 9;
        final Paint line = Paint()
          ..color = _Paper.ink
          ..strokeWidth = rule;
        canvas
          ..drawLine(Offset(0, y), Offset(laid.wide, y), line)
          ..drawLine(
            Offset(0, y + 3.4),
            Offset(laid.wide, y + 3.4),
            line..strokeWidth = rule * 0.5,
          );
      }
    }
  }

  @override
  bool shouldRepaint(_PaperPainter old) =>
      !identical(old.laid, laid) || old.colour != colour || old.edge != edge;
}
