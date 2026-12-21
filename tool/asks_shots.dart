// Photographs the sheet that offers the Home Screen widget, and the hint
// "Not for you?" over the day's cards: at rest, and with the card held.
//
//   flutter test --no-pub tool/asks_shots.dart --update-goldens
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/less_more.dart';
import 'package:astuto/widgets/pill_card_stack.dart';
import 'package:astuto/widgets/widget_ask.dart';

import '../test/explore/core_harness.dart';

void main() {
  setUpAll(loadFonts);

  Future<void> show(WidgetTester tester, Widget child, Brightness b) async {
    tester.view.physicalSize = const Size(402, 874) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(b),
        debugShowCheckedModeBanner: false,
        home: Scaffold(body: child),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));
  }

  Future<void> take(String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('shots/asks/$name.png'),
  );

  for (final (String id, Brightness b) in [
    ('economics', Brightness.dark),
    ('music', Brightness.light),
  ]) {
    testWidgets('widget $id', (tester) async {
      final card = PillBank.live.firstWhere((p) => p.id.startsWith(id));
      await show(
        tester,
        Align(
          alignment: Alignment.bottomCenter,
          child: WidgetAsk(card: card, canPin: false, apple: true),
        ),
        b,
      );
      await take('widget-$id');
    });
  }

  testWidgets('hint', (tester) async {
    final deck = PillBank.live
        .where((p) => p.id.startsWith('music') && !p.hasPage)
        .take(3)
        .toList();
    await show(
      tester,
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 110, 16, 120),
        child: LessHintOver(
          hint: LessHint(subject: 'music', onDone: () {}),
          child: PillCardStack(
            deck: deck,
            index: 0,
            onAdvance: () {},
            answerFor: (_) => null,
            onAnswer: (_, _, _, _) {},
            reviewIds: const {},
            isSaved: (_) => false,
            onSave: (_) {},
            onShare: (_) {},
            onDislike: (_) {},
          ),
        ),
      ),
      Brightness.dark,
    );
    await take('hint-rest');
    final g = await tester.startGesture(const Offset(200, 300));
    for (int i = 0; i < 8; i++) {
      await g.moveBy(const Offset(-6, 16));
      await tester.pump(const Duration(milliseconds: 30));
    }
    await take('hint-held');
    await g.up();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  });
}
