/// A course to read (docs/COURSES.md): what the reader may open, a lesson's
/// scene and its row on the course's page, the lesson itself (one long page,
/// its scene at the top, a question half way and the rule it leaves), and
/// the page the course ends on.
library;

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../analytics.dart';
import '../data/topics.dart';
import '../l10n/l10n.dart';
import '../remote/knobs.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/chunky.dart';
import '../widgets/hand_glass.dart' show LiquidGlass;
import '../widgets/premium.dart' show requirePlus;
import '../widgets/quick_return.dart' show BackHeaderPage;
import '../widgets/ui.dart' show BackCircle, ScreenView;
import 'course_progress.dart';
import 'courses.dart';
import 'voice.dart';

/// How many courses a reader on the free plan reads whole, the first ones
/// they begin (`courses.free`).
const RemoteNumber kCoursesFree = RemoteNumber(
  'courses.free',
  fallback: 1,
  min: 0,
  max: 20,
);

/// How many lessons of any other course are open to everybody
/// (`courses.taste`).
const RemoteNumber kCoursesTaste = RemoteNumber(
  'courses.taste',
  fallback: 1,
  min: 0,
  max: 20,
);

/// How tall a lesson's scene stands at the top of its page
/// (`courses.scene`), the status bar's room included.
const RemoteNumber kLessonScene = RemoteNumber(
  'courses.scene',
  fallback: 430,
  min: 240,
  max: 560,
);

/// The size a lesson is set in (`courses.text`).
const RemoteNumber kLessonText = RemoteNumber(
  'courses.text',
  fallback: 19,
  min: 16,
  max: 24,
);

/// Who is reading, for the courses' pages, which are opened from places that
/// have no reader to hand. Set as the app starts.
AppState? courseReader;

/// The courses the reader has read something of, the first begun first.
List<Course> coursesBegun() {
  final Set<Course> out = {};
  for (final String id in CourseProgress.instance.done) {
    for (final Course c in kCourses) {
      if (c.lessons.any((l) => l.id == id)) out.add(c);
    }
  }
  return out.toList();
}

/// Whether the free plan gives [course] whole.
bool courseFree(Course course) {
  final List<Course> begun = coursesBegun();
  return begun.length < kCoursesFree.value ||
      begun.take(kCoursesFree.value).contains(course);
}

/// Whether lesson [at] of [course] opens for this reader.
bool lessonOpen(Course course, int at) =>
    (courseReader?.isPlus ?? true) ||
    at < kCoursesTaste.value ||
    courseFree(course);

/// Opens lesson [at] of [course], through the plans where it is locked, over
/// the page, or in place of the lesson before it with [instead].
void openLesson(
  BuildContext context,
  Course course,
  int at, {
  bool instead = false,
}) {
  void go() {
    if (!context.mounted) return;
    Analytics.capture('lesson opened', {'course': course.id, 'lesson': at + 1});
    final MaterialPageRoute<void> page = MaterialPageRoute<void>(
      builder: (_) => ReadingPage(course: course, at: at),
    );
    instead
        ? Navigator.of(context).pushReplacement(page)
        : Navigator.of(context).push(page);
  }

  if (lessonOpen(course, at)) return go();
  requirePlus(context, courseReader!, go, source: 'course');
}

/// The ink that reads on [course]'s colour.
Color courseInk(Course course) =>
    kTopics[course.subject.key]?.ink ?? Colors.black;

/// A lesson's scene, filling the room it is given; its course's colour
/// where it has none, or one that cannot be drawn.
class LessonArt extends StatelessWidget {
  const LessonArt({
    super.key,
    required this.course,
    required this.lesson,
    this.alignment = Alignment.center,
  });

  /// What of it shows in a shape not its own.
  final Alignment alignment;

