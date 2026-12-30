// The screens from the server (lib/remote/remote_screens.dart): Profile's
// sections, the paywall's look, plan and headline, the first run's steps,
// the challenges' games, the nudge's words and the app's looks — each as
// the document says where this build can take it, and exactly as built
// wherever it cannot: no part, a part of the wrong kind, a key, an id or a
// value this build does not know.
//
//   flutter test test/remote_screens_test.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/first_days.dart';
import 'package:astuto/data/pills_repository.dart' show dateKey;
import 'package:astuto/explore/blocks/core/quick_games_block.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/l10n/app_localizations_en.dart';
import 'package:astuto/l10n/app_localizations_it.dart';
import 'package:astuto/models/reminder.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/remote/remote_screens.dart';
import 'package:astuto/screens/personalize_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/state/debug_looks.dart';

int _docs = 0;

/// Takes up a document of [parts], the rest as built.
void _take(Map<String, Object?> parts) => Remote.adopt(
  RemoteConfig.parse(
    jsonEncode({'schema': 1, 'hash': 'screens-${_docs++}', ...parts}),
  ),
);

RemoteContext _at({
  bool plus = false,
  bool trial = false,
  int days = 3,
  String language = 'en',
}) => RemoteContext(
  platform: 'ios',
  build: 12,
  language: language,
  plus: plus,
  daysSinceInstall: days,
  now: DateTime(2026, 12, 24, 10),
  trial: trial,
);

