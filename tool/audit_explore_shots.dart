// Photographs Explore whole, screen by screen, and the pages it opens (the
// library, a book's page, a founder, a subject's own Explore), the real app
// on a phone of one's choosing: what a design pass looks at.
//
//   SHOTS=/abs/dir W=402 H=874 TOP=62 BOTTOM=34 LANG_SHOT=en THEME=dark \
//     flutter test tool/audit_explore_shots.dart --update-goldens
//
// PAGES (comma separated) narrows it: explore, library, book, founder,
// subject, news, courses. A camera, not a check: it lives outside test/ so
// CI never runs it.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/books.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/explore/blocks/core/books_block.dart';
import 'package:astuto/main.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/widgets/ui.dart' show BackCircle;
import 'package:astuto/widgets/web/card_thumb.dart';

import '../test/explore/core_harness.dart';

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

Future<void> _settle(WidgetTester tester, [int frames = 12]) async {
  for (int f = 0; f < frames; f++) {
    await tester.pump(const Duration(milliseconds: 90));
  }
}

Future<void> _decodeShown(WidgetTester tester) async {
  final Set<ImageProvider> shown = {
    for (final Image image in tester.widgetList<Image>(find.byType(Image)))
      image.image,
  };
  if (shown.isEmpty) return;
  final BuildContext context = tester.element(find.byType(MaterialApp).first);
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

String _env(String k, String d) => Platform.environment[k] ?? d;

void main() {
  setUpAll(loadFonts);
  testWidgets('audit', timeout: const Timeout(Duration(minutes: 40)), (
    tester,
  ) async {
    final String out = _env('SHOTS', 'shots/audit');
    final String lang = _env('LANG_SHOT', 'en');
    final String theme = _env('THEME', 'dark');
    final double w = double.parse(_env('W', '402'));
    final double h = double.parse(_env('H', '874'));
    final double top = double.parse(_env('TOP', '62'));
    final double bottom = double.parse(_env('BOTTOM', '34'));
    final Set<String> pages = _env(
      'PAGES',
      'explore,library,book,founder,subject',
    ).split(',').toSet();
    const double ratio = 3;
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    PillBank.fetch = (url) async => null;
    Remote.fetch = (url) async => null;
    Remote.build = 99;
    CardThumb.image = _picture;
    debugDisableShadows = false;
    final view = tester.view;
    view.physicalSize = Size(w, h) * ratio;
    view.devicePixelRatio = ratio;
    view.padding = FakeViewPadding(top: top * ratio, bottom: bottom * ratio);
    view.viewPadding = view.padding;
    tester.platformDispatcher.localesTestValue = [Locale(lang)];
    tester.platformDispatcher.localeTestValue = Locale(lang);
    addTearDown(() {
      view.reset();
      debugDisableShadows = true;
      tester.platformDispatcher.clearLocalesTestValue();
      tester.platformDispatcher.clearLocaleTestValue();
    });
    final List<CardBook> books = booksOf(PillBank.live, today: DateTime.now());
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({
      'knowit.onboarded': true,
      'knowit.pushAsked': true,
      'knowit.theme': theme,
      'knowit.skills': ['persuade', 'people', 'money'],
      'knowit.goals': ['people'],
      'knowit.seenIds': [
        for (final p in books[2].cards) p.id,
        for (final p in books[4].cards.take(2)) p.id,
      ],
    });
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester, 20);
    await tester.tap(find.byKey(const ValueKey('tab-Explore')).first);
    await _settle(tester, 20);
    final String cfg = '${w.round()}-$lang-$theme';
    Future<void> take(String shot) async {
      await _decodeShown(tester);
      await expectLater(
        find.byType(MaterialApp).first,
        matchesGoldenFile('$out/$cfg-$shot.png'),
      );
    }

    Finder downs() => find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );

    // Every screen of the page in front, top to bottom, [max] at most.
    Future<void> screens(String name, {int max = 40, bool last = true}) async {
      final ScrollableState list = tester.state(
        last ? downs().last : downs().first,
      );
      list.position.jumpTo(0);
      await _settle(tester);
      final double step = h - top - bottom - 120;
      for (int i = 0; i < max; i++) {
        await take('$name-${i.toString().padLeft(2, '0')}');
        if (list.position.pixels >= list.position.maxScrollExtent - 1) break;
        list.position.jumpTo(
          (list.position.pixels + step).clamp(0, list.position.maxScrollExtent),
        );
        await _settle(tester);
      }
      list.position.jumpTo(0);
      await _settle(tester);
    }

    Future<void> reach(String id, {double above = 140}) async {
      final Finder target = find.byKey(
        ValueKey('section-$id'),
        skipOffstage: false,
      );
      final ScrollableState list = tester.state(downs().first);
      list.position.jumpTo(0);
      await tester.pump();
      for (int i = 0; i < 80 && target.evaluate().isEmpty; i++) {
        list.position.jumpTo(list.position.pixels + 400);
        await tester.pump();
      }
      await tester.pump();
      final double y = tester.getTopLeft(target).dy;
      list.position.jumpTo(list.position.pixels + y - above);
      await _settle(tester);
    }

    Future<void> back() async {
      await tester.tap(find.byType(BackCircle).last);
      await _settle(tester, 14);
    }

    if (pages.contains('explore')) await screens('explore', last: false);
    if (pages.contains('library')) {
      await reach('books');
      await tester.tap(find.byKey(const ValueKey('books-see-all')));
      await _settle(tester, 20);
      await screens('library', max: 4);
      await back();
    }
    if (pages.contains('book')) {
      await reach('books');
      await tester.tap(find.byType(WeekBook).first);
      await _settle(tester, 20);
      await screens('book', max: 6);
      await back();
    }
    if (pages.contains('founder')) {
      await reach('founders');
      await tester.tap(find.byKey(const ValueKey('founder-bill-gates')));
      await _settle(tester, 20);
      await screens('founder', max: 5);
      await back();
    }
    if (pages.contains('area')) {
      await reach('goal');
      await tester.tap(find.byKey(const ValueKey('goal-see-all')).first);
      await _settle(tester, 20);
      await screens('area', max: 6);
      await back();
    }
    if (pages.contains('mine')) {
      await reach('books');
      await tester.tap(find.byKey(const ValueKey('books-my-library')).first);
      await _settle(tester, 20);
      await screens('mine', max: 4);
      await back();
    }
    if (pages.contains('mini')) {
      await reach('learn');
      final Finder tile = find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('path-'),
      );
      await tester.tap(tile.first);
      await _settle(tester, 20);
      await screens('mini', max: 4);
      await back();
    }
    if (pages.contains('subject')) {
      final ScrollableState list = tester.state(downs().first);
      list.position.jumpTo(0);
      await _settle(tester);
      final Finder chip = find.byKey(const ValueKey('subject-Economics-off'));
      await tester.scrollUntilVisible(
        chip,
        60,
        scrollable: find.descendant(
          of: find.byKey(const ValueKey('explore-chips')),
          matching: find.byType(Scrollable),
        ),
      );
      await _settle(tester);
      await tester.tap(chip);
      await _settle(tester, 20);
      await screens('subject', last: false);
    }
    debugDefaultTargetPlatformOverride = null;
  });
}
