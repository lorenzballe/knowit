import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/topics.dart' show inkOn, topicKeyForName;
import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../state/personal_answers.dart';
import '../theme.dart';
import '../widgets/fit_text.dart';
import '../widgets/subject_icon.dart';
import '../widgets/ui.dart' show SkipCorner;
import 'mix_screen.dart' show FirstRunButton, MixSubject, kMixSubjects;

/// The first run's second step where `firstRun.contact` is on, right after
/// the one card played: two covers, and the reader taps the one they would
/// open. A few pairs, each of two subjects, and Neither under them.
///
/// What a tap does is small and real: the subject tapped comes up lit on
/// the next page (the three loved, lib/screens/loves_screen.dart), where
/// the reader says it outright or corrects it. What is said plainly counts
/// for more than what is read off a tap, so the taps only propose.
class FirstPairsScreen extends StatefulWidget {
  const FirstPairsScreen({
    super.key,
    required this.cards,
    required this.onDone,
  });

  /// The covers, two by two: an odd one at the end is left out.
  final List<Pill> cards;

  /// Called with the subjects tapped, by topic key, in the order they
  /// were, once every pair is answered or the page is skipped.
  final ValueChanged<List<String>> onDone;

  @override
  State<FirstPairsScreen> createState() => _FirstPairsScreenState();
}

class _FirstPairsScreenState extends State<FirstPairsScreen> {
  int _pair = 0;

  /// The cover just tapped, while it stands a moment before the next pair.
  int? _tapped;
  final List<String> _picked = [];

  int get _pairs => widget.cards.length ~/ 2;

  void _pick(int? side) {
    if (_tapped != null) return;
    if (side == null) {
      HapticFeedback.selectionClick();
      _next();
      return;
    }
    HapticFeedback.lightImpact();
    final String? key = topicKeyForName(widget.cards[_pair * 2 + side].topic);
    if (key != null && !_picked.contains(key)) _picked.add(key);
    setState(() => _tapped = side);
    Timer(const Duration(milliseconds: 420), _next);
  }

