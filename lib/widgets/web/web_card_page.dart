/// A free card's page, alive, and the deck's few of them.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../analytics.dart';
import '../../data/card_pages.dart';
import '../../data/topics.dart';
import '../../models/pill.dart';
import '../../remote/knobs.dart';
import 'card_kit.dart';
import 'page_messages.dart';
import 'web_surface.dart';
import '../liked_mark.dart';

/// The colour a free card is drawn on: its page's own ground, or its
/// subject's.
Color groundOf(Pill pill) {
  final Color? own = pill.web?.ground;
  if (own == null) return pill.color;
  return own == kBuiltTopics[topicKeyForName(pill.topic)]?.written
      ? pill.color
      : own;
}

/// Answers what a page says that only the app and the page need between
/// them — a tap of the phone, a link to open, something broken — and says
/// whether it did. Everything else is for whoever holds the page.
bool answerAside(PageMessage message, {String? pillId}) {
  switch (message) {
    case PageHaptic(:final kind):
      _tap(kind);
      return true;
    case PageOpen(:final url):
      launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      ).catchError((_) => false);
      return true;
    case PageError(:final message):
      debugPrint(
        'Astute: a page${pillId == null ? '' : ' on $pillId'} broke: $message',
      );
      Analytics.capture('card page error', {
        'pill_id': pillId,
        'message': message,
      });
      return true;
    default:
      return false;
  }
}

/// The phone's own feel for each word a page may use. Never the heaviest
/// for something going wrong: a wrong answer is acknowledged, not punished,
/// as on a native card.
void _tap(String kind) => switch (kind) {
  'selection' => HapticFeedback.selectionClick(),
  'medium' || 'success' => HapticFeedback.mediumImpact(),
  'heavy' => HapticFeedback.heavyImpact(),
  _ => HapticFeedback.lightImpact(),
};

/// One card's page, from the moment it is wanted to the moment it is let
/// go: its surface, whether its first frame is drawn, where it holds the
/// finger, and whether it is in front of the reader.
///
/// What only the page and the app need between them — ready, where the
/// finger goes, a tap of the phone, a link — is answered here. What only
/// the deck can do — record an answer, turn the card, send it on — goes to
/// [listener], which the card on top sets.
class WebCardPage extends ChangeNotifier {
  WebCardPage(this.pill, this._env, {bool held = false})
    : _waits = held,
      surface = WebSurfaces.create() {
    surface.onMessage = _heard;
    _start();
  }

  final Pill pill;
  final WebSurface surface;

  /// How long a page has to draw its first frame before the card is drawn
  /// natively, its question to read and its back to turn to, in seconds
  /// (`card.patience`): long past most pages, short of a reader wondering
  /// what is wrong. One that comes after it still takes its place ([late]):
  /// an old phone, the whole app opening at once, needs longer than this.
  static const RemoteNumber patienceSeconds = RemoteNumber(
    'card.patience',
    fallback: 6,
    min: 3,
    max: 30,
  );
  static Duration get patience => Duration(seconds: patienceSeconds.value);

  /// How often a card whose page could not be fetched looks for the signal
  /// again on its own, in seconds (`card.retryEvery`).
  static const RemoteNumber retryEvery = RemoteNumber(
    'card.retryEvery',
    fallback: 4,
    min: 2,
    max: 60,
  );

  /// Whether a card says its drawing is coming or cannot be fetched, 1; at
  /// 0 it stands with its question alone (`card.waits`).
  static const RemoteNumber waits = RemoteNumber(
    'card.waits',
    fallback: 1,
    min: 0,
    max: 1,
  );

  /// How long the wait is shown, at the least, when the reader asks again:
  /// with no signal the answer comes at once, and a tap must be seen.
  static const Duration tried = Duration(milliseconds: 700);

  /// How long the card is kept out of sight while its page draws, so that
  /// it arrives whole, its question and its drawing together, instead of
  /// as a poster that the drawing lands on a moment later. A page the
  /// phone already has draws in a tenth of this or less; one fetched now,
  /// on a phone's first run of the day, took 0.6 to 2.2 seconds on the
  /// phones measured (`card page ready`). Past it, on a slow line, the
  /// poster is shown and the page comes over it when it can: a card late
  /// in full, never a card missing.
  static const Duration hold = Duration(milliseconds: 2500);

  /// Whether the card waits out of sight for this page: the card in
  /// front of the reader when its page is made, or dealt to the front
  /// before it drew ([wait]). A card further back is in sight already, and
  /// stays so, even as it rises to the front.
  bool _waits;
  PageEnv _env;
  PageEnv? _built;
  bool _ready = false;
  bool _failed = false;
  bool _late = false;
  bool _shown = false;
  bool _primed = false;
  bool _gone = false;
  bool _heldLong = false;
  bool _offline = false;
  bool _retrying = false;
  bool _looking = false;
  Timer? _again;
  List<Rect> _zones = const [];
  Timer? _waiting;
  Timer? _holding;
  Timer? _entering;
  final Stopwatch _took = Stopwatch()..start();
  bool _fetched = false;

