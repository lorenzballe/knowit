/// What stands between a lesson's paragraphs, each written in the course's
/// own file and published with it (docs/COURSES.md, `stops`): a question, a
/// number to guess, a drawing, a large figure, a quotation, a card of the
/// app to open. As many as the lesson wants, where it wants them.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../analytics.dart';
import '../data/pill_bank.dart';
import '../data/topics.dart' show inkOn, legibleOn;
import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../screens/deck_viewer_screen.dart' show openDeckViewer;
import '../theme.dart';
import '../widgets/press_scale.dart';
import '../widgets/skill_score.dart' show scoreNumber;
import '../widgets/subject_icon.dart';
import 'course_box.dart' show SubjectObject;
import 'courses.dart';
import 'cover_print.dart' show CoverPrint;
import 'lesson_page.dart' show courseInk, courseReader;

/// A drawing of a course: an SVG as text, or the path of a picture
/// published with the cards (`courses/<name>.webp`), [shape] wide to its
/// height. [plain] until it is there, and where it cannot be drawn.
class CourseArt extends StatelessWidget {
  const CourseArt(
    this.art, {
    super.key,
    required this.plain,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.shape = 1,
  });

  final String art;
  final Widget plain;
  final BoxFit fit;
  final Alignment alignment;
  final double shape;

  @override
  Widget build(BuildContext context) => art.startsWith('<svg')
      ? SvgPicture.string(
          art,
          fit: fit,
          alignment: alignment,
          width: double.infinity,
          height: double.infinity,
          placeholderBuilder: (_) => plain,
          errorBuilder: (_, _, _) => plain,
        )
      : CoverPrint(
          art,
          shape: shape,
          fit: fit,
          alignment: alignment,
          under: plain,
        );
}

/// The colour a drawing stands on: that of its first shape, which fills it.
/// Null for a picture, whose colour is not known.
Color? artGround(String? art) {
  if (art == null || !art.startsWith('<svg')) return null;
  final Match? first = RegExp(r'<rect[^>]*\bfill="#([0-9A-Fa-f]{6})"')
      .firstMatch(art);
  return first == null
      ? null
      : Color(0xFF000000 | int.parse(first[1]!, radix: 16));
}

/// What a course has on its cover: its own drawing, else its subject's mark;
/// nothing on a printed cover, whose picture has it already.
class CourseObject extends StatelessWidget {
  const CourseObject({super.key, required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    if (course.front != null) return const SizedBox.shrink();
    final Widget mark = SubjectObject(
      subject: course.subject.name,
      ink: Colors.white,
    );
    final String? cover = course.cover;
    return cover == null
        ? mark
        : CourseArt(cover, plain: mark, fit: BoxFit.contain);
  }
}

/// One stop, drawn. [at] is its place among the lesson's, from 0.
class StopView extends StatelessWidget {
  const StopView({
    super.key,
    required this.course,
    required this.lesson,
    required this.stop,
    required this.at,
  });

  final Course course;
  final Lesson lesson;
  final LessonStop stop;
  final int at;

  @override
  Widget build(BuildContext context) => switch (stop) {
    final LessonAsk s => AskStop(
      course: course,
      ask: s,
      name: at == 0 ? 'lesson-ask' : 'lesson-ask$at',
      onSaid: (right) => _said(right),
    ),
    final LessonGuess s => GuessStop(
      course: course,
      guess: s,
      name: 'lesson-guess$at',
      onSaid: (right) => _said(right),
    ),
    final LessonDrawing s => _Drawing(course: course, drawing: s),
    final LessonFigure s => _Figure(course: course, figure: s),
    final LessonQuote s => _Quote(course: course, quote: s),
    final LessonCard s => _Card(lesson: lesson, id: s.card),
  };

  void _said(bool right) => Analytics.capture('lesson answered', {
    'course': course.id,
    'lesson': lesson.id,
    'stop': at,
    'right': right,
  });
}

Duration _time(BuildContext context) => MediaQuery.disableAnimationsOf(context)
    ? const Duration(milliseconds: 1)
    : const Duration(milliseconds: 280);

/// What a stop with something to do is set in: on the page itself, the
/// question in its large face, and why, once it has been answered.
///
/// Owner, 1 January 2027: no boxes filled with one colour in a lesson.
class _Panel extends StatelessWidget {
  const _Panel({
    super.key,
    required this.course,
    required this.question,
    required this.child,
    required this.why,
    required this.told,
  });

