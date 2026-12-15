/// The courses as the reader meets them: every subject's long paths, a
/// course with its parts and lessons, and a lesson read, heard or watched.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../screens/mix_screen.dart' show MixSubject, kMixSubjects;
import '../data/topics.dart' show inkOn, legibleOn;
import '../theme.dart';
import '../widgets/subject_icon.dart';
import '../widgets/quick_return.dart' show BackHeaderPage, QuickReturn;
import '../widgets/ui.dart' show BackCircle;
import 'course_progress.dart';
import 'cover.dart' show subjectMarkPath;
import 'courses.dart';
import 'voice.dart';
import 'voice_player_view.dart';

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

/// A plain page frame: the way back and a title over the page, which runs
/// up under them to the top of the screen and goes soft there, as Tune your
/// mix does (BackHeaderPage). [builder] is given the room to leave at the
/// page's top.
class _Page extends StatelessWidget {
  const _Page({required this.title, required this.builder, this.large = false});
  final String title;

  /// Whether the page sets its own large title at its top ([_LargeHead]),
  /// leaving the row at the top to the way back alone.
  final bool large;
  final Widget Function(BuildContext context, double top) builder;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Scaffold(
      backgroundColor: p.surface,
      body: Column(
        children: [
          Expanded(
            child: BackHeaderPage(
              side: 16,
              header: Row(
                children: [
                  BackCircle(
                    key: const ValueKey('courses-back'),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: large
                        // The page's large title, beside the way back, as
                        // Apple's large titles sit: no empty row over it.
                        ? Semantics(
                            header: true,
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.display(
                                size: 30,
                                weight: FontWeight.w600,
                                height: 1.05,
                                spacing: -0.8,
                                color: p.ink,
                              ),
                            ),
                          )
                        : Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: AppText.body(
                              size: 16,
                              weight: FontWeight.w600,
                              color: p.ink,
                            ),
                          ),
                  ),
                  if (!large) const SizedBox(width: 44 + 12),
                ],
              ),
              builder: builder,
            ),
          ),
          // The small player floats over the page's foot (VoicePlayerHost);
          // this keeps the page's last button clear of it.
          const VoicePlayerRoom(),
        ],
      ),
    );
  }
}

// ── All subjects ────────────────────────────────────────────────────────

/// Every subject as a glass tile under a large title: its mark, its name,
/// and how many courses and lessons it holds, or, once begun, how far.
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
    final List<MixSubject> shown = [
      for (final s in kMixSubjects)
        if (coursesOf(s.key).isNotEmpty) s,
    ];
    final int courses = shown.fold(0, (n, s) => n + coursesOf(s.key).length);
    return _Page(
      title: 'Courses',
      large: true,
      builder: (context, top) => ListenableBuilder(
        listenable: CourseProgress.instance,
        builder: (context, _) => CustomScrollView(
          key: const ValueKey('courses-list'),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(20, top + 2, 20, 18),
              sliver: SliverToBoxAdapter(
                child: Padding(
                  // Under the title, where its words start.
                  padding: const EdgeInsets.only(left: 56),
                  child: Text(
                    '${shown.length} subjects · $courses courses',
                    style: AppText.body(
                      size: 14,
                      height: 1.4,
                      color: context.p.inkMuted,
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.12,
                ),
                itemCount: shown.length,
                itemBuilder: (context, i) => _SubjectTile(subject: shown[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A subject's mark in a small disc of its own colour, softly lit.
class _MarkDisc extends StatelessWidget {
  const _MarkDisc({required this.subject, required this.size});
  final MixSubject subject;
  final double size;

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color c = subject.color;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.3),
        color: c.withValues(alpha: dark ? 0.22 : 0.18),
      ),
      child: _Mark(
        subject: subject.name,
        size: size * 0.5,
        ink: dark ? Color.lerp(c, Colors.white, 0.25)! : _deep(c),
      ),
    );
  }
}

/// A subject's mark, drawn as the covers draw it (no picture to decode).
class _Mark extends StatelessWidget {
  const _Mark({
    super.key,
    required this.subject,
    required this.size,
    required this.ink,
    this.stroke = 1.9,
  });
  final String subject;
  final double size;
  final Color ink;
  final double stroke;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _MarkPainter(subjectMarkPath(subject), ink, stroke),
  );
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.mark, this.ink, this.stroke);
  final Path? mark;
  final Color ink;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final Path? m = mark;
    if (m == null) return;
    canvas.scale(size.width / 24);
    canvas.drawPath(
      m,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = stroke
        ..color = ink,
    );
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.mark != mark || old.ink != ink || old.stroke != stroke;
}

/// [c] darkened until it reads on a light page.
Color _deep(Color c) {
  final HSLColor h = HSLColor.fromColor(c);
  return h.withLightness(math.min(h.lightness, 0.34)).toColor();
}

/// The glass every tile and row on these pages stands on: the raised
/// surface with a hairline, and, for a tile, its colour as a wash from the
/// top corner.
BoxDecoration _glass(BuildContext context, {Color? wash, double radius = 22}) {
  final p = context.p;
  final bool dark = Theme.of(context).brightness == Brightness.dark;
  return BoxDecoration(
    color: p.surfaceRaised,
    borderRadius: BorderRadius.circular(radius),
    gradient: wash == null
        ? null
        : LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.alphaBlend(
                wash.withValues(alpha: dark ? 0.2 : 0.16),
                p.surfaceRaised,
              ),
              p.surfaceRaised,
            ],
            stops: const [0, 0.75],
          ),
  );
}

