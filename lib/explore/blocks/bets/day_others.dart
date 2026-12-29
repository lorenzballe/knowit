/// How the others answered a question of the day, on the question itself:
/// the moment the reader's answer is locked in, each option fills to the
/// share of people who picked it (on a share, the guesses stand along the
/// track), and a line says how many got it wrong. Counted from today's
/// players, and it moves while the reader looks as theirs come in; until
/// enough have played today, from everybody who ever answered the card.
/// With too few of either, it says that the reader is among the first, and
/// never a number that means nothing.
///
/// [DayOthers] reads the counts for a question and hands them to what is
/// drawn; [OthersLine] is the line, [OptionShare] an option's fill and
/// figure, [GuessHill] the guesses along the track. The game itself is
/// three.dart's.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../../models/pill.dart';
import '../../../remote/knobs.dart';
import '../../../sync/crowd.dart';
import '../../../sync/daily_crowd.dart';
import '../../../theme.dart';
import 'answers.dart';
import 'daily_deal.dart';
import 'parts.dart';

/// Whether the others' answers stand on each question once it is locked in.
const RemoteFlag kThreeOthers = RemoteFlag('three.others', fallback: true);

/// Whether an answer waits for "Lock in"; off, the tap on an option is the
/// answer.
const RemoteFlag kThreeConfirm = RemoteFlag('three.confirm', fallback: true);

/// Seconds after an answer before the next question comes by itself; 0, it
/// waits for "Next".
const RemoteNumber kThreeGoOn = RemoteNumber(
  'three.goOn',
  fallback: 0,
  min: 0,
  max: 30,
);

/// What the others said on one question, as far as it is known.
@immutable
class OthersSaid {
  const OthersSaid({this.stats, this.few = false});

  /// Their answers, when there are enough to say anything.
  final CrowdStats? stats;

  /// Whether it is known that there are not enough yet. Neither this nor
  /// [stats]: not known, a phone with no network, and nothing is said.
  final bool few;

  static const OthersSaid unknown = OthersSaid();

  /// Whether the counts are today's players', and move.
  bool get live => stats?.scope == CrowdScope.today;

  /// How many got it wrong, and of how many. Null where that is not known.
  ({int wrong, int of})? get wrong {
    final CrowdStats? s = stats;
    final int? right = s?.right;
    if (s == null || right == null || s.n <= 0) return null;
    return (wrong: (s.n - right).clamp(0, s.n), of: s.n);
  }

  /// On a share: how many guessed further from [answer] than [guess] did,
  /// and of how many. By tens, as the guesses are kept: one in the same ten
  /// as the reader's counts as half.
  ({int beaten, int of})? closer(double answer, double guess) {
    final List<int> by = stats?.shares ?? const [];
    final int of = by.fold(0, (s, v) => s + v);
    if (of == 0) return null;
    final double mine = (guess - answer).abs();
    double beaten = 0;
    for (int i = 0; i < by.length; i++) {
      final double off = (math.min(100, i * 10 + 5) - answer).abs();
      if ((off - mine).abs() < 5) {
        beaten += by[i] / 2;
      } else if (off > mine) {
        beaten += by[i];
      }
    }
    return (beaten: beaten.round().clamp(0, of), of: of);
  }
}

/// Reads what the others said on [pill], a card of [game], for as long as
/// the question stands: today's players' counts as they change, and
/// everybody's answers to the card. Asked for before the reader answers, so
/// they are here when the answer is.
class DayOthers extends StatefulWidget {
  const DayOthers({
    super.key,
    required this.game,
    required this.cards,
    required this.pill,
    required this.on,
    required this.answered,
    required this.onNext,
    required this.builder,
  });

  final DailyGame game;
  final List<Pill> cards;
  final Pill pill;

  /// Whether the switch is on for this reader.
  final bool on;

  /// Whether the question is answered: from then on the next one may come
  /// by itself ([kThreeGoOn]).
  final bool answered;
  final VoidCallback onNext;
  final Widget Function(BuildContext context, OthersSaid others) builder;

  @override
  State<DayOthers> createState() => _DayOthersState();
}

class _DayOthersState extends State<DayOthers> {
  StreamSubscription<DailyCounts?>? _watch;
  DailyCounts? _today;
  bool _heard = false;
  Timer? _goOn;

