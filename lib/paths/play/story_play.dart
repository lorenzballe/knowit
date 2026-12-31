/// A step that is told (story.dart), played: a screen at a time, a notch for
/// each at the top. What is asked is asked before it is told, and the answer
/// is the way on; the screen after it says what came of it, with the same
/// thing in the same place, changed. The last one keeps what there is to
/// keep, and leads to the next step by its name. So are the questions a
/// chapter ends on, each of which says why where it is asked.
///
/// Where the reader's plan opens only its first screens, the one after them
/// is what they would come to next, with the way to the rest under it.
///
/// Every size here is the document's (docs/REMOTE.md, "Steps that are told").
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../courses/cover_print.dart' show CoverPrint;
import '../../widgets/balanced_text.dart' show countsHeld;
import '../../l10n/l10n.dart';
import '../../models/pill.dart' show Pill;
import '../../remote/knobs.dart';
import '../../theme.dart';
import '../../widgets/astute_sheet.dart' show SheetPage;
import '../../widgets/fit_text.dart';
import '../../widgets/pill_card_stack.dart';
import '../../widgets/press_scale.dart';
import '../../widgets/scaled_text.dart';
import '../../widgets/share_sheet.dart' show showShareSheet;
import '../../widgets/spare_page.dart' show NoHeight;
import '../sign.dart';
import '../story.dart';
import 'stage.dart';

/// How tall a screen's picture stands at the most, in hundredths of what is
/// between the notches and the button (`step.picture`): the words under it
/// begin at the same height from one screen to the next.
const RemoteNumber kStepPicture = RemoteNumber(
  'step.picture',
  fallback: 58,
  min: 25,
  max: 75,
);

/// How large a screen's headline is, its lines, and what is asked
/// (`step.title`, `step.text`, `step.ask`).
const RemoteNumber kStepTitle = RemoteNumber(
  'step.title',
  fallback: 34,
  min: 24,
  max: 46,
);
const RemoteNumber kStepText = RemoteNumber(
  'step.text',
  fallback: 19,
  min: 15,
  max: 25,
);
const RemoteNumber kStepAsk = RemoteNumber(
  'step.ask',
  fallback: 32,
  min: 22,
  max: 44,
);

/// How long the answer given is looked at before the screen that tells comes,
/// in milliseconds (`step.wait`).
const RemoteNumber kStepWait = RemoteNumber(
  'step.wait',
  fallback: 420,
  min: 0,
  max: 2000,
);

/// How long a screen takes to give way to the next, in milliseconds
/// (`step.turn`).
const RemoteNumber kStepTurn = RemoteNumber(
  'step.turn',
  fallback: 440,
  min: 0,
  max: 1200,
);

class StoryPlay extends StatefulWidget {
  const StoryPlay({super.key, required this.screens, required this.stage});

  final List<StoryScreen> screens;
  final ActStage stage;

  @override
  State<StoryPlay> createState() => _StoryPlayState();
}

class _StoryPlayState extends State<StoryPlay> {
  int _on = 0;

  /// What was answered on each screen that asks.
  final Map<int, int> _said = {};
  Timer? _telling;

  /// Which way the last turn went.
  bool _back = false;

