/// The two shapes a path is offered in where there are several, both made of
/// its own picture, its sign (sign.dart) or its road: a card with the next
/// thing to do on the foot of it, and a poster with its name.
library;

import 'package:flutter/material.dart';

import '../data/topics.dart' show legibleOn;
import '../l10n/l10n.dart';
import '../remote/knobs.dart';
import '../theme.dart';
import '../widgets/fit_text.dart';
import '../widgets/picture_card.dart';
import 'path_road.dart' show PathCrop;
import 'path_chapter.dart'
    show chapterLine, chapterWhere, kPathByChapter, wayTitle;
import 'path_steps.dart';
import 'paths.dart';
import 'sign.dart' show SignPicture;
import 'sign_card.dart' show wearsSign;

/// How far down its picture a card and a poster start, in hundredths of the
/// picture's height (`path.cardTop`, `path.posterTop`), so that the sun is
/// whole and the words fall on the land under it.
const RemoteNumber kPathCardTop = RemoteNumber(
  'path.cardTop',
  fallback: 13,
  min: 0,
  max: 40,
);
const RemoteNumber kPathPosterTop = RemoteNumber(
  'path.posterTop',
  fallback: 13,
  min: 0,
  max: 40,
);

/// How tall a poster is, in hundredths of its width (`path.posterTall`).
const RemoteNumber kPathPosterTall = RemoteNumber(
  'path.posterTall',
  fallback: 126,
  min: 90,
  max: 160,
);

/// Where [step] of [path] is and what it asks: "Chapter 2 of 4 · 6 min", and
/// how far the reader is in one begun.
String stepWhere(
  BuildContext context,
  PathReader reader,
  LearnPath path,
  PathStep step,
) {
  final l = context.l10n;
  final PathChapter chapter = reader.chapterOf(path, step);
  return [
    if (chapter.isDeeper)
      l.deeperTitle
    else
      l.pathChapterOf(path.chapters.indexOf(chapter) + 1, path.chapters.length),
    stepFar(context, reader, step),
  ].join(' · ');
}

/// How far the reader is in [step], or how long it takes before it is begun:
/// "4 of 10 read", "6 min".
String stepFar(BuildContext context, PathReader reader, PathStep step) {
  final l = context.l10n;
  final int read = reader.read(step);
  return switch (step) {
    CardsStep() when read > 0 => l.pathReadOf(read, reader.of(step)),
    LessonsStep() when read > 0 => l.sjLessons(read, reader.of(step)),
    CheckStep() => l.pathQuestionsCount(reader.of(step)),
    _ => l.minutesLabel(step.minutes),
  };
}

/// The colour of a path's bars on its card, which is dark by day as by night:
/// the path's own, or white where the card would swallow it.
Color _barsOf(BuildContext context, LearnPath path) {
  final Color c = nightOf(context, path);
  return legibleOn(c, Colors.black, min: 2.6) == c ? c : Colors.white;
}

/// A path the reader is on, or could be: its sign, what comes next, and the
/// way straight on to it.
class PathCard extends StatelessWidget {
  const PathCard({
    super.key,
    required this.path,
    required this.reader,
    required this.step,
    required this.onTap,
    required this.onGo,
  });

  final LearnPath path;
  final PathReader reader;

  /// What comes next on it.
  final PathStep step;
  final VoidCallback onTap;
  final VoidCallback onGo;

  @override
  Widget build(BuildContext context) => PictureCard(
    picture: wearsSign(reader.app, path)
        ? SignPicture(
            path,
            chapter: reader.chapterNow(path),
            room: const EdgeInsets.fromLTRB(124, 14, 14, 98),
            alignment: Alignment.centerRight,
          )
        : PathCrop(path, top: kPathCardTop.value / 100),
    kicker: pathName(context, path),
    title: wayTitle(context, reader, path, step),
    line: kPathByChapter.on(reader.app.remoteHere)
        ? chapterWhere(context, reader, path, step)
        : stepWhere(context, reader, path, step),
    short: kPathByChapter.on(reader.app.remoteHere)
        ? chapterLine(
            context,
            reader,
            reader.chapterOf(path, step),
            steps: false,
          )
        : stepFar(context, reader, step),
    shares: [for (final PathChapter c in path.chapters) reader.shareOf(c)],
    colour: _barsOf(context, path),
    onTap: onTap,
    onGo: onGo,
    goKey: ValueKey('your-path-go-${path.id}'),
  );
}

/// A path among all of them: its picture and its name, and how far the
/// reader is on one begun.
class PathPoster extends StatelessWidget {
  const PathPoster({
    super.key,
    required this.path,
    required this.reader,
    required this.onTap,
  });

  final LearnPath path;
  final PathReader reader;
  final VoidCallback onTap;

  /// How tall one [width] wide is, at the reader's text size.
  static double heightFor(BuildContext context, double width) {
    final TextScaler t = MediaQuery.textScalerOf(context);
    return width * kPathPosterTall.value / 100 + (t.scale(18) - 18) * 2.4;
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '${pathName(context, path)}. ${pathPromise(context, path)}',
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: rounded(22),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (wearsSign(reader.app, path))
              SignPicture(
                path,
                chapter: reader.isBegun(path) ? reader.chapterNow(path) : null,
                room: const EdgeInsets.fromLTRB(20, 18, 20, 72),
              )
            else
              PathCrop(path, top: kPathPosterTop.value / 100, zoom: 1.25),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.44, 0.74, 1],
                  colors: [
                    Color(0x00000000),
                    Color(0x80000000),
                    Color(0xD9000000),
                  ],
                ),
              ),
            ),
            Pad(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FitText(
                    pathName(context, path),
                    maxLines: 2,
                    minSize: 15,
                    ellipsis: true,
                    wholeWords: true,
                    style: AppText.display(
                      size: 19,
                      weight: FontWeight.w600,
                      height: 1.12,
                      spacing: -0.4,
                      color: Colors.white,
                    ),
                  ),
                  if (reader.isBegun(path)) ...[
                    const Gap(10),
                    PathBars(
                      shares: [
                        for (final PathChapter c in path.chapters)
                          reader.shareOf(c),
                      ],
                      colour: _barsOf(context, path),
                      track: const Color(0x47FFFFFF),
                      height: 3.5,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
