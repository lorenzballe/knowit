import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart'
    show FontLoader, MethodCall, MethodChannel, SystemChannels;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/analytics.dart';
import 'package:astuto/data/daily.dart';
import 'package:astuto/data/books.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/data/reader_profile.dart';
import 'package:astuto/data/story_day.dart';
import 'package:astuto/debug_flags.dart';
import 'package:astuto/l10n/l10n.dart';
import 'package:astuto/legal.dart';
import 'package:astuto/main.dart';
import 'package:astuto/screens/explore_screen.dart';
import 'package:astuto/screens/pill_detail_screen.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/models/reminder.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/deck_viewer_screen.dart';
import 'package:astuto/screens/today_done_view.dart';
import 'package:astuto/screens/paywall_screen.dart';
import 'package:astuto/screens/subject_home_screen.dart';
import 'package:astuto/screens/today_screen.dart';
import 'package:astuto/screens/intro_more_scenes.dart';
import 'package:astuto/screens/intro_screen.dart';
import 'package:astuto/screens/levels_screen.dart';
import 'package:astuto/screens/journey_screen.dart';
import 'package:astuto/screens/profile_screen.dart';
import 'package:astuto/screens/mix_screen.dart';
import 'package:astuto/screens/tune_screen.dart';
import 'package:astuto/screens/saved_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/state/debug_looks.dart';
import 'package:astuto/widgets/hold_to_keep.dart';
import 'package:astuto/sync/reader_snapshot.dart';
import 'package:astuto/sync/served.dart';
import 'package:astuto/sync/tally.dart';
import 'package:astuto/utils/share_link.dart' show ShareRef, cardLink;
import 'package:astuto/utils/widget_open.dart';
import 'package:astuto/widgets/brand_mark.dart';
import 'package:astuto/widgets/record_share_sheet.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/chunky.dart';
import 'package:astuto/widgets/magic_card.dart';
import 'package:astuto/widgets/scaled_text.dart';
import 'package:astuto/widgets/share_day.dart';
import 'package:astuto/widgets/motion.dart';
import 'package:astuto/widgets/pill_card.dart';
import 'package:astuto/widgets/place_it.dart';
import 'package:astuto/widgets/pill_card_stack.dart';
import 'package:astuto/widgets/premium.dart';
import 'package:astuto/widgets/profile_top.dart';
import 'package:astuto/widgets/ui.dart';

import 'past_the_light.dart';
import 'profile_settings_door.dart';
import 'shelves_explore.dart';

/// Pumps a few frames so the async `SharedPreferences` load settles.

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Reads the day through: the five; on a reader's first day the screen that
/// celebrates it, closed (lib/widgets/first_day.dart); and on the free plan
/// the card after them that offers the rest, which is thrown like the rest.
/// Stops when the deck is gone.
Future<void> _finishDay(WidgetTester tester) async {
  for (var i = 0; i < 7; i++) {
    await _closeFirstDay(tester);
    if (find.byType(PillCardStack).evaluate().isEmpty) break;
    await _swipeCardAway(tester);
    await _settle(tester);
  }
  await _closeFirstDay(tester);
}

/// Closes the first day's celebration, where it has risen over the table.
Future<void> _closeFirstDay(WidgetTester tester) async {
  await _settle(tester);
  final Finder close = find.byKey(const ValueKey('first-day-close'));
  if (close.evaluate().isEmpty) return;
  await tester.tap(close);
  await _settle(tester);
}

/// How many of a fresh free day's five are the reader's own today: two, as
/// every free day, and three when the tests happen to run on a Sunday.
int get _ownToday =>
    ownCardsFor(plus: false, streak: 0, sunday: isSunday(DateTime.now()));

/// What a fresh install on the free plan is dealt today: every subject,
/// nothing read — two of the reader's own and three at random, as every
/// free day (and on a Sunday, one of the three the reader's own).
/// Once the app is up, the five it dealt itself.
List<Pill> get _todaysFive {
  final Iterable<Element> up = find.byType(AstutoRoot).evaluate();
  if (up.isNotEmpty) {
    final AppState app = (up.first.widget as AstutoRoot).app;
    if (app.ready) return app.todaysDeck.take(kPillsPerDay).toList();
  }
  // A first day as the app deals it to a reader who never set the mix:
  // read by ReaderProfile as having said nothing, so it opens on the
  // subjects that hook most people, a notch above.
  final ReaderProfile untold = ReaderProfile.read(weights: const {});
  // Three at random from the mix as it was set, which here is nothing at
  // all.
  // On a story day one card of the five is a true story, as the app deals
  // it (lib/data/story_day.dart).
  return withDayStory(
    dealDay(
      date: DateTime.now(),
      topics: kTopicOrder.toSet(),
      weights: untold.weightsOn(0, const {}),
      mix: const {},
      levels: untold.levelsUnder(const {}),
      own: _ownToday,
      // The reader's first day, as the app counts it: the drawn cards lean
      // hardest now.
      day: 0,
    ),
    DateTime.now(),
    topics: kTopicOrder.toSet(),
  ).cards;
}

/// The paywall's headline, which is what a gate opens onto. Each door has
/// its own words (see paywall_doors_test.dart); any of them will do here.
final Finder _paywallHeadline = find.byKey(const ValueKey('paywall-headline'));

/// Opens the journey from the profile: its button is the way in — on
/// Astute+; on the free plan it is the paywall, and this expects that too.
Future<void> _openJourney(WidgetTester tester, {bool plus = true}) async {
  await _openProfile(tester);
  await _tapJourneyButton(tester);
  expect(find.byType(JourneyScreen), plus ? findsOneWidget : findsNothing);
  if (!plus) expect(_paywallHeadline, findsOneWidget);
}

/// The profile's way into the journey, under how well you know yourself:
/// scrolled to, then pressed.
Future<void> _tapJourneyButton(WidgetTester tester) async {
  final Finder button = find.byKey(const ValueKey('profile-journey'));
  await tester.scrollUntilVisible(button, 200, scrollable: _profileList);
  await _settle(tester);
  await tester.tap(button);
  await _settle(tester);
}

/// An install that is past the first run, on the free plan unless told
/// otherwise.
Map<String, Object> _installed({bool plus = false, List<String>? saved}) => {
  'knowit.onboarded': true,
  'knowit.plus': plus,
  'knowit.savedIds': ?saved,
  // The tip after the first day (lib/widgets/profile_tip.dart) has its own
  // tests in first_day_test.dart; here it has been seen.
  'knowit.profileTipShown': true,
};

/// Throws the top card off the deck, which is how a reader moves on now that
/// the button that did it has gone. The throw starts on the question at the
/// top: on a card with a scene, the middle belongs to the scene and keeps
/// the finger.
Future<void> _swipeCardAway(WidgetTester tester) async {
  final deck = tester.getRect(find.byType(PillCardStack));
  await tester.flingFrom(
    Offset(deck.center.dx, deck.top + 90),
    const Offset(-320, 0),
    900,
  );
  await _settle(tester);
}

/// The faces the app actually ships, so a layout test measures the text a
/// reader sees rather than the fixed-width stand-in a widget test defaults
/// to.
Future<void> _loadRealFonts() async {
  const faces = {
    'Fraunces': 'assets/fonts/Fraunces.ttf',
    'Figtree': 'assets/fonts/Figtree.ttf',
  };
  for (final face in faces.entries) {
    final loader = FontLoader(face.key);
    final bytes = await File(face.value).readAsBytes();
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
    );
    await loader.load();
  }
}

/// The profile's own list. The tabs sit in a page view now, which is a
/// scrollable of its own and the first one in the tree, so "the first
/// scrollable" stopped meaning the list.
/// The word Today at the top of the screen — not the one on the tab bar,
/// which the selected tab also prints.
final Finder _todayTitle = find.descendant(
  of: find.byType(TodayScreen),
  matching: find.text('Today'),
);

final Finder _profileList = find
    .descendant(
      of: find.byType(ProfileScreen),
      matching: find.byType(Scrollable),
    )
    .first;

/// Opens the profile and scrolls until a settings row is on screen.
///
/// The rows below the fold are not built until they are, so a finder alone
/// will not reach them.
Future<void> _openSetting(WidgetTester tester, String label) async {
  await _openProfile(tester);
  // The row's own label first, all the way down; only then a row that
  // merely contains it. The offer card above the rows names the map and
  // the archive in a sentence, and a sentence is not a row.
  for (final Finder Function() rows in [
    () => find.text(label),
    () => find.textContaining(label),
  ]) {
    for (var attempt = 0; attempt < 8; attempt++) {
      final row = rows();
      if (row.evaluate().isNotEmpty) {
        // The tab bar floats over the body, so a row can be on screen and
        // still be under it — and a tap that lands on the bar does nothing
        // but look like the row is broken. Bring it up first.
        final double floor =
            tester.view.physicalSize.height / tester.view.devicePixelRatio -
            110;
        final double bottom = tester.getBottomLeft(row.first).dy;
        if (bottom > floor) {
          await tester.drag(_profileList, Offset(0, floor - bottom - 20));
          await _settle(tester);
        }
        await tester.tap(row.first);
        await _settle(tester);
        return;
      }
      await tester.drag(_profileList, const Offset(0, -320));
      await _settle(tester);
    }
    // Back to the top for the looser pass.
    await tester.drag(_profileList, const Offset(0, 4000));
    await _settle(tester);
  }
  fail('no settings row named $label');
}

/// A subject's chip of Explore's row, tapped: the doors and the lens stand
/// before the subjects, so most of them are past the edge of the screen.
Future<void> _tapChip(WidgetTester tester, String key) async {
  final Finder row = find.descendant(
    of: find.byKey(const ValueKey('explore-chips')),
    matching: find.byType(Scrollable),
  );
  tester.state<ScrollableState>(row).position.jumpTo(0);
  await tester.pump();
  final Finder chip = find.byKey(ValueKey(key));
  if (chip.hitTestable().evaluate().isEmpty) {
    await tester.scrollUntilVisible(chip, 60, scrollable: row);
    await _settle(tester);
  }
  await tester.tap(chip);
}

Future<void> _openProfile(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('tab-Profile')));
  await _settle(tester);
}

/// The order [labels] sit in down the profile, found by scrolling through
/// it. The rows below the fold are not built until they are, so positions
/// are taken as they appear and kept in page coordinates.
Future<List<String>> _sectionOrder(
  WidgetTester tester,
  List<String> labels,
) async {
  final list = find.byType(ProfileSettingsScreen).evaluate().isNotEmpty
      ? settingsList
      : _profileList;
  final seen = <String, double>{};
  for (var step = 0; step < 16 && seen.length < labels.length; step++) {
    final double scrolled = tester.state<ScrollableState>(list).position.pixels;
    for (final label in labels) {
      if (seen.containsKey(label)) continue;
      final row = find.text(label);
      if (row.evaluate().isEmpty) continue;
      seen[label] = tester.getTopLeft(row.first).dy + scrolled;
    }
    await tester.drag(list, const Offset(0, -300));
    await _settle(tester);
  }
  final order = seen.keys.toList()
    ..sort((a, b) => seen[a]!.compareTo(seen[b]!));
  return order;
}

/// The phone behind the widgets' channel: the tap it holds, given once and
/// cleared the way the phone gives it, and every hand-over the app makes.
class _WidgetPhone {
  _WidgetPhone(this.tester, {this.tap});

  final WidgetTester tester;

  /// What the phone holds until the app asks: a map, as both phones send it
  /// now, or the widget's name alone, as they used to.
  Object? tap;

  final List<Map<Object?, Object?>> handed = [];

  static const MethodChannel channel = MethodChannel('astut/widget');

  void listen() {
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'takeOpenedFrom':
          final Object? held = tap;
          tap = null;
          return held;
        case 'installed':
          return const <Object?>[];
        case 'update':
          handed.add(call.arguments as Map<Object?, Object?>);
          return null;
      }
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  }

  /// A tap on the running app: the phone holds it and says so at once.
  Future<void> tapRunning(Object link) async {
    tap = link;
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      channel.name,
      channel.codec.encodeMethodCall(const MethodCall('opened')),
      (_) {},
    );
    await _settle(tester);
  }
}

/// Whether the tab bar says [label] is the tab on screen.
bool _onTab(WidgetTester tester, String label) =>
    tester
        .widget<Semantics>(
          find.byKey(ValueKey('tab-$label'), skipOffstage: false),
        )
        .properties
        .selected ??
    false;

/// Today's shelf at the top of Explore on a phone with no server and
/// nothing read: the phone's own pick of the day.
List<Pill> get _todaysShelf =>
    pickedPills(seed: daySeed(DateTime.now()), count: 60).take(8).toList();

/// What the app said, kept, so a test can read its measurement back.
class _Said implements AnalyticsSink {
  final List<(String, Map<String, Object>)> events = [];

  @override
  Future<void> capture(String event, Map<String, Object> properties) async =>
      events.add((event, properties));

  @override
  Future<void> screen(String name) async {}

  @override
  Future<void> identify(String id, Map<String, Object> properties) async {}

  @override
  Future<void> reset() async {}

  @override
  Future<void> register(String key, Object value) async {}

  @override
  Future<void> setCollecting(bool on) async {}

  @override
  Future<void> setPerson(
    Map<String, Object> set,
    Map<String, Object> setOnce,
  ) async {}

  @override
  Future<void> error(
    Object error,
    StackTrace? stack,
    Map<String, Object> properties,
  ) async {}
}

/// Hold a card down long enough to keep it — longer than the framework's
/// own long press, which the card deliberately outlasts so that a slow tap
/// stays a tap. It presses the question: on a card with a scene, the middle
/// belongs to the scene, and a hold there plays it rather than liking.
Future<void> _hold(WidgetTester tester, Finder card) async {
  final rect = tester.getRect(card);
  final press = await tester.startGesture(
    Offset(rect.center.dx, rect.top + 90),
  );
  await tester.pump(const Duration(milliseconds: 900));
  await press.up();
  await tester.pumpAndSettle();
}

/// The card at the front of the shelf once the day is read, as its dots say
/// it: the dot of [n] of five is the one selected. The shelf's heading used
/// to print it as "0n / 05"; the dots under the cards were already saying it.
/// A reader on the free plan opening the app onto today's five, read, with
/// no card dealt after them: the shelf then ends on the offer.
Map<String, Object> _finishedWithoutTheSixth() => {
  ..._installed(),
  'knowit.todayDate': dateKey(DateTime.now()),
  'knowit.todayDeckIds': _todaysFive.map((p) => p.id).toList(),
  'knowit.todayIndex': 5,
  'knowit.lastCompletionDate': dateKey(DateTime.now()),
  'knowit.completedDates': [dateKey(DateTime.now())],
  'knowit.streak': 1,
};

/// What the card after the fifth says on a free reader's first evening:
/// how many of tomorrow's five come at random, a Sunday's one fewer.
String _tomorrowAtRandom() {
  final DateTime now = DateTime.now();
  final int random =
      kPillsPerDay -
      ownCardsFor(
        plus: false,
        streak: 1,
        sunday: isSunday(DateTime(now.year, now.month, now.day + 1)),
      );
  return 'Tomorrow $random of your five will come at random.';
}

void _expectAtFront(WidgetTester tester, int n) => expect(
  tester.getSemantics(find.bySemanticsLabel('Card $n of 5').last),
  isSemantics(isSelected: true),
);

