// Books from the server (the `books` part of the remote document,
// lib/remote/remote_books.dart): a new cover for a book of the bank, a book
// changed or hidden, and a whole new book — its files fetched, checked by
// their hash and kept for offline, shown only once whole, falling back to
// what the build has when anything goes wrong — and a book like any other
// everywhere a book is: the shelf, the library, its page, the summary and
// the player.
//
//   flutter test test/remote_books_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/books/book_player.dart';
import 'package:astuto/books/book_player_view.dart' show bookHeard;
import 'package:astuto/data/book_areas.dart';
import 'package:astuto/data/book_sharpen_content.dart';
import 'package:astuto/data/book_summaries.dart';
import 'package:astuto/data/books.dart';
import 'package:astuto/data/goals.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/explore/blocks/core/books_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/listen/listen_audio.dart';
import 'package:astuto/models/book_sharpen.dart';
import 'package:astuto/models/book_summary.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/remote/remote_books.dart';
import 'package:astuto/remote/remote_cards.dart';
import 'package:astuto/screens/reader_library_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/book_audio_client.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/web/thumb_store.dart';

import 'explore/core_harness.dart' show loadFonts, readyApp;
import 'listen/silent_audio.dart';

const String _new = 'on-the-origin-of-species';
const String _example = 'remote/examples/books-new-book/$_new';
const String _bankBook = 'rich-dad-poor-dad';

String _v(List<int> bytes) => sha256.convert(bytes).toString().substring(0, 12);

/// The site, as a test sets it: files by name, and what was asked.
class _Site {
  final Map<String, List<int>> files = {};
  final List<String> asked = [];
  bool down = false;

  String put(String name, List<int> bytes) {
    files[name] = bytes;
    return 'remote/books/$name?v=${_v(bytes)}';
  }

  Future<Uint8List> fetch(Uri url) async {
    final String name = url.path.replaceFirst('/cards/remote/books/', '');
    asked.add(name);
    final List<int>? bytes = files[name];
    if (down || bytes == null) throw StateError('404 $url');
    return Uint8List.fromList(bytes);
  }
}

/// A picture of a cover: a PNG, two by three.
List<int> _picture() => File(
  'assets/books/covers/the-little-book-of-common-sense-investing.jpg',
).readAsBytesSync();

/// The worked example (remote/examples/books-new-book/), as the bundler
/// puts it in the document, its files on [site].
Map<String, Object?> _exampleBook(
  _Site site, {
  bool withAudio = false,
  Map<String, Object?> extra = const {},
}) {
  final Map<String, Object?> book = Map<String, Object?>.from(
    jsonDecode(File('$_example/book.json').readAsStringSync()) as Map,
  );
  final List<int> cover = File('$_example/cover.jpg').readAsBytesSync();
  final Map<String, Object?> rawSummary = Map<String, Object?>.from(
    jsonDecode(File('$_example/summary.json').readAsStringSync()) as Map,
  );
  final List<int> summary = utf8.encode(
    jsonEncode({'format': 1, ...rawSummary}..remove('written')),
  );
  final List<Map<String, Object?>> cards = [
    for (int n = 1; n <= 5; n++)
      {
        ...Map<String, Object?>.from(
          jsonDecode(File('$_example/cards/$n.json').readAsStringSync()) as Map,
        ),
        'topic': 'nature',
        'kind': 'read',
        'difficulty': 'easy',
        'book': {
          'id': _new,
          'title': book['title'],
          'author': book['author'],
          'year': book['year'],
          'part': n,
        },
      },
  ];
  final int parts = (rawSummary['parts']! as List).length;
  return {
    ...book,
    'cover': {
      ...(book['cover']! as Map),
      'file': site.put('$_new-cover.jpg', cover),
      'bytes': cover.length,
      'width': 600,
      'height': 900,
    },
    'summary': {
      'file': site.put('summaries/$_new.json', summary),
      'bytes': summary.length,
      'minutes': 14,
      'parts': parts,
      'words': 2090,
    },
    if (withAudio)
      'audio': [
        for (int n = 1; n <= parts; n++)
          {
            'file': site.put('audio/$_new-$n.mp3', [73, 68, 51, ...List.filled(5000, n)]),
            'bytes': 5003,
          },
      ],
    'cards': cards,
    ...extra,
  };
}

