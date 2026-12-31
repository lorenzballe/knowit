// The paths as a reader meets them: the page of one, from its first day to
// its end, what a step and a chapter end on, the subject's or the skill's
// own page it stands on, and the list of every one.
//
//   OUT=/some/dir WHO=economics,skill.money STATE=start,first,mid,end \
//     ONLY=view,step,chapter,check,poor,ahead,page,every PAPER=true PLUS=true \
//     TONGUE=it TALL=1900 WIDE=390 DPR=3 TEXT=1.3 OPEN=<chapter ids> \
//     TAP=<keys> OFF=<switches of the document to turn off> \
//     flutter test tool/path_shots.dart --update-goldens
//
// `chapter` is the page of each of the chapters of OPEN, or of the first
// (AT=<step> has the reader at that step of it, from 0). `check` is how its
// questions end, `poor` with few of them right, `ahead` answered before the
// steps.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show debugDisableShadows;
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/courses/course_progress.dart';
import 'package:astuto/courses/courses.dart';
import 'package:astuto/courses/lesson_page.dart' show courseReader;
import 'package:astuto/data/topics.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/paths/chapter_end.dart';
import 'package:astuto/paths/chapter_page.dart';
import 'package:astuto/paths/path_rows.dart' show EveryPathScreen;
import 'package:astuto/paths/path_steps.dart';
import 'package:astuto/paths/path_view.dart';
import 'package:astuto/paths/paths.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/skills_hub_screen.dart' show SkillScreen;
import 'package:astuto/screens/subject_home_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/web/card_thumb.dart' show CardThumb;

/// What the picture is asked to be, from the environment: `OUT=… WHO=… flutter
/// test tool/path_shots.dart --update-goldens`.
String _asked(String name, String fallback) =>
    Platform.environment[name] ?? fallback;

/// The build's own document, with the switches `OFF` names turned off:
/// `OFF=path.signCards` is the drawn road back on the paths' cards.
RemoteConfig _document() {
  final List<String> off = _asked('OFF', '').split(',')..remove('');
  if (off.isEmpty) return Remote.embedded;
  final Map<String, Object?> app =
      Remote.embedded['app']! as Map<String, Object?>;
  return RemoteConfig(
    hash: 'with-switches-off',
    schema: kRemoteSchema,
    parts: {
      ...Remote.embedded.parts,
      'app': {
        ...app,
        'flags': {
          ...app['flags']! as Map<String, Object?>,
          for (final String name in off) name: false,
        },
      },
    },
  );
}

final String out = _asked('OUT', 'shots');
final String who = _asked('WHO', 'economics,skill.money');
final String states = _asked('STATE', 'start,mid');
final String only = _asked('ONLY', 'view,step,chapter,check,poor');
final bool paper = _asked('PAPER', '') == 'true';
final bool plus = _asked('PLUS', '') == 'true';
final String tongue = _asked('TONGUE', 'en');
final int tall = int.parse(_asked('TALL', '844'));
final int wide = int.parse(_asked('WIDE', '390'));
final int dpr = int.parse(_asked('DPR', '2'));
final double text = double.parse(_asked('TEXT', '1'));
final String all = _asked('OPEN', '');