  List<StoryScreen> get _all => widget.screens;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reached();
    });
  }

  @override
  void dispose() {
    _telling?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(StoryPlay old) {
    super.didUpdateWidget(old);
    // The rest of it was opened, where the reader stands.
    if (old.stage.free != widget.stage.free) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _reached();
      });
    }
  }

  /// How many of the answers given were the right one.
  int get _right =>
      _said.entries.where((e) => _all[e.key].ask?.right == e.value).length;

  /// How many of its screens are open: an answer that was asked is told.
  int get _open {
    final int? free = widget.stage.free;
    if (free == null) return _all.length;
    int open = math.min(math.max(1, free), _all.length);
    while (open < _all.length && _asksNext(open - 1)) {
      open++;
    }
    return open;
  }

  /// Whether the screen after [i] tells what it asks.
  bool _asksNext(int i) => _all[i].ask != null && _all[i].ask!.why == null;

  /// Whether the reader is past what their plan opens.
  bool get _shut => _on >= _open;

  void _reached() {
    widget.stage.wash.value = !_shut && _all[_on].coloured ? 1 : 0;
    if (_shut) {
      widget.stage.at(_on);
    } else if (_on == _all.length - 1 && _told(_on)) {
      widget.stage.done(_right, [
        for (final (int i, StoryScreen s) in _all.indexed)
          if (s.ask != null) _said[i] == s.ask!.right,
      ]);
    } else {
      widget.stage.at(_on + 1);
    }
  }

  /// Whether what is asked on screen [i], if anything, is answered.
  bool _told(int i) => _all[i].ask == null || _said.containsKey(i);

  void _go(int by) {
    final int to = _on + by;
    if (to < 0 || by > 0 && (_shut || !_told(_on))) return;
    if (to >= _all.length) return widget.stage.leave();
    _telling?.cancel();
    HapticFeedback.selectionClick();
    setState(() {
      _back = by < 0;
      _on = to;
    });
    _reached();
  }

  void _answer(int i, int answer) {
    if (_said.containsKey(i)) return;
    final StoryAsk ask = _all[i].ask!;
    setState(() => _said[i] = answer);
    if (ask.why != null) {
      answer == ask.right
          ? HapticFeedback.mediumImpact()
          : HapticFeedback.lightImpact();
      return _reached();
    }
    // The next one tells: it is looked at a moment, then that comes.
    HapticFeedback.lightImpact();
    _telling = Timer(Duration(milliseconds: kStepWait.value), () {
      if (!mounted || _on != i) return;
      answer == ask.right
          ? HapticFeedback.mediumImpact()
          : HapticFeedback.lightImpact();
      _go(1);
    });
  }

  /// The question the screen at [i] tells the answer of, and what was said.
  ({StoryAsk ask, int said})? _tells(int i) {
    if (i == 0) return null;
    final StoryScreen before = _all[i - 1];
    final int? said = _said[i - 1];
    return before.ask == null || before.ask!.why != null || said == null
        ? null
        : (ask: before.ask!, said: said);
  }

  @override
  Widget build(BuildContext context) {
    final bool still = MediaQuery.disableAnimationsOf(context);
    final StoryScreen screen = _all[_on];
    return LayoutBuilder(
      builder: (context, box) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        // As stories go: the left edge goes back, the rest goes on.
        onTapUp: screen.card != null
            ? null
            : (tap) => _go(tap.localPosition.dx < box.maxWidth * 0.26 ? -1 : 1),
        onHorizontalDragEnd: (drag) {
          final double v = drag.primaryVelocity ?? 0;
          if (v.abs() > 220) _go(v < 0 ? 1 : -1);
        },
        child: AnimatedSwitcher(
          duration: Duration(milliseconds: still ? 0 : kStepTurn.value),
          reverseDuration: Duration(
            milliseconds: still ? 0 : kStepTurn.value * 2 ~/ 3,
          ),
          layoutBuilder: (now, before) =>
              Stack(fit: StackFit.expand, children: [...before, ?now]),
          transitionBuilder: (child, t) =>
              _Turn(t: t, back: _back, child: child),
          child: KeyedSubtree(
            key: ValueKey(_shut ? 'story-more' : 'story-$_on'),
            child: _shut
                ? _More(next: _comes, stage: widget.stage)
                : screen.ask != null
                ? _Ask(
                    screen: screen,
                    stage: widget.stage,
                    said: _said[_on],
                    onAnswer: (a) => _answer(_on, a),
                    onNext: () => _go(1),
                  )
                : screen.card != null
                ? _Card(
                    pill: screen.card!,
                    stage: widget.stage,
                    onNext: () => _go(1),
                  )
                : screen.points.isNotEmpty
                ? _Keep(
                    screen: screen,
                    stage: widget.stage,
                    last: _on == _all.length - 1,
                    right: _right,
                    of: _all.where((s) => s.ask != null).length,
                    onNext: () => _go(1),
                  )
                : _Told(
                    screen: screen,
                    stage: widget.stage,
                    tells: _tells(_on),
                    first: _on == 0,
                    onNext: () => _go(1),
                  ),
          ),
        ),
      ),
    );
  }

  /// What the reader would come to next: the question that is asked there,
  /// or what the screen opens on.
  String get _comes {
    for (final StoryScreen s in _all.skip(_on)) {
      if (s.ask case final StoryAsk ask) {
        return [ask.question, ?ask.then].join('\n\n');
      }
    }
    return _all[_on].title ?? widget.stage.title ?? '';
  }
}

/// How a screen comes and goes: what is drawn dissolves where it is, so the
/// same thing changed is seen changing, and the words rise into place.
class _Turn extends StatelessWidget {
  const _Turn({required this.t, required this.back, required this.child});

  final Animation<double> t;
  final bool back;
  final Widget child;

