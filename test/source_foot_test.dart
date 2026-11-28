// The foot of a card's back, being tried (lib/widgets/source_foot.dart): Go
// deeper leads it, the source follows without the word Source, the flag
// that reported the card is off its face, and a card of the day carries the
// way to Why this card beside Go deeper.
//
//   flutter test test/source_foot_test.dart
//
// and again with --dart-define=SOURCE_FOOT=stack, pill and links, for the
// ways being tried that the build does not set by default.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/card_json.dart';
import 'package:astuto/debug_flags.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/state/debug_looks.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/deeper_sheet.dart';
import 'package:astuto/widgets/pill_card.dart';
import 'package:astuto/widgets/source_foot.dart';
import 'package:astuto/widgets/web/page_messages.dart';

Pill _card() => cardFromJson({
  'id': 'thinking-foot',
  'topic': 'thinking',
  'kind': 'read',
  'difficulty': 'easy',
  'question': 'Why do rare illnesses fool good tests?',
  'answer': 'Because the illness is rare.',
  'move': 'Ask how common it is first.',
  'source': 'Geopop, “Il test perfetto” (YouTube, 2021)',
});

/// A card with more to say than a short phone's card holds at ease.
Pill _long() => cardFromJson({
  'id': 'thinking-foot-long',
  'topic': 'thinking',
  'kind': 'read',
  'difficulty': 'easy',
  'question': 'Why do rare illnesses fool good tests?',
  'answer':
      'Because the illness is rare. A test that is right ninety-nine times '
      'in a hundred still flags one healthy person in a hundred, and when '
      'only one person in ten thousand is ill, the healthy people it flags '
      'outnumber the ill ones about a hundred to one. So a positive result '
      'on its own says less than it seems: the base rate decides how much '
      'it is worth, and a second, independent test is what settles it.',
  'move': 'Ask how common it is first, then how good the test is.',
  'source': 'Geopop, “Il test perfetto” (YouTube, 2021)',
});

Widget _back(
  Pill pill, {
  VoidCallback? onWhy,
  double width = 354,
  double height = 591,
}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: buildAstutoTheme(Brightness.dark),
  home: Scaffold(
    body: Center(
      child: SizedBox(
        width: width,
        height: height,
        child: PillCard(
          pill: pill,
          flipped: true,
          onSave: () {},
          onShare: () {},
          onNote: onWhy,
        ),
      ),
    ),
  ),
);

/// The app's own faces: how many lines a foot takes, and when a back runs
/// short of room for it, is a matter of the real letters' widths.
Future<void> _loadRealFonts() async {
  for (final face in const {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
  }.entries) {
    final loader = FontLoader(face.key);
    final bytes = await File(face.value).readAsBytes();
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
    await loader.load();
  }
}

/// Where [words] are set in the paragraph [of], as a finger would find them.
Offset wordsAt(WidgetTester tester, Finder of, String words) {
  final RenderParagraph paragraph = tester.renderObject(
    find.descendant(of: of, matching: find.byType(RichText)).first,
  );
  final String plain = paragraph.text.toPlainText(
    includeSemanticsLabels: false,
  );
  final int at = plain.indexOf(words);
  expect(at, isNonNegative, reason: '"$words" in "$plain"');
  final TextBox box = paragraph
      .getBoxesForSelection(
        TextSelection(baseOffset: at, extentOffset: at + words.length),
      )
      .first;
  return paragraph.localToGlobal(box.toRect().center);
}

/// How many lines the paragraph [of] is set on.
int linesIn(WidgetTester tester, Finder of) {
  final RenderParagraph paragraph = tester.renderObject(
    find.descendant(of: of, matching: find.byType(RichText)).first,
  );
  final int length = paragraph.text
      .toPlainText(includeSemanticsLabels: false)
      .length;
  final List<double> tops = [];
  for (final TextBox box in paragraph.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: length),
  )) {
    final double top = box.toRect().top;
    if (!tops.any((t) => (t - top).abs() < 4)) tops.add(top);
  }
  return tops.length;
}

