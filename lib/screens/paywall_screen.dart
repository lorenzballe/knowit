import 'dart:async' show Completer, Timer, scheduleMicrotask, unawaited;
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart'
    show
        ValueListenable,
        defaultTargetPlatform,
        kDebugMode,
        kIsWeb,
        visibleForTesting;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;

import '../courses/voice_limit_sheet.dart' show kVoiceLimitSource;
import '../data/daily.dart' show kOwnCardsFree;
import '../explore/blocks/core/books_block.dart' show BookCover;
import '../remote/knobs.dart';
import '../remote/remote_screens.dart';
import '../analytics.dart';
import '../l10n/l10n.dart';
import '../legal.dart';

import 'package:purchases_flutter/purchases_flutter.dart';

import '../courses/course_box.dart' show CourseBox, kCourseTall, kCourseWide;
import '../courses/courses.dart' show Course, kCourses;
import '../courses/lesson_stops.dart' show CourseObject;
import '../data/books.dart' show CardBook, booksOf;
import '../data/goals.dart' show Goal;
import '../data/paywall_reviews.dart';
import '../data/levels.dart' show LevelMemory;
import '../data/pill_bank.dart' show PillBank;
import '../data/pills_repository.dart' show dateKey, dayShift, dealableOn;
import '../data/topics.dart' show TopicStyle, inkOn, kTopicOrder, kTopics;
import '../data/video_cards.dart' show videoCardOf;
import '../measure/screens.dart' show ScreenPresence;
import '../models/pill.dart' show Pill;
import '../state/app_state.dart';
import '../state/debug_looks.dart';
import '../state/first_offers.dart';
import '../state/gift.dart';
import '../state/journey_record.dart' show Tally;
import '../state/personal_answers.dart';
import '../state/progress.dart' show kCalibrationFloor;
import '../store_links.dart'
    show
        kAppStoreOpen,
        kAppStoreSubscriptionsUrl,
        kGooglePlayOpen,
        kGooglePlaySubscriptionsUrl;
import '../sync/review_access.dart';
import '../sync/subscription.dart';
import '../theme.dart';
import '../utils/reminders.dart' show remindersSupported;
import '../widgets/card_edge.dart' show cardFace;
import '../widgets/chunky.dart';
import '../widgets/colour_panel.dart';
import '../widgets/deeper_sheet.dart' show cardAiOn;
import '../widgets/explore/card_tiles.dart'
    show BoxTile, TileLook, questionFits;
import '../widgets/fit_text.dart';
import '../widgets/ambient.dart';
import '../widgets/motion.dart';
import '../widgets/sheet_actions.dart';
import '../widgets/subject_icon.dart' show SubjectIcon;
import '../widgets/ui.dart' show ScreenView;
import 'mix_screen.dart' show kMixSubjects;
import 'purchase_success_screen.dart';
import '../widgets/glass_round.dart';
import '../widgets/hand_glass.dart' show LiquidGlass;
import '../widgets/top_edge.dart' show TopEdge;
import '../books/player_room.dart' show PlayerAway;
import '../l10n/dates.dart';

part 'trial_offer.dart';
part 'first_offer.dart';
part 'gift_pages.dart';
part 'paywall_looks.dart';
part 'paywall_show.dart';

/// What Astute+ costs, in cents, so the saving can be worked out rather than
/// asserted. A hardcoded "save 37%" is a number that quietly stops being true
/// the first time a price moves.
///
/// €9,99 a month is the anchor; €44,99 a year is the plan, preselected, at
/// under four a month. Shown only until the store has said its own. No lifetime, no third tier.
const int kMonthlyCents = 999;
const int kYearlyCents = 4499;

String _euros(int cents) {
  final whole = cents ~/ 100;
  final rest = (cents % 100).toString().padLeft(2, '0');
  return '€$whole,$rest';
}

/// Yearly against twelve months of monthly.
int get kYearlySavingPercent {
  final full = kMonthlyCents * 12;
  return (100 * (full - kYearlyCents) / full).round();
}

// Everything Astute+ is, every time, each with its line: the owner asked
// for no screen where the words are there one time and gone the next. One
// short line each. The assistant first, the one thing here no free day has a
// taste of, then the books and the courses, the day of the reader's own
// cards, the voice, the week's note, the record, the archive. The door a
// reader came through puts its own thing first, so the first line under
// "What you get" is what they reached for.
//
// The assistant and the week's note only where the answers by Claude are on
// for this reader ([ai], cardAiOn), and the voice only where it is ([listen]):
// the paywall never sells what is switched off.
//
// Each is marked by a small drawing in one of the headline's colours, in
// the line weight of the app's own marks: a speech bubble, a book, cards in a
// fan, headphones, a chart going up, two lines meeting, a clock turned back.
List<_Feature> _features(
  AppLocalizations l,
  PaywallVariant variant, {
  required bool ai,
  required bool listen,
}) {
  final List<_Feature> all = [
    if (ai) (glyph: _Glyph.ask, title: l.perkAskTitle, sub: l.perkAskLine),
    (glyph: _Glyph.books, title: l.perkShelvesTitle, sub: l.perkShelvesLine),
    (glyph: _Glyph.five, title: l.perkOwnFiveTitle, sub: l.perkFiveShort),
    if (listen)
      (glyph: _Glyph.listen, title: l.perkListenTitle, sub: l.perkListenLine),
    if (ai)
      (glyph: _Glyph.coach, title: l.perkCoachTitle, sub: l.perkCoachLine),
    (glyph: _Glyph.gap, title: l.perkGapTitle, sub: l.perkGapShort),
    (glyph: _Glyph.read, title: l.perkReadTitle, sub: l.perkReadShort),
  ];
  final _Glyph? first = switch (variant) {
    PaywallVariant.record => _Glyph.gap,
    PaywallVariant.five => _Glyph.five,
    PaywallVariant.read => _Glyph.read,
    PaywallVariant.paths || PaywallVariant.books => _Glyph.books,
    PaywallVariant.listen => _Glyph.listen,
    PaywallVariant.ask => _Glyph.ask,
    PaywallVariant.outcome => null,
  };
  return [
    ...all.where((f) => f.glyph == first),
    ...all.where((f) => f.glyph != first),
  ];
}

/// One thing Astute+ gives: its mark, its name, and its line.
typedef _Feature = ({_Glyph glyph, String title, String sub});

/// The three perks' hues, the headline's three in its order — yellow, teal,
/// violet — bright at night, and deepened on paper enough to draw a line
/// in.
const List<Color> _perkHues = [
  Color(0xFFFFE14D),
  Color(0xFF2DE0D2),
  Color(0xFF8B6CFF),
];
const List<Color> _perkHuesOnPaper = [
  Color(0xFFD9A300),
  Color(0xFF00A99C),
  Color(0xFF6E3AFF),
];

/// What the paywall opens on, by the door it was opened from.
///
/// A reader who reached for the journey wanted to know how they are doing,
/// one who reached for the card after the fifth wanted the rest of the day,
/// one who reached for the archive wanted something they read: the first
/// thing each reads should be that, not one headline for everybody about
/// what the free plan already mostly gives.
enum PaywallVariant {
  /// How sure against how right, and whether the gap closes: the journey.
  record('A'),

  /// What the day Astute+ deals adds up to: every door not named here.
  outcome('B'),

  /// All five of the day, against the free day's two: the card after the
  /// fifth.
  five('C'),

  /// The days read, to open again: the archive.
  read('D'),

  /// Every course whole: a course's free lessons read, or its tile.
  paths('E'),

  /// The day's five read aloud, against the free day's first.
  listen('F'),

  /// The assistant on every card: Go deeper, and a question of one's own.
  ask('G'),

  /// Every book, against the week's: a book's page, its summary, its voice.
  books('H');

  const PaywallVariant(this.letter);

  /// How the paywall's numbers name it.
  final String letter;

  /// The variant [source] opens on. `calibration` is the record's own door
  /// in the paywall's numbers (see the README) and opens on the record,
  /// though no screen passes it today.
  static PaywallVariant of(String source) => switch (source) {
    'journey' || 'journey coach' || 'calibration' => record,
    'sixth card' => five,
    'archive' => read,
    'paths' || 'path' || 'path page' || 'goal' || 'course' || 'lesson' => paths,
    'listen' || kVoiceLimitSource => listen,
    'book' || 'books' || 'book idea' || 'book summary' || 'book audio' => books,
    'deeper why' || 'deeper views' || 'news ask' => ask,
    _ when source.startsWith('card ai ') => ask,
    _ => outcome,
  };
}

/// The reader's own numbers, once there are enough answers to say them
/// from (the floor the profile and the journey keep): how sure they say
/// they are on average and how often they are right, in whole percent, and
/// the signed gap between the two, positive when more sure than right.
({int sure, int right, double gap})? _readerNumbers(AppState app) {
  final int? gap = app.overconfidencePoints;
  final said = app.sureAgainstRight;
  if (app.calibratedAnswers < kCalibrationFloor ||
      gap == null ||
      said == null) {
    return null;
  }
  return (
    sure: said.sure.round(),
    right: said.right.round(),
    gap: gap.toDouble(),
  );
}

/// What a door opens on: the headline, the words in it painted in the
/// lights, and the line under it.
({String title, String mark, String line}) _opening(
  AppLocalizations l,
  PaywallVariant variant,
  AppState app,
) => switch (variant) {
  PaywallVariant.record => (
    title: l.paywallRecordTitle,
    mark: l.paywallRecordMark,
    line: switch (_readerNumbers(app)) {
      // Said the way the profile says it: within five points either way is
      // a match, and only past that is the reader over or under.
      (:final int sure, :final int right, :final double gap)
          when gap.abs().round() <= 5 =>
        l.elided(l.paywallRecordEven(sure, right)),
      (:final int sure, :final int right, :final double gap) when gap > 0 =>
        l.elided(l.paywallRecordOver(sure, right)),
      (:final int sure, :final int right, gap: _) => l.elided(
        l.paywallRecordUnder(sure, right),
      ),
      null => l.paywallRecordLine,
    },
  ),
  // The door everyone else comes in by opens on why the reader said they
  // want to learn, where they said it (lib/state/personal_answers.dart).
  PaywallVariant.outcome => switch (PersonalAnswers.current.why) {
    LearnWhy.work => (
      title: l.paywallWhyWorkTitle,
      mark: l.paywallWhyWorkMark,
      line: l.paywallOutcomeLine,
    ),
    LearnWhy.curiosity => (
      title: l.paywallWhyCuriousTitle,
      mark: l.paywallWhyCuriousMark,
      line: l.paywallOutcomeLine,
    ),
    LearnWhy.impress => (
      title: l.paywallWhyImpressTitle,
      mark: l.paywallWhyImpressMark,
      line: l.paywallOutcomeLine,
    ),
    null => (
      title: l.paywallOutcomeTitle,
      mark: l.paywallOutcomeMark,
      line: l.paywallOutcomeLine,
    ),
  },
  PaywallVariant.five => (
    title: l.paywallFiveTitle,
    mark: l.paywallFiveMark,
    line: l.paywallFiveDiff(kOwnCardsFree),
  ),
  PaywallVariant.read => (
    title: l.paywallReadTitle,
    mark: l.paywallReadMark,
    line: l.paywallReadLine,
  ),
  PaywallVariant.paths => (
    title: l.paywallPathsTitle,
    mark: l.paywallPathsMark,
    line: l.paywallPathsLine,
  ),
  PaywallVariant.listen => (
    title: l.paywallListenTitle,
    mark: l.paywallListenMark,
    line: l.paywallListenLine,
  ),
  PaywallVariant.ask => (
    title: l.paywallAskTitle,
    mark: l.paywallAskMark,
    line: l.paywallAskLine,
  ),
  PaywallVariant.books => (
    title: l.paywallBooksTitle,
    mark: l.paywallBooksMark,
    line: l.paywallBooksLine,
  ),
};

/// What the year comes to a month, in the store's own currency once it has
/// answered: an American reader saw "\$29.99" on the tile and "€2,49 a month"
/// under it. The store's figure first, then a twelfth of its price, then the
/// price written into the app. A twelfth worked out here is written the way
/// the reader's language writes money ([locale]), so an Italian reads
/// "2,50 €" under "29,99 €" rather than "€2.50".
String yearPerMonth({String? locale}) {
  final StoreProduct? year = Subscription.instance.yearly?.storeProduct;
  if (year == null) return _euros(kYearlyCents ~/ 12);
  final String? perMonth = year.pricePerMonthString;
  if (perMonth != null && perMonth.isNotEmpty) return perMonth;
  try {
    return NumberFormat.simpleCurrency(
      locale: locale,
      name: year.currencyCode,
    ).format(year.price / 12);
  } catch (_) {
    return _euros(kYearlyCents ~/ 12);
  }
}

/// The year against twelve months of the month, from the store's two prices
/// when it has both — the same currency, so the share is true wherever the
/// reader is — and from the prices written into the app before. Null when
/// the year saves nothing, so no badge claims it does.
int? yearlySaving() {
  final Subscription store = Subscription.instance;
  final double? year = store.yearly?.storeProduct.price;
  final double? month = store.monthly?.storeProduct.price;
  final int saving = year != null && month != null && month > 0
      ? (100 * (month * 12 - year) / (month * 12)).round()
      : kYearlySavingPercent;
  return saving > 0 ? saving : null;
}

/// What the store charges for [plan], or the price written into the app
/// when it has not answered — which only a debug build's paywall shows (see
/// Subscription.previewWithoutStore); a store build shows no price until
/// the store has given one.
String planPrice(Plan plan) {
  final Subscription store = Subscription.instance;
  final Package? package = plan == Plan.year ? store.yearly : store.monthly;
  if (package != null) return package.storeProduct.priceString;
  return _euros(plan == Plan.year ? kYearlyCents : kMonthlyCents);
}

