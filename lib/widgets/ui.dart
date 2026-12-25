import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/topics.dart';
import '../l10n/l10n.dart';

import '../theme.dart';
import 'card_edge.dart';
import 'chunky.dart';
import 'subject_icon.dart';
import 'glass_round.dart';
import 'hand_glass.dart' show LiquidGlass;

// Every screen names itself by wrapping in a ScreenView, which lives with
// the rest of what the app measures. It is a wrapper and not a mixin
// because half of the screens are stateless, and giving each one a State to
// hold a single line would be a worse trade than one widget that renders
// its child.
export '../measure/screens.dart' show ScreenView;

/// The app's primary action.
///
/// This is now a thin naming over [ChunkyButton]. Screens built before the
/// lesson existed called this, and the lesson calls the chunky one, so the
/// app was pressing two different kinds of button depending on which week a
/// screen was written in — which is exactly the sort of thing that reads as
/// unfinished without anybody being able to say why. Rewriting the shared
/// widget rather than every call site means no screen can be left behind.
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  /// Defaults to the palette's reversed pair, so the primary action is dark
  /// on a light page and light on a dark one without every caller saying so.
  final Color? background;
  final Color? foreground;
  final double height;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.background,
    this.foreground,
    this.height = 54,
  });

  @override
  Widget build(BuildContext context) {
    return ChunkyButton(
      label: label,
      height: height,
      fill: background ?? context.p.inverse,
      ink: foreground ?? context.p.onInverse,
      onPressed: onPressed,
    );
  }
}

/// Text-only secondary action, centred under the primary button.
class QuietButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const QuietButton({super.key, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppText.body(
            size: 13,
            weight: FontWeight.w500,
            color: context.p.inkMuted,
          ),
        ),
      ),
    );
  }
}

/// "Skip", top right, the same on every screen of the onboarding: the
/// intro's five scenes, the mix, and the genres under it. One row of one
/// height, one size, one colour, its word ending the same distance from
/// the edge, so a reader who found it once finds it again without looking
/// for it.
///
/// It takes no room of its own. On the intro it lies over the top of the
/// picture; on the mix and the genres it ends the row the heading is on,
/// level with it, rather than sitting in a row above and pushing the
/// heading down.
class SkipCorner extends StatelessWidget {
  const SkipCorner({
    super.key,
    required this.onTap,
    this.color,
    this.inset = 0,
  });

  final VoidCallback onTap;

  /// The ink to fade. The intro sits on black whatever the theme and passes
  /// white; the themed screens leave it to the palette.
  final Color? color;

  /// The page's own side margin, already outside this widget. The word ends
  /// [edge] from the screen's edge whatever the page's margin is.
  final double inset;

  static const double height = 28;

  /// The row's height at the reader's text size: [height], and taller only
  /// where a larger size would otherwise cut the word in half.
  static double heightOf(BuildContext context) =>
      math.max(height, MediaQuery.textScalerOf(context).scale(14) * 1.3 + 8);