/// The style [words] are set in, in the paragraphs under [of].
TextStyle styleOf(WidgetTester tester, Finder of, String words) {
  TextStyle? found;
  for (final RichText paragraph in tester.widgetList<RichText>(
    find.descendant(of: of, matching: find.byType(RichText)),
  )) {
    paragraph.text.visitChildren((span) {
      if (span is TextSpan && span.text == words) found = span.style;
      return found == null;
    });
    if (found != null) break;
  }
  expect(found, isNotNull, reason: '"$words" set on its own');
  return found!;
}

void main() {
  setUpAll(_loadRealFonts);
  tearDown(() => GoDeeper.open = null);

  testWidgets('Go deeper leads the foot, the source after it, and no flag on '
      'the face', (tester) async {
    final Pill pill = _card();
    Pill? opened;
    GoDeeper.open = (context, p) => opened = p;
    await tester.pumpWidget(_back(pill));
    await tester.pumpAndSettle();

    final Finder foot = find.byKey(ValueKey('card-foot-${pill.id}'));
    expect(foot, findsOneWidget);
    expect(
      find.descendant(
        of: foot,
        matching: find.textContaining('Go deeper', findRichText: true),
      ),
      findsWidgets,
    );
    expect(
      find.descendant(
        of: foot,
        matching: find.textContaining(
          'Geopop, YouTube,\u00a02021',
          findRichText: true,
        ),
      ),
      findsWidgets,
    );
    expect(find.textContaining('Source ·', findRichText: true), findsNothing);
    expect(find.byIcon(Icons.outlined_flag_rounded), findsNothing);
    expect(find.bySemanticsLabel(RegExp('^Go deeper. Source: ')), findsOne);

    await tester.tap(foot);
    expect(opened, pill);
  });

  testWidgets('a card of the day carries Why this card beside Go deeper, or '
      'leaves it to its front', (tester) async {
    final Pill pill = _card();
    int why = 0;
    await tester.pumpWidget(_back(pill, onWhy: () => why++));
    await tester.pumpAndSettle();
    final Finder door = find.byKey(ValueKey('card-why-${pill.id}'));
    if (sourceFoot == SourceFoot.stack) {
      expect(door, findsNothing);
      return;
    }
    expect(door, findsOneWidget);
    await tester.tap(door);
    expect(why, 1);

    // A card that is not one of the day's has no Why this card to open.
    await tester.pumpWidget(_back(pill));
    await tester.pumpAndSettle();
    expect(door, findsNothing);
  });

  // D: B's two lines without the line on the front. Go deeper and Why this
  // card side by side on one line, in plain words; the source under them,
  // beside the save and share, and Go deeper's too.
  testWidgets('with D, Go deeper and Why this card share a line and the '
      'source is under them, beside the save and share', (tester) async {
    if (sourceFoot != SourceFoot.links) return;
    final Pill pill = _card();
    int why = 0;
    Pill? opened;
    GoDeeper.open = (context, p) => opened = p;
    await tester.pumpWidget(_back(pill, onWhy: () => why++));
    await tester.pumpAndSettle();
    final Finder foot = find.byKey(ValueKey('card-foot-${pill.id}'));
    Rect words(Finder of, String text) => tester.getRect(
      find
          .descendant(
            of: of,
            matching: find.textContaining(text, findRichText: true),
          )
          .last,
    );
    final Finder door = find.byKey(ValueKey('card-why-${pill.id}'));
    final Rect go = words(foot, 'Go deeper');
    final Rect answer = words(door, 'Why this card');
    final Rect source = words(foot, 'Geopop, YouTube,\u00a02021');
    // One line, Why this card after Go deeper, a step quieter: the same
    // size, a lighter weight, a fainter ink.
    expect((go.center.dy - answer.center.dy).abs(), lessThan(1));
    expect(answer.left, greaterThan(go.right));
    final TextStyle goStyle = styleOf(tester, foot, 'Go deeper');
    final TextStyle whyStyle = styleOf(tester, door, 'Why this card');
    expect(goStyle.fontWeight, FontWeight.w700);
    expect(whyStyle.fontSize, goStyle.fontSize);
    expect(whyStyle.fontWeight!.value, lessThan(goStyle.fontWeight!.value));
    expect(whyStyle.color!.a, lessThan(goStyle.color!.a));
    // The source under them, beside the save and share.
    expect(source.top, greaterThanOrEqualTo(go.bottom));
    final Rect save = tester.getRect(
      find.byIcon(Icons.bookmark_border_rounded).first,
    );
    expect(source.right, lessThanOrEqualTo(save.left));
    expect(source.bottom, greaterThan(save.top));
    // Each opens what it names; the source is Go deeper's.
    await tester.tap(door);
    expect(why, 1);
    await tester.tapAt(source.center);
    expect(opened, pill);
    // Read out, each is a door: Go deeper with its source, and Why this card.
    expect(find.bySemanticsLabel(RegExp('^Go deeper. Source: ')), findsOne);
    expect(find.bySemanticsLabel('Why this card'), findsOne);
  });

  testWidgets('a back short of room keeps Why this card: on Go deeper\'s '
      'line, then the two doors alone, never a scroll', (tester) async {
    if (sourceFoot == SourceFoot.stack) return;
    final Pill pill = _long();
    int why = 0;
    Pill? opened;
    GoDeeper.open = (context, p) => opened = p;
    final Finder foot = find.byKey(ValueKey('card-foot-${pill.id}'));
    Finder inFoot(String text) => find.descendant(
      of: foot,
      matching: find.textContaining(text, findRichText: true),
    );
    // The card of a 375×667 phone and of a 320-wide one, each made shorter
    // two points at a time: the foot gives its row, then the source's words,
    // and the back never scrolls while the rest of it still fits. The one
    // paragraph keeps to the two lines the row beside the save and share
    // holds, as a drawn card's does (kit-bare): on the 320-wide card it would
    // take a third, so the foot goes from its rows to the two doors alone.
    for (final (double width, Set<String> forms) in [
      (339.0, {'rows', 'line', 'doors'}),
      (284.0, {'rows', 'doors'}),
    ]) {
      final Set<String> seen = {};
      for (double height = 560; height >= 260; height -= 2) {
        await tester.pumpWidget(
          _back(pill, onWhy: () => why++, width: width, height: height),
        );
        await tester.pump(const Duration(milliseconds: 600));
        expect(tester.takeException(), isNull);
        final bool scrolls = find
            .descendant(
              of: find.byType(PillCard),
              matching: find.byType(Scrollable),
            )
            .evaluate()
            .any((e) {
              final p =
                  ((e as StatefulElement).state as ScrollableState).position;
              return p.axis == Axis.vertical &&
                  p.hasContentDimensions &&
                  p.maxScrollExtent > 0.5;
            });
        if (scrolls) break;
        // Its row (the source above it), Go deeper's line, or the two doors
        // alone, the source's words gone.
        final String form =
            find
                .byKey(ValueKey('card-foot-line-${pill.id}'))
                .evaluate()
                .isNotEmpty
            ? 'line'
            : inFoot('Geopop').evaluate().isEmpty
            ? 'doors'
            : 'rows';
        if (!seen.add(form)) continue;
        expect(inFoot('Why this card'), findsWidgets, reason: '$form, $width');
        if (form == 'line') {
          // One paragraph, two lines at most: the source between the two
          // doors, each door opening what it names.
          final Finder line = find.byKey(
            ValueKey('card-foot-line-${pill.id}'),
          );
          expect(linesIn(tester, line), lessThanOrEqualTo(2));
          final int before = why;
          await tester.tapAt(wordsAt(tester, line, 'Why'));
          expect(why, before + 1);
          opened = null;
          await tester.tapAt(wordsAt(tester, line, 'Geopop'));
          expect(opened, pill);
        }
        if (form == 'doors') {
          // The source's words give way; Go deeper opens on them.
          expect(inFoot('Geopop'), findsNothing);
          opened = null;
          await tester.tap(inFoot('Go deeper').first);
          expect(opened, pill);
        }
        // Read out, each door is one, and does what it says.
        if (form != 'rows') {
          expect(
            find.semantics.byLabel(RegExp('^Go deeper. Source: ')),
            findsOne,
          );
          opened = null;
          tester.semantics.tap(
            find.semantics.byLabel(RegExp('^Go deeper. ')),
          );
          expect(opened, pill);
          final int before = why;
          tester.semantics.tap(find.semantics.byLabel('Why this card'));
          expect(why, before + 1);
        }
      }
      expect(seen, forms, reason: 'the forms on a card $width wide');
    }
  });

  // The owner's note on build 5: the source squeezed beside the save and
  // share into a column eight lines long. Now it keeps to two lines: beside
  // them, its kind giving way first where that is what keeps it there;
  // else across the card's width, their row left to them under it.
  testWidgets('a source keeps to two lines, beside the save and share or '
      'across the card above them, and is never under them', (tester) async {
    Pill withSource(String source) => cardFromJson({
      'id': 'psychology-foot-across',
      'topic': 'psychology',
      'kind': 'read',
      'difficulty': 'easy',
      'question': 'Does a bad night cost more than the next day?',
      'answer': 'Yes. Insomnia that lasts raises the odds of high blood '
          'pressure and of depression.',
      'move': 'Count the nights, not the night.',
      'source': source,
      'source_kind': 'paper',
    });
    // Two lines beside them only without its kind; and too long for two
    // lines beside them even without it.
    const String near = 'Fernandez-Mendoza & Vgontzas, Curr. Psychiatry Rep.';
    const String far =
        'Fernandez-Mendoza, Vgontzas, Liao & Bixler, Curr. Psychiatry Rep.';
    for (final String source in [near, far]) {
      for (final bool day in [true, false]) {
        // The card a 360×740 phone gives the deck.
        await tester.pumpWidget(
          _back(
            withSource('$source, 2013'),
            onWhy: day ? () {} : null,
            width: 324,
            height: 520,
          ),
        );
        await tester.pumpAndSettle();
        final String where = '${source.length} letters, day: $day';
        final Finder foot = find.byKey(
          const ValueKey('card-foot-psychology-foot-across'),
        );
        final RenderParagraph paragraph = tester.renderObject(
          find
              .descendant(
                of: foot,
                matching: find.textContaining(
                  'Vgontzas',
                  findRichText: true,
                ),
              )
              .last,
        );
        final String plain = paragraph.text.toPlainText(
          includeSemanticsLabels: false,
        );
        final bool kind = plain.contains('Study · ');
        final int at = plain.indexOf(kind ? 'Study · ' : 'Fernandez');
        final List<Rect> lines = [];
        for (final TextBox box in paragraph.getBoxesForSelection(
          TextSelection(baseOffset: at, extentOffset: plain.length),
        )) {
          final Rect r = box.toRect().shift(
            paragraph.localToGlobal(Offset.zero),
          );
          if (!lines.any((l) => (l.top - r.top).abs() < 4)) lines.add(r);
        }
        expect(lines.length, lessThanOrEqualTo(2), reason: where);
        // Clear of the two 44-point targets the save and share are pressed
        // by: beside them, or above their row.
        final Rect save = Rect.fromCenter(
          center: tester
              .getRect(find.byIcon(Icons.bookmark_border_rounded).first)
              .center,
          width: 44,
          height: 44,
        );
        final double right = lines
            .map((l) => l.right)
            .reduce((a, b) => a > b ? a : b);
        final bool across = right > save.left;
        for (final Rect line in lines) {
          expect(
            across ? line.bottom <= save.top : line.right <= save.left,
            isTrue,
            reason: '$where: $line',
          );
        }
        // The one too long even without its kind is set across, kind and
        // all where it has its paragraph to itself (on A's line, Go
        // deeper's name before it, the kind gives way to keep it to two);
        // the other, where it shares no line with Go deeper's name, keeps
        // to the room beside them by giving its kind up.
        if (source == far) {
          expect(across, isTrue, reason: where);
          if (sourceFoot != SourceFoot.line) {
            expect(kind, isTrue, reason: where);
          }
        } else if (sourceFoot != SourceFoot.line) {
          expect(across, isFalse, reason: where);
          expect(kind, isFalse, reason: where);
        }
      }
    }
  });

  test('a page is told the foot, Go deeper and Why this card by name', () {
    const PageEnv env = PageEnv(
      foot: 'line',
      deeper: 'Approfondisci',
      why: 'Perché questa carta',
    );
    final Map<String, Object?> json = env.toJson();
    expect(json['foot'], 'line');
    expect(json['deeper'], 'Approfondisci');
    expect(json['why'], 'Perché questa carta');
    expect(env.copyWith(shown: true).toJson()['why'], 'Perché questa carta');
    expect(const PageEnv().toJson().containsKey('why'), isFalse);
  });

  // The four feet on the owner's own phone: picked in the developer tools
  // (Profile → Debug, "Card foot"), shown at once on a back already turned
  // over, the same name a drawn card's page is told; A as the app ships;
  // and never read by a build without the tools.
  group('picked in the developer tools', () {
    late bool tools;
    setUp(() => tools = debugToolsOn);
    tearDown(() {
      debugToolsOn = tools;
      DebugLooks.reset();
    });

    testWidgets('each foot at once on a back already turned over', (
      tester,
    ) async {
      debugToolsOn = true;
      SharedPreferences.setMockInitialValues({});
      final Pill pill = _card();
      await tester.pumpWidget(_back(pill, onWhy: () {}));
      await tester.pumpAndSettle();
      final Finder foot = find.byKey(ValueKey('card-foot-${pill.id}'));
      final Finder door = find.byKey(ValueKey('card-why-${pill.id}'));
      Rect go() => tester.getRect(
        find
            .descendant(
              of: foot,
              matching: find.textContaining('Go deeper', findRichText: true),
            )
            .first,
      );

      for (final (CardFootPick pick, SourceFoot way) in const [
        (CardFootPick.b, SourceFoot.stack),
        (CardFootPick.c, SourceFoot.pill),
        (CardFootPick.d, SourceFoot.links),
        (CardFootPick.a, SourceFoot.line),
      ]) {
        await DebugLooks.setCardFoot(pick);
        await tester.pump();
        expect(sourceFoot, way, reason: pick.name);
        // What a drawn card's page is told, from the same pick.
        expect(PageEnv(foot: sourceFoot.name).toJson()['foot'], way.name);
        switch (way) {
          // B says Why this card on the front: none on the back.
          case SourceFoot.stack:
            expect(door, findsNothing);
          // C: Go deeper in a pill, Why this card in an outlined one.
          case SourceFoot.pill:
            expect(door, findsOneWidget);
            final Container outlined = tester.widget(
              find.descendant(of: door, matching: find.byType(Container)),
            );
            expect(outlined.foregroundDecoration, isNotNull);
          // D: the two on one line.
          case SourceFoot.links:
            expect(door, findsOneWidget);
            final Rect answer = tester.getRect(
              find
                  .descendant(
                    of: door,
                    matching: find.textContaining(
                      'Why this card',
                      findRichText: true,
                    ),
                  )
                  .last,
            );
            expect((answer.center.dy - go().center.dy).abs(), lessThan(1));
            expect(answer.left, greaterThan(go().right));
          // A: Why this card on the row under Go deeper and the source.
          case SourceFoot.line:
            expect(door, findsOneWidget);
            expect(tester.getRect(door).top, greaterThan(go().bottom));
        }
        expect(tester.takeException(), isNull, reason: pick.name);
      }
    });

    test('A as the app ships, and none read without the tools', () async {
      debugToolsOn = true;
      DebugLooks.reset();
      expect(sourceFoot, builtSourceFoot);
      expect(footPickOf(builtSourceFoot), switch (builtSourceFoot) {
        SourceFoot.line => CardFootPick.a,
        SourceFoot.stack => CardFootPick.b,
        SourceFoot.pill => CardFootPick.c,
        SourceFoot.links => CardFootPick.d,
      });
      SharedPreferences.setMockInitialValues({});
      await DebugLooks.setCardFoot(CardFootPick.d);
      expect(sourceFoot, SourceFoot.links);
      debugToolsOn = false;
      expect(DebugLooks.cardFootPicked, isNull);
      expect(sourceFoot, builtSourceFoot);
    });
  });
}
