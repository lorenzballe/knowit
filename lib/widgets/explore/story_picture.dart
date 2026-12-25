/// The painting or photograph a story is told over (StoryPicture): full
/// width, looked at from a new place at each stop, and dark at the foot,
/// where the words are.
library;

import 'package:flutter/material.dart';

import '../../explore/blocks/core/daily_card_art.dart' show dailyImage;
import '../../models/scenes/story.dart';
import '../../remote/knobs.dart';

/// The page under a picture and the words on it, the same in both themes.
const Color kStoryGround = Color(0xFF0C0B0D);
const Color kStoryInk = Color(0xFFF7F3EA);

/// How much of the screen's height the picture takes, in hundredths.
const RemoteNumber kStoryPicture = RemoteNumber(
  'story.picture',
  fallback: 68,
  min: 45,
  max: 100,
);

/// How long the look takes to move at a new stop, in milliseconds.
const RemoteNumber kStoryPan = RemoteNumber(
  'story.pan',
  fallback: 5200,
  min: 0,
  max: 12000,
);

/// Stands [picture] behind a story. [wordsTop] is where the words start,
/// down from this widget's top: the picture is dark by there.
class StoryPictureView extends StatelessWidget {
  const StoryPictureView({
    super.key,
    required this.picture,
    required this.stop,
    this.wordsTop,
    this.dim = 0,
    this.still = false,
    this.height,
    this.onFail,
  });

  final StoryPicture picture;
  final int stop;
  final double? wordsTop;

  /// How far the whole picture is put out, for the last screen.
  final double dim;
  final bool still;

  /// The picture's own height; by default [kStoryPicture] of the room.
  final double? height;

  /// Told when the picture cannot be had.
  final VoidCallback? onFail;

  @override
  Widget build(BuildContext context) {
    final StoryLook to = picture.look(stop);
    final Duration pan = Duration(milliseconds: still ? 0 : kStoryPan.value);
    final Duration light = Duration(milliseconds: still ? 0 : 620);
    return LayoutBuilder(
      builder: (context, box) {
        final double tall = height ?? box.maxHeight * kStoryPicture.value / 100;
        final double foot = (wordsTop ?? tall).clamp(tall * 0.3, tall);
        return Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: tall,
              child: ClipRect(
                child: TweenAnimationBuilder<_Look>(
                  tween: _LookTween(end: _Look(to.x, to.y, to.zoom)),
                  duration: pan,
                  curve: Curves.easeOutCubic,
                  builder: (context, at, child) {
                    final Alignment a = Alignment(at.x * 2 - 1, at.y * 2 - 1);
                    return Transform.scale(
                      scale: at.zoom,
                      alignment: a,
                      child: Image(
                        image: dailyImage(picture.image),
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: tall,
                        alignment: a,
                        gaplessPlayback: true,
                        excludeFromSemantics: true,
                        filterQuality: FilterQuality.medium,
                        frameBuilder: (context, image, frame, sync) => sync
                            ? image
                            : AnimatedOpacity(
                                opacity: frame == null ? 0 : 1,
                                duration: const Duration(milliseconds: 360),
                                child: image,
                              ),
                        errorBuilder: (context, _, _) {
                          final VoidCallback? fail = onFail;
                          if (fail != null) {
                            WidgetsBinding.instance.addPostFrameCallback(
                              (_) => fail(),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
            // Dark at the head, under the bars and the name; and at the foot,
            // from well above the words down.
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: foot),
                duration: light,
                curve: Curves.easeOutCubic,
                builder: (context, end, _) {
                  final double h = box.maxHeight <= 0 ? 1 : box.maxHeight;
                  double at(double y) => (y / h).clamp(0.0, 1.0);
                  final double reach = tall * 0.34;
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          for (final double v in const [0, 0.3, 0.72, 1])
                            kStoryGround.withValues(alpha: v),
                        ],
                        stops: [
                          at(end - reach),
                          at(end - reach * 0.6),
                          at(end - reach * 0.24),
                          at(end),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: height == null ? 190 : 96,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      kStoryGround.withValues(alpha: 0.72),
                      kStoryGround.withValues(alpha: 0.5),
                      kStoryGround.withValues(alpha: 0),
                    ],
                    stops: const [0, 0.5, 1],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: AnimatedContainer(
                duration: light,
                color: kStoryGround.withValues(alpha: dim),
              ),
            ),
          ],
        );
      },
    );
  }
}

@immutable
class _Look {
  const _Look(this.x, this.y, this.zoom);
  final double x;
  final double y;
  final double zoom;

  @override
  bool operator ==(Object other) =>
      other is _Look && other.x == x && other.y == y && other.zoom == zoom;

  @override
  int get hashCode => Object.hash(x, y, zoom);
}

class _LookTween extends Tween<_Look> {
  _LookTween({super.end});

  @override
  _Look lerp(double t) {
    final _Look a = begin ?? end!;
    final _Look b = end!;
    double mix(double p, double q) => p + (q - p) * t;
    return _Look(mix(a.x, b.x), mix(a.y, b.y), mix(a.zoom, b.zoom));
  }
}
