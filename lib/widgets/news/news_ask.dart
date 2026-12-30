/// Ask, on a story of the news: a question of the reader's own, answered by
/// Claude from the story as its page tells it (askCard, functions/src/
/// ask.ts), for Astute+.
///
/// Two ways in, one conversation. Under the story, a panel with the coach's
/// thin outline of every colour, the app's sign for somebody who answers:
/// three questions worth asking, and a box for one's own. At the page's
/// foot, a button beside Listen, there wherever the reader has got to. Both
/// open the same sheet: the question set as the page sets its own, the
/// answer as reading, and the next question under it.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../analytics.dart';
import '../../l10n/l10n.dart';
import '../../models/pill.dart';
import '../../remote/knobs.dart';
import '../../screens/journey_screen.dart' show CoachFrame;
import '../../state/app_state.dart';
import '../../sync/card_ask.dart';
import '../../theme.dart';
import '../ai_words_sheet.dart';
import '../deeper/pieces.dart' show DeeperTyping;
import '../deeper_sheet.dart' show cardAiOn;
import '../premium.dart';
import '../press_scale.dart';

abstract final class NewsAsk {
  /// Off until the server that answers about the news is out.
  static const RemoteFlag kOn = RemoteFlag('news.ask', fallback: false);

  /// Whose app this is. Set in main.dart; null, there is no Ask.
  static AppState? reader;

  /// Whether a story can be asked about.
  static bool on(BuildContext context) {
    final AppState? app = reader;
    if (app == null) return false;
    final String language = Localizations.localeOf(context).languageCode;
    return kOn.on(app.remoteContext(language)) && cardAiOn(app, language);
  }

  /// Opens the conversation about [pill], asking [first] straight away.
  static Future<void> open(
    BuildContext context,
    Pill pill, {
    NewsQuestion? first,
  }) async {
    final AppState? app = reader;
    if (app == null) return;
    unawaited(HapticFeedback.selectionClick());
    Analytics.capture('news ask opened', {
      'card': pill.id,
      'question': first?.name ?? 'own',
      'is_plus': app.isPlus,
    });
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x8C141416),
      builder: dressed(
        'sheet news ask',
        (_) => NewsAskSheet(app: app, pill: pill, first: first),
      ),
    );
  }
}

/// The questions the page offers. Their names are the server's (PRESETS,
/// functions/src/ask.ts).
enum NewsQuestion {
  matters,
  next,
  me;

  String words(AppLocalizations l) => switch (this) {
    NewsQuestion.matters => l.newsAskMatters,
    NewsQuestion.next => l.newsAskNext,
    NewsQuestion.me => l.newsAskMe,
  };
}

/// The panel under the story.
class NewsAskPanel extends StatelessWidget {
  const NewsAskPanel({super.key, required this.pill});

  final Pill pill;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    return CoachFrame(
      key: const ValueKey('news-ask-panel'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.newsAsk,
            style: AppText.display(
              size: 21,
              weight: FontWeight.w600,
              height: 1.2,
              spacing: -0.3,
              color: p.ink,
            ),
          ),
          const Gap(6),
          for (final NewsQuestion q in NewsQuestion.values)
            _Offer(
              question: q,
              onTap: () => NewsAsk.open(context, pill, first: q),
            ),
          const Gap(8),
          Semantics(
            button: true,
            child: GestureDetector(
              key: const ValueKey('news-ask-own'),
              behavior: HitTestBehavior.opaque,
              onTap: () => NewsAsk.open(context, pill),
              child: Container(
                height: 48,
                padding: margins(
                  context,
                  const EdgeInsets.symmetric(horizontal: 16),
                ),
                alignment: AlignmentDirectional.centerStart,
                decoration: BoxDecoration(
                  color: _field(p),
                  borderRadius: rounded(24),
                ),
                child: Text(
                  l.deeperAskHint,
                  style: AppText.body(size: 16, height: 1.2, color: p.inkMuted),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The ground of a box to write in.
Color _field(Palette p) =>
    p.isDark ? Color.lerp(p.surface, p.ink, 0.11)! : p.surface;

/// One question offered: its words and an arrow, a hairline under it.
class _Offer extends StatelessWidget {
  const _Offer({required this.question, required this.onTap});

  final NewsQuestion question;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Semantics(
      button: true,
      child: GestureDetector(
        key: ValueKey('news-ask-${question.name}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 50),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: p.line)),
          ),
          padding: margins(context, const EdgeInsets.symmetric(vertical: 12)),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  question.words(context.l10n),
                  style: AppText.body(
                    size: 16.5,
                    weight: FontWeight.w500,
                    height: 1.3,
                    color: p.ink,
                  ),
                ),
              ),
              const Gap.across(12),
              Icon(Icons.arrow_forward_rounded, size: 18, color: p.inkFaint),
            ],
          ),
        ),
      ),
    );
  }
}

