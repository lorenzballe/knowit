import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../data/reader_profile.dart' show kLovesMost;
import '../data/subject_icons.dart';
import '../data/topics.dart' show inkOn;
import '../l10n/l10n.dart';
import '../theme.dart';
import '../widgets/fit_text.dart';
import 'personalize_screen.dart'
    show FirstRunHeader, FirstRunLights, kFirstRunLines;
import '../widgets/ui.dart' show BackCircle, SkipCorner;
import 'mix_screen.dart';

/// The first run's one question, right after the welcome: up to three
/// subjects the reader loves. And, opened from Profile, the page that
/// changes them later ([editing]).
///
/// The first run used to ask two things before a card: Your mix, twenty
/// bars to slide, and then these three. The owner asked why both: a
/// reader who picks three things they love has already said what the mix
/// would have, in a tap, and one who would rather tune twenty bars finds
/// them in Profile, under the fine-tuning (lib/screens/tune_screen.dart).
/// So this is the whole of it: every subject, a tap lights one and numbers
/// it, a second tap lets it go, and three is the most.
///
/// What the picks do is said under the title, and is so: the first three
/// days open on these subjects, a card of each every day (lib/data/
/// first_days.dart), and the reader's own cards lean to them after
/// (AppState.leanedWeights). And where to change them: Profile, which has
/// them under Your topics. None is an answer too — Skip says so in the
/// corner while nothing is picked, and the button starts the day with
/// whatever is.
///
/// The cards are in English for now, and a reader whose phone is not is
/// told so here, once, where the subjects are chosen: found out on the
/// first card instead, it reads as a promise broken. Your mix said it
/// while it was in the first run.
class LovesScreen extends StatefulWidget {
  const LovesScreen({
    super.key,
    required this.onDone,
    this.onSkip,
    this.offered,
    this.initial = const [],
    this.editing = false,
    this.onBack,
    this.last = true,
    this.page = 4,
    this.lights = false,
    this.count = 6,
    this.skips = 0,
  });

  /// Above 0 the page asks the other way round: which subjects, up to so
  /// many, the reader would rather not have. A tap puts one out.
  final int skips;

  /// Which question of the first run it is, of how many: the dots.
  final int page;

  /// Whether the questions' lights stand behind it too.
  final bool lights;
  final int count;

  /// The subjects picked, by topic key, in the order they were picked:
  /// "Start reading" in the first run, "Save" from Profile.
  final ValueChanged<List<String>> onDone;

  /// Going on without an answer, from the corner: shown in the first run
  /// while nothing is picked. Null, no Skip.
  final VoidCallback? onSkip;

  /// The subjects that may be picked, by topic key: those in the reader's
  /// mix. Null is every subject, as in the first run, before any mix.
  final Set<String>? offered;

  /// The subjects picked already, in their order: those the reader loves,
  /// when the page is opened to change them, or brought back by a sign-in.
  final List<String> initial;

  /// Opened from Profile: a way back in the corner, the line under the
  /// title about what the three do from now on, and "Save".
  final bool editing;

  /// The way back, when [editing].
  final VoidCallback? onBack;

  /// Whether the day comes next; with a question after it, the button says
  /// Continue.
  final bool last;

  @override
  State<LovesScreen> createState() => _LovesScreenState();
}

class _LovesScreenState extends State<LovesScreen> {
  /// The subjects the reader can pick, in the wheel's order.
  late final List<MixSubject> _subjects = [
    for (final MixSubject s in kMixSubjects)
      if (widget.offered == null || widget.offered!.contains(s.key)) s,
  ];

  /// What is picked, in the order it was.
  late final List<String> _picked = [
    for (final String key in widget.initial)
      if (_subjects.any((s) => s.key == key)) key,
  ].take(_most).toList();

  bool get _out => widget.skips > 0;
  int get _most => _out ? widget.skips : kLovesMost.value;

  /// True for a moment after a fourth subject was tapped: the line under
  /// the title says three is the most.
  bool _full = false;
  Timer? _fullTimer;

  @override
  void dispose() {
    _fullTimer?.cancel();
    super.dispose();
  }

