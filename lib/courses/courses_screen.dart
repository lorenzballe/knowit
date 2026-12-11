/// The courses as the reader meets them: every subject's long paths, a
/// course with its parts and lessons, and a lesson read, heard or watched.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../screens/mix_screen.dart' show MixSubject, kMixSubjects;
import '../theme.dart';
import '../widgets/subject_icon.dart';
import '../widgets/top_edge.dart' show SoftTop;
import 'course_progress.dart';
import 'courses.dart';
import 'voice.dart';

void openCourses(BuildContext context, {String? subject}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => CoursesScreen(subject: subject)),
  );
}

void openCourse(BuildContext context, Course course) {
  Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => CourseScreen(course: course)));
}

IconData kindIcon(LessonKind k) => switch (k) {
  LessonKind.read => Icons.menu_book_rounded,
  LessonKind.listen => Icons.headphones_rounded,
  LessonKind.watch => Icons.play_circle_fill_rounded,
};

String kindName(LessonKind k) => switch (k) {
  LessonKind.read => 'Read',
  LessonKind.listen => 'Listen',
  LessonKind.watch => 'Watch',
};

/// A plain page frame: a back arrow and a title over [child].
class _Page extends StatelessWidget {
  const _Page({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Scaffold(
      backgroundColor: p.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: Row(
                children: [
                  IconButton(
                    key: const ValueKey('courses-back'),
                    icon: Icon(Icons.arrow_back_ios_new_rounded, color: p.ink),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(
                        size: 16,
                        weight: FontWeight.w600,
                        color: p.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(child: child),
            const MiniVoicePlayer(),
          ],
        ),
      ),
    );
  }
}

// ── All subjects ────────────────────────────────────────────────────────

/// Every subject as a big coloured tile, how far the reader is in its
/// courses under its name; on a subject's page, its courses straight away.
class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key, this.subject});
  final String? subject;

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  @override
  void initState() {
    super.initState();
    CourseProgress.instance.load();
  }

  @override
  Widget build(BuildContext context) {
    final String? only = widget.subject;
    if (only != null) {
      final MixSubject s = kMixSubjects.firstWhere(
        (m) => m.key == only,
        orElse: () => kMixSubjects.first,
      );
      return SubjectCoursesScreen(subject: s);
    }
    return _Page(
      title: 'Courses',
      child: SoftTop(
        child: ListenableBuilder(
          listenable: CourseProgress.instance,
          builder: (context, _) => GridView.builder(
            key: const ValueKey('courses-list'),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 1.45,
            ),
            itemCount: kMixSubjects.length,
            itemBuilder: (context, i) => _SubjectTile(subject: kMixSubjects[i]),
          ),
        ),
      ),
    );
  }
}

class _SubjectTile extends StatelessWidget {
  const _SubjectTile({required this.subject});
  final MixSubject subject;

