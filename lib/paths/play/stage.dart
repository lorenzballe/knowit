/// What every step to read or to do has in common, whatever is in it: the
/// screen's colours and its bar, the question it opens on, and its foot,
/// where what has just come of it is told beside the round arrow that goes
/// on. What one says of itself ("Tap one on each side") is in the remote
/// document (`remote/steps.json`, `words`), and so is every size here
/// (docs/REMOTE.md, "Steps").
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../remote/knobs.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/fit_text.dart';
import '../../widgets/press_scale.dart';
import '../../widgets/scaled_text.dart';
import '../acts.dart' show actWord;
import '../path_steps.dart' show PathLook;

/// How large the question at the head of a step is set (`act.title`).
const RemoteNumber kActTitle = RemoteNumber(
  'act.title',
  fallback: 31,
  min: 22,
  max: 42,
);

/// How large the words at its foot are, at the most (`act.why`).
const RemoteNumber kActWhy = RemoteNumber(
  'act.why',
  fallback: 17,
  min: 13,
  max: 22,
);

/// How large the words of its tiles are, at the most (`act.tile`).
const RemoteNumber kActTile = RemoteNumber(
  'act.tile',
  fallback: 19,
  min: 14,
  max: 26,
);

/// How tall its foot is (`act.foot`).
const RemoteNumber kActFoot = RemoteNumber(
  'act.foot',
  fallback: 96,
  min: 64,
  max: 160,
);

/// The margin a step keeps from the screen's edges.
const double kActPad = 24;

/// The step after this one: its name, and the way straight to it.
typedef ActNext = ({String title, VoidCallback go});

/// The place a step is played on, as its screen gives it (act_screen.dart).
class ActStage {
  const ActStage({
    required this.app,
    required this.look,
    required this.language,
    required this.wash,
    required this.ground,
    required this.at,
    required this.done,
    required this.leave,
    this.title,
    this.place,
    this.sign,
    this.over,
    this.free,
    this.open,
    this.next,
    this.back,
  });

  final AppState app;

  /// The chapter's colour, and the ink that goes on it.
  final PathLook look;

  /// The reader's language.
  final String language;

  /// How far the whole screen has taken the chapter's colour, 0 to 1.
  final ValueNotifier<double> wash;

  /// The colour a page of ours has put the whole screen in, and how long the
  /// turn to it is; null for the screen's own.
  final ValueNotifier<({Color colour, Duration turn})?> ground;

  /// Says how many of its things are behind the reader.
  final void Function(num things) at;

  /// Says that all of it is done, and how many were right at the first try,
  /// where that is told; or [each] of them, in their order.
  final void Function([int? right, List<bool>? each]) done;

  /// On to what stands after it.
  final VoidCallback leave;

  /// The step's own name.
  final String? title;

  /// Where it stands in its chapter and how long it takes, for the first
  /// thing it shows ("Step 1 of 5 · 6 min").
  final String? place;

  /// The chapter's own sign, for a first screen with nothing else to see.
  final Widget? sign;

  /// What stands over its questions, where they are no guess.
  final String? over;

  /// How many of its screens the reader's plan opens; null, all of them. What
  /// is past them asks for the rest, and [open] is the way to it.
  final int? free;
  final VoidCallback? open;

  /// What comes after this step, once it is done: for one that ends on its own
  /// last screen, and not on the card that stands after the others.
  final ActNext? Function()? next;

  /// Back to the chapter.
  final VoidCallback? back;

  /// Words of its own, under [key] in the document.
  String say(String key, String fallback) => actWord(key, language, fallback);
}

/// The question a step opens on, over what there is to do.
class ActAsk extends StatelessWidget {
  const ActAsk(this.text, {super.key, this.lines = 3, this.ink});

  final String text;
  final int lines;
  final Color? ink;