/// How many days free [plan] starts with for this reader, or null when it
/// is charged today. The store's word when it has answered — its
/// introductory offer at no charge, for a reader it will still give it to
/// — and otherwise the plans as sold: the year starts with [kTrialDays],
/// the month is charged today. The button and the line under it never
/// promise a day the store will not give.
int? planFreeDays(Plan plan) {
  final Subscription store = Subscription.instance;
  if (plan == Plan.year) return store.trialDays;
  final Package? package = store.monthly;
  return package == null ? null : freeDaysOf(package);
}

/// The screen a purchase ends on (design 129a): what was bought, what it
/// does next, and one button to begin. Returns when the reader starts.
///
/// Shown by the paywall after a purchase the store confirmed, and — to see
/// it without paying — by the debug tools and the site's `?simulate=purchase`.
Future<void> showPurchaseSuccess(
  BuildContext context,
  AppState app, {
  required String source,
  Plan? plan,
  ValueListenable<bool?>? confirmed,
}) async {
  final l = context.l10n;
  final Plan bought = plan ?? app.plan;
  final String price = planPrice(bought);
  final String suffix = bought == Plan.year ? l.perYearShort : l.perMonthShort;
  final int? days = planFreeDays(bought);
  final DateTime now = DateTime.now();
  final DateTime renew = bought == Plan.year
      ? DateTime(now.year + 1, now.month, now.day)
      : DateTime(now.year, now.month + 1, now.day);
  final String locale = Localizations.localeOf(context).toString();
  String day(DateTime d) => formatDay(DateFormat.MMMd(locale), d);
  final String? end = days == null ? null : day(dayShift(now, days));
  final String name = app.name.trim();
  final String? first = name.isEmpty || name == 'You'
      ? null
      : name.split(RegExp(r'\s+')).first;
  // Today's five are the reader's own from now on — unless today's are
  // already read, and then it is tomorrow's.
  final bool tomorrow = app.dayClosed;
  final String welcome = switch (first) {
    null when tomorrow => l.successWelcomeTomorrow,
    null => l.successWelcome,
    final String n when tomorrow => l.successWelcomeTomorrowNamed(n),
    final String n => l.successWelcomeNamed(n),
  };
  final bool iOS = Theme.of(context).platform == TargetPlatform.iOS;
  Analytics.capture('purchase success shown', {
    'source': source,
    'plan': bought.name,
    'trial': days != null,
    'waiting': confirmed != null && confirmed.value != true,
  });
  // Asked for again here for a screen opened without the paywall — the
  // debug tools, the site — and already done when the paywall opened it.
  unawaited(PurchaseSuccessScreen.precache());
  await Navigator.of(context).push(
    PageRouteBuilder<void>(
      // A short fade: the take starts as the store's sheet goes.
      transitionDuration: const Duration(milliseconds: 150),
      reverseTransitionDuration: const Duration(milliseconds: 150),
      pageBuilder: (context, _, _) => PurchaseSuccessScreen(
        // What happened, as it happened: a free trial is not a purchase,
        // and nothing was paid today.
        title: end != null ? l.trialStartedTitle : l.purchaseComplete,
        welcome: welcome,
        planName: l.successPlanName(
          bought == Plan.year ? l.planYearly : l.planMonthly,
        ),
        planLine: l.elided(
          end != null
              ? l.successFreeUntil(end, price, suffix)
              : l.successRenewsLine(day(renew), price, suffix),
        ),
        foot: l.elided(
          end != null
              ? l.successFootFirstCharge(end)
              : l.successFootRenews(day(renew)),
        ),
        onReceipt: () => openLink(
          iOS ? kAppStoreSubscriptionsUrl : kGooglePlaySubscriptionsUrl,
        ),
        confirmed: confirmed,
      ),
      transitionsBuilder: (context, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

/// Astute+.
///
/// Prices come from the store, so what is shown is what the reader's store
/// will actually charge, in their currency. Until it has answered there is
/// no price on screen at all: the paywall says it is asking, and when the
/// store cannot be reached it says that, with a way to try again. A price
/// written into the app is shown only by a debug build, which has no store
/// to ask (Subscription.previewWithoutStore).
///
/// Pushed over the screen whose door opened it — the card after the fifth,
/// Profile, a locked feature — and never part of the first run: a new
/// reader goes from the subjects to their first cards with nothing in
/// between.
class PaywallScreen extends StatefulWidget {
  final AppState app;

  /// What the reader reached for to end up here. Required, and a plain word
  /// rather than a default, because "where did they come from" is the only
  /// question a paywall's numbers ever really answer — and a default would be
  /// a fifth of the traffic labelled `unknown` within a week.
  final String source;

  const PaywallScreen({super.key, required this.app, required this.source});

  /// The web's paywall on a phone's engine, which is never the web's, for
  /// the camera that photographs it (tool/money_shots.dart). False
  /// everywhere else.
  @visibleForTesting
  static bool webForShots = false;

  /// Whether this is the web's paywall, which sells nothing.
  static bool get _web => kIsWeb || webForShots;

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  /// The plan picked as the paywall opens: the server's, where it names
  /// one, else the reader's own.
  late Plan _plan = switch (PaywallRemote.plan()) {
    'year' => Plan.year,
    'month' => Plan.month,
    _ => widget.app.plan,
  };

  /// Whether the answers by Claude are on for this reader: the assistant
  /// and the coach are offered only then.
  bool get _ai =>
      cardAiOn(widget.app, Localizations.localeOf(context).languageCode);

  /// Whether the day's cards and the books are read aloud here: the server
  /// has a switch for each, and the line that sells them names both.
  bool get _listen => widget.app.listenOn && widget.app.bookAudioOn;

  /// How long the offer was on screen, how it was left, and how often the
  /// reader went between the plans — the three things a paywall's own
  /// numbers are made of.
  final Stopwatch _open = Stopwatch()..start();
  String _leftBy = 'back';
  int _planChanges = 0;

  /// True from the press that starts a purchase until the store answers:
  /// the button says so and takes no second press. A second press used to
  /// start a second purchase, and one sandbox purchase was counted twice.
  bool _buying = false;

  /// Whether the store has answered the purchase under way.
  bool _answered = false;

  /// The answer the screen a purchase ends on waits for, when it went up
  /// before the store answered: null until it does, then yes or no.
  ValueNotifier<bool?>? _confirming;

  /// That screen, until it closes.
  Future<void>? _waited;

  /// D's second step, the plans over the page, is up.
  bool _plansUp = false;

  Subscription get _store => Subscription.instance;

  /// What this door opens on.
  PaywallVariant get _variant => PaywallVariant.of(widget.source);

  /// What the paywall can show of the plans: the store's own, a debug
  /// build's plans as sold (see Subscription.previewWithoutStore), the
  /// web's word that Astute+ is in the app, or where the store stands.
  _Offer get _offer {
    if (_store.answer == StoreAnswer.ready) return _Offer.plans;
    if (PaywallScreen._web) return _Offer.inTheApp;
    if (Subscription.previewWithoutStore) return _Offer.preview;
    return _store.answer == StoreAnswer.asking
        ? _Offer.asking
        : _Offer.unreachable;
  }

  /// The store as the strings name it.
  static String get _storeName =>
      defaultTargetPlatform == TargetPlatform.iOS ? 'apple' : 'google';

  @override
  void initState() {
    super.initState();
    // A store that has not answered is asked again as the paywall opens:
    // the reader is here to look at the prices.
    unawaited(_store.reloadOffering());
    // And the screen a purchase ends on has its pictures ready before it is
    // needed, so its first frames are whole.
    unawaited(PurchaseSuccessScreen.precache());
    Analytics.capture('paywall shown', {
      'source': widget.source,
      // Which opening the door gave, and whether the reader has numbers of
      // their own to be told: on the record's door they are the line under
      // the headline; on any other, they count who could have been told.
      'variant': _variant.letter,
      'has_number': _readerNumbers(widget.app) != null,
      'plan_shown': _plan.name,
      // Whether the store's prices are on screen. A conversion rate measured
      // against a paywall that could not sell is not a conversion rate.
      'store_answered': _store.answer == StoreAnswer.ready,
      'store': _store.answer.name,
    });
  }

  /// Readers' reviews, the server's, each on the phones of the store it was
  /// left on; while it has none, none, but for the stand-ins a debug build
  /// shows the layout with.
  static List<PaywallReview> _reviewsIn(String language) {
    final List<PaywallReview> left = PaywallRemote.reviews(language);
    if (left.isEmpty) {
      return [
        for (final PaywallReview r in kPaywallReviews)
          if (!r.placeholder || kDebugMode) r,
      ];
    }
    return [
      for (final PaywallReview r in left)
        if (PaywallScreen._web || r.store == _storeName) r,
    ];
  }

  String _priceFor(Plan plan) => planPrice(plan);

  int? _freeDays(Plan plan) => planFreeDays(plan);

  /// The plans there are to choose between: both, unless the store put
  /// only one on sale — a plan the store does not sell is not shown at a
  /// price written into the app.
  List<Plan> get _plansOnSale => _offer == _Offer.preview
      ? Plan.values
      : [
          if (_store.yearly != null) Plan.year,
          if (_store.monthly != null) Plan.month,
        ];

  /// The plan on screen: the one picked, or the one on sale when only one
  /// is.
  Plan get _shown {
    final List<Plan> sale = _plansOnSale;
    return sale.isEmpty || sale.contains(_plan) ? _plan : sale.first;
  }

  String get _cta {
    final l = context.l10n;
    if (widget.app.paidPlus) return l.plusIsActive;
    if (_buying) return l.oneMoment;
    final Plan plan = _shown;
    final int? days = _freeDays(plan);
    final PaywallLook look = DebugLooks.paywallPicked;
    if (look == PaywallLook.a || look == PaywallLook.c) {
      // Apple wants the amount billed to be the clearest price: the button
      // says the free days and what follows them, never only "0".
      if (days == null) return l.paywallContinue;
    }
    final String suffix = plan == Plan.year ? l.perYearShort : l.perMonthShort;
    final String price = _priceFor(plan);
    return days != null
        ? l.tryFreeThen(days, price, suffix)
        : l.subscribeFor(price, suffix);
  }

  /// The package for the plan on screen, if the store has offered one.
  Package? get _package => _shown == Plan.year ? _store.yearly : _store.monthly;

  @override
  void dispose() {
    _scrolled.dispose();
    Analytics.capture('paywall closed', {
      'source': widget.source,
      'left_by': _leftBy,
      'ms_open': _open.elapsedMilliseconds,
      'plan': _plan.name,
      'plan_changes': _planChanges,
      'is_plus': widget.app.isPlus,
    });
    super.dispose();
  }

  void _pick(Plan plan) {
    if (plan == _plan || _buying) return;
    _planChanges += 1;
    Analytics.capture('paywall plan selected', {
      'source': widget.source,
      'plan': plan.name,
      'from': _plan.name,
      'ms_open': _open.elapsedMilliseconds,
    });
    setState(() => _plan = plan);
    widget.app.setPlan(plan);
  }

  void _leaveBy(String how) {
    _leftBy = how;
    _leave();
  }

  void _openLink(String which, String url) {
    Analytics.capture('paywall link opened', {
      'source': widget.source,
      'link': which,
    });
    openLink(url);
  }

  /// The way out. Every door pushes the paywall over the screen it was
  /// opened from, so it pops itself.
  void _leave() => Navigator.of(context).pop();

  void _say(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _start() async {
    if (_buying) return;
    final Plan plan = _shown;
    final Package? package = _package;
    Analytics.capture('purchase started', {
      'source': widget.source,
      'plan': plan.name,
      'has_package': package != null,
    });

    // No store to buy from. Only a debug build gets here — anywhere else the
    // button is not on screen until the store has answered — and there it
    // unlocks Astute+ on the phone, so the screens behind it can be seen,
    // and says so rather than let it look like a purchase.
    if (package == null) {
      if (!Subscription.previewWithoutStore) return;
      await widget.app.startPlusTrial();
      if (!mounted) return;
      _say('Astute+ is on for this phone, without a store: a debug build.');
      _leaveBy('unlocked without a store');
      return;
    }

    setState(() => _buying = true);
    final Future<PurchaseOutcome> asked = _store.buy(package);
    _watchTheSheet(plan, asked);
    final outcome = await asked;
    _answered = true;
    Analytics.capture('purchase ended', {
      'source': widget.source,
      'plan': plan.name,
      'outcome': outcome.name,
      'product': package.storeProduct.identifier,
      'price': package.storeProduct.price,
      'currency': package.storeProduct.currencyCode,
      'trial': package.storeProduct.introductoryPrice?.price == 0,
      'ms_open': _open.elapsedMilliseconds,
      'plan_changes': _planChanges,
    });
    if (!mounted) return;
    final ValueNotifier<bool?>? confirming = _confirming;
    final Future<void>? waited = _waited;
    _confirming = null;
    _waited = null;
    switch (outcome) {
      case PurchaseOutcome.bought:
        // The answer to the purchase comes at once: the screen it ends on is
        // pushed while the plan is still being written down, and the plan is
        // waited for only on the way out. Nothing on that screen reads it.
        // When that screen is already up, waiting on the answer, the answer
        // starts its take instead.
        final Future<void> applied = widget.app.applyEntitlement(true);
        if (confirming != null && waited != null) {
          confirming.value = true;
          await waited;
        } else {
          await _celebrate(plan);
        }
        await applied;
        if (mounted) _leaveBy('bought');
        return;
      case PurchaseOutcome.cancelled:
      case PurchaseOutcome.pending:
      case PurchaseOutcome.failed:
        // Nothing to celebrate: a screen waiting on the answer closes first,
        // and the paywall says what it says without it.
        if (confirming != null && waited != null) {
          confirming.value = false;
          await waited.timeout(const Duration(seconds: 1), onTimeout: () {});
          if (!mounted) return;
        }
    }
    if (!mounted) return;
    switch (outcome) {
      case PurchaseOutcome.bought:
        return;
      case PurchaseOutcome.cancelled:
        break;
      case PurchaseOutcome.pending:
        // Waiting on someone's approval: said as that, and the store says
        // when it goes through.
        _say(context.l10n.purchasePending);
        _leaveBy('pending');
        return;
      case PurchaseOutcome.failed:
        _say(context.l10n.thatDidNotGoThrough);
    }
    setState(() => _buying = false);
  }

  /// The screen a purchase ends on (design 129a). Returns when the reader
  /// starts.
  Future<void> _celebrate(Plan plan) => showPurchaseSuccess(
    context,
    widget.app,
    source: widget.source,
    plan: plan,
  );

  /// The store's sheet sits over the app while the reader pays: the app is
  /// away until it goes. When it has gone and the store has not answered
  /// within [_answerSoon] — a reader who backed out is answered at once; one
  /// who paid waits on the store's servers and RevenueCat's for a few
  /// seconds more — the screen a purchase ends on goes up on that wait, with
  /// no cross to leave by, and the answer, when it comes, starts its take or
  /// closes it. A purchase answered sooner never shows the wait.
  void _watchTheSheet(Plan plan, Future<PurchaseOutcome> answer) {
    _answered = false;
    bool away = false;
    Timer? soon;
    late final AppLifecycleListener watch;
    void open() {
      if (_answered || !mounted || _confirming != null) return;
      final ValueNotifier<bool?> confirmed = ValueNotifier<bool?>(null);
      _confirming = confirmed;
      _waited = showPurchaseSuccess(
        context,
        widget.app,
        source: widget.source,
        plan: plan,
        confirmed: confirmed,
      );
      // A wait that ran long, and the reader who went on from it: the
      // paywall goes too. Astute+ turns on when the store's answer comes,
      // with nobody waiting for it here (main.dart listens for it).
      _waited!.then((_) {
        if (!_answered && mounted) _leaveBy('went on while confirming');
      });
    }

    watch = AppLifecycleListener(
      onStateChange: (state) {
        if (state != AppLifecycleState.resumed) {
          away = true;
          soon?.cancel();
        } else if (away) {
          soon?.cancel();
          soon = Timer(_answerSoon, open);
        }
      },
    );
    answer.whenComplete(() {
      soon?.cancel();
      watch.dispose();
    });
  }

  /// How long after the store's sheet has gone an answer still counts as
  /// at once: a reader who backed out is answered well within it.
  static const Duration _answerSoon = Duration(milliseconds: 400);

  /// Google Play's reviewers cannot pay, so they type the code Play Console
  /// gave them. In English, as Google asks, and shown to nobody else: the
  /// badge only listens for a long press on Android.
  Future<void> _askReviewCode() async {
    final String? code = await showDialog<String>(
      context: context,
      builder: (context) => const _ReviewCodeDialog(),
    );
    if (code == null || code.trim().isEmpty || !mounted) return;
    final bool open = await _store.redeemReviewCode(code);
    if (!mounted) return;
    if (!open) {
      _say('That code is not right.');
      return;
    }
    await widget.app.applyEntitlement(true);
    if (!mounted) return;
    _say('Astute+ is on for this device.');
    _leaveBy('review access');
  }

  /// Apple requires a way back to something already paid for, and a reader
  /// on a new phone needs it before they will trust the first purchase. It
  /// is on screen whether or not the plans have come: it needs none of
  /// them.
  Future<void> _restore() async {
    final RestoreOutcome outcome = await _store.restore();
    Analytics.capture('purchases restored', {
      'found': outcome == RestoreOutcome.restored,
      'outcome': outcome.name,
    });
    if (!mounted) return;
    if (outcome == RestoreOutcome.restored) {
      await widget.app.applyEntitlement(true);
    }
    if (!mounted) return;
    final l = context.l10n;
    _say(switch (outcome) {
      RestoreOutcome.restored => l.plusIsBack,
      RestoreOutcome.nothing => l.nothingToRestore,
      RestoreOutcome.unreachable => l.storeUnreachable(_storeName),
    });
  }

  @override
  Widget build(BuildContext context) => ScreenView(
    name: 'paywall',
    // Nothing of a small player over the button to buy or the links under
    // it (the owner, December 2026: a story's player stood over both).
    child: PlayerAway(
      // The store can answer while the screen is open — a try after a
      // wait, Try again — and the plans come in when it does. A look picked
      // in the developer tools shows at once.
      child: ListenableBuilder(
        listenable: Listenable.merge([_store, DebugLooks.paywall]),
        builder: (context, _) => _page(context),
      ),
    ),
  );

  /// How far the page has gone from its top: the edge under the status bar
  /// and the way out grows in with it.
  final ValueNotifier<double> _scrolled = ValueNotifier<double>(0);

  bool _onScroll(ScrollMetrics m, int depth) {
    if (depth == 0 && m.axis == Axis.vertical) {
      _scrolled.value = m.pixels - m.minScrollExtent;
    }
    return false;
  }

  /// The badge, and the way out.
  Widget _topRow(BuildContext context, {bool quiet = false}) {
    final l = context.l10n;
    final p = context.p;
    final Widget badge = GestureDetector(
      // Google Play's reviewers get in here with the code Play Console
      // gives them; see review_access.dart.
      onLongPress: reviewCodeOffered ? _askReviewCode : null,
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: p.inverse,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          l.plusNameCaps,
          style: AppText.label(
            size: 12,
            weight: FontWeight.w700,
            spacing: 2.4,
            height: 1,
            color: p.onInverse,
          ),
        ),
      ),
    );
    final Widget close = GlassRound(
      symbol: GlassRound.close,
      label: l.closeLabel,
      onPressed: () => _leaveBy('close'),
      size: 44,
      iconSize: 16,
      fallback: Semantics(
        button: true,
        label: l.closeLabel,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _leaveBy('close'),
          // A finger's room around a mark drawn smaller.
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.ink.withValues(alpha: 0.06),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: p.ink.withValues(alpha: 0.6),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (!quiet) return Row(children: [badge, const Spacer(), close]);
    // The way out at the top left, where a reader looks for it, in the
    // glass of the app's other ways out: Apple's own on iOS 26, glass
    // drawn by hand before it, the raised ground with a hairline where
    // there is no glass. It floats over the page, which runs on under it,
    // so it is never a hole in it. The name at the right, on the button's
    // centre line, quiet, where it does not pull the eye from the offer.
    final Widget mark = Icon(
      Icons.close_rounded,
      size: 17,
      color: p.ink.withValues(alpha: 0.8),
    );
    return SizedBox(
      height: _headRow,
      child: Row(
        children: [
          GlassRound(
            key: const ValueKey('paywall-close'),
            symbol: GlassRound.close,
            label: l.closeLabel,
            onPressed: () => _leaveBy('close'),
            size: 44,
            iconSize: 17,
            fallback: Semantics(
              button: true,
              label: l.closeLabel,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _leaveBy('close'),
                child: SizedBox.square(
                  dimension: 44,
                  child: Center(
                    child: SizedBox.square(
                      dimension: 40,
                      child: LiquidGlass(
                        circle: true,
                        child: Center(child: mark),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Spacer(),
          GestureDetector(
            onLongPress: reviewCodeOffered ? _askReviewCode : null,
            child: Text(
              l.plusNameCaps,
              style: AppText.label(
                size: 12,
                weight: FontWeight.w700,
                spacing: 2.4,
                height: 1,
                color: p.ink.withValues(alpha: 0.55),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The row of the way out and the name: a finger's height.
  static const double _headRow = 44;

  /// The page's ground: its colour and, over it, the three lights at its
  /// top, laid from the top left of the screen. Drawn again, through the
  /// edge under the status bar, as the ground the page dissolves into.
  Widget _ground(BuildContext context, Animation<double> drift) => Stack(
    fit: StackFit.expand,
    clipBehavior: Clip.hardEdge,
    children: [
      ColoredBox(color: context.p.surface),
      Positioned(
        left: -80,
        top: -60,
        width: 560,
        height: 380,
        child: _Lights(drift: drift),
      ),
    ],
  );

  /// What Apple requires beside a subscription, always on screen: a way
  /// back to something already paid for — which needs no plans, so it is
  /// there while the store is not — and the terms and the privacy policy.
  /// The web has no store to restore from.
  Widget _links(BuildContext context, {required bool short}) => _FootLinks(
    short: short,
    onRestore: PaywallScreen._web ? null : _restore,
    onTerms: () => _openLink('terms', termsUrlFor(defaultTargetPlatform)),
    onPrivacy: () => _openLink('privacy', kPrivacyUrl),
  );

  Widget _page(BuildContext context) {
    final PaywallLook look = DebugLooks.paywallPicked;
    // The page that ships (C) and A are one page now: everything needed to
    // buy on the first screen, the rest of the case under the fold. C keeps
    // its opening on the reader's own goal.
    if (look != PaywallLook.a && look != PaywallLook.c) {
      return _lookPage(context, look);
    }
    final l = context.l10n;
    final p = context.p;
    final double homeBar = MediaQuery.viewPaddingOf(context).bottom;
    final double scale = MediaQuery.textScalerOf(context).scale(100) / 100;
    // One screen with nothing to scroll, up to a little past the default
    // text size. Past that the words need more than one screen has, and
    // the page scrolls, everything at its full size, rather than cut the
    // price, the terms or the way out.
    final bool oneScreen = scale <= 1.5;
    // A short phone — an SE, or a test's 800 by 600 — sets the headline and
    // the air around it a size smaller, so the perks keep room for all three
    // under the line the door adds and the trial's days over the links.
    final bool short =
        MediaQuery.sizeOf(context).height -
            MediaQuery.paddingOf(context).vertical <
        700;

    final Widget top = _topRow(context, quiet: true);
    final String locale = Localizations.localeOf(context).toString();
    final DateTime target = dayShift(_today, _pathDays);

    // The outcome, with a day on it: sharper by a month eight weeks from
    // today, the plan it takes under it, made of the reader's own subjects
    // where they leaned towards some, and the day the path ends.
    final String? subjects = _subjectsSaid(l, leaningSubjects(widget.app));
    final String month = DateFormat.MMMM(locale).format(target);
    final bool show = kPaywallShowFlag.on(
      widget.app.remoteContext(l.localeName),
    );
    final List<Widget> opener = show
        ? const []
        : [
            SizedBox(height: short ? 4 : 10),
            _Headline(
              key: const ValueKey('paywall-headline'),
              text: l.paywallHeroTitle(month),
              mark: month,
              size: short
                  ? 36
                  : MediaQuery.sizeOf(context).height >= 860
                  ? 46
                  : 42,
            ),
            Padding(
              padding: EdgeInsets.only(top: short ? 8 : 12),
              child: FitText(
                subjects == null
                    ? l.paywallHeroPlanPlain
                    : l.paywallHeroPlan(subjects),
                key: const ValueKey('paywall-line'),
                maxLines: 2,
                minSize: 12.5,
                style: AppText.body(
                  size: short ? 14 : 15.5,
                  weight: FontWeight.w500,
                  height: 1.35,
                  color: p.ink.withValues(alpha: 0.66),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: short ? 14 : 20),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: _FinishPill(
                  key: const ValueKey('paywall-finish'),
                  text: l.paywallFinishBy(
                    formatDay(DateFormat.MMMMd(locale), target),
                  ),
                ),
              ),
            ),
          ];

    final _Offer offer = _offer;
    final bool canBuy = offer == _Offer.plans || offer == _Offer.preview;
    final int? trialDays = canBuy && !widget.app.paidPlus
        ? _freeDays(_shown)
        : null;
    final Widget plans = canBuy
        ? _planRows(context, short: short)
        : _StorePanel(
            key: const ValueKey('paywall-store'),
            offer: offer,
            storeName: _storeName,
            onTryAgain: () => _store.reloadOffering(),
          );

    // Under the fold, for the reader who wants to be sure: what the free
    // plan has and what Astute+ adds, how the free days go, what they get,
    // readers' words, and the questions people ask before they start a
    // trial. In the server's order, and without what it leaves out
    // (PaywallRemote.below).
    final List<String> under = PaywallRemote.below();
    final List<Widget> below = [
      for (final (int i, String part) in under.indexed)
        ..._under(
          l,
          part,
          after: i == 0 ? null : under[i - 1],
          days: trialDays,
        ),
      const SizedBox(height: 28),
    ];

    final List<Widget> foot = [
      if (canBuy) ...[
        if (!widget.app.paidPlus)
          _TrustLine(
            key: const ValueKey('paywall-cancel'),
            text: trialDays != null
                ? l.paywallCancelBefore(
                    formatDay(
                      DateFormat.MMMMd(locale),
                      dayShift(_today, trialDays),
                    ),
                  )
                : l.cancelAnyTime,
          ),
        SizedBox(height: short ? 8 : 12),
        _buyButton(context, short: short),
        if (widget.app.paidPlus)
          _manageLink(context)
        else
          const _RenewalTerms(key: ValueKey('paywall-terms')),
      ],
      _links(context, short: short),
    ];
    // The page runs on to the top of the screen, under the way out and the
    // status bar, as an Apple page runs under its bar: what scrolls up goes
    // soft and dissolves into the page's own ground, lights and all, over
    // the status bar and the row of the way out ([TopEdge]), never cut at a
    // line under them. At the top nothing is under them, and nothing shows.
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final double headTop = safe.top + 6;
    final double headFoot = headTop + _headRow;
    // The edge reaches a little past the row's foot, so the row stands on
    // it rather than at its end.
    final double edge = headFoot + 16;
    return Scaffold(
      backgroundColor: p.surface,
      body: _Drift(
        builder: (context, drift) => Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(child: _ground(context, drift)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: NotificationListener<ScrollMetricsNotification>(
                    onNotification: (n) => _onScroll(n.metrics, n.depth),
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (n) => _onScroll(n.metrics, n.depth),
                      child: _FadeFoot(
                        top: false,
                        fold: show ? _fold : null,
                        child: MediaQuery.removePadding(
                          context: context,
                          removeTop: true,
                          removeBottom: true,
                          child: LayoutBuilder(
                            builder: (context, view) => SingleChildScrollView(
                              key: const ValueKey('paywall-scroll'),
                              padding: EdgeInsets.fromLTRB(
                                22 + safe.left,
                                headFoot,
                                22 + safe.right,
                                0,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // The top fold: everything needed to buy,
                                  // on one screen.
                                  if (show)
                                    _showFold(
                                      l,
                                      height: view.maxHeight - headFoot,
                                      short: short,
                                      plans: plans,
                                    )
                                  else ...[
                                    ...opener,
                                    SizedBox(height: short ? 12 : 18),
                                    plans,
                                    _MoreBelow(short: short),
                                  ],
                                  ...below,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Pinned: the promise, the button and the links never
                // scroll away.
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    22 + safe.left,
                    6,
                    22 + safe.right,
                    safe.bottom + (homeBar > 0 ? 0 : 16),
                  ),
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: oneScreen ? 1.25 : 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: foot,
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: edge,
              child: IgnorePointer(
                child: ValueListenableBuilder<double>(
                  valueListenable: _scrolled,
                  builder: (context, scrolled, _) => TopEdge(
                    key: const ValueKey('paywall-top-edge'),
                    ground: p.surface,
                    rest: safe.top,
                    // In with the first points of scroll, whole by the
                    // time the opening's first line reaches the row.
                    strength: (scrolled / 40).clamp(0.0, 1.0),
                    backdrop: _ground(context, drift),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 16 + safe.left,
              right: 22 + safe.right,
              top: headTop,
              child: top,
            ),
          ],
        ),
      ),
    );
  }

  /// A part of the page under its first screen, by its name in
  /// [PaywallRemote.under]: nothing for the free days' timeline where the
  /// store gives none ([days]), nor for readers' words while there are none.
  /// [after] is the part it stands under.
  List<Widget> _under(
    AppLocalizations l,
    String part, {
    required String? after,
    required int? days,
  }) {
    switch (part) {
      case 'timeline':
        if (days == null) return const [];
        return [
          _SectionTitle(l.paywallTrialHowTitle),
          _FoldTimeline(
            key: const ValueKey('paywall-timeline'),
            today: _today,
            days: days,
            remind: _canRemind,
          ),
        ];
      case 'features':
        return [
          _SectionTitle(l.paywallGetTitle),
          KeyedSubtree(
            key: const ValueKey('paywall-features'),
            child: _FeatureList(
              features: _features(l, _variant, ai: _ai, listen: _listen),
            ),
          ),
        ];
      case 'science':
        return [
          // Close under what Astute+ gives, which it is the evidence for;
          // a part of its own anywhere else.
          SizedBox(height: after == 'features' ? 14 : 28),
          const _ScienceLine(key: ValueKey('paywall-science')),
        ];
      case 'compare':
        return [
          _SectionTitle(l.paywallCompareTitle),
          _Compare(
            key: const ValueKey('paywall-compare'),
            rows: [
              (Icons.layers_rounded, l.paywallCompareDaily, true),
              (Icons.menu_book_rounded, l.paywallCompareWeekly, true),
              if (_ai) (Icons.forum_rounded, l.perkAskTitle, false),
              (Icons.local_library_rounded, l.perkShelvesTitle, false),
              (Icons.auto_awesome_rounded, l.perkOwnFiveTitle, false),
              if (_listen) (Icons.headphones_rounded, l.perkListenTitle, false),
              if (_ai) (Icons.event_note_rounded, l.perkCoachTitle, false),
              (Icons.insights_rounded, l.perkGapTitle, false),
              (Icons.history_rounded, l.perkReadTitle, false),
            ],
          ),
        ];
      case 'reviews':
        // Readers' own words, from the store. Stand-ins for the layout show
        // only in a debug build, never as if a reader wrote them.
        final List<PaywallReview> reviews = _reviewsIn(l.localeName);
        if (reviews.isEmpty) return const [];
        return [
          _SectionTitle(l.paywallReviewsTitle),
          _Reviews(key: const ValueKey('paywall-reviews'), reviews: reviews),
        ];
      case 'faq':
        return [
          _SectionTitle(l.paywallFaqTitle),
          _Faq(
            key: const ValueKey('paywall-faq'),
            items: [
              (l.paywallFaqIncludeQ, l.paywallFaqIncludeA),
              (l.paywallFaqRefundQ, l.paywallFaqRefundA),
              (l.paywallFaqForgetQ, l.paywallFaqForgetA),
              (l.paywallFaqCancelQ, l.paywallFaqCancelA),
              (l.paywallFaqBeginnerQ, l.paywallFaqBeginnerA),
              (l.paywallFaqMissQ, l.paywallFaqMissA),
            ],
          ),
        ];
    }
    return const [];
  }

  /// The first screen where it shows what it sells
  /// (lib/screens/paywall_show.dart), [height] tall and whole on the screen:
  /// the hand; the door's words, the line that says the difference and two
  /// things more, the server's where it gives some; the plans.
  Widget _showFold(
    AppLocalizations l, {
    required double height,
    required bool short,
    required Widget plans,
  }) {
    final p = context.p;
    final Size screen = MediaQuery.sizeOf(context);
    final made = _madeFor(l, _variant, widget.app);
    final remote = PaywallRemote.headline(widget.source, l.localeName);
    final List<_Feature> points = _pointsOf(
      l,
      _variant,
      ai: _ai,
      listen: _listen,
    );
    return _FirstFold(
      key: _fold,
      height: height,
      short: short,
      most: math.min(
        kPaywallShowTall.value.toDouble(),
        _ShowHand.tallestOn(screen.width),
      ),
      hand: _ShowHand(key: const ValueKey('paywall-show'), card: _handCard),
      words: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Headline(
            key: const ValueKey('paywall-headline'),
            text: remote?.title ?? made.title,
            mark: remote == null ? made.mark : remote.mark ?? '',
            size: short
                ? 30
                : screen.height >= 900
                ? 40
                : 36,
          ),
          SizedBox(height: short ? 6 : 10),
          _DoorLine(
            // The door's own, and never the plan made of the reader's
            // subjects: that one says what is given and not what is added.
            remote?.line ?? _opening(l, _variant, widget.app).line,
            key: const ValueKey('paywall-line'),
            style: AppText.body(
              size: short ? 14.5 : 15.5,
              weight: FontWeight.w500,
              height: 1.35,
              color: p.ink.withValues(alpha: 0.7),
            ),
          ),
          if (points.isNotEmpty) ...[
            SizedBox(height: short ? 9 : 15),
            _ShowPoints(
              key: const ValueKey('paywall-points'),
              points: points,
              short: short,
            ),
          ],
        ],
      ),
      plans: plans,
      more: _MoreBelow(short: short),
    );
  }

  /// Where the first screen stands, for the page's foot to know whether all
  /// of it is on the screen ([_FadeFoot]).
  final GlobalKey _fold = GlobalKey();

  /// The hand's card, picked once: going through the bank is not for every
  /// frame.
  late final Pill? _handCard = _showCard(context, widget.app);

  /// The weeks a path to sharper takes: the headline's month and the
  /// pill's day are this many days from today.
  static const int _pathDays = 56;

  /// Today, at midnight. A day is added to it with [dayShift], on the
  /// calendar: fourteen times 24 hours fall a day short of the day they mean
  /// when the clocks go back.
  DateTime get _today {
    final DateTime now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// The plans one under the other, full width, the year first and
  /// picked: what it comes to a month under its name, its price at the
  /// right, and what it saves on a chip. Its free days are the button's to
  /// say, once.
  Widget _planRows(BuildContext context, {required bool short}) {
    final l = context.l10n;
    final String locale = Localizations.localeOf(context).toString();
    final List<Plan> sale = _plansOnSale;
    final Plan shown = _shown;
    final bool lined = kPaywallShowFlag.on(
      widget.app.remoteContext(l.localeName),
    );
    // The rows grow with the reader's text only so far: past that a name
    // would break a letter a line beside its price.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Column(
        key: const ValueKey('paywall-plans'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (int i, Plan plan) in [
            ...sale.where((x) => x == Plan.year),
            ...sale.where((x) => x != Plan.year),
          ].indexed) ...[
            if (i > 0) SizedBox(height: short ? 8 : 10),
            if (plan == Plan.year)
              _PlanRow(
                lined: lined,
                short: short,
                key: const ValueKey('paywall-plan-year'),
                label: l.planYearly,
                sub: l.aMonth(yearPerMonth(locale: locale)),
                price: '${_priceFor(Plan.year)}${l.perYearShort}',
                chip: sale.length < 2
                    ? null
                    : switch (yearlySaving()) {
                        final int saving => l.savePercent(saving),
                        null => null,
                      },
                selected: shown == Plan.year,
                onTap: () => _pick(Plan.year),
              )
            else
              _PlanRow(
                lined: lined,
                short: short,
                key: const ValueKey('paywall-plan-month'),
                label: l.planMonthly,
                sub: l.paywallBilledMonthly,
                price: '${_priceFor(Plan.month)}${l.perMonthShort}',
                selected: shown == Plan.month,
                onTap: () => _pick(Plan.month),
              ),
          ],
        ],
      ),
    );
  }

  /// The plans on sale, each a tile: the year with what it comes to a
  /// month and what it saves against the month, and the month.
  List<Widget> _planTiles(BuildContext context) {
    final l = context.l10n;
    final List<Plan> sale = _plansOnSale;
    final Plan shown = _shown;
    return [
      for (final Plan plan in sale)
        plan == Plan.year
            ? _PlanTile(
                label: l.planYearly,
                price: _priceFor(Plan.year),
                per: l.perYearShort,
                note: l.aMonth(
                  yearPerMonth(
                    locale: Localizations.localeOf(context).toString(),
                  ),
                ),
                badge: sale.length < 2
                    ? null
                    : switch (yearlySaving()) {
                        final int saving => l.savePercent(saving),
                        null => null,
                      },
                selected: shown == Plan.year,
                onTap: () => _pick(Plan.year),
              )
            : _PlanTile(
                label: l.planMonthly,
                price: _priceFor(Plan.month),
                per: l.perMonthShort,
                note: l.paywallBilledMonthly,
                selected: shown == Plan.month,
                onTap: () => _pick(Plan.month),
              ),
    ];
  }

  /// The button. Sixty high on a five-point edge: the face and its edge
  /// together are sixty-five — five less on a short phone, where the small
  /// print under it needs the room. Now and then a glint crosses it, in the
  /// headline's three colours: the one thing on the screen that moves on
  /// its own after the opening, and it moves on the thing to press.
  Widget _buyButton(
    BuildContext context, {
    required bool short,
    Key key = const ValueKey('paywall-buy'),
    String? label,
    VoidCallback? onPressed,
    bool accent = false,
  }) {
    final p = context.p;
    final bool dark = p.isDark;
    final bool still = widget.app.paidPlus || _buying;
    if (accent) {
      return ChunkyButton(
        key: key,
        label: label ?? _cta,
        height: short ? 58 : 62,
        depth: 0,
        radius: 20,
        labelSize: 17,
        labelSpacing: 0.2,
        fill: _accent(p),
        ink: _onAccent(p),
        edge: _accent(p),
        shadow: const [],
        onPressed: still ? null : (onPressed ?? _start),
      );
    }
    return _Sheen(
      on: !still,
      face: short ? 60 : 65,
      radius: 22,
      colours: dark ? _perkHues : _perkHuesOnPaper,
      child: ChunkyButton(
        key: key,
        label: label ?? _cta,
        height: short ? 60 : 65,
        // Flat: no edge under the face, only a soft light shadow.
        depth: 0,
        radius: 22,
        labelSize: 16.5,
        labelSpacing: 0.3,
        fill: p.inverse,
        ink: p.onInverse,
        edge: dark ? const Color(0xFFA8A59D) : null,
        shadow: [
          if (dark)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
        ],
        onPressed: still ? null : (onPressed ?? _start),
      ),
    );
  }

  /// Where a reader already on Astute+ is sent: the store's own place for
  /// their plan.
  Widget _manageLink(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () {
      Analytics.capture('manage subscription opened', {
        'is_plus': true,
        'from': 'paywall',
      });
      Subscription.instance.presentCustomerCenter();
    },
    child: Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Text(
        context.l10n.manageSubscription,
        textAlign: TextAlign.center,
        style: _smallPrintStyle(context),
      ),
    ),
  );

  /// Whether the reminder before the charge can reach this reader: a phone
  /// whose notifications are allowed, or not yet asked about. Promised only
  /// then, as the first day's offer promises it.
  bool get _canRemind =>
      remindersSupported &&
      (widget.app.notificationsAllowed || !widget.app.pushAsked);

  /// A prototype the developer tools put in A's place
  /// (lib/screens/paywall_looks.dart): A's page, with the app's own cards in
  /// place of the drawn marks, and the free days laid out over the button;
  /// in C opening on the reader's own goal and subjects; in D in two steps.
  ///
  /// Laid out as A is: one screen with nothing to scroll up to a little past
  /// the default text size, the plans and the button always at the foot and
  /// what is above them made a little smaller where it nearly fits, or
  /// scrolling under them where it plainly does not; past that size, one
  /// page that scrolls, everything at its full size.
  Widget _lookPage(BuildContext context, PaywallLook look) {
    final l = context.l10n;
    final p = context.p;
    final double homeBar = MediaQuery.viewPaddingOf(context).bottom;
    final double scale = MediaQuery.textScalerOf(context).scale(100) / 100;
    final bool oneScreen = scale <= 1.5;
    final bool short =
        MediaQuery.sizeOf(context).height -
            MediaQuery.paddingOf(context).vertical <
        700;
    final bool twoSteps = look == PaywallLook.d;
    final built = look == PaywallLook.c
        ? _madeFor(l, _variant, widget.app)
        : _opening(l, _variant, widget.app);
    // The server's headline for this door, where it gives one: its words
    // over the build's, its painted word only where it stands in the title
    // (lib/remote/remote_screens.dart, PaywallRemote). Never a price, a
    // trial or a term: those are the store's, and the renewal terms under
    // the button are the build's own words.
    final remote = PaywallRemote.headline(widget.source, l.localeName);
    final opening = remote == null
        ? built
        : (
            title: remote.title,
            mark: remote.mark ?? '',
            line: remote.line ?? built.line,
          );

    // The cards: in C, of the subjects the reader leaned towards when there
    // are some; otherwise of every subject they read, those first.
    final List<String> leaning = leaningSubjects(widget.app);
    final List<String> subjects = look == PaywallLook.c && leaning.isNotEmpty
        ? leaning
        : [
            ...leaning,
            for (final String k in _stripOrder)
              if (widget.app.pickedTopics.contains(k) && !leaning.contains(k))
                k,
          ];
    final List<_Feature> features = _features(
      l,
      _variant,
      ai: _ai,
      listen: _listen,
    );
    // In B and C the cards are the features' marks, where A drew them, so
    // the page keeps A's height and everything stays on one screen. D's
    // first step has the plans' room as well: its cards drift across the
    // page, large enough to be read.
    final Size tile = short ? const Size(112, 140) : const Size(128, 160);
    final List<Pill> cards = _previewCards(
      context,
      subjects: subjects,
      tile: twoSteps ? tile : _thumbBase,
      count: twoSteps
          ? (subjects.length <= 3 ? 9 : 8)
          : _PlainFeatures.cardsFor(features),
    );

    const EdgeInsets side = EdgeInsets.symmetric(horizontal: 22);
    final List<Widget> above = [
      SizedBox(height: short ? 2 : 6),
      Padding(
        padding: side,
        child: _Headline(
          key: const ValueKey('paywall-headline'),
          text: opening.title,
          mark: opening.mark,
          size: short ? 31 : 35,
        ),
      ),
      Padding(
        padding: side.copyWith(top: short ? 6 : 8),
        child: FitText(
          opening.line,
          key: const ValueKey('paywall-line'),
          maxLines: 3,
          minSize: 12.5,
          style: AppText.body(
            size: short ? 13.5 : 14.5,
            height: 1.38,
            color: p.ink.withValues(alpha: 0.62),
          ),
        ),
      ),
      if (twoSteps)
        Padding(
          padding: EdgeInsets.symmetric(vertical: short ? 16 : 24),
          child: _CardStrip(
            key: const ValueKey('paywall-cards'),
            cards: cards,
            tile: tile,
          ),
        )
      else
        SizedBox(height: short ? 12 : 16),
      Padding(
        padding: side,
        child: _PlainFeatures(
          key: const ValueKey('paywall-features'),
          features: features,
          cards: twoSteps ? const [] : cards,
          gap: short ? 7 : (twoSteps ? 14 : 8),
        ),
      ),
      // Why any of it should work, only as far as the evidence holds up,
      // and where the line comes from.
      Padding(
        padding: side.copyWith(top: short ? 10 : 14),
        child: const _ScienceLine(key: ValueKey('paywall-science')),
      ),
    ];

    final List<Widget> foot = [
      SizedBox(height: short ? 8 : 12),
      if (twoSteps)
        ..._firstStep(context, short: short)
      else
        ..._lookOffer(
          context,
          short: short,
          stacked: scale >= 1.6,
          rail: oneScreen,
        ),
      _links(context, short: short),
    ];

    final Widget top = Padding(
      padding: side.copyWith(top: 6),
      child: _topRow(context),
    );
    final double bottom = homeBar > 0 ? 0 : 16;
    final Widget page = oneScreen
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              top,
              Expanded(
                child: LayoutBuilder(
                  builder: (context, room) => _FadeFoot(
                    child: SingleChildScrollView(
                      key: const ValueKey('paywall-features-scroll'),
                      child: _FitDown(
                        height: room.maxHeight,
                        fill: true,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: above,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: side.copyWith(bottom: bottom),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: foot,
                ),
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              top,
              Expanded(
                child: _FadeFoot(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(bottom: bottom + 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ...above,
                        const SizedBox(height: 6),
                        Padding(
                          padding: side,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: foot,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );

    return PopScope(
      // D's plans come down before the paywall goes.
      canPop: !(twoSteps && _plansUp),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _plansUp) setState(() => _plansUp = false);
      },
      child: Scaffold(
        backgroundColor: p.surface,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const Positioned(
              left: -80,
              top: -60,
              width: 560,
              height: 380,
              child: _Lights(),
            ),
            SafeArea(bottom: true, child: page),
            if (twoSteps)
              _PlansSheet(
                up: _plansUp,
                onDown: () => setState(() => _plansUp = false),
                children: [
                  ..._lookOffer(
                    context,
                    short: short,
                    stacked: scale >= 1.6,
                    rail: false,
                    inSheet: true,
                  ),
                  _links(context, short: short),
                ],
              ),
          ],
        ),
      ),
    );
  }

  /// D's first step, at the foot: one button that brings the plans up, and
  /// under it that the plan can be cancelled at any time. Where the store
  /// has not put the plans on screen, why not, as on A.
  List<Widget> _firstStep(BuildContext context, {required bool short}) {
    final l = context.l10n;
    final _Offer offer = _offer;
    if (offer != _Offer.plans && offer != _Offer.preview) {
      return [
        _StorePanel(
          key: const ValueKey('paywall-store'),
          offer: offer,
          storeName: _storeName,
          onTryAgain: () => _store.reloadOffering(),
        ),
      ];
    }
    final bool trial = _freeDays(_shown) != null;
    return [
      _buyButton(
        context,
        short: short,
        key: const ValueKey('paywall-next'),
        label: widget.app.paidPlus
            ? l.plusIsActive
            : trial
            ? l.trialOfferStart
            : l.seeThePlans,
        onPressed: () => setState(() => _plansUp = true),
      ),
      if (widget.app.paidPlus)
        _manageLink(context)
      else
        Padding(
          padding: EdgeInsets.only(top: short ? 8 : 10),
          child: _CheckLine(l.cancelAnyTime),
        ),
    ];
  }

  /// A look's plans, the button and the line under it: in B and C the
  /// tiles, then the free days on one line over the button they explain;
  /// in D's sheet the free days day by day first, then the tiles and the
  /// button. A plan that starts with no free days has no days to lay out:
  /// the line under the button says it is charged today. Where the store
  /// has not put the plans on screen, why not, as on A.
  List<Widget> _lookOffer(
    BuildContext context, {
    required bool short,
    required bool stacked,
    required bool rail,
    bool inSheet = false,
  }) {
    final l = context.l10n;
    final _Offer offer = _offer;
    if (offer != _Offer.plans && offer != _Offer.preview) {
      return [
        _StorePanel(
          key: const ValueKey('paywall-store'),
          offer: offer,
          storeName: _storeName,
          onTryAgain: () => _store.reloadOffering(),
        ),
      ];
    }
    final List<Widget> tiles = _planTiles(context);
    final Plan shown = _shown;
    final int? days = _freeDays(shown);
    final bool plus = widget.app.paidPlus;
    final String price = _priceFor(shown);
    final DateTime today = DateTime.now();
    final Widget? timeline = days == null || plus
        ? null
        : rail || shown != Plan.year
        ? _TrialRail(
            key: const ValueKey('paywall-rail'),
            from: today,
            days: days,
            price:
                '$price${shown == Plan.year ? l.perYearShort : l.perMonthShort}',
            remind: _canRemind,
          )
        : _TrialDays(
            key: const ValueKey('paywall-days'),
            from: today,
            days: days,
            price: price,
            remind: _canRemind,
          );
    final Widget plans = stacked || tiles.length < 2
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (int i, Widget tile) in tiles.indexed) ...[
                if (i > 0) const SizedBox(height: 14),
                tile,
              ],
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: tiles[0]),
              const SizedBox(width: 10),
              Expanded(child: tiles[1]),
            ],
          );
    // The days, where the plan picked has them, in and out as the plan is
    // picked.
    final Widget slot = AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.ease,
      alignment: Alignment.topCenter,
      child: timeline == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: inSheet
                  ? const EdgeInsets.only(bottom: 26)
                  : EdgeInsets.only(top: short ? 10 : 14),
              child: timeline,
            ),
    );
    final Widget under = plus
        ? _manageLink(context)
        : Padding(
            padding: EdgeInsets.only(top: short ? 8 : 10),
            // A plan that starts with free days, to a reader the app can
            // notify: that the app warns two days before the first charge
            // (AppState.trialWarning), the most reassuring thing it does,
            // beside the way out.
            child: days != null && _canRemind
                ? _CheckLines([
                    l.paywallWarnBefore,
                    l.cancelAnyTime,
                  ], key: const ValueKey('paywall-cancel'))
                : _CheckLine(
                    days == null ? l.paywallChargedToday : l.cancelAnyTime,
                    key: const ValueKey('paywall-cancel'),
                  ),
          );
    return inSheet
        ? [
            slot,
            plans,
            SizedBox(height: short ? 14 : 18),
            _buyButton(context, short: short),
            under,
          ]
        : [
            plans,
            slot,
            SizedBox(height: short ? 10 : 14),
            _buyButton(context, short: short),
            under,
          ];
  }
}

/// What the paywall can show of the plans.
enum _Offer {
  /// The store's own plans, at its prices.
  plans,

  /// A debug build's plans as sold, with no store behind them.
  preview,

  /// The web app, which has no store: Astute+ is bought in the app.
  inTheApp,

  /// Waiting on the store's answer.
  asking,

  /// No answer from the store.
  unreachable,
}

/// Where the plans would be, when the store has not put them on screen:
/// still asking, could not be reached — with the one thing to do about it —
/// or, on the web, where Astute+ is sold instead. Never a price written
/// into the app standing in for the store's.
class _StorePanel extends StatelessWidget {
  const _StorePanel({
    super.key,
    required this.offer,
    required this.storeName,
    required this.onTryAgain,
  });

  final _Offer offer;
  final String storeName;
  final VoidCallback onTryAgain;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final TextStyle line = AppText.body(
      size: 14,
      height: 1.4,
      color: p.ink.withValues(alpha: 0.62),
    );
    final Widget body = switch (offer) {
      _Offer.asking => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: p.ink.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              l.storeAsking(storeName),
              key: const ValueKey('paywall-asking'),
              style: line,
            ),
          ),
        ],
      ),
      // Where the app can be had, as the stores stand: only what is live is
      // offered, and the other is said to be on its way, as the site says
      // it (kAppStoreOpen, held to tool/site/chrome.py).
      _Offer.inTheApp => Text(
        kAppStoreOpen && kGooglePlayOpen
            ? l.plusInTheApp
            : l.plusInTheAppAndroid,
        key: const ValueKey('paywall-in-the-app'),
        textAlign: TextAlign.center,
        style: line,
      ),
      _ => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.storeUnreachable(storeName),
            key: const ValueKey('paywall-unreachable'),
            textAlign: TextAlign.center,
            style: AppText.body(
              size: 16,
              weight: FontWeight.w600,
              height: 1.3,
              color: p.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l.storeUnreachableLine,
            textAlign: TextAlign.center,
            style: line,
          ),
          const SizedBox(height: 16),
          ChunkyButton(
            key: const ValueKey('paywall-try-again'),
            label: l.tryAgain,
            height: 56,
            radius: 20,
            fill: p.inverse,
            ink: p.onInverse,
            onPressed: onTryAgain,
          ),
        ],
      ),
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        color: p.surfaceRaised,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Semantics(liveRegion: true, child: body),
    );
  }
}

TextStyle _smallPrintStyle(BuildContext context) => AppText.body(
  size: 12.5,
  weight: FontWeight.w500,
  height: 1.4,
  color: context.p.ink.withValues(alpha: 0.58),
);

/// Asks a reviewer for their code. Its own widget so the field's controller
/// lives exactly as long as the dialog does.
class _ReviewCodeDialog extends StatefulWidget {
  const _ReviewCodeDialog();

  @override
  State<_ReviewCodeDialog> createState() => _ReviewCodeDialogState();
}

class _ReviewCodeDialogState extends State<_ReviewCodeDialog> {
  final TextEditingController _field = TextEditingController();

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _unlock() => Navigator.of(context).pop(_field.text);

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Review access'),
    content: TextField(
      controller: _field,
      autofocus: true,
      autocorrect: false,
      enableSuggestions: false,
      textCapitalization: TextCapitalization.characters,
      decoration: const InputDecoration(hintText: 'Code from Play Console'),
      onSubmitted: (_) => _unlock(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      TextButton(onPressed: _unlock, child: const Text('Unlock')),
    ],
  );
}

/// The links at the foot: bringing a purchase back, the terms, the privacy
/// policy, one short word each so that every language keeps them on a line.
/// Each is pressed on more than its word, and read aloud by its whole name.
class _FootLinks extends StatelessWidget {
  const _FootLinks({
    required this.short,
    required this.onRestore,
    required this.onTerms,
    required this.onPrivacy,
    this.restoreKey = const ValueKey('paywall-restore'),
  });

  final bool short;
  final Key restoreKey;

  /// Null where there is no purchase to bring back: on the web.
  final VoidCallback? onRestore;
  final VoidCallback onTerms;
  final VoidCallback onPrivacy;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final TextStyle style = _smallPrintStyle(context);
    Widget one(
      String word,
      String name,
      VoidCallback onTap, {
      Key? key,
      bool link = true,
    }) => Semantics(
      key: key,
      link: link,
      button: !link,
      label: name,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(8, short ? 6 : 8, 8, 6),
          child: Text(word, style: style),
        ),
      ),
    );
    final Widget dot = ExcludeSemantics(
      child: Padding(
        padding: EdgeInsets.fromLTRB(0, short ? 6 : 8, 0, 6),
        child: Text('·', style: style),
      ),
    );
    return Transform.translate(
      // The links' own room under them is not the page's.
      offset: const Offset(0, 3),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (onRestore case final VoidCallback restore) ...[
            one(
              l.restoreShort,
              l.restorePurchases,
              restore,
              key: restoreKey,
              link: false,
            ),
            dot,
          ],
          one(l.termsShort, l.termsOfUse, onTerms),
          dot,
          one(l.privacyShort, l.privacyPolicy, onPrivacy),
        ],
      ),
    );
  }
}

/// The terms of a subscription, in small print right over the links under
/// the button that starts it: what it costs after any free days, that it
/// renews on its own until cancelled, and where and by when to cancel.
/// Apple (guideline 3.1.2), Google Play and California's automatic-renewal
/// law all ask for these beside the button, not only in the store's sheet
/// or under the fold. [renew] is the first line, left out where the page
/// already says it beside the price (the trial's rail).
class _RenewalTerms extends StatelessWidget {
  const _RenewalTerms({super.key, this.renew});

  final String? renew;

  /// One line: it renews by itself, and where to stop it. The price and
  /// the free days are on the button just over it.
  static String shortLine(AppLocalizations l) =>
      defaultTargetPlatform == TargetPlatform.iOS
      ? l.renewCancelIos
      : l.renewCancelAndroid;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final TextStyle style = _smallPrintStyle(context)
        .copyWith(fontSize: 12, color: context.p.ink.withValues(alpha: 0.62));
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        [?renew, shortLine(l)].join('\n'),
        textAlign: TextAlign.center,
        style: style,
      ),
    );
  }
}

/// The three lights behind the top of the paywall: yellow, teal and violet,
/// blurred into one another and drifting fourteen points right and ten up
/// and back, seven seconds each way. Still when the phone asks for no
/// motion.
class _Lights extends StatelessWidget {
  const _Lights({this.drift});

  /// Where the drift is, 0 to 1, from a clock the page keeps ([_Drift]),
  /// so the lights drawn again through the top edge move as one with
  /// these; null for a clock of their own.
  final Animation<double>? drift;

  Widget _at(double t) {
    final double e = Curves.easeInOut.transform(t);
    return Transform.translate(
      offset: Offset(14 * e, -10 * e),
      // Blurred once and moved whole: the drift never repaints it.
      child: const RepaintBoundary(child: _LightField()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Animation<double>? drift = this.drift;
    return IgnorePointer(
      child: drift == null
          ? AmbientLoop(
              period: const Duration(seconds: 7),
              builder: (context, t) => _at(t),
            )
          : AnimatedBuilder(
              animation: drift,
              builder: (context, _) => _at(drift.value),
            ),
    );
  }
}

/// The lights' clock, seven seconds each way, kept once for the page, so
/// every drawing of the lights drifts as one. Still, halfway, when the
/// phone asks for no motion.
class _Drift extends StatefulWidget {
  const _Drift({required this.builder});

  final Widget Function(BuildContext context, Animation<double> drift) builder;

  @override
  State<_Drift> createState() => _DriftState();
}

class _DriftState extends State<_Drift> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    MediaQuery.disableAnimationsOf(context)
        ? const AlwaysStoppedAnimation<double>(0.5)
        : _c,
  );
}

class _LightField extends StatelessWidget {
  const _LightField();

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ui.ImageFilter.blur(
        sigmaX: 38,
        sigmaY: 38,
        tileMode: TileMode.decal,
      ),
      child: const Stack(
        children: [
          _Light(
            left: 40,
            top: 80,
            width: 220,
            height: 180,
            colour: Color(0x29FFE14D),
          ),
          _Light(
            left: 220,
            top: 40,
            width: 240,
            height: 200,
            colour: Color(0x212DE0D2),
          ),
          _Light(
            left: 330,
            top: 150,
            width: 220,
            height: 180,
            colour: Color(0x298B6CFF),
          ),
        ],
      ),
    );
  }
}

