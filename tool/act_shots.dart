// The steps of a path that are not cards (lib/paths/act_screen.dart), as a
// finger meets them: how each opens, half way, and at its end.
//
//   OUT=/some/dir FILE=remote/examples/steps-one-of-each.json \
//     ONLY=prices-tricks,prices-sale AT=start,half,end PAPER=1 TONGUE=it \
//     TALL=844 WIDE=390 DPR=2 TEXT=1.3 WRONG=1 \
//     flutter test tool/act_shots.dart --update-goldens
//
// Every step of FILE is put in the chapter `prices`, or in CHAPTER, whose
// colour it takes. AT is how far the reader is: `start`, a number of things
// done, `half`, `last` (all of them) or `end` (what stands after it).
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show debugDisableShadows;
import 'package:flutter/semantics.dart'
    show CustomSemanticsAction, SemanticsAction, SemanticsHandle;
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/topics.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/paths/act_screen.dart';
import 'package:astuto/paths/acts.dart';
import 'package:astuto/paths/paths.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/state/daily_played.dart';
import 'package:astuto/theme.dart';

String _asked(String name, String fallback) =>
    Platform.environment[name] ?? fallback;

final String out = _asked('OUT', 'shots');
final String file = _asked('FILE', 'remote/examples/steps-one-of-each.json');
final String only = _asked('ONLY', '');
final String at = _asked('AT', 'start,half,end');
final String chapter = _asked('CHAPTER', 'prices');
final bool paper = _asked('PAPER', '') == '1';
final bool wrong = _asked('WRONG', '') == '1';
final String tongue = _asked('TONGUE', 'en');
final int tall = int.parse(_asked('TALL', '844'));
final int wide = int.parse(_asked('WIDE', '390'));
final double dpr = double.parse(_asked('DPR', '2'));
final double text = double.parse(_asked('TEXT', '1'));

late final Map<String, Object?> _steps =
    (jsonDecode(File(file).readAsStringSync())
            as Map<String, Object?>)['steps']!
        as Map<String, Object?>;

/// The app's own document with the steps of [file] in it, and the ones to be
/// photographed in one chapter.
RemoteConfig _document() {
  final Map<String, Object?> doc = jsonDecode(
    File('web/remote/config.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final Map<String, Object?> own = jsonDecode(
    File('remote/steps.json').readAsStringSync(),
  ) as Map<String, Object?>;
  doc['steps'] = {
    'words': own['words'],
    'steps': {...own['steps']! as Map<String, Object?>, ..._steps},
  };
  void put(Object? o) {
    if (o is Map<String, Object?>) {
      if (o['id'] == chapter && o['steps'] is List) {
        o['steps'] = [
          for (final Object? s in o['steps']! as List<Object?>)
            if (s is! String || !s.startsWith('step:')) s,
          // Of a file of many, the ones asked for: a chapter is never of ninety.
          for (final String id in only.isEmpty ? _steps.keys : only.split(','))
            'step:$id',
        ];
      }
      o.values.forEach(put);
    } else if (o is List) {
      o.forEach(put);
    }
  }

  put(doc['paths']);
  doc['hash'] = 'act-shots';
  return RemoteConfig.parse(jsonEncode(doc));
}

void main() {
  setUpAll(() async {
    for (final e in {
      'Fraunces': 'assets/fonts/Fraunces.ttf',
      'Figtree': 'assets/fonts/Figtree.ttf',
      'MaterialIcons':
          '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    }.entries) {
      final loader = FontLoader(e.key);
      final bytes = await File(e.value).readAsBytes();
      loader.addFont(
        Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
      );
      await loader.load();
    }
    Remote.adopt(_document());
  });

  final List<String> names = only.isEmpty
      ? _steps.keys.toList()
      : only.split(',');
  for (final String id in names) {
    for (final String where in at.split(',')) {
      testWidgets('$id $where', (t) => _shot(t, id, where));
    }
  }
}

Future<void> _settle(WidgetTester tester, [int beats = 5]) =>
    tester.runAsync(() async {
      for (int i = 0; i < beats; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await tester.pump(const Duration(milliseconds: 300));
      }
    });

Future<void> _shot(WidgetTester tester, String id, String where) async {
  debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
  tester.view
    ..physicalSize = Size(wide * 1.0, tall * 1.0) * dpr
    ..devicePixelRatio = dpr
    ..padding = FakeViewPadding(
      top: (tall < 700 ? 20.0 : 47.0) * dpr,
      bottom: (tall < 700 ? 0.0 : 34.0) * dpr,
    );
  addTearDown(tester.view.reset);
  debugDisableShadows = false;
  SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
  DayGround.on = paper;
  final AppState app = AppState();
  DailyPlayed.reset();
  final LearnPath path = [
    ...everySubjectPath(),
    ...everySkillPath(),
  ].firstWhere((p) => p.steps.any((s) => s is ActStep && s.act.id == id));
  final ActStep step = path.steps.whereType<ActStep>().firstWhere(
    (s) => s.act.id == id,
  );
  await tester.runAsync(() async {
    await app.init();
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(tongue),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(paper ? Brightness.light : Brightness.dark),
        debugShowCheckedModeBanner: false,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(text)),
          child: child!,
        ),
        home: ActScreen(app: app, path: path, step: step),
      ),
    );
  });
  await _settle(tester);
  final PathAct act = step.inLanguage(tongue);
  final int things = switch (where) {
    'start' => 0,
    'half' => (act.count / 2).ceil(),
    'last' || 'end' => act.count,
    _ => int.tryParse(where) ?? 0,
  };
  await _play(tester, act, things);
  if (where == 'end') {
    for (final String key in ['act-next', 'guess-next', 'stance-next']) {
      final Finder next = find.byKey(ValueKey(key));
      if (next.evaluate().isEmpty) continue;
      await tester.tap(next.last, warnIfMissed: false);
      await _settle(tester);
    }
  }
  final String name =
      '$id-$where-${paper ? 'light' : 'dark'}'
      '${tongue == 'en' ? '' : '-$tongue'}${tall == 844 ? '' : '-$tall'}'
      '${text == 1 ? '' : '-x$text'}';
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('$out/$name.png'),
  );
  for (final TestGesture finger in _fingers) {
    await finger.up();
  }
  _fingers.clear();
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
  debugDefaultTargetPlatformOverride = null;
  debugDisableShadows = true;
}

