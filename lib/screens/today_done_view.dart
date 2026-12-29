import '../retention/retention_live.dart' show RetentionEvening;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../widgets/less_more.dart' show WeeklySuggestion;

import '../l10n/l10n.dart';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../data/pills_repository.dart' show dateKey, kPillsPerDay;
import '../explore/blocks/core/your_five_block.dart' show openTodaysFive;
import '../models/pill.dart';
import '../data/daily.dart';
import '../data/skill_levels.dart';
import '../data/skills.dart';
import '../state/app_state.dart';
import '../state/debug_looks.dart';
import '../sync/subscription.dart';
import '../analytics.dart';
import '../theme.dart';
import '../widgets/pill_card_stack.dart' show kDeckMargin, kTodayHeadTop;
import '../widgets/card_edge.dart';
import '../widgets/fit_text.dart';
import '../widgets/hard_ring.dart';
import '../widgets/flip_card.dart';
import '../widgets/hold_to_keep.dart';
import '../widgets/liked_mark.dart';
import '../widgets/skill_mark.dart';
import 'journey_screen.dart';
import '../widgets/motion.dart';
import '../widgets/sixth_card.dart';
import '../widgets/premium.dart';
import '../data/topics.dart';
import '../widgets/day_moment.dart';
import '../widgets/share_day.dart';
import '../widgets/share_sheet.dart';
import '../widgets/shelf_ask.dart';
import '../widgets/learn_looks.dart' show markedSkills;
import '../widgets/subject_icon.dart';
import '../widgets/web/card_thumb.dart';
import '../l10n/dates.dart';
import '../remote/knobs.dart';
import '../remote/remote_screens.dart' show LooksRemote;
import '../widgets/remote_message.dart';

/// The Today tab once the five are done, from artboard 66a.
///
/// At rest the tab is a shelf. The day's five come back as a real carousel —
/// swipe through them, tap one to turn it over — so "review" is the screen
/// itself and not a button. Under the card at the front a glow in its
/// colour, rather than a coloured ground. Then the one thing no earlier
/// version had: the subject that opens tomorrow, already named tonight,
/// which is the strongest return hook a daily product has. The primary
/// action goes to the Explore tab's best of today, and the extra pills sit
/// quietly under it.
///
/// Which card is at the front belongs to the screen above, because the
/// header's dot and the glow behind everything take that card's colour.
/// What the card after the fifth says about the plan tonight, on the
/// free plan, with a key for what it says: the evening a week is kept,
/// that tomorrow has one more of their own, said once, where it reads as a
/// reward rather than a rule. It is said on the card that makes the offer,
/// beside what Astute+ keeps, and only once the day is done, because until
/// then tonight has not happened.
/// What the offer's button says: the free days the store will give this
/// reader, as many as it gives, or plainly Astute+ once they have had them
/// — the store gives the trial once, and a button that promises it again
/// is one Apple would charge through.
String plusActionOf(BuildContext context) {
  final int? days = Subscription.instance.trialDays;
  return days == null ? context.l10n.getPlus : context.l10n.magicUnlock(days);
}

(String, String)? weekNoteOf(BuildContext context, AppState app) {
  if (app.isPlus || !app.todayCompleted) return null;
  if (app.tomorrowIsRewarded) {
    // A Sunday after a week kept has the week's extra card and Sunday's.
    final DateTime tomorrow = DateTime(
      app.today.year,
      app.today.month,
      app.today.day + 1,
    );
    return (
      'week-reward',
      isSunday(tomorrow)
          ? context.l10n.weekKeptSundayFourOwn
          : context.l10n.weekKeptThreeOwn,
    );
  }
  return null;
}

/// How the finished day heads its shelf, and where the day is sent from.
///
/// The row over the shelf read "Day 4 · five read", with "See again" and
/// the day's share beside it. The owner: of course five were read, the
/// shelf under it is the five. Three heads without the count were drawn for
/// him (tool/today_head_shots.dart photographs each). He chose the first,
/// [kDoneHead], with "See again" back beside the share: the five again at
/// full size, from the first card, exactly as Explore's "Your five from
/// today" opens them ([openTodaysFive]). The developer tools can take the
/// row away ([DoneHead.none], DebugLooks), so he can set the bigger card
/// beside it on his own phone.
enum DoneHead {
  /// Which day this is, set as Today names itself while the five are read
  /// and in the same place, so finishing the day changes the word and not
  /// the screen; "See again" and the day sent at the end of the row.
  title,

  /// No row over the shelf: the card rises into the room, and "See again"
  /// and the day sent stand at the two ends of the row of dots under it.
  none,

  /// The day's name in the middle and its date under it, as a phone's
  /// photos name the day of the one in front; the day sent at the end of
  /// the row.
  masthead,
}

/// The head the app ships: [DoneHead.none], no row over the shelf, so the
/// card is bigger; the owner's choice on 29 November 2026. The server can
/// pick another (`looks`, `doneHead`).
const DoneHead kDoneHead = DoneHead.none;

class TodayDoneView extends StatefulWidget {
  /// The most the card rises, from the server (`done.rise`): how high, and
  /// so how tall, the finished day's cards stand, moved without a build.
  /// Whether a finished day's card keeps its back ready behind its front
  /// (1) so it is there the moment the card turns, or builds it only as it
  /// turns (0), as before.
  static const RemoteNumber kWarmBack = RemoteNumber(
    'done.warmBack',
    fallback: 1,
    min: 0,
    max: 1,
  );

  /// How tall a finished day's card may stand over the shape its picture
  /// was taken at, in hundredths: 100 is that shape exactly, every card
  /// filled by its picture to the foot; 125 is a quarter taller where the
  /// phone has the room, with empty ground under a drawn card's picture.
  static const RemoteNumber kTallMost = RemoteNumber(
    'done.cardTall',
    fallback: 111,
    min: 100,
    max: 125,
  );

  /// How far the middle of "tap to flip" stands over the card's foot, on
  /// every card, in points on a card 366 across (the owner's choice of
  /// height, 21 December 2026).
  static const RemoteNumber kFlipHeight = RemoteNumber(
    'done.flipHeight',
    fallback: 45,
    min: 37,
    max: 90,
  );

  /// Where a drawn card's picture prints its own "tap to flip": its middle
  /// this far over the picture's foot, on a picture 366 across.
  static const double _printedFlip = 45;

  /// Whether a card [width] by [height] shows the picture taken at the
  /// shelf's proportion, rather than the deck's taller one.
  static bool atShelf(double width, double height) =>
      (width - height * WebThumbs.aspect) / 2 > kSideBandMost.value;

  /// The middle of the picture's own "tap to flip" over the foot of a card
  /// [width] by [height], and the picture's scale.
  static (double, double) printedFlip(double width, double height) {
    final bool shelf = atShelf(width, height);
    final double aspect = shelf ? WebThumbs.posterAspect : WebThumbs.aspect;
    final double tall = math.min(height, width / aspect);
    final double k = tall * aspect / 366;
    final double fill = fillFor(width, height);
    return (height - (tall - _printedFlip * k) * fill, k * fill);
  }

  /// The middle of "tap to flip" over the foot of a card [width] by
  /// [height], the same on a drawn card and one in words: never higher than
  /// a picture prints it, where its drawing begins.
  static double flipMiddle(double width, double height) =>
      math.min(kFlipHeight.value * width / 366, printedFlip(width, height).$1);

  /// 1: a finished day's card in words drops the thin rule across its
  /// middle and the number at its head, so its head and its body read like
  /// a drawn card's; 0: the rule and the number as before.
  /// How far a drawn card's picture may grow to fill a card taller than
  /// it, in hundredths: 100 leaves it at its size with empty ground under
  /// it; 112 lets it grow by up to an eighth, from the top, its side
  /// margins trimmed by the card's edge (`done.pictureFill`).
  static const RemoteNumber kFillMost = RemoteNumber(
    'done.pictureFill',
    fallback: 100,
    min: 100,
    max: 125,
  );

  /// How much the shelf's picture grows on a card [width] by [height]: 1
  /// where the deck's taller picture is shown or the card is no taller.
  static double fillFor(double width, double height) {
    if (!atShelf(width, height)) return 1;
    return (height * WebThumbs.posterAspect / width).clamp(
      1.0,
      math.max(1.0, kFillMost.value / 100),
    );
  }

  /// 1: a finished day's card in words is set as a drawn card is: its
  /// margins the page's, the answer smaller, the line to keep in a box
  /// named "what to keep" at the foot; 0: as before (`done.wordsAlign`).
  static const RemoteNumber kWordsAlign = RemoteNumber(
    'done.wordsAlign',
    fallback: 1,
    min: 0,
    max: 1,
  );

  /// The margin round a card in words, in points on a card 324 across
  /// (`done.wordsMargin`): 25 stands its head where a drawn card's is.
  static const RemoteNumber kWordsMargin = RemoteNumber(
    'done.wordsMargin',
    fallback: 25,
    min: 10,
    max: 32,
  );

  /// The size of the answer on the back of a card in words, in tenths of
  /// a point on a card 324 across (`done.wordsAnswer`).
  static const RemoteNumber kWordsAnswer = RemoteNumber(
    'done.wordsAnswer',
    fallback: 130,
    min: 120,
    max: 170,
  );

  /// The headline of a card in words, in hundredths of a drawn card's own
  /// on a card of the same shape: 100 sets the two alike (owner, 21 and 22
  /// December 2026: "non sono ancora tutte uguali").
  static const RemoteNumber kWordsHead = RemoteNumber(
    'done.wordsHead',
    fallback: 100,
    min: 80,
    max: 170,
  );

  /// A card in words fills its room (owner, 22 December 2026: half of it
  /// stood empty): the largest its question is set on the front, its answer
  /// on the back and an answer of a few words, in tenths of a point on a
  /// card 324 across. Each comes down until it fits.
  static const RemoteNumber kWordsFront = RemoteNumber(
    'done.wordsFront',
    fallback: 340,
    min: 200,
    max: 400,
  );
  static const RemoteNumber kWordsAnswerMost = RemoteNumber(
    'done.wordsAnswerMost',
    fallback: 175,
    min: 120,
    max: 220,
  );
  static const RemoteNumber kWordsShort = RemoteNumber(
    'done.wordsShort',
    fallback: 360,
    min: 130,
    max: 480,
  );

  /// The height a drawn card's page was laid out at, 366 across, for a card
  /// [width] by [height]: its headline and its gaps are shares of it
  /// (docs/cards/kit/astute-card.css).
  static double pageTall(double width, double height) =>
      366 / (atShelf(width, height) ? WebThumbs.posterAspect : WebThumbs.aspect);

  /// A drawn card's headline on a card [width] by [height], in points.
  static double headOf(double width, double height) =>
      math.max(18, 0.034 * pageTall(width, height)) *
      width /
      366 *
      kWordsHead.value /
      100;

  /// How large a plain drawn card's picture is drawn on its card, in
  /// hundredths: under 100 leaves the sides the room a card in words has.
  static const RemoteNumber kDrawnInset = RemoteNumber(
    'done.drawnInset',
    fallback: 100,
    min: 85,
    max: 100,
  );

  static const RemoteNumber kWordsPlain = RemoteNumber(
    'done.wordsPlain',
    fallback: 1,
    min: 0,
    max: 1,
  );

  static const RemoteNumber kRiseMost = RemoteNumber(
    'done.rise',
    fallback: 18,
    min: 0,
    max: 40,
  );

