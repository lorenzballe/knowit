/// The end of a reader's first day, celebrated: a screen of its own that
/// rises right after the fifth card is thrown, the first time a day is
/// finished by a reader with no day finished before it (TodayScreen). The
/// day comes first and the sale after it: on the free plan the card after
/// the fifth waits on the table under this screen, and is there when it
/// goes.
///
/// Black at night and paper by day, as the app is, and as the first week's
/// page is, which this is the first of. At its head the day's five as a
/// ring, a stroke for each card in its subject's colour, drawn round in the
/// order they were read; inside it what the day's answers added to the
/// Astute score, counting up as the ring goes round, painted in the three
/// colours the paywall paints its words in. As the ring closes the phone
/// gives one firm tap, a light passes out from it, and confetti cut from
/// the same five colours is thrown up from it once, behind everything, and
/// melts away as it comes down, before it reaches the words, in a couple
/// of seconds (lib/widgets/confetti.dart). Under it the day's date and
/// "Your first day is done", in the display face; one plain line, how sure
/// the reader said they were against how many they got right, and what
/// that says of them, kindly and only as far as the numbers go; then,
/// between hairlines, the streak — its flame and its one in the streak's
/// own orange — and the subject tomorrow's first card is of, in its own
/// colour, as the shelf names it. At the foot "Remind me tomorrow", which
/// raises the reminder sheet down the shell's own road (main.dart), so it
/// is asked once and counted once, and Today's challenge, the five
/// questions everyone gets that day, at the top of Explore: the part of the
/// app most worth sending to a friend, which the day's end used never to
/// lead to. The way out quietly in the corner, as on a level reached
/// (lib/widgets/level_up.dart).
///
/// Nothing bounces and nothing loops: the ring goes round once, the words
/// rise into place one after another, the confetti is thrown once and
/// never crosses them. For a reader who asked for less motion everything
/// is where it ends, and the confetti lies still round the closed ring.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../analytics.dart';
import '../books/book_player_view.dart' show bookPlayerRoom;
import '../data/pills_repository.dart' show dateKey, kPillsPerDay;
import '../data/topics.dart' show kTopics, topicKeyForName;
import '../explore/blocks/core/your_day_block.dart' show kStreakOrange;
import '../l10n/dates.dart';
import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../state/app_state.dart';
import '../state/debug_looks.dart';
import '../theme.dart';
import 'balanced_text.dart';
import 'chunky.dart';
import 'confetti.dart';
import 'fit_text.dart';
import 'glass_round.dart';
import 'motion.dart';
import 'notif_preprompt.dart' show showNotifPrePrompt;
import 'skill_score.dart' show scoreBookOf, scoreNumber, signedNumber;
import 'subject_icon.dart' show SubjectIcon;
import 'ui.dart' show ScreenView, clockTime;

/// What the shell lends the celebration: whether the reminder may be asked
/// from it, the way to ask it — the shell's own, so that it is asked once,
/// counted once, and never asked again by the shell that evening — and the
/// way to Today's challenge.
class FirstDayHost {
  const FirstDayHost({
    required this.mayRemind,
    required this.remind,
    required this.challenge,
  });

  /// Whether "Remind me tomorrow" is there, asked once as the screen rises:
  /// never when the reminder was already asked or notifications are
  /// already on, and only where the shell would ask it this evening.
  final bool Function() mayRemind;

  /// Raises the reminder sheet as the shell does at the end of a first day,
  /// and the system's prompt behind it: the time the reminder will come at,
  /// once one was chosen and the phone allowed it; null otherwise.
  final Future<String?> Function() remind;

  /// Goes to Today's challenge: the Explore tab, put back the way it opens,
  /// the challenge at its top.
  final VoidCallback challenge;

  /// A host that offers no reminder and goes nowhere: a screen opened
  /// outside the tabs.
  static const FirstDayHost none = FirstDayHost(
    mayRemind: _never,
    remind: _nothing,
    challenge: _nowhere,
  );

  static bool _never() => false;
  static Future<String?> _nothing() async => null;
  static void _nowhere() {}
}

/// Whether the day just finished is to be celebrated: the reader's first,
/// with no day finished before today, never celebrated before on this
/// phone — and as it ships, unless the developer tools put the first day's
/// end back as it was (DebugLooks.firstDayEnd). Asked by Today the moment
/// the day is finished in this sitting; opening the app onto a finished day
/// is no moment to celebrate it.
bool firstDayDue(AppState app) {
  if (DebugLooks.firstDayEndPicked != FirstDayEndLook.celebration) {
    return false;
  }
  if (app.firstDayCelebratedOn != null || !app.todayCompleted) return false;
  return isFirstDayDone(app);
}

/// Whether the day finished today is the reader's first: no day finished
/// before it. The days after it are told their points on the shelf
/// (lib/widgets/points_moment.dart); this one has its celebration.
bool isFirstDayDone(AppState app) {
  final String today = dateKey(app.today);
  return app.completedDates.every((d) => d == today);
}

