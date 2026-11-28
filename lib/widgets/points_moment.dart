/// The day's points, told as its shelf lands, on every day after the first
/// (`points.moment`): the first has its celebration (lib/widgets/
/// first_day.dart), and the days after it used to end on the shelf with
/// nothing that said what the day had earned.
///
/// Small, and in the way of nothing. Once the shelf has landed, a dark
/// capsule slides down over the shelf's own head, the day's name and the
/// line under it, as a phone's banner comes down over the top of a screen,
/// covering them whole rather than cutting into them: the streak's flame
/// and its number in the streak's orange, and what the day's answers added
/// to the Astute score, counting up, in the three colours the first day's
/// ring paints it in (ScoreLit). Confetti cut from the colours of the day's
/// five bursts inside it once, behind its numbers, out to its two ends,
/// where it turns over and fades (lib/widgets/confetti.dart): none of it
/// falls over the shelf, whose cards and lines are all words. The capsule
/// slides back up, and the whole of it is gone in about two seconds. One
/// light tap as the confetti bursts.
///
/// It is never a screen of its own: it is drawn in Today's own page, over
/// the shelf, and takes no touch, so the shelf can be swiped through it.
/// Nothing waits for it and nothing is put off by it — the level reached,
/// the first week's and month's pages, the week's streak, the share of the
/// day and the shell's own asks (the reminder, the account, the place, the
/// widget, the store's rating) rise when they always rose. Anything that
/// rises over Today covers it, and it lets go at once rather than showing
/// through or carrying on when Today is back: it stays small under the
/// evening's moments, and never takes one from them.
///
/// Once a day, only on the evening the day is finished on this phone, in
/// this sitting (TodayScreen), never on opening the app onto a finished
/// day, and never from under another screen or from a tab the reader has
/// left. For a reader who asked for less motion nothing moves: the capsule
/// is there at once with the confetti lying still at its two ends, clear of
/// its numbers, and both are gone together, as long after.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../data/pills_repository.dart' show dateKey, kPillsPerDay;
import '../explore/blocks/core/your_day_block.dart' show kStreakOrange;
import '../l10n/l10n.dart';
import '../measure/screens.dart' show ScreenPresence;
import '../models/pill.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'confetti.dart';
import 'first_day.dart' show ScoreLit, isFirstDayDone;
import 'skill_score.dart' show scoreBookOf, scoreNumber, signedNumber;

/// The day the points were last told, for each reader's state: once a day,
/// whichever Today finished it.
final Expando<String> _toldOn = Expando<String>('points told on');

/// Whether the day just finished here is one whose points its shelf tells
/// as it lands: a day after the first, with the switch on, and not told
/// already today.
bool pointsMomentDue(AppState app) =>
    app.pointsMomentOn &&
    !isFirstDayDone(app) &&
    _toldOn[app] != dateKey(app.today);

/// What the moment tells: the day's points, the streak, and the colours of
/// the day's five, read as the shelf lands; and kept as told for the day.
@immutable
class PointsTold {
  const PointsTold({
    required this.points,
    required this.streak,
    required this.colours,
    required this.seed,
  });

  /// The reader's day, as it stands with the five read, noted as told: it
  /// is not told again today.
  factory PointsTold.of(AppState app, Palette p) {
    _toldOn[app] = dateKey(app.today);
    return PointsTold(
      points: math.max(0, scoreBookOf(app).overall.today),
      streak: math.max(1, app.liveStreak),
      colours: {
        for (final Pill pill in app.todaysDeck.take(kPillsPerDay))
          onPage(pill.color, p),
      }.toList(),
      seed: dateKey(app.today).hashCode,
    );
  }

  /// A fourth day as the developer tools' preview shows it.
  static const PointsTold sample = PointsTold(
    points: 23,
    streak: 4,
    colours: [
      Color(0xFF00A6FF),
      Color(0xFF00D451),
      Color(0xFFF2F1EC),
      Color(0xFFFF2D5F),
      Color(0xFF9B5CFF),
    ],
    seed: 4,
  );

  /// What today's answers added to the Astute score; never under nothing.
  final int points;

  /// The days in a row, today's included.
  final int streak;

  /// The colours the confetti is cut from: each subject of the five once.
  final List<Color> colours;

