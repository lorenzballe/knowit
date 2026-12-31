// Photographs the app for the store listings: the screens the listings
// show, as the device DEVICE names shows them (an Android phone, a 7- or
// 10-inch Android tablet, a 6.9- or 6.5-inch iPhone, a 13-inch iPad; see
// _devices), at its own size and with its own status bar and home bar, at
// night, in the language LANG_SHOT names (English when it names none).
//
//   tool/store_shots.sh    # every device and language, then the captions
//
// or one device and language by hand:
//
//   FACES=... SHOTS=/some/folder DEVICE=iphone69 LANG_SHOT=it flutter test --no-pub tool/store_shots.dart --update-goldens
//
// store/compose_shots.py then sets each screen under its caption at each
// store's sizes. A camera, not a check: it lives outside test/ so CI never
// runs it.
//
// The screens: Today on its first card, a globe to tap for the point of the
// sea farthest from land; a drawn card played through, the MRI counted in
// Earths; a card
// in words answered and asked how sure; the same answered at 80% and
// turned over; Your journey; Explore at its top; its page of books and
// courses; and a subject's path, two steps in.
//
// The drawn cards are pages, which a test cannot run. Each is shown as its
// own photograph, taken at the card's size on this phone by
// tool/cards/card_check.cjs with BARE=1 and the same language, so the
// subject's name and the foot are in the reader's words as the app sends
// them; the cards themselves are in English, as they are in the app. FACES
// is the folder those photographs are in: without it, the pictures the app
// ships (web/cards/thumbs/large/) stand in, in English.
//
// Nothing in them is made up about other readers: no crowd's counts and no
// top list. The reader is made up, and only their own numbers are shown. Nor
// does anyone's face sell the app: the row of what founders read is left out
// of the page of books and courses, as the remote document may leave it out.
//
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/card_page_store_base.dart';
import 'package:astuto/data/card_pages.dart';
import 'package:astuto/data/levels.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/main.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/paths/paths.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/journey_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/state/journey_record.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/level_up.dart';
import 'package:astuto/widgets/pill_card.dart';
import 'package:astuto/widgets/web/card_kit.dart';
import 'package:astuto/widgets/web/card_thumb.dart';
import 'package:astuto/widgets/web/fake_web_surface.dart';
import 'package:astuto/widgets/web/page_messages.dart';
import 'package:astuto/widgets/web/web_surface.dart';

import '../test/explore/core_harness.dart';

/// The devices the stores ask pictures of, by the name DEVICE gives:
/// each one's size in points, the room its status bar and home bar take,
/// its pixels to a point, and whether it is an iPhone or iPad (Apple's
/// bars) or an Android phone or tablet (Google's). The pictures are the
/// app as each device lays it out, at its own size: a tablet is the app on
/// a tablet, not a phone's picture made bigger.
class _Device {
  const _Device(
    this.size,
    this.insets,
    this.ratio, {
    required this.apple,
    this.tablet = false,
  });
  final Size size;
  final EdgeInsets insets;
  final double ratio;
  final bool apple;
  final bool tablet;
}

const Map<String, _Device> _devices = {
  // An Android phone, 18.5:9, as many are.
  'android': _Device(
    Size(402, 830),
    EdgeInsets.only(top: 32, bottom: 20),
    3,
    apple: false,
  ),
  // A 7-inch and a 10-inch Android tablet, upright.
  'tab7': _Device(
    Size(600, 960),
    EdgeInsets.only(top: 28, bottom: 20),
    2,
    apple: false,
    tablet: true,
  ),
  'tab10': _Device(
    Size(800, 1280),
    EdgeInsets.only(top: 28, bottom: 20),
    2,
    apple: false,
    tablet: true,
  ),
  // iPhone 16 Pro Max class (6.9-inch): 1320 by 2868 pixels.
  'iphone69': _Device(
    Size(440, 956),
    EdgeInsets.only(top: 62, bottom: 34),
    3,
    apple: true,
  ),
  // iPhone 11 Pro Max class (6.5-inch): 1242 by 2688 pixels.
  'iphone65': _Device(
    Size(414, 896),
    EdgeInsets.only(top: 48, bottom: 34),
    3,
    apple: true,
  ),
  // iPad Pro 13-inch: 2064 by 2752 pixels.
  'ipad13': _Device(
    Size(1032, 1376),
    EdgeInsets.only(top: 24, bottom: 20),
    2,
    apple: true,
    tablet: true,
  ),
};