  @override
  void initState() {
    super.initState();
    if (widget.on) _listen();
    _wait();
  }

  /// The game whose counts are listened to.
  String? _game;

  void _stop() {
    unawaited(_watch?.cancel());
    _watch = null;
    _game = null;
    _today = null;
    _heard = false;
  }

  void _listen() {
    unawaited(CardCrowd.instance.want(widget.pill));
    // The day's five are counted in one place: from one question to the next
    // the same counts are kept, so they are there at once.
    final String game = widget.game.keyFor([
      for (final Pill c in widget.cards) c.id,
    ]);
    if (_watch != null && _game == game) return;
    _stop();
    _game = game;
    _watch = DailyCrowd.store?.watch(game).listen(
      (counts) {
        if (!mounted) return;
        setState(() {
          _heard = true;
          _today = counts;
        });
      },
      // A document the phone may not read yet: nothing is said.
      onError: (Object _) {},
    );
  }

  void _wait() {
    _goOn?.cancel();
    final int seconds = kThreeGoOn.value;
    if (!widget.answered || seconds <= 0) return;
    _goOn = Timer(Duration(seconds: seconds), () {
      if (mounted) widget.onNext();
    });
  }

  @override
  void didUpdateWidget(DayOthers old) {
    super.didUpdateWidget(old);
    if (old.pill.id != widget.pill.id || old.on != widget.on) {
      widget.on ? _listen() : _stop();
    }
    if (old.answered != widget.answered || old.pill.id != widget.pill.id) {
      _wait();
    }
  }

  @override
  void dispose() {
    _goOn?.cancel();
    unawaited(_watch?.cancel());
    super.dispose();
  }

  OthersSaid get _said {
    if (!widget.on) return OthersSaid.unknown;
    final CardCrowd crowd = CardCrowd.instance;
    final DailyItemCounts? item = _today?.items[widget.pill.id];
    if (item != null && item.n >= crowd.least(CrowdScope.today)) {
      return OthersSaid(stats: CrowdStats.fromDaily(item));
    }
    final CrowdStats? ever = crowd.of(widget.pill);
    if (ever != null && ever.n >= crowd.least(ever.scope)) {
      return OthersSaid(stats: ever);
    }
    return OthersSaid(few: _heard);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: CardCrowd.instance,
    builder: (context, _) => widget.builder(context, _said),
  );
}

/// A number that runs to its new value when the counts change.
class _Running extends StatelessWidget {
  const _Running({required this.to, required this.builder});

  final int to;
  final Widget Function(BuildContext context, int n) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween<double>(end: to.toDouble()),
    duration: betMotion(context, 600),
    curve: Curves.easeOutCubic,
    builder: (context, v, _) => builder(context, v.round()),
  );
}

/// How many of the others got it wrong, or, on a share, how many the reader
/// was closer than; or that they are among the first. A small light pulses
/// before it while the counts are today's, and move. Its room is the
/// question's to keep, so nothing moves when it comes.
class OthersLine extends StatelessWidget {
  const OthersLine({
    super.key,
    required this.pill,
    required this.others,
    required this.right,
    required this.ink,
    this.answer,
    this.guess,
  });

  final Pill pill;
  final OthersSaid others;

  /// Whether the reader got it right.
  final bool right;
  final BetInk ink;

  /// On a share: the answer and the reader's guess.
  final double? answer;
  final double? guess;