  void _tap(MixSubject subject) {
    if (_picked.contains(subject.key)) {
      HapticFeedback.selectionClick();
      setState(() {
        _picked.remove(subject.key);
        _full = false;
      });
      return;
    }
    if (_picked.length >= _most) {
      HapticFeedback.lightImpact();
      _fullTimer?.cancel();
      setState(() => _full = true);
      _fullTimer = Timer(const Duration(milliseconds: 2400), () {
        if (mounted) setState(() => _full = false);
      });
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _picked.add(subject.key));
  }

  /// Whether a line stands under the title: from Profile, where it says what
  /// the three do; in the first run only where the document asks for it.
  bool get _lined => widget.editing || kFirstRunLines.value == 1;

  @override
  Widget build(BuildContext context) {
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    // One screen up to a little past the default text size, the rows
    // sharing what the heading and the button leave; larger, a page that
    // scrolls, the tiles the height their names need.
    final bool large = MediaQuery.textScalerOf(context).scale(10) > 11.5;
    // Dark, as in the first run, wherever it is opened: the tiles are the
    // colour on this page, and they are drawn for black.
    return Theme(
      data: buildAstutoTheme(Brightness.dark),
      child: Scaffold(
        key: const ValueKey('loves-page'),
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // The questions' lights, taking the colours picked.
            if (!widget.editing && widget.lights)
              FirstRunLights(
                colors: FirstRunLights.of([
                  for (final String key in _out ? const <String>[] : _picked)
                    _subjects.firstWhere((s) => s.key == key).color,
                ]),
              ),
            large
                ? LayoutBuilder(
                    builder: (context, box) => SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: box.maxHeight),
                        child: _page(context, safe, scrolls: true),
                      ),
                    ),
                  )
                : _page(context, safe, scrolls: false),
          ],
        ),
      ),
    );
  }

  Widget _page(BuildContext context, EdgeInsets safe, {required bool scrolls}) {
    final l = context.l10n;
    final bool english = Localizations.localeOf(context).languageCode == 'en';
    final Widget corner = widget.editing
        ? Align(
            alignment: Alignment.centerLeft,
            child: BackCircle(
              key: const ValueKey('loves-back'),
              onPressed: widget.onBack ?? () => Navigator.of(context).pop(),
            ),
          )
        : FirstRunHeader(
            page: widget.page,
            count: widget.count,
            skipKey: const ValueKey('loves-skip'),
            onSkip: _picked.isEmpty ? widget.onSkip : null,
          );
    final Widget top = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.editing || widget.onSkip != null) ...[
          SizedBox(
            height: widget.editing
                ? 44
                : math.max(40, SkipCorner.heightOf(context)),
            child: corner,
          ),
          SizedBox(
            height: widget.editing || MediaQuery.sizeOf(context).height > 700
                ? 12
                : 2,
          ),
        ],
        FitText(
          // Three is the most: said here, only when a fourth is tapped.
          _out
              ? (_full ? l.skipsFull(_most) : l.skipsTitle)
              : _full && !_lined
              ? l.lovesFull
              : l.lovesTitle,
          maxLines: 1,
          minSize: 20,
          style: AppText.display(
            size: widget.editing || MediaQuery.sizeOf(context).height < 700
                ? 30
                : 38,
            weight: FontWeight.w600,
            height: 1.04,
            spacing: -1,
            color: Colors.white,
          ),
        ),
        if (_lined && !_out) ...[
          const SizedBox(height: 7),
          Text(
            // Three is the most: said here, only when a fourth is tapped.
            _full
                ? l.lovesFull
                : widget.editing
                ? l.lovesEditLine
                : l.lovesLine,
            key: const ValueKey('loves-line'),
            style: AppText.body(
              size: 15,
              height: 1.4,
              color: Colors.white.withValues(alpha: _full ? 0.9 : 0.62),
            ),
          ),
        ],
        if (!english && !widget.editing && !_out) ...[
          const SizedBox(height: 6),
          Text(
            l.cardsInEnglishNote,
            key: const ValueKey('loves-cards-in-english'),
            style: AppText.body(
              size: 13.5,
              weight: FontWeight.w600,
              height: 1.4,
              color: Colors.white.withValues(alpha: 0.78),
            ),
          ),
        ],
        SizedBox(height: _lined ? 14 : 20),
      ],
    );
    final Widget bottom = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 14),
        FirstRunButton(
          key: const ValueKey('loves-done'),
          label: widget.editing
              ? l.tuneSave
              : widget.last
              ? l.startReading
              : l.pathContinue,
          onTap: () => widget.onDone(List.of(_picked)),
        ),
      ],
    );
    final double side = widget.editing || MediaQuery.sizeOf(context).width < 380
        ? 18
        : 24;
    final Widget grid = _LoveGrid(
      subjects: _subjects,
      picked: _picked,
      onTap: _tap,
      fixed: scrolls,
      out: _out,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        side,
        // Right under the notch, or under the corner's row where there is
        // one.
        (safe.top > 14 ? safe.top : 14) + (widget.editing ? 0 : 4),
        side,
        // Clear of the home bar, as the questions before it stand: the
        // button never reaches into the bar's room.
        math.max(safe.bottom, 16) + 4,
      ),
      child: scrolls
          ? Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [top, grid],
                ),
                bottom,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                top,
                Expanded(child: grid),
                bottom,
              ],
            ),
    );
  }
}

