// The app's drawn cards, whole, on Explore (lib/widgets/explore/poster_card.dart):
// which can stand as posters, how a list opens on them, the feed's band of
// two, Saturday's and Sunday's rows, and a question a reader takes in at a
// glance before one they must work through (headlineCost). And what a tile
// says at its head on its subject's own page (PageOf).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/explore/blocks/core/daily_card_block.dart';
import 'package:astuto/explore/blocks/core/feed_block.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/widgets/explore/card_tiles.dart';
import 'package:astuto/widgets/explore/first_shelves.dart';
import 'package:astuto/widgets/explore/poster_card.dart';

import 'core_harness.dart';

final List<Map<String, Object?>> _document = [
  for (final Object? s
      in (jsonDecode(File('remote/explore.json').readAsStringSync())
              as Map)['sections']
          as List)
    s! as Map<String, Object?>,
];

Map<String, Object?> _section(String id) =>
    _document.singleWhere((s) => s['id'] == id);

final List<Pill> _posters = [
  for (final Pill p in PillBank.cards)
    if (PosterCard.fits(p)) p,
];

const Map<String, Object?> _top = {
  'id': 'top',
  'block': 'top',
  'title': {'en': 'Top of the week'},
};

const Map<String, Object?> _feed = {'id': 'feed', 'block': 'feed'};