  /// The line's own height at the reader's text size.
  static const double height = 20;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final BetNumbers n = BetNumbers(
      Localizations.localeOf(context).languageCode,
    );
    String whole(int v) => n.plain(v.toDouble(), decimals: 0);
    final TextStyle style = AppText.body(
      size: 14.5,
      weight: FontWeight.w500,
      height: 1.25,
      color: ink.ink.withValues(alpha: .82),
    );
    Widget line(String words) => Text(
      words,
      key: ValueKey('three-others-${pill.id}'),
      maxLines: 1,
      style: style,
    );
    Widget? said;
    final double? answer = this.answer, guess = this.guess;
    if (answer != null && guess != null) {
      if (others.closer(answer, guess) case (:final beaten, :final of)) {
        said = _Running(
          to: beaten,
          builder: (context, v) =>
              line(l.threeCloserThan(v, whole(v), whole(of))),
        );
      }
    } else if (others.wrong case (:final wrong, :final of)) {
      said = _Running(
        to: wrong,
        builder: (context, v) => line(
          right
              ? l.threeGotWrong(v, whole(v), whole(of))
              : l.threeGotWrongToo(v, whole(v), whole(of)),
        ),
      );
    }
    if (said == null && others.few) said = line(l.threeAmongFirst);
    if (said == null) return const SizedBox.shrink();
    return _FadeIn(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (others.live) ...[
              ExcludeSemantics(
                child: LiveDot(color: ink.ink, beat: others.wrong),
              ),
              const SizedBox(width: 8),
            ],
            said,
          ],
        ),
      ),
    );
  }
}

/// Comes up softly, a beat after the verdict.
class _FadeIn extends StatelessWidget {
  const _FadeIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween<double>(begin: 0, end: 1),
    duration: betMotion(context, 620),
    curve: const Interval(.35, 1, curve: Curves.easeOut),
    builder: (context, t, child) => Opacity(opacity: t, child: child),
    child: child,
  );
}

/// The light that says the counts are coming in now. It beats for a while
/// whenever they move, then stays lit: a card left on the screen does not keep
/// the phone drawing.
class LiveDot extends StatefulWidget {
  const LiveDot({super.key, required this.color, this.beat});

  final Color color;

  /// What it beats for: it beats again when this changes.
  final Object? beat;

  @override
  State<LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<LiveDot> with SingleTickerProviderStateMixin {
  /// Up and down, and an odd one to end lit on.
  static const int _beats = 13;

  late final AnimationController _light = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
    value: 1,
  );
  bool _still = false;
  bool _began = false;

  void _go() {
    if (_still) {
      _light.value = 1;
    } else {
      // Lit whole at the end, wherever the last frame fell.
      _light.repeat(reverse: true, count: _beats).then((_) {
        if (mounted) _light.value = 1;
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool still = MediaQuery.disableAnimationsOf(context);
    if (_began && still == _still) return;
    _began = true;
    _still = still;
    _go();
  }

  @override
  void didUpdateWidget(LiveDot old) {
    super.didUpdateWidget(old);
    if (old.beat != widget.beat) _go();
  }

  @override
  void dispose() {
    _light.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: _light,
      builder: (context, _) => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.color.withValues(alpha: .45 + .55 * _light.value),
        ),
      ),
    ),
  );
}

/// An option's ground once the others are known: it fills from the left to
/// the share of people who picked it, solid for the right answer and a veil
/// of the ink for the rest. [words] are drawn twice, once for each ground,
/// so they read on both sides of the fill's edge.
class OptionShare extends StatelessWidget {
  const OptionShare({
    super.key,
    required this.share,
    required this.right,
    required this.mine,
    required this.ink,
    required this.words,
  });

  /// The share who picked it, 0 to 1.
  final double share;
  final bool right;

  /// Whether it is the reader's own pick.
  final bool mine;
  final BetInk ink;

  /// What stands on the option, in the ink of the ground it is on.
  final Widget Function(BuildContext context, Color ink) words;

