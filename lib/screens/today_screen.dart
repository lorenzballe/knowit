import 'dart:async' show unawaited;
import 'dart:math' as math;
import 'dart:ui' show FlutterView, ImageFilter;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

import 'package:flutter/services.dart';

import '../measure/card_read.dart';
import '../measure/screens.dart' show ScreenPresence;
import '../measure/session.dart';
import '../models/pill.dart';
import '../state/app_state.dart';
import '../state/debug_looks.dart';
import '../state/personal_answers.dart';
import '../theme.dart';
import '../data/skill_levels.dart';
import '../data/why.dart';
import '../data/story_day.dart';
import '../books/book_player.dart' show BookPlayer;
import '../courses/mini_dock.dart' show MiniDock;
import '../widgets/less_more.dart';
import '../widgets/press_scale.dart';
import '../widgets/explore/story_player.dart';
import '../remote/today_plan.dart';
import '../widgets/full_card_screen.dart';
import '../widgets/today_cover.dart' show todayCoverHero;
import '../widgets/video_card.dart' show openVideoCard;
import '../listen/listen_sheet.dart';
import '../sync/listen_client.dart';
import '../widgets/sixth_card.dart';
import '../data/pills_repository.dart';
import '../widgets/motion.dart';
import '../widgets/pill_card_stack.dart';
import '../widgets/premium.dart';
import '../widgets/share_sheet.dart';
import '../widgets/skill_mark.dart';
import '../widgets/skill_score.dart' show todayMoveOf;
import '../sync/invite.dart';
import '../widgets/invite_sheet.dart' show showInviteWeekIfDue;
import '../widgets/level_up.dart' show showLevelUpIfDue;
import '../retention/retention_live.dart' show RetentionEvening, cardLevels;
import '../widgets/streak_moment.dart' show showStreakMomentIfDue;
import '../widgets/day_moment.dart' show showDayMomentIfDue;
import '../widgets/first_day.dart';
import '../widgets/points_moment.dart';
import '../widgets/web/card_thumb.dart';
import '../widgets/ui.dart';
import '../widgets/why_sheet.dart';
import '../widgets/learn_looks.dart'
    show goalUnsaid, markedSkills, scoredSkills;
import 'paywall_screen.dart'
    show giftEndMayBeDue, showFirstOfferIfDue, showGiftEndWhenDue;
import 'today_done_view.dart';
import 'deck_viewer_screen.dart';

/// The card is the screen: dark chrome, and the deck filling everything
/// between the progress bars and the tab bar.
///
/// Two screens live here, and they are deliberately not the same one with a
/// different middle. While the five are unread this is the trainer — "Today"
/// at the top, the bars, the deck, and nothing else to do. Once they are
/// read it becomes the shelf from artboard 66a, which is a place to look
/// back rather than a place to work.
class TodayScreen extends StatefulWidget {
  final AppState app;

  /// Set when this is opened as its own screen off the path, so the way back
  /// sits in the header rather than stacked above it.
  final VoidCallback? onBack;

  /// True while a card is under the finger. The tab bar steps aside for the
  /// gesture: a card being thrown towards the bottom of the screen should
  /// not be thrown at a row of buttons.
  final ValueChanged<bool>? onCardMotion;

  /// True while there is a deck on the table — the five, or the card after
  /// them — and false once the shelf is up. The shell locks the tabs while
  /// it is true, so a throw is never taken for a swipe to the next tab.
  /// The day being finished is not the same thing: the sixth card is on
  /// the table after the fifth is thrown, and it is thrown too.
  final ValueChanged<bool>? onDeckOnTable;

  /// What the shell lends the celebration of a reader's first finished day
  /// (lib/widgets/first_day.dart): the reminder, asked down its own road,
  /// and the way to Today's challenge on Explore. Opened as a screen of its
  /// own, off the path, Today has no shell behind it, and nothing to lend.
  final FirstDayHost firstDay;

  const TodayScreen({
    super.key,
    required this.app,
    this.onBack,
    this.onCardMotion,
    this.onDeckOnTable,
    this.firstDay = FirstDayHost.none,
  });

  /// Asks the Today in the tabs to open the day's five again inside its
  /// tab, so the tab bar stays under them and each card is the size it was
  /// the first time (the owner, 15 December 2026).
  static final ValueNotifier<int> readAgainAsked = ValueNotifier(0);
  static int _inShell = 0;

  /// Whether a Today in the tabs is there to be asked.
  static bool get readsAgainInTab => _inShell > 0;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  /// Whether the day was done at the last build — null before the first,
  /// so opening the app onto a finished day is not mistaken for finishing it.
  bool? _wasDone;

  /// Whether the card after the fifth is still on the table. It is dealt
  /// only when the day is finished *here*, in this session — opening the
  /// app onto a day already done goes straight to the shelf — and only on
  /// the free plan, where there is something to offer: all five cards,
  /// the reader's own. It leaves the way every card leaves: thrown.
  ///
  /// No sheet of scores rises over the finished day. One of every score the
  /// day's cards moved used to, and the owner did not want the day's close
  /// to be a table of numbers: the day closes on its own shelf, and the
  /// scores count up where he goes to see them, in Your journey, from
  /// where he last saw them (lib/screens/journey_screen.dart).
  bool _magic = false;

  /// Whether a level the day's answers reached is still to be told: set
  /// when the day is finished here, in this session, and spent the first
  /// time the shelf is up. The one thing that rises over the finished day,
  /// and only when there is a level to tell.
  bool _levelDue = false;

  /// Whether the day's own moment may rise once the shelf is up, where the
  /// developer tools try it (C, lib/widgets/day_moment.dart): set, like the
  /// level, only when the day is finished here, in this session, so that
  /// opening the app onto a finished day never raises it.
  bool _momentDue = false;

  /// Whether the shelf lands on the day's own card, where the developer
  /// tools try one after the five (D): the evening the day is finished
  /// here, once; on any other opening it starts from the first card.
  bool _landOnDay = false;

