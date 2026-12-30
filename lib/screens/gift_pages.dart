part of 'paywall_screen.dart';

// The new reader's gift (lib/state/gift.dart says who is given it, and
// when): its moment in the first run, where the offer of the store's trial
// would stand, and the page the morning after it ends.
//
// The moment is a gift and not a sale: Astute+ is the reader's for its
// days, with no card and nothing to cancel, said with the paywall's own
// pieces — the three lights, the headline with its painted words, what it
// opens, the days it goes by — and one button, to the day's five. The page
// at its end says what the days came to, in the reader's own numbers, and
// what goes back to the free plan; then the paywall, or the free plan, as
// plainly as each other.

/// The first run's gift: Astute+ given as the screen goes up, the moment
/// it says so, and [onDone] once, as the reader goes on to the day's five.
class GiftScreen extends StatefulWidget implements NamedScreen {
  const GiftScreen({super.key, required this.app, required this.onDone});

  final AppState app;
  final VoidCallback onDone;

  @override
  String get screenName => 'gift';

  @override
  State<GiftScreen> createState() => _GiftScreenState();
}

class _GiftScreenState extends State<GiftScreen> {
  bool _done = false;

  /// The day the gift starts, which its days are counted from.
  final DateTime _opened = DateTime.now();

  /// The card in the hand over the words, the same while the page is up.
  late final Pill? _card = _showCard(context, widget.app);

  /// Whether the offer was the page before this one (`trial.firstDay`): it
  /// has just named what Astute+ opens and held it up, so this one holds up
  /// the days instead, and does not say the same list twice.
  late final bool _afterOffer = widget.app.trialOfferedToday;

  @override
  void initState() {
    super.initState();
    // Given as it goes up, before any answer: an app closed on the moment
    // opens the next time on a reader who has it.
    unawaited(widget.app.startGift());
  }

  void _leave() {
    if (_done || !mounted) return;
    _done = true;
    widget.onDone();
  }

  /// Whether the note two days before the end can reach the reader: the
  /// nudge on, and a phone whose notifications are allowed or not asked
  /// about yet. Promised only then.
  bool get _canRemind =>
      remindersSupported &&
      widget.app.notificationsOn &&
      (widget.app.notificationsAllowed || !widget.app.pushAsked);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.p;
    final bool dark = p.isDark;
    final double homeBar = MediaQuery.viewPaddingOf(context).bottom;
    final double scale = MediaQuery.textScalerOf(context).scale(100) / 100;
    final bool oneScreen = scale <= 1.2;
    final bool short =
        MediaQuery.sizeOf(context).height -
            MediaQuery.paddingOf(context).vertical <
        700;
    final bool ai = cardAiOn(
      widget.app,
      Localizations.localeOf(context).languageCode,
    );

    // What the days open, as the trial's offer says it (`trial.perks`).
    final List<_Feature> perks = _trialPerks(
      l,
      ai: ai,
      listen: widget.app.listenOn && widget.app.bookAudioOn,
    );

