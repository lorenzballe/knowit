/// A course to read (docs/COURSES.md): what the reader may open, a lesson's
/// scene and its row on the course's page, the lesson itself (one long page,
/// its scene at the top, a question half way and the rule it leaves), and
/// the page the course ends on.
library;

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../analytics.dart';
import '../data/topics.dart';
import '../l10n/l10n.dart';
import '../legal.dart' show openLink;
import '../remote/knobs.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/balanced_text.dart';
import '../widgets/chunky.dart';
import '../widgets/hand_glass.dart' show LiquidGlass;
import '../widgets/premium.dart' show requirePlus;
import '../widgets/press_scale.dart';
import '../widgets/quick_return.dart' show BackHeaderPage;
import '../widgets/ui.dart' show BackCircle, QuietButton, ScreenView;
import 'course_progress.dart';
import 'courses.dart';
import 'courses_screen.dart' show openCourse;
import 'cover_print.dart' show CoverPrint, kFrontShape, kHeadShape, kSceneShape;
import 'lesson_stops.dart';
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

/// Whether a lesson can be heard: the headphones at the head of its page
/// (`lessonAudio`).
const RemoteFlag kLessonAudio = RemoteFlag('lessonAudio', fallback: true);

/// How tall a lesson's scene stands at the top of its page
/// (`courses.scene`), the status bar's room included.
const RemoteNumber kLessonScene = RemoteNumber(
  'courses.scene',
  fallback: 430,
  min: 240,
  max: 560,
);

/// How round the scene's lower corners are (`courses.round`), and how much
/// of a fade into the page lies over its foot, in hundredths
/// (`courses.fog`): none, the drawing is seen whole.
const RemoteNumber kLessonRound = RemoteNumber(
  'courses.round',
  fallback: 26,
  min: 0,
  max: 60,
);
const RemoteNumber kLessonFog = RemoteNumber(
  'courses.fog',
  fallback: 0,
  min: 0,
  max: 100,
);

/// How tall the next lesson's scene stands at a lesson's foot
/// (`courses.next`).
const RemoteNumber kLessonNext = RemoteNumber(
  'courses.next',
  fallback: 340,
  min: 160,
  max: 440,
);

/// Whether a lesson is set in the serif, as a book is (`courses.serif`).
const RemoteFlag kLessonSerif = RemoteFlag('courses.serif', fallback: true);

/// The size a lesson is set in (`courses.text`).
const RemoteNumber kLessonText = RemoteNumber(
  'courses.text',
  fallback: 19,
  min: 16,
  max: 24,
);

