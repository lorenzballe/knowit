import 'package:flutter/material.dart';

import '../analytics.dart';
import '../books/dock_foot.dart' show DockFootless;
import '../remote/knobs.dart';
import '../books/player_room.dart';
import '../data/skill_levels.dart';
import '../l10n/l10n.dart';

import '../models/pill.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/fit_text.dart';
import '../widgets/leaving.dart';
import '../widgets/ui.dart';
import '../widgets/pill_card_stack.dart';
import '../widgets/path_door.dart';
import '../widgets/share_sheet.dart';
import '../widgets/learn_looks.dart' show markedSkills, scoredSkills;
import '../widgets/skill_mark.dart';
import '../widgets/skill_score.dart' show todayMoveOf;
import '../widgets/glass_round.dart';

/// A full-screen re-read of a set of cards.
///
/// This is not the trainer. The deck on Today asks you to commit before it
/// turns anything over, and that commitment is what the whole record rests
/// on. Here every card starts face down again and turns on a tap, because
/// coming back to five cards you have already worked through is reading, not
/// answering — and re-reading is the thing a person actually does with a card
/// they liked.
///
/// Every card opens, including ones that were skipped rather than answered.
/// Withholding those made the re-read useless — most of a deck somebody
/// clicked through is unanswered — and it never closed the hole it was for:
/// the deck already lets a card be passed without committing. Commitment is
/// enforced where it means something, on the card itself, the first time it
/// is dealt.
///
/// A card answered before shows, on its face, how it went: the reader's own
/// option marked, the right one filled and ticked, a line over the question
/// ("You got it", "Not this time"); a tap on an option is felt and turns the
/// card to its why. A card passed by says so, and can be answered here, with
/// all the feedback it would have had on the day (pill_card.dart).
class DeckViewerScreen extends StatefulWidget {
  /// Whether the deck's head counts the cards (owner, 21 December 2026: in
  /// a section of Explore the number says nothing; off).
  static const RemoteFlag kCount = RemoteFlag('deck.count', fallback: false);

  final AppState app;
  final List<Pill> deck;
  final String title;
  final int initialIndex;

  /// True when these cards are back to be answered again — the ones that
  /// came due — rather than read back. Then a card that asks holds its
  /// answer until the reader commits, the way it did the first time.
  final bool answering;

  /// False when the cards are answered again for the reader's own sake and
  /// nothing else: the week gone over from the journey (Review the week).
  /// Each card that asks is asked as [answering] asks it, its back says how
  /// this answer went, and the answer is forgotten when the viewer closes.
  /// The record never hears of it: a card's first answer stands, and so do
  /// its place on the review ladder, when it comes due, the score and how
  /// sure against how right. [AppState.recordAnswer] would not do: it drops
  /// a second answer to a card not yet due, and the back then shows the
  /// first; and it takes one to a card that is due, or was never answered,
  /// as that card's real answer, out of turn.
  final bool records;

  /// True when these are cards nobody dealt the reader — Explore's — so a
  /// card turned past, or the one open when the viewer closes, counts as
  /// read (see [AppState.markReadElsewhere]).
  final bool countsAsRead;

  /// Where the cards were opened from, as their 'card closed' says it:
  /// `explore`, `came back`, `journey`, `widget`.
  final String source;

  /// How many cards the set these are from holds, when it is more than
  /// [deck]: a path's free cards are two of ten, and the count says so.
  final int? of;

  /// The card after the last one, in place of the one that says the deck
  /// is done: a path's free cards end on the rest of the path.
  final Widget? end;

  /// More cards after [deck], [count] at a time, for a deck that does not
  /// end: Explore's (EndlessDeal). With it the viewer deals on as the reader
  /// nears the last card, the header says only where the reader is, never
  /// out of how many, and there is no card that says the deck is done.
  final List<Pill> Function(int count)? more;

