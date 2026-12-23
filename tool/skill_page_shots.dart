// Photographs Explore made the reader's own, on three days running: a reader
// who picked three things to learn (Persuasion, Money and saving, Better
// decisions), and one who picked nothing. For each day, the whole page at a
// point a pixel, and the phone's screen (402 by 874 points, three pixels a
// point, dark) at "Useful for", at each shelf of what the reader wants to
// learn and at the day's themed rows.
//
//   flutter test tool/explore_personal_shots.dart --update-goldens \
//     --dart-define=SHOTS_DIR=/abs/path
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/skill_levels.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/analytics.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/explore/daily_rows.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/data/skills.dart';
import 'package:astuto/screens/explore_screen.dart';
import 'package:astuto/screens/skills_hub_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/sync/served.dart';
import 'package:astuto/sync/trace.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/explore/first_shelves.dart' show ShelfLink;
import 'package:astuto/widgets/training.dart' show TrainingChapter;
import 'package:astuto/widgets/web/card_thumb.dart';

import '../test/explore/core_harness.dart';

const String _dirGiven = String.fromEnvironment('SHOTS_DIR');
const String _dir = _dirGiven == '' ? 'shots/skill-page' : _dirGiven;
const String _lang = String.fromEnvironment('SHOTS_LANG', defaultValue: 'en');
const Size _phone = Size(402, 874);
const EdgeInsets _insets = EdgeInsets.only(top: 62, bottom: 34);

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

Future<AppState> _open(
  WidgetTester tester,
  Map<String, Object> prefs,
  DateTime day, {
  required double height,
  required double ratio,
}) async {
  final view = tester.view;
  view.physicalSize = Size(_phone.width, height) * ratio;
  view.devicePixelRatio = ratio;
  view.padding = FakeViewPadding(
    top: _insets.top * ratio,
    bottom: _insets.bottom * ratio,
  );
  view.viewPadding = view.padding;
  addTearDown(view.reset);
  final AppState app = await readyApp(prefs, () => day);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale(_lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildAstutoTheme(Brightness.dark),
      debugShowCheckedModeBanner: false,
      home: Scaffold(body: ExploreScreen(app: app)),
    ),
  );
  await _settle(tester, 20);
  return app;
}

Future<void> _take(WidgetTester tester, String name) async {
  await _decodeShown(tester);
  await expectLater(
    find.byType(MaterialApp).first,
    matchesGoldenFile('$_dir/$name.png'),
  );
}

