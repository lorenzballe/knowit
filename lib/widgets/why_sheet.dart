/// Why this card: what one of today's cards says on its front under its
/// head, and the sheet the line opens (prototype E2).
///
/// The sheet says why the card was dealt and what the deal knew: the move
/// it trains and how the reader has done on it, their level in its
/// subject, when they last met the move, the goal it is about, the cards
/// like it they liked. Then the two answers the reader can give it, more
/// like this and less, which lean the next days as a like and a throw do.
/// A card dealt at random on the free plan says so, and what Astute+ deals
/// instead.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../analytics.dart';
import '../data/topics.dart';
import '../data/why.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../remote/knobs.dart';
import '../screens/tune_screen.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'area_marks.dart' show goalName;
import 'chunky.dart';
import 'move_words.dart';
import 'premium.dart';
import 'sixth_card.dart' show DayFive;
import 'source_foot.dart';
import 'subject_icon.dart';

/// The line [why] says on its card, or null where it would say nothing a
/// reader could not take for granted: that a card is from one of their
/// subjects, at their level in it, or an easy way into it is true of nearly
/// every card, and said on every one it drowned the lines that tell
/// something (a card back for another go, the reader's goal, cards they
/// liked, a hard one). Null too where the card says why itself (a card about
/// where the reader lives). The sheet still tells every reason.
String? whyLine(AppLocalizations l, CardWhy why) {
  final String subject = l.subjectOf(why.pill.topic);
  final String move = moveName(l, why.pill.principle);
  return switch (why.kind) {
    WhyKind.missing => l.whyMissing(move),
    WhyKind.again =>
      why.pill.principle.isReal ? l.whyMoveAgain(move) : l.whyAgain,
    WhyKind.sunday => l.sundayOneMore,
    WhyKind.goal => l.whyGoal(goalName(l, why.goal!)),
    WhyKind.liked => l.whyLiked(why.liked),
    WhyKind.hard => l.whyHard(subject),
    WhyKind.level || WhyKind.gentle || WhyKind.subject => null,
    WhyKind.place => null,
    WhyKind.random => l.whyRandom,
  };
}

/// The line one of the day's cards carries under its head, with its mark,
/// where the foot being tried puts Why this card on the front:
/// [whyLine] where its reason says something, but not where a skill's mark
/// on the card says it already ([marked], on a card for the reader's goal).
///
/// That left most cards with no line, and so with no way to this sheet,
/// whose one door the line was. Being tried (source_foot.dart): the foot of
/// every card's back carries Why this card beside Go deeper; or, with the
/// foot that says it on the front ([SourceFoot.stack]), a card whose reason
/// says nothing worth a line carries the sheet's own name there instead, as
/// the door to it. A card about a place opens it from its own line.
(String, IconData)? cardNote(
  AppLocalizations l,
  CardWhy why, {
  bool marked = false,
}) {
  // The front is the question's alone: only the foot being tried that says
  // Why this card on the front ([SourceFoot.stack]) puts a line there. In
  // every other way, the one that ships among them, the reason is told on
  // the back, from its foot's Why this card, and nowhere on the front: the
  // owner found "Dealt at random from your subjects" under the subject a
  // line that took the eye from the question and told the reader nothing
  // they wanted before answering it (December 2026).
  if (sourceFoot != SourceFoot.stack) return null;
  final String? line = why.kind == WhyKind.goal && marked
      ? null
      : whyLine(l, why);
  if (line != null) return (line, whyIcon(why.kind));
  if (sourceFoot != SourceFoot.stack || why.kind == WhyKind.place) return null;
  return (l.whyTitle, Icons.help_outline_rounded);
}

/// The mark beside the line: what kind of reason it is.
IconData whyIcon(WhyKind kind) => switch (kind) {
  WhyKind.missing => Icons.track_changes_rounded,
  WhyKind.again => Icons.replay_rounded,
  WhyKind.sunday => Icons.auto_awesome_rounded,
  WhyKind.goal => Icons.flag_rounded,
  WhyKind.liked => Icons.favorite_rounded,
  WhyKind.hard => Icons.trending_up_rounded,
  WhyKind.level => Icons.stairs_rounded,
  WhyKind.gentle => Icons.login_rounded,
  WhyKind.subject => Icons.category_rounded,
  WhyKind.place => Icons.place_rounded,
  WhyKind.random => Icons.casino_rounded,
};