class _LoveGrid extends StatelessWidget {
  /// The shortest a row is let be: a finger's height, near enough.
  static const double _leastRow = 34;

  const _LoveGrid({
    required this.subjects,
    required this.picked,
    required this.onTap,
    required this.fixed,
    required this.out,
  });

  /// Whether a tile picked is put out rather than lit.
  final bool out;

  final List<MixSubject> subjects;
  final List<String> picked;
  final ValueChanged<MixSubject> onTap;

  /// Rows of their own height, on a page that scrolls.
  final bool fixed;

  @override
  Widget build(BuildContext context) {
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final int columns = fixed && scaler.scale(10) > 14 ? 1 : 2;
    final int rows = (subjects.length / columns).ceil();
    final double height = scaler.scale(13.5) * 1.1 + 22;
    // A grid of few subjects keeps the height of a full one's rows rather
    // than stretching three tiles over the screen.
    final int slots = (kMixSubjects.length / columns).ceil();
    // Stretched: each tile is its row's whole height.
    Widget row(int r) => Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int c = 0; c < columns; c++) ...[
          if (c > 0) const SizedBox(width: 8),
          Expanded(
            child: r * columns + c < subjects.length
                ? _LoveTile(
                    key: ValueKey('love-${subjects[r * columns + c].key}'),
                    subject: subjects[r * columns + c],
                    any: picked.isNotEmpty,
                    out: out,
                    order: picked.indexOf(subjects[r * columns + c].key) + 1,
                    index: r * columns + c,
                    onTap: () => onTap(subjects[r * columns + c]),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ],
    );
    if (fixed) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int r = 0; r < rows; r++) ...[
            if (r > 0) const SizedBox(height: 8),
            SizedBox(height: height, child: row(r)),
          ],
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        // The rows' gap closes a little before the grid gives up and
        // scrolls: on an iPhone SE in Italian, under the line that says the
        // cards are in English, a few points a row is all that hid the
        // last subjects below a fade.
        for (final (double gap, double least) in const [
          (8.0, _leastRow),
          (4.0, _leastRow - 2),
        ]) {
          final double each = (box.maxHeight - gap * (slots - 1)) / slots;
          if (each < least) continue;
          return Column(
            children: [
              for (int r = 0; r < rows; r++) ...[
                if (r > 0) SizedBox(height: gap),
                SizedBox(height: each, child: row(r)),
              ],
            ],
          );
        }
        // Too short a phone for ten rows a finger can land on, under a
        // heading in a longer language: the rows keep a finger's height
        // and the grid scrolls in its own room, fading at its foot where
        // there is more, rather than squeeze twenty names into slivers.
        return ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (rect) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Colors.white, Color(0x00FFFFFF)],
            stops: [0, .86, 1],
          ).createShader(rect),
          child: SingleChildScrollView(
            key: const ValueKey('loves-grid-scrolls'),
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(
              children: [
                for (int r = 0; r < rows; r++) ...[
                  if (r > 0) const SizedBox(height: 8),
                  SizedBox(height: math.max(height, _leastRow), child: row(r)),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// One subject: its own colour faint on the dark, its mark in its colour,
/// until picked; then the colour whole, with its number among the three.
/// The grid is the wheel of twenty, quiet until a subject is chosen from
/// it — it used to be twenty dark tiles, which read as a form.
class _LoveTile extends StatelessWidget {
  const _LoveTile({
    super.key,
    required this.subject,
    required this.order,
    required this.any,
    required this.out,
    required this.index,
    required this.onTap,
  });

  final MixSubject subject;

  /// Whether picking it puts it out: it steps back, the rest stay lit.
  final bool out;

  /// Whether any is picked yet: the rest then step back.
  final bool any;

  /// 1 to 3 in the order it was picked; 0 while it is not.
  final int order;

  /// Where it stands in the grid, for the rise it comes in with.
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool on = order > 0;
    // Every tile in its whole colour, clean and flat, as the cards are; once
    // one is picked the others step back into the dark (owner, 23 December
    // 2026: tinted darks looked like pencil).
    final bool back = out ? on : any && !on;
    final Color ground = back
        ? Color.lerp(subject.color, Colors.black, 0.56)!
        : subject.color;
    final Color ink = back ? Colors.white : inkOn(subject.color);
    final Color mark = ink;
    return Semantics(
      button: true,
      selected: on,
      label: context.l10n.subjectOf(subject.name),
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: _TileIn(
          index: index,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 13),
            decoration: BoxDecoration(
              color: ground,
              // No edge: the colour alone sets it apart.
              borderRadius: BorderRadius.circular(18),
              boxShadow: on && !out
                  ? [
                      BoxShadow(
                        color: subject.color.withValues(alpha: 0.35),
                        blurRadius: 22,
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 17,
                  height: 17,
                  // In the subject's colour on the dark, in the tile's own
                  // ink once the tile is the colour.
                  child: SvgPicture.string(
                    subjectIconSvg(subject.name),
                    colorFilter: ColorFilter.mode(mark, BlendMode.srcIn),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: FitText(
                    context.l10n.subjectOf(subject.name),
                    maxLines: 1,
                    minSize: 10,
                    style: AppText.body(
                      size: 13.5,
                      weight: FontWeight.w700,
                      height: 1.1,
                      spacing: -0.3,
                      color: ink.withValues(alpha: back ? 0.8 : 1),
                    ),
                  ),
                ),
                // Its place among the three, in a dark round: the order is
                // the reader's, and the first of them opens the first day.
                AnimatedScale(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutBack,
                  scale: on ? 1 : 0,
                  child: Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.82),
                      shape: BoxShape.circle,
                    ),
                    child: out
                        ? const Icon(
                            Icons.close_rounded,
                            size: 14,
                            color: Colors.white,
                          )
                        : Text(
                            on ? '$order' : '',
                            style: AppText.body(
                              size: 12,
                              weight: FontWeight.w700,
                              height: 1,
                              color: Colors.white,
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

/// Rises and settles as the grid fills in, a tile after the one before.
class _TileIn extends StatefulWidget {
  const _TileIn({required this.child, required this.index});

  final Widget child;
  final int index;

  @override
  State<_TileIn> createState() => _TileInState();
}

class _TileInState extends State<_TileIn> with SingleTickerProviderStateMixin {
  late final Duration _delay = Duration(milliseconds: 30 + widget.index * 18);
  late final Duration _total = _delay + const Duration(milliseconds: 480);
  late final double _start = _delay.inMicroseconds / _total.inMicroseconds;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: _total,
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final double raw = ((_c.value - _start) / (1 - _start)).clamp(0, 1);
        final double t = Curves.easeOutCubic.transform(raw);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - t)),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