class _Light extends StatelessWidget {
  final double left;
  final double top;
  final double width;
  final double height;
  final Color colour;

  const _Light({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.colour,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colour,
          borderRadius: BorderRadius.circular(99),
        ),
      ),
    );
  }
}

/// The headline, as large as two lines allow, with the word it leans on —
/// "really", "yours." — painted in the three colours of the lights.
///
/// Drawn twice, one over the other: the whole line with that word's place
/// kept but left clear, and over it the word alone through the gradient.
/// The gradient is measured on the word itself, so it runs across "yours."
/// and not across the line, whatever the language puts around it.
class _Headline extends StatelessWidget {
  final String text;

  /// The part painted in the gradient; nothing is when it is not found.
  final String mark;

  /// The size it is set at when two lines hold it.
  final double size;

  const _Headline({
    super.key,
    required this.text,
    required this.mark,
    this.size = _size,
  });

  static const double _size = 40;
  static const double _least = 26;

  static const List<Color> _darkStops = [
    Color(0xFFFFE14D),
    Color(0xFF2DE0D2),
    Color(0xFF8B6CFF),
  ];

  // On paper the same three, deepened enough to read.
  static const List<Color> _lightStops = [
    Color(0xFFD9A300),
    Color(0xFF00A99C),
    Color(0xFF6E3AFF),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final double width = box.maxWidth;
        final DefaultTextStyle inherited = DefaultTextStyle.of(context);
        final TextScaler scaler = MediaQuery.textScalerOf(context);
        final TextDirection direction = Directionality.of(context);
        final TextHeightBehavior? heights =
            inherited.textHeightBehavior ??
            DefaultTextHeightBehavior.maybeOf(context);
        TextStyle styleAt(double size) => inherited.style.merge(
          AppText.display(
            size: size,
            weight: FontWeight.w600,
            height: 1.04,
            spacing: -1.4 * size / _size,
            color: context.p.ink,
          ),
        );
        TextPainter laidOut(double size, {int? lines}) => TextPainter(
          text: TextSpan(text: text, style: styleAt(size)),
          textDirection: direction,
          textScaler: scaler,
          textHeightBehavior: heights,
          maxLines: lines,
        )..layout(maxWidth: width);

        double size = this.size;
        while (size > _least) {
          final TextPainter painter = laidOut(size, lines: 2);
          final bool fits = !painter.didExceedMaxLines;
          painter.dispose();
          if (fits) break;
          size -= 1;
        }
        final TextStyle style = styleAt(size);
        final int at = mark.isEmpty ? -1 : text.lastIndexOf(mark);
        if (at < 0) return Text(text, style: style);

        final TextPainter painter = laidOut(size);
        final List<TextBox> boxes = painter.getBoxesForSelection(
          TextSelection(baseOffset: at, extentOffset: at + mark.length),
        );
        painter.dispose();
        if (boxes.isEmpty) return Text(text, style: style);
        Rect word = boxes.first.toRect();
        for (final TextBox b in boxes.skip(1)) {
          word = word.expandToInclude(b.toRect());
        }

        const Color clear = Color(0x00000000);
        final String lead = text.substring(0, at);
        final String tail = text.substring(at + mark.length);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Text.rich(
              TextSpan(
                style: style,
                children: [
                  TextSpan(text: lead),
                  TextSpan(
                    text: mark,
                    style: const TextStyle(color: clear),
                  ),
                  TextSpan(text: tail),
                ],
              ),
            ),
            // A third of a line past the words' own box: set this tight, the
            // tails of the last line hang under it, and the paint would stop
            // at its edge and cut them.
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              bottom: -size / 3,
              child: ExcludeSemantics(
                child: ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (_) => _gradient(
                    word,
                    context.p.isDark ? _darkStops : _lightStops,
                  ),
                  child: RichText(
                    textDirection: direction,
                    textScaler: scaler,
                    textHeightBehavior: heights,
                    text: TextSpan(
                      style: style.copyWith(color: clear),
                      children: [
                        TextSpan(text: lead),
                        TextSpan(
                          text: mark,
                          style: TextStyle(color: context.p.ink),
                        ),
                        TextSpan(text: tail),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// A 95° linear gradient over [r], stopped at 0, 55 and 100%, drawn the
  /// way a browser draws `linear-gradient(95deg, …)`: along a line through
  /// the middle, long enough that the far corners meet the end colours.
  static Shader _gradient(Rect r, List<Color> colours) {
    const double angle = 95 * math.pi / 180;
    final Offset along = Offset(math.sin(angle), -math.cos(angle));
    final double length =
        r.width * math.sin(angle).abs() + r.height * math.cos(angle).abs();
    return ui.Gradient.linear(
      r.center - along * (length / 2),
      r.center + along * (length / 2),
      colours,
      const [0, 0.55, 1],
    );
  }
}

/// Both ends of the scrolling part fade into the page, so what goes on
/// under the close button and over the button to buy is seen to go on,
/// softly, rather than sliced at a line (the owner, 15 December 2026: the
/// big month cut in half under ASTUTE+, a feature's line cut over the
/// button). Each end fades only while there is something past it, and the
/// fade grows in with the first points of scroll, so the page at rest is
/// exactly as drawn.
class _FadeFoot extends StatefulWidget {
  const _FadeFoot({required this.child, this.top = true, this.fold});

  final Widget child;

  /// A first screen that may stand whole ([_FirstFold]): while it does, and
  /// the page is at its top, nothing is cut at the foot and nothing fades
  /// there; the fade grows in with the first points of scroll, as at the top.
  final GlobalKey? fold;

  /// Whether the top end fades here: not where the page runs on under the
  /// status bar, whose own edge ([TopEdge]) dissolves it there.
  final bool top;

  /// How deep the veil goes at the top and at the bottom.
  static const double topDepth = 64;
  static const double bottom = 56;

  @override
  State<_FadeFoot> createState() => _FadeFootState();
}

class _FadeFootState extends State<_FadeFoot> {
  /// How much of each veil is drawn, 0 to 1.
  double _top = 0;
  double _bottom = 0;

  bool _read(ScrollMetrics m) {
    if (m.axis != Axis.vertical) return false;
    final double top = widget.top
        ? ((m.pixels - m.minScrollExtent) / 24).clamp(0.0, 1.0)
        : 0.0;
    double bottom = ((m.maxScrollExtent - m.pixels) / 24).clamp(0.0, 1.0);
    final RenderObject? fold = widget.fold?.currentContext?.findRenderObject();
    if (fold is _RenderFirstFold && fold.whole) {
      bottom = math.min(
        bottom,
        ((m.pixels - m.minScrollExtent) / 24).clamp(0.0, 1.0),
      );
    }
    if (top != _top || bottom != _bottom) {
      setState(() {
        _top = top;
        _bottom = bottom;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) => n.depth == 0 && _read(n.metrics),
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) => n.depth == 0 && _read(n.metrics),
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (r) {
              final double h = math.max(1, r.height);
              final double a = (_FadeFoot.topDepth / h).clamp(0.0, 0.5);
              final double b = (_FadeFoot.bottom / h).clamp(0.0, 0.5);
              final Color top = Colors.white.withValues(alpha: 1 - _top);
              final Color bottom = Colors.white.withValues(alpha: 1 - _bottom);
              // Eased rather than straight: a straight ramp reads as a band.
              return LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  top,
                  top,
                  Color.lerp(top, Colors.white, 0.5)!,
                  Colors.white,
                  Colors.white,
                  Color.lerp(bottom, Colors.white, 0.5)!,
                  bottom,
                  bottom,
                ],
                stops: [
                  0,
                  a * 0.15,
                  a * 0.6,
                  a,
                  1 - b,
                  1 - b * 0.6,
                  1 - b * 0.12,
                  1,
                ],
              ).createShader(r);
            },
            child: widget.child,
          ),
        ),
      );
}

/// Its child at its own size where it fits in [height]; where it nearly
/// does, made smaller to fit, down to [least] of its size, and set as much
/// wider first, so it keeps the width it is given and its lines break where
/// they would; where even that would not fit, at its own size again, taller
/// than [height], for the scroll it is in to show the rest.
class _FitDown extends SingleChildRenderObjectWidget {
  const _FitDown({
    required this.height,
    required super.child,
    this.fill = false,
  });

  final double height;

  /// Whether, once made small enough to fit, it is made as large again as
  /// still fits: words that take fewer lines set wider can leave room under
  /// them, and the prototypes give that room back to the words.
  final bool fill;

  /// The smallest it is made: past this the words would be too small to
  /// read with ease, and scrolling them is the better way.
  static const double least = 0.8;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFitDown(height, fill);

  @override
  void updateRenderObject(BuildContext context, _RenderFitDown r) => r
    ..height = height
    ..fill = fill;
}

class _RenderFitDown extends RenderProxyBox {
  _RenderFitDown(this._height, this._fill);

  double _height;
  set height(double value) {
    if (value == _height) return;
    _height = value;
    markNeedsLayout();
  }

  bool _fill;
  set fill(bool value) {
    if (value == _fill) return;
    _fill = value;
    markNeedsLayout();
  }

  double _scale = 1;

  /// How much smaller the child is drawn: 1 where it is drawn at its size.
  @visibleForTesting
  double get scale => _scale;

  Matrix4 get _transform => Matrix4.diagonal3Values(_scale, _scale, 1);

  @override
  void performLayout() {
    final RenderBox? child = this.child;
    final double width = constraints.maxWidth;
    if (child == null) {
      size = constraints.constrain(Size(width, 0));
      return;
    }
    double lay(double across) {
      child.layout(
        BoxConstraints.tightFor(width: across),
        parentUsesSize: true,
      );
      return child.size.height;
    }

    _scale = 1;
    final double natural = lay(width);
    if (_height > 0 && natural > _height) {
      double fit = _height / natural;
      bool fits = false;
      // Set wider by as much as it is made smaller, rather than as it is
      // set at its own width.
      bool wide = false;
      if (fit >= _FitDown.least) {
        // Set wider by as much as it is made smaller, so it keeps its width.
        // Words that size themselves to their width can take more room set
        // wider; a few tries find the size they settle at.
        for (int i = 0; i < 4; i++) {
          final double tall = lay(width / fit);
          if (tall * fit <= _height + 0.5) {
            fits = true;
            wide = true;
            break;
          }
          fit = _height / tall;
          if (fit < _FitDown.least) break;
        }
        if (!fits) {
          // As it is set at its own width, made smaller: it fits, a touch
          // narrower than its room.
          fit = _height / lay(width);
          fits = true;
        }
      } else if (lay(width / _FitDown.least) * _FitDown.least <= _height) {
        fit = _FitDown.least;
        fits = true;
        wide = true;
      }
      if (fits && wide && _fill) {
        // As large again as still fits, found in a few halvings.
        double lo = fit;
        double hi = 1;
        for (int i = 0; i < 6; i++) {
          final double mid = (lo + hi) / 2;
          if (lay(width / mid) * mid <= _height + 0.5) {
            lo = mid;
          } else {
            hi = mid;
          }
        }
        fit = lo;
        lay(width / fit);
      }
      if (fits) {
        _scale = fit;
      } else {
        lay(width);
      }
    }
    size = constraints.constrain(Size(width, child.size.height * _scale));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final RenderBox? child = this.child;
    if (child == null) return;
    if (_scale == 1) {
      layer = null;
      context.paintChild(child, offset);
      return;
    }
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      (context, offset) => context.paintChild(child, offset),
      oldLayer: layer as TransformLayer?,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final RenderBox? child = this.child;
    if (child == null) return false;
    return result.addWithPaintTransform(
      transform: _transform,
      position: position,
      hitTest: (result, position) => child.hitTest(result, position: position),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.multiply(_transform);
  }
}

/// Every feature, one under the other: its mark in a colour of the
/// headline's, its name, and its line, always whole.
class _FeatureList extends StatelessWidget {
  const _FeatureList({required this.features});

  final List<_Feature> features;

  /// The marks' colours, by night and on paper: the headline's three, then
  /// three more of the cards' own, so no two features in a row share one.
  static const List<Color> _night = [
    Color(0xFF8B6CFF),
    Color(0xFFFFE14D),
    Color(0xFF2DE0D2),
    Color(0xFFFF5C9A),
    Color(0xFF5C8DFF),
    Color(0xFFFF9A3D),
    Color(0xFF4CDB7A),
  ];
  static const List<Color> _paper = [
    Color(0xFF6E3AFF),
    Color(0xFFC79200),
    Color(0xFF00A99C),
    Color(0xFFE0336F),
    Color(0xFF2B5CFF),
    Color(0xFFE06A00),
    Color(0xFF14A04A),
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (int i, _Feature f) in features.indexed)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : 14),
          child: RiseIn.staggered(
            i,
            step: const Duration(milliseconds: 45),
            child: _row(context, f),
          ),
        ),
    ],
  );

  Widget _row(BuildContext context, _Feature f) {
    final p = context.p;
    final List<Color> hues = p.isDark ? _night : _paper;
    final Color hue = hues[f.glyph.index % hues.length];
    final Color tile = Color.alphaBlend(
      hue.withValues(alpha: p.isDark ? 0.13 : 0.1),
      p.surface,
    );
    return Row(
      key: ValueKey('paywall-feature-${f.glyph.name}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: tile,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: CustomPaint(
            size: const Size.square(22),
            painter: _GlyphPainter(f.glyph, hue, tile),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Text(
                  f.title,
                  style: AppText.body(
                    size: 15,
                    weight: FontWeight.w700,
                    height: 1.22,
                    color: p.ink,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                f.sub,
                style: AppText.body(
                  size: 13.5,
                  height: 1.3,
                  color: p.ink.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A feature's mark.
enum _Glyph { ask, coach, five, books, gap, read, listen }

/// The marks, drawn at 22 by 22 in one weight of line, rounded at the ends
/// as the app's own marks are.
class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.glyph, this.colour, this.ground);

  final _Glyph glyph;
  final Color colour;

  /// The tile behind the mark, for what is in front to hide what is behind.
  final Color ground;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 22);
    final Paint line = Paint()
      ..color = colour
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Paint fill = Paint()..color = colour;
    switch (glyph) {
      case _Glyph.ask:
        // A speech bubble, and a spark of an answer at its corner.
        final Path bubble = Path()
          ..moveTo(4, 4.5)
          ..lineTo(14, 4.5)
          ..arcToPoint(
            const Offset(16.5, 7),
            radius: const Radius.circular(2.5),
          )
          ..lineTo(16.5, 12.5)
          ..arcToPoint(const Offset(14, 15), radius: const Radius.circular(2.5))
          ..lineTo(8.5, 15)
          ..lineTo(5, 18)
          ..lineTo(5, 15)
          ..arcToPoint(
            const Offset(1.5, 12.5),
            radius: const Radius.circular(2.5),
          )
          ..lineTo(1.5, 7)
          ..arcToPoint(const Offset(4, 4.5), radius: const Radius.circular(2.5))
          ..close();
        canvas.drawPath(bubble, line);
        canvas.drawLine(const Offset(5.5, 9), const Offset(12.5, 9), line);
        canvas.drawLine(const Offset(5.5, 11.8), const Offset(10, 11.8), line);
        final Path spark = Path()
          ..moveTo(18.5, 0.8)
          ..quadraticBezierTo(18.9, 2.9, 21, 3.3)
          ..quadraticBezierTo(18.9, 3.7, 18.5, 5.8)
          ..quadraticBezierTo(18.1, 3.7, 16, 3.3)
          ..quadraticBezierTo(18.1, 2.9, 18.5, 0.8)
          ..close();
        canvas.drawPath(spark, fill);
      case _Glyph.coach:
        // A week's chart, going up.
        canvas.drawLine(const Offset(2, 19.5), const Offset(20, 19.5), line);
        final Path up = Path()
          ..moveTo(3.5, 15)
          ..lineTo(8, 10.5)
          ..lineTo(11.5, 13)
          ..lineTo(18, 5);
        canvas.drawPath(up, line);
        final Path head = Path()
          ..moveTo(13.8, 5)
          ..lineTo(18, 5)
          ..lineTo(18, 9.2);
        canvas.drawPath(head, line);
      case _Glyph.five:
        // Cards in a fan, the front one hiding the ones behind.
        final Paint behind = Paint()..color = ground;
        for (final (double a, Offset at) in const [
          (-0.42, Offset(7.4, 13.2)),
          (-0.14, Offset(10.2, 12.2)),
          (0.16, Offset(13.2, 12.4)),
        ]) {
          canvas.save();
          canvas.translate(at.dx, at.dy);
          canvas.rotate(a);
          final RRect card = RRect.fromLTRBR(
            -4.2,
            -7.2,
            4.2,
            6.6,
            const Radius.circular(1.8),
          );
          canvas.drawRRect(card, behind);
          canvas.drawRRect(card, line);
          canvas.restore();
        }
      case _Glyph.books:
        // A book, open.
        final Path left = Path()
          ..moveTo(11, 6)
          ..quadraticBezierTo(7, 3.8, 2, 4.5)
          ..lineTo(2, 17)
          ..quadraticBezierTo(7, 16.3, 11, 18.5);
        final Path right = Path()
          ..moveTo(11, 6)
          ..quadraticBezierTo(15, 3.8, 20, 4.5)
          ..lineTo(20, 17)
          ..quadraticBezierTo(15, 16.3, 11, 18.5);
        canvas.drawPath(left, line);
        canvas.drawPath(right, line);
        canvas.drawLine(const Offset(11, 6), const Offset(11, 18.5), line);
      case _Glyph.gap:
        // A chart: how sure, and how right, coming together at its end.
        final Path axis = Path()
          ..moveTo(2.5, 2.5)
          ..lineTo(2.5, 19.5)
          ..lineTo(20, 19.5);
        canvas.drawPath(axis, line);
        final Path sure = Path()
          ..moveTo(5.5, 5.5)
          ..quadraticBezierTo(12, 6.5, 18.5, 11);
        final Path right = Path()
          ..moveTo(5.5, 16)
          ..quadraticBezierTo(12, 15, 18.5, 12);
        canvas.drawPath(sure, line);
        canvas.drawPath(right, line);
        canvas.drawCircle(const Offset(18.5, 11.5), 2.1, fill);
      case _Glyph.read:
        // A clock, turned back.
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(11.5, 11.5), radius: 8),
          -2.6,
          5.0,
          false,
          line,
        );
        final Path tip = Path()
          ..moveTo(2.2, 4.8)
          ..lineTo(4.6, 7.9)
          ..lineTo(8.3, 6.7);
        canvas.drawPath(tip, line);
        final Path hands = Path()
          ..moveTo(11.5, 7.5)
          ..lineTo(11.5, 11.8)
          ..lineTo(14.6, 13.6);
        canvas.drawPath(hands, line);
      case _Glyph.listen:
        // Headphones: the band over, and the two cups at its ends.
        final Path band = Path()
          ..moveTo(3.2, 14)
          ..lineTo(3.2, 11.4)
          ..arcToPoint(
            const Offset(18.8, 11.4),
            radius: const Radius.circular(7.8),
          )
          ..lineTo(18.8, 14);
        canvas.drawPath(band, line);
        for (final double x in const [2.6, 14.8]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x, 12.6, 4.6, 7),
              const Radius.circular(2),
            ),
            line,
          );
        }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.glyph != glyph || old.colour != colour || old.ground != ground;
}

