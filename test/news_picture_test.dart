// A story on its photograph: the picture is seen above the words, the words
// are read on any picture, and the card makes room for both.
//
//   flutter test test/news_picture_test.dart
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/news_paper.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/models/scenes/news.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/news/news_field.dart';
import 'package:astuto/widgets/news/news_story_page.dart';
import 'package:astuto/widgets/news/news_today_page.dart';

import 'explore/core_harness.dart';

const String _date = '2026-12-31';

Map<String, Object?> _story(
  String id, {
  bool pictured = true,
  String headline =
      'Meta’s AI chief apologises for calling humans ‘stupid’ in leaked audio',
}) => {
  'id': 'news-$_date-$id',
  'topic': 'technology',
  'kind': 'read',
  'difficulty': 'easy',
  'principle': 'none',
  'question': 'Why does an apology follow a leak and not the words?',
  'answer':
      'Because the words cost nothing until they are heard. The recording '
      'left the room, and the apology answers the room outside.',
  'move': 'Ask who heard it, not only who said it.',
  'ask': 'Who was meant to hear this?',
  'keywords': ['apology', 'leak'],
  'era': 'recent',
  'region': 'americas',
  'hook': 'mechanism',
  'mood': 'practical',
  'numeracy': 1,
  'abstraction': 'concrete',
  'shelf_life': 'months',
  'mature': false,
  'language': 'en',
  'figure': 'none',
  'scene': {
    'type': 'news',
    'headline': headline,
    'outlet': 'BBC News',
    'reported': ['BBC News', 'The Guardian', 'DW'],
    'date': _date,
    'panels': [
      {'label': 'What happened', 'text': 'A recording of a meeting got out.'},
      {'label': 'Why', 'text': 'It was made for a few people to hear.'},
      {'label': 'What it means', 'text': 'A leak changes who is spoken to.'},
    ],
    'expires': '2027-01-07',
    'world': false,
    'rank': 0,
    'summary': 'He says the remarks were wrong, and that he was joking.',
    if (pictured)
      'picture': {
        'url': 'https://upload.wikimedia.org/x.jpg',
        'credit': 'Jane Doe',
        'licence': 'CC BY 4.0',
        'page': 'https://commons.wikimedia.org/wiki/File:X.jpg',
      },
  },
  'source': 'BBC News',
  'source_kind': 'news_archive',
};

/// The whitest photograph there is: what is read on it is read on any.
Future<ImageProvider> _white() async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawPaint(Paint()..color = Colors.white);
  final ui.Image image = await recorder.endRecording().toImage(120, 160);
  final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
  return MemoryImage(png!.buffer.asUint8List());
}

Widget _app(
  Widget home, {
  double text = 1,
  Brightness brightness = Brightness.dark,
}) => MaterialApp(
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(text)),
    child: child!,
  ),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: buildAstutoTheme(brightness),
  home: home,
);

double _contrast(Color a, Color b) {
  final double x = a.computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
}