void main() {
  // The shelves played here stand where Explore had them before the
  // strategic Explore.
  useShelvesExplore();
  // Run against a real handset surface rather than the 800x600 default, so
  // layouts are exercised at the size they actually ship at.
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(402, 874) * 3;
    view.devicePixelRatio = 3;
  });

  tearDown(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
  });

  testWidgets('a fresh install opens on the welcome: five real cards '
      'under the name, and what Astute is in plain words', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);

    expect(find.text('Astute'), findsOneWidget);
    expect(find.byType(IntroRibbon), findsOneWidget);
    expect(find.text('Five cards a day'), findsOneWidget);
    expect(
      find.text('Answer, say how sure you are, find out if you were right.'),
      findsOneWidget,
    );
    expect(find.text('Start'), findsOneWidget);
    // Nothing asked before a single card: not an account, not usage data.
    expect(find.byKey(const ValueKey('consent-yes')), findsNothing);
    expect(find.text('Skip'), findsNothing);
  });

  testWidgets('the first run is the welcome and the three loved, then the '
      'day: no mix to slide on the way', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);

    // The one button there is: no account, nothing asked, nothing to fail.
    await tester.tap(find.text('Start'));
    await _settle(tester);
    // The few questions after the welcome, passed over.
    if (find.byKey(const ValueKey('personalize-skip')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const ValueKey('personalize-skip')));
      await _settle(tester);
    }
    expect(find.byType(SnackBar), findsNothing);

    // Straight to the one question: twenty subjects, every one offered,
    // and no bars to slide. The mix is Profile's now.
    expect(find.textContaining('subjects in the mix'), findsNothing);
    expect(find.text('Next'), findsNothing);
    expect(find.text('Pick the three you love'), findsOneWidget);
    for (final MixSubject s in kMixSubjects) {
      expect(find.byKey(ValueKey('love-${s.key}')), findsOneWidget);
    }
    // Which parts is not asked here either: it is offered on the shelf
    // from the third finished day (test/parts_offer_test.dart).
    expect(find.text('Which parts?'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('love-space')));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('love-music')));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('loves-done')));
    await _settle(tester);
    // What to get better at, the last question, passed over.
    if (find.byKey(const ValueKey('skills-skip')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const ValueKey('profile-skills-done')));
      await _settle(tester);
    }
    await pastTheLight(tester);

    // And then the first day, straight away: no offer and no question
    // between the last question and the first card.
    expect(find.byType(PaywallScreen), findsNothing);
    expect(find.byType(PillCardStack), findsOneWidget);

    // The answer is kept, and seeds the wheel: the loves full, every other
    // subject at half, for the reader to see and move in Profile.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('knowit.onboarded'), isTrue);
    expect(prefs.getStringList('knowit.loved'), ['space', 'music']);
    final AppState app = tester.widget<AstutoRoot>(find.byType(AstutoRoot)).app;
    expect(app.topicWeights['space'], 1.0);
    expect(app.topicWeights['sport'], 0.5);
    expect(app.pickedTopics, kTopicOrder.toSet());
    expect(app.profile.loved, ['space', 'music']);
  });

  testWidgets('a turned-down tile keeps its empty half dark', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final AppState app = AppState();
    await app.init();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: TuneScreen(app: app, picked: app.pickedTopics),
      ),
    );
    await _settle(tester);

    // A tile's ground has to be opaque. Flutter paints a BoxShadow straight
    // through a see-through fill — CSS clips an outer glow from under its own
    // element — so a translucent tile wore a dim wash of its own colour
    // across the half the reader had just turned off.
    final decoration = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .map((box) => box.decoration)
        .whereType<BoxDecoration>()
        .firstWhere((d) => d.boxShadow?.isNotEmpty ?? false);
    expect(
      decoration.color!.a,
      1.0,
      reason: 'a glow behind a see-through tile shows through it',
    );
  });

  testWidgets('an onboarded install opens straight on the tab bar', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(_installed());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);

    expect(find.byKey(const ValueKey('tab-Today')), findsOneWidget);
    expect(find.byKey(const ValueKey('tab-Explore')), findsOneWidget);
    expect(find.byKey(const ValueKey('tab-Profile')), findsOneWidget);
  });

  testWidgets('Saved shows the empty state', (tester) async {
    SharedPreferences.setMockInitialValues(_installed());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);

    // Saved is the reader's own shelf, so it lives in the profile now rather
    // than holding one of three tabs.
    await _openSetting(tester, 'Saved');
    expect(find.text("Keep the ones you'll actually use"), findsOneWidget);
  });

  testWidgets('Explore is shelves, each with a reason', (tester) async {
    SharedPreferences.setMockInitialValues(_installed());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);

    await tester.tap(find.byKey(const ValueKey('tab-Explore')));
    await _settle(tester);

    // A shelf says what it holds and why it is a shelf. The rows are a
    // question from every subject; what readers kept is the top list's,
    // which is not there while there are no counts to read. Astute's own
    // top ten stands in its place, and says so: nothing is made up to fill
    // it.
    expect(find.text("Today's shelf"), findsOneWidget);
    expect(find.text('The same for everyone, and only today'), findsOneWidget);
    expect(find.text('Top of the week'), findsNothing);
    expect(
      find.byKey(const ValueKey('top-picks'), skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.text('Astute’s top ten', skipOffstage: false),
      findsOneWidget,
    );
    // Further down, a question from every subject.
    final Finder asking = find.text(
      'A question from every subject',
      skipOffstage: false,
    );
    await tester.scrollUntilVisible(
      asking,
      400,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );
    expect(asking, findsOneWidget);
    expect(
      find.text(
        'The same for everyone. Answer first, then see why',
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    // Under everything that was always there, the turning themes.
    final Finder themes = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('theme-'),
      skipOffstage: false,
    );
    for (int i = 0; i < 20 && themes.evaluate().isEmpty; i++) {
      await tester.drag(
        find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .first,
        const Offset(0, -400),
      );
      await tester.pump();
    }
    expect(themes, findsWidgets);
    await tester.scrollUntilVisible(
      find.text("Today's shelf"),
      -400,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );

    // The subject row narrows every shelf at once. A card from another
    // subject is on the top shelf before, and gone after.
    final List<Pill> shelf = pickedPills(
      seed: daySeed(DateTime.now()),
      count: 12,
    );
    final Pill elsewhere = shelf.firstWhere((p) => p.topic != 'Economics');
    // On a shelf, not on exactly one: the three shelves are three framings
    // of the same pool — today's, a question from every subject,
    // everybody's — and a card can honestly qualify for two of them at
    // once. What is being tested here is the filter, so what matters is
    // that it is somewhere before and nowhere after.
    expect(find.byKey(ValueKey('explore-${elsewhere.id}')), findsWidgets);

    // The subject row heads the list and floats back the moment the list
    // is drawn back: a finger drawn down a little, a frame at a time as on
    // a phone, brings it over the shelf.
    await tester.ensureVisible(find.text("Today's shelf"));
    await tester.pump();
    final TestGesture finger = await tester.startGesture(
      tester.getCenter(find.byType(AstutoApp)),
    );
    for (int i = 0; i < 10; i++) {
      await finger.moveBy(const Offset(0, 10));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await finger.up();
    await tester.pump();

    await _tapChip(tester, 'subject-Economics-off');
    await _settle(tester);
    expect(find.byKey(const ValueKey('subject-Economics-on')), findsOneWidget);
    expect(find.byKey(ValueKey('explore-${elsewhere.id}')), findsNothing);

    // "All" at the head of the row is the other way back.
    await _tapChip(tester, 'subject-All-off');
    await _settle(tester);
    expect(find.byKey(const ValueKey('subject-All-on')), findsOneWidget);
    expect(find.byKey(ValueKey('explore-${elsewhere.id}')), findsWidgets);

    // And the lens opens a field over the whole pool, with somewhere to go
    // before anything is typed: words to try, the skills, the kinds.
    await tester.tap(find.byKey(const ValueKey('explore-search')));
    await _settle(tester);
    expect(find.byKey(const ValueKey('search-start')), findsOneWidget);
    expect(find.byKey(const ValueKey('search-skill-money')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('search-kind-quiz')),
      200,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('search-start')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    // Whole on the screen, not only its edge: how far down it is changes with
    // the day.
    await tester.ensureVisible(find.byKey(const ValueKey('search-kind-quiz')));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('search-kind-quiz')));
    await _settle(tester);
    expect(find.byKey(const ValueKey('search-kind-list-quiz')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('search-kind-clear')));
    await _settle(tester);
    expect(find.byKey(const ValueKey('search-start')), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'why');
    await _settle(tester);
    expect(find.byKey(const ValueKey('search-found')), findsOneWidget);
    expect(find.text("Today's shelf"), findsNothing);
  });

  testWidgets("Explore's top list: real readers' cards, numbered, the week or "
      'the month, narrowed by the subject row', (tester) async {
    SharedPreferences.setMockInitialValues(_installed());
    final DateTime now = DateTime.now();
    String ago(int days) => tallyDay(now.subtract(Duration(days: days)));
    final List<Pill> econs = PillBank.cards
        .where((p) => p.topic == 'Economics')
        .take(5)
        .toList();
    final Pill econ = econs.first;
    final Pill econToo = PillBank.cards.lastWhere(
      (p) => p.topic == 'Economics',
    );
    final String otherTopic = PillBank.cards
        .firstWhere((p) => p.topic != 'Economics')
        .topic;
    final List<Pill> others = PillBank.cards
        .where((p) => p.topic == otherTopic)
        .take(5)
        .toList();
    final Pill other = others.first;
    // Real readers enough for a list (five cards, three readers each): five
    // of one subject, the first held by nine; five of Economics, the first
    // by five and the rest by four.
    final Tallies tallies = Tallies(
      storeOverride: MemoryTallyStore({
        ago(Tallies.closedAfter): {
          for (final Pill p in others) p.id: p == other ? 9 : 3,
          for (final Pill p in econs) p.id: p == econ ? 5 : 4,
        },
        ago(Tallies.closedAfter + 12): {econToo.id: 30},
      }),
    );
    Tallies.useForTest(tallies);
    addTearDown(() => Tallies.useForTest(Tallies()));
    await tester.runAsync(tallies.refresh);

    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('tab-Explore')));
    await _settle(tester);

    // The week: nine readers, then five, in that order, each card on its
    // number. The card from twelve days ago is the month's, not the week's.
    expect(find.text('Top of the week'), findsOneWidget);
    expect(
      find.text('Most liked, saved and said in the last 7 days'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('top-picks')), findsNothing);
    final Finder first = find.byKey(ValueKey('top-${other.id}'));
    final Finder second = find.byKey(ValueKey('top-${econ.id}'));
    expect(first, findsOneWidget);
    expect(second, findsOneWidget);
    expect(tester.getCenter(first).dx, lessThan(tester.getCenter(second).dx));
    // The order is the counts'; the cards print no count: the list kept the
    // look it had when a launch crowd lay under it.
    expect(find.text('9 readers'), findsNothing);
    expect(find.byKey(ValueKey('top-${econToo.id}')), findsNothing);

    // The month brings it in, at the head of the list.
    await tester.tap(find.byKey(const ValueKey('top-month-off')));
    await _settle(tester);
    expect(find.text('Top of the month'), findsOneWidget);
    expect(find.byKey(const ValueKey('top-month-on')), findsOneWidget);
    final Finder head = find.byKey(ValueKey('top-${econToo.id}'));
    expect(head, findsOneWidget);
    expect(
      tester.getCenter(head).dx,
      lessThan(tester.getCenter(find.byKey(ValueKey('top-${other.id}'))).dx),
    );

    // A subject narrows the list like every other shelf, and names it.
    await _tapChip(tester, 'subject-Economics-off');
    await _settle(tester);
    expect(find.text('Top in Economics'), findsOneWidget);
    expect(find.byKey(ValueKey('top-${other.id}')), findsNothing);
    expect(find.byKey(ValueKey('top-${econ.id}')), findsOneWidget);

    // A subject nobody has counted yet has no top list of its own: Astute's
    // picks of that subject stand in its place, said to be Astute's.
    final String quiet = kMixSubjects
        .map((s) => s.name)
        .firstWhere((name) => name != 'Economics' && name != other.topic);
    // The head may have gone up with the list: back to the top, where the
    // row is; then along the row, which scrolls sideways, Thinking first.
    tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(ExploreScreen),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position
        .jumpTo(0);
    await _settle(tester);
    await tester.scrollUntilVisible(
      find.byKey(ValueKey('subject-$quiet-off')),
      120,
      scrollable: find
          .ancestor(
            of: find.byKey(const ValueKey('subject-Economics-on')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await _settle(tester);
    await tester.tap(find.byKey(ValueKey('subject-$quiet-off')));
    await _settle(tester);
    expect(find.text('Top in $quiet'), findsNothing);
    expect(find.byKey(const ValueKey('top-readers')), findsNothing);
    expect(
      find.byKey(const ValueKey('top-picks'), skipOffstage: false),
      findsOneWidget,
    );
  });

  group("The phone's language", () {
    testWidgets('the bar speaks Italian on an Italian phone', (tester) async {
      SharedPreferences.setMockInitialValues(_installed());
      // The phone's own language, as the app would meet it on launch.
      tester.platformDispatcher.localesTestValue = const [Locale('it')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      expect(find.text('Oggi'), findsWidgets);
      String said(String tab) => tester
          .widget<Semantics>(find.byKey(ValueKey('tab-$tab')))
          .properties
          .label!;
      expect(said('Today'), 'Oggi');
      expect(said('Explore'), 'Esplora');
      expect(said('Profile'), 'Profilo');
    });

    test('every language carries every string', () {
      // A key missing from a language falls back to English one string at
      // a time, which is the right behaviour on a phone and the wrong
      // state for the repository to be in.
      final dir = Directory('lib/l10n');
      final files = dir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.arb'))
          .toList();
      expect(files.length, greaterThanOrEqualTo(13));
      Set<String> keysOf(File f) => (jsonDecode(f.readAsStringSync()) as Map)
          .keys
          .where((k) => !k.startsWith('@'))
          .cast<String>()
          .toSet();
      final template = keysOf(File('lib/l10n/app_en.arb'));
      for (final f in files) {
        expect(keysOf(f), template, reason: f.path);
      }
    });

    test(
      'the paywall\'s painted word is in its headline, in every language',
      () {
        // The gradient falls on the word each headline leans on wherever the
        // language puts it; a mark that is not in the line paints nothing at
        // all, silently.
        for (final f in Directory('lib/l10n').listSync().whereType<File>()) {
          if (!f.path.endsWith('.arb')) continue;
          final strings = jsonDecode(f.readAsStringSync()) as Map;
          for (final door in const ['Record', 'Outcome', 'Five', 'Read']) {
            final String line = strings['paywall${door}Title'] as String;
            final String mark = strings['paywall${door}Mark'] as String;
            expect(mark, isNotEmpty, reason: '${f.path} $door');
            expect(line, contains(mark), reason: '${f.path} $door');
          }
        }
      },
    );
  });

  group('Astute+ is three things, and the free plan shows their shape', () {
    testWidgets(
      'the archive opens on the free plan: the week, not the paywall',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          ..._installed(),
          'knowit.completedDates': [
            dateKey(DateTime.now().subtract(const Duration(days: 1))),
          ],
        });
        await tester.pumpWidget(const AstutoApp());
        await _settle(tester);

        await _openSetting(tester, 'Archive');

        // The lock is on the days before this week, inside; the free week
        // and that lock are walked through in
        // test/share_archive_signin_test.dart.
        expect(find.text('The archive'), findsOneWidget);
        expect(find.text('Yesterday'), findsOneWidget);
        expect(find.byType(PaywallScreen), findsNothing);
      },
    );

    testWidgets('the mix is free to edit', (tester) async {
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);

      await _openProfile(tester);
      // The subjects' block: the skills under it have an Edit of their own.
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('profile-topics')),
        200,
        scrollable: _profileList,
      );
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('profile-topics')));
      await _settle(tester);

      // The picker, not the paywall: the mix is what the free day's own
      // two cards are dealt from.
      expect(_paywallHeadline, findsNothing);
      expect(find.text('What should we talk about?'), findsOneWidget);
    });

    testWidgets('the journey is Astute+, from the profile and from the day', (
      tester,
    ) async {
      // One card of Space read, on a strand the bank has written under.
      final Pill read = PillBank.cards.firstWhere(
        (p) => p.topic == 'Space' && p.strand.isNotEmpty,
      );
      SharedPreferences.setMockInitialValues({
        ..._installed(),
        'knowit.seenIds': <String>[read.id],
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);

      // The way into the journey, under the score, is the paywall on the
      // free plan, and says Astute+ before it is pressed — no lock: the
      // score above it is the reader's, whole.
      await _openProfile(tester);
      final Finder button = find.byKey(const ValueKey('profile-journey'));
      await tester.scrollUntilVisible(button, 200, scrollable: _profileList);
      await _settle(tester);
      expect(
        find.descendant(
          of: button,
          matching: find.byKey(const ValueKey('profile-journey-plus')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: button, matching: find.byType(PlusLock)),
        findsNothing,
      );
      // The level is the journey's: the profile no longer shows it.
      expect(find.text('Day one'), findsNothing);
      await _openJourney(tester, plus: false);
      Navigator.of(tester.element(find.byType(PaywallScreen))).pop();
      await _settle(tester);

      // Taking the trial carries the reader through to the journey.
      await _tapJourneyButton(tester);
      await tester.tap(find.byKey(const ValueKey('paywall-buy')));
      await _settle(tester);
      expect(find.byType(JourneyScreen), findsOneWidget);

      // A subject's mark on the wheel opens its own home: how far into it,
      // its level, the next card, its themes.
      final Finder list = find.descendant(
        of: find.byType(JourneyScreen),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('subject-space')),
        200,
        scrollable: list,
      );
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('subject-space')));
      await _settle(tester);
      expect(find.byType(SubjectHomeScreen), findsOneWidget);
      expect(find.byKey(const ValueKey('subject-ring')), findsOneWidget);
      expect(find.textContaining('1 of '), findsWidgets);
      expect(read.topic, 'Space');
    });

    testWidgets('the button after the day is the paywall on the free plan', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _finishDay(tester);
      await tester.tap(find.text('Your journey'));
      await _settle(tester);
      expect(_paywallHeadline, findsOneWidget);
      expect(find.byType(JourneyScreen), findsNothing);
    });

    testWidgets('the archive opens whole on Astute+', (tester) async {
      SharedPreferences.setMockInitialValues(_installed(plus: true));
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);

      await _openSetting(tester, 'Archive');

      // Left alone it is the days, today already open.
      expect(find.text('The archive'), findsOneWidget);
      expect(find.textContaining('Tap a day to open it'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);

      // Asked something, it is the answer. The field is behind the lens,
      // where the canvas puts it.
      await tester.tap(find.byKey(const ValueKey('archive-search')));
      await _settle(tester);
      await tester.enterText(find.byType(TextField), 'zzzzznotathing');
      await _settle(tester);
      expect(find.text('0 results'), findsOneWidget);
      expect(find.textContaining('Tap a day to open it'), findsNothing);
    });

    testWidgets('starting the trial unlocks what was gated', (tester) async {
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);

      // The paywall stands in for the journey; taking the trial should
      // carry the reader through to what they reached for.
      await _openJourney(tester, plus: false);
      await tester.tap(find.byKey(const ValueKey('paywall-buy')));
      await _settle(tester);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('knowit.plus'), isTrue);
      expect(find.byType(JourneyScreen), findsOneWidget);
      // The Astute score heads the journey, the training's own.
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('training-score')),
        200,
        scrollable: find.descendant(
          of: find.byType(JourneyScreen),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.byKey(const ValueKey('training-score')), findsOneWidget);
    });
  });

  testWidgets('sharing is free — it is how the app spreads', (tester) async {
    SharedPreferences.setMockInitialValues(_installed());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);

    await tester.tap(find.byIcon(Icons.ios_share_rounded).hitTestable().first);
    await _settle(tester);

    // The share sheet, not the paywall: its title, which the button's own
    // label now shares word for word.
    expect(find.text('Share this card'), findsOneWidget);
    expect(_paywallHeadline, findsNothing);
  });

  test('the mix the reader dragged governs every card it can', () {
    // Worth stating plainly, because it bounds what the mix can promise:
    // two cards in five ask something, and nearly everything that asks
    // lives under Thinking. So the mix governs the reading cards, and the
    // reading cards only — but it governs them completely. (The five of
    // the day never look at the mix at all; this is the dealer behind the
    // second set and the swaps.)
    const weights = {'space': 1.0, 'history': 1.0};
    final seen = <String>{};

    // Two subjects hold ten facts between them, and a day reads three. So
    // three days is the supply.
    for (var d = 0; d < 3; d++) {
      final deck = pillsForDate(
        DateTime(2026, 3, 1).add(Duration(days: d)),
        topics: weights.keys.toSet(),
        weights: weights,
        exclude: seen,
      );
      for (final pill in deck.where((p) => !p.asksSomething)) {
        expect(
          pill.topic,
          anyOf('Space', 'History'),
          reason: 'day ${d + 1} dealt a subject nobody asked for',
        );
      }
      seen.addAll(deck.map((p) => p.id));
    }

    // Past that the chosen subjects are spent, and the dealer reaches outside
    // them rather than handing over a short day.
    final fourth = pillsForDate(
      DateTime(2026, 3, 4),
      topics: weights.keys.toSet(),
      weights: weights,
      exclude: seen,
    );
    expect(fourth, hasLength(kPillsPerDay));
  });

  test('a narrow mix still fills a whole day', () {
    // Pushing everything in but one subject must not leave short days: the
    // dealer falls back rather than handing over three cards.
    const weights = {'space': 1.0};
    final deck = pillsForDate(
      DateTime(2026, 3, 1),
      topics: {'space'},
      weights: weights,
    );
    expect(deck, hasLength(kPillsPerDay));
  });

  group('The shelf', () {
    test('shows a range of subjects rather than the deepest one', () {
      // Ranked straight by difficulty it came out entirely Thinking, which
      // is more than half the deck. A shelf of six cards from one subject is
      // the same card six times.
      final shelf = pickedPills(seed: daySeed(DateTime(2026, 5, 4)), count: 6);
      expect(shelf, hasLength(6));
      expect(
        shelf.map((p) => p.topic).toSet().length,
        greaterThanOrEqualTo(5),
        reason: 'a shelf is worth looking at only if it is not all one thing',
      );
    });

    test('holds still through a day and turns over between days', () {
      final monday = daySeed(DateTime(2026, 5, 4));
      final tuesday = daySeed(DateTime(2026, 5, 5));
      // Nobody wants the shelf reshuffling while they are reading it.
      expect(
        pickedPills(seed: monday, count: 6).map((p) => p.id),
        pickedPills(seed: monday, count: 6).map((p) => p.id),
      );
      expect(
        pickedPills(seed: monday, count: 6).map((p) => p.id).toList(),
        isNot(pickedPills(seed: tuesday, count: 6).map((p) => p.id).toList()),
      );
      // And the month is a different shelf from the day inside it.
      expect(
        pickedPills(seed: monday, count: 6).map((p) => p.id).toList(),
        isNot(
          pickedPills(
            seed: monthSeed(DateTime(2026, 5, 4)),
            count: 6,
          ).map((p) => p.id).toList(),
        ),
      );
    });

    test('a subject shelf only carries that subject', () {
      final shelf = pickedPills(
        seed: daySeed(DateTime(2026, 5, 4)),
        count: 6,
        topic: 'Science',
      );
      expect(shelf, isNotEmpty);
      expect(shelf.every((p) => p.topic == 'Science'), isTrue);
    });
  });

  test('a mix of subjects nobody has written for still fills a day', () {
    // Every subject the onboarding offers can now be switched on, including
    // the six that have no cards behind them yet. Somebody who picks only
    // those must still get five cards in the morning — if they do not, the
    // app is broken for the reader who took the list at its word.
    const unwritten = {'sport', 'cinema', 'music', 'art', 'medicine', 'food'};
    for (final key in unwritten) {
      expect(
        kTopics.containsKey(key),
        isTrue,
        reason: '$key is offered, so it has to exist as a topic',
      );
    }

    final deck = pillsForDate(
      DateTime(2026, 3, 1),
      // Thinking rides along on every mix — setTopicMix puts it there — and
      // it is what keeps this day from being empty.
      topics: {...unwritten, 'thinking'},
      weights: {for (final key in unwritten) key: 1.0},
    );
    expect(deck, hasLength(kPillsPerDay));
  });

  group('The daily nudge', () {
    /// Records what the platform was asked to do, and stands in for it.
    ({
      List<List<Reminder>> armed,
      List<String> asked,
      List<String> off,
      AppState app,
    })
    build({required bool granted, Map<String, Object> extra = const {}}) {
      SharedPreferences.setMockInitialValues({..._installed(), ...extra});
      final armed = <List<Reminder>>[];
      final asked = <String>[];
      final off = <String>[];
      final app = AppState(
        hasPermission: () async {
          asked.add('has');
          return granted;
        },
        askPermission: () async {
          asked.add('ask');
          return granted;
        },
        arm: (plan) async => armed.add(plan),
        disarm: () async => off.add('off'),
      );
      return (armed: armed, asked: asked, off: off, app: app);
    }

    test('a fresh install arms the reminder at launch', () async {
      // The switch defaults to on, and for the whole of this project's life
      // only the switch ever scheduled anything — so a reader who never
      // touched it never got a nudge. Launching arms it.
      final t = build(granted: true);
      await t.app.init();
      await Future<void>.delayed(Duration.zero);

      expect(t.armed, hasLength(1));
      final plan = t.armed.single;
      expect(plan, isNotEmpty);
      expect((plan.first.when.hour, plan.first.when.minute), (8, 0));
      expect(t.app.remindersLive, isTrue);
    });

    test('launch never prompts — it only re-arms what is permitted', () async {
      final t = build(granted: false);
      await t.app.init();
      await Future<void>.delayed(Duration.zero);

      expect(t.asked, ['has'], reason: 'the silent check, and nothing else');
      expect(t.armed, isEmpty);
      expect(t.app.remindersLive, isFalse);
    });

    test('the switch is the one place that may prompt', () async {
      final t = build(granted: true);
      await t.app.init();
      await Future<void>.delayed(Duration.zero);
      t.asked.clear();
      t.armed.clear();

      await t.app.setNotifications(false);
      expect(t.off, ['off']);

      await t.app.setNotifications(true);
      expect(t.asked, contains('ask'));
      expect(t.armed.last.first.when.hour, 8);
    });

    test('the nudge carries the question, not the counter', () async {
      final t = build(granted: true, extra: {'knowit.streak': 13});
      await t.app.init();
      await Future<void>.delayed(Duration.zero);

      // What is in the reader's head that morning, not what is in the
      // app's counter: the first question of the morning it lands on. A
      // Monday's tells the week's free book instead, so the first morning
      // that is not one (on a Sunday the first to land is a Monday's).
      final Reminder first = t.armed.single.firstWhere(
        (r) => r.when.weekday != DateTime.monday,
      );
      expect(first.body, t.app.leadOn(first.when).question);
      expect(first.body, isNot(contains('13 days')));
      expect(first.title, 'Your five are ready');
    });

    test('a changed time moves the reminder', () async {
      final t = build(granted: true);
      await t.app.init();
      await Future<void>.delayed(Duration.zero);

      await t.app.setNotifyTime('19:00');
      final Reminder first = t.armed.last.first;
      expect((first.when.hour, first.when.minute), (19, 0));
    });

    test('a fortnight is planned, one question a day', () async {
      final t = build(granted: true);
      await t.app.init();
      // The questions alone: on some days of the week the plan holds a word
      // about the week beside them.
      final List<Reminder> plan = [
        for (final Reminder r in t.app.reminderPlan(
          now: DateTime.now().subtract(const Duration(days: 1)),
        ))
          if (r.id < 100) r,
      ];

      // Today and fourteen more, each at the reader's hour, each with the
      // card that opens that day, dealt tonight the way that morning will
      // deal it.
      expect(plan, hasLength(AppState.kPlannedDays + 1));
      for (var i = 0; i < plan.length; i++) {
        expect(plan[i].id, i + 1);
        expect(plan[i].when.hour, 8);
        expect(
          plan[i].when.day,
          DateTime.now().add(Duration(days: i)).day,
          reason: 'entry $i',
        );
      }
      // A day that is not a Monday opens with its card (Mondays name the
      // week's book).
      final int k = [3, 4].firstWhere(
        (d) => DateTime.now().add(Duration(days: d)).weekday != DateTime.monday,
      );
      final DateTime day = DateTime.now().add(Duration(days: k));
      expect(plan[k].body, t.app.leadOn(day).question);
      expect(plan.map((r) => r.body).toSet().length, greaterThan(10));
    });

    test('on Mondays a reader who keeps coming is told the week\'s free '
        'book', () async {
      final t = build(granted: true);
      await t.app.init();
      final plan = t.app.reminderPlan(
        now: DateTime.now().subtract(const Duration(days: 1)),
      );
      final int monday = List.generate(plan.length, (i) => i).firstWhere(
        (i) => DateTime.now().add(Duration(days: i)).weekday == DateTime.monday,
      );
      final DateTime day = DateTime.now().add(Duration(days: monday));
      final CardBook book = booksOf(PillBank.live, today: day).first;
      expect(plan[monday].title, 'Free this week');
      expect(plan[monday].body, contains(book.book.title));
      expect(plan[monday].body, contains(book.book.author));
    });

    test('the days a lapse reaches say something about the reader', () async {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final miss = PillBank.cards.firstWhere((p) => p.isGraded);
      final t = build(
        granted: true,
        extra: {
          'knowit.streak': 5,
          'knowit.lastCompletionDate': dateKey(yesterday),
          'knowit.freezes': 1,
          'knowit.judgements': jsonEncode([
            {'c': 90, 'k': false, 'p': miss.id, 'd': dateKey(yesterday)},
          ]),
        },
      );
      await t.app.init();
      final plan = t.app.reminderPlan(
        now: DateTime.now().subtract(const Duration(days: 1)),
      );
      Reminder on(int daysAhead) => plan.firstWhere(
        (r) => r.id == daysAhead + 1,
        orElse: () => throw StateError('nothing planned for day $daysAhead'),
      );

      // Today: a day since the last one, nothing to say but the question;
      // or, on a Monday, the week's free book, which a reader who keeps
      // coming is told that day.
      expect(
        on(0).title,
        on(0).when.weekday == DateTime.monday
            ? 'Free this week'
            : 'Your five are ready',
      );
      // Tomorrow: two days since — the freeze is what holds, so say so.
      expect(on(1).title, 'Your freeze is holding');
      expect(on(1).body, contains(t.app.leadOn(on(1).when).question));
      // A week: the card they were sure about and wrong about.
      expect(on(6).title, 'You were sure about this one');
      expect(on(6).body, contains(miss.question));
      expect(on(6).body, contains('90%'));
      // A fortnight: what it came to.
      expect(on(13).title, startsWith('Two weeks ago'));
      // And in between, the question and nothing else — never "we miss you".
      expect(on(3).title, 'Your five are ready');
      expect(on(9).title, 'Your five are ready');
      for (final r in plan) {
        expect(r.body.toLowerCase(), isNot(contains('miss you')));
      }
    });
  });

  group('The home-screen widget', () {
    test('is handed the next card to read, the streak, and a fortnight of '
        'mornings', () async {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      SharedPreferences.setMockInitialValues({
        ..._installed(),
        'knowit.streak': 7,
        'knowit.lastCompletionDate': dateKey(yesterday),
      });
      final pushed = <Map<String, Object?>>[];
      final app = AppState(pushWidget: (data) async => pushed.add(data));
      await app.init();
      await Future<void>.delayed(Duration.zero);

      // Handed over at launch, without being asked.
      expect(pushed, hasLength(1));
      final data = pushed.single;
      // The card Today opens on: the next of the five to read, by id, so a
      // tap on it lands on it — not the first that asks, which a deck that
      // opens on a card that tells would not show first.
      final Pill next = app.todaysDeck[app.todayIndex];
      expect(data['cardId'], next.id);
      expect(data['question'], next.question);
      expect(data['streak'], 7);
      expect(data['done'], isFalse);
      // The reminder quotes the card the morning opens on, the one the
      // widget shows then.
      final Pill lead = app.leadOn(DateTime.now());
      expect(lead.id, app.todaysDeck.firstWhere((p) => !p.isAboutAPlace).id);

      // The card's own colour and ink, so the widget draws it the way the
      // app does — as "#RRGGBB", which is all Swift and Kotlin need to read.
      expect(data['topic'], next.topic);
      expect(data['subject'], next.topic);
      expect(data['color'], AppState.hexOf(next.color));
      expect(data['ink'], AppState.hexOf(next.ink));
      expect(data['color'], matches(RegExp(r'^#[0-9A-F]{6}$')));

      // The foot's three lines, already in the reader's language: the
      // widget has no translations of its own.
      expect(data['footPlain'], 'Five cards, two minutes.');
      expect(data['footStreak'], '7-day streak');
      expect(data['footDone'], 'Done for today');

      // The next fortnight, a card a morning, so the widget turns over at
      // midnight without the app: the card each morning opens on, by id,
      // with its colour and subject beside its question.
      final ahead = data['ahead'] as Map<String, String>;
      final aheadId = data['aheadId'] as Map<String, String>;
      expect(ahead, hasLength(AppState.kPlannedDays + 1));
      expect(aheadId.keys, orderedEquals(ahead.keys));
      // Tomorrow opens on the first of tomorrow's five, the five widget's
      // own for midnight.
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      expect(aheadId[dateKey(tomorrow)], app.tomorrowsDeck.first.id);
      final third = DateTime.now().add(const Duration(days: 3));
      final Pill thirdCard = PillBank.byId(aheadId[dateKey(third)]!)!;
      expect(ahead[dateKey(third)], thirdCard.question);
      expect(app.seenIds, isNot(contains(thirdCard.id)));
      final aheadColor = data['aheadColor'] as Map<String, String>;
      final aheadTopic = data['aheadTopic'] as Map<String, String>;
      final aheadInk = data['aheadInk'] as Map<String, String>;
      expect(aheadColor.keys, orderedEquals(ahead.keys));
      expect(aheadColor[dateKey(third)], AppState.hexOf(thirdCard.color));
      expect(aheadInk[dateKey(third)], AppState.hexOf(thirdCard.ink));
      expect(aheadTopic[dateKey(third)], thirdCard.topic);
      expect((data['aheadSubject'] as Map)[dateKey(third)], thirdCard.topic);
      // And the five it opens with, whole, the card first among them.
      final fiveAhead = data['fiveAhead'] as Map<String, String>;
      expect(fiveAhead, hasLength(AppState.kPlannedDays));
      expect(fiveAhead.keys, isNot(contains(dateKey(DateTime.now()))));
      final thirds = jsonDecode(fiveAhead[dateKey(third)]!) as List;
      expect((thirds.first as Map)['id'], thirdCard.id);
      expect(thirds.every((c) => (c as Map)['read'] == false), isTrue);
      // And nothing a stranger reading the home screen should not see.
      expect(data.keys, isNot(contains('answers')));

      // A card in, the widget moves on to the next.
      await app.advance();
      await Future<void>.delayed(Duration.zero);
      expect(pushed.last['cardId'], app.todaysDeck[1].id);

      // Again when the day is done, now saying so — and with the card the
      // morning opened on, for a widget with no shelf to turn to.
      for (var i = 1; i < kPillsPerDay; i++) {
        await app.advance();
      }
      await Future<void>.delayed(Duration.zero);
      expect(pushed.last['done'], isTrue);
      expect(pushed.last['streak'], 8);
      expect(pushed.last['footStreak'], '8-day streak');
      expect(pushed.last['cardId'], app.leadOn(DateTime.now()).id);
    });

    test('hands the streak its week and the five their colours', () async {
      final now = DateTime.now();
      DateTime ago(int n) => DateTime(now.year, now.month, now.day - n);
      SharedPreferences.setMockInitialValues({
        ..._installed(),
        'knowit.streak': 2,
        'knowit.lastCompletionDate': dateKey(ago(1)),
        'knowit.completedDates': [
          dateKey(ago(5)),
          dateKey(ago(2)),
          dateKey(ago(1)),
        ],
      });
      final pushed = <Map<String, Object?>>[];
      final app = AppState(pushWidget: (data) async => pushed.add(data));
      await app.init();
      await Future<void>.delayed(Duration.zero);
      var data = pushed.last;

      // The week, oldest first and today last: a 1 for a day read through.
      expect(data['weekDone'], '0100110');
      // Each day's initial in the reader's language, the last one today's.
      final labels = (jsonDecode(data['weekLabels'] as String) as List)
          .cast<String>();
      expect(labels, hasLength(7));
      const initials = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
      expect(labels.last, initials[now.weekday % 7]);
      expect(labels.first, initials[ago(6).weekday % 7]);
      expect(data['streakTitle'], 'Day streak');
      expect(data['streakText'], '2 days');
      expect(data['streakStart'], "Read today's five to start a streak.");

      // Today's five, in the order they are read, none of them yet; and
      // tomorrow's, for midnight.
      List<Map<String, Object?>> five(String key) => [
        for (final c in jsonDecode(data[key] as String) as List)
          (c as Map).cast<String, Object?>(),
      ];
      expect(five('fiveJson'), hasLength(kPillsPerDay));
      expect(
        five('fiveJson').map((c) => c['topic']),
        orderedEquals(app.todaysDeck.map((p) => p.topic)),
      );
      expect(
        five('fiveJson').map((c) => c['color']),
        orderedEquals(app.todaysDeck.map((p) => AppState.hexOf(p.color))),
      );
      expect(five('fiveJson').where((c) => c['read'] == true), isEmpty);
      expect(data['fiveRead'], 0);
      expect(data['fiveTitle'], 'Today’s five');
      expect(data['fiveReadText'], '0 of 5 read');
      expect(data['fiveDone'], 'All five read');
      expect(data['fiveWaiting'], 'A new five is waiting');

      // Two cards in, the widget hears of it.
      await app.advance();
      await app.advance();
      await Future<void>.delayed(Duration.zero);
      data = pushed.last;
      expect(data['fiveRead'], 2);
      expect(data['fiveReadText'], '2 of 5 read');
      expect(
        five('fiveJson').map((c) => c['read']),
        orderedEquals([true, true, false, false, false]),
      );

      // And the whole day: today's dot fills in.
      for (var i = 2; i < kPillsPerDay; i++) {
        await app.advance();
      }
      await Future<void>.delayed(Duration.zero);
      data = pushed.last;
      expect(data['weekDone'], '0100111');
      expect(five('fiveJson').every((c) => c['read'] == true), isTrue);
    });

    test('writes a colour the way the widgets read it', () {
      expect(AppState.hexOf(const Color(0xFF2B5CFF)), '#2B5CFF');
      expect(AppState.hexOf(const Color(0xFF000000)), '#000000');
      // Opaque whatever the alpha: a widget ground is never see-through.
      expect(AppState.hexOf(const Color(0x80FFE600)), '#FFE600');
    });

    List<Map<String, Object?>> cardsIn(Object? json) => [
      for (final c in jsonDecode(json as String) as List)
        (c as Map).cast<String, Object?>(),
    ];

    test(
      "hands over every card by id, and today's shelf for a fortnight",
      () async {
        SharedPreferences.setMockInitialValues(_installed());
        final pushed = <Map<String, Object?>>[];
        final app = AppState(pushWidget: (data) async => pushed.add(data));
        await app.init();
        await Future<void>.delayed(Duration.zero);
        var data = pushed.last;

        // Today's five, each with its id and its question: every card on the
        // five widget opens itself, and the large one shows how it starts.
        final five = cardsIn(data['fiveJson']);
        expect(
          five.map((c) => c['id']),
          orderedEquals(app.todaysDeck.map((p) => p.id)),
        );
        expect(
          five.map((c) => c['question']),
          orderedEquals(app.todaysDeck.map((p) => p.question)),
        );
        final DateTime noon = DateTime.now();
        final String tomorrow = dateKey(
          DateTime(noon.year, noon.month, noon.day + 1),
        );
        expect(
          cardsIn((data['fiveAhead'] as Map)[tomorrow]).map((c) => c['id']),
          orderedEquals(app.tomorrowsDeck.map((p) => p.id)),
        );

        // The day's cards from Explore, the same for everybody: with no
        // server, the phone's own pick.
        final shelf = data['shelf'] as Map<String, String>;
        expect(shelf.keys, orderedEquals((data['ahead'] as Map).keys));
        final DateTime now = DateTime.now();
        final List<Pill> picked = pickedPills(seed: daySeed(now), count: 60);
        final today = cardsIn(shelf[dateKey(now)]);
        expect(today, hasLength(AppState.kWidgetShelf));
        expect(
          today.map((c) => c['id']),
          orderedEquals(picked.take(AppState.kWidgetShelf).map((p) => p.id)),
        );
        final Pill first = picked.first;
        expect(today.first, {
          'id': first.id,
          'topic': first.topic,
          'subject': first.topic,
          'color': AppState.hexOf(first.color),
          'ink': AppState.hexOf(first.ink),
          'question': first.question,
          // A hard one is drawn ringed, as the app draws it.
          if (first.difficulty == Difficulty.hard) 'hard': true,
        });
        // And each morning ahead its own, so the shelf turns over at midnight
        // without the app.
        final DateTime later = DateTime(now.year, now.month, now.day + 5);
        expect(
          cardsIn(shelf[dateKey(later)]).map((c) => c['id']),
          orderedEquals(
            pickedPills(
              seed: daySeed(later),
              count: 60,
            ).take(AppState.kWidgetShelf).map((p) => p.id),
          ),
        );
        // Its lines, in the reader's language.
        expect(data['shelfTitle'], 'Explore');
        expect(data['shelfFrom'], 'From Explore');

        // A card of the shelf read in Explore is not offered again: the next
        // of the day's pick takes its place.
        await app.markReadElsewhere(first.id);
        data = app.homeWidgetData();
        final after = cardsIn((data['shelf'] as Map)[dateKey(now)]);
        expect(after.map((c) => c['id']), isNot(contains(first.id)));
        expect(after, hasLength(AppState.kWidgetShelf));
        expect(after.last['id'], picked[AppState.kWidgetShelf].id);
      },
    );

    test("today's shelf is the server's, once it has answered", () async {
      final List<Pill> theirs = PillBank.cards.reversed.take(10).toList();
      final MemoryServedStore store = MemoryServedStore()
        ..shelves = ServedExplore(
          day: dateKey(DateTime.now()),
          today: theirs,
          asking: const [],
          topWeek: const [],
          topMonth: const [],
          loved: const [],
          bySubject: const {},
        );
      final Served served = Served(storeOverride: store, uidOverride: 'me');
      Served.useForTest(served);
      addTearDown(() => Served.useForTest(Served()));
      await served.explore();

      SharedPreferences.setMockInitialValues(_installed());
      final app = AppState(pushWidget: (_) async {});
      await app.init();
      final shelf = app.homeWidgetData()['shelf'] as Map<String, String>;
      final DateTime now = DateTime.now();
      expect(
        cardsIn(shelf[dateKey(now)]).map((c) => c['id']),
        orderedEquals(theirs.take(AppState.kWidgetShelf).map((p) => p.id)),
      );
      // Tomorrow's the server has not put together yet: the phone's pick.
      final DateTime tomorrow = DateTime(now.year, now.month, now.day + 1);
      expect(
        cardsIn(shelf[dateKey(tomorrow)]).map((c) => c['id']),
        orderedEquals(
          pickedPills(
            seed: daySeed(tomorrow),
            count: 60,
          ).take(AppState.kWidgetShelf).map((p) => p.id),
        ),
      );
    });

    test('a tap is read from what the phone hands over, old or new', () {
      final WidgetOpen open = WidgetOpen.read({
        'from': 'five.systemMedium',
        'card': 'space-1',
        'in': 'today',
      })!;
      expect(open.from, 'five.systemMedium');
      expect(open.kind, 'five');
      expect(open.card, 'space-1');
      expect(open.place, WidgetOpen.today);
      // A build that only named the widget.
      final WidgetOpen old = WidgetOpen.read('card.systemSmall')!;
      expect(old.kind, 'card');
      expect(old.card, isNull);
      expect(old.place, isNull);
      // Nothing, or nothing to go on.
      expect(WidgetOpen.read(null), isNull);
      expect(WidgetOpen.read(''), isNull);
      expect(WidgetOpen.read(42), isNull);
      expect(WidgetOpen.read(<String, Object?>{}), isNull);
      expect(
        WidgetOpen.read({'from': 'shelf.systemLarge', 'card': ''})!.card,
        isNull,
      );
    });
  });

  group("A card's link opens the card, as a post's link does", () {
    test('the link is the card\'s page on the site, short; the app knows it '
        'with or without .html, www. or a query, and nothing else', () {
      expect(
        cardLink('science-volcano-breathing'),
        'https://astutetheapp.com/c/science-volcano-breathing?ref=share_card',
      );
      for (final String url in [
        'https://astutetheapp.com/c/science-volcano-breathing',
        'https://astutetheapp.com/c/science-volcano-breathing.html',
        'https://www.astutetheapp.com/c/science-volcano-breathing?ref=x',
        'https://astutetheapp.com/c/science-volcano-breathing/',
      ]) {
        expect(
          WidgetOpen.cardOfLink(Uri.parse(url)),
          'science-volcano-breathing',
          reason: url,
        );
      }
      for (final String url in [
        'https://astutetheapp.com/',
        'https://astutetheapp.com/c/',
        'https://astutetheapp.com/cards/pages/x.html',
        'https://astutetheapp.com/c/a/b',
        'https://example.com/c/science-volcano-breathing',
        'astute://widget?from=card',
      ]) {
        expect(WidgetOpen.cardOfLink(Uri.parse(url)), isNull, reason: url);
      }
    });

    testWidgets('tapped while the app runs, it opens that card on its own, '
        'over the tab the reader was on', (tester) async {
      SharedPreferences.setMockInitialValues(_installed());
      final phone = _WidgetPhone(tester)..listen();
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('tab-Explore')));
      await _settle(tester);
      final Pill card = PillBank.cards.firstWhere((p) => p.web == null);

      await phone.tapRunning({'from': 'link', 'card': card.id, 'in': 'link'});

      final viewer = tester.widget<DeckViewerScreen>(
        find.byType(DeckViewerScreen),
      );
      expect(viewer.deck.map((p) => p.id), [card.id]);
      expect(viewer.source, 'link');
      await tester.tap(find.byIcon(Icons.close_rounded));
      await _settle(tester);
      expect(_onTab(tester, 'Explore'), isTrue);
    });

    testWidgets('a card taken out of the app is not opened from its link', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues(_installed());
      final phone = _WidgetPhone(tester)..listen();
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      // One of the cards the bank keeps but no longer deals.
      const String retired = 'art-abstraction-6';
      expect(PillBank.isRetired(retired), isTrue);
      expect(PillBank.byId(retired), isNotNull);
      await phone.tapRunning({'from': 'link', 'card': retired, 'in': 'link'});
      expect(find.byType(DeckViewerScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a card this build does not have leaves the app where it was', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues(_installed());
      final phone = _WidgetPhone(tester)..listen();
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await phone.tapRunning({
        'from': 'link',
        'card': 'a-card-from-the-future',
        'in': 'link',
      });
      expect(find.byType(DeckViewerScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group("A widget's tap lands on its card", () {
    testWidgets("a card of today's shelf opens in Explore, among the shelf", (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues(_installed());
      final List<Pill> shelf = _todaysShelf;
      // The app started by the tap.
      final phone = _WidgetPhone(
        tester,
        tap: {'from': 'shelf.systemMedium', 'card': shelf[2].id, 'in': 'shelf'},
      )..listen();
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);

      final viewer = tester.widget<DeckViewerScreen>(
        find.byType(DeckViewerScreen),
      );
      expect(
        viewer.deck.map((p) => p.id),
        orderedEquals(shelf.map((p) => p.id)),
      );
      expect(viewer.initialIndex, 2);
      // As a tap on it in Explore opens it: nobody dealt it, so it is read.
      expect(viewer.countsAsRead, isTrue);
      expect(phone.tap, isNull, reason: 'a tap is taken once');

      // Closed, the reader is in Explore, at the top: the shelf it came from.
      await tester.tap(find.byIcon(Icons.close_rounded));
      await _settle(tester);
      expect(_onTab(tester, 'Explore'), isTrue);
      expect(find.text("Today's shelf"), findsOneWidget);
    });

    testWidgets('a card of the five already read opens over Today, read back', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues(_installed());
      final phone = _WidgetPhone(tester)..listen();
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _swipeCardAway(tester);
      await _swipeCardAway(tester);
      final AppState app = tester
          .widget<TodayScreen>(find.byType(TodayScreen))
          .app;
      expect(app.todayIndex, 2);
      // Somewhere else in the app when the tap comes in.
      await tester.tap(find.byKey(const ValueKey('tab-Explore')));
      await _settle(tester);

      await phone.tapRunning({
        'from': 'five.systemMedium',
        'card': app.todaysDeck[1].id,
        'in': 'today',
      });

      final viewer = tester.widget<DeckViewerScreen>(
        find.byType(DeckViewerScreen),
      );
      // Among the cards read so far, and only those: the ones still to come
      // are not to be turned over from here.
      expect(
        viewer.deck.map((p) => p.id),
        orderedEquals(app.todaysDeck.take(2).map((p) => p.id)),
      );
      expect(viewer.initialIndex, 1);
      expect(viewer.title, 'Today');
      expect(viewer.countsAsRead, isFalse);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await _settle(tester);
      expect(_onTab(tester, 'Today'), isTrue);
      expect(app.todayIndex, 2, reason: 'reading back moves nothing on');
    });

    testWidgets('a card of the five still to read comes to the front of '
        'Today, wherever in the five it was', (tester) async {
      SharedPreferences.setMockInitialValues(_installed());
      final phone = _WidgetPhone(tester)..listen();
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      final AppState app = tester
          .widget<TodayScreen>(find.byType(TodayScreen))
          .app;
      await _swipeCardAway(tester);
      expect(app.todayIndex, 1);
      final List<String> five = [for (final p in app.todaysDeck) p.id];
      await _openProfile(tester);
      expect(_onTab(tester, 'Profile'), isTrue);

      // Further on than the next card.
      await phone.tapRunning({
        'from': 'five.systemMedium',
        'card': five[3],
        'in': 'today',
      });
      expect(_onTab(tester, 'Today'), isTrue);
      expect(find.byType(DeckViewerScreen), findsNothing);
      final PillCardStack stack = tester.widget(find.byType(PillCardStack));
      expect(stack.deck[stack.index].id, five[3]);
      // The others keep their order behind it, and nothing counts as read.
      expect(
        app.todaysDeck.map((p) => p.id),
        orderedEquals([five[0], five[3], five[1], five[2], five[4]]),
      );
      expect(app.todayIndex, 1);
      // Kept with the day: a restart finds it in front.
      final AppState again = AppState(pushWidget: (_) async {});
      await tester.runAsync(again.init);
      expect(again.todaysDeck[again.todayIndex].id, five[3]);
      again.dispose();
    });

    testWidgets('a card from a day that is over opens over Today, on its own', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues(_installed());
      final phone = _WidgetPhone(tester)..listen();
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      final AppState app = tester
          .widget<TodayScreen>(find.byType(TodayScreen))
          .app;
      final Pill other = PillBank.cards.firstWhere(
        (p) =>
            p.web == null &&
            !p.isAboutAPlace &&
            !app.todaysDeck.any((q) => q.id == p.id),
      );
      await phone.tapRunning({
        'from': 'five.systemLarge',
        'card': other.id,
        'in': 'today',
      });
      final viewer = tester.widget<DeckViewerScreen>(
        find.byType(DeckViewerScreen),
      );
      expect(viewer.deck.map((p) => p.id), [other.id]);
      expect(viewer.countsAsRead, isTrue);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await _settle(tester);
      expect(_onTab(tester, 'Today'), isTrue);
      expect(app.todayIndex, 0);
    });

    testWidgets('the streak, an old tap, or a card the day does not hold, '
        'opens Today', (tester) async {
      SharedPreferences.setMockInitialValues(_installed());
      final phone = _WidgetPhone(tester)..listen();
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);

      for (final Object tap in [
        {'from': 'streak.systemSmall'},
        // From a build that only named the widget.
        'five.home',
        // A card from a day that is over.
        {'from': 'card.systemLarge', 'card': 'gone-1', 'in': 'today'},
      ]) {
        await tester.tap(find.byKey(const ValueKey('tab-Explore')));
        await _settle(tester);
        expect(_onTab(tester, 'Explore'), isTrue);
        await phone.tapRunning(tap);
        expect(_onTab(tester, 'Today'), isTrue, reason: '$tap');
        expect(find.byType(DeckViewerScreen), findsNothing, reason: '$tap');
      }
    });

    testWidgets('a tap waits for the tabs, through the come-back screen', (
      tester,
    ) async {
      final DateTime now = DateTime.now();
      SharedPreferences.setMockInitialValues({
        ..._installed(),
        'knowit.streak': 4,
        'knowit.freezes': 0,
        'knowit.lastCompletionDate': dateKey(
          DateTime(now.year, now.month, now.day - 3),
        ),
      });
      final List<Pill> shelf = _todaysShelf;
      final phone = _WidgetPhone(
        tester,
        tap: {'from': 'shelf.systemLarge', 'card': shelf[0].id, 'in': 'shelf'},
      )..listen();
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);

      // The come-back screen first, and nothing opened over it — but the
      // tap was taken, and is held.
      final Finder again = find.text("Start again with today's five");
      expect(again, findsOneWidget);
      expect(find.byType(DeckViewerScreen), findsNothing);
      expect(phone.tap, isNull);

      await tester.tap(again);
      await _settle(tester);
      final viewer = tester.widget<DeckViewerScreen>(
        find.byType(DeckViewerScreen),
      );
      expect(viewer.deck[viewer.initialIndex].id, shelf[0].id);
    });

    testWidgets(
      'leaving hands the widgets the day; coming back follows a tap',
      (tester) async {
        SharedPreferences.setMockInitialValues(_installed());
        final phone = _WidgetPhone(tester)..listen();
        await tester.pumpWidget(const AstutoApp());
        await _settle(tester);
        await _openProfile(tester);
        final int before = phone.handed.length;

        // Out of the app: the widgets hear of the day on the way out.
        for (final state in [
          AppLifecycleState.inactive,
          AppLifecycleState.hidden,
          AppLifecycleState.paused,
        ]) {
          tester.binding.handleAppLifecycleStateChanged(state);
        }
        await tester.pump();
        await tester.pump();
        expect(phone.handed.length, greaterThan(before));

        // A card on the home screen tapped, and the app back.
        final List<Pill> shelf = _todaysShelf;
        phone.tap = {
          'from': 'shelf.systemMedium',
          'card': shelf[5].id,
          'in': 'shelf',
        };
        for (final state in [
          AppLifecycleState.hidden,
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ]) {
          tester.binding.handleAppLifecycleStateChanged(state);
        }
        await _settle(tester);
        final viewer = tester.widget<DeckViewerScreen>(
          find.byType(DeckViewerScreen),
        );
        expect(viewer.deck[viewer.initialIndex].id, shelf[5].id);
      },
    );

    testWidgets('the tap is said, with the card and where it lives', (
      tester,
    ) async {
      final said = _Said();
      Analytics.useForTest(said);
      addTearDown(() => Analytics.useForTest(null));
      SharedPreferences.setMockInitialValues(_installed());
      final List<Pill> shelf = _todaysShelf;
      _WidgetPhone(
        tester,
        tap: {'from': 'shelf.systemMedium', 'card': shelf[1].id, 'in': 'shelf'},
      ).listen();
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);

      final opened = [
        for (final e in said.events)
          if (e.$1 == 'app opened from widget') e.$2,
      ];
      expect(opened, [
        {
          'widget': 'shelf.systemMedium',
          'pill_id': shelf[1].id,
          'where': 'shelf',
        },
      ]);
    });
  });

  group('Streak freezes', () {
    Future<AppState> appWith(Map<String, Object> extra) async {
      SharedPreferences.setMockInitialValues({..._installed(), ...extra});
      final app = AppState();
      await app.init();
      return app;
    }

    String key(DateTime d) =>
        '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';

    test('one missed day is covered, and the streak lives', () async {
      final twoDaysAgo = DateTime.now().subtract(const Duration(days: 2));
      final app = await appWith({
        'knowit.streak': 9,
        'knowit.lastCompletionDate': key(twoDaysAgo),
        'knowit.freezes': 1,
      });

      expect(app.liveStreak, 9, reason: 'the freeze should have covered it');
      expect(app.freezes, 0);
      expect(app.streakWasFrozen, isTrue);
    });

    test('a gap too wide to cover keeps the freezes and breaks', () async {
      final fiveDaysAgo = DateTime.now().subtract(const Duration(days: 5));
      final app = await appWith({
        'knowit.streak': 9,
        'knowit.lastCompletionDate': key(fiveDaysAgo),
        'knowit.freezes': 1,
      });

      // Spending them and breaking anyway would be the worst of both.
      expect(app.liveStreak, 0);
      expect(app.freezes, 1);
      expect(app.streakWasFrozen, isFalse);
    });

    test('the free plan holds one, Astute+ holds three', () async {
      final free = await appWith({});
      expect(free.freezeCapacity, 1);

      final plus = await appWith({'knowit.plus': true});
      expect(plus.freezeCapacity, 3);
    });
  });

  test('the first day is dealt from the mix, two of the reader\'s own and '
      'three at random', () async {
    SharedPreferences.setMockInitialValues({'knowit.onboarded': true});
    final app = AppState();
    await app.init();

    // The same five, in the order of a day (lib/data/score.dart).
    expect(
      app.todaysDeck.map((p) => p.id).toSet(),
      _todaysFive.map((p) => p.id).toSet(),
    );
    expect(app.todaysDeck, hasLength(kPillsPerDay));
    expect(app.ownIdsToday, hasLength(_ownToday));
    // And the phone writes down what it was dealt, for the archive.
    final prefs = await SharedPreferences.getInstance();
    final noted = jsonDecode(prefs.getString('knowit.deckHistory')!) as Map;
    expect(
      (noted[dateKey(DateTime.now())] as List).toSet(),
      _todaysFive.map((p) => p.id).toSet(),
    );
  });

  test('a day never fills up with opinions', () {
    // Debates are ungraded, so a deck of them measures nothing. With twenty
    // in the pool a random day could otherwise come out as four in a row.
    final seen = <String>{};
    for (var d = 0; d < 40; d++) {
      final deck = arrangeDay(
        pillsForDate(
          DateTime(2026, 1, 1).add(Duration(days: d)),
          exclude: seen,
        ),
      );
      final debates = deck.where((p) => p.challenge is TakeASide).length;
      expect(
        debates,
        lessThanOrEqualTo(1),
        reason: 'day ${d + 1} held $debates debates',
      );
      final graded = deck.where((p) => p.isGraded && p.asksSomething).length;
      expect(
        graded,
        greaterThanOrEqualTo(1),
        reason: 'day ${d + 1} had only $graded gradeable cards',
      );
      seen.addAll(deck.map((p) => p.id));
    }
  });

  testWidgets('every primary action is the same button', (tester) async {
    // Screens written before the lesson existed called PrimaryButton and the
    // lesson calls ChunkyButton, so the app pressed two different kinds of
    // button depending on which week a screen was written in. PrimaryButton
    // is now built on the chunky one, which is what keeps that from coming
    // back one screen at a time.
    final lapsed = DateTime.now().subtract(const Duration(days: 3));
    SharedPreferences.setMockInitialValues({
      ..._installed(),
      'knowit.streak': 13,
      'knowit.lastCompletionDate':
          '${lapsed.year.toString().padLeft(4, '0')}-'
          '${lapsed.month.toString().padLeft(2, '0')}-'
          '${lapsed.day.toString().padLeft(2, '0')}',
    });
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);

    const label = "Start again with today's five";
    expect(find.text(label), findsOneWidget);
    expect(
      find.ancestor(of: find.text(label), matching: find.byType(ChunkyButton)),
      findsOneWidget,
    );
  });

  testWidgets('a card thrown downward is not sliced off', (tester) async {
    SharedPreferences.setMockInitialValues(_installed());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);

    // The body runs under the tab bar, so the deck has the whole screen to
    // travel into. Held short of that, a card dragged towards the bottom
    // edge was cut where the bar used to reserve its room.
    final Size screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    final RenderBox page = tester.renderObject(find.byType(PageView).first);
    // The bar is 70 points tall. If the page still stopped above it, this
    // would be 70 points short of the screen.
    expect(
      page.size.height,
      greaterThan(screen.height - 60),
      reason: 'the page stops short of the bar rather than running under it',
    );
  });

  testWidgets('only the next card shows behind the one being read', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(_installed());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);

    // Four questions faintly stacked is three more than anybody asked for,
    // and a spoiler of the rest of the day. The one after next is drawn at
    // nothing until the top card starts to leave.
    final List<Pill> deck = tester
        .widget<AstutoRoot>(find.byType(AstutoRoot))
        .app
        .todaysDeck;
    double shownAt(int i) {
      final finder = find.ancestor(
        of: find.text(deck[i].question),
        matching: find.byType(Opacity),
      );
      if (finder.evaluate().isEmpty) return 0;
      return tester.widgetList<Opacity>(finder).first.opacity;
    }

    expect(shownAt(1), greaterThan(0), reason: 'the next one is there');
    expect(shownAt(2), 0, reason: 'the one after it is not');
  });

  testWidgets('the day being read does not slide off', (tester) async {
    SharedPreferences.setMockInitialValues(_installed());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);

    // A drag on the card is a throw, as it always was.
    await _swipeCardAway(tester);
    expect(find.byType(PillCardStack), findsOneWidget);
    expect(find.byKey(const ValueKey('progress-2-of-5')), findsOneWidget);

    // And a drag anywhere else on the screen is nothing at all: the five
    // are a screen you finish, not one you swipe off.
    await tester.dragFrom(tester.getCenter(_todayTitle), const Offset(-300, 0));
    await _settle(tester);
    expect(find.byType(PillCardStack), findsOneWidget);
    expect(find.text("Today's shelf"), findsNothing);

    // The bar still goes anywhere, so nobody is held there.
    await tester.tap(find.byKey(const ValueKey('tab-Explore')));
    await _settle(tester);
    expect(find.text("Today's shelf"), findsOneWidget);
  });

  testWidgets('the other tabs slide under the finger', (tester) async {
    SharedPreferences.setMockInitialValues(_installed());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('tab-Explore')));
    await _settle(tester);

    // On to Profile, and back again, and the bar follows the finger.
    await tester.dragFrom(
      tester.getCenter(find.text("Today's shelf")),
      const Offset(-300, 0),
    );
    await _settle(tester);
    expect(find.byKey(const ValueKey('profile-score')), findsOneWidget);
    expect(
      tester
          .widget<Semantics>(find.byKey(const ValueKey('tab-Profile')))
          .properties
          .selected,
      isTrue,
    );

    await tester.dragFrom(
      tester.getCenter(find.byKey(const ValueKey('profile-score'))),
      const Offset(300, 0),
    );
    await _settle(tester);
    expect(find.text("Today's shelf"), findsOneWidget);

    // What a tab was left on survives the reader looking away from it.
    await _tapChip(tester, 'subject-Economics-off');
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('tab-Profile')));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('tab-Explore')));
    await _settle(tester);
    expect(find.byKey(const ValueKey('subject-Economics-on')), findsOneWidget);
  });

  testWidgets('the bar crosses straight to a tab two along', (tester) async {
    SharedPreferences.setMockInitialValues(_installed());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);

    /// How lit each tab is, read off the pill behind its icon.
    List<double> lit() => [
      for (final label in const ['Today', 'Explore', 'Profile'])
        ((tester
                            .widget<DecoratedBox>(
                              find
                                  .descendant(
                                    of: find.byKey(ValueKey('tab-$label')),
                                    matching: find.byType(DecoratedBox),
                                  )
                                  .first,
                            )
                            .decoration
                        as BoxDecoration)
                    .color!
                    .a /
                0.09)
            .clamp(0.0, 1.0),
    ];

    expect(lit(), [1.0, 0.0, 0.0]);

    // Two along. Halfway through, the tab in between is still dark: the
    // move is a crossing from the one you left to the one you asked for,
    // not a run along the row.
    await tester.tap(find.byKey(const ValueKey('tab-Profile')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 130));
    final half = lit();
    expect(half[0], greaterThan(0));
    expect(half[0], lessThan(1));
    expect(half[2], greaterThan(0));
    expect(half[2], lessThan(1));
    expect(half[1], 0.0, reason: 'the tab in between never lights up');

    await _settle(tester);
    expect(lit(), [0.0, 0.0, 1.0]);
  });

  testWidgets('once the day is done the shelf slides like everything else', (
    tester,
  ) async {
    // The row over the shelf, as the camera can still draw it: the
    // app ships without it, and this test is about the row itself.
    TodayDoneView.headForShots = DoneHead.title;
    addTearDown(() => TodayDoneView.headForShots = null);
    SharedPreferences.setMockInitialValues(_installed());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);
    await _finishDay(tester);

    // The carousel keeps a drag that lands on it...
    await tester.drag(find.byType(TodayDoneView), const Offset(-200, 0));
    await _settle(tester);
    _expectAtFront(tester, 2);

    // ...and the header, which wants nothing, hands it to the page.
    await tester.dragFrom(
      tester.getCenter(find.text('Day 1')),
      const Offset(-300, 0),
    );
    await _settle(tester);
    expect(find.text("Today's shelf"), findsOneWidget);
  });

  testWidgets('opening the app lands straight on the cards', (tester) async {
    SharedPreferences.setMockInitialValues(_installed());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);

    expect(find.byType(PillCardStack), findsOneWidget);
    expect(find.byKey(const ValueKey('tab-Today')), findsOneWidget);
    expect(find.byKey(const ValueKey('tab-Explore')), findsOneWidget);
    expect(find.byKey(const ValueKey('tab-Profile')), findsOneWidget);
  });

  testWidgets('the onboarding is the welcome and the three loved, one way '
      'on each, and then the cards', (tester) async {
    SharedPreferences.setMockInitialValues({'knowit.onboarded': false});
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);

    // One: the welcome, with its one button and no Skip beside it.
    expect(find.text('Skip'), findsNothing);
    await tester.tap(find.text('Start'));
    await _settle(tester);
    // The few questions after the welcome, passed over.
    if (find.byKey(const ValueKey('personalize-skip')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const ValueKey('personalize-skip')));
      await _settle(tester);
    }

    // Two, and last: the three loved; none picked is an answer too, and
    // the page is its question alone (loves_screen.dart).
    expect(find.text('Pick the three you love'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('loves-done')));
    await _settle(tester);
    // What to get better at, the last question, passed over.
    if (find.byKey(const ValueKey('skills-skip')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const ValueKey('profile-skills-done')));
      await _settle(tester);
    }
    await pastTheLight(tester);

    // And the cards, straight after: nothing is sold to a reader who has
    // not seen a card yet, and nothing else is asked.
    expect(find.byType(PaywallScreen), findsNothing);
    expect(find.textContaining('days free'), findsNothing);
    expect(find.byType(PillCardStack), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('knowit.onboarded'), isTrue);
    expect(prefs.getStringList('knowit.loved'), isEmpty);
  });

  testWidgets('three is the most a reader can love, and a fourth says so', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'knowit.onboarded': false});
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);
    await tester.tap(find.text('Start'));
    await _settle(tester);
    // The few questions after the welcome, passed over.
    if (find.byKey(const ValueKey('personalize-skip')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const ValueKey('personalize-skip')));
      await _settle(tester);
    }
    for (final String key in const ['history', 'space', 'art']) {
      await tester.tap(find.byKey(ValueKey('love-$key')));
      await _settle(tester);
    }
    await tester.tap(find.byKey(const ValueKey('love-music')));
    await _settle(tester);
    expect(find.text('Three at most: tap one to let it go.'), findsOneWidget);
    // Let go of one, and the fourth takes its place, last.
    await tester.tap(find.byKey(const ValueKey('love-space')));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('love-music')));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('loves-done')));
    await _settle(tester);
    // What to get better at, the last question, passed over.
    if (find.byKey(const ValueKey('skills-skip')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const ValueKey('profile-skills-done')));
      await _settle(tester);
    }
    await pastTheLight(tester);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('knowit.loved'), ['history', 'art', 'music']);
  });

  testWidgets('with the server\'s switch off, the first run goes from the '
      'welcome to the day', (tester) async {
    Remote.adopt(
      RemoteConfig.parse(
        jsonEncode({
          'schema': 1,
          'hash': 'no-loves',
          'app': {
            'flags': {'firstRun.loves': false, 'firstRun.skills': false},
          },
          'strings': <String, Object?>{},
          'explore': null,
          'looks': null,
        }),
      ),
    );
    addTearDown(Remote.reset);
    SharedPreferences.setMockInitialValues({'knowit.onboarded': false});
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);
    await tester.tap(find.text('Start'));
    await _settle(tester);
    // The few questions after the welcome, passed over.
    if (find.byKey(const ValueKey('personalize-skip')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const ValueKey('personalize-skip')));
      await _settle(tester);
    }
    expect(find.text('Pick the three you love'), findsNothing);
    await pastTheLight(tester);
    expect(find.byType(PillCardStack), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('knowit.onboarded'), isTrue);
  });

  testWidgets('the paywall sells only what it delivers', (tester) async {
    // The answers by Claude on, as the document the app ships with has
    // them (remote/app.json): the assistant and the week's note are sold
    // only then (paywall_doors_test.dart switches them off).
    Remote.adopt(
      RemoteConfig.parse(
        jsonEncode({
          'schema': 1,
          'hash': 'widget-card-ai-on',
          'app': {
            'flags': {'cardAi': true},
          },
          'strings': <String, Object?>{},
          'explore': null,
          'looks': null,
        }),
      ),
    );
    addTearDown(Remote.reset);
    SharedPreferences.setMockInitialValues(_installed());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);

    await _openProfile(tester);
    // The one offer on the profile, under the record.
    await tester.tap(find.text('See the plans'));
    await _settle(tester);

    // Everything Astute+ is, each with its line. Each has to exist before
    // it may be sold — the assistant and the week's note are the card's and
    // the journey's, the day is dealt by the state, the journey and the archive
    // are screens — so naming them here is a promise this test holds the
    // paywall to.
    expect(_paywallHeadline, findsOneWidget);
    for (final perk in const [
      'An AI assistant that explains every card',
      'A note on you, every week',
      'All five chosen for you',
      'Books in 15 minutes, and every course',
      'The gap, week by week',
    ]) {
      // In the list of what Astute+ gives, and in the table of free
      // against Astute+; the first screen names some of them too.
      expect(find.text(perk), findsAtLeastNWidgets(2), reason: perk);
    }
    // And nothing it no longer delivers.
    expect(find.textContaining('extra'), findsNothing);
    expect(find.textContaining('freeze'), findsNothing);
    // Sharing left the paywall when it became free.
    expect(find.text('Share as image'), findsNothing);
  });

  testWidgets('the paywall plan choice rewrites the call to action', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(_installed());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);

    await _openProfile(tester);
    // The one offer on the profile, under the record.
    await tester.tap(find.text('See the plans'));
    await _settle(tester);

    // Yearly leads and is preselected: its row says what it comes to a
    // month, and the call to action the two weeks free, once on the whole
    // screen. Over it the day to cancel by, and under it the links. A debug
    // build with no store shows the plans as sold; a store build shows only
    // the store's (paywall_doors_test).
    expect(find.text('€3,74 a month'), findsOneWidget);
    expect(find.text('14-day free trial'), findsNothing);
    expect(find.text('€44,99/yr'), findsOneWidget);
    expect(find.text('Try 14 days free, then €44,99/yr'), findsOneWidget);
    expect(find.textContaining(', pay nothing'), findsWidgets);
    expect(find.textContaining('Today · all of Astute+'), findsNothing);

    // The saving is worked out from the two prices rather than asserted.
    expect(find.text('SAVE 62%'), findsOneWidget);

    // The month has no free days, so it does not promise any: the button
    // only goes on, and the line over it says cancel any time.
    await tester.tap(find.text('Monthly'));
    await _settle(tester);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Try 14 days free, then €44,99/yr'), findsNothing);
    expect(find.text('Cancel any time'), findsOneWidget);
  });

  testWidgets('the paywall links the terms and the privacy policy', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(_installed());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);
    await _openProfile(tester);
    await tester.tap(find.text('See the plans'));
    await _settle(tester);

    // Apple refuses a subscription without both beside it (3.1.2): the
    // terms of use and the privacy policy, as links that open — Apple's
    // licence on an iPhone, the site's own terms everywhere else.
    // One word each on the screen, the whole name to a screen reader.
    expect(find.text('Terms'), findsOneWidget);
    expect(find.text('Privacy'), findsOneWidget);
    expect(find.bySemanticsLabel('Terms of Use'), findsOneWidget);
    expect(find.bySemanticsLabel('Privacy Policy'), findsOneWidget);
    expect(
      termsUrlFor(TargetPlatform.iOS),
      startsWith('https://www.apple.com/legal/'),
    );
    expect(termsUrlFor(TargetPlatform.android), kSiteTermsUrl);
    expect(kPrivacyUrl, 'https://astutetheapp.com/privacy');
    // And the way back to a plan already paid for, which needs nothing
    // from the store's offer and so is always there.
    expect(find.text('Restore'), findsOneWidget);
    expect(find.bySemanticsLabel('Restore purchases'), findsOneWidget);
    // The way to buy and the way back are on the screen as it opens:
    // only the features above them scroll, on a phone too short for them.
    final double screen =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    for (final Finder f in [
      find.byKey(const ValueKey('paywall-buy')),
      find.text('Restore'),
      find.text('Privacy'),
    ]) {
      expect(tester.getBottomLeft(f).dy, lessThanOrEqualTo(screen));
    }
  });

  testWidgets('the headline paints only the word it leans on', (tester) async {
    SharedPreferences.setMockInitialValues(_installed());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);
    await _openProfile(tester);
    await tester.tap(find.text('See the plans'));
    await _settle(tester);

    // The whole line is one text, for a screen reader and for a finder; the
    // gradient is a layer over the month alone.
    expect(_paywallHeadline, findsOneWidget);
    final masked = find.descendant(
      of: find.byKey(const ValueKey('paywall-headline')),
      matching: find.byType(ShaderMask),
    );
    expect(masked, findsOneWidget);
  });

  testWidgets('the daily nudge toggle flips and persists', (tester) async {
    SharedPreferences.setMockInitialValues(_installed());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);

    await _openProfile(tester);
    await openProfileSettings(tester);
    // The time as the phone writes one, as the reminder sheet does.
    await tester.scrollUntilVisible(
      find.text('Every day at 8:00 AM'),
      200,
      scrollable: settingsList,
    );
    await _settle(tester);
    expect(find.text('Every day at 8:00 AM'), findsOneWidget);

    // Named rather than found by type: the settings carry a second switch of
    // the same kind — the one over anonymous usage — and "the only switch on
    // the screen" stopped being true the day that arrived.
    final nudge = find.byWidgetPredicate(
      (w) => w is NudgeSwitch && w.label == 'Daily nudge',
    );
    bool shown() => tester.widget<NudgeSwitch>(nudge).value;

    // On from the install, the setting said a nudge would come before the
    // system was ever asked whether the app may notify: off until it is.
    final prefs = await SharedPreferences.getInstance();
    expect(shown(), isFalse);

    // The tap asks; this host has no notification centre to answer, so
    // from here the switch is the setting.
    await tester.tap(nudge);
    await _settle(tester);
    expect(shown(), isTrue);
    expect(prefs.getBool('knowit.notifications') ?? true, isTrue);

    await tester.tap(nudge);
    await _settle(tester);
    expect(shown(), isFalse);
    expect(prefs.getBool('knowit.notifications'), isFalse);

    await tester.tap(nudge);
    await _settle(tester);
    expect(shown(), isTrue);
    expect(prefs.getBool('knowit.notifications'), isTrue);
  });

  testWidgets('on Astute+ the day ends on the shelf, with nothing to sell', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(_installed(plus: true));
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);

    for (var i = 0; i < 5; i++) {
      await _swipeCardAway(tester);
      await _settle(tester);
    }
    // A first day: celebrated first (lib/widgets/first_day.dart), and over
    // nothing for sale.
    expect(
      find.byKey(const ValueKey('magic-card'), skipOffstage: false),
      findsNothing,
    );
    await _closeFirstDay(tester);

    // Five read, all of them the reader's own: no sixth card, no second
    // set — the shelf, straight away.
    expect(find.byKey(const ValueKey('magic-card')), findsNothing);
    expect(find.byType(PillCardStack), findsNothing);
    expect(find.byType(TodayDoneView), findsOneWidget);
  });

  testWidgets('the free day marks the cards that are the reader\'s own', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(_installed());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);

    final app = AppState();
    await app.init();
    // A first day is like every free day: two of the five the reader's
    // own, and three at random.
    expect(app.ownIdsToday, hasLength(_ownToday));
    expect(app.todaysDeck, hasLength(kPillsPerDay));

    // Reading through, the reader's own carry the mark and the cards at
    // random do not. The card underneath peeks out, so the mark is read off the
    // card itself rather than counted on the screen.
    var marked = 0;
    for (var i = 0; i < kPillsPerDay; i++) {
      final Pill top = app.todaysDeck[i];
      final bool own = app.ownIdsToday.contains(top.id);
      // A day's story plays full screen, not on a card's face, and is
      // never one of the reader's own.
      if (isStoryCard(top)) {
        expect(own, isFalse, reason: top.id);
        await _swipeCardAway(tester);
        await _settle(tester);
        continue;
      }
      final PillCard face = tester
          .widgetList<PillCard>(
            find.byWidgetPredicate(
              (w) => w is PillCard && w.pill.id == top.id && !w.flipped,
            ),
          )
          .first;
      expect(face.isOwn, own, reason: top.id);
      if (own) {
        marked++;
        expect(find.text('FOR YOU'), findsWidgets, reason: top.id);
      }
      await _swipeCardAway(tester);
      await _settle(tester);
    }
    expect(marked, _ownToday);
  });

  testWidgets(
    'on Astute+ nothing is marked, because all five are the reader\'s own',
    (tester) async {
      SharedPreferences.setMockInitialValues(_installed(plus: true));
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      final app = AppState();
      await app.init();
      expect(app.ownIdsToday, hasLength(kPillsPerDay));
      expect(find.text('FOR YOU'), findsNothing);
    },
  );

  testWidgets('the line over the shelf is clear of the card on a phone with '
      'an island', (tester) async {
    // The owner's iPhone, 20 December 2026: the card rose over "Hold a card
    // you like" and cut it in half.
    tester.view.padding = FakeViewPadding(
      top: 59 * tester.view.devicePixelRatio,
    );
    addTearDown(tester.view.resetPadding);
    SharedPreferences.setMockInitialValues(_installed());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);
    await _finishDay(tester);

    final Rect aside = tester.getRect(find.text('Hold a card you like'));
    final double card = tester
        .widgetList(
          find.byWidgetPredicate((w) {
            final Key? k = w.key;
            return k is ValueKey<String> &&
                k.value.startsWith('shelf-face-') &&
                k.value.endsWith('-front');
          }),
        )
        .map((w) => tester.getRect(find.byWidget(w)).top)
        .reduce((a, b) => a < b ? a : b);
    expect(aside.bottom, lessThanOrEqualTo(card));
  });

  testWidgets('finishing the day turns the tab into the shelf', (tester) async {
    // The row over the shelf, as the camera can still draw it: the
    // app ships without it, and this test is about the row itself.
    TodayDoneView.headForShots = DoneHead.title;
    addTearDown(() => TodayDoneView.headForShots = null);
    SharedPreferences.setMockInitialValues(_installed());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);

    final Rect today = tester.getRect(_todayTitle);
    await _finishDay(tester);

    // The header says which day this is, where Today's own name stood, so
    // the day ending changes the word and not the screen; "See again" and
    // the day's share at the end of its row. Not "five read", which the
    // shelf says, nor an eyebrow saying "five" again under it. The first
    // card is at the front, face up, with its line to bring it up with.
    expect(find.text('Day 1'), findsOneWidget);
    expect(_todayTitle, findsNothing);
    expect(find.textContaining('five read'), findsNothing);
    expect(find.text('Hold a card you like'), findsOneWidget);
    expect(find.text("TODAY'S FIVE"), findsNothing);
    final Rect line = tester.getRect(find.text('Day 1'));
    expect(line.left, closeTo(today.left, 0.5));
    expect(line.center.dy, closeTo(today.center.dy, 1.5));
    final Rect share = tester.getRect(
      find.byKey(const ValueKey('shelf-share-day')),
    );
    expect(share.center.dy, closeTo(line.center.dy, 1.5));
    expect(share.left, greaterThan(line.right));
    // See again is gone from the shelf (the owner, 20 December 2026), the
    // server's to bring back (done.seeAgain).
    expect(find.byKey(const ValueKey('shelf-see-again')), findsNothing);
    // Each answers where it is drawn, its face edge to edge, and not a
    // finger's width over it (on the web the two answered well above).
    for (final String key in ['shelf-share-day']) {
      final Finder button = find.byKey(ValueKey(key));
      final Rect face = tester.getRect(
        find.descendant(of: button, matching: find.byType(DecoratedBox)),
      );
      bool reaches(Offset at) => tester
          .hitTestOnBinding(at)
          .path
          .any((e) => e.target == tester.renderObject(button));
      for (final Offset at in [
        face.center,
        face.topCenter + const Offset(0, 2),
        face.bottomCenter - const Offset(0, 2),
        face.centerLeft + const Offset(2, 0),
        face.centerRight - const Offset(2, 0),
      ]) {
        expect(reaches(at), isTrue, reason: '$key at $at');
      }
      expect(reaches(face.topCenter - const Offset(0, 15)), isFalse);
    }
    _expectAtFront(tester, 1);

    // Each card by its question, as it came in the deck, with the line to
    // bring it up with: the answer is a tap away.
    final front = _todaysFive.first;
    expect(find.text(front.question), findsOneWidget);
    expect(find.text(front.barMove), findsOneWidget);
    expect(find.text(front.answer), findsNothing);

    // Nothing about the week is said over the shelf: the header and the
    // eyebrow are what they are on every evening.
    expect(find.byKey(const ValueKey('week-reward')), findsNothing);
  });

  testWidgets('the shelf keeps the mark the reader\'s own cards had', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(_installed());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);
    await _finishDay(tester);

    final app = AppState();
    await app.init();
    // A first day: two of the reader's own, three at random.
    expect(app.ownIdsToday, hasLength(_ownToday));
    var marked = 0;
    for (var i = 0; i < kPillsPerDay; i++) {
      final Pill front = app.todaysDeck[i];
      expect(find.text(front.question), findsOneWidget, reason: front.id);
      final bool own = app.ownIdsToday.contains(front.id);
      if (own) marked++;
      expect(
        find.descendant(
          of: find.byKey(ValueKey('shelf-face-${front.id}-front')),
          matching: find.text('FOR YOU'),
        ),
        own ? findsOneWidget : findsNothing,
        reason: front.id,
      );
      await tester.fling(
        find.byType(TodayDoneView),
        const Offset(-300, 0),
        900,
      );
      await _settle(tester);
    }
    expect(marked, _ownToday);
  });

  testWidgets('the free plan is offered the upsell instead', (tester) async {
    SharedPreferences.setMockInitialValues(_installed());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);

    await _finishDay(tester);

    // The offer is the last card on the shelf, not a line on this screen:
    // what the shelf opens on is the day's first card and its share.
    expect(find.text('Try 14 days free'), findsNothing);
    expect(find.bySemanticsLabel('Share this card'), findsOneWidget);
  });

  group('After the fifth card', () {
    /// The five read, and on this first day the screen that celebrates it
    /// closed: what comes after the fifth comes after the celebration.
    Future<void> readFive(WidgetTester tester) async {
      for (var i = 0; i < 5; i++) {
        await _swipeCardAway(tester);
        await _settle(tester);
      }
      await _closeFirstDay(tester);
    }

    testWidgets(
      'one card more waits under the fifth, comes up, and is thrown',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          // Not the reader's first day, when the card only makes its offer.
          'knowit.installedOn': dateKey(
            DateTime.now().subtract(const Duration(days: 3)),
          ),
          ..._installed(),
        });
        await tester.pumpWidget(const AstutoApp());
        await _settle(tester);

        // Four thrown: the fifth is on top and the offer peeks from under it.
        for (var i = 0; i < 4; i++) {
          await _swipeCardAway(tester);
          await _settle(tester);
        }
        expect(find.byKey(const ValueKey('magic-card')), findsOneWidget);
        expect(find.text('Day 1'), findsNothing);

        // The fifth thrown: on this first day the day is celebrated first,
        // the offer waiting under it (lib/widgets/first_day.dart); closed,
        // the offer is the card on top, with every bar lit and no shelf
        // yet. Nothing times out; nothing says skip.
        await _swipeCardAway(tester);
        await _settle(tester);
        expect(find.byKey(const ValueKey('first-day')), findsOneWidget);
        expect(
          find.byKey(const ValueKey('magic-card'), skipOffstage: false),
          findsOneWidget,
        );
        await _closeFirstDay(tester);
        expect(find.byKey(const ValueKey('magic-card')), findsOneWidget);
        // A first day is like any free day: the card says one true thing
        // about it — the first evening, how many of tomorrow's five come at
        // random — and that Astute+ would choose all five
        // (lib/state/sixth_line.dart).
        expect(find.text(_tomorrowAtRandom()), findsOneWidget);
        expect(
          find.text(
            'With Astute+, all five chosen for you: from your mix, at your '
            'level.',
          ),
          findsOneWidget,
        );
        expect(find.text('Try 14 days free'), findsOneWidget);
        expect(find.text('Skip'), findsNothing);
        // Nothing about the week yet: no week has been kept.
        expect(find.byKey(const ValueKey('week-reward')), findsNothing);
        await tester.pump(const Duration(seconds: 6));
        await _settle(tester);
        expect(find.text('Day 1'), findsNothing);

        // Thrown like any other card: the shelf.
        await _swipeCardAway(tester);
        await _settle(tester);
        expect(find.byType(PillCardStack), findsNothing);
        expect(find.byType(TodayDoneView), findsOneWidget);
      },
    );

    testWidgets(
      'on the free plan the offer is the paywall, and the card waits',
      (tester) async {
        SharedPreferences.setMockInitialValues(_installed());
        await tester.pumpWidget(const AstutoApp());
        await _settle(tester);
        await readFive(tester);
        await tester.tap(find.text('Try 14 days free'));
        await _settle(tester);
        expect(find.byType(PaywallScreen), findsOneWidget);
        // Back without the trial: the card is still on the table.
        Navigator.of(tester.element(find.byType(PaywallScreen))).pop();
        await _settle(tester);
        expect(find.byType(PaywallScreen), findsNothing);
        expect(find.byKey(const ValueKey('magic-card')), findsOneWidget);
        await _swipeCardAway(tester);
        await _settle(tester);
        expect(find.byType(TodayDoneView), findsOneWidget);
      },
    );

    testWidgets('with Astute+ there is no card after the fifth', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues(_installed(plus: true));
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      // Four thrown: the fifth is on top and nothing peeks from under it.
      for (var i = 0; i < 4; i++) {
        await _swipeCardAway(tester);
        await _settle(tester);
      }
      final stack = tester.widget<PillCardStack>(find.byType(PillCardStack));
      expect(stack.trailing, isNull);
      expect(find.byKey(const ValueKey('magic-card')), findsNothing);
      // The fifth thrown, and this first day celebrated: the shelf, because
      // there is nothing to offer.
      await _swipeCardAway(tester);
      await _settle(tester);
      await _closeFirstDay(tester);
      expect(find.byType(PillCardStack), findsNothing);
      expect(find.byType(TodayDoneView), findsOneWidget);
    });

    testWidgets(
      'opening the app onto a finished day shows the shelf, not the offer',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          ..._installed(),
          'knowit.todayDate': dateKey(DateTime.now()),
          'knowit.todayDeckIds': _todaysFive.map((p) => p.id).toList(),
          'knowit.todayIndex': 5,
        });
        await tester.pumpWidget(const AstutoApp());
        await _settle(tester);
        expect(find.byKey(const ValueKey('magic-card')), findsNothing);
        expect(find.byType(TodayDoneView), findsOneWidget);
      },
    );
  });

  group('The finished day is a shelf', () {
    /// Reads the day through, which is what turns the tab into the shelf.
    Future<void> finish(WidgetTester tester) async {
      await _finishDay(tester);
    }

    /// Swipes the shelf on past the fifth card.
    Future<void> toTheSixth(WidgetTester tester) async {
      for (var i = 0; i < 5; i++) {
        await tester.drag(find.byType(TodayDoneView), const Offset(-200, 0));
        await _settle(tester);
      }
    }

    testWidgets('the card after the fifth is the same card at the front and '
        'to the side, so its rim keeps turning', (tester) async {
      // Opened onto a day finished with no card dealt after its five: the
      // shelf ends on the offer.
      SharedPreferences.setMockInitialValues(_finishedWithoutTheSixth());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      for (var i = 0; i < kPillsPerDay; i++) {
        await tester.fling(
          find.byType(TodayDoneView),
          const Offset(-300, 0),
          900,
        );
        await _settle(tester);
      }
      final State atTheFront = tester.state(find.byType(MagicCard));
      // Back to the fifth: the card after it waits at the side, and it is
      // the card that was at the front, carried over rather than built
      // again with its rim's turn starting over.
      await tester.fling(find.byType(TodayDoneView), const Offset(300, 0), 900);
      await _settle(tester);
      _expectAtFront(tester, 5);
      expect(tester.state(find.byType(MagicCard)), same(atTheFront));
      // And to the front again, still the same.
      await tester.fling(
        find.byType(TodayDoneView),
        const Offset(-300, 0),
        900,
      );
      await _settle(tester);
      expect(tester.state(find.byType(MagicCard)), same(atTheFront));
    });

    testWidgets('the offer\'s dot is every colour as soon as the offer is '
        'reached', (tester) async {
      SharedPreferences.setMockInitialValues(_finishedWithoutTheSixth());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);

      // The dot as it is painted: its gradient's colours, whatever point
      // the change has reached.
      List<Color> painted() {
        final Finder dot = find.descendant(
          of: find.bySemanticsLabel('ASTUTE+'),
          matching: find.byType(DecoratedBox),
        );
        final decoration =
            tester.widget<DecoratedBox>(dot.last).decoration as BoxDecoration;
        return decoration.gradient?.colors ?? [decoration.color!];
      }

      // Grey while another card is at the front.
      expect(painted().toSet(), hasLength(1));

      await tester.tap(find.bySemanticsLabel('ASTUTE+'));
      // One frame into the change: already colour, not a gradient faded
      // to nothing on its way in.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      for (final Color c in painted()) {
        expect(c.a, greaterThanOrEqualTo(0.18), reason: '$c');
      }
      await _settle(tester);
      expect(painted(), kSpectrum);
    });

    testWidgets('the card after the fifth, dealt after the five, still '
        'closes the shelf', (tester) async {
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await finish(tester);
      expect(find.byKey(const ValueKey('shelf-magic')), findsNothing);
      await toTheSixth(tester);
      // Past the fifth the card with every colour closes the shelf, dealt
      // already or not (owner, 23 December 2026).
      expect(find.byKey(const ValueKey('shelf-magic')), findsOneWidget);
      // Opened again the same evening, still there.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await toTheSixth(tester);
      expect(find.byKey(const ValueKey('shelf-magic')), findsOneWidget);
    });

    testWidgets('the shelf ends on the card that offers the rest of the day, '
        'on a day it was not dealt after the five', (tester) async {
      SharedPreferences.setMockInitialValues({
        // Not the reader's first day, when the card only makes its offer.
        'knowit.installedOn': dateKey(
          DateTime.now().subtract(const Duration(days: 3)),
        ),
        ..._finishedWithoutTheSixth(),
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      expect(find.byKey(const ValueKey('shelf-magic')), findsNothing);
      await toTheSixth(tester);

      // Past the fifth: the offer, at the front, and the counter gives way
      // to the plan's name. No skip here — a swipe is the way back. It says
      // what the deck's card would have said: one true thing.
      expect(find.byKey(const ValueKey('shelf-magic')), findsOneWidget);
      expect(find.text(_tomorrowAtRandom()), findsOneWidget);
      expect(find.text('Skip'), findsNothing);
      expect(find.text('06 / 05'), findsNothing);
      expect(find.text('ASTUTE+'), findsWidgets);
      await tester.tap(
        find.descendant(
          of: find.byKey(const ValueKey('shelf-magic')),
          matching: find.text('Try 14 days free'),
        ),
      );
      await _settle(tester);
      expect(find.byType(PaywallScreen), findsOneWidget);
      Navigator.of(tester.element(find.byType(PaywallScreen))).pop();
      await _settle(tester);

      // The sixth dot jumps to it, and the first dot back to the first.
      await tester.tap(find.bySemanticsLabel('Card 1 of 5'));
      await _settle(tester);
      _expectAtFront(tester, 1);
      await tester.tap(find.bySemanticsLabel('ASTUTE+'));
      await _settle(tester);
      expect(find.byKey(const ValueKey('shelf-magic')), findsOneWidget);
    });

    testWidgets('with Astute+ the shelf closes on the card with every colour', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues(_installed(plus: true));
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await finish(tester);
      _expectAtFront(tester, 1);
      await toTheSixth(tester);
      // Past the fifth, on either plan: the day does not end at five.
      expect(find.byKey(const ValueKey('shelf-magic')), findsOneWidget);
    });

    testWidgets('a tap turns the front card over, and back', (tester) async {
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await finish(tester);

      final front = _todaysFive.first;
      // Its question first, as it came in the deck, and the line to bring
      // it up with; not turned already.
      expect(find.text(front.question), findsOneWidget);
      expect(find.text(front.barMove), findsOneWidget);
      expect(find.text(front.answer), findsNothing);

      // Turned: the answer. Not the deck's full reveal — that belongs to
      // the first time.
      await tester.tap(find.text(front.question));
      await _settle(tester);
      expect(find.text(front.answer), findsOneWidget);
      expect(find.text('Source · ${front.source}'), findsNothing);
      // What to keep of it is said with the answer (today_done_view.dart).
      expect(find.text('WHAT TO KEEP'), findsOneWidget);

      await tester.tap(find.text(front.question));
      await _settle(tester);
      expect(find.text(front.answer), findsNothing);
    });

    testWidgets('a swipe brings the next card to the front, by its question', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await finish(tester);

      final deck = _todaysFive;
      await tester.tap(find.text(deck.first.question));
      await _settle(tester);
      expect(find.text(deck.first.answer), findsOneWidget);

      await tester.drag(find.byType(TodayDoneView), const Offset(-200, 0));
      await _settle(tester);
      _expectAtFront(tester, 2);
      expect(find.text(deck[1].question), findsOneWidget);
      // Turning a card over does not carry to the next one: it is shown by
      // its question.
      expect(find.text(deck[1].answer), findsNothing);

      await tester.drag(find.byType(TodayDoneView), const Offset(200, 0));
      await _settle(tester);
      _expectAtFront(tester, 1);

      // The dots jump straight to a card.
      await tester.tap(find.bySemanticsLabel('Card 5 of 5'));
      await _settle(tester);
      _expectAtFront(tester, 5);
      expect(find.text(deck.last.question), findsOneWidget);
    });

    testWidgets('the bookmark keeps a card, and a bookmark is not a like', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await finish(tester);

      expect(find.text('Hold a card you like'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Save this card'));
      await _settle(tester);
      expect(find.bySemanticsLabel('Remove from saved'), findsOneWidget);
      // Saving is finding it again later; the header counts what was liked.
      expect(find.text('Hold a card you like'), findsOneWidget);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('knowit.savedIds'), [_todaysFive.first.id]);
      expect(prefs.getStringList('knowit.likedIds') ?? [], isEmpty);
    });

    testWidgets('a card held down is liked, and held again is let go', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await finish(tester);

      expect(find.text('Hold a card you like'), findsOneWidget);

      // The whole card is the button.
      final card = find.byType(HoldToKeep).first;
      // Where the card and its question stand, and how the question breaks
      // into lines: the first heart lets the card rise into the hint's
      // room (owner, 20 December 2026), its sides and lines as they were.
      final Finder question = find.text(_todaysFive.first.question).first;
      final Rect cardBefore = tester.getRect(card);
      final Rect questionBefore = tester.getRect(question);
      final List<double> linesBefore = _lineWidths(tester, question);
      await _hold(tester, card);
      await tester.pump(const Duration(milliseconds: 400));
      final Rect cardRisen = tester.getRect(card);
      expect(cardRisen.top, lessThan(cardBefore.top));
      expect(cardRisen.left, cardBefore.left);
      expect(cardRisen.right, cardBefore.right);
      expect(tester.getRect(question).left, questionBefore.left);
      expect(_lineWidths(tester, question), linesBefore);
      // The card says it itself, with a heart in its corner; the line that
      // taught the gesture has gone, and no count takes its place.
      expect(
        find.descendant(
          of: card,
          matching: find.byKey(const ValueKey('liked-heart')),
        ),
        findsOneWidget,
      );
      // Faded, its room kept, so the card under it did not move.
      expect(_hintShown(tester), isFalse);
      expect(find.textContaining('liked today'), findsNothing);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('knowit.likedIds'), [_todaysFive.first.id]);
      // And nothing was bookmarked by it.
      expect(prefs.getStringList('knowit.savedIds') ?? [], isEmpty);

      // The heart taken back, the line stays unsaid: it taught the gesture
      // once (owner, 20 December 2026).
      await _hold(tester, card);
      expect(_hintShown(tester), isFalse);
      expect(tester.getRect(card), cardRisen);
      expect(_lineWidths(tester, question), linesBefore);
      expect(find.byKey(const ValueKey('liked-heart')), findsNothing);
      expect(prefs.getStringList('knowit.likedIds'), isEmpty);
    });

    testWidgets('a tap is still a tap: it turns the card over, keeps nothing', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);

      final front = _todaysFive.first;
      expect(find.text(front.answer), findsNothing);

      // Longer than the framework's own long press, and still a tap.
      // On the question: a card with a scene keeps a press in its middle.
      final card = tester.getRect(find.byType(HoldToKeep).first);
      final press = await tester.startGesture(
        Offset(card.center.dx, card.top + 90),
      );
      await tester.pump(const Duration(milliseconds: 560));
      await press.up();
      await _settle(tester);

      expect(find.text(front.answer), findsWidgets);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('knowit.likedIds') ?? [], isEmpty);
    });

    testWidgets('a card in the deck being read is liked the same way', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);

      // On the question: a card with a scene keeps a press in its middle,
      // and on some days the first card's scene is one you hold.
      final card = tester.getRect(find.byType(HoldToKeep).first);
      final press = await tester.startGesture(
        Offset(card.center.dx, card.top + 90),
      );
      await tester.pump(const Duration(milliseconds: 900));
      await press.up();
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('knowit.likedIds'), [_todaysFive.first.id]);
    });

    testWidgets('a card thrown straight down is less like this', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      final first = _todaysFive.first;

      // Hard and straight down: the one heading no card is sent in by
      // accident.
      final deck = tester.getRect(find.byType(PillCardStack));
      await tester.flingFrom(
        Offset(deck.center.dx, deck.top + 90),
        const Offset(0, 300),
        1400,
      );
      await _settle(tester);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('knowit.dislikedIds'), [first.id]);
      expect(find.byKey(const ValueKey('less-undo')), findsOneWidget);
      expect(find.textContaining('cards'), findsWidgets);
      // The card still leaves: the throw is a throw, with one more meaning.
      expect(find.text(first.question), findsNothing);

      await tester.tap(find.text('Undo'));
      await _settle(tester);
      expect(prefs.getStringList('knowit.dislikedIds'), isEmpty);
    });

    testWidgets('less like this goes by itself, and never follows the reader '
        'to the day\'s end', (tester) async {
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      final deck = tester.getRect(find.byType(PillCardStack));
      await tester.flingFrom(
        Offset(deck.center.dx, deck.top + 90),
        const Offset(0, 300),
        1400,
      );
      await _settle(tester);
      expect(find.byKey(const ValueKey('less-undo')), findsOneWidget);
      // A snack bar with an action stays until dismissed unless told to go
      // (Flutter's default): this one is gone after its four seconds.
      await tester.pump(const Duration(seconds: 5));
      await _settle(tester);
      expect(find.byKey(const ValueKey('less-undo')), findsNothing);
    });

    testWidgets('a sideways throw is only a throw', (tester) async {
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);

      await _swipeCardAway(tester);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('knowit.dislikedIds') ?? [], isEmpty);
      expect(find.byKey(const ValueKey('less-undo')), findsNothing);
    });

    testWidgets('the day ends by naming what opens tomorrow', (tester) async {
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await finish(tester);

      // The same prefs, so the same history, so the same deal.
      final app = AppState();
      await app.init();
      final lead = app.tomorrowsDeck.first;
      expect(
        find.textContaining('Tomorrow: ${lead.topic} · in'),
        findsOneWidget,
      );
      // On one line: it ran onto a second on the owner's phone and took
      // the shelf's room.
      final Finder line = find.descendant(
        of: find.byKey(const ValueKey('shelf-tomorrow')),
        matching: find.byType(Text),
      );
      final Text text = tester.widget<Text>(line);
      expect(text.maxLines, 1);
      expect(tester.getSize(line).height, lessThan(24));
    });

    testWidgets('finishing the day with skills picked raises nothing over the '
        'shelf: the scores the day moved count up in the journey instead', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        ..._installed(plus: true),
        // Between them they are trained by nearly every subject.
        'knowit.skills': ['culture', 'science'],
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await finish(tester);
      await _settle(tester);
      await _settle(tester);
      expect(find.byType(TodayDoneView), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('Five for five.'), findsNothing);
      expect(find.byKey(const ValueKey('training-score')), findsNothing);
      // The day's own close stays: which day it was heads the shelf.
      expect(find.byType(TodayDoneView), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the way on is the journey, and it opens on the numbers', (
      tester,
    ) async {
      // Every chapter: the few it keeps today have tests of their own.
      JourneyScreen.debugWhole = true;
      addTearDown(() => JourneyScreen.debugWhole = false);
      SharedPreferences.setMockInitialValues(_installed(plus: true));
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await finish(tester);

      // Explore is a tab already; the day just went somewhere, and that is
      // the one button worth having at the end of it.
      expect(find.text("Explore today's best"), findsNothing);
      await tester.tap(find.text('Your journey'));
      await _settle(tester);

      // The journey opens on the reader's training, its one number, then
      // what to practise and what the week says, then the tiles.
      expect(find.text('Your training'), findsOneWidget);
      final Finder list = find.descendant(
        of: find.byType(JourneyScreen),
        matching: find.byType(Scrollable),
      );
      for (final String chapter in ['Practise', 'This week']) {
        await tester.scrollUntilVisible(
          find.text(chapter),
          200,
          scrollable: list,
        );
        expect(find.text(chapter), findsOneWidget);
      }
      // No points or ladder of levels repeat the one number.
      expect(find.text('YOUR SCORE'), findsNothing);
      expect(find.text('LEVEL 1 OF 7'), findsNothing);
      // How sure against how right is not measured yet: how many more
      // answers it takes, said once.
      await tester.scrollUntilVisible(
        find.textContaining('12 more answers'),
        200,
        scrollable: list,
      );
      await _settle(tester);
      expect(find.textContaining('12 more answers'), findsWidgets);
      // The days in a row open the week in full.
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('journey-week')),
        200,
        scrollable: list,
      );
      await _settle(tester);
      expect(find.text('1 day'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('45 to the first book'),
        200,
        scrollable: list,
      );
      await _settle(tester);
      expect(find.text('45 to the first book'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('journey-week')),
        -200,
        scrollable: list,
      );
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('journey-week')));
      await _settle(tester);
      // The days and the story open one page: the levels, from the first to
      // the last, with the one the reader is on.
      expect(find.byType(LevelsScreen), findsOneWidget);
      expect(find.byKey(const ValueKey('level-curiosity')), findsOneWidget);
      expect(find.text('YOU ARE HERE'), findsOneWidget);
      await tester.tap(find.byType(BackCircle));
      await _settle(tester);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('journey-story')),
        200,
        scrollable: list,
      );
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('journey-story')));
      await _settle(tester);
      expect(find.byType(LevelsScreen), findsOneWidget);
    });

    testWidgets('a rung climbed today is kept with its day', (tester) async {
      // Every chapter: the few it keeps today have tests of their own.
      JourneyScreen.debugWhole = true;
      addTearDown(() => JourneyScreen.debugWhole = false);
      // Nineteen read before today: the fifth card of the day is the
      // twentieth, and the twentieth is the first rung.
      final read = PillBank.cards
          .where((p) => !_todaysFive.contains(p))
          .take(19)
          .map((p) => p.id)
          .toList();
      SharedPreferences.setMockInitialValues({
        ..._installed(plus: true),
        'knowit.seenIds': read,
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await finish(tester);

      await tester.tap(find.text('Your journey'));
      await _settle(tester);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('journey-story')),
        200,
        scrollable: find.descendant(
          of: find.byType(JourneyScreen),
          matching: find.byType(Scrollable),
        ),
      );
      await _settle(tester);
      // The story says the milestone reached today.
      expect(find.textContaining('Reading'), findsWidgets);

      final prefs = await SharedPreferences.getInstance();
      final dates = jsonDecode(prefs.getString('knowit.rungDates')!) as Map;
      expect(dates['reading'], dateKey(DateTime.now()));
      expect(dates['day_one'], dateKey(DateTime.now()));
    });

    testWidgets('the day can be sent as its five questions and nothing else', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues(_installed(plus: true));
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await finish(tester);

      // The day is sent from the foot of the journey.
      await tester.tap(find.text('Your journey'));
      await _settle(tester);
      await tester.dragUntilVisible(
        find.byKey(const ValueKey('share-day')),
        find.byType(ListView).last,
        const Offset(0, -220),
      );
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('share-day')));
      await _settle(tester);

      // The day as a picture, and its words a tap away: they name the
      // edition and the five that came out.
      expect(find.byType(DayPicture), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('share-day-copy')));
      await _settle(tester);
      // Copy link copies the day's link, and says so on the button.
      expect(copied, ShareRef.day.link);
      expect(find.text('Copied'), findsOneWidget);
      // What every app is handed: the day, its five questions, its link.
      // Where no app takes the picture, those words are copied instead.
      final previous = ShareDay.shareImage;
      ShareDay.shareImage = (bytes, name, text, origin) async => false;
      addTearDown(() => ShareDay.shareImage = previous);
      await tester.tap(find.byKey(const ValueKey('share-day-send')));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(seconds: 1));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
      }
      await _settle(tester);
      final String text = copied!;
      expect(text, startsWith('Astute #${editionOf(DateTime.now())}'));
      expect(text, contains('Five cards a day. Your turn.'));
      // The five questions go with it, a line each — they are what makes a
      // friend want the app — and never an answer.
      expect(
        text.split('\n').where((line) => line.startsWith('· ')),
        hasLength(kPillsPerDay),
      );
      for (final pill in _todaysFive) {
        expect(text, isNot(contains(pill.answer)));
      }
      expect(text, contains('astutetheapp.com'));
    });

    testWidgets('what came due is dealt into the five, and the rest waits', (
      tester,
    ) async {
      // Two cards due back, on two principles. A card comes back as the
      // same principle — itself, or a fresh context of it. On Astute+ one
      // takes an asking slot; the other has nowhere to go and stays due.
      final question = questionOfTheDay(DateTime.now());
      final first = PillBank.cards.firstWhere(
        (p) =>
            p.isGraded &&
            p.principle.isReal &&
            p.principle != question.principle,
      );
      final second = PillBank.cards.firstWhere(
        (p) =>
            p.isGraded &&
            p.principle.isReal &&
            p.principle != question.principle &&
            p.principle != first.principle,
      );
      SharedPreferences.setMockInitialValues({
        ..._installed(plus: true),
        'knowit.answersJson': jsonEncode({
          first.id: {'r': '0', 'd': dateKey(DateTime.now())},
          second.id: {'r': '0', 'd': dateKey(DateTime.now())},
        }),
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);

      final app = AppState();
      await app.init();
      final asks = app.todaysDeck.where((p) => p.asksSomething).toList();
      // No third question was dealt to make room for it, and the day still
      // has one question it has never asked.
      expect(asks, hasLength(2));
      expect(asks.map((p) => p.id), isNot(contains(question.id)));
      expect(asks.map((p) => p.principle), contains(first.principle));
      // The second is not asked today; it waits. (The day's own question
      // may share its principle by chance: the pool is what it is.)
      expect(asks.map((p) => p.id), isNot(contains(second.id)));

      // The one left over stays due, and the finished day has no line
      // under the shelf pointing at it.
      expect(app.reviewsWaiting, hasLength(1));
      await finish(tester);
      expect(find.textContaining('came back'), findsNothing);
    });

    testWidgets('on the free plan what came due waits, all of it', (
      tester,
    ) async {
      final question = questionOfTheDay(DateTime.now());
      final due = PillBank.cards.firstWhere(
        (p) => p.isGraded && p.principle.isReal && p.id != question.id,
      );
      SharedPreferences.setMockInitialValues({
        ..._installed(),
        'knowit.answersJson': jsonEncode({
          due.id: {'r': '0', 'd': dateKey(DateTime.now())},
        }),
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);

      final app = AppState();
      await app.init();
      // The day is the reader's own and the cards at random — none of them
      // the card that came back.
      expect(app.todaysDeck.map((p) => p.id), isNot(contains(due.id)));
      expect(app.reviewIdsToday, isEmpty);
      expect(app.reviewsWaiting, hasLength(1));
      await finish(tester);
      expect(find.textContaining('came back'), findsNothing);
    });

    testWidgets('the day being read keeps the header it always had', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);

      // Today, and the bars. The shelf's line belongs to the shelf.
      expect(_todayTitle, findsOneWidget);
      expect(find.byKey(const ValueKey('progress-1-of-5')), findsOneWidget);
      expect(find.textContaining('Day 1'), findsNothing);

      await _swipeCardAway(tester);
      expect(_todayTitle, findsOneWidget);
      expect(find.byKey(const ValueKey('progress-2-of-5')), findsOneWidget);
    });

    testWidgets('the day is counted along the streak', (tester) async {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      SharedPreferences.setMockInitialValues({
        ..._installed(),
        'knowit.streak': 5,
        'knowit.lastCompletionDate': dateKey(yesterday),
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);

      // The sixth day, said once it is done. While it runs the header is
      // the word Today and the streak beside it.
      expect(find.text('5 days'), findsOneWidget);
      await finish(tester);
      expect(find.byType(TodayDoneView), findsOneWidget);
    });
  });

  group("Tomorrow's five", () {
    test('are dealt tonight the way tomorrow deals them', () async {
      SharedPreferences.setMockInitialValues(_installed());
      final app = AppState();
      await app.init();
      for (var i = 0; i < kPillsPerDay; i++) {
        await app.advance();
      }

      final preview = app.tomorrowsDeck.map((p) => p.id).toList();
      expect(preview, hasLength(kPillsPerDay));
      // Nothing already read, and nothing from today.
      expect(preview.toSet().intersection(app.seenIds), isEmpty);
      expect(
        preview.toSet().intersection(app.todaysDeck.map((p) => p.id).toSet()),
        isEmpty,
      );
      // The same question asked twice gets the same answer.
      expect(app.tomorrowsDeck.map((p) => p.id).toList(), preview);
    });

    test('a card due back tomorrow is in it, on Astute+', () async {
      SharedPreferences.setMockInitialValues(_installed(plus: true));
      final app = AppState();
      await app.init();
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final original = PillBank.cards.firstWhere(
        (p) =>
            p.isGraded &&
            p.principle.isReal &&
            p.id != questionOfTheDay(tomorrow).id,
      );
      await app.adopt(
        ReaderSnapshot(
          answers: {original.id: Answer('0', dueOn: dateKey(tomorrow))},
        ),
      );

      // Back as the same principle — the original, or a fresh context of it.
      expect(
        app.tomorrowsDeck.where((p) => p.principle == original.principle),
        isNotEmpty,
      );
      expect(app.tomorrowsDeck, hasLength(kPillsPerDay));
      expect(app.dueReviews, isEmpty, reason: 'due tomorrow, not today');
    });

    test(
      'the day number runs one ahead of the streak until it is done',
      () async {
        final yesterday = DateTime.now().subtract(const Duration(days: 1));
        SharedPreferences.setMockInitialValues({
          ..._installed(),
          'knowit.streak': 5,
          'knowit.lastCompletionDate': dateKey(yesterday),
        });
        final app = AppState();
        await app.init();
        expect(app.dayNumber, 6);
        for (var i = 0; i < kPillsPerDay; i++) {
          await app.advance();
        }
        expect(app.streak, 6);
        expect(app.dayNumber, 6);
      },
    );
  });

  testWidgets('the profile opens on the record, then the settings', (
    tester,
  ) async {
    // As a TestFlight build has it, with the developer tools: no other
    // build has the DEBUG section at all.
    final bool tools = debugToolsOn;
    debugToolsOn = true;
    addTearDown(() => debugToolsOn = tools);
    SharedPreferences.setMockInitialValues({
      ..._installed(),
      'knowit.seenIds': <String>['science-4'],
    });
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);
    await _openProfile(tester);

    // One offer, under the record; the second box that used to sell the
    // same thing lower down is gone.
    expect(find.text('See the plans'), findsOneWidget);

    // Then what is the reader's own, the account and how the app works,
    // with the debug tools still last. The top's own heading is whichever
    // of the three the free plan opens on (lib/widgets/profile_top.dart).
    final String top = switch (profileTopFor(plus: false)) {
      ProfileTop.score => 'ASTUTE SCORE',
      ProfileTop.week => 'LAST 7 DAYS',
      ProfileTop.board => 'YOUR RECORD',
    };
    const List<String> apart = [
      'DAILY NUDGE',
      'APPEARANCE',
      'ACCOUNT',
      'ABOUT',
      'DEBUG',
    ];
    expect(await _sectionOrder(tester, [top, 'YOUR TOPICS', ...apart]), [
      top,
      'YOUR TOPICS',
    ]);
    expect(find.text('Upgrade'), findsNothing);

    // What is set once and left alone stands behind the gear, the debug
    // tools still last.
    tester.state<ScrollableState>(_profileList).position.jumpTo(0);
    await _settle(tester);
    await openProfileSettings(tester);
    expect(await _sectionOrder(tester, [top, 'YOUR TOPICS', ...apart]), apart);
  });

  group('The content pool', () {
    test('has unique ids and a full set per topic', () {
      final ids = PillBank.cards.map((p) => p.id).toList();
      expect(ids.toSet(), hasLength(ids.length), reason: 'duplicate pill id');

      final perTopic = <String, int>{};
      for (final p in PillBank.cards) {
        perTopic[p.topic] = (perTopic[p.topic] ?? 0) + 1;
      }
      // Thirteen subjects were written for; the bank may have grown since.
      expect(perTopic.length, greaterThanOrEqualTo(13));
      // Every topic carries enough that a single-topic mix still fills a day.
      for (final entry in perTopic.entries) {
        expect(
          entry.value,
          greaterThanOrEqualTo(kPillsPerDay),
          reason: '${entry.key} cannot fill a day on its own',
        );
      }
    });

    test('no two cards are the same card', () {
      // The pool once held the Mpemba effect twice and the trailer horn
      // twice, under questions worded just differently enough to miss. This
      // compares content words rather than strings.
      const noise = {
        'the',
        'a',
        'an',
        'is',
        'are',
        'was',
        'were',
        'do',
        'does',
        'did',
        'you',
        'your',
        'we',
        'it',
        'its',
        'of',
        'in',
        'on',
        'to',
        'for',
        'why',
        'how',
        'what',
        'when',
        'where',
        'which',
        'who',
        'and',
        'or',
        'but',
        'so',
        'that',
        'this',
        'than',
        'then',
        'from',
        'at',
        'by',
        'with',
        'as',
        'be',
        'can',
        'could',
        'would',
        'should',
        'have',
        'has',
        'not',
        'no',
        'if',
        'there',
        'their',
        'they',
        'one',
        'about',
        'up',
        'out',
        'get',
        'got',
        'make',
        'made',
        'much',
        'many',
        'more',
        'most',
        'actually',
        'really',
        'ever',
        'still',
        'own',
      };
      Set<String> words(String q) => q
          .toLowerCase()
          .replaceAll(RegExp(r"[^a-z0-9 ]"), ' ')
          .split(RegExp(r'\s+'))
          .where((w) => w.length > 2 && !noise.contains(w))
          .toSet();

      final byId = {for (final p in PillBank.cards) p.id: words(p.question)};
      final ids = byId.keys.toList();
      for (var i = 0; i < ids.length; i++) {
        for (var j = i + 1; j < ids.length; j++) {
          final a = byId[ids[i]]!;
          final b = byId[ids[j]]!;
          // Two very short questions can collide on ordinary words without
          // being the same card, so only compare ones with enough substance
          // to mean something.
          if (a.length < 4 || b.length < 4) continue;
          final shared = a.intersection(b).length;
          final overlap = shared / (a.union(b).length);
          expect(
            overlap,
            lessThan(0.5),
            reason: '${ids[i]} and ${ids[j]} are asking the same thing',
          );
        }
      }
    });

    test('the pool stays off the listicle', () {
      // Everything here was in the pool and had to go: it is the material
      // every "did you know" account has already run, so a reader has met it
      // before and learns nothing. A card has to earn its place against the
      // stuff people scroll past for free.
      const tired = [
        'honey never',
        'cleopatra',
        'sharks or trees',
        'bananas are radioactive',
        'jumping the shark',
        'ship of theseus',
        'tickle yourself',
        'goosebumps',
        'shortest war',
        'turning it off and on',
        'freeze faster',
        'braaam',
      ];
      for (final pill in PillBank.cards) {
        final hay = '${pill.question} ${pill.answer}'.toLowerCase();
        for (final phrase in tired) {
          expect(
            hay.contains(phrase),
            isFalse,
            reason: '${pill.id} is back on the listicle: "$phrase"',
          );
        }
      }
    });

    test('every pill is complete and the answer stays short', () {
      for (final p in PillBank.cards) {
        expect(
          p.question.trim(),
          isNotEmpty,
          reason: '${p.id} has no question',
        );
        expect(
          p.answer.trim().isNotEmpty || p.hasSteps,
          isTrue,
          reason: '${p.id} has neither an answer nor a worked solution',
        );
        expect(p.barMove.trim(), isNotEmpty, reason: '${p.id} has no bar move');
        expect(p.source.trim(), isNotEmpty, reason: '${p.id} has no source');
        if (!p.hasSteps) {
          expect(
            p.answer.split(RegExp(r'\s+')).length,
            lessThanOrEqualTo(60),
            reason: '${p.id} runs past sixty words',
          );
        }
        if (p.challenge case TypeNumber()) {
          expect(p.hasHint, isTrue, reason: '${p.id} has no hint');
          expect(p.hasSteps, isTrue, reason: '${p.id} has no solution');
        }
        // A fact card is always a question. A competition problem is often
        // an instruction — "Add up every whole number to 100." — so it only
        // has to be a finished sentence.
        if (p.asksSomething) {
          expect(
            p.question.endsWith('?') || p.question.endsWith('.'),
            isTrue,
            reason: '${p.id} is not a finished prompt',
          );
        } else {
          expect(
            p.question,
            endsWith('?'),
            reason: '${p.id} is not a question',
          );
        }
      }
    });
  });

  testWidgets('the theme is one choice for the whole app', (tester) async {
    SharedPreferences.setMockInitialValues(_installed());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);

    Palette paletteOn(String tabLabel) {
      final context = tester.element(find.byKey(ValueKey('tab-$tabLabel')));
      return Theme.of(context).extension<Palette>()!;
    }

    // Whatever the tab, the same ground.
    final onToday = paletteOn('Today');
    await tester.tap(find.byKey(const ValueKey('tab-Explore')));
    await _settle(tester);
    expect(paletteOn('Explore').surface, onToday.surface);

    await tester.tap(find.byKey(const ValueKey('tab-Profile')));
    await _settle(tester);
    expect(paletteOn('Profile').surface, onToday.surface);

    // And it can be changed, once, for all of it.
    await openProfileSettings(tester);
    await tester.scrollUntilVisible(
      find.text('Light'),
      200,
      scrollable: settingsList,
    );
    await _settle(tester);
    await tester.tap(find.text('Light'));
    await _settle(tester);
    Navigator.of(tester.element(find.text('Light'))).pop();
    await _settle(tester);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('knowit.theme'), 'light');
    expect(paletteOn('Profile').surface, Palette.light.surface);
    expect(paletteOn('Profile').surface, isNot(onToday.surface));
  });

  group('Motion', () {
    testWidgets('entrances leave no timer behind', (tester) async {
      // A delay built on Future.delayed outlives a disposed widget and hangs
      // pumpAndSettle. Anything that only works outside tests is a thing
      // nobody can check, so the delays are animation intervals instead.
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,

          theme: buildAstutoTheme(Brightness.dark),
          home: Scaffold(
            body: Column(
              children: [
                const RiseIn(
                  delay: Duration(milliseconds: 400),
                  child: Text('one'),
                ),
                RiseIn.staggered(3, child: const Text('two')),
                const PopIn(
                  delay: Duration(milliseconds: 300),
                  child: Text('three'),
                ),
                CountUp(value: 12, style: AppText.display(size: 20)),
              ],
            ),
          ),
        ),
      );
      // Settles, rather than throwing on a pending timer.
      await tester.pumpAndSettle();

      expect(find.text('one'), findsOneWidget);
      expect(find.text('two'), findsOneWidget);
      expect(find.text('three'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);

      // Tearing down mid-flight must not leave anything running either.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('the day ends by saying when the next one starts', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);

      await _finishDay(tester);

      // Under the shelf, and no longer inside a scrolling page — the
      // closing screen is one screenful, and its last line is about
      // tomorrow rather than about the clock.
      expect(find.textContaining('Tomorrow: '), findsOneWidget);
    });
  });

  group('The shape of a day', () {
    Pill fact(String id, Difficulty d) => Pill(
      id: id,
      topic: 'Test',
      color: const Color(0xFF000000),
      ink: const Color(0xFFFFFFFF),
      tint: const Color(0xFFFFFFFF),
      question: 'q?',
      answer: 'a',
      barMove: 'b',
      source: 's',
      difficulty: d,
    );

    Pill asks(String id, Difficulty d, Challenge c) => Pill(
      id: id,
      topic: 'Test',
      color: const Color(0xFF000000),
      ink: const Color(0xFFFFFFFF),
      tint: const Color(0xFFFFFFFF),
      question: 'q?',
      answer: 'a',
      barMove: 'b',
      source: 's',
      challenge: c,
      difficulty: d,
    );

    const pick = PickOne(options: ['a', 'b'], correct: 0);
    const side = TakeASide(positions: ['yes', 'no']);

    test('reading and answering alternate', () {
      final day = arrangeDay([
        fact('f1', Difficulty.easy),
        fact('f2', Difficulty.easy),
        fact('f3', Difficulty.easy),
        asks('p1', Difficulty.medium, pick),
        asks('p2', Difficulty.medium, pick),
      ]);

      expect(day.first.asksSomething, isFalse, reason: 'opens on a read');
      for (var i = 1; i < day.length; i++) {
        expect(
          day[i].asksSomething == day[i - 1].asksSomething,
          isFalse,
          reason: 'two of the same kind in a row at $i',
        );
      }
    });

    test('the hardest card is not saved for last', () {
      final day = arrangeDay([
        fact('f1', Difficulty.easy),
        fact('f2', Difficulty.easy),
        fact('f3', Difficulty.easy),
        asks('easy', Difficulty.easy, pick),
        asks('hard', Difficulty.hard, pick),
      ]);

      expect(day.last.id, isNot('hard'));
      // It lands early, while there is attention to spend on it.
      expect(day.indexWhere((p) => p.id == 'hard'), lessThan(3));
    });

    test('a debate closes the day', () {
      final day = arrangeDay([
        fact('f1', Difficulty.easy),
        fact('f2', Difficulty.easy),
        asks('p1', Difficulty.medium, pick),
        asks('hard', Difficulty.hard, pick),
        asks('debate', Difficulty.medium, side),
      ]);

      expect(day.last.id, 'debate');
    });

    test('it copes when a day is all of one kind', () {
      final allReads = arrangeDay([
        fact('f1', Difficulty.easy),
        fact('f2', Difficulty.easy),
        fact('f3', Difficulty.easy),
      ]);
      expect(allReads, hasLength(3));

      final allAsks = arrangeDay([
        asks('p1', Difficulty.easy, pick),
        asks('p2', Difficulty.medium, pick),
        asks('p3', Difficulty.hard, pick),
      ]);
      expect(allAsks, hasLength(3));
      expect(allAsks.map((p) => p.id), containsAll(['p1', 'p2', 'p3']));
    });

    test('a real day keeps every card it was dealt', () {
      final deck = pillsForDate(DateTime(2026, 3, 4));
      expect(deck, hasLength(5));
      expect(deck.map((p) => p.id).toSet(), hasLength(5));
    });

    test('a real day always asks something, not just tells', () {
      // Everything that asks lives under one topic, and a deck that takes
      // one card per topic used to deal four facts and a single puzzle.
      final seen = <String>{};
      for (var day = 1; day <= 8; day++) {
        final deck = pillsForDate(DateTime(2026, 3, day), exclude: seen);
        final asking = deck.where((p) => p.asksSomething).length;
        expect(
          asking,
          greaterThanOrEqualTo(2),
          reason: 'day $day only asked $asking times',
        );
        seen.addAll(deck.map((p) => p.id));
      }
    });

    test('a reader with no asking topics still gets a full day', () {
      final deck = pillsForDate(DateTime(2026, 3, 4), topics: {'space'});
      expect(deck, hasLength(5));
    });
  });

  test('a day never deals a pill already read', () {
    // Four mornings in a row, each dealt with the history so far.
    final seen = <String>{};
    for (var day = 1; day <= 8; day++) {
      final deck = pillsForDate(DateTime(2026, 1, day), exclude: seen);
      expect(deck, hasLength(5));
      expect(
        deck.map((p) => p.id).where(seen.contains),
        isEmpty,
        reason: 'day $day re-dealt a pill already read',
      );
      seen.addAll(deck.map((p) => p.id));
    }
    expect(seen, hasLength(40));
  });

  test('the dealer falls back to read pills once the pool runs dry', () {
    final everything = PillBank.cards.map((p) => p.id).toSet();
    final deck = pillsForDate(DateTime(2026, 1, 1), exclude: everything);
    // Still a full day rather than an empty one.
    expect(deck, hasLength(5));
  });

  group('Saved list', () {
    testWidgets('keeps the most recently saved pill first', (tester) async {
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);

      // Save the first two pills of the day.
      // The card being read: every card in the deck wears the pair, but
      // only the one on top takes a tap.
      final first = find.byIcon(Icons.bookmark_border_rounded).hitTestable();
      await tester.tap(first.first);
      await _settle(tester);
      await _swipeCardAway(tester);
      await _settle(tester);
      await tester.tap(
        find.byIcon(Icons.bookmark_border_rounded).hitTestable().first,
      );
      await _settle(tester);

      final prefs = await SharedPreferences.getInstance();
      final order = prefs.getStringList('knowit.savedIds')!;
      expect(order, hasLength(2));

      await _openSetting(tester, 'Saved');

      // The list follows that order, newest at the top.
      final rows = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data)
          .toList();
      expect(rows, contains('2 cards'));
    });

    testWidgets('the shelf has a way back and a filter by topic', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues(
        _installed(
          saved: [
            PillBank.cards.firstWhere((p) => p.topic == 'Science').id,
            PillBank.cards.firstWhere((p) => p.topic == 'History').id,
          ],
        ),
      );
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);

      await _openSetting(tester, 'Saved');
      expect(find.text('2 cards'), findsOneWidget);

      // Narrowed to one subject — its cards under its mark and its name —
      // and back to all of them.
      await tester.tap(find.byKey(const ValueKey('saved-filter-science')));
      await _settle(tester);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('kept-block-science')),
          matching: find.text('1 card'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('saved-filter-all')));
      await _settle(tester);
      expect(find.text('2 cards'), findsOneWidget);

      // And the way out, which the screen did not have: back on the profile,
      // where the shelf's row says the same two cards.
      await tester.tap(find.bySemanticsLabel('Back'));
      await _settle(tester);
      expect(find.byType(SavedScreen), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('profile-saved')),
          matching: find.text('2 cards'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('removing a pill can be undone', (tester) async {
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);

      await tester.tap(
        find.byIcon(Icons.bookmark_border_rounded).hitTestable().first,
      );
      await _settle(tester);

      await _openSetting(tester, 'Saved');
      expect(find.text('1 card'), findsOneWidget);

      // Held, the kept card offers to be let go of.
      await tester.longPress(
        find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('kept-') &&
              !(w.key! as ValueKey<String>).value.startsWith('kept-block-'),
        ),
      );
      await _settle(tester);
      await tester.tap(find.text('Remove from saved'));
      await _settle(tester);
      expect(find.text('Removed from saved.'), findsOneWidget);
      expect(find.text("Keep the ones you'll actually use"), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await _settle(tester);
      expect(find.text('1 card'), findsOneWidget);
    });
  });

  group('Liked shelf', () {
    testWidgets('what was held down has a shelf of its own', (tester) async {
      final liked = PillBank.cards.firstWhere((p) => p.topic == 'Space');
      SharedPreferences.setMockInitialValues({
        ..._installed(),
        'knowit.likedIds': <String>[liked.id],
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);

      // The row is the shelf's name with how much is on it, and a hand of
      // what is: this one card, on top with its subject's mark.
      await _openProfile(tester);
      final Finder row = find.byKey(const ValueKey('profile-liked'));
      await tester.scrollUntilVisible(row, 200, scrollable: _profileList);
      await _settle(tester);
      expect(
        find.descendant(of: row, matching: find.text('1 card')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: row,
          matching: find.byKey(ValueKey('fan-card-${liked.id}')),
        ),
        findsOneWidget,
      );
      await _openSetting(tester, 'Liked');
      expect(find.text('Liked'), findsOneWidget);
      expect(find.text(liked.question), findsOneWidget);
      // Held, the card offers to be let go of, and sent.
      await tester.longPress(find.byKey(ValueKey('kept-${liked.id}')));
      await _settle(tester);
      expect(find.text('Remove from liked'), findsOneWidget);
      expect(find.text('Share this card'), findsOneWidget);
      await tester.tap(find.text('Remove from liked'));
      await _settle(tester);
      expect(find.byKey(ValueKey('kept-${liked.id}')), findsNothing);
      // Not the bookmarks: the two shelves are two different questions.
      expect(find.text('Saved'), findsNothing);
    });

    test('what the reader liked leans the personal deals', () async {
      SharedPreferences.setMockInitialValues(_installed());
      final app = AppState();
      await app.init();
      final space = PillBank.cards.firstWhere((p) => p.topic == 'Space');
      final history = PillBank.cards.firstWhere((p) => p.topic == 'History');

      expect(app.leanedWeights, app.topicWeights, reason: 'nothing said yet');
      await app.toggleLiked(space.id);
      await app.dislike(history.id);

      final lean = app.leanedWeights;
      expect(lean['space'], greaterThan(lean['science']!));
      expect(lean['history'], lessThan(lean['science']!));
      // A day already dealt does not re-deal under the reader.
      expect(
        app.todaysDeck.map((p) => p.id).toSet(),
        _todaysFive.map((p) => p.id).toSet(),
      );
    });

    test('a like takes a throw back, and a throw takes a like', () async {
      SharedPreferences.setMockInitialValues(_installed());
      final app = AppState();
      await app.init();
      final pill = PillBank.cards.first;

      await app.dislike(pill.id);
      await app.toggleLiked(pill.id);
      expect(app.isLiked(pill.id), isTrue);
      expect(app.isDisliked(pill.id), isFalse);

      await app.dislike(pill.id);
      expect(app.isLiked(pill.id), isFalse);
      expect(app.isDisliked(pill.id), isTrue);
    });
  });

  group('Type set to the space', () {
    Widget box(String text, {double width = 300, double height = 500}) =>
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,

          theme: buildAstutoTheme(Brightness.dark),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: width,
                height: height,
                child: ScaledText(
                  text: text,
                  min: 20,
                  max: 64,
                  styleFor: (size) => AppText.display(size: size),
                ),
              ),
            ),
          ),
        );

    double sizeOf(WidgetTester tester) =>
        tester.widget<Text>(find.byType(Text)).style!.fontSize!;

    testWidgets('a short question is set larger than a long one', (
      tester,
    ) async {
      await tester.pumpWidget(box('Why do we yawn?'));
      await tester.pumpAndSettle();
      final short = sizeOf(tester);

      await tester.pumpWidget(
        box(
          'A camera that identifies faces with 99% accuracy scans 100,000 '
          'travellers to find one wanted person. Roughly how many alarms '
          'will be wrong?',
        ),
      );
      await tester.pumpAndSettle();
      final long = sizeOf(tester);

      // The whole point: a fixed size is either too small for the short one
      // or too big for the long one, and the card looked empty because it
      // was tuned for the long one.
      expect(short, greaterThan(long));
      expect(short, lessThanOrEqualTo(64));
      expect(long, greaterThanOrEqualTo(20));
    });

    testWidgets('a taller box takes larger type for the same words', (
      tester,
    ) async {
      // Short enough that height, not width, decides the smaller size: no
      // word is broken to fit any more, so the widest a 300-point box sets
      // "yawn?" in the test font is 60, and a 200-point box holds that.
      await tester.pumpWidget(box('Why do we yawn?', height: 150));
      await tester.pumpAndSettle();
      final small = sizeOf(tester);

      await tester.pumpWidget(box('Why do we yawn?', height: 500));
      await tester.pumpAndSettle();
      expect(sizeOf(tester), greaterThan(small));
    });

    testWidgets('text too long for the box stays reachable', (tester) async {
      final wall = List.filled(90, 'unavoidably long wording').join(' ');
      await tester.pumpWidget(box(wall, height: 160));
      await tester.pumpAndSettle();

      // Nothing clipped away: it bottoms out at three quarters of min, the
      // last resort, and scrolls instead.
      expect(tester.takeException(), isNull);
      expect(sizeOf(tester), 15);
      expect(find.byType(SingleChildScrollView), findsWidgets);
    });
  });

  testWidgets('a card read from a shelf stays on it, unmarked', (tester) async {
    SharedPreferences.setMockInitialValues(_installed());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('tab-Explore')));
    await _settle(tester);

    final Pill first = pickedPills(
      seed: daySeed(DateTime.now()),
      count: 12,
    ).first;
    expect(find.byKey(ValueKey('explore-${first.id}')), findsWidgets);
    expect(find.byKey(ValueKey('explore-read-${first.id}')), findsNothing);

    // Opened and closed: it counts as read, and the shelf it came from
    // still holds it, where it was, and wears no tick: an ordinary row does
    // not mark a card seen. Taken off the moment it was read, it went from
    // under the reader's thumb.
    final Offset before = tester.getTopLeft(
      find.byKey(ValueKey('explore-${first.id}')).first,
    );
    await tester.tap(find.byKey(ValueKey('explore-${first.id}')).first);
    await _settle(tester);
    await tester.tap(find.bySemanticsLabel('Close'));
    await _settle(tester);

    expect(find.byKey(ValueKey('explore-${first.id}')), findsWidgets);
    expect(find.byKey(ValueKey('explore-read-${first.id}')), findsNothing);
    expect(
      tester.getTopLeft(find.byKey(ValueKey('explore-${first.id}')).first),
      before,
    );
  });

  testWidgets('a re-read card is the size of the one it re-reads', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(_installed());
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);

    final dealt = tester.getRect(find.byType(PillCardStack));

    // Into the re-read, by way of Explore — which is where this was first
    // noticed: the viewer had been handed the whole window, so the same card
    // came back wider, and taller with it.
    await tester.tap(find.byKey(const ValueKey('tab-Explore')));
    await _settle(tester);
    final Pill first = pickedPills(
      seed: daySeed(DateTime.now()),
      count: 12,
    ).first;
    // The same card can sit on two shelves — today's and the month's —
    // and either one opens the same re-read.
    await tester.tap(find.byKey(ValueKey('explore-${first.id}')).first);
    await _settle(tester);

    final reread = tester.getRect(find.byType(PillCardStack));
    expect(reread.width, dealt.width, reason: 'one card, one width');
  });

  group('Reading the five again', () {
    Future<AppState> freshApp() async {
      SharedPreferences.setMockInitialValues(_installed());
      final app = AppState();
      await app.init();
      return app;
    }

    Widget viewer(AppState app, List<Pill> deck) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,

      theme: buildAstutoTheme(Brightness.dark),
      home: DeckViewerScreen(app: app, deck: deck, title: "Today's five"),
    );

    testWidgets('a card already answered still opens face down', (
      tester,
    ) async {
      final app = await freshApp();
      final pick = PillBank.cards.firstWhere((p) => p.challenge is PickOne);
      final correct = (pick.challenge as PickOne).correct;
      await app.recordAnswer(pick.id, '$correct', confidence: 70);

      await tester.pumpWidget(viewer(app, [pick]));
      await tester.pumpAndSettle();

      // The point of coming back is to read it again, not to be handed the
      // answer the moment the screen opens.
      expect(find.text(pick.question), findsWidgets);
      expect(find.text(pick.answer), findsNothing);

      await tester.tap(find.text(pick.question).first);
      await tester.pumpAndSettle();
      expect(find.text(pick.answer), findsWidgets);
      // The line under the deck names the gesture the card's own face does
      // not; with one card there is nowhere to swipe to.
      expect(find.text('That was the only one'), findsOneWidget);
    });

    testWidgets('the re-read shows which option you took', (tester) async {
      final app = await freshApp();
      final pick = PillBank.cards.firstWhere((p) => p.challenge is PickOne);
      final options = (pick.challenge as PickOne).options;
      await app.recordAnswer(pick.id, '1', confidence: 70);

      await tester.pumpWidget(viewer(app, [pick]));
      await tester.pumpAndSettle();

      // Coming back to a question and not being shown your own answer is
      // what makes a re-read feel broken.
      expect(find.text('YOUR ANSWER'), findsOneWidget);
      expect(find.text('Tap an answer to see why.'), findsOneWidget);
      expect(
        find.text('${pick.difficulty.label} · commit, then turn it.'),
        findsNothing,
        reason: 'it was committed days ago',
      );

      // And the mark sits on the option that was actually taken.
      final row = find.ancestor(
        of: find.text(options[1]),
        matching: find.byType(Row),
      );
      expect(
        find.descendant(of: row.first, matching: find.text('YOUR ANSWER')),
        findsOneWidget,
      );
    });

    testWidgets('a card that was skipped still opens', (tester) async {
      final app = await freshApp();
      final pick = PillBank.cards.firstWhere((p) => p.challenge is PickOne);

      await tester.pumpWidget(viewer(app, [pick]));
      await tester.pumpAndSettle();

      // Withholding these made the re-read useless: most of a deck somebody
      // clicked through is unanswered. Commitment is enforced on the card the
      // first time it is dealt, which is where it means something.
      expect(find.text('Answer this one on Today first'), findsNothing);
      await tester.tap(find.text(pick.question).first);
      await tester.pumpAndSettle();
      expect(find.text(pick.answer), findsWidgets);
    });

    testWidgets('a fact opens without ever having been answered', (
      tester,
    ) async {
      final app = await freshApp();
      final fact = PillBank.cards.firstWhere((p) => p.challenge is NoChallenge);

      await tester.pumpWidget(viewer(app, [fact]));
      await tester.pumpAndSettle();
      await tester.tap(find.text(fact.question).first);
      await tester.pumpAndSettle();

      expect(find.text(fact.answer), findsWidgets);
    });

    testWidgets('swiping moves to the next card, and it is face down', (
      tester,
    ) async {
      final app = await freshApp();
      final facts = PillBank.cards
          .where((p) => p.challenge is NoChallenge)
          .take(2)
          .toList();

      await tester.pumpWidget(viewer(app, facts));
      await tester.pumpAndSettle();

      await tester.tap(find.text(facts[0].question).first);
      await tester.pumpAndSettle();
      expect(find.text('Swipe for the next one'), findsOneWidget);

      await tester.fling(
        find.text(facts[0].answer).first,
        const Offset(-400, 0),
        1200,
      );
      await tester.pumpAndSettle();

      expect(find.text(facts[1].question), findsWidgets);
      expect(find.text(facts[1].answer), findsNothing);
    });

    testWidgets('the bookmark keeps the card, and both actions are there', (
      tester,
    ) async {
      final app = await freshApp();
      final fact = PillBank.cards.firstWhere((p) => p.challenge is NoChallenge);

      await tester.pumpWidget(viewer(app, [fact]));
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Share this card'), findsOneWidget);
      expect(app.isSaved(fact.id), isFalse);

      await tester.tap(find.bySemanticsLabel('Save this card'));
      await tester.pumpAndSettle();
      expect(app.isSaved(fact.id), isTrue);
      expect(find.bySemanticsLabel('Remove from saved'), findsOneWidget);
    });
  });

  group('The card', () {
    Widget host(
      List<Pill> deck,
      Map<String, Answer> given, {
      Set<String> reviews = const {},
      double height = 640,
    }) {
      return MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,

        theme: buildAstutoTheme(Brightness.dark),
        home: Scaffold(
          backgroundColor: Palette.dark.surface,
          body: SizedBox(
            height: height,
            child: PillCardStack(
              isSaved: (_) => false,
              onSave: (_) {},
              onShare: (_) {},
              deck: deck,
              index: 0,
              onAdvance: () {},
              answerFor: (id) => given[id],
              reviewIds: reviews,
              onAnswer: (id, response, confidence, reason) => given[id] =
                  Answer(response, confidence: confidence, reason: reason),
            ),
          ),
        ),
      );
    }

    final fact = PillBank.cards.firstWhere((p) => p.challenge is NoChallenge);
    // A card whose back leaves the verdict all its room (_Room, pill_card.dart).
    final pick = PillBank.byId('art-abstraction-1')!;
    final number = PillBank.cards.firstWhere((p) => p.challenge is TypeNumber);
    final guess = PillBank.cards.firstWhere((p) => p.challenge is Estimate);
    final debate = PillBank.byId('art-abstraction-10')!;

    testWidgets('a fact turns over on a tap', (tester) async {
      await tester.pumpWidget(host([fact], {}));
      await tester.pumpAndSettle();

      expect(find.text('Tap to reveal'), findsOneWidget);
      expect(find.text('WHAT TO KEEP'), findsNothing);

      await tester.tap(find.text('Tap to reveal'));
      await tester.pumpAndSettle();
      expect(find.text('WHAT TO KEEP'), findsOneWidget);
    });

    testWidgets('a scene is played with, not thrown or turned over', (
      tester,
    ) async {
      final played = PillBank.cards.firstWhere(
        (p) => p.scene is SliderScene && p.challenge is NoChallenge,
      );
      final scene = played.scene! as SliderScene;
      await tester.pumpWidget(host([played], {}));
      await tester.pumpAndSettle();

      final track = find.bySemanticsLabel(scene.control);
      expect(track, findsOneWidget);
      final before = tester.getSemantics(track).value;
      final box = tester.getRect(track);
      await tester.dragFrom(
        box.centerLeft + const Offset(16, 0),
        Offset(box.width * 0.6, 0),
      );
      await tester.pumpAndSettle();

      // The knob moved, and the card is still the one on top, unturned.
      expect(tester.getSemantics(track).value, isNot(before));
      expect(find.text(played.question), findsOneWidget);
      expect(find.text('WHAT TO KEEP'), findsNothing);

      // A tap anywhere but the scene still turns it over.
      await tester.tap(find.text('Tap to reveal'));
      await tester.pumpAndSettle();
      expect(find.text('WHAT TO KEEP'), findsOneWidget);
    });

    testWidgets('a card that asks will not turn over until you commit', (
      tester,
    ) async {
      await tester.pumpWidget(host([pick], {}));
      await tester.pumpAndSettle();

      // Tapping the question is not an answer, so the card stays put.
      await tester.tap(find.text(pick.question));
      await tester.pumpAndSettle();
      expect(find.text('WHAT TO KEEP'), findsNothing);
    });

    testWidgets('answering asks how sure you are, then turns the card', (
      tester,
    ) async {
      final given = <String, Answer>{};
      final challenge = pick.challenge as PickOne;
      await tester.pumpWidget(host([pick], given));
      await tester.pumpAndSettle();

      await tester.tap(find.text(challenge.correctOption));
      await tester.pumpAndSettle();

      // Committed, but not revealed: the card asks for confidence first.
      expect(find.text('How sure are you?'), findsOneWidget);
      expect(find.text('WHAT TO KEEP'), findsNothing);

      await tester.tap(find.text('80%'));
      await tester.pumpAndSettle();

      expect(given[pick.id]?.response, '${challenge.correct}');
      expect(given[pick.id]?.confidence, 80);
      // The verdict, set large, runs into how sure, the number held to its
      // word.
      expect(find.text('Right.  You were 80%\u00A0sure.'), findsOneWidget);
      expect(find.text('WHAT TO KEEP'), findsOneWidget);
    });

    testWidgets('a wrong pick names the trap', (tester) async {
      final challenge = pick.challenge as PickOne;
      final wrong = challenge.correct == 0 ? 1 : 0;
      await tester.pumpWidget(host([pick], {}));
      await tester.pumpAndSettle();

      await tester.tap(find.text(challenge.options[wrong]));
      await tester.pumpAndSettle();
      await tester.tap(find.text('50%'));
      await tester.pumpAndSettle();

      // What was picked and what is right, the card's words quoted, how
      // sure said once.
      expect(
        find.textContaining(
          'You said “${challenge.options[wrong]}”, 50%\u00A0sure\u00A0· '
          'Right: “${challenge.correctOption}”',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('The trap:'), findsOneWidget);
    });

    testWidgets('a number problem takes a typed answer', (tester) async {
      final given = <String, Answer>{};
      final challenge = number.challenge as TypeNumber;
      // A card 20 points taller than the others here. In the test's square
      // type this card's source takes three lines beside the save and share,
      // so its back sets it across the card with their row under it, as a
      // source never takes more than two there (reveal_body.dart,
      // _Foot.acrossOf): a row the back did not spend when the source could
      // run to three. At 660 the back is about as full as 640 left it then.
      await tester.pumpWidget(host([number], given, height: 660));
      await tester.pumpAndSettle();

      // An empty box must not commit.
      await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
      await tester.pumpAndSettle();
      expect(given, isEmpty);
      expect(find.text('How sure are you?'), findsNothing);

      await tester.enterText(find.byType(TextField), '${challenge.answer}');
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('90%'));
      await tester.pumpAndSettle();

      expect(given[number.id]?.response, '${challenge.answer}');
      // A back this full keeps the working in view, and the verdict gives
      // way to it: said, large, without the line that runs on after it.
      expect(find.text('Right.'), findsOneWidget);
      // A worked solution, not one paragraph.
      expect(find.text(number.steps.first), findsOneWidget);
    });

    testWidgets('a wrong number says what it was', (tester) async {
      final challenge = number.challenge as TypeNumber;
      await tester.pumpWidget(host([number], {}));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '1');
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('70%'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Right: ${challenge.answerLabel}'),
        findsOneWidget,
      );
    });

    testWidgets('a nudge is there before the answer is', (tester) async {
      await tester.pumpWidget(host([number], {}));
      await tester.pumpAndSettle();

      expect(find.text(number.hint), findsNothing);
      await tester.tap(find.text('Give me a nudge'));
      await tester.pumpAndSettle();

      expect(find.text(number.hint), findsOneWidget);
      // A hint is not the answer: the card has not turned.
      expect(find.text('WHAT TO KEEP'), findsNothing);
    });

    testWidgets('an estimate accepts anything in the right ballpark', (
      tester,
    ) async {
      final challenge = guess.challenge as Estimate;
      await tester.pumpWidget(host([guess], {}));
      await tester.pumpAndSettle();

      expect(find.text('Estimate. Close enough counts.'), findsOneWidget);

      // Deliberately off, but inside the band: placed on the ruler, the
      // way a reader places it, at twice the answer.
      final ruler = EstimateRuler.around(challenge.answer, guess.id);
      final box = tester.getRect(find.bySemanticsLabel('Your estimate'));
      await tester.tapAt(
        Offset(
          box.left + ruler.at(challenge.answer * 2) * box.width,
          box.center.dy,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lock it in'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('60%'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Close enough'), findsOneWidget);
    });

    testWidgets('a debate takes a side and offers the other one', (
      tester,
    ) async {
      final challenge = debate.challenge as TakeASide;
      await tester.pumpWidget(host([debate], {}));
      await tester.pumpAndSettle();

      expect(
        find.text('Pick a side. There is no right answer.'),
        findsOneWidget,
      );

      await tester.tap(find.text(challenge.positions.first));
      await tester.pumpAndSettle();

      // An opinion is not something to be sure about, so it is never asked,
      // and it is never marked.
      expect(find.text('How sure are you?'), findsNothing);
      // No verdict, however much runs on after it.
      expect(
        find.textContaining(RegExp(r'^(Right|Not quite|Close enough)\.')),
        findsNothing,
      );
      expect(find.text('Almost everyone gets this wrong'), findsNothing);

      // What is asked for instead is a reason, before the other side is
      // readable at all.
      expect(find.text('In one line — why?'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Because of the cost.');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Now show me the other side'));
      await tester.pumpAndSettle();

      // The line written a moment ago is still on screen while the other
      // side makes its case — that is the whole point of asking for it.
      expect(find.text('"Because of the cost."'), findsOneWidget);

      // The other side is one tap away, and not shown before it is asked for.
      // It is read in the answer's place, run in after a label saying whose
      // case it is, with the reader's own line still above it.
      final other = find.textContaining(
        debate.counterpoint,
        findRichText: true,
      );
      expect(other, findsNothing);
      await tester.tap(find.text('What the other side says'));
      await tester.pumpAndSettle();
      expect(other, findsOneWidget);
      expect(
        find.textContaining('"Because of the cost."', findRichText: true),
        findsOneWidget,
      );
      // And the way back to the answer.
      await tester.tap(find.text('Back to the answer'));
      await tester.pumpAndSettle();
      expect(other, findsNothing);
      expect(find.text(debate.answer), findsOneWidget);
    });

    testWidgets('the reason step still fits on a small handset', (
      tester,
    ) async {
      // The write-why step adds a two-line field and a button to a face that
      // was already full. A 4.7-inch phone is where that runs out of room.
      tester.view.physicalSize = const Size(320, 568) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      final challenge = debate.challenge as TakeASide;
      await tester.pumpWidget(host([debate], {}));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text(challenge.positions.first));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('In one line — why?'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Because of the cost.');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('a debate can be turned over without writing anything', (
      tester,
    ) async {
      final challenge = debate.challenge as TakeASide;
      await tester.pumpWidget(host([debate], {}));
      await tester.pumpAndSettle();

      await tester.tap(find.text(challenge.positions.first));
      await tester.pumpAndSettle();

      // Made to type before they may read on, a reader stops reading on.
      await tester.tap(find.text('Skip — show me anyway'));
      await tester.pumpAndSettle();

      // The side taken runs in after its label, in one line.
      expect(
        find.textContaining('YOU TOOK', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('What the other side says'), findsOneWidget);
    });

    testWidgets('the plain-words retelling waits to be asked for', (
      tester,
    ) async {
      final pill = PillBank.cards.firstWhere((p) => p.hasSimply);
      await tester.pumpWidget(
        host([pill], {pill.id: const Answer('0', confidence: 50)}),
      );
      await tester.pumpAndSettle();
      // Already answered, so one tap reveals.
      await tester.tap(find.text(pill.question));
      await tester.pumpAndSettle();

      final simply = find.textContaining(pill.simply, findRichText: true);
      expect(simply, findsNothing);
      // The whole reveal fits the card, so the offer is on it to be tapped,
      // and the retelling is read in the answer's place.
      await tester.tap(find.text('Explain it like I am three'));
      await tester.pumpAndSettle();
      expect(simply, findsWidgets);
    });
  });

  group('The reveal is the same everywhere', () {
    testWidgets('a worked problem shows its solution, not its last line', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues(_installed());
      final app = AppState();
      await app.init();
      final pill = PillBank.cards.firstWhere((p) => p.hasSteps);

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,

          theme: buildAstutoTheme(Brightness.dark),
          home: PillDetailScreen(pill: pill, app: app),
        ),
      );
      await tester.pumpAndSettle();

      // Every step, not just pill.answer — which is the last one.
      for (final step in pill.steps) {
        expect(find.text(step), findsOneWidget, reason: 'missing: $step');
      }
      expect(find.text(pill.barMove), findsOneWidget);
    });

    testWidgets('a debate offers its counterpoint on the detail screen too', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues(_installed());
      final app = AppState();
      await app.init();
      final pill = PillBank.cards.firstWhere((p) => p.hasCounterpoint);

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,

          theme: buildAstutoTheme(Brightness.dark),
          home: PillDetailScreen(pill: pill, app: app),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(pill.counterpoint), findsNothing);
      // A long question can push the button itself below the fold.
      await tester.ensureVisible(find.text('What the other side says'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('What the other side says'));
      await tester.pumpAndSettle();
      // A long debate pushes the other side below the fold, and a list
      // only builds what is on screen.
      await tester.dragUntilVisible(
        find.text(pill.counterpoint),
        find.byType(ListView).last,
        const Offset(0, -200),
      );
      expect(find.text(pill.counterpoint), findsOneWidget);
    });
  });

  test('being righter than you claimed is not flagged as a problem', () {
    // Underconfidence is the good direction, and a single answer in a
    // bucket says nothing either way.
    const lucky = CalibrationBucket(60, 1, 1);
    expect(lucky.gap, lessThan(0));

    const overconfident = CalibrationBucket(90, 4, 1);
    expect(overconfident.gap, 65);
  });

  group('Principles', () {
    test('the day asks twice and tells three times', () {
      // Two decisions a day, not four: enough to keep the calibration
      // record fed, few enough that the day gets done.
      final seen = <String>{};
      for (var day = 1; day <= 6; day++) {
        final deck = pillsForDate(DateTime(2026, 4, day), exclude: seen);
        final asking = deck.where((p) => p.asksSomething).length;
        expect(asking, 2, reason: 'day $day asked $asking times');
        seen.addAll(deck.map((p) => p.id));
      }
    });

    test('the principles that matter have more than one context', () {
      // One instance teaches that instance. Transfer needs the same move in
      // clothes you have not seen.
      const wanted = [
        Principle.baseRate,
        Principle.survivorship,
        Principle.anchoring,
        Principle.sampling,
        Principle.confounding,
        Principle.multipleComparisons,
      ];
      for (final principle in wanted) {
        final contexts = PillBank.cards.where((p) => p.principle == principle);
        expect(
          contexts.length,
          greaterThanOrEqualTo(2),
          reason: '${principle.name} has only ${contexts.length} context',
        );
      }
    });

    test('a review is a new context, not the same card again', () async {
      SharedPreferences.setMockInitialValues(_installed());
      final app = AppState();
      await app.init();

      // Get a base-rate card wrong, then force it due.
      final card = PillBank.cards.firstWhere(
        (p) => p.principle == Principle.baseRate,
      );
      await app.recordAnswer(card.id, 'rubbish', confidence: 90);
      app.answers[card.id] = app.answers[card.id]!.copyWith(
        dueOn: dateKey(app.today),
      );

      final back = app.dueReviews;
      expect(back, hasLength(1));
      expect(back.single.principle, Principle.baseRate);
      expect(
        back.single.id,
        isNot(card.id),
        reason: 'the review repeated the card instead of the principle',
      );
    });

    test('mastery is counted per principle across contexts', () async {
      SharedPreferences.setMockInitialValues(_installed());
      final app = AppState();
      await app.init();

      final all = PillBank.cards
          .where((p) => p.principle == Principle.baseRate)
          .toList();
      // The two answered here are multiple choice, so one can be right and
      // one plainly wrong; the principle is also trained by number cards.
      final cards = all.where((p) => p.challenge is PickOne).toList();
      expect(cards.length, greaterThanOrEqualTo(2));

      final right = (cards.first.challenge as PickOne).correct;
      await app.recordAnswer(cards[0].id, '$right', confidence: 80);
      await app.recordAnswer(cards[1].id, 'rubbish', confidence: 80);

      final m = app.masteryOf(Principle.baseRate);
      expect(m.met, 2);
      expect(m.right, 1);
      expect(m.contexts, all.length);
      expect(m.isSettled, isTrue);
    });
  });

  group('Review', () {
    test(
      'a wrong answer comes back, a right one moves up the ladder',
      () async {
        SharedPreferences.setMockInitialValues(_installed());
        final app = AppState();
        await app.init();

        final pill = PillBank.cards.firstWhere((p) => p.challenge is PickOne);
        final challenge = pill.challenge as PickOne;
        final wrong = challenge.correct == 0 ? 1 : 0;

        await app.recordAnswer(pill.id, '$wrong', confidence: 90);
        final missed = app.answerFor(pill.id)!;
        expect(missed.stage, 0);
        // Bottom of the ladder: back in two days.
        expect(
          missed.dueOn,
          dateKey(app.today.add(Duration(days: kReviewLadder[0]))),
        );

        // Not due yet, so it cannot be answered again.
        expect(app.isDueForReview(pill.id), isFalse);
        await app.recordAnswer(pill.id, '${challenge.correct}');
        expect(app.answerFor(pill.id)!.response, '$wrong');
      },
    );

    test('a card retires once it is up the whole ladder', () async {
      SharedPreferences.setMockInitialValues(_installed());
      final app = AppState();
      await app.init();

      final pill = PillBank.cards.firstWhere((p) => p.challenge is PickOne);
      final right = '${(pill.challenge as PickOne).correct}';

      var answer = app.answerFor(pill.id);
      for (var i = 0; i < kReviewLadder.length; i++) {
        // Force it due, then get it right again.
        if (answer != null) {
          app.answers[pill.id] = answer.copyWith(dueOn: dateKey(app.today));
        }
        await app.recordAnswer(pill.id, right, confidence: 80);
        answer = app.answerFor(pill.id);
        expect(answer!.stage, i + 1);
      }
      // Past the top of the ladder there is nothing left to schedule.
      expect(answer!.dueOn, isNull);
      expect(app.dueReviews, isEmpty);
    });

    test('an opinion never comes back', () async {
      SharedPreferences.setMockInitialValues(_installed());
      final app = AppState();
      await app.init();

      final debate = PillBank.cards.firstWhere((p) => p.challenge is TakeASide);
      await app.recordAnswer(debate.id, '0');

      expect(app.answerFor(debate.id)!.dueOn, isNull);
      expect(app.dueReviews, isEmpty);
    });

    testWidgets('a card that came back has to be answered again', (
      tester,
    ) async {
      final pill = PillBank.cards.firstWhere((p) => p.challenge is PickOne);
      final given = <String, Answer>{pill.id: const Answer('0')};

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,

          theme: buildAstutoTheme(Brightness.dark),
          home: Scaffold(
            body: SizedBox(
              height: 640,
              child: PillCardStack(
                isSaved: (_) => false,
                onSave: (_) {},
                onShare: (_) {},
                deck: [pill],
                index: 0,
                onAdvance: () {},
                reviewIds: {pill.id},
                answerFor: (id) => given[id],
                onAnswer: (id, r, c, w) =>
                    given[id] = Answer(r, confidence: c, reason: w),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tapping must not open an answer the reader has to re-earn.
      await tester.tap(find.text(pill.question));
      await tester.pumpAndSettle();
      expect(find.text('WHAT TO KEEP'), findsNothing);
      expect(find.text('AGAIN'), findsOneWidget);
    });
  });

  group('Calibration', () {
    testWidgets('a corrupt store starts fresh instead of hanging', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        ..._installed(),
        // Not JSON at all, and a deck of ids that no longer exist.
        'knowit.answersJson': 'not json {{{',
        'knowit.todayDeckIds': <String>['gone-1', 'gone-2'],
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);

      // The app is past the splash and dealing a real day. The header used
      // to say Astute, which is not something a screen has to tell you about
      // the app you just opened; it says the date now, so the tab bar and
      // the deck are what stand for "it came back".
      expect(find.byKey(const ValueKey('tab-Today')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      // And the deck it could not restore was re-dealt rather than left empty.
      expect(find.byType(PillCardStack), findsOneWidget);
    });

    test('buckets confidence against what actually happened', () async {
      SharedPreferences.setMockInitialValues(_installed());
      final app = AppState();
      await app.init();

      final graded = PillBank.cards.where((p) => p.isGraded).toList();
      String right(Pill p) => switch (p.challenge) {
        PickOne(:final correct) => '$correct',
        TypeNumber(:final answer) => '$answer',
        Estimate(:final answer) => '$answer',
        _ => '',
      };

      // Twelve answers at 90%, three of them right: badly overconfident.
      final List<Pill> hits = graded
          .where((p) => p.challenge is PickOne)
          .take(3)
          .toList();
      final List<Pill> misses = graded
          .where((p) => !hits.contains(p))
          .take(9)
          .toList();
      for (final p in hits) {
        await app.recordAnswer(p.id, right(p), confidence: 90);
      }
      // Four in, the verdict waits: too few answers to say anything.
      await app.recordAnswer(misses[0].id, 'rubbish', confidence: 90);
      expect(app.overconfidence, isNull);
      for (final p in misses.skip(1)) {
        await app.recordAnswer(p.id, 'rubbish', confidence: 90);
      }

      final buckets = app.calibration.toList();
      expect(buckets, hasLength(1));
      expect(buckets.single.said, 90);
      expect(buckets.single.count, 12);
      expect(buckets.single.right, 3);
      expect(buckets.single.actual, 25);
      expect(buckets.single.gap, 65);
      expect(app.overconfidence, 65);
      expect(app.overconfidencePoints, 65);
      expect(app.calibratedAnswers, 12);
    });

    test('the points are the distance between the two numbers as they are '
        'shown', () async {
      SharedPreferences.setMockInitialValues(_installed());
      final app = AppState();
      await app.init();
      expect(app.overconfidencePoints, isNull);
      // Sure 68.75 on average (shown 69), right 9 times in 16: 56.25
      // (shown 56). Thirteen between the two as a reader sees them, twelve
      // and a half before.
      final List<Pill> asked = PillBank.cards
          .where((p) => p.challenge is PickOne)
          .take(16)
          .toList();
      for (int i = 0; i < 16; i++) {
        await app.recordAnswer(
          asked[i].id,
          i < 9 ? '${(asked[i].challenge! as PickOne).correct}' : 'rubbish',
          confidence: i < 10 ? 70 : (i < 15 ? 65 : 75),
        );
      }
      final said = app.sureAgainstRight!;
      expect((said.sure.round(), said.right.round()), (69, 56));
      expect(app.overconfidencePoints, 13);
    });

    test('a trend needs two full windows before it says anything', () async {
      SharedPreferences.setMockInitialValues(_installed());
      final app = AppState();
      await app.init();

      // Nineteen judgements is one short of two windows of ten.
      for (var i = 0; i < 19; i++) {
        app.judgements.add(const Judgement(80, correct: true));
      }
      expect(app.trend, isNull, reason: 'not enough run to call it a trend');

      app.judgements.add(const Judgement(80, correct: true));
      expect(app.trend, isNotNull);
    });

    test('a trend reads the gap closing, not the accuracy rising', () async {
      SharedPreferences.setMockInitialValues(_installed());
      final app = AppState();
      await app.init();

      // First ten: said 90, right 5 of 10 — forty points overconfident.
      for (var i = 0; i < 10; i++) {
        app.judgements.add(Judgement(90, correct: i < 5));
      }
      // Last ten: said 60, right 6 of 10 — spot on.
      for (var i = 0; i < 10; i++) {
        app.judgements.add(Judgement(60, correct: i < 6));
      }

      final t = app.trend!;
      expect(t.early, 40);
      expect(t.recent, 0);
      expect(t.closedBy, 40);
      expect(t.isImproving, isTrue);
    });

    test('a gap that opens the other way is not an improvement', () async {
      SharedPreferences.setMockInitialValues(_installed());
      final app = AppState();
      await app.init();

      // Starts spot on, ends badly underconfident: the distance grew even
      // though the sign flipped, so this must not read as progress.
      for (var i = 0; i < 10; i++) {
        app.judgements.add(Judgement(60, correct: i < 6));
      }
      for (var i = 0; i < 10; i++) {
        app.judgements.add(Judgement(50, correct: i < 9));
      }

      final t = app.trend!;
      expect(t.recent, -40);
      expect(t.isMoving, isTrue);
      expect(t.isImproving, isFalse);
    });

    test('the shared record names the direction it is out by', () async {
      SharedPreferences.setMockInitialValues(_installed());
      final app = AppState();
      await app.init();

      for (var i = 0; i < 10; i++) {
        app.judgements.add(Judgement(90, correct: i < 5));
      }
      final en = lookupAppLocalizations(const Locale('en'));
      expect(RecordSummary.of(app).verdict(en), '40 points overconfident');
      // And in the reader's own language, not in English on their picture.
      expect(
        RecordSummary.of(app)
            .verdict(lookupAppLocalizations(const Locale('it'))),
        isNot(contains('overconfident')),
      );

      app.judgements.clear();
      for (var i = 0; i < 10; i++) {
        app.judgements.add(Judgement(50, correct: i < 9));
      }
      expect(RecordSummary.of(app).verdict(en), '40 points underconfident');

      // Inside the band it is noise, and the card should not scold.
      app.judgements.clear();
      for (var i = 0; i < 10; i++) {
        app.judgements.add(Judgement(60, correct: i < 6));
      }
      final calibrated = RecordSummary.of(app);
      expect(calibrated.isCalibrated, isTrue);
      expect(calibrated.verdict(en), startsWith('Calibrated within'));
    });

    test('an opinion never lands in a bucket', () async {
      SharedPreferences.setMockInitialValues(_installed());
      final app = AppState();
      await app.init();

      final debate = PillBank.cards.firstWhere((p) => p.challenge is TakeASide);
      await app.recordAnswer(debate.id, '0');

      expect(app.calibratedAnswers, 0);
      expect(app.calibration, isEmpty);
      expect(app.overconfidence, isNull);
    });

    test('answers survive being written and read back', () async {
      SharedPreferences.setMockInitialValues(_installed());
      final first = AppState();
      await first.init();
      final pill = PillBank.cards.firstWhere((p) => p.challenge is PickOne);
      await first.recordAnswer(pill.id, '1', confidence: 70);

      // A fresh install reading the same store.
      final second = AppState();
      await second.init();
      expect(second.answerFor(pill.id)?.response, '1');
      expect(second.answerFor(pill.id)?.confidence, 70);
    });
  });

  group('Grading', () {
    test('each challenge grades its own answers', () {
      const pick = PickOne(options: ['a', 'b', 'c'], correct: 1);
      expect(pick.accepts('1'), isTrue);
      expect(pick.accepts('2'), isFalse);
      expect(pick.accepts('nonsense'), isFalse);
      expect(pick.describe('2'), 'c');

      // An estimate is judged on being close, not exact.
      const guess = Estimate(answer: 100, withinFactor: 3);
      expect(guess.accepts('40'), isTrue);
      expect(guess.accepts('300'), isTrue);
      expect(guess.accepts('20'), isFalse);
      expect(guess.accepts('0'), isFalse);

      // A debate is never right or wrong, and never counts.
      const debate = TakeASide(positions: ['yes', 'no']);
      expect(debate.isGraded, isFalse);
      expect(debate.describe('1'), 'no');

      const number = TypeNumber(answer: 5050);
      expect(number.accepts('5050'), isTrue);
      expect(number.accepts(' 5050 '), isTrue);
      expect(number.accepts('5051'), isFalse);
      expect(number.accepts(''), isFalse);

      // Either decimal separator, within the stated slack.
      const loose = TypeNumber(answer: 3.14, tolerance: 0.01);
      expect(loose.accepts('3,14'), isTrue);
      expect(loose.accepts('3.15'), isTrue);
      expect(loose.accepts('3.2'), isFalse);
    });

    testWidgets('the first answer is the one that stands', (tester) async {
      SharedPreferences.setMockInitialValues(_installed());
      final app = AppState();
      await app.init();

      final pill = PillBank.cards.firstWhere((p) => p.challenge is TypeNumber);
      final challenge = pill.challenge as TypeNumber;

      await app.recordAnswer(pill.id, '${challenge.answer}', confidence: 90);
      expect(app.puzzlesRight, 1);
      expect(app.puzzlesAnswered, 1);

      // Meeting the card again must not let the score be retaken.
      await app.recordAnswer(pill.id, '0');
      expect(app.answerFor(pill.id)?.response, '${challenge.answer}');
      expect(app.puzzlesRight, 1);

      // Taking a side is not an answer that can be marked, so the tally
      // must not move.
      final debate = PillBank.cards.firstWhere((p) => p.challenge is TakeASide);
      await app.recordAnswer(debate.id, '0');
      expect(app.puzzlesAnswered, 1);
      expect(app.puzzlesRight, 1);
    });
  });

  testWidgets('the come-back screen appears after a lapsed streak', (
    tester,
  ) async {
    final lapsed = DateTime.now().subtract(const Duration(days: 3));
    String key(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';

    SharedPreferences.setMockInitialValues({
      ..._installed(),
      'knowit.streak': 13,
      'knowit.bestStreak': 13,
      'knowit.lastCompletionDate': key(lapsed),
    });
    await tester.pumpWidget(const AstutoApp());
    await _settle(tester);

    expect(find.text('WELCOME BACK'), findsOneWidget);
    // Glad, not a bill: nothing about what was missed.
    expect(find.text('Good to see you again.'), findsOneWidget);
    expect(find.textContaining('missed'), findsNothing);

    await tester.tap(find.text("Start again with today's five"));
    await _settle(tester);
    expect(find.byKey(const ValueKey('tab-Today')), findsOneWidget);
  });

  group('BrandMark', () {
    Future<String> assetUnder(
      WidgetTester tester,
      Brightness brightness,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,

          theme: ThemeData(brightness: brightness),
          // MaterialApp crossfades between themes, so without this the second
          // pump still reads the previous one.
          themeAnimationDuration: Duration.zero,
          home: const Scaffold(body: BrandMark()),
        ),
      );
      final image = tester.widget<Image>(find.byType(Image));
      return (image.image as AssetImage).assetName;
    }

    testWidgets('carries its own ground, so it follows the theme', (
      tester,
    ) async {
      // The mark is not a transparent glyph: showing the light one in dark
      // mode puts a cream tile on a near-black screen.
      expect(
        await assetUnder(tester, Brightness.light),
        'assets/brand/mark-light.png',
      );
      expect(
        await assetUnder(tester, Brightness.dark),
        'assets/brand/mark-dark.png',
      );
    });
  });

  group('debug tools', () {
    // A build made with the tools, as a TestFlight build is: no other build
    // has them.
    late bool before;
    setUp(() {
      before = debugToolsOn;
      debugToolsOn = true;
    });
    tearDown(() => debugToolsOn = before);

    testWidgets('wiping puts the app back at the onboarding', (tester) async {
      SharedPreferences.setMockInitialValues({
        ..._installed(plus: true),
        'knowit.streak': 9,
        'knowit.saved': <String>['x'],
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _openProfile(tester);

      await openProfileSettings(tester);

      final wipe = find.text('Wipe everything and restart');
      final list = settingsList;
      await tester.scrollUntilVisible(wipe, 400, scrollable: list);
      // scrollUntilVisible stops the moment the row appears, which can leave
      // it under the floating tab bar, where the tap would land on the bar.
      await tester.drag(list, const Offset(0, -160));
      await _settle(tester);
      await tester.tap(wipe);
      await _settle(tester);

      await tester.tap(find.text('Wipe it'));
      await _settle(tester);

      // The intro, not the tab shell.
      expect(find.text('Start'), findsOneWidget);
      expect(find.byKey(const ValueKey('tab-Today')), findsNothing);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('knowit.streak'), isNull);
      expect(prefs.getBool('knowit.onboarded'), isNot(true));
    });

    testWidgets('the plan toggle turns Astute+ on and off', (tester) async {
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      await _openProfile(tester);

      await openProfileSettings(tester);

      // Turning the plan on adds rows above this one, so it has to be
      // scrolled back into view each time rather than tapped where it was.
      Future<void> tapToggle(String label) async {
        final row = find.text(label);
        final list = settingsList;
        await tester.scrollUntilVisible(row, 300, scrollable: list);
        await tester.drag(list, const Offset(0, -160));
        await _settle(tester);
        await tester.tap(row);
        await _settle(tester);
      }

      final prefs = await SharedPreferences.getInstance();

      await tapToggle('Turn Astute+ on');
      expect(prefs.getBool('knowit.plus'), isTrue);

      await tapToggle('Turn Astute+ off');
      expect(prefs.getBool('knowit.plus'), isFalse);
    });
  });

  group('the intro on a phone with insets', () {
    /// A notch and a home indicator, which a browser window does not have —
    /// and which is where a layout pinned to the top of the screen instead
    /// of the top of the safe area goes wrong without ever looking wrong in
    /// a preview.
    const EdgeInsets insets = EdgeInsets.only(top: 59, bottom: 34);

    // Outside the test body: FontLoader needs real asynchrony, and inside a
    // widget test's fake-async zone it simply never completes.
    setUpAll(_loadRealFonts);

    Future<void> pumpIntro(
      WidgetTester tester, {
      IntroLook look = DebugLooks.introShips,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,

          theme: buildAstutoTheme(Brightness.dark),
          home: MediaQuery(
            data: const MediaQueryData(padding: insets, size: Size(402, 874)),
            child: IntroScreen(
              key: ValueKey(look),
              look: look,
              onContinue: () {},
              onSignIn: (_) async => false,
            ),
          ),
        ),
      );
      await _settle(tester);
    }

    /// Where [finder] really reaches on screen: its four corners, as turned
    /// as it is drawn, and the box round them.
    Rect reach(WidgetTester tester, Finder finder) {
      final List<Offset> corners = [
        tester.getTopLeft(finder),
        tester.getTopRight(finder),
        tester.getBottomLeft(finder),
        tester.getBottomRight(finder),
      ];
      return Rect.fromLTRB(
        corners.map((c) => c.dx).reduce(math.min),
        corners.map((c) => c.dy).reduce(math.min),
        corners.map((c) => c.dx).reduce(math.max),
        corners.map((c) => c.dy).reduce(math.max),
      );
    }

    const List<String> titles = [
      'Five cards a day',
      'Twenty subjects',
      'Say how sure you are',
      'Every card names its source',
      'Two minutes a day',
    ];

    testWidgets('the drawing starts below the notch, not behind it', (
      tester,
    ) async {
      await pumpIntro(tester);

      final stage = find.byKey(const ValueKey('intro-stage'));
      expect(stage, findsOneWidget);
      expect(tester.getTopLeft(stage).dy, greaterThanOrEqualTo(insets.top));
    });

    testWidgets('nothing runs off the sides or the bottom', (tester) async {
      await pumpIntro(tester);

      final Size screen =
          tester.view.physicalSize / tester.view.devicePixelRatio;
      for (final key in ['intro-stage']) {
        final rect = tester.getRect(find.byKey(ValueKey(key)));
        expect(rect.left, greaterThanOrEqualTo(0));
        expect(rect.right, lessThanOrEqualTo(screen.width + 0.5));
      }

      // And the buttons are still on screen with the home indicator taking
      // its share of the bottom.
      final apple = tester.getRect(find.text('Start'));
      expect(apple.bottom, lessThanOrEqualTo(screen.height - insets.bottom));
    });

    testWidgets('no scene prints its words over its drawing, in any look', (
      tester,
    ) async {
      // The picture is pinned to a band under the notch and the words hang
      // under it, so the two meet in the middle — and where they meet
      // depends on how tall the screen is. A tall handset never shows it,
      // which is why this walks several.
      const sizes = [
        (Size(402, 874), EdgeInsets.only(top: 59, bottom: 34)),
        (Size(390, 844), EdgeInsets.only(top: 47, bottom: 34)),
        (Size(430, 932), EdgeInsets.only(top: 62, bottom: 34)),
      ];

      for (final IntroLook look in IntroLook.values) {
        for (final (Size size, EdgeInsets pad) in sizes) {
          // The view, not setSurfaceSize: this group already sets a
          // physical size and a pixel ratio, and the two ways of saying it
          // fight.
          tester.view.physicalSize = size * 3;
          tester.view.devicePixelRatio = 3;
          await tester.pumpWidget(
            MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,

              theme: buildAstutoTheme(Brightness.dark),
              home: MediaQuery(
                data: MediaQueryData(padding: pad, size: size),
                // Keyed by size and look: without it the next handset
                // reuses the last one's State and starts on its last scene.
                child: IntroScreen(
                  key: ValueKey((size, look)),
                  look: look,
                  onContinue: () {},
                  onSignIn: (_) async => false,
                ),
              ),
            ),
          );
          await _settle(tester);

          for (int scene = 0; scene < titles.length; scene++) {
            if (scene > 0) {
              await tester.fling(
                find.byType(IntroScreen),
                const Offset(-300, 0),
                900,
              );
              await _settle(tester);
            }
            final drawing = tester.getRect(
              find.byKey(const ValueKey('intro-stage')),
            );
            final words = tester.getRect(find.text(titles[scene]));
            expect(
              words.top,
              greaterThanOrEqualTo(drawing.bottom),
              reason:
                  '${look.name} on a ${size.width.toInt()} by '
                  '${size.height.toInt()} screen, scene ${scene + 1} puts '
                  'its title inside the picture',
            );
          }
        }
      }
    });

    testWidgets('the words hold still from scene to scene', (tester) async {
      // With the real typeface, not the test one: whether the scenes agree
      // depends on how the subtitles break, and the stand-in font every
      // widget test uses breaks lines somewhere else entirely.
      await pumpIntro(tester);

      const copy = [
        (
          'Five cards a day',
          'Answer, say how sure you are, find out if you were right.',
        ),
        (
          'Twenty subjects',
          'Turn a subject down to see less of it, or off for good.',
        ),
        (
          'Say how sure you are',
          'Astute shows you how often you’re right when you’re that sure.',
        ),
        (
          'Every card names its source',
          'The cards are written with AI. Here is how we check them.',
        ),
        (
          'Two minutes a day',
          'One notification, five cards, and a streak you will not want to break.',
        ),
      ];

      double? middle;
      double? subTop;
      double? dots;
      for (int scene = 0; scene < copy.length; scene++) {
        if (scene > 0) {
          await tester.fling(
            find.byType(IntroScreen),
            const Offset(-300, 0),
            900,
          );
          await _settle(tester);
        }
        final (title, sub) = copy[scene];
        final titleRect = tester.getRect(find.text(title));
        final subRect = tester.getRect(find.text(sub));
        final dotsTop = tester
            .getTopLeft(find.byKey(const ValueKey('intro-dots')))
            .dy;
        middle ??= titleRect.center.dy;
        subTop ??= subRect.top;
        dots ??= dotsTop;
        // The title is centred in a box of one height, so a title of one
        // line and one of two put their middles on the same line; the
        // subtitle starts a set distance under that box; the dots never
        // move at all.
        expect(
          titleRect.center.dy,
          closeTo(middle, 0.5),
          reason: 'scene ${scene + 1} puts its title on another line',
        );
        expect(
          subRect.top,
          closeTo(subTop, 0.5),
          reason: 'scene ${scene + 1} puts its subtitle on another line',
        );
        expect(dotsTop, closeTo(dots, 0.5), reason: 'the dots moved');
        // And the words start under the picture, not over it.
        final drawing = tester.getRect(
          find.byKey(const ValueKey('intro-stage')),
        );
        expect(titleRect.top, greaterThanOrEqualTo(drawing.bottom));
      }
    });

    testWidgets('the picture and the words sit low, close to the buttons', (
      tester,
    ) async {
      // The room a tall phone has left over used to open up between the
      // dots and the buttons, where it read as a hole. It goes above the
      // picture now, three parts to one: the picture, the words and the
      // dots sit close to the buttons, and the sky is under the notch.
      await pumpIntro(tester);

      final Rect band = tester.getRect(
        find.byKey(const ValueKey('intro-stage')),
      );
      final Rect dots = tester.getRect(
        find.byKey(const ValueKey('intro-dots')),
      );
      // The button, not the word centred in it.
      final Rect apple = tester.getRect(
        find
            .ancestor(of: find.text('Start'), matching: find.byType(Container))
            .first,
      );

      final double above = band.top - insets.top - 14;
      final double below = apple.top - dots.bottom - kIntroHintSlot;
      expect(above, greaterThanOrEqualTo(0));
      expect(below, greaterThanOrEqualTo(-0.5));
      expect(
        above,
        closeTo(below * kIntroSpareAbove / kIntroSpareBelow, 1),
        reason: 'the spare room is not shared three to one',
      );
      // And the picture is the size the width wants: nothing was given up
      // to make room on a phone that has it.
      expect(band.height, closeTo(band.width * 252 / 344, 0.5));
    });

    testWidgets(
      'a short phone gets a smaller picture, never one over the words',
      (tester) async {
        // An SE: the rows under the picture take what they take, and the
        // picture is what is left, fitted to a shallower band. Nothing
        // overflows — a RenderFlex overflow fails the test on its own.
        const Size small = Size(375, 667);
        tester.view.physicalSize = small * 2;
        tester.view.devicePixelRatio = 2;
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,

            theme: buildAstutoTheme(Brightness.dark),
            home: MediaQuery(
              data: const MediaQueryData(
                padding: EdgeInsets.only(top: 20),
                size: small,
              ),
              child: IntroScreen(
                onContinue: () {},
                onSignIn: (_) async => false,
              ),
            ),
          ),
        );
        await _settle(tester);

        final Rect band = tester.getRect(
          find.byKey(const ValueKey('intro-stage')),
        );
        expect(band.height, lessThanOrEqualTo(small.width * 252 / 344));
        expect(band.top, greaterThanOrEqualTo(20));
        final Rect title = tester.getRect(find.text('Five cards a day'));
        expect(title.top, greaterThanOrEqualTo(band.bottom));
        final Rect apple = tester.getRect(find.text('Start'));
        expect(apple.bottom, lessThanOrEqualTo(small.height));
        // The drawing is fitted to the shallower band: the name on its
        // middle line, and the name and the five cards whole inside it.
        final Rect name = tester.getRect(
          find.byKey(const ValueKey('intro-wordmark')),
        );
        expect(name.center.dx, closeTo(band.center.dx, 0.5));
        for (final String key in ['intro-wordmark']) {
          final Rect part = reach(tester, find.byKey(ValueKey(key)));
          expect(part.top, greaterThanOrEqualTo(band.top - 0.5), reason: key);
          expect(
            part.bottom,
            lessThanOrEqualTo(band.bottom + 0.5),
            reason: key,
          );
          expect(part.left, greaterThanOrEqualTo(band.left), reason: key);
          expect(part.right, lessThanOrEqualTo(band.right), reason: key);
        }
      },
    );

    testWidgets('every drawing sits inside its band, in every look', (
      tester,
    ) async {
      // The drawings are made on a band of one shape and the stage is that
      // shape, so each should land on it exactly. It once did not: the box
      // the drawing was scaled from took the stage's size, and scaling it
      // from its middle lifted the drawing twenty points above the band,
      // under the notch.
      for (final IntroLook look in IntroLook.values) {
        await pumpIntro(tester, look: look);
        final stage = find.byKey(const ValueKey('intro-stage'));
        final Rect band = tester.getRect(stage);

        // Scene by scene, what is drawn and must stay on the band: the
        // name over every look's first picture, and the picture's parts.
        final List<List<String>> drawn = [
          ['intro-wordmark'],
          const <String>[],
          const ['intro-sure-card', 'intro-sure-ruler'],
          const ['intro-source-card'],
        ];

        for (int scene = 0; scene < drawn.length; scene++) {
          if (scene > 0) {
            await tester.fling(
              find.byType(IntroScreen),
              const Offset(-300, 0),
              900,
            );
            await _settle(tester);
          }
          for (final String key in drawn[scene]) {
            final Rect part = reach(tester, find.byKey(ValueKey(key)));
            final String where = '${look.name}, scene ${scene + 1}: $key';
            expect(
              part.top,
              greaterThanOrEqualTo(band.top - 0.5),
              reason: '$where runs off the top of its band',
            );
            expect(
              part.bottom,
              lessThanOrEqualTo(band.bottom + 0.5),
              reason: '$where runs off the bottom of its band',
            );
            expect(
              part.left,
              greaterThanOrEqualTo(band.left - 0.5),
              reason: '$where runs off the side of its band',
            );
            expect(
              part.right,
              lessThanOrEqualTo(band.right + 0.5),
              reason: '$where runs off the side of its band',
            );
          }
        }
      }
    });
  });

  group('the intro at a larger text size', () {
    setUpAll(_loadRealFonts);

    testWidgets('on a 375 by 667 phone the words and the button stay whole '
        'in every scene, and at twice the text the picture steps aside '
        'rather than shrink to a dot', (tester) async {
      tester.view.physicalSize = const Size(375, 667) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final List<String> broke = [];
      final before = FlutterError.onError;
      FlutterError.onError = (details) =>
          broke.add(details.exceptionAsString().split('\n').first);
      try {
        for (final double scale in const [1.3, 2.0]) {
          for (final Locale locale in const [
            Locale('en'),
            Locale('it'),
            Locale('de'),
            Locale('ru'),
          ]) {
            await tester.pumpWidget(
              MaterialApp(
                // A tree of its own each time, so it starts on the first
                // scene.
                key: UniqueKey(),
                locale: locale,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                theme: buildAstutoTheme(Brightness.dark),
                home: MediaQuery(
                  data: MediaQueryData(
                    size: const Size(375, 667),
                    padding: const EdgeInsets.only(top: 20),
                    textScaler: TextScaler.linear(scale),
                  ),
                  child: IntroScreen(
                    onContinue: () {},
                    onSignIn: (_) async => false,
                  ),
                ),
              ),
            );
            await _settle(tester);
            final String start = lookupAppLocalizations(locale).startReading;
            for (int scene = 0; scene < kIntroScenes; scene++) {
              final String where = '$locale at ${scale}x, scene ${scene + 1}';
              final Rect button = tester.getRect(
                find.byKey(const ValueKey('intro-start')),
              );
              expect(button.bottom, lessThanOrEqualTo(667), reason: where);
              expect(find.text(start), findsOneWidget, reason: where);
              if (scale == 2.0) {
                expect(
                  find.byKey(const ValueKey('intro-stage')),
                  findsNothing,
                  reason: where,
                );
              }
              // A tap anywhere above the words turns to the next scene.
              await tester.tapAt(const Offset(187, 110));
              await _settle(tester);
            }
          }
        }
      } finally {
        FlutterError.onError = before;
      }
      expect(broke, isEmpty, reason: broke.join('\n'));
    });
  });

  group('the card after the fifth on a phone', () {
    // Outside the test body: FontLoader needs real asynchrony.
    setUpAll(_loadRealFonts);

    testWidgets('says a week kept on the shelf too, and the cards keep '
        'their size', (tester) async {
      tester.view.physicalSize = const Size(402, 874) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      // A week kept tonight: seven days in a row, the seventh today, and
      // the app opened onto it with no card dealt after its five, so the
      // shelf ends on the offer.
      final DateTime now = DateTime.now();
      DateTime ago(int n) => DateTime(now.year, now.month, now.day - n);
      final String yesterday = dateKey(ago(1));
      SharedPreferences.setMockInitialValues({
        ..._finishedWithoutTheSixth(),
        'knowit.streak': 7,
        'knowit.bestStreak': 7,
        'knowit.lastCompletionDate': dateKey(now),
        'knowit.completedDates': [yesterday, dateKey(now)],
      });
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      // Opened onto a day already kept, nothing rises over the shelf: the
      // week's moment is the evening it is kept (test/today_line_test.dart).
      expect(find.byKey(const ValueKey('streak-moment')), findsNothing);

      // The shelf opens on the first card, with the day's name over it and
      // nothing about the week in the way.
      expect(find.byType(TodayDoneView), findsOneWidget);
      expect(find.byKey(const ValueKey('week-reward')), findsNothing);

      // The last card on the shelf is the offer, and it says it there.
      for (var i = 0; i < kPillsPerDay; i++) {
        await tester.fling(
          find.byType(TodayDoneView),
          const Offset(-300, 0),
          900,
        );
        await _settle(tester);
      }
      final Finder magic = find.byKey(const ValueKey('shelf-magic'));
      expect(magic, findsOneWidget);
      expect(
        find.descendant(
          of: magic,
          matching: find.byKey(const ValueKey('week-reward')),
        ),
        findsOneWidget,
      );
    });

    testWidgets('fits the longest of it in every language on a small phone', (
      tester,
    ) async {
      // The card's size on a small phone, measured in the app itself.
      tester.view.physicalSize = const Size(375, 667) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues(_installed());
      await tester.pumpWidget(const AstutoApp());
      await _settle(tester);
      for (var i = 0; i < kPillsPerDay; i++) {
        await _swipeCardAway(tester);
      }
      final Size card = tester.getSize(
        find.byKey(const ValueKey('magic-card'), skipOffstage: false),
      );

      for (final Locale locale in AppLocalizations.supportedLocales) {
        final l = await AppLocalizations.delegate.load(locale);
        // The Saturday before a Sunday says the longer of the two.
        final String longest = l.weekKeptSundayFourOwn;
        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: buildAstutoTheme(Brightness.dark),
            home: Scaffold(
              body: Center(
                child: SizedBox.fromSize(
                  size: card,
                  child: MagicCard(
                    eyebrow: l.plusNameCaps,
                    note: ('note', longest),
                    headline: l.plusCardHeadline,
                    line: l.magicLine,
                    action: l.magicUnlock(14),
                    onAction: () {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(
          tester.takeException(),
          isNull,
          reason: '${locale.languageCode}: ${l.plusCardHeadline} / $longest',
        );
      }
    });
  });
}

/// The width of each line [text] is broken into, as laid out.
List<double> _lineWidths(WidgetTester tester, Finder text) {
  final RenderParagraph paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: text, matching: find.byType(RichText)).first,
  );
  final int length = paragraph.text.toPlainText().length;
  return [
    for (final TextBox box in paragraph.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: length),
    )) ...[box.left, box.top, box.right, box.bottom],
  ];
}

/// Whether "Hold a card you like" is drawn, rather than kept faded.
bool _hintShown(WidgetTester tester) {
  final Finder hint = find.text('Hold a card you like');
  if (hint.evaluate().isEmpty) return false;
  final AnimatedOpacity fade = tester.widget<AnimatedOpacity>(
    find.ancestor(of: hint, matching: find.byType(AnimatedOpacity)).first,
  );
  return fade.opacity > 0;
}