  @override
  Widget build(BuildContext context) {
    final List<Lesson> all = [
      for (final c in coursesOf(subject.key)) ...c.lessons,
    ];
    final int done = CourseProgress.instance.doneIn(all.map((l) => l.id));
    return GestureDetector(
      key: ValueKey('paths-${subject.key}'),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => SubjectCoursesScreen(subject: subject),
        ),
      ),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: subject.color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(color: Colors.black, offset: Offset(0, 4)),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -14,
              top: -6,
              child: Opacity(
                opacity: 0.32,
                child: SubjectIcon(
                  subject: subject.key,
                  size: 92,
                  ink: Colors.black,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.subjectName(subject.key),
                    maxLines: 2,
                    style: AppText.display(
                      size: 19,
                      height: 1.05,
                      color: Colors.black,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Text(
                        '$done/${all.length}',
                        style: AppText.body(
                          size: 14,
                          weight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _Bar(
                          share: all.isEmpty ? 0 : done / all.length,
                          color: Colors.black,
                          track: Colors.black.withValues(alpha: 0.18),
                          height: 6,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One subject's courses, one under the other.
class SubjectCoursesScreen extends StatelessWidget {
  const SubjectCoursesScreen({super.key, required this.subject});
  final MixSubject subject;

  @override
  Widget build(BuildContext context) {
    final List<Course> shown = coursesOf(subject.key);
    return _Page(
      title: context.l10n.subjectName(subject.key),
      child: SoftTop(
        child: ListenableBuilder(
          listenable: CourseProgress.instance,
          builder: (context, _) => ListView.separated(
            key: const ValueKey('subject-courses'),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            itemCount: shown.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) => CourseTile(
              course: shown[i],
              onTap: () => openCourse(context, shown[i]),
            ),
          ),
        ),
      ),
    );
  }
}

/// A course as a tile: its colour, its name, how long, how far.
class CourseTile extends StatelessWidget {
  const CourseTile({super.key, required this.course, required this.onTap});
  final Course course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final List<Lesson> all = course.lessons;
    final int done = CourseProgress.instance.doneIn(all.map((l) => l.id));
    return GestureDetector(
      key: ValueKey('course-${course.id}'),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.surfaceRaised,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: course.color.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 72,
              decoration: BoxDecoration(
                color: course.color,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: SubjectIcon(
                subject: course.subject.key,
                size: 28,
                ink: Colors.black,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.subjectName(course.subject.key).toUpperCase(),
                    style: AppText.label(size: 10.5, color: course.color),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    course.title,
                    style: AppText.display(size: 18, color: p.ink),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    course.line,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(size: 13, color: p.inkMuted),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${all.length} lessons · ${course.minutes} min',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(size: 12, color: p.inkFaint),
                        ),
                      ),
                      if (done > 0)
                        Text(
                          '$done/${all.length}',
                          style: AppText.body(
                            size: 12,
                            weight: FontWeight.w600,
                            color: course.color,
                          ),
                        ),
                    ],
                  ),
                  if (done > 0) ...[
                    const SizedBox(height: 6),
                    _Bar(share: done / all.length, color: course.color),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.share,
    required this.color,
    this.height = 4,
    this.track,
  });
  final double share;
  final Color color;
  final Color? track;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(height),
    child: SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: track ?? context.p.line),
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: share.clamp(0.0, 1.0),
            child: ColoredBox(color: color),
          ),
        ],
      ),
    ),
  );
}

// ── One course: the map ─────────────────────────────────────────────────

/// A course as a trail: its lessons as stops that wind down the page, done
/// ones filled, the next one ringed with "Start here", the rest locked
/// until the one before is done; each part a banner on the way.
class CourseScreen extends StatelessWidget {
  const CourseScreen({super.key, required this.course});
  final Course course;

