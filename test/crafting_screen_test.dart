// The light round the edge between the last question and the first card
// (lib/screens/crafting_screen.dart): it lets go once and by itself, a tap
// lets go of it early, motion off makes it a still light and a short wait,
// and the server can leave it out.
//
//   flutter test test/crafting_screen_test.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/topics.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/crafting_screen.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/balanced_text.dart';
import 'package:astuto/widgets/magic_edge.dart';
import 'package:astuto/widgets/subject_icon.dart';

int _docs = 0;

void _set(Map<String, Object> tunables) => Remote.adopt(
  RemoteConfig.parse(
    jsonEncode({
      'schema': 1,
      'hash': 'crafting-${_docs++}',
      'app': {'tunables': tunables},
      'strings': <String, Object?>{},
      'explore': null,
      'looks': null,
    }),
  ),
);

Future<void> _open(
  WidgetTester tester, {
  required VoidCallback onDone,
  Locale lang = const Locale('en'),
  Brightness light = Brightness.dark,
  bool still = false,
  double text = 1,
  List<String> subjects = const [],
}) => tester.pumpWidget(
  MaterialApp(
    locale: lang,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: buildAstutoTheme(light),
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: still,
          textScaler: TextScaler.linear(text),
        ),
        child: CraftingScreen(onDone: onDone, subjects: subjects),
      ),
    ),
  ),
);

