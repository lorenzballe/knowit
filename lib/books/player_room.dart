/// Where the small player of a book read aloud may sit
/// (lib/books/book_player_view.dart), as the screens say it: not while
/// Today's deck is on the table, not while a screen of cards is open, and
/// not under a sheet or a dialog, because nothing covers a card. A file of
/// its own, so the screens of cards can say so without knowing the player.
library;

import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter/widgets.dart';

import '../widgets/leaving.dart';
import 'dock_foot.dart' show DockFootless;

/// Where the small player may sit, as the screens say it: not while Today's
/// deck is on the table, and not while a screen of cards is open, because
/// nothing covers a card.
abstract final class BookPlayerRoom {
  /// True while Today's five, or the card after them, are on the table and
  /// Today is the tab in front (main.dart says so).
  static final ValueNotifier<bool> todayDeck = ValueNotifier<bool>(false);

  /// Whether Today is the tab in front: what was left halfway is offered on
  /// the other two (lib/books/resume_dock.dart).
  static final ValueNotifier<bool> today = ValueNotifier<bool>(true);

  /// How many screens of cards are open (the deck viewer, a card's page):
  /// each says so as it opens and closes.
  static final ValueNotifier<int> cards = ValueNotifier<int>(0);

  static void cardsOpened() => cards.value++;
  static void cardsClosed() => cards.value = (cards.value - 1).clamp(0, 999);

  /// How many full screens are open whose foot is their own (the paywall,
  /// an offer, the opening of the app): a button to buy or to go on stands
  /// at their very foot, and nothing may cover it. Each says so through
  /// [PlayerAway].
  static final ValueNotifier<int> footTaken = ValueNotifier<int>(0);

  /// Whether the small players step aside: a screen of cards, or a screen
  /// whose foot is its own, is open.
  static bool get away => cards.value > 0 || footTaken.value > 0;

  /// As at a launch: no deck, no cards, no routes. For the tests, which
  /// build one app after another.
  @visibleForTesting
  static void reset() {
    todayDeck.value = false;
    today.value = true;
    cards.value = 0;
    footTaken.value = 0;
    routes._stack.clear();
    routes.revision.value++;
  }

  /// The routes on the app's navigator, as far as the small player needs
  /// them: how many full pages are open, and whether a sheet or a dialog
  /// is on top.
  static final BookRoutes routes = BookRoutes();

  /// The app's navigator, so the small player, which sits above it, can
  /// open the whole player under it.
  static final GlobalKey<NavigatorState> navigator =
      GlobalKey<NavigatorState>();
}

/// Puts the small players away for as long as [child] is on screen: a
/// full screen whose foot is its own, with a button to buy or to go on at
/// the very foot the small player would cover (the paywall, Astute+'s first
/// offers, the opening of the app). Said after the frame, as a screen opens
/// in the middle of one and goes in the middle of another.
class PlayerAway extends StatefulWidget {
  const PlayerAway({super.key, required this.child});

  final Widget child;

  @override
  State<PlayerAway> createState() => _PlayerAwayState();
}

class _PlayerAwayState extends State<PlayerAway> {
  @override
  void initState() {
    super.initState();
    _after(() => BookPlayerRoom.footTaken.value++);
  }

  static void _back() => _after(
    () => BookPlayerRoom.footTaken.value =
        (BookPlayerRoom.footTaken.value - 1).clamp(0, 999),
  );

  static void _after(VoidCallback said) {
    final SchedulerBinding b = SchedulerBinding.instance;
    b.addPostFrameCallback((_) => said());
    b.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) => Leaving(
    onGone: _back,
    child: DockFootless(child: widget.child),
  );
}

/// The app's routes, counted: [pages] full pages (the shell is the first),
/// and whether a sheet or a dialog is on top.
class BookRoutes extends NavigatorObserver {
  final List<Route<dynamic>> _stack = [];

  /// Changes whenever the routes do.
  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  int get pages => _stack.whereType<PageRoute<dynamic>>().length;
  bool get popupOnTop => _stack.isNotEmpty && _stack.last is PopupRoute;

  void _changed() {
    // Said after the frame: a route is pushed in the middle of one.
    WidgetsBinding.instance.addPostFrameCallback((_) => revision.value++);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _stack.add(route);
    _changed();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _stack.remove(route);
    _changed();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _stack.remove(route);
    _changed();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final int i = oldRoute == null ? -1 : _stack.indexOf(oldRoute);
    if (newRoute != null) {
      if (i >= 0) {
        _stack[i] = newRoute;
      } else {
        _stack.add(newRoute);
      }
    } else if (i >= 0) {
      _stack.removeAt(i);
    }
    _changed();
  }
}