/// The three colours the score is painted in: the paywall's own, which it
/// paints the word its headline leans on in ("really"), yellow, teal and
/// violet, here as there deepened on paper enough to read. The app's
/// colours, where a number is the app's own rather than a subject's.
List<Color> scoreLights(Palette p) => p.isDark
    ? const [Color(0xFFFFE14D), Color(0xFF2DE0D2), Color(0xFF8B6CFF)]
    : const [Color(0xFFD9A300), Color(0xFF00A99C), Color(0xFF6E3AFF)];

/// [child] painted in [scoreLights], from its top left to its bottom right.
class ScoreLit extends StatelessWidget {
  const ScoreLit({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final List<Color> lights = scoreLights(context.p);
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (Rect r) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: lights,
      ).createShader(r),
      child: child,
    );
  }
}

/// What the celebration says, read off the reader's own record.
class FirstDayNumbers {
  const FirstDayNumbers({
    required this.streak,
    required this.points,
    required this.cards,
    required this.answered,
    required this.right,
    this.sure,
    this.colours = const [],
    this.tomorrow,
    this.tomorrowColour,
  });

  /// The reader's, as they stand now. The day's answers are every graded
  /// answer given today — the five's, and any card answered before them,
  /// which the score counts too — so the points and the answers are said
  /// of the same day. [tomorrow] is the card tomorrow opens on, worked out
  /// once by whoever asks (it is a whole day dealt).
  factory FirstDayNumbers.of(AppState app, {Pill? tomorrow}) {
    final String day = dateKey(app.today);
    final List<Judgement> todays = [
      for (final Judgement j in app.judgements)
        if (j.on == day) j,
    ];
    final List<int> said = [for (final Judgement j in todays) ?j.confidence];
    return FirstDayNumbers(
      // A first day finished is a streak of one, by what a streak is: said
      // as one even in the frame before the day's close is written down.
      streak: math.max(1, app.liveStreak),
      points: math.max(0, scoreBookOf(app).overall.today),
      cards: app.todaysDeck.length,
      answered: todays.length,
      right: todays.where((j) => j.correct).length,
      sure: said.isEmpty
          ? null
          : (said.reduce((a, b) => a + b) / said.length).round(),
      colours: [
        for (final Pill p in app.todaysDeck.take(kPillsPerDay)) p.color,
      ],
      tomorrow: tomorrow?.topic,
      tomorrowColour: tomorrow?.color,
    );
  }

  /// A first day as the developer tools' preview shows it: five subjects,
  /// read in the opening's order, and Space to open the next.
  static const FirstDayNumbers sample = FirstDayNumbers(
    streak: 1,
    points: 38,
    cards: 5,
    answered: 5,
    right: 4,
    sure: 70,
    colours: [
      Color(0xFF00D451),
      Color(0xFFFF7A1A),
      Color(0xFFF2F1EC),
      Color(0xFF9B5CFF),
      Color(0xFF00E5A0),
    ],
    tomorrow: 'Space',
    tomorrowColour: Color(0xFF2B5CFF),
  );

  /// The days in a row: one, on a first day.
  final int streak;

  /// What today's answers added to the Astute score (lib/data/
  /// skill_scores.dart) as the reader sees it, from where it stood at the
  /// end of yesterday; never under nothing.
  final int points;

  /// The day's cards.
  final int cards;

  /// Today's graded answers, and how many of them were right.
  final int answered;
  final int right;

  /// How sure the reader said they were, on average over today's answers
  /// that asked them, in percent; null when no card asked that day.
  final int? sure;

  /// The colours of the day's cards, in the order they were read: the
  /// strokes of the ring, and what the confetti is cut from.
  final List<Color> colours;

  /// The subject tomorrow's first card is of, as a card names it
  /// ("Space"), and its colour; null with nothing to name.
  final String? tomorrow;
  final Color? tomorrowColour;

  /// The one plain line, how sure against how right, and what that says of
  /// the reader, as the profile and the paywall say it: within five points
  /// either way a close match; more often right than sure, that they know
  /// more than they think; more sure than right, nothing held against them,
  /// only that a few more days will show what their "sure" is worth. Right
  /// of total alone where they were never asked how sure; null with no
  /// answer to speak of.
  String? line(AppLocalizations l) {
    if (answered == 0) return null;
    final int? said = sure;
    if (said == null) return l.firstDayRight(right, answered);
    final double gap = said - 100 * right / answered;
    return l.elided(switch (gap) {
      _ when gap.abs().round() <= 5 => l.firstDaySureEven(
        said,
        right,
        answered,
      ),
      _ when gap > 0 => l.firstDaySureOver(said, right, answered),
      _ => l.firstDaySureUnder(said, right, answered),
    });
  }
}

/// Capitals, with Turkish's dotted capital I.
String _caps(BuildContext context, String text) =>
    Localizations.localeOf(context).languageCode == 'tr'
    ? text.replaceAll('i', 'İ').toUpperCase()
    : text.toUpperCase();

/// [day] as the phone's language writes a date with its weekday.
String _dateline(BuildContext context, DateTime day) {
  final String locale = Localizations.localeOf(context).toString();
  try {
    return formatDay(DateFormat.MMMMEEEEd(locale), day);
  } catch (_) {
    return DateFormat.MMMMEEEEd('en').format(day);
  }
}