  /// Whether the page after the new reader's gift has been looked for on
  /// this day's Today (lib/screens/gift_pages.dart): once a day at most.
  bool _giftEndLooked = false;

  /// True from the moment the reader's first finished day is to be
  /// celebrated (firstDayDue) until the screen that celebrates it has gone:
  /// it rises right after the fifth card, before anything else the
  /// evening has, and the shelf's own moments wait for it.
  bool _celebrating = false;

  /// Whether the day's points are still to be told as the shelf lands
  /// (lib/widgets/points_moment.dart): set when a day after the first is
  /// finished here, in this session, and spent the first time the shelf is
  /// up. Opening the app onto a finished day never tells them.
  bool _pointsDue = false;

  /// What the shelf is telling, while the points moment is up over it;
  /// null otherwise.
  PointsTold? _points;

  @override
  void initState() {
    super.initState();
    // Where the day is sent from changes the shelf's count and its glow at
    // once, from the debug section, with this Today kept alive beside it;
    // What to learn's look, the mark on a card and the line under its head;
    // the card's foot, whether a card says Why this card on its front
    // (cardNote).
    DebugLooks.shareDay.addListener(_looksChanged);
    DebugLooks.learn.addListener(_looksChanged);
    DebugLooks.cardFoot.addListener(_looksChanged);
    if (widget.onBack == null) {
      TodayScreen._inShell++;
      TodayScreen.readAgainAsked.addListener(_againAsked);
    }
  }

  void _againAsked() {
    if (mounted && widget.app.todayCompleted) setState(() => _again = true);
  }