final _Device _device = _devices[Platform.environment['DEVICE'] ?? 'android']!;
final Size _phone = _device.size;
final EdgeInsets _insets = _device.insets;
final double _ratio = _device.ratio;

/// The phone's language.
final Locale _locale = Locale(Platform.environment['LANG_SHOT'] ?? 'en');

/// The day the pictures are of.
final DateTime _now = DateTime.now();
String _back(int days) =>
    dateKey(DateTime(_now.year, _now.month, _now.day - days));

/// The first card anyone sees in the store: all the farmland on Earth, to
/// cut where the share that feeds animals ends.
const String _first = 'food-cut-the-farmland';

/// A drawn card played through: Holbein's two ambassadors turned until the
/// smear at their feet is a skull.
const String _played = 'art-turn-the-ambassadors';

/// A card in words, answered at 80% and turned over: the planet closest to
/// Earth, averaged over time.
const String _words = 'space-distances-2';

/// A morning's five, each of another subject, all of them cards the owner
/// kept (docs/cards/scelte-owner.json).
const List<String> _five = [
  _first,
  _words,
  'psychology-midas-touch',
  'maths-stack-the-books',
  'history-caesar-cipher-wheel',
];

/// The drawn cards shown played through: their page's end, as its picture.
final Set<String> _turned = {};

/// The photograph standing in for a drawn card's page: its own, taken in
/// the phone's language, where FACES has one; else the app's own picture.
ImageProvider? _face(String id, {required bool end}) {
  final String? faces = Platform.environment['FACES'];
  if (faces != null) {
    final File own = File('$faces/$id-medium-${end ? 'end' : 'start'}.png');
    if (own.existsSync()) return MemoryImage(own.readAsBytesSync());
  }
  final File shipped = File(
    'web/cards/thumbs/large/$id-${end ? 'back' : 'front'}.webp',
  );
  return shipped.existsSync() ? MemoryImage(shipped.readAsBytesSync()) : null;
}

/// A picture of the bank's own, from the folder the site serves them from.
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

/// The kit, put together at once: a page is a photograph here.
class _InstantKit extends CardKit {
  @override
  Future<String> page(String html, PageEnv env) => Future.value(html);
}

/// Every drawn card's page in its place as its photograph, filling the
/// card's own box, which is said once so the photographs can be checked
/// against it.
void _drawnPages() {
  CardKit.instance = _InstantKit();
  CardPages.instance = CardPages(
    fetch: (url) async {
      final String id = url.pathSegments.last.replaceAll('.html', '');
      return '<!-- store-shot $id -->\n'
          '${File('web/cards/pages/$id.html').readAsStringSync()}';
    },
    store: MemoryPageStore(),
  );
  FakeWebSurface.reset();
  WebSurfaces.debugUse(
    () => FakeWebSurface(
      face: (surface) {
        final String? id = RegExp(r'<!-- store-shot ([^ ]+) -->')
            .firstMatch(surface.html ?? '')
            ?.group(1);
        final ImageProvider? face = id == null
            ? null
            : _face(id, end: _turned.contains(id));
        if (face == null) return const SizedBox();
        return LayoutBuilder(
          builder: (context, box) {
            debugPrint('store-shot $id: the card is ${box.biggest}');
            return Image(image: face, fit: BoxFit.fill);
          },
        );
      },
    ),
  );
}