  /// Opened from Explore, where a card already read or answered wears a
  /// small tick: the viewer says the same of the card open, by its place.
  static const ValueKey<String> doneKey = ValueKey('viewer-done');

  /// The height of the line under the card, whatever it holds — the
  /// gesture, how the card went, or a path's door — so the card above it
  /// is the same size on every card of the deck.
  static const double footHeight = 40;

  const DeckViewerScreen({
    super.key,
    required this.app,
    required this.deck,
    required this.title,
    this.initialIndex = 0,
    this.answering = false,
    this.records = true,
    this.countsAsRead = false,
    this.source = 'viewer',
    this.of,
    this.end,
    this.more,
    this.onClose,
    this.onAnswered,
    this.onEnd,
  });

  /// Told of each answer given here, beside where it is kept: a path with a
  /// goal counts the right ones before and after (lib/goals/).
  final void Function(Pill pill, String response, int? confidence)? onAnswered;

  /// Called when the last card is put down, in place of the card that says
  /// the deck is done: whoever opened the deck has its own way on.
  final VoidCallback? onEnd;

  /// Set when the viewer is drawn inside a tab rather than pushed over the
  /// app — the day's five read again on Today — so the tab bar stays under
  /// it. The way out calls this instead of leaving a route, the row over
  /// the card takes Today's height and gap, and there is no line under the
  /// card: the card is the size it was the first time.
  final VoidCallback? onClose;

  @override
  State<DeckViewerScreen> createState() => _DeckViewerScreenState();
}

class _DeckViewerScreenState extends State<DeckViewerScreen> {
  late int _index = widget.initialIndex;

  bool get _embedded => widget.onClose != null;

  /// Leaves the viewer: its route, or, inside a tab, back to what was there.
  void _close({bool maybe = false}) {
    final VoidCallback? close = widget.onClose;
    if (close != null) {
      close();
    } else if (maybe) {
      Navigator.of(context).maybePop();
    } else {
      Navigator.of(context).pop();
    }
  }

  /// The cards on the table: [DeckViewerScreen.deck], and in a deck that
  /// does not end, the ones dealt after it.
  late final List<Pill> _deck = [...widget.deck];

  bool get _endless => widget.more != null;

  /// Cards read or answered before they were dealt here: they wear the
  /// tick. Taken as each card comes, so one read here does not turn "done"
  /// while it is still open.
  late final Set<String> _doneBefore = {
    for (final Pill p in _deck)
      if (_isDone(p)) p.id,
  };

  bool _isDone(Pill p) =>
      widget.app.seenIds.contains(p.id) || widget.app.answerFor(p.id) != null;

  /// Whether the tick says anything here: in a path or a book, where how
  /// far the reader has got matters. A card met again in an Explore row
  /// wears nothing, as a feed never marks a post seen.
  bool _marks(Pill p) =>
      marksProgress(p) ||
      const {'path', 'path page', 'book'}.contains(widget.source);

  /// Keeps a few cards ahead of the reader in a deck that does not end.
  void _topUp() {
    final more = widget.more;
    if (more == null || _index + 3 < _deck.length) return;
    // A few at a time: what the reader does with one card is known before
    // the ones after the next are chosen.
    final List<Pill> dealt = more(4);
    for (final Pill p in dealt) {
      if (_isDone(p)) _doneBefore.add(p.id);
    }
    _deck.addAll(dealt);
  }

  /// The cards marked as back again: of a deck to answer, those the reader
  /// had read or answered before the viewer opened. Cards that came due
  /// all were; a book's ideas, opened to be answered too, are new until
  /// they have been read, and its first idea is never "again" the first
  /// time. Taken once, so a card read here does not turn "again" while it
  /// is still on the table.
  ///
  /// None in a deck answered only for the reader ([records] false): every
  /// card in it was read before, and a mark on every card says nothing.
  late final Set<String> _again = widget.answering && widget.records
      ? {
          for (final Pill p in _deck)
            if (widget.app.seenIds.contains(p.id) ||
                widget.app.answerFor(p.id) != null)
              p.id,
        }
      : const {};

