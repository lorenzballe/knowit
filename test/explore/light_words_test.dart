// The day's own card on paper: no word of it may be left the colour of the
// page. The number of the day was, white on cream, until a reader in the
// light theme sent a picture of it (28 December 2026).
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/widgets/web/card_thumb.dart';

import '../../tool/support/faint_words.dart';
import 'core_harness.dart';

final List<Map<String, Object?>> _rows = [
  for (final Object? s
      in ((jsonDecode(File('remote/explore.json').readAsStringSync())
              as Map)['sections']
          as List))
    if (s is Map<String, Object?> && s['block'] == 'daily-card') s,
];

void main() {
  setUpAll(() async {
    await loadFonts();
    final ThumbImage kept = CardThumb.image;
    CardThumb.image = (_) => MemoryImage(Uint8List(0));
    addTearDown(() => CardThumb.image = kept);
  });

  for (final bool paper in [true, false]) {
    // The kinds Explore shows: it has no story to tell until new ones are
    // written (28 December 2026).
    for (final String kind in {for (final r in _rows) r['kind']! as String}) {
      testWidgets('$kind, ${paper ? 'on paper' : 'at night'}: every word can '
          'be told from what is behind it', (tester) async {
        final app = await readyApp();
        final Map<String, Object?> row = _rows.singleWhere(
          (s) => s['kind'] == kind,
        );
        for (int i = 0; i < (row['items']! as List).length; i++) {
          final List<ExploreSection> one = sectionsOf([
            {
              ...row,
              'items': [(row['items']! as List)[i]],
            }..remove('audience'),
          ]);
          await pumpSections(
            tester,
            CoreHost(app),
            one,
            size: const Size(390, 844),
            paper: paper,
            calm: true,
          );
          for (int f = 0; f < 8; f++) {
            await tester.pump(const Duration(milliseconds: 200));
          }
          final List<FaintWords> faint = (await tester.runAsync(faintWords))!;
          expect(faint, isEmpty, reason: 'item $i');
          // What the cards hold is not this test's: a picture that is not
          // there.
          tester.takeException();
        }
      });
    }
  }
}
