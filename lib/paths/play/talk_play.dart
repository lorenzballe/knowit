/// A talk to practise: what the other person says, in a bubble of the
/// chapter's colour, and the things that could be answered under it. The one
/// chosen is said, what comes of it is told at the foot, and the best of
/// them lights up; the others can be tried too, to see where they would have
/// led.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import '../../remote/knobs.dart';
import '../../theme.dart';
import '../../widgets/press_scale.dart';
import '../../widgets/scaled_text.dart';
import '../acts.dart';
import 'stage.dart';

/// How large what the other person says can be set (`act.talk`).
const RemoteNumber kActTalk = RemoteNumber(
  'act.talk',
  fallback: 42,
  min: 24,
  max: 60,
);

class TalkPlay extends StatefulWidget {
  const TalkPlay({super.key, required this.act, required this.stage});

  final TalkAct act;
  final ActStage stage;

  @override
  State<TalkPlay> createState() => _TalkPlayState();
}

class _TalkPlayState extends State<TalkPlay> {
  int _on = 0, _right = 0;

  /// The reply given, and the one the foot is telling of.
  int? _said, _told;

  void _reply(int i) {
    final TalkTurn turn = widget.act.turns[_on];
    if (_said != null) {
      if (_told == i) return;
      HapticFeedback.selectionClick();
      setState(() => _told = i);
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() {
      _said = _told = i;
      if (turn.replies[i].best) _right++;
    });
    if (_on == widget.act.count - 1) {
      widget.stage.done(_right);
    } else {
      widget.stage.at(_on + 1);
    }
  }

  void _next() {
    if (_on == widget.act.count - 1) return widget.stage.leave();
    setState(() {
      _on++;
      _said = _told = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ActStage stage = widget.stage;
    final bool low = MediaQuery.sizeOf(context).height < 640;
    final bool still = MediaQuery.disableAnimationsOf(context);
    final TalkTurn turn = widget.act.turns[_on];
    return Padding(
      padding: EdgeInsets.fromLTRB(kActPad, low ? 12 : 24, kActPad, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: Duration(milliseconds: still ? 0 : 460),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: const Interval(0.6, 1),
              transitionBuilder: (child, t) => FadeTransition(
                opacity: t,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, 0.06),
                    end: Offset.zero,
                  ).animate(t),
                  child: child,
                ),
              ),
              layoutBuilder: (now, before) => Stack(
                fit: StackFit.expand,
                children: [...before, ?now],
              ),
              child: _Turn(
                key: ValueKey('talk-turn-$_on'),
                who: widget.act.who,
                turn: turn,
                said: _said,
                told: _told,
                stage: stage,
                onReply: _reply,
              ),
            ),
          ),
          SizedBox(height: low ? 6 : 14),
          ActFoot(
            text: _told == null
                ? stage.say('talk.how', 'What do you say?')
                : turn.replies[_told!].then,
            quiet: _told == null,
            next: context.l10n.pathContinue,
            colour: stage.look.colour,
            ink: stage.look.ink,
            onNext: _said == null ? null : _next,
          ),
        ],
      ),
    );
  }
}

/// One turn of it: the bubble, and the replies under it.
class _Turn extends StatelessWidget {
  const _Turn({
    super.key,
    required this.who,
    required this.turn,
    required this.said,
    required this.told,
    required this.stage,
    required this.onReply,
  });