  @override
  Widget build(BuildContext context) => _Coming(
    t: t,
    back: back,
    child: FadeTransition(
      opacity: CurvedAnimation(
        parent: t,
        curve: Curves.easeOut,
        reverseCurve: const Interval(0.25, 1, curve: Curves.easeIn),
      ),
      child: child,
    ),
  );
}

/// The turn a screen is in, for the parts of it that move.
class _Coming extends InheritedWidget {
  const _Coming({required this.t, required this.back, required super.child});

  final Animation<double> t;
  final bool back;

  static _Coming? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Coming>();

  @override
  bool updateShouldNotify(_Coming old) => old.t != t || old.back != back;
}

/// [child] rises into its place as its screen comes, [late] after the first.
class _Rise extends StatelessWidget {
  const _Rise({required this.child, this.late = 0});

  final Widget child;

  /// How much of the turn it waits, of 1.
  final double late;

  @override
  Widget build(BuildContext context) {
    final _Coming? coming = _Coming.of(context);
    if (coming == null || MediaQuery.disableAnimationsOf(context)) return child;
    final Animation<double> t = CurvedAnimation(
      parent: coming.t,
      curve: Interval(late, 1, curve: Curves.easeOutCubic),
      reverseCurve: const Threshold(0),
    );
    return AnimatedBuilder(
      animation: t,
      builder: (context, child) => Opacity(
        opacity: t.value.clamp(0, 1).toDouble(),
        child: Transform.translate(
          offset: Offset(0, (1 - t.value) * (coming.back ? -10 : 18)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// The colours a screen is written in: the page's, or the chapter's where the
/// whole of it wears that.
({Color ink, Color muted, Color struck, Color button, Color onButton}) _inks(
  BuildContext context,
  ActStage stage,
  bool coloured,
) {
  final Palette p = context.p;
  final Color own = stage.look.ink;
  return coloured
      ? (
          ink: own,
          muted: own.withValues(alpha: 0.74),
          struck: own,
          button: own,
          onButton: stage.look.colour,
        )
      : (
          ink: p.ink,
          muted: p.inkMuted,
          struck: struckOn(context, stage.look.colour),
          button: p.isDark ? const Color(0xFFF7F4EC) : p.ink,
          onButton: p.isDark ? const Color(0xFF111110) : p.surface,
        );
}

/// The way on, at the foot of every screen that asks nothing.
class _Go extends StatelessWidget {
  const _Go({
    required this.label,
    required this.colour,
    required this.ink,
    required this.onTap,
    this.under,
  });

  final String label;
  final Color colour, ink;
  final VoidCallback onTap;

  /// What else there is to press, in words, under it.
  final Widget? under;

  @override
  Widget build(BuildContext context) => Pad(
    padding: EdgeInsets.fromLTRB(20, 12, 20, under == null ? 12 : 0),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ActButton(
          name: 'act-next',
          label: label,
          colour: colour,
          ink: ink,
          onTap: onTap,
        ),
        ?under,
      ],
    ),
  );
}

/// A screen with something to see and a few lines to read.
class _Told extends StatelessWidget {
  const _Told({
    required this.screen,
    required this.stage,
    required this.tells,
    this.first = false,
    required this.onNext,
  });

  final StoryScreen screen;
  final ActStage stage;

  /// Whether it is the one the step opens on, which says where that stands.
  final bool first;

  /// The question before it, where this one says the answer, and what the
  /// reader said.
  final ({StoryAsk ask, int said})? tells;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final inks = _inks(context, stage, screen.coloured);
    final double size = kStepTitle.value.toDouble();
    final double prose = kStepText.value.toDouble();
    final bool right = tells != null && tells!.said == tells!.ask.right;
    final String? title =
        (tells == null
            ? null
            : right
            ? screen.yes
            : screen.no) ??
        screen.title ??
        screen.yes ??
        screen.no;
    final Widget? shown = _shown(context, inks.struck);
    final String? kicker = tells != null && !right
        ? stage
              .say('story.said', 'You said: {answer}')
              .replaceAll('{answer}', tells!.ask.answers[tells!.said])
        : screen.kicker ?? (first ? stage.place : null);
    // With nothing drawn over them the words are the whole of the screen.
    final bool alone = shown == null;
    final List<Widget> words = [
      if (kicker != null) ...[
        Text(
          kicker,
          style: AppText.body(size: 15, height: 1.35, color: inks.muted),
        ),
        const Gap(5),
      ],
      if (title != null) ...[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                liveRegion: tells != null,
                child: FitText(
                  title,
                  maxLines: alone ? 5 : 3,
                  minSize: 24,
                  balanced: true,
                  savesLine: kGivesForALine,
                  style: AppText.display(
                    size: alone ? size * 1.24 : size,
                    height: 1.12,
                    spacing: -0.026 * size,
                    color: inks.ink,
                  ),
                ),
              ),
            ),
            if (tells != null) ...[
              const Gap.across(14),
              _Verdict(
                right: right,
                colour: screen.coloured ? inks.ink : stage.look.colour,
                tick: screen.coloured ? stage.look.colour : stage.look.ink,
                ink: inks.ink,
              ),
            ],
          ],
        ),
        Gap(alone ? 18 : 11),
      ],
      if (screen.quote case final String quote) ...[
        Text(
          '\u201c$quote\u201d',
          style: AppText.display(
            size: size * (quote.length > 110 ? 0.78 : 0.94),
            weight: FontWeight.w500,
            height: 1.26,
            spacing: -0.5,
            color: inks.ink,
          ),
        ),
        const Gap(12),
      ],
      if (screen.by case final String by) ...[
        Text(
          by,
          style: AppText.body(
            size: 15.5,
            weight: FontWeight.w600,
            height: 1.35,
            color: inks.muted,
          ),
        ),
        const Gap(14),
      ],
      if (screen.parts.isNotEmpty) ...[
        _Parts(parts: screen.parts, colour: stage.look.colour, inks: inks.ink),
        const Gap(16),
      ],
      for (final (int i, String said) in screen.text.indexed) ...[
        if (i > 0) const Gap(14),
        Text(
          countsHeld(said),
          style: AppText.reading(
            size: alone ? prose + 1.5 : prose,
            height: 1.5,
            color: screen.coloured
                ? inks.ink
                : inks.ink.withValues(alpha: 0.88),
          ),
        ),
      ],
      if (screen.source case final String source) ...[
        const Gap(12),
        Text(
          source,
          style: AppText.body(size: 13, height: 1.38, color: inks.muted),
        ),
      ],
    ];
    final Widget said = _Rise(
      late: 0.18,
      child: Pad(
        padding: const EdgeInsets.fromLTRB(kActPad, 4, kActPad, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: words,
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) => alone
                ? _Middle(child: said)
                : SheetPage(
                    least: math.min(150, box.maxHeight * 0.3),
                    most: box.maxHeight * kStepPicture.value / 100,
                    head: shown,
                    body: said,
                    foot: const SizedBox.shrink(),
                  ),
          ),
        ),
        _Go(
          label: screen.go ?? context.l10n.pathContinue,
          colour: inks.button,
          ink: inks.onButton,
          onTap: onNext,
        ),
      ],
    );
  }

  /// What stands over the words: a picture, a drawing, or a figure; on the
  /// first of them, where there is none of these, the chapter's sign.
  Widget? _shown(BuildContext context, Color struck) {
    if (screen.picture case final StoryPicture picture) {
      return NoHeight(child: StoryPrint(picture, colour: stage.look.colour));
    }
    if (screen.art case final String art) {
      return NoHeight(
        child: Pad(
          padding: const EdgeInsets.fromLTRB(kActPad, 12, kActPad, 18),
          child: ExcludeSemantics(child: SvgPicture.string(art)),
        ),
      );
    }
    if (screen.figure case final String figure) {
      return NoHeight(
        child: Pad(
          padding: const EdgeInsets.fromLTRB(kActPad, 8, kActPad, 10),
          child: _Figure(
            figure,
            colour: stage.look.colour,
            plain: screen.coloured ? stage.look.ink : null,
          ),
        ),
      );
    }
    if (stage.sign case final Widget sign when first) {
      return NoHeight(
        child: Pad(
          padding: const EdgeInsets.fromLTRB(30, 10, 30, 20),
          child: sign,
        ),
      );
    }
    return null;
  }
}

