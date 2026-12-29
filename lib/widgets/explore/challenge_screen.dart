/// A challenge on a screen of its own, opened from its tile among Explore's
/// challenges: the tile's panel grows into the app's own page
/// (challengeFlight), and the challenge is taken there in three moments,
/// each the whole screen, set as a page is: one composition the height of
/// the phone, the way out in the screen's corner inside the safe area and
/// the head one line level with it — never a card floating in the screen
/// with the cross outside it and a band of nothing (the owner's iPhone,
/// November 2026).
///
/// - What it is: its mark, the skill it trains, the name, a sentence or two
///   on what it measures and why that matters, the reader's own figures,
///   and Begin.
/// - The round: a running head — the mark, the name, how far along — and a
///   fine rule under it, then the challenge itself, content first, with
///   precise controls; each answer told by a calm colour and a short
///   phrase.
/// - How it went: a short report — the score, the figures (accuracy, the
///   time where it counts, the best), a measured line reading them,
///   "personal best" in words where it is one, the cards again, the next
///   challenge, and another round or when the next comes, and the score to
///   send.
///
/// The screen is the same for every challenge ([ChallengeScreen]); what is
/// taken on it is the challenge's own ([ChallengeGame]), kept and counted
/// as on its shelf: opened again the same day, the screen opens on how it
/// went, or where the reader left off.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../books/dock_foot.dart' show DockFootless;
import '../../books/player_room.dart';
import '../../l10n/l10n.dart';
import '../../models/pill.dart' show Pill;
import '../../remote/knobs.dart';
import '../../theme.dart';
import '../leaving.dart';
import 'challenge_kit.dart';
import 'challenge_marks.dart';
import 'challenges.dart';
import 'game_art.dart';
import 'game_scenes.dart' show kVividChallenges;
import 'game_feel.dart';
import 'parts.dart' show upper, winColor;

/// The three moments of a challenge's screen.
enum GameMoment { intro, play, result }

/// What a challenge's round is given to be played with: the screen it is
/// on, the way to the end, and a voice.
@immutable
class GameKit {
  const GameKit({
    required this.id,
    required this.look,
    required this.room,
    required this.palette,
    required this.calm,
    required this.finish,
    required this.say,
    this.ticking,
    this.markTime,
  });

  /// The game's keys' prefix.
  final String id;
  final ChallengeLook look;
  final ChallengeRoom room;

  /// The app's palette, which the screen is on.
  final Palette palette;

  /// Whether the reader asked for less motion.
  final bool calm;

  /// Ends the round, after a beat for the last answer to land.
  final void Function({Duration after}) finish;

  /// Says a verdict to a screen reader.
  final ValueChanged<String> say;

  /// What moves the mark's hand while the round is played, and where it
  /// stands.
  final Listenable? ticking;
  final double Function()? markTime;

  /// The words' ink, and the page.
  Color get ink => palette.ink;
  Color get ground => palette.surface;

  /// The challenge's tone, on this page.
  Color get accent => look.tone.on(palette);

  /// [ms], or nothing for a reader who asked for less motion.
  Duration motion(int ms) => calm ? Duration.zero : Duration(milliseconds: ms);
}

/// How a round went, as its last moment shows it.
@immutable
class GameOutcome {
  const GameOutcome({
    required this.score,
    required this.label,
    required this.line,
    this.of,
    this.best,
    this.figures = const [],
    this.board,
    this.reviewTitle,
    this.review = const [],
  });

  /// The score, large: "6", "+40".
  final String score;

  /// What it is out of, smaller beside it: "8". None where it is out of
  /// nothing.
  final String? of;

  /// The score as a screen reader says it.
  final String label;

  /// The reading of it, in a measured line.
  final String line;

  /// "Personal best", where the round set one.
  final String? best;

  /// The round's figures: the accuracy, the time where it counts, the best.
  final List<ChallengeFigure> figures;

  /// The round at a glance.
  final Widget? board;

  /// The cards again, under their heading.
  final String? reviewTitle;
  final List<GameReviewItem> review;
}

/// A challenge, as its screen plays it: what it says before, the round,
/// and how it went. It tells the screen when anything changes.
abstract class ChallengeGame extends ChangeNotifier {
  /// The prefix of its keys: `sixty`, whose Begin is `sixty-play`.
  String get id;

  /// Whether the day's round is over: the screen opens on how it went.
  bool get over;

  /// What it measures and why it matters, or how it is taken: a sentence
  /// or two.
  String rules(AppLocalizations l);

  /// What the first moment says under the rules — how the challenge counts
  /// — with its mark, or nothing.
  (IconData, String)? note(AppLocalizations l) => null;

  /// The reader's own figures, shown before the round: the best.
  List<ChallengeFigure> figures(AppLocalizations l) => const [];

  /// The day's round, a turn to a row — the cards each turn is played
  /// with — as the first moment lists it under Today.
  List<List<Pill>> get today => const [];

  /// Each turn's verdict, where the round is under way: right, wrong, or
  /// not yet.
  List<bool?> get todayMarks => const [];

  /// The first moment's button: Begin, or Continue on a round begun.
  String playLabel(AppLocalizations l) => l.gamePlay;

  /// Whether the first moment is a compact card on the page, its start
  /// where the round's answers will stand, rather than a takeover on the
  /// game's colour with a 3-2-1.
  bool get compactIntro => false;

  /// Given once the screen is up, for a challenge that keeps time.
  void attach(TickerProvider vsync) {}

