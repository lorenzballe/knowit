/// The start's first part, "Your tastes": why the reader wants to learn, the
/// three subjects they love, and how much they know of each.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/pill_bank.dart';
import '../data/topics.dart' show inkOn;
import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../screens/mix_screen.dart' show MixSubject, kMixSubjects;
import '../state/personal_answers.dart';
import '../theme.dart';
import '../widgets/fit_text.dart';
import '../widgets/subject_icon.dart';
import '../widgets/web/card_thumb.dart';
import 'start_hues.dart';
import 'start_look.dart';
import 'start_model.dart';
import 'start_remote.dart';

/// A card's face: the picture the app carries of it, or the one on the
/// server, or its colour and its subject's mark until that comes.
class StartCardFace extends StatelessWidget {
  const StartCardFace({super.key, this.id, this.pill, this.back = false})
    : assert(id != null || pill != null);

  final String? id;
  final Pill? pill;
  final bool back;

  /// A card's own proportions.
  static const double ratio = 96 / 159;

  /// The faces the app carries (assets/welcome/wall), so that the first
  /// pages are whole before the network is.
  static const Set<String> bundled = {
    'art-turn-the-ambassadors',
    'economics-home-or-office',
    'food-cut-the-farmland',
    'history-caesar-cipher-wheel',
    'human_body-dream-switch',
    'maths-stack-the-books',
    'medicine-headline-18-percent',
    'music-piano-1',
    'nature-longest-straw',
    'philosophy-erase-the-dream',
    'psychology-e-on-forehead',
    'psychology-midas-touch',
    'science-knotted-molecule',
    'space-gravity-delay',
    'sport-ancient-2',
    'technology-induction-magnetic-field',
    'thinking-eyes-dont-tell',
  };

  /// The subject's name and its colour: the card's, or, for a card the bank
  /// no longer has, the one its id begins with.
  static MapEntry<String, Color> colourOf(Pill? pill, String key) {
    if (pill != null) return MapEntry(pill.topic, pill.color);
    final MixSubject? s = kMixSubjects.where((s) => s.key == key).firstOrNull;
    return s == null
        ? const MapEntry('Thinking', Color(0xFFF2F1EC))
        : MapEntry(s.name, s.color);
  }

  @override
  Widget build(BuildContext context) {
    final String name = pill?.id ?? id!;
    final Pill? card = pill ?? PillBank.byId(name);
    final MapEntry<String, Color> colour = colourOf(
      card,
      name.split('-').first,
    );
    final Widget plain = ColoredBox(
      color: colour.value,
      child: Center(
        child: LayoutBuilder(
          builder: (context, box) => SubjectIcon(
            subject: colour.key,
            size: box.maxWidth * 0.34,
            ink: inkOn(colour.value),
          ),
        ),
      ),
    );
    if (!back && bundled.contains(name)) {
      return Image.asset(
        'assets/welcome/wall/$name.webp',
        fit: BoxFit.cover,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => plain,
      );
    }
    if (card == null) return plain;
    return CardThumb(
      pill: card,
      side: back ? CardSide.back : CardSide.front,
      fallback: plain,
    );
  }
}

/// Why do you want to learn? Four answers, and under them three real cards
/// the answer brings up.
class StartWhy extends StatelessWidget {
  const StartWhy({super.key, required this.model});

  final StartModel model;

  static const Map<LearnWhy, String> _signs = {
    LearnWhy.curiosity: 'telescope',
    LearnWhy.work: 'briefcase',
    LearnWhy.impress: 'wine',
    LearnWhy.social: 'smartphone',
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final List<LearnWhy> reasons = [
      for (final String name in kStartReasons.value)
        ?LearnWhy.values.where((w) => w.name == name).firstOrNull,
    ];
    (String, String) words(LearnWhy w) => switch (w) {
      LearnWhy.curiosity => (l.personalWhyCuriosity, l.startWhyCuriosityLine),
      LearnWhy.work => (l.personalWhyWork, l.startWhyWorkLine),
      LearnWhy.impress => (l.personalWhyImpress, l.personalWhyImpressLine),
      LearnWhy.social => (l.startWhySocial, l.startWhySocialLine),
    };
    return StartPageFrame(
      title: StartTitle(l.personalWhyTitle),
      needs: 360,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: geo.pick(26, small: 16)),
          for (final (int i, LearnWhy w) in reasons.indexed) ...[
            if (i > 0) SizedBox(height: geo.pick(10, small: 8)),
            Rise(
              1,
              after: i * 34,
              child: StartRow(
                key: ValueKey('start-why-${w.name}'),
                sign: _signs[w]!,
                title: words(w).$1,
                line: words(w).$2,
                picked: model.why == w,
                hue: kReasonLight[w],
                dim: model.why != null && model.why != w,
                onTap: () => model.sayWhy(w),
              ),
            ),
          ],
          Expanded(child: _Fan(why: model.why)),
          SizedBox(height: geo.pick(38, small: 32)),
        ],
      ),
    );
  }
}

