/// The front of a card of the day that opens on the whole screen: a cover
/// rather than a question (lib/remote/today_plan.dart).
///
/// On the card's own colour, its subject at the head, a picture in the
/// middle — the film's first frame, the story's first scene, or the
/// subject's mark drawn large — with one round button on it, Play or
/// Start, and under it the kind and the card's line set large. A tap
/// anywhere opens it; the deck counts it read when it comes back done.
library;

import 'package:flutter/material.dart';

import '../data/story_art.dart';
import '../data/video_cards.dart';
import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../remote/today_plan.dart';
import '../theme.dart';
import 'explore/parts.dart' show upper;
import 'explore/story_art.dart';
import 'explore/story_cover.dart';
import 'explore/story_picture.dart';
import 'subject_icon.dart';
import 'video_card.dart' show VideoCardHero, filmClock, kFilmAspect, kTileCut;

/// What a film opened from Today's cover grows out of: the cover itself.
Object todayCoverHero(String cardId) => 'today-cover-$cardId';

/// The cover of [pill], shown as [how] says.
class TodayCover extends StatelessWidget {
  const TodayCover({super.key, required this.pill, required this.how});

  final Pill pill;
  final TodayPresent how;

  /// Whether the cover is the story's own (StoryCover): a card written as a
  /// story keeps the cover it always had, unless the server gave it words.
  bool get _storyOwn =>
      how.mode == CardPresent.story &&
      pill.scene is StoryScene &&
      how.title.isEmpty &&
      how.kicker.isEmpty &&
      how.button.isEmpty;

  @override
  Widget build(BuildContext context) {
    if (_storyOwn) return StoryCover(pill: pill);
    final Widget cover = _Cover(pill: pill, how: how);
    final VideoCard? film = how.film;
    if (how.mode == CardPresent.video && film != null) {
      return VideoCardHero(tag: todayCoverHero(pill.id), child: cover);
    }
    return cover;
  }
}

class _Cover extends StatelessWidget {
  const _Cover({required this.pill, required this.how});