/// Words that are the whole of a screen: a little over its middle, and under
/// the finger where a small phone cannot hold them.
class _Middle extends StatelessWidget {
  const _Middle({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: box.maxHeight),
        child: Align(alignment: const Alignment(-1, -0.16), child: child),
      ),
    ),
  );
}

/// A screen's picture, in the chapter's [colour] where it is only light.
class StoryPrint extends StatelessWidget {
  const StoryPrint(this.picture, {super.key, required this.colour});

  final StoryPicture picture;
  final Color colour;

  @override
  Widget build(BuildContext context) {
    final String ref = context.p.isDark
        ? picture.ref
        : picture.light ?? picture.ref;
    return picture.own
        ? ExcludeSemantics(
            child: CoverPrint(
              ref,
              shape: 1,
              fit: BoxFit.contain,
              alignment: Alignment.center,
            ),
          )
        : TingedPrint(ref, colour: colour);
  }
}

/// A number or a word as large as its place takes, lit from above as the
/// signs are.
class _Figure extends StatelessWidget {
  const _Figure(this.text, {required this.colour, this.plain});

  final String text;
  final Color colour;

  /// Its one colour, on a page that wears the chapter's; null, it is lit.
  final Color? plain;

  static final RegExp _tails = RegExp(r'[gjpqyQ,;]');