/// A question and what came back; null while it is on its way.
class _Turn {
  _Turn(this.words, this.preset);

  final String words;
  final NewsQuestion? preset;
  AskResult? result;
}

/// The conversation about a story.
class NewsAskSheet extends StatefulWidget {
  const NewsAskSheet({
    super.key,
    required this.app,
    required this.pill,
    this.first,
  });

  final AppState app;
  final Pill pill;
  final NewsQuestion? first;

  @override
  State<NewsAskSheet> createState() => _NewsAskSheetState();
}

class _NewsAskSheetState extends State<NewsAskSheet> {
  final TextEditingController _box = TextEditingController();
  final FocusNode _focus = FocusNode();
  final ScrollController _scroll = ScrollController();
  final List<_Turn> _turns = [];

  bool get _busy => _turns.isNotEmpty && _turns.last.result == null;

  @override
  void initState() {
    super.initState();
    if (widget.first case final NewsQuestion q) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _send(q.words(context.l10n), preset: q);
      });
    }
  }

  @override
  void dispose() {
    _box.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send(String words, {NewsQuestion? preset}) async {
    final String text = words.trim();
    if (_busy || (preset == null && text.length < 3)) return;
    await requirePlus(context, widget.app, () async {
      if (!mounted) return;
      // A question of the reader's own goes to Claude only after a yes; on a
      // no it stays in the box. The ones offered are the app's words.
      if (preset == null && !await mayAskClaude(context, from: 'news')) return;
      if (!mounted || _busy) return;
      final _Turn turn = _Turn(text, preset);
      setState(() => _turns.add(turn));
      if (preset == null) _box.clear();
      _focus.unfocus();
      _toEnd();
      unawaited(_ask(turn));
    }, source: 'news ask');
  }

  Future<void> _ask(_Turn turn) async {
    // What was said before goes with the question, so that "why?" is one.
    final List<(String, String)> before = [
      for (final _Turn t in _turns)
        if (t != turn)
          if (t.result case AskAnswer(:final text)) (t.words, text),
    ];
    final DateTime start = DateTime.now();
    final AskResult result = await CardAsk.story(
      widget.pill.id,
      turn.words,
      preset: turn.preset?.name,
      before: turn.preset != null || before.length <= 3
          ? (turn.preset != null ? const [] : before)
          : before.sublist(before.length - 3),
      language: Localizations.localeOf(context).languageCode,
    );
    // Only how it went is said, never the words.
    Analytics.capture('news ask answered', {
      'card': widget.pill.id,
      'question': turn.preset?.name ?? 'own',
      'turn': _turns.length,
      'ok': result is AskAnswer,
      if (result case AskNone(:final why)) 'why_not': why.name,
      'ms': DateTime.now().difference(start).inMilliseconds,
    });
    if (!mounted) return;
    setState(() => turn.result = result);
    unawaited(HapticFeedback.lightImpact());
  }

  void _again(_Turn turn) {
    setState(() => turn.result = null);
    unawaited(_ask(turn));
  }

  /// Brings the question just sent to the top of what is seen.
  void _toEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(
      _scroll.position.maxScrollExtent,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final EdgeInsets keys = MediaQuery.viewInsetsOf(context);
    final EdgeInsets safe = MediaQuery.viewPaddingOf(context);
    final double tall = MediaQuery.sizeOf(context).height;
    final Set<NewsQuestion> asked = {for (final _Turn t in _turns) ?t.preset};
    final bool trouble = _turns.isNotEmpty && _turns.last.result is AskNone;
    return Pad(
      padding: EdgeInsets.only(bottom: keys.bottom),
      child: Container(
        key: const ValueKey('news-ask-sheet'),
        constraints: BoxConstraints(
          maxHeight: tall - safe.top - 24 - keys.bottom,
        ),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Gap(10),
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: p.lineStrong,
                  borderRadius: rounded(2),
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                controller: _scroll,
                padding: margins(
                  context,
                  const EdgeInsets.fromLTRB(22, 22, 22, 20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_turns.isEmpty)
                      Text(
                        l.newsAsk,
                        style: AppText.display(
                          size: 28,
                          weight: FontWeight.w600,
                          height: 1.15,
                          spacing: -0.7,
                          color: p.ink,
                        ),
                      ),
                    for (final (int i, _Turn t) in _turns.indexed) ...[
                      if (i > 0)
                        Pad(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Container(height: 1, color: p.line),
                        ),
                      _TurnView(turn: t, onRetry: () => _again(t)),
                    ],
                    if (!_busy && !trouble) ...[
                      Gap(_turns.isEmpty ? 10 : 22),
                      for (final NewsQuestion q in NewsQuestion.values)
                        if (!asked.contains(q))
                          _Offer(
                            question: q,
                            onTap: () => _send(q.words(l), preset: q),
                          ),
                    ],
                  ],
                ),
              ),
            ),
            Pad(
              padding: EdgeInsets.fromLTRB(
                16,
                4,
                16,
                keys.bottom > 0 ? 12 : safe.bottom + 10,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Box(
                    controller: _box,
                    focus: _focus,
                    hint: _turns.isEmpty ? l.deeperAskHint : l.newsAskMore,
                    busy: _busy,
                    locked: !widget.app.isPlus,
                    onSend: () => _send(_box.text),
                  ),
                  if (keys.bottom == 0) ...[
                    const Gap(10),
                    Text(
                      l.newsAskNote,
                      textAlign: TextAlign.center,
                      style: AppText.body(
                        size: 12,
                        height: 1.35,
                        color: p.inkFaint,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A question, set as the page sets its own, and the answer to read.
class _TurnView extends StatelessWidget {
  const _TurnView({required this.turn, required this.onRetry});

  final _Turn turn;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          turn.words,
          style: AppText.display(
            size: 24,
            weight: FontWeight.w600,
            height: 1.22,
            spacing: -0.4,
            color: p.ink,
          ),
        ),
        const Gap(14),
        AnimatedSize(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: switch (turn.result) {
            null => Align(
              alignment: AlignmentDirectional.centerStart,
              child: DeeperTyping(colour: p.inkMuted),
            ),
            AskAnswer(:final text) => _Rise(
              child: SelectableText(
                text,
                style: AppText.body(
                  size: 17,
                  height: 1.55,
                  color: p.ink.withValues(alpha: 0.9),
                ),
              ),
            ),
            AskNone(:final why) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  switch (why) {
                    AskWhyNot.tomorrow => l.deeperTomorrow,
                    AskWhyNot.declined => l.deeperDeclined,
                    AskWhyNot.plus => l.deeperPlusOnly,
                    AskWhyNot.unavailable => l.deeperUnavailable,
                    AskWhyNot.paused => l.deeperPaused,
                    AskWhyNot.later => l.deeperTryAgain,
                  },
                  style: AppText.body(
                    size: 16.5,
                    height: 1.45,
                    color: p.inkMuted,
                  ),
                ),
                if (why == AskWhyNot.later)
                  Semantics(
                    button: true,
                    child: GestureDetector(
                      key: const ValueKey('news-ask-again'),
                      behavior: HitTestBehavior.opaque,
                      onTap: onRetry,
                      child: Pad(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        child: Text(
                          l.deeperRetry,
                          style: AppText.body(
                            size: 16,
                            weight: FontWeight.w700,
                            color: p.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          },
        ),
      ],
    );
  }
}

/// [child], coming up into place once; still where motion is unwanted.
class _Rise extends StatelessWidget {
  const _Rise({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 10 * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// The box to write in, and the button that sends it.
class _Box extends StatelessWidget {
  const _Box({
    required this.controller,
    required this.focus,
    required this.hint,
    required this.busy,
    required this.locked,
    required this.onSend,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final String hint;
  final bool busy;
  final bool locked;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    return Container(
      padding: margins(context, const EdgeInsets.fromLTRB(18, 5, 5, 5)),
      decoration: BoxDecoration(
        color: p.isDark ? _field(p) : p.surfaceRaised,
        borderRadius: rounded(27),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              key: const ValueKey('news-ask-box'),
              controller: controller,
              focusNode: focus,
              minLines: 1,
              maxLines: 4,
              maxLength: CardAsk.maxText,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              cursorColor: p.ink,
              style: AppText.body(size: 16.5, height: 1.35, color: p.ink),
              decoration: InputDecoration(
                hintText: hint,
                hintMaxLines: 1,
                hintStyle: AppText.body(
                  size: 16.5,
                  height: 1.35,
                  color: p.inkMuted,
                ),
                counterText: '',
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 11),
              ),
            ),
          ),
          const Gap.across(8),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              final bool ready = !busy && value.text.trim().length >= 3;
              return Semantics(
                button: true,
                enabled: ready,
                label: l.newsAsk,
                child: GestureDetector(
                  key: const ValueKey('news-ask-send'),
                  behavior: HitTestBehavior.opaque,
                  onTap: ready ? onSend : null,
                  child: PressScale(
                    live: ready,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: ready ? p.inverse : p.line,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        locked
                            ? Icons.lock_rounded
                            : Icons.arrow_upward_rounded,
                        size: locked ? 18 : 22,
                        color: ready ? p.onInverse : p.inkFaint,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