/// The screen.
class FirstDayScreen extends StatefulWidget {
  const FirstDayScreen({
    super.key,
    required this.app,
    this.host = FirstDayHost.none,
    this.numbers,
    this.preview = false,
  });

  final AppState app;
  final FirstDayHost host;

  /// What it says: the reader's own numbers when null, a preview's sample
  /// otherwise.
  final FirstDayNumbers? numbers;

  /// Opened from the developer tools only to be looked at: it counts
  /// nothing, and the reminder sheet it raises keeps nothing.
  final bool preview;

  /// How long the take lasts, from the ring starting round to the last of
  /// the confetti gone.
  static const Duration take = Duration(milliseconds: 3900);

  /// The screen as it rises: a quick fade in the moment the fifth card is
  /// thrown, over a table the offer is kept off until it has gone; for a reader who asked for less motion,
  /// there at once.
  static Route<void> route(
    AppState app, {
    FirstDayHost host = FirstDayHost.none,
    FirstDayNumbers? numbers,
    bool preview = false,
  }) => PageRouteBuilder<void>(
    fullscreenDialog: true,
    transitionDuration: const Duration(milliseconds: 360),
    reverseTransitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (_, _, _) => FirstDayScreen(
      app: app,
      host: host,
      numbers: numbers,
      preview: preview,
    ),
    transitionsBuilder: (context, animation, _, child) =>
        MediaQuery.disableAnimationsOf(context)
        ? child
        : FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOut,
              reverseCurve: Curves.easeIn,
            ),
            child: child,
          ),
  );

  @override
  State<FirstDayScreen> createState() => _FirstDayScreenState();
}

/// When each part of the take happens, as parts of [FirstDayScreen.take],
/// written in seconds.
abstract final class _Beat {
  static double _at(double seconds) =>
      seconds * 1000 / FirstDayScreen.take.inMilliseconds;

  /// The ring going round, a stroke a card; the points counting up with it.
  static final Interval ring = Interval(
    _at(0.28),
    _at(1.3),
    curve: Curves.easeInOutCubic,
  );
  static final Interval count = Interval(
    _at(0.36),
    _at(1.3),
    curve: Curves.easeOutCubic,
  );

  /// The ring closed: the tap, and the confetti thrown.
  static final double close = _at(1.3);

  /// The light passing out from the closed ring, and the glow it leaves at
  /// night.
  static final Interval pulse = Interval(
    _at(1.3),
    _at(2.05),
    curve: Curves.easeOutCubic,
  );
  static final Interval glow = Interval(
    _at(1.2),
    _at(1.9),
    curve: Curves.easeOut,
  );

  /// Seconds since the confetti was thrown at [t].
  static double sinceBurst(double t) =>
      (t - close) * FirstDayScreen.take.inMilliseconds / 1000;
}