  @override
  Widget build(BuildContext context) {
    // Letters stand a little out of their own line, the foot of an A before
    // it, the last one after, a tail under: what is out of it the light never
    // reaches.
    const double before = 8, after = 9;
    final Widget letters = Pad(
      padding: EdgeInsets.only(
        left: before,
        right: after,
        bottom: _tails.hasMatch(text) ? 16 : 0,
      ),
      child: Text(
        text,
        maxLines: 1,
        textScaler: TextScaler.noScaling,
        style: AppText.display(
          size: 160,
          height: 1,
          spacing: -7,
          color: plain ?? Colors.white,
        ),
      ),
    );
    final bool day = !context.p.isDark;
    final HSLColor own = HSLColor.fromColor(colour);
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.contain,
        alignment: Alignment.bottomLeft,
        child: Transform.translate(
          offset: const Offset(-before, 0),
          child: plain != null
              ? letters
              : ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (box) => LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.1, 0.5, 1],
                    colors: [
                      Color.lerp(colour, Colors.white, 0.3)!,
                      colour,
                      own
                          .withLightness(own.lightness * (day ? 0.66 : 0.46))
                          .toColor(),
                    ],
                  ).createShader(box),
                  child: letters,
                ),
        ),
      ),
    );
  }
}

/// How a whole divides: a bar each, the one it is about in the colour.
class _Parts extends StatelessWidget {
  const _Parts({required this.parts, required this.colour, required this.inks});

  final List<StoryPart> parts;
  final Color colour, inks;