void main() {
  late RemoteConfig before;
  setUpAll(loadFonts);
  setUp(() => before = Remote.config);
  tearDown(() => Remote.adopt(before));

  void adopt(
    String hash, {
    Map<String, Object?> flags = const {},
    Map<String, Object?> tunables = const {},
    List<Object?>? sections,
  }) => Remote.adopt(
    RemoteConfig.parse(
      jsonEncode({
        'schema': 1,
        'hash': hash,
        'app': {'flags': flags, 'tunables': tunables},
        'strings': <String, Object?>{},
        'explore': sections == null ? null : {'sections': sections},
        'looks': null,
      }),
    ),
  );

  group('which cards stand as posters', () {
    test('only those the owner loves, never a hard one, never one left out '
        'by name, and each has its picture', () {
      expect(_posters.length, greaterThan(30));
      for (final Pill p in _posters) {
        expect(p.pick, greaterThanOrEqualTo(2), reason: p.id);
        expect(p.difficulty, isNot(Difficulty.hard), reason: p.id);
        expect(kPosterOff.value, isNot(contains(p.id)));
        expect(
          File('web/cards/thumbs/poster/${p.id}-front.webp').existsSync(),
          isTrue,
          reason: p.id,
        );
      }
      // Every name on the list is a card's: one mistyped would do nothing.
      final Set<String> ids = {for (final p in PillBank.cards) p.id};
      for (final String id in kPosterOff.value) {
        expect(ids, contains(id));
      }
    });

    test('the document takes one out, and puts one back', () {
      final Pill out = _posters.first;
      final String back = kPosterOff.value.first;
      final Pill returned = PillBank.cards.singleWhere((p) => p.id == back);
      expect(PosterCard.fits(returned), isFalse);
      adopt(
        'one-out',
        tunables: {
          'explore.posterOff': [out.id],
        },
      );
      expect(PosterCard.fits(out), isFalse);
      expect(PosterCard.fits(returned), isTrue);
    });

    test('a list opens on the ones that can, the others after, both as they '
        'were', () {
      final List<Pill> plain = PillBank.cards
          .where((p) => p.pick == 0)
          .take(3)
          .toList();
      final List<Pill> two = _posters.take(2).toList();
      expect(drawnFirst([plain[0], two[0], plain[1], two[1], plain[2]]), [
        two[0],
        two[1],
        plain[0],
        plain[1],
        plain[2],
      ]);
      expect(drawnFirst(plain), plain);
    });
  });

  testWidgets('the top ten stands on posters where it has any, all its places '
      'as tall; its switch off, as before', (tester) async {
    final CoreHost host = CoreHost(await readyApp(), subject: 'Psychology');
    await pumpSections(tester, host, sectionsOf([_top]));
    expect(tester.takeException(), isNull);
    expect(find.byType(PosterCard), findsWidgets);
    final double tall = tester.getSize(find.byType(TopRow)).height;
    expect(tall, greaterThan(230));
    for (final Element e in find.byType(TopPlaced).evaluate()) {
      expect((e.renderObject! as RenderBox).size.height, closeTo(tall - 4, 1));
    }

    adopt('no-posters', flags: {'explore.posters': false});
    await pumpSections(
      tester,
      CoreHost(await readyApp(), subject: 'Psychology'),
      sectionsOf([_top]),
    );
    expect(find.byType(PosterCard), findsNothing);
    expect(tester.getSize(find.byType(TopRow)).height, 196);
  });

  testWidgets('the feed lays two posters side by side now and then, never one '
      'twice, and none with the switch off', (tester) async {
    Future<List<FeedLaid>> bands() async {
      final CoreHost host = CoreHost(await readyApp());
      await pumpSections(tester, host, const []);
      final BuildContext context = tester.element(find.byType(Scaffold));
      final FeedDeal deal = feedDeal(host, ExploreSection.fromJson(_feed));
      final FeedGrid grid = FeedGrid(390 - 40);
      return [
        for (int i = 0; i < 24; i++)
          ?deal.band(context, i, grid, isRead: host.isRead),
      ];
    }

    final List<FeedLaid> laid = await bands();
    final List<int> at = [
      for (final (int i, FeedLaid b) in laid.indexed)
        if (b.shape == FeedShape.posters) i,
    ];
    expect(at.length, greaterThan(3));
    // The first of them is among the first the reader comes to.
    expect(at.first, lessThan(4));
    final Set<String> met = {};
    for (final FeedLaid b in laid) {
      for (final Pill p in b.cards) {
        expect(met.add(p.id), isTrue, reason: '${p.id} twice');
      }
    }

    adopt('feed-without', flags: {'explore.posters': false});
    expect((await bands()).where((b) => b.shape == FeedShape.posters), isEmpty);
  });

  testWidgets('a subject’s page shows its rows’ cards again only after all '
      'the others', (tester) async {
    for (final String subject in ['Cinema', 'Psychology', 'Philosophy']) {
      final CoreHost host = CoreHost(await readyApp(), subject: subject);
      final List<ExploreSection> page = sectionsOf([
        _top,
        {'id': 'theme-day', 'block': 'theme-day'},
        _feed,
      ]);
      await pumpSections(tester, host, page, size: const Size(390, 2400));
      final Set<String> above = {
        for (final TopRow r in tester.widgetList<TopRow>(find.byType(TopRow)))
          for (final Pill p in r.pills) p.id,
        for (final TileRow r in tester.widgetList<TileRow>(
          find.byType(TileRow),
        ))
          for (final Pill p in r.pills) p.id,
      };
      expect(above.length, greaterThan(12), reason: subject);
      final BuildContext context = tester.element(find.byType(Scaffold));
      final FeedDeal deal = feedDeal(host, page.last);
      final FeedGrid grid = FeedGrid(390 - 40);
      for (int i = 0; i < 8; i++) {
        final FeedLaid? band = deal.band(context, i, grid, isRead: host.isRead);
        for (final Pill p in band?.cards ?? const <Pill>[]) {
          expect(above, isNot(contains(p.id)), reason: '$subject: ${p.id}');
        }
      }
    }
  });

  group('Saturday and Sunday', () {
    // Saturday 2 January 2027, and the Sunday after it.
    final DateTime saturday = DateTime(2027, 1, 2, 9, 41);
    final DateTime sunday = DateTime(2027, 1, 3, 9, 41);

    test('their rows name only cards that can stand, and a build without the '
        'block keeps the row it had', () {
      for (final String id in ['daily-hands', 'daily-true']) {
        final List<Object?> items = _section(id)['items']! as List<Object?>;
        expect(items.length, greaterThanOrEqualTo(8), reason: id);
        for (final Object? i in items) {
          final Pill p = PillBank.cards.singleWhere(
            (p) => p.id == (i! as Map)['card'],
          );
          expect(PosterCard.fits(p), isTrue, reason: '$id: ${p.id}');
        }
      }
      for (final (String id, DateTime day) in [
        ('daily-estimate', saturday),
        ('daily-side', sunday),
      ]) {
        final ExploreSection s = ExploreSection.fromJson(_section(id));
        expect(weekdaysOf(s.audience), contains(day.weekday));
        expect(givesWay(s, day), isTrue, reason: id);
        // The weekday it keeps.
        expect(givesWay(s, day.subtract(const Duration(days: 3))), isFalse);
        final Map<String, Object?> unknown = {
          ..._section(id),
          'givesWay': {
            'to': 'a-block-of-later',
            'weekdays': [6, 7],
          },
        };
        expect(givesWay(ExploreSection.fromJson(unknown), day), isFalse);
      }
    });

    for (final (String id, String gives, DateTime day) in [
      ('daily-hands', 'daily-estimate', saturday),
      ('daily-true', 'daily-side', sunday),
    ]) {
      testWidgets('$id stands on its day, whole posters that open their card, '
          'and $gives leaves it the day', (tester) async {
        adopt('weekend', sections: _document);
        final AppState app = await readyApp(const {}, () => day);
        final CoreHost host = CoreHost(app);
        await pumpSections(tester, host, [
          ExploreSection.fromJson(_section(id)),
          ExploreSection.fromJson(_section(gives)),
        ], size: const Size(390, 1000));
        expect(tester.takeException(), isNull);
        final ExploreSection row = ExploreSection.fromJson(_section(id));
        final ExploreSection old = ExploreSection.fromJson(_section(gives));
        expect(find.text(row.title('en')!), findsOneWidget);
        expect(find.text(old.title('en')!), findsNothing);
        final Finder posters = find.byType(PosterCard);
        expect(posters, findsWidgets);
        expect(
          tester.getSize(posters.first).height,
          closeTo(kDailyDrawn.value.toDouble(), 1),
        );
        // The next day's thing is named under it.
        expect(find.byKey(const ValueKey('daily-tomorrow')), findsOneWidget);
        final Pill first = tester.widget<PosterCard>(posters.first).pill;
        await tester.tap(posters.first);
        expect(host.opened, [(id, first.id)]);
      });
    }
  });

  test('a question that is a headline costs nothing; a long one, or one with '
      'figures to work through, costs', () {
    expect(headlineCost('What is a hiccup for?'), 0);
    expect(
      headlineCost(
        'A bat and a ball cost 1.10 together, and the bat costs 1.00 more '
        'than the ball. How much is the ball, and how would the answer '
        'change if the bat cost 1.50 more?',
      ),
      greaterThan(1),
    );
    for (final Pill p in PillBank.cards) {
      expect(headlineCost(p.question), inInclusiveRange(0, kHeadlineWorst));
    }
  });

  testWidgets('on its subject’s own page a card says its theme, not the '
      'subject of the whole page; elsewhere its subject', (tester) async {
    final Pill pill = PillBank.cards.firstWhere((p) => p.topic == 'Economics');
    Future<(bool, String)> on(String? page) async {
      late (bool, String) out;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PageOf(
            subject: page,
            child: Builder(
              builder: (context) {
                out = (PageOf.own(context, pill), PageOf.headOf(context, pill));
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      return out;
    }

    final (bool own, String theme) = await on('Economics');
    expect(own, isTrue);
    expect(theme, isNot('Economics'));
    expect(theme, isNotEmpty);
    expect(await on(null), (false, 'Economics'));
    expect(await on('History'), (false, 'Economics'));

    // A card of no theme leaves the place empty on its own page.
    final Pill bare = PillBank.cards.firstWhere((p) => p.topic == 'Thinking');
    late String head;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: PageOf(
          subject: 'Thinking',
          child: Builder(
            builder: (context) {
              head = PageOf.headOf(context, bare);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(head, isNot('Thinking'));
  });
}
