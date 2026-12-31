/// A path as its subject has it, in Explore, on the subject's own page and on
/// a skill's, where it has a sign (sign.dart): one card, with what the reader
/// will be able to do at its end, the sign of the chapter they are in, lit,
/// and its chapters on their thread. The one they are in is open: its next
/// step, in the chapter's colour, is the way on. Behind it the chapters have
/// their tick and their sign lit; ahead, their sign is there, to be lit.
///
/// The road it was drawn as (path_road.dart) is back with `path.signCards`
/// off; its sizes are the document's (docs/REMOTE.md, `path.card*`).
library;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../remote/knobs.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/fit_text.dart';
import 'path_chapter.dart';
import 'path_road.dart' show nextLine;
import 'path_steps.dart';
import 'paths.dart';
import 'sign.dart';
import 'thread.dart';

/// Whether a path that has a sign wears it wherever it is shown: on its
/// subject's page, in Your paths and among every path (`path.signCards`).
/// Off, its road is there, as it was drawn.
const RemoteFlag kPathSignCards = RemoteFlag('path.signCards', fallback: true);

/// How tall the head of the card stands at the least, and its sign with it
/// (`path.cardSign`); how large what the path promises is (`path.cardTitle`);
/// and how far apart its chapters stand (`path.cardRow`).
const RemoteNumber kPathCardSign = RemoteNumber(
  'path.cardSign',
  fallback: 176,
  min: 110,
  max: 320,
);
const RemoteNumber kPathCardTitle = RemoteNumber(
  'path.cardTitle',
  fallback: 27,
  min: 20,
  max: 40,
);
const RemoteNumber kPathCardRow = RemoteNumber(
  'path.cardRow',
  fallback: 48,
  min: 40,
  max: 70,
);

/// Whether [path] wears its sign on its cards.
bool wearsSign(AppState app, LearnPath path) =>
    kPathSignCards.on(app.remoteHere) && hasSign(app, path);

class SignCard extends StatefulWidget {
  const SignCard({
    super.key,
    required this.app,
    required this.path,
    this.note = true,
    this.chapter,
  });

  final AppState app;
  final LearnPath path;

  /// Whether a chapter says, to a reader on the free plan, what is open and
  /// where the rest is.
  final bool note;

  /// The id of the chapter to open at once, where the reader asked for it.
  final String? chapter;

  @override
  State<SignCard> createState() => _SignCardState();
}