  final String who;
  final TalkTurn turn;
  final int? said, told;
  final ActStage stage;
  final ValueChanged<int> onReply;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final bool low = MediaQuery.sizeOf(context).height < 640;
    TextStyle voice(double size) => AppText.display(
      size: size,
      weight: FontWeight.w600,
      height: 1.07,
      spacing: -0.026 * size,
      color: stage.look.ink,
    );
    return LayoutBuilder(
      builder: (context, box) {
        final int n = turn.replies.length;
        final double gap = low ? 7 : 10, apart = low ? 12 : 22;
        final double pad = low ? 16 : 22;
        const double tail = 13;
        final double name = MediaQuery.textScalerOf(context).scale(16) * 1.3;
        final double least = low ? 46 : 62;
        final double room =
            box.maxHeight - name - 8 - tail - apart - n * least - (n - 1) * gap;
        final double wide = box.maxWidth - 2 * pad;
        final ({double size, double height}) set = typeFor(
          context,
          turn.says,
          styleFor: voice,
          max: kActTalk.value.toDouble(),
          min: 17,
          width: wide,
          height: math.max(40, room - 2 * pad),
        );
        final double bubble = set.height + 2 * pad;
        // The replies take some of what the bubble leaves, up to a thumb and
        // a half each.
        final double each = math.min(
          low ? 58 : 78,
          least + math.max(0, room - bubble) / n,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: name,
              child: Text(
                who,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(
                  size: 16,
                  weight: FontWeight.w600,
                  height: 1.3,
                  spacing: -0.1,
                  color: p.inkMuted,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Semantics(
              container: true,
              liveRegion: true,
              child: CustomPaint(
                painter: _Bubble(stage.look.colour, tail: tail),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(pad, pad, pad, pad + tail),
                  child: SizedBox(
                    width: wide,
                    child: Text(turn.says, style: voice(set.size)),
                  ),
                ),
              ),
            ),
            const Spacer(),
            for (final (int i, TalkReply reply) in turn.replies.indexed) ...[
              if (i > 0) SizedBox(height: gap),
              SizedBox(
                height: each,
                child: _reply(context, i, reply),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _reply(BuildContext context, int i, TalkReply reply) {
    final Palette p = context.p;
    final bool still = MediaQuery.disableAnimationsOf(context);
    final bool lit = said != null && reply.best;
    final bool held = told == i && !lit;
    final Color ground = lit
        ? stage.look.colour
        : held
        ? p.ink
        : p.surface;
    final Color ink = lit
        ? stage.look.ink
        : held
        ? p.surface
        : said != null
        ? p.inkMuted
        : p.ink;
    final Duration turn = Duration(milliseconds: still ? 0 : 280);
    return Semantics(
      button: true,
      selected: told == i,
      child: PressScale(
        live: true,
        child: GestureDetector(
          key: ValueKey('talk-reply-$i'),
          behavior: HitTestBehavior.opaque,
          onTap: () => onReply(i),
          child: AnimatedContainer(
            duration: turn,
            curve: Curves.easeOutCubic,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
            decoration: BoxDecoration(
              color: ground,
              border: Border.all(
                color: lit || held ? ground : actLine(context),
                width: 1.4,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: ink),
              duration: turn,
              builder: (context, ink, _) => ScaledText(
                text: reply.text,
                min: 12.5,
                max: kActTile.value.toDouble(),
                alignment: Alignment.centerLeft,
                even: true,
                styleFor: (size) => AppText.body(
                  size: size,
                  weight: FontWeight.w600,
                  height: 1.24,
                  spacing: -0.2,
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

/// What somebody says: a bubble with its tail at the lower left.
class _Bubble extends CustomPainter {
  const _Bubble(this.colour, {required this.tail});

  final Color colour;
  final double tail;

  @override
  void paint(Canvas canvas, Size size) {
    final double foot = size.height - tail;
    final Paint fill = Paint()..color = colour;
    canvas
      ..drawRRect(
        RRect.fromLTRBR(0, 0, size.width, foot, const Radius.circular(26)),
        fill,
      )
      ..drawPath(
        Path()
          ..moveTo(26, foot - 2)
          ..lineTo(26, size.height - 3)
          ..quadraticBezierTo(26, size.height + 1, 29.5, size.height - 1.6)
          ..lineTo(48, foot - 2)
          ..close(),
        fill,
      );
  }

  @override
  bool shouldRepaint(_Bubble old) => old.colour != colour || old.tail != tail;
}
