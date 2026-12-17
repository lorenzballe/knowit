// The site's covers of the bank's books (web/cards/covers/): each one the
// publisher's own, from Open Library, with its source recorded in
// SOURCES.json, and asked for under the name of the set, so a phone that
// kept a cover fetches it again once it changes.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/explore/blocks/core/books_block.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/remote/remote_books.dart';

void main() {
  final Map<String, dynamic> sources =
      jsonDecode(File('web/cards/covers/SOURCES.json').readAsStringSync())
          as Map<String, dynamic>;

  const PillBook book = PillBook(
    id: 'sapiens',
    title: 'Sapiens',
    author: 'Yuval Noah Harari',
    year: 2011,
    part: 1,
  );

  void serve(Object? books) => Remote.adopt(
    RemoteConfig.parse(
      jsonEncode({'schema': 1, 'hash': 'covers-$books', 'books': books}),
    ),
  );

  tearDown(Remote.reset);

  test('the build asks for the covers under the set SOURCES.json names', () {
    // The document the build carries says it, so a phone that has never
    // been online asks for the covers the site has; kBookCoversVersion is
    // only for a phone with no document at all, and may lag behind a cover
    // changed since (the document carries the change, no release needed).
    expect(kBookCoversVersion, matches(RegExp(r'^[0-9a-f]{12}$')));
    final Object? part = Remote.embedded['books'];
    expect((part! as Map)['coversVersion'], sources['version']);
    Remote.reset();
    final Uri url = bookCoverUrl(book);
    expect(url.pathSegments.last, 'sapiens.jpg');
    expect(url.queryParameters['v'], sources['version']);
  });

  test('a newer document changes the covers asked for, no release needed', () {
    serve({'coversVersion': 'abcdef012345', 'books': <Object?>[]});
    expect(RemoteBooks.coversVersion, 'abcdef012345');
    expect(bookCoverUrl(book).queryParameters['v'], 'abcdef012345');
    // A document without one, or with one that is not a version, leaves
    // the build's.
    serve(null);
    expect(bookCoverUrl(book).queryParameters['v'], kBookCoversVersion);
    serve({'coversVersion': '../x', 'books': <Object?>[]});
    expect(bookCoverUrl(book).queryParameters['v'], kBookCoversVersion);
  });

  test('every cover has its source and its credit', () {
    final Map<String, dynamic> covers =
        sources['covers'] as Map<String, dynamic>;
    final Set<String> files = {
      for (final FileSystemEntity f in Directory('web/cards/covers').listSync())
        if (f.path.endsWith('.jpg'))
          f.uri.pathSegments.last.replaceAll('.jpg', ''),
    };
    expect(files, isNotEmpty);
    expect(covers.keys.toSet(), files);
    for (final MapEntry<String, dynamic> e in covers.entries) {
      final Map<String, dynamic> c = e.value as Map<String, dynamic>;
      expect(c['source'], contains('Open Library'), reason: e.key);
      expect(c['credit'], contains('©'), reason: e.key);
      final Map<String, dynamic> ol = c['open_library'] as Map<String, dynamic>;
      expect(ol['cover_id'], isA<int>(), reason: e.key);
      expect(
        ol['url'],
        startsWith('https://covers.openlibrary.org/b/id/${ol['cover_id']}'),
        reason: e.key,
      );
    }
  });
}
