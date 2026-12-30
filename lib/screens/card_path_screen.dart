/// A path's own page (prototype A6): what it is, its ten in order, which
/// are read, which the free plan opens, and the way on.
///
/// A path is ten cards of one theme, easy before hard
/// (lib/explore/blocks/core/paths_block.dart). A theme with twenty cards or
/// more goes on in a second part, and with thirty in a third: the same
/// theme, deeper. The page says which part it is and opens the next one.
///
/// On the free plan the first two cards of every part are open, the rest
/// locked behind the plans; on Astute+ all of them. Reading is done in the
/// viewer, a card at a time, from the card tapped.
library;

import 'package:flutter/material.dart';

import '../analytics.dart';
import '../courses/courses.dart';
import '../courses/course_box.dart' show SubjectObject;
import '../courses/course_page.dart';
import '../courses/theme_course.dart';
import '../data/topics.dart';
import '../explore/blocks/core/paths_block.dart';
import '../data/genre_names.dart';
import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/chunky.dart';
import '../widgets/premium.dart';
import '../widgets/ui.dart';
import '../widgets/balanced_text.dart' show countsHeld;

/// About how long a card takes, for the page's "about N min": ten cards,
/// about ten minutes, as Learn's chip says.
const double kMinutesPerCard = 1.0;

class CardPathScreen extends StatelessWidget implements NamedScreen {
  const CardPathScreen({super.key, required this.app, required this.path});

  final AppState app;
  final CardPath path;

  /// Opens [path]'s page, from wherever a path is shown.
  static Future<void> open(
    BuildContext context,
    AppState app,
    CardPath path, {
    required String from,
  }) {
    app.notePathOpened(path.genre.id, path.topicKey, path.part);
    Analytics.capture('path page opened', {
      'genre': path.genre.id,
      'part': path.part,
      'parts': path.parts,
      'read': path.cards.where((p) => app.seenIds.contains(p.id)).length,
      'from': from,
      'is_plus': app.isPlus,
    });
    return Navigator.of(context).push(
      AstuteRoute<void>(
        builder: (_) => CardPathScreen(app: app, path: path),
      ),
    );
  }

  /// Opens the viewer on card [at]: on the free plan only a card it opens;
  /// any other goes through the plans first.
  void _read(BuildContext context, int at) {
    if (!app.isPlus && at >= kPathFree) {
      requirePlus(
        context,
        app,
        () => openPath(context, app, path, from: at),
        source: 'path page',
      );
      return;
    }
    openPath(context, app, path, from: at);
  }

  @override
  String get screenName => 'path page';

  @override
  Widget build(BuildContext context) {
    return ScreenView(
      name: 'path page',
      child: Scaffold(
        backgroundColor: context.p.surface,
        body: ListenableBuilder(
          listenable: app,
          builder: (context, _) => _page(context),
        ),
      ),
    );
  }

  Widget _page(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final TopicStyle style = kTopics[path.topicKey]!;
    final List<bool> read = [
      for (final Pill c in path.cards) app.seenIds.contains(c.id),
    ];
    final bool plus = app.isPlus;
    bool open(int i) => plus || i < kPathFree;
    // The card to go on with: the first not read that the plan opens.
    int? next;
    for (int i = 0; i < path.cards.length; i++) {
      if (!read[i] && open(i)) {
        next = i;
        break;
      }
    }
    final int done = read.where((r) => r).length;
    final CardPath? deeper = path.part < path.parts
        ? partOf(path, path.part + 1)
        : null;

    final Course? course = courseForTheme(path.genre.id);

    final Widget action;
    if (next != null) {
      final int at = next;
      action = ChunkyButton(
        key: const ValueKey('path-go'),
        label: done == 0 ? l.goalStart : l.goalGoOn,
        fill: style.color,
        ink: style.ink,
        height: 54,
        onPressed: () => _read(context, at),
      );
    } else if (!plus) {
      action = ChunkyButton(
        key: const ValueKey('path-unlock'),
        label: l.goalUnlock,
        fill: p.inverse,
        ink: p.onInverse,
        height: 54,
        onPressed: () => _read(context, kPathFree),
      );
    } else if (deeper != null) {
      action = ChunkyButton(
        key: const ValueKey('path-deeper'),
        label: l.pathNextPart(deeper.part),
        fill: style.color,
        ink: style.ink,
        height: 54,
        onPressed: () => Navigator.of(context).pushReplacement(
          AstuteRoute<void>(
            builder: (_) => CardPathScreen(app: app, path: deeper),
          ),
        ),
      );
    } else {
      action = ChunkyButton(
        key: const ValueKey('path-again'),
        label: l.pathAgain,
        fill: p.inverse,
        ink: p.onInverse,
        height: 54,
        onPressed: () => _read(context, 0),
      );
    }

    return CoursePage(
      title: l.themeOf(path.genre),
      line: path.parts > 1 ? l.pathPartOf(path.part, path.parts) : null,
      color: style.color,
      seed: courseSeed(path),
      shape: 1,
      object: SubjectObject(subject: style.name, ink: Colors.white),
      done: done,
      of: path.cards.length,
      rows: [
        for (int i = 0; i < path.cards.length; i++)
          CourseStep(
            key: ValueKey('path-card-$i'),
            title: countsHeld(path.cards[i].question),
            number: i + 1,
            color: style.color,
            ink: style.ink,
            now: i == next,
            done: read[i],
            locked: !open(i),
            first: i == 0,
            last: i == path.cards.length - 1,
            onTap: () => _read(context, i),
          ),
        // The theme goes on: the next part, from here on either plan.
        if (deeper != null && (next != null || !plus)) ...[
          const Gap(16),
          _Deeper(app: app, path: deeper, style: style),
        ],
        // The theme has a real course: the way on from ten cards.
        if (course != null) ...[
          const Gap(16),
          ContinueWithCourse(course: course),
        ],
      ],
      action: action,
      note: plus ? null : l.pathFreeLine,
    );
  }
}

/// The next part of the theme, as a row to open.
class _Deeper extends StatelessWidget {
  const _Deeper({required this.app, required this.path, required this.style});

  final AppState app;
  final CardPath path;
  final TopicStyle style;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    return Material(
      color: p.surfaceRaised,
      borderRadius: rounded(18),
      child: InkWell(
        key: const ValueKey('path-next-part'),
        borderRadius: rounded(18),
        onTap: () => Navigator.of(context).pushReplacement(
          AstuteRoute<void>(
            builder: (_) => CardPathScreen(app: app, path: path),
          ),
        ),
        child: Pad(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: style.color,
                  borderRadius: rounded(10),
                ),
                child: Icon(Icons.south_rounded, size: 18, color: style.ink),
              ),
              const Gap.across(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.pathNextPart(path.part),
                      style: AppText.body(
                        size: 14.5,
                        weight: FontWeight.w700,
                        color: p.ink,
                      ),
                    ),
                    const Gap(2),
                    Text(
                      l.pathDeeperLine(path.cards.length),
                      style: AppText.body(size: 12.5, color: p.inkMuted),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: p.inkFaint),
            ],
          ),
        ),
      ),
    );
  }
}
