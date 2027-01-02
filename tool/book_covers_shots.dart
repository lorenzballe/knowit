// Photographs the books' covers from the server (lib/remote/remote_books.dart),
// for the owner: the library's grid and the reader's own library, before
// (the build without the server's books: the two books with no cover drawn
// by the app) and after (their covers from remote/books/), on a 402 by 874
// phone and a 375 by 667 one, at night and on paper; and the worked example
// of a whole new book from the server (remote/examples/books-new-book/) on
// the books' shelf, in the library, on its page and in the player.
//
//   SHOTS=/some/folder flutter test tool/book_covers_shots.dart --update-goldens
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show debugDisableShadows;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/books/book_player.dart';
import 'package:astuto/books/book_player_view.dart';
import 'package:astuto/data/book_summaries.dart';
import 'package:astuto/data/books.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart' show dateKey;
import 'package:astuto/explore/blocks/core/books_block.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/listen/listen_audio.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/remote/remote_books.dart';
import 'package:astuto/screens/reader_library_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/book_audio_client.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/web/card_thumb.dart';
import 'package:astuto/widgets/web/thumb_store.dart';
import 'package:crypto/crypto.dart';

import '../test/explore/core_harness.dart';
import '../test/listen/silent_audio.dart';

const String _new = 'on-the-origin-of-species';
const String _example = 'remote/examples/books-new-book/$_new';

/// A cover of the bank's own, from the folder the site serves it from.
final Map<String, ImageProvider> _pictures = {};
ImageProvider _picture(Uri url) {
  final List<String> path = url.pathSegments;
  final String rel = path.sublist(path.indexOf('cards') + 1).join('/');
  return _pictures.putIfAbsent(rel, () {
    final File file = File('web/cards/$rel');
    return MemoryImage(
      file.existsSync() ? file.readAsBytesSync() : Uint8List(0),
    );
  });
}

/// The remote document as the build has it, with or without its books, and
/// with the worked example added.
void _document({required bool books, bool example = false}) {
  final Map<String, Object?> doc = {
    'schema': 1,
    'hash': 'covers-$books-$example',
    'app': {
      'flags': {'bookAudio': true},
    },
  };
  final Object? own = Remote.embedded['books'];
  final List<Object?> list = [
    if (books && own is Map) ...(own['books'] as List),
    if (example) _exampleEntry(),
  ];
  doc['books'] = list.isEmpty ? null : {'books': list};
  Remote.adopt(RemoteConfig.parse(jsonEncode(doc)));
}

String _v(List<int> b) => sha256.convert(b).toString().substring(0, 12);

final Map<String, Uint8List> _site = {};

/// The example as the bundler publishes it, its files on [_site].
Map<String, Object?> _exampleEntry() {
  final Map<String, Object?> book = Map<String, Object?>.from(
    jsonDecode(File('$_example/book.json').readAsStringSync()) as Map,
  );
  String put(String name, List<int> bytes) {
    _site[name] = Uint8List.fromList(bytes);
    return 'remote/books/$name?v=${_v(bytes)}';
  }

  final List<int> cover = File('$_example/cover.jpg').readAsBytesSync();
  final Map<String, Object?> summary = Map<String, Object?>.from(
    jsonDecode(File('$_example/summary.json').readAsStringSync()) as Map,
  )..remove('written');
  final List<int> text = utf8.encode(jsonEncode({'format': 1, ...summary}));
  return {
    ...book,
    'cover': {
      ...(book['cover']! as Map),
      'file': put('$_new-cover.jpg', cover),
      'bytes': cover.length,
    },
    'summary': {
      'file': put('summaries/$_new.json', text),
      'bytes': text.length,
      'minutes': 14,
      'parts': (summary['parts']! as List).length,
      'words': 2090,
    },
    // As if each part had been recorded (audio/part-N.mp3): the server's
    // voice reads only the bank's books, so a new book is heard from its
    // own recordings. The player plays silence here.
    'audio': [
      for (int n = 1; n <= (summary['parts']! as List).length; n++)
        () {
          final List<int> mp3 = [0x49, 0x44, 0x33, ...List.filled(5000, n)];
          return {'file': put('audio/$_new-$n.mp3', mp3), 'bytes': mp3.length};
        }(),
    ],
    'cards': [
      for (int n = 1; n <= 5; n++)
        {
          ...Map<String, Object?>.from(
            jsonDecode(File('$_example/cards/$n.json').readAsStringSync())
                as Map,
          ),
          'topic': 'nature',
          'book': {
            'id': _new,
            'title': book['title'],
            'author': book['author'],
            'year': book['year'],
            'part': n,
            'badge': book['badge'],
          },
        },
    ],
  };
}