  @override
  Widget build(BuildContext context) {
    return _Page(
      title: course.title,
      child: SoftTop(
        child: ListenableBuilder(
          listenable: CourseProgress.instance,
          builder: (context, _) {
            final List<Lesson> all = course.lessons;
            final int done = CourseProgress.instance.doneIn(
              all.map((l) => l.id),
            );
            final int nextAt = all.indexWhere(
              (l) => !CourseProgress.instance.isDone(l.id),
            );
            return ListView(
              key: const ValueKey('course-lessons'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
              children: [
                _CourseHead(course: course, done: done, total: all.length),
                for (final (int pi, CoursePart part)
                    in course.parts.indexed) ...[
                  const SizedBox(height: 22),
                  _PartBanner(course: course, number: pi + 1, part: part),
                  _Trail(
                    course: course,
                    lessons: part.lessons,
                    first: all.indexOf(part.lessons.first),
                    nextAt: nextAt,
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CourseHead extends StatelessWidget {
  const _CourseHead({
    required this.course,
    required this.done,
    required this.total,
  });
  final Course course;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
    decoration: BoxDecoration(
      color: course.color,
      borderRadius: BorderRadius.circular(22),
      boxShadow: const [BoxShadow(color: Colors.black, offset: Offset(0, 4))],
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                course.title,
                style: AppText.display(
                  size: 24,
                  height: 1.05,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                course.line,
                style: AppText.body(
                  size: 14,
                  color: Colors.black.withValues(alpha: 0.72),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    '$done/$total',
                    style: AppText.body(
                      size: 14,
                      weight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Bar(
                      share: done / total,
                      color: Colors.black,
                      track: Colors.black.withValues(alpha: 0.18),
                      height: 6,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${course.minutes} min',
                    style: AppText.body(
                      size: 13,
                      color: Colors.black.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        SubjectIcon(subject: course.subject.key, size: 54, ink: Colors.black),
      ],
    ),
  );
}

class _PartBanner extends StatelessWidget {
  const _PartBanner({
    required this.course,
    required this.number,
    required this.part,
  });
  final Course course;
  final int number;
  final CoursePart part;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Row(
      children: [
        Expanded(child: Divider(color: p.line)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            children: [
              Text(
                'PART $number',
                style: AppText.label(size: 10.5, color: course.color),
              ),
              Text(part.title, style: AppText.display(size: 18, color: p.ink)),
            ],
          ),
        ),
        Expanded(child: Divider(color: p.line)),
      ],
    );
  }
}

/// The stops of one part, winding left and right, joined by a dashed line
/// that is the course's colour as far as the reader has come.
class _Trail extends StatelessWidget {
  const _Trail({
    required this.course,
    required this.lessons,
    required this.first,
    required this.nextAt,
  });
  final Course course;
  final List<Lesson> lessons;
  final int first;
  final int nextAt;

  static const double _step = 118;
  static const List<double> _xs = [0.5, 0.78, 0.62, 0.3, 0.2, 0.42];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final double w = box.maxWidth;
        final List<Offset> at = [
          for (int i = 0; i < lessons.length; i++)
            Offset(w * _xs[(first + i) % _xs.length], 104 + i * _step),
        ];
        final int reached = nextAt < 0 ? lessons.length : nextAt - first;
        return SizedBox(
          height: 104 + lessons.length * _step,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Big faint drawings of the subject on the empty side of the
              // trail, as a map has its landmarks.
              for (int k = 0; k < lessons.length; k += 3)
                Positioned(
                  left: _xs[(first + k + 1) % _xs.length] > 0.5 ? 6 : null,
                  right: _xs[(first + k + 1) % _xs.length] > 0.5 ? null : 6,
                  top: 104 + (k + 0.6) * _step - 70,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: 0.09,
                      child: Transform.rotate(
                        angle: (k.isEven ? -1 : 1) * 0.18,
                        child: SubjectIcon(
                          subject: course.subject.key,
                          size: 120,
                          ink: course.color,
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned.fill(
                child: CustomPaint(
                  painter: _Dashes(
                    points: at,
                    reached: reached,
                    on: course.color,
                    off: context.p.lineStrong,
                  ),
                ),
              ),
              for (int i = 0; i < lessons.length; i++)
                _Stop(
                  course: course,
                  lesson: lessons[i],
                  number: first + i + 1,
                  center: at[i],
                  state: first + i == nextAt
                      ? _StopState.next
                      : CourseProgress.instance.isDone(lessons[i].id)
                      ? _StopState.done
                      : (nextAt >= 0 && first + i > nextAt)
                      ? _StopState.locked
                      : _StopState.open,
                ),
            ],
          ),
        );
      },
    );
  }
}

enum _StopState { done, next, open, locked }

class _Stop extends StatelessWidget {
  const _Stop({
    required this.course,
    required this.lesson,
    required this.number,
    required this.center,
    required this.state,
  });
  final Course course;
  final Lesson lesson;
  final int number;
  final Offset center;
  final _StopState state;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final bool next = state == _StopState.next;
    final double size = next ? 84 : 66;
    final Color c = course.color;
    final Widget face = switch (state) {
      _StopState.done => const Icon(
        Icons.check_rounded,
        size: 34,
        color: Colors.black,
      ),
      _StopState.locked => Icon(Icons.lock_rounded, size: 26, color: c),
      _ => Icon(kindIcon(lesson.kind), size: next ? 36 : 28, color: c),
    };
    return Positioned(
      left: center.dx - 80,
      top: center.dy - size / 2 - (next ? 40 : 0),
      width: 160,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (next)
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: p.surfaceRaised,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.lineStrong),
              ),
              child: Text(
                number == 1 ? 'Start here' : 'Continue',
                style: AppText.body(
                  size: 15,
                  weight: FontWeight.w700,
                  color: p.ink,
                ),
              ),
            ),
          _Pulse(
            on: next,
            child: GestureDetector(
              key: ValueKey('lesson-${lesson.id}'),
              onTap: state == _StopState.locked
                  ? () => ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Finish the lesson before this one first.',
                        ),
                      ),
                    )
                  : () => openLesson(context, course, lesson),
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: state == _StopState.done ? c : const Color(0xFF1E1E1E),
                  border: Border.all(
                    color: state == _StopState.locked
                        ? c.withValues(alpha: 0.45)
                        : c,
                    width: next ? 5 : 3.5,
                  ),
                  boxShadow: [
                    if (next)
                      BoxShadow(
                        color: c.withValues(alpha: 0.45),
                        blurRadius: 22,
                        spreadRadius: 4,
                      ),
                    const BoxShadow(color: Colors.black, offset: Offset(0, 4)),
                  ],
                ),
                alignment: Alignment.center,
                child: face,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            lesson.title,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: AppText.body(
              size: 12.5,
              weight: FontWeight.w600,
              color: state == _StopState.locked ? p.inkFaint : p.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _Dashes extends CustomPainter {
  _Dashes({
    required this.points,
    required this.reached,
    required this.on,
    required this.off,
  });
  final List<Offset> points;
  final int reached;
  final Color on;
  final Color off;

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i + 1 < points.length; i++) {
      final Offset a = points[i];
      final Offset b = points[i + 1];
      final Path path = Path()
        ..moveTo(a.dx, a.dy)
        ..cubicTo(a.dx, a.dy + 60, b.dx, b.dy - 60, b.dx, b.dy);
      final Paint paint = Paint()
        ..color = i < reached ? on : off
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      for (final m in path.computeMetrics()) {
        for (double d = 0; d < m.length; d += 26) {
          canvas.drawPath(m.extractPath(d, math.min(d + 13, m.length)), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_Dashes old) =>
      old.reached != reached || old.on != on || old.points != points;
}

// ── One lesson ──────────────────────────────────────────────────────────

void openLesson(BuildContext context, Course course, Lesson lesson) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => LessonScreen(course: course, lesson: lesson),
    ),
  );
}

class LessonScreen extends StatelessWidget {
  const LessonScreen({super.key, required this.course, required this.lesson});
  final Course course;
  final Lesson lesson;

  Lesson? get _next {
    final List<Lesson> all = course.lessons;
    final int i = all.indexOf(lesson);
    return i + 1 < all.length ? all[i + 1] : null;
  }

  void _finish(BuildContext context) {
    HapticFeedback.mediumImpact();
    CourseProgress.instance.finish(lesson.id);
    final Lesson? next = _next;
    final NavigatorState nav = Navigator.of(context);
    if (next == null) {
      nav.pop();
    } else {
      nav.pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => LessonScreen(course: course, lesson: next),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final List<Lesson> all = course.lessons;
    final int n = all.indexOf(lesson) + 1;
    return _Page(
      title: course.title,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _Bar(share: n / all.length, color: course.color),
          ),
          Expanded(
            child: SoftTop(
              child: ListView(
                key: const ValueKey('lesson-body'),
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                children: [
                  Text(
                    'LESSON $n OF ${all.length} · '
                    '${kindName(lesson.kind).toUpperCase()}',
                    style: AppText.label(size: 11, color: course.color),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    lesson.title,
                    style: AppText.display(size: 28, height: 1.1, color: p.ink),
                  ),
                  const SizedBox(height: 18),
                  switch (lesson.kind) {
                    LessonKind.watch => LessonFilm(
                      course: course,
                      lesson: lesson,
                    ),
                    LessonKind.listen => LessonAudio(
                      course: course,
                      lesson: lesson,
                    ),
                    LessonKind.read => ListenButton(
                      id: lesson.id,
                      text: lesson.script,
                      title: lesson.title,
                      color: course.color,
                    ),
                  },
                  const SizedBox(height: 22),
                  for (final String para in lesson.paragraphs) ...[
                    Text(
                      para,
                      style: AppText.body(
                        size: 17,
                        height: 1.5,
                        color: lesson.kind == LessonKind.read
                            ? p.ink
                            : p.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const ValueKey('lesson-done'),
                style: FilledButton.styleFrom(
                  backgroundColor: course.color,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: AppText.body(size: 16, weight: FontWeight.w700),
                ),
                onPressed: () => _finish(context),
                child: Text(_next == null ? 'Finish the course' : 'Done, next'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Listen to this": a small pill that reads the page aloud.
class ListenButton extends StatelessWidget {
  const ListenButton({
    super.key,
    required this.id,
    required this.text,
    required this.color,
    this.title,
  });
  final String id;
  final String text;
  final String? title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final VoicePlayer v = VoicePlayer.instance;
    return ListenableBuilder(
      listenable: v,
      builder: (context, _) {
        final bool on = v.isOn(id) && v.playing;
        return Align(
          alignment: Alignment.centerLeft,
          child: GestureDetector(
            key: ValueKey('listen-$id'),
            onTap: () => v.toggle(id, text, title: title),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    on ? Icons.pause_rounded : Icons.volume_up_rounded,
                    size: 18,
                    color: color,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    on ? 'Pause' : 'Listen to this lesson',
                    style: AppText.body(
                      size: 14,
                      weight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A lesson to hear: a big player, a waveform that fills as it plays.
class LessonAudio extends StatelessWidget {
  const LessonAudio({super.key, required this.course, required this.lesson});
  final Course course;
  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final VoicePlayer v = VoicePlayer.instance;
    return ListenableBuilder(
      listenable: v,
      builder: (context, _) {
        final bool mine = v.isOn(lesson.id);
        final bool on = mine && v.playing;
        final double share = mine ? v.progress : 0;
        return Container(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 14),
          decoration: BoxDecoration(
            color: p.surfaceRaised,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              GestureDetector(
                onTapDown: (d) {
                  final box = context.findRenderObject() as RenderBox?;
                  if (box == null || !mine) return;
                  v.seekTo(d.localPosition.dx / (box.size.width - 36));
                },
                child: SizedBox(
                  height: 56,
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _Wave(
                      seed: lesson.id.hashCode,
                      share: share,
                      on: course.color,
                      off: p.line,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    _time(mine ? v.position : Duration.zero),
                    style: AppText.body(size: 12, color: p.inkFaint),
                  ),
                  const Spacer(),
                  Text(
                    mine && v.duration > Duration.zero
                        ? _time(v.duration)
                        : '${lesson.minutes}:00',
                    style: AppText.body(size: 12, color: p.inkFaint),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () => v.setSpeed(switch (v.speed) {
                      1 => 1.25,
                      1.25 => 1.5,
                      1.5 => 2,
                      _ => 1,
                    }),
                    child: SizedBox(
                      width: 52,
                      child: Text(
                        '${v.speed}x',
                        textAlign: TextAlign.center,
                        style: AppText.body(
                          size: 14,
                          weight: FontWeight.w700,
                          color: p.inkMuted,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    iconSize: 30,
                    color: p.ink,
                    icon: const Icon(Icons.replay_10_rounded),
                    onPressed: mine
                        ? () => v.skip(const Duration(seconds: -10))
                        : null,
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    key: const ValueKey('lesson-audio-play'),
                    onTap: () =>
                        v.toggle(lesson.id, lesson.script, title: lesson.title),
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: course.color,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        on ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        size: 38,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    iconSize: 30,
                    color: p.ink,
                    icon: const Icon(Icons.forward_10_rounded),
                    onPressed: mine
                        ? () => v.skip(const Duration(seconds: 10))
                        : null,
                  ),
                  const SizedBox(width: 52),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

String _time(Duration d) =>
    '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

class _Wave extends CustomPainter {
  _Wave({
    required this.seed,
    required this.share,
    required this.on,
    required this.off,
  });
  final int seed;
  final double share;
  final Color on;
  final Color off;

  @override
  void paint(Canvas canvas, Size size) {
    const int bars = 48;
    final double step = size.width / bars;
    final math.Random r = math.Random(seed);
    for (int i = 0; i < bars; i++) {
      final double h =
          size.height *
          (0.18 +
              0.82 *
                  (0.5 + 0.5 * math.sin(i * 0.5)) *
                  (0.4 + 0.6 * r.nextDouble()));
      final Paint paint = Paint()
        ..color = (i + 0.5) / bars <= share ? on : off
        ..strokeCap = StrokeCap.round
        ..strokeWidth = step * 0.55;
      final double x = step * (i + 0.5);
      canvas.drawLine(
        Offset(x, size.height / 2 - h / 2),
        Offset(x, size.height / 2 + h / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Wave old) => old.share != share || old.on != on;
}

/// A lesson to watch. The film itself comes with the voice service; until
/// then a moving picture in the course's colour stands in, its captions the
/// lesson's lines, read by the same voice.
class LessonFilm extends StatefulWidget {
  const LessonFilm({super.key, required this.course, required this.lesson});
  final Course course;
  final Lesson lesson;

  @override
  State<LessonFilm> createState() => _LessonFilmState();
}

class _LessonFilmState extends State<LessonFilm>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final VoicePlayer v = VoicePlayer.instance;
    final Lesson l = widget.lesson;
    final Color c = widget.course.color;
    return ListenableBuilder(
      listenable: v,
      builder: (context, _) {
        final bool mine = v.isOn(l.id);
        final bool on = mine && v.playing;
        if (on && !_c.isAnimating) _c.repeat();
        if (!on && _c.isAnimating) _c.stop();
        final double share = mine ? v.progress : 0;
        final int line = (share * l.paragraphs.length).floor().clamp(
          0,
          l.paragraphs.length - 1,
        );
        return GestureDetector(
          key: const ValueKey('lesson-film'),
          onTap: () => v.toggle(l.id, l.script, title: l.title),
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) {
                  final double t = _c.value * 2 * math.pi;
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: Alignment(
                              0.6 * math.cos(t),
                              0.5 * math.sin(t),
                            ),
                            radius: 1.3,
                            colors: [c, Color.lerp(c, Colors.black, 0.75)!],
                          ),
                        ),
                      ),
                      Center(
                        child: Transform.rotate(
                          angle: math.sin(t) * 0.12,
                          child: Transform.scale(
                            scale: 1 + 0.06 * math.sin(t * 2),
                            child: SubjectIcon(
                              subject: widget.course.subject.key,
                              size: 72,
                              ink: Colors.black.withValues(alpha: 0.55),
                            ),
                          ),
                        ),
                      ),
                      if (!on)
                        Center(
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.55),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      if (mine)
                        Positioned(
                          left: 14,
                          right: 14,
                          bottom: 18,
                          child: Text(
                            l.paragraphs[line],
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style:
                                AppText.body(
                                  size: 13.5,
                                  weight: FontWeight.w600,
                                  height: 1.3,
                                  color: Colors.white,
                                ).copyWith(
                                  shadows: const [
                                    Shadow(blurRadius: 6, color: Colors.black),
                                  ],
                                ),
                          ),
                        ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: _Bar(
                          share: share,
                          color: Colors.white,
                          height: 3,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The bar at the foot of the courses' pages while something plays.
class MiniVoicePlayer extends StatelessWidget {
  const MiniVoicePlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final VoicePlayer v = VoicePlayer.instance;
    return ListenableBuilder(
      listenable: v,
      builder: (context, _) {
        if (v.current == null) return const SizedBox.shrink();
        return Container(
          key: const ValueKey('mini-voice-player'),
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
          decoration: BoxDecoration(
            color: p.surfaceRaised,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.line),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                Icon(Icons.graphic_eq_rounded, color: p.ink, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    v.title ?? 'Playing',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(
                      size: 14,
                      weight: FontWeight.w600,
                      color: p.ink,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    v.playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: p.ink,
                  ),
                  onPressed: v.playing ? v.pause : v.resume,
                ),
                IconButton(
                  icon: Icon(Icons.close_rounded, color: p.inkMuted),
                  onPressed: v.stop,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A slow breath on the stop to take next: it grows a little and back.
class _Pulse extends StatefulWidget {
  const _Pulse({required this.on, required this.child});
  final bool on;
  final Widget child;

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    final bool still = WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations;
    if (widget.on && !still) _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => !widget.on
      ? widget.child
      : ScaleTransition(
          scale: Tween<double>(
            begin: 1,
            end: 1.07,
          ).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOutSine)),
          child: widget.child,
        );
}
