// Photographs the foot of a card's back as build 6 sets it (lib/widgets/
// reveal_body.dart, _Foot; on a drawn card the kit's deeperFoot, docs/cards/
// kit/astute-card.js): the source on two lines at most, beside the save and
// share or across the card above them, never under them, and a video named
// by its channel. On Today, at night, on Astute+, answered and turned:
//
// - the drawn card the owner found the foot badly made on in build 5, "1–2%
//   of bone mass, every month", as it was (bone-before) and as it is
//   (bone-after), on a 390 × 844 iPhone, and as it is on a 375 × 667 one
//   (bone-after-small);
// - three more drawn cards and three in words whose source ran long, now
//   short: drawn-<card> and words-<card>;
// - a card in words with the longest source left, in German on the 320-wide
//   phone, to catch what would overflow (words-smallest, named -de).
//
//   SHOTS=/some/folder PAGE_SHOTS=/folder LANG_SHOT=it \
//     flutter test tool/foot_shots.dart --dart-define=SOURCE_FOOT=links \
//     --update-goldens
//
// once for each foot to be seen (line, the build's own; links, the owner's).
// A drawn card cannot draw its page here, where there is no WebView: its
// page is a photograph in the page's place (FakeWebSurface's face), taken by
// a browser with the kit at the card's own size and three times it, played
// through to its back and told the same foot and language as the app tells
// it, and named <card>-<after|before>-<foot>-<lang>-<phone>.png in
// PAGE_SHOTS (before: the page and the kit as build 5 had them). Each test
// prints the size the card has on its phone, which is the size to take it
// at; a drawn card whose photograph is missing is left out.
//
// A camera, not a check: it lives outside test/ so CI never runs it.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/card_page_store_base.dart';
import 'package:astuto/data/card_pages.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/main.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/widgets/pill_card.dart';
import 'package:astuto/widgets/source_foot.dart';
import 'package:astuto/widgets/web/card_kit.dart';
import 'package:astuto/widgets/web/fake_web_surface.dart';
import 'package:astuto/widgets/web/page_messages.dart';
import 'package:astuto/widgets/web/web_surface.dart';

