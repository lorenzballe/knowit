import 'package:flutter/material.dart';

import '../../../courses/course_progress.dart';
import '../../../courses/courses.dart';
import '../../../courses/courses_screen.dart';
import '../../../courses/voice_player_view.dart' show ContinueListeningCard;
import '../../../data/topics.dart' show topicKeyForName;
import '../../../theme.dart';
import '../../explore_block.dart';
import 'layout.dart';

/// Courses (lib/courses/): long paths on each subject's main themes, to
/// read, hear and watch. A row of them, and the way to all of them; on a
/// subject's page, that subject's.
class CoursesBlock extends ExploreBlock with SectionLayout {
  const CoursesBlock();

  @override
  String get name => 'courses';

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    CourseProgress.instance.load();
    final String? page = host.subject;
    final String? key = page == null ? null : (topicKeyForName(page) ?? page);
    final List<Course> shown = key == null ? shelfCourses() : coursesOf(key);
    if (shown.isEmpty) return null;
    return SectionFrame(
      title: section.title(host.language) ?? 'Courses',
      line:
          section.subtitle(host.language) ??
          'Long paths to read, listen to and watch.',
      trailing: TextButton(
        key: const ValueKey('courses-all'),
        onPressed: () {
          host.note(section, 'courses opened', const {});
          openCourses(context, subject: key);
        },
        child: Text(
          'See all',
          style: AppText.body(
            size: 14,
            weight: FontWeight.w600,
            color: context.p.link,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The lesson last heard, picked up where it was left (4books'
          // "Continue with"); nothing when there is none.
          ContinueListeningCard(
            onPlay: () => host.note(section, 'listening resumed', const {}),
          ),
          SizedBox(
            height: 196,
            child: ListenableBuilder(
              listenable: CourseProgress.instance,
              builder: (context, _) => ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: margins(
                  context,
                  const EdgeInsets.symmetric(horizontal: 20),
                ),
                itemCount: shown.length,
                separatorBuilder: (_, _) => const Gap.across(12),
                itemBuilder: (context, i) => SizedBox(
                  width: 300,
                  child: CourseTile(
                    course: shown[i],
                    onTap: () {
                      host.note(section, 'course opened', {
                        'course': shown[i].id,
                      });
                      openCourse(context, shown[i]);
                    },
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
