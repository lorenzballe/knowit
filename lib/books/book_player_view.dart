/// A book's summary heard, as the reader meets it: the player, as a sheet
/// over the book's page (the summary's parts in a list, the one being read
/// lit and the others quiet, a line across the top that fills as each is
/// heard, back fifteen seconds, play and pause, on to the next part), and
/// the small player that stays over every screen while the book plays, a
/// tap from the whole one and a cross from stopping.
///
/// On the free plan the first part of any book is heard, and the week's
/// book whole; past them the player stops on the offer of the rest, which
/// opens the paywall through [requirePlus] (source `book audio`), and with
/// Astute+ taken there it goes straight on. Behind the server's switch
/// `bookAudio` (docs/REMOTE.md), and hidden for the sitting the moment the
/// server says it has no key ([bookAudioOffered]).
///
/// The small player never covers a card: it steps aside while Today's deck
/// is on the table and while a screen of cards is open ([BookPlayerRoom]),
/// and under any sheet or dialog.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/play_wait.dart';
import '../courses/listen_controls.dart';
import '../courses/mini_dock.dart';
import '../courses/voice_player_view.dart'
    show
        CoverWash,
        PlayerGlassDot,
        PlayerPress,
        Skip15Icon,
        showSleepTimer,
        speedLabel,
        voiceTime;
import 'dock_foot.dart' show DockFoot;
import '../data/books.dart';
import '../data/pills_repository.dart' show dateKey;
import '../explore/blocks/core/books_block.dart' show BookCover;
import '../l10n/l10n.dart';
import '../models/book_summary.dart';
import '../remote/remote_books.dart';
import '../screens/today_done_view.dart' show plusActionOf;
import '../state/app_state.dart';
import '../sync/book_audio_client.dart';
import '../theme.dart';
import '../widgets/chunky.dart';
import '../widgets/premium.dart';
import 'book_player.dart';
import 'player_room.dart';
import 'resume_dock.dart';
import '../widgets/screen_top.dart';

export 'player_room.dart';

/// Whether a book's summary can be listened to: the server's switch on,
/// Firebase up to ask, and no word from the server, this sitting, that it
/// has no key.
bool bookAudioOffered(AppState app) =>
    app.bookAudioOn &&
    BookAudioClient.reachable() &&
    !BookAudioClient.unconfigured.value;

/// Whether the book [id] can be heard: a book the server added, from its own
/// recordings (the server's voice reads only the bank's books), with the
/// switch on; any other, as [bookAudioOffered] says.
bool bookHeard(AppState app, String id) => RemoteBooks.isAdded(id)
    ? RemoteBooks.hasRecording(id) && app.bookAudioOn
    : bookAudioOffered(app);

/// Starts reading [summary] aloud from part [at], and opens the player over
/// [context]. Whatever book played before stops.
Future<void> startBookAudio(
  BuildContext context,
  AppState app,
  CardBook book,
  BookSummary summary, {
  required bool whole,
  int at = 0,
  String from = 'book',
}) async {
  HapticFeedback.selectionClick();
  final BookPlayer player = BookPlayer(
    book: book,
    summary: summary,
    date: dateKey(app.today),
    tz: DateTime.now().timeZoneOffset.inMinutes,
    whole: whole,
    shelf: app.summaries,
    from: from,
  );
  unawaited(BookPlayer.play(player, at: at));
  await showBookPlayer(context, app, player);
}

/// Opens the whole player on [player], over [context].
Future<void> showBookPlayer(
  BuildContext context,
  AppState app,
  BookPlayer player,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  barrierColor: Colors.black.withValues(alpha: 0.55),
  builder: (_) => BookPlayerSheet(app: app, player: player),
);

/// The paywall, from the player: with Astute+ taken there, the rest of the
/// book follows at once.
Future<void> _openPlus(BuildContext context, AppState app, BookPlayer player) =>
    requirePlus(context, app, player.unlock, source: 'book audio');