    final int days = widget.app.giftDays;
    final bool shows = kPaywallShowFlag.on(widget.app.remoteHere);
    final bool hand =
        shows && _afterOffer && oneScreen && days <= _GiftHand.most;
    final Widget words = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Headline(
          key: const ValueKey('gift-headline'),
          // The number and its days on one line, whichever they end on.
          text: l.giftTitle(days).replaceFirst('$days ', '$days\u00a0'),
          mark: l.giftMark,
          // With no list under it, the room is the headline's.
          size: short ? 32 : (hand ? 41 : 36),
        ),
        Pad(
          padding: EdgeInsets.only(top: short ? 6 : (hand ? 10 : 8)),
          child: Text(
            l.giftLine,
            key: const ValueKey('gift-line'),
            style: AppText.body(
              size: short ? 14 : (hand ? 17 : 15.5),
              weight: FontWeight.w600,
              height: 1.38,
              color: p.ink.withValues(alpha: 0.78),
            ),
          ),
        ),
      ],
    );
    final Widget given = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!hand) ...[
          // On the smallest phones by name alone, so the days are on the
          // screen with the button.
          if (oneScreen && _tinyPhone(context))
            _ShowPoints(points: perks, short: true)
          else
            _FeatureList(features: perks),
          Gap(short ? 16 : 22),
        ],
        _GiftDays(
          key: const ValueKey('gift-days'),
          from: _opened,
          days: days,
          remind: _canRemind,
        ),
      ],
    );
    final Widget plain = Pad(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [Gap(short ? 8 : 14), words, Gap(short ? 16 : 22), given],
      ),
    );
    final double across = MediaQuery.sizeOf(context).width;

    /// The page in the [room] over the button: where the words leave some,
    /// the things the days open stand over them, as on the paywall's first
    /// screen, in place of an empty band under them.
    Widget body(double room) {
      if (!oneScreen) return plain;
      return _FitDown(
        height: room,
        child: shows
            // Air over the hand and over the button.
            ? Pad(
                padding: const EdgeInsets.only(top: 8, bottom: 18),
                child: _FirstFold(
                  height: math.max(0, room - 26),
                  short: short,
                  most: hand
                      ? _GiftHand.tallestOn(across, days)
                      : math.min(
                          kPaywallShowTall.value.toDouble(),
                          _ShowHand.tallestOn(across),
                        ),
                  hand: hand
                      ? _GiftHand(
                          key: const ValueKey('gift-hand'),
                          from: _opened,
                          days: days,
                        )
                      : _ShowHand(
                          key: const ValueKey('gift-show'),
                          card: _card,
                        ),
                  words: words,
                  plans: given,
                  more: const SizedBox.shrink(),
                ),
              )
            : plain,
      );
    }

    // A step of the first run, named for the funnel where the steps are.
    return Scaffold(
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
          SafeArea(
            child: Pad(
              padding: EdgeInsets.fromLTRB(22, 6, 22, homeBar > 0 ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // With the hand over the words the badge would only say
                  // the headline's first word again.
                  if (!shows) Row(children: [_PlusBadge(dark: dark)]),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, room) => _FadeFoot(
                        child: SingleChildScrollView(
                          key: const ValueKey('gift-scroll'),
                          child: body(room.maxHeight),
                        ),
                      ),
                    ),
                  ),
                  Gap(short ? 8 : 12),
                  ChunkyButton(
                    key: const ValueKey('gift-start'),
                    label: l.giftStart,
                    height: short ? 56 : 60,
                    depth: 5,
                    radius: 22,
                    labelSize: 16.5,
                    labelSpacing: 0.3,
                    fill: p.inverse,
                    ink: p.onInverse,
                    edge: dark ? const Color(0xFFA8A59D) : null,
                    shadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: dark ? 0.45 : 0.15,
                        ),
                        blurRadius: 34,
                        offset: const Offset(0, 16),
                      ),
                    ],
                    onPressed: _leave,
                  ),
                  Gap(short ? 10 : 14),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The gift's days held up as a hand of cards, one to a day with its own
/// date, in the rainbow's order: what was given a moment ago, as the app
/// deals anything. Each lies over the one before it and shows its corner, as
/// cards in a hand do, so every date can be read. The hand opens as the page
/// goes up; for a reader who asked for less motion it is open already.
class _GiftHand extends StatefulWidget {
  const _GiftHand({super.key, required this.from, required this.days});

  /// The gift's first day, and how many it lasts.
  final DateTime from;
  final int days;

  /// The most days a hand can hold and each date still be read.
  static const int most = 8;

  /// A card's width to its height; its corner that shows, and how far under
  /// the cards the point they turn about is, both to the height.
  static const double _wide = 0.68;
  static const double _corner = 0.3;
  static const double _under = 2.7;

  /// The turn from one card to the next.
  static double get _turn => _corner / (_under + 0.5);

  /// The half of the hand's turn, with [days] cards in it.
  static double _half(int days) => _turn * (days - 1) / 2;

  /// How far to a side the hand reaches, and how far down, to a card's
  /// height.
  static double _reach(int days) =>
      (_under + 0.5) * math.sin(_half(days)) +
      _wide / 2 * math.cos(_half(days));
  static double _tall(int days) =>
      0.5 +
      _under * (1 - math.cos(_half(days))) +
      0.5 * math.cos(_half(days)) +
      _wide / 2 * math.sin(_half(days));

  /// The tallest hand of [days] that stands whole on a screen [wide] across.
  static double tallestOn(double wide, int days) =>
      math.min(188, (wide - 20) / 2 / _reach(days)) * _tall(days);

