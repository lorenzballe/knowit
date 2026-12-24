/// The pages a course is walked on, one after the other on one screen: its
/// questions, the bank's cards, and the rule each step leaves.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../data/genre_names.dart' show languageOf;
import '../l10n/l10n.dart';
import '../remote/remote_screens.dart' show remoteText;
import '../theme.dart';
import '../widgets/chunky.dart';
import '../widgets/fit_text.dart';
import '../widgets/ui.dart' show ScreenView;
import 'goals.dart';
import 'goals_screens.dart' show GoalPicture;

const Color _night = Color(0xFF10100C);

/// Shows [pages] in turn; pops true once the last is done, null if left.
class GoalRun extends StatefulWidget {
  const GoalRun({super.key, required this.pages});

  /// Each given the way on to the next.
  final List<Widget Function(BuildContext context, VoidCallback next)> pages;

  static Future<bool> open(
    BuildContext context,
    List<Widget Function(BuildContext context, VoidCallback next)> pages,
  ) async =>
      await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          fullscreenDialog: true,
          builder: (_) => GoalRun(pages: pages),
        ),
      ) ??
      false;

  @override
  State<GoalRun> createState() => _GoalRunState();
}

class _GoalRunState extends State<GoalRun> {
  int _at = 0;

  void _next(int from) {
    if (from != _at || !mounted) return;
    if (_at == widget.pages.length - 1) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _at++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final int at = _at;
    return ScreenView(
      name: 'goal run',
      child: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 260),
        child: KeyedSubtree(
          key: ValueKey(at),
          child: widget.pages[at](context, () => _next(at)),
        ),
      ),
    );
  }
}

/// The close at the top of a course's page, and how far it is.
class _Top extends StatelessWidget {
  const _Top({required this.ink, this.at = 0, this.of = 0});