/// How much room the small player takes at the foot of a page, so a page
/// can keep its last lines clear of it: none while nothing plays. A page
/// that asks under the host is built again as a book starts and stops.
double bookPlayerRoom(BuildContext context) {
  // In the page's padding already (DockFoot).
  if (DockFoot.given(context)) return 0;
  context.dependOnInheritedWidgetOfExactType<_Playing>();
  return (BookPlayer.current.value == null
          ? 0
          : MiniDock.heightOf(context) + MiniDock.gap + 10) +
      voiceDockRoom(context);
}

/// The book playing, for every page under the host: what [bookPlayerRoom]
/// listens to.
class _Playing extends InheritedNotifier<ValueNotifier<BookPlayer?>> {
  const _Playing({required super.notifier, required super.child});
}

// ── The small player, over every screen ──────────────────────────────────

/// Puts the small player over the app while a book plays: above the tab
/// bar on the tabs, at the foot of any other page; never over a card,
/// a sheet or a dialog. Sits above the navigator (MaterialApp's builder).
class BookPlayerHost extends StatelessWidget {
  const BookPlayerHost({super.key, required this.app, required this.child});

  final AppState app;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return _Playing(notifier: BookPlayer.current, child: _stack());
  }

  Widget _stack() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(child: child),
        Positioned.fill(child: ResumeDock(app: app)),
        ValueListenableBuilder<BookPlayer?>(
          valueListenable: BookPlayer.current,
          builder: (context, player, _) {
            if (player == null) {
              return const Positioned(
                left: 0,
                bottom: 0,
                child: SizedBox.shrink(),
              );
            }
            return ListenableBuilder(
              listenable: Listenable.merge([
                BookPlayerRoom.routes.revision,
                BookPlayerRoom.todayDeck,
                BookPlayerRoom.cards,
                BookPlayerRoom.footTaken,
              ]),
              builder: (context, _) {
                final BookRoutes routes = BookPlayerRoom.routes;
                final bool onTabs = routes.pages <= 1;
                // Shown on Today's cards too, which step up to leave it room
                // (TodayDockRoom). Still put away over a screen of cards of its
                // own (a card's page, a challenge, a deck read again), whose
                // buttons stand at the very foot it would cover.
                // And away over a screen whose foot is its own: the
                // paywall's button to buy and its links, an offer.
                final bool hidden = routes.popupOnTop || BookPlayerRoom.away;
                return Positioned(
                  left: MiniDock.side(),
                  right: MiniDock.side(),
                  // Just over the tab bar and as wide, on the tabs; at the
                  // foot of any other page.
                  bottom: MiniDock.bottom(context, onTabs: onTabs),
                  // Above the navigator there is no Material: the small
                  // player brings its own, for its words and its ink.
                  child: Material(
                    type: MaterialType.transparency,
                    child: IgnorePointer(
                      ignoring: hidden,
                      child: AnimatedOpacity(
                        opacity: hidden ? 0 : 1,
                        duration: const Duration(milliseconds: 180),
                        child: AnimatedSlide(
                          offset: hidden ? const Offset(0, 0.4) : Offset.zero,
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          child: MiniBookPlayer(
                            player: player,
                            onOpen: () {
                              final BuildContext? under =
                                  BookPlayerRoom.navigator.currentContext;
                              if (under != null) {
                                showBookPlayer(under, app, player);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

/// The small player: the book's cover, its title and the part being read,
/// play and pause, and a cross that stops it; a line along its foot that
/// fills as the book is heard. A tap anywhere else opens the whole player.
class MiniBookPlayer extends StatelessWidget {
  const MiniBookPlayer({super.key, required this.player, required this.onOpen});

  final BookPlayer player;
  final VoidCallback onOpen;

  /// Its height, before the reader's text size grows it.
  static const double height = MiniDock.height;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ListenableBuilder(
      listenable: player,
      builder: (context, _) {
        final int at = player.at < 0 ? 0 : player.at;
        final String part = player.summary.parts.isEmpty
            ? ''
            : player
                  .summary
                  .parts[at.clamp(0, player.summary.parts.length - 1)]
                  .title;
        final String bookTitle = player.summary.title.trim().isNotEmpty
            ? player.summary.title
            : player.book.book.title;
        final String author = player.book.book.author;
        // The part in the title, the book under it: what is heard now
        // first, as Apple Books has it; a part with no name gives way to
        // the book.
        final bool named = part.trim().isNotEmpty;
        return KeyedSubtree(
          key: const ValueKey('book-mini-player'),
          child: MiniDockCapsule(
            dismissKey: ValueKey('book-mini-${player.book.id}'),
            art: FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: BookCover(book: player.book, width: 40),
            ),
            title: named ? part : bookTitle,
            subtitle: named
                ? bookTitle
                : (author.isNotEmpty ? author : l.listenEntryShort),
            playing: player.playing,
            progress: player.overall,
            accent: player.book.first.color,
            onToggle: player.toggle,
            onForward: player.forward,
            onClose: player.stop,
            onOpen: onOpen,
            openKey: const ValueKey('book-mini-open'),
            playKey: const ValueKey('book-mini-play'),
            forwardKey: const ValueKey('book-mini-forward'),
            openHint: l.bookAudioOpen,
          ),
        );
      },
    );
  }
}

// ── The whole player ─────────────────────────────────────────────────────

/// The player, as a sheet, after 4books and Apple Music: the book's cover
/// large over a wash of its own colours, the parts as a row of strokes at
/// the top, the title, a bar to seek along with the times, back fifteen,
/// play and the next part in a capsule of glass, speed and the sleep timer
/// as glass chips, and under it all the parts. Night glass in both themes,
/// as the players it follows are. Public so a test, and the camera, can
/// lay it out.
class BookPlayerSheet extends StatelessWidget {
  const BookPlayerSheet({super.key, required this.app, required this.player});

  final AppState app;
  final BookPlayer player;

  @override
  Widget build(BuildContext context) {
    final MediaQueryData mq = MediaQuery.of(context);
    return Theme(
      data: buildAstutoTheme(Brightness.dark),
      child: Container(
        key: const ValueKey('book-player'),
        // Clear of the status bar: a modal sheet's MediaQuery reads no top
        // padding, so the window's own is asked (screenTopOf).
        constraints: BoxConstraints(
          maxHeight: math.min(
            mq.size.height * 0.94,
            mq.size.height - screenTopOf(context) - 10,
          ),
        ),
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
          color: Color(0xFF0B0B0D),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned.fill(
              child: CoverWash(cover: BookCover.specOf(player.book)),
            ),
            ListenableBuilder(
              listenable: player,
              builder: (context, _) {
                if (player.closed) return const SizedBox.shrink();
                return _Body(app: app, player: player);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.app, required this.player});

  final AppState app;
  final BookPlayer player;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    final MediaQueryData mq = MediaQuery.of(context);
    final int n = player.summary.parts.length;
    final int at = player.at < 0 ? 0 : player.at;
    final double cover = (mq.size.width * 0.5).clamp(120.0, 220.0);
    final bool short = mq.size.height < 700;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 7, 24, mq.padding.bottom + 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.32),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              PlayerPress(
                key: const ValueKey('book-player-close'),
                label: l.closeLabel,
                onTap: () => Navigator.of(context).maybePop(),
                child: const PlayerGlassDot(icon: CupertinoIcons.chevron_down),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      l.listenEntryShort.toUpperCase(),
                      maxLines: 1,
                      style: AppText.label(
                        size: 12,
                        weight: FontWeight.w700,
                        spacing: 1.6,
                        color: Colors.white.withValues(alpha: 0.55),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l.summaryPartOf(at + 1, n),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(
                        size: 13.5,
                        weight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              // The close's twin, so the words sit in the middle.
              const SizedBox(width: 38),
            ],
          ),
          const SizedBox(height: 12),
          _Line(player: player),
          SizedBox(height: short ? 18 : 30),
          Center(
            child: ExcludeSemantics(
              child: AnimatedScale(
                scale: player.playing || MediaQuery.disableAnimationsOf(context)
                    ? 1
                    : 0.9,
                duration: const Duration(milliseconds: 480),
                curve: player.playing
                    ? Curves.easeOutBack
                    : Curves.easeOutCubic,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.45),
                        blurRadius: 44,
                        offset: const Offset(0, 22),
                      ),
                      BoxShadow(
                        color: player.book.first.color.withValues(alpha: 0.35),
                        blurRadius: 60,
                        spreadRadius: -6,
                      ),
                    ],
                  ),
                  child: BookCover(book: player.book, width: cover),
                ),
              ),
            ),
          ),
          SizedBox(height: short ? 18 : 28),
          Semantics(
            header: true,
            child: Text(
              player.summary.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.display(
                size: 25,
                weight: FontWeight.w700,
                height: 1.12,
                spacing: -0.5,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  player.summary.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(
                    size: 15,
                    weight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.62),
                  ),
                ),
              ),
              if (player.minutesLeft > 0)
                Text(
                  l.summaryMinutesLeft(player.minutesLeft),
                  style: AppText.body(
                    size: 13,
                    weight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.5),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          _Scrubber(player: player),
          const SizedBox(height: 10),
          _Foot(app: app, player: player),
          const SizedBox(height: 26),
          for (int k = 0; k < n; k++) _PartRow(app: app, player: player, k: k),
          const SizedBox(height: 10),
          Center(
            child: TextButton(
              key: const ValueKey('book-player-stop'),
              style: TextButton.styleFrom(
                foregroundColor: p.ink.withValues(alpha: 0.6),
              ),
              onPressed: () {
                HapticFeedback.lightImpact();
                player.stop();
                Navigator.of(context).maybePop();
              },
              child: Text(
                l.bookAudioStop,
                style: AppText.body(size: 13.5, weight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The parts as a row of strokes, as Today's bars are, each filling as
/// its part is heard.
class _Line extends StatelessWidget {
  const _Line({required this.player});

  final BookPlayer player;

  @override
  Widget build(BuildContext context) {
    final int n = player.summary.parts.length;
    return ExcludeSemantics(
      child: Row(
        key: const ValueKey('book-player-line'),
        children: [
          for (int k = 0; k < n; k++)
            Expanded(
              child: Container(
                height: 3,
                margin: EdgeInsets.only(right: k == n - 1 ? 0 : 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(9),
                ),
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: player.progressOf(k),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The bar to seek along the part being read: thin while heard, thicker
/// under the finger, the time gone and the time left under it.
class _Scrubber extends StatefulWidget {
  const _Scrubber({required this.player});
  final BookPlayer player;

  @override
  State<_Scrubber> createState() => _ScrubberState();
}

class _ScrubberState extends State<_Scrubber> {
  double? _drag;

  void _to(double x, double w) =>
      setState(() => _drag = (x / w).clamp(0.0, 1.0));

  void _end() {
    final double? d = _drag;
    if (d != null) widget.player.seekTo(d);
    setState(() => _drag = null);
  }

  @override
  Widget build(BuildContext context) {
    final BookPlayer player = widget.player;
    final Duration whole = player.duration ?? Duration.zero;
    final bool can = whole > Duration.zero && player.playing;
    final bool on = _drag != null;
    final double share =
        _drag ??
        (whole > Duration.zero
            ? (player.position.inMilliseconds / whole.inMilliseconds).clamp(
                0.0,
                1.0,
              )
            : 0.0);
    final Duration at = on ? whole * share : player.position;
    final bool still = MediaQuery.disableAnimationsOf(context);
    final TextStyle time = AppText.body(
      size: 12,
      weight: FontWeight.w600,
      color: Colors.white.withValues(alpha: on ? 0.85 : 0.5),
    ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    return LayoutBuilder(
      builder: (context, box) {
        final double w = box.maxWidth;
        final double h = on ? 10 : 5;
        return Semantics(
          slider: true,
          label: l10nOf(context),
          value: whole > Duration.zero
              ? '${_clock(at)} / ${_clock(whole)}'
              : '',
          child: Column(
            children: [
              GestureDetector(
                key: const ValueKey('book-player-seek'),
                behavior: HitTestBehavior.opaque,
                onHorizontalDragStart: can
                    ? (d) {
                        HapticFeedback.selectionClick();
                        _to(d.localPosition.dx, w);
                      }
                    : null,
                onHorizontalDragUpdate: can
                    ? (d) => _to(d.localPosition.dx, w)
                    : null,
                onHorizontalDragEnd: can ? (_) => _end() : null,
                onTapDown: can ? (d) => _to(d.localPosition.dx, w) : null,
                onTapUp: can ? (_) => _end() : null,
                child: SizedBox(
                  height: 28,
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      AnimatedContainer(
                        duration: Duration(milliseconds: still ? 0 : 180),
                        height: h,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      AnimatedContainer(
                        duration: Duration(milliseconds: still ? 0 : 180),
                        height: h,
                        width: (w * share).clamp(h, w),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: on ? 1 : 0.88),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ExcludeSemantics(
                child: Row(
                  children: [
                    Text(voiceTime(at), style: time),
                    const Spacer(),
                    Text(
                      whole > Duration.zero ? voiceTime(at - whole) : '--:--',
                      style: time,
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

  static String l10nOf(BuildContext context) => context.l10n.summaryNowPlaying;
}

/// [d] as a clock reads it: 3:07.
String _clock(Duration d) {
  final int s = d.inSeconds.clamp(0, 99 * 60);
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

/// One part of the summary: the one being read lit, on a raised ground,
/// with where in it the voice is; the rest quiet, and what they came to.
/// A tap plays it; one that is Astute+'s opens the paywall.
class _PartRow extends StatelessWidget {
  const _PartRow({required this.app, required this.player, required this.k});

  final AppState app;
  final BookPlayer player;
  final int k;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    final SummaryPart part = player.summary.parts[k];
    final BookPartState state = player.states[k];
    final bool lit =
        k == player.at &&
        (player.phase == BookPlayerPhase.playing ||
            player.phase == BookPlayerPhase.waiting);
    final bool locked = state == BookPartState.locked;
    final VoidCallback onTap = locked
        ? () => _openPlus(context, app, player)
        : () => player.jumpTo(k);
    if (lit) {
      final Duration? whole = player.duration;
      return Semantics(
        button: true,
        child: Container(
          key: ValueKey('book-part-$k-lit'),
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.graphic_eq_rounded,
                    size: 14,
                    color: p.ink.withValues(alpha: 0.7),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l.summaryNowPlaying.toUpperCase(),
                      style: AppText.label(
                        size: 12,
                        weight: FontWeight.w700,
                        spacing: 1.4,
                        color: p.ink.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                  if (whole != null && whole > Duration.zero)
                    Text(
                      '${_clock(player.position)} / ${_clock(whole)}',
                      style:
                          AppText.body(
                            size: 12,
                            weight: FontWeight.w600,
                            color: p.ink.withValues(alpha: 0.55),
                          ).copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                    ),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                '${k + 1}. ${part.title}',
                style: AppText.display(
                  size: 17,
                  weight: FontWeight.w600,
                  height: 1.25,
                  spacing: -0.2,
                  color: p.ink,
                ),
              ),
            ],
          ),
        ),
      );
    }
    final bool quiet = locked || state == BookPartState.unavailable;
    return Semantics(
      button: true,
      child: GestureDetector(
        key: ValueKey('book-part-$k'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 24,
                child: Text(
                  '${k + 1}',
                  style: AppText.display(
                    size: 15,
                    weight: FontWeight.w600,
                    color: p.ink.withValues(alpha: 0.4),
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  part.title,
                  style: AppText.body(
                    size: 14.5,
                    weight: FontWeight.w500,
                    height: 1.3,
                    color: p.ink.withValues(alpha: quiet ? 0.4 : 0.66),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (locked)
                Icon(
                  Icons.lock_rounded,
                  size: 14,
                  color: p.ink.withValues(alpha: 0.4),
                )
              else if (state == BookPartState.heard)
                Icon(
                  Icons.check_rounded,
                  size: 15,
                  color: p.ink.withValues(alpha: 0.45),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Under the parts: the buttons while there is something to play; the
/// offer once the free part is heard; a calm word when nothing can be
/// heard; and once all is heard, the way to hear it again.
class _Foot extends StatelessWidget {
  const _Foot({required this.app, required this.player});

  final AppState app;
  final BookPlayer player;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    switch (player.phase) {
      case BookPlayerPhase.offer:
        return _Offer(app: app, player: player);
      case BookPlayerPhase.unavailable:
        // The day's listening spent is said so, with nothing to try again.
        if (player.whyUnavailable == BookPlayer.tomorrow) {
          return _Said(
            key: const ValueKey('book-player-tomorrow'),
            line: l.listenTomorrow,
          );
        }
        return _Said(
          key: const ValueKey('book-player-unavailable'),
          line: l.listenUnavailable,
          action: l.tryAgain,
          onAction: player.toggle,
        );
      case BookPlayerPhase.done:
        return _Said(
          key: const ValueKey('book-player-done'),
          line: l.bookAudioDone,
          action: l.listenAgain,
          onAction: player.toggle,
        );
      case BookPlayerPhase.preparing:
      case BookPlayerPhase.waiting:
      case BookPlayerPhase.playing:
        break;
    }
    final bool waiting =
        player.phase == BookPlayerPhase.preparing ||
        player.phase == BookPlayerPhase.waiting;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        const SizedBox(height: 6),
        Center(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Control(
                  key: const ValueKey('book-player-back'),
                  label: l.bookAudioBack,
                  onTap: waiting ? null : player.back,
                  child: const Skip15Icon(
                    forward: false,
                    size: 32,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 28),
                _Control(
                  key: const ValueKey('book-player-play'),
                  label: waiting
                      ? l.listenPreparing
                      : player.playing
                      ? l.videoPause
                      : l.videoPlay,
                  size: 72,
                  filled: true,
                  dims: false,
                  onTap: waiting ? null : player.toggle,
                  child: waiting
                      ? const PlayWait(
                          key: ValueKey('book-player-waiting'),
                          size: 66,
                          color: Colors.white,
                        )
                      : AnimatedSwitcher(
                          duration: Duration(
                            milliseconds:
                                MediaQuery.disableAnimationsOf(context)
                                ? 0
                                : 180,
                          ),
                          transitionBuilder: (c, a) =>
                              ScaleTransition(scale: a, child: c),
                          child: Padding(
                            key: ValueKey(player.playing),
                            padding: EdgeInsets.only(
                              left: player.playing ? 0 : 4,
                            ),
                            child: Icon(
                              player.playing
                                  ? CupertinoIcons.pause_fill
                                  : CupertinoIcons.play_fill,
                              size: 52,
                              color: Colors.white,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withValues(alpha: 0.25),
                                  blurRadius: 14,
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
                const SizedBox(width: 28),
                _Control(
                  key: const ValueKey('book-player-next'),
                  label: l.summaryNextPart,
                  onTap: waiting
                      ? null
                      : () {
                          if (player.nextIsLocked) {
                            _openPlus(context, app, player);
                          } else {
                            player.next();
                          }
                        },
                  child: const Icon(
                    CupertinoIcons.forward_end_fill,
                    size: 28,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _Tools(player: player),
        if (!player.whole) ...[
          const SizedBox(height: 14),
          Text(
            l.summaryFreeNote,
            key: const ValueKey('book-player-free-note'),
            textAlign: TextAlign.center,
            style: AppText.body(
              size: 12.5,
              weight: FontWeight.w500,
              height: 1.3,
              color: p.ink.withValues(alpha: 0.5),
            ),
          ),
        ],
      ],
    );
  }
}

/// The speed and the sleep timer, as a lesson's player has them: the speed
/// steps through the same choices, and the timer opens the same sheet
/// (lib/courses/voice_player_view.dart), so a book and a course are heard
/// through one player.
class _Tools extends StatelessWidget {
  const _Tools({required this.player});

  final BookPlayer player;

  @override
  Widget build(BuildContext context) {
    final Duration? left = player.sleepLeft;
    final bool sleeping = player.sleepAtEnd || left != null;
    Widget chip({
      required Key key,
      required String label,
      required Widget lead,
      required bool lit,
      required VoidCallback onTap,
    }) => PlayerPress(
      key: key,
      label: label,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            lead,
            const SizedBox(width: 7),
            ExcludeSemantics(
              child: Text(
                label,
                style: AppText.body(
                  size: 13,
                  weight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: lit ? 0.95 : 0.65),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        chip(
          key: const ValueKey('book-player-speed'),
          label: context.l10n.playerSpeed,
          lit: player.speed != 1,
          onTap: () => player.setSpeed(ListenControls.after(player.speed)),
          lead: Text(
            speedLabel(player.speed),
            style: AppText.body(
              size: 14,
              weight: FontWeight.w800,
              color: Colors.white,
            ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ),
        const SizedBox(width: 10),
        chip(
          key: const ValueKey('book-player-sleep'),
          label: player.sleepAtEnd
              ? context.l10n.playerEndPartShort
              : left != null
              ? context.l10n.minutesLabel((left.inSeconds / 60).ceil())
              : context.l10n.playerSleep,
          lit: sleeping,
          onTap: () => showSleepTimer(
            context,
            controls: player,
            tint: player.book.first.color,
          ),
          lead: Icon(
            sleeping ? CupertinoIcons.moon_zzz_fill : CupertinoIcons.moon_zzz,
            size: 17,
            color: Colors.white.withValues(alpha: 0.85),
          ),
        ),
      ],
    );
  }
}

/// After the free part: what the rest is, and the way to it.
class _Offer extends StatelessWidget {
  const _Offer({required this.app, required this.player});

  final AppState app;
  final BookPlayer player;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    return Container(
      key: const ValueKey('book-player-offer'),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: p.surfaceRaised,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.plusNameCaps,
            style: AppText.label(
              size: 12,
              weight: FontWeight.w700,
              spacing: 1.6,
              color: p.link,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l.bookAudioOfferTitle,
            style: AppText.display(
              size: 20,
              weight: FontWeight.w600,
              height: 1.2,
              spacing: -0.3,
              color: p.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l.bookAudioOfferLine,
            style: AppText.body(
              size: 14,
              height: 1.35,
              color: p.ink.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 14),
          ChunkyButton(
            key: const ValueKey('book-player-plus'),
            label: plusActionOf(context),
            fill: p.inverse,
            ink: p.onInverse,
            height: 50,
            onPressed: () => _openPlus(context, app, player),
          ),
        ],
      ),
    );
  }
}

/// A calm line and one quiet way on, when there is one: none for a day
/// whose listening is spent.
class _Said extends StatelessWidget {
  const _Said({super.key, required this.line, this.action, this.onAction});

  final String line;
  final String? action;
  final Future<void> Function()? onAction;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final Color ink = p.ink;
    final String? action = this.action;
    final Future<void> Function()? onAction = this.onAction;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          line,
          textAlign: TextAlign.center,
          style: AppText.body(
            size: 14.5,
            weight: FontWeight.w500,
            height: 1.35,
            color: ink.withValues(alpha: 0.75),
          ),
        ),
        if (action != null && onAction != null) ...[
          const SizedBox(height: 12),
          Center(
            child: Semantics(
              button: true,
              child: GestureDetector(
                key: const ValueKey('book-player-again'),
                behavior: HitTestBehavior.opaque,
                onTap: () => onAction(),
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: ink.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    action,
                    style: AppText.body(
                      size: 13.5,
                      weight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// A transport control: a bare glyph, play and pause the largest. Gives under the finger and ticks
/// ([PlayerPress]); quiet while there is nothing to act on.
class _Control extends StatelessWidget {
  const _Control({
    super.key,
    required this.label,
    required this.onTap,
    required this.child,
    this.size = 56,
    this.filled = false,
    this.dims = true,
  });

  final String label;
  final VoidCallback? onTap;
  final Widget child;
  final double size;
  final bool filled;

  /// Whether it fades while it cannot be pressed.
  final bool dims;

  @override
  Widget build(BuildContext context) {
    final bool off = onTap == null;
    return Semantics(
      enabled: !off,
      child: PlayerPress(
        label: label,
        scale: filled ? 0.9 : 0.84,
        onTap: onTap,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 160),
          opacity: off && dims ? 0.35 : 1,
          child: Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            child: ExcludeSemantics(child: child),
          ),
        ),
      ),
    );
  }
}
