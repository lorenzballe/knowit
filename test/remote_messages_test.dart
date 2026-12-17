// Messages from the server (lib/remote/remote_messages.dart,
// lib/widgets/remote_message.dart): a banner, a card or a sheet in Today,
// Explore, Profile or the library, for the readers an audience lets in, as
// often as the server allows, opening what it names — and nothing at all
// wherever the build cannot show one whole.
//
//   flutter test test/remote_messages_test.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/remote/remote_messages.dart';
import 'package:astuto/screens/paywall_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/remote_message.dart';

int _docs = 0;

void _take(List<Map<String, Object?>> messages) => Remote.adopt(
  RemoteConfig.parse(
    jsonEncode({
      'schema': 1,
      'hash': 'messages-${_docs++}',
      'messages': {'messages': messages},
    }),
  ),
);

Map<String, Object?> _m({
  String id = 'hello',
  String place = 'today',
  String style = 'card',
  Map<String, Object?> extra = const {},
}) => {
  'id': id,
  'place': place,
  'style': style,
  'title': {'en': 'Hello there', 'it': 'Ciao'},
  ...extra,
};

RemoteContext _at({
  bool plus = false,
  int days = 3,
  DateTime? now,
  String language = 'en',
}) => RemoteContext(
  platform: 'ios',
  build: 12,
  language: language,
  plus: plus,
  daysSinceInstall: days,
  now: now ?? DateTime(2026, 12, 24, 10),
);

