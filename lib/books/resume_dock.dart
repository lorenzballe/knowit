/// What the reader was listening to when the app was last closed, back over
/// the tab bar on the next opening: a book's cover (or a lesson's), its
/// title, how much is left, and play. A tap goes on from where it stopped.
///
/// Kept the moment a book or a lesson starts, let go when it is heard to
/// its end or put away by hand: so it only ever comes back for something
/// left halfway, never after the reader has swiped it down. On Explore and
/// the profile, never on Today, whose foot is the day's cards'.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../courses/cover.dart' show CourseCover, CoverSpec;
import '../courses/courses.dart';
import '../courses/mini_dock.dart';
import '../courses/voice.dart';
import '../courses/voice_player_view.dart' show showNowPlaying, voiceMiniShown;
import '../data/book_summaries.dart';
import '../data/books.dart';
import '../data/pill_bank.dart';
import '../explore/blocks/core/books_block.dart' show BookCover;
import '../l10n/l10n.dart';
import '../models/book_summary.dart';
import '../state/app_state.dart';
import 'book_player.dart';
import 'book_player_view.dart' show bookHeard, startBookAudio;
import 'player_room.dart';
import 'resume_kept.dart';
import 'summary_entry.dart' show summaryWhole;

/// What is waiting, found in the bank or the courses; null when nothing is,
/// when it is too old ([kResumeDays]), or when it cannot be heard now.
({CardBook? book, (Course, Lesson)? lesson})? resumeOf(AppState app) {
  final ResumeItem? kept = ResumeKept.item.value;
  if (kept == null || !kept.fresh) return null;
  if (BookPlayer.current.value != null ||
      voiceMiniShown(VoicePlayer.instance)) {
    return null;
  }
  switch (kept.kind) {
    case ResumeKind.book:
      final CardBook? book = booksOf(
        PillBank.live,
        today: app.today,
      ).where((b) => b.id == kept.id).firstOrNull;
      if (book == null || !BookCover.canListen(app, book)) return null;
      return (book: book, lesson: null);
    case ResumeKind.lesson:
      final (Course, Lesson)? found = findLesson(kept.id);
      return found == null ? null : (book: null, lesson: found);
  }
}

/// The room it takes at the foot of Explore and the profile.
double resumeDockRoom(BuildContext context, AppState app) =>
    resumeOf(app) == null ? 0 : MiniDock.heightOf(context) + MiniDock.gap + 10;

/// Lays the capsule over [child]'s tabs; goes in BookPlayerHost's stack.
class ResumeDock extends StatelessWidget {
  const ResumeDock({super.key, required this.app});

