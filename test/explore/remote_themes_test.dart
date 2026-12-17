// The themed rows from the server: their words, their cards, their size and
// whether they are there at all, given by the remote document
// (`themes`, `rota`: lib/explore/theme_rules.dart) to the rows the
// document places and to the rows the day's rota adds alike; the cards of
// each leaning to the reader's areas; and a special theme on its days
// (`events`: lib/explore/explore_event.dart).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/explore_mix.dart';
import 'package:astuto/data/goals.dart';
import 'package:astuto/data/learn_for.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/themed_shelves.dart';
import 'package:astuto/explore/blocks/core/event_block.dart';
import 'package:astuto/explore/blocks/core/shelves.dart';
import 'package:astuto/explore/daily_rows.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/explore/explore_event.dart';
import 'package:astuto/explore/theme_rules.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/widgets/explore/form_shelves.dart';
import 'package:astuto/widgets/explore/parts.dart' show SideRow;

import 'core_harness.dart';

/// Five cards of five subjects, as the owner would pick them for a row.
List<String> _fiveIds() {
  final Set<String> topics = {};
  return [
    for (final Pill p in PillBank.cards)
      if (!p.isAboutAPlace && topics.add(p.topic)) p.id,
  ].take(5).toList();
}

const ExploreSection _placed = ExploreSection(
  id: 'theme-origins-0',
  block: 'origins',
  json: {'id': 'theme-origins-0', 'block': 'origins'},
);

Map<String, Object?> _part(List<String> ids) => {
  'daily': true,
  'dailyThemes': true,
  'themes': {
    '_': 'a note, passed over',
    'origins': {
      'title': {'en': 'Where it all began', 'it': 'Dove è cominciato'},
      'subtitle': {'en': 'Firsts of everyday things'},
      'source': {'ids': ids},
      'dates': [
        {
          'from': '2026-12-24',
          'until': '2026-12-25',
          'title': {'en': 'Where Christmas came from'},
        },
      ],
    },
  },
};

RemoteContext _at(DateTime now) => RemoteContext(
  platform: 'ios',
  build: 999,
  language: 'en',
  plus: false,
  daysSinceInstall: 10,
  now: now,
);