  @override
  Widget build(BuildContext context) {
    final bool low = MediaQuery.sizeOf(context).height < 640;
    final double size = kActTitle.value * (low ? 0.8 : 1);
    return Semantics(
      header: true,
      child: SizedBox(
        width: double.infinity,
        child: FitText(
          text,
          maxLines: lines,
          minSize: 20,
          balanced: true,
          style: AppText.display(
            size: size,
            weight: FontWeight.w600,
            height: 1.08,
            spacing: -0.024 * size,
            color: ink ?? context.p.ink,
          ),
        ),
      ),
    );
  }
}

/// How tall the foot of a step stands on this phone.
double actFoot(BuildContext context) =>
    kActFoot.value * (MediaQuery.sizeOf(context).height < 640 ? 0.8 : 1);

/// The foot of a step: how it is done at first, then what has just come of
/// what the reader did; and the way on, once there is one.
class ActFoot extends StatelessWidget {
  const ActFoot({
    super.key,
    required this.text,
    this.quiet = false,
    this.lead,
    required this.next,
    required this.colour,
    required this.ink,
    this.onNext,
    this.aside,
  });

  final String text;

  /// Something else to press where the way on will be, until it is.
  final Widget? aside;

  /// Said low: how it is done, not what came of it.
  final bool quiet;

  /// Before [text], in heavier letters: the answer it is about.
  final String? lead;

  /// What the arrow does, for who hears it.
  final String next;
  final Color colour, ink;

  /// Null while there is still something to do.
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final bool still = MediaQuery.disableAnimationsOf(context);
    final Color colour = quiet ? p.inkMuted : p.ink;
    return SizedBox(
      height: actFoot(context),
      child: Row(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: Duration(milliseconds: still ? 0 : 320),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: const Interval(0.5, 1),
              transitionBuilder: (child, t) => FadeTransition(
                opacity: t,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, 0.12),
                    end: Offset.zero,
                  ).animate(t),
                  child: child,
                ),
              ),
              layoutBuilder: (now, before) =>
                  Stack(fit: StackFit.expand, children: [...before, ?now]),
              child: Semantics(
                key: ValueKey('$lead $text'),
                liveRegion: !quiet,
                child: ActWords(
                  text: text,
                  lead: lead,
                  max: quiet ? 16 : kActWhy.value.toDouble(),
                  colour: colour,
                ),
              ),
            ),
          ),
          const Gap.across(16),
          Stack(
            children: [
              ActGo(label: next, colour: this.colour, ink: ink, onTap: onNext),
              if (onNext == null) ?aside,
            ],
          ),
        ],
      ),
    );
  }
}

/// A few lines of the app's plain words, as large as their place lets them,
/// under the name of what they are about.
class ActWords extends StatelessWidget {
  const ActWords({
    super.key,
    required this.text,
    this.lead,
    required this.max,
    this.min = 13,
    required this.colour,
    this.weight = FontWeight.w500,
    this.alignment = Alignment.centerLeft,
  });

  final String text;
  final String? lead;
  final double max, min;
  final Color colour;
  final FontWeight weight;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final Widget words = ScaledText(
      text: text,
      min: min,
      max: max,
      alignment: lead == null ? alignment : Alignment.topLeft,
      even: true,
      styleFor: (size) => AppText.body(
        size: size,
        weight: weight,
        height: 1.32,
        spacing: -0.1,
        color: colour,
      ),
    );
    if (lead == null) return words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FitText(
          lead!,
          maxLines: 1,
          minSize: 12,
          ellipsis: true,
          style: AppText.body(
            size: 14,
            weight: FontWeight.w700,
            height: 1.3,
            spacing: -0.1,
            color: context.p.inkMuted,
          ),
        ),
        const Gap(2),
        Expanded(child: words),
      ],
    );
  }
}

