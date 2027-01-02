/// The courses as the reader meets them: every subject's long paths, a
/// course with its parts and lessons, and a lesson read, heard or watched.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'lesson_stops.dart' show CourseObject;
import '../widgets/play_wait.dart';
import '../l10n/l10n.dart';
import '../screens/mix_screen.dart' show MixSubject, kMixSubjects;
import '../data/topics.dart' show inkOn, legibleOn;
import '../theme.dart';
import '../widgets/subject_icon.dart';
import '../widgets/quick_return.dart' show BackHeaderPage, QuickReturn;
import '../widgets/ui.dart' show BackCircle, ScreenView;
import '../widgets/chunky.dart';
import 'course_page.dart';
import 'course_progress.dart';
import 'courses.dart';
import 'lesson_page.dart';
import 'voice.dart';
import 'voice_player_view.dart';

void openCourses(BuildContext context, {String? subject}) {
  Navigator.of(context)
      .push(AstuteRoute<void>(builder: (_) => CoursesScreen(subject: subject)));
}

void openCourse(BuildContext context, Course course) {
  Navigator.of(context)
      .push(AstuteRoute<void>(builder: (_) => CourseScreen(course: course)));
}

IconData kindIcon(LessonKind k) => switch (k) {
  LessonKind.read => Icons.menu_book_rounded,
  LessonKind.listen => Icons.headphones_rounded,
  LessonKind.watch => Icons.play_circle_fill_rounded,
};