/// Puts the sheet for [pill], one of today's cards. [sunday] when it is the
/// one more of the reader's own their Sunday gives.
Future<void> showWhySheet(
  BuildContext context,
  AppState app,
  Pill pill, {
  bool sunday = false,
}) {
  final CardWhy why = whyOf(app, pill, sunday: sunday);
  Analytics.capture('why opened', {
    ...app.cardFacts(pill.id),
    'why': why.kind.name,
  });
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x8C141416),
    builder: (_) => WhySheet(app: app, why: why),
  );
}

/// The sheet. Public so a test can lay it out in every language.
class WhySheet extends StatelessWidget {
  const WhySheet({super.key, required this.app, required this.why});

  final AppState app;
  final CardWhy why;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final Pill pill = why.pill;
    final String subject = l.subjectOf(pill.topic);
    // The sheet is the reason: where the card says none worth a line, the
    // plain one is said here.
    final String line =
        whyLine(l, why) ??
        switch (why.kind) {
          WhyKind.level => l.whyLevel(subject),
          WhyKind.gentle => l.whyGentle(subject),
          _ => l.whyYourSubject(subject),
        };
    final Mastery? mastery = why.mastery;
    final Color colour = pill.color;

    final List<(String, String, String)> facts = [
      if (why.goal case final goal? when why.kind != WhyKind.goal)
        ('why-goal', l.whyGoalRow, goalName(l, goal)),
      if (why.liked > 0 && why.kind != WhyKind.liked)
        ('why-liked', l.whyLikedRow, '${why.liked}'),
    ];