final Map<String, ImageProvider> _pictures = {};
ImageProvider _served(Uri url) {
  final List<String> path = url.pathSegments;
  final String rel = path.sublist(path.indexOf('cards') + 1).join('/');
  return _pictures.putIfAbsent(rel, () {
    final File file = File('web/cards/$rel');
    return MemoryImage(
      file.existsSync() ? file.readAsBytesSync() : Uint8List(0),
    );
  });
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
    CourseCatalog.adopt(
      CoursesDoc.parse(File('web/courses/courses.json').readAsStringSync()),
    );
  });

  Future<void> settle(WidgetTester tester) => tester.runAsync(() async {
    for (int i = 0; i < 6; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 40));
      await tester.pump(const Duration(milliseconds: 300));
    }
  });

  /// How far the reader of the picture is: at the start, past the first step
  /// alone, one chapter and a half on, or at the end of the path.
  Future<void> walk(AppState app, LearnPath path, String state) async {
    if (state == 'start') return;
    if (state == 'first') {
      final CardsStep first = path.steps.whereType<CardsStep>().first;
      app.seenIds.addAll(first.cards.map((p) => p.id));
      return;
    }
    for (final (int i, PathChapter c) in path.chapters.indexed) {
      if (state == 'mid' && i > 1) break;
      for (final (int n, PathStep s) in c.steps.indexed) {
        if (state == 'mid' && i == 1 && n > 1) break;
        switch (s) {
          case CardsStep():
            final int read = state == 'mid' && i == 1 && n == 1 ? 4 : 99;
            app.seenIds.addAll(s.cards.take(read).map((p) => p.id));
          case LessonsStep():
            for (final Lesson l in s.course.lessons) {
              await CourseProgress.instance.finish(l.id);
            }
          case CheckStep():
            await app.markPaths({'check:${s.id}': '4/5'});
          case ActStep():
            final int of = s.act.count;
            await app.markPaths({
              'done:${s.id}': '1',
              if (s.act.scored) s.id: '${of - 1}/$of',
            });
        }
      }
    }
  }

  final List<String> kinds = only.split(',');

  Future<void> shot(
    WidgetTester tester,
    String name,
    Widget Function(AppState app, LearnPath path) page,
    String id,
    String state,
  ) async {
    // As on the iPhone: its own back arrow, its own way of scrolling.
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    tester.view
      ..physicalSize = Size(wide * 1.0, tall * 1.0) * dpr.toDouble()
      ..devicePixelRatio = dpr.toDouble()
      // A sheet over the page keeps clear of the same bars.
      ..padding = FakeViewPadding(
        top: (tall < 700 ? 20.0 : 47.0) * dpr,
        bottom: (tall < 700 ? 0.0 : 34.0) * dpr,
      );
    addTearDown(tester.view.reset);
    // The shadows as a phone draws them: off, they are hard grey shapes.
    debugDisableShadows = false;
    // The site's pictures (a book's own cover) from the folder it serves.
    CardThumb.image = _served;
    CourseProgress.instance.resetForTests();
    SharedPreferences.setMockInitialValues({
      'knowit.onboarded': true,
      if (plus) 'knowit.plus': true,
    });
    DayGround.on = paper;
    final AppState app = AppState();
    final LearnPath path = pathById(id)!;
    await tester.runAsync(() async {
      await app.init();
      courseReader = app;
      await walk(app, path, state);
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(tongue),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(paper ? Brightness.light : Brightness.dark),
          debugShowCheckedModeBanner: false,
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                // An iPhone with a notch, or one with a button.
                padding: tall < 700
                    ? const EdgeInsets.only(top: 20)
                    : const EdgeInsets.only(top: 47, bottom: 34),
                textScaler: TextScaler.linear(text),
              ),
              child: page(app, path),
            ),
          ),
        ),
      );
    });
    await settle(tester);
    // What a chapter ends on comes in: its sign lights, then a disc for each
    // question. The picture is of it all there.
    if (['-check-', '-poor-', '-ahead-'].any(name.contains)) {
      await settle(tester);
      await tester.pump(const Duration(seconds: 3));
    }
    for (final String c
        in kinds.contains('chapter')
            ? const <String>[]
            : all.split(',').where((c) => c.isNotEmpty)) {
      final Finder open = find.byKey(ValueKey('path-open-$c'));
      if (open.evaluate().isEmpty) continue;
      await tester.tap(open);
      await settle(tester);
    }
    // Then anything else by its key, one after the other: a step of the
    // chapter that is open.
    for (final String k in _asked(
      'TAP',
      '',
    ).split(',').where((k) => k.isNotEmpty)) {
      final Finder at = find.byKey(ValueKey(k));
      if (at.evaluate().isEmpty) continue;
      await tester.tap(at);
      await settle(tester);
    }
    // The page of every path opens on the skills' side: the subjects' with
    // SIDE=1.
    if (Platform.environment['SIDE'] == '1') {
      final Finder side = find.byKey(const ValueKey('every-path-side-1'));
      if (side.evaluate().isNotEmpty) {
        await tester.tap(side);
        await settle(tester);
      }
    }
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$out/$name.png'),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    debugDefaultTargetPlatformOverride = null;
    debugDisableShadows = true;
  }

  final String ground = paper ? 'light' : 'dark';
  for (final String id in who.split(',')) {
    String named(String kind) =>
        '$id-$kind-$ground${plus ? '-plus' : ''}${tongue == 'en' ? '' : '-$tongue'}';
    if (kinds.contains('view')) {
      for (final String state in states.split(',')) {
        testWidgets('$id $state', (t) async {
          await shot(
            t,
            named(state),
            (app, path) => Builder(
              builder: (context) => Scaffold(
                backgroundColor: context.p.surface,
                body: SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(top: 24, bottom: 40),
                    child: PathView(app: app, path: path),
                  ),
                ),
              ),
            ),
            id,
            state,
          );
        });
      }
    }
    if (kinds.contains('chapter')) {
      for (final String c
          in all.isEmpty ? [pathById(id)!.chapters.first.id] : all.split(',')) {
        testWidgets('$id chapter $c', (t) async {
          await shot(
            t,
            named('chapter-$c'),
            (app, path) {
              // The chapters before it are behind, and AT of its own steps.
              final List<PathChapter> chapters = path.everyChapter.toList();
              final int here = chapters.indexWhere((x) => x.id == c);
              final int at = int.parse(_asked('AT', '1'));
              for (final (int i, PathChapter x) in chapters.indexed) {
                if (i > here) break;
                for (final (int n, PathStep s) in x.steps.indexed) {
                  if (i == here && n >= at) break;
                  if (s is CardsStep) {
                    app.seenIds.addAll(s.cards.map((p) => p.id));
                  }
                  app.pathMarks['done:${s.id}'] = '1';
                  if (s is CheckStep) app.pathMarks['check:${s.id}'] = '4/5';
                  if (s is ActStep && s.act.scored) {
                    app.pathMarks[s.id] = '${s.act.outOf}/${s.act.outOf}';
                  }
                }
              }
              return ChapterPage(app: app, path: path, chapter: c);
            },
            id,
            'start',
          );
        });
      }
    }
    if (kinds.contains('page')) {
      for (final String state in states.split(',')) {
        testWidgets('$id its own page, $state', (t) async {
          await shot(
            t,
            named('page-$state'),
            (app, path) => switch (path.skill) {
              final skill? => SkillScreen(app: app, skill: skill),
              null => SubjectHomeScreen(app: app, topicKey: path.name),
            },
            id,
            state,
          );
        });
      }
    }
    if (kinds.contains('every')) {
      testWidgets('every path, $id under way', (t) async {
        await shot(
          t,
          named('every'),
          (app, path) => EveryPathScreen(app: app),
          id,
          'mid',
        );
      });
    }
    Widget card(Widget child) => Builder(
      builder: (context) => Scaffold(
        backgroundColor: context.p.surface,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(15, 60, 15, 46),
            child: child,
          ),
        ),
      ),
    );
    if (kinds.contains('step')) {
      testWidgets('$id a step done', (t) async {
        await shot(
          t,
          named('step'),
          (app, path) {
            final CardsStep first = path.steps.whereType<CardsStep>().first;
            app.seenIds.addAll(first.cards.map((p) => p.id));
            return card(PathStepEnd(app: app, path: path, step: first));
          },
          id,
          'start',
        );
      });
    }
    for (final (String kind, List<bool> right) in [
      ('check', [true, true, false, true, true]),
      ('poor', [true, false, false, true, false]),
      ('ahead', [true, true, true, true, true]),
    ]) {
      if (!kinds.contains(kind)) continue;
      testWidgets('$id $kind', (t) async {
        await shot(
          t,
          named(kind),
          (app, path) {
            final CheckStep check = path.chapters.first.steps.last as CheckStep;
            final PathReader reader = PathReader(app);
            for (final PathStep s in path.chapters.first.steps) {
              if (kind == 'ahead' || s is CheckStep) continue;
              app.pathMarks['done:${s.id}'] = '1';
            }
            reader.answered(check, right);
            return PathCheckEnd(
              app: app,
              path: path,
              check: check,
              asked: reader.questions(check),
              right: right,
            );
          },
          id,
          'start',
        );
      });
    }
  }
}