  /// Where the confetti's throw is drawn from, so a day's is its own.
  final int seed;
}

/// The theme the capsule is drawn in, whatever the app's: dark, as the
/// phone's island is.
final ThemeData _night = buildAstutoTheme(Brightness.dark);

/// The moment itself, filling the shelf it is drawn over.
class PointsMoment extends StatefulWidget {
  const PointsMoment({super.key, required this.told, required this.onDone});

  final PointsTold told;

  /// Called once it has gone, whether it ran its course or let go.
  final VoidCallback onDone;

  /// How long it lasts: a beat for the shelf to land, then about two
  /// seconds from the capsule coming down to the last of the confetti gone.
  static const Duration length = Duration(milliseconds: 2400);

  /// Where the capsule sits: over the shelf's own head, the day's name and
  /// the line under it, which it covers whole while it is there rather
  /// than cutting into them, as a phone's banner covers the top of a
  /// screen; its height and its margin at each side.
  static const double top = 2;
  static const double height = 60;
  static const double side = 12;

  /// The moment with a sample day's numbers, over whatever is in front,
  /// from the developer tools: only looked at, and gone on its own.
  static Future<void> preview(BuildContext context) =>
      Navigator.of(context, rootNavigator: true).push(
        PageRouteBuilder<void>(
          opaque: false,
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (context, _, _) => SafeArea(
            minimum: const EdgeInsets.only(top: 12),
            child: PointsMoment(
              key: const ValueKey('points-moment-preview'),
              told: PointsTold.sample,
              onDone: () => Navigator.of(context).maybePop(),
            ),
          ),
        ),
      );

  @override
  State<PointsMoment> createState() => _PointsMomentState();
}

/// When each part of the moment happens, in seconds.
abstract final class _Beat {
  static double _at(double seconds) =>
      seconds * 1000 / PointsMoment.length.inMilliseconds;

  /// The capsule coming down once the shelf has landed (the shelf takes
  /// 420 milliseconds to come up), and going back up.
  static final Interval come = Interval(
    _at(0.28),
    _at(0.6),
    curve: Curves.easeOutCubic,
  );
  static final Interval go = Interval(
    _at(1.85),
    _at(2.15),
    curve: Curves.easeInCubic,
  );

  /// The points counting up once it is open.
  static final Interval count = Interval(
    _at(0.4),
    _at(0.98),
    curve: Curves.easeOutCubic,
  );

  /// When the confetti is thrown, and the phone taps.
  static const double burst = 0.42;
  static final double tap = _at(burst);

  /// Seconds since the confetti was thrown at [t].
  static double sinceBurst(double t) =>
      t * PointsMoment.length.inMilliseconds / 1000 - burst;
}