  final Course course;
  final String question, why;
  final Widget child;
  final bool told;

  @override
  Widget build(BuildContext context) {
    final Color ink = context.p.ink;
    return Pad(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            question,
            style: AppText.display(
              size: 27,
              weight: FontWeight.w600,
              height: 1.16,
              spacing: -0.6,
              color: ink,
            ),
          ),
          const Gap(16),
          child,
          AnimatedSize(
            duration: _time(context),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: !told
                ? const SizedBox(width: double.infinity)
                : Pad(
                    padding: const EdgeInsets.only(top: 18),
                    child: Text(
                      why,
                      key: const ValueKey('lesson-why'),
                      style: AppText.body(
                        size: 17,
                        height: 1.5,
                        color: ink.withValues(alpha: 0.86),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// A question, judged at once and explained.
class AskStop extends StatefulWidget {
  const AskStop({
    super.key,
    required this.course,
    required this.ask,
    required this.name,
    required this.onSaid,
  });

  final Course course;
  final LessonAsk ask;
  final String name;
  final ValueChanged<bool> onSaid;

  @override
  State<AskStop> createState() => _AskStopState();
}

class _AskStopState extends State<AskStop> {
  int? _said;

  void _say(int i) {
    final bool right = i == widget.ask.answer;
    right ? HapticFeedback.mediumImpact() : HapticFeedback.lightImpact();
    setState(() => _said = i);
    widget.onSaid(right);
  }

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final Color ink = p.ink;
    final int? said = _said;
    Widget option(int i) {
      final bool right = said != null && i == widget.ask.answer;
      final bool wrong = said == i && !right;
      final bool rest = said != null && !right && !wrong;
      return Semantics(
        button: said == null,
        selected: said == i,
        child: GestureDetector(
          key: ValueKey('${widget.name}-$i'),
          onTap: said == null ? () => _say(i) : null,
          behavior: HitTestBehavior.opaque,
          child: Container(
            constraints: const BoxConstraints(minHeight: 62),
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: p.lineStrong),
                bottom: i == widget.ask.options.length - 1
                    ? BorderSide(color: p.lineStrong)
                    : BorderSide.none,
              ),
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: _time(context),
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: right ? widget.course.color : null,
                    shape: BoxShape.circle,
                    border: right
                        ? null
                        : Border.all(
                            color: ink.withValues(alpha: rest ? 0.22 : 0.45),
                            width: 1.7,
                          ),
                  ),
                  child: right
                      ? Icon(
                          Icons.check_rounded,
                          size: 19,
                          color: courseInk(widget.course),
                        )
                      : wrong
                      ? Icon(Icons.close_rounded, size: 17, color: ink)
                      : null,
                ),
                const Gap.across(14),
                Expanded(
                  child: Text(
                    widget.ask.options[i],
                    style: AppText.body(
                      size: 17.5,
                      weight: right ? FontWeight.w700 : FontWeight.w500,
                      height: 1.35,
                      color: ink.withValues(
                        alpha: rest || wrong ? 0.55 : 1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return _Panel(
      key: ValueKey(widget.name),
      course: widget.course,
      question: widget.ask.question,
      why: widget.ask.why,
      told: said != null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < widget.ask.options.length; i++) option(i),
        ],
      ),
    );
  }
}

/// A number to guess on a line, then the true one beside it.
class GuessStop extends StatefulWidget {
  const GuessStop({
    super.key,
    required this.course,
    required this.guess,
    required this.name,
    required this.onSaid,
  });

  final Course course;
  final LessonGuess guess;
  final String name;
  final ValueChanged<bool> onSaid;

  @override
  State<GuessStop> createState() => _GuessStopState();
}

class _GuessStopState extends State<GuessStop> {
  LessonGuess get g => widget.guess;
  late double _at = (g.min + g.max) / 2;
  bool _told = false;

  int get _said => ((_at - g.min) / g.step).round() * g.step + g.min;

  String _number(BuildContext context, int n) =>
      g.unit.replaceFirst('{n}', scoreNumber(context, n));

  static const double _thumb = 15;

  /// The line once told: the reader's place on it, faint, and the true one.
  Widget _answered(Color ink, Color ground, Color on) {
    Widget at(int n, double size, Widget dot) => Pad(
      padding: EdgeInsets.symmetric(horizontal: _thumb - size / 2),
      child: Align(
        alignment: AlignmentDirectional(
          (n - g.min) / (g.max - g.min) * 2 - 1,
          0,
        ),
        child: SizedBox.square(dimension: size, child: dot),
      ),
    );
    return Stack(
      children: [
        Center(
          child: Container(
            height: 6,
            margin: const EdgeInsets.symmetric(horizontal: _thumb - 3),
            decoration: BoxDecoration(
              color: ink.withValues(alpha: 0.2),
              borderRadius: rounded(3),
            ),
          ),
        ),
        if (_said != g.answer)
          at(
            _said,
            20,
            DecoratedBox(
              decoration: BoxDecoration(
                color: context.p.surface,
                shape: BoxShape.circle,
                border: Border.all(color: ink, width: 3),
              ),
            ),
          ),
        at(
          g.answer,
          30,
          DecoratedBox(
            decoration: BoxDecoration(color: ground, shape: BoxShape.circle),
            child: Icon(Icons.check_rounded, size: 20, color: on),
          ),
        ),
      ],
    );
  }

  void _lock() {
    HapticFeedback.mediumImpact();
    setState(() => _told = true);
    // Within a tenth of the line is right.
    widget.onSaid((_said - g.answer).abs() <= (g.max - g.min) / 10);
  }

  @override
  Widget build(BuildContext context) {
    final Color ink = context.p.ink;
    final Color ground = legibleOn(widget.course.color, context.p.surface);
    final Color on = inkOn(ground);
    final TextStyle large = AppText.display(
      size: 58,
      weight: FontWeight.w600,
      height: 1,
      spacing: -2,
      color: ink,
    );
    return _Panel(
      key: ValueKey(widget.name),
      course: widget.course,
      question: g.question,
      why: g.why,
      told: _told,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              _number(context, _told ? g.answer : _said),
              key: ValueKey('${widget.name}-number'),
              style: large,
            ),
          ),
          if (_told) ...[
            const Gap(6),
            Text(
              context.l10n.threeYouSaid(_number(context, _said)),
              style: AppText.body(
                size: 16,
                weight: FontWeight.w600,
                color: ink,
              ),
            ),
          ],
          const Gap(14),
          SizedBox(
            height: 48,
            child: _told
                ? _answered(ink, ground, on)
                : SliderTheme(
                    data: SliderThemeData(
                      trackHeight: 6,
                      trackShape: const _Even(),
                      activeTrackColor: ink,
                      inactiveTrackColor: ink.withValues(alpha: 0.2),
                      thumbColor: ground,
                      overlayColor: ink.withValues(alpha: 0.12),
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: _thumb,
                        elevation: 0,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: _thumb),
                    ),
                    child: Slider(
                      key: ValueKey('${widget.name}-line'),
                      min: g.min.toDouble(),
                      max: g.max.toDouble(),
                      value: _at,
                      semanticFormatterCallback: (_) => _number(context, _said),
                      onChanged: (v) {
                        final int was = _said;
                        setState(() => _at = v);
                        if (was != _said) HapticFeedback.selectionClick();
                      },
                    ),
                  ),
          ),
          if (!_told) ...[
            const Gap(12),
            Semantics(
              button: true,
              child: GestureDetector(
                key: ValueKey('${widget.name}-lock'),
                onTap: _lock,
                child: PressScale(
                  live: true,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 56),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: ground,
                      borderRadius: rounded(28),
                    ),
                    child: Text(
                      context.l10n.sceneLockIn,
                      style: AppText.body(
                        size: 17,
                        weight: FontWeight.w700,
                        color: on,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The slider's line, as thick before the thumb as after it.
class _Even extends RoundedRectSliderTrackShape {
  const _Even();

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isDiscrete = false,
    bool isEnabled = false,
    double additionalActiveTrackHeight = 0,
  }) => super.paint(
    context,
    offset,
    parentBox: parentBox,
    sliderTheme: sliderTheme,
    enableAnimation: enableAnimation,
    textDirection: textDirection,
    thumbCenter: thumbCenter,
    secondaryOffset: secondaryOffset,
    isDiscrete: isDiscrete,
    isEnabled: isEnabled,
    additionalActiveTrackHeight: 0,
  );
}

class _Drawing extends StatelessWidget {
  const _Drawing({required this.course, required this.drawing});

  final Course course;
  final LessonDrawing drawing;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ClipRRect(
        borderRadius: rounded(30),
        child: AspectRatio(
          aspectRatio: drawing.shape,
          child: Semantics(
            image: true,
            label: drawing.line,
            child: CourseArt(
              drawing.art,
              shape: drawing.shape,
              plain: ColoredBox(
                color: course.color,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
      if (drawing.line case final String line) ...[
        const Gap(10),
        ExcludeSemantics(
          child: Text(
            line,
            style: AppText.body(
              size: 15,
              height: 1.4,
              color: context.p.inkMuted,
            ),
          ),
        ),
      ],
    ],
  );
}

class _Figure extends StatelessWidget {
  const _Figure({required this.course, required this.figure});

  final Course course;
  final LessonFigure figure;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          figure.big,
          style: AppText.display(
            size: 84,
            weight: FontWeight.w600,
            height: 1,
            spacing: -3,
            color: legibleOn(course.color, context.p.surface),
          ),
        ),
      ),
      const Gap(8),
      Text(
        figure.line,
        style: AppText.body(
          size: 17,
          weight: FontWeight.w600,
          height: 1.4,
          color: context.p.ink,
        ),
      ),
    ],
  );
}

class _Quote extends StatelessWidget {
  const _Quote({required this.course, required this.quote});

  final Course course;
  final LessonQuote quote;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        quote.text,
        style: AppText.display(
          size: 29,
          weight: FontWeight.w500,
          height: 1.22,
          spacing: -0.7,
          color: context.p.ink,
        ),
      ),
      if (quote.by case final String by) ...[
        const Gap(12),
        Text(
          by,
          style: AppText.body(
            size: 15,
            weight: FontWeight.w700,
            color: legibleOn(course.color, context.p.surface),
          ),
        ),
      ],
    ],
  );
}

/// A card of the app, to open and answer without leaving the lesson. One
/// this phone has not got is passed over.
class _Card extends StatelessWidget {
  const _Card({required this.lesson, required this.id});

  final Lesson lesson;
  final String id;

  @override
  Widget build(BuildContext context) {
    final Pill? pill = PillBank.byId(id);
    if (pill == null) return const SizedBox.shrink();
    final Color ink = pill.ink;
    return Semantics(
      button: true,
      child: GestureDetector(
        key: ValueKey('lesson-card-$id'),
        onTap: () {
          HapticFeedback.lightImpact();
          openDeckViewer(
            context,
            courseReader!,
            [pill],
            lesson.title,
            countsAsRead: true,
            source: 'lesson',
          );
        },
        child: PressScale(
          live: true,
          child: Container(
            constraints: const BoxConstraints(minHeight: 190),
            padding: margins(
              context,
              const EdgeInsets.fromLTRB(20, 20, 20, 20),
            ),
            decoration: BoxDecoration(
              color: pill.color,
              borderRadius: rounded(30),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SubjectIcon(subject: pill.topic, size: 18, ink: ink),
                    const Gap.across(8),
                    Expanded(
                      child: Text(
                        context.l10n.subjectOf(pill.topic),
                        style: AppText.body(
                          size: 14.5,
                          weight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                    ),
                  ],
                ),
                const Gap(16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        pill.question,
                        style: AppText.display(
                          size: 25,
                          weight: FontWeight.w600,
                          height: 1.14,
                          spacing: -0.6,
                          color: ink,
                        ),
                      ),
                    ),
                    const Gap.across(14),
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: ink,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 23,
                        color: inkOn(ink),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
