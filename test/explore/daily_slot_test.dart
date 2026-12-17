// The top slot of Explore and of each subject's page (Today's challenge,
// Today's three), as the remote document plays it (daily_slot.dart): picks
// per subject and per day, by card ids or a filter, in a format and at a
// height; the build's own day where none is set, a subject's three picked
// for the reader from the subject's own; what a tap on each card opens,
// with a safe fallback for what this build does not know; and a card that
// hugs what it holds, never a band of nothing under its last line.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/explore_mix.dart' show subjectKeyOf;
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart' show dateKey;
import 'package:astuto/explore/blocks/bets/answers.dart' show plainResponse;
import 'package:astuto/explore/blocks/bets/bets_day.dart';
import 'package:astuto/explore/blocks/bets/daily_deal.dart';
import 'package:astuto/explore/blocks/bets/daily_slot.dart';
import 'package:astuto/explore/blocks/bets/deal.dart' show BetSection, answerOf;
import 'package:astuto/explore/blocks/bets/three.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/daily_crowd.dart';

import 'bets_host.dart';

final DateTime today = DateTime(2026, 12, 17, 10);
final AppLocalizations en = lookupAppLocalizations(const Locale('en'));

/// A host that tells a story played apart from a card opened.
class SlotHost extends BetsTestHost {
  SlotHost(super.app, {super.subject}) : super(records: true);

  final List<String> stories = [];

  @override
  void playStory(
    ExploreSection section,
    List<Pill> shelf,
    Pill pill,
    Rect? from,
  ) => stories.add(pill.id);
}

Future<SlotHost> start(WidgetTester tester, {String? subject}) async {
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
  // ignore: invalid_use_of_visible_for_testing_member
  BetsDay.resetForTest(clock: () => today);
  // ignore: invalid_use_of_visible_for_testing_member
  ThreeDays.resetForTest();
  final AppState app = AppState(clock: () => today);
  await tester.runAsync(app.init);
  await tester.runAsync(BetsDay.instance.load);
  await tester.runAsync(ThreeDays.instance.load);
  return SlotHost(app, subject: subject);
}

List<Pill> playable(String subject) => [
  for (final Pill p in PillBank.cards)
    if (subjectKeyOf(p) == subject && dailyKindOf(p) != null) p,
];

Map<String, Object?> section([Map<String, Object?>? slot]) => {
  'id': 'three',
  'block': 'three',
  'slot': ?slot,
};

List<String> dealt(SlotHost host, Map<String, Object?> json) {
  const ThreeBlock block = ThreeBlock();
  final BetSection shelf = BetSection(ExploreSection.fromJson(json));
  return [
    for (final Pill p in block.cardsOf(host, shelf, block.gameOf(host)!)) p.id,
  ];
}

Future<void> settle(WidgetTester tester) async {
  for (int f = 0; f < 10; f++) {
    await tester.pump(const Duration(milliseconds: 80));
  }
}

Future<void> show(
  WidgetTester tester,
  SlotHost host,
  Map<String, Object?> json, {
  Size size = const Size(402, 874),
  EdgeInsets insets = const EdgeInsets.only(top: 62, bottom: 34),
  Brightness brightness = Brightness.dark,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  final FakeViewPadding padding = FakeViewPadding(
    top: insets.top * 3,
    bottom: insets.bottom * 3,
  );
  tester.view.padding = padding;
  tester.view.viewPadding = padding;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    betsApp(
      Scaffold(
        body: SafeArea(
          child: BetsPage(
            host: host,
            sections: [ExploreSection.fromJson(json)],
          ),
        ),
      ),
      brightness: brightness,
      locale: locale,
      phone: size,
    ),
  );
  await settle(tester);
}

void lay(Pill p, int i, {bool right = true}) {
  final String said = switch (p.challenge) {
    PickOne(:final correct, :final options) =>
      '${right ? correct : (correct + 1) % options.length}',
    _ => plainResponse((answerOf(p)?.value ?? 50).roundToDouble()),
  };
  BetsDay.instance.place(
    Bet(
      kind: kDailyBet,
      section: 'three',
      pill: p.id,
      said: said,
      right: p.challenge.accepts(said),
      facts: {
        'pts': dailyPoints(p, said),
        'step': i + 1,
        'of': 3,
        'game': 'three',
      },
      at: today.millisecondsSinceEpoch,
    ),
  );
}