Future<void> _tap(WidgetTester tester, String key) async {
  final Finder at = find.byKey(ValueKey(key));
  if (at.evaluate().isEmpty) {
    debugPrint('nothing to tap: $key');
    return;
  }
  await tester.tap(at.first, warnIfMissed: false);
  await _settle(tester, 3);
}

/// Does the first [things] of [act], as a reader would.
Future<void> _play(WidgetTester tester, PathAct act, int things) async {
  switch (act) {
    case ReadAct():
      final Finder down = find.byKey(const ValueKey('read-down'));
      for (int i = 0; i < things && i < act.count - 1; i++) {
        if (down.evaluate().isEmpty) {
          await _tap(tester, 'act-next');
        } else {
          await tester.drag(down, const Offset(0, -900));
          await _settle(tester, 3);
        }
      }
    case MatchAct():
      for (int i = 0; i < things; i++) {
        if (wrong && i == 0) {
          await _tap(tester, 'match-left-0');
          await _tap(tester, 'match-right-1');
        }
        await _tap(tester, 'match-left-$i');
        await _tap(tester, 'match-right-$i');
      }
    case OrderAct():
      // Half way, one is lifted and on its way; at the end it is locked in.
      if (things > 0 && things < act.count) {
        final Finder row = find.byKey(const ValueKey('order-0'));
        final TestGesture finger = await tester.startGesture(
          tester.getCenter(row),
        );
        for (int i = 0; i < 10; i++) {
          await finger.moveBy(const Offset(0, -9));
          await tester.pump(const Duration(milliseconds: 40));
        }
        await _settle(tester, 2);
        _fingers.add(finger);
      } else if (things > 0) {
        await _tap(tester, 'order-lock');
        await _settle(tester);
      }
    case GuessAct():
      for (int i = 0; i < things; i++) {
        if (i > 0) await _tap(tester, 'guess-next');
        final Rect bar = tester.getRect(
          find.byKey(const ValueKey('guess-bar')).last,
        );
        await tester.tapAt(
          Offset(bar.left + bar.width * (.35 + .2 * i), bar.center.dy),
        );
        await _settle(tester, 1);
        await _tap(tester, 'guess-lock');
        await _settle(tester, 6);
      }
    case SpotAct(:final marks):
      // Each found by its own name, as a screen reader would; the last by
      // the eye with `WRONG=1`.
      for (int i = 0; i < things; i++) {
        if (wrong && i == things - 1) {
          await _tap(tester, 'spot-show');
          break;
        }
        final SemanticsHandle heard = tester.ensureSemantics();
        final CustomSemanticsAction act = CustomSemanticsAction(
          label: marks[i].words,
        );
        tester.semantics.customAction(
          find.semantics.byAction(SemanticsAction.customAction),
          act,
        );
        heard.dispose();
        await _settle(tester, 3);
      }
    case TalkAct(:final turns):
      for (int i = 0; i < things; i++) {
        if (i > 0) await _tap(tester, 'act-next');
        final int said = turns[i].replies.indexWhere(
          (r) => r.best != (wrong && i == things - 1),
        );
        await _tap(tester, 'talk-reply-$said');
        await _settle(tester, 3);
      }
    case SortAct(:final items):
      // `WRONG=1` throws the first to the side it is not of.
      for (int i = 0; i < things; i++) {
        if (i > 0) await _tap(tester, 'act-next');
        final int side = items[i].side;
        await _tap(tester, 'sort-side-${wrong && i == 0 ? 1 - side : side}');
        await _settle(tester);
      }
    case PageAct():
      // A page is a browser's to draw: tool/remote/page_shots.cjs.
      break;
    case SideAct():
      for (int i = 0; i < things; i++) {
        if (i > 0) await _tap(tester, 'stance-next');
        final Rect line = tester.getRect(
          find.byKey(const ValueKey('stance-scale')).last,
        );
        await tester.tapAt(
          Offset(line.left + line.width * .74, line.center.dy),
        );
        await _settle(tester, 1);
        await _tap(tester, 'stance-lock');
        await _settle(tester, 6);
      }
  }
}

/// The fingers still down when the picture is taken.
final List<TestGesture> _fingers = [];
