/// Which long course goes on from a mini-course (a ten-card theme,
/// lib/explore/blocks/core/paths_block.dart): the course on the same
/// theme, where there is one. A mini-course read through says "Continue
/// with the course"; a theme without a real course says nothing.
library;

import 'package:flutter/material.dart';

import '../data/genre_names.dart';
import '../data/topics.dart';
import '../explore/blocks/core/paths_block.dart' show CardPath;
import '../l10n/l10n.dart';
import '../theme.dart';
import 'cover.dart';
import 'courses.dart';
import 'courses_screen.dart';

/// A theme (a genre id) to the course (a course id) that goes on from it.
const Map<String, String> kThemeCourse = {
  'economics.money_and_banks': 'economics-0',
  'economics.pricing_tricks': 'economics-1',
  'economics.markets_and_hype': 'economics-1',
  'economics.crises': 'economics-2',
  'sport.training': 'sport-0',
  'sport.olympics': 'sport-2',
  'nature.trees_and_forests': 'nature-0',
  'nature.animal_senses': 'nature-1',
  'nature.oceans': 'nature-2',
  'science.how_science_knows': 'science-0',
  'science.spot_bad_science': 'science-2',
  'maths.everyday_maths': 'maths-0',
  'maths.shapes': 'maths-1',
  'maths.puzzles': 'maths-2',
  'language.word_origins': 'language-0',
  'language.say_it_clearly': 'language-2',
  'technology.the_internet': 'technology-0',
  'technology.old_machines': 'technology-1',
  'technology.ai': 'technology-2',
  'technology.using_ai_well': 'technology-2',
  'space.black_holes': 'space-1',
  'space.stars_and_light': 'space-1',
  'space.rockets': 'space-2',
  'philosophy.big_questions': 'philosophy-0',
  'philosophy.ethics': 'philosophy-1',
  'philosophy.ancient_thinkers': 'philosophy-2',
  'cinema.how_films_are_made': 'cinema-0',
  'cinema.films_and_history': 'cinema-2',
  'psychology.bias': 'psychology-0',
  'psychology.memory': 'psychology-1',
  'psychology.habits': 'psychology-2',
  'music.why_songs_work': 'music-0',
  'music.composers': 'music-2',
  'art.look_closer': 'art-0',
  'art.modern_art': 'art-1',
  'medicine.medical_history': 'medicine-0',
  'medicine.vaccines': 'medicine-1',
  'medicine.antibiotics': 'medicine-1',
  'medicine.judge_a_treatment': 'medicine-2',
  'food.cooking_science': 'food-0',
  'food.food_history': 'food-1',
  'food.eat_smarter': 'food-2',
  'history.ancient_rome': 'history-0',
  'life.money_and_time': 'life-0',
  'life.decisions': 'life-1',
  'life.relationships': 'life-2',
};

/// The course that goes on from theme [genreId], or null.
Course? courseForTheme(String genreId) {
  final String? id = kThemeCourse[genreId];
  if (id == null) return null;
  for (final Course c in kCourses) {
    if (c.id == id) return c;
  }
  return null;
}

/// "Continue with the course": a glass row with the course's cover, its
/// name and how long it is, opening it.
class ContinueWithCourse extends StatelessWidget {
  const ContinueWithCourse({super.key, required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final int lessons = course.lessons.length;
    return Semantics(
      button: true,
      child: GestureDetector(
        key: ValueKey('continue-course-${course.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => openCourse(context, course),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: course.color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: course.color.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              ShelfCover(
                spec: CoverSpec.of(
                  course,
                  eyebrow: context.l10n.subjectName(course.subject.key),
                ),
                width: 44,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.learnContinueCourse.toUpperCase(),
                      style: AppText.label(
                        size: 10.5,
                        weight: FontWeight.w700,
                        spacing: 1.1,
                        color: course.color,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      course.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.display(size: 17, color: p.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.l10n.learnCourseDuration(lessons, course.minutes),
                      style: AppText.body(size: 12.5, color: p.inkMuted),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_rounded, color: p.inkMuted, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

/// What a mini-course's cover shows: its subject's colour and mark, its
/// theme, placed from its theme and level, so two of a subject differ.
CoverSpec miniCourseCover(BuildContext context, CardPath path) {
  final l = context.l10n;
  final TopicStyle style = kTopics[path.topicKey]!;
  return CoverSpec(
    color: style.color,
    seed: 'mini/${path.genre.id}/${path.part}',
    subject: style.name,
    title: l.themeOf(path.genre),
    eyebrow: l.subjectOf(style.name),
  );
}
