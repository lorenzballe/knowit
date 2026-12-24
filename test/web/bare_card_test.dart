// A card whose drawing cannot be fetched (no signal, never met) says so and
// asks again. And the days ahead have their drawings put on the phone before
// they come.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/card_page_store_base.dart';
import 'package:astuto/data/card_pages.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/widgets/web/card_kit.dart';
import 'package:astuto/widgets/web/fake_web_surface.dart';
import 'package:astuto/widgets/web/page_messages.dart';
import 'package:astuto/widgets/web/web_card_face.dart';
import 'package:astuto/widgets/web/web_card_page.dart';
import 'package:astuto/widgets/web/web_surface.dart';

class _Store implements PageStore {
  final Map<String, String> files = {};
  @override
  Future<String?> read(String ref) async => files[ref];
  @override
  Future<void> write(String ref, String html) async => files[ref] = html;
}

class _Kit extends CardKit {
  @override
  Future<String> page(String source, PageEnv env) async => source;
}

List<Pill> _web(int n) => [
  for (final Pill p in PillBank.cards)
    if (p.hasPage && p.web?.page != null) p,
].take(n).toList();

void main() {
  setUp(() {
    WebSurfaces.debugUse(FakeWebSurface.new);
    CardKit.instance = _Kit();
  });
  tearDown(() {
    FakeWebSurface.reset();
    WebSurfaces.debugUse(null);
    CardKit.instance = CardKit();
    CardPages.instance = CardPages();
  });

  Widget host(Pill pill, WebCardPage page, Size size) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Center(
      child: SizedBox.fromSize(
        size: size,
        child: WebCardFace(pill: pill, page: page),
      ),
    ),
  );

  for (final Size size in const [Size(320, 420), Size(366, 626)]) {
    testWidgets('no signal: the card says so, a tap asks again with its '
        'shapes waiting, and the page comes on its own with the signal, at '
        '$size', (t) async {
      String? site;
      CardPages.instance = CardPages(store: _Store(), fetch: (_) async => site);
      final Pill longest = [
        for (final Pill p in PillBank.cards)
          if (p.hasPage && p.web?.page != null) p,
      ].reduce((a, b) => a.question.length >= b.question.length ? a : b);
      final WebCardPage page = WebCardPage(
        longest,
        const PageEnv(),
        held: true,
      );
      await t.pumpWidget(host(longest, page, size));
      await t.pump(const Duration(milliseconds: 50));
      expect(t.takeException(), isNull);
      expect(page.offline, isTrue);
      expect(find.text('No connection'), findsOneWidget);
      // The day is not stopped by it: the card still turns over.
      expect(find.text('Tap to reveal'), findsOneWidget);

      await t.tap(find.byKey(const ValueKey('card-retry')));
      await t.pump(const Duration(milliseconds: 100));
      expect(find.text('No connection'), findsNothing);
      expect(find.byKey(const ValueKey('card-coming')), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pump(WebCardPage.tried);
      await t.pump(WebCardPage.tried);
      expect(find.text('No connection'), findsOneWidget);

      site = '<p>here</p>';
      await t.pump(Duration(seconds: WebCardPage.retryEvery.value));
      await t.pump(const Duration(milliseconds: 300));
      await t.pump(const Duration(milliseconds: 300));
      expect(page.offline, isFalse);
      expect(page.ready, isTrue);
      expect(find.text('No connection'), findsNothing);
      page.dispose();
      await t.pumpWidget(const SizedBox());
    });
  }

  test('the pages ahead are kept, those kept are not asked again', () async {
    final asked = <Uri>[];
    final pages = CardPages(
      store: _Store(),
      fetch: (url) async {
        asked.add(url);
        return '<p>$url</p>';
      },
    );
    final List<Pill> cards = _web(3);
    await pages.keep(cards);
    expect(asked, hasLength(3));
    await pages.keep(cards);
    expect(asked, hasLength(3));
  });

  test('with no signal it stops at the first and never throws', () async {
    var asked = 0;
    final pages = CardPages(
      store: _Store(),
      fetch: (url) async {
        asked++;
        return null;
      },
    );
    await pages.keep(_web(3));
    expect(asked, 1);
  });
}