  final AppState app;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      ResumeKept.item,
      VoiceMemory.instance,
      MiniDock.voiceShown,
      BookPlayer.current,
      app,
    ]),
    builder: (context, _) {
      final found = resumeOf(app);
      if (found == null) return const SizedBox.shrink();
      return ListenableBuilder(
        listenable: Listenable.merge([
          BookPlayerRoom.routes.revision,
          BookPlayerRoom.today,
          BookPlayerRoom.cards,
          BookPlayerRoom.footTaken,
        ]),
        builder: (context, _) {
          final BookRoutes routes = BookPlayerRoom.routes;
          final bool hidden =
              BookPlayerRoom.today.value ||
              routes.pages > 1 ||
              routes.popupOnTop ||
              BookPlayerRoom.away;
          final bool still = MediaQuery.disableAnimationsOf(context);
          return Stack(
            children: [
              Positioned(
                left: MiniDock.side(),
                right: MiniDock.side(),
                bottom: MiniDock.bottom(context, onTabs: true),
                child: Material(
                  type: MaterialType.transparency,
                  child: IgnorePointer(
                    ignoring: hidden,
                    child: ExcludeSemantics(
                      excluding: hidden,
                      child: AnimatedOpacity(
                        opacity: hidden ? 0 : 1,
                        duration: const Duration(milliseconds: 180),
                        child: AnimatedSlide(
                          offset: hidden && !still
                              ? const Offset(0, 0.4)
                              : Offset.zero,
                          duration: Duration(milliseconds: still ? 0 : 260),
                          curve: Curves.easeOutCubic,
                          child: found.book != null
                              ? _book(context, found.book!)
                              : _lesson(context, found.lesson!),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );
    },
  );

  Widget _book(BuildContext context, CardBook book) {
    final SummaryRef? ref = PillBank.summaryOf(book.id);
    final BookSummary? summary = ref == null
        ? null
        : BookSummaries.instance.inHand(ref);
    final SummaryPlace place =
        app.summaries.placeOf(book.id) ?? const SummaryPlace();
    final int? left = summary?.minutesLeft(place.part, place.through);
    return _capsule(
      context,
      id: 'book-${book.id}',
      art: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: BookCover(book: book, width: 40),
      ),
      title: book.book.title,
      where: book.book.author,
      left: left,
      progress: summary?.progress(place.part, place.through) ?? 0,
      accent: book.first.color,
      go: () => unawaited(_playBook(book)),
    );
  }

  Widget _lesson(BuildContext context, (Course, Lesson) found) {
    final (Course course, Lesson lesson) = found;
    final VoiceMemory memory = VoiceMemory.instance;
    final Duration at = memory.positionOf(lesson.id);
    final Duration known = memory.lengthOf(lesson.id);
    final Duration length = known > Duration.zero
        ? known
        : Duration(minutes: lesson.minutes);
    final double share = length.inMilliseconds == 0
        ? 0
        : (at.inMilliseconds / length.inMilliseconds).clamp(0.0, 1.0);
    return _capsule(
      context,
      id: 'lesson-${lesson.id}',
      art: CourseCover(spec: CoverSpec.of(course), size: 40, radius: 8),
      title: lesson.title,
      where: course.title,
      left: ((length - at).inSeconds / 60).ceil(),
      progress: share,
      accent: CoverSpec.of(course).color,
      go: () {
        unawaited(VoicePlayer.instance.playLesson(course, lesson));
        final BuildContext? under = BookPlayerRoom.navigator.currentContext;
        if (under != null) unawaited(showNowPlaying(under));
      },
    );
  }

  Widget _capsule(
    BuildContext context, {
    required String id,
    required Widget art,
    required String title,
    required String where,
    required int? left,
    required double progress,
    required Color accent,
    required VoidCallback go,
  }) {
    final l = context.l10n;
    return KeyedSubtree(
      key: const ValueKey('resume-dock'),
      child: MiniDockCapsule(
        dismissKey: ValueKey('resume-$id'),
        art: art,
        title: title,
        subtitle: left == null
            ? where
            : '$where · ${l.summaryMinutesLeft(left < 1 ? 1 : left)}',
        playing: false,
        progress: progress,
        accent: accent,
        onToggle: go,
        onOpen: go,
        onClose: ResumeKept.clear,
        openKey: const ValueKey('resume-open'),
        playKey: const ValueKey('resume-play'),
        openHint: l.summaryResume,
      ),
    );
  }

  Future<void> _playBook(CardBook book) async {
    final SummaryRef? ref = PillBank.summaryOf(book.id);
    if (ref == null || !bookHeard(app, book.id)) return;
    final BookSummary summary;
    try {
      summary = await BookSummaries.instance.of(ref);
    } catch (_) {
      return;
    }
    final BuildContext? under = BookPlayerRoom.navigator.currentContext;
    if (under == null || !under.mounted) return;
    final bool whole = summaryWhole(
      app,
      book,
      bookOfTheWeek(PillBank.live, app.today),
    );
    final SummaryPlace? place = app.summaries.placeOf(book.id);
    int at = place != null && place.underway ? place.part : 0;
    if (at >= summary.parts.length || (!whole && at > 0)) at = 0;
    await startBookAudio(
      under,
      app,
      book,
      summary,
      whole: whole,
      at: at,
      from: 'resume',
    );
  }
}
