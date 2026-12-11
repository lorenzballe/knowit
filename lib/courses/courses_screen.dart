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

// ── All courses ─────────────────────────────────────────────────────────

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key, this.subject});
  final String? subject;

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  late String? _subject = widget.subject;

  @override
  void initState() {
    super.initState();
    CourseProgress.instance.load();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final List<Course> shown = [
      for (final c in kCourses)
        if (_subject == null || c.subject.key == _subject) c,
    ];
    return _Page(
      title: 'Courses',
      child: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _Chip(
                  label: 'All',
                  color: p.ink,
                  on: _subject == null,
                  onTap: () => setState(() => _subject = null),
                ),
                for (final MixSubject s in kMixSubjects)
                  _Chip(
                    label: context.l10n.subjectName(s.key),
                    color: s.color,
                    icon: s.key,
                    on: _subject == s.key,
                    onTap: () => setState(() => _subject = s.key),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: SoftTop(
              child: ListenableBuilder(
                listenable: CourseProgress.instance,
                builder: (context, _) => ListView.separated(
                  key: const ValueKey('courses-list'),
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
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.color,
    required this.on,
    required this.onTap,
    this.icon,
  });
  final String label;
  final Color color;
  final bool on;
  final VoidCallback onTap;
  final String? icon;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: on ? color : p.surfaceRaised,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                SubjectIcon(
                  subject: icon!,
                  size: 15,
                  ink: on ? Colors.black : color,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: AppText.body(
                  size: 14,
                  weight: FontWeight.w600,
                  color: on ? Colors.black : p.ink,
                ),
              ),
            ],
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
                      Text(
                        '${all.length} lessons · ${course.minutes} min',
                        style: AppText.body(size: 12, color: p.inkFaint),
                      ),
                      const Spacer(),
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
  const _Bar({required this.share, required this.color, this.height = 4});
  final double share;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(height),
    child: SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: context.p.line),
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

// ── One course ──────────────────────────────────────────────────────────

class CourseScreen extends StatelessWidget {
  const CourseScreen({super.key, required this.course});
  final Course course;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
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
            final Lesson next = all.firstWhere(
              (l) => !CourseProgress.instance.isDone(l.id),
              orElse: () => all.first,
            );
            return ListView(
              key: const ValueKey('course-lessons'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        course.color,
                        Color.lerp(course.color, Colors.black, 0.35)!,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SubjectIcon(
                        subject: course.subject.key,
                        size: 30,
                        ink: Colors.black,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        course.title,
                        style: AppText.display(
                          size: 28,
                          height: 1.05,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        course.line,
                        style: AppText.body(
                          size: 15,
                          color: Colors.black.withValues(alpha: 0.75),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        '${all.length} lessons · ${course.minutes} min · '
                        '$done done',
                        style: AppText.body(
                          size: 13,
                          weight: FontWeight.w600,
                          color: Colors.black.withValues(alpha: 0.7),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _Bar(
                        share: done / all.length,
                        color: Colors.black,
                        height: 6,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          key: const ValueKey('course-continue'),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () => openLesson(context, course, next),
                          child: Text(done == 0 ? 'Start' : 'Continue'),
                        ),
                      ),
                    ],
                  ),
                ),
                for (final (int pi, CoursePart part)
                    in course.parts.indexed) ...[
                  const SizedBox(height: 24),
                  Text(
                    'PART ${pi + 1}',
                    style: AppText.label(size: 11, color: course.color),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    part.title,
                    style: AppText.display(size: 20, color: p.ink),
                  ),
                  const SizedBox(height: 10),
                  for (final Lesson l in part.lessons)
                    _LessonRow(
                      course: course,
                      lesson: l,
                      number: all.indexOf(l) + 1,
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

class _LessonRow extends StatelessWidget {
  const _LessonRow({
    required this.course,
    required this.lesson,
    required this.number,
  });
  final Course course;
  final Lesson lesson;
  final int number;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final bool done = CourseProgress.instance.isDone(lesson.id);
    return InkWell(
      key: ValueKey('lesson-${lesson.id}'),
      borderRadius: BorderRadius.circular(14),
      onTap: () => openLesson(context, course, lesson),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? course.color : p.surfaceRaised,
              ),
              child: done
                  ? const Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: Colors.black,
                    )
                  : Text(
                      '$number',
                      style: AppText.body(
                        size: 13,
                        weight: FontWeight.w600,
                        color: p.inkMuted,
                      ),
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.title,
                    style: AppText.body(
                      size: 15,
                      weight: FontWeight.w600,
                      color: p.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(kindIcon(lesson.kind), size: 13, color: p.inkFaint),
                      const SizedBox(width: 4),
                      Text(
                        '${kindName(lesson.kind)} · ${lesson.minutes} min',
                        style: AppText.body(size: 12.5, color: p.inkFaint),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: p.inkFaint),
          ],
        ),
      ),
    );
  }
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