/// The size of a lesson's name at its head (`courses.title`), of the names
/// of its parts (`courses.heading`), of the line it leaves (`courses.rule`),
/// and how wide its scene is in the course's contents (`courses.row`).
const RemoteNumber kLessonTitle = RemoteNumber(
  'courses.title',
  fallback: 40,
  min: 28,
  max: 52,
);
const RemoteNumber kLessonHeading = RemoteNumber(
  'courses.heading',
  fallback: 27,
  min: 20,
  max: 36,
);
const RemoteNumber kLessonRule = RemoteNumber(
  'courses.rule',
  fallback: 35,
  min: 24,
  max: 48,
);
const RemoteNumber kLessonRow = RemoteNumber(
  'courses.row',
  fallback: 104,
  min: 72,
  max: 140,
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
    final AstuteRoute<void> page = AstuteRoute<void>(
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
Color courseInk(Course course) => course.colour != null
    ? inkOn(course.color)
    : kTopics[course.subject.key]?.ink ?? Colors.black;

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
      child: CourseArt(
        art,
        plain: plain,
        alignment: alignment,
        shape: kSceneShape,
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
        child: Pad(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: rounded(20),
                child: SizedBox(
                  width: kLessonRow.value.toDouble(),
                  height: kLessonRow.value.toDouble(),
                  child: LessonArt(course: course, lesson: lesson),
                ),
              ),
              const Gap.across(16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BalancedText(
                      lesson.title,
                      style: AppText.display(
                        size: 21,
                        weight: FontWeight.w600,
                        height: 1.15,
                        spacing: -0.4,
                        color: p.ink,
                      ),
                    ),
                    const Gap(5),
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
              if (line == null) ...[
                const Gap.across(12),
                // Where its tick goes is there from the first day, empty.
                open && !done
                    ? Container(
                        key: ValueKey('lesson-to-do-${lesson.id}'),
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: p.inkMuted.withValues(alpha: 0.5),
                            width: 1.5,
                          ),
                        ),
                      )
                    : done
                    ? Container(
                        key: ValueKey('lesson-ticked-${lesson.id}'),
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
class ReadingPage extends StatefulWidget implements NamedScreen {
  const ReadingPage({super.key, required this.course, required this.at});

  final Course course;
  final int at;

  @override
  String get screenName => 'lesson';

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
        AstuteRoute<void>(builder: (_) => CourseEndPage(course: course)),
      );
    }
  }

  /// What stands after [n] of its paragraphs; whatever is said to stand
  /// further on than there are, after the last.
  List<Widget> _stops(int n) => [
    for (final (int at, LessonStop s) in lesson.stops.indexed)
      if (s.after == n || (n == lesson.paragraphs.length && s.after > n)) ...[
        const Gap(14),
        StopView(
          key: ValueKey('${lesson.id}-stop-$at'),
          course: course,
          lesson: lesson,
          stop: s,
          at: at,
        ),
        const Gap(32),
      ],
  ];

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
    final AppState? reader = courseReader;
    final bool serif = reader == null
        ? kLessonSerif.fallback
        : kLessonSerif.on(reader.remoteHere);
    final TextStyle prose = serif
        ? AppText.reading(size: size, color: p.ink.withValues(alpha: 0.9))
        : AppText.body(
            size: size,
            height: 1.58,
            color: p.ink.withValues(alpha: 0.86),
          );
    // The clock and the battery read on whatever is under them.
    final Color under = _past
        ? p.surface
        : artGround(lesson.art) ?? course.color;
    final bool heard = reader == null
        ? kLessonAudio.fallback
        : kLessonAudio.on(reader.remoteHere);
    return ScreenView(
      name: 'lesson',
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: under.computeLuminance() > 0.4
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
                if (!lesson.check && heard)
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
                  Pad(
                    padding: const EdgeInsets.fromLTRB(24, 26, 24, 0),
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
                        const Gap(8),
                        Semantics(
                          header: true,
                          child: Text(
                            lesson.title,
                            style: AppText.display(
                              size: kLessonTitle.value.toDouble(),
                              weight: FontWeight.w600,
                              height: 1.04,
                              spacing: -1.3,
                              color: p.ink,
                            ),
                          ),
                        ),
                        const Gap(22),
                        ..._stops(0),
                        for (final (int i, String said)
                            in lesson.paragraphs.indexed) ...[
                          if (lesson.heads[i] case final String head) ...[
                            const Gap(22),
                            Semantics(
                              header: true,
                              child: Text(
                                head,
                                style: AppText.display(
                                  size: kLessonHeading.value.toDouble(),
                                  weight: FontWeight.w600,
                                  height: 1.12,
                                  spacing: -0.7,
                                  color: p.ink,
                                ),
                              ),
                            ),
                            const Gap(12),
                          ],
                          Text(
                            said,
                            // It opens in the voice of its title.
                            style: i == 0 && !serif
                                ? AppText.display(
                                    size: size + 3,
                                    weight: FontWeight.w400,
                                    height: 1.42,
                                    spacing: -0.3,
                                    color: p.ink,
                                  )
                                : prose,
                          ),
                          const Gap(18),
                          ..._stops(i + 1),
                        ],
                      ],
                    ),
                  ),
                  if (lesson.rule case final String rule) ...[
                    const Gap(26),
                    _Rule(course: course, rule: rule),
                  ],
                  const Gap(30),
                  Pad(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _next(context),
                  ),
                  if (lesson.sources.isNotEmpty)
                    Pad(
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
                          const Gap(2),
                          for (final LessonSource s in lesson.sources)
                            _SourceLine(source: s),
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
    final Palette p = context.p;
    final Lesson next = course.lessons[at];
    return Semantics(
      button: true,
      child: GestureDetector(
        key: const ValueKey('lesson-done'),
        behavior: HitTestBehavior.opaque,
        onTap: _on,
        child: PressScale(
          live: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: rounded(30),
                child: SizedBox(
                  height: kLessonNext.value.toDouble(),
                  child: LessonArt(course: course, lesson: next),
                ),
              ),
              const Gap(18),
              Pad(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.lessonUpNext(at + 1, course.lessons.length),
                            style: AppText.body(
                              size: 15,
                              weight: FontWeight.w600,
                              color: p.inkMuted,
                            ),
                          ),
                          const Gap(5),
                          Text(
                            next.title,
                            style: AppText.display(
                              size: 27,
                              weight: FontWeight.w600,
                              height: 1.08,
                              spacing: -0.7,
                              color: p.ink,
                            ),
                          ),
                          if (next.hook case final String hook) ...[
                            const Gap(8),
                            Text(
                              hook,
                              key: const ValueKey('lesson-hook'),
                              style: AppText.body(
                                size: 16.5,
                                height: 1.4,
                                color: p.ink.withValues(alpha: 0.86),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const Gap.across(16),
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: p.inverse,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        lessonOpen(course, at)
                            ? Icons.arrow_forward_rounded
                            : Icons.lock_rounded,
                        size: 24,
                        color: p.onInverse,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One of a lesson's sources: tapped, the page it names, where it has one.
class _SourceLine extends StatelessWidget {
  const _SourceLine({required this.source});

  final LessonSource source;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final String? url = source.url;
    final TextStyle style = AppText.body(
      size: 13.5,
      height: 1.4,
      color: p.inkMuted,
    );
    final Widget line = Pad(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: url == null
          ? Text(source.title, style: style)
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(source.title, style: style)),
                const Gap.across(12),
                Pad(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.north_east_rounded,
                    size: 16,
                    color: p.inkMuted,
                  ),
                ),
              ],
            ),
    );
    if (url == null) return line;
    return Semantics(
      link: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          Analytics.capture('lesson source opened', {
            'host': Uri.tryParse(url)?.host ?? '',
          });
          openLink(url);
        },
        child: line,
      ),
    );
  }
}