void main() {
  setUp(() {
    Remote.reset();
    MessageLog.resetForTest();
  });
  tearDown(() {
    Remote.reset();
    Remote.who = null;
  });

  group('reading a message', () {
    test('whole, in the reader\'s language', () {
      final RemoteMessage m = RemoteMessages.parse({
        ..._m(),
        'body': {'en': 'A line'},
        'button': {'en': 'Go', 'it': 'Vai'},
        'action': {'open': 'paywall'},
        'times': 3,
        'everyDays': 2,
        'priority': 5,
      }, 'it')!;
      expect(m.title, 'Ciao');
      expect(m.body, 'A line');
      expect(m.button, 'Vai');
      expect(m.action!.open, 'paywall');
      expect((m.times, m.everyDays, m.priority), (3, 2, 5));
    });

    test('passed over wherever this build cannot show it whole', () {
      for (final Object? raw in [
        null,
        'hello',
        _m(id: 'Bad Id'),
        _m(place: 'settings'),
        _m(style: 'popup'),
        {..._m(), 'title': ''},
        {
          ..._m(),
          'action': {'open': 'shop'},
        },
        {
          ..._m(),
          'action': {'open': 'url', 'url': 'https://example.com/'},
        },
        {
          ..._m(),
          'action': {'open': 'url', 'url': 'http://astutetheapp.com/'},
        },
        {
          ..._m(),
          'action': {'open': 'card'},
        },
      ]) {
        expect(RemoteMessages.parse(raw, 'en'), isNull, reason: '$raw');
      }
      expect(
        RemoteMessages.parse({
          ..._m(),
          'action': {'open': 'url', 'url': 'https://astutetheapp.com/sfida'},
        }, 'en')!.action!.url,
        'https://astutetheapp.com/sfida',
      );
    });
  });

  group('which is due', () {
    test('none with no part, the wrong place, or an audience left out', () {
      expect(RemoteMessages.due('today', _at()), isNull);
      _take([
        _m(place: 'explore'),
        _m(
          id: 'plus-only',
          extra: {
            'audience': {'plus': true},
          },
        ),
        _m(
          id: 'over',
          extra: {
            'audience': {'until': '2026-12-01'},
          },
        ),
        _m(
          id: 'later',
          extra: {
            'audience': {'stars': 5},
          },
        ),
        _m(id: 'space', extra: {
          'subjects': ['space'],
        }),
      ]);
      expect(RemoteMessages.due('today', _at()), isNull);
      expect(RemoteMessages.due('today', _at(plus: true))!.id, 'plus-only');
      expect(
        RemoteMessages.due('today', _at(), subjects: {'space'})!.id,
        'space',
      );
      expect(RemoteMessages.due('explore', _at())!.id, 'hello');
    });

    test('the highest priority, the first on a tie', () {
      _take([
        _m(id: 'a'),
        _m(id: 'b', extra: {'priority': 3}),
        _m(id: 'c', extra: {'priority': 3}),
      ]);
      expect(RemoteMessages.due('today', _at())!.id, 'b');
    });

    test('capped by days and spaced by days, and gone once put away', () {
      _take([
        _m(extra: {'times': 2, 'everyDays': 2}),
      ]);
      DateTime day(int d) => DateTime(2026, 12, d, 10);
      RemoteMessage? on(int d) => RemoteMessages.due('today', _at(now: day(d)));
      RemoteMessages.shown(on(20)!, day(20));
      // The same day, still on screen.
      expect(on(20), isNotNull);
      // Too soon after.
      expect(on(21), isNull);
      RemoteMessages.shown(on(22)!, day(22));
      expect(MessageLog.days('hello'), 2);
      // Its two days are spent.
      expect(on(25), isNull);
      _take([_m(id: 'other')]);
      expect(on(25)!.id, 'other');
      MessageLog.dismiss('other');
      expect(on(25), isNull);
    });

    test('kept on the phone between launches', () async {
      SharedPreferences.setMockInitialValues({});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      MessageLog.restore(prefs);
      MessageLog.shown('kept', '2026-12-24');
      MessageLog.dismiss('kept');
      MessageLog.resetForTest();
      MessageLog.restore(prefs);
      expect(MessageLog.days('kept'), 1);
      expect(MessageLog.gone('kept'), isTrue);
    });

    test('a message naming what the phone has not got is never shown', () {
      _take([
        {
          ..._m(),
          'action': {'open': 'card', 'id': 'no-such-card'},
        },
      ]);
      expect(
        RemoteMessages.due('today', _at(), known: (_) => false),
        isNull,
      );
    });
  });

  group('on screen', () {
    Future<AppState> app(WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
      final AppState a = AppState(
        hasPermission: () async => false,
        askPermission: () async => false,
        arm: (_) async {},
        disarm: () async {},
        pushWidget: (_) async {},
      );
      await tester.runAsync(a.init);
      return a;
    }

    Widget host(AppState a, String place) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildAstutoTheme(Brightness.light),
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: RemoteMessageSlot(app: a, place: place),
        ),
      ),
    );

    testWidgets('nothing with no message, then the card the moment it comes',
        (tester) async {
      final AppState a = await app(tester);
      await tester.pumpWidget(host(a, 'profile'));
      expect(find.byKey(const ValueKey('message-hello')), findsNothing);
      _take([
        _m(
          place: 'profile',
          extra: {
            'subject': 'space',
            'body': {'en': 'A line under it'},
            'action': {'open': 'paywall'},
          },
        ),
      ]);
      await tester.pump();
      expect(find.byKey(const ValueKey('message-hello')), findsOneWidget);
      expect(find.text('Hello there'), findsOneWidget);
      expect(find.text('Open'), findsOneWidget);
      await tester.tap(find.text('Hello there'));
      for (int f = 0; f < 10; f++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(PaywallScreen), findsOneWidget);
    });

    testWidgets('a banner put away is gone, and stays gone', (tester) async {
      final AppState a = await app(tester);
      _take([_m(style: 'banner')]);
      await tester.pumpWidget(host(a, 'today'));
      expect(find.byKey(const ValueKey('message-hello')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('message-dismiss')));
      await tester.pump();
      expect(find.byKey(const ValueKey('message-hello')), findsNothing);
      expect(MessageLog.gone('hello'), isTrue);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(host(a, 'today'));
      expect(find.byKey(const ValueKey('message-hello')), findsNothing);
    });

    testWidgets('a sheet rises once, and Not now puts it away', (tester) async {
      final AppState a = await app(tester);
      _take([
        _m(
          id: 'sheet-once',
          place: 'library',
          style: 'sheet',
          extra: {
            'action': {'open': 'journey'},
          },
        ),
      ]);
      await tester.pumpWidget(host(a, 'library'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('message-sheet-once')), findsOneWidget);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('message-sheet-once')), findsNothing);
      expect(MessageLog.gone('sheet-once'), isTrue);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(host(a, 'library'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('message-sheet-once')), findsNothing);
    });
  });
}