  /// Whether the page has drawn its first frame, and so is shown in place
  /// of the poster.
  bool get ready => _ready;

  /// Whether the page could not be shown: the card is drawn natively.
  bool get failed => _failed;

  /// Whether it is only late: the card is drawn natively meanwhile, and the
  /// page, still drawing out of sight, takes its place when it is there. Not
  /// once the reader has turned the card ([settle]).
  bool get late => _late;

  /// The reader has turned the card as the app drew it: it stays so, and a
  /// page still on its way is let go.
  void settle() {
    if (!_late) return;
    _late = false;
    notifyListeners();
  }

  /// Whether the page could not be fetched: no signal, most likely. The
  /// card says so and is looked for again ([retry]), on its own and at a
  /// tap, where a page that broke is not.
  bool get offline => _offline;

  /// Whether the page is being asked for again at the reader's tap.
  bool get retrying => _retrying;

  /// Asks for the page again. On its own ([quiet]) nothing on the card
  /// moves until the page is there.
  Future<void> retry({bool quiet = false}) async {
    if (!_offline || _looking || _gone) return;
    _looking = true;
    if (!quiet) {
      _retrying = true;
      notifyListeners();
    }
    bool had = false;
    try {
      await Future.wait([
        CardPages.instance.html(pill.web!),
        if (!quiet) Future<void>.delayed(tried),
      ]);
      had = true;
    } catch (_) {
      if (!quiet) await Future<void>.delayed(tried);
    }
    _looking = false;
    if (_gone) return;
    _retrying = false;
    if (had) {
      _again?.cancel();
      _offline = false;
      _failed = false;
      // The poster stands, its shapes waiting, until the page has drawn.
      _heldLong = true;
      _start();
    }
    notifyListeners();
  }

  /// Whether the card is kept out of sight for its page (see [hold]): it
  /// was in front when the page was made, the page has not drawn yet, has
  /// not failed, and the hold is not over.
  bool get holding => _waits && !_ready && !_failed && !_heldLong;

  /// Where the page holds the finger itself, as it last said.
  List<Rect> get zones => _zones;

  /// Turns the card over, while something on the screen can
  /// (lib/widgets/web/page_turn.dart); it says when the card is edge on.
  VoidCallback? turner;

  /// The card is edge on: the page puts its other face in.
  void edgeOn() => surface.tell(const {'t': 'half'});

  /// The deck's ears, for what the page asks of the card on top.
  ValueChanged<PageMessage>? listener;

  Future<void> _start() async {
    if (!surface.available) return _fail('no web view');
    if (_waits && !_heldLong) _holdOn();
    bool had = false;
    _waiting = Timer(patience, () => _fail('timeout', null, !had));
    try {
      // The page is fetched now when the deck did not have it in hand: the
      // card's patience counts the wait, and a page that cannot be had (no
      // signal, never met) draws the card natively, as a page that breaks.
      _fetched = !CardPages.instance.inHand(pill.web!);
      final String source;
      try {
        source = await CardPages.instance.html(pill.web!);
      } catch (error) {
        return _fail('load', '$error', true);
      }
      had = true;
      CardTags.remember(pill.id, source);
      if (_gone || _failed) return;
      // Built as things stand once the page is in hand: a card put on top
      // while it came is built shown, so its entrance starts with its first
      // frame, as the card comes out of its hold, and not from a still of
      // its end that then jumps back to the start.
      final PageEnv env = _env.copyWith(shown: _shown);
      final String html = await CardKit.instance.page(_dyed(source), env);
      if (_gone) return;
      _built = env;
      await surface.load(html, background: groundOf(pill));
    } catch (error) {
      debugPrint(
        'Astute: card ${pill.id} has a page that did not load: $error',
      );
      _fail('load', '$error');
    }
  }

  /// The page in the card's own colour. A path's cards wear a shade of their
  /// subject's (lib/paths/path_steps.dart), which the kit is told as it is
  /// told the subject's; a page that writes that colour out by hand, to paint
  /// over what its drawing hides, has the shade there too. So has a subject
  /// whose colour the server changed (lib/remote/style.dart).
  String _dyed(String page) {
    final Color? own = kBuiltTopics[topicKeyForName(pill.topic)]?.written;
    return own == null ? page : dyed(page, own, pill.color);
  }

  void _holdOn() {
    _holding?.cancel();
    _holding = Timer(hold, () {
      if (_ready || _failed || _gone) return;
      _heldLong = true;
      notifyListeners();
    });
  }

  /// The card has been dealt to the front, not risen there from under a
  /// card thrown: if its page has not drawn yet, the card waits out of
  /// sight for it, as a card met cold does.
  void wait() {
    if (_waits || _ready || _failed || _gone) return;
    _waits = true;
    _heldLong = false;
    _holdOn();
    notifyListeners();
  }