void main() {
  setUpAll(loadFonts);
  final DateTime day = DateTime(2026, 12, 17);

  group('a theme from the server', () {
    final List<String> ids = _fiveIds();

    test('reaches a row the document places: words and cards', () {
      final ThemeRules rules = ThemeRules.of(_part(ids), day);
      final ExploreSection row = rules.applyTo(const [_placed]).single;
      expect(row.title('en'), 'Where it all began');
      expect(row.title('it'), 'Dove è cominciato');
      expect(row.title('fr'), 'Where it all began');
      expect(row.subtitle('en'), 'Firsts of everyday things');
      expect(row.source, {'ids': ids});
      // A section's own words are more particular than the theme's.
      final ExploreSection own = rules.apply(
        const ExploreSection(
          id: 'mine',
          block: 'origins',
          json: {'id': 'mine', 'block': 'origins', 'title': 'Own words'},
        ),
      );
      expect(own.title('en'), 'Own words');
      expect(own.subtitle('en'), 'Firsts of everyday things');
    });

    test('reaches a row the rota adds, and its days lay more over it', () {
      final Map<String, Object?> part = {
        ..._part(ids),
        'rota': {
          'order': ['origins', 'stories', 'debates'],
          'perDay': 1,
        },
      };
      final List<ExploreSection> page = [
        const ExploreSection(id: 'cover', block: 'cover'),
        _placed,
        const ExploreSection(id: 'top', block: 'top'),
        const ExploreSection(id: 'books', block: 'books'),
      ];
      // The rota turns: within three days origins is the day's one row.
      ExploreSection? found;
      DateTime? on;
      for (int i = 0; i < 3 && found == null; i++) {
        on = day.add(Duration(days: i));
        final List<ExploreSection> out = withDailyRows(
          page,
          on,
          goalPicked: true,
          themes: true,
          rules: ThemeRules.of(part, on),
        );
        // The document's own origins row gave way to the rota's.
        expect(out.where((s) => s.id == 'theme-origins-0'), isEmpty);
        expect(
          out.where((s) => s.id.startsWith('day-') && s.block != 'goal'),
          hasLength(1),
        );
        found = out.where((s) => s.id == 'day-origins').firstOrNull;
      }
      expect(found, isNotNull);
      expect(found!.title('en'), 'Where it all began');
      expect(found.source, {'ids': ids});
      expect(dailyBlocks(on!, rules: ThemeRules.of(part, on)), ['origins']);

      final DateTime eve = DateTime(2026, 12, 24);
      final ExploreSection xmas = ThemeRules.of(
        part,
        eve,
      ).apply(const ExploreSection(id: 'day-origins', block: 'origins'));
      expect(xmas.title('en'), 'Where Christmas came from');
      expect(xmas.subtitle('en'), 'Firsts of everyday things');
    });

    test('a theme that is off never appears, placed or by the rota', () {
      final Map<String, Object?> part = {
        'themes': {
          'origins': {'off': true},
        },
      };
      final List<ExploreSection> page = [
        const ExploreSection(id: 'cover', block: 'cover'),
        _placed,
        const ExploreSection(id: 'surprise-thu', block: 'origins'),
        const ExploreSection(id: 'top', block: 'top'),
      ];
      for (int i = 0; i < 30; i++) {
        final DateTime on = day.add(Duration(days: i));
        final ThemeRules rules = ThemeRules.of(part, on);
        expect(dailyBlocks(on, rules: rules), isNot(contains('origins')));
        for (final bool themes in [true, false]) {
          final List<ExploreSection> out = withDailyRows(
            rules.applyTo(page),
            on,
            goalPicked: true,
            themes: themes,
            rules: rules,
          );
          expect(out.where((s) => s.block == 'origins'), isEmpty);
        }
      }
      // And a day's span can turn it back on.
      final ThemeRules back = ThemeRules.of({
        'themes': {
          'origins': {
            'off': true,
            'dates': [
              {'from': '2026-12-17', 'until': '2026-12-17', 'off': false},
            ],
          },
        },
      }, day);
      expect(back.isOff('origins'), isFalse);
    });

    test('a document that says nothing changes nothing', () {
      for (int i = 0; i < 14; i++) {
        final DateTime on = day.add(Duration(days: i));
        expect(
          dailyBlocks(on, rules: ThemeRules.of(const {}, on)),
          dailyBlocks(on),
        );
      }
      expect(ThemeRules.of({'themes': 'no', 'rota': 3}, day).isEmpty, isTrue);
    });

    testWidgets('the cards it names, in its order, the unread first; a card '
        'missing is passed over, and too few are filled from the day', (
      tester,
    ) async {
      final app = await readyApp({
        // The third was read before the day was dealt.
        'knowit.seenIds': [ids[2]],
      });
      final CoreHost host = CoreHost(app);
      final ExploreShelves shelves = ExploreShelves.of(host);
      final List<Pill> dealt = shelves.mix.origins?.pills ?? const [];
      final ExploreSection named = ThemeRules.of(
        _part(ids),
        day,
      ).apply(const ExploreSection(id: 'day-origins', block: 'origins'));
      final List<Pill> got = shelves.themed(named, dealt);
      final List<String> unreadFirst = [
        for (final String id in ids)
          if (id != ids[2]) id,
        ids[2],
      ];
      expect(shelves.unread(PillBank.byId(ids[2])!), isFalse);
      expect(got.map((p) => p.id), unreadFirst);

      // One real card among ids that are nowhere: filled from the deal.
      final ExploreSection thin = ExploreSection(
        id: 'thin',
        block: 'origins',
        json: {
          'source': {
            'ids': ['no-such-card', ids.first, 'nor-this'],
          },
        },
      );
      final List<Pill> filled = shelves.themed(thin, dealt);
      expect(filled.first.id, ids.first);
      expect(filled.where((p) => p.id.startsWith('no')), isEmpty);
      expect(filled.length, greaterThanOrEqualTo(kThemeMinimum));
      expect(filled.skip(1).every(dealt.contains), isTrue);

      // A query narrows the theme's own cards.
      final ExploreSection history = ExploreSection(
        id: 'history-origins',
        block: 'origins',
        json: {
          'source': {
            'query': {
              'subjects': ['history'],
            },
          },
        },
      );
      final List<Pill> narrowed = shelves.themed(
        history,
        dealt,
        theme: (p) => fitsTheme(ShelfTheme.origins, p),
      );
      final int ofHistory = narrowed
          .where((p) => subjectKeyOf(p) == 'history')
          .length;
      expect(ofHistory, greaterThanOrEqualTo(kThemeMinimum));
    });

    testWidgets('drawn: its words over the row, its cards in it, its size', (
      tester,
    ) async {
      final app = await readyApp();
      final CoreHost host = CoreHost(app);
      final ExploreSection row = ThemeRules.of({
        'themes': {
          'origins': {
            'title': {'en': 'Where it all began'},
            'subtitle': {'en': 'Firsts of everyday things'},
            'source': {'ids': ids},
            'size': 'l',
            'style': {'accent': '#B3122E'},
          },
        },
      }, day).apply(const ExploreSection(id: 'day-origins', block: 'origins'));
      await pumpSections(tester, host, [row]);
      expect(find.text('Where it all began'), findsOneWidget);
      expect(find.text('Firsts of everyday things'), findsOneWidget);
      final OriginRow drawn = tester.widget(find.byType(OriginRow));
      expect(drawn.pills.map((p) => p.id).toSet(), ids.toSet());
      // `l`: the row a fifth taller than the 240 it always had.
      expect(tester.getSize(find.byType(SideRow)).height, closeTo(288, 0.5));
      final Text title = tester.widget(find.text('Where it all began'));
      expect(title.style?.color, const Color(0xFFB3122E));
    });
  });

  group('the reader\'s lean', () {
    final List<Pill> bank = PillBank.cards;

    test('at least half of a themed row is in the reader\'s areas where '
        'enough are, and the same every time that day', () {
      final bool Function(Pill) lean = readerLean(
        const [Goal.money],
        const ['decisions'],
      )!;
      var checked = 0;
      for (final ShelfTheme theme in [
        ShelfTheme.origins,
        ShelfTheme.debates,
        ShelfTheme.sharpest,
        ShelfTheme.practical,
        ShelfTheme.numbers,
      ]) {
        for (final int d in [20800, 20801, 20802]) {
          final ThemedShelf? row = dealTheme(theme, 0, bank, d, lean: lean);
          final List<Pill> theirs = [
            for (final Pill p in bank)
              if (fitsTheme(theme, p) && lean(p)) p,
          ];
          if (row == null || theirs.map((p) => p.topic).toSet().length < 2) {
            continue;
          }
          checked++;
          final int mine = row.pills.where(lean).length;
          expect(
            mine * 2,
            greaterThanOrEqualTo(row.pills.length),
            reason: '${theme.name} on $d',
          );
          // Not all of it: the row keeps anybody's cards too.
          if (bank.where((p) => fitsTheme(theme, p) && !lean(p)).length > 8) {
            expect(mine, lessThan(row.pills.length), reason: theme.name);
          }
          expect(dealTheme(theme, 0, bank, d, lean: lean)!.pills, row.pills);
        }
      }
      expect(checked, greaterThan(5));
    });

    test('without areas or skills the deal is everybody\'s, unchanged', () {
      expect(readerLean(const [], const []), isNull);
      final ExploreMix plain = dealExploreMix(
        bank: bank,
        pool: bank,
        day: 20800,
        on: DateTime(2026, 12, 17),
      );
      final ExploreMix none = dealExploreMix(
        bank: bank,
        pool: bank,
        day: 20800,
        on: DateTime(2026, 12, 17),
        lean: readerLean(const [], const []),
      );
      List<String> ids(ExploreMix m) => [
        ...?m.origins?.pills.map((p) => p.id),
        ...?m.debates?.pills.map((p) => p.id),
        ...?m.stories?.pills.map((p) => p.id),
        ...m.didYouKnow.map((p) => p.id),
        ...m.whatIf.map((p) => p.id),
      ];
      expect(ids(none), ids(plain));
      // pickLeaning without a lean is the old deal: the subject rule, then
      // the rest in order.
      final List<Pill> some = bank.take(40).toList();
      expect(pickLeaning(some, count: 8, perTopic: 2), [
        ...() {
          final out = <Pill>[];
          final per = <String, int>{};
          for (final p in some) {
            if ((per[p.topic] ?? 0) >= 2) continue;
            out.add(p);
            per[p.topic] = (per[p.topic] ?? 0) + 1;
            if (out.length == 8) break;
          }
          for (final p in some) {
            if (out.length == 8) break;
            if (!out.contains(p)) out.add(p);
          }
          return out;
        }(),
      ]);
    });

    test('a reader with areas gets a mix leaning to them', () {
      final bool Function(Pill) lean = readerLean(const [
        Goal.health,
      ], const [])!;
      final ExploreMix plain = dealExploreMix(
        bank: bank,
        pool: bank,
        day: 20800,
        on: DateTime(2026, 12, 17),
      );
      final ExploreMix leaned = dealExploreMix(
        bank: bank,
        pool: bank,
        day: 20800,
        on: DateTime(2026, 12, 17),
        lean: lean,
      );
      int share(ExploreMix m) => [
        ...?m.origins?.pills,
        ...?m.debates?.pills,
        ...?m.sharpest?.pills,
        ...m.didYouKnow,
        ...m.whatIf,
      ].where(lean).length;
      expect(share(leaned), greaterThan(share(plain)));
    });
  });

  group('a special theme', () {
    final Map<String, Object?> christmas = {
      'id': 'christmas',
      'audience': {'from': '2026-12-20', 'until': '2026-12-26'},
      'accent': '#B3122E',
      'tint': '#1E5B3A',
      'banner': {
        'kicker': {'en': 'Christmas week'},
        'title': {'en': 'Twelve cards of Christmas'},
        'subtitle': {'en': 'Where the tree and the carols came from'},
        'art': 'snow',
      },
      'after': 'cover',
      'sections': [
        {'id': 'xmas-origins', 'block': 'origins', 'size': 'l'},
      ],
      'themes': {
        'origins': {
          'title': {'en': 'Where Christmas came from'},
        },
      },
    };
    final Map<String, Object?> part = {
      'themes': {
        'origins': {
          'subtitle': {'en': 'Firsts'},
        },
      },
      'events': [christmas],
    };
    final List<ExploreSection> page = [
      const ExploreSection(id: 'three', block: 'three'),
      const ExploreSection(id: 'cover', block: 'cover'),
      const ExploreSection(id: 'top', block: 'top'),
    ];

    test('is the day\'s on its days only', () {
      expect(ExploreEvent.of(part, _at(DateTime(2026, 12, 19))), isNull);
      expect(ExploreEvent.of(part, _at(DateTime(2026, 12, 27))), isNull);
      expect(
        ExploreEvent.of(part, _at(DateTime(2026, 12, 20)))?.id,
        'christmas',
      );
      expect(
        ExploreEvent.of(part, _at(DateTime(2026, 12, 26)))?.id,
        'christmas',
      );
      expect(ExploreEvent.of(const {}, _at(DateTime(2026, 12, 24))), isNull);
    });

    test('its banner opens the page, its sections follow what it names, '
        'in its colour, and its themes lie over the document\'s', () {
      final ExploreEvent event = ExploreEvent.of(
        part,
        _at(DateTime(2026, 12, 24)),
      )!;
      final List<ExploreSection> out = event.into(page);
      expect(out.map((s) => s.id), [
        'event-christmas',
        'three',
        'cover',
        'xmas-origins',
        'top',
      ]);
      expect(out.first.block, 'event');
      expect(out.first.json['accent'], '#B3122E');
      expect(out[3].style['accent'], '#B3122E');
      final ThemeRules rules = ThemeRules.of(
        event.overPart(part),
        DateTime(2026, 12, 24),
      );
      final ExploreSection row = rules.apply(out[3]);
      expect(row.title('en'), 'Where Christmas came from');
      expect(row.subtitle('en'), 'Firsts');
    });

    test('on a page with the day\'s rota, its rows stay its own and the '
        'rota adds no second row of their block', () {
      final Map<String, Object?> live = {
        ...part,
        'daily': true,
        'dailyThemes': true,
        'rota': {
          'order': ['origins', 'stories'],
          'perDay': 2,
        },
      };
      final DateTime eve = DateTime(2026, 12, 24);
      final List<ExploreSection> out = dayPage(
        [...page, _placed],
        live,
        eve,
        event: ExploreEvent.of(live, _at(eve)),
        goalPicked: true,
      );
      expect(out.first.id, 'event-christmas');
      final List<ExploreSection> origins = [
        for (final s in out)
          if (s.block == 'origins') s,
      ];
      expect(origins.map((s) => s.id), ['xmas-origins']);
      expect(origins.single.title('en'), 'Where Christmas came from');
      expect(out.map((s) => s.id), contains('day-stories'));
      // After its days, none of it.
      final DateTime after = DateTime(2026, 12, 27);
      final List<ExploreSection> later = dayPage(
        [...page, _placed],
        live,
        after,
        event: ExploreEvent.of(live, _at(after)),
        goalPicked: true,
      );
      expect(
        later.where((s) => s.id.contains('xmas') || s.block == 'event'),
        isEmpty,
      );
    });

    testWidgets('its banner is drawn, filled, with its words', (tester) async {
      final app = await readyApp();
      final ExploreEvent event = ExploreEvent.of(
        part,
        _at(DateTime(2026, 12, 24)),
      )!;
      await pumpSections(tester, CoreHost(app), [event.bannerSection!]);
      expect(find.text('Twelve cards of Christmas'), findsOneWidget);
      expect(
        find.text('Where the tree and the carols came from'),
        findsOneWidget,
      );
      expect(find.byType(EventBanner), findsOneWidget);
    });
  });
}