Future<void> _loadFonts() async {
  final fonts = {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
    'MaterialIcons':
        '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  };
  for (final entry in fonts.entries) {
    final loader = FontLoader(entry.key);
    final bytes = await File(entry.value).readAsBytes();
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
    await loader.load();
  }
}

/// The kit, put together at once: the page is a photograph here, so what
/// the kit would put inside it does not matter.
class _InstantKit extends CardKit {
  @override
  Future<String> page(String html, PageEnv env) => Future.value(html);
}

/// The phones: an iPhone of today, with its notch and home bar; a 375 × 667
/// one, its status bar and no home bar; and the 320-wide phone.
const Map<String, (Size, EdgeInsets)> _phones = {
  'medium': (Size(390, 844), EdgeInsets.only(top: 47, bottom: 34)),
  'small': (Size(375, 667), EdgeInsets.only(top: 20)),
  'smallest': (Size(320, 568), EdgeInsets.only(top: 20)),
};

const double _ratio = 3;

/// The drawn card of the owner's note, and three more drawn cards whose
/// source ran long: a video by its title, a paper by its title, three
/// studies in full.
const String _bone = 'space-bones-in-orbit';
const List<String> _drawn = [
  'maths-duverger-two-parties',
  'psychology-gaze-limit',
  'life-fancy-car-crosswalk',
];

/// Three cards in words whose source ran long: a question, and two read.
const List<String> _words = [
  'maths-averages-8',
  'psychology-insomnia-1',
  'maths-game-theory-4',
];

/// The longest source left in words, for the 320-wide phone in German.
const String _longest = 'psychology-insomnia-1';

Future<void> _settle(WidgetTester tester, [int frames = 14]) async {
  for (int f = 0; f < frames; f++) {
    await tester.pump(const Duration(milliseconds: 90));
  }
}

/// Every picture on screen, decoded before the photograph, in real time.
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

void main() {
  final String out = Platform.environment['SHOTS'] ?? 'shots/foot';
  final String lang = Platform.environment['LANG_SHOT'] ?? 'it';
  final String pages = Platform.environment['PAGE_SHOTS'] ?? 'shots/foot/pages';
  final String foot = sourceFoot.name;

  setUpAll(() async {
    await _loadFonts();
    PillBank.fetch = (url) async => null;
    Remote.fetch = (url) async => null;
  });

  Pill card(String id) => PillBank.cards.firstWhere((p) => p.id == id);

  /// Today on [phone], in [language], with [first] on top of the day's five.
  Future<void> today(
    WidgetTester tester,
    String first, {
    String phone = 'medium',
    String? language,
  }) async {
    final (Size size, EdgeInsets insets) = _phones[phone]!;
    final Locale locale = Locale(language ?? lang);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    // Shadows blurred, as on a phone.
    debugDisableShadows = false;
    final view = tester.view;
    view.physicalSize = size * _ratio;
    view.devicePixelRatio = _ratio;
    view.padding = FakeViewPadding(
      top: insets.top * _ratio,
      bottom: insets.bottom * _ratio,
    );
    view.viewPadding = view.padding;
    tester.platformDispatcher.localesTestValue = [locale];
    tester.platformDispatcher.localeTestValue = locale;
    addTearDown(() {
      view.reset();
      tester.platformDispatcher.clearLocalesTestValue();
      tester.platformDispatcher.clearLocaleTestValue();
    });
    final List<String> deck = [
      first,
      ...pickedPills(seed: 'foot', count: 8)
          .map((p) => p.id)
          .where((id) => id != first && card(id).web == null)
          .take(4),
    ];
    // On Astute+, where every card of the day is one of the reader's own.
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({
      'knowit.onboarded': true,
      'knowit.plus': true,
      'knowit.todayDate': dateKey(DateTime.now()),
      'knowit.todayDeckIds': deck,
      'knowit.todayIndex': 0,
    });
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester, 20);
  }

  /// The size the card on top has on this phone: the size its page is
  /// photographed at.
  void sayCard(WidgetTester tester, String phone) {
    final Size size = tester.getSize(find.byType(PillCard).first);
    // ignore: avoid_print
    print(
      'CARD $phone ${size.width.toStringAsFixed(0)}x'
      '${size.height.toStringAsFixed(0)}',
    );
  }

  Future<void> shoot(
    WidgetTester tester,
    String name, {
    String? language,
  }) async {
    await _decodeShown(tester);
    await expectLater(
      find.byType(MaterialApp).first,
      matchesGoldenFile('$out/$name-$foot-${language ?? lang}.png'),
    );
  }

  Future<void> leave(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    debugDefaultTargetPlatformOverride = null;
    debugDisableShadows = true;
  }

  /// A drawn card's page in place: its photograph, as [when] it was taken.
  /// False where there is none to set.
  bool drawnPage(Pill pill, String when, String phone) {
    final File photo = File('$pages/${pill.id}-$when-$foot-$lang-$phone.png');
    if (!photo.existsSync()) {
      // ignore: avoid_print
      print('NO PAGE ${photo.path}');
      return false;
    }
    final ImageProvider picture = MemoryImage(photo.readAsBytesSync());
    final String html = Directory('tool/cards/bank')
        .listSync(recursive: true)
        .whereType<File>()
        .firstWhere((f) => f.path.endsWith('/${pill.id}.html'))
        .readAsStringSync();
    CardKit.instance = _InstantKit();
    CardPages.instance = CardPages(
      fetch: (url) async => html,
      store: MemoryPageStore(),
    );
    FakeWebSurface.reset();
    // ignore: invalid_use_of_visible_for_testing_member
    WebSurfaces.debugUse(
      () => FakeWebSurface(
        face: (_) => Image(image: picture, fit: BoxFit.fill),
      ),
    );
    return true;
  }

  tearDown(() {
    // ignore: invalid_use_of_visible_for_testing_member
    WebSurfaces.debugUse(null);
    CardKit.instance = CardKit();
    debugDefaultTargetPlatformOverride = null;
    debugDisableShadows = true;
  });

  /// A card in words answered wrong, how sure said, and turned over; a
  /// card to read, turned over.
  Future<void> answer(WidgetTester tester, Pill pill) async {
    if (pill.challenge case final PickOne pick) {
      await tester.tap(
        find.text(pick.options[(pick.correct + 1) % pick.options.length]),
      );
      await _settle(tester, 8);
      final Finder sure = find.text('70%');
      if (sure.evaluate().isNotEmpty) {
        await tester.tap(sure.first);
        await _settle(tester, 20);
      }
    }
    final Finder back = find.byKey(ValueKey('card-foot-${pill.id}'));
    if (back.evaluate().isEmpty) {
      // The card on top, by its head: its middle may be a drawing that
      // keeps its taps.
      final Rect face = tester.getRect(
        find.byWidgetPredicate(
          (w) => w is PillCard && w.pill.id == pill.id && !w.flipped,
        ),
      );
      await tester.tapAt(face.topLeft + const Offset(80, 34));
      await _settle(tester, 20);
    }
    expect(back, findsOneWidget);
  }

  Future<void> drawn(
    WidgetTester tester,
    String id,
    String when,
    String name, {
    String phone = 'medium',
  }) async {
    final Pill pill = card(id);
    if (!drawnPage(pill, when, phone)) {
      await today(tester, id, phone: phone);
      sayCard(tester, phone);
      await leave(tester);
      return;
    }
    await today(tester, id, phone: phone);
    sayCard(tester, phone);
    await _settle(tester, 10);
    await shoot(tester, name);
    await leave(tester);
  }

  testWidgets('the bone card, as build 5 had it', (tester) async {
    await drawn(tester, _bone, 'before', 'bone-before');
  });

  testWidgets('the bone card, as it is', (tester) async {
    await drawn(tester, _bone, 'after', 'bone-after');
  });

  testWidgets('the bone card, as it is, on a 375 × 667 phone', (tester) async {
    await drawn(tester, _bone, 'after', 'bone-after-small', phone: 'small');
  });

  for (final String id in _drawn) {
    testWidgets('a drawn card whose source ran long: $id', (tester) async {
      await drawn(tester, id, 'after', 'drawn-$id');
    });
  }

  for (final String id in _words) {
    testWidgets('a card in words whose source ran long: $id', (tester) async {
      final Pill pill = card(id);
      await today(tester, id);
      await answer(tester, pill);
      await shoot(tester, 'words-$id');
      await leave(tester);
    });
  }

  testWidgets('the longest source in words, in German, on the 320-wide '
      'phone', (tester) async {
    final Pill pill = card(_longest);
    await today(tester, _longest, phone: 'smallest', language: 'de');
    await answer(tester, pill);
    expect(tester.takeException(), isNull);
    // A back this long scrolls on so small a card: at its end, the foot.
    for (final Element e in find
        .descendant(
          of: find.byType(PillCard),
          matching: find.byType(Scrollable),
        )
        .evaluate()) {
      final ScrollPosition p = ((e as StatefulElement).state as ScrollableState)
          .position;
      if (p.axis == Axis.vertical) p.jumpTo(p.maxScrollExtent);
    }
    await _settle(tester, 6);
    await shoot(tester, 'words-smallest', language: 'de');
    await leave(tester);
  });
}