  void _heard(PageMessage message) {
    if (_gone) return;
    switch (message) {
      case PageReady():
        if (_ready || (_failed && !_late)) return;
        final bool past = _late;
        _ready = true;
        _failed = _late = false;
        _waiting?.cancel();
        _holding?.cancel();
        // Anything said to the page before it could hear is said again now.
        if (_env.since(_built) case final Map<String, Object?> env) {
          surface.tell({'t': 'env', 'env': env});
        }
        if (_shown) {
          surface.tell(const {'t': 'show'});
        } else if (_primed) {
          _enter();
        }
        Analytics.capture('card page ready', {
          'pill_id': pill.id,
          'ms': _took.elapsedMilliseconds,
          'fetched': _fetched,
          // Whether the card was already standing on its poster: a page
          // that drew within the hold arrived with its card.
          'late': _heldLong,
          // Whether it came once the card had been drawn natively.
          'past': past,
        });
        notifyListeners();
      case PageZones(:final rects):
        _zones = rects;
      case PageTurn():
        turner == null ? edgeOn() : turner!();
      default:
        if (!answerAside(message, pillId: pill.id)) listener?.call(message);
    }
  }

  void _fail(String reason, [String? message, bool unfetched = false]) {
    if (_failed || _ready || _gone) return;
    _failed = true;
    _late = reason == 'timeout' && !unfetched;
    if (unfetched) {
      _offline = true;
      _again?.cancel();
      _again = Timer.periodic(
        Duration(seconds: retryEvery.value),
        (_) => retry(quiet: true),
      );
    }
    _waiting?.cancel();
    _holding?.cancel();
    Analytics.capture('card page failed', {
      'pill_id': pill.id,
      'reason': reason,
      'message': message,
    });
    notifyListeners();
  }

  /// How long a page underneath is let run for its entrance before it holds
  /// still: the kit's entrances are done within a second or two.
  static const Duration entrance = Duration(milliseconds: 2500);

  /// The card waits under the one on top: its page plays its entrance there,
  /// out of sight, and holds still on its end, so the card comes up whole
  /// when the one on top is thrown, not built up in front of the reader.
  void prime() {
    if (_primed || _shown) return;
    _primed = true;
    if (_ready) _enter();
  }

  void _enter() {
    surface.tell(const {'t': 'show'});
    _entering?.cancel();
    _entering = Timer(entrance, () {
      if (!_shown && !_gone && _ready) surface.tell(const {'t': 'hide'});
    });
  }

  /// The card is in front of the reader: the page's clock runs.
  void show() {
    if (_shown) return;
    _shown = true;
    _entering?.cancel();
    if (_ready) surface.tell(const {'t': 'show'});
  }

  /// The card has left the reader's sight: the page holds still.
  void hide() {
    if (!_shown) return;
    _shown = false;
    if (_ready) surface.tell(const {'t': 'hide'});
  }

  /// Something about where the page is shown has changed: the theme, the
  /// language, motion, sound.
  void update(PageEnv env) {
    final Map<String, Object?>? change = env.since(_env);
    _env = env;
    if (change != null && _ready) surface.tell({'t': 'env', 'env': change});
  }

  @override
  void dispose() {
    _gone = true;
    _waiting?.cancel();
    _holding?.cancel();
    _entering?.cancel();
    _again?.cancel();
    listener = null;
    turner = null;
    surface.dispose();
    super.dispose();
  }
}

/// The pages a deck keeps alive: never more than two, the card on top and
/// the one under it.
///
/// The one under it is the point. Its page is loaded and drawn while the
/// reader is still on the card above, so when that one is thrown the next
/// is already itself — no poster, no wait. Two is also the most a phone
/// should hold: every live page is a browser engine's worth of memory.
class WebCardPool {
  /// The most pages a deck keeps alive.
  static const int capacity = 2;

  final Map<String, WebCardPage> _live = {};

  /// The live page of the card [id], if it has one.
  WebCardPage? operator [](String id) => _live[id];

  /// How many pages are alive.
  int get length => _live.length;

  /// Keeps alive the pages of the first [capacity] of [cards] that have
  /// one, making those it does not have yet with the env [envFor] gives,
  /// and lets every other page go. The page of the card [front], made now
  /// or, when it was [dealt] there, already alive, keeps its card out of
  /// sight until it has drawn (WebCardPage.hold).
  void keep(
    Iterable<Pill> cards,
    PageEnv Function(Pill pill) envFor, {
    String? front,
    bool dealt = false,
  }) {
    final List<Pill> wanted = cards
        .where((p) => p.hasPage)
        .take(capacity)
        .toList();
    final Set<String> ids = {for (final Pill p in wanted) p.id};
    for (final String id in _live.keys.toList()) {
      if (!ids.contains(id)) _live.remove(id)!.dispose();
    }
    for (final Pill p in wanted) {
      _live.putIfAbsent(
        p.id,
        () => WebCardPage(p, envFor(p), held: p.id == front),
      );
    }
    if (dealt && front != null) _live[front]?.wait();
  }

  /// Tells every live page what has changed about where it is shown.
  void update(PageEnv Function(Pill pill) envFor) {
    for (final WebCardPage page in _live.values) {
      page.update(envFor(page.pill));
    }
  }

  /// Lets every page go.
  void dispose() {
    for (final WebCardPage page in _live.values) {
      page.dispose();
    }
    _live.clear();
  }
}