class _SignCardState extends State<SignCard> {
  static const double _side = 20;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final PathChapter c in widget.path.everyChapter) {
        if (c.id == widget.chapter) _open(c);
      }
    });
  }

  void _open(PathChapter chapter) =>
      openChapter(context, widget.app, widget.path, chapter, note: widget.note);

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final LearnPath path = widget.path;
    final PathReader reader = PathReader(widget.app);
    final PathStep? next = reader.next(path);
    final PathChapter now = reader.chapterNow(path);
    final Color colour = lookOf(context, path, now).colour;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surfaceRaised,
        borderRadius: rounded(28),
      ),
      child: ClipRRect(
        borderRadius: rounded(28),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 420,
              child: SignGlow(
                colour: colour,
                centre: const Alignment(0.62, -0.72),
                radius: 0.95,
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Head(path: path, chapter: now, walked: next == null),
                ..._chapters(context, reader, now, next),
                const Gap(12),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// The chapters on their thread, the next step open under the one it is of.
  List<Widget> _chapters(
    BuildContext context,
    PathReader reader,
    PathChapter now,
    PathStep? next,
  ) {
    final Palette p = context.p;
    final LearnPath path = widget.path;
    final List<PathChapter> chapters = path.everyChapter.toList();
    final int here = next == null ? chapters.length : chapters.indexOf(now);
    final Color line = lookOf(context, path, now).colour;
    final Color rest = threadAhead(p);
    Color way(int i) => i <= here ? line : rest;
    return [
      for (final (int i, PathChapter c) in chapters.indexed) ...[
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: kPathCardRow.value.toDouble()),
          child: Semantics(
            label: reader.isShut(path, c)
                ? context.l10n.lessonLockedA11y
                : null,
            child: ThreadRow(
              key: ValueKey('path-open-${c.id}'),
              title: chapterTitle(context, c),
              look: lookOf(context, path, c),
              done: !c.isDeeper && reader.isWhole(c),
              now: i == here,
              number: c.isDeeper ? null : i + 1,
              sign: Icons.add_rounded,
              end: _end(context, reader, c, lit: i <= here, now: i == here),
              above: i == 0 ? null : way(i),
              below: i == here
                  ? line
                  : i == chapters.length - 1
                  ? null
                  : way(i + 1),
              side: _side,
              size: i == here ? 21 : 18.5,
              ground: p.surfaceRaised,
              onTap: () => _open(c),
            ),
          ),
        ),
        if (i == here && next != null)
          ThreadCard(
            name: 'path-go',
            look: lookOf(context, path, now),
            kicker: nextLine(context, reader, path, next),
            title: stepTitle(context, next),
            above: line,
            below: i == chapters.length - 1 ? null : rest,
            side: _side,
            margin: const EdgeInsets.fromLTRB(10, 2, 10, 8),
            size: 23,
            onTap: () => openStep(context, widget.app, path, next),
          ),
      ],
    ];
  }

  /// What a chapter's row ends on: its sign, to be lit or lit, where it has
  /// one of its own; of the one the reader is in, how far they are.
  Widget? _end(
    BuildContext context,
    PathReader reader,
    PathChapter chapter, {
    required bool lit,
    required bool now,
  }) {
    final Palette p = context.p;
    if (chapter.sign != null && !now) {
      return SizedBox(
        width: 36,
        height: 38,
        child: Opacity(
          opacity: lit ? 1 : 0.42,
          child: PathSign(
            widget.path,
            chapter: chapter,
            colour: lit ? null : const Color(0xFF9A9A9A),
          ),
        ),
      );
    }
    if (lit && !now) return null;
    final int done = reader.doneIn(chapter);
    return Text(
      now && done > 0
          ? '$done/${chapter.steps.length}'
          : chapterLine(context, reader, chapter, steps: false),
      textAlign: TextAlign.end,
      style: AppText.body(
        size: 14.5,
        height: 1.3,
        color: now ? p.inkMuted : p.inkFaint,
      ),
    );
  }
}

/// What the path is and what the reader will be able to do at its end, beside
/// the sign of the chapter they are in.
class _Head extends StatelessWidget {
  const _Head({
    required this.path,
    required this.chapter,
    required this.walked,
  });

  final LearnPath path;
  final PathChapter chapter;

  /// Whether the reader has been to its end.
  final bool walked;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    final double size = kPathCardTitle.value.toDouble();
    return LayoutBuilder(
      builder: (context, box) {
        final double wide = box.maxWidth * 0.39;
        return ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: kPathCardSign.value.toDouble(),
          ),
          child: Stack(
            children: [
              Positioned(
                top: 14,
                bottom: 0,
                right: 12,
                width: wide,
                child: PathSign(path, chapter: chapter),
              ),
              Pad(
                padding: EdgeInsetsDirectional.fromSTEB(20, 22, wide + 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      walked
                          ? l.pathWalked
                          : '${l.pathLabel} · '
                                '${l.chaptersCount(path.chapters.length)}',
                      key: const ValueKey('path-where'),
                      style: AppText.body(
                        size: 14.5,
                        height: 1.3,
                        color: p.inkMuted,
                      ),
                    ),
                    const Gap(5),
                    Semantics(
                      header: true,
                      child: FitText(
                        pathPromise(context, path),
                        key: const ValueKey('path-promise'),
                        maxLines: 3,
                        minSize: size * 0.8,
                        wholeWords: true,
                        balanced: true,
                        style: AppText.display(
                          size: size,
                          weight: FontWeight.w600,
                          height: 1.1,
                          spacing: -0.024 * size,
                          color: p.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
