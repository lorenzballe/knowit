// Photographs everything about Today for a design audit: the deck on its
// first and third card, a card answered and turned, the day done, why a card
// is here, Go deeper, the saved shelf, notes, the comeback, the first card,
// the five read again — on a small, a large and the largest iPhone, at night
// and on paper, in English and in the long languages.
//
//   flutter test tool/audit_today_shots.dart --update-goldens \
//     --dart-define=AUDIT_DIR=/some/folder [--dart-define=ONLY=front]
//
// A camera, not a check: it lives outside test/ so CI never runs it.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/books/player_room.dart';
import 'package:astuto/courses/course_catalog.dart';
import 'package:astuto/courses/voice.dart';
import 'package:astuto/courses/voice_player_view.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/main.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/comeback_screen.dart';
import 'package:astuto/screens/deck_viewer_screen.dart';
import 'package:astuto/screens/first_card_screen.dart';
import 'package:astuto/screens/notes_screen.dart';
import 'package:astuto/screens/saved_screen.dart';
import 'package:astuto/screens/today_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/account.dart';
import 'package:astuto/sync/board.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/deeper_sheet.dart';
import 'package:astuto/widgets/notif_preprompt.dart';
import 'package:astuto/widgets/why_sheet.dart';
import 'package:astuto/widgets/first_day.dart';
import 'package:astuto/widgets/points_moment.dart';
import 'package:astuto/widgets/card_note.dart';
import 'package:astuto/widgets/share_day.dart';
import 'package:astuto/widgets/share_sheet.dart';
import 'package:astuto/widgets/web/card_thumb.dart';

import '../test/flutter_test_config.dart' show fixtureCourses;

const String _dir = String.fromEnvironment('AUDIT_DIR', defaultValue: 'shots');
const String _only = String.fromEnvironment('ONLY');
final double _dpr = int.fromEnvironment('DPR', defaultValue: 3) * 1.0;

Future<void> _loadFonts() async {
  final fonts = {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
    'MaterialIcons':
        '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  };
  for (final e in fonts.entries) {
    final loader = FontLoader(e.key);
    final bytes = await File(e.value).readAsBytes();
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
    await loader.load();
  }
}

typedef _Phone = ({String name, Size size, double top, double bottom});

const _small = (name: 'small', size: Size(375, 667), top: 20.0, bottom: 0.0);
const _large = (name: 'large', size: Size(402, 874), top: 62.0, bottom: 34.0);
const _max = (name: 'max', size: Size(440, 956), top: 62.0, bottom: 34.0);

Future<AppState> _app(Map<String, Object> prefs) async {
  SharedPreferences.setMockInitialValues({
    'knowit.onboarded': true,
    ...prefs,
  });
  final AppState app = AppState(
    clock: () => DateTime(2026, 12, 3, 9),
    hasPermission: () async => false,
    askPermission: () async => false,
    arm: (_) async {},
    disarm: () async {},
    pushWidget: (_) async {},
  );
  await app.init();
  return app;
}

Widget _host(String lang, Brightness b, Widget home) => RepaintBoundary(
  key: const ValueKey('shot'),
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: Locale(lang),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: buildAstutoTheme(b),
    navigatorKey: BookPlayerRoom.navigator,
    navigatorObservers: [BookPlayerRoom.routes],
    builder: (context, child) =>
        VoicePlayerHost(child: child ?? const SizedBox.shrink()),
    home: home,
  ),
);

Widget _savedPage(AppState app) => Builder(
  builder: (context) => Scaffold(
    backgroundColor: context.p.surface,
    body: SafeArea(
      child: SavedScreen(app: app, onBack: () {}, onBackToToday: () {}),
    ),
  ),
);

Widget _shell(AppState app) => AstutoShell(
  app: app,
  account: Account(uidOverride: 'me', boardsOverride: MemoryBoardStore()),
  onSignedOut: () {},
);

Future<void> _settle(WidgetTester t, [int n = 20]) async {
  for (int i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 100));
    if (i % 5 == 4) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    }
  }
}

/// The cards' pictures from disk (web/cards), as the cameras show them.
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