/// What the device draws over the app, as its own screenshot shows it (a
/// screenshot shows no camera hole and no Dynamic Island): the clock on
/// the left; signal, wifi and battery on the right; the home bar at the
/// foot. Apple's in Apple's proportions, Android's in Google's.
class _Bars extends StatelessWidget {
  const _Bars({this.fadeFoot = false});

  /// Whether the page runs under the home bar with no tab bar to stand on,
  /// and fades there as the system's scroll edge does.
  final bool fadeFoot;

  @override
  Widget build(BuildContext context) {
    const Color ink = Color(0xFFF7F6F2);
    final bool apple = _device.apple;
    final double mid = _insets.top / 2 + (apple && !_device.tablet ? 3 : 0);
    final double clock = apple ? (_device.tablet ? 14 : 17) : 14;
    final double icon = apple ? (_device.tablet ? 15 : 17) : 16;
    final double side = apple ? (_device.tablet ? 22 : 34) : 22;
    final Widget battery = Row(
      children: [
        Container(
          width: apple ? 25 : 21,
          height: apple ? 12 : 11,
          padding: const EdgeInsets.all(1.6),
          decoration: BoxDecoration(
            color: ink.withValues(alpha: 0.32),
            borderRadius: BorderRadius.circular(apple ? 4 : 3.5),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: 0.86,
            child: Container(
              decoration: BoxDecoration(
                color: ink,
                borderRadius: BorderRadius.circular(2.4),
              ),
            ),
          ),
        ),
        Container(
          width: 1.6,
          height: 4,
          margin: const EdgeInsets.only(left: 1),
          decoration: BoxDecoration(
            color: ink.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(1),
          ),
        ),
      ],
    );
    // The scroll edge under the status bar, as the system draws it: what
    // scrolls under the clock fades into the night, never cut by it.
    Widget edge({required bool top}) => Positioned(
      top: top ? 0 : null,
      bottom: top ? null : 0,
      left: 0,
      right: 0,
      height: top ? _insets.top + 6 : _insets.bottom + 26,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: top ? Alignment.topCenter : Alignment.bottomCenter,
            end: top ? Alignment.bottomCenter : Alignment.topCenter,
            colors: const [
              Color(0xF2000000),
              Color(0xC0000000),
              Color(0x00000000),
            ],
            stops: const [0, 0.6, 1],
          ),
        ),
      ),
    );
    return IgnorePointer(
      child: Stack(
        children: [
          edge(top: true),
          if (fadeFoot) edge(top: false),
          Positioned(
            top: mid - clock * 0.62,
            left: side,
            child: Text(
              apple ? '9:41' : '8:30',
              style: TextStyle(
                fontFamily: 'Figtree',
                fontSize: clock,
                fontWeight: apple ? FontWeight.w700 : FontWeight.w600,
                color: ink,
                height: 1.25,
              ),
            ),
          ),
          Positioned(
            top: mid - icon / 2,
            right: side - 4,
            child: Row(
              children: [
                Icon(Icons.signal_cellular_alt_rounded, size: icon, color: ink),
                const SizedBox(width: 4),
                Icon(Icons.wifi_rounded, size: icon, color: ink),
                const SizedBox(width: 6),
                battery,
              ],
            ),
          ),
          Positioned(
            bottom: apple ? 8 : 8,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: apple ? (_device.tablet ? 320 : 140) : 108,
                height: apple ? 5 : 4,
                decoration: BoxDecoration(
                  color: ink.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// [app] on the phone, with the phone's own bars over it.
Widget _onPhone(Widget app, {bool fadeFoot = false}) => Directionality(
  textDirection: TextDirection.ltr,
  child: Stack(
    key: const ValueKey('store-phone'),
    children: [
      app,
      Positioned.fill(child: _Bars(fadeFoot: fadeFoot)),
    ],
  ),
);

/// A screen of the app's own, alone, as a page pushed over it is: on a tablet,
/// in the app's column like every other.
Widget _page(Widget home) => MaterialApp(
  locale: _locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: buildAstutoTheme(Brightness.dark),
  debugShowCheckedModeBanner: false,
  builder: (context, child) => PhoneFrame(child: child),
  home: home,
);

Future<void> _settle(WidgetTester tester, [int frames = 14]) async {
  for (int f = 0; f < frames; f++) {
    await tester.pump(const Duration(milliseconds: 90));
  }
}

/// Every picture on screen, decoded before the photograph, in real time.
Future<void> _decodeShown(WidgetTester tester) async {
  for (int round = 0; round < 2; round++) {
    final Set<ImageProvider> shown = {
      for (final Image image in tester.widgetList<Image>(find.byType(Image)))
        image.image,
    };
    if (shown.isEmpty) return;
    final BuildContext context = tester.element(
      find.byKey(const ValueKey('store-phone')),
    );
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
}

/// The phone, held for [tester]: its size, its bars, Android, and the
/// language asked for.
void _hold(WidgetTester tester) {
  debugDefaultTargetPlatformOverride = _device.apple
      ? TargetPlatform.iOS
      : TargetPlatform.android;
  // Shadows blurred, as on a phone, while the pictures are taken.
  debugDisableShadows = false;
  final view = tester.view;
  view.physicalSize = _phone * _ratio;
  view.devicePixelRatio = _ratio;
  view.padding = FakeViewPadding(
    top: _insets.top * _ratio,
    bottom: _insets.bottom * _ratio,
  );
  view.viewPadding = view.padding;
  tester.platformDispatcher.localesTestValue = [_locale];
  tester.platformDispatcher.localeTestValue = _locale;
  tester.platformDispatcher.alwaysUse24HourFormatTestValue = true;
  addTearDown(() {
    view.reset();
    tester.platformDispatcher.clearLocalesTestValue();
    tester.platformDispatcher.clearLocaleTestValue();
    tester.platformDispatcher.clearAlwaysUse24HourTestValue();
    debugDefaultTargetPlatformOverride = null;
    debugDisableShadows = true;
  });
}

/// Nothing asked of the reader over what is photographed.
const Map<String, Object> _quiet = {
  'knowit.onboarded': true,
  'knowit.pushAsked': true,
  'knowit.widgetAsked': true,
  'knowit.accountOffered': true,
  'knowit.reviewAsked': true,
  'knowit.goalAsked': true,
  'knowit.placeAsks': 9,
  // How to say a card is not for them: told already.
  'knowit.lessHintSeen': true,
};

/// A reader a week in, on the free plan, with [deck] dealt today and
/// [read] of it read.
Map<String, Object> _day(List<String> deck, {int read = 0}) => {
  ..._quiet,
  'knowit.plus': false,
  'knowit.todayDate': _back(0),
  'knowit.todayDeckIds': deck,
  'knowit.todayIndex': read,
  'knowit.streak': 6,
  // Past the first card ever read, so the card does not lean aside to
  // show how it is thrown.
  'knowit.pillsRead': 30,
  'knowit.bestStreak': 6,
  'knowit.lastCompletionDate': _back(1),
  'knowit.completedDates': [for (int d = 6; d >= 1; d--) _back(d)],
  'knowit.seenIds': [
    ...PillBank.cards.skip(300).take(30).map((p) => p.id),
    ...deck.take(read),
  ],
};

/// The path photographed.
const String _path = 'economics';

/// Every message of the document put away: the pictures are the app's pages,
/// and not a window that rises over them that week.
Map<String, Object> get _putAway => {
  'knowit.messages': jsonEncode({
    for (final Object? m
        in (Remote.config['messages']! as Map)['messages']! as List)
      (m! as Map)['id']! as String: const {'days': 1, 'gone': true},
  }),
};

/// A reader on Astute+ in the first chapter of [path], two steps done.
Map<String, Object> _onPath(LearnPath path) => {
  ..._day(_five, read: 2),
  'knowit.plus': true,
  'knowit.pathMarks': jsonEncode({
    'follow:${path.id}':
        '${_now.subtract(const Duration(days: 6)).millisecondsSinceEpoch ~/ 1000}',
    for (final PathStep s in path.chapters.first.steps.take(2))
      'done:${s.id}': '1',
  }),
};

/// [config] with no row of what founders read on Explore's pages.
RemoteConfig _withoutFounders(RemoteConfig config) {
  final Map<String, Object?> explore =
      jsonDecode(jsonEncode(config.part('explore'))) as Map<String, Object?>;
  for (final Object? page in explore['pages']! as List<Object?>) {
    ((page! as Map<String, Object?>)['sections']! as List<Object?>).removeWhere(
      (s) => (s! as Map<String, Object?>)['block'] == 'founders',
    );
  }
  return RemoteConfig(
    hash: '${config.hash}-store',
    schema: config.schema,
    parts: {...config.parts, 'explore': explore},
  );
}

/// A reader twelve weeks in, on Astute+, as tool/site_shots.dart has them:
/// what the phone would have written down, and each day's log.
({Map<String, Object> prefs, Map<String, List<int>> log}) _twelveWeeks() {
  final rand = math.Random(7);
  final DateTime day0 = DateTime.utc(
    _now.year,
    _now.month,
    _now.day,
  ).subtract(const Duration(days: 85));
  String key(int d) => dateKey(day0.add(Duration(days: d)));
  const Set<int> off = {3, 5, 8, 12, 17, 22, 26, 31, 35, 39, 59, 63, 67, 70};
  const List<int> weekly = [16, 21, 22, 24, 20, 25, 27, 24, 28, 27, 30, 33, 15];
  const Map<String, int> bySubject = {
    'space': 40,
    'history': 36,
    'psychology': 32,
    'economics': 27,
    'human_body': 24,
    'nature': 22,
    'technology': 19,
    'thinking': 18,
    'pop_culture': 14,
    'medicine': 12,
    'cinema': 11,
    'philosophy': 10,
    'food': 9,
    'science': 8,
    'art': 7,
    'language': 6,
    'music': 5,
    'weird_facts': 5,
    'sport': 4,
    'life': 3,
  };
  final perDay = List<int>.filled(86, 0);
  for (var w = 0; w < 13; w++) {
    final days = [
      for (var d = 0; d < 86; d++)
        if ((d + 1) ~/ 7 == w && !off.contains(d)) d,
    ];
    final int base = weekly[w] ~/ days.length;
    final int rem = weekly[w] - base * days.length;
    final order = [...days]
      ..sort((a, b) => (a * 37 % 11).compareTo(b * 37 % 11));
    for (final d in days) {
      perDay[d] = base + (order.indexOf(d) < rem ? 1 : 0);
    }
  }
  final slots = <(double, String)>[];
  final ranked = bySubject.keys.toList();
  for (var r = 0; r < ranked.length; r++) {
    final int c = bySubject[ranked[r]]!;
    final double from = 0.6 * r / (ranked.length - 1);
    for (var j = 0; j < c; j++) {
      slots.add((from + (j + 0.5) / c * (1 - from), ranked[r]));
    }
  }
  slots.sort((a, b) => a.$1.compareTo(b.$1));
  final used = <String>{};
  Pill pick(String subject, double t) {
    final String name = kTopics[subject]!.name;
    final Difficulty want = t < 0.35
        ? Difficulty.easy
        : t < 0.75
        ? Difficulty.medium
        : (rand.nextBool() ? Difficulty.hard : Difficulty.medium);
    final pool = PillBank.cards.where(
      (p) => p.topic == name && !used.contains(p.id),
    );
    final Pill card =
        pool
            .where((p) => p.difficulty == want && p.challenge is PickOne)
            .firstOrNull ??
        pool.where((p) => p.difficulty == want).firstOrNull ??
        pool.first;
    used.add(card.id);
    return card;
  }

  final readDays = <String, List<String>>{};
  final reads = <(int, Pill, double)>[];
  var slot = 0;
  for (var d = 0; d < 86; d++) {
    for (var i = 0; i < perDay[d]; i++) {
      final (double t, String subject) = slots[slot++];
      final Pill card = pick(subject, t);
      readDays.putIfAbsent(key(d), () => []).add(card.id);
      reads.add((d, card, d / 85));
    }
  }
  final events = <(int, Map<String, Object>)>[];
  final answers = <String, Map<String, Object>>{};
  const levels = [50, 60, 70, 80, 90];
  for (final (int d, Pill card, double t) in reads) {
    if (card.challenge is! PickOne || rand.nextDouble() > 0.75) continue;
    final pick = card.challenge as PickOne;
    final List<int> weights = t < 0.4 ? [1, 2, 3, 4, 4] : [2, 3, 4, 3, 2];
    var roll = rand.nextInt(weights.reduce((a, b) => a + b));
    var c = 0;
    while (roll >= weights[c]) {
      roll -= weights[c++];
    }
    final int sure = levels[c];
    final double offBy = 0.31 - 0.29 * t;
    var day = d;
    var right = rand.nextDouble() < (sure / 100 - offBy).clamp(0.05, 0.98);
    events.add((day, {'c': sure, 'k': right, 'p': card.id, 'd': key(day)}));
    const comeBack = [2, 7, 21];
    const keep = [1.08, 0.86, 0.52];
    var run = right ? 1 : 0;
    while (run < 3 && day + comeBack[run] <= 85) {
      day += comeBack[run];
      final double now = 0.31 - 0.29 * day / 85;
      right =
          rand.nextDouble() <
          ((sure / 100 - now) * keep[run]).clamp(0.05, 0.98);
      events.add((day, {'c': sure, 'k': right, 'p': card.id, 'd': key(day)}));
      run = right ? run + 1 : 0;
    }
    answers[card.id] = {
      'r': '${right ? pick.correct : (pick.correct + 1) % pick.options.length}',
      'c': sure,
      if (run != 0) 's': run,
      if (run < 3) 'd': key(day + comeBack[run]),
    };
  }
  events.sort((a, b) => a.$1.compareTo(b.$1));
  final log = <String, List<int>>{};
  for (var d = 0; d < 86; d++) {
    if (perDay[d] == 0) continue;
    final parts = List<int>.filled(4, 0);
    for (var i = 0; i < perDay[d]; i++) {
      final int r = rand.nextInt(100);
      parts[r < 44 ? 0 : (r < 56 ? 1 : (r < 92 ? 2 : 3))] += 1;
    }
    log[key(d)] = [0, perDay[d] * (34 + 10 * d ~/ 85), ...parts];
  }
  return (
    prefs: {
      ..._quiet,
      'knowit.plus': true,
      'knowit.streak': 12,
      'knowit.bestStreak': 19,
      'knowit.lastCompletionDate': key(85),
      'knowit.completedDates': [
        for (var d = 0; d < 86; d++)
          if (perDay[d] > 0) key(d),
      ],
      'knowit.seenIds': [for (final r in reads) r.$2.id],
      'knowit.readDays': jsonEncode(readDays),
      'knowit.judgements': jsonEncode([for (final e in events) e.$2]),
      'knowit.answersJson': jsonEncode(answers),
    },
    log: log,
  );
}

void main() {
  final String out = Platform.environment['SHOTS'] ?? 'shots/store';

  setUpAll(() async {
    await loadFonts();
    PillBank.fetch = (url) async => null;
    Remote.fetch = (url) async => null;
    // A build of today's: the sections the document keeps for new builds
    // are on, the ones it keeps for old ones off.
    Remote.build = 99;
    CardThumb.image = _picture;
  });

  tearDown(() {
    WebSurfaces.debugUse(null);
    CardKit.instance = CardKit();
  });

  Future<void> shoot(WidgetTester tester, String name) async {
    await _decodeShown(tester);
    await expectLater(
      find.byKey(const ValueKey('store-phone')),
      matchesGoldenFile('$out/$name.png'),
    );
  }

  /// The app as a reader opens it, with [prefs] stored.
  Future<void> open(WidgetTester tester, Map<String, Object> prefs) async {
    _hold(tester);
    _drawnPages();
    SharedPreferences.setMockInitialValues({..._putAway, ...prefs});
    await tester.pumpWidget(_onPhone(const AstutoApp()));
    await _settle(tester, 20);
  }

  testWidgets('1: today, on the first card', (tester) async {
    await open(tester, _day(_five));
    await _settle(tester, 10);
    await shoot(tester, 'shot-today');
  });

  testWidgets('2: a drawn card, played through', (tester) async {
    _turned.add(_played);
    addTearDown(_turned.clear);
    await open(tester, _day([_played, ..._five.skip(1)]));
    await _settle(tester, 10);
    await shoot(tester, 'shot-drawn');
  });

  testWidgets('3: a card in words, answered, asked how sure', (tester) async {
    await open(tester, _day([_words, ..._five.where((id) => id != _words)]));
    final Pill pill = PillBank.byId(_words)!;
    final PickOne asked = pill.challenge as PickOne;
    await tester.tap(find.text(asked.options[asked.correct]));
    await _settle(tester, 12);
    await shoot(tester, 'shot-sure');
  });

  testWidgets('4: a card in words, answered at 80% and turned', (tester) async {
    await open(tester, _day([_words, ..._five.where((id) => id != _words)]));
    final Pill pill = PillBank.byId(_words)!;
    final PickOne asked = pill.challenge as PickOne;
    await tester.tap(find.text(asked.options[asked.correct]));
    await _settle(tester, 8);
    final Finder sure = find.text('80%');
    expect(sure, findsWidgets);
    await tester.tap(sure.first);
    await _settle(tester, 20);
    final Finder foot = find.byKey(ValueKey('card-foot-${pill.id}'));
    if (foot.evaluate().isEmpty) {
      await tester.tap(find.byType(PillCard).last);
      await _settle(tester, 20);
    }
    await _settle(tester, 20);
    await shoot(tester, 'shot-answer');
  });

  testWidgets('5: your journey', (tester) async {
    _hold(tester);
    final reader = _twelveWeeks();
    final AppState app = await readyApp(reader.prefs);
    final JourneyRecord before = app.record;
    app.dayLog = {
      for (final e in reader.log.entries)
        e.key: [before.scoreOn(e.key), ...e.value.skip(1)],
    };
    // Told already: the journey opens on itself, not on a new level.
    await LevelMemory.keep(levelStandingOf(app, null).reached);
    await tester.pumpWidget(
      _onPhone(_page(JourneyScreen(app: app, onBack: () {})), fadeFoot: true),
    );
    for (int f = 0; f < 40; f++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await shoot(tester, 'shot-journey');
  });

  testWidgets('6: explore at its top, its books and courses', (tester) async {
    await open(tester, _day(_five, read: 2));
    Remote.adopt(_withoutFounders(Remote.config));
    await tester.tap(find.byKey(const ValueKey('tab-Explore')).first);
    await _settle(tester, 24);
    await shoot(tester, 'shot-explore');
    await tester.tap(find.byKey(const ValueKey('page-learn-off')));
    await _settle(tester, 30);
    await shoot(tester, 'shot-learn');
  });

  testWidgets("7: a subject's path, two steps in", (tester) async {
    // Opened once first, so the courses the path goes through are known.
    await open(tester, _day(_five));
    final LearnPath path = pathById(_path)!;
    await tester.pumpWidget(const SizedBox());
    await open(tester, _onPath(path));
    await tester.tap(find.byKey(const ValueKey('tab-Explore')).first);
    await _settle(tester, 24);
    // The chip is keyed by the subject's name, not by the path's key.
    final Finder chip = find.byKey(const ValueKey('subject-Economics-off'));
    await tester.ensureVisible(chip);
    await _settle(tester, 6);
    await tester.tap(chip);
    await _settle(tester, 30);
    await shoot(tester, 'shot-path');
  });
}