Future<void> _settle(WidgetTester tester, [int frames = 10]) async {
  for (int f = 0; f < frames; f++) {
    await tester.pump(const Duration(milliseconds: 90));
  }
}

/// Every picture on screen, decoded before the photograph, in real time.
Future<void> _decodeShown(WidgetTester tester) async {
  for (int round = 0; round < 2; round++) {
    final Set<ImageProvider> shown = {
      for (final Image image in tester.widgetList<Image>(find.byType(Image)))
        image.image,
    };
    if (shown.isEmpty) return;
    final BuildContext context = tester.element(
      find.byType(MaterialApp).first,
    );
    await tester.runAsync(() async {
      for (final ImageProvider p in shown) {
        await precacheImage(
          p,
          context,
          onError: (_, _) {},
        ).timeout(const Duration(seconds: 10), onTimeout: () {});
      }
    });
    await _settle(tester, 5);
  }
}

typedef _Phone = ({String name, Size size, double top, double bottom});

const List<_Phone> _phones = [
  (name: '402', size: Size(402, 874), top: 62, bottom: 34),
  (name: '375', size: Size(375, 667), top: 20, bottom: 0),
];

void _phone(WidgetTester tester, _Phone phone) {
  const double ratio = 3;
  tester.view.physicalSize = phone.size * ratio;
  tester.view.devicePixelRatio = ratio;
  final FakeViewPadding padding = FakeViewPadding(
    top: phone.top * ratio,
    bottom: phone.bottom * ratio,
  );
  tester.view.padding = padding;
  tester.view.viewPadding = padding;
}