/// The empty room under the last thing on the card, in points.
double bandUnder(WidgetTester tester, Finder last) {
  final Finder card = find.byWidgetPredicate(
    (w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('three-card-'),
  );
  expect(card, findsOneWidget);
  return tester.getRect(card).bottom - tester.getRect(last).bottom;
}

void main() {
  setUpAll(loadBetsFonts);
  setUp(() => DailyCrowd.useForTest(null));
  tearDown(() => DailyCrowd.useForTest(null, on: false));

  group('which cards', () {
    testWidgets('a pick for the subject and the day: its cards, in order; '
        'another day or subject: the build\'s own', (tester) async {
      final SlotHost host = await start(tester, subject: 'Nature');
      final List<Pill> nature = playable('nature');
      final Pill art = playable('art').first;
      final List<String> ids = [
        nature[5].id,
        art.id,
        nature[2].id,
        nature[9].id,
        nature[1].id,
      ];
      final Map<String, Object?> json = section({
        'picks': [
          {'subject': 'nature', 'date': '2026-12-17', 'ids': ids},
        ],
      });
      // Art's card is never on Nature's page; four of Nature's played.
      expect(dealt(host, json), [
        nature[5].id,
        nature[2].id,
        nature[9].id,
        nature[1].id,
      ]);
      expect(
        const ThreeBlock()
            .gameOf(host, BetSection(ExploreSection.fromJson(json)))!
            .size,
        4,
      );

      final SlotHost other = await start(tester, subject: 'Nature');
      final Map<String, Object?> tomorrow = section({
        'picks': [
          {'subject': 'nature', 'date': '2026-12-18', 'ids': ids},
          {'subject': 'space', 'ids': ids},
        ],
      });
      expect(dealt(other, tomorrow), [
        for (final Pill p in DailyDeal.personal(
          today,
          'nature',
          const DailyReader(),
        ))
          p.id,
      ]);
    });

    testWidgets('a filter, ranges and weekdays; "*" for every subject\'s page, '
        '"all" for Explore', (tester) async {
      final SlotHost host = await start(tester, subject: 'Nature');
      final List<String> cards = dealt(
        host,
        section({
          'picks': [
            {
              'subject': 'all',
              'count': 1,
              'filter': {
                'kinds': ['trueOrFalse'],
              },
            },
            {
              'subject': '*',
              'from': '2026-12-10',
              'until': '2026-12-20',
              'weekdays': [4],
              'count': 2,
              'filter': {
                'kinds': ['trueOrFalse'],
              },
            },
          ],
        }),
      );
      expect(cards, hasLength(2));
      for (final String id in cards) {
        final Pill p = PillBank.byId(id)!;
        expect(subjectKeyOf(p), 'nature');
        expect(slotKindOf(p), 'trueOrFalse');
      }

      final SlotHost all = await start(tester);
      final List<String> five = dealt(
        all,
        section({
          'picks': [
            {
              'subject': 'all',
              'count': 4,
              'filter': {
                'kinds': ['trueOrFalse'],
              },
            },
          ],
        }),
      );
      expect(five, hasLength(4));
      expect(
        five.every((id) => slotKindOf(PillBank.byId(id)!) == 'trueOrFalse'),
        isTrue,
      );
    });

    testWidgets('what this build does not know falls back to its own day', (
      tester,
    ) async {
      final SlotHost host = await start(tester, subject: 'Nature');
      final List<String> own = [
        for (final Pill p in DailyDeal.personal(
          today,
          'nature',
          const DailyReader(),
        ))
          p.id,
      ];
      expect(
        dealt(
          host,
          section({
            'picks': [
              {
                'subject': 'nature',
                'format': 'hologram',
                'ids': [playable('nature')[7].id],
              },
            ],
          }),
        ),
        own,
      );
      final SlotHost again = await start(tester, subject: 'Nature');
      expect(
        dealt(
          again,
          section({
            'picks': [
              {
                'subject': 'nature',
                'ids': ['no-such-card', playable('art').first.id],
              },
            ],
          }),
        ),
        own,
      );
      final SlotHost third = await start(tester, subject: 'Nature');
      expect(dealt(third, section({'picks': 'nonsense', 'height': 7})), own);
    });

    testWidgets('a subject\'s own three, always its own, leant to the reader', (
      tester,
    ) async {
      for (final String subject in ['nature', 'space', 'history', 'maths']) {
        final List<Pill> three = DailyDeal.personal(
          today,
          subject,
          const DailyReader(),
        );
        expect(three, hasLength(3));
        expect(three.every((p) => subjectKeyOf(p) == subject), isTrue);
        expect(three.every((p) => dailyKindOf(p) != null), isTrue);
        // Never the five's card of the subject.
        final List<Pill> run = DailyDeal.run(subject, today, 4);
        expect(three, isNot(contains(run[3])));
      }
      // What the reader read is put after what they have not.
      final List<Pill> first = DailyDeal.personal(
        today,
        'nature',
        const DailyReader(),
      );
      final List<Pill> after = DailyDeal.personal(
        today,
        'nature',
        DailyReader(seen: {for (final Pill p in first) p.id}),
      );
      expect(after.toSet().intersection(first.toSet()), isEmpty);
      // A reader right in the subject is dealt harder cards than one
      // starting out.
      final List<Pill> nature = playable('nature');
      final Map<String, String> right = {
        for (final Pill p
            in nature.where((p) => p.challenge is PickOne).take(8))
          p.id: '${(p.challenge as PickOne).correct}',
      };
      int hardness(List<Pill> cards) =>
          cards.fold(0, (s, p) => s + p.difficulty.index);
      expect(
        hardness(
          DailyDeal.personal(today, 'nature', DailyReader(answered: right)),
        ),
        greaterThanOrEqualTo(
          hardness(DailyDeal.personal(today, 'nature', const DailyReader())),
        ),
      );
      expect(
        DailyReader(answered: right).levelIn('nature', PillBank.cards),
        Difficulty.hard,
      );
    });
  });

  group('the words', () {
    testWidgets('picked for the reader says so; a remote pick is the same for '
        'everyone; the document\'s own words over both', (tester) async {
      SlotHost host = await start(tester, subject: 'Nature');
      await show(tester, host, section());
      expect(find.text(en.threePicked), findsOneWidget);
      expect(find.text(en.threeSame), findsNothing);

      final List<Pill> nature = playable('nature');
      host = await start(tester, subject: 'Nature');
      await show(
        tester,
        host,
        section({
          'picks': [
            {
              'subject': 'nature',
              'ids': [for (final p in nature.take(3)) p.id],
            },
          ],
        }),
      );
      expect(find.text(en.threeSame), findsOneWidget);

      host = await start(tester, subject: 'Nature');
      await show(
        tester,
        host,
        section({
          'title': {'en': 'Winter three'},
          'picks': [
            {
              'subject': 'nature',
              'ids': [nature[0].id, nature[1].id],
              'subtitle': 'Two on snow',
              'line': {'en': 'Picked by the editors.', 'it': 'Scelte da noi.'},
            },
          ],
        }),
      );
      expect(find.text('WINTER THREE'), findsOneWidget);
      expect(find.text('Two on snow'), findsOneWidget);
      expect(find.text('Picked by the editors.'), findsOneWidget);
      expect(find.text(en.threeStep(1, 2).toUpperCase()), findsOneWidget);
    });

    testWidgets('a game of another number is played and scored, never sent '
        'to be counted as the day\'s three', (tester) async {
      final MemoryDailyStore store = MemoryDailyStore(
        judge: (id, said) {
          final Pill p = PillBank.byId(id)!;
          return (
            right: p.challenge.accepts(said),
            points: dailyPoints(p, said),
            pick: null,
            guess: null,
          );
        },
      );
      DailyCrowd.useForTest(store);
      final SlotHost host = await start(tester, subject: 'Nature');
      final Pill one = playable('nature')
          .firstWhere((p) => p.challenge is PickOne);
      final DailyGame game = DailyGame.three(dateKey(today), 'nature', size: 1);
      expect(game.countable([one]), isFalse);
      expect(
        DailyGame.three(
          dateKey(today),
          'nature',
        ).countable(playable('nature').take(3).toList()),
        isTrue,
      );
      await show(
        tester,
        host,
        section({
          'picks': [
            {
              'subject': 'nature',
              'ids': [one.id],
            },
          ],
        }),
      );
      await tester.tap(find.byKey(ValueKey('three-option-${one.id}-0')));
      await settle(tester);
      await tester.tap(find.byKey(ValueKey('three-lock-${one.id}')));
      await settle(tester);
      expect(host.app.answerFor(one.id), isNotNull);
      expect(store.sent, isEmpty);
    });
  });

  group('the layout', () {
    const List<(Size, EdgeInsets)> phones = [
      (Size(375, 667), EdgeInsets.only(top: 20)),
      (Size(402, 874), EdgeInsets.only(top: 62, bottom: 34)),
      (Size(440, 956), EdgeInsets.only(top: 62, bottom: 34)),
    ];
    for (final (Size size, EdgeInsets insets) in phones) {
      for (final Brightness b in Brightness.values) {
        for (final String lang in ['en', 'de']) {
          testWidgets('no band under the last line, ${size.width.toInt()} '
              '${b.name} $lang', (tester) async {
            final List<Pill> nature = playable('nature');
            final Pill share = nature.firstWhere(
              (p) => dailyKindOf(p) == DailyKind.share,
            );
            final List<Pill> long = [
              for (final Pill p in nature)
                if (p.challenge is PickOne) p,
            ]..sort((a, c) => c.question.length.compareTo(a.question.length));
            for (final List<Pill> cards in [
              long.take(3).toList(),
              [share, long[3], long[4]],
            ]) {
              for (final String state in ['open', 'picked', 'laid', 'third']) {
                final SlotHost host = await start(tester, subject: 'Nature');
                final Map<String, Object?> json = {
                  'id': 'three',
                  'block': 'three',
                  'source': {
                    'ids': [for (final p in cards) p.id],
                  },
                };
                int step = 0;
                switch (state) {
                  case 'picked':
                    BetsDay.instance.keepDraft(
                      BetsDay.draftKey(kDailyBet, cards[0].id),
                      cards[0].challenge is PickOne ? {'o': 1} : {'g': 30},
                    );
                  case 'laid':
                    lay(cards[0], 0, right: false);
                  case 'third':
                    lay(cards[0], 0);
                    lay(cards[1], 1);
                    BetsDay.instance.keepDraft('daily:three-nature:at', 2);
                    step = 2;
                }
                await show(
                  tester,
                  host,
                  json,
                  size: size,
                  insets: insets,
                  brightness: b,
                  locale: Locale(lang),
                );
                expect(tester.takeException(), isNull, reason: state);
                final bool laid = state == 'laid';
                final Finder last = laid
                    ? find.byKey(const ValueKey('three-next'))
                    : find.byKey(const ValueKey('three-line'));
                expect(
                  last,
                  findsOneWidget,
                  reason: '$state ${cards[step].id}',
                );
                // The card's padding is 18: anything past 24 is a band.
                expect(
                  bandUnder(tester, last),
                  lessThanOrEqualTo(24),
                  reason: state,
                );
              }
            }
          });
        }
      }
    }

    testWidgets('done: the result hugs its last row', (tester) async {
      final SlotHost host = await start(tester, subject: 'Nature');
      final List<Pill> cards = playable('nature').take(3).toList();
      for (final (int i, Pill p) in cards.indexed) {
        lay(p, i);
      }
      BetsDay.instance.keepDraft('daily:three-nature:at', 3);
      await show(tester, host, {
        'id': 'three',
        'block': 'three',
        'source': {
          'ids': [for (final p in cards) p.id],
        },
      });
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('three-result')), findsOneWidget);
    });

    testWidgets('tall and hero take the room asked for, the controls at the '
        'foot; compact and standard hug', (tester) async {
      double cardHeight() => tester
          .getSize(
            find.byWidgetPredicate(
              (w) =>
                  w.key is ValueKey<String> &&
                  (w.key! as ValueKey<String>).value.startsWith('three-card-'),
            ),
          )
          .height;
      final Map<String, double> heights = {};
      for (final String h in ['compact', 'standard', 'tall', 'hero']) {
        final SlotHost host = await start(tester, subject: 'Nature');
        final Pill p = playable(
          'nature',
        ).firstWhere((p) => p.challenge is PickOne && p.question.length < 70);
        await show(
          tester,
          host,
          section({
            'height': h,
            'picks': [
              {
                'subject': 'nature',
                'ids': [p.id],
              },
            ],
          }),
        );
        expect(tester.takeException(), isNull);
        heights[h] = cardHeight();
        expect(
          bandUnder(tester, find.byKey(const ValueKey('three-line'))),
          lessThanOrEqualTo(24),
          reason: h,
        );
      }
      expect(heights['compact']!, lessThanOrEqualTo(heights['standard']!));
      expect(heights['tall']!, greaterThan(heights['standard']!));
      // The screen under the status and home bars, less a margin.
      expect(heights['hero']!, closeTo(874 - 62 - 34 - 24 - 48, 1));
    });
  });

  group('what a tap opens', () {
    Future<SlotHost> cover(
      WidgetTester tester,
      Map<String, Object?> pick, {
      String subject = 'Nature',
    }) async {
      final SlotHost host = await start(tester, subject: subject);
      await show(
        tester,
        host,
        section({
          'picks': [
            {'subject': '*', ...pick},
          ],
        }),
      );
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('slot-cover')), findsOneWidget);
      return host;
    }

    testWidgets('a story plays as one, a film as one, a card opens', (
      tester,
    ) async {
      final Pill p = playable('nature')[3];
      SlotHost host = await cover(tester, {
        'format': 'story',
        'ids': [p.id],
      });
      await tester.tap(find.byKey(const ValueKey('slot-open')));
      expect(host.stories, [p.id]);
      expect(find.text(en.fiveStart), findsOneWidget);

      host = await cover(tester, {
        'format': 'video',
        'ids': ['video-eratosthenes'],
      }, subject: 'History');
      expect(find.text(en.slotWatch), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('slot-open')));
      expect(host.opened.single.$2, 'video-eratosthenes');

      final List<Pill> three = playable('nature').take(3).toList();
      host = await cover(tester, {
        'format': 'card',
        'cards': [
          {'id': three[0].id},
          {'id': three[1].id, 'opens': 'story'},
          {'id': three[2].id, 'opens': 'teleport'},
        ],
      });
      await tester.tap(find.byKey(ValueKey('slot-row-${three[1].id}')));
      expect(host.stories, [three[1].id]);
      // An `opens` this build does not know opens the card.
      await tester.tap(find.byKey(ValueKey('slot-row-${three[2].id}')));
      await tester.tap(find.byKey(const ValueKey('slot-open')));
      expect(host.opened.map((o) => o.$2), [three[2].id, three[0].id]);
    });

    testWidgets('a link goes where it says; to nothing this build has, the '
        'card', (tester) async {
      final Pill p = playable('nature')[2];
      SlotHost host = await cover(tester, {
        'format': 'link',
        'ids': [p.id],
        'link': {'subject': 'space'},
      });
      await tester.tap(find.byKey(const ValueKey('slot-open')));
      expect(host.subjects, ['Space']);
      expect(host.opened, isEmpty);

      host = await cover(tester, {
        'format': 'link',
        'ids': [p.id],
        'link': {'course': 'no-such-course'},
      });
      await tester.tap(find.byKey(const ValueKey('slot-open')));
      expect(host.opened.single.$2, p.id);
    });

    testWidgets('a video pick on a page with no film: the build\'s own day', (
      tester,
    ) async {
      final SlotHost host = await start(tester, subject: 'Nature');
      expect(
        dealt(
          host,
          section({
            'picks': [
              {
                'subject': 'nature',
                'format': 'video',
                'ids': ['video-eratosthenes'],
              },
            ],
          }),
        ),
        [
          for (final Pill p in DailyDeal.personal(
            today,
            'nature',
            const DailyReader(),
          ))
            p.id,
        ],
      );
    });

    testWidgets('the result\'s rows open as the pick says', (tester) async {
      final SlotHost host = await start(tester, subject: 'Nature');
      final List<Pill> cards = playable('nature').take(3).toList();
      for (final (int i, Pill p) in cards.indexed) {
        lay(p, i);
      }
      BetsDay.instance.keepDraft('daily:three-nature:at', 3);
      await show(
        tester,
        host,
        section({
          'picks': [
            {
              'subject': 'nature',
              'opens': 'story',
              'cards': [
                for (final p in cards) {'id': p.id},
              ],
            },
          ],
        }),
      );
      await tester.tap(find.byKey(const ValueKey('three-why')));
      await settle(tester);
      expect(host.stories, [cards.first.id]);
    });
  });
}