  final Color ink;
  final int at;
  final int of;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 44,
    child: Row(
      children: [
        Semantics(
          button: true,
          label: MaterialLocalizations.of(context).closeButtonLabel,
          child: GestureDetector(
            key: const ValueKey('goal-close'),
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).maybePop(),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Icon(Icons.close_rounded, size: 28, color: ink),
              ),
            ),
          ),
        ),
        for (int i = 0; i < of; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                color: i <= at ? ink : ink.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

/// One of a course's questions, the whole screen in the course's colour.
///
/// With [verdict] the answer is judged at once and explained. Without, it is
/// only taken: before a course, because its step answers it. [given] is an answer already given, now
/// judged.
class GoalAskPage extends StatefulWidget {
  const GoalAskPage({
    super.key,
    required this.goal,
    required this.ask,
    required this.onDone,
    this.at = 0,
    this.of = 0,
    this.verdict = false,
    this.given,
  });

  final GoalPath goal;
  final GoalAsk ask;
  final int at;
  final int of;
  final bool verdict;
  final int? given;
  final ValueChanged<int> onDone;

  @override
  State<GoalAskPage> createState() => _GoalAskPageState();
}

class _GoalAskPageState extends State<GoalAskPage> {
  late int? _said = widget.given;

  bool get _judged => _said != null && (widget.verdict || widget.given != null);

  Future<void> _say(int i) async {
    if (_said != null) return;
    setState(() => _said = i);
    if (widget.verdict) {
      i == widget.ask.answer
          ? HapticFeedback.mediumImpact()
          : HapticFeedback.lightImpact();
      return;
    }
    HapticFeedback.selectionClick();
    await Future<void>.delayed(const Duration(milliseconds: 380));
    if (mounted) widget.onDone(i);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final String lang = languageOf(l);
    final Color ink = widget.goal.ink;
    final int right = widget.ask.answer;

    Widget option(int i) {
      final bool said = _said == i;
      final bool good = _judged && i == right;
      final bool light = good || (said && !_judged);
      final bool dim = _judged && !good && !said;
      final Color words = light ? _night : Colors.white;
      return Semantics(
        button: _said == null,
        selected: said,
        child: GestureDetector(
          key: ValueKey('ask-$i'),
          onTap: _said == null ? () => _say(i) : null,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: dim ? 0.38 : 1,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              constraints: const BoxConstraints(minHeight: 66),
              padding: const EdgeInsets.fromLTRB(20, 14, 16, 14),
              decoration: BoxDecoration(
                color: light ? Colors.white : _night,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      remoteText(widget.ask.options[i], lang) ?? '',
                      style: AppText.body(
                        size: 18,
                        weight: FontWeight.w600,
                        height: 1.25,
                        color: words,
                      ),
                    ),
                  ),
                  if (_judged && (good || said)) ...[
                    const SizedBox(width: 10),
                    Icon(
                      good ? Icons.check_circle_rounded : Icons.cancel_rounded,
                      size: 26,
                      color: words,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: widget.goal.color,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Top(ink: ink, at: widget.at, of: widget.of),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: box.maxHeight),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 14, bottom: 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (widget.given != null) ...[
                                  Text(
                                    l.goalSaid,
                                    style: AppText.body(
                                      size: 16,
                                      weight: FontWeight.w700,
                                      color: ink,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                ],
                                Semantics(
                                  header: true,
                                  child: Text(
                                    remoteText(widget.ask.question, lang) ?? '',
                                    style: AppText.display(
                                      size: box.maxHeight < 560 ? 26 : 33,
                                      weight: FontWeight.w600,
                                      height: 1.12,
                                      spacing: -0.8,
                                      color: ink,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (
                                int i = 0;
                                i < widget.ask.options.length;
                                i++
                              ) ...[
                                if (i > 0) const SizedBox(height: 8),
                                option(i),
                              ],
                              if (_judged) ...[
                                const SizedBox(height: 18),
                                Text(
                                  remoteText(widget.ask.why, lang) ?? '',
                                  key: const ValueKey('ask-why'),
                                  style: AppText.body(
                                    size: 18,
                                    weight: FontWeight.w500,
                                    height: 1.4,
                                    color: ink,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (_judged) ...[
                const SizedBox(height: 18),
                ChunkyButton(
                  key: const ValueKey('goal-next'),
                  label: l.goalGoOn,
                  fill: ink,
                  ink: widget.goal.color,
                  height: 54,
                  onPressed: () => widget.onDone(_said!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// What a step leaves: its rule, as large as it goes, and when to use it.
class GoalRulePage extends StatelessWidget {
  const GoalRulePage({
    super.key,
    required this.goal,
    required this.step,
    required this.onNext,
  });

  final GoalPath goal;
  final int step;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final String lang = languageOf(l);
    final GoalStep s = goal.steps[step];
    final Color ink = goal.ink;
    return Scaffold(
      backgroundColor: goal.color,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Top(ink: ink),
              const SizedBox(height: 14),
              Semantics(
                header: true,
                child: FitText(
                  remoteText(s.rule, lang) ?? '',
                  maxLines: 5,
                  minSize: 28,
                  wholeWords: true,
                  style: AppText.display(
                    size: MediaQuery.sizeOf(context).height < 640 ? 34 : 46,
                    weight: FontWeight.w600,
                    height: 1.03,
                    spacing: -1.7,
                    color: ink,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: (s.art ?? goal.art) == null
                      ? const SizedBox()
                      : GoalPicture(goal: goal, art: s.art),
                ),
              ),
              Text(
                remoteText(s.use, lang) ?? '',
                style: AppText.body(
                  size: 20,
                  weight: FontWeight.w600,
                  height: 1.3,
                  color: ink,
                ),
              ),
              const SizedBox(height: 20),
              ChunkyButton(
                key: const ValueKey('goal-next'),
                label: l.goalTry,
                fill: ink,
                ink: goal.color,
                height: 54,
                onPressed: onNext,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