  @override
  Widget build(BuildContext context) {
    final Color rest = inks.withValues(alpha: 0.16);
    return Column(
      children: [
        for (final StoryPart part in parts)
          Pad(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text(
                        part.label,
                        style: AppText.body(
                          size: 16,
                          weight: FontWeight.w600,
                          height: 1.3,
                          color: inks,
                        ),
                      ),
                    ),
                    const Gap.across(12),
                    Text(
                      part.value,
                      style: AppText.display(
                        size: 23,
                        height: 1.1,
                        spacing: -0.5,
                        color: inks,
                      ),
                    ),
                  ],
                ),
                const Gap(7),
                ClipRRect(
                  borderRadius: rounded(6),
                  child: SizedBox(
                    height: 12,
                    child: ColoredBox(
                      color: rest,
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FractionallySizedBox(
                          widthFactor: part.share,
                          heightFactor: 1,
                          child: ColoredBox(
                            color: part.lit
                                ? struckOn(context, colour)
                                : inks.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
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

/// Whether the reader had it: a full disc with its tick, or an open one.
class _Verdict extends StatelessWidget {
  const _Verdict({
    required this.right,
    required this.colour,
    required this.tick,
    required this.ink,
  });

  final bool right;

  /// The full disc, and what is drawn on it.
  final Color colour, tick;

  /// What an open one is drawn in: the ink of the words beside it.
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final Widget disc = Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: right ? colour : null,
        border: right
            ? null
            : Border.all(color: ink.withValues(alpha: 0.34), width: 1.6),
      ),
      child: Icon(
        right ? Icons.check_rounded : Icons.close_rounded,
        size: 22,
        color: right ? tick : ink.withValues(alpha: 0.7),
      ),
    );
    final _Coming? coming = _Coming.of(context);
    return ExcludeSemantics(
      child: coming == null || MediaQuery.disableAnimationsOf(context)
          ? disc
          : ScaleTransition(
              scale: CurvedAnimation(
                parent: coming.t,
                curve: const Interval(0.3, 1, curve: Curves.easeOutBack),
              ),
              child: disc,
            ),
    );
  }
}

/// A question, on a card of the chapter's colour: what is asked, and the
/// answers to press, which are the way on. Where it says why itself, it says
/// it here, with the right one shown.
class _Ask extends StatelessWidget {
  const _Ask({
    required this.screen,
    required this.stage,
    required this.said,
    required this.onAnswer,
    required this.onNext,
  });

  final StoryScreen screen;
  final ActStage stage;
  final int? said;
  final ValueChanged<int> onAnswer;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final StoryAsk ask = screen.ask!;
    final Color ink = stage.look.ink;
    final bool open = said != null && ask.why != null;
    final double most = kStepAsk.value.toDouble();
    final String question = [ask.question, ?ask.then].join('\n\n');
    // Told, the ones that are neither right nor pressed give their room to
    // the reason on a phone that has little.
    final bool roomy =
        MediaQuery.sizeOf(context).height >= 740 &&
        MediaQuery.textScalerOf(context).scale(17) < 20;
    return _Rise(
      child: Pad(
        padding: const EdgeInsets.fromLTRB(14, 18, 14, 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: litCard(stage.look.colour),
            borderRadius: rounded(30),
          ),
          child: Pad(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!open) ...[
                  Text(
                    screen.kicker ??
                        stage.over ??
                        stage.say('story.guess', 'Your guess'),
                    style: AppText.body(
                      size: 15,
                      weight: FontWeight.w600,
                      height: 1.3,
                      color: ink,
                    ),
                  ),
                  const Gap(12),
                ],
                Expanded(
                  child: open
                      ? _Why(ask: ask, right: said == ask.right, stage: stage)
                      : Semantics(
                          header: true,
                          child: ScaledText(
                            text: countsHeld(question),
                            min: 18,
                            max: most,
                            alignment: Alignment.topLeft,
                            even: true,
                            styleFor: (size) => AppText.display(
                              size: size,
                              height: 1.16,
                              spacing: -0.024 * size,
                              color: ink,
                            ),
                          ),
                        ),
                ),
                const Gap(14),
                for (final (int i, String answer) in ask.answers.indexed)
                  if (!open || roomy || i == ask.right || i == said) ...[
                    if (i > 0) const Gap(9),
                    _Answer(
                      name: 'story-answer-$i',
                      label: answer,
                      look: (colour: stage.look.colour, ink: ink),
                      state: said == null
                          ? _Pressed.no
                          : !open
                          ? (i == said ? _Pressed.yes : _Pressed.aside)
                          : i == ask.right
                          ? _Pressed.right
                          : i == said
                          ? _Pressed.wrong
                          : _Pressed.aside,
                      onTap: said == null ? () => onAnswer(i) : null,
                    ),
                  ],
                if (open) ...[
                  const Gap(18),
                  ActButton(
                    name: 'act-next',
                    label: context.l10n.pathContinue,
                    colour: ink,
                    ink: stage.look.colour,
                    onTap: onNext,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What stands past the screens the reader's plan opens: the next thing it
/// would ask them, on the card it would be asked on, and where the answers
/// would be, the way to the rest.
class _More extends StatelessWidget {
  const _More({required this.next, required this.stage});

  final String next;
  final ActStage stage;

  @override
  Widget build(BuildContext context) {
    final Color ink = stage.look.ink;
    final inks = _inks(context, stage, false);
    return _Rise(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Pad(
              padding: const EdgeInsets.fromLTRB(14, 18, 14, 0),
              child: DecoratedBox(
                key: const ValueKey('story-shut'),
                decoration: BoxDecoration(
                  gradient: litCard(stage.look.colour),
                  borderRadius: rounded(30),
                ),
                child: Pad(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              stage.say('story.more', 'Next in this step'),
                              style: AppText.body(
                                size: 15,
                                weight: FontWeight.w600,
                                height: 1.3,
                                color: ink,
                              ),
                            ),
                          ),
                          const Gap.across(12),
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: ink,
                            ),
                            child: Icon(
                              Icons.lock_rounded,
                              size: 18,
                              color: stage.look.colour,
                            ),
                          ),
                        ],
                      ),
                      const Gap(10),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: ScaledText(
                            text: countsHeld(next),
                            min: 18,
                            max: kStepAsk.value * 1.12,
                            alignment: Alignment.topLeft,
                            even: true,
                            styleFor: (size) => AppText.display(
                              size: size,
                              height: 1.16,
                              spacing: -0.024 * size,
                              color: ink,
                            ),
                          ),
                        ),
                      ),
                      const Gap(16),
                      Text(
                        context.l10n.pathStepMoreLine,
                        style: AppText.body(
                          size: 16,
                          weight: FontWeight.w500,
                          height: 1.4,
                          color: ink,
                        ),
                      ),
                      const Gap(16),
                      ActButton(
                        name: 'story-open',
                        label: context.l10n.pathOpenAll,
                        colour: ink,
                        ink: stage.look.colour,
                        onTap: stage.open,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          _Quiet(
            label: context.l10n.pathBack,
            colour: inks.muted,
            onTap: stage.back,
          ),
        ],
      ),
    );
  }
}

/// The way back to the chapter, in words, under what goes on.
class _Quiet extends StatelessWidget {
  const _Quiet({
    required this.label,
    required this.colour,
    required this.onTap,
  });

  final String label;
  final Color colour;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      key: const ValueKey('path-back'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        alignment: Alignment.center,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppText.body(size: 15, weight: FontWeight.w600, color: colour),
        ),
      ),
    ),
  );
}