  /// Begin was pressed: the round begins, or goes on.
  void start();

  /// The round's moment is in front of the reader, [calm] where they asked
  /// for less motion: for a challenge whose clock starts with it.
  void started({required bool calm}) {}

  /// The round.
  Widget play(BuildContext context, GameKit kit);

  /// How it went.
  GameOutcome outcome(BuildContext context, GameKit kit);

  /// Where the mark's hand stands in [moment]: Sixty seconds' time.
  double markTime(GameMoment moment) => 0.25;

  /// What moves the mark's hand while the round is played.
  Listenable? get ticking => null;

  /// Whether another round can be taken today. A challenge whose answers
  /// are the cards' own is taken once a day.
  bool get replays => false;

  /// Sends the score on.
  Future<void> share(BuildContext context);

  /// The screen is going while the round is played.
  void leave() {}
}

/// A challenge, taken on the whole screen.
class ChallengeScreen extends StatefulWidget {
  const ChallengeScreen({
    super.key,
    required this.game,
    required this.look,
    required this.heroTag,
    this.next,
    this.onNext,
  });

  /// What is taken. The screen keeps it for as long as it is open, and
  /// lets it go after.
  final ChallengeGame game;

  /// The tile's words, tone and mark.
  final ChallengeLook look;

  /// The tile it grew out of, and goes back into.
  final Object heroTag;

  /// The challenge after this one, offered at the end.
  final ChallengeLook? next;
  final VoidCallback? onNext;

  /// The report's card in the challenge's own colour (1) or the quiet grey
  /// panel it was (0). The owner asked for the end of a game to be
  /// colourful (20 December 2026); the document can take it back.
  static const RemoteNumber kEndColour = RemoteNumber(
    'game.endColour',
    fallback: 1,
    min: 0,
    max: 1,
  );