  /// What was answered here, by card, when the answers are not written
  /// down ([records] false): the back of each card says how it went, until
  /// the viewer closes or the deck starts again from the first.
  final Map<String, Answer> _here = {};

  /// The answer a card shows: the reader's own, from the record; or, in a
  /// deck answered only for the reader, the one given here, if any — never
  /// the first, which would turn the card over with its answer already in.
  Answer? _answerFor(String id) =>
      widget.records ? widget.app.answerFor(id) : _here[id];

  void _answer(String id, String response, int? confidence, String? reason) {
    final said = widget.onAnswered;
    if (said != null) {
      said(_deck.firstWhere((p) => p.id == id), response, confidence);
    }
    if (!widget.records) {
      setState(
        () => _here[id] = Answer(
          response,
          confidence: confidence,
          reason: reason,
        ),
      );
      return;
    }
    widget.app.recordAnswer(
      id,
      response,
      confidence: confidence,
      reason: reason,
    );
  }

  /// Past the last card: the card that says the deck is done is on top.
  bool get _atEnd => _index >= _deck.length;

  void _read(int index) {
    if (!widget.countsAsRead || index >= _deck.length) return;
    widget.app.markReadElsewhere(_deck[index].id);
  }

  /// The deck moves on. It used to go round: the eighth card thrown
  /// brought back the first, with nothing to say the deck had been read,
  /// and a reader who missed the counter went round again thinking the
  /// cards were new. A deck of several ends on a card that says it is
  /// done; one card, thrown, is simply put down.
  void _advance() {
    _read(_index);
    final VoidCallback? onEnd = widget.onEnd;
    if (onEnd != null && _index >= _deck.length - 1) {
      if (_atEnd) return;
      setState(() => _index = _deck.length + 1);
      onEnd();
      return;
    }
    if (_atEnd || (_deck.length == 1 && widget.end == null)) {
      // Past everything the deck holds, so the table stays empty while the
      // screen goes, rather than the thrown card coming back to wave.
      setState(() => _index = _deck.length + 1);
      _close(maybe: true);
      return;
    }
    setState(() {
      _index += 1;
      _topUp();
    });
  }

  @override
  void initState() {
    super.initState();
    _topUp();
    // Cards fill the screen: a book read aloud keeps its small player out
    // of their way.
    BookPlayerRoom.cardsOpened();
  }

  @override
  void dispose() {
    // Said as the reader began to leave ([Leaving]); for a viewer that goes
    // any other way, now.
    _read(_index);
    super.dispose();
  }

  /// Which face is showing now lives inside the deck, so the line under it
  /// no longer tries to say — it names the gesture the card does not already
  /// carry on its own face.
  ///
  /// A card with a drawing, read again, starts as it started the first
  /// time — its question, to be played again — and its page cannot say
  /// what was answered then. So the line says it instead: right or wrong,
  /// the first time. A card in words says it on its own back.
  String get _hint {
    if (_atEnd) return '';
    final Pill pill = _deck[_index];
    final Answer? given = widget.answering
        ? null
        : widget.app.answerFor(pill.id);
    if (given != null && pill.hasPage && pill.isGraded) {
      return pill.challenge.accepts(given.response)
          ? context.l10n.rereadRight
          : context.l10n.rereadWrong;
    }
    if (_endless) return context.l10n.swipeForTheNextOne;
    return _deck.length == 1
        ? context.l10n.thatWasTheOnlyOne
        : _index == _deck.length - 1 && _total == _deck.length
        ? context.l10n.lastOne
        : context.l10n.swipeForTheNextOne;
  }

  int get _total => widget.of ?? _deck.length;