/// The scene at a lesson's top, whole: it settles as the page opens and
/// moves slower than the words.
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
    final double fog = kLessonFog.value / 100;
    final bool still = MediaQuery.disableAnimationsOf(context);
    final Widget art = RepaintBoundary(
      child: LessonArt(course: course, lesson: lesson),
    );
    return SizedBox(
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(kLessonRound.value.toDouble()),
        ),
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
            if (fog > 0)
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: const Alignment(0, 0.45),
                    end: Alignment.bottomCenter,
                    colors: [
                      ground.withValues(alpha: 0),
                      ground.withValues(alpha: fog),
                    ],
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

/// What the lesson leaves, as large as it goes.
class _Rule extends StatelessWidget {
  const _Rule({required this.course, required this.rule});

  final Course course;
  final String rule;

  @override
  Widget build(BuildContext context) => Pad(
    padding: const EdgeInsets.symmetric(horizontal: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 5,
          decoration: BoxDecoration(
            color: course.color,
            borderRadius: rounded(3),
          ),
        ),
        const Gap(18),
        Text(
          rule,
          key: const ValueKey('lesson-rule'),
          style: AppText.display(
            size: kLessonRule.value.toDouble(),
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
class CourseEndPage extends StatelessWidget implements NamedScreen {
  const CourseEndPage({super.key, required this.course});

  final Course course;

  @override
  String get screenName => 'course end';

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    final MediaQueryData media = MediaQuery.of(context);
    final Course? next = courseAfter(course);
    // Back past the course's own page, to where the others are.
    void others() {
      int left = 2;
      Navigator.of(context).popUntil((r) => r.isFirst || left-- == 0);
    }

    return ScreenView(
      name: 'course end',
      child: Scaffold(
        backgroundColor: p.surface,
        body: Column(
          children: [
            Expanded(
              child: ListView(
                key: const ValueKey('course-end'),
                padding: margins(
                  context,
                  EdgeInsets.fromLTRB(20, media.padding.top + 40, 20, 12),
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
                  const Gap(34),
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
            Pad(
              padding: EdgeInsets.fromLTRB(
                20,
                8,
                20,
                media.padding.bottom + 12,
              ),
              child: next != null
                  ? Column(
                      children: [
                        _NextCourse(course: next),
                        const Gap(2),
                        QuietButton(
                          key: const ValueKey('course-end-go'),
                          label: l.courseAnother,
                          onPressed: others,
                        ),
                      ],
                    )
                  : SizedBox(
                      width: double.infinity,
                      child: ChunkyButton(
                        key: const ValueKey('course-end-go'),
                        label: l.goalNext,
                        fill: p.inverse,
                        ink: p.onInverse,
                        height: 56,
                        onPressed: others,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The next course of the subject, where there is one: the end's own button,
/// with its cover, its name and whose it is. It opens in the place of the one
/// just finished.
class _NextCourse extends StatelessWidget {
  const _NextCourse({required this.course});

  final Course course;

  void _open(BuildContext context) {
    Analytics.capture('course opened', {
      'course': course.id,
      'from': 'course end',
    });
    final NavigatorState nav = Navigator.of(context);
    int left = 2;
    nav.popUntil((r) => r.isFirst || left-- == 0);
    openCourse(nav.context, course);
  }

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final String of = context.l10n.courseNextIn(
      context.l10n.subjectName(course.subject.key),
    );
    final String? front = course.front ?? course.head;
    return Semantics(
      button: true,
      label: '$of. ${course.title}',
      excludeSemantics: true,
      child: PressScale(
        live: true,
        child: GestureDetector(
          key: ValueKey('course-next-${course.id}'),
          behavior: HitTestBehavior.opaque,
          onTap: () => _open(context),
          child: Container(
            padding: margins(context, const EdgeInsets.fromLTRB(9, 9, 20, 9)),
            decoration: BoxDecoration(
              color: p.inverse,
              borderRadius: rounded(28),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: rounded(20),
                  child: SizedBox.square(
                    dimension: 64,
                    child: ColoredBox(
                      color: course.color,
                      child: front == null
                          ? Pad(
                              padding: const EdgeInsets.all(12),
                              child: CourseObject(course: course),
                            )
                          : CoverPrint(
                              front,
                              shape: course.front == null
                                  ? kHeadShape
                                  : kFrontShape,
                            ),
                    ),
                  ),
                ),
                const Gap.across(14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        of,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          size: 13,
                          weight: FontWeight.w600,
                          color: p.onInverse.withValues(alpha: 0.62),
                        ),
                      ),
                      const Gap(3),
                      Text(
                        course.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.display(
                          size: 20,
                          weight: FontWeight.w600,
                          height: 1.12,
                          spacing: -0.4,
                          color: p.onInverse,
                        ),
                      ),
                    ],
                  ),
                ),
                const Gap.across(12),
                Icon(Icons.arrow_forward_rounded, size: 22, color: p.onInverse),
              ],
            ),
          ),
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
  Widget build(BuildContext context) => Pad(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      children: [
        ClipRRect(
          borderRadius: rounded(20),
          child: SizedBox.square(
            dimension: 92,
            child: LessonArt(course: course, lesson: lesson),
          ),
        ),
        const Gap.across(16),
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