int _served = 0;

void _serve(List<Map<String, Object?>> books) => Remote.adopt(
  RemoteConfig.parse(
    jsonEncode({
      'schema': 1,
      'hash': 'remote-books-${_served++}',
      'app': <String, Object?>{
        'flags': {'bookAudio': true},
      },
      'books': books.isEmpty ? null : {'books': books},
    }),
  ),
);

/// A book of the bank, its cover changed.
Map<String, Object?> _cover(_Site site, {String id = _bankBook, List<int>? bytes}) {
  final List<int> data = bytes ?? _picture();
  return {
    'id': id,
    'override': true,
    'cover': {
      'file': site.put('$id-cover.jpg', data),
      'bytes': data.length,
      'source': 'Drawn for Astute (tool/books/covers)',
    },
  };
}

/// The files to arrive, then the shelf to be built again.
Future<void> _arrive() async {
  RemoteBooks.edits();
  for (int i = 0; i < 6; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

List<CardBook> _shelf({DateTime? today}) =>
    booksOf(PillBank.live, today: today ?? DateTime(2026, 12, 17));

void main() {
  late _Site site;
  late MemoryThumbStore store;

  setUpAll(loadFonts);
  setUp(() async {
    Remote.reset();
    PillBank.reset();
    RemoteCards.reset();
    RemoteBooks.reset();
    site = _Site();
    store = MemoryThumbStore();
    SharedPreferences.setMockInitialValues({});
    RemoteCards.restore(await SharedPreferences.getInstance());
    RemoteBooks.restore(await SharedPreferences.getInstance());
    RemoteBooks.store = store;
    RemoteBooks.download = site.fetch;
  });
  tearDown(() {
    RemoteBooks.reset();
    RemoteCards.reset();
    Remote.reset();
    PillBank.reset();
  });

  test('what a book asks comes with it: over the build\'s for one of the '
      'bank, whole for a new one, and gone with the document', () async {
    Map<String, Object?> question(String prompt) => {
      'prompt': prompt,
      'options': [
        {'text': 'Yes.', 'why': 'Because the chapter says so.', 'right': true},
        {'text': 'No.', 'why': 'The chapter says the opposite.'},
      ],
    };
    final BookSharpen built = kBookSharpen[_bankBook]!;
    _serve([
      {
        'id': _bankBook,
        'override': true,
        'sharpen': {
          'checks': [question('Is it worth asking?')],
        },
      },
      _exampleBook(site, extra: {
        'sharpen': {
          'takeaways': ['Small steps add up.', 'Look closely.'],
        },
      }),
    ]);
    expect(sharpenOf(_bankBook)!.checks.single.prompt, 'Is it worth asking?');
    expect(sharpenOf(_bankBook)!.takeaways, built.takeaways);
    await _arrive();
    expect(sharpenOf(_new)!.takeaways, ['Small steps add up.', 'Look closely.']);
    expect(sharpenOf(_new)!.checks, isEmpty);
    _serve([]);
    expect(sharpenOf(_bankBook), built);
    expect(sharpenOf(_new), isNull);
  });

  group('a cover', () {
    test('the build carries the covers it ships with: shown offline, with '
        'nothing fetched', () {
      Remote.adopt(Remote.embedded);
      for (final String id in [
        'rich-dad-poor-dad',
        'the-little-book-of-common-sense-investing',
      ]) {
        final ImageProvider? cover = RemoteBooks.coverOf(id);
        expect(cover, isA<AssetImage>(), reason: id);
        expect((cover! as AssetImage).assetName, 'assets/books/covers/$id.jpg');
        expect(File((cover as AssetImage).assetName).existsSync(), isTrue);
      }
      expect(site.asked, isEmpty);
    });

    test('a new cover is fetched, checked by its hash, kept, and shown from '
        'the phone; until then the cover the build carries', () async {
      _serve([_cover(site)]);
      // Not on the phone yet: the build's own cover of the same book.
      final ImageProvider? first = RemoteBooks.coverOf(_bankBook);
      expect(first, isA<AssetImage>());
      await _arrive();
      expect(site.asked, ['$_bankBook-cover.jpg']);
      expect(RemoteBooks.ready, hasLength(1));
      expect(store.pictures.keys.single, startsWith('remote/books/$_bankBook-cover.jpg?v='));
      final ImageProvider? kept = RemoteBooks.coverOf(_bankBook);
      expect(kept, isNot(isA<AssetImage>()));
      expect(kept, isNotNull);
      // Kept between starts.
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('knowit.remoteBooks.ready'), hasLength(1));
    });

    test('a file that is not what its name promises is never kept', () async {
      final Map<String, Object?> entry = _cover(site);
      site.files['$_bankBook-cover.jpg'] = [1, 2, 3, ...(_picture())];
      (entry['cover']! as Map)['bytes'] = _picture().length + 3;
      _serve([entry]);
      await _arrive();
      expect(site.asked, ['$_bankBook-cover.jpg']);
      expect(RemoteBooks.ready, isEmpty);
      expect(store.pictures, isEmpty);
      // The build's own cover stands.
      expect(RemoteBooks.coverOf(_bankBook), isA<AssetImage>());
    });

    test('a site that is down: the cover the book has without the server, '
        'and asked again only after a minute', () async {
      site.down = true;
      // Whichever book the build carries no cover of ours for, today.
      final String bare = _shelf()
          .map((b) => b.id)
          .firstWhere(
            (id) => !File('assets/books/covers/$id.jpg').existsSync(),
          );
      _serve([_cover(site, id: bare)]);
      expect(RemoteBooks.coverOf(bare), isNull);
      await _arrive();
      expect(RemoteBooks.coverOf(bare), isNull);
      await _arrive();
      expect(site.asked, ['$bare-cover.jpg']);
    });

    testWidgets('a book\'s cover shows the server\'s picture wherever a cover '
        'is drawn', (tester) async {
      Remote.adopt(Remote.embedded);
      final CardBook book = _shelf().firstWhere((b) => b.id == _bankBook);
      await tester.pumpWidget(
        MaterialApp(home: Center(child: BookCover(book: book, width: 112))),
      );
      final Image image = tester.widget(find.byType(Image));
      expect(image.image, isA<AssetImage>());
    });
  });

  group('a book of the bank, changed', () {
    test('hidden: on no shelf, and the week\'s book is still the server\'s',
        () {
      final DateTime today = DateTime(2026, 12, 17);
      final String? weekly = bookOfTheWeek(PillBank.live, today);
      final String other = _shelf().map((b) => b.id).firstWhere((id) => id != weekly);
      _serve([
        {'id': other, 'override': true, 'hidden': true},
      ]);
      expect(_shelf().map((b) => b.id), isNot(contains(other)));
      expect(bookOfTheWeek(PillBank.live, today), weekly);
      expect(_shelf().first.id, weekly);
    });

    test('its title in the reader\'s language, its areas and its place',
        () {
      RemoteBooks.who = () => RemoteContext(
        platform: 'ios',
        build: 40,
        language: 'it',
        plus: false,
        daysSinceInstall: 3,
        now: DateTime(2026, 12, 17),
      );
      _serve([
        {
          'id': _bankBook,
          'override': true,
          'titles': {'it': 'Padre ricco padre povero'},
          'areas': ['decide'],
          'position': 1,
        },
      ]);
      final List<CardBook> shelf = _shelf();
      expect(shelf[1].id, _bankBook);
      expect(shelf[1].book.title, 'Padre ricco padre povero');
      expect(bookTitleOf(_bankBook), 'Padre ricco padre povero');
      expect(areasOfBook(_bankBook), [Goal.decide]);
    });

    test('a book aimed at Astute+ only is left as the build has it on the '
        'free plan', () {
      _serve([
        {
          'id': _bankBook,
          'override': true,
          'hidden': true,
          'audience': {'plus': true},
        },
      ]);
      expect(_shelf().map((b) => b.id), contains(_bankBook));
    });

    test('an entry that is not a book of the bank, or is one without saying '
        'so, is passed over', () {
      _serve([
        {'id': 'no-such-book', 'override': true, 'hidden': true},
        {'id': _bankBook, 'hidden': true},
      ]);
      expect(_shelf().map((b) => b.id), contains(_bankBook));
    });
  });

  group('a new book', () {
    test('shown nowhere until its cover and summary are on the phone, then '
        'everywhere a book is', () async {
      _serve([_exampleBook(site)]);
      expect(_shelf().map((b) => b.id), isNot(contains(_new)));
      expect(PillBank.summaryOf(_new), isNull);
      await _arrive();
      expect(site.asked, unorderedEquals(['$_new-cover.jpg', 'summaries/$_new.json']));
      final List<CardBook> shelf = _shelf();
      final CardBook book = shelf.firstWhere((b) => b.id == _new);
      // Where the server placed it: second after the week's book.
      expect(shelf.indexOf(book), 2);
      expect(book.cards, hasLength(5));
      expect(book.book.title, 'On the Origin of Species');
      expect(book.first.topic, 'Nature');
      // Its cards answer by id, like the bank's.
      expect(PillBank.byId('nature-book-on-the-origin-of-species-3')!.book!.part, 3);
      // Never dealt one by one.
      expect(PillBank.cards.where((p) => p.book?.id == _new), isEmpty);
      // Its subject's shelf, its areas.
      expect(
        booksOf(PillBank.live, today: DateTime(2026, 12, 17), subject: 'Nature')
            .map((b) => b.id),
        contains(_new),
      );
      expect(areasOfBook(_new), [Goal.news]);
      // Its summary, read from the phone.
      final SummaryRef ref = PillBank.summaryOf(_new)!;
      expect(ref.parts, 6);
      final BookSummary summary = BookSummaries.instance.inHand(ref)!;
      expect(summary.parts, hasLength(6));
      expect(summary.title, 'On the Origin of Species');
      // And its cover.
      expect(RemoteBooks.coverOf(_new), isNotNull);
    });

    test('it never moves the week\'s book: the turn is of the bank\'s own',
        () async {
      for (final DateTime day in [
        DateTime(2026, 12, 17),
        DateTime(2027, 1, 7),
        DateTime(2027, 3, 1),
      ]) {
        final String? before = bookOfTheWeek(PillBank.live, day);
        _serve([_exampleBook(site)]);
        await _arrive();
        expect(_shelf(today: day).map((b) => b.id), contains(_new));
        expect(bookOfTheWeek(PillBank.live, day), before);
        expect(_shelf(today: day).first.id, before);
        _serve([]);
      }
    });

    test('a broken book is not shown: a card this build cannot read, too few '
        'cards, a summary that does not come', () async {
      final Map<String, Object?> broken = _exampleBook(site);
      ((broken['cards']! as List).first as Map)['topic'] = 'astrology';
      final Map<String, Object?> short = _exampleBook(site, extra: {'id': 'short-book'});
      short['cards'] = (short['cards']! as List).take(3).toList();
      _serve([broken, short]);
      await _arrive();
      expect(_shelf().map((b) => b.id), isNot(contains(_new)));
      expect(_shelf().map((b) => b.id), isNot(contains('short-book')));

      site.files.remove('summaries/$_new.json');
      _serve([_exampleBook(site)..['summary'] = {
        'file': 'remote/books/summaries/$_new.json?v=0123456789ab',
        'bytes': 999,
        'parts': 6,
        'minutes': 14,
      }]);
      await _arrive();
      expect(_shelf().map((b) => b.id), isNot(contains(_new)));
    });

    test('once whole it stays whole offline, and what a reader kept of it '
        'opens after the server stops publishing it', () async {
      _serve([_exampleBook(site)]);
      await _arrive();
      expect(_shelf().map((b) => b.id), contains(_new));
      // A new start, the site down: from the phone.
      site.down = true;
      site.asked.clear();
      RemoteBooks.restore(await SharedPreferences.getInstance());
      RemoteBooks.store = store;
      RemoteBooks.download = site.fetch;
      _serve([_exampleBook(site)]);
      expect(_shelf().map((b) => b.id), contains(_new));
      expect(site.asked, isEmpty);
      // The server stops publishing it: off the shelves, its cards still open.
      _serve([]);
      expect(_shelf().map((b) => b.id), isNot(contains(_new)));
      expect(PillBank.byId('nature-book-on-the-origin-of-species-1'), isNotNull);
      expect(PillBank.isRetired('nature-book-on-the-origin-of-species-1'), isTrue);
    });

    test('its recordings: played from the site until kept, then from the '
        'phone; the server is not asked', () async {
      _serve([_exampleBook(site, withAudio: true)]);
      await _arrive();
      expect(RemoteBooks.hasRecording(_new), isTrue);
      final BookAudioReply? first = await BookAudioClient.recorded(_new, 0);
      expect(first, isA<BookAudioClip>());
      expect(
        (first! as BookAudioClip).url.toString(),
        startsWith('https://astutetheapp.com/cards/remote/books/audio/$_new-1.mp3?v='),
      );
      await _arrive();
      expect(site.asked, contains('audio/$_new-1.mp3'));
      expect(store.pictures.keys, contains(startsWith('remote/books/audio/$_new-1.mp3')));
      expect(await BookAudioClient.recorded(_new, 9), isA<BookAudioNone>());
      // A book of the bank is the server's to read.
      expect(await BookAudioClient.recorded('sapiens', 0), isNull);
    });

    test('without recordings it is read, never offered to be heard: the '
        'server\'s voice reads only the bank\'s books', () async {
      final AppState app = await readyApp();
      BookAudioClient.reachable = () => true;
      addTearDown(BookAudioClient.resetForTest);
      _serve([_exampleBook(site)]);
      await _arrive();
      expect(RemoteBooks.isAdded(_new), isTrue);
      expect(bookHeard(app, _new), isFalse);
      expect(bookHeard(app, 'sapiens'), isTrue);
      _serve([_exampleBook(site, withAudio: true)]);
      await _arrive();
      expect(bookHeard(app, _new), isTrue);
    });

    testWidgets('in the books\' shelf, the library, its page and the player',
        (tester) async {
      final AppState app = await tester.runAsync(readyApp) as AppState;
      RemoteBooks.store = store;
      RemoteBooks.download = site.fetch;
      _serve([_exampleBook(site, withAudio: true)]);
      await tester.runAsync(_arrive);
      final CardBook book = booksOf(PillBank.live, today: app.today)
          .firstWhere((b) => b.id == _new);

      Widget frame(Widget home) => MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        home: home,
      );
      tester.view.physicalSize = const Size(402, 874) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      // The library: every book, covers in a grid.
      await tester.pumpWidget(frame(LibraryScreen(app: app)));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.bySemanticsLabel(RegExp('On the Origin of Species')), findsWidgets);

      // The reader's own list.
      await app.toggleBookList(_new);
      expect(booksOnShelf(app, BookShelf.myList).map((b) => b.id), [_new]);

      // Its page.
      await tester.pumpWidget(frame(BookScreen(app: app, book: book)));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('On the Origin of Species'), findsWidgets);

      // And the player, from its recordings or the server.
      ListenAudio.make = SilentListenAudio.new;
      addTearDown(() => ListenAudio.make = JustAudioListen.new);
      BookAudioClient.call = (b, part, {required date, required tz}) async =>
          BookAudioClip(url: Uri.parse('https://clips.test/$b-$part.mp3'));
      addTearDown(BookAudioClient.resetForTest);
      final BookPlayer player = BookPlayer(
        book: book,
        summary: BookSummaries.instance.inHand(PillBank.summaryOf(_new)!)!,
        date: '2026-12-17',
        tz: 60,
        whole: true,
      );
      await tester.runAsync(() => BookPlayer.play(player));
      expect(player.phase, BookPlayerPhase.playing);
      expect(player.at, 0);
      await tester.runAsync(BookPlayer.stopAll);
    });
  });
}
