// A story among Today's cards: some days, never more than one of the five,
// one card is a true story whose front is a cover; a tap plays it full
// screen, and played to its end the card is read and the day goes on.
//
// With SHOTS set to a folder, Today with its story card is written there.
//
//   flutter test test/story_day_test.dart
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/daily.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/story_day.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/screens/today_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/explore/story_cover.dart';
import 'package:astuto/widgets/explore/story_player.dart';
import 'package:astuto/widgets/pill_card_stack.dart';

import 'stories_back.dart';

Future<void> _loadFonts() async {
  const faces = {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
  };
  for (final face in faces.entries) {
    final loader = FontLoader(face.key);
    final bytes = await File(face.value).readAsBytes();
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
    await loader.load();
  }
}

List<Pill> get _plain => [
  for (final Pill p in PillBank.cards)
    if (!isStoryCard(p)) p,
];

DateTime _storyDay() {
  var d = DateTime(2026, 12, 1);
  while (!storyDayOn(d)) {
    d = d.add(const Duration(days: 1));
  }
  return d;
}

void main() {
  setUpAll(_loadFonts);
  setUp(() {
    PillBank.adopt(bankWithStories);
    resetCalendar();
  });
  tearDown(PillBank.reset);

  test('a story day comes some days, not every day', () {
    int on = 0;
    for (int i = 0; i < 90; i++) {
      if (storyDayOn(DateTime(2027, 1, 1).add(Duration(days: i)))) on++;
    }
    expect(on, inInclusiveRange(20, 40));
  });

  test('on a story day one card dealt at random becomes a story', () {
    final DateTime day = _storyDay();
    final List<Pill> five = _plain.take(5).toList();
    final Deal deal = Deal(cards: five, own: {five[0].id, five[1].id});
    final Deal told = withDayStory(deal, day);
    expect(told.cards.length, 5);
    expect(told.cards.where(isStoryCard).length, 1);
    final int at = told.cards.indexWhere(isStoryCard);
    // Never one of the reader's own: the last of those dealt at random.
    expect(at, 4);
    expect(told.cards.take(4).map((p) => p.id), five.take(4).map((p) => p.id));
    expect(told.own, deal.own);
    expect(dayStoryId(told.cards), told.cards[at].id);
  });

  test('a story read, or from a subject switched off, is not dealt', () {
    final DateTime day = _storyDay();
    final List<Pill> five = _plain.take(5).toList();
    final Deal deal = Deal(cards: five, own: const {});
    final Set<String> stories = {
      for (final Pill p in PillBank.cards)
        if (isStoryCard(p)) p.id,
    };
    expect(withDayStory(deal, day, exclude: stories).cards, five);
    expect(withDayStory(deal, day, topics: {'no-such-subject'}).cards, five);
    final Pill one = PillBank.cards.firstWhere(isStoryCard);
    final String key = kTopics.entries
        .firstWhere((e) => e.value.name == one.topic)
        .key;
    final Deal only = withDayStory(deal, day, topics: {key});
    expect(only.cards.where(isStoryCard).single.topic, one.topic);
  });

  test('other days, and a deal holding a story already, stand as dealt', () {
    var off = DateTime(2026, 12, 1);
    while (storyDayOn(off)) {
      off = off.add(const Duration(days: 1));
    }
    final List<Pill> five = _plain.take(5).toList();
    final Deal deal = Deal(cards: five, own: const {});
    expect(identical(withDayStory(deal, off), deal), isTrue);
    final Pill story = PillBank.cards.firstWhere(isStoryCard);
    final Deal has = Deal(cards: [story, ...five.take(4)], own: const {});
    expect(identical(withDayStory(has, _storyDay()), has), isTrue);
  });

  test('an Astute+ day, all the reader\'s own, still gets its story', () {
    final List<Pill> five = _plain.take(5).toList();
    final Deal deal = Deal(cards: five, own: {for (final Pill p in five) p.id});
    final Deal told = withDayStory(deal, _storyDay());
    final Pill story = told.cards.singleWhere(isStoryCard);
    expect(told.own, contains(story.id));
    expect(told.own.length, 5);
  });

  test(
    'a day dealt on the phone has at most one story, on story days',
    () async {
      for (int i = 0; i < 6; i++) {
        final DateTime at = DateTime(2026, 12, 1 + i, 9);
        SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
        final AppState app = AppState(clock: () => at);
        await app.init();
        final int n = app.todaysDeck.where(isStoryCard).length;
        expect(n, lessThanOrEqualTo(1));
        if (storyDayOn(at)) expect(n, 1, reason: '$at');
      }
    },
  );

  group('on Today', () {
    Future<AppState> withStory() async {
      SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
      final AppState app = AppState(clock: () => DateTime(2026, 12, 2, 9));
      await app.init();
      final Pill story = PillBank.byId('economics-corruption-2')!;
      app.todaysDeck = [
        story,
        ...app.todaysDeck.where((p) => !isStoryCard(p)).take(4),
      ];
      app.todayIndex = 0;
      return app;
    }

    Future<void> pumpToday(WidgetTester tester, AppState app, Size s) async {
      tester.view.physicalSize = s * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        RepaintBoundary(
          key: const ValueKey('shot'),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: buildAstutoTheme(Brightness.dark),
            home: Scaffold(
              body: SafeArea(child: TodayScreen(app: app)),
            ),
          ),
        ),
      );
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    for (final Size phone in const [Size(375, 667), Size(402, 874)]) {
      testWidgets('the story is a cover; a tap plays it, and played to its '
          'end the card is read (${phone.width.round()} wide)', (tester) async {
        final AppState app = await withStory();
        await pumpToday(tester, app, phone);
        expect(tester.takeException(), isNull);
        expect(find.byType(StoryCover), findsOneWidget);
        final PillCardStack stack = tester.widget(find.byType(PillCardStack));
        expect(stack.storyId, 'economics-corruption-2');

        final String? dir = Platform.environment['SHOTS'];
        if (dir != null) {
          final RenderRepaintBoundary b = tester.renderObject(
            find.byKey(const ValueKey('shot')),
          );
          await tester.runAsync(() async {
            final ui.Image image = await b.toImage(pixelRatio: 2);
            final ByteData? png = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            await Directory(dir).create(recursive: true);
            await File('$dir/today-story-card-${phone.width.round()}.png')
                .writeAsBytes(png!.buffer.asUint8List());
          });
        }

        // A tap plays it.
        await tester.tap(find.byType(StoryCover));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.byType(StoryPlayer), findsOneWidget);
        expect(app.todayIndex, 0);

        // Closed before its end: still the day's card.
        await tester.tap(find.byKey(const ValueKey('story-close')));
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(find.byType(StoryPlayer), findsNothing);
        expect(app.todayIndex, 0);

        // Played to its end, and closed: read, and the day goes on.
        await tester.tap(find.byType(StoryCover));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        final StoryScene s = app.todaysDeck[0].scene! as StoryScene;
        final Size screen = phone;
        for (
          int i = 0;
          i < 12 && find.byKey(const ValueKey('story-end')).evaluate().isEmpty;
          i++
        ) {
          final Finder pick = find.byKey(ValueKey('story-option-${s.answer}'));
          if (pick.evaluate().isNotEmpty) {
            await tester.tap(pick);
            await tester.pump();
            await tester.pump(const Duration(seconds: 1));
          } else {
            await tester.tapAt(
              Offset(screen.width * 0.85, screen.height * 0.3),
            );
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 300));
          }
        }
        expect(find.byKey(const ValueKey('story-end')), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('story-close')));
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(find.byType(StoryPlayer), findsNothing);
        expect(app.todayIndex, 1);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
