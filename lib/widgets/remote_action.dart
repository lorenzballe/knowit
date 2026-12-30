/// What the server can have opened (lib/remote/remote_messages.dart,
/// [MessageAction]): the one list of doors behind a message's button, a tap
/// on a page of ours in Explore, and whatever such a page asks for itself.
library;

import 'package:flutter/material.dart';

import '../courses/courses.dart';
import '../courses/courses_screen.dart';
import '../courses/lesson_page.dart' show openLesson;
import '../courses/voice.dart' show findLesson;
import '../data/books.dart';
import '../data/pill_bank.dart';
import '../data/topics.dart';
import '../explore/blocks/core/books_block.dart' show openBookPage;
import '../explore/blocks/core/founders_block.dart'
    show FounderShelf, foundersOf, openFounder;
import '../legal.dart';
import '../models/pill.dart' show Pill;
import '../paths/path_rows.dart' show EveryPathScreen, openPathPage;
import '../paths/path_steps.dart' show openStep;
import '../paths/paths.dart';
import '../remote/remote_messages.dart';
import '../remote/remote_pages.dart';
import '../screens/archive_screen.dart' show openArchive;
import '../screens/deck_viewer_screen.dart';
import '../screens/journey_screen.dart' show openJourney;
import '../screens/notes_screen.dart' show NotesScreen;
import '../screens/paywall_screen.dart';
import '../screens/reader_library_screen.dart';
import '../screens/remote_page_screen.dart';
import '../screens/saved_screen.dart' show Shelf, openShelf;
import '../screens/subject_home_screen.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'invite_sheet.dart' show inviteShown, showInviteSheet;
import 'training.dart' show openSkills;

/// The tabs, by the names a `tab` action gives them; the shell answers it
/// (lib/main.dart).
abstract final class TabDoor {
  static const List<String> names = ['today', 'explore', 'profile'];
  static ValueChanged<String>? open;
}

/// Whether the phone has what [action] names.
bool canRun(AppState app, MessageAction action) => switch (action.open) {
  'card' => PillBank.byId(action.id!) != null,
  'cards' => _deck(action).isNotEmpty,
  'book' => _book(app, action.id!) != null,
  'course' => courseById(action.id!) != null,
  'lesson' => findLesson(action.id!) != null,
  'subject' => kTopics.containsKey(action.id),
  'path' => _path(action) != null,
  'step' => _step(action) != null,
  'person' => _person(app, action.id!) != null,
  'page' => RemotePages.ready(action.id) != null,
  'tab' => TabDoor.names.contains(action.id),
  'invite' => inviteShown(app),
  _ => true,
};

CardBook? _book(AppState app, String id) {
  for (final CardBook b in booksOf(PillBank.live, today: app.today)) {
    if (b.id == id) return b;
  }
  return null;
}

/// The cards of a deck an action names, those the phone has.
List<Pill> _deck(MessageAction a) => [
  for (final String id in a.id!.split(',')) ?PillBank.byId(id.trim()),
];

/// The path an action names, `economics` or `economics/<a part of it>`.
LearnPath? _path(MessageAction a) => pathById(a.id!.split('/').first);

String? _within(MessageAction a) {
  final int slash = a.id!.indexOf('/');
  return slash < 0 ? null : a.id!.substring(slash + 1);
}

PathStep? _step(MessageAction a) {
  final LearnPath? path = _path(a);
  final String? id = _within(a);
  if (path == null || id == null) return null;
  for (final PathChapter c in path.everyChapter) {
    for (final PathStep s in c.steps) {
      // One to read or to do goes by its name in the document's `steps`.
      if (s.id == id || s.id == 'step:$id') return s;
    }
  }
  return null;
}

FounderShelf? _person(AppState app, String id) {
  for (final FounderShelf s in foundersOf(PillBank.live, today: app.today)) {
    if (s.founder.id == id) return s;
  }
  return null;
}

/// Opens what [a] names, [from] whatever asked for it. [title] is what a card
/// opened alone has at its head.
Future<void> runAction(
  BuildContext context,
  AppState app,
  MessageAction a, {
  required String from,
  String title = '',
}) async {
  if (!canRun(app, a)) return;
  switch (a.open) {
    case 'card':
      await openDeckViewer(
        context,
        app,
        [PillBank.byId(a.id!)!],
        title,
        countsAsRead: true,
        source: from,
      );
    case 'cards':
      final List<Pill> deck = _deck(a);
      await openDeckViewer(
        context,
        app,
        deck,
        a.title ?? title,
        initialIndex: a.at.clamp(0, deck.length - 1),
        countsAsRead: true,
        source: from,
      );
    case 'book':
      await openBookPage(context, app, _book(app, a.id!)!, from: from);
    case 'course':
      openCourse(context, courseById(a.id!)!);
    case 'lesson':
      final (Course course, Lesson lesson) = findLesson(a.id!)!;
      openLesson(context, course, course.lessons.indexOf(lesson));
    case 'courses':
      openCourses(context, subject: a.id);
    case 'subject':
      await SubjectHomeScreen.open(context, app, a.id!, from: from);
    case 'path':
      await openPathPage(
        context,
        app,
        _path(a)!,
        from: from,
        chapter: _within(a),
      );
    case 'step':
      await openStep(context, app, _path(a)!, _step(a)!, from: from);
    case 'person':
      await openFounder(context, app, _person(app, a.id!)!, from: from);
    case 'saved':
      await openShelf(context, app, Shelf.saved);
    case 'liked':
      await openShelf(context, app, Shelf.liked);
    case 'archive':
      await openArchive(context, app);
    case 'notes':
      await NotesScreen.open(context, app);
    case 'paths':
      await EveryPathScreen.open(context, app, from: from);
    case 'skills':
      openSkills(context, app, from: from);
    case 'library':
      await openReaderLibrary(context, app, from: from);
    case 'journey':
      openJourney(context, app);
    case 'invite':
      await showInviteSheet(context, app);
    case 'paywall':
      if (app.paidPlus) return;
      await Navigator.of(context).push(
        AstuteRoute<void>(
          builder: (_) => PaywallScreen(app: app, source: from),
        ),
      );
    case 'page':
      await openRemotePage(context, app, a.id!, from: from);
    case 'tab':
      Navigator.of(context).popUntil((route) => route.isFirst);
      TabDoor.open?.call(a.id!);
    case 'url':
      await openLink(a.url!);
  }
}