Future<void> _run(WidgetTester tester, int ms) async {
  for (int at = 0; at < ms; at += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  setUp(Remote.reset);
  tearDown(Remote.reset);

  testWidgets('one line, and the light lets go once, by itself', (
    tester,
  ) async {
    int done = 0;
    await _open(tester, onDone: () => done++);
    await _run(tester, 1500);
    expect(
      tester.widget<BalancedText>(find.byType(BalancedText)).text,
      'Choosing your first five\u2026',
    );
    expect(done, 0);
    await _run(tester, 1700);
    expect(done, 0);
    await _run(tester, 400);
    expect(done, 1);
    await _run(tester, 2000);
    expect(done, 1);
  });

  testWidgets('a tap lets go of it early, and only once', (tester) async {
    int done = 0;
    await _open(tester, onDone: () => done++);
    await _run(tester, 300);
    await tester.tap(find.byType(CraftingScreen));
    await _run(tester, 200);
    expect(done, 0);
    await tester.tap(find.byType(CraftingScreen));
    await _run(tester, 400);
    expect(done, 1);
  });

  testWidgets('with motion off: a still light, and a short wait', (
    tester,
  ) async {
    int done = 0;
    await _open(tester, onDone: () => done++, still: true);
    await _run(tester, 500);
    final CraftingLight light = tester.widget(find.byType(CraftingLight));
    final MagicEdgeFrame a = light.frame(0.3, paper: false, corner: 55);
    final MagicEdgeFrame b = light.frame(0.6, paper: false, corner: 55);
    expect(a.seconds, b.seconds);
    expect(a.ring, 1);
    expect(a.wave, 0);
    await _run(tester, 1000);
    expect(done, 1);
  });

  test('the server sets its length and its thickness, and leaves it out '
      'with 0', () {
    expect(CraftingScreen.on, isTrue);
    expect(CraftingScreen.kMs.value, 3400);
    _set({'onboarding.magicMs': 0});
    expect(CraftingScreen.on, isFalse);
    _set({'onboarding.magicMs': 2000, 'onboarding.magicThick': 150});
    expect(CraftingScreen.on, isTrue);
    expect(CraftingScreen.kMs.value, 2000);
    expect(CraftingScreen.kThick.value, 150);
  });

  testWidgets('under the line the subjects just picked, each lit in its own '
      'colour as the light comes to it', (tester) async {
    await _open(
      tester,
      onDone: () {},
      subjects: ['history', 'space', 'psychology', 'nobody'],
    );
    List<(String, Color)> marks() => [
      for (final e in find.byType(SubjectIcon).evaluate())
        if (e.widget case final SubjectIcon i) (i.subject, i.ink),
    ];
    // In the order the rainbow comes to them, from Space's blue.
    expect([for (final m in marks()) m.$1], ['Space', 'Psychology', 'History']);
    Set<String> lit() => {
      for (final (String name, Color ink) in marks())
        if (kTopics.values.any((t) => t.name == name && t.color == ink)) name,
    };
    expect(lit(), isEmpty);
    await _run(tester, 800);
    expect(lit(), {'Space'});
    await _run(tester, 1700);
    expect(lit(), {'Space', 'Psychology', 'History'});
    await tester.pumpWidget(const SizedBox());

    _set({'onboarding.magicSubjects': 0});
    await _open(tester, onDone: () {}, subjects: ['history', 'space']);
    expect(find.byType(SubjectIcon), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  test('the whole edge is one colour at a time, and goes once round the '
      'rainbow', () {
    const CraftingLight light = CraftingLight(
      at: kAlwaysDismissedAnimation,
      seconds: 3.4,
    );
    final MagicEdgeFrame a = light.frame(0.3, paper: false, corner: 55);
    expect(a.look, MagicEdgeLook.turning);
    expect(CraftingLight.hueAt(0.84) - CraftingLight.hueAt(0.08), 1);
    expect(light.frame(0.6, paper: false, corner: 55).hue, greaterThan(a.hue));
    // Every subject's colour is met on the way, Thinking's paper last.
    for (final TopicStyle t in kTopics.values) {
      expect(CraftingLight.wayTo(t.color), inInclusiveRange(0, 1));
    }
    expect(CraftingLight.wayTo(kTopics['space']!.color), 0);
    expect(CraftingLight.wayTo(kTopics['thinking']!.color), 1);
    _set({'onboarding.magicLook': 0});
    expect(light.frame(0.3, paper: false, corner: 55).look, MagicEdgeLook.blue);
  });

  test('it opens as it closes: on black, on the app\'s own ground, with no '
      'light left on either', () {
    const CraftingLight light = CraftingLight(
      at: kAlwaysDismissedAnimation,
      seconds: 3.4,
    );
    for (final bool paper in [true, false]) {
      final MagicEdgeFrame first = light.frame(0, paper: paper, corner: 55);
      expect([first.ring, first.wave, first.flood], [0, 0, 0]);
      final MagicEdgeFrame last = light.frame(1, paper: paper, corner: 55);
      expect(last.open, 1);
      expect(last.wave, 0);
      expect(last.flood, paper ? 1 : 0);
      // And whole in between.
      final MagicEdgeFrame mid = light.frame(0.7, paper: paper, corner: 55);
      expect(mid.ring, 1);
      expect(mid.open, 0);
    }
  });

  testWidgets('the line stands in every language on the smallest phone, with '
      'the text large', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final Locale lang in AppLocalizations.supportedLocales) {
      for (final double text in [1, 2]) {
        await _open(
          tester,
          onDone: () {},
          lang: lang,
          text: text,
          subjects: kTopicOrder,
        );
        await _run(tester, 1200);
        expect(tester.takeException(), isNull, reason: '$lang at $text');
        for (final Element mark in find.byType(SubjectIcon).evaluate()) {
          final Rect r = tester.getRect(find.byWidget(mark.widget));
          expect(r.left, greaterThanOrEqualTo(0));
          expect(r.right, lessThanOrEqualTo(320));
          expect(r.bottom, lessThanOrEqualTo(568), reason: '$lang at $text');
        }
        final Rect line = tester.getRect(find.byType(BalancedText));
        expect(line.left, greaterThanOrEqualTo(0));
        expect(line.right, lessThanOrEqualTo(320));
        expect(line.top, greaterThanOrEqualTo(0), reason: '$lang at $text');
        expect(line.bottom, lessThanOrEqualTo(568));
        await tester.pumpWidget(const SizedBox());
      }
    }
  });
}