  final Pill pill;
  final TodayPresent how;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final String language = Localizations.localeOf(context).languageCode;
    final Pill p = pill;
    final VideoCard? film = how.mode == CardPresent.video ? how.film : null;
    // A video card of the app's own: its first frame is the cover, with its
    // head, its question and its drawing already in it.
    final bool poster = film != null && videoCardOf(p) != null;
    // A story told over a painting has it for its cover too.
    final StoryPicture? picture = switch (p.scene) {
      final StoryScene s when how.mode == CardPresent.story => s.picture,
      _ => null,
    };
    final Color ground = poster
        ? Color(film.ground)
        : picture != null
        ? kStoryGround
        : p.color;
    final bool lightGround =
        ThemeData.estimateBrightnessForColor(ground) == Brightness.light;
    final Color ink = poster
        ? (lightGround ? const Color(0xFF10100C) : Colors.white)
        : picture != null
        ? kStoryInk
        : p.ink;
    final String kind =
        TodayPresent.wordIn(how.kicker, language) ??
        switch (how.mode) {
          CardPresent.video when film != null =>
            '${l.videoKicker} · ${filmClock(film.length)}',
          CardPresent.video => l.videoKicker,
          CardPresent.story => l.todayCoverStory,
          _ => l.todayCoverFull,
        };
    // The card's own question to carry, or, on a card without one (a card
    // the server published in words of its own), its question.
    final String title =
        TodayPresent.wordIn(how.title, language) ??
        (p.ask.trim().isEmpty ? p.question : p.ask);
    final String button =
        TodayPresent.wordIn(how.button, language) ??
        (how.mode == CardPresent.video ? l.todayCoverPlay : l.todayCoverStart);
    final StoryArt? art = how.mode == CardPresent.story
        ? storyCoverArt(p)
        : null;
    final Widget chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: ink,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        upper(context, kind),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppText.label(
          size: 12,
          weight: FontWeight.w800,
          spacing: 1.3,
          color: ground,
        ),
      ),
    );
    return Semantics(
      key: ValueKey('today-cover-${p.id}'),
      container: true,
      button: true,
      label: '$kind. ${poster ? film.titleFor(language) : title}',
      hint: l.todayCoverHint,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(34),
        child: ColoredBox(
          color: ground,
          child: LayoutBuilder(
            builder: (context, box) {
              final bool short = box.maxHeight < 520;
              final double round = short ? 76 : 88;
              if (poster) {
                return _PosterCover(
                  film: film,
                  language: language,
                  chip: chip,
                  ink: ink,
                  ground: ground,
                  round: round,
                  button: button,
                  box: box.biggest,
                );
              }
              final Widget face = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 20, 22, 0),
                    child: Row(
                      children: [
                        CardMark(pill: p, size: 16, ink: ink),
                        const SizedBox(width: 8),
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
                    flex: short ? 5 : 6,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (picture != null)
                          const SizedBox.shrink()
                        else if (art != null)
                          StoryArtView(
                            art: art,
                            ground: ground,
                            ink: ink,
                            still: true,
                          )
                        else
                          // The subject's mark, drawn large and quiet: the
                          // card's signature, behind the button.
                          Center(
                            child: Opacity(
                              opacity: 0.14,
                              child: SubjectIcon(
                                subject: p.topic,
                                size: short ? 170 : 210,
                                ink: ink,
                                stroke: 1.2,
                              ),
                            ),
                          ),
                        Center(
                          child: _Start(
                            size: round,
                            disc: ink,
                            mark: ground,
                            word: button,
                            wordInk: ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // The kind, as a filled chip, right over the line.
                          chip,
                          const SizedBox(height: 12),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.bottomLeft,
                              child: SizedBox(
                                width: box.maxWidth - 44,
                                child: Text(
                                  title,
                                  style: AppText.display(
                                    size: short ? 26 : 30,
                                    height: 1.08,
                                    spacing: -0.6,
                                    color: ink,
                                  ),
                                ),
                              ),
                            ),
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
                    height: box.maxHeight * 0.72,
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

/// A video card's cover: its first frame from a little above its head, as
/// its tile on Explore shows it, and at its foot the kind and the button.
class _PosterCover extends StatelessWidget {
  const _PosterCover({
    required this.film,
    required this.language,
    required this.chip,
    required this.ink,
    required this.ground,
    required this.round,
    required this.button,
    required this.box,
  });

  final VideoCard film;
  final String language;
  final Widget chip;
  final Color ink;
  final Color ground;
  final double round;
  final String button;
  final Size box;

  @override
  Widget build(BuildContext context) {
    final double height = box.width / kFilmAspect;
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: -kTileCut * height,
          height: height,
          child: Image.asset(
            film.posterFor(language),
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => const SizedBox.expand(),
          ),
        ),
        // The foot, on the film's own ground, so the button never sits on
        // its drawing.
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: round + 56,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [ground.withValues(alpha: 0), ground, ground],
                stops: const [0, 0.32, 1],
              ),
            ),
          ),
        ),
        Positioned(
          left: 22,
          right: 18,
          bottom: 20,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Align(alignment: Alignment.bottomLeft, child: chip),
                ),
              ),
              _Start(
                size: round,
                disc: ink,
                mark: ground,
                word: button,
                wordInk: ink,
                side: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The round button and its word: under it, or beside it ([side]).
class _Start extends StatelessWidget {
  const _Start({
    required this.size,
    required this.disc,
    required this.mark,
    required this.word,
    required this.wordInk,
    this.side = false,
  });

  final double size;
  final Color disc, mark, wordInk;
  final String word;
  final bool side;

  @override
  Widget build(BuildContext context) {
    final Widget label = Text(
      upper(context, word),
      key: const ValueKey('today-cover-start'),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppText.label(
        size: 13,
        weight: FontWeight.w800,
        spacing: 1.6,
        color: wordInk,
      ),
    );
    final Widget disc = _Round(size: size, ink: this.disc, on: mark);
    return side
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [label, const SizedBox(width: 12), disc],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [disc, const SizedBox(height: 12), label],
          );
  }
}

/// The one round button.
class _Round extends StatelessWidget {
  const _Round({required this.size, required this.ink, required this.on});

  final double size;

  /// The disc's colour, and the mark's on it.
  final Color ink;
  final Color on;

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('today-cover-play'),
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: ink,
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.18),
          blurRadius: 26,
          offset: const Offset(0, 12),
        ),
      ],
    ),
    alignment: Alignment.center,
    child: Padding(
      // The triangle's weight sits left of its box: a nudge right sets it
      // in the middle to the eye.
      padding: EdgeInsets.only(left: size * 0.06),
      child: Icon(Icons.play_arrow_rounded, size: size * 0.56, color: on),
    ),
  );
}
