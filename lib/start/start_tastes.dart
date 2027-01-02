/// The start's first part, "Your tastes": why the reader wants to learn, the
/// three subjects they love, and how much they know of each.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/pill_bank.dart';
import '../data/topics.dart' show inkOn;
import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../screens/mix_screen.dart' show MixSubject, kMixSubjects;
import '../screens/personalize_screen.dart' show ReasonCard;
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
    'human_body-egg-breaks-spell',
    'life-jerks-dont-climb',
    'maths-stack-the-books',
    'medicine-eclipse-blind-spot',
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
    'technology-louvre-blind-spots',
    'thinking-eyes-dont-tell',
    'weird_facts-marble-football-fields',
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

/// Why do you want to learn? Four answers, a line each, with three real cards
/// under them for the one picked; or, where the server says so, four cards
/// each with its drawing ([kStartWhyDrawn]).
class StartWhy extends StatelessWidget {
  const StartWhy({super.key, required this.model});

  final StartModel model;

  static const Map<LearnWhy, String> _signs = {
    LearnWhy.curiosity: 'telescope',
    LearnWhy.work: 'briefcase',
    LearnWhy.impress: 'wine',
    LearnWhy.social: 'smartphone',
  };

  /// Whether the page is the drawn one.
  static bool drawnFor(StartModel model) =>
      kStartWhyDrawn.on(model.app.remoteHere);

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
    if (drawnFor(model)) {
      return StartPageFrame(
        title: StartTitle(l.personalWhyTitle),
        needs: reasons.length * 108,
        bottom: geo.bottom + geo.pick(8, small: 2),
        child: Padding(
          padding: EdgeInsets.only(top: geo.pick(20, small: 12)),
          child: LayoutBuilder(
            builder: (context, box) {
              final double gap = geo.pick(10, small: 8);
              final double tall = math.min(
                172,
                (box.maxHeight - gap * (reasons.length - 1)) /
                    math.max(1, reasons.length),
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (int i, LearnWhy w) in reasons.indexed) ...[
                    if (i > 0) SizedBox(height: gap),
                    SizedBox(
                      height: tall,
                      child: Rise(
                        1,
                        after: i * 50,
                        child: ReasonCard(
                          key: ValueKey('start-why-${w.name}'),
                          why: w,
                          title: words(w).$1,
                          line: words(w).$2,
                          order: i,
                          size: geo.pick(27, small: 24),
                          picked: model.why == w,
                          dimmed: model.why != null && model.why != w,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            model.sayWhy(w);
                          },
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      );
    }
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
                colour: kReasonColour[w],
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
    final double gap = geo.pick(8, small: 6);
    final int rows = (kMixSubjects.length / 2).ceil();
    return StartPageFrame(
      title: StartTitle(
        l.startThreeTitle(model.lovesMost),
        size: geo.pick(33, small: 29),
      ),
      // Said where the cards are first spoken of, to who reads the app in
      // another language.
      sub: model.inEnglish ? StartSub(l.startInEnglish) : null,
      needs: 440,
      bottom: geo.bottom + geo.pick(8, small: 4),
      child: Padding(
        padding: EdgeInsets.only(top: geo.pick(18, small: 12)),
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
    // Every tile in its whole colour, flat as the cards are; once one is
    // picked the others step back into the dark.
    final bool off = !on && m.loved.isNotEmpty;
    final Color ground = off
        ? Color.lerp(s.color, Colors.black, 0.56)!
        : s.color;
    final Color ink = off
        ? Colors.white.withValues(alpha: 0.8)
        : inkOn(s.color);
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
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(
            color: ground,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: s.color.withValues(alpha: on ? 0.35 : 0),
                blurRadius: on ? 22 : 0,
              ),
            ],
          ),
          child: Row(
            children: [
              SubjectIcon(subject: s.name, size: 17, ink: ink),
              const SizedBox(width: 9),
              Expanded(
                child: FitText(
                  name,
                  maxLines: 1,
                  minSize: 10,
                  wholeWords: true,
                  style: AppText.body(
                    size: 13.5,
                    height: 1.1,
                    weight: FontWeight.w700,
                    spacing: -0.3,
                    color: ink,
                  ),
                ),
              ),
              StartTick(
                on: on,
                size: 22,
                number: math.max(at, 0) + 1,
                disc: const Color(0xD1000000),
                ink: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// How much do you know? The three subjects, each a column of its own colour
/// that the finger fills: empty for who begins, to the brim for who knows.
class StartLevel extends StatelessWidget {
  const StartLevel({super.key, required this.model});

  final StartModel model;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    return StartPageFrame(
      title: StartTitle(l.startLevelTitle),
      sub: StartSub(l.startLevelLine),
      needs: 300,
      child: Padding(
        padding: EdgeInsets.only(
          top: geo.pick(26, middle: 20, small: 16),
          bottom: geo.pick(20, small: 12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (int i, String key) in model.loved.indexed) ...[
              if (i > 0) const SizedBox(width: 10),
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 166),
                  child: Rise(
                    1,
                    after: i * 70,
                    child: _Column(
                      key: ValueKey('start-level-$key'),
                      subject: key,
                      model: model,
                      order: i,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Column extends StatefulWidget {
  const _Column({
    super.key,
    required this.subject,
    required this.model,
    required this.order,
  });

  final String subject;
  final StartModel model;
  final int order;

  @override
  State<_Column> createState() => _ColumnState();
}

class _ColumnState extends State<_Column> with SingleTickerProviderStateMixin {
  /// How full each level stands, and where one turns into the next.
  static const List<double> _full = [0.34, 0.67, 1];
  static const List<double> _turns = [0.505, 0.835];

  late final AnimationController _at = AnimationController(vsync: this);
  bool _poured = false;
  bool _held = false;

  int get _level => widget.model.levelOf(widget.subject);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_poured) return;
    _poured = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _at.value = _full[_level];
      return;
    }
    Future<void>.delayed(Duration(milliseconds: 260 + widget.order * 110), () {
      if (mounted && !_held) _settle(900);
    });
  }

  @override
  void dispose() {
    _at.dispose();
    super.dispose();
  }

  void _settle([int ms = 420]) => _at.animateTo(
    _full[_level],
    duration: Duration(milliseconds: ms),
    curve: kStartEase,
  );

  static int _levelAt(double k) => k < _turns[0]
      ? 0
      : k < _turns[1]
      ? 1
      : 2;

  void _say(int level) {
    if (level == _level) return;
    HapticFeedback.selectionClick();
    widget.model.sayLevel(widget.subject, level);
  }

  void _drag(DragUpdateDetails d, double tall) {
    _at.value = (_at.value - d.delta.dy / tall).clamp(0.26, 1);
    _say(_levelAt(_at.value));
  }

  void _tap(TapUpDetails d, double tall) {
    _say(_levelAt(1 - d.localPosition.dy / tall));
    _settle();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final MixSubject? s = widget.model.subject(widget.subject);
    if (s == null) return const SizedBox.shrink();
    final Color ink = inkOn(s.color);
    final List<String> names = [
      l.startLevelZero,
      l.startLevelSome,
      l.startLevelLots,
    ];
    final String name = l.subjectOf(s.name);
    void step(int by) {
      final int to = (_level + by).clamp(0, 2);
      _say(to);
      _settle();
    }

    return Semantics(
      slider: true,
      label: name,
      value: names[_level],
      increasedValue: names[math.min(_level + 1, 2)],
      decreasedValue: names[math.max(_level - 1, 0)],
      onIncrease: () => step(1),
      onDecrease: () => step(-1),
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, box) {
          final double tall = box.maxHeight;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (d) => _tap(d, tall),
            onVerticalDragStart: (_) {
              _held = true;
              _at.stop();
            },
            onVerticalDragUpdate: (d) => _drag(d, tall),
            onVerticalDragEnd: (_) => _settle(),
            onVerticalDragCancel: _settle,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: ColoredBox(
                color: Color.lerp(s.color, Colors.black, 0.8)!,
                child: AnimatedBuilder(
                  animation: _at,
                  builder: (context, _) => Stack(
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: tall * _at.value,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: s.color,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(28),
                            ),
                          ),
                          child: Stack(
                            children: [
                              // What the finger takes hold of.
                              Positioned(
                                top: 11,
                                left: 0,
                                right: 0,
                                child: Center(
                                  child: Container(
                                    width: 34,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: ink.withValues(alpha: 0.32),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 27,
                                left: 8,
                                right: 8,
                                child: FitText(
                                  names[_level],
                                  maxLines: 1,
                                  minSize: 14,
                                  textAlign: TextAlign.center,
                                  style: AppText.display(
                                    size: geo.pick(20, small: 18),
                                    height: 1.2,
                                    spacing: -0.3,
                                    color: ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 8,
                        right: 8,
                        bottom: geo.pick(18, small: 14),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SubjectIcon(
                              subject: s.name,
                              size: geo.pick(28, small: 24),
                              ink: ink,
                            ),
                            SizedBox(height: geo.pick(9, small: 6)),
                            FitText(
                              name,
                              maxLines: 1,
                              minSize: 11,
                              wholeWords: true,
                              textAlign: TextAlign.center,
                              style: AppText.body(
                                size: 15,
                                height: 1.25,
                                weight: FontWeight.w700,
                                spacing: -0.2,
                                color: ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
