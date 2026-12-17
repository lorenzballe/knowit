// The site's covers of the bank's books (web/cards/covers/): each one the
// publisher's own, from Open Library, with its source recorded in
// SOURCES.json, and asked for under the name of the set, so a phone that
// kept a cover fetches it again once it changes.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/explore/blocks/core/books_block.dart';
import 'package:astuto/models/pill.dart';

void main() {
  final Map<String, dynamic> sources =
      jsonDecode(File('web/cards/covers/SOURCES.json').readAsStringSync())
          as Map<String, dynamic>;

  test('the app asks for the covers under the set SOURCES.json names', () {
    expect(kBookCoversVersion, sources['version']);
    const PillBook book = PillBook(
      id: 'sapiens',
      title: 'Sapiens',
      author: 'Yuval Noah Harari',
      year: 2011,
      part: 1,
    );
    final Uri url = bookCoverUrl(book);
    expect(url.pathSegments.last, 'sapiens.jpg');
    expect(url.queryParameters['v'], kBookCoversVersion);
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
