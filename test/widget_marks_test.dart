// The home-screen widgets draw the app's own marks, run on the app's own
// numbers and show the bank's own cards in the phone's gallery, but without
// Flutter: each phone keeps a copy. These hold the copies to the app
// (tool/widget_marks.py writes the marks, tool/widget_words.py Android's
// words from the iPhone's).
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Color, Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/subject_icons.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/l10n/l10n.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/knobs.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/remote/widget_knobs.dart';

const String _android = 'android/app/src/main';

void main() {
  group("the widgets' copies of the app's marks", () {
    final String swift = File('ios/AstutWidget/AstutMarks.swift')
        .readAsStringSync();
    final String kotlin = File('$_android/kotlin/com/astuto/app/Marks.kt')
        .readAsStringSync();

    test('every subject the app has a drawing of, and that drawing', () {
      expect(kSubjectIcons, isNotEmpty);
      kSubjectIcons.forEach((String subject, String path) {
        expect(swift, contains('// $path'), reason: 'iPhone: $subject');
        expect(swift, contains('"$subject":'), reason: 'iPhone: $subject');
        final String file =
            'mark_${subject.toLowerCase().replaceAll(' ', '_')}';
        expect(
          File('$_android/res/drawable/$file.xml').readAsStringSync(),
          contains(path),
          reason: 'Android: $subject',
        );
        expect(kotlin, contains('"$subject" -> R.drawable.$file'));
      });
    });

    test('and every subject has one', () {
      for (final topic in kTopics.values) {
        expect(kSubjectIcons, contains(topic.name));
      }
    });
  });

  test("each phone's own numbers are the build's", () {
    // As the app hands them over with nothing said by the server, the
    // switches as 1 or 0.
    final Map<String, Object?> built = jsonDecode(
      WidgetKnobs.json(
        RemoteContext(
          platform: 'ios',
          build: 1,
          language: 'en',
          plus: false,
          daysSinceInstall: 3,
          now: DateTime(2026, 12, 29),
        ),
      ),
    ) as Map<String, Object?>;
    final String swift = File('ios/AstutWidget/AstutWidgetViews.swift')
        .readAsStringSync();
    final String kotlin = File('$_android/kotlin/com/astuto/app/Knobs.kt')
        .readAsStringSync();
    built.forEach((String name, Object? value) {
      final String word = value == 1 ? 'true' : 'false';
      final RegExpMatch? iphone = RegExp('var $name(?:: CGFloat)? = (\\w+)')
          .firstMatch(swift);
      expect(iphone?.group(1), anyOf('$value', word), reason: 'iPhone: $name');
      // The Lock Screen is the iPhone's.
      if (name == 'lock') return;
      final RegExpMatch? android = RegExp('val $name: \\w+ = (\\w+?)f?,')
          .firstMatch(kotlin);
      expect(
        android?.group(1),
        anyOf('$value', word),
        reason: 'Android: $name',
      );
    });
  });

  test('every number can only be what a widget can be drawn with', () {
    // The document's range is inside each phone's own, which is the last
    // word: a number past it leaves the build's.
    final String swift = File('ios/AstutWidget/AstutWidgetViews.swift')
        .readAsStringSync();
    final String kotlin = File('$_android/kotlin/com/astuto/app/Knobs.kt')
        .readAsStringSync();
    for (final RemoteNumber n in [
      WidgetKnobs.kSmall,
      WidgetKnobs.kMedium,
      WidgetKnobs.kLarge,
      WidgetKnobs.kTile,
      WidgetKnobs.kLock,
      WidgetKnobs.kLeast,
      WidgetKnobs.kAir,
      WidgetKnobs.kEdge,
      WidgetKnobs.kHead,
      WidgetKnobs.kFoot,
      WidgetKnobs.kFootEnd,
      WidgetKnobs.kWaiting,
      WidgetKnobs.kHours,
    ]) {
      final String name = n.name.split('.').last;
      final List<RegExpMatch?> phones = [
        RegExp(
          'number\\("$name", [^,]+(?:\\([^)]*\\))?, (\\d+)\\.\\.\\.(\\d+)\\)',
        ).firstMatch(swift),
        if (name != 'lock')
          RegExp('number\\("$name", [^,]+, (\\d+), (\\d+)\\)')
              .firstMatch(kotlin),
      ];
      for (final RegExpMatch? m in phones) {
        expect(m, isNotNull, reason: name);
        expect(int.parse(m!.group(1)!), lessThanOrEqualTo(n.min), reason: name);
        expect(
          int.parse(m.group(2)!),
          greaterThanOrEqualTo(n.max),
          reason: name,
        );
      }
    }
  });

  test('the cards in the gallery are the bank\'s, in their own colours', () {
    final String swift = File('ios/AstutWidget/AstutWidget.swift')
        .readAsStringSync();
    final List<RegExpMatch> cards = RegExp(
      r'WidgetCard\(\[\s*"topic": [^\n]*?"subject": "([^"]+)",\s*"color": "([^"]+)",'
      r'\s*"ink": "([^"]+)",(?: "read": true,)?\s*"question": "([^"]+)",\s*\]\)',
    ).allMatches(swift).toList();
    expect(cards, hasLength(9), reason: 'the five and Explore\'s four');
    String hex(Color c) =>
        '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
    for (final RegExpMatch m in cards) {
      final Pill card = PillBank.cards.firstWhere(
        (Pill p) => p.question == m[4],
        orElse: () => fail('not dealt any more: ${m[4]}'),
      );
      expect(card.topic, m[1]);
      final TopicStyle style = kTopics.values.firstWhere(
        (TopicStyle t) => t.name == m[1],
      );
      expect(hex(style.color), m[2], reason: m[1]);
      expect(hex(style.ink), m[3], reason: m[1]);
    }
  });

  test("Android says the iPhone's words, in every language of the app", () {
    final Map<String, Object?> strings =
        (jsonDecode(
              File('ios/AstutWidget/Localizable.xcstrings').readAsStringSync(),
            ) as Map<String, Object?>)['strings']!
            as Map<String, Object?>;
    List<String> lines(String folder) => [
      for (final RegExpMatch m
          in RegExp('<string name="\\w+">(.*)</string>').allMatches(
            File('$_android/res/$folder/strings.xml').readAsStringSync(),
          ))
        m[1]!.replaceAll(r"\'", "'").replaceAll('&amp;', '&'),
    ];
    final List<String> english = lines('values');
    expect(english, isNotEmpty);
    for (final Locale l in AppLocalizations.supportedLocales) {
      final String code = l.languageCode;
      if (code == 'en') continue;
      final List<String> own = lines('values-$code');
      expect(own, hasLength(english.length), reason: code);
      for (int i = 0; i < own.length; i++) {
        final Map<String, Object?> said =
            (strings[english[i]]! as Map<String, Object?>)['localizations']!
                as Map<String, Object?>;
        final Map<String, Object?> unit =
            (said[code == 'zh' ? 'zh-Hans' : code]!
                    as Map<String, Object?>)['stringUnit']!
                as Map<String, Object?>;
        expect(own[i], unit['value'], reason: '$code: ${english[i]}');
      }
    }
  });
}