  @override
  State<_GiftHand> createState() => _GiftHandState();
}

class _GiftHandState extends State<_GiftHand>
    with SingleTickerProviderStateMixin {
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1150),
  )..forward();

  /// The colours of the days: the subjects', in the rainbow's order.
  late final List<Color> _hues = [
    for (int i = 0; i < widget.days; i++)
      kTopics[kMixSubjects[(i * kMixSubjects.length / widget.days).floor()].key]
              ?.color ??
          kMixSubjects.first.color,
  ];

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool still = MediaQuery.disableAnimationsOf(context);
    final String locale = Localizations.localeOf(context).toString();
    final double screen = MediaQuery.sizeOf(context).width;
    final int n = widget.days;
    return ExcludeSemantics(
      child: IgnorePointer(
        child: LayoutBuilder(
          builder: (context, box) => OverflowBox(
            // To the screen's edges, past the page's own margins.
            maxWidth: math.max(box.minWidth, screen),
            child: AnimatedBuilder(
              animation: _open,
              builder: (context, _) {
                final double t = still ? 1 : _open.value;
                final double tall = box.maxHeight / _GiftHand._tall(n);
                final double wide = math.max(box.minWidth, screen);
                final Offset about = Offset(
                  wide / 2,
                  tall / 2 + tall * _GiftHand._under,
                );
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (int i = 0; i < n; i++)
                      _day(i, about: about, tall: tall, t: t, locale: locale),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _day(
    int i, {
    required Offset about,
    required double tall,
    required double t,
    required String locale,
  }) {
    // All of them rise together, then each goes to its place a beat after
    // the one before it.
    final double up = Curves.easeOutCubic.transform((t / 0.34).clamp(0, 1));
    final double go = Curves.easeOutBack.transform(
      ((t - 0.2 - i * 0.035) / 0.5).clamp(0, 1),
    );
    final int n = widget.days;
    final double angle = (i - (n - 1) / 2) * _GiftHand._turn * go;
    final double reach = tall * _GiftHand._under;
    final double w = tall * _GiftHand._wide;
    final Color hue = _hues[i];
    final Color ink = inkOn(hue);
    final DateTime day = DateTime(
      widget.from.year,
      widget.from.month,
      widget.from.day + i,
    );
    return Positioned(
      left: about.dx + math.sin(angle) * reach - w / 2,
      top: about.dy - math.cos(angle) * reach - tall / 2 + (1 - up) * 46,
      width: w,
      height: tall,
      child: Opacity(
        opacity: up,
        child: Transform.rotate(
          angle: angle,
          child: Container(
            key: ValueKey('gift-day-$i'),
            decoration: BoxDecoration(
              color: hue,
              borderRadius: rounded(tall * 0.098),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.26),
                  blurRadius: 12,
                  offset: const Offset(-3, 3),
                ),
              ],
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: tall * 0.062,
                  top: tall * 0.072,
                  child: _index(day, tall: tall, ink: ink, locale: locale),
                ),
                // The last is the one seen whole: its other corner too, the
                // other way up, as on any playing card.
                if (i == n - 1)
                  Positioned(
                    right: tall * 0.062,
                    bottom: tall * 0.072,
                    child: Transform.rotate(
                      angle: math.pi,
                      child: _index(day, tall: tall, ink: ink, locale: locale),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A day as a card's corner says it: the weekday, and the day of the month.
Widget _index(
  DateTime day, {
  required double tall,
  required Color ink,
  required String locale,
}) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  mainAxisSize: MainAxisSize.min,
  children: [
    Text(
      DateFormat.E(locale).format(day),
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.visible,
      textScaler: TextScaler.noScaling,
      style: AppText.label(
        size: math.max(12, tall * 0.081),
        weight: FontWeight.w700,
        spacing: 0,
        height: 1.1,
        color: ink.withValues(alpha: 0.86),
      ),
    ),
    Text(
      '${day.day}',
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.visible,
      textScaler: TextScaler.noScaling,
      style: AppText.display(
        size: tall * 0.17,
        weight: FontWeight.w600,
        height: 1.12,
        spacing: -0.5,
        color: ink,
      ).copyWith(fontFeatures: const [FontFeature.liningFigures()]),
    ),
  ],
);

/// The paywall's badge, as wide as its word.
class _PlusBadge extends StatelessWidget {
  const _PlusBadge({required this.dark});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Container(
      height: 34,
      padding: margins(context, const EdgeInsets.symmetric(horizontal: 16)),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: p.inverse,
        borderRadius: rounded(99),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.4 : 0.12),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Text(
        context.l10n.plusNameCaps,
        style: AppText.label(
          size: 12,
          weight: FontWeight.w700,
          spacing: 2.4,
          height: 1,
          color: p.onInverse,
        ),
      ),
    );
  }
}

/// The gift as the days it goes by, on the trial's own rail: today, when
/// all of it opens and nothing is paid; the last day but one, when the note
/// comes, where it can reach the reader; and the day after the last, the
/// free plan again, with nothing charged — no price on it, because there is
/// none.
class _GiftDays extends StatelessWidget {
  const _GiftDays({
    super.key,
    required this.from,
    required this.days,
    required this.remind,
  });

  /// The gift's first day, and how many it lasts.
  final DateTime from;
  final int days;

  /// Whether the note two days before the end can reach the reader.
  final bool remind;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.p;
    final List<Color> hues = p.isDark ? _perkHues : _perkHuesOnPaper;
    final String locale = Localizations.localeOf(context).toString();
    String date(int after) => formatDay(
      DateFormat.MMMd(locale),
      DateTime(from.year, from.month, from.day + after),
    );
    const int warn = AppState.kGiftNoticeDays;
    final List<_TrialStep> steps = [
      _TrialStep(
        name: l.trialStepToday,
        date: date(0),
        line: l.trialStepTodayLine,
        hue: hues[0],
        today: true,
      ),
      if (remind && days > warn)
        _TrialStep(
          // Counted from today as day 1: of fourteen days, the thirteenth.
          name: l.trialStepDay(days - warn + 1),
          date: date(days - warn),
          line: l.trialStepReminderLine(warn),
          hue: hues[1],
        ),
      _TrialStep(
        name: l.trialStepDay(days + 1),
        date: date(days),
        line: l.giftStepEndLine,
        hue: hues[2],
      ),
    ];
    return Container(
      padding: margins(context, const EdgeInsets.fromLTRB(16, 16, 18, 16)),
      decoration: BoxDecoration(
        color: p.surfaceRaised,
        borderRadius: rounded(24),
        border: Border.all(color: p.ink.withValues(alpha: 0.09), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (int i, _TrialStep step) in steps.indexed)
            _TrialStepRow(
              key: ValueKey('gift-step-$i'),
              step: step,
              first: i == 0,
              last: i == steps.length - 1,
            ),
        ],
      ),
    );
  }
}

/// Whether the gift's end could be said today, whatever the store will say:
/// a gift over and never said to be, for a reader with no plan. Today
/// looks for the page ([showGiftEndWhenDue]) only then.
///
/// The store's free days end the same way, on the same page; the store is
/// who knows of them, so any reader without Astute+ is worth the question.
bool giftEndMayBeDue(AppState app) =>
    (app.giftEndsOn != null &&
        app.giftEndShownOn == null &&
        !app.onGift &&
        !app.paidPlus) ||
    (!app.isPlus &&
        (app.remoteContext('en').lapsed || Subscription.instance.ready));

/// [showGiftEndIfDue], once the store has answered — a few seconds at the
/// most, at launch — so that a plan bought on another phone is heard of
/// before the page says the gift is over. A store that does not answer, or
/// answers when the reader has long been doing something else, leaves the
/// page for another morning.
Future<bool> showGiftEndWhenDue(BuildContext context, AppState app) async {
  final Subscription store = Subscription.instance;
  if (store.hasStore && !store.ready) {
    final Stopwatch waited = Stopwatch()..start();
    final Completer<void> answered = Completer<void>();
    void heard() {
      if (!store.ready || answered.isCompleted) return;
      store.removeListener(heard);
      answered.complete();
    }

    store.addListener(heard);
    await answered.future;
    if (waited.elapsed > _giftEndWaits || !context.mounted) return false;
  }
  return showGiftEndIfDue(context, app);
}

/// How long after Today is there the store's answer still raises the page.
const Duration _giftEndWaits = Duration(seconds: 8);

/// True while the gift's end is being looked for: one at a time.
bool _giftEndLooking = false;

/// Raises the page that says the gift is over, if it is due ([giftEndDue]),
/// over [context]'s screen — Today, the morning after the gift, before the
/// five are begun — and only while Today is the screen in front. Noted as
/// it rises, so it rises once whatever happens next. True when it rose.
///
/// The store's free days, over and not paid past, come first: they are the
/// later of the two, and say what the reader last had ([trialEndDue]).
Future<bool> showGiftEndIfDue(BuildContext context, AppState app) async {
  final FreeDays? had = trialEndDue(app)
      ? Subscription.instance.freeDays
      : null;
  if (_giftEndLooking || (had == null && !giftEndDue(app))) return false;
  // Never over another screen, nor from a tab the reader has left.
  if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
  if (!(ScreenPresence.maybeOf(context)?.showing ?? true)) return false;
  _giftEndLooking = true;
  try {
    if (had != null) await app.notedTrialEnd(had.ends);
    // With both over, the one page says it for both.
    if (had == null || app.giftEndsOn != null) await app.notedGiftEnd();
    if (!context.mounted) return false;
    unawaited(
      Navigator.of(
        context,
        rootNavigator: true,
      ).push(GiftEndScreen.route(app, had: had)),
    );
    return true;
  } finally {
    _giftEndLooking = false;
  }
}

/// The morning after the gift: what its days came to, in the reader's own
/// numbers, what the free plan deals from today, "Keep Astute+" — the
/// paywall, in its place — and "Continue for free".
class GiftEndScreen extends StatefulWidget implements NamedScreen {
  const GiftEndScreen({
    super.key,
    required this.app,
    this.had,
    this.numbers,
    this.preview = false,
  });

  final AppState app;

  /// The store's free days it says the end of; null, the gift's.
  final FreeDays? had;

  /// What it says: the reader's own numbers, worked out as it opens, when
  /// null; a preview's otherwise.
  final GiftNumbers? numbers;

  /// Opened only to be looked at, from the developer tools or the camera:
  /// it says nothing to the numbers and stays up on a phone with Astute+.
  final bool preview;

  /// The page as it rises: a fade over Today; for a reader who asked for
  /// less motion, there at once.
  static Route<void> route(
    AppState app, {
    FreeDays? had,
    GiftNumbers? numbers,
    bool preview = false,
  }) => AstuteRouteBuilder<void>(
    fullscreenDialog: true,
    transitionDuration: const Duration(milliseconds: 600),
    reverseTransitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (_, _, _) =>
        GiftEndScreen(app: app, had: had, numbers: numbers, preview: preview),
    transitionsBuilder: (context, animation, _, child) =>
        MediaQuery.disableAnimationsOf(context)
        ? child
        : FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: const Interval(0.15, 1, curve: Curves.easeOut),
              reverseCurve: Curves.easeIn,
            ),
            child: child,
          ),
  );

  @override
  String get screenName => 'gift end';

  @override
  State<GiftEndScreen> createState() => _GiftEndScreenState();
}

class _GiftEndScreenState extends State<GiftEndScreen> {
  bool _done = false;
  String _leftBy = 'back';
  final Stopwatch _open = Stopwatch()..start();

  late final GiftNumbers _numbers =
      widget.numbers ?? GiftNumbers.of(widget.app, had: widget.had);

  /// What the funnel calls the days that are over.
  String get _of => widget.had == null ? 'gift' : 'trial';

  @override
  void initState() {
    super.initState();
    widget.app.addListener(_watchPlan);
    Subscription.instance.addListener(_watchPlan);
    if (!widget.preview) {
      Analytics.capture('gift end shown', {
        'of': _of,
        'days_read': _numbers.days,
        'cards_read': _numbers.cards,
        'asked': _numbers.asked,
        'right': _numbers.right,
        'subjects': _numbers.subjects,
        'has_gap': _numbers.gap != null,
        'gap_moved': _numbers.gapMoved,
        'back_right': _numbers.backRight,
        'random': _numbers.random,
      });
    }
  }

  @override
  void dispose() {
    widget.app.removeListener(_watchPlan);
    Subscription.instance.removeListener(_watchPlan);
    if (!widget.preview) {
      Analytics.capture('gift end closed', {
        'of': _of,
        'left_by': _leftBy,
        'ms_open': _open.elapsedMilliseconds,
        'is_plus': widget.app.isPlus,
      });
    }
    super.dispose();
  }

  /// Astute+ the reader's after all — bought on another phone, restored —
  /// and there is nothing to say: the page goes. Never on a preview.
  void _watchPlan() {
    if (_done || widget.preview) return;
    if (widget.app.paidPlus || Subscription.instance.isPlus) {
      scheduleMicrotask(() => _leave('plus already'));
    }
  }

  void _leave(String how) {
    if (_done || !mounted) return;
    _done = true;
    _leftBy = how;
    Navigator.of(context).maybePop();
  }

  /// The paywall, in the page's place.
  void _keep() {
    if (_done || !mounted) return;
    _done = true;
    _leftBy = 'keep';
    Navigator.of(context).pushReplacement(
      AstuteRoute<void>(
        builder: (_) => PaywallScreen(app: widget.app, source: '$_of end'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.p;
    final bool dark = p.isDark;
    final GiftNumbers n = _numbers;
    final double homeBar = MediaQuery.viewPaddingOf(context).bottom;
    final double scale = MediaQuery.textScalerOf(context).scale(100) / 100;
    final bool oneScreen = scale <= 1.2;
    final bool short =
        MediaQuery.sizeOf(context).height -
            MediaQuery.paddingOf(context).vertical <
        700;
    // On a tall phone everything a size or two up, so the page fills the
    // screen it is on rather than leave a band empty over the button.
    final bool roomy =
        oneScreen &&
        MediaQuery.sizeOf(context).height -
                MediaQuery.paddingOf(context).vertical >=
            740;
    final bool ai = cardAiOn(
      widget.app,
      Localizations.localeOf(context).languageCode,
    );
    final List<Color> hues = dark ? _perkHues : _perkHuesOnPaper;
    // The paywall's own three points, said as what goes: the five chosen, the
    // books and the courses, the assistant (where there is none, the misses).
    final List<String> lost = [
      l.giftLossRandom(n.random),
      l.giftLossBooks,
      ai ? l.giftLossAsk : l.giftLossMisses,
    ];

    final Widget body = Pad(
      padding: EdgeInsets.only(bottom: short ? 12 : 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: short
                ? 0
                : roomy
                ? 22
                : 10,
          ),
          Text(
            _offerCaps(
              context,
              widget.had == null ? l.giftEndEyebrow : l.trialEndEyebrow,
            ),
            key: const ValueKey('gift-end-eyebrow'),
            style: AppText.label(
              size: 12,
              weight: FontWeight.w700,
              spacing: 2,
              color: p.inkMuted,
            ),
          ),
          Gap(short ? 4 : 8),
          Semantics(
            header: true,
            child: FitText(
              l.giftEndTitle(n.of),
              key: const ValueKey('gift-end-title'),
              maxLines: 2,
              minSize: 26,
              wholeWords: true,
              style: AppText.display(
                size: short
                    ? 31
                    : roomy
                    ? 44
                    : 38,
                weight: FontWeight.w500,
                height: 1.04,
                spacing: -1.1,
                color: p.ink,
              ),
            ),
          ),
          SizedBox(
            height: short
                ? 10
                : roomy
                ? 26
                : 18,
          ),
          _GiftFigures(numbers: n, short: short, roomy: roomy),
          SizedBox(
            height: short
                ? 14
                : roomy
                ? 34
                : 26,
          ),
          Text(
            _offerCaps(context, l.giftLossTitle),
            key: const ValueKey('gift-end-loss-title'),
            style: AppText.label(
              size: 12,
              weight: FontWeight.w700,
              spacing: 2,
              color: p.inkMuted,
            ),
          ),
          Gap(short ? 8 : 12),
          for (final (int i, String line) in lost.indexed)
            Pad(
              padding: EdgeInsets.only(
                top: i == 0
                    ? 0
                    : short
                    ? 8
                    : roomy
                    ? 16
                    : 11,
              ),
              child: Container(
                key: ValueKey('gift-end-loss-$i'),
                padding: margins(
                  context,
                  const EdgeInsetsDirectional.only(
                    start: 13,
                    top: 1,
                    bottom: 1,
                  ),
                ),
                decoration: BoxDecoration(
                  border: BorderDirectional(
                    start: BorderSide(color: hues[i % hues.length], width: 2),
                  ),
                ),
                child: Text(
                  line,
                  style: AppText.body(
                    size: short
                        ? 14
                        : roomy
                        ? 16.5
                        : 15,
                    weight: FontWeight.w500,
                    height: 1.35,
                    color: p.ink.withValues(alpha: 0.86),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    final List<Widget> foot = [
      Gap(short ? 8 : 12),
      ChunkyButton(
        key: const ValueKey('gift-end-keep'),
        label: l.giftKeep,
        height: short ? 52 : 60,
        depth: 5,
        radius: 22,
        labelSize: 16.5,
        labelSpacing: 0.3,
        fill: p.inverse,
        ink: p.onInverse,
        edge: dark ? const Color(0xFFA8A59D) : null,
        shadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.45 : 0.15),
            blurRadius: 34,
            offset: const Offset(0, 16),
          ),
        ],
        onPressed: _keep,
      ),
      Gap(short ? 8 : 10),
      // The free plan, quiet words under the button, as on every sheet.
      SheetSecondary(
        key: const ValueKey('gift-end-free'),
        label: l.trialOfferFree,
        onTap: () => _leave('free'),
      ),
      Gap(short ? 10 : 14),
    ];

    return ScreenView(
      name: 'gift end',
      child: Scaffold(
        key: const ValueKey('gift-end'),
        backgroundColor: p.surface,
        body: SafeArea(
          child: Pad(
            padding: EdgeInsets.fromLTRB(24, 6, 24, homeBar > 0 ? 0 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, room) => _FadeFoot(
                      child: SingleChildScrollView(
                        key: const ValueKey('gift-end-scroll'),
                        child: oneScreen
                            ? _FitDown(height: room.maxHeight, child: body)
                            : body,
                      ),
                    ),
                  ),
                ),
                ...foot,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The gift's numbers, two to a row between hairlines, as the first week's
/// page sets its own: the cards read, the days read of its days, the answers
/// right, and the moves missed and then got right; the subjects read where
/// one of those cannot be said.
class _GiftFigures extends StatelessWidget {
  const _GiftFigures({
    required this.numbers,
    required this.short,
    required this.roomy,
  });

  final GiftNumbers numbers;
  final bool short;
  final bool roomy;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.p;
    final String locale = Localizations.localeOf(context).toString();
    final GiftNumbers n = numbers;
    // Two more after the cards and the days, the first two that can be said:
    // the answers right, the mistakes put right, the subjects.
    final List<_OfferFigure> more = [
      if (n.rightSaid)
        (
          key: 'right',
          value: '${n.right}/${n.asked}',
          label: l.giftEndRight,
          note: null,
          word: false,
        ),
      if (n.backRight > 0)
        (
          key: 'back',
          value: '${n.backRight}',
          label: l.giftEndBackRight(n.backRight),
          note: null,
          word: false,
        ),
      if (n.subjects > 1)
        (
          key: 'subjects',
          value: '${n.subjects}',
          label: l.giftEndSubjects(n.subjects),
          note: null,
          word: false,
        ),
    ];
    final List<_OfferFigure> figures = [
      (
        key: 'cards',
        value: NumberFormat.decimalPattern(locale).format(n.cards),
        label: l.pillReadWord(n.cards),
        note: null,
        word: false,
      ),
      (
        key: 'days',
        value: '${n.days}/${n.of}',
        label: l.giftEndDaysLabel,
        note: null,
        word: false,
      ),
      ...more.take(2),
    ];
    final BorderSide rule = BorderSide(color: p.line);
    final EdgeInsets row = EdgeInsets.symmetric(
      vertical: short
          ? 7
          : roomy
          ? 17
          : 11,
    );
    return Container(
      key: const ValueKey('gift-end-figures'),
      decoration: BoxDecoration(border: Border(bottom: rule)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < figures.length; i += 2)
            Container(
              decoration: BoxDecoration(border: Border(top: rule)),
              padding: row,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _OfferFigureCell(
                      figure: figures[i],
                      short: short,
                      roomy: roomy,
                      ink: p.ink,
                    ),
                  ),
                  if (i + 1 < figures.length) ...[
                    const Gap.across(16),
                    Expanded(
                      child: _OfferFigureCell(
                        figure: figures[i + 1],
                        short: short,
                        roomy: roomy,
                        ink: p.ink,
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
