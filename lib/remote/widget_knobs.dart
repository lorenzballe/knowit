import 'dart:convert';

import '../widgets/small_print.dart' show kCardSmallPrint;
import 'knobs.dart';
import 'remote.dart';

/// The home-screen widgets' own numbers, which the server can move without a
/// build (`widget.*`, docs/REMOTE.md).
///
/// A widget cannot read the remote document itself: the app hands it the
/// numbers in force with everything else it draws
/// ([AppState.homeWidgetData]), so a change on the server reaches a widget
/// the next time the app is opened. Each phone's own code holds the same
/// numbers as built, for a widget the app has not spoken to yet: `Knobs` in
/// ios/AstutWidget/AstutWidgetViews.swift and in
/// android/app/src/main/kotlin/com/astuto/app/Knobs.kt, held to these by
/// test/widget_marks_test.dart.
abstract final class WidgetKnobs {
  /// How large a question may be set, in points, on the small card, the
  /// medium and the large: each is set as large as its words leave room for,
  /// up to this.
  static const RemoteNumber kSmall = RemoteNumber(
    'widget.small',
    fallback: 21,
    min: 14,
    max: 30,
  );
  static const RemoteNumber kMedium = RemoteNumber(
    'widget.medium',
    fallback: 26,
    min: 16,
    max: 40,
  );
  static const RemoteNumber kLarge = RemoteNumber(
    'widget.large',
    fallback: 38,
    min: 20,
    max: 56,
  );

  /// The same on a card among others: Explore's, and the five one above the
  /// other.
  static const RemoteNumber kTile = RemoteNumber(
    'widget.tile',
    fallback: 18,
    min: 12,
    max: 26,
  );

  /// And on the Lock Screen.
  static const RemoteNumber kLock = RemoteNumber(
    'widget.lock',
    fallback: 16,
    min: 12,
    max: 20,
  );

  /// How small a question may be set, in points. One that will not stand
  /// whole even at this ends on a whole word.
  static const RemoteNumber kLeast = RemoteNumber(
    'widget.least',
    fallback: 12,
    min: 11,
    max: 18,
  );

  /// The height of a question's line, in hundredths of its size.
  static const RemoteNumber kAir = RemoteNumber(
    'widget.air',
    fallback: 108,
    min: 100,
    max: 130,
  );

  /// How near the widget's edge a long question may come before it is made
  /// smaller, in points.
  static const RemoteNumber kEdge = RemoteNumber(
    'widget.edge',
    fallback: 12,
    min: 8,
    max: 20,
  );

  /// The size of the subject's name over the question, in points; 0 takes
  /// the row away, mark and name.
  static const RemoteNumber kHead = RemoteNumber(
    'widget.head',
    fallback: 13,
    min: 0,
    max: 18,
  );

  /// The size of the line at the card's foot (the streak, the day done, where
  /// the card is from), in points; 0 takes it away.
  static const RemoteNumber kFoot = RemoteNumber(
    'widget.foot',
    fallback: 12,
    min: 0,
    max: 16,
  );

  /// What that line ends on, on the medium card and the large: 0 nothing,
  /// 1 the day's five as dots, 2 the app's name.
  static const RemoteNumber kFootEnd = RemoteNumber(
    'widget.footEnd',
    fallback: 1,
    min: 0,
    max: 2,
  );

  /// How much of its colour a card of the five still to read is filled with,
  /// in hundredths.
  static const RemoteNumber kWaiting = RemoteNumber(
    'widget.waiting',
    fallback: 20,
    min: 0,
    max: 60,
  );

  /// The hours from one turn of Explore's cards to the next.
  static const RemoteNumber kHours = RemoteNumber(
    'widget.hours',
    fallback: 3,
    min: 1,
    max: 24,
  );

  /// How many of a day's eight cards from Explore on the widgets are of the
  /// best judged; the others are good ones, and none is back for a fortnight.
  static const RemoteNumber kLoved = RemoteNumber(
    'widget.loved',
    fallback: 3,
    min: 0,
    max: 8,
  );

  /// The cards the widgets turn through instead, by id, in this order; with
  /// none, the app's own.
  static const RemoteCardList kCards = RemoteCardList(
    'widget.cards',
    fallback: [],
  );

  /// Once the five are read, the card widget turns to cards from Explore;
  /// off, it keeps the day's card and says the day is done.
  static const RemoteFlag kExplore = RemoteFlag(
    'widget.explore',
    fallback: true,
  );

  /// A hard card stands dark and ringed in its colour, as in the app; off,
  /// on its colour like any other.
  static const RemoteFlag kHard = RemoteFlag('widget.hard', fallback: true);

  /// The numbers in force, as the widgets read them: a JSON object, each
  /// under its name without `widget.`, a switch as 1 or 0. `print` is the
  /// cards' own (`cards.smallPrint`): how far a white small print fades.
  static String json(RemoteContext here) => jsonEncode({
    for (final RemoteNumber n in [
      kSmall,
      kMedium,
      kLarge,
      kTile,
      kLock,
      kLeast,
      kAir,
      kEdge,
      kHead,
      kFoot,
      kFootEnd,
      kWaiting,
      kHours,
    ])
      n.name.split('.').last: n.value,
    'print': kCardSmallPrint.value,
    'explore': kExplore.on(here) ? 1 : 0,
  });
}