  /// How far the word ends from the right edge of the screen.
  static const double edge = 24;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: heightOf(context),
      child: Align(
        alignment: Alignment.centerRight,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.fromLTRB(22, 4, edge - inset, 4),
            child: Text(
              context.l10n.skip,
              style:
                  AppText.body(
                    size: 14,
                    weight: FontWeight.w500,
                    color: (color ?? context.p.ink).withValues(alpha: 0.5),
                  ).copyWith(
                    // On a picture, a shadow: the intro's cards fall past this
                    // corner, and a word in half-white on a yellow card is not
                    // a word. On black the shadow is not there to see.
                    // On paper it would only be a smudge round the word.
                    shadows: color == null || color!.computeLuminance() < .5
                        ? null
                        : const [
                            Shadow(color: Color(0xB3000000), blurRadius: 10),
                          ],
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Circular back chevron in a hairline ring, top-left of the sub-screens;
/// on iOS 26 and later Apple's own back button, in the system's glass
/// ([GlassRound]).
///
/// The ring is 38 and the target round it 44, the least a finger can be
/// asked to find; the ring's left edge sits three points in from where it
/// did, which nobody sees and every thumb feels.
class BackCircle extends StatelessWidget {
  final VoidCallback onPressed;
  final bool dark;

  /// Pinned over a page that scrolls under it, as Your journey's is: where
  /// the system's glass is not there, the ring is laid on glass drawn by
  /// hand, or on the raised ground with a shadow, so what passes under it
  /// never shows through.
  final bool floating;

  const BackCircle({
    super.key,
    required this.onPressed,
    this.dark = false,
    this.floating = false,
  });

  @override
  Widget build(BuildContext context) {
    final Widget arrow = Icon(
      Icons.arrow_back_rounded,
      size: 17,
      color: context.p.ink,
    );
    return GlassRound(
      symbol: GlassRound.back,
      label: MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: onPressed,
      size: 44,
      iconSize: 17,
      fallback: Semantics(
        button: true,
        label: MaterialLocalizations.of(context).backButtonTooltip,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: floating
                  ? SizedBox.square(
                      dimension: 40,
                      child: LiquidGlass(
                        circle: true,
                        child: Center(child: arrow),
                      ),
                    )
                  : Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: context.p.ink.withValues(alpha: 0.07),
                      ),
                      alignment: Alignment.center,
                      child: arrow,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small uppercase monospace label used as a section eyebrow.
class Eyebrow extends StatelessWidget {
  final String text;
  final Color? color;
  const Eyebrow(this.text, {super.key, this.color});

  @override
  Widget build(BuildContext context) {
    // Turkish capitals keep the dot on the i: "istersin" is "İSTERSİN",
    // which toUpperCase alone, knowing no language, writes "ISTERSIN".
    final bool turkish =
        Localizations.maybeLocaleOf(context)?.languageCode == 'tr';
    return Text(
      (turkish ? text.replaceAll('i', 'İ') : text).toUpperCase(),
      style: AppText.label(
        size: 11,
        spacing: 1.3,
        color: color ?? context.p.inkFaint,
      ),
    );
  }
}

/// A time of day kept as 'HH:mm', written the way the phone writes one:
/// 8:30 AM or 08:30, as the phone is set — the way the reminder sheet
/// shows it, so the time it set reads the same everywhere else.
String clockTime(BuildContext context, String at) {
  final List<String> parts = at.split(':');
  final TimeOfDay time = TimeOfDay(
    hour: int.tryParse(parts.first) ?? 8,
    minute: parts.length > 1 ? (int.tryParse(parts[1]) ?? 30) : 30,
  );
  return MaterialLocalizations.of(context).formatTimeOfDay(
    time,
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
}

/// The 7-day streak strip shown on the recap, the profile and the come-back
/// screen.
class WeekStrip extends StatelessWidget {
  final List<bool> week;

  /// Null takes the palette's own reverse — the app has no fixed accent.
  final Color? onColor;

  /// Both null take the palette too. Fixed black at 8% was invisible on the
  /// black ground, so the strip rendered as a hole.
  final Color? offColor;
  final Color? labelColor;
  final double barHeight;

  const WeekStrip({
    super.key,
    required this.week,
    this.onColor,
    this.offColor,
    this.labelColor,
    this.barHeight = 38,
  });

  @override
  Widget build(BuildContext context) {
    // The strip always ends on today, so line the letters up with real days
    // — in the phone's own letters, Sunday first, where they were English
    // capitals in every language.
    final DateTime now = DateTime.now();
    final List<String> letters = MaterialLocalizations.of(context)
        .narrowWeekdays;
    return Row(
      children: List.generate(7, (i) {
        final DateTime day = DateTime(now.year, now.month, now.day - (6 - i));
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i == 6 ? 0 : 6),
            child: Column(
              children: [
                Container(
                  height: barHeight,
                  decoration: BoxDecoration(
                    color: week[i]
                        ? (onColor ?? context.p.inverse)
                        : (offColor ?? context.p.line),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  letters[day.weekday % 7],
                  style: AppText.label(
                    size: 12,
                    color: labelColor ?? context.p.inkFaint,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

/// White rounded card, a fill and no outline — the default surface on paper.
class PaperCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  const PaperCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: context.p.surfaceRaised,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
  }
}

/// Rounded square colour swatch that stands in for a topic.
///
/// Thinking's white on a white row was no swatch at all, so a colour that
/// would vanish into the panel it sits on gets a hairline edge.
class TopicDot extends StatelessWidget {
  final Color color;
  final double size;
  const TopicDot(this.color, {super.key, this.size = 9});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
        border: cardHairline(color, context.p.surfaceRaised),
      ),
    );
  }
}

/// The iOS-style switch used by the daily nudge row.
class NudgeSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  /// What a screen reader calls this switch, and what a test finds it by.
  /// Required: there are two of these on the settings now, and an unnamed
  /// switch is one nobody can point at.
  final String label;

  const NudgeSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        // The switch is 30 high; the target round it is 44.
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 50,
            height: 30,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: value ? context.p.ink : context.p.lineStrong,
              borderRadius: BorderRadius.circular(999),
            ),
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: context.p.surfaceRaised,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A page body that behaves like a full-height Column — `Spacer` and friends
/// still work — but scrolls instead of overflowing once the viewport gets
/// shorter than the content.
class FlexPage extends StatelessWidget {
  final EdgeInsets padding;
  final Widget child;

  const FlexPage({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxHeight - padding.vertical;
        return SingleChildScrollView(
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: available > 0 ? available : 0,
            ),
            child: IntrinsicHeight(child: child),
          ),
        );
      },
    );
  }
}

/// A row of subjects that narrows a list to one of them, "All" first.
///
/// One scrolling row rather than a wall of chips: the wall took six lines
/// of the archive before a single card showed, and it is the same act on
/// the kept shelf, so it is the same row. [topics] are topic keys.
class TopicFilterRow extends StatelessWidget {
  const TopicFilterRow({
    super.key,
    required this.topics,
    required this.picked,
    required this.onPick,
    this.keyPrefix = 'filter',
  });

  final List<String> topics;
  final String? picked;
  final ValueChanged<String?> onPick;

  /// What the chips are keyed by, so a test can tell one row from another.
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    // Chips 34 high in a row 44 high: the target is the row's height, and
    // a chip as narrow as "All" is never less than 44 wide.
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: topics.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final String? key = i == 0 ? null : topics[i - 1];
          final bool on = picked == key;
          final style = key == null ? null : kTopics[key]!;
          return Semantics(
            button: true,
            selected: on,
            key: ValueKey('$keyPrefix-${key ?? 'all'}'),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onPick(on ? null : key),
              child: Container(
                constraints: const BoxConstraints(minWidth: 44),
                margin: const EdgeInsets.symmetric(vertical: 5),
                padding: EdgeInsets.only(
                  left: style == null ? 13 : 8,
                  right: 13,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: on ? context.p.inverse : context.p.surfaceRaised,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: on ? Colors.transparent : context.p.line,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // The subject's mark on its colour, where a square of
                    // the colour alone used to stand for it.
                    if (style != null) ...[
                      SubjectBadge(
                        subject: style.name,
                        color: style.color,
                        ink: style.ink,
                        size: 18,
                      ),
                      const SizedBox(width: 7),
                    ],
                    Text(
                      style == null
                          ? context.l10n.all
                          : context.l10n.subjectOf(style.name),
                      style: AppText.body(
                        size: 12.5,
                        weight: FontWeight.w500,
                        color: on ? context.p.onInverse : context.p.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