  /// The widest band of ground, in points, the deck's picture may leave
  /// either side of itself on a risen card before the shelf's own picture,
  /// which fills the card from side to side, is shown instead
  /// (`done.sideBand`).
  static const RemoteNumber kSideBandMost = RemoteNumber(
    'done.sideBand',
    fallback: 4,
    min: 0,
    max: 30,
  );

  /// How long the card takes to rise once the first heart lands, in
  /// milliseconds (`done.riseMs`).
  static const RemoteNumber kRiseMs = RemoteNumber(
    'done.riseMs',
    fallback: 260,
    min: 0,
    max: 1200,
  );

  /// How much of the faded hint's empty room the card rises over as well,
  /// in the first days (`done.riseOverHint`).
  static const RemoteNumber kRiseOverHint = RemoteNumber(
    'done.riseOverHint',
    fallback: 12,
    min: 0,
    max: 30,
  );

  final AppState app;

  /// The card at the front, and where a new pick goes.
  final int at;
  final ValueChanged<int> onPick;

  /// The day's name ("Day 4"), and the aside under it, at the head of the
  /// shelf in place of its eyebrow, drawn as [head] says. The Today tab
  /// passes them. On its own the shelf heads itself with the eyebrow.
  final ({String line, String? aside})? heading;

  /// The head the camera photographs instead (tool/today_head_shots.dart),
  /// so each can be seen in the real app. Null everywhere else.
  @visibleForTesting
  static DoneHead? headForShots;

  /// How the head is drawn: the camera's, when it asks for one; the
  /// server's (`looks`, `doneHead`); else [kDoneHead].
  static DoneHead get head =>
      headForShots ??
      DoneHead.values.asNameMap()[LooksRemote.of('doneHead')] ??
      kDoneHead;

  /// What the finished day holds, from the top (`done.parts`): the day's
  /// cards on their shelf with the dots under them, the line about
  /// tomorrow, the way to Your journey with the share beside it, the
  /// theme the week suggests more of, what the shelf asks ([ShelfAsk]) and
  /// the server's message. The shelf is the page, so no list leaves it out.
  static const RemoteParts kParts = RemoteParts(
    'done.parts',
    fallback: ['shelf', 'tomorrow', 'actions', 'suggestion', 'ask', 'message'],
    always: ['shelf'],
  );

  /// Where the finished day is sent from (DebugLooks.shareDay): as it
  /// ships, A, "See again" and the share's mark at the end of the row; B,
  /// the mark alone, the five again being Explore's; C, the mark alone
  /// under the day's own moment (lib/widgets/day_moment.dart); D, nothing
  /// at the end of the row and the day as a card after the five.
  static ShareDayPick get share => DebugLooks.shareDayPicked;

  /// Whether "See again" stands over the shelf, where the server says so
  /// ([kSeeAgain]).
  static bool get seeAgainOn => share == ShareDayPick.a;

  /// Set by a test or a camera that looks at "See again" itself, whatever
  /// the server says.
  static bool? seeAgainForShots;

  /// "See again" beside the day's dots (`done.seeAgain`): off as it ships,
  /// the owner having asked it gone (20 December 2026); the five are read
  /// again from the shelf itself.
  static const RemoteFlag kSeeAgain = RemoteFlag(
    'done.seeAgain',
    fallback: false,
  );

  /// Whether the share's mark stands over the shelf.
  static bool get shareMarkOn => share != ShareDayPick.d;

  /// Whether the day's own card follows the five on the shelf ([DayCard]).
  static bool get dayCardOn => share == ShareDayPick.d;

  /// 1: the card with the rim of every colour always closes the shelf, on
  /// either plan, whether or not it was dealt after the fifth: the day does
  /// not end at five (owner, 23 December 2026). 0: only on the free plan, and
  /// never on a day it was dealt after the five.
  static const RemoteNumber kSixthAlways = RemoteNumber(
    'done.sixthAlways',
    fallback: 1,
    min: 0,
    max: 1,
  );

  /// How many cards [app]'s shelf holds: the day's cards, the day's own
  /// card where it is tried, and the offer on the free plan, where three of
  /// the five came at random; never on Astute+, so nobody is sold what they
  /// already have, and never on a day the card after the fifth was dealt
  /// after the five, so nobody meets the same card twice in an evening.
  static int countOf(AppState app) =>
      app.todaysDeck.length +
      (dayCardOn ? 1 : 0) +
      (kSixthAlways.value == 0 && (app.isPlus || app.sixthDealtToday) ? 0 : 1);

  /// The colour the tab glows in with the card at [at] in front: a card's
  /// own; the day's card's, that of the card its picture sets large; and
  /// the offer's, which has no subject, the spectrum's violet.
  static Color glowOf(AppState app, int at) {
    final List<Pill> deck = app.todaysDeck;
    if (at < deck.length) return deck[at].color;
    if (dayCardOn && at == deck.length) {
      return DayPicture.heroOf(deck.take(kPillsPerDay).toList())?.color ??
          kSpectrum[9];
    }
    return kSpectrum[9];
  }

  const TodayDoneView({
    super.key,
    required this.app,
    required this.at,
    required this.onPick,
    this.heading,
    this.asideQuiet = false,
    this.onSeeAgain,
    this.onExplore,
  });

  /// Where the last card leads on Astute+, which has nothing to be sold: to
  /// Explore.
  final VoidCallback? onExplore;

  /// Opens the five again inside Today, under which the tab bar stays; null
  /// opens them in the viewer over the app ([openTodaysFive]).
  final VoidCallback? onSeeAgain;

  /// Whether the aside is drawn faded out, its room kept.
  final bool asideQuiet;

  @override
  State<TodayDoneView> createState() => _TodayDoneViewState();
}