/// Three real cards, fanned, springing up as the reason changes.
class _Fan extends StatefulWidget {
  const _Fan({required this.why});

  final LearnWhy? why;

  @override
  State<_Fan> createState() => _FanState();
}

class _FanState extends State<_Fan> with SingleTickerProviderStateMixin {
  late final AnimationController _up = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 760),
  );

  @override
  void initState() {
    super.initState();
    if (widget.why != null) _up.forward();
  }

  @override
  void didUpdateWidget(_Fan old) {
    super.didUpdateWidget(old);
    if (old.why != widget.why && widget.why != null) _up.forward(from: 0);
  }

  @override
  void dispose() {
    _up.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final LearnWhy? why = widget.why;
    if (why == null) return const SizedBox.shrink();
    final List<String> cards = kStartWhyCards[why]!.value.take(3).toList();
    if (cards.length < 3) return const SizedBox.shrink();
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) {
          final double room = box.maxHeight - 10;
          final double w = math.min(96, (room - 14) / 1.7);
          // No room to show a card large enough to be one.
          if (w < 46) return const SizedBox.shrink();
          final double h = w / StartCardFace.ratio;
          return AnimatedBuilder(
            animation: _up,
            builder: (context, _) => Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // The one in the middle first, and on top.
                for (final (int i, int x) in const [(1, -1), (2, 1), (0, 0)])
                  _card(cards[i], x, i, w, h, room),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _card(String card, int x, int i, double w, double h, double room) {
    final double ms = _up.value * 760 - i * 60;
    final double shown = (ms / 300).clamp(0, 1);
    final double t = const Cubic(
      0.2,
      1.25,
      0.35,
      1,
    ).transform((ms / 620).clamp(0, 1));
    final double x2 = (x * x).toDouble();
    return Positioned(
      top: 10 + (room - h) / 2,
      child: Opacity(
        opacity: shown,
        child: Transform.translate(
          offset: Offset(x * 0.84 * w * t, x2 * 7 * t + 54 * (1 - t)),
          child: Transform.rotate(
            angle: x * 7 * math.pi / 180 * t,
            child: Transform.scale(
              scale: 0.86 + (1 - x2 * 0.06 - 0.86) * t,
              child: StartPicture(
                width: w,
                height: h,
                radius: 10,
                child: StartCardFace(id: card),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The subjects, all in their colours: three are picked, in an order that
/// counts, and the others step back.
class StartThree extends StatelessWidget {
  const StartThree({super.key, required this.model});

  final StartModel model;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final double gap = geo.pick(7, small: 6);
    final int rows = (kMixSubjects.length / 2).ceil();
    return StartPageFrame(
      title: StartTitle(l.startThreeTitle(model.lovesMost)),
      needs: 440,
      bottom: geo.bottom + 4,
      child: Padding(
        padding: EdgeInsets.only(top: geo.pick(20, small: 12)),
        child: Rise(
          1,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 552),
              child: Column(
                children: [
                  for (int r = 0; r < rows; r++) ...[
                    if (r > 0) SizedBox(height: gap),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (int c = 0; c < 2; c++) ...[
                            if (c > 0) SizedBox(width: gap),
                            Expanded(
                              child: r * 2 + c < kMixSubjects.length
                                  ? _Tile(
                                      subject: kMixSubjects[r * 2 + c],
                                      model: model,
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tile extends StatefulWidget {
  const _Tile({required this.subject, required this.model});

  final MixSubject subject;
  final StartModel model;

  @override
  State<_Tile> createState() => _TileState();
}

class _TileState extends State<_Tile> with SingleTickerProviderStateMixin {
  /// A fourth, where there are three: it shakes its head.
  late final AnimationController _no = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
  );

  @override
  void dispose() {
    _no.dispose();
    super.dispose();
  }

  void _tap() {
    if (widget.model.toggleLoved(widget.subject.key)) return;
    HapticFeedback.heavyImpact();
    _no.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final StartModel m = widget.model;
    final MixSubject s = widget.subject;
    final int at = m.loved.indexOf(s.key);
    final bool on = at >= 0;
    final bool off = !on && m.loved.length >= m.lovesMost;
    final Color edge = kSubjectLight[s.key]?.$2 ?? s.color;
    final Color top = Color.lerp(s.color, Colors.white, 0.1)!;
    final Color foot = Color.lerp(s.color, edge, 0.46)!;
    final Color ring = Color.lerp(s.color, Colors.white, 0.26)!;
    final Color ink = inkOn(s.color);
    final bool small = StartGeo.of(context).small;
    final String name = context.l10n.subjectOf(s.name);
    return StartTap(
      key: ValueKey('start-loves-${s.key}'),
      picked: on,
      onTap: _tap,
      child: AnimatedBuilder(
        animation: _no,
        builder: (context, child) => Transform.translate(
          offset: Offset(
            5 * math.sin(_no.value * math.pi * 4) * (1 - _no.value),
            0,
          ),
          child: child,
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOut,
          padding: const EdgeInsetsDirectional.only(start: 14, end: 10),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: GradientEdge.top(
              off ? const Color(0x17FFFFFF) : Colors.white,
              off
                  ? 1
                  : on
                  ? 0.55
                  : 0.35,
            ),
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: off
                  ? const [Color(0xFF0D0D11), Color(0xFF0D0D11)]
                  : [top, foot],
            ),
            boxShadow: on
                ? [
                    BoxShadow(
                      color: s.color.withValues(alpha: 0.5),
                      blurRadius: 24,
                      offset: const Offset(0, 9),
                      spreadRadius: -8,
                    ),
                    BoxShadow(color: ring, spreadRadius: 3.5),
                    const BoxShadow(color: Colors.black, spreadRadius: 2),
                  ]
                : const [
                    BoxShadow(color: Color(0x00000000)),
                    BoxShadow(color: Color(0x00000000)),
                    BoxShadow(color: Color(0x00000000)),
                  ],
          ),
          child: Row(
            children: [
              SubjectIcon(
                subject: s.name,
                size: 20,
                ink: off
                    ? Color.lerp(s.color, const Color(0xFF55555C), 0.26)!
                    : ink,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FitText(
                  name,
                  maxLines: 1,
                  minSize: 11,
                  wholeWords: true,
                  style: AppText.body(
                    size: small ? 15 : 16,
                    height: 1.2,
                    weight: off ? FontWeight.w500 : FontWeight.w600,
                    color: off ? const Color(0xFF8E8E96) : ink,
                  ),
                ),
              ),
              if (on) ...[
                const SizedBox(width: 4),
                StartTick(
                  on: true,
                  number: at + 1,
                  disc: kStartOnInk,
                  ink: Colors.white,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// An edge lit from above: strong at the top, nothing at the foot.
abstract final class GradientEdge {
  static BoxBorder top(Color white, double alpha) =>
      _LitBorder(white.withValues(alpha: white.a * alpha));
}

class _LitBorder extends BoxBorder {
  const _LitBorder(this.light);

  final Color light;

  @override
  BorderSide get top => BorderSide(color: light);
  @override
  BorderSide get bottom => BorderSide.none;
  @override
  bool get isUniform => false;
  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  ShapeBorder scale(double t) => this;

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is _LitBorder
      ? _LitBorder(Color.lerp(a.light, light, t)!)
      : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => b is _LitBorder
      ? _LitBorder(Color.lerp(light, b.light, t)!)
      : super.lerpTo(b, t);

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    TextDirection? textDirection,
    BoxShape shape = BoxShape.rectangle,
    BorderRadius? borderRadius,
  }) {
    canvas.drawRRect(
      (borderRadius ?? BorderRadius.zero).toRRect(rect).deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            light,
            light.withValues(alpha: light.a * 0.12),
          ],
          stops: const [0, 0.5],
        ).createShader(rect),
    );
  }

  @override
  bool operator ==(Object other) => other is _LitBorder && other.light == light;

  @override
  int get hashCode => light.hashCode;
}

/// How much do you know? A real question of each loved subject, which
/// changes with the level.
class StartLevel extends StatelessWidget {
  const StartLevel({super.key, required this.model});

  final StartModel model;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    return StartPageFrame(
      title: StartTitle(l.startLevelTitle),
      // The first page with a card's own words on it, and those are in
      // English for everybody: said before the reader wonders.
      sub: StartSub(model.inEnglish ? l.startInEnglish : l.startLevelLine),
      needs: 26 + model.loved.length * geo.pick(160.0, middle: 142, small: 122),
      child: Column(
        children: [
          SizedBox(height: geo.pick(22, middle: 16, small: 12)),
          for (final (int i, String key) in model.loved.indexed) ...[
            if (i > 0) SizedBox(height: geo.pick(10, middle: 7, small: 7)),
            Rise(
              1,
              after: i * 60,
              child: _LevelCard(subject: key, model: model),
            ),
          ],
        ],
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.subject, required this.model});

  final String subject;
  final StartModel model;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final MixSubject? s = model.subject(subject);
    if (s == null) return const SizedBox.shrink();
    final int level = model.levelOf(subject);
    final String question = startLevelCard(s.name, level)?.question ?? '';
    final double radius = geo.pick(22, middle: 20, small: 18);
    return _LevelGlass(
      radius: radius,
      hue: kSubjectLight[subject],
      child: Padding(
        padding: EdgeInsets.all(geo.pick(14, middle: 11, small: 11)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  SubjectIcon(subject: s.name, size: 18, ink: s.color),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      l.subjectOf(s.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(
                        size: 15,
                        height: 20 / 15,
                        weight: FontWeight.w600,
                        color: kStartInk,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: geo.pick(6, small: 4)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: SizedBox(
                height:
                    geo.pick(44.0, middle: 41, small: 40) *
                    (MediaQuery.textScalerOf(context).scale(16) / 16),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  layoutBuilder: (now, before) =>
                      Stack(fit: StackFit.expand, children: [...before, ?now]),
                  child: FitText(
                    question,
                    key: ValueKey(question),
                    maxLines: 2,
                    minSize: 13,
                    balanced: true,
                    style: AppText.display(
                      size: geo.pick(17, middle: 16.5, small: 16),
                      height: 22 / 17,
                      spacing: -0.14,
                      color: kStartInk,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: geo.pick(12, middle: 8, small: 8)),
            StartScale(
              key: ValueKey('start-level-$subject'),
              names: [l.startLevelZero, l.startLevelSome, l.startLevelLots],
              at: level,
              onPick: (i) => model.sayLevel(subject, i),
              height: geo.pick(44, middle: 41, small: 40),
              radius: 14,
              ground: const Color(0x3D000000),
            ),
          ],
        ),
      ),
    );
  }
}

/// The glass a subject's question stands on, lit from above in the subject's
/// own colour.
class _LevelGlass extends StatelessWidget {
  const _LevelGlass({
    required this.radius,
    required this.hue,
    required this.child,
  });

  final double radius;
  final StartHue? hue;
  final Widget child;

  @override
  Widget build(BuildContext context) => hue == null || kStartColour.value <= 0
      ? StartGlass(radius: radius, lit: 0.42, child: child)
      : CustomPaint(painter: _LevelPainter(radius, hue!), child: child);
}

class _LevelPainter extends CustomPainter {
  const _LevelPainter(this.radius, this.hue);

  final double radius;
  final StartHue hue;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect box = Offset.zero & size;
    final RRect shape = RRect.fromRectAndRadius(box, Radius.circular(radius));
    final double rx = size.width * 1.35, ry = size.height * 1.18;
    canvas
      ..drawRRect(shape, Paint()..color = const Color(0xFF0E0E11))
      ..save()
      ..clipRRect(shape)
      ..translate(size.width / 2, -size.height * 0.46)
      ..scale(rx / ry, 1)
      ..drawCircle(
        Offset.zero,
        ry,
        Paint()
          ..shader = ui.Gradient.radial(
            Offset.zero,
            ry,
            [
              hue.$1.withValues(alpha: 0.96),
              hue.$2.withValues(alpha: 0.58),
              hue.$2.withValues(alpha: 0.15),
              hue.$2.withValues(alpha: 0),
            ],
            const [0, 0.44, 0.76, 1],
          ),
      )
      ..restore()
      ..drawRRect(
        shape.deflate(0.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..shader = ui.Gradient.linear(
            box.topCenter,
            Offset(box.center.dx, box.top + 30),
            const [Color(0x47FFFFFF), Color(0x1AFFFFFF)],
          ),
      );
  }

  @override
  bool shouldRepaint(_LevelPainter old) =>
      old.hue != hue || old.radius != radius;
}
