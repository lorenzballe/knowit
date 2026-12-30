/// What a page of ours can ask the app for (`Astute.get` and `Astute.say`,
/// docs/cards/kit/astute-bridge.js), so that a whole screen can be made on the
/// server and still be about this reader:
///
///   get('cards', {of, subject, count, from})
///       their cards, the newest first: `of` is `saved`, `liked`, `read`,
///       `back` (due again) or `new` (not read yet, the best first), of one
///       `subject` or of all. Each is `{id, subject, colour, onColour,
///       question, answer, read, saved, liked}`, the answer only of one they
///       have read; `Astute.go('card', id)` opens it.
///   get('subjects')
///       the subjects in the app's order: `{id, name, colour, onColour, mark,
///       mine, read}`, the mark as a path on a grid of 24.
///   say(id, answer), get('others', {id})
///       what everybody else said to one of the page's own questions
///       (`asks`, remote/pages/<id>/page.json), after counting this reader
///       once: `{n, at: [how many at each answer], enough}`.
///
/// Nothing that says who the reader is, and nothing leaves the phone but the
/// count of an answer.
library;

import 'dart:async';

import '../data/pill_bank.dart';
import '../data/subject_icons.dart';
import '../data/topics.dart';
import '../l10n/app_localizations.dart';
import '../models/pill.dart';
import '../state/app_state.dart';
import '../sync/daily_says.dart';
import '../widgets/web/page_messages.dart';
import 'remote_pages.dart';

/// The most cards one question is answered with.
const int kPageCards = 60;

/// Answers [ask], from [page] where it is one of the document's.
Future<void> answerPage(
  AppState app,
  AppLocalizations l10n,
  PageAsks ask, {
  RemotePage? page,
}) async {
  final Object? value;
  try {
    value = switch (ask.what) {
      'cards' => _cards(app, ask.of),
      'subjects' => _subjects(app, l10n),
      'others' when page != null => await _others(app, page, ask.of),
      _ => null,
    };
  } catch (_) {
    ask.reply?.call(null);
    return;
  }
  ask.reply?.call(value);
}

String _hex(int argb) =>
    '#${(argb & 0xffffff).toRadixString(16).padLeft(6, '0')}';

List<Map<String, Object?>> _cards(AppState app, Map<Object?, Object?> of) {
  int whole(Object? n, int none) => n is num && n.isFinite ? n.round() : none;
  final Object? subject = of['subject'];
  final int from = whole(of['from'], 0).clamp(0, 100000);
  final int count = whole(of['count'], 20).clamp(1, kPageCards);
  Iterable<Pill> named(Iterable<String> ids) =>
      ids.map(PillBank.byId).nonNulls;
  Iterable<Pill> all = switch (of['of']) {
    'saved' => named(app.savedIds),
    'liked' => named(app.likedIds),
    'back' => app.dueReviews,
    'new' => _best(PillBank.live.where((p) => !app.seenIds.contains(p.id))),
    _ => named(app.seenIds.toList().reversed),
  };
  if (subject is String) {
    all = all.where((p) => topicKeyForName(p.topic) == subject);
  }
  return [
    for (final Pill p in all.skip(from).take(count))
      if (kTopics[topicKeyForName(p.topic)] case final TopicStyle style)
        {
          'id': p.id,
          'subject': topicKeyForName(p.topic),
          'colour': _hex(style.color.toARGB32()),
          'onColour': _hex(style.ink.toARGB32()),
          'question': p.question,
          if (app.seenIds.contains(p.id)) 'answer': p.answer,
          'read': app.seenIds.contains(p.id),
          'saved': app.savedIds.contains(p.id),
          'liked': app.likedIds.contains(p.id),
        },
  ];
}

/// [cards] with the ones the owner chose first, each lot as the bank has it.
List<Pill> _best(Iterable<Pill> cards) {
  final Map<int, List<Pill>> by = {};
  for (final Pill p in cards) {
    (by[p.pick] ??= []).add(p);
  }
  final List<int> order = by.keys.toList()..sort((a, b) => b.compareTo(a));
  return [for (final int pick in order) ...by[pick]!];
}

List<Map<String, Object?>> _subjects(AppState app, AppLocalizations l10n) {
  final Map<String, int> read = {};
  for (final String id in app.seenIds) {
    if (PillBank.byId(id)?.topic case final String name) {
      if (topicKeyForName(name) case final String key) {
        read[key] = (read[key] ?? 0) + 1;
      }
    }
  }
  return [
    for (final String key in kTopicOrder)
      if (kTopics[key] case final TopicStyle style)
        {
          'id': key,
          'name': l10n.subjectName(key),
          'colour': _hex(style.color.toARGB32()),
          'onColour': _hex(style.ink.toARGB32()),
          'mark': kSubjectIcons[style.name] ?? '',
          'mine': app.pickedTopics.contains(key),
          'read': read[key] ?? 0,
        },
  ];
}

/// The name one of a page's questions is counted under, as a question with a
/// few answers: the server's, letter for letter (functions/src/says.ts).
String pageAskName(String page, String ask) => 'page-$page-$ask';

Future<Map<String, Object?>?> _others(
  AppState app,
  RemotePage page,
  Map<Object?, Object?> of,
) async {
  final Object? id = of['id'], answer = of['answer'];
  final int? many = page.asks[id];
  if (many == null || !kDailyOthers.on(app.remoteHere)) return null;
  final String name = pageAskName(page.id, id! as String);
  if (answer is num && answer >= 0 && answer < many) {
    await DailySays.say('poll', name, answer.round());
  } else {
    await DailySays.want('poll', name);
  }
  final SayCounts? said = DailySays.others(DailySays.keyOf('poll', name));
  if (said == null) return null;
  return {
    'n': said.n,
    'at': [for (int i = 0; i < many; i++) said.at[i] ?? 0],
    'enough': said.n >= kDailyOthersMin.value,
  };
}