  final Course course;
  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final Widget plain = ColoredBox(
      color: course.color,
      child: const SizedBox.expand(),
    );
    final String? art = lesson.art;
    if (art == null) return plain;
    return ExcludeSemantics(
      child: SvgPicture.string(
        art,
        fit: BoxFit.cover,
        alignment: alignment,
        width: double.infinity,
        height: double.infinity,
        placeholderBuilder: (_) => plain,
        errorBuilder: (_, _, _) => plain,
      ),
    );
  }
}

/// A lesson in its course's contents: its scene, its name, how long it is.
class LessonRow extends StatelessWidget {
  const LessonRow({
    super.key,
    required this.course,
    required this.at,
    required this.onTap,
    this.line,
  });

  final Course course;
  final int at;
  final VoidCallback? onTap;

  /// What stands under the name in place of the minutes.
  final String? line;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final Lesson lesson = course.lessons[at];
    final bool done = CourseProgress.instance.isDone(lesson.id);
    final bool open = lessonOpen(course, at);
    return Semantics(
      button: onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  width: 104,
                  height: 104,
                  child: LessonArt(course: course, lesson: lesson),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.title,
                      style: AppText.display(
                        size: 21,
                        weight: FontWeight.w600,
                        height: 1.15,
                        spacing: -0.4,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      line ?? context.l10n.minutesLabel(lesson.minutes),
                      style: AppText.body(
                        size: 14.5,
                        height: 1.35,
                        color: p.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (line == null && (done || !open)) ...[
                const SizedBox(width: 12),
                done
                    ? Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: course.color,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: courseInk(course),
                        ),
                      )
                    : Icon(Icons.lock_rounded, size: 18, color: p.inkMuted),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A lesson, on one long page.
class ReadingPage extends StatefulWidget {
  const ReadingPage({super.key, required this.course, required this.at});

  final Course course;
  final int at;

  @override
  State<ReadingPage> createState() => _ReadingPageState();
}

class _ReadingPageState extends State<ReadingPage> {
  final ScrollController _scroll = ScrollController();

  Course get course => widget.course;
  Lesson get lesson => course.lessons[widget.at];

  /// Whether its scene has gone up from under the status bar.
  bool _past = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_moved);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _moved() {
    final ScrollPosition s = _scroll.position;
    // Read to its last lines, it is read.
    if (s.pixels > s.maxScrollExtent - 160) _read();
    final bool past = s.pixels > kLessonScene.value - 80;
    if (past != _past) setState(() => _past = past);
  }

  void _read() {
    if (CourseProgress.instance.isDone(lesson.id)) return;
    CourseProgress.instance.finish(lesson.id);
    Analytics.capture('lesson read', {
      'course': course.id,
      'lesson': widget.at + 1,
    });
  }

  void _on() {
    HapticFeedback.mediumImpact();
    _read();
    if (widget.at + 1 < course.lessons.length) {
      openLesson(context, course, widget.at + 1, instead: true);
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => CourseEndPage(course: course)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    final MediaQueryData media = MediaQuery.of(context);
    final double scene = kLessonScene.value.toDouble().clamp(
      240,
      media.size.height * 0.56,
    );
    final double size = kLessonText.value.toDouble();
    final TextStyle prose = AppText.body(
      size: size,
      height: 1.58,
      color: p.ink.withValues(alpha: 0.86),
    );
    final LessonAsk? ask = lesson.ask;
    return ScreenView(
      name: 'lesson',
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: _past && !p.isDark
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: p.surface,
          body: BackHeaderPage(
            edgeAtRest: false,
            header: Row(
              children: [
                BackCircle(
                  floating: true,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                const Spacer(),
                _Listen(course: course, lesson: lesson),
              ],
            ),
            builder: (context, _) => SingleChildScrollView(
              key: const ValueKey('lesson-body'),
              controller: _scroll,
              dragStartBehavior: DragStartBehavior.down,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Scene(
                    height: scene,
                    scroll: _scroll,
                    course: course,
                    lesson: lesson,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l.lessonOfTotal(widget.at + 1, course.lessons.length),
                          style: AppText.body(
                            size: 15,
                            weight: FontWeight.w600,
                            color: p.inkMuted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Semantics(
                          header: true,
                          child: Text(
                            lesson.title,
                            style: AppText.display(
                              size: 40,
                              weight: FontWeight.w600,
                              height: 1.04,
                              spacing: -1.3,
                              color: p.ink,
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        for (final (int i, String said)
                            in lesson.paragraphs.indexed) ...[
                          if (lesson.heads[i] case final String head) ...[
                            const SizedBox(height: 22),
                            Semantics(
                              header: true,
                              child: Text(
                                head,
                                style: AppText.display(
                                  size: 27,
                                  weight: FontWeight.w600,
                                  height: 1.12,
                                  spacing: -0.7,
                                  color: p.ink,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          Text(
                            said,
                            // It opens in the voice of its title.
                            style: i == 0
                                ? AppText.display(
                                    size: size + 3,
                                    weight: FontWeight.w400,
                                    height: 1.42,
                                    spacing: -0.3,
                                    color: p.ink,
                                  )
                                : prose,
                          ),
                          const SizedBox(height: 18),
                          if (ask != null && ask.after == i + 1) ...[
                            const SizedBox(height: 14),
                            _Ask(course: course, ask: ask),
                            const SizedBox(height: 14),
                          ],
                        ],
                      ],
                    ),
                  ),
                  if (lesson.rule case final String rule) ...[
                    const SizedBox(height: 26),
                    _Rule(course: course, rule: rule),
                  ],
                  const SizedBox(height: 30),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _next(context),
                  ),
                  if (lesson.sources.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 30, 24, 0),
                      child: Column(
                        key: const ValueKey('lesson-sources'),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.lessonSources,
                            style: AppText.body(
                              size: 13.5,
                              weight: FontWeight.w700,
                              color: p.inkMuted,
                            ),
                          ),
                          for (final LessonSource s in lesson.sources) ...[
                            const SizedBox(height: 6),
                            Text(
                              s.url == null
                                  ? s.title
                                  : '${s.title} · ${Uri.tryParse(s.url!)?.host ?? s.url}',
                              style: AppText.body(
                                size: 13.5,
                                height: 1.4,
                                color: p.inkMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  SizedBox(height: media.padding.bottom + 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The way on: the next lesson's scene with its name, or the course's end.
  Widget _next(BuildContext context) {
    final l = context.l10n;
    final int at = widget.at + 1;
    if (at >= course.lessons.length) {
      return ChunkyButton(
        key: const ValueKey('lesson-done'),
        label: l.lessonFinishCourse,
        fill: context.p.inverse,
        ink: context.p.onInverse,
        height: 56,
        onPressed: _on,
      );
    }
    final Lesson next = course.lessons[at];
    return Semantics(
      button: true,
      child: GestureDetector(
        key: const ValueKey('lesson-done'),
        onTap: _on,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: SizedBox(
            height: 270,
            child: Stack(
              fit: StackFit.expand,
              children: [
                LessonArt(
                  course: course,
                  lesson: next,
                  alignment: const Alignment(0, -0.7),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(0, -0.5),
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00000000), Color(0xE6000000)],
                    ),
                  ),
                ),
                Positioned(
                  left: 22,
                  right: 18,
                  bottom: 18,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l.lessonOfTotal(at + 1, course.lessons.length),
                              style: AppText.body(
                                size: 14,
                                weight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              next.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.display(
                                size: 27,
                                weight: FontWeight.w600,
                                height: 1.08,
                                spacing: -0.7,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          lessonOpen(course, at)
                              ? Icons.arrow_forward_rounded
                              : Icons.lock_rounded,
                          size: 23,
                          color: Colors.black,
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
  }
}

/// The scene at a lesson's top: it settles as the page opens, moves slower
/// than the words, and goes into the page at its foot.
class _Scene extends StatelessWidget {
  const _Scene({
    required this.height,
    required this.scroll,
    required this.course,
    required this.lesson,
  });

  final double height;
  final ScrollController scroll;
  final Course course;
  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final Color ground = context.p.surface;
    final bool still = MediaQuery.disableAnimationsOf(context);
    final Widget art = RepaintBoundary(
      child: LessonArt(course: course, lesson: lesson),
    );
    return SizedBox(
      height: height,
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: still ? 1 : 1.12, end: 1),
              duration: const Duration(milliseconds: 1100),
              curve: Curves.easeOutCubic,
              builder: (context, open, child) => AnimatedBuilder(
                animation: scroll,
                builder: (context, child) {
                  final double by = scroll.hasClients ? scroll.offset : 0;
                  return Transform.translate(
                    offset: Offset(0, still ? 0 : by * 0.35),
                    child: Transform.scale(
                      scale: open + (by < 0 ? -by / height : 0),
                      child: child,
                    ),
                  );
                },
                child: child,
              ),
              child: art,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: const Alignment(0, 0.45),
                  end: Alignment.bottomCenter,
                  colors: [ground.withValues(alpha: 0), ground],
                  stops: const [0, 0.92],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Hears the lesson read, and goes on to the next.
class _Listen extends StatelessWidget {
  const _Listen({required this.course, required this.lesson});

  final Course course;
  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final VoicePlayer v = VoicePlayer.instance;
    final Color ink = context.p.ink;
    return ListenableBuilder(
      listenable: v,
      builder: (context, _) {
        final bool mine = v.isOn(lesson.id);
        return Semantics(
          button: true,
          label: context.l10n.lessonListen,
          child: GestureDetector(
            key: ValueKey('listen-${lesson.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => v.toggleLesson(course, lesson),
            child: SizedBox.square(
              dimension: 44,
              child: Center(
                child: SizedBox.square(
                  dimension: 40,
                  child: LiquidGlass(
                    circle: true,
                    child: Center(
                      child: mine && v.loading
                          ? SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: ink,
                              ),
                            )
                          : Icon(
                              mine && v.playing
                                  ? Icons.pause_rounded
                                  : Icons.headphones_rounded,
                              size: 19,
                              color: ink,
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The question half way, on the course's colour: judged at once, and
/// explained.
class _Ask extends StatefulWidget {
  const _Ask({required this.course, required this.ask});

  final Course course;
  final LessonAsk ask;

  @override
  State<_Ask> createState() => _AskState();
}

class _AskState extends State<_Ask> {
  int? _said;

  void _say(int i) {
    i == widget.ask.answer
        ? HapticFeedback.mediumImpact()
        : HapticFeedback.lightImpact();
    setState(() => _said = i);
  }

  @override
  Widget build(BuildContext context) {
    final Color color = widget.course.color;
    final Color ink = courseInk(widget.course);
    final Color ground = ink.computeLuminance() > 0.5
        ? Colors.white
        : const Color(0xFF10100C);
    final Color on = ink.computeLuminance() > 0.5
        ? const Color(0xFF10100C)
        : Colors.white;
    final int? said = _said;
    final Duration time = MediaQuery.disableAnimationsOf(context)
        ? const Duration(milliseconds: 1)
        : const Duration(milliseconds: 280);
    Widget option(int i) {
      final bool right = said != null && i == widget.ask.answer;
      final bool wrong = said == i && !right;
      final bool rest = said != null && !right && !wrong;
      return Semantics(
        button: said == null,
        selected: said == i,
        child: GestureDetector(
          key: ValueKey('lesson-ask-$i'),
          onTap: said == null ? () => _say(i) : null,
          child: AnimatedContainer(
            duration: time,
            constraints: const BoxConstraints(minHeight: 58),
            padding: const EdgeInsets.fromLTRB(18, 13, 14, 13),
            decoration: BoxDecoration(
              color: rest || wrong ? ink.withValues(alpha: 0.12) : ground,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.ask.options[i],
                    style: AppText.body(
                      size: 17,
                      weight: FontWeight.w600,
                      height: 1.25,
                      color: rest
                          ? ink.withValues(alpha: 0.6)
                          : wrong
                          ? ink
                          : on,
                    ),
                  ),
                ),
                if (right || wrong) ...[
                  const SizedBox(width: 10),
                  Icon(
                    right ? Icons.check_rounded : Icons.close_rounded,
                    size: 22,
                    color: wrong ? ink : on,
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      key: const ValueKey('lesson-ask'),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.ask.question,
            style: AppText.display(
              size: 24,
              weight: FontWeight.w600,
              height: 1.18,
              spacing: -0.5,
              color: ink,
            ),
          ),
          const SizedBox(height: 20),
          for (int i = 0; i < widget.ask.options.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            option(i),
          ],
          AnimatedSize(
            duration: time,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: said == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 18),
                    child: Text(
                      widget.ask.why,
                      key: const ValueKey('lesson-why'),
                      style: AppText.body(
                        size: 17,
                        weight: FontWeight.w500,
                        height: 1.45,
                        color: ink,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// What the lesson leaves, as large as it goes.
class _Rule extends StatelessWidget {
  const _Rule({required this.course, required this.rule});

  final Course course;
  final String rule;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 5,
          decoration: BoxDecoration(
            color: course.color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          rule,
          key: const ValueKey('lesson-rule'),
          style: AppText.display(
            size: 35,
            weight: FontWeight.w600,
            height: 1.08,
            spacing: -1.1,
            color: context.p.ink,
          ),
        ),
      ],
    ),
  );
}

/// The end of a course: what the reader can do now, and the rules it left.
class CourseEndPage extends StatelessWidget {
  const CourseEndPage({super.key, required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    final MediaQueryData media = MediaQuery.of(context);
    return ScreenView(
      name: 'course end',
      child: Scaffold(
        backgroundColor: p.surface,
        body: Column(
          children: [
            Expanded(
              child: ListView(
                key: const ValueKey('course-end'),
                padding: EdgeInsets.fromLTRB(
                  20,
                  media.padding.top + 40,
                  20,
                  12,
                ),
                children: [
                  Text(
                    course.end ?? course.title,
                    style: AppText.display(
                      size: 46,
                      weight: FontWeight.w600,
                      height: 1.02,
                      spacing: -1.6,
                      color: p.ink,
                    ),
                  ),
                  const SizedBox(height: 34),
                  for (int i = 0; i < course.lessons.length; i++)
                    if (course.lessons[i].rule case final String rule)
                      _EndRow(
                        course: course,
                        lesson: course.lessons[i],
                        rule: rule,
                      ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                8,
                20,
                media.padding.bottom + 12,
              ),
              child: SizedBox(
                width: double.infinity,
                child: ChunkyButton(
                  key: const ValueKey('course-end-go'),
                  label: l.goalNext,
                  fill: p.inverse,
                  ink: p.onInverse,
                  height: 56,
                  // Back past the course's own page, to where the others are.
                  onPressed: () {
                    int left = 2;
                    Navigator.of(context)
                        .popUntil((r) => r.isFirst || left-- == 0);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EndRow extends StatelessWidget {
  const _EndRow({
    required this.course,
    required this.lesson,
    required this.rule,
  });

  final Course course;
  final Lesson lesson;
  final String rule;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: SizedBox.square(
            dimension: 92,
            child: LessonArt(course: course, lesson: lesson),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            rule,
            style: AppText.display(
              size: 20,
              weight: FontWeight.w600,
              height: 1.18,
              spacing: -0.4,
              color: context.p.ink,
            ),
          ),
        ),
      ],
    ),
  );
}