  /// The card whose path's door is under it: the one open, when the deck is
  /// Explore's and the card is in a path.
  Pill? get _door {
    if (_atEnd || _index >= _deck.length) return null;
    if (!widget.source.startsWith('explore')) return null;
    final Pill pill = _deck[_index];
    return pathOfCard(pill) == null ? null : pill;
  }

  /// Where the reader is in the deck, as the header says it.
  String get _count => _endless ? '${_index + 1}' : '${_index + 1}/$_total';

  /// Whether the door under the card counts instead of the header: a card
  /// read on its own ("1/1" says nothing) whose path's door says where in
  /// the path it is. Wherever the header counts the cards being read, the
  /// door does not count its path as well: one count on the screen.
  bool get _doorCounts => _door != null && _total == 1;

  TextStyle _countStyle(BuildContext context) => AppText.body(
    size: 13.5,
    weight: FontWeight.w600,
    color: context.p.inkMuted,
  ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  /// How wide each side of the header is: the way out's 44, or the count's
  /// own width where a deck of hundreds needs more.
  double _side(BuildContext context) {
    final TextPainter t = TextPainter(
      text: TextSpan(
        text: _endless ? '0000' : '$_total/$_total',
        style: _countStyle(context),
      ),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final double width = t.width;
    t.dispose();
    return width + 2 > 44 ? width + 2 : 44;
  }

  /// The way out's ring: a finger's 44, or inside Today the height of
  /// Today's own row and the room over it, so a card re-read there stands
  /// where it was dealt.
  double get _ring => _embedded ? kTodayHeadTop + kTodayHeadHeight : 44;

  @override
  Widget build(BuildContext context) => Leaving(
    // The card open when the viewer closes was read too: most visits from
    // Explore are one card, opened, turned over and closed.
    onLeave: () => _read(_index),
    onGone: BookPlayerRoom.cardsClosed,
    child: DockFootless(child: Builder(builder: _built)),
  );

  Widget _built(BuildContext context) {
    return PopScope(
      // Inside a tab, the system's back closes the viewer, not the app.
      canPop: !_embedded,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && _embedded) _close();
      },
      child: ScreenView(
        name: 'deck viewer',
        child: Scaffold(
          backgroundColor: context.p.surface,
          body: SafeArea(
            // Inside a tab, the tab has seen to the edges already.
            top: !_embedded,
            bottom: !_embedded,
            child: Column(
              children: [
                Container(
                  // Inside Today, its header's place and height exactly.
                  // Today's row is shorter than the way out's ring of 44,
                  // so the ring takes the row and its room above it whole.
                  padding: _embedded
                      ? const EdgeInsets.fromLTRB(15, 0, 15, 0)
                      : const EdgeInsets.fromLTRB(15, 3, 15, 0),
                  height: _embedded ? _ring : null,
                  child: Row(
                    children: [
                      // A ring of 38, in a target a finger finds: 44.
                      SizedBox(
                        width: _side(context),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: GlassRound(
                            symbol: GlassRound.close,
                            label: MaterialLocalizations.of(context)
                                .closeButtonTooltip,
                            onPressed: _close,
                            size: _ring,
                            iconSize: 17,
                            fallback: Semantics(
                              button: true,
                              label: MaterialLocalizations.of(context)
                                  .closeButtonTooltip,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: _close,
                                child: SizedBox(
                                  width: _ring,
                                  height: _ring,
                                  child: Center(
                                    child: Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: context.p.line,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                        color: context.p.ink,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      // The screen's name — Today, Explore, the subject —
                      // as a title, at the size Today's own is set, not a
                      // caption: at sixteen it read as small print over a
                      // card twenty times its size. A long subject in a long
                      // language gives way by a point or two, never cut.
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: FitText(
                            widget.title,
                            key: const ValueKey('viewer-title'),
                            maxLines: 1,
                            minSize: 16,
                            textAlign: TextAlign.center,
                            style: AppText.display(
                              size: 25,
                              weight: FontWeight.w600,
                              spacing: -0.6,
                              height: 1.1,
                              color: context.p.ink,
                            ),
                          ),
                        ),
                      ),
                      // Where the reader is, on one line however many cards
                      // the deck holds ("163/165"): as wide as it needs, the
                      // way out on the left taking as much, so the title
                      // stays in the middle.
                      SizedBox(
                        width: _side(context),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // A card read or answered before: the same quiet
                            // tick its tile wears on Explore.
                            if (!_atEnd &&
                                _doneBefore.contains(_deck[_index].id) &&
                                _marks(_deck[_index])) ...[
                              DoneBadge(
                                key: DeckViewerScreen.doneKey,
                                color: context.p.inkMuted,
                              ),
                              const SizedBox(width: 5),
                            ],
                            Flexible(
                              child: Text(
                                _atEnd ||
                                        _doorCounts ||
                                        !DeckViewerScreen.kCount.on(
                                          widget.app.remoteHere,
                                        )
                                    ? ''
                                    : _count,
                                textAlign: TextAlign.right,
                                maxLines: 1,
                                softWrap: false,
                                style: _countStyle(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: _embedded ? kTodayHeadGap : 12),

                // The same deck Today uses, not a second way of drawing a
                // card. A re-read that looks unlike the day it is re-reading is
                // two designs for one thing.
                Expanded(
                  // The same margin Today gives it. Without this the viewer
                  // handed the deck the whole window, so a re-read card came out
                  // wider than the one dealt — and, being held to a proportion,
                  // taller with it.
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: kDeckMargin,
                    ),
                    child: PillCardStack(
                      deck: _deck,
                      index: _index,
                      // Every card read here is said once per stint, however
                      // it left: thrown on, or still open when the viewer
                      // closed.
                      onRead: (stint) =>
                          widget.app.cardClosed(stint, where: widget.source),
                      readBefore: (id) => widget.app.seenIds.contains(id),
                      // A card whose answer a game showed opens on its back,
                      // and takes no answer: the answer is known. A deck
                      // answered only for the reader asks it all the same.
                      revealed: widget.records ? widget.app.isRevealed : null,
                      // Turned over unanswered, a card has its answer
                      // shown: it takes none for credit after.
                      onPeek: widget.records && !widget.answering
                          ? (pill) => widget.app.markRevealed(pill.id)
                          : null,
                      home: widget.app.place,
                      onAdvance: _advance,
                      trailing: widget.end != null
                          ? widget.end!
                          : widget.onEnd == null &&
                                !_endless &&
                                _deck.length > 1
                          ? DeckEnd(
                              key: const ValueKey('deck-end'),
                              deck: _deck,
                              onClose: () => _close(maybe: true),
                              // Round again from the first: asked afresh.
                              onAgain: () => setState(() {
                                _index = 0;
                                _here.clear();
                              }),
                            )
                          : null,
                      reviewIds: _again,
                      answering: widget.answering,
                      answerFor: _answerFor,
                      onReact: widget.app.react,
                      onAnswer: _answer,
                      isSaved: widget.app.isSaved,
                      onSave: (pill) {
                        widget.app.toggleSaved(pill.id);
                        setState(() {});
                      },
                      isLiked: widget.app.isLiked,
                      onLike: (pill) {
                        widget.app.toggleLiked(pill.id);
                        setState(() {});
                      },
                      onShare: (pill) => showShareSheet(context, pill),
                      skillOf: (pill) =>
                          skillMarkOf(pill, markedSkills(widget.app)),
                      // The score the answer moved, beside its verdict: none,
                      // for an answer the record never hears of.
                      moveOf: widget.records
                          ? (pill) => todayMoveOf(
                              widget.app,
                              pill,
                              skillMarkOf(pill, scoredSkills(widget.app)),
                            )
                          : null,
                      onSkill: (pill, skill) => showSkillMarkSheet(
                        context,
                        widget.app,
                        skill,
                        cardId: pill.id,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),
                // A card read from Explore that belongs to a path has, in place
                // of the line about the gesture, the door to the path (A5).
                // Either sits in one slot of one height, on one line: the card
                // above is the same size whatever is under it.
                if (!_embedded)
                  SizedBox(
                    key: const ValueKey('viewer-foot'),
                    height: DeckViewerScreen.footHeight,
                    width: double.infinity,
                    child: Center(
                      child: _door != null
                          ? Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: PathDoor(
                                  key: ValueKey('path-door-${_door!.id}'),
                                  app: widget.app,
                                  pill: _door!,
                                  place: _doorCounts,
                                ),
                              ),
                            )
                          : AnimatedSwitcher(
                              duration: const Duration(milliseconds: 260),
                              child: Padding(
                                key: ValueKey(_hint),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                                child: Text(
                                  _hint,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: AppText.body(
                                    size: 12.5,
                                    weight: FontWeight.w500,
                                    color: context.p.inkFaint,
                                  ),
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
    );
  }
}

/// The card after the last one: the deck as it was read, how many cards
/// there were, and the two ways on: put the deck down, or go round again
/// from the first. Thrown like any card, it puts the deck down.
///
/// A short deck shows a mark in each card's colour, in a row or two. A long
/// one, Explore's hundred and fifty, is told by its subjects instead: a
/// mark a card was a wall of colour in no order that pushed the words onto
/// the buttons, so it is one bar, the subjects the most read first, and
/// the first few of them named with their counts.
class DeckEnd extends StatelessWidget {
  const DeckEnd({
    super.key,
    required this.deck,
    required this.onClose,
    required this.onAgain,
  });

  final List<Pill> deck;
  final VoidCallback onClose;
  final VoidCallback onAgain;

  /// Up to this many cards, a mark each: two rows at most on any phone.
  static const int marksUpTo = 20;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final String title = context.l10n.deckEndTitle(
      context.l10n.countWord('${deck.length}'),
    );
    return Container(
      decoration: BoxDecoration(
        color: p.surfaceRaised,
        borderRadius: BorderRadius.circular(34),
      ),
      padding: const EdgeInsets.fromLTRB(28, 28, 28, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          if (deck.length <= marksUpTo)
            // The deck, read: one mark in each card's colour.
            ExcludeSemantics(
              key: const ValueKey('deck-end-marks'),
              child: Wrap(
                spacing: 5,
                runSpacing: 5,
                children: [
                  for (final Pill pill in deck)
                    Container(
                      width: 22,
                      height: 30,
                      decoration: BoxDecoration(
                        color: pill.color,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
            ),
          Semantics(
            header: true,
            child: Padding(
              padding: EdgeInsets.only(top: deck.length <= marksUpTo ? 22 : 0),
              child: Text(
                title,
                style: AppText.display(
                  size: 30,
                  weight: FontWeight.w600,
                  height: 1.08,
                  spacing: -0.9,
                  color: p.ink,
                ),
              ),
            ),
          ),
          if (deck.length > marksUpTo) ...[
            const SizedBox(height: 22),
            DeckSubjects(deck: deck),
          ],
          const Spacer(),
          const SizedBox(height: 20),
          PrimaryButton(
            key: const ValueKey('deck-end-close'),
            label: MaterialLocalizations.of(context).closeButtonLabel,
            onPressed: onClose,
          ),
          const SizedBox(height: 4),
          Semantics(
            button: true,
            child: QuietButton(
              key: const ValueKey('deck-end-again'),
              label: context.l10n.deckEndAgain,
              onPressed: onAgain,
            ),
          ),
        ],
      ),
    );
  }
}

/// A long deck by its subjects: one bar in their colours, each as wide as
/// its share of the deck, the most read first; under it the first [named]
/// of them with how many cards each, and how many more there were.
class DeckSubjects extends StatelessWidget {
  const DeckSubjects({super.key, required this.deck});

  final List<Pill> deck;

  /// The subjects named under the bar.
  static const int named = 4;

  /// The deck's subjects, the most cards first, then in the order first met.
  static List<({String topic, Color color, int count})> of(List<Pill> deck) {
    final Map<String, ({Color color, int count, int first})> by = {};
    for (final (int i, Pill pill) in deck.indexed) {
      final mark = by[pill.topic];
      by[pill.topic] = mark == null
          ? (color: pill.color, count: 1, first: i)
          : (color: mark.color, count: mark.count + 1, first: mark.first);
    }
    final List<MapEntry<String, ({Color color, int count, int first})>> rows =
        by.entries.toList()..sort((a, b) {
          final int byCount = b.value.count.compareTo(a.value.count);
          return byCount != 0
              ? byCount
              : a.value.first.compareTo(b.value.first);
        });
    return [
      for (final e in rows)
        (topic: e.key, color: e.value.color, count: e.value.count),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    final rows = of(deck);
    final TextStyle line = AppText.body(
      size: 15,
      weight: FontWeight.w600,
      height: 1.25,
      color: p.ink,
    );
    return Semantics(
      key: const ValueKey('deck-end-subjects'),
      label: [
        for (final r in rows.take(named)) '${l.subjectOf(r.topic)} ${r.count}',
        if (rows.length > named) l.trainingMore(rows.length - named),
      ].join(', '),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: SizedBox(
              height: 10,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // The named subjects in their colours; the rest, which
                  // the line under the names counts, as one quiet stretch.
                  for (final (int i, r) in rows.take(named).indexed) ...[
                    if (i > 0) const SizedBox(width: 2),
                    Expanded(
                      flex: r.count,
                      child: ColoredBox(color: r.color),
                    ),
                  ],
                  if (rows.length > named) ...[
                    const SizedBox(width: 2),
                    Expanded(
                      flex: rows.skip(named).fold(0, (int n, r) => n + r.count),
                      child: ColoredBox(color: p.lineStrong),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          for (final r in rows.take(named))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: r.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l.subjectOf(r.topic),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: line,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${r.count}',
                    style: line.copyWith(
                      color: p.inkMuted,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          if (rows.length > named)
            Text(
              l.trainingMore(rows.length - named),
              style: AppText.body(size: 13.5, height: 1.3, color: p.inkFaint),
            ),
        ],
      ),
    );
  }
}

/// Opens a set of cards full screen, face down.
///
/// A route rather than a tab, so the card gets the whole window with no tab
/// bar under it.
/// Notes that the reader opened [pill] of their own choice from a page of
/// many, on [where]: the clearest thing a feed is told without a word, and
/// it was told to nobody. The server hears it in the trace ('open') and the
/// phone keeps it (AppState.reached).
void noteOpened(AppState app, Pill pill, String where) {
  app.reached(pill.id);
  Analytics.capture('pill opened', {...app.cardFacts(pill.id), 'where': where});
}

Future<void> openDeckViewer(
  BuildContext context,
  AppState app,
  List<Pill> deck,
  String title, {
  int initialIndex = 0,
  bool countsAsRead = false,
  String source = 'viewer',
  List<Pill> Function(int count)? more,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => DeckViewerScreen(
        app: app,
        deck: deck,
        title: title,
        initialIndex: initialIndex,
        countsAsRead: countsAsRead,
        source: source,
        more: more,
      ),
    ),
  );
}

/// The quiet tick of a card done already: a small disc with a check, in
/// the corner of its tile on Explore and by the count in the viewer.
class DoneBadge extends StatelessWidget {
  const DoneBadge({super.key, required this.color, this.size = 15});

  /// The ink it is drawn in.
  final Color color;

  /// Its width and height.
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.readMark,
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // Filled, no ring round it.
        color: color.withValues(alpha: 0.2),
      ),
      alignment: Alignment.center,
      child: Icon(Icons.check_rounded, size: size * 0.66, color: color),
    ),
  );
}