  void _next() {
    if (!mounted) return;
    if (_pair + 1 >= _pairs) {
      widget.onDone(List.of(_picked));
      return;
    }
    setState(() {
      _pair++;
      _tapped = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final Pill a = widget.cards[_pair * 2];
    final Pill b = widget.cards[_pair * 2 + 1];
    return Theme(
      data: buildAstutoTheme(Brightness.dark),
      child: Scaffold(
        key: const ValueKey('first-pairs'),
        backgroundColor: Colors.black,
        body: Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            safe.top > 14 ? safe.top : 14,
            18,
            math.max(safe.bottom, 16) + 4,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: SkipCorner.heightOf(context),
                child: SkipCorner(
                  key: const ValueKey('first-pairs-skip'),
                  onTap: () => widget.onDone(List.of(_picked)),
                  color: Colors.white,
                  inset: 18,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l.firstPairsTitle,
                style: AppText.display(
                  size: 30,
                  weight: FontWeight.w600,
                  height: 1.08,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l.firstPairsBody,
                style: AppText.body(
                  size: 15,
                  height: 1.3,
                  color: Colors.white.withValues(alpha: 0.62),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  switchInCurve: Curves.easeOutCubic,
                  child: Column(
                    key: ValueKey('pair-$_pair'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _cover(a, 0)),
                      const SizedBox(height: 12),
                      Expanded(child: _cover(b, 1)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _pairs; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _pair ? 22 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(
                          alpha: i <= _pair ? 0.9 : 0.24,
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Semantics(
                button: true,
                child: GestureDetector(
                  key: const ValueKey('first-pairs-neither'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _pick(null),
                  child: SizedBox(
                    height: 46,
                    child: Center(
                      child: Text(
                        l.firstPairsNeither,
                        style: AppText.label(
                          size: 15,
                          color: Colors.white.withValues(alpha: 0.72),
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
    );
  }

  Widget _cover(Pill pill, int side) {
    final bool chosen = _tapped == side;
    final bool passed = _tapped != null && !chosen;
    return Semantics(
      button: true,
      label: pill.question,
      child: GestureDetector(
        key: ValueKey('first-pairs-cover-$side'),
        onTap: () => _pick(side),
        child: AnimatedScale(
          scale: chosen ? 1.02 : (passed ? 0.97 : 1),
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: passed ? 0.28 : 1,
            duration: const Duration(milliseconds: 220),
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: pill.color,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Stack(
                children: [
                  // The subject's mark, drawn large and faint in the corner
                  // the line leaves empty.
                  Positioned(
                    right: -26,
                    bottom: -30,
                    child: ExcludeSemantics(
                      child: SubjectIcon(
                        subject: pill.topic,
                        size: 170,
                        ink: pill.ink.withValues(alpha: 0.10),
                        stroke: 1.4,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                    child: _coverText(pill),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _coverText(Pill pill) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          SubjectIcon(subject: pill.topic, size: 16, ink: pill.ink),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              context.l10n.subjectOf(pill.topic).toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.label(
                size: 12,
                spacing: 1.3,
                color: pill.ink.withValues(alpha: 0.82),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),
      Expanded(
        child: Align(
          alignment: Alignment.topLeft,
          child: ExcludeSemantics(
            child: FitText(
              pill.question,
              maxLines: 5,
              minSize: 16,
              wholeWords: true,
              style: AppText.display(
                size: 28,
                weight: FontWeight.w600,
                height: 1.08,
                color: pill.ink,
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

/// The first run's last page where `firstRun.contact` is on: what the app
/// understood, said back in two lines the reader can correct, and the one
/// question that is about tomorrow — when the reminder should come.
class FirstMirrorScreen extends StatefulWidget {
  const FirstMirrorScreen({
    super.key,
    required this.loved,
    required this.onDone,
    required this.onFix,
    this.askWhen = true,
  });

  /// Whether the page asks when tomorrow's reminder should come: not when
  /// the few questions before it already did.
  final bool askWhen;

  /// The subjects loved, by topic key, in their order.
  final List<String> loved;

  /// Called with the time of day picked, or null when none was.
  final ValueChanged<ReadWhen?> onDone;

  /// Back to the three loved, to change them.
  final VoidCallback onFix;

  @override
  State<FirstMirrorScreen> createState() => _FirstMirrorScreenState();
}

class _FirstMirrorScreenState extends State<FirstMirrorScreen> {
  ReadWhen? _when;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final String names = [
      for (final String key in widget.loved) l.subjectName(key),
    ].join(', ');
    final List<(ReadWhen, String)> times = [
      (ReadWhen.morning, l.reminderAskMorning),
      (ReadWhen.lunch, l.reminderAskLunch),
      (ReadWhen.evening, l.reminderAskEvening),
    ];
    return Theme(
      data: buildAstutoTheme(Brightness.dark),
      child: Scaffold(
        key: const ValueKey('first-mirror'),
        backgroundColor: Colors.black,
        body: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  22,
                  (safe.top > 14 ? safe.top : 14) + 28,
                  22,
                  math.max(safe.bottom, 16) + 4,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l.firstMirrorTitle,
                          style: AppText.display(
                            size: 32,
                            weight: FontWeight.w600,
                            height: 1.08,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 26),
                        if (widget.loved.isEmpty)
                          _line(l.firstMirrorOpen, strong: true)
                        else
                          Semantics(
                            label: l.firstMirrorLoves(names),
                            child: ExcludeSemantics(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (final List<String> row in _rows()) ...[
                                    Row(
                                      children: [
                                        for (final (int i, String key)
                                            in row.indexed) ...[
                                          if (i > 0) const SizedBox(width: 8),
                                          Expanded(
                                            child: _subject(
                                              key,
                                              l.subjectName(key),
                                              half: row.length > 1,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: 6),
                        _line(l.firstMirrorToday),
                        const SizedBox(height: 6),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Semantics(
                            button: true,
                            child: GestureDetector(
                              key: const ValueKey('first-mirror-fix'),
                              behavior: HitTestBehavior.opaque,
                              onTap: widget.onFix,
                              child: SizedBox(
                                height: 46,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    l.firstMirrorFix,
                                    style: AppText.label(
                                      size: 15,
                                      color: Colors.white.withValues(
                                        alpha: 0.72,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 24),
                        if (widget.askWhen) ...[
                          Text(
                            l.firstMirrorWhen,
                            style: AppText.display(
                              size: 22,
                              weight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              for (var i = 0; i < times.length; i++) ...[
                                if (i > 0) const SizedBox(width: 8),
                                Expanded(
                                  child: _time(times[i].$1, times[i].$2),
                                ),
                              ],
                            ],
                          ),
                        ],
                        const SizedBox(height: 22),
                        FirstRunButton(
                          key: const ValueKey('first-mirror-done'),
                          label: l.startReading,
                          onTap: () => widget.onDone(_when),
                        ),
                      ],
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

  /// The loved as they are laid: one a row, or two by two where the server
  /// lets a reader love more than three (`firstRun.lovesMost`), so the page is
  /// no taller and its button stays on the first screen.
  List<List<String>> _rows() {
    final List<String> loved = widget.loved;
    final int across = loved.length > 3 ? 2 : 1;
    return [
      for (int i = 0; i < loved.length; i += across)
        loved.sublist(i, math.min(i + across, loved.length)),
    ];
  }

  Widget _subject(String key, String name, {bool half = false}) {
    final MixSubject? s = kMixSubjects.where((s) => s.key == key).firstOrNull;
    final Color colour = s?.color ?? Colors.white;
    final Color ink = inkOn(colour);
    return Container(
      height: 68,
      padding: EdgeInsets.symmetric(horizontal: half ? 15 : 20),
      decoration: BoxDecoration(
        color: colour,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          SubjectIcon(subject: s?.name ?? name, size: half ? 21 : 24, ink: ink),
          SizedBox(width: half ? 10 : 14),
          Expanded(
            child: FitText(
              name,
              maxLines: 1,
              minSize: half ? 13 : 16,
              ellipsis: true,
              style: AppText.display(
                size: half ? 19 : 24,
                weight: FontWeight.w600,
                color: ink,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(String text, {bool strong = false}) => Container(
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: strong ? 0.14 : 0.08),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Text(
      text,
      style: strong
          ? AppText.display(
              size: 21,
              weight: FontWeight.w600,
              height: 1.18,
              color: Colors.white,
            )
          : AppText.body(
              size: 16,
              height: 1.35,
              color: Colors.white.withValues(alpha: 0.82),
            ),
    ),
  );

  Widget _time(ReadWhen when, String label) {
    final bool on = _when == when;
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        key: ValueKey('first-mirror-${when.name}'),
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _when = on ? null : when);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 52,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: on ? Colors.white : Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(18),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: AppText.label(
                size: 15,
                color: on ? Colors.black : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