  void _looksChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    DebugLooks.shareDay.removeListener(_looksChanged);
    DebugLooks.learn.removeListener(_looksChanged);
    DebugLooks.cardFoot.removeListener(_looksChanged);
    if (widget.onBack == null) {
      TodayScreen._inShell--;
      TodayScreen.readAgainAsked.removeListener(_againAsked);
    }
    super.dispose();
  }

  /// The day whose pictures were last fetched ahead, by its cards.
  String? _warmed;

  /// Fetches the pictures the finished day's shelf will show, once a day,
  /// after the frame: while the reader reads the five, so the shelf has them
  /// the moment it comes up (the owner's phone: a card of its colour, empty,
  /// for two seconds while its picture came).
  void _warmDay(AppState app) {
    final String day = [for (final Pill p in app.todaysDeck) p.id].join(',');
    // A hard card's pictures are the ones taken on the reader's paper.
    final bool dark = context.p.isDark;
    if (day.isEmpty || '$day $dark' == _warmed) return;
    _warmed = '$day $dark';
    final List<Pill> deck = List.of(app.todaysDeck);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => CardThumb.warmDay(deck, dark: dark),
    );
  }

  /// Which of the finished day's cards is at the front of the shelf. Held
  /// here rather than in the shelf because the header's dot and the glow
  /// behind the whole tab take that card's colour.
  int _shelfAt = 0;

  /// The day's five read again, here in the tab ("See again" on the
  /// shelf), so the tab bar stays under them and the card is the size it
  /// was the first time.
  bool _again = false;
  List<Pill>? _shelfDeck;

  /// Finishing the day is the one moment worth marking. Fired after the frame
  /// so the feedback is a side effect of the state, not of painting.
  void _markCompletion(bool completed) {
    final bool? before = _wasDone;
    _wasDone = completed;
    if (before == null || before == completed) return;
    if (!completed) {
      // A new day: the table is a deck again, and nothing is on offer yet.
      _magic = false;
      _momentDue = false;
      _landOnDay = false;
      _giftEndLooked = false;
      _pointsDue = false;
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      HapticFeedback.heavyImpact();
    });
    // The reader's first finished day: celebrated first, on a screen of its
    // own, before the card after the fifth and before anything the shelf
    // has. Raised after this frame, and ahead of the word to the shell that
    // the deck has left the table, so the shell finds the evening already
    // the celebration's.
    if (firstDayDue(widget.app)) {
      _celebrating = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _celebrate());
    }
    // A friend's code taken, its week waiting on this very day: the server
    // is asked now, and the card after the fifth does not offer Astute+ on
    // the evening a week of it is being given.
    final bool inviteWeek = widget.app.inviteOn && Invites.instance.waiting;
    if (inviteWeek) Invites.instance.settle();
    if (!widget.app.isPlus && !inviteWeek) {
      _magic = true;
      // Dealt after the five, it is not dealt again on the shelf today.
      widget.app.noteSixthDealt();
    }
    _levelDue = true;
    _momentDue = true;
    _landOnDay = true;
    // A day after the first: its points told small as the shelf lands. The
    // first has its celebration, which tells them itself.
    _pointsDue = !_celebrating && pointsMomentDue(widget.app);
  }

  /// The celebration of the reader's first finished day, over the card the
  /// fifth left on the table (lib/widgets/first_day.dart). Noted as it
  /// rises, so it rises once whatever happens next. Once it has gone, the
  /// card after the fifth is there to be thrown — or, on Astute+, the shelf
  /// — and the shelf's moments come as on any evening but one: the level.
  Future<void> _celebrate() async {
    if (!mounted) return;
    // Noted before the shell hears the deck has left the table: on this
    // evening the reminder is the celebration's to ask, and the shell's
    // own sheet does not rise for it.
    unawaited(widget.app.notedFirstDayCelebrated());
    // What the last card said ("Less like this · Undo") stays with it.
    ScaffoldMessenger.maybeOf(context)?.removeCurrentSnackBar();
    await Navigator.of(
      context,
      rootNavigator: true,
    ).push(FirstDayScreen.route(widget.app, host: widget.firstDay));
    if (!mounted) return;
    setState(() => _celebrating = false);
  }

  /// Once the shelf has landed, the day at rest: a level its answers
  /// reached rises over it, once (lib/widgets/level_up.dart). Pushed over
  /// the tabs, so the shell's own asks at the finished day (the reminder,
  /// the account, the place) wait for it.
  ///
  /// Where the developer tools try the day's own moment (C), it rises then
  /// instead, if it is due: never on the evening a level rises, which has
  /// that evening and its own way to send (lib/widgets/day_moment.dart).
  ///
  /// The evening the first day was celebrated has had its moment: a week a
  /// friend's code gave still rises, after the celebration and never over
  /// it, since it is given on that very evening; a level reached is not
  /// folded into the celebration but waits for the next calm moment, the
  /// next day finished or Your journey opened; the day's own moment waits
  /// for another evening.
  ///
  /// On the days after the first the day's points are told first, small,
  /// over the shelf as it lands ([_tellPoints]): none of these waits for
  /// them or gives way to them, and whichever rises covers them.
  void _riseLevel() {
    _levelDue = false;
    // The evening belongs to this sitting: what the retention screens
    // leave waiting is shown on the next open.
    RetentionEvening.claim();
    final bool moment = _momentDue;
    _momentDue = false;
    final Duration beat = Duration(milliseconds: AppState.kDoneMoment.value);
    Future<void>.delayed(beat, () async {
      if (!mounted || !widget.app.todayCompleted || _magic) return;
      if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
      // A week a friend's code gave, once this first day is read: the
      // evening is its own (lib/widgets/invite_sheet.dart).
      if (await showInviteWeekIfDue(context, widget.app)) return;
      if (!mounted || widget.app.celebratedToday) return;
      final bool rose = await showLevelUpIfDue(context, widget.app);
      if (rose || !mounted) return;
      // The first week's page or the first month's, when one is due
      // (lib/state/first_offers.dart): a level reached wins the evening.
      if (await showFirstOfferIfDue(context, widget.app)) return;
      // The streak reaching one of its days (AppState.kStreakMoments),
      // small and once (lib/widgets/streak_moment.dart): never on an
      // evening that had its moment already.
      if (!mounted) return;
      if (await showStreakMomentIfDue(context, widget.app)) return;
      if (moment && mounted && await showDayMomentIfDue(context, widget.app)) {
        return;
      }
      // The day's end in rings, a subject's level crossed, answering
      // better and the week (lib/retention/retention_live.dart).
      // Only when nothing older rose: two moments in a row at most, and
      // the rest waits for the next open the same evening.
      // After the points told over the shelf have gone.
      if (!RetentionEvening.enabled) return;
      for (int i = 0; i < 40 && mounted && _points != null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      if (mounted) await RetentionEvening.run(context, widget.app);
    });
  }

  /// The day's points, told as the shelf lands (lib/widgets/
  /// points_moment.dart): after the frame that brings the shelf up, and
  /// only while Today is the screen in front — never from under the screen
  /// that sold Astute+ from the card after the fifth, nor from a tab the
  /// reader has left. Not a screen of its own, and nothing waits for it:
  /// whatever rises over the shelf this evening, at its own time, covers
  /// it, and it lets go.
  void _tellPoints() {
    _pointsDue = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.app.todayCompleted || _magic) return;
      if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
      if (!(ScreenPresence.maybeOf(context)?.showing ?? true)) return;
      if (!pointsMomentDue(widget.app)) return;
      setState(() => _points = PointsTold.of(widget.app, context.p));
    });
  }

  /// What the shell was last told about the table.
  bool? _toldOnTable;

  /// Tells the shell whether a deck is on the table, once per change and
  /// after the frame, so it is a side effect of the state and not of
  /// painting.
  void _tellShell(bool onTable) {
    if (onTable == _toldOnTable) return;
    _toldOnTable = onTable;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onDeckOnTable?.call(onTable);
    });
  }

  /// How the card just thrown was read, until the day moves past it.
  CardStint? _thrown;

  /// The first of the day's own cards, on a Sunday that has one more of
  /// them than other days; null on any other day.
  static String? _sundaysOwn(AppState app) {
    if (!app.sundayExtraToday) return null;
    for (final Pill p in app.todaysDeck) {
      if (app.ownIdsToday.contains(p.id)) return p.id;
    }
    return null;
  }

  /// The card after the fifth, thrown.
  void _throwMagic() {
    if (!mounted || !_magic) return;
    setState(() => _magic = false);
  }

  /// The offer: the paywall. Coming back without the trial, the card is
  /// still on the table, to be thrown like any other; with it, tomorrow's
  /// five are all the reader's own, and the card says so.
  Future<void> _offer(BuildContext context) =>
      requirePlus(context, widget.app, () {}, source: 'sixth card');

  /// Less like this — said once, quietly, with the way back.
  /// The day's story, played full screen over Today; true when it was
  /// played to its end.
  Future<bool> _playStory(BuildContext context, Pill pill) async {
    final app = widget.app;
    bool done = false;
    await Navigator.of(context).push(
      StoryRoute(
        builder: (route) => StoryPlayer(
          pill: pill,
          saved: app.isSaved(pill.id),
          onSave: () => app.toggleSaved(pill.id),
          onShare: () => showShareSheet(route, pill),
          // From the last screen, back to the day: the card goes on.
          onOpenCard: () => Navigator.of(route).pop(),
          onFinished: () => done = true,
        ),
      ),
    );
    return done;
  }

  /// A card under a cover, opened on the whole screen as [how] says; true
  /// once it was read there: a story played to its end, a film watched to
  /// its end, a card answered or turned.
  Future<bool> _openCover(
    BuildContext context,
    Pill pill,
    TodayPresent how,
  ) async {
    final app = widget.app;
    switch (how.mode) {
      case CardPresent.story:
        return _playStory(context, pill);
      case CardPresent.video when how.film != null:
        bool done = false;
        await openVideoCard(
          context,
          how.film!,
          language: Localizations.localeOf(context).languageCode,
          heroTag: todayCoverHero(pill.id),
          onFinished: () => done = true,
        );
        return done;
      case CardPresent.card:
        return false;
      case CardPresent.full || CardPresent.video:
        return openFullCard(
          context,
          pill: pill,
          answerFor: app.answerFor,
          onAnswer: (id, response, confidence, reason) => app.recordAnswer(
            id,
            response,
            confidence: confidence,
            reason: reason,
          ),
          isReview: app.reviewIdsToday.contains(pill.id),
          isOwn: !app.isPlus && app.ownIdsToday.contains(pill.id),
          home: app.place,
          isSaved: app.isSaved,
          onSave: (p) => app.toggleSaved(p.id),
          onShare: (p) => showShareSheet(context, p),
          isLiked: app.isLiked,
          onLike: (p) => app.toggleLiked(p.id),
          onReact: app.react,
        );
    }
  }

  void _dislike(BuildContext context, Pill pill) {
    final app = widget.app;
    app.dislike(pill.id);
    // Tried is learnt: the hint, if it was up, has done its work.
    if (app.lessHintDue) app.markLessHintSeen();
    final String? subject = app.subjectOfCard(pill.id);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    bool undone = false;
    final Widget note = subject == null
        ? _GlassNote(
            text: context.l10n.lessLikeThis,
            action: context.l10n.undo,
            onAction: () {
              undone = true;
              messenger.hideCurrentSnackBar();
              app.undislike(pill.id);
            },
          )
        : LessToast(
            subject: subject,
            onUndo: () {
              undone = true;
              messenger.hideCurrentSnackBar();
              app.undislike(pill.id);
            },
          );
    final controller = messenger.showSnackBar(
      SnackBar(
        // A snack bar with an action stays until it is dismissed, unless
        // it is told otherwise: this one goes by itself, as it always did.
        persist: false,
        // Floating glass rather than a flat slab: the bar itself clear,
        // the glass drawn by its content.
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        content: note,
        // Long enough to read the subject and reach Undo; the owner found
        // four seconds too long on screen.
        duration: const Duration(milliseconds: 2400),
      ),
    );
    // Enough drags in, and not taken back: "we got it", once the note has
    // had its moment.
    controller.closed.then((reason) {
      // Put away by the next drag's note: that note decides.
      if (reason == SnackBarClosedReason.hide) return;
      if (!undone && mounted && app.understood != null) {
        showUnderstood(this.context, app);
      }
    });
  }

  /// The deck, with the swipe-down hint over it on its day: once, over a
  /// card the reader has not yet read, never over the first morning's.
  Widget _withLessHint(AppState app, Widget deck) {
    final int at = app.todayIndex;
    final String? subject =
        !app.lessHintDue || app.pillsRead == 0 || at >= app.todaysDeck.length
        ? null
        : app.subjectOfCard(app.todaysDeck[at].id);
    return LessHintOver(
      hint: subject == null
          ? null
          : LessHint(
              key: const ValueKey('less-hint'),
              subject: subject,
              onDone: app.markLessHintSeen,
            ),
      child: deck,
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final bool done = app.todayCompleted;
    _markCompletion(done);
    _warmDay(app);
    // The morning after the new reader's gift, before the five: what its
    // days came to and what goes back to free, once.
    if (!_giftEndLooked && giftEndMayBeDue(app)) {
      _giftEndLooked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showGiftEndWhenDue(context, app);
      });
    }
    // Bought from the card itself: the offer has nothing left to offer and
    // leaves the table, so the shelf comes up. It used to stay "on the
    // table" with no card on it — the deck drops the card after the fifth
    // on Astute+ — and Today was a blank page for the reader who had just
    // paid.
    if (_magic && app.isPlus) _magic = false;

    // The sixth card keeps the deck on the table after the fifth is gone:
    // the shelf comes up when it, too, has been thrown.
    final bool onTable = !done || _magic;
    if (onTable) _again = false;
    _tellShell(onTable || _again);
    // Not while the first day's celebration is up: what rises over the
    // shelf rises once it has gone.
    if (!onTable && _levelDue && !_celebrating) _riseLevel();
    if (!onTable && _pointsDue && !_celebrating) _tellPoints();
    // The deck gives way to the shelf as one scene: the table fades as it
    // was left, and the shelf comes up from a touch lower and smaller.
    return SmoothSwitcher(
      duration: Motion.scene,
      alignment: Alignment.center,
      rise: 14,
      child: onTable
          ? _reading(context, key: const ValueKey('deck'))
          : _again
          ? _readAgain(context, app)
          : _shelf(context, key: const ValueKey('shelf')),
    );
  }

  /// The five again, from the first, in the viewer drawn inside the tab.
  Widget _readAgain(BuildContext context, AppState app) {
    return DeckViewerScreen(
      key: const ValueKey('today-again'),
      app: app,
      deck: app.todaysDeck.take(kPillsPerDay).toList(),
      title: context.l10n.tabToday,
      initialIndex: 0,
      source: 'today again',
      onClose: () {
        if (mounted) setState(() => _again = false);
      },
    );
  }

  /// Why each of the day's cards is here (lib/data/why.dart), by id: the
  /// line each says under its head, and the sheet the line opens.
  Map<String, CardWhy> _whys(AppState app) {
    final String? sunday = _sundaysOwn(app);
    return {
      for (final Pill p in app.todaysDeck)
        p.id: whyOf(app, p, sunday: p.id == sunday),
    };
  }

  /// The day, being read. Unchanged from the screen this app has always
  /// opened on: the word Today, the streak beside it, the bars, the deck.
  /// Whether the card after the fifth is kept out of sight: on the first
  /// day, under the fifth card as it is read and thrown, and while the
  /// celebration is up. It is not seen until the celebration has gone.
  bool _offerHeld(AppState app) =>
      _celebrating ||
      (!app.todayCompleted &&
          DebugLooks.firstDayEndPicked == FirstDayEndLook.celebration &&
          app.firstDayCelebratedOn == null &&
          isFirstDayDone(app));

  Widget _reading(BuildContext context, {required Key key}) {
    final app = widget.app;
    final Map<String, CardWhy> whys = _whys(app);
    // The reader's level in each subject, for the cards' subject lines.
    final Map<String, int> levels = cardLevels(app);
    return Pad(
      key: key,
      // The sides come from the deck's own constant, so Today and the
      // re-read cannot drift apart again.
      padding: const EdgeInsets.fromLTRB(
        kDeckMargin,
        kTodayHeadTop,
        kDeckMargin,
        kTodayFoot,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ValueListenableBuilder<bool>(
            // The server's word that it has no key takes Listen away at
            // once (lib/listen/listen_sheet.dart).
            valueListenable: ListenClient.unconfigured,
            builder: (context, _, _) => _ReadingHeader(
              streak: app.liveStreak,
              frozen: app.streakWasFrozen,
              onBack: widget.onBack,
              total: app.todaysDeck.length,
              index: app.todayIndex,
              // Said beside the day's name — the one place on the screen
              // with room to spare on a first morning, which has no streak
              // to show there — so the deck below never moves to make room
              // for it. From the first card's arrival: said only once the
              // card had leaned, seconds after its back, it came late, and
              // never on a drawn card, whose back is its own and never tells
              // the deck it came round.
              hint: app.pillsRead == 0 ? context.l10n.swipeForTheNextOne : null,
              // The day's five read aloud, quietly at the end of the same
              // row, near the cards and costing the deck nothing; the swipe
              // hint has the place on the one morning it is said.
              onListen: listenOffered(app)
                  ? () => showListenSheet(context, app)
                  : null,
            ),
          ),
          // Nothing between the header and the bars: the line that once
          // stood here on the opening's mornings (lib/widgets/today_line.dart)
          // and after a freeze took the cards' height, and the owner wants
          // the cards big (30 November 2026). The freeze is in the badge's
          // colour.
          // Where in the day the reader is now sits at the header's far end
          // ("2/5"), and the five bars that said it under the header gave
          // their room to the card (the owner, 15 December 2026).
          const SizedBox(height: kTodayHeadGap),
          // The deck takes every pixel that is left, less the room a small
          // player playing over the tab bar takes: the card steps up out of
          // its way rather than the player going (lib/courses/mini_dock.dart).
          Expanded(
            child: TodayDockRoom(
              child: _withLessHint(
                app,
                PillCardStack(
                  deck: app.todaysDeck,
                  index: app.todayIndex,
                  // After the last pill, on the free plan, the card that offers
                  // the whole day: one true thing about the reader's own day,
                  // and what Astute+ would have done with it, or, on the
                  // evenings it does not offer, something to open
                  // (lib/widgets/sixth_card.dart). It is thrown like the rest,
                  // and it says where the reader's week has got to.
                  trailing: app.isPlus
                      ? null
                      // Kept out of sight while the first day's celebration is
                      // up: the reward first, whole, and never over the offer;
                      // the offer is what is left once it has gone.
                      : AnimatedOpacity(
                          opacity: _offerHeld(app) ? 0 : 1,
                          duration: Duration(
                            milliseconds: _offerHeld(app) ? 0 : 360,
                          ),
                          curve: Curves.easeOut,
                          child: SixthCard(
                            key: const ValueKey('magic-card'),
                            app: app,
                            onAction: () => _offer(context),
                            onExplore: widget.firstDay.challenge,
                          ),
                        ),
                  // How each card was read: a card thrown on is said with the
                  // day moving on past it ('card advanced'); one left standing
                  // for another tab or the background is said as it is left.
                  onRead: (stint) {
                    if (stint.thrown) {
                      _thrown = stint;
                    } else {
                      app.cardClosed(stint, where: 'today');
                    }
                  },
                  // The first card of a start standing on screen: how long the
                  // reader waited for it.
                  onStand: (_) => FirstCard.shown(app.firstCardFacts),
                  onAdvance: () {
                    final CardStint? thrown = _thrown;
                    _thrown = null;
                    if (app.todayIndex >= app.todaysDeck.length) {
                      _throwMagic();
                      return null;
                    }
                    return app.advance(read: thrown?.facts ?? const {});
                  },
                  isSaved: app.isSaved,
                  onSave: (pill) => app.toggleSaved(pill.id),
                  isLiked: app.isLiked,
                  onLike: (pill) => app.toggleLiked(pill.id),
                  onDislike: (pill) => _dislike(context, pill),
                  onShare: (pill) => showShareSheet(context, pill),
                  onMoreLess: (pill, more) => PersonalAnswers.moreLess(
                    app,
                    pill.topic,
                    more: more,
                    card: pill.id,
                  ),
                  onMotion: widget.onCardMotion,
                  // The card about where the reader lives says so on its front.
                  home: app.place,
                  // Beside the words in the header, the first card shows how card
                  // two is reached, once, to a reader who has never sent a card on.
                  swipeHint: app.pillsRead == 0,
                  reviewIds: app.reviewIdsToday,
                  // Which cards are the reader's own, on the day that has
                  // others: Astute+ has no others to tell them from.
                  ownIds: app.isPlus ? const {} : app.ownIdsToday,
                  // Every card says why it is here under its head, where a
                  // card about a place says so: the move it trains and the
                  // reader keeps missing, their goal, their level, the one more
                  // of their own on their Sunday, or chance. A tap on the line
                  // opens what the deal knew, and more or less like it.
                  // One word for one thing: a card for the reader's goal that
                  // carries the mark of a skill they picked says so by the mark
                  // alone, not by the mark and a line saying it again.
                  // Most cards have no line now; every one reaches the sheet all
                  // the same, from its back's foot or, with the foot being tried
                  // that says it on the front, from a line there (cardNote).
                  notes: {
                    for (final MapEntry<String, CardWhy> e in whys.entries)
                      if (cardNote(
                            context.l10n,
                            e.value,
                            marked: goalUnsaid(
                              app,
                              marked:
                                  skillMarkOf(
                                    e.value.pill,
                                    markedSkills(app),
                                  ) !=
                                  null,
                            ),
                          )
                          case (final String line, _))
                        e.key: line,
                  },
                  noteIcons: {
                    for (final MapEntry<String, CardWhy> e in whys.entries)
                      e.key:
                          cardNote(
                            context.l10n,
                            e.value,
                            marked: goalUnsaid(
                              app,
                              marked:
                                  skillMarkOf(
                                    e.value.pill,
                                    markedSkills(app),
                                  ) !=
                                  null,
                            ),
                          )?.$2 ??
                          whyIcon(e.value.kind),
                  },
                  onNote: (pill) => showWhySheet(
                    context,
                    app,
                    pill,
                    sunday: pill.id == _sundaysOwn(app),
                  ),
                  // A card that trains a skill the reader put in focus carries
                  // its small mark beside the heart; a tap says what it means.
                  skillOf: (pill) => skillMarkOf(pill, markedSkills(app)),
                  // The score the answer moved, beside its verdict.
                  levelOf: (pill) => levels[pill.topic],
                  moveOf: (pill) => todayMoveOf(
                    app,
                    pill,
                    skillMarkOf(pill, scoredSkills(app)),
                  ),
                  onSkill: (pill, skill) =>
                      showSkillMarkSheet(context, app, skill, cardId: pill.id),
                  answerFor: app.answerFor,
                  onAnswer: (id, response, confidence, reason) =>
                      app.recordAnswer(
                        id,
                        response,
                        confidence: confidence,
                        reason: reason,
                      ),
                  onReact: app.react,
                  // Some days one of the five is a true story: a cover that
                  // plays full screen, read once it is played to its end. And
                  // any card the server plays by hand under a cover (the
                  // `today` part): on the whole screen, as a story, as a film.
                  storyId: dayStoryId(app.todaysDeck),
                  onPlayStory: (pill) => _playStory(context, pill),
                  covers: app.presentsToday,
                  onOpenCover: (pill, how) => _openCover(context, pill, how),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The day, done — artboard 66a, down to its margins.
  Widget _shelf(BuildContext context, {required Key key}) {
    final app = widget.app;
    final deck = app.todaysDeck;
    if (deck.isEmpty) return SizedBox.shrink(key: key);

    // A new deck — the next day, or the second set dealt — starts the shelf
    // from its first card.
    if (!identical(_shelfDeck, deck)) {
      _shelfDeck = deck;
      _shelfAt = 0;
    }
    // Where the day is a card of its own after the five (D), the evening it
    // is finished here the shelf lands on that card, once.
    if (_landOnDay) {
      _landOnDay = false;
      if (TodayDoneView.dayCardOn) _shelfAt = deck.length;
    }
    // On the free plan the shelf ends on the card that offers the rest of
    // the day; that card has no subject, so the tab takes the spectrum's
    // violet behind it rather than the last card's colour. The day's own
    // card, where there is one, takes the colour of the card its picture
    // sets large.
    final int count = TodayDoneView.countOf(app);
    final int at = _shelfAt.clamp(0, count - 1);
    final Color colour = TodayDoneView.glowOf(app, at);

    return Stack(
      key: key,
      children: [
        Positioned.fill(child: _Glow(colour: colour)),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: TodayDoneView(
                app: app,
                at: at,
                onPick: (k) => setState(() => _shelfAt = k),
                onSeeAgain: () => setState(() => _again = true),
                onExplore: widget.firstDay.challenge,
                // Which day this is, on the shelf's own first row: that
                // the five were read is what the shelf under it shows.
                heading: (
                  line: context.l10n.dayTitle(app.dayNumber),
                  aside: _shelfAside(context, app),
                ),
                // The hint about holding a card fades once one is liked,
                // and comes back if it is unliked, but its room is kept
                // either way: the line coming and going took the card's
                // height with it, and the question reflowed under a hold.
                asideQuiet: _holdHintQuiet(app),
              ),
            ),
          ],
        ),
        // The day's points as the shelf lands, over it and in the way of
        // nothing; gone in about two seconds (lib/widgets/points_moment.dart).
        if (_points case final PointsTold told)
          Positioned.fill(
            child: PointsMoment(
              told: told,
              onDone: () {
                if (mounted) setState(() => _points = null);
              },
            ),
          ),
      ],
    );
  }
}

/// The header while the day is being read.
/// Today before its day has come: the same screen in the same places, the
/// word Today and the bars, with the deck in grey where the cards will
/// stand. The app opens on it at once, as a feed opens on the outline of its
/// posts, and the day lands in the room it kept.
class TodaySkeleton extends StatelessWidget {
  const TodaySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    // The padding, the header and the gaps of [_TodayScreenState._reading].
    return const Pad(
      padding: EdgeInsets.fromLTRB(
        kDeckMargin,
        kTodayHeadTop,
        kDeckMargin,
        kTodayFoot,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Nothing read yet: the count waits for the first card.
          _ReadingHeader(streak: 0, total: kPillsPerDay, index: -1),
          SizedBox(height: kTodayHeadGap),
          Expanded(child: DeckSkeleton()),
        ],
      ),
    );
  }
}

class _ReadingHeader extends StatelessWidget {
  final int streak;
  final bool frozen;
  final VoidCallback? onBack;

  /// How the card is sent on, once, at the far end of the row.
  final String? hint;

  /// Opens Listen, from its entry at the far end of the row; null where
  /// Listen is not offered.
  final VoidCallback? onListen;

  /// The day's cards, and which is on the table (from 0; -1 before any).
  final int total;
  final int index;
  const _ReadingHeader({
    required this.streak,
    required this.total,
    required this.index,
    this.frozen = false,
    this.onBack,
    this.hint,
    this.onListen,
  });

  @override
  Widget build(BuildContext context) {
    // One height whatever the row holds, the same as the re-read's header
    // (DeckViewerScreen), so a card is the same size read and read again.
    final int at = index < 0 ? 0 : math.min(index + 1, total);
    return SizedBox(
      // A way back is a ring of forty-four, which the row grows to hold.
      height: onBack == null ? kTodayHeadHeight : 44,
      // The row where it always stood, at the top of its room: the shelf's
      // "Day N" takes the same place.
      // Laid out unbounded in height, as the row was in the column, so the
      // hint's own alignment does not stretch it to the room.
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Row(
              children: [
                Expanded(child: _row(context)),
                if (total > 0 && index >= 0)
                  Pad(
                    padding: const EdgeInsetsDirectional.only(
                      start: 12,
                      end: 6,
                    ),
                    // The key names what it says, as the bars' did.
                    child: Text(
                      '$at/$total',
                      key: ValueKey('progress-$at-of-$total'),
                      maxLines: 1,
                      style:
                          AppText.body(
                            size: 15,
                            weight: FontWeight.w600,
                            color: context.p.inkMuted,
                          ).copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context) {
    // A long date and a streak badge do not both fit on a narrow handset.
    // The date gives way by a point or two rather than being clipped, or
    // overflowing, which is what it did.
    final Widget title = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        context.l10n.tabToday,
        maxLines: 1,
        style: AppText.display(
          size: 20,
          weight: FontWeight.w600,
          spacing: -0.4,
          color: context.p.ink,
        ),
      ),
    );
    // Nothing until there is something. A badge reading "0 days" on the
    // morning somebody installs the app is a worse first impression than no
    // badge at all.
    final Widget? badge = streak <= 0
        ? null
        : Container(
            padding: margins(
              context,
              const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            ),
            decoration: BoxDecoration(
              color: frozen
                  ? context.p.link.withValues(alpha: 0.22)
                  : context.p.line,
              borderRadius: rounded(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: frozen ? context.p.link : context.p.inverse,
                    shape: BoxShape.circle,
                  ),
                ),
                const Gap.across(6),
                Text(
                  context.l10n.streakDays(streak),
                  style: AppText.body(
                    size: 13,
                    weight: FontWeight.w600,
                    color: context.p.ink,
                  ),
                ),
              ],
            ),
          );
    final List<Widget> back = [
      if (onBack != null) ...[
        BackCircle(onPressed: onBack!),
        const Gap.across(12),
      ],
    ];
    // Listen, at the far end of the row: the day's name and its badge as
    // wide as they are (at most three fifths of the row, past which the name
    // gives way), and everything after them the entry's, which says all its
    // words where they fit and one where they do not.
    if (hint == null && onListen != null) {
      return Pad(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: LayoutBuilder(
          builder: (context, box) => Row(
            children: [
              ...back,
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: box.maxWidth * 0.6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(child: title),
                    const Gap.across(10),
                    ?badge,
                  ],
                ),
              ),
              const Gap.across(12),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: ListenEntry(onPressed: onListen!),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Pad(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        children: [
          ...back,
          Flexible(flex: 2, child: title),
          const Gap.across(10),
          ?badge,
          if (hint != null) ...[
            const Gap.across(12),
            // Three parts of the row's room to the day's name's two: the
            // name keeps its size in every language, and the hint, which
            // gives way, rarely has to.
            Expanded(
              flex: 3,
              child: SizedBox(
                // While Listen is offered the row keeps its entry's height,
                // so the hint taking its place moves nothing below.
                height: onListen == null ? null : ListenEntry.height,
                child: _SwipeHint(text: hint!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// How a card is sent on, said once: a hand's mark and a few words, quiet,
/// flush to the far end of the header, in the muted ink a line meant to be
/// read takes (the faint one was missed). It comes in with the first card
/// and goes as the first card does. One line, given way by a point or two
/// rather than wrapped, so the header never grows under it.
class _SwipeHint extends StatelessWidget {
  const _SwipeHint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final bool still = MediaQuery.disableAnimationsOf(context);
    final Color ink = context.p.inkMuted;
    return TweenAnimationBuilder<double>(
      key: const ValueKey('swipe-hint'),
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: still ? 0 : 420),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(10 * (1 - t), 0),
          child: child,
        ),
      ),
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Icon(Icons.swipe_left_rounded, size: 18, color: ink),
              ),
              const Gap.across(6),
              Text(
                text,
                maxLines: 1,
                style: AppText.body(
                  size: 14,
                  weight: FontWeight.w500,
                  color: ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The header once the day is done: a dot in the front card's colour, which
/// day this was, and at the far end what was kept. One line, because the
/// screen under it is the subject and a header should say where you are
/// rather than take a third of the room saying it.
/// Two pools of the front card's colour thrown on the ground, one high
/// behind the card and a fainter one low behind the controls — the
/// artboard's two blurred circles, at its positions but at a third of its
/// strength. At the canvas's 30% and 16% the page reads as a coloured
/// filter laid over the app; at nothing at all the card lights a room that
/// does not answer. This is the room answering quietly. The colour crosses
/// over when the front card changes rather than snapping.
class _Glow extends StatelessWidget {
  const _Glow({required this.colour});

  final Color colour;

  /// Where the artboard puts them, less the 56 points of status bar its
  /// frame draws above the page.
  static const double _statusBar = 56;

  @override
  Widget build(BuildContext context) {
    final bool still = MediaQuery.disableAnimationsOf(context);
    final duration = Duration(milliseconds: still ? 0 : 550);
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) {
          final double w = box.maxWidth;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: w / 2 - 320,
                top: 150 - _statusBar,
                child: _Pool(
                  colour: colour,
                  strength: 0.12,
                  size: 640,
                  duration: duration,
                ),
              ),
              Positioned(
                left: w / 2 - 260,
                top: 420 - _statusBar,
                child: _Pool(
                  colour: colour,
                  strength: 0.06,
                  size: 520,
                  height: 420,
                  duration: duration,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Pool extends StatelessWidget {
  const _Pool({
    required this.colour,
    required this.strength,
    required this.size,
    required this.duration,
    this.height,
  });

  final Color colour;
  final double strength;
  final double size;
  final double? height;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: duration,
      curve: Curves.easeOut,
      width: size,
      height: height ?? size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // The canvas draws a hard-edged circle and blurs it by 130. A blur
        // that wide is a Gaussian, so the same shape is cheaper as a
        // gradient: most of the colour in the middle third, and gone well
        // before the edge.
        gradient: RadialGradient(
          colors: [
            colour.withValues(alpha: strength),
            colour.withValues(alpha: strength * 0.72),
            colour.withValues(alpha: strength * 0.30),
            colour.withValues(alpha: strength * 0.08),
            colour.withValues(alpha: 0),
          ],
          stops: const [0, 0.28, 0.55, 0.78, 1],
        ),
      ),
    );
  }
}

/// The small line under the finished day's, which is where the streak is
/// shown: the freeze, on the day it was spent. That a missed day would be
/// covered is no longer said here: the streak's own moment says it, and
/// the line cost the shelf's cards their height. The gesture that likes a
/// card is said
/// until the reader has liked a card, the first evening's line: from then
/// on a liked card says so itself with the heart in its corner.
String? _shelfAside(BuildContext context, AppState app) {
  if (app.streakWasFrozen) return context.l10n.freezeKeptStreak;
  // The new reader's gift, in its last two days: the one quiet line that
  // says it is ending (lib/state/gift.dart).
  if (app.giftDaysLeft case final int left) {
    return context.l10n.giftEndsSoon(left);
  }
  // Said only while the reader is learning the app, the first three
  // finished days: after them the line gives its room back to the card,
  // as the owner asked (29 November 2026).
  if (app.completedDates.length <= 3) return context.l10n.holdACardYouLike;
  return null;
}

/// Whether the shelf's line is the hint about holding a card, kept in its
/// place but faded, a card being liked already.
bool _holdHintQuiet(AppState app) =>
    !app.streakWasFrozen &&
    app.giftDaysLeft == null &&
    app.completedDates.length <= 3 &&
    app.heldOnce;

/// A short note floating on frosted glass, with its one action: the bar the
/// cards' "Less like this" is said in.
class _GlassNote extends StatelessWidget {
  const _GlassNote({
    required this.text,
    required this.action,
    required this.onAction,
  });

  final String text;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final bool dark = p.isDark;
    final BorderRadius round = rounded(18);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: round,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.35 : 0.10),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: round,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            padding: margins(
              context,
              const EdgeInsetsDirectional.fromSTEB(18, 4, 6, 4),
            ),
            decoration: BoxDecoration(
              borderRadius: round,
              color: dark
                  ? const Color(0xFF2A2A2C).withValues(alpha: 0.72)
                  : Colors.white.withValues(alpha: 0.72),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    text,
                    style: AppText.body(
                      size: 14.5,
                      weight: FontWeight.w600,
                      color: p.ink,
                    ),
                  ),
                ),
                // Flat, as the app's other quiet actions: the word on a
                // faint ink ground, no Material ripple or outline.
                Semantics(
                  button: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onAction();
                    },
                    child: PressScale(
                      live: true,
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 44),
                        alignment: Alignment.center,
                        padding: margins(
                          context,
                          const EdgeInsets.symmetric(horizontal: 14),
                        ),
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: p.ink.withValues(alpha: 0.08),
                          borderRadius: rounded(12),
                        ),
                        child: Text(
                          action,
                          style: AppText.body(
                            size: 14.5,
                            weight: FontWeight.w700,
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
        ),
      ),
    );
  }
}

/// Keeps the deck clear of the small players (a lesson's or a story's
/// voice, a book) docked over the tab bar while Today's cards are on the
/// table. They used to be hidden there, so that nothing covered a card, and
/// the owner went back to Today to find what was playing gone (15 December
/// 2026). Now the player stays, as on every other tab, and the deck gives it
/// the room it takes: the card grows a little shorter, smoothly, and a free
/// card's page is drawn again at its new size (PillCardStack tells it).
class TodayDockRoom extends StatelessWidget {
  const TodayDockRoom({super.key, required this.child});

  final Widget child;

  /// The room the docked players take over Today's foot: from the page's
  /// own bottom edge (the tab bar's top, as the shell pads it) to just over
  /// the highest capsule.
  static double roomFor(BuildContext context, {required int capsules}) {
    if (capsules <= 0) return 0;
    final FlutterView view = View.of(context);
    // The screen's own inset: the shell's padding here holds the bar too.
    final double foot = view.padding.bottom / view.devicePixelRatio;
    final double top =
        MiniDock.barTop(foot) +
        MiniDock.gap +
        capsules * MiniDock.heightOf(context) +
        (capsules - 1) * MiniDock.gap;
    final double page = MediaQuery.paddingOf(context).bottom;
    // A little air over the capsule, for the card behind's edge.
    return math.max(0, top + MiniDock.gap - page - kTodayFoot);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([MiniDock.voiceShown, BookPlayer.current]),
    builder: (context, _) {
      final int capsules =
          (MiniDock.voiceShown.value ? 1 : 0) +
          (BookPlayer.current.value == null ? 0 : 1);
      return AnimatedPadding(
        padding: margins(
          context,
          EdgeInsets.only(bottom: roomFor(context, capsules: capsules)),
        ),
        duration: Duration(
          milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 320,
        ),
        curve: Curves.easeOutCubic,
        child: child,
      );
    },
  );
}