    return Container(
      key: const ValueKey('why-sheet'),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      padding: EdgeInsets.fromLTRB(
        22,
        14,
        22,
        MediaQuery.paddingOf(context).bottom + 16,
      ),
      child: SingleChildScrollView(
        child: ListenableBuilder(
          listenable: app,
          builder: (context, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.lineStrong,
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              _Head(pill: pill, line: line, kind: why.kind),
              const SizedBox(height: 24),
              if (mastery != null) ...[
                _MovePanel(
                  move: pill.principle,
                  mastery: mastery,
                  colour: colour,
                ),
                const SizedBox(height: 10),
              ],
              _LevelPanel(
                subject: subject,
                level: why.level,
                colour: colour,
                facts: facts,
              ),
              const SizedBox(height: 10),
              if (why.random && !app.isPlus) ...[
                _PlusPanel(app: app),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 6),
              _Answers(app: app, pill: pill),
              const SizedBox(height: 14),
              Center(
                child: Semantics(
                  button: true,
                  child: GestureDetector(
                    key: const ValueKey('why-tune'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      final NavigatorState nav = Navigator.of(context);
                      nav.pop();
                      nav.push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              TuneScreen(app: app, picked: app.pickedTopics),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.tune_rounded, size: 15, color: p.inkMuted),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              l.whyTune,
                              style: AppText.body(
                                size: 13.5,
                                weight: FontWeight.w600,
                                color: p.inkMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A panel of the sheet: one shade over the page, no edge.
class _Panel extends StatelessWidget {
  const _Panel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: p.ink.withValues(alpha: p.isDark ? 0.08 : 0.05),
        borderRadius: BorderRadius.circular(24),
      ),
      child: child,
    );
  }
}

/// The card itself, small, in its subject's colour, and beside it the reason
/// it was dealt, set as the sheet's headline.
class _Head extends StatelessWidget {
  const _Head({required this.pill, required this.line, required this.kind});

  final Pill pill;
  final String line;
  final WhyKind kind;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final Color ink = inkOn(pill.color);
    return Row(
      children: [
        ExcludeSemantics(
          child: Container(
            width: 78,
            height: 104,
            decoration: BoxDecoration(
              color: pill.color,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(
              child: SubjectIcon(subject: pill.topic, size: 34, ink: ink),
            ),
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.whyTitle,
                style: AppText.body(
                  size: 14,
                  weight: FontWeight.w600,
                  color: p.inkMuted,
                ),
              ),
              const SizedBox(height: 6),
              Semantics(
                header: true,
                child: Text(
                  line,
                  key: const ValueKey('why-line'),
                  style: AppText.display(
                    size: 24,
                    weight: FontWeight.w600,
                    height: 1.14,
                    spacing: -0.6,
                    color: p.ink,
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

/// The move the card trains: its name, its line, and how the reader has
/// done on it, a bar for each card met, lit for each got right.
class _MovePanel extends StatelessWidget {
  const _MovePanel({
    required this.move,
    required this.mastery,
    required this.colour,
  });

  final Principle move;
  final Mastery mastery;
  final Color colour;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final int met = mastery.met;
    final String record = met == 0
        ? l.newMove
        : '${l.whyMet(met)} ${l.whyRight(mastery.right)}';
    return _Panel(
      key: const ValueKey('why-move'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.whyTrains(moveName(l, move)),
            style: AppText.body(
              size: 14,
              weight: FontWeight.w600,
              color: p.isDark ? colour : p.inkMuted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            moveLine(l, move),
            style: AppText.display(
              size: 21,
              weight: FontWeight.w600,
              height: 1.2,
              spacing: -0.4,
              color: p.ink,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            record,
            key: const ValueKey('why-record'),
            style: AppText.body(size: 14, height: 1.3, color: p.inkMuted),
          ),
        ],
      ),
    );
  }
}

/// The reader's level in the card's subject, as three steps lit in its
/// colour, and the other things the deal knew under it.
class _LevelPanel extends StatelessWidget {
  const _LevelPanel({
    required this.subject,
    required this.level,
    required this.colour,
    required this.facts,
  });

  final String subject;
  final WhyLevel level;
  final Color colour;
  final List<(String, String, String)> facts;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Fact(
            key: const ValueKey('why-level'),
            label: l.whyLevelRow(subject),
            value: l.whyLevelWord(level.name),
          ),
          const SizedBox(height: 14),
          ExcludeSemantics(
            child: Row(
              children: [
                for (int i = 0; i < WhyLevel.values.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: i <= level.index
                            ? colour
                            : p.ink.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          for (final (String, String, String) f in facts) ...[
            const SizedBox(height: 16),
            _Fact(key: ValueKey(f.$1), label: f.$2, value: f.$3),
          ],
        ],
      ),
    );
  }
}

/// A card dealt at random, on the free plan: what Astute+ deals instead,
/// the five in the reader's own colours over it.
class _PlusPanel extends StatelessWidget {
  const _PlusPanel({required this.app});

  final AppState app;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    return _Panel(
      key: const ValueKey('why-plus'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 64,
            child: DayFive(
              random: 0,
              own: [...app.lovedTopics, ...app.pickedTopics],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l.whyPlusLine,
            style: AppText.body(size: 15, height: 1.4, color: p.ink),
          ),
          const SizedBox(height: 16),
          ChunkyButton(
            key: const ValueKey('why-make-mine'),
            label: l.whyMakeMine,
            fill: p.inverse,
            ink: p.onInverse,
            height: 52,
            onPressed: () =>
                requirePlus(context, app, () {}, source: 'why card'),
          ),
        ],
      ),
    );
  }
}

/// One thing the deal knew, and what it was.
class _Fact extends StatelessWidget {
  const _Fact({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    // The value at the row's end, never wider than half of it; the label
    // takes the rest and wraps.
    return LayoutBuilder(
      builder: (context, box) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppText.body(size: 15, height: 1.3, color: p.ink),
            ),
          ),
          const SizedBox(width: 12),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: box.maxWidth * 0.5),
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppText.body(
                size: 15,
                weight: FontWeight.w700,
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

/// More like this, and less: a like and a throw, said from here. Less
/// closes the sheet and says so once, with the way back, as a throw does.
class _Answers extends StatelessWidget {
  const _Answers({required this.app, required this.pill});

  final AppState app;
  final Pill pill;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final bool liked = app.isLiked(pill.id);
    return Row(
      children: [
        Expanded(
          child: _ThumbButton(
            key: const ValueKey('why-more'),
            up: true,
            label: l.whyMore,
            said: l.whyMoreDone,
            color: pill.color,
            done: liked,
            onPressed: () {
              Analytics.capture('why more', app.cardFacts(pill.id));
              app.toggleLiked(pill.id);
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ThumbButton(
            key: const ValueKey('why-less'),
            up: false,
            label: l.whyLess,
            said: l.lessLikeThis,
            color: pill.color,
            onPressed: () {
              Analytics.capture('why less', app.cardFacts(pill.id));
            },
            // The thumb has turned down before the sheet goes.
            onShown: () {
              final ScaffoldMessengerState? messenger =
                  ScaffoldMessenger.maybeOf(context);
              Navigator.of(context).pop();
              app.dislike(pill.id);
              messenger
                ?..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    // A snack bar with an action stays until it is dismissed, unless
                    // it is told otherwise: this one goes by itself, as it always did.
                    persist: false,
                    content: Text(l.lessLikeThis),
                    duration: const Duration(seconds: 4),
                    action: SnackBarAction(
                      label: l.undo,
                      onPressed: () => app.undislike(pill.id),
                    ),
                  ),
                );
            },
          ),
        ),
      ],
    );
  }
}

/// How long the thumb on More and Less takes to say it was pressed, in
/// thousandths of a second.
const RemoteNumber kWhyThumb = RemoteNumber(
  'why.thumb',
  fallback: 620,
  min: 200,
  max: 1500,
);

/// More, or Less: pressed, its thumb winds back, throws itself up (or down)
/// and settles filled, while the card's colour spreads through the button
/// from under it (owner, 23 December 2026: a tick said too little).
class _ThumbButton extends StatefulWidget {
  const _ThumbButton({
    super.key,
    required this.up,
    required this.label,
    required this.said,
    required this.color,
    required this.onPressed,
    this.onShown,
    this.done = false,
  });

  final bool up;
  final String label;

  /// What a screen reader is told once it is pressed.
  final String said;
  final Color color;

  /// Pressed before the sheet opened.
  final bool done;
  final VoidCallback onPressed;

  /// Called once the thumb has settled.
  final VoidCallback? onShown;

  @override
  State<_ThumbButton> createState() => _ThumbButtonState();
}

class _ThumbButtonState extends State<_ThumbButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: kWhyThumb.value.round()),
    value: widget.done ? 1 : 0,
  );
  late bool _pressed = widget.done;

  /// Turned back a little, thrown past upright, settled.
  static final Animatable<double> _turn = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 0,
        end: 0.42,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 22,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 0.42,
        end: -0.36,
      ).chain(CurveTween(curve: Curves.easeInOutCubic)),
      weight: 30,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: -0.36,
        end: 0,
      ).chain(CurveTween(curve: Curves.easeOutBack)),
      weight: 48,
    ),
  ]);
  static final Animatable<double> _size = TweenSequence<double>([
    TweenSequenceItem(tween: Tween<double>(begin: 1, end: 0.86), weight: 22),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 0.86,
        end: 1.42,
      ).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 30,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 1.42,
        end: 1,
      ).chain(CurveTween(curve: Curves.easeInOutCubic)),
      weight: 48,
    ),
  ]);
  static final Animatable<double> _spread = CurveTween(
    curve: const Interval(0.2, 0.75, curve: Curves.easeOutCubic),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _press() async {
    if (_pressed) return;
    setState(() => _pressed = true);
    HapticFeedback.mediumImpact();
    widget.onPressed();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else {
      await _c.forward().orCancel.catchError((_) {});
    }
    if (mounted) widget.onShown?.call();
  }

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final Color soft = Color.alphaBlend(
      p.ink.withValues(alpha: p.isDark ? 0.14 : 0.07),
      p.surface,
    );
    final Color over = widget.color.computeLuminance() > 0.34
        ? const Color(0xFF10100C)
        : Colors.white;
    final int way = widget.up ? 1 : -1;
    return Semantics(
      button: !_pressed,
      label: _pressed ? widget.said : widget.label,
      excludeSemantics: true,
      onTap: _pressed ? null : _press,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _press,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final double t = _c.value;
              final double spread = _spread.transform(t);
              final Color ink = Color.lerp(p.ink, over, spread)!;
              final double turn = _turn.transform(t);
              return CustomPaint(
                painter: _SpreadPainter(soft, widget.color, spread),
                child: Container(
                  height: 52,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  // One line always: a long word, or large text, shrinks.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Transform.translate(
                          // Up on the throw, or down.
                          offset: Offset(0, way * turn.clamp(-1.0, 0.0) * 14),
                          child: Transform.rotate(
                            angle: turn,
                            child: Transform.scale(
                              scale: _size.transform(t),
                              child: Icon(
                                widget.up
                                    ? (t > 0.36
                                          ? Icons.thumb_up_rounded
                                          : Icons.thumb_up_outlined)
                                    : (t > 0.36
                                          ? Icons.thumb_down_rounded
                                          : Icons.thumb_down_outlined),
                                size: 21,
                                color: ink,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          widget.label,
                          style: AppText.body(
                            size: 16,
                            weight: FontWeight.w600,
                            color: ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The button's ground, and the colour spreading through it from its thumb.
class _SpreadPainter extends CustomPainter {
  const _SpreadPainter(this.ground, this.color, this.spread);

  final Color ground;
  final Color color;
  final double spread;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = ground);
    if (spread <= 0) return;
    final Offset from = Offset(size.width / 2 - 26, size.height / 2);
    canvas.drawCircle(
      from,
      (size.width / 2 + 40) * spread,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_SpreadPainter old) =>
      old.spread != spread || old.color != color || old.ground != ground;
}