class _PlanTile extends StatelessWidget {
  final String label;
  final String price;
  final String per;
  final String note;
  final String? badge;
  final bool selected;
  final VoidCallback onTap;

  const _PlanTile({
    required this.label,
    required this.price,
    required this.per,
    required this.note,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final bool dark = p.isDark;
    final Color ink = selected ? p.onInverse : p.ink;

    return Semantics(
      button: true,
      selected: selected,
      label: '$label, $price $per',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Two filled tiles and no lines round either: the chosen one
            // turns to the ink of the page, the other stays a soft tint of
            // it, as glass does over paper.
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.ease,
              padding: const EdgeInsets.fromLTRB(16, 15, 14, 14),
              decoration: BoxDecoration(
                color: selected
                    ? p.inverse
                    : p.ink.withValues(alpha: dark ? 0.08 : 0.05),
                borderRadius: BorderRadius.circular(22),
                boxShadow: selected && dark
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: dark ? 0.4 : 0.07,
                          ),
                          blurRadius: 30,
                          offset: const Offset(0, 10),
                        ),
                      ]
                    : const [],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      _Radio(on: selected),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FitText(
                          label,
                          maxLines: 1,
                          minSize: 12,
                          style: AppText.body(
                            size: 16,
                            weight: FontWeight.w600,
                            height: 1,
                            color: ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: FitText(
                          price,
                          maxLines: 1,
                          minSize: 16,
                          style: AppText.display(
                            size: 27,
                            weight: FontWeight.w600,
                            height: 1,
                            spacing: -0.8,
                            color: ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        per,
                        style: AppText.body(
                          size: 13,
                          weight: FontWeight.w500,
                          height: 1,
                          color: ink.withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  FitText(
                    note,
                    maxLines: 1,
                    minSize: 10,
                    style: AppText.body(
                      size: 12.5,
                      weight: FontWeight.w500,
                      height: 1.2,
                      color: ink.withValues(alpha: 0.62),
                    ),
                  ),
                ],
              ),
            ),
            // The saving rides the tile's top edge rather than taking a
            // row inside it, so the two tiles stay the same height.
            if (badge != null)
              Positioned(
                top: -11,
                right: 16,
                child: Semantics(
                  label: badge,
                  child: ExcludeSemantics(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Color.alphaBlend(
                          p.ink.withValues(alpha: dark ? 0.16 : 0.09),
                          p.surface,
                        ),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        badge!,
                        style: AppText.label(
                          size: 12,
                          weight: FontWeight.w700,
                          spacing: 1.4,
                          height: 1,
                          color: p.ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A glint that crosses [child] — a button whose face is [face] high, with
/// corners of [radius] — every few seconds, in [colours], and rests between.
/// Not at all while [on] is false, or for anyone who asked for less motion.
class _Sheen extends StatelessWidget {
  const _Sheen({
    required this.on,
    required this.face,
    required this.radius,
    required this.colours,
    required this.child,
  });

  final bool on;
  final double face;
  final double radius;
  final List<Color> colours;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!on) return child;
    return Stack(
      children: [
        child,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: face,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: RepaintBoundary(
                  child: AmbientLoop(
                    period: const Duration(milliseconds: 6500),
                    reverse: false,
                    builder: (context, t) => CustomPaint(
                      painter: _SheenPainter(t: t, colours: colours),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SheenPainter extends CustomPainter {
  _SheenPainter({required this.t, required this.colours});

  final double t;
  final List<Color> colours;

  /// The part of each cycle the glint takes to cross; the rest is rest.
  static const double crossing = 0.21;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= crossing) return;
    final double k = Curves.easeInOut.transform(t / crossing);
    final double band = size.width * 0.42;
    final double x = -band + k * (size.width + 2 * band);
    // Leaning, as light across a curved face does.
    final Offset from = Offset(x - band / 2, size.height);
    final Offset to = Offset(x + band / 2, 0);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..blendMode = BlendMode.srcOver
        ..shader = ui.Gradient.linear(
          from,
          to,
          [
            colours.first.withValues(alpha: 0),
            colours[0].withValues(alpha: 0.24),
            colours[1].withValues(alpha: 0.28),
            colours[2].withValues(alpha: 0.24),
            colours.last.withValues(alpha: 0),
          ],
          const [0, 0.3, 0.5, 0.7, 1],
        ),
    );
  }

  @override
  bool shouldRepaint(_SheenPainter old) => old.t != t || old.colours != colours;
}

class _Radio extends StatelessWidget {
  final bool on;
  const _Radio({required this.on});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.ease,
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: on ? p.onInverse : p.ink.withValues(alpha: 0.12),
      ),
      child: on ? CustomPaint(painter: _Tick(p.inverse)) : null,
    );
  }
}

/// The tick in the chosen plan's circle: a fourteen-point check, drawn on a
/// twenty-four grid, 2.8 wide on that grid, with round ends.
class _Tick extends CustomPainter {
  final Color colour;
  const _Tick(this.colour);

  @override
  void paint(Canvas canvas, Size size) {
    const double glyph = 14;
    final double unit = glyph / 24;
    final Offset o = Offset(
      (size.width - glyph) / 2,
      (size.height - glyph) / 2,
    );
    Offset at(double x, double y) => o + Offset(x * unit, y * unit);
    final Path path = Path()
      ..moveTo(at(5, 12.5).dx, at(5, 12.5).dy)
      ..lineTo(at(9.5, 17).dx, at(9.5, 17).dy)
      ..lineTo(at(19, 7.5).dx, at(19, 7.5).dy);
    canvas.drawPath(
      path,
      Paint()
        ..color = colour
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8 * unit
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_Tick old) => old.colour != colour;
}

/// A heading under the fold.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 36, bottom: 16),
    child: Text(
      text,
      style: AppText.display(size: 26, height: 1.1, color: context.p.ink),
    ),
  );
}

/// At the foot of the top fold, a quiet sign that there is more under it.
class _MoreBelow extends StatelessWidget {
  const _MoreBelow({required this.short});

  final bool short;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: short ? 2 : 6),
    child: ExcludeSemantics(
      child: Icon(
        Icons.keyboard_arrow_down_rounded,
        size: 24,
        color: context.p.ink.withValues(alpha: 0.55),
      ),
    ),
  );
}

/// The questions asked before a trial, each opening on its answer.
class _Faq extends StatefulWidget {
  const _Faq({super.key, required this.items});

  final List<(String, String)> items;

  @override
  State<_Faq> createState() => _FaqState();
}

class _FaqState extends State<_Faq> {
  int? _open;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (int i, (String q, String a)) in widget.items.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Semantics(
              button: true,
              expanded: _open == i,
              child: GestureDetector(
                key: ValueKey('paywall-faq-$i'),
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _open = _open == i ? null : i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.ease,
                  padding: const EdgeInsets.fromLTRB(18, 15, 14, 15),
                  decoration: BoxDecoration(
                    color: p.ink.withValues(
                      alpha: _open == i
                          ? (p.isDark ? 0.1 : 0.07)
                          : (p.isDark ? 0.06 : 0.04),
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              q,
                              style: AppText.body(
                                size: 15,
                                weight: FontWeight.w700,
                                height: 1.3,
                                color: p.ink,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          AnimatedRotation(
                            turns: _open == i ? 0.125 : 0,
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.ease,
                            child: Icon(
                              Icons.add_rounded,
                              size: 20,
                              color: p.ink.withValues(alpha: 0.5),
                            ),
                          ),
                        ],
                      ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.ease,
                        alignment: Alignment.topCenter,
                        child: _open == i
                            ? Padding(
                                padding: const EdgeInsets.only(
                                  top: 8,
                                  right: 20,
                                ),
                                child: Text(
                                  a,
                                  style: AppText.body(
                                    size: 14,
                                    height: 1.45,
                                    color: p.ink.withValues(alpha: 0.68),
                                  ),
                                ),
                              )
                            : const SizedBox(width: double.infinity),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Readers' reviews, side by side, scrolled across.
class _Reviews extends StatelessWidget {
  const _Reviews({super.key, required this.reviews});

  final List<PaywallReview> reviews;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.p;
    final String app = Localizations.localeOf(context).languageCode;
    final TextStyle small = _smallPrintStyle(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (int i, PaywallReview r) in reviews.indexed)
              Container(
                width: 250,
                margin: EdgeInsets.only(left: i == 0 ? 0 : 10),
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                decoration: BoxDecoration(
                  color: p.ink.withValues(alpha: p.isDark ? 0.07 : 0.045),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      label: '${r.stars}/5',
                      child: ExcludeSemantics(
                        child: Row(
                          children: [
                            for (int s = 0; s < 5; s++)
                              Icon(
                                Icons.star_rounded,
                                size: 16,
                                color: s < r.stars
                                    ? const Color(0xFFF5B400)
                                    : p.ink.withValues(alpha: 0.15),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '\u201C${r.quote}\u201D',
                      style: AppText.display(
                        size: 16,
                        weight: FontWeight.w500,
                        height: 1.35,
                        color: p.ink,
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(height: 12),
                    Text(
                      r.name,
                      style: AppText.body(
                        size: 13,
                        weight: FontWeight.w700,
                        color: p.ink,
                      ),
                    ),
                    Text(
                      r.store == 'apple' ? 'App Store' : l.paywallReviewSource,
                      style: small,
                    ),
                    if (r.original != null && r.original != app)
                      Text(
                        l.paywallReviewTranslated(
                          r.original == 'it'
                              ? l.paywallLangItalian
                              : r.original!.toUpperCase(),
                        ),
                        style: small,
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The free days, laid out: today, the reminder (or that the trial is
/// nearly over, where the app cannot send one), and the day the plan
/// starts. Filled dots joined by a soft line; no outlines.
class _FoldTimeline extends StatelessWidget {
  const _FoldTimeline({
    super.key,
    required this.today,
    required this.days,
    required this.remind,
  });

  /// The day the free days would start.
  final DateTime today;
  final int days;
  final bool remind;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.p;
    final List<Color> hues = p.isDark ? _perkHues : _perkHuesOnPaper;
    final int warn = math.max(1, days - AppState.kTrialWarningDays);
    // By their dates, as the line over the button says the last of them:
    // "Day 12" asks the reader to count, "January 8" does not.
    final DateFormat dates = DateFormat.MMMMd(
      Localizations.localeOf(context).toString(),
    );
    String on(int day) => formatDay(dates, dayShift(today, day));
    final steps = [
      (l.paywallTlToday, l.paywallTlTodayLine),
      (on(warn), remind ? l.paywallTlRemindLine : l.paywallTlAlmostLine),
      (on(days), l.paywallTlStartLine),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (int i, (String at, String what)) in steps.indexed)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 22,
                  child: Column(
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 3),
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: hues[i % hues.length],
                        ),
                      ),
                      if (i < steps.length - 1)
                        Expanded(
                          child: Container(
                            width: 3,
                            margin: const EdgeInsets.symmetric(vertical: 3),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(2),
                              color: p.ink.withValues(alpha: 0.1),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i < steps.length - 1 ? 16 : 0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          at,
                          style: AppText.body(
                            size: 15,
                            weight: FontWeight.w700,
                            height: 1.25,
                            color: p.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          what,
                          style: AppText.body(
                            size: 13.5,
                            height: 1.3,
                            color: p.ink.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The offer's one colour: the button, the chosen plan, the checks. The
/// headline's teal, bright at night and deepened on paper enough to carry
/// white words.
Color _accent(Palette p) => p.inverse;

/// What is written on [_accent].
Color _onAccent(Palette p) => p.onInverse;

/// A filled circle of the accent with a check in it.
class _AccentCheck extends StatelessWidget {
  const _AccentCheck({super.key, this.size = 22});

  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: _accent(p)),
      child: CustomPaint(painter: _Tick(_onAccent(p))),
    );
  }
}

/// One plan, full width: a ring that fills when picked, its name and a line
/// under it at the left, its price at the right, and what it saves on a
/// chip. Picked, a tint of the accent; not, a tint of the ink. No lines
/// round either.
class _PlanRow extends StatelessWidget {
  const _PlanRow({
    super.key,
    required this.label,
    required this.sub,
    required this.price,
    required this.selected,
    required this.onTap,
    this.chip,
    this.lined = false,
    this.short = false,
  });

  final String label;
  final String sub;
  final String price;
  final String? chip;
  final bool selected;
  final VoidCallback onTap;

  /// Drawn by the line round it ([_PlanLine]) rather than filled.
  final bool lined;

  /// On a short phone, where every point under the hand counts.
  final bool short;

  Widget _chip(Palette p) {
    final Color accent = _accent(p);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: accent,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        chip!,
        style: AppText.label(
          size: 12,
          weight: FontWeight.w800,
          spacing: 0.8,
          height: 1,
          color: _onAccent(p),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final bool dark = p.isDark;
    final Color accent = _accent(p);
    return Semantics(
      button: true,
      selected: selected,
      label: [label, sub, price, ?chip].join(', '),
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              CustomPaint(
                painter: lined
                    ? _PlanLine(
                        colours: dark ? _perkHues : _perkHuesOnPaper,
                        quiet: p.ink.withValues(alpha: 0.16),
                        on: selected,
                      )
                    : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  padding: EdgeInsets.fromLTRB(
                    14,
                    short ? 10 : 13,
                    16,
                    short ? 10 : 13,
                  ),
                  decoration: BoxDecoration(
                    color: lined
                        ? null
                        : selected
                        ? accent.withValues(alpha: dark ? 0.17 : 0.12)
                        : p.ink.withValues(alpha: dark ? 0.07 : 0.045),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: selected
                            ? const _AccentCheck(key: ValueKey(true), size: 24)
                            : Container(
                                key: const ValueKey(false),
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: p.ink.withValues(alpha: 0.34),
                                    width: 1.4,
                                  ),
                                ),
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  label,
                                  maxLines: 1,
                                  softWrap: false,
                                  style: AppText.body(
                                    size: 16.5,
                                    weight: FontWeight.w700,
                                    height: 1.15,
                                    color: p.ink,
                                  ),
                                ),
                                if (chip != null && !lined) _chip(p),
                              ],
                            ),
                            const SizedBox(height: 3),
                            FitText(
                              sub,
                              maxLines: 1,
                              minSize: 12,
                              style: AppText.body(
                                size: 13.5,
                                weight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                height: 1.25,
                                color: selected
                                    ? Color.lerp(
                                        accent,
                                        p.ink,
                                        dark ? 0.15 : 0.25,
                                      )!
                                    : p.ink.withValues(alpha: 0.55),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        price,
                        maxLines: 1,
                        style: AppText.body(
                          size: 17,
                          weight: FontWeight.w700,
                          height: 1.15,
                          color: p.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Standing on the line, so the name and the price have the row.
              if (chip != null && lined)
                PositionedDirectional(end: 16, top: -10, child: _chip(p)),
            ],
          ),
        ),
      ),
    );
  }
}

/// The day the path ends, on a soft pill under the headline.
class _FinishPill extends StatelessWidget {
  const _FinishPill({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final Color accent = _accent(p);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 9, 16, 9),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: p.isDark ? 0.14 : 0.1),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.flag_rounded, size: 17, color: accent),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: AppText.body(
                size: 14,
                weight: FontWeight.w700,
                height: 1.2,
                color: p.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Over the button: what not paying takes, with a filled check.
class _TrustLine extends StatelessWidget {
  const _TrustLine({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const ExcludeSemantics(child: _AccentCheck(size: 17)),
        const SizedBox(width: 8),
        Flexible(
          child: FitText(
            text,
            maxLines: 1,
            minSize: 12,
            textAlign: TextAlign.center,
            style: AppText.body(
              size: 13.5,
              weight: FontWeight.w600,
              height: 1.3,
              color: p.ink.withValues(alpha: 0.78),
            ),
          ),
        ),
      ],
    );
  }
}

/// What the free plan has against what Astute+ has, a row a thing: a
/// muted check or a dash under Free, a filled check under Astute+, whose
/// column is a tint of the accent from the top of the table to its foot.
class _Compare extends StatelessWidget {
  const _Compare({super.key, required this.rows});

  /// Each thing's mark, its name, and whether the free plan has it.
  final List<(IconData, String, bool)> rows;

  static const double _free = 64;
  static const double _plus = 76;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.p;
    final Color accent = _accent(p);
    final TextStyle head = AppText.label(
      size: 12,
      weight: FontWeight.w800,
      spacing: 0.6,
      height: 1.2,
      color: p.ink.withValues(alpha: 0.5),
    );
    Widget row(int i, IconData icon, String name, bool free) => Padding(
      padding: EdgeInsets.only(top: i == 0 ? 0 : 2),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            const SizedBox(width: 14),
            Icon(icon, size: 19, color: p.ink.withValues(alpha: 0.55)),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  name,
                  style: AppText.body(
                    size: 14.5,
                    weight: FontWeight.w600,
                    height: 1.25,
                    color: p.ink,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: _free,
              child: Center(
                child: free
                    ? Icon(
                        Icons.check_rounded,
                        size: 20,
                        color: p.ink.withValues(alpha: 0.4),
                      )
                    : Container(
                        width: 12,
                        height: 2.5,
                        decoration: BoxDecoration(
                          color: p.ink.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
              ),
            ),
            const SizedBox(
              width: _plus,
              child: Center(child: _AccentCheck(size: 22)),
            ),
          ],
        ),
      ),
    );
    return Container(
      decoration: BoxDecoration(
        color: p.ink.withValues(alpha: p.isDark ? 0.05 : 0.035),
        borderRadius: BorderRadius.circular(22),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            bottom: 0,
            right: 0,
            width: _plus,
            child: ColoredBox(
              color: accent.withValues(alpha: p.isDark ? 0.14 : 0.1),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 46,
                  child: Row(
                    children: [
                      const Spacer(),
                      SizedBox(
                        width: _free,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: FitText(
                            l.paywallCompareFree.toUpperCase(),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            minSize: 8,
                            style: head,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: _plus,
                        child: FitText(
                          l.plusName,
                          maxLines: 1,
                          minSize: 10,
                          textAlign: TextAlign.center,
                          style: head.copyWith(
                            color: p.ink,
                            fontSize: 12.5,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                for (final (int i, (IconData icon, String name, bool free))
                    in rows.indexed)
                  row(i, icon, name, free),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