  @override
  Widget build(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return TweenAnimationBuilder<double>(
      // The reader's own pick was filled whole: it draws back to its share,
      // while the others rise to theirs.
      tween: Tween<double>(
        begin: mine ? 1 : 0,
        end: share.clamp(0, 1).toDouble(),
      ),
      duration: betMotion(context, 760),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Stack(
        fit: StackFit.passthrough,
        children: [
          if (!right)
            Positioned.fill(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: FractionallySizedBox(
                  widthFactor: v,
                  heightFactor: 1,
                  child: ColoredBox(
                    color: ink.ink.withValues(alpha: mine ? .28 : .17),
                  ),
                ),
              ),
            ),
          words(context, ink.ink),
          if (right)
            Positioned.fill(
              child: ClipRect(
                clipper: _To(v, rtl: rtl),
                child: ColoredBox(
                  color: ink.ink,
                  child: words(context, ink.onInk),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The part of an option up to its share.
class _To extends CustomClipper<Rect> {
  const _To(this.share, {required this.rtl});

  final double share;
  final bool rtl;

  @override
  Rect getClip(Size size) {
    final double w = size.width * share;
    return rtl
        ? Rect.fromLTWH(size.width - w, 0, w, size.height)
        : Rect.fromLTWH(0, 0, w, size.height);
  }

  @override
  bool shouldReclip(_To old) => old.share != share || old.rtl != rtl;
}

/// Everybody's guesses on a share, standing on the track they were set on: a
/// hill as high as the guesses that fell under it, and the answer a pole
/// through it. It rises where the reader's own figure stood, once that is
/// locked in.
class GuessHill extends StatelessWidget {
  const GuessHill({
    super.key,
    required this.guesses,
    required this.answer,
    required this.ink,
  });

  /// How many guessed in each ten, 0–9% to 100%.
  final List<int> guesses;
  final double answer;
  final BetInk ink;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween<double>(begin: 0, end: 1),
    duration: betMotion(context, 900),
    curve: Curves.easeOutCubic,
    builder: (context, t, _) => CustomPaint(
      painter: _Hill(guesses: guesses, answer: answer, rise: t, color: ink.ink),
      size: Size.infinite,
    ),
  );
}

class _Hill extends CustomPainter {
  _Hill({
    required this.guesses,
    required this.answer,
    required this.rise,
    required this.color,
  });

  final List<int> guesses;
  final double answer;
  final double rise;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final int most = guesses.fold(0, math.max);
    if (most == 0) return;
    // The track's own ends: its thumb is 22 across (BetTrack).
    const double inset = 11;
    final double wide = size.width - 2 * inset;
    // Clear of the thumb, which stands a little over the track.
    final double ground = size.height - 1;
    double x(double percent) => inset + wide * percent / 100;
    double y(int count) => ground - (ground - 4) * rise * count / most;
    // Through the middle of each ten, the first and the last held level to
    // the track's ends.
    final List<Offset> at = [
      Offset(x(0), y(guesses.first)),
      for (int i = 0; i < guesses.length && i < 10; i++)
        Offset(x(i * 10 + 5), y(guesses[i])),
      Offset(x(100), y(guesses.length > 10 ? guesses[10] : 0)),
    ];
    final Path line = _soft(at);
    final Path fill = Path.from(line)
      ..lineTo(at.last.dx, ground)
      ..lineTo(at.first.dx, ground)
      ..close();
    canvas.drawPath(fill, Paint()..color = color.withValues(alpha: .24 * rise));
    canvas.drawPath(
      line,
      Paint()
        ..color = color.withValues(alpha: .7 * rise)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    // The answer: the track's own mark, as tall as the hill.
    canvas.drawRRect(
      RRect.fromLTRBR(
        x(answer) - 2,
        ground - (ground - 1) * rise,
        x(answer) + 2,
        size.height + 4,
        const Radius.circular(2),
      ),
      Paint()..color = color,
    );
  }

  /// One soft line through [at], that never swings past a point: the
  /// tangents of a monotone cubic (Fritsch and Carlson).
  static Path _soft(List<Offset> at) {
    final int n = at.length;
    final List<double> slope = [
      for (int i = 0; i + 1 < n; i++)
        (at[i + 1].dy - at[i].dy) / (at[i + 1].dx - at[i].dx),
    ];
    final List<double> lean = [
      slope.first,
      for (int i = 1; i + 1 < n; i++)
        slope[i - 1] * slope[i] <= 0
            ? 0
            : 2 * slope[i - 1] * slope[i] / (slope[i - 1] + slope[i]),
      slope.last,
    ];
    final Path line = Path()..moveTo(at.first.dx, at.first.dy);
    for (int i = 0; i + 1 < n; i++) {
      final double third = (at[i + 1].dx - at[i].dx) / 3;
      line.cubicTo(
        at[i].dx + third,
        at[i].dy + lean[i] * third,
        at[i + 1].dx - third,
        at[i + 1].dy - lean[i + 1] * third,
        at[i + 1].dx,
        at[i + 1].dy,
      );
    }
    return line;
  }

  @override
  bool shouldRepaint(_Hill old) =>
      old.rise != rise ||
      old.guesses != guesses ||
      old.answer != answer ||
      old.color != color;
}
