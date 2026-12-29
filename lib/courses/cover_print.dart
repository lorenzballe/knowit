/// The pictures of a course: the one its cover is printed with, the one at the
/// top of its page, a lesson's scene and what it has drawn between its
/// paragraphs. Each is named in the course (docs/COURSES.md) and comes from
/// the site, so all of them can be changed without a build; the build carries
/// those of the courses it ships with, which are there at once, and on a phone
/// that has never been online.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../explore/blocks/core/daily_card_art.dart' show dailyImage;
import '../paths/paths.dart' show pathArtCarried;
import 'course_catalog.dart';
import 'courses.dart';

/// The folder of the site's pictures, as the build carries it (pubspec.yaml).
const String _kCarried = 'web/cards/';

/// The pictures the build ships with. A changed picture takes another name
/// (tool/courses/pictures.py), so one of these is never an old one.
final Set<String> _carried = {
  for (final Course c in CourseCatalog.embedded.courses) ...[
    ?c.front,
    ?c.head,
    for (final Lesson l in c.lessons) ...[
      ?l.art,
      for (final LessonDrawing d in l.stops.whereType<LessonDrawing>()) d.art,
    ],
  ],
  // The paths' (lib/paths/path_road.dart), printed the same way.
  ...pathArtCarried(),
};

/// The picture [ref] (`courses/covers/body-sleep-front-1a2b3c4d.webp`): the
/// build's own copy, or the site's.
ImageProvider coursePicture(String ref) =>
    _carried.contains(ref) ? AssetImage('$_kCarried$ref') : dailyImage(ref);

/// The width to the height of a cover's picture, of its page's, and of a
/// lesson's.
const double kFrontShape = 800 / 1196;
const double kHeadShape = 900 / 940;
const double kSceneShape = 780 / 860;

/// The picture [ref] over the whole room it is given, cut where it is not of
/// the room's own shape: what a cover has drawn stands low in it, so its foot
/// stays. It comes up over [under], which is left to be seen where the picture
/// cannot be had.
class CoverPrint extends StatelessWidget {
  const CoverPrint(
    this.ref, {
    super.key,
    this.shape = kFrontShape,
    this.alignment = Alignment.bottomCenter,
    this.fit = BoxFit.cover,
    this.under,
  });

  final String ref;

  /// Its width to its height.
  final double shape;
  final Alignment alignment;
  final BoxFit fit;

  /// What stands there until it comes; null, whatever is behind it.
  final Widget? under;

  @override
  Widget build(BuildContext context) {
    final double dense = MediaQuery.maybeDevicePixelRatioOf(context) ?? 3;
    final bool still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final Widget picture = LayoutBuilder(
      builder: (context, box) => Image(
        image: _sized(coursePicture(ref), box, dense),
        fit: fit,
        alignment: alignment,
        width: double.infinity,
        height: double.infinity,
        gaplessPlayback: true,
        excludeFromSemantics: true,
        frameBuilder: (_, child, frame, sync) => sync || still
            ? child
            : AnimatedOpacity(
                opacity: frame == null ? 0 : 1,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                child: child,
              ),
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
    final Widget? under = this.under;
    if (under == null) return picture;
    return Stack(fit: StackFit.expand, children: [under, picture]);
  }

  /// Decoded at the size it is shown, not the size it was drawn at: a shelf
  /// of whole ones is megabytes a phone has better uses for (CardThumb). The
  /// width goes up in steps, so two boxes a point apart share one.
  ImageProvider _sized(
    ImageProvider picture,
    BoxConstraints box,
    double dense,
  ) {
    if (!box.hasBoundedWidth || !box.hasBoundedHeight) return picture;
    final double shown = math.max(box.maxWidth, box.maxHeight * shape);
    if (shown <= 0) return picture;
    const int step = 64;
    final int pixels = (shown * dense / step).ceil() * step;
    return ResizeImage.resizeIfNeeded(pixels, null, picture);
  }
}
