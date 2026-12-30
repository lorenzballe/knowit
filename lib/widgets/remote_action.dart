/// What the server can have opened (lib/remote/remote_messages.dart,
/// [MessageAction]): the one list of doors behind a message's button, a tap
/// on a page of ours in Explore, and whatever such a page asks for itself.
library;

import 'package:flutter/material.dart';

import '../courses/courses.dart';
import '../courses/courses_screen.dart';
import '../data/books.dart';
import '../data/pill_bank.dart';
import '../data/topics.dart';
import '../explore/blocks/core/books_block.dart' show openBookPage;
import '../legal.dart';
import '../paths/path_rows.dart' show EveryPathScreen, openPathPage;
import '../paths/paths.dart';
import '../remote/remote_messages.dart';
import '../remote/remote_pages.dart';
import '../screens/deck_viewer_screen.dart';
import '../screens/journey_screen.dart' show openJourney;
import '../screens/paywall_screen.dart';
import '../screens/reader_library_screen.dart';
import '../screens/remote_page_screen.dart';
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
  'book' => _book(app, action.id!) != null,
  'course' => kCourses.any((c) => c.id == action.id),
  'subject' => kTopics.containsKey(action.id),
  'path' => pathById(action.id!) != null,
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
    case 'book':
      await openBookPage(context, app, _book(app, a.id!)!, from: from);
    case 'course':
      openCourse(context, kCourses.firstWhere((c) => c.id == a.id));
    case 'courses':
      openCourses(context, subject: a.id);
    case 'subject':
      await SubjectHomeScreen.open(context, app, a.id!, from: from);
    case 'path':
      await openPathPage(context, app, pathById(a.id!)!, from: from);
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