class _FirstDayScreenState extends State<FirstDayScreen>
    with SingleTickerProviderStateMixin {
  /// How long the screen was up.
  final Stopwatch _open = Stopwatch()..start();

  /// Whether "Remind me tomorrow" is offered, decided as the screen rises
  /// and kept: a button does not come and go under the reader's eyes.
  late final bool _offersReminder = widget.preview || widget.host.mayRemind();

  /// True while the reminder sheet, and the system's prompt behind it, are
  /// up; and once the reminder was asked from here, whatever the answer.
  bool _asking = false;
  bool _asked = false;

  /// When the first reminder comes, once one will.
  String? _remindAt;

  /// How the screen went: the corner, the challenge, or the way back.
  String _leftBy = 'back';
  bool _leaving = false;

  /// The take: the ring, the count, the light and the confetti.
  late final AnimationController _take = AnimationController(
    vsync: this,
    duration: FirstDayScreen.take,
  );
  bool _started = false;
  bool _closed = false;

  /// Whether the reader asked for less motion: everything where it ends.
  bool _still = false;

  /// The page the confetti is thrown over, the ring it is thrown from, and
  /// the date, where the words begin.
  final GlobalKey _stage = GlobalKey();
  final GlobalKey _ring = GlobalKey();
  final GlobalKey _date = GlobalKey();

  /// The confetti, once the ring has closed, and how far down it may come:
  /// a little above the date, where the words begin.
  List<ConfettiPiece> _confetti = const [];
  double? _floor;

  /// The card tomorrow opens on, dealt once as the screen rises, as the
  /// shelf deals it to name it (lib/screens/today_done_view.dart): the
  /// deal depends on what is read and the date, both settled by now.
  late final Pill? _tomorrow = widget.numbers != null
      ? null
      : widget.app.tomorrowsDeck.firstOrNull;

  FirstDayNumbers get _numbers =>
      widget.numbers ?? FirstDayNumbers.of(widget.app, tomorrow: _tomorrow);

  @override
  void initState() {
    super.initState();
    if (widget.preview) return;
    final FirstDayNumbers n = _numbers;
    // What the screen said, as counts: never a card or an answer.
    Analytics.capture('first day shown', {
      'streak_days': n.streak,
      'points': n.points,
      'answered': n.answered,
      'right': n.right,
      'sure': n.sure,
      'remind': _offersReminder,
      'is_plus': widget.app.isPlus,
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _still = MediaQuery.disableAnimationsOf(context);
    // Nothing the last card said ("Less like this · Undo") is carried over
    // onto the day's end.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ScaffoldMessenger.maybeOf(context)?.removeCurrentSnackBar();
    });
    if (_still) {
      // Everything where it ends; the tap all the same, and the confetti
      // lying still round the ring once the page has its places.
      _take.value = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) => _closeRing());
    } else {
      _take.addListener(_watch);
      _take.forward();
    }
  }

  void _watch() {
    if (_take.value >= _Beat.close) _closeRing();
  }

  /// The ring closed: one firm tap, and the confetti thrown from it.
  void _closeRing() {
    if (_closed || !mounted) return;
    _closed = true;
    HapticFeedback.mediumImpact();
    final RenderBox? stage =
        _stage.currentContext?.findRenderObject() as RenderBox?;
    final RenderBox? ring =
        _ring.currentContext?.findRenderObject() as RenderBox?;
    if (stage == null || ring == null || !ring.hasSize) return;
    final Offset centre = ring.localToGlobal(
      ring.size.center(Offset.zero),
      ancestor: stage,
    );
    final double radius = ring.size.shortestSide / 2;
    final RenderBox? date =
        _date.currentContext?.findRenderObject() as RenderBox?;
    final double? floor = date == null || !date.hasSize
        ? null
        : date.localToGlobal(Offset.zero, ancestor: stage).dy - 6;
    final Palette p = context.p;
    final List<Color> colours = {
      for (final Color c in _numbers.colours) onPage(c, p),
    }.toList();
    if (colours.isEmpty) colours.add(p.ink);
    final int seed = dateKey(widget.app.today).hashCode;
    setState(() {
      _floor = floor;
      _confetti = _still
          ? ConfettiBurst.stillRound(
              centre: centre,
              radius: radius,
              colours: colours,
              seed: seed,
              count: 18,
            )
          : ConfettiBurst.fromRing(
              centre: centre,
              radius: radius * 0.92,
              colours: colours,
              seed: seed,
              // Up and out from all of the ring but its foot, over the
              // ring and beside it, rather than down into the words; and
              // what comes down over the ring fades away above it, clear
              // of the points written in it.
              spare: math.pi * 0.8,
              lift: 110,
              clear: radius + 8,
              // A light handful rather than a cloud: fewer pieces, thrown
              // softly, that settle and fade over the ring.
              count: 40,
              soft: true,
            );
    });
  }

  @override
  void dispose() {
    _take.dispose();
    if (!widget.preview) {
      Analytics.capture('first day closed', {
        'left_by': _leftBy,
        'ms_open': _open.elapsedMilliseconds,
        'reminder': !_asked
            ? null
            : _remindAt == null
            ? 'not set'
            : 'set',
      });
    }
    super.dispose();
  }

  void _leave(String how) {
    if (_leaving || !mounted) return;
    _leaving = true;
    _leftBy = how;
    Navigator.of(context).maybePop();
  }

  void _close() {
    HapticFeedback.selectionClick();
    _leave('close');
  }

  /// The reminder sheet, through the shell; in a preview the sheet alone,
  /// which keeps nothing and asks the system nothing.
  Future<void> _remind() async {
    if (_asking || _asked || _leaving) return;
    setState(() => _asking = true);
    String? at;
    if (widget.preview) {
      at = await showNotifPrePrompt(context, widget.app);
    } else {
      Analytics.capture('first day reminder tapped', {
        'ms_open': _open.elapsedMilliseconds,
      });
      at = await widget.host.remind();
    }
    if (!mounted) return;
    setState(() {
      _asking = false;
      _asked = true;
      _remindAt = at;
    });
  }

  /// Today's challenge: the screen goes, and the tabs go to Explore under
  /// it, the challenge at its top. The card after the fifth stays on
  /// Today's table, where it comes next.
  void _challenge() {
    if (_leaving || _asking) return;
    if (!widget.preview) {
      Analytics.capture('first day challenge tapped', {
        'ms_open': _open.elapsedMilliseconds,
      });
    }
    _leave('challenge');
    if (!widget.preview) widget.host.challenge();
  }

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    // The day's close can be written down a frame after the screen rises:
    // the numbers follow it.
    final Widget page = AnnotatedRegion<SystemUiOverlayStyle>(
      value: p.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: ListenableBuilder(
        listenable: widget.app,
        builder: (context, _) => _page(context),
      ),
    );
    return widget.preview ? page : ScreenView(name: 'first day', child: page);
  }

  Widget _page(BuildContext context) {
    final Palette p = context.p;
    final FirstDayNumbers n = _numbers;
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final bool short = MediaQuery.sizeOf(context).height - safe.vertical < 640;
    return Scaffold(
      key: const ValueKey('first-day'),
      backgroundColor: p.surface,
      body: Stack(
        key: _stage,
        children: [
          // The confetti, behind everything, in the way of nothing, and
          // melting away before it comes down to the words.
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _take,
                  builder: (context, _) => CustomPaint(
                    key: const ValueKey('first-day-confetti'),
                    painter: ConfettiPainter(
                      pieces: _confetti,
                      t: _Beat.sinceBurst(_take.value),
                      still: _still,
                      floor: _still ? null : _floor,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 12, 0),
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: _Close(onTap: _close),
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, room) => _FadeFoot(
                      child: SingleChildScrollView(
                        key: const ValueKey('first-day-scroll'),
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: room.maxHeight,
                          ),
                          // In the middle of the room there is, and from the
                          // top where the words need more of it than there
                          // is.
                          child: Center(child: _body(context, n, short)),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  // Clear of the small player of a book read aloud, where
                  // one plays (lib/books/book_player_view.dart).
                  padding: EdgeInsets.fromLTRB(
                    24,
                    short ? 8 : 12,
                    24,
                    (safe.bottom > 0 ? 6 : 16) + bookPlayerRoom(context),
                  ),
                  child: RiseIn(
                    delay: const Duration(milliseconds: 1000),
                    child: _foot(context, short),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The ring, the date, the headline, the line, and the streak beside
  /// tomorrow, on one spacing scale ([_Space]).
  Widget _body(BuildContext context, FirstDayNumbers n, bool short) {
    final Palette p = context.p;
    final l = context.l10n;
    final String? line = n.line(l);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: short ? 2 : 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: AnimatedBuilder(
              animation: _take,
              builder: (context, _) => _DayRing(
                key: _ring,
                numbers: n,
                size: short ? 112 : 168,
                stroke: short ? 9 : 13,
                drawn: _Beat.ring.transform(_take.value),
                counted: _Beat.count.transform(_take.value),
                pulse: _still ? 0 : _Beat.pulse.transform(_take.value),
                glow: _Beat.glow.transform(_take.value),
              ),
            ),
          ),
          SizedBox(height: short ? _Space.m : _Space.xl),
          RiseIn(
            delay: const Duration(milliseconds: 480),
            child: FittedBox(
              key: _date,
              fit: BoxFit.scaleDown,
              child: Text(
                _caps(context, _dateline(context, widget.app.today)),
                key: const ValueKey('first-day-date'),
                maxLines: 1,
                textAlign: TextAlign.center,
                style: AppText.label(
                  size: 12,
                  weight: FontWeight.w700,
                  spacing: 2.2,
                  color: p.inkMuted,
                ),
              ),
            ),
          ),
          SizedBox(height: short ? _Space.xs : _Space.s),
          RiseIn(
            delay: const Duration(milliseconds: 560),
            child: Semantics(
              header: true,
              child: FitText(
                l.firstDayTitle,
                key: const ValueKey('first-day-title'),
                maxLines: 3,
                minSize: short ? 22 : 26,
                wholeWords: true,
                balanced: true,
                textAlign: TextAlign.center,
                style: AppText.display(
                  size: short ? 30 : 40,
                  weight: FontWeight.w500,
                  height: 1.06,
                  spacing: short ? -0.9 : -1.2,
                  color: p.ink,
                ),
              ),
            ),
          ),
          if (line != null) ...[
            SizedBox(height: short ? _Space.s : _Space.m),
            RiseIn(
              delay: const Duration(milliseconds: 700),
              // Broken evenly: "…3 of 4 right: a / close match." left a
              // word alone at the end of the first line.
              child: BalancedText(
                line,
                key: const ValueKey('first-day-line'),
                textAlign: TextAlign.center,
                style: AppText.body(
                  size: short ? 14.5 : 16.5,
                  height: short ? 1.36 : 1.42,
                  color: p.ink.withValues(alpha: 0.78),
                ),
              ),
            ),
          ],
          SizedBox(height: short ? _Space.m : _Space.xl),
          RiseIn(
            delay: const Duration(milliseconds: 840),
            child: _Figures(numbers: n, short: short),
          ),
        ],
      ),
    );
  }

  /// "Remind me tomorrow", or when it will come once it is set; then
  /// Today's challenge, which takes the first button's colour when it
  /// stands alone.
  Widget _foot(BuildContext context, bool short) {
    final Palette p = context.p;
    final l = context.l10n;
    final bool dark = p.isDark;
    final double height = short ? 52 : 56;
    final bool remind = _offersReminder && !_asked;
    final String? at = _remindAt;
    final bool lone = !remind;
    // A flat pill, as the app's other first buttons are: one colour, no
    // edge under it and no shadow round it.
    ChunkyButton button({
      required Key key,
      required String label,
      required bool first,
      required VoidCallback onPressed,
    }) {
      final Color fill = first
          ? p.inverse
          : (dark ? p.surfaceRaised : p.ink.withValues(alpha: 0.06));
      return ChunkyButton(
        key: key,
        label: label,
        height: height,
        depth: 0,
        radius: height / 2,
        labelSize: 16.5,
        labelSpacing: 0.2,
        fill: fill,
        ink: first ? p.onInverse : p.ink,
        edge: fill,
        onPressed: onPressed,
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (remind)
          button(
            key: const ValueKey('first-day-remind'),
            label: l.firstDayRemind,
            first: true,
            onPressed: _remind,
          )
        else if (at != null)
          SizedBox(
            height: height,
            child: _Reminded(text: l.firstDayReminded(clockTime(context, at))),
          ),
        if (remind || at != null) SizedBox(height: short ? 8 : 10),
        button(
          key: const ValueKey('first-day-challenge'),
          label: l.fiveTitle,
          first: lone,
          onPressed: _challenge,
        ),
        // With no reminder to ask, a quiet way out under the challenge, so
        // the day ends on a word rather than an empty foot.
        if (!remind && at == null)
          Padding(
            padding: EdgeInsets.only(top: short ? 2 : 4),
            child: TextButton(
              key: const ValueKey('first-day-done'),
              onPressed: _close,
              style: TextButton.styleFrom(
                foregroundColor: p.inkMuted,
                minimumSize: const Size(0, 44),
                textStyle: AppText.body(size: 15, weight: FontWeight.w600),
              ),
              child: Text(l.firstDaySeeYou),
            ),
          ),
      ],
    );
  }
}

/// The one spacing scale the page's parts are set apart on.
abstract final class _Space {
  static const double xs = 6;
  static const double s = 10;
  static const double m = 14;
  static const double xl = 28;
}

/// The foot of the words fades into the buttons where they scroll, so what
/// goes on under them is seen to go on rather than to stop at a line.
class _FadeFoot extends StatelessWidget {
  const _FadeFoot({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (r) => LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: const [Colors.white, Colors.white, Colors.transparent],
      stops: [0, 1 - (18 / r.height).clamp(0.0, 1.0), 1],
    ).createShader(r),
    child: child,
  );
}

/// The day's five as a ring, and inside it what they added to the score.
///
/// A stroke for each card, in its subject's colour (the page's ink for
/// Thinking's white on paper), in the order they were read, from the top
/// and clockwise, a small gap between each two: drawn round as one line,
/// [drawn] of the way, and closed at one. Under the strokes a faint track,
/// so the ring's shape is there before it is drawn. Once it closes, a thin
/// light passes out from it ([pulse]) and, at night, it keeps a soft glow
/// of its own colours ([glow]). Inside, the points with their sign, in the
/// app's colours ([ScoreLit]), counted up [counted] of the way, over "Astute
/// score"; with nothing added to the score, the day's cards in their place.
class _DayRing extends StatelessWidget {
  const _DayRing({
    super.key,
    required this.numbers,
    required this.size,
    required this.stroke,
    required this.drawn,
    required this.counted,
    required this.pulse,
    required this.glow,
  });

  final FirstDayNumbers numbers;
  final double size;
  final double stroke;
  final double drawn;
  final double counted;
  final double pulse;
  final double glow;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    final FirstDayNumbers n = numbers;
    final List<Color> strokes = [for (final Color c in n.colours) onPage(c, p)];
    final double inner = size - 2 * stroke;
    final TextStyle figure =
        AppText.display(
          size: size * 0.3,
          weight: FontWeight.w500,
          height: 1,
          spacing: -size * 0.008,
          color: Colors.white,
        ).copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
          // Set on the figures' own height, not the face's ascent and descent,
          // so the numeral sits in the optical middle of the ring.
          leadingDistribution: TextLeadingDistribution.even,
        );
    final TextStyle label = AppText.label(
      // Read, not glimpsed; the box round the ring's words shrinks them
      // where a long language cannot keep this.
      size: size < 150 ? 10.5 : 12,
      weight: FontWeight.w700,
      spacing: size < 150 ? 1.0 : 1.2,
      height: 1.2,
      color: p.inkMuted,
    );
    final bool points = n.points > 0;
    return SizedBox.square(
      key: const ValueKey('first-day-ring'),
      dimension: size,
      child: CustomPaint(
        painter: _RingPainter(
          colours: strokes.isEmpty ? [p.ink] : strokes,
          drawn: drawn,
          pulse: pulse,
          glow: p.isDark ? glow : 0,
          stroke: stroke,
          track: p.ink.withValues(alpha: p.isDark ? 0.09 : 0.07),
          light: p.ink,
          darkPage: p.isDark,
        ),
        // Inside the ring, shrunk rather than cut where the reader's text
        // size makes it taller than the ring.
        child: Padding(
          padding: EdgeInsets.all(stroke * 1.6),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: inner * 0.86,
              child: points
                  ? Semantics(
                      key: const ValueKey('first-day-points'),
                      container: true,
                      label:
                          '${l.scoreTitle}: ${signedNumber(context, n.points)}',
                      excludeSemantics: true,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: ScoreLit(
                              child: Text(
                                signedNumber(
                                  context,
                                  (n.points * counted).round(),
                                ),
                                key: const ValueKey('first-day-points-figure'),
                                maxLines: 1,
                                style: figure,
                              ),
                            ),
                          ),
                          SizedBox(height: size * 0.04),
                          BalancedText(
                            _caps(context, l.scoreTitle),
                            textAlign: TextAlign.center,
                            style: label,
                          ),
                        ],
                      ),
                    )
                  : Semantics(
                      key: const ValueKey('first-day-cards'),
                      container: true,
                      label:
                          '${scoreNumber(context, n.cards)} '
                          '${l.pillReadWord(n.cards)}',
                      excludeSemantics: true,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              scoreNumber(context, n.cards),
                              maxLines: 1,
                              style: figure.copyWith(color: p.ink),
                            ),
                          ),
                          SizedBox(height: size * 0.04),
                          BalancedText(
                            _caps(context, l.pillReadWord(n.cards)),
                            textAlign: TextAlign.center,
                            style: label,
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
}

