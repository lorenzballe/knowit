// Writes what the app hands its home-screen widgets, for a few readers in a
// few languages, where the previews can draw them without a phone:
// tool/widget_previews/samples.json. It is the app's own hand-over
// (AppState.homeWidgetData), not a copy of its shape, trimmed to its first
// days so that the file stays small.
//
//   flutter test tool/widget_samples.dart
//   WIDGET_SAMPLES_OUT=some/path.json flutter test tool/widget_samples.dart
//
// The iPhone's previews (tool/widget_previews/Render.swift) and Android's
// (tool/widget_previews/android) draw these. Beside them it writes
// gallery.json: the same few cards in every language of the app, which are
// the pictures an Android phone shows in its widget gallery.

import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/l10n/l10n.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/state/app_state.dart';

/// The mornings each sample keeps after its own day.
const int _kept = 3;

/// The cards of the five in each sample, by id: the bank's longest question
/// and its shortest among them, one hard card, every sort of ground.
List<Pill> _five(bool long) {
  final List<Pill> cards = [
    for (final Pill p in PillBank.cards)
      if (!p.isAboutAPlace && p.question.isNotEmpty) p,
  ];
  int byLength(Pill a, Pill b) => a.question.length != b.question.length
      ? a.question.length.compareTo(b.question.length)
      : a.id.compareTo(b.id);
  final List<Pill> sorted = [...cards]..sort(byLength);
  final Set<String> topics = {};
  // From the given end of the bank, five of five subjects.
  final List<Pill> out = [];
  for (final Pill p in long ? sorted.reversed : sorted.skip(300)) {
    if (out.length < kPillsPerDay && topics.add(p.topic)) out.add(p);
  }
  return out;
}

String _back(DateTime day, int n) =>
    dateKey(DateTime(day.year, day.month, day.day - n));

/// A reader: how many of the five they have read, and what stands behind
/// them.
Future<Map<String, Object?>> _reader({
  required String language,
  required int read,
  required int streak,
  List<Pill>? five,
}) async {
  final DateTime now = DateTime.now();
  final List<Pill> deck = five ?? _dealt!;
  SharedPreferences.setMockInitialValues({
    'knowit.onboarded': true,
    'knowit.name': 'Marco',
    'knowit.topics': ['Psychology', 'Economics', 'Space', 'Food', 'Nature'],
    'knowit.todayDate': dateKey(now),
    'knowit.todayDeckIds': [for (final Pill p in deck) p.id],
    'knowit.todayIndex': read,
    'knowit.streak': streak,
    'knowit.freezes': 1,
    if (streak > 0)
      'knowit.lastCompletionDate': _back(now, read >= deck.length ? 0 : 1),
    'knowit.completedDates': [
      if (read >= deck.length) dateKey(now),
      for (final int n in [1, 2, 3, 5, 6])
        if (streak > 0) _back(now, n),
    ],
  });
  final AppState app = AppState(pushWidget: (_) async {});
  await app.init();
  if (five == null) _dealt = app.todaysDeck;
  final Map<String, Object?> data = app.homeWidgetData(
    words: lookupAppLocalizations(Locale(language)),
  );
  app.dispose();
  // The first days alone: the rest are more of the same.
  final DateTime last = DateTime(now.year, now.month, now.day + _kept);
  return {
    for (final MapEntry<String, Object?> e in data.entries)
      e.key: e.value is Map<String, String>
          ? {
              for (final MapEntry<String, String> d
                  in (e.value! as Map<String, String>).entries)
                if (d.key.compareTo(dateKey(last)) <= 0) d.key: d.value,
            }
          : e.value,
  };
}

/// The five the app deals this reader today, once it has dealt them.
List<Pill>? _dealt;

/// The cards of the gallery, which the iPhone's shows too
/// (ios/AstutWidget/AstutWidget.swift): the day's five, two of them read, and
/// Explore's.
const List<String> _galleryFive = [
  'weird_facts-4',
  'nature-longest-straw',
  'space-gravity-delay',
  'language-irregular-verbs-8',
  'thinking-eyes-dont-tell',
];
const List<String> _galleryExplore = [
  'nature-2',
  'food-yeast-2',
  'space-3',
  'music-piano-1',
];

List<Pill> _cards(List<String> ids) => [
  for (final String id in ids)
    PillBank.cards.firstWhere((Pill p) => p.id == id),
];

/// What the gallery's widgets are drawn from in [language]: today alone.
Future<Map<String, Object?>> _gallery(String language) async {
  final Map<String, Object?> explore = await _reader(
    language: language,
    read: 0,
    streak: 0,
    five: _cards(_galleryExplore),
  );
  final Map<String, Object?> data = await _reader(
    language: language,
    read: 2,
    streak: 12,
    five: _cards(_galleryFive),
  );
  return {
    for (final MapEntry<String, Object?> e in data.entries)
      if (!e.key.contains('head') && e.key != 'shelf') e.key: e.value,
    'shelf': {'${data['date']}': explore['fiveJson']},
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test("the widgets' samples", () async {
    // Dealt first, by the app itself.
    SharedPreferences.setMockInitialValues({
      'knowit.onboarded': true,
      'knowit.topics': ['Psychology', 'Economics', 'Space', 'Food', 'Nature'],
    });
    final AppState app = AppState(pushWidget: (_) async {});
    await app.init();
    _dealt = [
      for (final Pill p in app.todaysDeck)
        if (!p.isAboutAPlace) p,
    ];
    app.dispose();

    final Map<String, Object?> out = {
      'en-new': await _reader(language: 'en', read: 0, streak: 0),
      'en-two': await _reader(language: 'en', read: 2, streak: 12),
      'en-done': await _reader(language: 'en', read: 5, streak: 13),
      'en-long': await _reader(
        language: 'en',
        read: 2,
        streak: 128,
        five: _five(true),
      ),
      'en-short': await _reader(
        language: 'en',
        read: 1,
        streak: 3,
        five: _five(false),
      ),
      'it-two': await _reader(language: 'it', read: 2, streak: 12),
      'it-done': await _reader(language: 'it', read: 5, streak: 13),
      'de-two': await _reader(language: 'de', read: 2, streak: 12),
      'de-done': await _reader(language: 'de', read: 5, streak: 13),
      'ja-two': await _reader(language: 'ja', read: 2, streak: 12),
      'ja-done': await _reader(language: 'ja', read: 5, streak: 13),
      'ru-two': await _reader(language: 'ru', read: 2, streak: 12),
    };
    final File file = File(
      Platform.environment['WIDGET_SAMPLES_OUT'] ??
          'tool/widget_previews/samples.json',
    );
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(
      '${const JsonEncoder.withIndent(' ').convert(out)}\n',
    );
    // ignore: avoid_print
    print('${out.length} samples, ${file.lengthSync() ~/ 1024} KB');

    final File gallery = File('${file.parent.path}/gallery.json');
    gallery.writeAsStringSync(
      '${const JsonEncoder.withIndent(' ').convert({for (final Locale l in AppLocalizations.supportedLocales) l.languageCode: await _gallery(l.languageCode)})}\n',
    );
    // ignore: avoid_print
    print('the gallery, ${gallery.lengthSync() ~/ 1024} KB');
  });
}