class _TodayDoneViewState extends State<TodayDoneView>
    with SingleTickerProviderStateMixin {
  /// The artboard's card, and the distance between one card and the next.
  static const double _artWidth = 324;
  static const double _artHeight = 452;

  /// How far a card's shadow may spill past the room it sits in before the
  /// fade takes it. The canvas pads the shelf by this and pulls the padding
  /// straight back off with a negative margin.
  static const double _bleed = 90;

  /// The least room left below the card, whatever the screen.
  static const double _air = 14;

  /// The least room left above it: less than below, so the card starts
  /// just under the status bar and takes what was left there as height
  /// (the owner asked for the card a little higher, December 2026).
  static const double _airTop = 4;

  /// The card also rises into the slack under the status bar: on a phone
  /// whose top inset is the notch's or the island's (47, 59, 62) there are
  /// a good dozen points under it that nothing is drawn in, and on one
  /// with a plain status bar (20) a few. The owner asked for the shelf
  /// higher once more (December 2026), and again on the 20th, for a taller
  /// card: up to [TodayDoneView.kRiseMost], always at least [_riseLeast], never into the
  /// bar itself, and a few points clear of the island (which ends 48 down
  /// on a phone whose inset is 59).
  static const double _riseLeast = 6;

  /// The rise for a screen whose top inset is [top].
  static double riseFor(double top) => (top - 34)
      .clamp(
        math.min(_riseLeast, TodayDoneView.kRiseMost.value),
        TodayDoneView.kRiseMost.value,
      )
      .toDouble();

  /// This screen's rise, as the last layout found it.
  double _rise = _riseLeast;

  /// The stage's height, as the last layout found it.
  double _stageHeight = 0;

  /// How far the card's middle sits from the stage's: its top [_airTop]
  /// under the stage's, less the rise, whatever room is left under it (a
  /// card held by the width leaves the slack below, not above).
  double get _lift => _airTop - _rise + (_cardHeight - _stageHeight) / 2;

  /// What the card leaves at each side. The canvas gives it 39, which on a
  /// screen taller than the canvas leaves the card floating in the middle
  /// with the dots stranded under it; 24 lets the card grow into the room
  /// instead, and takes the dots down with it to the line about tomorrow.
  static const double _side = 24;

  /// Settles the cards after a drag. The curve overshoots a touch, so a
  /// card lands rather than stops.
  late final AnimationController _settle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  )..addListener(_tick);
  Animation<double>? _settling;

  /// How far the shelf has been pulled from rest, in points.
  double _dx = 0;

  /// Whether the card at the front has been turned to its answer. The
  /// finished day shows each card by its question, as it came in the deck,
  /// and a tap turns it over (the owner: the day's cards are not shown
  /// turned already). A drawn card's question is its picture taken at the
  /// shelf's own proportion, its drawing filling the room it has.
  bool _flipped = false;

  /// The pick this widget asked for, so the parent handing it back is not
  /// mistaken for the deck being reset under it.
  int? _pendingAt;

  /// Set by the layout, read by the gestures.
  double _cardWidth = _artWidth;
  double _cardHeight = _artHeight;

  /// How many cards the shelf holds: the deck, the day's own card where it
  /// is tried, and the offer after them ([TodayDoneView.countOf]).
  int _count(List<Pill> deck) => TodayDoneView.countOf(widget.app);

  /// Whether the card at [k] is the day's own, after the five (D).
  bool _isDayCard(List<Pill> deck, int k) =>
      TodayDoneView.dayCardOn && k == deck.length;

  /// The offer: the paywall.
  Future<void> _sell() =>
      requirePlus(context, widget.app, () {}, source: 'sixth card');

  /// Tomorrow's opening card, dealt once per state of the record rather
  /// than on every frame of a drag. The deal depends on the date, what has
  /// been read and answered, today's deck and the mix, so those are the key.
  Pill? _lead;
  String? _leadKey;

  Pill? _tomorrowsLead(AppState app) {
    final key = [
      dateKey(app.today),
      app.todaysDeck.length,
      app.seenIds.length,
      app.answers.length,
      app.pickedTopics.join(','),
      identityHashCode(app.topicWeights),
    ].join('|');
    if (key != _leadKey) {
      _leadKey = key;
      _lead = app.tomorrowsDeck.firstOrNull;
    }
    return _lead;
  }

  double get _step => _cardWidth - 2;

  @override
  void initState() {
    super.initState();
    // Retention screens left waiting by an earlier sitting this evening.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) RetentionEvening.resume(context, widget.app);
    });
    // The developer tools' "no top row", where the day is sent from, the
    // hard cards ringed and What to learn's look show at once: this Today is
    // kept alive beside the profile they are switched on.
    DebugLooks.noTopRow.addListener(_looksChanged);
    DebugLooks.shareDay.addListener(_looksChanged);
    DebugLooks.learn.addListener(_looksChanged);
    DebugLooks.hardCards.addListener(_looksChanged);
  }

  void _looksChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant TodayDoneView old) {
    super.didUpdateWidget(old);
    if (old.at == widget.at) return;
    if (widget.at == _pendingAt) {
      _pendingAt = null;
      return;
    }
    // Moved from outside: a new day, or a reset. Nothing to carry over.
    _settle.stop();
    _settling = null;
    _dx = 0;
    _flipped = false;
  }

  @override
  void dispose() {
    DebugLooks.noTopRow.removeListener(_looksChanged);
    DebugLooks.shareDay.removeListener(_looksChanged);
    DebugLooks.learn.removeListener(_looksChanged);
    DebugLooks.hardCards.removeListener(_looksChanged);
    _settle.dispose();
    super.dispose();
  }

  void _tick() {
    final anim = _settling;
    if (anim == null) return;
    setState(() => _dx = anim.value);
  }

  void _onDragStart(DragStartDetails d) {
    _settle.stop();
    _settling = null;
  }

  void _onDragUpdate(DragUpdateDetails d) {
    setState(() => _dx += d.delta.dx);
  }

  void _onDragEnd(DragEndDetails d) {
    final deck = widget.app.todaysDeck;
    final int at = widget.at;
    final double thrown = d.velocity.pixelsPerSecond.dx;
    // Either carried far enough or thrown hard enough: distance alone makes
    // a quick flick do nothing, and the flick is the gesture people make.
    int target = at;
    if ((_dx < -60 || thrown < -500) && at < _count(deck) - 1) {
      target = at + 1;
    } else if ((_dx > 60 || thrown > 500) && at > 0) {
      target = at - 1;
    }
    _goTo(target);
  }

  /// Brings [target] to the front from wherever the shelf is now. The cards
  /// keep their place on screen across the change of index, so what the
  /// finger left is exactly what the settle starts from.
  void _goTo(int target) {
    final int at = widget.at;
    if (target != at) {
      HapticFeedback.selectionClick();
      _dx += (target - at) * _step;
      _flipped = false;
      _pendingAt = target;
      widget.onPick(target);
    }
    _home();
  }

  void _home() {
    if (MediaQuery.disableAnimationsOf(context)) {
      setState(() => _dx = 0);
      return;
    }
    final anim = Tween<double>(begin: _dx, end: 0).animate(
      CurvedAnimation(parent: _settle, curve: const Cubic(0.3, 1.14, 0.3, 1)),
    );
    _settling = anim;
    _settle
      ..reset()
      ..forward();
  }

  void _flip() {
    HapticFeedback.selectionClick();
    setState(() => _flipped = !_flipped);
  }

  /// A tap on the card at the front turns it over; on a card beside it,
  /// brings that one to the front.
  void _onTapUp(TapUpDetails d, Size stage) {
    final deck = widget.app.todaysDeck;
    final int at = widget.at;
    final Offset centre = stage.center(Offset.zero).translate(0, _lift);
    for (final off in const [0, -1, 1]) {
      final int k = at + off;
      if (k < 0 || k >= _count(deck)) continue;
      final double x = off * _step + _dx;
      final double scale = 1 - math.min(x.abs() / _step, 1) * 0.07;
      final Rect box = Rect.fromCenter(
        center: centre.translate(x, 0),
        width: _cardWidth * scale,
        height: _cardHeight * scale,
      );
      if (!box.contains(d.localPosition)) continue;
      if (off == 0) {
        // The offer has no back; its button is its own.
        if (k < deck.length) _flip();
      } else {
        _goTo(k);
      }
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final deck = app.todaysDeck;
    if (deck.isEmpty) return const SizedBox.shrink();
    final int count = _count(deck);
    final int at = widget.at.clamp(0, count - 1);
    final DoneHead head = TodayDoneView.head;
    final List<String> parts = TodayDoneView.kParts.value;
    // The cards rise into the empty slack under the status bar, so only
    // where nothing stands between the two.
    _clear = parts.first == 'shelf' && head == DoneHead.none;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final String part in parts)
          if (part == 'shelf') ...[
            ?_head(context, deck, head),
            Expanded(child: _shelf(context, deck, at)),
            _dots(deck, count, at, head),
          ] else
            _part(app, part),
        // What the canvas leaves between the last line and the tab bar.
        const SizedBox(height: 16),
      ],
    );
  }

  /// A part of the page by its name in [TodayDoneView.kParts], every one
  /// but the shelf.
  Widget _part(AppState app, String name) => switch (name) {
    // Close under the dots: they count the deck, but they read as
    // belonging to whatever line they sit nearest, and that line is the
    // one about tomorrow.
    'tomorrow' => Padding(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 0),
      child: TomorrowLine(lead: _tomorrowsLead(app)),
    ),
    // The way on is the journey: where the day just went, on the ladder.
    // Beside it, the day sent as five squares.
    'actions' => Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: _Actions(app: app),
    ),
    // Once a week at most: the theme read to the end most, and whether to
    // deal more of it (lib/widgets/less_more.dart).
    'suggestion' => WeeklySuggestion(
      app: app,
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
    ),
    // What the shelf asks, when it asks anything: the question about usage
    // data, or Which parts, once. A card among the rest, never a sheet over
    // them (lib/widgets/shelf_ask.dart).
    'ask' => ShelfAsk(
      app: app,
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
    ),
    // And a message from the server, when one is due on the finished day
    // (lib/widgets/remote_message.dart): nothing otherwise.
    'message' => RemoteMessageSlot(
      app: app,
      place: 'today',
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
    ),
    _ => const SizedBox.shrink(),
  };

  /// Whether nothing stands over the shelf: neither a part the server put
  /// there nor a head with a row of its own.
  bool _clear = true;

  /// What stands over the shelf, as [head] draws it: never "five read",
  /// which the shelf under it says. "See again" is back beside the day
  /// sent (the owner's choice): it opens the cards themselves at full size,
  /// from the first, where the shelf has them in small.
  Widget? _head(BuildContext context, List<Pill> deck, DoneHead head) {
    final AppState app = widget.app;
    final Color ink = context.p.ink;
    final ({String line, String? aside})? heading = widget.heading;
    final String? aside = heading?.aside;
    final bool centred = head == DoneHead.masthead;
    // On its own, the shelf is headed by its eyebrow, as it always was.
    final String eyebrowText = context.l10n.shelfEyebrow(
      context.l10n.countWord('${deck.length}').toUpperCase(),
    );
    final TextStyle eyebrowStyle = AppText.label(
      size: 12,
      weight: FontWeight.w700,
      spacing: 1.4,
      color: ink.withValues(alpha: 0.4),
    );
    final Widget eyebrow = Text(
      eyebrowText,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: centred ? TextAlign.center : TextAlign.start,
      style: eyebrowStyle,
    );
    // Sent once the day is closed: the squares are the closed day's. Until
    // then its room is kept, so the name stands where it will stand. Where
    // the day is a card of its own on the shelf (D), it is sent from there
    // alone, and the end of the row is empty.
    final bool marked = TodayDoneView.shareMarkOn;
    final bool again =
        TodayDoneView.seeAgainOn &&
        (TodayDoneView.seeAgainForShots ??
            TodayDoneView.kSeeAgain.on(widget.app.remoteHere));
    final Widget share = !marked
        ? const SizedBox(width: _ShareDayButton.width)
        : app.dayClosed
        ? _ShareDayButton(app: app)
        : const SizedBox(width: _ShareDayButton.width);
    switch (head) {
      case DoneHead.title:
        final TextStyle name = AppText.display(
          size: 20,
          weight: FontWeight.w600,
          spacing: -0.4,
          color: ink,
        );
        return Padding(
          // Today's name, while the five are read, stands the deck's margin
          // and six in, under its row's top room; the day's stands there
          // too.
          padding: const EdgeInsets.fromLTRB(
            kDeckMargin + 6,
            kTodayHeadTop - 5,
            kDeckMargin,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                // The mark's height, and taller only where the reader's
                // text size sets the name taller than that: at the largest
                // the name ran out of its row, and the card over its foot.
                height: math.max(
                  _ShareDayButton.height,
                  heading == null
                      ? _textHeight(context, eyebrowText, eyebrowStyle)
                      : _textHeight(context, heading.line, name),
                ),
                child: LayoutBuilder(
                  builder: (context, box) {
                    // The name is never cut for the pill. Where the two do
                    // not share the line with the name at its least size —
                    // a long language, a larger text, a narrow phone — "See
                    // again" gives up its word and keeps its mark.
                    final double lead = heading == null
                        ? _textWidth(context, eyebrowText, eyebrowStyle)
                        : _textWidth(
                            context,
                            heading.line,
                            name.copyWith(fontSize: _leastName),
                          );
                    final bool compact =
                        again &&
                        lead +
                                12 +
                                _SeeAgainButton.widthOf(context) +
                                _ShareDayButton.width >
                            box.maxWidth;
                    return Row(
                      children: [
                        Expanded(
                          child: heading == null
                              ? eyebrow
                              : Semantics(
                                  header: true,
                                  child: FitText(
                                    heading.line,
                                    key: const ValueKey('shelf-day'),
                                    maxLines: 1,
                                    minSize: _leastName,
                                    style: name,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 12),
                        // "See again" as it ships (A); where it is tried
                        // away, the five again are Explore's alone.
                        if (again)
                          _SeeAgainButton(
                            app: app,
                            compact: compact,
                            onOpen: widget.onSeeAgain,
                          ),
                        if (marked) share,
                      ],
                    );
                  },
                ),
              ),
              _Aside(text: aside, quiet: widget.asideQuiet),
            ],
          ),
        );
      case DoneHead.none:
        // Nothing over the shelf but, on the day there is one, the aside;
        // a little air, so the card does not meet the status bar.
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 6, 24, 0),
          child: _Aside(text: aside, centred: true, quiet: widget.asideQuiet),
        );
      case DoneHead.masthead:
        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 3, 18, 0),
          child: Row(
            children: [
              // As wide as the share, so the name is in the middle.
              const SizedBox(width: _ShareDayButton.width + 8),
              Expanded(
                child: heading == null
                    ? eyebrow
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Semantics(
                            header: true,
                            child: FitText(
                              heading.line,
                              key: const ValueKey('shelf-day'),
                              maxLines: 1,
                              minSize: 13,
                              textAlign: TextAlign.center,
                              style: AppText.body(
                                size: 16,
                                weight: FontWeight.w700,
                                height: 1.2,
                                color: ink,
                              ),
                            ),
                          ),
                          // The aside on the day there is one; the date on
                          // every other.
                          FitText(
                            aside ?? _dateOf(context, app.today),
                            key: ValueKey(
                              aside == null ? 'shelf-date' : 'shelf-aside',
                            ),
                            maxLines: 1,
                            minSize: 10.5,
                            textAlign: TextAlign.center,
                            style: AppText.body(
                              size: 12,
                              weight: FontWeight.w500,
                              height: 1.3,
                              color: ink.withValues(alpha: 0.5),
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(width: 8),
              share,
            ],
          ),
        );
    }
  }

  /// The least the day's name is set at before "See again" beside it gives
  /// up its word.
  static const double _leastName = 15;

  /// The dots under the shelf, one a card; and where the head has no row,
  /// what the row held at the two ends of theirs, "See again" at the start
  /// and the day sent at the end, the dots kept in the middle.
  Widget _dots(List<Pill> deck, int count, int at, DoneHead head) {
    final Widget dots = _Dots(
      deck: deck,
      count: count,
      at: at,
      onPick: _goTo,
      dayCard: TodayDoneView.dayCardOn,
    );
    if (head != DoneHead.none) return dots;
    // Where the day is a card of its own (D), nothing stands at either end.
    final bool again =
        TodayDoneView.seeAgainOn &&
        (TodayDoneView.seeAgainForShots ??
            TodayDoneView.kSeeAgain.on(widget.app.remoteHere));
    if (!TodayDoneView.shareMarkOn) return dots;
    final AppState app = widget.app;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: LayoutBuilder(
        builder: (context, box) {
          // Both ends as wide as the wider of the two, so the dots stand in
          // the middle of the screen. The pill stands as far in from its
          // end as the share's round mark does from the other. Where that
          // leaves the dots too little room, "See again" keeps its mark
          // alone. Without it (B, C), the start keeps the share's room.
          const double inset =
              (_ShareDayButton.width - _ShareDayButton.face) / 2;
          double end(bool compact) => math.max(
            again
                ? inset + _SeeAgainButton.widthOf(context, compact: compact)
                : 0,
            _ShareDayButton.width,
          );
          final bool compact =
              again &&
              2 * end(false) + _Dots.widthOf(count) + 16 > box.maxWidth;
          return Row(
            children: [
              SizedBox(
                width: end(compact),
                child: again
                    ? Padding(
                        padding: const EdgeInsetsDirectional.only(start: inset),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: _SeeAgainButton(
                            app: app,
                            compact: compact,
                            onOpen: widget.onSeeAgain,
                          ),
                        ),
                      )
                    : null,
              ),
              Expanded(child: dots),
              SizedBox(
                width: end(compact),
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  // Sent once the day is closed, as from the row.
                  child: app.dayClosed ? _ShareDayButton(app: app) : null,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// The carousel: the card at the front full size and solid, its
  /// neighbours a step to either side, smaller and half faded, and the
  /// edges of the shelf dissolving into the ground.
  Widget _shelf(BuildContext context, List<Pill> deck, int at) {
    // How far the faded hint has given its room to the card: all of it from
    // the first heart on, in a glide the moment the heart lands, as the
    // owner asked (20 December 2026: settled later, at the next swipe, the
    // card "stayed low"). The hint is never said again after it
    // (AppState.heldOnce), so the card does not come back down.
    final bool given = widget.heading?.aside != null && widget.asideQuiet;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: given ? 1 : 0),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : Duration(milliseconds: TodayDoneView.kRiseMs.value),
      curve: Curves.easeOut,
      builder: (context, quiet, _) => LayoutBuilder(
        builder: (context, box) {
          // The card grows into its room rather than holding the canvas's
          // 324 by 452 and leaving the rest as black — the room is what sits
          // between the line above it and the dots below, and a card that
          // leaves a third of it empty puts those two lines a long way
          // apart. Everything printed on the card scales with its width, so
          // a wider card is the same card, bigger; the extra height beyond
          // the canvas's proportion is air inside the card, and is capped
          // before the card turns into a column.
          // (Taking the drawn cards' pictures' taller proportion instead made
          // every card narrower and its words smaller on a phone short of
          // room, and the owner liked the shelf less: the shape stays.)
          // The phone's own inset: the Today page has taken it off its
          // MediaQuery by here.
          // Not on a day a line stands over the shelf (hold a card you like,
          // the freeze, the gift ending): the card rose over its words.
          // Where that line is there but faded (the hint, a card liked
          // already) its room is empty: the card rises over it too, as on a
          // day without the line, and stands that much taller (owner, 20
          // December 2026: in the first days the cards had not risen at all).
          final double rise = riseFor(
            MediaQueryData.fromView(View.of(context)).viewPadding.top,
          );
          _rise = !_clear
              ? 0
              : widget.heading?.aside == null
              ? rise
              : (rise + TodayDoneView.kRiseOverHint.value) * quiet;
          final double room = math.max(
            0,
            box.maxHeight - _airTop - _air + _rise,
          );
          final double width = math.min(
            box.maxWidth - _side * 2,
            room * _artWidth / _artHeight,
          );
          _cardWidth = width;
          // No taller than the drawn cards' picture unless the document says
          // so: a card taller than its picture kept the picture's own "tap
          // to flip" above an empty foot, while a card in words had it at
          // the foot, and the day's five read as two kinds of card (owner,
          // 21 December 2026).
          _cardHeight = math.min(
            room,
            width *
                _artHeight /
                _artWidth *
                TodayDoneView.kTallMost.value /
                100,
          );
          _learnTags(deck);
          final Size stage = Size(box.maxWidth, box.maxHeight);
          _stageHeight = box.maxHeight;

          // Painted furthest-from-the-front first, so the front card is on
          // top, and only what could actually be on screen.
          final order = List<int>.generate(_count(deck), (k) => k)
            ..sort((a, b) => (b - at).abs().compareTo((a - at).abs()));
          final layers = <Widget>[];
          for (final k in order) {
            final double x = (k - at) * _step + _dx;
            if (x.abs() > stage.width / 2 + _cardWidth / 2) continue;
            final double dist = math.min(x.abs() / _step, 1);
            final bool front = k == at;
            // Keyed by its place on the shelf, and wrapped the same way at
            // the front as to the side: a card that changes place in the
            // paint order, or comes to the front, is the same card carried
            // over, not a new one built in its place. Built anew, the card
            // after the fifth started its rim's turn over mid-swipe.
            layers.add(
              Transform.translate(
                key: ValueKey('shelf-layer-$k'),
                offset: Offset(x, _lift),
                child: Transform.scale(
                  scale: 1 - dist * 0.07,
                  // Quieter to the side, as the deck's next card is: drawn
                  // toward the page rather than faded into a window onto it.
                  child: CardDim(
                    amount: dist * 0.5,
                    ground: context.p.surface,
                    // The day's cards, and its own card, at the shelf's
                    // scale; the offer after them at the deck's.
                    radius: k < deck.length || _isDayCard(deck, k)
                        ? 34 * _cardWidth / _artWidth
                        : 34,
                    child: ExcludeSemantics(
                      excluding: !front,
                      child: IgnorePointer(
                        ignoring: !front,
                        child: k < deck.length
                            ? _card(k, deck[k], glow: 1 - dist, front: front)
                            : _isDayCard(deck, k)
                            ? DayCard(
                                app: widget.app,
                                width: _cardWidth,
                                height: _cardHeight,
                              )
                            : _sixth(context),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (d) => _onTapUp(d, stage),
            onHorizontalDragStart: _onDragStart,
            onHorizontalDragUpdate: _onDragUpdate,
            onHorizontalDragEnd: _onDragEnd,
            child: SizedBox.fromSize(
              size: stage,
              child: OverflowBox(
                maxWidth: stage.width,
                maxHeight: stage.height + _bleed * 2,
                child: _Fade(
                  child: SizedBox(
                    width: stage.width,
                    height: stage.height + _bleed * 2,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: layers,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _card(int k, Pill pill, {required double glow, required bool front}) {
    final app = widget.app;
    final bool saved = app.isSaved(pill.id);
    // The mark the card carried in the deck, kept on the shelf: the reader's
    // own on the free plan, where the others came at random, and a card
    // back for another go on either plan. One card, marked one way.
    final String? chip = app.reviewIdsToday.contains(pill.id)
        ? context.l10n.againChip
        : !app.isPlus && app.ownIdsToday.contains(pill.id)
        ? context.l10n.forYouChip
        : null;
    String picture(bool back) => '${pill.id}-${back ? 'back' : 'front'}';
    // A hard card as it was in the deck: dark, ringed, HARD in its head
    // (hard_ring.dart). A drawn one is its picture taken so, on this paper,
    // inside the same ring.
    final Palette p = context.p;
    final Color? ring = HardRing.on(pill) ? HardRing.accentOf(pill, p) : null;
    final Pill shown = ring == null ? pill : HardRing.dressed(pill, p);
    // Each face under a key of its own that outlives a move: a card that
    // comes to the front is wrapped in the hold and the flip, a card that
    // leaves it is not, and without the key its picture was built anew on
    // each move and came up again over the grey — the shelf's flicker as
    // the day's cards were swiped through, or first appeared.
    Widget face(bool back) => KeyedSubtree(
      key: _faceKeys.putIfAbsent('$k-${picture(back)}', GlobalKey.new),
      child: _faceOf(k, pill, shown, ring, back, chip, glow, saved),
    );
    if (!front) return face(false);
    // Held down, the card is liked; the bookmark on its back saves it.
    return HoldToKeep(
      saved: app.isLiked(pill.id),
      ink: shown.ink,
      ground: shown.color,
      onToggle: () => app.toggleLiked(pill.id),
      child: FlipCard(
        showBack: _flipped,
        warm: TodayDoneView.kWarmBack.value == 1,
        front: face(false),
        back: face(true),
      ),
    );
  }

  /// The faces' keys, by place and picture (see [_card]).
  final Map<String, GlobalKey> _faceKeys = {};

  Widget _faceOf(
    int k,
    Pill pill,
    Pill shown,
    Color? ring,
    bool back,
    String? chip,
    double glow,
    bool saved,
  ) {
    final app = widget.app;
    String picture(bool back) => '${pill.id}-${back ? 'back' : 'front'}';
    return _CardFace(
      key: ValueKey('shelf-face-${pill.id}-${back ? 'back' : 'front'}'),
      pill: shown,
      ring: ring,
      come: _come.contains(picture(back)),
      onCome: () => _came(picture(back)),
      number: k + 1,
      chip: chip,
      width: _cardWidth,
      height: _cardHeight,
      back: back,
      glow: glow,
      saved: saved,
      liked: app.isLiked(pill.id),
      skill: skillMarkOf(pill, markedSkills(app)),
      onSave: () {
        HapticFeedback.mediumImpact();
        app.toggleSaved(pill.id);
      },
      onShare: () => showShareSheet(context, pill),
    );
  }

  /// The shelf's pictures that have come, by card and side: until one has,
  /// its card is its outline in grey, edge and light under it included.
  final Set<String> _come = {};

  void _came(String picture) {
    if (mounted && _come.add(picture)) setState(() {});
  }

  /// Reads the tag of each drawn card on the shelf with a heart or a skill's
  /// mark from its page, so they stand before the tag; drawn again once it
  /// is known.
  void _learnTags(List<Pill> deck) {
    for (final Pill pill in deck) {
      if (pill.web == null || CardTags.knows(pill.id)) continue;
      if (!widget.app.isLiked(pill.id) &&
          skillMarkOf(pill, markedSkills(widget.app)) == null) {
        continue;
      }
      CardTags.learn(pill).then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  /// The card after the five: the same one that appears when the fifth is
  /// thrown, kept here as the last card on the shelf, with no way past it
  /// but a swipe — which is the way past every other card.
  Widget _sixth(BuildContext context) {
    final app = widget.app;
    return SizedBox(
      key: const ValueKey('shelf-magic'),
      width: _cardWidth,
      height: _cardHeight,
      child: SixthCard(
        app: app,
        onAction: _sell,
        onExplore: widget.onExplore,
      ),
    );
  }
}

/// A count as a word, for the labels that say "today's five".
String spellCount(int n) {
  const words = [
    'NONE',
    'ONE',
    'TWO',
    'THREE',
    'FOUR',
    'FIVE',
    'SIX',
    'SEVEN',
    'EIGHT',
    'NINE',
    'TEN',
  ];
  return n < words.length ? words[n] : '$n';
}

/// The shelf dissolves at its sides, and a little at the foot, so the
/// cards read as passing behind the frame rather than being cut off by it.
class _Fade extends StatelessWidget {
  const _Fade({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) => const LinearGradient(
        colors: [
          Color(0x00000000),
          Colors.black,
          Colors.black,
          Color(0x00000000),
        ],
        stops: [0, 0.08, 0.92, 1],
      ).createShader(rect),
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black, Colors.black, Color(0x8C000000)],
          stops: [0, 0.88, 1],
        ).createShader(rect),
        child: child,
      ),
    );
  }
}

/// One face of a card on the shelf.
///
/// The front carries the question and the line to bring it up with; the
/// back the question small and the whole reveal under it. Both keep the
/// subject's mark at the top and the two things you do to a card at the
/// foot, so turning it over changes what you read and not where things are.
class _CardFace extends StatelessWidget {
  const _CardFace({
    super.key,
    required this.pill,
    required this.number,
    this.chip,
    required this.width,
    required this.height,
    required this.back,
    required this.glow,
    required this.saved,
    this.liked = false,
    this.skill,
    required this.onSave,
    required this.onShare,
    this.come = true,
    this.onCome,
    this.ring,
  });

  final Pill pill;
  final int number;

  /// The ring's colour, on a hard card ringed (hard_ring.dart): its edge,
  /// and on a card in words its subject's mark and name and HARD in its
  /// head, which a drawn one's picture carries itself. [pill] is then in the
  /// ringed colours already.
  final Color? ring;

  /// Whether the card's picture has come. Until it has, the card is plain
  /// grey with its save and share (CardThumb.waiting), and its edge and the
  /// light under it are grey too: nothing of its colour shows before the
  /// card does.
  final bool come;

  /// Told once the card's picture has come.
  final VoidCallback? onCome;

  /// Whether the reader liked the card: a heart in its head, on the right.
  final bool liked;

  /// The skill in focus the card trains, if any: its mark before the heart,
  /// as in the deck, only seen here.
  final Skill? skill;

  /// The deck's mark beside the subject, "For you" or "Again", when the
  /// card carried one.
  final String? chip;
  final double width;
  final double height;
  final bool back;

  /// How much of the card's own colour is thrown on the ground under it,
  /// 0 to 1. Full at the front, gone a step away.
  final double glow;
  final bool saved;
  final VoidCallback onSave;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final double s = width / _TodayDoneViewState._artWidth;
    final Color ink = pill.ink;
    // The card's own second and third colours: the ink let down for the
    // small print, and let down further for a panel. A pale card's dark
    // ink needs a touch less of both than white does on a saturated one.
    final bool darkInk = ink.computeLuminance() < 0.5;
    final Color sub = ink.withValues(alpha: darkInk ? 0.6 : 0.66);
    final Color soft = ink.withValues(alpha: darkInk ? 0.10 : 0.14);

    final Palette p = context.p;
    final CardSide side = back ? CardSide.back : CardSide.front;
    // The foot row stands where a drawn card's page has it: a row of 44,
    // 15 up from the foot, on a page 366 across, so "tap to flip" is level
    // with the save and share on every card.
    final double k = width / 366;
    final Widget words = Padding(
      padding: TodayDoneView.kWordsAlign.value == 1
          ? EdgeInsets.fromLTRB(
              TodayDoneView.kWordsMargin.value * s,
              (TodayDoneView.kWordsMargin.value - 2.3) * s,
              TodayDoneView.kWordsMargin.value * s,
              15 * k,
            )
          : EdgeInsets.fromLTRB(28 * s, 28 * s, 28 * s, 15 * k),
      child: _words(context, s, ink: ink, sub: sub, soft: soft),
    );
    // A free card with its picture is shown by it, whole: the card as the
    // reader met it, drawing and all, on the same shape, edge and glow as
    // any card here (a hard one ringed, its picture taken ringed on this
    // paper). Where the picture will not come, its words, as on a card that
    // has none.
    if (CardThumb.has(pill, side)) {
      final Color ground = CardThumb.groundFor(pill, p);
      // Of the card's two pictures, the one nearer its shape: on most phones
      // the one taken at the shelf's own proportion, which fills the card
      // from side to side as every card does; on a card the room has made
      // taller, the one taken at the deck's.
      // The deck's only where it would stand all but flush with the card's
      // sides: a band of ground either side of it reads as the card's
      // content pulled in from its edges (the owner's phone, the same card
      // low and risen side by side).
      final bool atShelf = TodayDoneView.atShelf(width, height);
      final Color mark = pill.web?.ground == null ? ink : inkOn(ground);
      // Grown to fill a taller card once it has come: the spare room was an
      // empty band at the card's foot (the owner's phone, a hard card).
      final double fill = come && atShelf
          ? TodayDoneView.fillFor(width, height)
          : 1;
      // A plain drawn card's picture runs nearer the card's sides than a
      // card in words does (the owner's phone, 21 December 2026: "troppo
      // vicina ai lati"): drawn a little smaller from the head, its words
      // stand where theirs do. A ringed picture is taken inset already.
      final double inset = ring == null
          ? TodayDoneView.kDrawnInset.value / 100
          : 1;
      final double trim = width * (1 - 1 / fill) / 2;
      return Container(
        key: const ValueKey('shelf-picture'),
        width: width,
        height: height,
        decoration: come
            ? _decoration(p, s, ground)
            : _decoration(p, s, CardThumb.waitingColour(p), glowing: false),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(34 * s),
          child: Transform.scale(
            scale: fill * inset,
            alignment: Alignment.topCenter,
            child: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: width,
                height: height / fill,
                child: CardThumb(
                  pill: pill,
                  side: side,
                  onCome: onCome,
                  // Taken 366 points across either way (tool/cards/thumbs.cjs): at
                  // the shelf's proportion, 366 by 511, so the page lays itself out
                  // with nearly the room it has on the deck and its drawing is
                  // drawn again at that size, not squashed (the owner's phone, a
                  // card of Space, once); its content then lines up with the card's
                  // sides, where the deck's picture, narrower than the card, stood
                  // in its middle with a band of ground either side (the owner's
                  // phone, a card of Psychology). Whole, from the top.
                  shelf: atShelf,
                  large: !atShelf,
                  fit: BoxFit.contain,
                  // While it comes, the card in grey with its save and share, in
                  // the grey's ink, as a photo still coming sits under its post's
                  // own buttons.
                  waiting: _PictureControls(
                    aspect: atShelf ? WebThumbs.posterAspect : WebThumbs.aspect,
                    saved: saved,
                    ink: p.ink.withValues(alpha: p.isDark ? 0.55 : 0.5),
                    onSave: onSave,
                    onShare: onShare,
                  ),
                  // Where the picture will not come, the card in words, with the
                  // same save and share as everywhere else.
                  fallback: ColoredBox(
                    color: pill.color,
                    child: Stack(
                      children: [
                        Positioned.fill(child: words),
                        Positioned.fill(
                          child: _PictureControls(
                            aspect: width / height,
                            saved: saved,
                            ink: ink,
                            onSave: onSave,
                            onShare: onShare,
                          ),
                        ),
                      ],
                    ),
                  ),
                  foreground: Stack(
                    children: [
                      _DrawnFlip(
                        width: width,
                        edge: ring == null ? 0 : HardRing.width * s,
                        height: height,
                        fill: fill,
                        ground: ground,
                        ink: mark,
                        scale: s,
                      ),
                      Positioned.fill(
                        child: _PictureControls(
                          aspect: atShelf
                              ? WebThumbs.posterAspect
                              : WebThumbs.aspect,
                          saved: saved,
                          // Once the page's own tag is known, so neither
                          // mark is ever set over it.
                          liked: liked && CardTags.read(pill.id),
                          skill: CardTags.read(pill.id) ? skill : null,
                          subject: pill.topic,
                          tag: CardTags.of(pill.id),
                          hard: ring != null,
                          ink: mark,
                          trim: trim,
                          edge: ring == null ? 0 : HardRing.width * s,
                          onSave: onSave,
                          onShare: onShare,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    // The save and share where the deck has them, at the deck's size: the
    // same on a card in words as on a drawn one (the owner: every card, the
    // same buttons in the same place).
    return Container(
      width: width,
      height: height,
      decoration: _decoration(p, s, pill.color),
      child: Stack(
        children: [
          Positioned.fill(child: words),
          Positioned.fill(
            child: _PictureControls(
              aspect: width / height,
              edge: ring == null ? 0 : HardRing.width * s,
              saved: saved,
              ink: ink,
              onSave: onSave,
              onShare: onShare,
            ),
          ),
        ],
      ),
    );
  }

  /// The card's shape, edge, glow and lift in [colour].
  BoxDecoration _decoration(
    Palette p,
    double s,
    Color colour, {
    bool glowing = true,
  }) {
    return BoxDecoration(
      color: colour,
      // The deck's corner, at the shelf's scale: one card, one shape.
      borderRadius: BorderRadius.circular(34 * s),
      // Ringed, a hard card; grey, as the rest of its edge, while its
      // picture comes.
      border: ring == null || !glowing
          ? cardHairline(colour, p.surface)
          : Border.all(color: ring!, width: HardRing.width * s),
      boxShadow: [
        // A pool under the card rather than a wash over the screen: the
        // canvas throws the card's colour across the whole page, which on
        // a real phone reads as a filter over the app instead of as a lit
        // object. Kept low and close, the same colour reads as light
        // coming off the card — but pulled all the way in it stopped
        // reaching the ground at all, so it spreads further than it did
        // on the first pass and less far than the canvas asks.
        if (glow > 0 && glowing)
          BoxShadow(
            color: (ring ?? pill.color).withValues(
              alpha: (p.isDark ? 0.52 : 0.36) * glow,
            ),
            offset: Offset(0, 30 * s),
            blurRadius: 64 * s,
            spreadRadius: -26 * s,
          ),
        // On paper, the deck's own lift under the pool. Half of black,
        // blurred, was a grey slab there; on the night paper it was
        // black on black, and is not drawn.
        ...cardLift(p),
      ],
    );
  }

  /// The card in words: its head, the question or the reveal, and the two
  /// things you do to a card at its foot.
  Widget _words(
    BuildContext context,
    double s, {
    required Color ink,
    required Color sub,
    required Color soft,
  }) {
    final bool aligned = TodayDoneView.kWordsAlign.value == 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // One height, whatever stands in it: a HARD tag taller than the
        // subject's name pushed everything under it down (owner, 22
        // December 2026).
        SizedBox(
          height: aligned ? 18 * s : null,
          child: Row(
            children: [
              CardMark(
                pill: pill,
                size: (aligned ? 14.5 : 16) * s,
                ink: ring ?? ink,
              ),
              SizedBox(width: 8 * s),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      // A long subject (German's WISSENSCHAFT) shrinks to
                      // fit rather than losing its end.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          context.l10n.subjectOf(pill.topic).toUpperCase(),
                          maxLines: 1,
                          style: AppText.label(
                            size: (aligned ? 10 : 9.5) * s,
                            weight: aligned ? FontWeight.w600 : FontWeight.w700,
                            spacing: 1.4,
                            color: ring ?? sub,
                          ),
                        ),
                      ),
                    ),
                    if (ring case final Color ring) ...[
                      SizedBox(width: 8 * s),
                      HardTag(
                        accent: ring,
                        ground: pill.color,
                        scale: (aligned ? 0.76 : 1) * s,
                      ),
                    ],
                    if (chip case final String chip) ...[
                      SizedBox(width: 8 * s),
                      // The deck's own chip, at the shelf's scale.
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 7 * s,
                          vertical: 2.5 * s,
                        ),
                        decoration: BoxDecoration(
                          color: pill.wash,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          chip,
                          maxLines: 1,
                          style: AppText.label(
                            size: 8.5 * s,
                            spacing: 1,
                            color: ink.withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (skill case final Skill skill) ...[
                SkillMark(
                  skill: skill,
                  ink: ink,
                  scale: s,
                  reach: SkillMark.size,
                ),
                SizedBox(width: SkillMark.gap * s),
              ],
              if (liked) ...[
                LikedMark(ink: ink, scale: s),
                SizedBox(width: 8 * s),
              ],
              if (TodayDoneView.kWordsPlain.value != 1)
                Text(
                  number.toString().padLeft(2, '0'),
                  style: AppText.label(
                    size: 9.5 * s,
                    weight: FontWeight.w700,
                    color: sub,
                  ),
                ),
            ],
          ),
        ),
        SizedBox(
          height: aligned
              ? 0.021 * TodayDoneView.pageTall(width, height) * width / 366
              : 22 * s,
        ),
        Expanded(
          child: back
              ? _Back(
                  pill: pill,
                  scale: s,
                  sub: sub,
                  head: TodayDoneView.headOf(width, height),
                  lift: math.max(
                    0,
                    TodayDoneView.printedFlip(width, height).$1 -
                        TodayDoneView.flipMiddle(width, height),
                  ),
                )
              : _Front(
                  pill: pill,
                  scale: s,
                  sub: sub,
                  head: aligned
                      ? TodayDoneView.kWordsFront.value / 10 * s
                      : TodayDoneView.headOf(width, height),
                ),
        ),
        SizedBox(height: (aligned ? 28.5 : 22) * s),
        // The save and share are laid over the card where the deck puts
        // them ([_PictureControls]); this row keeps their room.
        SizedBox(
          height: 44 * width / 366,
          child: Row(
            children: [
              Expanded(
                child: Transform.translate(
                  // At the height it has on a drawn card ([_DrawnFlip]).
                  offset: Offset(
                    0,
                    (15 + 22) * width / 366 -
                        TodayDoneView.flipMiddle(width, height) +
                        (ring == null ? 0 : HardRing.width * s),
                  ),
                  child: _FlipWords(scale: s, ink: sub),
                ),
              ),
              SizedBox(width: width * (109 / 366) - 28 * s + 8 * s),
            ],
          ),
        ),
      ],
    );
  }
}

/// The save and share of a card shown by its picture, where the deck puts
/// them on the same card: in the corner the page keeps empty for them, at
/// the deck's measures scaled to the picture, so they sit on its ground and
/// never on its words.
/// "Tap to flip" at a finished day's card's foot.
class _FlipWords extends StatelessWidget {
  const _FlipWords({required this.scale, required this.ink});

  final double scale;
  final Color ink;

  @override
  Widget build(BuildContext context) => Text(
    context.l10n.tapToFlip,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: AppText.label(
      size: 10 * scale,
      weight: FontWeight.w600,
      spacing: 1.1,
      color: ink,
    ),
  );
}

/// A drawn card's "tap to flip": the one printed in its picture covered with
/// the card's ground, and the app's own words set where a card in words has
/// them, so every card's stands at one height and in one size.
class _DrawnFlip extends StatelessWidget {
  const _DrawnFlip({
    required this.width,
    required this.height,
    required this.fill,
    required this.ground,
    required this.ink,
    required this.scale,
    this.edge = 0,
  });

  /// A hard card's ring, which its picture stands inside.
  final double edge;

  final double width;
  final double height;
  final double fill;
  final Color ground;
  final Color ink;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final double middle = TodayDoneView.flipMiddle(width, height);
    // This is drawn inside the picture's own scale, which [fill] undoes.
    return Positioned.fill(
      child: Stack(
        children: [
          Positioned(
            left: TodayDoneView.kWordsMargin.value * scale / fill,
            bottom: (middle - edge - 15 * scale) / fill,
            height: 30 * scale / fill,
            child: Align(
              alignment: Alignment.centerLeft,
              child: _FlipWords(
                scale: scale / fill,
                ink: ink.withValues(
                  alpha: ink.computeLuminance() < 0.5 ? 0.6 : 0.66,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PictureControls extends StatelessWidget {
  const _PictureControls({
    required this.aspect,
    required this.saved,
    this.liked = false,
    this.skill,
    this.subject,
    this.tag,
    this.hard = false,
    this.trim = 0,
    this.edge = 0,
    required this.ink,
    required this.onSave,
    required this.onShare,
  });

  /// How much of each side the card's edge trims off a grown picture: the
  /// pair at the foot stands that much further in, to keep its place.
  final double trim;

  /// The ring round a hard card, inside which this is laid: the pair is
  /// measured from the card's own edge, as on a card without one.
  final double edge;

  /// The proportion of the picture under them, width over height.
  final double aspect;

  final bool saved;

  /// Whether the card is liked, and the tag its picture prints on the right
  /// of its head: the heart stands just before it, where the page puts it.
  final bool liked;
  final String? tag;

  /// Whether the picture is a hard card's, ringed, with HARD in its head.
  final bool hard;

  /// The skill in focus the card trains, if any, its mark before the heart,
  /// once the page has been read for its [tag]; and the card's subject,
  /// which the picture names in English (tool/cards/thumbs.cjs), so the mark
  /// is left out where the name would run into it.
  final Skill? skill;
  final String? subject;
  final Color ink;
  final VoidCallback onSave;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        // Where the picture lies in the card, drawn whole from the top.
        final bool wide = box.maxWidth / box.maxHeight > aspect;
        final double picture = wide ? box.maxHeight * aspect : box.maxWidth;
        final double side = (box.maxWidth - picture) / 2;
        // The pair sits at the card's foot, as on a card in words, under the
        // picture's ground where the card is taller than the picture.
        const double foot = 0;
        // The page was taken 366 points across, the deck's own width, at
        // either proportion; its pair of 44 sits 17 in from the side and 15
        // up from the foot, 4 apart (pill_card.dart).
        final double k = picture / 366;
        final double middle = SkillMark.middleOnPage(tag, liked: liked);
        return Stack(
          children: [
            if (skill case final Skill skill
                when SkillMark.fits(
                  width: 366,
                  middle: middle,
                  subject: lookupAppLocalizations(const Locale('en'))
                      .subjectOf(subject ?? ''),
                  extra: hard ? 9 + 52 : 0,
                ))
              Positioned(
                top: (CardTags.headMiddle - SkillMark.size / 2) * k,
                right: side + (middle - SkillMark.size / 2) * k,
                child: SkillMark(
                  skill: skill,
                  ink: ink,
                  scale: k,
                  reach: SkillMark.size,
                ),
              ),
            if (liked)
              if (CardTags.heartFits(
                width: 366,
                subject: lookupAppLocalizations(const Locale('en'))
                    .subjectOf(subject ?? ''),
                tag: tag,
                hard: hard,
              ))
                Positioned(
                  top: (CardTags.headMiddle - LikedMark.size / 2) * k,
                  right: side + CardTags.heartRight(tag) * k,
                  child: LikedMark(ink: ink, scale: k),
                )
              else
                Positioned(
                  bottom: foot + CardTags.footBottom * k,
                  right: side + CardTags.footRight * k,
                  child: LikedMark(ink: ink, scale: k),
                ),
            Positioned(
              right: side + trim + 17 * k - edge,
              bottom: foot + 15 * k - edge,
              child: Row(
                children: [
                  _HeartButton(
                    saved: saved,
                    ink: ink,
                    size: 44 * k,
                    onTap: onSave,
                  ),
                  SizedBox(width: 4 * k),
                  _CardButton(
                    label: context.l10n.shareThisCard,
                    icon: Icons.ios_share_rounded,
                    ink: ink,
                    size: 44 * k,
                    onTap: onShare,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The question, set as large as the card will take it, and the line to
/// bring it up with under a rule.
class _Front extends StatelessWidget {
  const _Front({
    required this.pill,
    required this.scale,
    required this.sub,
    required this.head,
  });

  /// The headline at its largest, in points.
  final double head;

  final Pill pill;
  final double scale;
  final Color sub;

  TextStyle _question(double size) => AppText.display(
    size: size,
    // A drawn card's headline (docs/cards/kit/astute-card.css, .q).
    weight: _Back._aligned ? FontWeight.w700 : FontWeight.w600,
    height: _Back._aligned ? 1.13 : 1.1,
    spacing: -size * (_Back._aligned ? 0.018 : 0.035),
    color: pill.ink,
  );

  @override
  Widget build(BuildContext context) {
    final double s = scale;
    final TextStyle line = AppText.body(
      size: 15.5 * s,
      weight: FontWeight.w500,
      height: 1.42,
      color: sub,
    );
    return LayoutBuilder(
      builder: (context, box) {
        // The artboard sets the question at 31 and the line follows it
        // directly. A question that would not fit at 31 comes down until it
        // does, and one that would not fit at all is cut with an ellipsis
        // rather than spilling — the whole of it is on the back.
        //
        // Measured once per card and box. A drag rebuilds the shelf every
        // frame, and laying text out seven times over for three cards on
        // each of them is work nobody asked for.
        // Measured in the style the Text will actually set: whatever the
        // style leaves unsaid, the screen's default fills in, letter
        // spacing included, and the painter has to see the same.
        final TextStyle base = DefaultTextStyle.of(context).style;
        // At the phone's own text size, as the Text below will set it: a
        // reader with larger text was measured at the standard size, told
        // the question fit, and shown it cut off with an ellipsis.
        final TextScaler scaler = MediaQuery.textScalerOf(context);
        final String key =
            '${pill.id}|$head|${box.maxWidth}|${box.maxHeight}|$s|${scaler.scale(10)}';
        final (double size, double room) = _fits.putIfAbsent(key, () {
          if (_fits.length > 64) _fits.clear();
          final double lineHeight = _measure(
            pill.barMove,
            base.merge(line),
            box.maxWidth,
            maxLines: 3,
            scaler: scaler,
          );
          final double room = box.maxHeight - lineHeight - 1 - 36 * s;
          return (
            _fit(
              pill.question,
              (size) => base.merge(_question(size)),
              box.maxWidth,
              room,
              // Far enough down that the whole question nearly always fits:
              // the reader sees it entire, never cut.
              min: 14 * s,
              max: math.max(14 * s, head),
              scaler: scaler,
            ),
            room,
          );
        });
        final int lines = math.max(
          1,
          // A line is laid a hair under its nominal height: seven that fit
          // were counted six, and the question cut.
          (room / scaler.scale(size * (_Back._aligned ? 1.13 : 1.1)) + 0.25)
              .floor(),
        );
        // Measured to fit, and still allowed a few pixels over, clipped: a
        // font's real line box can run a hair past its nominal height, and
        // the hair of a descender is not worth a striped bar.
        final bool foot = _Back._aligned;
        return ClipRect(
          // The line at the foot stands on the box's very edge: clipped there,
          // its g and y lost their tails.
          clipBehavior: foot ? Clip.none : Clip.hardEdge,
          child: OverflowBox(
            alignment: Alignment.topLeft,
            minHeight: foot ? box.maxHeight : 0,
            maxHeight: box.maxHeight + 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: foot ? MainAxisSize.max : MainAxisSize.min,
              children: [
                Text(
                  pill.question,
                  maxLines: lines,
                  overflow: TextOverflow.ellipsis,
                  style: _question(size),
                ),
                // The hint at the foot, where the back keeps its own line.
                if (foot)
                  const Spacer()
                else if (TodayDoneView.kWordsPlain.value == 1)
                  SizedBox(height: 20 * s)
                else ...[
                  SizedBox(height: 18 * s),
                  Container(height: 1, color: pill.ink.withValues(alpha: 0.2)),
                  SizedBox(height: 18 * s),
                ],
                Text(
                  pill.barMove,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: line,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static final Map<String, (double, double)> _fits = {};

  static double _measure(
    String text,
    TextStyle style,
    double width, {
    int? maxLines,
    TextScaler scaler = TextScaler.noScaling,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: maxLines,
      textScaler: scaler,
    )..layout(maxWidth: width);
    return painter.height;
  }

  /// The largest size in the band at which [text] fits the box.
  static double _fit(
    String text,
    TextStyle Function(double) styleFor,
    double width,
    double height, {
    required double min,
    required double max,
    TextScaler scaler = TextScaler.noScaling,
  }) {
    if (!width.isFinite || !height.isFinite || width <= 0 || height <= 0) {
      return min;
    }
    bool fits(double size) =>
        _measure(text, styleFor(size), width, scaler: scaler) <= height;
    if (fits(max)) return max;
    var lo = min;
    var hi = max;
    while (hi - lo > 0.25) {
      final mid = (lo + hi) / 2;
      if (fits(mid)) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return lo;
  }
}

/// The back of a card, as the canvas draws it: the question again small
/// and quiet, the answer, a hairline, and the line to bring it up with.
///
/// Not the deck's full reveal — no hint, no worked steps, no counterpoint.
/// Those belong to the card being answered for the first time; this is a
/// shelf, and what a person wants off a shelf at the end of the day is the
/// one thing the card said.
///
/// The canvas was drawn around a four-line answer. Real ones run longer, so
/// the whole block is set down a size or two until it fits — the same move
/// the front makes with the question, and it keeps the canvas's
/// proportions rather than clipping its last line in half.
class _Back extends StatelessWidget {
  const _Back({
    required this.pill,
    required this.scale,
    required this.sub,
    required this.head,
    required this.lift,
  });

  /// How far over its foot the line to keep stands on a taller card, where
  /// a drawn card's picture prints its own; less where the words need it.
  final double lift;

  /// The headline at the card's own scale, in points.
  final double head;

  final Pill pill;
  final double scale;
  final Color sub;

  /// How far the block may be set down before it is left to scroll.
  static const double _floor = 0.76;

  TextStyle _questionStyle(double s) => _aligned
      // The front's headline, as a drawn card keeps it on its back.
      ? AppText.display(
          size: head * s / scale,
          weight: FontWeight.w800,
          height: 1.13,
          spacing: -head * s / scale * 0.012,
          color: pill.ink,
        )
      : AppText.display(
          size: 15 * s,
          weight: FontWeight.w600,
          height: 1.3,
          spacing: -0.3,
          color: sub,
        );

  /// At its full height the line to keep stands at the foot of its room, as
  /// on a drawn card.
  static bool get _aligned => TodayDoneView.kWordsAlign.value == 1;

  TextStyle _answerStyle(double s) => AppText.body(
    size: (_aligned ? TodayDoneView.kWordsAnswer.value / 10 : 16.5) * s,
    height: 1.44,
    color: pill.ink,
  );

  /// An answer of a few words (a number, a name, a sum) is the card's own
  /// headline.
  bool get _short => pill.answer.length <= 48;

  TextStyle _answerAt(double size) => _short
      ? AppText.display(
          size: size,
          weight: FontWeight.w700,
          height: 1.15,
          spacing: -size * 0.02,
          color: pill.ink,
        )
      : AppText.body(size: size, height: 1.44, color: pill.ink);

  TextStyle _capsStyle(double s) => AppText.label(
    size: 9 * s,
    weight: FontWeight.w700,
    spacing: 1.5,
    color: pill.ink.withValues(alpha: 0.7),
  );

  TextStyle _lineStyle(double s) => _aligned
      ? AppText.body(
          size: 12 * s,
          weight: FontWeight.w600,
          height: 1.38,
          color: pill.ink,
        )
      : AppText.body(
          size: 14.5 * s,
          weight: FontWeight.w500,
          height: 1.4,
          color: sub,
        );

  /// Measured in the style the Text widget will actually set — a Text
  /// takes whatever the screen's default style says for anything the
  /// style leaves unsaid, letter spacing included, and a quarter of a
  /// point of tracking the painter never saw was a whole extra line.
  double _height(
    String text,
    TextStyle style,
    double width,
    TextStyle base,
    TextScaler scaler,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: base.merge(style)),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout(maxWidth: width);
    return painter.height;
  }

  /// The block's height at scale [s]: the three texts, the three gaps of
  /// sixteen between and around the rule, and the rule.
  double _blockHeight(
    double s,
    double width,
    TextStyle base,
    TextScaler scaler,
  ) =>
      _height(pill.question, _questionStyle(s), width, base, scaler) +
      48 * s +
      _height(pill.answer, _answerStyle(s), width, base, scaler) +
      1 +
      (_aligned ? scaler.scale(9 * s) + 29 * s : 0) +
      _height(
        pill.barMove,
        _lineStyle(s),
        width - (_aligned ? 32 * s : 0),
        base,
        scaler,
      );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final TextStyle base = DefaultTextStyle.of(context).style;
        final TextScaler scaler = MediaQuery.textScalerOf(context);
        final double full = scale;
        double s = full;
        if (_blockHeight(s, box.maxWidth, base, scaler) > box.maxHeight) {
          var lo = full * _floor;
          var hi = full;
          while (hi - lo > full * 0.01) {
            final mid = (lo + hi) / 2;
            if (_blockHeight(mid, box.maxWidth, base, scaler) <=
                box.maxHeight) {
              lo = mid;
            } else {
              hi = mid;
            }
          }
          s = lo;
        }

        final bool fits =
            _blockHeight(s, box.maxWidth, base, scaler) <= box.maxHeight;
        // The answer grows into the room the rest leaves it.
        TextStyle answer = _answerStyle(s);
        final double raised = _aligned && fits
            ? math.min(
                lift,
                box.maxHeight - _blockHeight(s, box.maxWidth, base, scaler),
              )
            : 0;
        if (_aligned && fits) {
          final double room =
              box.maxHeight -
              raised -
              _blockHeight(s, box.maxWidth, base, scaler) +
              _height(pill.answer, answer, box.maxWidth, base, scaler);
          final double least = answer.fontSize!;
          final double most =
              (_short
                      ? TodayDoneView.kWordsShort
                      : TodayDoneView.kWordsAnswerMost)
                  .value /
              10 *
              full;
          for (double size = most; size > least; size -= 0.25) {
            final TextStyle at = _answerAt(size);
            if (_height(pill.answer, at, box.maxWidth, base, scaler) <= room) {
              answer = at;
              break;
            }
          }
        }
        final Widget body = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: fits ? MainAxisSize.max : MainAxisSize.min,
          children: [
            Text(pill.question, style: _questionStyle(s)),
            SizedBox(height: 16 * s),
            Text(pill.answer, style: answer),
            if (TodayDoneView.kWordsPlain.value == 1)
              SizedBox(height: 18 * s)
            else ...[
              SizedBox(height: 16 * s),
              Container(height: 1, color: pill.ink.withValues(alpha: 0.2)),
              SizedBox(height: 16 * s),
            ],
            if (_aligned && fits) const Spacer(),
            if (_aligned)
              // The line to keep in its box, as a drawn card's page has it.
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: 16 * s,
                  vertical: 9.5 * s,
                ),
                decoration: BoxDecoration(
                  color: pill.ink.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(14 * s),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.l10n.barMoveCaps, style: _capsStyle(s)),
                    SizedBox(height: 5 * s),
                    Text(pill.barMove, style: _lineStyle(s)),
                  ],
                ),
              )
            else
              Text(pill.barMove, style: _lineStyle(s)),
            if (raised > 0) SizedBox(height: raised),
          ],
        );

        // Past the floor it scrolls, and the foot of it dissolves rather
        // than being cut: text sliced through the middle of a line reads as
        // a fault, text fading out reads as more below.
        final Widget rising = RiseIn(
          duration: const Duration(milliseconds: 300),
          distance: 8,
          child: body,
        );
        if (fits) {
          return SizedBox(
            width: box.maxWidth,
            height: box.maxHeight,
            child: rising,
          );
        }
        return ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (rect) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black, Colors.black, Color(0x00000000)],
            stops: [0, 0.9, 1],
          ).createShader(rect),
          child: SingleChildScrollView(child: rising),
        );
      },
    );
  }
}

/// A square control drawn on the card, in the card's own ink on a panel of
/// the card's own colour let down.
class _CardButton extends StatelessWidget {
  const _CardButton({
    required this.label,
    required this.icon,
    required this.ink,
    required this.size,
    required this.onTap,
    this.child,
  });

  final String label;
  final IconData icon;
  final Color ink;
  final double size;
  final VoidCallback onTap;

  /// Something to draw instead of [icon].
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        // The deck's own control (pill_card.dart): the mark alone, 20 in a
        // square of 44, in the card's ink let down, at the card's scale.
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child:
                child ??
                Icon(
                  icon,
                  size: size * 20 / 44,
                  color: quieter(ink),
                ),
          ),
        ),
      ),
    );
  }
}

/// The bookmark, which swells for a moment when it fills. Keeping a card
/// is the one thing a reader does here that is worth marking.
class _HeartButton extends StatefulWidget {
  const _HeartButton({
    required this.saved,
    required this.ink,
    required this.size,
    required this.onTap,
  });

  final bool saved;
  final Color ink;
  final double size;
  final VoidCallback onTap;

  @override
  State<_HeartButton> createState() => _HeartButtonState();
}

class _HeartButtonState extends State<_HeartButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  @override
  void didUpdateWidget(covariant _HeartButton old) {
    super.didUpdateWidget(old);
    if (!old.saved && widget.saved) {
      _pop
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool still = MediaQuery.disableAnimationsOf(context);
    return _CardButton(
      label: widget.saved
          ? context.l10n.removeFromSaved
          : context.l10n.saveThisPill,
      icon: widget.saved
          ? Icons.bookmark_rounded
          : Icons.bookmark_border_rounded,
      ink: widget.ink,
      size: widget.size,
      onTap: widget.onTap,
      child: still
          ? null
          : AnimatedBuilder(
              animation: _pop,
              builder: (context, child) {
                // Up to 1.35 by two fifths of the way, and back.
                final double t = Curves.easeOut.transform(_pop.value);
                final double scale = 1 + 0.35 * math.sin(math.pi * t);
                return Transform.scale(scale: scale, child: child);
              },
              child: Icon(
                widget.saved
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                size: widget.size * 20 / 44,
                color: quieter(widget.ink),
              ),
            ),
    );
  }
}

/// One dot a card, the front one drawn long and in its colour.
class _Dots extends StatelessWidget {
  const _Dots({
    required this.deck,
    required this.count,
    required this.at,
    required this.onPick,
    this.dayCard = false,
  });

  final List<Pill> deck;

  /// The dots to draw: one per card, one for the day's own card where it
  /// follows them, and one more for the offer after them, which takes every
  /// colour rather than one.
  final int count;
  final int at;
  final ValueChanged<int> onPick;

  /// Whether the dot after the five is the day's own card's (D), drawn in
  /// the page's ink.
  final bool dayCard;

  /// 14 above the dots and 8 below them, on the canvas.
  static const double height = 28;

  /// How wide [count] dots stand: a slice of 6 and 7 of air each, the one
  /// at the front 22 long.
  static double widthOf(int count) => count * (6.0 + 7) + (22 - 6);

  @override
  Widget build(BuildContext context) {
    final bool still = MediaQuery.disableAnimationsOf(context);
    final Color faint = context.p.ink.withValues(alpha: 0.18);
    bool isDay(int k) => dayCard && k == deck.length;
    // A card's dot in its colour; the day's in the page's ink; the offer's
    // a gradient.
    Color? plain(int k) => k < deck.length
        ? (k == at ? deck[k].color : faint)
        : isDay(k)
        ? (k == at ? context.p.ink : faint)
        : null;
    return SizedBox(
      height: height,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (int k = 0; k < count; k++)
            Semantics(
              button: true,
              selected: k == at,
              label: k < deck.length
                  ? context.l10n.cardOf(k + 1, deck.length)
                  : isDay(k)
                  ? context.l10n.yourDayCard
                  : context.l10n.plusNameCaps,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onPick(k),
                // A six-point dot is not a target. Each one takes a slice
                // of the whole row instead — which is the height the
                // canvas gives the row anyway, so nothing grows.
                child: SizedBox(
                  width: (k == at ? 22 : 6) + 7,
                  height: height,
                  child: Center(
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: still ? 0 : 350),
                      curve: Curves.easeOut,
                      width: k == at ? 22 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: plain(k),
                        // The offer's dot is every colour when it is the
                        // one, and grey as a gradient of greys when it is
                        // not, so the change is each grey turning into its
                        // colour, as quick as the other dots. Grey as a
                        // plain colour, the dot faded the rainbow in from
                        // nothing and arrived half a second late.
                        gradient: k < deck.length || isDay(k)
                            ? null
                            : LinearGradient(
                                colors: k == at
                                    ? kSpectrum
                                    : List<Color>.filled(
                                        kSpectrum.length,
                                        faint,
                                      ),
                              ),
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// What opens tomorrow, and when.
///
/// Tomorrow's deck is dealt from the date and the reading history, both of
/// which are settled by tonight, so the subject named here is the one that
/// will actually be on top in the morning.
///
/// One line, never two (the owner's iPhone: "Tomorrow's five start with
/// Weird facts, in 3h 50m" ran onto a second line and took the shelf's
/// room). Said short in every language — "Tomorrow: Weird facts · in
/// 3 h 50" — with the time as the journey writes one; at the larger text
/// sizes it is set up to three sizes down, and past that cut, never
/// wrapped.
class TomorrowLine extends StatelessWidget {
  const TomorrowLine({super.key, required this.lead, this.now});

  /// The card on top of tomorrow's deck, or null if there is somehow none.
  final Pill? lead;

  /// The moment the wait is counted from: now, unless a test sets one.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final Pill? lead = this.lead;
    final l = context.l10n;
    final now = this.now ?? DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final left = tomorrow.difference(now);
    final int hours = left.inHours;
    final int minutes = left.inMinutes % 60;
    // The compact time the journey writes: "3 h 50", "25 min".
    final String when = hours >= 1
        ? l.journeyHoursMinutes(hours, minutes.toString().padLeft(2, '0'))
        : l.journeyMinutes(math.max(1, minutes));

    // A subject's colour is its mark's colour, unless the ground is so close
    // to it that the mark vanishes — Thinking's white on paper. Measured as a
    // contrast ratio, not a difference in luminance: Cinema's violet sits
    // near black in luminance yet reads plainly on it.
    Color tint = lead?.color ?? context.p.ink;
    final a = tint.computeLuminance(), b = context.p.surface.computeLuminance();
    if ((math.max(a, b) + 0.05) / (math.min(a, b) + 0.05) < 1.6) {
      tint = context.p.ink;
    }

    return Row(
      children: [
        if (lead != null) ...[
          CardMark(pill: lead, size: 20, ink: tint),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: FitText(
            lead == null
                ? l.tomorrowsFiveOpenIn(when)
                : l.topicOpensTomorrow(l.subjectOf(lead.topic), when),
            key: const ValueKey('shelf-tomorrow'),
            maxLines: 1,
            // A point at a time from 13.5, three at most: with the phone's
            // text set 1.3 times larger, 10.5 is as large as 13.5 is at the
            // usual size.
            minSize: 10.5,
            ellipsis: true,
            style: AppText.body(
              size: 13.5,
              weight: FontWeight.w500,
              height: 1.35,
              color: context.p.ink.withValues(alpha: 0.6),
            ),
          ),
        ),
      ],
    );
  }
}

/// The canvas's button: flat, 52 by 18, the label and an arrow behind it.
///
/// Not the app's chunky button, which is right where a press is a
/// commitment — an answer, a purchase — and too heavy for a door out of a
/// screen that is finished. It still gives under the finger.
class _JourneyButton extends StatefulWidget {
  const _JourneyButton({required this.onPressed, this.locked = false});

  final VoidCallback onPressed;

  /// True on the free plan, where the journey is Astute+ and the button
  /// says so before it is pressed: a lock where the arrow would be.
  final bool locked;

  @override
  State<_JourneyButton> createState() => _JourneyButtonState();
}

class _JourneyButtonState extends State<_JourneyButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final Color ink = context.p.onInverse;
    return Semantics(
      button: true,
      label: context.l10n.yourJourney,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: () {
          HapticFeedback.lightImpact();
          widget.onPressed();
        },
        child: AnimatedScale(
          scale: _down ? 0.98 : 1,
          duration: const Duration(milliseconds: 90),
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              color: context.p.inverse,
              borderRadius: BorderRadius.circular(18),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    context.l10n.yourJourney,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(
                      size: 14.5,
                      weight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                ),
                const SizedBox(width: 9),
                widget.locked
                    ? Icon(
                        Icons.lock_rounded,
                        size: 13,
                        color: ink.withValues(alpha: 0.55),
                      )
                    : Text(
                        '\u2192',
                        style: AppText.body(
                          size: 14,
                          color: ink.withValues(alpha: 0.45),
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

/// The way on: the journey, which is Astute+, the whole width. The day sent
/// as five squares used to stand beside it as a second button, which made
/// the row two things to choose between; it is a mark at the end of the
/// shelf's heading now ([_ShareDayButton]), where it costs the shelf nothing. The
/// offer stays the sixth card on the shelf; nothing in this row sells.
class _Actions extends StatelessWidget {
  const _Actions({required this.app});

  final AppState app;

  @override
  Widget build(BuildContext context) {
    // The lock only where the button opens the plans: with the free plan's
    // preview on, it opens the reader's own journey (openJourney).
    final Widget journey = _JourneyButton(
      locked: !app.isPlus && !journeyIsPreview(app),
      onPressed: () => openJourney(context, app),
    );
    return journey;
  }
}

/// The day sent, as a picture of its five: a round mark at the end of a
/// row, 36 high to the finger and 30 to the eye. No gate, on either plan,
/// as it always was: a day in somebody's chat is how the app travels.
class _ShareDayButton extends StatelessWidget {
  const _ShareDayButton({required this.app});

  final AppState app;

  /// The room it takes on its row.
  static const double width = 40;
  static const double height = 36;

  /// The round mark the eye sees in that room.
  static const double face = 30;

  @override
  Widget build(BuildContext context) {
    final Color ink = context.p.ink;
    return Semantics(
      button: true,
      label: context.l10n.shareMyDay,
      excludeSemantics: true,
      child: GestureDetector(
        key: const ValueKey('shelf-share-day'),
        behavior: HitTestBehavior.opaque,
        onTap: () => ShareDay.send(context, app, from: 'done view'),
        child: SizedBox(
          width: width,
          height: height,
          child: Center(
            child: Container(
              width: face,
              height: face,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: ink.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.ios_share_rounded, size: 15, color: ink),
            ),
          ),
        ),
      ),
    );
  }
}

/// "See again": the day's five again at full size, in the viewer, the way
/// they first came, from the first card whichever one the shelf has at its
/// front ([openTodaysFive], as Explore's "Your five from today" opens them).
/// A small pill, ▶ and the word, on the same faint ground as the share's
/// mark beside it and as high, 30 to the eye and 36 to the finger. Where the
/// row is short it keeps the mark alone ([compact]).
class _SeeAgainButton extends StatelessWidget {
  const _SeeAgainButton({required this.app, this.compact = false, this.onOpen});

  final AppState app;

  final VoidCallback? onOpen;

  /// The ▶ alone, in a round mark the size of the share's.
  final bool compact;

  static TextStyle _labelStyle(Color ink) =>
      AppText.body(size: 12.5, weight: FontWeight.w700, color: ink);

  /// How wide it stands on its row, at the reader's text size.
  static double widthOf(BuildContext context, {bool compact = false}) => compact
      ? _ShareDayButton.face
      : 9 +
            17 +
            3 +
            _textWidth(
              context,
              context.l10n.todaySeeAgain,
              _labelStyle(context.p.ink),
            ) +
            12;

  @override
  Widget build(BuildContext context) {
    final Color ink = context.p.ink;
    final l = context.l10n;
    final Widget mark = Icon(Icons.play_arrow_rounded, size: 17, color: ink);
    return Semantics(
      button: true,
      label: l.todaySeeAgain,
      hint: l.todaySeeAgainHint,
      excludeSemantics: true,
      child: GestureDetector(
        key: const ValueKey('shelf-see-again'),
        behavior: HitTestBehavior.opaque,
        onTap: () {
          final VoidCallback? open = onOpen;
          if (open == null) {
            openTodaysFive(context, app, from: 'today');
            return;
          }
          HapticFeedback.selectionClick();
          Analytics.capture('today seen again', {'from': 'today'});
          open();
        },
        child: SizedBox(
          height: _ShareDayButton.height,
          child: Center(
            child: Container(
              height: _ShareDayButton.face,
              width: compact ? _ShareDayButton.face : null,
              padding: compact
                  ? EdgeInsets.zero
                  : const EdgeInsets.fromLTRB(9, 0, 12, 0),
              decoration: BoxDecoration(
                color: ink.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(999),
              ),
              child: compact
                  ? mark
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        mark,
                        const SizedBox(width: 3),
                        Text(
                          l.todaySeeAgain,
                          maxLines: 1,
                          style: _labelStyle(ink),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// How wide [text] sets in [style] on one line, as a Text on this screen
/// sets it: over the screen's default style, at the reader's text size.
double _textWidth(BuildContext context, String text, TextStyle style) {
  final TextPainter painter = TextPainter(
    text: TextSpan(
      text: text,
      style: DefaultTextStyle.of(context).style.merge(style),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final double width = painter.width;
  painter.dispose();
  return width;
}

/// How tall [text] sets in [style] on one line, as a Text on this screen
/// sets it.
double _textHeight(BuildContext context, String text, TextStyle style) {
  final TextPainter painter = TextPainter(
    text: TextSpan(
      text: text,
      style: DefaultTextStyle.of(context).style.merge(style),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final double height = painter.height;
  painter.dispose();
  return height;
}

/// The small line under the day's name: the freeze spent, which is said
/// here and nowhere else, or, until the reader has liked a card, how to. A
/// liked card says so on itself, with the heart in its corner, rather than
/// as a count here. It goes the moment the reader's first card is liked,
/// and the shelf under it closes up in a beat, not a jump.
class _Aside extends StatelessWidget {
  const _Aside({required this.text, this.centred = false, this.quiet = false});

  final String? text;
  final bool centred;

  /// Faded out, its room kept, so nothing under it moves.
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final bool still = MediaQuery.disableAnimationsOf(context);
    final String? text = this.text;
    final Widget line = text == null
        ? const SizedBox(width: double.infinity)
        : AnimatedOpacity(
            opacity: quiet ? 0 : 1,
            duration: still ? Duration.zero : const Duration(milliseconds: 220),
            child: FitText(
              text,
              key: const ValueKey('shelf-aside'),
              maxLines: 2,
              minSize: 12,
              textAlign: centred ? TextAlign.center : TextAlign.start,
              // Read, not glimpsed: at twelve and two fifths of the ink it
              // was the faintest line on the screen and the one that says
              // what to do.
              style: AppText.body(
                size: 14,
                weight: FontWeight.w500,
                height: 1.25,
                color: context.p.ink.withValues(alpha: 0.56),
              ),
            ),
          );
    // For a reader who asked for less motion, the shelf closes up at once:
    // an AnimatedSize of no duration relaid itself out in the middle of its
    // own layout.
    if (still) return line;
    return AnimatedSize(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
      alignment: centred ? Alignment.topCenter : Alignment.topLeft,
      child: line,
    );
  }
}

/// [day] in full, as the phone's language writes it, with a capital where
/// a line starts: "Tuesday, November 25", "Martedì 25 novembre".
String _dateOf(BuildContext context, DateTime day) {
  final String locale = Localizations.localeOf(context).toString();
  String date;
  try {
    date = formatDay(DateFormat.MMMMEEEEd(locale), day);
  } catch (_) {
    date = DateFormat.MMMMEEEEd('en').format(day);
  }
  return date.isEmpty ? date : date[0].toUpperCase() + date.substring(1);
}