void main() {
  setUp(() {
    Remote.reset();
    Remote.who = null;
  });
  tearDown(() {
    Remote.reset();
    Remote.who = null;
  });

  group('words and layouts', () {
    test('words for every language, or by language with English after', () {
      expect(remoteText('Hi', 'it'), 'Hi');
      expect(remoteText({'en': 'Hi', 'it': 'Ciao'}, 'it'), 'Ciao');
      expect(remoteText({'en': 'Hi', 'it': 'Ciao'}, 'de'), 'Hi');
      expect(remoteText({'it': 'Ciao'}, 'de'), isNull);
      expect(remoteText('', 'en'), isNull);
      expect(remoteText('x' * 50, 'en', max: 10), isNull);
      expect(remoteText(7, 'en'), isNull);
    });

    test('the first layout that lets the reader in is theirs', () {
      _take({
        'profile': {
          'layouts': [
            {
              'audience': {'plus': true},
              'order': ['library'],
            },
            {
              'audience': {'trial': true},
              'order': ['cards'],
            },
          ],
          'order': ['more'],
        },
      });
      expect(ProfileLayout.order(at: _at(plus: true)), ['library']);
      expect(ProfileLayout.order(at: _at(trial: true)), ['cards']);
      expect(ProfileLayout.order(at: _at()), ['more']);
      // Nobody known yet: only what is for everybody.
      expect(ProfileLayout.order(), ['more']);
    });

    test(
      'arranging: named first, the rest as built, hidden gone, kept kept',
      () {
        final List<(String, String)> built = [
          for (final s in ['a', 'b', 'c', 'd']) (s, s),
        ];
        expect(
          arrangeRemote(built, order: ['c', 'zz', 'a', 'c'], hidden: {'b'}),
          ['c', 'a', 'd'],
        );
        expect(arrangeRemote(built, hidden: {'a', 'b'}, keep: {'a'}), [
          'a',
          'c',
          'd',
        ]);
      },
    );
  });

  group('Profile', () {
    test('as built with no part, or a part of the wrong kind', () {
      expect(ProfileLayout.order(), isEmpty);
      expect(ProfileLayout.hidden(), isEmpty);
      _take({'profile': 'library first'});
      expect(ProfileLayout.order(), isEmpty);
      _take({
        'profile': {'order': 'library', 'hidden': 3, 'titles': []},
      });
      expect(ProfileLayout.order(), isEmpty);
      expect(ProfileLayout.hidden(), isEmpty);
      expect(ProfileLayout.title('library', 'en'), isNull);
    });

    test('the plan and the policy are never hidden', () {
      _take({
        'profile': {
          'hidden': ['account', 'about', 'takeaways', 'unknown'],
        },
      });
      expect(ProfileLayout.hidden(), {'takeaways', 'unknown'});
      final List<String> shown = ProfileLayout.arrange([
        for (final s in ProfileLayout.sections) (s, s),
      ]);
      expect(shown, containsAll(['account', 'about']));
      expect(shown, isNot(contains('takeaways')));
    });

    test('what stands behind the gear: as built, as said, or nothing', () {
      expect(ProfileLayout.settings(), ProfileLayout.builtSettings);
      _take({
        'profile': {
          'settings': ['nudge', 'top', 'unknown'],
        },
      });
      expect(ProfileLayout.settings(), {'nudge'});
      _take({
        'profile': {'settings': <String>[]},
      });
      expect(ProfileLayout.settings(), isEmpty);
    });

    test('a title only where there is a head, in the reader\'s language', () {
      _take({
        'profile': {
          'titles': {
            'library': {'en': 'Your shelf', 'it': 'Il tuo scaffale'},
            'plus': 'Buy',
          },
        },
      });
      expect(ProfileLayout.title('library', 'it'), 'Il tuo scaffale');
      expect(ProfileLayout.title('library', 'fr'), 'Your shelf');
      expect(ProfileLayout.title('plus', 'en'), isNull);
    });
  });

  group('the paywall', () {
    test('look, plan, offering and headline, each as the server says', () {
      _take({
        'paywall': {
          'look': 'b',
          'plan': 'month',
          'offering': 'winter',
          'headlines': {
            '*': {
              'title': {'en': 'Know more by spring'},
              'mark': {'en': 'spring'},
              'line': {'en': 'Every card.'},
            },
            'journey': {
              'title': {'en': 'See your record'},
              'mark': {'en': 'nothing like it'},
            },
          },
        },
      });
      expect(PaywallRemote.look(), 'b');
      expect(DebugLooks.paywallPicked, PaywallLook.b);
      expect(PaywallRemote.plan(), 'month');
      expect(PaywallRemote.offering(), 'winter');
      final h = PaywallRemote.headline('archive', 'en')!;
      expect(h.title, 'Know more by spring');
      expect(h.mark, 'spring');
      expect(h.line, 'Every card.');
      // A painted word that is not in the title paints nothing; no line
      // keeps the build's.
      final j = PaywallRemote.headline('journey', 'en')!;
      expect(j.mark, isNull);
      expect(j.line, isNull);
    });

    test('what the first screen shows and names, by the server', () {
      expect(PaywallRemote.points(), isEmpty);
      expect(PaywallRemote.cards(), isEmpty);
      _take({
        'paywall': {
          'points': ['books', 'a thing no build has', 'ask', 'books', 3],
          'cards': ['nature-2', 'nature-2', 'economics-4'],
          'courses': ['body-sleep'],
          'books': 'quiet',
        },
      });
      expect(PaywallRemote.points(), ['books', 'ask']);
      expect(PaywallRemote.cards(), ['nature-2', 'economics-4']);
      expect(PaywallRemote.courses(), ['body-sleep']);
      expect(PaywallRemote.books(), isEmpty);
    });

    test('as built wherever the build cannot take it', () {
      expect(DebugLooks.paywallPicked, DebugLooks.paywallShips);
      _take({
        'paywall': {
          'look': 'z',
          'plan': 'week',
          'offering': 'bad id!',
          'headlines': {
            '*': {'mark': 'x'},
          },
          'price': '0.99',
        },
      });
      expect(PaywallRemote.look(), isNull);
      expect(DebugLooks.paywallPicked, DebugLooks.paywallShips);
      expect(PaywallRemote.plan(), isNull);
      expect(PaywallRemote.offering(), isNull);
      expect(PaywallRemote.headline('journey', 'en'), isNull);
    });
  });

  group('the first run', () {
    test('as built: the few questions, then the loved behind its switch', () {
      expect(OnboardingRemote.next(null, lovesOn: true), 'personalize');
      expect(OnboardingRemote.next('personalize', lovesOn: true), 'loves');
      expect(OnboardingRemote.next('loves', lovesOn: true), isNull);
      expect(OnboardingRemote.next('personalize', lovesOn: false), isNull);
      expect(OnboardingRemote.pagesFor(), OnboardingRemote.pages);
    });

    test('the server\'s order, and none at all', () {
      _take({
        'onboarding': {
          'steps': ['loves', 'personalize', 'quiz'],
          'personalize': ['goal', 'why', 'goal', 'mood'],
        },
      });
      expect(OnboardingRemote.next(null, lovesOn: true), 'loves');
      expect(OnboardingRemote.next('loves', lovesOn: true), 'personalize');
      expect(OnboardingRemote.next('personalize', lovesOn: true), isNull);
      // The switch still holds the loved back.
      expect(OnboardingRemote.next(null, lovesOn: false), 'personalize');
      expect(OnboardingRemote.pagesFor(), ['goal', 'why']);
      _take({
        'onboarding': {'steps': <String>[], 'personalize': <String>[]},
      });
      expect(OnboardingRemote.next(null, lovesOn: true), isNull);
      expect(OnboardingRemote.pagesFor(), OnboardingRemote.pages);
    });

    test('the opening is the build\'s until the server lists one', () {
      expect(OnboardingRemote.opening(), isNull);
      expect(firstDays, same(kFirstDays));
      // Too few this build knows, and its own list stands.
      _take({
        'onboarding': {
          'opening': {
            '1': ['no-such-card', kFirstDays.first.id],
          },
        },
      });
      expect(OnboardingRemote.opening(), hasLength(2));
      expect(firstDays, same(kFirstDays));
      // Fifteen it knows, in the server's order and on the server's days.
      final List<String> ids = [for (final c in kFirstDays.reversed) c.id];
      _take({
        'onboarding': {
          'opening': {
            '1': ids.sublist(0, 5),
            '2': ids.sublist(5, 10),
            '3': [...ids.sublist(10, 15), ids.first],
            'more': ids.sublist(15, 17),
          },
        },
      });
      expect([for (final c in firstDays) c.id], ids.sublist(0, 17));
      expect(
        [for (final c in firstDays) c.day],
        [
          ...List.filled(5, 1),
          ...List.filled(5, 2),
          ...List.filled(5, 3),
          0,
          0,
        ],
      );
    });

    testWidgets('the few questions ask the server\'s pages, in its order', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(402, 874));
      SharedPreferences.setMockInitialValues({'knowit.onboarded': false});
      final AppState app = AppState(
        hasPermission: () async => false,
        askPermission: () async => false,
        arm: (_) async {},
        disarm: () async {},
        pushWidget: (_) async {},
      );
      await tester.runAsync(app.init);
      _take({
        'onboarding': {
          'personalize': ['when', 'why'],
        },
      });
      bool done = false;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PersonalizeScreen(app: app, onDone: () => done = true),
        ),
      );
      for (int f = 0; f < 15; f++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(
        find.byKey(const ValueKey('personal-when-evening')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('personal-why-work')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('personal-when-evening')));
      for (int f = 0; f < 15; f++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byKey(const ValueKey('personal-why-work')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('personal-why-work')));
      for (int f = 0; f < 15; f++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      // The last page asked ends the questions: no goal page.
      expect(done, isTrue);
      expect(tester.takeException(), isNull);
    });
  });

  group('the games', () {
    ExploreSection section([Map<String, Object?> extra = const {}]) =>
        ExploreSection(
          id: 'games',
          block: 'quick-games',
          json: {'id': 'games', 'block': 'quick-games', ...extra},
        );
    List<String> keys(ExploreSection s) => [for (final g in gamesOf(s)) g.key];
    final List<String> built = [for (final g in kQuickGames) g.key];

    test('as built with no part', () {
      expect(keys(section()), built);
    });

    test('order, off, audience, words and rounds from the server', () {
      _take({
        'games': {
          'order': ['crossword', 'nope', 'sixty'],
          'off': ['bets-range'],
          'games': {
            'in-order': {
              'audience': {'minDays': 10},
            },
            'sixty': {
              'title': {'en': 'One minute', 'it': 'Un minuto'},
            },
            'bets-bigger': {'limit': 3},
            'bets-range': {'limit': 40},
          },
        },
      });
      Remote.who = () => _at(days: 3);
      expect(keys(section()), [
        'crossword',
        'sixty',
        'bets-bigger',
        'what-year',
        'before-after',
        'bets-closer',
      ]);
      Remote.who = () => _at(days: 12);
      expect(keys(section()), [
        'crossword',
        'sixty',
        'bets-bigger',
        'in-order',
        'what-year',
        'before-after',
        'bets-closer',
      ]);
      // A section's own games keep its order, less those switched off.
      expect(
        keys(
          section({
            'games': ['bets-range', 'in-order', 'sixty'],
          }),
        ),
        ['in-order', 'sixty'],
      );
      final QuickGame sixty = kQuickGames.firstWhere((g) => g.key == 'sixty');
      expect(sixty.title(AppLocalizationsIt()), 'Un minuto');
      expect(
        sixty.skill(AppLocalizationsEn()),
        AppLocalizationsEn().sixtySkill,
      );
      final QuickGame bigger = kQuickGames.firstWhere(
        (g) => g.key == 'bets-bigger',
      );
      expect(bigger.sectionUnder(section()).json['limit'], 3);
      final QuickGame range = kQuickGames.firstWhere(
        (g) => g.key == 'bets-range',
      );
      expect(range.sectionUnder(section()).json.containsKey('limit'), isFalse);
    });

    test('picks for a day, and none for another', () {
      _take({
        'games': {
          'games': {
            'sixty': {
              'picks': [
                {
                  'date': '2026-12-24',
                  'ids': ['a', 'b'],
                },
              ],
            },
          },
        },
      });
      expect(GamesRemote.picks('sixty', '2026-12-24'), ['a', 'b']);
      expect(GamesRemote.picks('sixty', '2026-12-25'), isNull);
      expect(GamesRemote.picks('crossword', '2026-12-24'), isNull);
    });
  });

  group('the nudge', () {
    test('a day\'s words, the question in the body, and kinds off', () {
      _take({
        'notifications': {
          'days': [
            {
              'dates': ['2026-12-24'],
              'title': {'en': 'A card under the tree'},
              'body': {'en': 'Tonight: {question}'},
            },
            {
              'date': '2026-12-25',
              'audience': {'plus': true},
              'title': 'Plus only',
            },
          ],
          'off': ['book'],
        },
      });
      Remote.who = () => _at();
      final said = NudgeRemote.forDay('2026-12-24', 'it', question: 'Q?')!;
      expect(said.title, 'A card under the tree');
      expect(said.body, 'Tonight: Q?');
      expect(NudgeRemote.forDay('2026-12-25', 'en', question: 'Q?'), isNull);
      expect(NudgeRemote.on('book'), isFalse);
      expect(NudgeRemote.on('freeze'), isTrue);
    });

    test(
      'the fortnight says the server\'s day, and the trial\'s warning stays',
      () async {
        SharedPreferences.setMockInitialValues({
          'knowit.onboarded': true,
          'knowit.notificationsOn': true,
        });
        final List<List<Reminder>> armed = [];
        final AppState app = AppState(
          hasPermission: () async => true,
          askPermission: () async => true,
          arm: (plan) async => armed.add(plan),
          disarm: () async {},
          pushWidget: (_) async {},
        );
        await app.init();
        // Tomorrow, or the day after where tomorrow is the Monday that says
        // the week's new book in place of a question.
        final int ahead = app.today.weekday == DateTime.sunday ? 2 : 1;
        final DateTime tomorrow = DateTime(
          app.today.year,
          app.today.month,
          app.today.day + ahead,
        );
        final List<Reminder> before = app.reminderPlan();
        _take({
          'notifications': {
            'days': [
              {
                'date': dateKey(tomorrow),
                'title': {'en': 'From the server'},
              },
            ],
          },
        });
        final List<Reminder> after = app.reminderPlan();
        Reminder on(List<Reminder> plan) => plan.firstWhere(
          (r) =>
              r.when.year == tomorrow.year &&
              r.when.month == tomorrow.month &&
              r.when.day == tomorrow.day,
        );
        expect(on(before).title, isNot('From the server'));
        expect(on(after).title, 'From the server');
        // With no body, the day's question, as the build's own nudge.
        expect(on(after).body, on(before).body);
      },
    );

    test('one that stands every week names what the reader has, or is not '
        'theirs; a day with something of its own to say keeps it', () {
      _take({
        'notifications': {
          'days': [
            {
              'weekdays': [4],
              'title': {'en': '{step}'},
              'body': {'en': 'The next step in “{chapter}”.'},
            },
          ],
        },
      });
      Remote.who = () => _at();
      String? value(String name) => switch (name) {
        'step' => 'Spot the tricks',
        'chapter' => 'Why things catch on',
        _ => null,
      };
      // 24 December 2026 is a Thursday.
      final said = NudgeRemote.forDay(
        '2026-12-24',
        'en',
        question: 'Q?',
        value: value,
      )!;
      expect(said.title, 'Spot the tricks');
      expect(said.body, 'The next step in “Why things catch on”.');
      expect(
        NudgeRemote.forDay('2026-12-25', 'en', question: 'Q?', value: value),
        isNull,
      );
      expect(
        NudgeRemote.forDay('2026-12-24', 'en', question: 'Q?'),
        isNull,
        reason: 'no step to name',
      );
      expect(
        NudgeRemote.forDay(
          '2026-12-24',
          'en',
          question: 'Q?',
          value: value,
          special: true,
        ),
        isNull,
      );
    });
  });

  group('looks', () {
    test('a look the build carries, aimed or for everybody', () {
      expect(DebugLooks.sharePicturePicked, DebugLooks.sharePictureShips);
      _take({
        'looks': {
          'sharePicture': 'a',
          'hardCards': {
            'look': 'today',
            'audience': {'maxDays': 7},
          },
          'firstDayEnd': 'neon',
          'paywall': 'd',
        },
      });
      expect(DebugLooks.sharePicturePicked, SharePictureLook.a);
      Remote.who = () => _at(days: 3);
      expect(DebugLooks.hardCardsPicked, HardCardLook.today);
      Remote.who = () => _at(days: 30);
      expect(DebugLooks.hardCardsPicked, DebugLooks.hardCardsShips);
      expect(DebugLooks.firstDayEndPicked, DebugLooks.firstDayEndShips);
      // The paywall's look is the paywall's part's.
      expect(DebugLooks.paywallPicked, DebugLooks.paywallShips);
    });
  });
}
