/// The two things of a path that are answered on a line: a number to guess
/// and a claim to take a side on. They are the day's own cards
/// (daily_card_play.dart, daily_card_stance.dart), as large as the screen
/// and dealt one after the other: the place is chosen, locked in, and the
/// card says at once where everybody else is.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../analytics.dart';
import '../../explore/blocks/core/daily_card_block.dart' show DailyItem;
import '../../explore/blocks/core/daily_card_play.dart';
import '../../explore/blocks/core/daily_card_stance.dart';
import '../../sync/daily_says.dart';
import '../../widgets/pill_card_stack.dart' show kDeckMargin;
import '../acts.dart';
import 'stage.dart';
import '../../widgets/dress.dart' show Pad;

class LinePlay extends StatefulWidget {
  const LinePlay({super.key, required this.act, required this.stage})
    : assert(act is GuessAct || act is SideAct);

  final PathAct act;
  final ActStage stage;

  @override
  State<LinePlay> createState() => _LinePlayState();
}

class _LinePlayState extends State<LinePlay> {
  late final List<DailyItem> _items = switch (widget.act) {
    GuessAct(:final items) || SideAct(:final items) => items,
    _ => const [],
  };

  /// Where the reader began on each claim, said on this visit.
  final Map<String, double> _first = {};

  /// Null until it is known what was said before.
  int? _on;

  bool _isSaid(DailyItem item) => DailyPlayed.of(item.id) != null;

  @override
  void initState() {
    super.initState();
    DailySays.resend();
    if (DailyPlayed.known) {
      _open();
    } else {
      DailyPlayed.load().then((_) {
        if (mounted) setState(_open);
      });
    }
  }

  /// On the first not answered yet; all of them answered, from the start, to
  /// be looked at again.
  void _open() {
    final int at = _items.indexWhere((item) => !_isSaid(item));
    _on = at < 0 ? 0 : at;
    WidgetsBinding.instance.addPostFrameCallback((_) => _tell());
  }

  /// How far the reader is: every one behind them, and the one in front of
  /// them once it is answered.
  void _tell() {
    if (!mounted) return;
    final int behind = _items.where(_isSaid).length;
    if (behind == _items.length) {
      widget.stage.done();
    } else {
      widget.stage.at(behind);
    }
  }

  void _next() {
    final int on = _on!;
    if (on + 1 >= _items.length) return widget.stage.leave();
    HapticFeedback.selectionClick();
    setState(() => _on = on + 1);
  }

  Stance? _stance(DailyItem item) {
    final num? kept = DailyPlayed.of(item.id);
    if (kept == null) return null;
    final double at = placeAt(kept.round());
    return (first: _first[item.id] ?? at, at: at);
  }

  void _settle(DailyItem item, double at) {
    final bool fresh = !_isSaid(item);
    if (fresh) HapticFeedback.mediumImpact();
    _first.putIfAbsent(item.id, () => at);
    DailyPlayed.keep(item.id, hundredthOf(at));
    if (item.sayId case final String id) {
      DailySays.say('side', id, hundredthOf(at));
    }
    setState(() {});
    _tell();
    if (fresh) _note(item, hundredthOf(at));
  }

  void _note(DailyItem item, num said) => Analytics.capture('path act said', {
    'step': widget.act.id,
    'kind': widget.act.kind,
    'item': item.id,
    'said': said,
  });

  Future<void> _hear(DailyItem item, StanceWords words) async {
    HapticFeedback.lightImpact();
    final bool? onward = await Navigator.of(context).push(
      StancePage.route(
        item: item,
        words: words,
        of: () => _stance(item)!,
        onSettle: (at) => _settle(item, at),
        last: false,
      ),
    );
    if (onward == true && mounted) _next();
  }

  @override
  Widget build(BuildContext context) {
    final int? on = _on;
    if (on == null) return const SizedBox.shrink();
    final bool still = MediaQuery.disableAnimationsOf(context);
    return Pad(
      padding: const EdgeInsets.fromLTRB(kDeckMargin, 12, kDeckMargin, 12),
      child: LayoutBuilder(
        builder: (context, box) {
          final double big = bigFor(box.maxHeight);
          return AnimatedSwitcher(
            duration: Duration(milliseconds: still ? 0 : 520),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, t) => SlideTransition(
              position: Tween(
                // The one coming in from the right, the one done to the left.
                begin: Offset(child.key == ValueKey(_on) ? 1.08 : -1.08, 0),
                end: Offset.zero,
              ).animate(t),
              child: child,
            ),
            layoutBuilder: (now, before) => Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.none,
              children: [...before, ?now],
            ),
            child: KeyedSubtree(
              key: ValueKey(on),
              child: switch (widget.act) {
                GuessAct() => _guess(_items[on], big),
                _ => _side(_items[on], big),
              },
            ),
          );
        },
      ),
    );
  }

  Widget _guess(DailyItem item, double big) {
    String word(String key, String fallback) =>
        widget.stage.say('guess.$key', fallback);
    return GuessCard(
      here: widget.stage.app.remoteHere,
      item: item,
      colour: widget.stage.look.colour,
      big: big,
      words: (
        slide: word('slide', 'Slide to your guess'),
        lock: word('lock', 'Lock it in'),
        said: word('said', 'You said {n}'),
        away: word('away', 'off by {n}'),
        exact: word('exact', 'Spot on'),
        closer: word('closer', 'Closer than {n} of people'),
        first: word('first', 'You’re among the first to guess'),
        next: word('next', 'Next question'),
      ),
      onNext: _next,
      onGuess: (at) {
        _tell();
        _note(item, at);
      },
    );
  }

  Widget _side(DailyItem item, double big) {
    String word(String key, String fallback) =>
        widget.stage.say('side.$key', fallback);
    final StanceWords words = (
      slide: word('slide', 'Slide to where you stand'),
      places: [
        word('place1', 'I completely disagree'),
        word('place2', 'I mostly disagree'),
        word('place3', 'I see both sides'),
        word('place4', 'I mostly agree'),
        word('place5', 'I completely agree'),
      ],
      agree: word('agree', 'Agree'),
      disagree: word('disagree', 'Disagree'),
      before: word('forWord', 'The best case for'),
      against: word('againstWord', 'The best case against'),
      ask: word('askWord', 'Ask yourself'),
      next: word('next', 'Next question'),
      both: word('both', 'See both sides'),
      now: word('now', 'And now, where do you stand?'),
      moved: word('moved', 'You changed your mind'),
      lock: word('lock', 'Lock it in'),
      share: word('share', '{n} stand with you'),
      alone: word('alone', 'Nobody else stands here yet'),
      first: word('first', 'You’re among the first to say'),
    );
    return StanceTile(
      key: ValueKey('stance-${item.id}'),
      here: widget.stage.app.remoteHere,
      item: item,
      said: _stance(item),
      words: words,
      big: big,
      onSettle: (at) => _settle(item, at),
      onOpen: () => _hear(item, words),
      onNext: _next,
    );
  }
}
