import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';
import 'press_scale.dart';

/// The answers at the foot of a sheet or a question, the one way they are
/// set everywhere: the one that goes ahead as a full-width solid pill, the
/// page's ink reversed (or the alert colour, for a step that destroys), and
/// under it the way out as quiet words, no box around them. Never two
/// boxes side by side.
class SheetActions extends StatelessWidget {
  const SheetActions({
    super.key,
    required this.primary,
    required this.onPrimary,
    this.secondary,
    this.onSecondary,
    this.primaryKey,
    this.secondaryKey,
    this.destructive = false,
    this.leading,
  });

  final String primary;

  /// Null greys the primary out and it takes no tap.
  final VoidCallback? onPrimary;
  final String? secondary;
  final VoidCallback? onSecondary;
  final Key? primaryKey;
  final Key? secondaryKey;

  /// The primary in the alert colour: delete, sign out, wipe.
  final bool destructive;

  /// An icon before the primary's words.
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetPrimary(
          key: primaryKey,
          label: primary,
          onTap: onPrimary,
          destructive: destructive,
          leading: leading,
        ),
        if (secondary != null) ...[
          const SizedBox(height: 4),
          SheetSecondary(
            key: secondaryKey,
            label: secondary!,
            onTap: onSecondary,
          ),
        ],
      ],
    );
  }
}

/// The one that goes ahead: 52 high, fully round, solid.
class SheetPrimary extends StatelessWidget {
  const SheetPrimary({
    super.key,
    required this.label,
    required this.onTap,
    this.destructive = false,
    this.leading,
  });

  final String label;
  final VoidCallback? onTap;
  final bool destructive;
  final Widget? leading;

  static const double height = 52;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final bool live = onTap != null;
    final Color fill = destructive ? p.alert : p.inverse;
    // On the dark theme's lighter alert, the reversed ink reads; white
    // would not.
    final Color ink = destructive
        ? (Theme.of(context).brightness == Brightness.dark
              ? p.onInverse
              : Colors.white)
        : p.onInverse;
    final Widget words = Text(
      label,
      maxLines: 2,
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
      style: AppText.body(size: 16, weight: FontWeight.w600, color: ink),
    );
    return Semantics(
      button: true,
      enabled: live,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: live
            ? () {
                HapticFeedback.selectionClick();
                onTap!();
              }
            : null,
        child: PressScale(
          live: live,
          child: AnimatedOpacity(
            opacity: live ? 1 : 0.45,
            duration: const Duration(milliseconds: 160),
            child: Container(
              constraints: const BoxConstraints(minHeight: height),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(height / 2),
              ),
              child: leading == null
                  ? words
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconTheme(
                          data: IconThemeData(color: ink, size: 18),
                          child: leading!,
                        ),
                        const SizedBox(width: 8),
                        Flexible(child: words),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The way out: the words alone, muted, a finger high.
class SheetSecondary extends StatelessWidget {
  const SheetSecondary({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final bool live = onTap != null;
    return Semantics(
      button: true,
      enabled: live,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: live
            ? () {
                HapticFeedback.selectionClick();
                onTap!();
              }
            : null,
        child: PressScale(
          live: live,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: AppText.body(
                  size: 16,
                  weight: FontWeight.w600,
                  color: live ? p.inkMuted : p.inkFaint,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A question that needs an answer before going on — delete, sign out,
/// open settings — as a dialog with the same answers as every sheet: the
/// step across the dialog (in the alert colour when [destructive]) and the
/// way back as words under it. True for the step, false or null otherwise.
Future<bool?> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String confirm,
  required String cancel,
  bool destructive = false,
  Key? dialogKey,
  Key? confirmKey,
  Key? cancelKey,
}) {
  final Palette p = context.p;
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: dialogKey,
      backgroundColor: p.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      contentPadding: const EdgeInsets.fromLTRB(24, 10, 24, 12),
      title: Text(title, style: AppText.display(size: 19, color: p.ink)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              body,
              style: AppText.body(size: 14, height: 1.45, color: p.inkMuted),
            ),
            const SizedBox(height: 22),
            SheetActions(
              primaryKey: confirmKey,
              primary: confirm,
              onPrimary: () => Navigator.of(dialogContext).pop(true),
              secondaryKey: cancelKey,
              secondary: cancel,
              onSecondary: () => Navigator.of(dialogContext).pop(false),
              destructive: destructive,
            ),
          ],
        ),
      ),
    ),
  );
}

/// A second way ahead that is not a way out — Listen beside Read: as tall
/// and as round as [SheetPrimary], but glass, a faint wash of the page's ink
/// with a hairline round it, so the solid one still leads.
class SheetTonal extends StatelessWidget {
  const SheetTonal({
    super.key,
    required this.label,
    required this.onTap,
    this.leading,
  });

  final String label;
  final VoidCallback? onTap;

  /// An icon before the words.
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final bool live = onTap != null;
    final Widget words = Text(
      label,
      maxLines: 2,
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
      style: AppText.body(size: 16, weight: FontWeight.w600, color: p.ink),
    );
    return Semantics(
      button: true,
      enabled: live,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: live
            ? () {
                HapticFeedback.selectionClick();
                onTap!();
              }
            : null,
        child: PressScale(
          live: live,
          child: AnimatedOpacity(
            opacity: live ? 1 : 0.45,
            duration: const Duration(milliseconds: 160),
            child: Container(
              constraints: const BoxConstraints(minHeight: SheetPrimary.height),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: p.ink.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(SheetPrimary.height / 2),
                border: Border.all(
                  color: p.ink.withValues(alpha: 0.14),
                  width: 0.8,
                ),
              ),
              child: leading == null
                  ? words
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconTheme(
                          data: IconThemeData(color: p.ink, size: 18),
                          child: leading!,
                        ),
                        const SizedBox(width: 8),
                        Flexible(child: words),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