class _SubjectTile extends StatelessWidget {
  const _SubjectTile({required this.subject});
  final MixSubject subject;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final List<Course> courses = coursesOf(subject.key);
    final List<Lesson> all = [for (final c in courses) ...c.lessons];
    final int done = CourseProgress.instance.doneIn(all.map((l) => l.id));
    final String name = context.l10n.subjectName(subject.key);
    final String count = courses.length == 1
        ? '1 course'
        : '${courses.length} courses';
    return Semantics(
      button: true,
      label: '$name, $count',
      child: GestureDetector(
        key: ValueKey('paths-${subject.key}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => SubjectCoursesScreen(subject: subject),
          ),
        ),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: _glass(context, wash: subject.color),
          child: Stack(
            children: [
              // The mark again, large and faint, off the tile's top corner,
              // clear of the words.
              Positioned(
                right: -18,
                top: -14,
                child: _Mark(
                  subject: subject.name,
                  size: 96,
                  stroke: 1,
                  ink: subject.color.withValues(alpha: dark ? 0.12 : 0.1),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _MarkDisc(subject: subject, size: 38),
                    const Spacer(),
                    ExcludeSemantics(
                      child: Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.display(
                          size: 20,
                          weight: FontWeight.w600,
                          height: 1.08,
                          spacing: -0.4,
                          color: p.ink,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    ExcludeSemantics(
                      child: Text(
                        done == 0
                            ? '$count · ${all.length} lessons'
                            : '$done of ${all.length} lessons',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          size: 12.5,
                          weight: FontWeight.w500,
                          color: p.inkMuted,
                        ),
                      ),
                    ),
                    if (done > 0) ...[
                      const SizedBox(height: 8),
                      _Bar(
                        share: done / all.length,
                        color: dark
                            ? Color.lerp(subject.color, Colors.white, 0.2)!
                            : _deep(subject.color),
                        track: p.ink.withValues(alpha: 0.08),
                        height: 3,
                      ),
                    ],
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

/// One subject's courses as an editorial page: the subject's colour as a
/// light from the very top (under the status bar), its mark faint in it,
/// its name large, and each course a numbered card of its own, the one the
/// reader is in the middle of lifted and offering to go on.
class SubjectCoursesScreen extends StatelessWidget {
  const SubjectCoursesScreen({super.key, required this.subject});
  final MixSubject subject;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final double top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: p.surface,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: QuickReturn(
                clip: false,
                edgeAtRest: false,
                header: Padding(
                  padding: EdgeInsets.fromLTRB(16, top + 8, 16, 4),
                  child: SizedBox(
                    height: 44,
                    child: Row(
                      children: [
                        BackCircle(
                          key: const ValueKey('courses-back'),
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                      ],
                    ),
                  ),
                ),
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: ListenableBuilder(
                    listenable: CourseProgress.instance,
                    builder: (context, _) => _list(context, top),
                  ),
                ),
              ),
            ),
            const VoicePlayerRoom(),
          ],
        ),
      ),
    );
  }

  Widget _list(BuildContext context, double top) {
    final p = context.p;
    final List<Course> shown = coursesOf(subject.key);
    final List<Lesson> all = [for (final c in shown) ...c.lessons];
    final int minutes = shown.fold(0, (n, c) => n + c.minutes);
    final int done = CourseProgress.instance.doneIn(all.map((l) => l.id));
    final String name = context.l10n.subjectName(subject.key);
    final Color hue = subject.color;
    final Color tone = _tone(context, hue);
    // The course to go on with: the first begun and not yet finished.
    final int going = shown.indexWhere((c) {
      final int d = CourseProgress.instance.doneIn(c.lessons.map((l) => l.id));
      return d > 0 && d < c.lessons.length;
    });
    final String count = shown.length == 1
        ? '1 course'
        : '${shown.length} courses';
    return ListView(
      key: const ValueKey('subject-courses'),
      padding: const EdgeInsets.only(bottom: 40),
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                hue.withValues(alpha: p.isDark ? 0.30 : 0.34),
                hue.withValues(alpha: p.isDark ? 0.08 : 0.10),
                p.surface.withValues(alpha: 0),
              ],
              stops: const [0, 0.6, 1],
            ),
          ),
          child: Stack(
            children: [
              // The subject's mark, large and faint, a watermark in the
              // light rather than a badge.
              Positioned(
                right: -18,
                top: top + 18,
                child: ExcludeSemantics(
                  child: _Mark(
                    key: const ValueKey('subject-courses-mark'),
                    subject: subject.name,
                    size: 168,
                    stroke: 1.4,
                    ink: tone.withValues(alpha: p.isDark ? 0.22 : 0.18),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(24, top + 8 + 44 + 34, 24, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'COURSES',
                      style: AppText.label(
                        size: 12,
                        weight: FontWeight.w700,
                        spacing: 1.4,
                        color: tone,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Semantics(
                      header: true,
                      child: Text(
                        name,
                        style: AppText.display(
                          size: 40,
                          weight: FontWeight.w600,
                          height: 1.02,
                          spacing: -1.2,
                          color: p.ink,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      done == 0
                          ? '$count · ${all.length} lessons · '
                                '${_hours(minutes)}'
                          : '$count · $done of ${all.length} lessons done',
                      style: AppText.body(
                        size: 15,
                        height: 1.4,
                        color: p.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (int i = 0; i < shown.length; i++)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: _CourseCard(
              course: shown[i],
              number: i + 1,
              current: i == going,
              onTap: () => openCourse(context, shown[i]),
            ),
          ),
      ],
    );
  }
}

/// Minutes said as a reader would: "64 min", "3 h 12 min".
String _hours(int minutes) {
  if (minutes < 60) return '$minutes min';
  final int h = minutes ~/ 60, m = minutes % 60;
  return m == 0 ? '$h h' : '$h h $m min';
}

/// A subject's colour as ink that reads on the page.
Color _tone(BuildContext context, Color hue) {
  final p = context.p;
  return p.isDark
      ? Color.lerp(hue, Colors.white, 0.22)!
      : legibleOn(hue, p.surfaceRaised);
}

/// A course on its subject's page: its number set large in the serif, its
/// name, its line, and how long it is or how far the reader has come. No
/// outline: the card is a tinted surface, lit from a corner of its own so
/// no two read alike; the course the reader is in is lifted and says so.
class _CourseCard extends StatelessWidget {
  const _CourseCard({
    required this.course,
    required this.number,
    required this.current,
    required this.onTap,
  });
  final Course course;
  final int number;
  final bool current;
  final VoidCallback onTap;

  static const List<Alignment> _lights = [
    Alignment.topLeft,
    Alignment.topRight,
    Alignment.bottomRight,
    Alignment.bottomLeft,
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final bool dark = p.isDark;
    final Color hue = course.color;
    final Color tone = _tone(context, hue);
    final List<Lesson> all = course.lessons;
    final int done = CourseProgress.instance.doneIn(all.map((l) => l.id));
    final bool finished = done == all.length;
    final Alignment light = _lights[(number - 1) % _lights.length];
    final Color base = Color.alphaBlend(
      hue.withValues(
        alpha: dark ? (current ? 0.16 : 0.08) : (current ? 0.12 : 0.06),
      ),
      p.surfaceRaised,
    );
    final Color lit = Color.alphaBlend(
      hue.withValues(
        alpha: dark ? (current ? 0.34 : 0.20) : (current ? 0.30 : 0.18),
      ),
      p.surfaceRaised,
    );
    final String meta = finished
        ? 'Finished · ${all.length} lessons'
        : done == 0
        ? '${all.length} lessons · ${course.minutes} min'
        : '$done of ${all.length} lessons';
    return Semantics(
      button: true,
      child: GestureDetector(
        key: ValueKey('course-${course.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: RadialGradient(
              center: light,
              radius: 1.4,
              colors: [lit, base],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    number.toString().padLeft(2, '0'),
                    style: AppText.display(
                      size: 34,
                      weight: FontWeight.w500,
                      height: 1,
                      spacing: -1,
                      color: tone.withValues(alpha: current ? 1 : 0.75),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      current ? 'IN PROGRESS' : meta.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: AppText.label(
                        size: 11,
                        weight: FontWeight.w700,
                        spacing: 1.2,
                        color: current ? tone : p.inkFaint,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                course.title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppText.display(
                  size: 24,
                  weight: FontWeight.w600,
                  height: 1.1,
                  spacing: -0.5,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                course.line,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(size: 14, height: 1.4, color: p.inkMuted),
              ),
              if (done > 0 && !finished) ...[
                const SizedBox(height: 16),
                _Bar(
                  share: done / all.length,
                  color: tone,
                  track: p.ink.withValues(alpha: 0.08),
                  height: 4,
                ),
              ],
              if (current) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          size: 13,
                          weight: FontWeight.w600,
                          color: p.inkMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      key: ValueKey('course-continue-${course.id}'),
                      padding: const EdgeInsets.fromLTRB(16, 9, 12, 9),
                      decoration: BoxDecoration(
                        color: dark ? tone : legibleOn(hue, p.surfaceRaised),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Continue',
                            style: AppText.body(
                              size: 14,
                              weight: FontWeight.w700,
                              color: inkOn(
                                dark ? tone : legibleOn(hue, p.surfaceRaised),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                            color: inkOn(
                              dark ? tone : legibleOn(hue, p.surfaceRaised),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ] else if (done > 0 && !finished) ...[
                const SizedBox(height: 8),
                Text(
                  meta,
                  style: AppText.body(
                    size: 12,
                    weight: FontWeight.w600,
                    color: p.inkFaint,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A course as a calm glass row, as the book and path rows are: its art
/// (its colour and its subject's mark, no words: the row says them), its
/// name, its line, how long, and how far once begun.
class CourseTile extends StatelessWidget {
  const CourseTile({super.key, required this.course, required this.onTap});
  final Course course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final List<Lesson> all = course.lessons;
    final int done = CourseProgress.instance.doneIn(all.map((l) => l.id));
    return GestureDetector(
      key: ValueKey('course-${course.id}'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
        decoration: _glass(context, radius: 20),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: dark ? 0.35 : 0.14),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: CourseCover(
                spec: CoverSpec(
                  color: course.color,
                  seed: course.id,
                  subject: course.subject.name,
                ),
                size: 84,
                radius: 14,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.display(
                      size: 18,
                      weight: FontWeight.w600,
                      height: 1.12,
                      spacing: -0.3,
                      color: p.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    course.line,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(
                      size: 13,
                      height: 1.35,
                      color: p.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    done == 0
                        ? '${all.length} lessons · ${course.minutes} min'
                        : '$done of ${all.length} lessons',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(
                      size: 12,
                      weight: FontWeight.w600,
                      color: p.inkFaint,
                    ),
                  ),
                  if (done > 0) ...[
                    const SizedBox(height: 6),
                    _Bar(
                      share: done / all.length,
                      color: p.ink.withValues(alpha: 0.75),
                      track: p.ink.withValues(alpha: 0.08),
                      height: 3,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded, size: 22, color: p.inkFaint),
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
      builder: (context, top) => ListenableBuilder(
        listenable: CourseProgress.instance,
        builder: (context, _) {
          final List<Lesson> all = course.lessons;
          final int done = CourseProgress.instance.doneIn(all.map((l) => l.id));
          final int nextAt = all.indexWhere(
            (l) => !CourseProgress.instance.isDone(l.id),
          );
          return ListView(
            key: const ValueKey('course-lessons'),
            padding: EdgeInsets.fromLTRB(0, top + 8, 0, 48),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _CourseHead(
                  course: course,
                  done: done,
                  total: all.length,
                ),
              ),
              for (final (int pi, CoursePart part) in course.parts.indexed)
                _Atmosphere(
                  color: course.color,
                  left: pi.isEven,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 22),
                        _PartBanner(course: course, number: pi + 1, part: part),
                        _Trail(
                          course: course,
                          lessons: part.lessons,
                          first: all.indexOf(part.lessons.first),
                          nextAt: nextAt,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// The air a part of the trail stands in: its course's colour as a soft
/// light from one side, the next part's from the other, so the page is
/// never a dead black and never shows an edge — each glow is gone well
/// before its part's box ends, and runs the screen's full width.
class _Atmosphere extends StatelessWidget {
  const _Atmosphere({
    required this.color,
    required this.left,
    required this.child,
  });

  final Color color;
  final bool left;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final double a = dark ? 0.22 : 0.13;
    Gradient glow(Alignment at, double r, double k) => RadialGradient(
      center: at,
      radius: r,
      colors: [
        color.withValues(alpha: a * k),
        color.withValues(alpha: a * k * 0.45),
        color.withValues(alpha: 0),
      ],
      stops: const [0, 0.45, 1],
    );
    return CustomPaint(
      painter: _GlowPainter([
        glow(Alignment(left ? -0.9 : 0.9, -0.45), 0.95, 1),
        glow(Alignment(left ? 0.85 : -0.85, 0.5), 0.8, 0.6),
      ]),
      child: child,
    );
  }
}

/// Radial glows over a box, each sized to the box's width so it fades out
/// inside it.
class _GlowPainter extends CustomPainter {
  _GlowPainter(this.glows);
  final List<Gradient> glows;

  @override
  void paint(Canvas canvas, Size size) {
    for (final Gradient g in glows) {
      final RadialGradient r = g as RadialGradient;
      final Alignment c = r.center as Alignment;
      final Offset at = c.withinRect(Offset.zero & size);
      final double radius = size.width * r.radius;
      final Rect box = Rect.fromCircle(center: at, radius: radius);
      canvas.drawRect(
        box,
        Paint()
          ..shader = RadialGradient(
            colors: r.colors,
            stops: r.stops,
          ).createShader(box),
      );
    }
  }

  @override
  bool shouldRepaint(_GlowPainter old) => true;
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
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(course.color, Colors.white, 0.1)!,
          Color.lerp(course.color, Colors.black, 0.08)!,
        ],
      ),
      boxShadow: [
        BoxShadow(
          color: course.color.withValues(alpha: 0.28),
          blurRadius: 36,
          offset: const Offset(0, 14),
        ),
      ],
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
              PlayAllButton(
                label: done > 0 && done < total ? 'Play the rest' : 'Play all',
                items: [
                  for (final Lesson l in course.lessons.skip(
                    done >= total
                        ? 0
                        : course.lessons.indexWhere(
                            (l) => !CourseProgress.instance.isDone(l.id),
                          ),
                  ))
                    VoiceItem.of(course, l),
                ],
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
        SubjectIcon(subject: course.subject.name, size: 54, ink: Colors.black),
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
                style: AppText.label(
                  size: 10.5,
                  color: legibleOn(course.color, p.surface),
                ),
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
      _StopState.locked => Icon(
        Icons.lock_rounded,
        size: 22,
        color: c.withValues(alpha: 0.55),
      ),
      _ => Icon(
        kindIcon(lesson.kind),
        size: next ? 36 : 28,
        color: next ? inkOn(c) : legibleOn(c, p.surfaceRaised),
      ),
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
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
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
                // Filled, never ringed: done and next in the course's
                // colour (next lit from within), the rest a tonal disc.
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: switch (state) {
                    _StopState.done || _StopState.next => null,
                    _StopState.open => Color.alphaBlend(
                      c.withValues(alpha: p.isDark ? 0.2 : 0.16),
                      p.surfaceRaised,
                    ),
                    _StopState.locked => Color.alphaBlend(
                      c.withValues(alpha: p.isDark ? 0.08 : 0.07),
                      p.surfaceRaised,
                    ),
                  },
                  gradient: state == _StopState.done || state == _StopState.next
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color.lerp(c, Colors.white, 0.14)!,
                            Color.lerp(c, Colors.black, 0.1)!,
                          ],
                        )
                      : null,
                  boxShadow: [
                    if (next)
                      BoxShadow(
                        color: c.withValues(alpha: p.isDark ? 0.5 : 0.4),
                        blurRadius: 30,
                        spreadRadius: 2,
                      )
                    else if (state == _StopState.done)
                      BoxShadow(
                        color: c.withValues(alpha: 0.25),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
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
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      for (final m in path.computeMetrics()) {
        for (double d = 0; d < m.length; d += 18) {
          canvas.drawPath(m.extractPath(d, math.min(d + 7, m.length)), paint);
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
      builder: (context, top) => Column(
        children: [
          Expanded(
            child: ListView(
              key: const ValueKey('lesson-body'),
              padding: EdgeInsets.fromLTRB(20, top + 4, 20, 24),
              children: [
                _Bar(share: n / all.length, color: course.color),
                const SizedBox(height: 20),
                Text(
                  'LESSON $n OF ${all.length} · '
                  '${kindName(lesson.kind).toUpperCase()}',
                  style: AppText.label(
                    size: 11,
                    color: legibleOn(course.color, p.surface),
                  ),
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
                    onTap: () => v.setSpeed(v.nextSpeed),
                    child: SizedBox(
                      width: 52,
                      child: Text(
                        speedLabel(v.speed),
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
                    tooltip: 'Back 15 seconds',
                    icon: Skip15Icon(
                      forward: false,
                      size: 30,
                      color: mine ? p.ink : p.inkFaint,
                    ),
                    onPressed: mine ? () => v.skip(-VoicePlayer.skipBy) : null,
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    key: const ValueKey('lesson-audio-play'),
                    onTap: () => v.toggleLesson(course, lesson),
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
                    tooltip: 'Forward 15 seconds',
                    icon: Skip15Icon(
                      forward: true,
                      size: 30,
                      color: mine ? p.ink : p.inkFaint,
                    ),
                    onPressed: mine ? () => v.skip(VoicePlayer.skipBy) : null,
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
          onTap: () => v.toggleLesson(widget.course, l),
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
