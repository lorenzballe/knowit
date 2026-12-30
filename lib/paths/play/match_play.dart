/// Two columns, and the reader joins what goes together: a tap on one side,
/// a tap on the other. What is right slides together, up under the ones
/// found before it, and turns into one bar of the chapter's colour; why it
/// is right is told at the foot, and a tap on a bar tells it again.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import '../../theme.dart';
import '../../widgets/press_scale.dart';
import '../../widgets/scaled_text.dart';
import '../acts.dart';
import 'stage.dart';

class MatchPlay extends StatefulWidget {
  const MatchPlay({super.key, required this.act, required this.stage});

  final MatchAct act;
  final ActStage stage;

  @override
  State<MatchPlay> createState() => _MatchPlayState();
}

class _MatchPlayState extends State<MatchPlay> {
  /// The pairs in the order each column shows them, the found ones first.
  late List<int> _left, _right;

  /// The pairs found, in the order they were.
  final List<int> _found = [];

  /// The pairs not found at the first try.
  final Set<int> _missed = {};

  /// The tile waiting for its other half: its pair, and whether it stands on
  /// the left.
  ({int pair, bool left})? _held;

  /// The two that did not go together, and how many times that happened.
  (int, int)? _wrong;
  int _wrongs = 0;

  /// The pair the foot is telling of.
  int? _told;

  @override
  void initState() {
    super.initState();
    final int n = widget.act.count;
    final math.Random dice = math.Random(widget.act.id.hashCode);
    _left = [for (int i = 0; i < n; i++) i]..shuffle(dice);
    _right = [..._left];
    // No pair starts out side by side.
    do {
      _right.shuffle(dice);
    } while (n > 1 &&
        [for (int i = 0; i < n; i++) i].any((i) => _left[i] == _right[i]));
  }

  void _tap(int pair, {required bool left}) {
    if (_found.contains(pair)) {
      HapticFeedback.selectionClick();
      setState(() => _told = pair);
      return;
    }
    final ({int pair, bool left})? held = _held;
    if (held == null || held.left == left) {
      HapticFeedback.selectionClick();
      setState(() {
        // The one already held, tapped again, is put back.
        _held = held?.pair == pair && held?.left == left
            ? null
            : (pair: pair, left: left);
      });
      return;
    }
    if (held.pair != pair) {
      HapticFeedback.heavyImpact();
      setState(() {
        _missed.add(held.pair);
        _wrong = left ? (pair, held.pair) : (held.pair, pair);
        _wrongs++;
        _held = null;
      });
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() {
      _held = null;
      _wrong = null;
      _found.add(pair);
      _told = pair;
      for (final List<int> column in [_left, _right]) {
        column
          ..remove(pair)
          ..insert(_found.length - 1, pair);
      }
    });
    final int n = widget.act.count;
    if (_found.length == n) {
      widget.stage.done(n - _missed.length);
    } else {
      widget.stage.at(_found.length);
    }
  }

  @override
  Widget build(BuildContext context) {
    final MatchAct act = widget.act;
    final ActStage stage = widget.stage;
    final bool low = MediaQuery.sizeOf(context).height < 640;
    final MatchPair? told = switch (_told) {
      final int i => act.pairs[i],
      null => null,
    };
    return Pad(
      padding: EdgeInsets.fromLTRB(kActPad, low ? 14 : 26, kActPad, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ActAsk(act.ask, lines: 2),
          Gap(low ? 12 : 24),
          Expanded(child: LayoutBuilder(builder: _board)),
          Gap(low ? 6 : 14),
          ActFoot(
            text: told?.why ?? stage.say('match.how', 'Tap one on each side'),
            lead: told?.why == null ? null : told!.left,
            quiet: told?.why == null,
            next: context.l10n.pathContinue,
            colour: stage.look.colour,
            ink: stage.look.ink,
            onNext: _found.length == act.count ? stage.leave : null,
          ),
        ],
      ),
    );
  }

  Widget _board(BuildContext context, BoxConstraints box) {
    final int n = widget.act.count;
    final bool still = MediaQuery.disableAnimationsOf(context);
    final Duration glide = Duration(milliseconds: still ? 0 : 520);
    const double across = 10;
    final double down = box.maxHeight < 380 ? 7 : 10;
    // As tall as the board lets them, and no taller than a thumb asks.
    final double tall = ((box.maxHeight - down * (n - 1)) / n).clamp(40, 86);
    final double names = box.maxWidth * 0.4;
    Widget at(int slot, int pair, {required bool left}) {
      final bool found = _found.contains(pair);
      return AnimatedPositioned(
        key: ValueKey('match-${left ? 'left' : 'right'}-$pair'),
        duration: glide,
        curve: Curves.easeInOutCubicEmphasized,
        top: slot * (tall + down),
        height: tall,
        // Found, the two close up on each other, one a hair over the other:
        // side by side, a line of the page showed between them.
        left: left ? 0 : names + (found ? -1 : across),
        width: left ? names : box.maxWidth - names - (found ? -1 : across),
        child: ActShake(
          times: _wrong != null && pair == (left ? _wrong!.$1 : _wrong!.$2)
              ? _wrongs
              : 0,
          child: _tile(context, pair, left: left, found: found),
        ),
      );
    }

    return Stack(
      children: [
        for (final (int slot, int pair) in _right.indexed)
          at(slot, pair, left: false),
        for (final (int slot, int pair) in _left.indexed)
          at(slot, pair, left: true),
      ],
    );
  }

  Widget _tile(
    BuildContext context,
    int pair, {
    required bool left,
    required bool found,
  }) {
    final Palette p = context.p;
    final ActStage stage = widget.stage;
    final bool still = MediaQuery.disableAnimationsOf(context);
    final bool held = _held?.pair == pair && _held?.left == left;
    final Color ground = found
        ? stage.look.colour
        : held
        ? p.ink
        : p.surface;
    final Color ink = found
        ? stage.look.ink
        : held
        ? p.surface
        : p.ink;
    final MatchPair said = widget.act.pairs[pair];
    const Radius round = Radius.circular(16);
    const Radius square = Radius.zero;
    final double most = kActTile.value.toDouble();
    return Semantics(
      button: true,
      selected: held,
      child: PressScale(
        live: !found,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _tap(pair, left: left),
          child: AnimatedContainer(
            duration: Duration(milliseconds: still ? 0 : 240),
            curve: Curves.easeOutCubic,
            padding: margins(
              context,
              EdgeInsets.fromLTRB(left ? 14 : 13, 4, left ? 8 : 12, 4),
            ),
            decoration: BoxDecoration(
              color: ground,
              border: Border.all(
                color: found || held ? ground : actLine(context),
                width: 1.4,
              ),
              borderRadius: BorderRadius.horizontal(
                left: found && !left ? square : round,
                right: found && left ? square : round,
              ),
            ),
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: ink),
              duration: Duration(milliseconds: still ? 0 : 240),
              builder: (context, ink, _) => ScaledText(
                text: left ? said.left : said.right,
                min: 12,
                max: left ? most : most - 3.5,
                alignment: Alignment.centerLeft,
                even: true,
                styleFor: (size) => left
                    ? AppText.display(
                        size: size,
                        weight: FontWeight.w600,
                        height: 1.1,
                        spacing: -0.02 * size,
                        color: ink,
                      )
                    : AppText.body(
                        size: size,
                        weight: FontWeight.w500,
                        height: 1.25,
                        spacing: -0.1,
                        color: ink,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