void main() {
  final String out =
      Platform.environment['SHOTS'] ?? '/tmp/book_covers';
  late SilentListenAudio audio;

  setUpAll(() async {
    await loadFonts();
    final String home = Platform.environment['HOME'] ?? '/root';
    final File cup = File(
      '$home/.pub-cache/hosted/pub.dev/cupertino_icons-1.0.9/assets/CupertinoIcons.ttf',
    );
    if (cup.existsSync()) {
      final FontLoader l = FontLoader('packages/cupertino_icons/CupertinoIcons')
        ..addFont(Future.value(ByteData.sublistView(cup.readAsBytesSync())));
      await l.load();
    }
    final File icons = File(
      '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
    if (icons.existsSync()) {
      final FontLoader l = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
      await l.load();
    }
    CardThumb.image = _picture;
  });

  setUp(() {
    audio = SilentListenAudio();
    ListenAudio.make = () => audio;
    // ignore: invalid_use_of_visible_for_testing_member
    BookAudioClient.resetForTest();
    BookAudioClient.reachable = () => true;
    BookAudioClient.call = (book, part, {required date, required tz}) async =>
        BookAudioClip(url: Uri.parse('https://clips.test/$book-$part.mp3'));
    // ignore: invalid_use_of_visible_for_testing_member
    BookPlayerRoom.reset();
  });

  tearDown(() async {
    await BookPlayer.stopAll();
    ListenAudio.make = JustAudioListen.new;
    // ignore: invalid_use_of_visible_for_testing_member
    Remote.reset();
  });

  Widget frame(AppState app, Widget home, Brightness brightness) =>
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(brightness),
        debugShowCheckedModeBanner: false,
        navigatorKey: BookPlayerRoom.navigator,
        navigatorObservers: [BookPlayerRoom.routes],
        builder: (context, child) =>
            BookPlayerHost(app: app, child: child ?? const SizedBox.shrink()),
        home: home,
      );

  Future<void> take(WidgetTester tester, String name) async {
    await _decodeShown(tester);
    await expectLater(
      find.byType(MaterialApp).first,
      matchesGoldenFile('$out/$name.png'),
    );
  }

  /// Brings the cover of [title] into view in the library's grid.
  Future<void> scrollTo(WidgetTester tester, String title) async {
    final Finder cover = find.bySemanticsLabel(RegExp('^${RegExp.escape(title)},'));
    final Finder list = find.byType(Scrollable).first;
    for (int i = 0; i < 60 && cover.evaluate().isEmpty; i++) {
      await tester.drag(list, const Offset(0, -260));
      await tester.pump(const Duration(milliseconds: 120));
    }
    if (cover.evaluate().isNotEmpty) {
      final Rect r = tester.getRect(cover.first);
      final double h = tester.view.physicalSize.height / 3;
      await tester.drag(list, Offset(0, (h * 0.42) - r.center.dy));
    }
    await _settle(tester, 8);
  }

  for (final _Phone phone in _phones) {
    for (final Brightness b in Brightness.values) {
      final String look = b == Brightness.dark ? 'dark' : 'light';
      for (final bool after in [false, true]) {
        final String when = after ? 'after' : 'before';
        testWidgets('grid and library, ${phone.name} $look $when', (
          tester,
        ) async {
          _phone(tester, phone);
          addTearDown(tester.view.reset);
          final AppState app = await readyApp({
            'knowit.bookListIds': [
              'rich-dad-poor-dad',
              'the-little-book-of-common-sense-investing',
              'sapiens',
              'nudge',
            ],
          });
          _document(books: after);
          await tester.pumpWidget(frame(app, LibraryScreen(app: app), b));
          await _settle(tester);
          await scrollTo(tester, 'Rich Dad Poor Dad');
          await take(tester, 'grid-${phone.name}-$look-$when');
          await tester.pumpWidget(
            frame(app, ReaderLibraryScreen(app: app), b),
          );
          await _settle(tester);
          await tester.tap(find.text('My list'));
          await _settle(tester, 12);
          await take(tester, 'library-${phone.name}-$look-$when');
        });
      }
    }
  }

  // The covers that are ours (tool/books/covers/drawn.cjs), on their page.
  for (final String id in const [
    'sapiens',
    'thinking-fast-and-slow',
    'atomic-habits',
  ]) {
    testWidgets('drawn: $id', (tester) async {
      _phone(tester, _phones.first);
      addTearDown(tester.view.reset);
      final AppState app = await readyApp({});
      _document(books: true);
      final CardBook book = booksOf(PillBank.live, today: app.today).firstWhere((b) => b.id == id);
      await tester.pumpWidget(
        frame(app, BookScreen(app: app, book: book), Brightness.dark),
      );
      await _settle(tester);
      await take(tester, 'drawn-$id');
    });
  }

  for (final Brightness b in Brightness.values) {
    final String look = b == Brightness.dark ? 'dark' : 'light';
    testWidgets('the example book from the server, $look', (tester) async {
      const _Phone phone = (
        name: '402',
        size: Size(402, 874),
        top: 62,
        bottom: 34,
      );
      _phone(tester, phone);
      addTearDown(tester.view.reset);
      debugDisableShadows = false;
      addTearDown(() => debugDisableShadows = true);
      final AppState app = await readyApp();
      // ignore: invalid_use_of_visible_for_testing_member
      RemoteBooks.store = MemoryThumbStore();
      RemoteBooks.download = (url) async =>
          _site[url.path.replaceFirst('/cards/remote/books/', '')]!;
      _document(books: true, example: true);
      RemoteBooks.edits();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      final CardBook book = booksOf(
        PillBank.live,
        today: app.today,
      ).firstWhere((x) => x.id == _new);

      // On the books' shelf of Explore, where the server placed it.
      final List<ExploreSection> sections = sectionsOf([
        {
          'id': 'books',
          'block': 'books',
          'title': {'en': 'Books in pills'},
          'subtitle': {
            'en': 'The big ideas of great books, five cards a book.',
          },
        },
      ]);
      await pumpSections(
        tester,
        CoreHost(app, language: 'en'),
        sections,
        size: const Size(402, 520),
        paper: b == Brightness.light,
        locale: const Locale('en'),
      );
      await _settle(tester);
      await _decodeShown(tester);
      await expectLater(
        find.byType(Scaffold).first,
        matchesGoldenFile('$out/example-shelf-$look.png'),
      );
      _phone(tester, phone);

      // In the library's grid.
      await tester.pumpWidget(frame(app, LibraryScreen(app: app), b));
      await _settle(tester);
      await take(tester, 'example-grid-$look');

      // Its page.
      await tester.pumpWidget(frame(app, BookScreen(app: app, book: book), b));
      await _settle(tester);
      await take(tester, 'example-page-$look');

      // And the player.
      final BookPlayer player = BookPlayer(
        book: book,
        summary: BookSummaries.instance.inHand(PillBank.summaryOf(_new)!)!,
        date: dateKey(app.today),
        tz: 60,
        whole: true,
        shelf: app.summaries,
      );
      await BookPlayer.play(player);
      await tester.pump();
      audio.duration = const Duration(minutes: 2, seconds: 31);
      audio.position = const Duration(minutes: 0, seconds: 48);
      audio.play();
      await _settle(tester, 4);
      showBookPlayer(tester.element(find.byType(BookScreen)), app, player);
      await _settle(tester, 14);
      await take(tester, 'example-player-$look');
    });
  }
}