/// The largest size, from [max] down to [min], at which [text] keeps to
/// [height] on lines of [width], and how tall it stands then. For words that
/// share a page with others, which take what is left (a [ScaledText] takes
/// its whole box).
({double size, double height}) typeFor(
  BuildContext context,
  String text, {
  required TextStyle Function(double size) styleFor,
  required double max,
  required double min,
  required double width,
  required double height,
}) {
  final TextStyle base = DefaultTextStyle.of(context).style;
  final TextScaler scaler = MediaQuery.textScalerOf(context);
  final TextDirection direction = Directionality.of(context);
  double tallAt(double size) {
    final TextPainter painter = TextPainter(
      text: TextSpan(text: text, style: base.merge(styleFor(size))),
      textDirection: direction,
      textScaler: scaler,
    )..layout(maxWidth: width);
    final double tall = painter.height;
    painter.dispose();
    return tall;
  }

  double size = max;
  double tall = tallAt(size);
  while (tall > height && size > min) {
    size = (size - 0.5).clamp(min, max);
    tall = tallAt(size);
  }
  return (size: size, height: tall);
}

/// The round arrow that goes on: it comes in when there is somewhere to go,
/// and its place is kept for it before.
class ActGo extends StatelessWidget {
  const ActGo({
    super.key,
    required this.label,
    required this.colour,
    required this.ink,
    required this.onTap,
  });

  final String label;
  final Color colour, ink;
  final VoidCallback? onTap;

  static const double size = 56;

  @override
  Widget build(BuildContext context) {
    final bool on = onTap != null;
    final bool still = MediaQuery.disableAnimationsOf(context);
    return SizedBox.square(
      dimension: size,
      child: AnimatedScale(
        scale: on ? 1 : 0.6,
        duration: Duration(milliseconds: still ? 0 : 420),
        curve: Curves.easeOutBack,
        child: AnimatedOpacity(
          opacity: on ? 1 : 0,
          duration: Duration(milliseconds: still ? 0 : 200),
          child: Semantics(
            button: true,
            enabled: on,
            hidden: !on,
            label: label,
            child: PressScale(
              live: on,
              child: GestureDetector(
                key: const ValueKey('act-next'),
                behavior: HitTestBehavior.opaque,
                onTap: on
                    ? () {
                        HapticFeedback.selectionClick();
                        onTap!();
                      }
                    : null,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colour,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 26,
                    color: ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A button across the foot of a step, in the chapter's colour.
class ActButton extends StatelessWidget {
  const ActButton({
    super.key,
    required this.name,
    required this.label,
    required this.colour,
    required this.ink,
    required this.onTap,
  });

  /// Its key.
  final String name, label;
  final Color colour, ink;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    child: PressScale(
      live: onTap != null,
      child: GestureDetector(
        key: ValueKey(name),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 56,
          alignment: Alignment.center,
          padding: margins(context, const EdgeInsets.symmetric(horizontal: 20)),
          decoration: ShapeDecoration(
            color: colour,
            shape: const StadiumBorder(),
          ),
          child: FitText(
            label,
            maxLines: 1,
            minSize: 13,
            textAlign: TextAlign.center,
            style: AppText.body(
              size: 17,
              weight: FontWeight.w700,
              height: 1.2,
              spacing: -0.2,
              color: ink,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Shakes what is in it each time [times] goes up: that was not it.
class ActShake extends StatelessWidget {
  const ActShake({super.key, required this.times, required this.child});

  final int times;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (times == 0 || MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      key: ValueKey(times),
      tween: Tween(begin: 1, end: 0),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOut,
      builder: (context, t, child) {
        final double wave = (1 - t) * 4 % 2;
        final double side = wave < 1 ? 1 - 2 * wave : 2 * wave - 3;
        return Transform.translate(
          offset: Offset(t == 0 ? 0 : side * 7 * t, 0),
          child: child,
        );
      },
      child: child,
    );
  }
}

/// [colour] as it is drawn on the page itself: the ink's own instead where the
/// page would swallow it. A yellow darkened until paper shows it is a brown.
Color struckOn(BuildContext context, Color colour) {
  final double page = context.p.surface.computeLuminance() + 0.05;
  final double mine = colour.computeLuminance() + 0.05;
  final double apart = page > mine ? page / mine : mine / page;
  return apart < 1.9 ? context.p.ink : colour;
}

/// The outline of a tile that waits for a finger, and what is said in it:
/// the page's own, by day and by night.
Color actLine(BuildContext context) =>
    context.p.isDark ? const Color(0xFF3A3A43) : const Color(0xFFCFCAC0);
