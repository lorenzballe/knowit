/// When the reader usually reads: the phone as it will be at that hour. Its
/// lock screen wears the sky of the time picked (HourSky), the hour stands
/// large in the phone's own letters, and the one notification the app sends
/// comes down on it with its real words: the question of the card that will
/// be there. Under it the three times to pick from (owner, 2 January 2027:
/// "it was better with the phone", and the earlier one was not convincing).
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../data/topics.dart' show inkOn;
import '../l10n/l10n.dart';
import '../l10n/dates.dart' show formatDay;
import '../screens/personalize_screen.dart'
    show HourMark, HourMarkPainter, HourSky;
import '../state/personal_answers.dart';
import '../theme.dart';
import '../widgets/fit_text.dart';
import '../widgets/ui.dart' show clockTime;
import 'start_look.dart';
import 'start_model.dart';

class StartWhen extends StatelessWidget {
  const StartWhen({super.key, required this.model});

  final StartModel model;

  static const Map<ReadWhen, (HourMark, Color)> _marks = {
    ReadWhen.morning: (HourMark.sunrise, Color(0xFFFF9A3D)),
    ReadWhen.lunch: (HourMark.coffee, Color(0xFFFFE600)),
    ReadWhen.evening: (HourMark.moon, Color(0xFFA78BFF)),
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    String name(ReadWhen w) => switch (w) {
      ReadWhen.morning => l.reminderAskMorning,
      ReadWhen.lunch => l.startWhenBreak,
      ReadWhen.evening => l.reminderAskEvening,
    };
    return StartPageFrame(
      title: StartTitle(l.startWhenTitle),
      sub: StartSub(l.startWhenLine),
      needs: geo.pick(430, middle: 400, small: 360),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: geo.pick(22, middle: 16, small: 12)),
          Expanded(
            child: Rise(2, child: _Phone(model: model)),
          ),
          SizedBox(height: geo.pick(16, small: 10)),
          Rise(
            3,
            child: SizedBox(
              height: geo.pick(106, middle: 98, small: 84),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (int i, ReadWhen w)
                      in ReadWhen.values.indexed) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(
                      child: _Hour(
                        key: ValueKey('start-when-${w.name}'),
                        mark: _marks[w]!.$1,
                        colour: _marks[w]!.$2,
                        time: clockTime(context, PersonalAnswers.timeOf(w)),
                        name: name(w),
                        on: model.when == w,
                        onTap: () => model.sayWhen(w),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One time of the day: its sign, its hour, its name. Picked, the whole tile
/// is its colour.
class _Hour extends StatelessWidget {
  const _Hour({
    super.key,
    required this.mark,
    required this.colour,
    required this.time,
    required this.name,
    required this.on,
    required this.onTap,
  });

  final HourMark mark;
  final Color colour;
  final String time;
  final String name;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final StartGeo geo = StartGeo.of(context);
    final Color ink = on ? inkOn(colour) : kStartInk;
    return StartTap(
      onTap: onTap,
      picked: on,
      label: '$name, $time',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: on ? colour : const Color(0xFF161619),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox.square(
              dimension: geo.pick(27, small: 22),
              child: CustomPaint(
                painter: HourMarkPainter(mark, on ? ink : colour),
              ),
            ),
            SizedBox(height: geo.pick(9, small: 6)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  time,
                  maxLines: 1,
                  style:
                      AppText.display(
                        size: geo.pick(21, small: 19),
                        weight: FontWeight.w600,
                        height: 1,
                        spacing: -0.4,
                        color: ink,
                      ).copyWith(
                        fontFeatures: const [
                          ui.FontFeature.liningFigures(),
                          ui.FontFeature.tabularFigures(),
                        ],
                      ),
                ),
              ),
            ),
            SizedBox(height: geo.pick(6, small: 4)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: FitText(
                name,
                maxLines: 1,
                minSize: 11,
                textAlign: TextAlign.center,
                style: AppText.body(
                  size: 13,
                  weight: FontWeight.w600,
                  height: 1.2,
                  color: ink.withValues(alpha: on ? 0.82 : 0.62),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Phone extends StatefulWidget {
  const _Phone({required this.model});

  final StartModel model;

  @override
  State<_Phone> createState() => _PhoneState();
}

class _PhoneState extends State<_Phone> with TickerProviderStateMixin {
  /// The notification coming down.
  late final AnimationController _drop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 640),
  );

  /// The sky, 0 in the morning, 1 at noon, 2 at night.
  late final AnimationController _sky = AnimationController(
    vsync: this,
    upperBound: 2,
    value: _at.toDouble(),
  );
  late int _to = _at;
  Timer? _wait;
  bool _first = true;

  int get _at => ReadWhen.values.indexOf(widget.model.when);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_first && _drop.value == 0 && _wait == null) _bring();
  }

  @override
  void didUpdateWidget(_Phone old) {
    super.didUpdateWidget(old);
    if (_at == _to) return;
    _to = _at;
    if (MediaQuery.disableAnimationsOf(context)) {
      _sky.value = _to.toDouble();
    } else {
      _sky.animateTo(
        _to.toDouble(),
        duration: const Duration(milliseconds: 760),
        curve: Curves.easeInOutCubic,
      );
    }
    _bring();
  }

  void _bring() {
    _wait?.cancel();
    if (MediaQuery.disableAnimationsOf(context)) {
      _drop.value = 1;
      return;
    }
    _drop.value = 0;
    _wait = Timer(Duration(milliseconds: _first ? 820 : 360), () {
      if (!mounted) return;
      if (!_first) HapticFeedback.lightImpact();
      _first = false;
      _drop.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _wait?.cancel();
    _drop.dispose();
    _sky.dispose();
    super.dispose();
  }

  /// The phone's own letters, as its lock screen sets them.
  static TextStyle _system(
    double size,
    double height,
    FontWeight weight, {
    Color color = Colors.white,
    double spacing = 0,
  }) => TextStyle(
    fontFamily: defaultTargetPlatform == TargetPlatform.iOS
        ? (size >= 20 ? 'CupertinoSystemDisplay' : 'CupertinoSystemText')
        : 'Roboto',
    fontSize: size,
    height: height / size,
    fontWeight: weight,
    letterSpacing: spacing,
    color: color,
  );

  /// The sky's own ground, behind what stands in it.
  static Color _ground(double at) => at <= 1
      ? Color.lerp(const Color(0xFF5B1FD1), const Color(0xFF1478FF), at)!
      : Color.lerp(const Color(0xFF1478FF), const Color(0xFF160C5C), at - 1)!;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final String at = PersonalAnswers.timeOf(widget.model.when);
    final DateTime day = widget.model.app.firstNudgeAt(at);
    final String tag = Localizations.localeOf(context).toLanguageTag();
    final String question = widget.model.app.nudgeOn(day).question;
    final bool tight = geo.room != StartRoom.large;
    return ExcludeSemantics(
      child: MediaQuery.withNoTextScaling(
        child: LayoutBuilder(
          builder: (context, box) {
            final double wide = math.min(338, box.maxWidth - 6);
            final double seen = box.maxHeight;
            return Center(
              child: SizedBox(
                width: wide,
                height: seen,
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (r) => ui.Gradient.linear(
                    Offset(0, seen - 46),
                    Offset(0, seen),
                    const [Colors.black, Color(0x00000000)],
                  ),
                  child: ClipRect(
                    clipper: const _SidesOut(),
                    child: OverflowBox(
                      alignment: Alignment.topCenter,
                      minHeight: wide * 2.06,
                      maxHeight: wide * 2.06,
                      child: CustomPaint(
                        painter: const _FramePainter(),
                        child: Padding(
                          padding: const EdgeInsets.all(_FramePainter.edge),
                          child: ClipRSuperellipse(
                            borderRadius: BorderRadius.circular(
                              _FramePainter.radius - _FramePainter.edge,
                            ),
                            child: Stack(
                              children: [
                                Positioned(
                                  top: 0,
                                  left: 0,
                                  right: 0,
                                  // As tall as what is seen of the phone, so
                                  // that its hills are.
                                  height: seen + 6,
                                  child: AnimatedBuilder(
                                    animation: _sky,
                                    builder: (context, _) => ColoredBox(
                                      color: _ground(_sky.value),
                                      child: CustomPaint(
                                        painter: HourSky(
                                          _sky.value,
                                          lock: true,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const Positioned(
                                  top: 11,
                                  left: 0,
                                  right: 0,
                                  height: 30,
                                  child: CustomPaint(painter: _TopPainter()),
                                ),
                                Positioned(
                                  top: tight ? 50 : 58,
                                  left: 20,
                                  right: 20,
                                  child: FitText(
                                    formatDay(DateFormat.MMMMEEEEd(tag), day),
                                    maxLines: 1,
                                    minSize: 13,
                                    textAlign: TextAlign.center,
                                    style: _system(
                                      18,
                                      22,
                                      FontWeight.w600,
                                      spacing: -0.2,
                                      color: const Color(0xEBFFFFFF),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: tight ? 66 : 76,
                                  left: 16,
                                  right: 16,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      // A lock screen says the hour and its
                                      // minutes alone, whichever way it
                                      // counts.
                                      clockTime(
                                        context,
                                        at,
                                      ).replaceAll(RegExp(r'[^0-9:.]'), ''),
                                      style:
                                          _system(
                                            tight ? 74 : 92,
                                            tight ? 82 : 100,
                                            FontWeight.w600,
                                            spacing: -3,
                                          ).copyWith(
                                            fontFeatures: const [
                                              ui.FontFeature.tabularFigures(),
                                            ],
                                          ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 9,
                                  right: 9,
                                  top: 0,
                                  height:
                                      seen -
                                      _FramePainter.edge -
                                      (tight ? 24 : 38),
                                  child: Align(
                                    alignment: Alignment.bottomCenter,
                                    child: AnimatedBuilder(
                                      animation: _drop,
                                      builder: (context, child) {
                                        final double k = const Cubic(
                                          0.2,
                                          1.25,
                                          0.35,
                                          1,
                                        ).transform(_drop.value);
                                        return Opacity(
                                          opacity: (_drop.value * 2).clamp(
                                            0,
                                            1,
                                          ),
                                          child: Transform.translate(
                                            offset: Offset(0, -30 * (1 - k)),
                                            child: Transform.scale(
                                              scale: 0.92 + 0.08 * k,
                                              child: child,
                                            ),
                                          ),
                                        );
                                      },
                                      child: _Note(
                                        title: l.nudgeTitle,
                                        question: question,
                                        now: l.notifPreNow,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Cuts what is under the phone's page, not the keys at its sides.
class _SidesOut extends CustomClipper<Rect> {
  const _SidesOut();

  @override
  Rect getClip(Size size) => Rect.fromLTRB(-4, -1, size.width + 4, size.height);

  @override
  bool shouldReclip(_SidesOut old) => false;
}

/// The notification, measured off an iPhone: smoked glass with a thin line of
/// light round it, the app's icon, its title with the time at the end, the
/// question under it, in the phone's own letters. The whole question is said,
/// a hair smaller where it is long.
class _Note extends StatelessWidget {
  const _Note({required this.title, required this.question, required this.now});

  final String title;
  final String question;
  final String now;

  /// How many lines of a notification a lock screen shows.
  static const int lines = 4;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const Color ink = Color(0xFFF2F2F4);
      double size = 15;
      for (; size > 13; size -= 0.5) {
        final TextPainter words = TextPainter(
          text: TextSpan(
            text: question,
            style: _PhoneState._system(size, size * 1.24, FontWeight.w400),
          ),
          textDirection: Directionality.of(context),
          maxLines: 3,
        )..layout(maxWidth: box.maxWidth - 14 - 40 - 12 - 16);
        final bool whole = !words.didExceedMaxLines;
        words.dispose();
        if (whole) break;
      }
      return CustomPaint(
        foregroundPainter: const _RimPainter(26),
        child: ClipRSuperellipse(
          borderRadius: BorderRadius.circular(26),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 13, 16, 13),
              color: const Color(0x8A26262B),
              child: Row(
                children: [
                  CustomPaint(
                    foregroundPainter: const _RimPainter(10),
                    child: ClipRSuperellipse(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        'assets/brand/mark-light.png',
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.medium,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Expanded(
                              child: FitText(
                                title,
                                maxLines: 1,
                                minSize: 12,
                                style: _PhoneState._system(
                                  15,
                                  19,
                                  FontWeight.w600,
                                  spacing: -0.23,
                                  color: ink,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              now,
                              style: _PhoneState._system(
                                13,
                                18,
                                FontWeight.w400,
                                color: const Color(0x99FFFFFF),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          question,
                          maxLines: lines,
                          overflow: TextOverflow.ellipsis,
                          style: _PhoneState._system(
                            size,
                            size * 1.24,
                            FontWeight.w400,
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
  );
}

/// The light along the edge of a glass: a hairline, bright along the top,
/// softer at the foot and all but gone at the sides.
class _RimPainter extends CustomPainter {
  const _RimPainter(this.radius);

  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect all = (Offset.zero & size).deflate(0.3);
    canvas.drawRSuperellipse(
      RSuperellipse.fromRectAndRadius(all, Radius.circular(radius)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0x99FFFFFF),
            Color(0x24FFFFFF),
            Color(0x24FFFFFF),
            Color(0x66FFFFFF),
          ],
          stops: [0, 0.28, 0.72, 1],
        ).createShader(all),
    );
  }

  @override
  bool shouldRepaint(_RimPainter old) => old.radius != radius;
}

/// What a phone has at its top: the island, and at its right how much it
/// hears and how much it has left.
class _TopPainter extends CustomPainter {
  const _TopPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, 15), width: 98, height: 29),
        const Radius.circular(15),
      ),
      Paint()..color = Colors.black,
    );
    // The eye of its camera, all but black.
    canvas
      ..drawCircle(
        Offset(cx + 35, 15),
        5.2,
        Paint()..color = const Color(0xFF0B0D14),
      )
      ..drawCircle(
        Offset(cx + 35, 15),
        2.2,
        Paint()..color = const Color(0xFF1B2440),
      );
    final Paint white = Paint()..color = Colors.white;
    final double y = 15;
    final double right = size.width - 30;
    // The battery.
    final Rect cell = Rect.fromLTWH(right - 24, y - 5.5, 22, 11);
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(cell, const Radius.circular(3.4)),
        Paint()
          ..color = const Color(0x73FFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cell.left + 1.8, cell.top + 1.8, 15, 7.4),
          const Radius.circular(1.9),
        ),
        white,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cell.right + 1.2, y - 2, 1.4, 4),
          const Radius.circular(0.8),
        ),
        Paint()..color = const Color(0x80FFFFFF),
      );
    // The air it is on: a dot and two arcs over it.
    final Offset air = Offset(cell.left - 13, y + 4.2);
    canvas.save();
    canvas.clipPath(
      Path()
        ..moveTo(air.dx, air.dy)
        ..lineTo(air.dx - 12, air.dy - 12)
        ..lineTo(air.dx + 12, air.dy - 12)
        ..close(),
    );
    canvas.drawCircle(air, 3, white);
    for (final double r in const [5.6, 9.2]) {
      canvas.drawCircle(
        air,
        r,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    canvas.restore();
    // Its bars.
    for (int i = 0; i < 4; i++) {
      final double tall = 3.6 + i * 2.2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(air.dx - 31 + i * 4.4, y + 5 - tall, 3, tall),
          const Radius.circular(0.9),
        ),
        white,
      );
    }
  }

  @override
  bool shouldRepaint(_TopPainter old) => false;
}

/// The phone round its screen: a band of dark metal that takes the light
/// from above, the black glass inside it, and the keys at its sides.
class _FramePainter extends CustomPainter {
  const _FramePainter();

  static const double edge = 10;
  static const double radius = 56;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect all = Offset.zero & size;
    final Paint metal = Paint()
      ..shader = ui.Gradient.linear(
        all.topLeft,
        all.topRight,
        const [
          Color(0xFF8D8D95),
          Color(0xFF3B3B41),
          Color(0xFF55555C),
          Color(0xFF3B3B41),
          Color(0xFF9A9AA2),
        ],
        const [0, 0.04, 0.5, 0.96, 1],
      );
    for (final Rect r in [
      const Rect.fromLTWH(-2.4, 96, 4, 26),
      const Rect.fromLTWH(-2.4, 142, 4, 50),
      const Rect.fromLTWH(-2.4, 204, 4, 50),
      Rect.fromLTWH(size.width - 1.6, 158, 4, 80),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(1.6)),
        Paint()..color = const Color(0xFF45454B),
      );
    }
    RSuperellipse body(double inset) => RSuperellipse.fromRectAndRadius(
      all.deflate(inset),
      Radius.circular(radius - inset),
    );
    canvas
      ..drawRSuperellipse(body(0), metal)
      ..drawRSuperellipse(body(2.6), Paint()..color = const Color(0xFF141416))
      ..drawRSuperellipse(body(3.4), Paint()..color = Colors.black);
    // The light on the metal's upper edge.
    canvas.drawRSuperellipse(
      body(0.4),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..shader = ui.Gradient.linear(
          all.topCenter,
          Offset(size.width / 2, 120),
          const [Color(0xCCFFFFFF), Color(0x1FFFFFFF)],
        ),
    );
  }

  @override
  bool shouldRepaint(_FramePainter old) => false;
}