class _PointsMomentState extends State<PointsMoment>
    with TickerProviderStateMixin {
  /// The clock, which keeps its length for a reader who asked for less
  /// motion (the moment is still then, and still lasts its two seconds).
  late final AnimationController _take = AnimationController(
    vsync: this,
    duration: PointsMoment.length,
    animationBehavior: AnimationBehavior.preserve,
  );

  /// Letting go: quickly gone, once something rises over Today.
  late final AnimationController _away = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 160),
  );

  bool _started = false;
  bool _still = false;
  bool _done = false;
  bool _leaving = false;
  bool _tapped = false;

  /// The presence of the screen the shelf is on, listened to while the
  /// moment is up: a tab left, or a screen pushed over it, and it lets go.
  ScreenPresence? _presence;

  /// The inside of the capsule, which the confetti is painted in, and its
  /// words: the confetti is thrown from their edges, measured once they are
  /// laid out.
  final GlobalKey _space = GlobalKey();
  final GlobalKey _words = GlobalKey();

  /// The confetti, in the capsule's own space; none until the capsule has
  /// been laid out, well before it bursts.
  List<ConfettiPiece> _confetti = const [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _still = MediaQuery.disableAnimationsOf(context);
      // Nothing moves for a reader who asked for less motion: the clock
      // runs all the same, to say when it is gone, and the tap comes as
      // the capsule is there.
      _take
        ..addListener(_watch)
        ..forward().whenComplete(_finish);
      _presence = ScreenPresence.maybeOf(context);
      _presence?.addListener(_heard);
      WidgetsBinding.instance.addPostFrameCallback((_) => _cut());
    }
    // Something risen over Today: never under it, never after it.
    if (!(ModalRoute.isCurrentOf(context) ?? true)) _letGo();
  }

  /// One light tap, as the confetti is thrown.
  void _watch() {
    if (_tapped || _take.value < _Beat.tap) return;
    _tapped = true;
    HapticFeedback.lightImpact();
  }

  void _heard() {
    if (!(_presence?.showing ?? true)) _letGo();
  }

  /// Gone quickly, as whatever covers Today rises: never showing through
  /// it, never carrying on once Today is back.
  void _letGo() {
    if (_leaving || _done) return;
    _leaving = true;
    _take.stop();
    if (_still || !mounted) {
      _finish();
      return;
    }
    _away.forward().whenComplete(_finish);
  }

  /// Gone: said to the shelf at once, or after the frame when this is the
  /// one being built — as something rises over it.
  void _finish() {
    if (_done) return;
    _done = true;
    _presence?.removeListener(_heard);
    void said() {
      if (mounted) widget.onDone();
    }

    final SchedulerBinding frames = SchedulerBinding.instance;
    if (frames.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      frames.addPostFrameCallback((_) => said());
    } else {
      said();
    }
  }

  @override
  void dispose() {
    _presence?.removeListener(_heard);
    _take.dispose();
    _away.dispose();
    super.dispose();
  }

  /// The confetti, cut for the capsule as it is laid out: thrown outward
  /// from the two edges of its words, or, with less motion, lying still at
  /// its two ends, clear of them.
  void _cut() {
    if (!mounted) return;
    final RenderBox? space =
        _space.currentContext?.findRenderObject() as RenderBox?;
    final RenderBox? words =
        _words.currentContext?.findRenderObject() as RenderBox?;
    if (space == null || words == null) return;
    if (!space.hasSize || !words.hasSize) return;
    final Rect clear = Rect.fromPoints(
      words.localToGlobal(Offset.zero, ancestor: space),
      words.localToGlobal(words.size.bottomRight(Offset.zero), ancestor: space),
    ).inflate(6);
    final Rect inside = Offset.zero & space.size;
    // Thinking's white is the capsule's own on its dark, whatever the page.
    final List<Color> colours = widget.told.colours.isEmpty
        ? [Colors.white]
        : widget.told.colours;
    setState(() {
      _confetti = _still
          ? ConfettiBurst.stillAtEnds(
              box: inside,
              clear: clear,
              colours: colours,
              seed: widget.told.seed,
            )
          : ConfettiBurst.withinBox(
              box: inside,
              clear: clear,
              colours: colours,
              seed: widget.told.seed,
            );
    });
  }

  @override
  Widget build(BuildContext context) {
    // Nothing of it past the shelf's own top, where the status bar is.
    return IgnorePointer(
      child: ClipRect(
        child: AnimatedBuilder(
          animation: Listenable.merge([_take, _away]),
          builder: (context, _) {
            final double t = _take.value;
            final double come = _still ? 1 : _Beat.come.transform(t);
            final double go = _still ? 0 : _Beat.go.transform(t);
            // In from over the top of the shelf and back up out of it,
            // as a phone's banner comes and goes: whole all the while,
            // it covers the head under it and never shows it through.
            const double above = PointsMoment.top + PointsMoment.height + 16;
            final double dy = -above * (1 - come) - above * go;
            return Stack(
              key: const ValueKey('points-moment'),
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: PointsMoment.top,
                  left: PointsMoment.side,
                  right: PointsMoment.side,
                  height: PointsMoment.height,
                  child: Transform.translate(
                    offset: Offset(0, dy),
                    child: Opacity(
                      opacity: 1 - _away.value,
                      child: _Capsule(
                        space: _space,
                        words: _words,
                        told: widget.told,
                        counted: _still ? 1 : _Beat.count.transform(t),
                        confetti: ConfettiPainter(
                          pieces: _confetti,
                          t: _Beat.sinceBurst(t),
                          still: _still,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The capsule: the streak's flame and number over "days in a row", and
/// the points over "Astute score", side by side, on the dark of the phone's
/// island, as wide as the shelf's head it covers, with the day's confetti
/// inside it, behind them. With nothing added to the score, the streak
/// alone.
class _Capsule extends StatelessWidget {
  const _Capsule({
    required this.space,
    required this.words,
    required this.told,
    required this.counted,
    required this.confetti,
  });

  /// The keys its inside and its words are laid out under, for the
  /// confetti to be thrown in the one and keep clear of the other.
  final GlobalKey space;
  final GlobalKey words;

  final PointsTold told;

  /// How far the points have counted up, 0 to 1.
  final double counted;

  /// The confetti as it is now, drawn inside the capsule, under its words.
  final ConfettiPainter confetti;

  @override
  Widget build(BuildContext context) {
    final bool paper = !context.p.isDark;
    final l = context.l10n;
    final PointsTold n = told;
    return Theme(
      data: _night,
      child: Builder(
        builder: (context) {
          final Palette p = context.p;
          final TextStyle figure = AppText.display(
            size: 22,
            weight: FontWeight.w500,
            height: 1,
            spacing: -0.4,
            color: Colors.white,
          ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
          final TextStyle label = AppText.label(
            size: 8.5,
            weight: FontWeight.w700,
            spacing: 1.3,
            height: 1.2,
            color: p.inkMuted,
          );
          Widget part({
            required Key key,
            required Widget number,
            required String what,
          }) => Column(
            key: key,
            mainAxisSize: MainAxisSize.min,
            children: [
              number,
              const SizedBox(height: 4),
              Text(_caps(context, what), maxLines: 1, style: label),
            ],
          );
          final Widget streak = part(
            key: const ValueKey('points-moment-streak'),
            what: l.profileInARowLabel(n.streak),
            number: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.local_fire_department_rounded,
                  size: 19,
                  color: kStreakOrange,
                  shadows: [
                    Shadow(
                      color: kStreakOrange.withValues(alpha: 0.45),
                      blurRadius: 12,
                    ),
                  ],
                ),
                const SizedBox(width: 2),
                Text(
                  scoreNumber(context, n.streak),
                  maxLines: 1,
                  style: figure.copyWith(color: kStreakOrange),
                ),
              ],
            ),
          );
          final Widget? points = n.points <= 0
              ? null
              : part(
                  key: const ValueKey('points-moment-points'),
                  what: l.scoreTitle,
                  // The room of the number it counts up to, kept from the
                  // start: the count never moves the streak beside it.
                  number: ScoreLit(
                    child: Stack(
                      alignment: Alignment.centerRight,
                      children: [
                        ExcludeSemantics(
                          child: Opacity(
                            opacity: 0,
                            child: Text(
                              signedNumber(context, n.points),
                              maxLines: 1,
                              style: figure,
                            ),
                          ),
                        ),
                        Text(
                          signedNumber(context, (n.points * counted).round()),
                          key: const ValueKey('points-moment-figure'),
                          maxLines: 1,
                          style: figure,
                        ),
                      ],
                    ),
                  ),
                );
          return Semantics(
            container: true,
            liveRegion: true,
            label: [
              if (n.points > 0)
                '${l.scoreTitle}: ${signedNumber(context, n.points)}',
              '${scoreNumber(context, n.streak)} '
                  '${l.profileInARowLabel(n.streak)}',
            ].join('. '),
            excludeSemantics: true,
            child: Container(
              key: const ValueKey('points-moment-capsule'),
              decoration: BoxDecoration(
                color: const Color(0xFF0E0E11),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: paper ? 0.22 : 0.55),
                    blurRadius: 26,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              // The confetti inside, never past the capsule's own edge, and
              // the words over it.
              child: ClipRRect(
                borderRadius: BorderRadius.circular(23),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    SizedBox.expand(
                      key: space,
                      child: CustomPaint(
                        key: const ValueKey('points-moment-confetti'),
                        painter: confetti,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            key: words,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              streak,
                              if (points != null) ...[
                                const SizedBox(width: 26),
                                Container(
                                  width: 1,
                                  height: 30,
                                  color: Colors.white.withValues(alpha: 0.12),
                                ),
                                const SizedBox(width: 26),
                                points,
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Capitals, with Turkish's dotted capital I.
String _caps(BuildContext context, String text) =>
    Localizations.localeOf(context).languageCode == 'tr'
    ? text.replaceAll('i', 'İ').toUpperCase()
    : text.toUpperCase();
