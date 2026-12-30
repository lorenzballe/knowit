import 'package:flutter/material.dart';

import '../../data/story_art.dart';
import '../../l10n/l10n.dart';
import '../../models/pill.dart';
import '../../theme.dart';
import '../subject_icon.dart';
import 'parts.dart';
import 'story_art.dart';
import 'story_picture.dart';

/// The front of a story dealt as one of Today's cards: a cover rather than
/// a question. The story's first frame fills the top, still; under it the
/// subject, the kind ("Story · 6 frames"), the card's line set large, and
/// how it is opened. A tap plays it full screen (lib/widgets/explore/
/// story_player.dart), and the deck counts it read when it is played to
/// its end.
class StoryCover extends StatefulWidget {
  const StoryCover({super.key, required this.pill});

  final Pill pill;

  @override
  State<StoryCover> createState() => _StoryCoverState();
}

class _StoryCoverState extends State<StoryCover> {
  /// The picture could not be fetched: the first frame is drawn instead.
  bool _lost = false;

  @override
  Widget build(BuildContext context) {
    final Pill p = widget.pill;
    final l = context.l10n;
    final StoryArt? art = storyCoverArt(p);
    final int frames = switch (p.scene) {
      final StoryScene s => s.stops,
      _ => 0,
    };
    final StoryPicture? picture = switch (p.scene) {
      final StoryScene s when !_lost => s.picture,
      _ => null,
    };
    final Color ink = picture == null ? p.ink : kStoryInk;
    final Color ground = picture == null ? p.color : kStoryGround;
    return Semantics(
      key: ValueKey('story-cover-${p.id}'),
      container: true,
      button: true,
      label: '${l.storyCardKind(frames)}. ${p.ask}',
      hint: l.storyCardPlay,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: rounded(34),
        child: ColoredBox(
          color: ground,
          child: LayoutBuilder(
            builder: (context, box) {
              final bool short = box.maxHeight < 520;
              final Widget face = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Pad(
                    padding: const EdgeInsets.fromLTRB(22, 20, 22, 0),
                    child: Row(
                      children: [
                        CardMark(pill: p, size: 16, ink: ink),
                        const Gap.across(8),
                        Expanded(
                          child: Text(
                            upper(context, l.subjectOf(p.topic)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.label(
                              size: 12,
                              spacing: 1.4,
                              color: ink.withValues(alpha: 0.72),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: short || picture != null ? 5 : 6,
                    child: art == null || picture != null
                        ? const SizedBox.shrink()
                        : StoryArtView(
                            art: art,
                            ground: ground,
                            ink: ink,
                            still: true,
                          ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Pad(
                      padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // The kind, as a filled chip: no outline.
                          Container(
                            padding: margins(
                              context,
                              const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                            ),
                            decoration: BoxDecoration(
                              color: ink,
                              borderRadius: rounded(99),
                            ),
                            child: Text(
                              upper(context, l.storyCardKind(frames)),
                              style: AppText.label(
                                size: 12,
                                weight: FontWeight.w800,
                                spacing: 1.3,
                                color: ground,
                              ),
                            ),
                          ),
                          const Gap(12),
                          Expanded(
                            child: Align(
                              alignment: Alignment.topLeft,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.topLeft,
                                child: SizedBox(
                                  width: box.maxWidth - 44,
                                  child: Text(
                                    p.ask,
                                    style: AppText.display(
                                      size: short ? 24 : 28,
                                      height: 1.1,
                                      spacing: -0.6,
                                      color: ink,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const Gap(10),
                          Row(
                            children: [
                              Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: ink.withValues(alpha: 0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.play_arrow_rounded,
                                  size: 20,
                                  color: ink,
                                ),
                              ),
                              const Gap.across(10),
                              Expanded(
                                child: Text(
                                  l.storyCardPlay,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.body(
                                    size: 14,
                                    weight: FontWeight.w600,
                                    color: ink.withValues(alpha: 0.72),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
              if (picture == null) return face;
              return Stack(
                fit: StackFit.expand,
                children: [
                  StoryPictureView(
                    picture: picture,
                    stop: 0,
                    still: true,
                    height: box.maxHeight * 0.68,
                    onFail: () {
                      if (mounted) setState(() => _lost = true);
                    },
                  ),
                  face,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