void main() {
  late ImageProvider white;

  setUpAll(() async {
    await loadFonts();
    PillBank.fetch = (url) async => null;
  });

  setUp(() {
    // ignore: invalid_use_of_visible_for_testing_member
    NewsPaper.reset();
    NewsPaper.clock = () => DateTime.utc(2026, 12, 31, 8);
  });

  tearDown(() {
    // ignore: invalid_use_of_visible_for_testing_member
    NewsPaper.reset();
  });

  List<Pill> paper(List<Map<String, Object?>> cards) {
    NewsPaper.adopt(_date, cards);
    return NewsPaper.front();
  }

  /// The photograph in hand before the page that shows it: a test's clock
  /// does not wait for a picture.
  Future<void> photograph(WidgetTester tester) async {
    final NewsPhoto before = NewsField.photo;
    addTearDown(() => NewsField.photo = before);
    await tester.pumpWidget(_app(const SizedBox()));
    await tester.runAsync(() async {
      white = await _white();
      await precacheImage(white, tester.element(find.byType(SizedBox).first));
    });
    NewsField.photo = (_) => white;
  }

  for (final (double height, double text) in const [
    (354, 1.0),
    (350, 1.0),
    (354, 1.35),
    (260, 1.0),
  ]) {
    testWidgets('on a white photograph, $height tall at $text: the picture as '
        'it was taken above the words, every line of them read', (
      tester,
    ) async {
      final Pill story = paper([_story('meta')]).single;
      await photograph(tester);
      await tester.pumpWidget(
        _app(
          Center(
            child: RepaintBoundary(
              key: const ValueKey('card'),
              child: SizedBox(
                width: 330,
                height: height,
                child: NewsRowCard(pill: story, read: false, onTap: () {}),
              ),
            ),
          ),
          text: text,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final Rect card = tester.getRect(find.byKey(const ValueKey('card')));
      final ByteData dots = (await tester.runAsync<ByteData?>(() async {
        final RenderRepaintBoundary at = tester.renderObject(
          find.byKey(const ValueKey('card')),
        );
        final ui.Image image = await at.toImage();
        return image.toByteData();
      }))!;
      // The card's own colour at a height of the page, clear of the words:
      // by its left edge.
      Color at(double y) {
        final int i = ((y - card.top).round() * card.width.round() + 6) * 4;
        return Color.fromARGB(
          255,
          dots.getUint8(i),
          dots.getUint8(i + 1),
          dots.getUint8(i + 2),
        );
      }

      final Rect words = tester.getRect(
        find
            .descendant(
              of: find.byType(NewsFoot),
              matching: find.byType(Column),
            )
            .first,
      );
      // The picture has the upper part of the card, and the words begin
      // before it ends: no band of nothing between them.
      final Rect picture = tester.getRect(find.byType(Image));
      expect(picture.top, card.top);
      expect(picture.width, card.width);
      expect(
        picture.height,
        closeTo(card.height * NewsField.kTall.value / 100, 0.5),
      );
      expect(picture.bottom, greaterThan(words.top));
      final double clear = words.top - NewsField.kFade.value;
      if (clear - card.top > 110) {
        expect(
          at(clear - 6).computeLuminance(),
          greaterThan(0.95),
          reason: 'the photograph is as it was taken above the words',
        );
      }
      // Every line but the play button's mark, dark on its own white disc.
      final Set<Element> marks = find
          .descendant(
            of: find.byType(NewsPlay),
            matching: find.byType(RichText),
          )
          .evaluate()
          .toSet();
      final List<Element> lines = [
        for (final Element e
            in find
                .descendant(
                  of: find.byType(NewsFoot),
                  matching: find.byType(RichText),
                )
                .evaluate())
          if (!marks.contains(e)) e,
      ];
      expect(
        lines,
        hasLength(3),
        reason: 'how old, the headline, a line of it',
      );
      for (final Element e in lines) {
        final RenderBox box = e.renderObject! as RenderBox;
        final Color ink = (e.widget as RichText).text.style!.color!;
        final double top = box.localToGlobal(Offset.zero).dy;
        expect(
          _contrast(ink, at(top + 1)),
          greaterThanOrEqualTo(4.5),
          reason: (e.widget as RichText).text.toPlainText(),
        );
      }
      final Finder name = find.textContaining('TECHNOLOGY');
      expect(
        _contrast(Colors.white, at(tester.getCenter(name).dy)),
        greaterThanOrEqualTo(3),
        reason: 'the subject\'s name at the top',
      );
    });
  }

  testWidgets('a card is as much taller as its photograph asks, in a row and '
      'alone; one without stands as it did', (tester) async {
    await photograph(tester);
    Future<double> tall(Map<String, Object?> card) async {
      // ignore: invalid_use_of_visible_for_testing_member
      NewsPaper.reset();
      final List<Pill> stories = paper([card]);
      await tester.pumpWidget(_app(const SizedBox()));
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: ListView(
              children: [
                NewsCarousel(
                  stories: stories,
                  isRead: (_) => false,
                  onOpen: (_) {},
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byType(NewsRowCard)).height;
    }

    final double plain = await tall(_story('plain', pictured: false));
    final double pictured = await tall(_story('meta'));
    expect(pictured - plain, NewsField.kLift.value);
    expect(find.byType(NewsFoot), findsOneWidget);

    // The page of all the news: the lead, and a subject's own story.
    Future<double> onPage(bool withPicture) async {
      // ignore: invalid_use_of_visible_for_testing_member
      NewsPaper.reset();
      paper([_story('meta', pictured: withPicture)]);
      await tester.pumpWidget(_app(const SizedBox()));
      await tester.pumpWidget(
        _app(NewsDeskPage(desk: 'Technology', isRead: (_) => false)),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byType(NewsRowCard).first).height;
    }

    expect(await onPage(true) - await onPage(false), NewsField.kLift.value);
  });

  testWidgets('the paper can say which part of a photograph is kept, on the '
      'card and on the page', (tester) async {
    await photograph(tester);
    for (final (Object? at, double card, double page) in [
      (null, -1.0, NewsStoryPicture.kAt.value / 50 - 1),
      (45, -0.1, -0.1),
      (100, 1.0, 1.0),
      (140, -1.0, NewsStoryPicture.kAt.value / 50 - 1),
      ('low', -1.0, NewsStoryPicture.kAt.value / 50 - 1),
    ]) {
      // ignore: invalid_use_of_visible_for_testing_member
      NewsPaper.reset();
      final Map<String, Object?> told = _story('meta');
      final Map<String, Object?> scene = told['scene']! as Map<String, Object?>;
      scene['picture'] = <String, Object?>{
        ...(scene['picture']! as Map<String, Object?>),
        'at': at,
      };
      final Pill story = paper([told]).single;
      Future<double> kept(Widget what) async {
        await tester.pumpWidget(_app(const SizedBox()));
        await tester.pumpWidget(_app(Material(child: Center(child: what))));
        await tester.pumpAndSettle();
        final Image shot = tester.widget(find.byType(Image));
        return (shot.alignment as Alignment).y;
      }

      expect(
        await kept(
          SizedBox(
            width: 330,
            height: 354,
            child: NewsRowCard(pill: story, read: false, onTap: () {}),
          ),
        ),
        closeTo(card, 0.001),
        reason: 'the card, at $at',
      );
      expect(
        await kept(NewsStoryPicture(pill: story)),
        closeTo(page, 0.001),
        reason: 'the page, at $at',
      );
    }
  });

  for (final Brightness paperOrNight in Brightness.values) {
    testWidgets('the world has no colour of its own: its dot is the ink of its '
        'name, on a photograph and off it, ${paperOrNight.name}', (
      tester,
    ) async {
      await photograph(tester);
      for (final bool pictured in const [true, false]) {
        // ignore: invalid_use_of_visible_for_testing_member
        NewsPaper.reset();
        final Pill story = paper([
          {..._story('cuba', pictured: pictured), 'topic': NewsPaper.worldDesk},
        ]).single;
        await tester.pumpWidget(_app(const SizedBox()));
        await tester.pumpWidget(
          _app(
            Center(
              child: SizedBox(
                width: 330,
                height: 354,
                child: NewsRowCard(pill: story, read: false, onTap: () {}),
              ),
            ),
            brightness: paperOrNight,
          ),
        );
        await tester.pumpAndSettle();
        final Finder tag = find.byType(NewsDeskTag);
        final Container dot = tester.widget(
          find.descendant(of: tag, matching: find.byType(Container)),
        );
        final Text name = tester.widget(
          find.descendant(of: tag, matching: find.byType(Text)),
        );
        expect((dot.decoration! as BoxDecoration).color, name.style!.color);
        expect(
          name.style!.color!.computeLuminance(),
          pictured || paperOrNight == Brightness.dark
              ? greaterThan(0.8)
              : lessThan(0.1),
        );
      }
    });
  }

  testWidgets("the story's page keeps the head of a tall photograph and its "
      'title whole, no word of it alone; a fall wears a minus', (tester) async {
    final Map<String, Object?> told = _story('meta');
    final Map<String, Object?> scene = told['scene']! as Map<String, Object?>;
    final List<Map<String, Object?>> panels = (scene['panels']! as List)
        .cast<Map<String, Object?>>();
    for (final (String said, String shown) in const [
      ('-3%', '−3%'),
      (r'-$40bn', r'−$40bn'),
      ('3-1', '3-1'),
      ('41%', '41%'),
    ]) {
      final Pill p = paper([
        {
          ...told,
          'scene': {
            ...scene,
            'panels': [
              {...panels.first, 'figure': said},
              ...panels.skip(1),
            ],
          },
        },
      ]).single;
      expect((p.scene! as NewsScene).panels.first.figure, shown);
    }

    final Pill story = paper([told]).single;
    await photograph(tester);
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(NewsStoryPage(pill: story)));
    await tester.pumpAndSettle();
    final Image picture = tester.widget(
      find.byKey(ValueKey('news-picture-${story.id}')),
    );
    expect((picture.alignment as Alignment).y, lessThan(-0.7));

    final Finder title = find.descendant(
      of: find.byType(NewsStoryPage),
      matching: find.text((story.scene! as NewsScene).headline),
    );
    final RenderParagraph lines = tester.renderObject(
      find.descendant(of: title, matching: find.byType(RichText)),
    );
    expect(lines.didExceedMaxLines, isFalse);
    final List<ui.TextBox> last = lines.getBoxesForSelection(
      TextSelection(
        baseOffset: lines.text.toPlainText().lastIndexOf(' ') - 1,
        extentOffset: lines.text.toPlainText().length,
      ),
    );
    expect(
      last.map((b) => b.top.round()).toSet(),
      hasLength(1),
      reason: 'the last word stands beside another',
    );
  });
}