Future<void> _snap(WidgetTester tester, String name) async {
  final RenderRepaintBoundary b = tester.renderObject(
    find.byKey(const ValueKey('shot')),
  );
  await tester.runAsync(() async {
    final ui.Image img = await b.toImage(pixelRatio: _dpr);
    final ByteData? png = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory(_dir).createSync(recursive: true);
    File('$_dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}

void _phoneOn(WidgetTester tester, _Phone phone) {
  tester.view.physicalSize = phone.size * _dpr;
  tester.view.devicePixelRatio = _dpr;
  tester.view.padding = FakeViewPadding(
    top: phone.top * _dpr,
    bottom: phone.bottom * _dpr,
  );
  tester.view.viewPadding = tester.view.padding;
  addTearDown(tester.view.reset);
}

/// One scenario: what it is called and what it does once the phone is set.
typedef _Run = Future<void> Function(
  WidgetTester tester,
  String lang,
  Brightness b,
  String name,
);

final Map<String, _Run> _scenes = {
  // The first card of a first morning: the swipe hint in the header.
  'front1': (t, lang, b, name) async {
    final app = await _app({});
    app.todayIndex = 0;
    await t.pumpWidget(_host(lang, b, _shell(app)));
    await _settle(t, 30);
    await _snap(t, name);
  },
  // A later day: the streak badge, the third card.
  'front3': (t, lang, b, name) async {
    final app = await _app({
      'knowit.streak': 12,
      'knowit.lastCompletionDate': '2026-12-02',
    });
    app.todayIndex = 2;
    app.pillsRead = 40;
    await t.pumpWidget(_host(lang, b, _shell(app)));
    await _settle(t, 30);
    await _snap(t, name);
  },
  // Every card of the day, front then (after a tap on an option or the card)
  // the step after.
  'cards': (t, lang, b, name) async {
    for (int i = 0; i < 5; i++) {
      final app = await _app({
        'knowit.streak': 12,
        'knowit.lastCompletionDate': '2026-12-02',
      });
      app.pillsRead = 40;
      app.todayIndex = i;
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(_host(lang, b, _shell(app)));
      await _settle(t, 30);
      await _snap(t, '$name-$i-a');
      Finder of(String type) => find.descendant(
        of: find.byType(TodayScreen),
        matching: find.byWidgetPredicate((w) => w.runtimeType.toString() == type),
      );
      final Finder choice = of('_ChoiceButton');
      if (choice.evaluate().isNotEmpty) {
        await t.tap(choice.first, warnIfMissed: false);
        await _settle(t, 12);
        await _snap(t, '$name-$i-b');
        final Finder level = of('_ConfidenceStep');
        if (level.evaluate().isNotEmpty) {
          final Rect r = t.getRect(level.first);
          await t.tapAt(Offset(r.left + r.width * 0.5, r.bottom - 26));
          await _settle(t, 16);
          await _snap(t, '$name-$i-c');
        }
      } else {
        final Rect r = t.getRect(find.byType(TodayScreen));
        await t.tapAt(Offset(r.center.dx, r.top + r.height * 0.45));
        await _settle(t, 12);
        await _snap(t, '$name-$i-b');
      }
    }
  },
  // The day done: the shelf.
  'done': (t, lang, b, name) async {
    final app = await _app({
      'knowit.streak': 12,
      'knowit.lastCompletionDate': '2026-12-02',
    });
    app.pillsRead = 40;
    while (!app.todayCompleted) {
      await app.advance();
    }
    await t.pumpWidget(_host(lang, b, _shell(app)));
    await _settle(t, 40);
    await _snap(t, name);
  },
  'why': (t, lang, b, name) async {
    final app = await _app({});
    app.todayIndex = 1;
    await t.pumpWidget(_host(lang, b, _shell(app)));
    await _settle(t, 20);
    final ctx = t.element(find.byType(TodayScreen));
    showWhySheet(ctx, app, app.todaysDeck[1]);
    await _settle(t, 12);
    await _snap(t, name);
  },
  'deeper': (t, lang, b, name) async {
    final app = await _app({'knowit.plus': true});
    app.todayIndex = 1;
    await t.pumpWidget(_host(lang, b, _shell(app)));
    await _settle(t, 20);
    final ctx = t.element(find.byType(TodayScreen));
    showDeeperSheet(ctx, app, app.todaysDeck[1]);
    await _settle(t, 14);
    await _snap(t, name);
  },
  'notif': (t, lang, b, name) async {
    final app = await _app({});
    await t.pumpWidget(_host(lang, b, _shell(app)));
    await _settle(t, 20);
    final ctx = t.element(find.byType(TodayScreen));
    showNotifPrePrompt(ctx, app);
    await _settle(t, 12);
    await _snap(t, name);
  },
  'shareDay': (t, lang, b, name) async {
    final app = await _app({
      'knowit.streak': 12,
      'knowit.lastCompletionDate': '2026-12-02',
    });
    while (!app.todayCompleted) {
      await app.advance();
    }
    await t.pumpWidget(_host(lang, b, _shell(app)));
    await _settle(t, 30);
    final ctx = t.element(find.byType(TodayScreen));
    ShareDay.send(ctx, app, from: 'audit');
    await _settle(t, 20);
    await _snap(t, name);
  },
  'shareCard': (t, lang, b, name) async {
    final app = await _app({});
    await t.pumpWidget(_host(lang, b, _shell(app)));
    await _settle(t, 20);
    final ctx = t.element(find.byType(TodayScreen));
    showShareSheet(ctx, app.todaysDeck[0]);
    await _settle(t, 20);
    await _snap(t, name);
  },
  'note': (t, lang, b, name) async {
    final app = await _app({});
    await t.pumpWidget(_host(lang, b, _shell(app)));
    await _settle(t, 20);
    final ctx = t.element(find.byType(TodayScreen));
    showCardNoteSheet(ctx, app, app.todaysDeck[0]);
    await _settle(t, 14);
    await _snap(t, name);
  },
  'firstDay': (t, lang, b, name) async {
    final app = await _app({});
    while (!app.todayCompleted) {
      await app.advance();
    }
    await t.pumpWidget(_host(lang, b, FirstDayScreen(app: app)));
    await _settle(t, 60);
    await _snap(t, name);
  },
  'points': (t, lang, b, name) async {
    final app = await _app({
      'knowit.streak': 12,
      'knowit.lastCompletionDate': '2026-12-02',
    });
    await t.pumpWidget(
      _host(
        lang,
        b,
        Builder(
          builder: (context) => Scaffold(
            backgroundColor: context.p.surface,
            body: PointsMoment(
              told: PointsTold(
                points: 48,
                streak: 13,
                colours: [for (final p in app.todaysDeck) p.color],
                seed: 7,
              ),
              onDone: () {},
            ),
          ),
        ),
      ),
    );
    for (int i = 0; i < 11; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await _snap(t, name);
  },
  'deckEnd': (t, lang, b, name) async {
    final app = await _app({});
    final deck = app.todaysDeck.take(5).toList();
    await t.pumpWidget(
      _host(
        lang,
        b,
        DeckViewerScreen(
          app: app,
          deck: deck,
          title: 'Today',
          initialIndex: deck.length,
          source: 'audit',
        ),
      ),
    );
    await _settle(t, 20);
    await _snap(t, name);
  },
  'saved': (t, lang, b, name) async {
    final app = await _app({});
    for (final p in app.todaysDeck.take(4)) {
      await app.toggleSaved(p.id);
    }
    await t.pumpWidget(
      _host(lang, b, _savedPage(app)),
    );
    await _settle(t, 20);
    await _snap(t, name);
  },
  'savedEmpty': (t, lang, b, name) async {
    final app = await _app({});
    await t.pumpWidget(
      _host(lang, b, _savedPage(app)),
    );
    await _settle(t, 20);
    await _snap(t, name);
  },
  'notes': (t, lang, b, name) async {
    final app = await _app({});
    final d = app.todaysDeck;
    await app.setNote(d[0].id, 'Worth telling Marco about this one.');
    await app.setNote(
      d[1].id,
      'The decoy works on me every time at the cinema. Check next time.',
    );
    await t.pumpWidget(_host(lang, b, NotesScreen(app: app)));
    await _settle(t, 20);
    await _snap(t, name);
  },
  'notesEmpty': (t, lang, b, name) async {
    final app = await _app({});
    await t.pumpWidget(_host(lang, b, NotesScreen(app: app)));
    await _settle(t, 20);
    await _snap(t, name);
  },
  'comeback': (t, lang, b, name) async {
    final app = await _app({
      'knowit.streak': 0,
      'knowit.bestStreak': 9,
      'knowit.lastCompletionDate': '2026-11-20',
    });
    for (final p in app.todaysDeck.take(3)) {
      await app.toggleSaved(p.id);
    }
    await t.pumpWidget(
      _host(lang, b, ComebackScreen(app: app, onContinue: () {})),
    );
    await _settle(t, 20);
    await _snap(t, name);
  },
  'firstcard': (t, lang, b, name) async {
    final app = await _app({});
    await t.pumpWidget(
      _host(
        lang,
        b,
        FirstCardScreen(app: app, card: app.todaysDeck.first, onDone: () {}),
      ),
    );
    await _settle(t, 40);
    await _snap(t, name);
  },
  'again': (t, lang, b, name) async {
    final app = await _app({});
    await t.pumpWidget(
      _host(
        lang,
        b,
        Scaffold(
          body: DeckViewerScreen(
            app: app,
            deck: app.todaysDeck.take(5).toList(),
            title: 'Today',
            initialIndex: 1,
            source: 'audit',
          ),
        ),
      ),
    );
    await _settle(t, 20);
    await _snap(t, name);
  },
};

void main() {
  CourseCatalog.baseline = fixtureCourses();
  CourseCatalog.reset();
  VoicePlayer.audio = false;
  setUpAll(() async {
    await _loadFonts();
    PillBank.fetch = (url) async => null;
    CardThumb.image = _picture;
    Remote.fetch = (url) async => null;
  });

  final List<(String, _Phone, String, Brightness)> runs = [
    for (final s in _scenes.keys) ...[
      (s, _large, 'en', Brightness.dark),
      (s, _large, 'en', Brightness.light),
      (s, _small, 'de', Brightness.dark),
      (s, _max, 'fr', Brightness.light),
    ],
  ];
  for (final (scene, phone, lang, b) in runs) {
    if (_only.isNotEmpty && !_only.split(',').contains(scene)) continue;
    final String name =
        '$scene-${phone.name}-$lang-${b == Brightness.dark ? 'dark' : 'light'}';
    testWidgets(name, (tester) async {
      BookPlayerRoom.reset();
      VoicePlayer.instance.debugReset();
      addTearDown(VoicePlayer.instance.debugReset);
      _phoneOn(tester, phone);
      await _scenes[scene]!(tester, lang, b, name);
    });
  }
}
