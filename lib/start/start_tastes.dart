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
    // Every tile in its whole colour, flat as the cards are; once one is
    // picked the others step back into the dark.
    final bool off = !on && m.loved.isNotEmpty;
    final Color ground = off
        ? Color.lerp(s.color, Colors.black, 0.56)!
        : s.color;
    final Color ink = off
        ? Colors.white.withValues(alpha: 0.8)
        : inkOn(s.color);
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
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsetsDirectional.only(start: 14, end: 10),
          decoration: BoxDecoration(
            color: ground,
            borderRadius: BorderRadius.circular(17),
            boxShadow: [
              BoxShadow(
                color: s.color.withValues(alpha: on ? 0.35 : 0),
                blurRadius: on ? 22 : 0,
              ),
            ],
          ),
          child: Row(
            children: [
              SubjectIcon(subject: s.name, size: 20, ink: ink),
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
                    weight: FontWeight.w600,
                    color: ink,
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
      sub: StartSub(l.startLevelLine),
      needs: 26 + model.loved.length * geo.pick(152.0, middle: 130, small: 108),
      child: Column(
        children: [
          SizedBox(height: geo.pick(26, middle: 18, small: 12)),
          for (final (int i, String key) in model.loved.indexed) ...[
            if (i > 0) SizedBox(height: geo.pick(14, middle: 10, small: 7)),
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
    final double side = geo.pick(40, middle: 36, small: 30);
    return StartGlass(
      radius: geo.pick(22, middle: 20, small: 18),
      child: Padding(
        padding: EdgeInsets.all(geo.pick(16, middle: 13, small: 9)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                // The subject's own tile, as it was picked a page ago.
                Container(
                  width: side,
                  height: side,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: s.color,
                    borderRadius: BorderRadius.circular(side * 0.31),
                  ),
                  child: SubjectIcon(
                    subject: s.name,
                    size: side * 0.56,
                    ink: inkOn(s.color),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FitText(
                    l.subjectOf(s.name),
                    maxLines: 1,
                    minSize: 15,
                    style: AppText.display(
                      size: geo.pick(22, middle: 20, small: 18),
                      height: 1.2,
                      spacing: -0.2,
                      color: kStartInk,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: geo.pick(16, middle: 11, small: 7)),
            StartScale(
              key: ValueKey('start-level-$subject'),
              names: [l.startLevelZero, l.startLevelSome, l.startLevelLots],
              at: model.levelOf(subject),
              onPick: (i) => model.sayLevel(subject, i),
              height: geo.pick(50, middle: 44, small: 40),
              radius: 14,
              ground: const Color(0x12FFFFFF),
            ),
          ],
        ),
      ),
    );
  }
}