  /// The share of the round got right, in hundredths, from which the end
  /// throws confetti; 101 never does.
  static const RemoteNumber kConfettiFrom = RemoteNumber(
    'game.confettiFrom',
    fallback: 60,
    min: 0,
    max: 101,
  );

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends State<ChallengeScreen>
    with TickerProviderStateMixin {
  ChallengeGame get _game => widget.game;
  String get _id => _game.id;

  late GameMoment _moment;

  /// Whether the 3-2-1 is on the screen, between Begin and the round.
  bool _counting = false;

  /// The route's own animation: the words come once the page has grown,
  /// and go before it shrinks back.
  Animation<double>? _route;
  bool _up = false;
  bool _going = false;

  /// Whether the round's clock is still to be started, once the screen is up.
  bool _startPending = false;

  @override
  void initState() {
    super.initState();
    // The small player steps aside while a game is on screen: its bar
    // would cover the game's button at the foot ([BookPlayerRoom]).
    BookPlayerRoom.cardsOpened();
    _game.attach(this);
    // No intro: the round is under way the moment the screen opens; its
    // clock waits until the screen is up.
    if (_game.over) {
      _moment = GameMoment.result;
    } else {
      _game.start();
      _moment = GameMoment.play;
      _startPending = true;
    }
    _game.addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Animation<double>? animation = ModalRoute.of(context)?.animation;
    if (animation != _route) {
      _route?.removeStatusListener(_routed);
      _route = animation;
      animation?.addStatusListener(_routed);
    }
    if (animation == null || animation.isCompleted) _arrive();
  }

  void _routed(AnimationStatus status) {
    if (!mounted) return;
    if (status == AnimationStatus.completed) {
      _arrive();
    } else if (status == AnimationStatus.reverse && !_going) {
      setState(() => _going = true);
    }
  }

  void _arrive() {
    if (_up) return;
    if (ModalRoute.of(context)?.offstage ?? false) return;
    setState(() => _up = true);
    if (_startPending) {
      _startPending = false;
      _game.started(calm: _calm);
    }
  }

  @override
  void dispose() {
    _route?.removeStatusListener(_routed);
    _game.removeListener(_changed);
    _game.dispose();
    super.dispose();
  }

  bool get _calm => MediaQuery.disableAnimationsOf(context);

  void _goTo(GameMoment moment) => setState(() => _moment = moment);

  /// Begin: the 3-2-1, then the round; at once with motion reduced.
  void _begin() {
    _play();
  }

  void _play() {
    _counting = false;
    _game.start();
    _goTo(GameMoment.play);
    _game.started(calm: _calm);
  }

  Future<void> _finish({Duration after = Duration.zero}) async {
    if (after > Duration.zero && !_calm) {
      await Future<void>.delayed(after);
    }
    if (!mounted || _moment == GameMoment.result) return;
    _goTo(GameMoment.result);
  }

  void _close() {
    if (_moment == GameMoment.play) _game.leave();
    Navigator.of(context).maybePop();
  }

  GameKit _kit(ChallengeRoom room, Palette palette) => GameKit(
    id: _id,
    look: widget.look,
    room: room,
    palette: palette,
    calm: _calm,
    finish: ({Duration after = Duration.zero}) => _finish(after: after),
    say: (message) => announceGame(context, message),
    ticking: _game.ticking,
    markTime: () => _game.markTime(_moment),
  );

  Duration _motion(int ms) =>
      _calm ? Duration.zero : Duration(milliseconds: ms);

  @override
  Widget build(BuildContext context) => Leaving(
    onGone: _left,
    child: DockFootless(child: Builder(builder: _built)),
  );

  /// Off the screen, however the reader went: a swipe back keeps the game
  /// where it was, as the cross does ([_close]).
  void _left() {
    if (mounted && _moment == GameMoment.play) _game.leave();
    BookPlayerRoom.cardsClosed();
  }

  Widget _built(BuildContext context) {
    final MediaQueryData m = MediaQuery.of(context);
    final ChallengeRoom room = ChallengeRoom(m.size, m.padding);
    final Palette p = context.p;
    final Animation<double> route =
        ModalRoute.of(context)?.animation ?? kAlwaysCompleteAnimation;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: p.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            // What the tile opened over, dimmed as the page grows.
            Positioned.fill(
              child: IgnorePointer(
                child: FadeTransition(
                  opacity: route,
                  child: const ColoredBox(color: Color(0x52000000)),
                ),
              ),
            ),
            Positioned.fill(
              child: Hero(
                tag: widget.heroTag,
                createRectTween: challengeRectTween,
                flightShuttleBuilder: challengeFlight,
                child: ChallengeGround(
                  key: ValueKey('$_id-ground'),
                  colour: widget.look.tone.page(p),
                ),
              ),
            ),
            // What it is, on the game's own bold colour.
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity:
                      _moment == GameMoment.intro &&
                          _up &&
                          !_going &&
                          !_game.compactIntro
                      ? 1
                      : 0,
                  duration: _motion(260),
                  child: ColoredBox(color: widget.look.tone.vivid),
                ),
              ),
            ),
            Positioned.fill(
              child: Visibility(
                visible: !_going,
                maintainState: true,
                // The words come in once the page has grown, rising a
                // little into place.
                child: AnimatedOpacity(
                  opacity: _up ? 1 : 0,
                  duration: _motion(200),
                  curve: Curves.easeOut,
                  child: AnimatedSlide(
                    offset: _up ? Offset.zero : const Offset(0, 0.01),
                    duration: _motion(220),
                    curve: Curves.easeOutCubic,
                    child: IgnorePointer(
                      ignoring: !_up,
                      child: ChallengeToneScope(
                        tone: widget.look.tone,
                        child: _moments(context, room, p),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // The way out comes with the words, once the screen is up.
            Positioned(
              top: room.top + 2,
              right: 12,
              child: Visibility(
                visible: !_going,
                child: AnimatedOpacity(
                  opacity: _up ? 1 : 0,
                  duration: _motion(200),
                  child: IgnorePointer(
                    ignoring: !_up,
                    child: GameClose(id: _id, onTap: _close),
                  ),
                ),
              ),
            ),
            if (_counting)
              Positioned.fill(
                child: GameCountdown(
                  key: ValueKey('$_id-countdown'),
                  colour: widget.look.tone.vivid,
                  ink: widget.look.tone.ink,
                  onDone: () {
                    if (mounted) _play();
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _moments(BuildContext context, ChallengeRoom room, Palette p) {
    final GameKit kit = _kit(room, p);
    final Widget shown = switch (_moment) {
      GameMoment.intro => _intro(context, room, p),
      // The verdict is told where the answer was given — on the button,
      // on the card — never by washing the whole screen in a colour.
      GameMoment.play => _game.play(context, kit),
      GameMoment.result => _result(context, kit),
    };
    return AnimatedSwitcher(
      duration: _motion(320),
      // The moment going is gone quickly, so the two never read as one.
      reverseDuration: _motion(200),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeOut,
      layoutBuilder: (current, previous) =>
          Stack(fit: StackFit.expand, children: [...previous, ?current]),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.012),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: KeyedSubtree(
        key: ValueKey('$_id-moment-${_moment.name}'),
        child: shown,
      ),
    );
  }

  // ── What it is ────────────────────────────────────────────────────────

  /// The first moment as a card on the page: the mark, the name and its
  /// promise, the best beside, and the start where the answers will be.
  Widget _compactIntro(BuildContext context, ChallengeRoom room, Palette p) {
    final l = context.l10n;
    final ChallengeLook look = widget.look;
    final ChallengeTone tone = look.tone;
    final List<ChallengeFigure> figures = _game.figures(l);
    final ChallengeFigure? best = figures.isNotEmpty
        ? figures.first
        : look.figure;
    final TextScaler scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: 1.3);
    return Padding(
      padding: EdgeInsets.only(bottom: room.foot),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChallengeRunningHead(id: _id, room: room, skill: look.skill),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  key: ValueKey('$_id-intro-card'),
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                  decoration: BoxDecoration(
                    color: p.isDark
                        ? Color.alphaBlend(
                            tone.vivid.withValues(alpha: 0.10),
                            p.surface,
                          )
                        : Color.alphaBlend(
                            tone.vivid.withValues(alpha: 0.12),
                            p.surface,
                          ),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    children: [
                      LiveGameEmblem(
                        key: ValueKey('$_id-emblem'),
                        mark: look.mark,
                        vivid: tone.vivid,
                        size: 112,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        look.title,
                        key: ValueKey('$_id-title'),
                        textAlign: TextAlign.center,
                        textScaler: scaler,
                        style: AppText.display(
                          size: 32,
                          weight: FontWeight.w700,
                          height: 1.05,
                          spacing: -0.6,
                          color: p.ink,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        look.line,
                        textAlign: TextAlign.center,
                        textScaler: scaler,
                        style: AppText.body(
                          size: 16,
                          weight: FontWeight.w500,
                          height: 1.35,
                          color: p.ink.withValues(alpha: 0.66),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        key: ValueKey('$_id-best-row'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: p.ink.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text.rich(
                          TextSpan(
                            children: best == null
                                ? [TextSpan(text: l.gameNoBest)]
                                : [
                                    TextSpan(text: '${best.label}  '),
                                    TextSpan(
                                      text: best.value,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: p.ink,
                                      ),
                                    ),
                                  ],
                          ),
                          textScaler: scaler,
                          style:
                              AppText.body(
                                size: 14,
                                weight: FontWeight.w600,
                                height: 1.2,
                                color: p.ink.withValues(alpha: 0.7),
                              ).copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GameButton.primary(
              key: ValueKey('$_id-play'),
              label: _game.playLabel(l),
              height: 64,
              onTap: _begin,
            ),
          ),
        ],
      ),
    );
  }

  Widget _intro(BuildContext context, ChallengeRoom room, Palette p) {
    if (_game.compactIntro) return _compactIntro(context, room, p);
    final l = context.l10n;
    final ChallengeLook look = widget.look;
    final ChallengeTone tone = look.tone;
    final Color ink = tone.ink;
    final List<ChallengeFigure> figures = _game.figures(l);
    final ChallengeFigure? best = figures.isNotEmpty
        ? figures.first
        : look.figure;
    final TextScaler scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: 1.3);
    final List<(IconData, String)> steps = gameSteps(look.mark, l);
    // One thing to do on the screen, on the game's own colour: its
    // emblem large and alive, the name, its promise, what you will do in
    // three rows, your best, and Begin — big, thick and raised.
    return Padding(
      padding: EdgeInsets.fromLTRB(24, room.top, 24, room.foot),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: room.head - room.top,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                upper(context, look.skill),
                key: ValueKey('$_id-skill'),
                textScaler: scaler,
                style: AppText.label(
                  size: 12,
                  weight: FontWeight.w800,
                  spacing: 1.6,
                  color: ink.withValues(alpha: 0.72),
                ),
              ),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                // The emblem takes what the words leave, up to a size;
                // where even the least of it does not fit, the page scrolls.
                final double words = 330 * scaler.scale(1);
                final double art = (box.maxHeight - words).clamp(72.0, 270.0);
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                          const Spacer(),
                          SizedBox.square(
                            dimension: art,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                if (kVividChallenges.value != 1)
                                  Container(
                                  width: art * 0.98,
                                  height: art * 0.98,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: RadialGradient(
                                      colors: [
                                        Colors.white.withValues(alpha: 0.45),
                                        Colors.white.withValues(alpha: 0),
                                      ],
                                    ),
                                  ),
                                ),
                                LiveGameEmblem(
                                  key: ValueKey('$_id-emblem'),
                                  mark: look.mark,
                                  vivid: tone.vivid,
                                  size: art * 0.82,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            look.title,
                            key: ValueKey('$_id-title'),
                            textAlign: TextAlign.center,
                            textScaler: scaler,
                            style: AppText.display(
                              size: 40,
                              weight: FontWeight.w700,
                              height: 1.05,
                              spacing: -1,
                              color: ink,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            look.line,
                            textAlign: TextAlign.center,
                            textScaler: scaler,
                            style: AppText.body(
                              size: 17,
                              weight: FontWeight.w600,
                              height: 1.3,
                              color: ink.withValues(alpha: 0.78),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                            decoration: BoxDecoration(
                              color: ink.withValues(alpha: 0.09),
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Column(
                              children: [
                                for (final (IconData icon, String text)
                                    in steps)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 36,
                                          height: 36,
                                          decoration: BoxDecoration(
                                            color: ink,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            icon,
                                            size: 19,
                                            color: tone.vivid,
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Text(
                                            text,
                                            textScaler: scaler,
                                            style: AppText.body(
                                              size: 16,
                                              weight: FontWeight.w700,
                                              height: 1.25,
                                              color: ink,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            key: ValueKey('$_id-best-row'),
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.emoji_events_rounded,
                                size: 20,
                                color: ink.withValues(alpha: 0.8),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text.rich(
                                  TextSpan(
                                    children: best == null
                                        ? [TextSpan(text: l.gameNoBest)]
                                        : [
                                            TextSpan(text: '${best.label}  '),
                                            TextSpan(
                                              text: best.value,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                          ],
                                  ),
                                  textScaler: scaler,
                                  style:
                                      AppText.body(
                                        size: 15,
                                        weight: FontWeight.w700,
                                        height: 1.2,
                                        color: ink.withValues(alpha: 0.85),
                                      ).copyWith(
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          GameBigButton(
            key: ValueKey('$_id-play'),
            label: _game.playLabel(l),
            colour: ink,
            ink: tone.vivid,
            icon: Icons.arrow_forward_rounded,
            onTap: _begin,
          ),
        ],
      ),
    );
  }

  // ── How it went ───────────────────────────────────────────────────────

  Widget _result(BuildContext context, GameKit kit) {
    final l = context.l10n;
    final ChallengeRoom room = kit.room;
    final GameOutcome out = _game.outcome(context, kit);
    final ChallengeLook? next = widget.next;
    final String? of = out.of;
    final String? best = out.best;
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    // The score, large, on the page itself under the head: the skill it
    // counts over it, how it went beside it where the round set a best,
    // and the reading, the figures and the round at a glance under it.
    final ChallengeTone tone = widget.look.tone;
    // A quiet glass panel on the page, not a slab of colour: the page's
    // ink, the challenge's tone kept to its mark.
    final Palette pal = kit.palette;
    final bool bright = ChallengeScreen.kEndColour.value == 1;
    final Color face = pal.ink.withValues(alpha: pal.isDark ? 0.07 : 0.045);
    final Color ink = bright ? tone.ink : pal.ink;
    final HSLColor hue = HSLColor.fromColor(tone.vivid);
    final int? stars = gameStars(out.score, of);
    // The score, large, on a card of the challenge's own colour standing
    // on its ledge: the stars the round earned over it, the skill it
    // counts, how it went beside it where the round set a best, and the
    // reading; the figures and the round at a glance under it, on the page.
    final Widget card = Container(
      key: ValueKey('$_id-scorecard'),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      decoration: BoxDecoration(
        color: bright ? null : face,
        // The challenge's own colour, lit from its top corner and deeper
        // at its foot, standing on a ledge of it: a prize, not a form.
        gradient: bright
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  hue
                      .withLightness((hue.lightness + 0.07).clamp(0.0, 1.0))
                      .toColor(),
                  tone.vivid,
                  hue
                      .withHue((hue.hue + 18) % 360)
                      .withLightness((hue.lightness - 0.08).clamp(0.0, 1.0))
                      .toColor(),
                ],
              )
            : null,
        borderRadius: BorderRadius.circular(28),
        boxShadow: bright
            ? [
                BoxShadow(
                  color: Color.lerp(tone.vivid, Colors.black, 0.3)!,
                  offset: const Offset(0, 5),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ChallengeMarkView(
                mark: widget.look.mark,
                colour: bright ? ink : tone.on(pal),
                size: 15,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: GameLabel(
                  widget.look.skill,
                  colour: ink.withValues(alpha: 0.6),
                ),
              ),
              if (stars != null)
                GameStars(id: _id, stars: stars, ink: ink, calm: kit.calm),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Semantics(
                container: true,
                label: out.label,
                excludeSemantics: true,
                child: _ScoreCount(
                  score: out.score,
                  calm: kit.calm,
                  builder: (shown) => Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: shown,
                          style:
                              AppText.display(
                                size: out.score.length > 3 ? 60 : 72,
                                weight: FontWeight.w500,
                                height: 1,
                                spacing: -2.4,
                                color: ink,
                              ).copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                        ),
                        if (of != null)
                          TextSpan(
                            text: '  / $of',
                            style: AppText.display(
                              size: 26,
                              weight: FontWeight.w400,
                              height: 1,
                              spacing: -0.4,
                              color: ink.withValues(alpha: 0.34),
                            ),
                          ),
                      ],
                    ),
                    key: ValueKey('$_id-score'),
                    textScaler: scaler.clamp(maxScaleFactor: 1.2),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              if (best != null)
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.bottomEnd,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _PersonalBest(
                        key: ValueKey('$_id-best'),
                        text: best,
                        calm: kit.calm,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            out.line,
            key: ValueKey('$_id-line'),
            textScaler: scaler.clamp(maxScaleFactor: 1.4),
            style: AppText.body(
              size: 15,
              weight: FontWeight.w500,
              height: 1.45,
              color: ink.withValues(alpha: 0.68),
            ),
          ),
          // The figures as a row of stats inside the panel, as a summary
          // of a workout sets them: each its name in small capitals, its
          // figure under it; and the round at a glance at their foot.
          if (out.figures.isNotEmpty || out.board != null) ...[
            const SizedBox(height: 28),
          ],
          if (out.figures.isNotEmpty)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < out.figures.length; i++) ...[
                  if (i > 0) const SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          out.figures[i].label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textScaler: scaler.clamp(maxScaleFactor: 1.3),
                          style: AppText.body(
                            size: 13,
                            weight: FontWeight.w600,
                            height: 1.2,
                            color: ink.withValues(alpha: 0.56),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          out.figures[i].value,
                          maxLines: 1,
                          textScaler: scaler.clamp(maxScaleFactor: 1.3),
                          style:
                              AppText.display(
                                size: 22,
                                weight: FontWeight.w600,
                                height: 1,
                                spacing: -0.4,
                                color: ink,
                              ).copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          if (out.board case final Widget board) ...[
            SizedBox(height: out.figures.isEmpty ? 0 : 16),
            board,
          ],
        ],
      ),
    );
    final int? got = int.tryParse(out.score);
    final int? whole = of == null ? null : int.tryParse(of);
    final double? ratio = got == null || whole == null || whole <= 0
        ? null
        : got / whole;
    final String verdict = switch (ratio) {
      null => l.gameVerdictGood,
      >= 1 => l.gameVerdictTop,
      >= 0.6 => l.gameVerdictGood,
      >= 0.35 => l.gameVerdictOk,
      _ => l.gameVerdictLow,
    };
    final Widget score = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The verdict, large, beside the game's emblem.
        _Arrive(
          calm: kit.calm,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  verdict,
                  key: ValueKey('$_id-verdict'),
                  textScaler: scaler.clamp(maxScaleFactor: 1.3),
                  style: AppText.display(
                    size: 34,
                    weight: FontWeight.w600,
                    height: 1.08,
                    spacing: -0.8,
                    color: kit.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _Arrive(calm: kit.calm, child: card),
      ],
    );
    final bool party =
        !kit.calm &&
        ratio != null &&
        ratio * 100 >= ChallengeScreen.kConfettiFrom.value;
    return Stack(
      children: [
        if (party)
          Positioned.fill(
            child: IgnorePointer(
              child: ConfettiBurst(
                key: ValueKey('$_id-confetti'),
                colours: [
                  tone.vivid,
                  tone.on(pal),
                  pal.ink,
                  hue.withHue((hue.hue + 40) % 360).toColor(),
                  hue.withHue((hue.hue + 320) % 360).toColor(),
                ],
                count: ratio >= 1 ? 120 : 70,
              ),
            ),
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ChallengeRunningHead(id: _id, title: widget.look.title, room: room),
            // The report is the page: the score at its top, the cards again
            // under it, a row each, and the next challenge; where it is
            // shorter than the room, what is left goes between the score and
            // the cards, and where it is longer, it scrolls under the head,
            // fading at the edges rather than cut at a line.
            Expanded(
              child: ChallengeScroll(
                scrollKey: ValueKey('$_id-end'),
                children: [
                  score,
                  const ChallengeSpring(min: 32),
                  if (out.review.isNotEmpty)
                    GameReview(
                      items: out.review,
                      label: out.reviewTitle ?? l.gameReview,
                      bare: true,
                    ),
                  if (next != null && widget.onNext != null) ...[
                    const SizedBox(height: 32),
                    GameLabel(l.gameNext),
                    const SizedBox(height: 8),
                    GameNextCard(id: _id, look: next, onTap: widget.onNext!),
                  ],
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(20, 16, 20, room.foot),
              child: Row(
                children: [
                  Expanded(
                    child: _game.replays
                        ? GameButton.primary(
                            key: ValueKey('$_id-again'),
                            label: l.challengeAgain,
                            onTap: _begin,
                          )
                        : _Tomorrow(key: ValueKey('$_id-tomorrow')),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GameButton.plain(
                      key: ValueKey('$_id-share'),
                      label: l.share,
                      icon: Icons.ios_share_rounded,
                      onTap: () => _game.share(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// What a game's intro says you will do, in three short rows.
List<(IconData, String)> gameSteps(ChallengeMark mark, AppLocalizations l) =>
    switch (mark) {
      ChallengeMark.sixty => [
        (Icons.timer_rounded, l.gameStepSixty1),
        (Icons.touch_app_rounded, l.gameStepSixty2),
        (Icons.local_fire_department_rounded, l.gameStepSixty3),
      ],
      ChallengeMark.bigger => [
        (Icons.style_rounded, l.gameStepBigger1),
        (Icons.touch_app_rounded, l.gameStepBigger2),
        (Icons.insights_rounded, l.gameStepBigger3),
      ],
      ChallengeMark.range => [
        (Icons.gps_fixed_rounded, l.gameStepRange1),
        (Icons.straighten_rounded, l.gameStepRange2),
        (Icons.emoji_events_rounded, l.gameStepRange3),
      ],
      _ => [
        (Icons.history_edu_rounded, l.gameStepOrder1),
        (Icons.swap_vert_rounded, l.gameStepOrder2),
        (Icons.event_rounded, l.gameStepOrder3),
      ],
    };

/// The score, counted up to once as the report comes in: briefly, slowing
/// as it lands, and at once for a reader who asked for less motion. A
/// score that is not a whole number is shown as it is.
class _ScoreCount extends StatelessWidget {
  const _ScoreCount({
    required this.score,
    required this.calm,
    required this.builder,
  });

  final String score;
  final bool calm;
  final Widget Function(String shown) builder;

  @override
  Widget build(BuildContext context) {
    final Match? m = RegExp(r'^([+\u2212-]?)(\d{1,4})$').firstMatch(score);
    if (m == null || calm) return builder(score);
    final String sign = m.group(1)!;
    final int to = int.parse(m.group(2)!);
    if (to == 0) return builder(score);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: to.toDouble()),
      duration: Duration(milliseconds: (420 + 40 * to).clamp(420, 900)),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => builder('$sign${v.round()}'),
    );
  }
}

/// A round that beat the reader's best: said as the app says a gain, a
/// small green pill, coming in once.
class _PersonalBest extends StatelessWidget {
  const _PersonalBest({super.key, required this.text, required this.calm});

  final String text;
  final bool calm;

  @override
  Widget build(BuildContext context) {
    final Color green = winColor(context);
    final Widget pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: green.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppText.body(
          size: 13,
          weight: FontWeight.w700,
          height: 1.1,
          color: green,
        ),
      ),
    );
    if (calm) return pill;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.scale(scale: 0.92 + 0.08 * t, child: child),
      ),
      child: pill,
    );
  }
}

/// Where another round stands on a challenge taken once a day: when the
/// next round comes. Words, not a button.
class _Tomorrow extends StatelessWidget {
  const _Tomorrow({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    return Container(
      constraints: const BoxConstraints(minHeight: 54),
      alignment: Alignment.center,
      child: Text(
        l.gameTomorrow,
        textAlign: TextAlign.center,
        textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4),
        style: AppText.body(
          size: 15,
          weight: FontWeight.w600,
          height: 1.25,
          color: p.inkMuted,
        ),
      ),
    );
  }
}

/// The head of a challenge's screen, the same on every moment of every
/// challenge: one line under the status bar, level with the way out in the
/// screen's corner, never a band of its own. It carries the name in the
/// app's serif and how far along, as the app's pages carry theirs; or,
/// over a moment that sets the name large itself, the skill the challenge
/// trains, in small capitals beside its mark.
class ChallengeRunningHead extends StatelessWidget {
  const ChallengeRunningHead({
    super.key,
    required this.id,
    required this.room,
    this.title,
    this.count,
    this.skill,
    this.mark,
    this.streak = 0,
  });

  final String id;
  final ChallengeRoom room;
  final String? title;
  final String? count;

  /// The name's size: a page's title, never a caption.
  static const double _titleSize = 28;

  /// Right answers in a row, shown as a combo from two.
  final int streak;

  /// The skill, where the head carries it instead of the name.
  final String? skill;
  final ChallengeMark? mark;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final String? count = this.count;
    final String? skill = this.skill;
    final ChallengeMark? mark = this.mark;
    final TextScaler scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: 1.3);
    if (skill != null) {
      // Over a moment that sets the name large itself: the skill as a
      // quiet eyebrow — the mark in the challenge's tone, the word in the
      // page's muted ink — never a coloured chip.
      final ChallengeTone? tone = ChallengeToneScope.maybeOf(context);
      final Color markInk = tone?.on(p) ?? p.inkMuted;
      return Padding(
        padding: EdgeInsets.only(top: room.top, left: 20, right: 70),
        child: SizedBox(
          height: room.head - room.top,
          child: Row(
            children: [
              if (mark != null) ...[
                ChallengeMarkView(mark: mark, colour: markInk, size: 16),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  upper(context, skill),
                  key: ValueKey('$id-skill'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textScaler: scaler,
                  style: AppText.label(
                    size: 12,
                    weight: FontWeight.w700,
                    spacing: 1.4,
                    color: p.inkMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.only(top: room.top, left: 20, right: 70),
      child: SizedBox(
        height: room.head - room.top,
        child: Row(
          children: [
            // The name large, as a page's title: a long one ("Platziere
            // deinen Einsatz" beside "1 von 4" on a small phone) gives way
            // by a size or two rather than lose its end to an ellipsis.
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  final String name = title ?? '';
                  TextStyle style(double size) => AppText.display(
                    size: size,
                    weight: FontWeight.w600,
                    height: 1.1,
                    spacing: -0.5 * size / 26,
                    color: p.ink,
                  );
                  final TextPainter t = TextPainter(
                    text: TextSpan(
                      text: name,
                      style: DefaultTextStyle.of(context).style
                          .merge(style(_titleSize)),
                    ),
                    textDirection: Directionality.of(context),
                    textScaler: scaler,
                    maxLines: 1,
                  )..layout();
                  final double wide = t.width;
                  t.dispose();
                  final double size = wide <= box.maxWidth || wide == 0
                      ? _titleSize
                      : (_titleSize * box.maxWidth / wide * 0.98).clamp(
                          20.0,
                          _titleSize,
                        );
                  return Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textScaler: scaler,
                    style: style(size),
                  );
                },
              ),
            ),
            // One quiet cluster at the line's end: the run of right
            // answers, then how far along, in figures — no capsules.
            if (streak >= 2) ...[
              const SizedBox(width: 10),
              GameStreak(id: id, streak: streak),
            ],
            if (count != null) ...[
              const SizedBox(width: 10),
              Text(
                count,
                key: ValueKey('$id-count'),
                textScaler: scaler,
                style: AppText.body(
                  size: 15,
                  weight: FontWeight.w600,
                  height: 1,
                  spacing: 0.1,
                  color: p.inkMuted,
                ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A round's own page, as every challenge lays it out: the head, the
/// round's bars where it has them, what the challenge says there
/// ([status]), the challenge, and its controls at the foot.
class GamePlayFrame extends StatelessWidget {
  const GamePlayFrame({
    super.key,
    required this.kit,
    required this.body,
    this.status,
    this.count,
    this.marks,
    this.at = 0,
    this.actions,
    this.streak,
  });

  final GameKit kit;
  final Widget body;
  final Widget? status;
  final String? count;
  final List<bool?>? marks;
  final int at;
  final Widget? actions;

  /// Right answers in a row; else read from [marks].
  final int? streak;

  /// The right answers in a row at the end of [marks] as told so far.
  static int streakOf(Iterable<bool?> marks) {
    int run = 0;
    for (final bool? m in marks) {
      if (m == null) continue;
      run = m ? run + 1 : 0;
    }
    return run;
  }

  @override
  Widget build(BuildContext context) {
    final ChallengeRoom room = kit.room;
    final List<bool?>? marks = this.marks;
    const EdgeInsets side = EdgeInsets.symmetric(horizontal: 20);
    return Padding(
      padding: EdgeInsets.only(bottom: room.foot),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChallengeRunningHead(
            id: kit.id,
            title: kit.look.title,
            room: room,
            count: count,
            streak: streak ?? (marks == null ? 0 : streakOf(marks)),
          ),
          // A count already says how far along: no rule of segments too.
          if (marks != null && count == null) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GameSegments(id: kit.id, marks: marks, at: at),
            ),
          ],
          if (status case final Widget s) ...[
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: s,
            ),
          ],
          const SizedBox(height: 16),
          Expanded(
            child: Padding(padding: side, child: body),
          ),
          if (actions case final Widget a) ...[
            const SizedBox(height: 16),
            Padding(padding: side, child: a),
          ],
        ],
      ),
    );
  }
}

/// A flexible gap in a [ChallengeScroll]: at least [min], and the room the
/// moment leaves on a phone it is shorter than.
class ChallengeSpring extends StatelessWidget {
  const ChallengeSpring({super.key, this.min = 0});

  final double min;

  @override
  Widget build(BuildContext context) => Expanded(child: SizedBox(height: min));
}

/// What a moment shows under its head, the height of the room it has: set
/// in a column whose [ChallengeSpring]s take what is left on a phone it is
/// shorter than; on one it is longer than, it scrolls under the head,
/// fading at its edges rather than cut at a line.
class ChallengeScroll extends StatelessWidget {
  const ChallengeScroll({
    super.key,
    required this.children,
    this.scrollKey,
    this.padding = const EdgeInsets.fromLTRB(20, 10, 20, 14),
  });

  final List<Widget> children;

  /// The scrolling part's key: `<id>-end` on the report.
  final Key? scrollKey;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (r) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [
          Color(0x00FFFFFF),
          Colors.white,
          Colors.white,
          Color(0x00FFFFFF),
        ],
        stops: [
          0,
          (padding.top / r.height).clamp(0.0, 0.5),
          1 - (padding.bottom / r.height).clamp(0.0, 0.5),
          1,
        ],
      ).createShader(r),
      child: SingleChildScrollView(
        key: scrollKey,
        padding: padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (box.maxHeight - padding.vertical).clamp(
              0.0,
              double.infinity,
            ),
          ),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Right answers in a row: a flame and the run, in the challenge's colour,
/// popping in each time it grows.
class GameStreak extends StatelessWidget {
  const GameStreak({super.key, required this.id, required this.streak});

  final String id;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final bool calm = MediaQuery.disableAnimationsOf(context);
    // Quiet: the flame and the run in the page's ink on a faint wash of
    // it, beside the count rather than shouting over it.
    final Palette p = context.p;
    final Color flame = p.ink;
    final Widget chip = Container(
      key: ValueKey('$id-streak'),
      height: 26,
      padding: const EdgeInsets.fromLTRB(6, 0, 9, 0),
      decoration: BoxDecoration(
        color: flame.withValues(alpha: p.isDark ? 0.10 : 0.07),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.local_fire_department_rounded, size: 15, color: flame),
          const SizedBox(width: 3),
          Text(
            '$streak',
            textScaler: MediaQuery.textScalerOf(context)
                .clamp(maxScaleFactor: 1.2),
            style: AppText.body(
              size: 14,
              weight: FontWeight.w700,
              height: 1,
              color: p.ink,
            ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ],
      ),
    );
    if (calm) return chip;
    return TweenAnimationBuilder<double>(
      key: ValueKey('$id-streak-$streak'),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutBack,
      builder: (context, t, child) =>
          Transform.scale(scale: 0.8 + 0.2 * t, child: child),
      child: Semantics(label: '$streak', child: chip),
    );
  }
}

/// How many of three stars a score earns out of [of]: all of them for a
/// perfect round, two from six in ten, one for anything right; none where
/// the score is not a count out of something.
int? gameStars(String score, String? of) {
  final int? got = int.tryParse(score);
  final int? whole = of == null ? null : int.tryParse(of);
  if (got == null || whole == null || whole <= 0) return null;
  final double r = got / whole;
  return r >= 1 ? 3 : (r >= 0.6 ? 2 : (r > 0 ? 1 : 0));
}

/// The report's card arriving: up from a little below and scaled in, with
/// a tap felt as it lands; at once with motion reduced.
class _Arrive extends StatefulWidget {
  const _Arrive({required this.calm, required this.child});

  final bool calm;
  final Widget child;

  @override
  State<_Arrive> createState() => _ArriveState();
}

class _ArriveState extends State<_Arrive> {
  @override
  void initState() {
    super.initState();
    GameFeel.commit();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.calm) return widget.child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - t)),
          child: Transform.scale(scale: 0.98 + 0.02 * t, child: child),
        ),
      ),
      child: widget.child,
    );
  }
}

/// Three stars, the ones earned filled in [ink] and popping in one after
/// another; the rest outlined.
class GameStars extends StatelessWidget {
  const GameStars({
    super.key,
    required this.id,
    required this.stars,
    required this.ink,
    required this.calm,
  });

  final String id;
  final int stars;
  final Color ink;
  final bool calm;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      key: ValueKey('$id-stars-$stars'),
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          calm || i >= stars
              ? _Star(filled: i < stars, ink: ink)
              : TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(milliseconds: 700 + 160 * i),
                  curve: Interval(
                    (300 + 160 * i) / (700 + 160 * i),
                    1,
                    curve: Curves.elasticOut,
                  ),
                  builder: (context, t, child) =>
                      Transform.scale(scale: t, child: child),
                  child: _Star(filled: true, ink: ink),
                ),
        ],
      ],
    ),
  );
}

class _Star extends StatelessWidget {
  const _Star({required this.filled, required this.ink});

  final bool filled;
  final Color ink;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 24,
    child: CustomPaint(painter: _StarPainter(filled, ink)),
  );
}

class _StarPainter extends CustomPainter {
  const _StarPainter(this.filled, this.ink);

  final bool filled;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final double r = size.shortestSide / 2;
    final Offset c = size.center(Offset.zero);
    final Path star = Path();
    for (int i = 0; i < 10; i++) {
      final double a = -math.pi / 2 + i * math.pi / 5;
      final double d = i.isEven ? r : r * 0.48;
      final Offset pt = c + Offset(math.cos(a) * d, math.sin(a) * d);
      i == 0 ? star.moveTo(pt.dx, pt.dy) : star.lineTo(pt.dx, pt.dy);
    }
    star.close();
    // Earned in ink, the rest a faint fill: no outlined shapes.
    canvas.drawPath(
      star,
      Paint()..color = filled ? ink : ink.withValues(alpha: 0.14),
    );
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.filled != filled || old.ink != ink;
}