void main() {
  setUpAll(() async {
    await loadFonts();
    PillBank.fetch = (url) async => null;
    Remote.build = 99;
    CardThumb.image = _picture;
    Analytics.useForTest(null);
    Trace.useForTest(Trace());
    Served.useForTest(Served());
  });

  testWidgets('see all on card shelves', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    // An older build is shown every themed row on one page.
    Remote.build = 54;
    addTearDown(() => Remote.build = 99);
    await _open(
      tester,
      {
        'knowit.skills': ['focus', 'money'],
      },
      DateTime(2026, 12, 25, 9),
      height: 1900,
      ratio: 1.5,
    );
    final Set<String> seen = {};
    final Finder list = find
        .byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        )
        .first;
    for (int i = 0; i < 26; i++) {
      final all = find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('cards-all-'),
      );
      final fresh = all.evaluate().where(
        (e) => seen.add((e.widget.key! as ValueKey<String>).value),
      );
      if (fresh.toList().isNotEmpty) await _take(tester, 'see-all-$i');
      final Finder numbers = find.byKey(
        const ValueKey('cards-all-signature-numbers'),
      );
      if (numbers.evaluate().isNotEmpty) {
        tester.widget<ShelfLink>(numbers).onTap();
        await _settle(tester, 12);
        await _take(tester, 'see-all-page');
        break;
      }
      await tester.drag(list, const Offset(0, -900));
      await _settle(tester, 6);
    }
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('skill page', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await _open(
      tester,
      {
        'knowit.skills': ['focus', 'money'],
      },
      DateTime(2026, 12, 21, 9),
      height: 1900,
      ratio: 2,
    );
    Future<void> to(String id) async {
      await tester.scrollUntilVisible(
        find.byKey(ValueKey('section-$id')),
        400,
        scrollable: find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .first,
        maxScrolls: 80,
      );
      await _settle(tester, 6);
    }

    await to('skills');
    await _take(tester, 'explore-skills');
    final BuildContext c = tester.element(find.byType(ExploreScreen));
    final AppState app = tester
        .widget<ExploreScreen>(find.byType(ExploreScreen))
        .app;
    Navigator.of(c).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 80, 20, 40),
            children: [TrainingChapter(app: app)],
          ),
        ),
      ),
    );
    await _settle(tester, 12);
    await _take(tester, 'journey');
    Navigator.of(c).popUntil((r) => r.isFirst);
    await _settle(tester, 12);
    SkillScreen.open(c, app, Skill.numbers, from: 'x');
    await _settle(tester, 12);
    await _take(tester, 'numbers');
    for (final Skill k in [Skill.critical, Skill.science, Skill.persuade]) {
      Navigator.of(c).popUntil((r) => r.isFirst);
      await _settle(tester, 12);
      SkillScreen.open(c, app, k, from: 'x');
      await _settle(tester, 12);
      await _take(tester, k.name);
    }
    Navigator.of(c).popUntil((r) => r.isFirst);
    await _settle(tester, 12);
    SkillScreen.open(c, app, Skill.numbers, from: 'journey');
    await _settle(tester, 12);
    await tester.tap(find.byKey(const ValueKey('skill-move-baseRate')).first);
    await _settle(tester, 12);
    await _take(tester, 'move');
    Navigator.of(c).popUntil((r) => r.isFirst);
    await _settle(tester, 12);
    SkillScreen.open(c, app, Skill.numbers, from: 'journey');
    await _settle(tester, 12);
    // Invented answers, for the picture alone: a month of them, uneven.
    final List<Pill> asked = [
      for (final Pill p in PillBank.live)
        if (p.isGraded && Skill.numbers.fitOf(p) != null && p.book == null) p,
    ];
    asked.sort((a, b) => (a.id.hashCode % 97).compareTo(b.id.hashCode % 97));
    final List<Pill> some = [
      ...asked.where((p) => p.principle == Principle.baseRate).take(8),
      ...asked.where((p) => p.principle == Principle.regression).take(6),
      ...asked.take(56),
    ]..sort((a, b) => a.id.compareTo(b.id));
    app.judgements = [
      for (final (int i, Pill p) in some.indexed)
        Judgement(
          null,
          correct: p.principle == Principle.baseRate ? i % 3 == 0 : i % 7 > 1,
          pillId: p.id,
          on: dateKey(app.today.subtract(Duration(days: 28 - i * 28 ~/ some.length))),
        ),
    ];
    // Part way: two of the day's read, and a few of each move.
    for (final p
        in PillBank.live
            .where((p) => p.principle.isReal && p.book == null)
            .take(40)) {
      await tester.runAsync(() => app.markRevealed(p.id));
    }
    await _settle(tester, 12);
    await _take(tester, 'numbers-later');
    final TestGesture finger = await tester.startGesture(
      tester.getCenter(find.byKey(const ValueKey('skill-month'))),
    );
    await finger.moveBy(const Offset(-30, 0));
    await finger.moveBy(const Offset(-10, 0));
    await _settle(tester, 2);
    await _take(tester, 'numbers-day');
    await finger.up();
    Navigator.of(c).popUntil((r) => r.isFirst);
    await _settle(tester, 12);
    SkillScreen.open(c, app, Skill.numbers, from: 'x');
    await _settle(tester, 12);
    await _take(tester, 'library-later');
    await tester.runAsync(() => app.applyEntitlement(true));
    await _settle(tester, 4);
    await _take(tester, 'library-plus');
    await tester.runAsync(() => app.applyEntitlement(false));
    Navigator.of(c).popUntil((r) => r.isFirst);
    await _settle(tester, 12);
    await _take(tester, 'explore-later');
    // The whole row, a stretch at a time.
    for (int i = 1; i < 6; i++) {
      await tester.drag(
        find.byKey(const ValueKey('skills-row')),
        const Offset(-366, 0),
      );
      await _settle(tester, 12);
      await _take(tester, 'row-$i');
    }
    Navigator.of(c).popUntil((r) => r.isFirst);
    await _settle(tester, 12);
    await to('learn-for-focus');
    await _take(tester, 'explore-focus');
    debugDefaultTargetPlatformOverride = null;
  });
}