String kindName(BuildContext context, LessonKind k) => switch (k) {
  LessonKind.read => context.l10n.lessonKindRead,
  LessonKind.listen => context.l10n.lessonKindListen,
  LessonKind.watch => context.l10n.lessonKindWatch,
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
                  const Gap.across(12),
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

// ── No course yet ───────────────────────────────────────────────────────

/// What a page of courses says while none is published: a quiet mark, that
/// they are on their way, and what is ready meanwhile.
class NoCourses extends StatelessWidget {
  const NoCourses({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Center(
      key: const ValueKey('no-courses'),
      child: Pad(
        padding: const EdgeInsets.fromLTRB(36, 24, 36, 80),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: p.surfaceRaised,
              ),
              child: Icon(
                Icons.auto_stories_rounded,
                size: 28,
                color: p.inkMuted,
              ),
            ),
            const Gap(20),
            Text(
              context.l10n.coursesEmptyTitle,
              textAlign: TextAlign.center,
              style: AppText.display(size: 24, height: 1.15, color: p.ink),
            ),
            const Gap(10),
            Text(
              context.l10n.coursesEmptyLine,
              textAlign: TextAlign.center,
              style: AppText.body(size: 15, height: 1.45, color: p.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}

// ── All subjects ────────────────────────────────────────────────────────

/// Every subject as a glass tile under a large title: its mark, its name,
/// and how many courses and lessons it holds, or, once begun, how far.
class CoursesScreen extends StatefulWidget implements NamedScreen {
  const CoursesScreen({super.key, this.subject});
  final String? subject;

  @override
  String get screenName => 'courses';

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
    if (shown.isEmpty) {
      // No course published yet: nothing leads here then, but a page
      // already open when the courses went says so calmly.
      return _Page(
        title: context.l10n.learnCoursesTitle,
        large: true,
        builder: (context, top) => Pad(
          padding: EdgeInsets.only(top: top),
          child: const NoCourses(),
        ),
      );
    }
    return _Page(
      title: context.l10n.learnCoursesTitle,
      large: true,
      builder: (context, top) => ListenableBuilder(
        listenable: CourseProgress.instance,
        builder: (context, _) => CustomScrollView(
          key: const ValueKey('courses-list'),
          slivers: [
            SliverPadding(
              padding: margins(
                context,
                EdgeInsets.fromLTRB(20, top + 2, 20, 18),
              ),
              sliver: SliverToBoxAdapter(
                child: Pad(
                  // Under the title, where its words start.
                  padding: const EdgeInsets.only(left: 56),
                  child: Text(
                    context.l10n.coursesIndexLine(shown.length, courses),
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
              // The last row clear of the home bar.
              padding: margins(
                context,
                EdgeInsets.fromLTRB(
                  12,
                  0,
                  12,
                  32 + MediaQuery.paddingOf(context).bottom,
                ),
              ),
              sliver: SliverList.builder(
                itemCount: shown.length,
                itemBuilder: (context, i) => _SubjectTile(
                  subject: shown[i],
                  last: i == shown.length - 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The glass every tile and row on these pages stands on: the raised
/// surface with a hairline, and, for a tile, its colour as a wash from the
/// top corner.
BoxDecoration _glass(BuildContext context, {Color? wash, double radius = 22}) {
  final p = context.p;
  final bool dark = Theme.of(context).brightness == Brightness.dark;
  return BoxDecoration(
    color: p.surfaceRaised,
    borderRadius: rounded(radius),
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

/// A subject as a line of the index: its mark on a small tile of its own
/// colour, its name in the serif, how much it holds, and, once begun, how
/// far the reader has come.
class _SubjectTile extends StatelessWidget {
  const _SubjectTile({required this.subject, required this.last});
  final MixSubject subject;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final List<Course> courses = coursesOf(subject.key);
    final List<Lesson> all = [for (final c in courses) ...c.lessons];
    final int done = CourseProgress.instance.doneIn(all.map((l) => l.id));
    final String name = context.l10n.subjectName(subject.key);
    final String count = context.l10n.coursesSubjectLine(
      courses.length,
      all.length,
    );
    final Color tile = Color.alphaBlend(
      subject.color.withValues(alpha: p.isDark ? 0.2 : 0.16),
      p.surfaceRaised,
    );
    return Semantics(
      button: true,
      label: '$name, $count',
      child: GestureDetector(
        key: ValueKey('paths-${subject.key}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).push(
          AstuteRoute<void>(
            builder: (_) => SubjectCoursesScreen(subject: subject),
          ),
        ),
        child: ExcludeSemantics(
          child: Pad(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              padding: margins(
                context,
                const EdgeInsets.symmetric(vertical: 14),
              ),
              decoration: BoxDecoration(
                border: last
                    ? null
                    : Border(bottom: BorderSide(color: p.line, width: 0.6)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: tile,
                      borderRadius: rounded(13),
                    ),
                    child: SubjectIcon(
                      subject: subject.name,
                      size: 24,
                      ink: _tone(context, subject.color),
                    ),
                  ),
                  const Gap.across(16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.display(
                            size: 21,
                            weight: FontWeight.w600,
                            height: 1.1,
                            spacing: -0.3,
                            color: p.ink,
                          ),
                        ),
                        const Gap(3),
                        Text(
                          done == 0
                              ? count
                              : context.l10n.sjLessons(done, all.length),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(size: 13, color: p.inkMuted),
                        ),
                        if (done > 0) ...[
                          const Gap(7),
                          SizedBox(
                            width: 120,
                            child: _Bar(
                              share: done / all.length,
                              color: _tone(context, subject.color),
                              track: p.ink.withValues(alpha: 0.08),
                              height: 3,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 22,
                    color: p.inkFaint,
                  ),
                ],
              ),
            ),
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
class SubjectCoursesScreen extends StatelessWidget implements NamedScreen {
  const SubjectCoursesScreen({super.key, required this.subject});
  final MixSubject subject;

  @override
  String get screenName => 'subject courses';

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
                header: Pad(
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
    if (shown.isEmpty) {
      return Pad(
        padding: EdgeInsets.only(top: top + 56),
        child: const NoCourses(),
      );
    }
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
    final l = context.l10n;
    final String count = l.coursesCount(shown.length);
    return ListView(
      key: const ValueKey('subject-courses'),
      padding: margins(
        context,
        EdgeInsets.only(bottom: 40 + MediaQuery.paddingOf(context).bottom),
      ),
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                hue.withValues(alpha: p.isDark ? 0.16 : 0.12),
                hue.withValues(alpha: 0),
              ],
            ),
          ),
          child: Stack(
            children: [
              Pad(
                padding: EdgeInsets.fromLTRB(24, top + 8 + 44 + 34, 24, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.learnCoursesTitle.toUpperCase(),
                      style: AppText.label(
                        size: 12,
                        weight: FontWeight.w700,
                        spacing: 1.4,
                        color: tone,
                      ),
                    ),
                    const Gap(6),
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
                    const Gap(10),
                    Text(
                      done == 0
                          ? '$count · ${l.lessonsCount(all.length)} · '
                                '${_hours(context, minutes)}'
                          : '$count · ${l.lessonsDoneOf(done, all.length)}',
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
        const Gap(14),
        for (int i = 0; i < shown.length; i++)
          Pad(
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
String _hours(BuildContext context, int minutes) {
  final l = context.l10n;
  if (minutes < 60) return l.minutesLabel(minutes);
  final int h = minutes ~/ 60, m = minutes % 60;
  return m == 0 ? l.hoursLabel(h) : l.hoursMinutesLabel(h, m);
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

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final bool dark = p.isDark;
    final Color hue = course.color;
    final Color tone = _tone(context, hue);
    final List<Lesson> all = course.lessons;
    final int done = CourseProgress.instance.doneIn(all.map((l) => l.id));
    final bool finished = done == all.length;
    final Color base = Color.alphaBlend(
      hue.withValues(
        alpha: dark ? (current ? 0.16 : 0.08) : (current ? 0.12 : 0.06),
      ),
      p.surfaceRaised,
    );
    final Color lit = Color.alphaBlend(
      hue.withValues(
        alpha: dark ? (current ? 0.22 : 0.20) : (current ? 0.16 : 0.18),
      ),
      p.surfaceRaised,
    );
    final String meta = finished
        ? '${context.l10n.sjFinished} · ${context.l10n.lessonsCount(all.length)}'
        : done == 0
        ? context.l10n.learnCourseDuration(all.length, course.minutes)
        : context.l10n.sjLessons(done, all.length);
    return Semantics(
      button: true,
      child: GestureDetector(
        key: ValueKey('course-${course.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: margins(context, const EdgeInsets.fromLTRB(20, 18, 20, 20)),
          decoration: BoxDecoration(
            borderRadius: rounded(24),
            color: current ? lit : base,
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
                  const Gap.across(12),
                  Expanded(
                    child: Text(
                      current
                          ? context.l10n.courseInProgress
                          : meta.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: AppText.label(
                        size: 12,
                        weight: FontWeight.w700,
                        spacing: 1.2,
                        color: current ? tone : p.inkFaint,
                      ),
                    ),
                  ),
                ],
              ),
              const Gap(14),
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
              const Gap(6),
              Text(
                course.line,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(size: 14, height: 1.4, color: p.inkMuted),
              ),
              if (done > 0 && !finished) ...[
                const Gap(16),
                _Bar(
                  share: done / all.length,
                  color: tone,
                  track: p.ink.withValues(alpha: 0.08),
                  height: 4,
                ),
              ],
              if (current) ...[
                const Gap(14),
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
                    const Gap.across(10),
                    Container(
                      key: ValueKey('course-continue-${course.id}'),
                      padding: margins(
                        context,
                        const EdgeInsets.fromLTRB(16, 9, 12, 9),
                      ),
                      decoration: BoxDecoration(
                        color: dark ? tone : legibleOn(hue, p.surfaceRaised),
                        borderRadius: rounded(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            context.l10n.sjContinue,
                            style: AppText.body(
                              size: 14,
                              weight: FontWeight.w700,
                              color: inkOn(
                                dark ? tone : legibleOn(hue, p.surfaceRaised),
                              ),
                            ),
                          ),
                          const Gap.across(4),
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
                const Gap(8),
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
        padding: margins(context, const EdgeInsets.fromLTRB(12, 12, 14, 12)),
        decoration: _glass(context, radius: 20),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: rounded(14),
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
            const Gap.across(14),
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
                  const Gap(4),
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
                  const Gap(8),
                  Text(
                    done == 0
                        ? context.l10n.learnCourseDuration(
                            all.length,
                            course.minutes,
                          )
                        : context.l10n.sjLessons(done, all.length),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(
                      size: 12,
                      weight: FontWeight.w600,
                      color: p.inkFaint,
                    ),
                  ),
                  if (done > 0) ...[
                    const Gap(6),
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
            const Gap.across(6),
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
    borderRadius: rounded(height),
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

// ── One course ──────────────────────────────────────────────────────────

/// A course's own page: its cover, what it gives, its lessons, and the way
/// on.
class CourseScreen extends StatelessWidget implements NamedScreen {
  const CourseScreen({super.key, required this.course});
  final Course course;

  @override
  String get screenName => 'course';

  @override
  Widget build(BuildContext context) => ScreenView(
    name: 'course',
    child: Scaffold(
      backgroundColor: context.p.surface,
      body: ListenableBuilder(
        listenable: Listenable.merge([CourseProgress.instance, ?courseReader]),
        builder: (context, _) => _page(context),
      ),
    ),
  );

  Widget _page(BuildContext context) {
    final l = context.l10n;
    final List<Lesson> all = course.lessons;
    final int done = CourseProgress.instance.doneIn(all.map((x) => x.id));
    final int at = all.indexWhere((x) => !CourseProgress.instance.isDone(x.id));
    final bool open = lessonOpen(course, at < 0 ? 0 : at);
    return CoursePage(
      key: const ValueKey('course-lessons'),
      title: course.title,
      line: course.line,
      color: course.color,
      seed: course.id,
      shape: 1,
      object: CourseObject(course: course),
      done: done,
      of: all.length,
      rows: [
        for (int i = 0; i < all.length; i++)
          CourseStep(
            key: ValueKey('lesson-${all[i].id}'),
            title: all[i].title,
            line: l.minutesLabel(all[i].minutes),
            number: i + 1,
            color: course.color,
            ink: courseInk(course),
            now: i == at && lessonOpen(course, i),
            done: CourseProgress.instance.isDone(all[i].id),
            locked: !lessonOpen(course, i),
            first: i == 0,
            last: i == all.length - 1,
            onTap: () => openLesson(context, course, i),
          ),
      ],
      action: ChunkyButton(
        key: const ValueKey('course-go'),
        label: !open
            ? l.goalUnlock
            : done == 0
            ? l.goalStart
            : at < 0
            ? l.courseStartAgain
            : l.courseContinueLesson(at + 1),
        fill: context.p.inverse,
        ink: context.p.onInverse,
        height: 56,
        onPressed: () => openLesson(context, course, at < 0 ? 0 : at),
      ),
      note: !(courseReader?.isPlus ?? true) && courseFree(course)
          ? l.goalFreeLine
          : null,
    );
  }
}

class LessonScreen extends StatelessWidget implements NamedScreen {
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
        AstuteRoute<void>(
          builder: (_) => LessonScreen(course: course, lesson: next),
        ),
      );
    }
  }

  @override
  String get screenName => 'lesson';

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
              padding: margins(
                context,
                EdgeInsets.fromLTRB(20, top + 4, 20, 24),
              ),
              children: [
                _Bar(share: n / all.length, color: course.color),
                const Gap(20),
                Text(
                  '${context.l10n.lessonOfTotal(n, all.length)} · '
                          '${kindName(context, lesson.kind)}'
                      .toUpperCase(),
                  style: AppText.label(
                    size: 12,
                    color: legibleOn(course.color, p.surface),
                  ),
                ),
                const Gap(6),
                Text(
                  lesson.title,
                  style: AppText.display(size: 28, height: 1.1, color: p.ink),
                ),
                const Gap(18),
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
                const Gap(22),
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
                  const Gap(14),
                ],
                if (lesson.sources.isNotEmpty) ...[
                  const Gap(10),
                  Text(
                    context.l10n.lessonSources.toUpperCase(),
                    key: const ValueKey('lesson-sources'),
                    style: AppText.label(size: 12, color: p.inkMuted),
                  ),
                  const Gap(6),
                  for (final LessonSource src in lesson.sources)
                    Pad(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        src.url == null
                            ? src.title
                            : '${src.title} · ${Uri.tryParse(src.url!)?.host ?? src.url}',
                        style: AppText.body(
                          size: 13,
                          height: 1.4,
                          color: p.inkMuted,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
          Pad(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              16 + MediaQuery.paddingOf(context).bottom,
            ),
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
                child: Text(
                  _next == null
                      ? context.l10n.lessonFinishCourse
                      : context.l10n.lessonDoneNext,
                ),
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
              padding: margins(
                context,
                const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              ),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.16),
                borderRadius: rounded(22),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    on ? Icons.pause_rounded : Icons.volume_up_rounded,
                    size: 18,
                    color: color,
                  ),
                  const Gap.across(6),
                  Text(
                    on ? context.l10n.summaryPause : context.l10n.lessonListen,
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
          padding: margins(context, const EdgeInsets.fromLTRB(18, 20, 18, 14)),
          decoration: BoxDecoration(
            color: p.surfaceRaised,
            borderRadius: rounded(22),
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
              const Gap(8),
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
              const Gap(6),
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
                    tooltip: context.l10n.bookAudioBack,
                    icon: Skip15Icon(
                      forward: false,
                      size: 30,
                      color: mine ? p.ink : p.inkFaint,
                    ),
                    onPressed: mine ? () => v.skip(-VoicePlayer.skipBy) : null,
                  ),
                  const Gap.across(6),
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
                      alignment: Alignment.center,
                      child: mine && v.loading
                          ? const PlayWait(size: 50, color: Colors.black)
                          : Icon(
                              on
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 38,
                              color: Colors.black,
                            ),
                    ),
                  ),
                  const Gap.across(6),
                  IconButton(
                    tooltip: context.l10n.audioForward15,
                    icon: Skip15Icon(
                      forward: true,
                      size: 30,
                      color: mine ? p.ink : p.inkFaint,
                    ),
                    onPressed: mine ? () => v.skip(VoicePlayer.skipBy) : null,
                  ),
                  const Gap.across(52),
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
              borderRadius: rounded(20),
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