/// Why it is that one, where it was asked: what was asked, whether the reader
/// had it, and the reason, laid as a screen that tells is.
class _Why extends StatelessWidget {
  const _Why({required this.ask, required this.right, required this.stage});

  final StoryAsk ask;
  final bool right;
  final ActStage stage;

  @override
  Widget build(BuildContext context) {
    final Color ink = stage.look.ink;
    final double size = kStepTitle.value.toDouble();
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            countsHeld(ask.then ?? ask.question),
            style: AppText.body(
              size: 15,
              weight: FontWeight.w600,
              height: 1.34,
              color: ink.withValues(alpha: 0.78),
            ),
          ),
          const Gap(8),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  liveRegion: true,
                  child: FitText(
                    right
                        ? context.l10n.verdictRight
                        : context.l10n.verdictWrong,
                    maxLines: 1,
                    minSize: 24,
                    style: AppText.display(
                      size: size,
                      height: 1.12,
                      spacing: -0.026 * size,
                      color: ink,
                    ),
                  ),
                ),
              ),
              const Gap.across(14),
              _Verdict(
                right: right,
                colour: ink,
                tick: stage.look.colour,
                ink: ink,
              ),
            ],
          ),
          const Gap(9),
          Text(
            countsHeld(ask.why!),
            style: AppText.reading(
              size: kStepText.value.toDouble(),
              height: 1.46,
              color: ink,
            ),
          ),
          if (ask.source case final String source) ...[
            const Gap(10),
            Text(
              source,
              style: AppText.body(
                size: 13,
                height: 1.38,
                color: ink.withValues(alpha: 0.72),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// How an answer stands: not pressed, pressed, left aside for another, or
/// told right or wrong.
enum _Pressed { no, yes, aside, right, wrong }

class _Answer extends StatelessWidget {
  const _Answer({
    required this.name,
    required this.label,
    required this.look,
    required this.state,
    required this.onTap,
  });

  final String name, label;
  final ({Color colour, Color ink}) look;
  final _Pressed state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool full = state == _Pressed.yes || state == _Pressed.right;
    final Color ink = full ? look.colour : look.ink;
    final IconData? sign = switch (state) {
      _Pressed.right => Icons.check_rounded,
      _Pressed.wrong => Icons.close_rounded,
      _ => null,
    };
    final bool still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: PressScale(
        live: onTap != null,
        child: GestureDetector(
          key: ValueKey(name),
          behavior: HitTestBehavior.opaque,
          onTap: onTap ?? () {},
          child: AnimatedOpacity(
            duration: Duration(milliseconds: still ? 0 : 180),
            opacity: state == _Pressed.aside ? 0.45 : 1,
            child: AnimatedContainer(
              duration: Duration(milliseconds: still ? 0 : 180),
              constraints: const BoxConstraints(minHeight: 58),
              padding: margins(
                context,
                const EdgeInsets.fromLTRB(18, 12, 14, 12),
              ),
              decoration: BoxDecoration(
                color: full ? look.ink : look.ink.withValues(alpha: 0),
                borderRadius: rounded(19),
                border: Border.all(
                  color: look.ink.withValues(alpha: full ? 1 : 0.34),
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: AppText.body(
                        size: 17,
                        weight: FontWeight.w600,
                        height: 1.25,
                        spacing: -0.1,
                        color: ink,
                      ),
                    ),
                  ),
                  if (sign != null) ...[
                    const Gap.across(10),
                    Icon(sign, size: 22, color: ink),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A card of the app's, to be turned where it is; thrown away, or passed by
/// the button, the story goes on.
class _Card extends StatelessWidget {
  const _Card({required this.pill, required this.stage, required this.onNext});

  final Pill pill;
  final ActStage stage;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final inks = _inks(context, stage, false);
    return ListenableBuilder(
      listenable: stage.app,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Pad(
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 0),
              child: PillCardStack(
                deck: [pill],
                index: 0,
                reviewIds: const {},
                answering: false,
                answerFor: stage.app.answerFor,
                onRead: (stint) => stage.app.cardClosed(stint, where: 'story'),
                readBefore: (id) => stage.app.seenIds.contains(id),
                home: stage.app.place,
                onAdvance: onNext,
                onReact: stage.app.react,
                onAnswer: (id, response, confidence, reason) =>
                    stage.app.recordAnswer(
                      id,
                      response,
                      confidence: confidence,
                      reason: reason,
                    ),
                isSaved: stage.app.isSaved,
                onSave: (pill) => stage.app.toggleSaved(pill.id),
                isLiked: stage.app.isLiked,
                onLike: (pill) => stage.app.toggleLiked(pill.id),
                onShare: (pill) => showShareSheet(context, pill),
              ),
            ),
          ),
          _Go(
            label: context.l10n.pathContinue,
            colour: inks.button,
            ink: inks.onButton,
            onTap: onNext,
          ),
        ],
      ),
    );
  }
}

/// What to keep of it: a few lines, each worth having at hand; how the
/// answers went; and the next step, by its name.
class _Keep extends StatelessWidget {
  const _Keep({
    required this.screen,
    required this.stage,
    required this.last,
    required this.right,
    required this.of,
    required this.onNext,
  });

  final StoryScreen screen;
  final ActStage stage;
  final bool last;
  final int right, of;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final inks = _inks(context, stage, screen.coloured);
    final Color rule = inks.ink.withValues(alpha: 0.14);
    final ActNext? next = last ? stage.next?.call() : null;
    // On a phone that is short they stand closer, to be all there at once.
    final bool short = MediaQuery.sizeOf(context).height < 740;
    final List<Widget> rows = [
      for (final (int i, String point) in screen.points.indexed)
        _Rise(
          late: math.min(0.6, 0.14 * (i + 1)),
          child: Container(
            padding: margins(
              context,
              EdgeInsets.symmetric(vertical: short ? 14 : 23),
            ),
            decoration: i == 0
                ? null
                : BoxDecoration(
                    border: Border(top: BorderSide(color: rule)),
                  ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 42,
                  child: ExcludeSemantics(
                    child: Text(
                      '${i + 1}',
                      style: AppText.display(
                        size: 34,
                        height: 0.98,
                        color: inks.struck,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    countsHeld(point),
                    style: AppText.display(
                      size: short ? 20 : 22,
                      weight: FontWeight.w500,
                      height: 1.3,
                      spacing: -0.2,
                      color: inks.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      if (of > 0 && last)
        _Rise(
          late: 0.6,
          child: Container(
            padding: margins(
              context,
              EdgeInsets.symmetric(vertical: short ? 12 : 18),
            ),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: rule)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    stage.say('story.answers', 'Your answers'),
                    style: AppText.body(
                      size: 16.5,
                      weight: FontWeight.w600,
                      height: 1.3,
                      color: inks.ink,
                    ),
                  ),
                ),
                Text(
                  stage
                      .say('story.score', '{n} of {of}')
                      .replaceAll('{n}', '$right')
                      .replaceAll('{of}', '$of'),
                  style: AppText.display(
                    size: 24,
                    height: 1.1,
                    spacing: -0.4,
                    color: inks.struck,
                  ),
                ),
              ],
            ),
          ),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Pad(
              padding: const EdgeInsets.fromLTRB(kActPad, 28, kActPad, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (screen.kicker ?? stage.title case final String kicker)
                    Text(
                      kicker,
                      style: AppText.body(
                        size: 15,
                        height: 1.35,
                        color: inks.muted,
                      ),
                    ),
                  const Gap(3),
                  Semantics(
                    header: true,
                    child: FitText(
                      screen.title ?? stage.say('story.keep', 'Keep these'),
                      maxLines: 2,
                      minSize: 28,
                      style: AppText.display(
                        size: 42,
                        height: 1.08,
                        spacing: -1.2,
                        color: inks.ink,
                      ),
                    ),
                  ),
                  const Gap(6),
                  ...rows,
                  if (screen.text.isNotEmpty) ...[
                    const Gap(8),
                    for (final String said in screen.text)
                      Text(
                        said,
                        style: AppText.body(
                          size: 15,
                          height: 1.42,
                          color: inks.muted,
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
        _Go(
          label: next != null
              ? stage
                    .say('story.next', 'Next: {step}')
                    .replaceAll('{step}', next.title)
              : screen.go ?? context.l10n.pathContinue,
          colour: inks.button,
          ink: inks.onButton,
          onTap: next?.go ?? onNext,
          under: next == null
              ? null
              : _Quiet(
                  label: context.l10n.pathBack,
                  colour: inks.muted,
                  onTap: stage.back,
                ),
        ),
      ],
    );
  }
}