/// The ring as [_DayRing] draws it.
class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.colours,
    required this.drawn,
    required this.pulse,
    required this.glow,
    required this.stroke,
    required this.track,
    required this.light,
    required this.darkPage,
  });

  final bool darkPage;
  final List<Color> colours;
  final double drawn;
  final double pulse;
  final double glow;
  final double stroke;
  final Color track;
  final Color light;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double radius = (size.shortestSide - stroke) / 2;
    final Rect circle = Rect.fromCircle(center: c, radius: radius);
    // A subtle glow inside the ring, of its own colours, once it closes:
    // light gathered in the middle rather than a flat page.
    final double inside = radius - stroke / 2;
    if (glow > 0 || drawn >= 1) {
      final double lit = math.max(glow, drawn >= 1 ? 1.0 : 0.0);
      final Color mid = Color.lerp(
        colours.first,
        colours[colours.length ~/ 2],
        0.5,
      )!;
      canvas.drawCircle(
        c,
        inside,
        Paint()
          ..shader = RadialGradient(
            colors: [
              mid.withValues(alpha: 0.0),
              mid.withValues(alpha: (darkPage ? 0.10 : 0.03) * lit),
            ],
            stops: const [0.55, 1],
          ).createShader(Rect.fromCircle(center: c, radius: inside)),
      );
    }
    // A hairline round the outside, concentric with the strokes and an even
    // step clear of them.
    canvas.drawCircle(
      c,
      radius + stroke / 2 + stroke * 0.55,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.75
        ..color = track,
    );
    canvas.drawCircle(
      c,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track,
    );
    final int n = colours.length;
    final double each = 2 * math.pi / n;
    // The gap between two strokes, measured between their round ends: the
    // caps reach stroke / 2 past each end, so this leaves an even clear gap
    // of half a stroke between every two.
    final double gap = (stroke + stroke * 0.5) / radius;
    final double span = each - gap;
    final double reached = drawn * 2 * math.pi;
    void strokes(Paint Function(Color) paintOf) {
      for (int k = 0; k < n; k++) {
        final double from = k * each + gap / 2;
        final double shown = (reached - from).clamp(0.0, span);
        if (shown <= 0) continue;
        canvas.drawArc(
          circle,
          -math.pi / 2 + from,
          shown,
          false,
          paintOf(colours[k]),
        );
      }
    }

    // At night the closed ring keeps a soft light of its own colours.
    if (glow > 0) {
      strokes(
        (colour) => Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = stroke * 1.3
          ..color = colour.withValues(alpha: 0.34 * glow)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, stroke * 0.95),
      );
    }
    strokes(
      (colour) => Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke
        ..color = colour,
    );
    // The light passing out from it as it closes.
    if (pulse > 0 && pulse < 1) {
      canvas.drawCircle(
        c,
        radius + stroke / 2 + 4 + 30 * pulse,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6 * (1 - pulse) + 0.4
          ..color = light.withValues(alpha: 0.45 * (1 - pulse)),
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.drawn != drawn ||
      old.pulse != pulse ||
      old.glow != glow ||
      old.stroke != stroke ||
      old.track != track ||
      old.light != light ||
      old.darkPage != darkPage ||
      !_same(old.colours, colours);

  static bool _same(List<Color> a, List<Color> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// The streak and the subject tomorrow opens on, side by side between two
/// hairlines: each a figure in the display face over what it is, in small
/// capitals. The streak's flame and number lit in its orange; tomorrow's
/// subject by its mark and its name in its own colour, as the shelf names
/// it ("Tomorrow: Space"). With nothing to name for tomorrow, the streak
/// alone.
class _Figures extends StatelessWidget {
  const _Figures({required this.numbers, required this.short});

  final FirstDayNumbers numbers;
  final bool short;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    final FirstDayNumbers n = numbers;
    final BorderSide rule = BorderSide(color: p.line, width: 0.5);
    // One size and one line for both values, so the streak's number and
    // tomorrow's word stand on the same baseline; the marks beside them
    // sized to the face's capitals (about 0.7 of its size).
    final double size = short ? 26 : 32;
    final TextStyle figure =
        AppText.display(
          size: size,
          weight: FontWeight.w500,
          height: 1.1,
          spacing: -0.6,
          color: p.ink,
        ).copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
          leadingDistribution: TextLeadingDistribution.even,
        );
    final double cap = MediaQuery.textScalerOf(context).scale(size * 0.74);
    final String? tomorrow = n.tomorrow;
    return Container(
      key: const ValueKey('first-day-figures'),
      padding: EdgeInsets.symmetric(vertical: short ? 12 : 18),
      decoration: BoxDecoration(
        border: Border(top: rule, bottom: rule),
      ),
      child: Stack(
        children: [
          if (tomorrow != null)
            // A hairline between the two, in the middle, inset as the
            // rules are.
            Positioned.fill(
              top: 4,
              bottom: 4,
              child: Center(child: Container(width: 0.5, color: p.line)),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Figure(
                  key: const ValueKey('first-day-streak'),
                  label: l.profileInARowLabel(n.streak),
                  semantics:
                      '${scoreNumber(context, n.streak)} '
                      '${l.profileInARowLabel(n.streak)}',
                  // The flame grows with the reader's text size, as the
                  // number beside it does.
                  child: _Lit(
                    number: scoreNumber(context, n.streak),
                    style: figure,
                    flame: cap,
                  ),
                ),
              ),
              if (tomorrow != null) ...[
                const SizedBox(width: 24.5),
                Expanded(
                  child: _Figure(
                    key: const ValueKey('first-day-tomorrow'),
                    label: l.firstDayOpensTomorrow,
                    semantics:
                        '${l.firstDayOpensTomorrow}: ${l.subjectOf(tomorrow)}',
                    child: _Subject(
                      name: tomorrow,
                      colour: onPage(
                        n.tomorrowColour ??
                            kTopics[topicKeyForName(tomorrow)]?.color ??
                            p.ink,
                        p,
                      ),
                      style: figure,
                      mark: cap * 0.9,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// A figure and what it is, centred in its half.
class _Figure extends StatelessWidget {
  const _Figure({
    super.key,
    required this.child,
    required this.label,
    required this.semantics,
  });

  final Widget child;
  final String label;
  final String semantics;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: semantics,
    excludeSemantics: true,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        FittedBox(fit: BoxFit.scaleDown, child: child),
        const SizedBox(height: 8),
        BalancedText(
          _caps(context, label),
          textAlign: TextAlign.center,
          style: AppText.label(
            size: 12,
            weight: FontWeight.w700,
            spacing: 1.3,
            height: 1.25,
            color: context.p.inkMuted,
          ),
        ),
      ],
    ),
  );
}

/// The streak's number, lit: the flame and the number in the streak's
/// orange, as the profile lights them — a shade deeper on paper, where the
/// orange itself is too pale to read at this size, and at night a soft glow
/// of it, as an ember gives off.
class _Lit extends StatelessWidget {
  const _Lit({required this.number, required this.style, required this.flame});

  final String number;
  final TextStyle style;
  final double flame;

  @override
  Widget build(BuildContext context) {
    final bool dark = context.p.isDark;
    final Color fire = dark
        ? kStreakOrange
        : Color.lerp(kStreakOrange, const Color(0xFF000000), 0.12)!;
    final List<Shadow> warmth = [
      if (dark)
        Shadow(color: kStreakOrange.withValues(alpha: 0.42), blurRadius: 18),
    ];
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.local_fire_department_rounded,
          key: const ValueKey('first-day-flame'),
          size: flame,
          color: fire,
          shadows: warmth,
        ),
        const SizedBox(width: 3),
        Text(
          number,
          maxLines: 1,
          style: style.copyWith(color: fire, shadows: warmth),
        ),
      ],
    );
  }
}

/// Tomorrow's subject: its mark and its name, in its colour.
class _Subject extends StatelessWidget {
  const _Subject({
    required this.name,
    required this.colour,
    required this.style,
    required this.mark,
  });

  final String name;
  final Color colour;
  final TextStyle style;
  final double mark;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      SubjectIcon(subject: name, size: mark, ink: colour),
      SizedBox(width: mark * 0.3),
      // The streak's own size and line, so the two share a baseline.
      Text(
        context.l10n.subjectOf(name),
        key: const ValueKey('first-day-tomorrow-name'),
        maxLines: 1,
        style: style.copyWith(color: colour),
      ),
    ],
  );
}

/// When the first reminder comes, in place of the button that asked for
/// it: a tick and the words, quiet.
class _Reminded extends StatelessWidget {
  const _Reminded({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Center(
      key: const ValueKey('first-day-reminded'),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_rounded, size: 18, color: p.ink),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppText.body(
                size: 14.5,
                weight: FontWeight.w600,
                height: 1.3,
                color: p.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The way out, in the corner where a screen like this keeps it: Apple's
/// glass on iOS 26, the app's own round button elsewhere.
class _Close extends StatelessWidget {
  const _Close({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final String label = MaterialLocalizations.of(context).closeButtonLabel;
    return GlassRound(
      symbol: GlassRound.close,
      label: label,
      onPressed: onTap,
      size: 44,
      iconSize: 15,
      fallback: Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          key: const ValueKey('first-day-close'),
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox.square(
            dimension: 44,
            child: Center(
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  // Filled, no ring: the page's ink let down over it.
                  color: p.ink.withValues(alpha: p.isDark ? 0.12 : 0.07),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.close_rounded, size: 18, color: p.inkMuted),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
