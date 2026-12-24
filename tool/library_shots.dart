// Photographs the reader's Library (lib/screens/reader_library_screen.dart):
// the shelves with books on them, a shelf as a grid, and the empty ones.
//
//   SHOTS=/some/dir flutter test tool/library_shots.dart --update-goldens
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/books.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/explore/blocks/core/books_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/screens/reader_library_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/web/card_thumb.dart';

import '../test/explore/core_harness.dart';

Future<void> _icons() async {
  final loader = FontLoader('MaterialIcons');
  final bytes = await File(
    '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ).readAsBytes();
  loader.addFont(Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)));
  await loader.load();
}

void main() {
  setUpAll(() async {
    await loadFonts();
    await _icons();
  });

  testWidgets('library', (tester) async {
    final String out = Platform.environment['SHOTS'] ?? 'shots';
    final Map<String, ImageProvider> covers = {};
    CardThumb.image = (url) => covers.putIfAbsent(url.pathSegments.last, () {
      final f = File('web/cards/covers/${url.pathSegments.last}');
      return MemoryImage(f.existsSync() ? f.readAsBytesSync() : Uint8List(0));
    });
    tester.view.devicePixelRatio = 3;
    Future<void> shot(Widget home, String name) async {
      for (final (Size size, String sz) in [
        (const Size(402, 874), ''),
        (const Size(375, 667), '-small'),
      ]) {
        for (final Brightness br in Brightness.values) {
          tester.view.physicalSize = size * 3;
          await tester.pumpWidget(
            MaterialApp(
              locale: Locale(Platform.environment['LANG_SHOT'] ?? 'en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: buildAstutoTheme(br),
              debugShowCheckedModeBanner: false,
              home: home,
            ),
          );
          for (final Element e in find.byType(Image).evaluate().toList()) {
            await tester.runAsync(
              () => precacheImage(
                (e.widget as Image).image,
                e,
                onError: (_, _) {},
              ).timeout(const Duration(seconds: 10), onTimeout: () {}),
            );
          }
          for (int f = 0; f < 8; f++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('$out/$name$sz-${br.name}.png'),
          );
        }
      }
    }

    final AppState empty = await readyApp();
    await shot(ReaderLibraryScreen(app: empty), 'library-empty');
    await shot(
      ReaderLibraryScreen(
        key: UniqueKey(),
        app: empty,
        shelf: BookShelf.myList,
      ),
      'my-list-empty',
    );

    final AppState app = await readyApp();
    final List<CardBook> all = booksOf(PillBank.live, today: app.today);
    app.seenIds = {
      for (final p in all[0].cards) p.id,
      for (final p in all[1].cards) p.id,
      all[2].cards[0].id,
      all[2].cards[1].id,
      all[3].cards[0].id,
    };
    for (final b in all.skip(4).take(5)) {
      await app.toggleBookList(b.id);
    }
    app.savedIds = [for (final p in PillBank.live.take(12)) p.id];
    app.likedIds = [for (final p in PillBank.live.skip(20).take(7)) p.id];
    await shot(ReaderLibraryScreen(key: UniqueKey(), app: app), 'library');
    await shot(
      ReaderLibraryScreen(key: UniqueKey(), app: app, shelf: BookShelf.myList),
      'my-list',
    );
    await shot(
      ReaderLibraryScreen(key: UniqueKey(), app: app, shelf: BookShelf.started),
      'started',
    );
    await shot(BookScreen(app: app, book: all[4], weekly: null), 'book-page');
  });
}
