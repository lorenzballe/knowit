import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/topics.dart';
import '../l10n/l10n.dart';
import '../state/reminder_times.dart';
import '../theme.dart';
import '../widgets/fit_text.dart';
import '../widgets/ambient.dart';
import '../widgets/subject_icon.dart';
import 'mix_screen.dart' show MixSubject, kMixSubjects;
import 'intro_scenes.dart'
    show kIntroBandWidth, kIntroBandHeight, kIntroTomorrowQuestion;
import 'intro_screen.dart' show kIntroSide;

/// The welcome's further scenes, back from the five-scene welcome that came
/// before the mix (lib/screens/intro_scenes.dart has the rest): the day's
/// five falling out of the twenty subjects, the mix turned down a subject at
/// a time, and the day on the calendar.

class _Pop extends StatefulWidget {
  const _Pop({
    required this.child,
    this.duration = const Duration(milliseconds: 620),
    this.delay = Duration.zero,
  });

  final Widget child;
  final Duration duration;
  final Duration delay;

  @override
  State<_Pop> createState() => _PopState();
}

class _PopState extends State<_Pop> with SingleTickerProviderStateMixin {
  // The delay is an interval inside one controller rather than a timer: a
  // pending Future.delayed outlives a disposed widget and hangs the tests.
  late final Duration _total = widget.delay + widget.duration;
  late final double _start =
      widget.delay.inMicroseconds / _total.inMicroseconds;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: _total,
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        if (_c.value < _start) return const SizedBox.shrink();
        final double t = (_c.value - _start) / (1 - _start);
        // 0 → .82 scale and 12px low, overshooting 1.05 at 62%, then settling.
        final double scale = t < 0.62
            ? 0.82 + (1.05 - 0.82) * Curves.easeOut.transform(t / 0.62)
            : 1.05 - 0.05 * Curves.easeOut.transform((t - 0.62) / 0.38);
        final double lift = 12 * (1 - math.min(1, t / 0.62));
        return Opacity(
          opacity: math.min(1, t / 0.4),
          child: Transform.translate(
            offset: Offset(0, lift),
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Scene 1 — cards falling past, near layer over a blurred far one.
///
/// Its box reaches [above] the band, to the top edge of the screen and past
/// it: a card enters the picture from behind the status bar, whole, rather
/// than appearing on the line the band starts on — which on a phone with
/// a notch is a line drawn just under the clock. At the foot of the box
/// each card fades itself out before it gets there, so no card is ever cut
/// on the line the box ends on. A gradient mask over the box did that job
/// before, and on the phone it did not: the cards reached the line at a
/// third of their colour and stopped dead on it.
class IntroRain extends StatelessWidget {
  const IntroRain();

  /// How far above the band the box reaches, in the band's own units.
  /// Deeper than a phone's status bar and the sky under it once scaled, on
  /// the tallest phone, so the top of the box is off the screen.
  static const double above = 130;
  static const double boxHeight = kIntroBandHeight + above;

  /// Over how much of the box's foot a card goes from whole to gone.
  static const double fadeLength = 90;

  static const List<Color> _palette = [
    Color(0xFFFF2E9C),
    Color(0xFF2B4BFF),
    Color(0xFFFFC93C),
    Color(0xFF00B083),
    Color(0xFF7A5CFF),
    Color(0xFFFF9500),
    Color(0xFF00A3FF),
    Color(0xFFFF4E2D),
    Color(0xFFC24BE0),
    Color(0xFF2FA84F),
    Color(0xFF00C2A8),
    Color(0xFFFF5AD1),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: kIntroBandWidth,
      height: kIntroBandHeight,
      child: OverflowBox(
        alignment: Alignment.bottomCenter,
        minHeight: boxHeight,
        maxHeight: boxHeight,
        // Clipped to the box: its top is off the screen, and no card
        // reaches its foot while it can still be seen.
        child: ClipRect(
          child: Stack(
            children: [
              Opacity(
                opacity: 0.5,
                child: Stack(
                  children: [
                    for (int i = 0; i < 10; i++)
                      _FallingCard(
                        left: 4 + seeded(i, 33.19) * 88,
                        width: 16 + seeded(i, 45.11) * 12,
                        height: 22 + seeded(i, 45.11) * 16,
                        color: _palette[(i + 2) % _palette.length],
                        turns: (seeded(i, 78.233) * 40 - 20) / 360,
                        seconds: 10 + seeded(i, 21.7) * 6,
                        offset: seeded(i, 9.13) * 14,
                        opacity: 1,
                        radius: 6,
                      ),
                  ],
                ),
              ),
              for (int i = 0; i < 18; i++)
                _FallingCard(
                  left: 2 + seeded(i, 12.9898) * 90,
                  width: 26 + seeded(i, 45.11) * 30,
                  height: 36 + seeded(i, 45.11) * 42,
                  color: _palette[i % _palette.length],
                  turns: (seeded(i, 78.233) * 46 - 23) / 360,
                  seconds: 6.5 + seeded(i, 21.7) * 5,
                  offset: seeded(i, 9.13) * 11,
                  opacity: 0.5 + seeded(i, 33.7) * 0.5,
                  radius: 8,
                  shadow: true,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FallingCard extends StatefulWidget {
  const _FallingCard({
    required this.left,
    required this.width,
    required this.height,
    required this.color,
    required this.turns,
    required this.seconds,
    required this.offset,
    required this.opacity,
    required this.radius,
    this.shadow = false,
  });

  final double left;
  final double width;
  final double height;
  final Color color;
  final double turns;
  final double seconds;

  /// How far into the loop this card starts, so they do not fall in step.
  final double offset;
  final double opacity;
  final double radius;
  final bool shadow;

  @override
  State<_FallingCard> createState() => _FallingCardState();
}

class _FallingCardState extends State<_FallingCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (widget.seconds * 1000).round()),
  );

  @override
  void initState() {
    super.initState();
    _c.value = (widget.offset / widget.seconds) % 1;
    _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget card = Transform.rotate(
      angle: widget.turns * 2 * math.pi,
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(widget.radius),
          boxShadow: widget.shadow
              ? const [
                  BoxShadow(
                    color: Color(0x80000000),
                    blurRadius: 24,
                    offset: Offset(0, 10),
                  ),
                ]
              : null,
        ),
      ),
    );

    return Positioned(
      // Placed inside the box rather than across its edge. Fractions of the
      // full width put a wide card half outside, and the clip then cuts it
      // down the middle — which reads as a rectangle drawn round the
      // animation rather than as cards falling past.
      left: widget.left / 100 * (kIntroBandWidth - widget.width),
      top: 0,
      child: MediaQuery.disableAnimationsOf(context)
          ? Opacity(opacity: widget.opacity * 0.6, child: card)
          : AnimatedBuilder(
              animation: _c,
              builder: (context, child) {
                final double t = _c.value;
                final double y = -170 + (IntroRain.boxHeight + 210) * t;
                // Gone before its foot reaches the foot of the box, which
                // is where the clip is: a card cut on a straight line is
                // the edge of a container. The foot allows for the turn.
                final double foot =
                    y +
                    widget.height +
                    widget.width * math.sin(widget.turns.abs() * 2 * math.pi);
                final double leaving =
                    ((IntroRain.boxHeight - foot) / IntroRain.fadeLength).clamp(
                      0.0,
                      1.0,
                    );
                final double arriving = t < 0.1 ? t / 0.1 : 1.0;
                return Transform.translate(
                  offset: Offset(0, y),
                  child: Opacity(
                    opacity: (widget.opacity * arriving * leaving).clamp(0, 1),
                    child: child,
                  ),
                );
              },
              child: card,
            ),
    );
  }
}

/// Scene 2 — a pill card, its bar move and its source.
///
/// The card's own words — its question, what to keep — stay in English, as
/// every real card is for now: a card drawn in Italian here would promise an
/// Italian card on the first morning. Everything around them is the app's
/// and speaks the reader's language: the subject, "tap to reveal", the
class _SlideIn extends StatefulWidget {
  const _SlideIn({required this.child, required this.delay});

  final Widget child;
  final Duration delay;

  @override
  State<_SlideIn> createState() => _SlideInState();
}

class _SlideInState extends State<_SlideIn>
    with SingleTickerProviderStateMixin {
  late final Duration _total = widget.delay + const Duration(milliseconds: 650);
  late final double _start =
      widget.delay.inMicroseconds / _total.inMicroseconds;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: _total,
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final double raw = ((_c.value - _start) / (1 - _start)).clamp(0, 1);
        final double t = Curves.easeOutCubic.transform(raw);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(28 * (1 - t), 0),
            child: Transform.rotate(
              angle: 6 * (1 - t) * math.pi / 180,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Scene 3 — the topic chips, a dozen of them lit.
class IntroChips extends StatelessWidget {
  const IntroChips();

  /// In the order the rows take them: three to a row, four rows. Nine in
  /// three rows filled little more than half the band and left a hole
  /// between the last row and the title.
  static const List<String> _names = [
    'Space',
    'Psychology',
    'Economics',
    'History',
    'Maths',
    'Nature',
    'Technology',
    'Philosophy',
    'Human body',
    'Science',
    'Music',
    'Cinema',
  ];

  /// One colour each, and no two the same. A grid where some are lit and
  /// the rest grey reads as a form half filled in; the point of the scene
  /// is that there are many subjects and they are not all alike.
  static const List<Color> _palette = [
    Color(0xFF2B4BFF),
    Color(0xFFFF4E2D),
    Color(0xFFFFC93C),
    Color(0xFFC97B2E),
    // Maths in its own blackboard jade, as the mix shows it a step later.
    kMathsJade,
    Color(0xFF2FA84F),
    Color(0xFF00A3FF),
    Color(0xFFC24BE0),
    Color(0xFF7A5CFF),
    Color(0xFFA6FF00),
    Color(0xFFFF2E9C),
    Color(0xFFFF9500),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 334,
      // Four rows sit in the middle of the band, which puts the first row
      // level with Skip in the corner; this much lower and the row clears
      // it, with the last row still short of the band's foot.
      child: Padding(
        padding: const EdgeInsets.only(top: 18),
        // The rows are set, not wrapped: where the names run long, as in
        // French, a wrap pushed one chip onto a fifth row of its own. A row
        // too wide for the band shrinks the whole grid a touch instead, all
        // of it alike, so no row is set smaller than the next.
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int row = 0; row < _names.length; row += 3)
                  Padding(
                    padding: EdgeInsets.only(top: row == 0 ? 0 : 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (int i = row; i < row + 3; i++) ...[
                          if (i > row) const SizedBox(width: 10),
                          _Pop(
                            duration: const Duration(milliseconds: 620),
                            delay: Duration(milliseconds: (120 + i * 60)),
                            child: _chip(context.l10n.subjectOf(_names[i]), i),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _chip(String name, int i) {
    final Color base = _palette[i % _palette.length];
    // Yellow and orange want dark type on them; everything else takes white.
    final bool pale = base.computeLuminance() > 0.45;
    return Container(
      // Tight enough that three fit a row at full size in most languages.
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: base,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: base.withValues(alpha: 0.45),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Text(
        name,
        style: AppText.body(
          size: 13.5,
          weight: FontWeight.w600,
          color: pale ? const Color(0xFF2B2400) : Colors.white,
        ),
      ),
    );
  }
}

/// Scene 4 — tomorrow morning and the fortnight it starts: the notification
/// that brings the five, the first of them, and the next fourteen days with
/// day one lit and the first week marked.
///
/// The three are one column, and the column is the buttons' width: where the
/// band is as wide as the screen, which is every phone tall enough to give
/// it its full height, the notification, the card and the days start and
/// end on the lines the buttons do. On a phone short enough to shrink the
/// band the column shrinks with it, centred.
///
/// It stands on the band's foot, and the card and the days take the band's
/// height: from the sizes that fit a short band up to the canvas's own. The
/// top of the band used to be kept clear for a Skip in the corner, which
/// is gone.
class IntroTomorrow extends StatelessWidget {
  const IntroTomorrow();

  /// Each height the drawing is made of, as short as it goes and as the
  /// canvas drew it: the band's room decides where between the two.
  static const (double, double) _noticePad = (7.5, 10.3);
  static const (double, double) _gapToCard = (8.0, 10.3);
  static const (double, double) _cardHeight = (92.0, 118.0);
  static const (double, double) _cardPad = (12.5, 13.7);
  static const (double, double) _gapToDays = (11.0, 20.5);
  static const (double, double) _dayHeight = (25.0, 34.2);
  static const (double, double) _gapToFoot = (6.0, 6.8);

  /// What does not grow: the notification's words, the gap between the
  /// two rows of days, and the captions under them.
  static const double _noticeWords = 30;
  static const double _dayGap = 4.3;
  static const double _footLine = 8.6;

  static double _grown((double, double) size, double t) =>
      size.$1 + (size.$2 - size.$1) * t;

  /// The whole drawing's height, [t] of the way from short to the canvas's.
  static double _heightAt(double t) =>
      _noticeWords +
      2 * _grown(_noticePad, t) +
      _grown(_gapToCard, t) +
      _grown(_cardHeight, t) +
      _grown(_gapToDays, t) +
      2 * _grown(_dayHeight, t) +
      _dayGap +
      _grown(_gapToFoot, t) +
      _footLine;

  /// The first card: a real subject, in its own colour.
  static final TopicStyle _subject = kTopics['economics']!;

  /// The five of day one, one colour for each card's subject.
  static final List<Color> _five = [
    kSpectrum[2],
    kSpectrum[0],
    kSpectrum[14],
    kSpectrum[12],
    kSpectrum[6],
  ];

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final double screen = MediaQuery.sizeOf(context).width;
    // The band is drawn [kIntroBandWidth] wide and shown as wide as the
    // screen, so the buttons' margin, in the band's units, is the margin
    // over the scale.
    final double column = screen <= 0
        ? 306
        : (kIntroBandWidth * (1 - 2 * kIntroSide / screen)).clamp(
            240.0,
            kIntroBandWidth,
          );
    final String time = MaterialLocalizations.of(context).formatTimeOfDay(
      _morning(),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    // Two points to spare: the words' own lines round a little over the
    // heights added up here.
    final double room = kIntroBandHeight - 2;
    final double short = _heightAt(0);
    final double t = ((room - short) / (_heightAt(1) - short)).clamp(0.0, 1.0);
    double at((double, double) size) => _grown(size, t);
    return SizedBox(
      width: kIntroBandWidth,
      height: kIntroBandHeight,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          width: column,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Rise(
                key: const ValueKey('intro-notice'),
                child: _notice(
                  l.introNotifyWhen(time),
                  l.introNotifyLine,
                  pad: at(_noticePad),
                ),
              ),
              SizedBox(height: at(_gapToCard)),
              _Rise(
                key: const ValueKey('intro-first-card'),
                delay: const Duration(milliseconds: 550),
                child: _card(
                  '${l.subjectOf(_subject.name).toUpperCase()} · '
                  '${l.introOneOfFive}',
                  l.introDayOne,
                  l.introTapTomorrow,
                  height: at(_cardHeight),
                  pad: at(_cardPad),
                ),
              ),
              SizedBox(height: at(_gapToDays)),
              KeyedSubtree(
                key: const ValueKey('intro-fortnight'),
                child: Column(
                  children: [
                    for (int row = 0; row < 2; row++) ...[
                      if (row > 0) const SizedBox(height: _dayGap),
                      Row(
                        children: [
                          for (int col = 0; col < 7; col++) ...[
                            if (col > 0) const SizedBox(width: 4.3),
                            Expanded(
                              child: _Rise(
                                delay: Duration(
                                  milliseconds: 40 * (row * 7 + col + 1),
                                ),
                                duration: const Duration(milliseconds: 500),
                                child: _DayTile(
                                  day: row * 7 + col + 1,
                                  five: _five,
                                  height: at(_dayHeight),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: at(_gapToFoot)),
              // One caption under each end of the days: the first is short
              // in every language, and the second takes what is left.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _foot(l.introDayOneTomorrow),
                  const SizedBox(width: 12),
                  Flexible(
                    child: _foot(l.introDaySevenStreak, align: TextAlign.right),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The hour the morning's notification comes at (reminder_times.dart).
  static TimeOfDay _morning() {
    final List<String> at = reminderTimes().first.split(':');
    return TimeOfDay(hour: int.parse(at.first), minute: int.parse(at.last));
  }

  /// The morning's notification, as the lock screen shows it.
  Widget _notice(String when, String line, {required double pad}) {
    return Container(
      padding: EdgeInsets.fromLTRB(12, pad, 12, pad),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(7.7),
            child: Image.asset(
              'assets/brand/mark-light.png',
              width: 29,
              height: 29,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
            ),
          ),
          const SizedBox(width: 9.4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      'Astute',
                      style: AppText.body(
                        size: 10.7,
                        weight: FontWeight.w600,
                        height: 1,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        when,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: AppText.body(
                          size: 9,
                          height: 1,
                          color: Colors.white.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3.4),
                FitText(
                  line,
                  maxLines: 1,
                  minSize: 8,
                  style: AppText.body(
                    size: 10.7,
                    height: 1.3,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The first of the five, face up, the way the deck deals it.
  Widget _card(
    String eyebrow,
    String day,
    String foot, {
    required double height,
    required double pad,
  }) {
    final Color ink = _subject.ink;
    final TextStyle meta = AppText.label(
      size: 7.7,
      weight: FontWeight.w700,
      spacing: 1.55,
      height: 1,
      color: ink.withValues(alpha: 0.55),
    );
    return Container(
      height: height,
      padding: EdgeInsets.fromLTRB(15.4, pad, 15.4, pad),
      decoration: BoxDecoration(
        color: _subject.color,
        borderRadius: BorderRadius.circular(19),
        boxShadow: const [
          BoxShadow(
            color: Color(0x80000000),
            blurRadius: 34,
            offset: Offset(0, 17),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  eyebrow,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: meta,
                ),
              ),
              const SizedBox(width: 8),
              Text(day, style: meta),
            ],
          ),
          // Tomorrow's card, an economics one, in English as the cards are.
          Text(
            kIntroTomorrowQuestion,
            maxLines: 2,
            style: AppText.display(
              size: 16,
              weight: FontWeight.w600,
              height: 1.15,
              spacing: -0.35,
              color: ink,
            ),
          ),
          FitText(
            foot,
            maxLines: 1,
            minSize: 6,
            style: AppText.label(
              size: 8.1,
              spacing: 1.2,
              height: 1,
              color: ink.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  /// A caption under the days, one at each end.
  Widget _foot(String text, {TextAlign align = TextAlign.left}) {
    return FitText(
      text,
      maxLines: 1,
      minSize: 6,
      textAlign: align,
      style: AppText.label(
        size: 8.6,
        spacing: 0.7,
        height: 1,
        color: Colors.white.withValues(alpha: 0.4),
      ),
    );
  }
}

/// One of the fourteen days: the first lit, with its five in their
/// subjects' colours; the seventh and the fourteenth marked with a dashed
/// edge; the rest still dark.
class _DayTile extends StatelessWidget {
  const _DayTile({required this.day, required this.five, this.height = 25});

  final int day;
  final List<Color> five;
  final double height;

  @override
  Widget build(BuildContext context) {
    final bool lit = day == 1;
    final bool marked = day == 7 || day == 14;
    final Color ink = lit
        ? Colors.white
        : Colors.white.withValues(alpha: marked ? 0.55 : 0.28);
    final Widget tile = Container(
      height: height,
      padding: const EdgeInsets.fromLTRB(4.3, 3.4, 4.3, 3.4),
      decoration: BoxDecoration(
        // The lit day is solid: a glow is drawn under the whole box, and
        // through a see-through one it greyed the day it was meant to ring.
        color: lit
            ? Color.alphaBlend(
                Colors.white.withValues(alpha: 0.1),
                const Color(0xFF09090C),
              )
            : Colors.white.withValues(alpha: 0.035),
        borderRadius: BorderRadius.circular(7.7),
        border: lit ? Border.all(color: Colors.white, width: 1.3) : null,
        boxShadow: lit
            ? [
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.6),
                  blurRadius: 22,
                  spreadRadius: -3.4,
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$day',
            style: AppText.body(
              size: 6.8,
              weight: FontWeight.w600,
              height: 1,
              color: ink,
            ),
          ),
          Row(
            children: [
              for (int k = 0; k < five.length; k++) ...[
                if (k > 0) const SizedBox(width: 1.7),
                Container(
                  width: 3.85,
                  height: 3.85,
                  decoration: BoxDecoration(
                    color: lit ? five[k] : Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(1.3),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
    if (!marked) return tile;
    return CustomPaint(
      foregroundPainter: _DashedEdge(
        color: Colors.white.withValues(alpha: 0.3),
        width: 1.3,
        radius: 7.7,
      ),
      child: tile,
    );
  }
}

/// A dashed rounded edge, drawn just inside the box — the canvas's
/// `1.5px dashed`, which a border in Flutter has no way of saying.
class _DashedEdge extends CustomPainter {
  const _DashedEdge({
    required this.color,
    required this.width,
    required this.radius,
  });

  final Color color;
  final double width;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = (Offset.zero & size).deflate(width / 2);
    final Path edge = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    final double dash = width * 2.4;
    final double gap = width * 1.8;
    for (final metric in edge.computeMetrics()) {
      for (double at = 0; at < metric.length; at += dash + gap) {
        canvas.drawPath(
          metric.extractPath(at, math.min(at + dash, metric.length)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedEdge old) =>
      old.color != color || old.width != width || old.radius != radius;
}

/// Rises into place and fades in, after [delay] — the canvas `obRise`.
class _Rise extends StatefulWidget {
  const _Rise({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 600),
  });

  final Widget child;
  final Duration delay;
  final Duration duration;

  @override
  State<_Rise> createState() => _RiseState();
}

class _RiseState extends State<_Rise> with SingleTickerProviderStateMixin {
  // The delay is an interval inside one controller rather than a timer, as
  // in [_Pop]: a pending Future.delayed outlives a disposed widget.
  late final Duration _total = widget.delay + widget.duration;
  late final double _start =
      widget.delay.inMicroseconds / _total.inMicroseconds;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: _total,
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final double raw = ((_c.value - _start) / (1 - _start)).clamp(0, 1);
        final double t = Curves.ease.transform(raw);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - t)),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Scene 0's picture — the twenty subjects as a ribbon of cards, one card
/// each in its own colour, flowing across the band: left to right, rising
/// and falling, the near ones larger, round and round. With less motion
/// asked, the ribbon is drawn still, as one frame of it.
class IntroRibbon extends StatefulWidget {
  const IntroRibbon({super.key, this.gather = false});

  /// Whether the ribbon is first gathered on the wheel (IntroOrbits), and
  /// unwinds from it: the twenty leave their places round the mark and
  /// string out into the ribbon.
  final bool gather;

  @override
  State<IntroRibbon> createState() => _IntroRibbonState();
}

class _IntroRibbonState extends State<IntroRibbon>
    with TickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 28),
  );

  /// The unwinding from the wheel: still on it until [kIntroUnwindFrom] of
  /// the way, then out into the ribbon.
  late final AnimationController _m = AnimationController(
    vsync: this,
    duration: kIntroUnwind,
    value: widget.gather ? 0 : 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
      _c.value = 0.3;
      _m.value = 1;
    } else {
      if (!_c.isAnimating) _c.repeat();
      if (_m.value < 1 && !_m.isAnimating) _m.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    _m.dispose();
    super.dispose();
  }

  /// The twenty cards, built once: the ribbon only moves them.
  late final List<Widget> _cards = [
    for (final MixSubject subject in kMixSubjects)
      RepaintBoundary(
        key: ValueKey('intro-ribbon-${subject.key}'),
        child: Container(
          width: 46,
          height: 64,
          decoration: BoxDecoration(
            color: subject.color,
            borderRadius: BorderRadius.circular(9),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: SubjectIcon(
            subject: subject.name,
            size: 20,
            ink: subject.color.computeLuminance() > 0.45
                ? const Color(0xFF2B2400)
                : Colors.white,
          ),
        ),
      ),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final double w = box.maxWidth, h = box.maxHeight;
        return AnimatedBuilder(
          animation: Listenable.merge([_c, _m]),
          builder: (context, _) {
            const int n = 20;
            final double m = Curves.easeInOutCubic.transform(
              ((_m.value - kIntroUnwindFrom) / (1 - kIntroUnwindFrom)).clamp(
                0.0,
                1.0,
              ),
            );
            if (m == 0) return const SizedBox.expand();
            final List<(double, Widget)> cards = [];
            for (int i = 0; i < n; i++) {
              // Where along the ribbon, 0..1, moving on with time.
              final double u = (i / n + _c.value) % 1.0;
              final double x = -0.62 * w + u * 2.24 * w;
              final double phase = u * math.pi * 2 * 2;
              final double y = h * 0.52 + math.sin(phase) * h * 0.2;
              // Depth: the ribbon twists, the near half larger and in front.
              final double depth = (math.cos(phase * 0.8) + 1) / 2;
              final double scale = 0.72 + 0.38 * depth;
              final double tilt = math.cos(phase) * 0.32;
              const double cw = 46, ch = 64;
              // On the wheel: round the middle, where IntroOrbits draws
              // the twenty, small.
              final double a = -math.pi / 2 + i / n * 2 * math.pi;
              final double wx = w / 2 + math.cos(a) * 106;
              final double wy = h / 2 + math.sin(a) * 106;
              double lerp(double p, double q) => p + (q - p) * m;
              // Stacked by place along the ribbon, not by depth: the one
              // further on always over the one behind it, so neighbours never
              // trade places mid-screen. The order only turns over where u
              // wraps (x at -0.62w / 1.62w), off either edge.
              cards.add((
                u,
                Positioned(
                  left: lerp(wx, x) - cw / 2,
                  top: lerp(wy, y) - ch / 2,
                  child: Opacity(
                    opacity: (m * 3).clamp(0.0, 1.0),
                    child: Transform.rotate(
                      angle: lerp(a + math.pi / 2, tilt),
                      child: Transform.scale(
                        scale: lerp(0.3, scale),
                        child: _cards[i],
                      ),
                    ),
                  ),
                ),
              ));
            }
            cards.sort((a, b) => a.$1.compareTo(b.$1));
            return ClipRect(
              child: Stack(
                clipBehavior: Clip.none,
                children: [for (final c in cards) c.$2],
              ),
            );
          },
        );
      },
    );
  }
}

/// Scene 1 — the twenty subjects, all of them, as the site shows them: each
/// a chip in its own colour with its icon, arriving one after another in a
/// soft wave round the colour wheel. The reader chooses the mix from these.
class IntroTwentyChips extends StatelessWidget {
  const IntroTwentyChips({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: kIntroBandWidth,
      height: kIntroBandHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned(
            left: -40,
            right: -40,
            top: -120,
            // Never past the band's foot: under it are the title, the words
            // and the button, which stay clean.
            bottom: 0,
            child: _CardRain(),
          ),
          Center(child: _grid(context)),
        ],
      ),
    );
  }

  Widget _grid(BuildContext context) {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: kIntroBandWidth,
          child: RepaintBoundary(
            child: _Arrivals(
              children: [
                for (int i = 0; i < kMixSubjects.length; i++)
                  KeyedSubtree(
                    key: ValueKey('intro-chip-${kMixSubjects[i].key}'),
                    child: _chip(context, kMixSubjects[i]),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _chip(BuildContext context, MixSubject s) {
    final bool pale = s.color.computeLuminance() > 0.45;
    final Color ink = pale ? const Color(0xFF2B2400) : Colors.white;
    return Container(
      height: 31,
      padding: const EdgeInsets.fromLTRB(10, 0, 12, 0),
      decoration: BoxDecoration(
        color: s.color,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: s.color.withValues(alpha: 0.35),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SubjectIcon(subject: s.name, size: 14, ink: ink),
          const SizedBox(width: 5),
          Text(
            context.l10n.subjectName(s.key),
            style: AppText.body(
              size: 12.5,
              weight: FontWeight.w600,
              color: ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// The twenty arriving in their places, all on one clock. Every chip is
/// laid out from the first frame, so none moves another as it comes: only
/// transforms and opacity change. They come from the middle of the cloud
/// outwards, a ripple, each on a damped spring — up from a little below,
/// small, a touch turned — overshooting a hair and settling; then the
/// whole cloud breathes once, a soft settle, and holds still.
class _Arrivals extends StatefulWidget {
  const _Arrivals({required this.children});

  final List<Widget> children;

  @override
  State<_Arrivals> createState() => _ArrivalsState();
}

class _ArrivalsState extends State<_Arrivals>
    with SingleTickerProviderStateMixin {
  static const int _lead = 260, _step = 38, _rise = 720, _breath = 520;
  late final int _n = widget.children.length;
  late final int _total = _lead + _step * (_n ~/ 2) + _rise + _breath;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _total),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// A damped spring from 0 to 1: a few per cent over, back, still by 1.
  static double _spring(double t) {
    if (t <= 0) return 0;
    if (t >= 1) return 1;
    return 1 - math.exp(-6.5 * t) * math.cos(9.5 * t);
  }

  Widget _one(int i, double ms) {
    // Middle first: the two middle chips, then out a pair at a time.
    final double off = i - (_n - 1) / 2;
    final double start = _lead + _step * off.abs();
    final double raw = ((ms - start) / _rise).clamp(0.0, 1.0);
    final double s = _spring(raw);
    final double fade = Curves.easeOut.transform(math.min(1, raw * 2.6));
    final double turn = (i.isEven ? 1 : -1) * 0.10 * (1 - s);
    final double size = 0.55 + 0.45 * s;
    return Opacity(
      opacity: fade,
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..translateByDouble(off * 1.6 * (1 - s), 28 * (1 - s), 0, 1)
          ..rotateZ(turn)
          ..scaleByDouble(size, size, 1, 1),
        child: widget.children[i],
      ),
    );
  }

  Widget _wrap(List<Widget> children) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 7,
    runSpacing: 8,
    children: children,
  );

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return _wrap(widget.children);
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        if (_c.isCompleted) return _wrap(widget.children);
        final double ms = _c.value * _total;
        // The breath: the cloud, all in, eases a touch larger and back.
        final double b = ((ms - (_total - _breath)) / _breath).clamp(0.0, 1.0);
        return Transform.scale(
          scale: 1 + 0.025 * math.sin(math.pi * b),
          child: _wrap([for (int i = 0; i < _n; i++) _one(i, ms)]),
        );
      },
    );
  }
}

/// How long the first scene's wheel holds before it unwinds into the
/// ribbon, and how long the unwinding takes, as one span.
const Duration kIntroUnwind = Duration(milliseconds: 3600);

/// Where in [kIntroUnwind] the wheel lets go: the wheel draws itself in
/// 1.8 s (IntroOrbits) and is looked at a moment.
const double kIntroUnwindFrom = 0.6;

/// The wheel, faded away as the ribbon unwinds from it.
class IntroFadeAway extends StatefulWidget {
  const IntroFadeAway({super.key, required this.child});

  final Widget child;

  @override
  State<IntroFadeAway> createState() => _IntroFadeAwayState();
}

class _IntroFadeAwayState extends State<IntroFadeAway>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: kIntroUnwind,
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return const SizedBox();
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final double f = ((_c.value - kIntroUnwindFrom) / 0.22).clamp(0.0, 1.0);
        if (f >= 1) return const SizedBox();
        return Opacity(
          opacity: 1 - f,
          child: Transform.scale(scale: 1 + 0.25 * f, child: child),
        );
      },
    );
  }
}

/// Behind the twenty: cards in the subjects' colours, falling, always, at
/// their own speeds and turns, dimmed well back so the names stay first.
class _CardRain extends StatefulWidget {
  const _CardRain();

  @override
  State<_CardRain> createState() => _CardRainState();
}

class _CardRainState extends State<_CardRain>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
      _c.value = 0.4;
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) => AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final double w = box.maxWidth, h = box.maxHeight;
            // Soft at both ends: the cards come out of the dark above and
            // go back into it below, never cut at the edge of their room.
            // Clipped to its room: a mask only reaches as far as its box,
            // and the cards that fell past it were drawn unmasked, back at
            // full strength under the title.
            return ClipRect(
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (rect) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x00FFFFFF),
                    Color(0xFFFFFFFF),
                    Color(0xFFFFFFFF),
                    Color(0x00FFFFFF),
                  ],
                  stops: [0, 0.3, 0.55, 0.85],
                ).createShader(rect),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [for (int i = 0; i < 16; i++) _drop(i, w, h)],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _drop(int i, double w, double h) {
    final math.Random r = math.Random(i * 7919 + 13);
    final double speed = 1 + r.nextInt(2).toDouble();
    final double offset = r.nextDouble();
    final double u = (_c.value * speed + offset) % 1.0;
    final double size = 22 + r.nextDouble() * 18;
    final double x = r.nextDouble() * (w - size);
    final double y = -size * 1.5 + u * (h + size * 3);
    final double spin = (r.nextDouble() - 0.5) * 2;
    final Color c = kMixSubjects[(i * 3) % kMixSubjects.length].color;
    return Positioned(
      left: x + math.sin(u * math.pi * 2 + i) * 12,
      top: y,
      child: Transform.rotate(
        angle: spin * (0.4 + u * 2),
        child: Opacity(
          opacity: 0.26,
          child: Container(
            width: size,
            height: size * 1.4,
            decoration: BoxDecoration(
              color: c,
              borderRadius: BorderRadius.circular(size * 0.18),
            ),
          ),
        ),
      ),
    );
  }
}
