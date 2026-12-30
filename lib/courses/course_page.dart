/// The page of a course, the same for every kind: its cover in full at the
/// top, up under the status bar, then its steps as a book's contents, one
/// under the other down a line, and the way on at the foot.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../remote/knobs.dart';
import '../theme.dart';
import '../widgets/balanced_text.dart';
import '../widgets/fit_text.dart';
import '../widgets/scaled_text.dart';
import '../widgets/quick_return.dart' show BackHeaderPage;
import '../widgets/ui.dart' show BackCircle;
import 'course_box.dart'
    show CourseCloth, coursePaper, coverShadow, kCourseSpine;
import 'courses.dart' show courseById;

/// How tall the head is, the status bar's room included (`goals.head`).
const RemoteNumber kCourseHead = RemoteNumber(
  'goals.head',
  fallback: 412,
  min: 280,
  max: 520,
);

/// How much of the cover's free height its object takes on the course's own
/// page, in hundredths (`courses.object`).
const RemoteNumber kCoursePageObject = RemoteNumber(
  'courses.object',
  fallback: 60,
  min: 30,
  max: 65,
);

/// How wide the line at the foot of a printed head is, in hundredths of it
/// (`courses.line`): what is drawn stands at its right.
const RemoteNumber kCoursePageLine = RemoteNumber(
  'courses.line',
  fallback: 46,
  min: 30,
  max: 70,
);

class CoursePage extends StatefulWidget {
  const CoursePage({
    super.key,
    required this.title,
    this.line,
    required this.color,
    required this.seed,
    required this.object,
    required this.shape,
    required this.done,
    required this.of,
    required this.rows,
    required this.action,
    this.note,
  });

  final String title;

  /// One line under it: what the reader can do at the end.
  final String? line;
  final Color color;

  /// The course's id, which its cover is made from.
  final String seed;

  /// The object on the cover, and its width to its height.
  final Widget object;
  final double shape;

  /// How many steps are behind the reader, of how many.
  final int done;
  final int of;

  /// The steps, and whatever comes after them.
  final List<Widget> rows;

  /// The one button, and a line under it.
  final Widget action;
  final String? note;

  @override
  State<CoursePage> createState() => _CoursePageState();
}

class _CoursePageState extends State<CoursePage> {
  /// Whether the cover has gone up from under the status bar, whose signs
  /// are then the page's.
  bool _gone = false;

  bool _moved(ScrollNotification n, double head, double top) {
    if (n.metrics.axis != Axis.vertical) return false;
    final bool gone = n.metrics.pixels > head - top;
    if (gone != _gone) setState(() => _gone = gone);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final MediaQueryData media = MediaQuery.of(context);
    final double top = media.padding.top;
    final double text = media.textScaler.scale(10) / 10;
    // Never more than half a small phone, so the first steps show.
    final double head =
        kCourseHead.value.toDouble().clamp(280, media.size.height * 0.5) *
        (1 + (text - 1) * 0.5);
    final bool darkSigns = _gone && !p.isDark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: darkSigns ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
      child: Column(
        children: [
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (n) => _moved(n, head, top),
              child: BackHeaderPage(
                edgeAtRest: false,
                header: Row(
                  children: [
                    BackCircle(
                      floating: true,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ],
                ),
                builder: (context, under) => Stack(
                  children: [
                    ListView(
                      physics: const ClampingScrollPhysics(),
                      padding: margins(
                        context,
                        const EdgeInsets.only(bottom: 20),
                      ),
                      children: [
                        SizedBox(height: head, child: _head(under)),
                        const Gap(24),
                        for (final Widget row in widget.rows)
                          Pad(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: row,
                          ),
                      ],
                    ),
                    // The rows go into the button's ground, not cut at it.
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 36,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                p.surface.withValues(alpha: 0),
                                p.surface,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Pad(
            padding: EdgeInsets.fromLTRB(20, 8, 20, media.padding.bottom + 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                widget.action,
                if (widget.note case final String note?) ...[
                  const Gap(8),
                  Text(
                    note,
                    textAlign: TextAlign.center,
                    style: AppText.body(size: 13, color: p.inkMuted),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _head(double under) {
    final double spine = kCourseSpine.value.toDouble();
    final bool printed = courseById(widget.seed)?.front != null;
    const Color ink = Colors.white;
    const Radius round = Radius.circular(26);
    final Widget cover = CourseCloth(
      color: widget.color,
      seed: widget.seed,
      page: true,
      child: LayoutBuilder(
        builder: (context, box) {
          final double room = box.maxHeight - under;
          final double object = room * kCoursePageObject.value / 100;
          final double wide = (object * widget.shape)
              .clamp(0, box.maxWidth * 0.58)
              .toDouble();
          return Stack(
            children: [
              PositionedDirectional(
                end: 20,
                bottom: 40,
                height: object,
                width: wide,
                child: ExcludeSemantics(child: widget.object),
              ),
              PositionedDirectional(
                start: 20 - spine.clamp(0, 12),
                end: 20,
                top: under + 14,
                height: room - object - 40 - 14 - 8,
                child: Semantics(
                  header: true,
                  child: ScaledText(
                    text: widget.title,
                    min: 18,
                    max: 42,
                    alignment: Alignment.topLeft,
                    even: true,
                    styleFor: (size) => AppText.display(
                      size: size,
                      weight: FontWeight.w600,
                      height: 1.04,
                      spacing: -size / 30,
                      color: ink,
                    ).copyWith(shadows: coverShadow(widget.seed, size)),
                  ),
                ),
              ),
              if (widget.line case final String line?)
                PositionedDirectional(
                  start: 20 - spine.clamp(0, 12),
                  bottom: 40,
                  // A picture keeps its lower left free for it.
                  width: printed
                      ? box.maxWidth * kCoursePageLine.value / 100
                      : box.maxWidth - wide - 54,
                  child: Text(
                    line,
                    style: AppText.body(
                      size: 16,
                      weight: FontWeight.w600,
                      height: 1.3,
                      color: ink,
                    ),
                  ),
                ),
              PositionedDirectional(
                start: 20 - spine.clamp(0, 12),
                end: 20,
                bottom: 20,
                height: 5,
                child: ExcludeSemantics(
                  child: Row(
                    children: [
                      for (int i = 0; i < widget.of; i++) ...[
                        if (i > 0) const Gap.across(4),
                        Expanded(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: i < widget.done
                                  ? ink
                                  : ink.withValues(alpha: 0.2),
                              borderRadius: rounded(3),
                            ),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
    if (spine <= 0) {
      return ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: round),
        child: cover,
      );
    }
    // The pages under the cover, as on the shelf.
    return Stack(
      children: [
        PositionedDirectional(
          start: 9,
          end: 0,
          top: 0,
          bottom: 0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: coursePaper(context),
              borderRadius: const BorderRadiusDirectional.only(
                bottomStart: Radius.circular(14),
                bottomEnd: round,
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          bottom: 8,
          child: ClipRRect(
            borderRadius: const BorderRadiusDirectional.only(
              bottomStart: Radius.circular(12),
              bottomEnd: round,
            ),
            child: cover,
          ),
        ),
      ],
    );
  }
}

/// One step in the contents: its mark on the line, its name, and a line
/// where it has one.
class CourseStep extends StatelessWidget {
  const CourseStep({
    super.key,
    required this.title,
    this.line,
    this.number,
    this.icon,
    this.sign,
    this.dense = false,
    required this.color,
    required this.ink,
    required this.now,
    required this.done,
    required this.locked,
    this.first = false,
    this.last = false,
    this.trailing,
    this.rest,
    required this.onTap,
  });

  final String title;
  final String? line;

  /// What its mark and its line are made of while the step waits; null for
  /// the page's own raised tone, which on a sheet is the sheet's ground.
  final Color? rest;

  /// What stands at the row's end: a course's cover, a padlock.
  final Widget? trailing;

  /// What stands on its mark: its number, or a sign on the steps that are
  /// not one of the course's own.
  final int? number;
  final IconData? icon;

  /// What it is, drawn on its mark in place of either, and there while it is
  /// locked too: the padlock is then at the row's end ([trailing]).
  final Widget Function(Color ink, double size)? sign;

  /// Set closer, for a list of many: a title keeps to its line.
  final bool dense;
  final Color color;
  final Color ink;

  /// The one to take now, in the course's colour.
  final bool now;
  final bool done;
  final bool locked;

  /// The ends of the line.
  final bool first;
  final bool last;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final double disc = dense ? 40 : 44, air = dense ? 8 : 12;
    final bool lit = now || done;
    final Color on = lit ? ink : p.inkMuted;
    final Color text = now || done ? p.ink : p.inkMuted;
    final Widget mark = done
        ? Icon(Icons.check_rounded, size: 24, color: on)
        : sign != null
        ? sign!(on, dense ? 21 : 23)
        : locked && !now
        ? Icon(Icons.lock_rounded, size: 18, color: on)
        : icon != null
        ? Icon(icon, size: 22, color: on)
        : Text(
            '${number ?? ''}',
            textScaler: TextScaler.noScaling,
            style: AppText.display(
              size: 21,
              weight: FontWeight.w700,
              height: 1,
              color: on,
            ),
          );
    Widget rail(bool shown, Color colour) =>
        shown ? ColoredBox(color: colour) : const SizedBox.shrink();
    final Color rest = this.rest ?? p.surfaceRaised;
    return Semantics(
      button: onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Stack(
          children: [
            PositionedDirectional(
              start: disc / 2 - 1.5,
              width: 3,
              top: 0,
              height: air,
              child: rail(!first, lit ? color : rest),
            ),
            PositionedDirectional(
              start: disc / 2 - 1.5,
              width: 3,
              top: air + disc / 2,
              bottom: 0,
              child: rail(!last, done ? color : rest),
            ),
            Pad(
              padding: EdgeInsets.symmetric(vertical: air),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: disc,
                    height: disc,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: lit ? color : rest,
                      shape: BoxShape.circle,
                    ),
                    child: mark,
                  ),
                  const Gap.across(16),
                  Expanded(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: disc),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (dense)
                            FitText(
                              title,
                              maxLines: 1,
                              minSize: 16,
                              style: AppText.display(
                                size: 20,
                                weight: FontWeight.w600,
                                height: 1.15,
                                spacing: -0.4,
                                color: text,
                              ),
                            )
                          else
                            BalancedText(
                              title,
                              style: AppText.display(
                                size: line == null ? 19 : 22,
                                weight: FontWeight.w600,
                                height: 1.15,
                                spacing: -0.4,
                                color: text,
                              ),
                            ),
                          if (line case final String line?) ...[
                            Gap(dense ? 1 : 3),
                            Text(
                              line,
                              style: AppText.body(
                                size: dense ? 14 : 14.5,
                                height: 1.3,
                                color: p.inkMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (trailing case final Widget end?)
                    Pad(
                      padding: const EdgeInsetsDirectional.only(start: 12),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: disc),
                        child: Center(widthFactor: 1, child: end),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
