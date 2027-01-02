import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/card_pages.dart';
import '../data/skill_scores.dart' show ScoreMove;
import '../data/skills.dart';
import 'deeper_sheet.dart';
import '../data/subject_icons.dart';
import '../data/topics.dart';
import '../l10n/l10n.dart';
import '../measure/card_read.dart';
import '../measure/screens.dart';
import '../models/pill.dart';
import '../models/place.dart';
import '../remote/knobs.dart';
import '../remote/today_plan.dart';
import '../state/debug_looks.dart';
import '../state/music_sound.dart';
import '../sync/served.dart';
import '../sync/trace.dart';
import '../theme.dart';
import 'card_edge.dart';
import 'flip_card.dart';
import 'hard_ring.dart';
import 'pill_card.dart';
import 'today_cover.dart';
import 'place_line.dart';
import 'source_foot.dart';
import 'web/page_messages.dart';
import 'web/page_turn.dart';
import 'web/web_card_face.dart';
import 'web/web_card_page.dart';
import 'web/web_surface.dart';

/// How much room the deck leaves at each side of the screen.
///
/// Named because two screens draw this deck and they have to agree: a card
/// re-read in the viewer that comes out wider than the one dealt on Today is
/// the same card at two sizes, which reads as two designs.
///
/// Twelve, not eighteen: the owner found the card narrow on his own phone
/// (15 December 2026), with a band of black down each side it had no use for.
const double kDeckMargin = 12;

/// The row over the deck on Today, and over the day's five read again: one
/// height and one gap under it on both, so the card is one size on both.
///
/// Thirty-four, over a top of [kTodayHeadTop]: the word Today is about
/// thirty high, and a row of forty-four under ten of padding stood the card
/// some twenty points under it, which on the owner's phone read as a card
/// set apart from its own page (15 December 2026). Now the card's top is a
/// few points under the word's descenders.
const double kTodayHeadHeight = 34;

/// The room over that row, under the status bar.
const double kTodayHeadTop = 6;

/// The room under the deck, over the tab bar: the next card's edge has its
/// own air in the deck ([PillCardStack]), so the page adds only a little.
const double kTodayFoot = 4;

/// The gap under that row. Twelve, with the deck's own ten of air above
/// the card, left the card some forty points under the word Today on a
/// phone: it read as set apart from its own page (the owner, 15 December
/// 2026). Now the card stands right under the row and is the taller for it.
const double kTodayHeadGap = 0;

/// How far a card is carried, in points, before letting go of it sends it on
/// (`deck.throw`): nearer than that it comes home. A quick flick sends it
/// from anywhere.
const RemoteNumber kDeckThrow = RemoteNumber(
  'deck.throw',
  fallback: 78,
  min: 50,
  max: 140,
);

/// Drag sideways to advance, tap to flip — a stack of up to three cards
/// peeking below the top one.
class PillCardStack extends StatefulWidget {
  final List<Pill> deck;
  final int index;

  /// One card after the deck, if there is one: it peeks from under the last
  /// pill like any next card, comes to the top when that one is thrown, and
  /// is thrown the same way. It has no back, asks nothing, and is never
  /// liked, saved or shared — it is drawn as given. Throwing it calls
  /// [onAdvance] like every other card; the caller knows it was the last.
  final Widget? trailing;

  /// Moves the deck on, and is waited on.
  ///
  /// Waited on because the card that left has to stay gone until the next one
  /// is actually here — see [_onPanEnd]. `FutureOr` rather than `Future` so a
  /// parent that moves its own index in a line, like the deck viewer, is not
  /// made to say `async` about it.
  final FutureOr<void> Function() onAdvance;

  /// What the reader has already committed to, and where to record a new
  /// commitment. Raw strings: the challenge knows how to read its own.
  final Answer? Function(String id) answerFor;
  final void Function(
    String id,
    String response,
    int? confidence,
    String? reason,
  )
  onAnswer;

  /// Which of these cards are back for another go.
  final Set<String> reviewIds;

  /// Which of these cards were chosen for the reader, where the day marks
  /// them — on the free plan, where the others came at random.
  final Set<String> ownIds;

  /// A line a card carries on its front, under its head, by the card's id:
  /// why it is in front of the reader today.
  final Map<String, String> notes;

  /// The mark beside each line of [notes], by the card's id.
  final Map<String, IconData> noteIcons;

  /// A tap on the line of [notes] on the card in front, on a native card or
  /// a free card's page alike: Why this card. Null, the line is only read.
  final ValueChanged<Pill>? onNote;

  /// The skill the reader put in focus that a card trains, if it trains one
  /// (lib/data/skill_levels.dart): its small mark in the card's head, beside
  /// the heart, on both sides. Null, no card carries one.
  final Skill? Function(Pill pill)? skillOf;

  /// A tap on that mark, on the card being read: what it means.
  final void Function(Pill pill, Skill skill)? onSkill;

  /// How the reader's answer on a card moved their score, said beside the
  /// verdict on its back (lib/data/skill_scores.dart). Null, or null for a
  /// card, nothing is said.
  final ScoreMove? Function(Pill pill)? moveOf;

  /// The reader's level in a card's subject, for its subject line; null,
  /// none shown.
  final int? Function(Pill pill)? levelOf;

  /// True while a card is under the finger, so the chrome can step out of
  /// the way of the gesture.
  final ValueChanged<bool>? onMotion;

  /// Whether these cards are being answered now, or read back.
  ///
  /// Answering: a card that asks will not turn over until the reader has
  /// committed, which is the whole point of the day. Reading back: the cards
  /// open freely and show the answer that was given, because most of a
  /// finished day was never answered and asking again days later is not a
  /// second first impression — it is a quiz nobody asked for.
  final bool answering;

  /// Keeping and sharing, which the top card carries itself.
  final bool Function(String id) isSaved;
  final ValueChanged<Pill> onSave;
  final ValueChanged<Pill> onShare;

  /// Held down: liked. Left null, a hold does nothing here.
  final bool Function(String id)? isLiked;
  final ValueChanged<Pill>? onLike;

  /// More or less of a card's subject, from its back (true for more).
  final void Function(Pill pill, bool more)? onMoreLess;

  /// Thrown down, hard and straight: less like this. Left null, a throw
  /// down is a throw like any other.
  final ValueChanged<Pill>? onDislike;

  /// How each card on top was read, told when its stint ends (see
  /// [CardRead]): thrown, or left standing when its screen went out of
  /// sight. A throw is told just before [onAdvance] is called.
  final ValueChanged<CardStint>? onRead;

  /// Told each time a card stands on top with the reader looking at it.
  final ValueChanged<Pill>? onStand;

  /// Whether the reader had read this card before it was put in front of
  /// them here, for a deck of cards read back.
  final bool Function(String id)? readBefore;

  /// Whether a game showed this card's answer without the reader giving
  /// one ([AppState.isRevealed]), for a deck of cards read back: such a
  /// card takes no answer here, and comes up on its back, its answer told.
  final bool Function(String id)? revealed;

  /// A card with a right answer turned to its back, read back, without an
  /// answer given: its answer is shown now, and the record is told so
  /// ([AppState.markRevealed]), or turning it back would let it be
  /// answered knowing.
  final ValueChanged<Pill>? onPeek;

  /// Where the reader lives, so a card about a place can say on its front
  /// why it is here; null when they have not said.
  final Place? home;

  /// Whether to show, once, how a card is sent on, for a reader who has
  /// never sent one: a few seconds after the back of the card in front has
  /// come round — or at once, when the reader turns it back to its front
  /// looking for the way on — the card leans aside, as a hand starting to
  /// throw it would, and settles back. [onSwipeHint] is told as it does,
  /// so the screen can say it in words too; with motion reduced, the words
  /// are all there is.
  final bool swipeHint;
  final VoidCallback? onSwipeHint;

  /// How many cards the stack holds: the deck, and the one after it.
  int get count => deck.length + (trailing != null ? 1 : 0);

  const PillCardStack({
    this.trailing,
    super.key,
    required this.deck,
    required this.index,
    required this.onAdvance,
    required this.answerFor,
    required this.onAnswer,
    required this.reviewIds,
    this.ownIds = const {},
    this.notes = const {},
    this.noteIcons = const {},
    this.onNote,
    this.skillOf,
    this.onSkill,
    this.moveOf,
    this.levelOf,
    required this.isSaved,
    required this.onSave,
    required this.onShare,
    this.isLiked,
    this.onLike,
    this.onMoreLess,
    this.onDislike,
    this.answering = true,
    this.onMotion,
    this.onRead,
    this.onStand,
    this.readBefore,
    this.revealed,
    this.onPeek,
    this.home,
    this.swipeHint = false,
    this.onSwipeHint,
    this.onReact,
    this.onTurned,
    this.storyId,
    this.onPlayStory,
    this.covers = const {},
    this.onOpenCover,
  });

  /// The cards of the deck shown under a cover, by id, and how each opens
  /// (lib/remote/today_plan.dart): on the whole screen, as a story, as a
  /// film. A card missing here, or shown as a card, is a card.
  final Map<String, TodayPresent> covers;

  /// Opens card [Pill] from its cover, as [TodayPresent] says, and says
  /// whether it was read there: then the deck moves on, as after a throw.
  final Future<bool> Function(Pill pill, TodayPresent how)? onOpenCover;

  /// The card in the deck told as a story (lib/data/story_day.dart): its
  /// front is a cover, and a tap plays it rather than turning it over.
  final String? storyId;

  /// Plays the story on card [Pill], full screen, and says whether it was
  /// played to its end: then the card is read, and the deck moves on.
  final Future<bool> Function(Pill pill)? onPlayStory;

  /// The reader said what a card did for them, on a card that asks
  /// ([Pill.reacts]).
  final void Function(String id, Reaction reaction)? onReact;

  /// The card on top was turned over, by the reader or by its own page: to
  /// its back, or to its front again.
  final ValueChanged<bool>? onTurned;

  @override
  State<PillCardStack> createState() => _PillCardStackState();
}

class _PillCardStackState extends State<PillCardStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Offset _drag = Offset.zero;
  bool _dragging = false;
  double _dragTotalMove = 0;
  bool _flipped = false;

  /// True once the reader has committed to the card on screen, so a review
  /// can be turned back and forth after it has been answered again.
  bool _answeredHere = false;

  /// True from an answer until the card it turned has finished turning:
  /// a tap meanwhile, a second on the level just taken, is no tap. It
  /// turned the card straight back to its question.
  bool _turning = false;

  /// Whether [pill], read back, had its answer shown by a game and never
  /// given: it is not to be answered here, as the answer is known.
  bool _shownBefore(Pill pill) =>
      !widget.answering &&
      widget.answerFor(pill.id) == null &&
      (widget.revealed?.call(pill.id) ?? false);

  /// Whether the card on top comes up on its back: one whose answer a game
  /// showed, which has nothing left to ask. A page draws its own back, so
  /// a free card stays as it is.
  bool get _upOnBack {
    final Pill? top = _top;
    return top != null && !top.hasPage && _shownBefore(top);
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _flipped = _upOnBack;
    _upAt = DateTime.now();
    MusicSound.on.addListener(_queuePages);
    DebugLooks.cardFoot.addListener(_footChanged);
    DebugLooks.hardCards.addListener(_footChanged);
  }

  /// The foot, or the hard cards ringed, picked in the developer tools: the
  /// cards in words drawn again with it, and the pages told it, at once.
  void _footChanged() {
    if (!mounted) return;
    setState(() {});
    _queuePages();
  }

  /// The free cards' pages this deck keeps alive: the card on top, and the
  /// one under it, drawn while the reader is still on the card above so it
  /// is itself the moment it comes up. A deck out of sight keeps its top.
  final WebCardPool _pages = WebCardPool();

  /// The size every card is drawn at, as the last layout made it.
  Size _cardSize = Size.zero;
  bool _pagesQueued = false;

  /// When the card in front came up, so a turn can say how long the front
  /// held the reader before they wanted the back.
  DateTime? _upAt;

  /// How the card on top is being read, while it stands there in sight.
  CardRead? _read;

  /// True from a card being let go to the deck having moved on.
  bool _throwing = false;

  /// The cards that have stood on top here, so one come back to is said to
  /// be read again.
  final Set<String> _stood = {};

  /// The screen this deck is drawn on, which says when it goes out of
  /// sight. Null for a deck pumped on its own, which is always in sight.
  ScreenPresence? _presence;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ScreenPresence? presence = ScreenPresence.maybeOf(context);
    if (!identical(presence, _presence)) {
      _presence?.removeListener(_seen);
      _presence = presence;
      presence?.addListener(_seen);
    }
    _stand();
    // The theme, the language or motion may have changed: the pages hear.
    _queuePages();
  }

  /// The screen came into sight or went out of it.
  void _seen() {
    _stand();
    _queuePages();
  }

  /// True when a new card is in front by a deal (a deck changed under the
  /// reader, a day's cards come in) rather than by the one before it being
  /// thrown: a free card dealt so waits out of sight for its page.
  bool _dealt = false;

  /// The card a throw is bringing to the front, from the moment the card
  /// before it is gone to the moment it is there.
  String? _rising;

  @override
  void didUpdateWidget(covariant PillCardStack old) {
    super.didUpdateWidget(old);
    final String? was = old.index < old.deck.length
        ? old.deck[old.index].id
        : null;
    final bool another = was != _top?.id;
    if (another) {
      _dealt = _top?.id != _rising;
      _rising = null;
    }
    // Moved on, or another card in front at the same place in the day: one
    // asked for from a widget (AppState.bringForward).
    if (old.index != widget.index || another) {
      _drag = Offset.zero;
      _flipped = _upOnBack;
      _answeredHere = false;
      _turning = false;
      _upAt = DateTime.now();
      _hintTimer?.cancel();
    }
    _stand();
    _queuePages();
  }

  @override
  void dispose() {
    if (_dragging) WebSurfaces.watchRelease(null);
    _hintTimer?.cancel();
    _presence?.removeListener(_seen);
    MusicSound.on.removeListener(_queuePages);
    DebugLooks.cardFoot.removeListener(_footChanged);
    DebugLooks.hardCards.removeListener(_footChanged);
    final CardRead? read = _read;
    if (read != null) _close(read, 'gone');
    _pages.dispose();
    _controller.dispose();
    super.dispose();
  }

  // ── Free cards ────────────────────────────────────────────────────────

  /// Brings the pages in line with the deck after the frame: which cards
  /// have one, and what each is told about where it is shown. After the
  /// frame, because that is when the size every card is drawn at is known.
  void _queuePages() {
    if (_pagesQueued) return;
    _pagesQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pagesQueued = false;
      if (mounted) _syncPages();
    });
  }

  void _syncPages() {
    final bool inSight = _presence?.showing ?? true;
    final Pill? top = _top;
    final int next = widget.index + 1;
    final List<String> had = [
      for (final Pill p in widget.deck)
        if (_pages[p.id] != null) p.id,
    ];
    final bool dealt = _dealt;
    _dealt = false;
    _pages.keep(
      [?top, if (inSight && next < widget.deck.length) widget.deck[next]],
      _envFor,
      front: top?.id,
      dealt: dealt,
    );
    _pages.update(_envFor);
    // The card under the top one comes up whole: its page draws and plays
    // its entrance while it waits there, out of sight.
    if (inSight && next < widget.deck.length) {
      _pages[widget.deck[next].id]?.prime();
    }
    // The pages of the next few free cards are fetched before the reader
    // gets to them, so a card arrives with its page the way a post arrives
    // with its picture.
    if (inSight) {
      CardPages.instance.warm(
        widget.deck
            .skip(next + 1)
            .where((p) => p.hasPage)
            .take(CardPages.ahead),
      );
    }
    // The card standing on top is in front of the reader: its page's clock
    // runs. One just made learns it here, being made after it stood.
    if (_read case final CardRead read) _pages[read.pill.id]?.show();
    final List<String> has = [
      for (final Pill p in widget.deck)
        if (_pages[p.id] != null) p.id,
    ];
    if (!listEquals(had, has)) setState(() {});
  }

  /// Where a free card's page is shown, as it is told: the reader's theme,
  /// language, motion and sound, the size of the card, the room the save
  /// and share take, the subject in the reader's language, and the line and
  /// chip a native card would carry on its front today.
  PageEnv _envFor(Pill pill) => PageEnv(
    dark: context.p.isDark,
    language: Localizations.localeOf(context).languageCode,
    calm: MediaQuery.disableAnimationsOf(context),
    sound: MusicSound.on.value,
    touch: pill.web?.touch ?? WebTouch.taps,
    platform: kIsWeb
        ? 'web'
        : defaultTargetPlatform == TargetPlatform.android
        ? 'android'
        : 'ios',
    size: _cardSize,
    corner: kCardCorner,
    subject: PageSubject(
      key: topicKeyForName(pill.topic) ?? '',
      name: context.l10n.subjectOf(pill.topic),
      colour: pill.color,
      ink: pill.ink,
      icon: kSubjectIcons[pill.topic] ?? '',
    ),
    note:
        _past(pill)?.line ??
        placeLineOf(context, pill.place, widget.home) ??
        widget.notes[pill.id],
    past: _past(pill)?.kind,
    chip: widget.reviewIds.contains(pill.id)
        ? context.l10n.againChip
        : widget.ownIds.contains(pill.id)
        ? context.l10n.forYouChip
        : null,
    sure: SureAsk.of(pill),
    turns: kCardTurnMs.value > 0,
    // The foot being tried, the same on a page as on a card in words, led
    // by Go deeper's name in the reader's language, with Why this card
    // beside it where the deck has one to open (source_foot.dart).
    foot: sourceFoot.name,
    deeper: context.l10n.deeperTitle,
    why: widget.onNote == null ? null : context.l10n.whyTitle,
    // A hard card ringed, where the developer tools try it: the colours
    // its page draws itself in, and its tag (hard_ring.dart).
    hard: HardRing.pageOf(context, pill),
  );

  /// How a card read back went, for its page to say under its head as a
  /// native card says it over its question: right, wrong, answered (where
  /// nothing is right or wrong), or passed by. Null while answering, and on
  /// a card never dealt to the reader.
  ({String kind, String line})? _past(Pill pill) {
    if (widget.answering || !pill.asksSomething) return null;
    final l = context.l10n;
    final Answer? given = widget.answerFor(pill.id);
    if (given == null) {
      return (widget.readBefore?.call(pill.id) ?? false)
          ? (kind: 'skipped', line: l.reviewSkipped)
          : null;
    }
    if (!pill.isGraded) return (kind: 'said', line: l.youAnsweredThisOne);
    return pill.challenge.accepts(given.response)
        ? (kind: 'right', line: l.reviewGotIt)
        : (kind: 'wrong', line: l.reviewNotThisTime);
  }

  /// Whether a free card has lost its page — a later kit, no WebView, a
  /// page that failed — and so is read like a card that only tells.
  bool _pageLost(Pill pill) =>
      pill.web != null && (_pages[pill.id]?.failed ?? !pill.hasPage);

  /// What the page on top asks of the deck.
  void _fromPage(Pill pill, PageMessage message) {
    if (!mounted || _top?.id != pill.id) return;
    switch (message) {
      case final PageAnswer answer:
        _answerFromPage(pill, answer);
      // A page is the whole card, back and all: it turns itself over when
      // its reader answers, and draws its own why. So a tap it left alone
      // turns nothing. Turned onto the app's own back, the card changed
      // colour and said again in words what the page had just drawn. Only
      // a page that asks to be turned (Kit.flip) is.
      case PageFlip():
        _turnOver();
      // The page has felt the tap under the finger already (Kit.haptic).
      case PageReact(:final reaction):
        widget.onReact?.call(pill.id, reaction);
      case PageDeeper():
        _read?.opened('deeper');
        GoDeeper.open?.call(context, pill);
      case PageWhy():
        _read?.opened('why');
        widget.onNote?.call(pill);
      case PageTap():
        break;
      case PageDone():
        _sendOn();
      case PagePan(:final phase, :final delta, :final velocity):
        // On the web build the page hands out the drags it does not keep,
        // and the card is thrown with them as with a finger on it.
        switch (phase) {
          case 'start':
            _read?.touched();
            _onPanStart(DragStartDetails());
            // Let go where the page cannot hear it, over the card under it
            // or over the app, the drag ends all the same.
            if (_dragging) {
              WebSurfaces.watchRelease(
                () => _onPanEnd(DragEndDetails()),
                over: _pages[pill.id]?.surface,
              );
            }
          case 'update':
            _onPanUpdate(
              DragUpdateDetails(globalPosition: Offset.zero, delta: delta),
            );
          default:
            _onPanEnd(
              DragEndDetails(velocity: Velocity(pixelsPerSecond: velocity)),
            );
        }
      default:
        break;
    }
  }

  /// An answer given on a page, recorded exactly as a native card records
  /// one — the same response in the challenge's own form, the same how
  /// sure, the same feel under the finger — except that the card does not
  /// turn: the page shows its own why, and the reader turns it, or throws
  /// it, when they have read it.
  void _answerFromPage(Pill pill, PageAnswer answer) {
    // Read back, a card answered before keeps its answer; one passed by
    // can be answered now, as on the day.
    if (!widget.answering && widget.answerFor(pill.id) != null) return;
    // Its answer shown by a game: nothing said now, knowing it, is taken.
    if (_shownBefore(pill)) return;
    final String? response = pageResponse(pill.challenge, answer);
    if (response == null) return;
    if (pill.isGraded && !pill.challenge.accepts(response)) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.mediumImpact();
    }
    widget.onAnswer(
      pill.id,
      response,
      answer.sure == null ? null : nearestConfidence(answer.sure!),
      null,
    );
    setState(() => _answeredHere = true);
    _hintIn(_hintAfterBack);
    if (pill.isGraded) _sayCrowd(pill, pill.challenge.accepts(response));
  }

  /// How the other readers did on the card just answered on its page, said
  /// for a moment under it: the page draws its own verdict, so the count of
  /// everybody else comes from the app. Counted on the server, never about
  /// who; nothing where too few have answered.
  void _sayCrowd(Pill pill, bool right) {
    final double? wrong = Served.instance.lastExplore?.wrongShare(pill.id);
    if (wrong == null || !mounted) return;
    final l = context.l10n;
    final String line = l.elided(
      right
          ? l.crowdGotRight(((1 - wrong) * 100).round())
          : l.crowdGotWrong((wrong * 100).round()),
    );
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          key: const ValueKey('crowd-line'),
          duration: const Duration(seconds: 4),
          content: Row(
            children: [
              Icon(Icons.groups_rounded, size: 18, color: context.p.onInverse),
              const Gap.across(10),
              Expanded(child: Text(line)),
            ],
          ),
        ),
      );
  }

  /// How [pill] opens from a cover, or null for a card shown as a card.
  TodayPresent? _coverOf(Pill pill) {
    if (widget.onOpenCover != null) {
      final TodayPresent? how = widget.covers[pill.id];
      if (how != null) return how.covered ? how : null;
    }
    if (pill.id == widget.storyId && widget.onPlayStory != null) {
      return const TodayPresent(CardPresent.story);
    }
    return null;
  }

  /// True while a cover's card is open, so a second tap opens nothing.
  bool _opening = false;

  /// The cover on top, opened on the whole screen; read there, it goes on
  /// as a finished page does.
  Future<void> _openCover(Pill pill, TodayPresent how) async {
    if (_opening) return;
    _opening = true;
    HapticFeedback.selectionClick();
    _read?.opened(how.mode.name);
    bool done = false;
    try {
      done = widget.onOpenCover != null && widget.covers[pill.id] != null
          ? await widget.onOpenCover!(pill, how)
          : await widget.onPlayStory!(pill);
    } finally {
      _opening = false;
    }
    if (!done || !mounted || _top?.id != pill.id) return;
    await _sendOn();
  }

  /// A free card's page is finished with it: it goes on as a throw sends
  /// it, off to the side the deck is read towards.
  Future<void> _sendOn() async {
    if (_dragging || _throwing || widget.index >= widget.deck.length) return;
    _hintTimer?.cancel();
    _controller.stop();
    HapticFeedback.lightImpact();
    await _throwOff(const Offset(-1, -0.08), exit: 'done');
  }

  Pill? get _top =>
      widget.index < widget.deck.length ? widget.deck[widget.index] : null;

  /// Starts and ends the stints as the card on top and its screen change: a
  /// card stands while it is on top and in sight, and stops standing when
  /// the screen goes — for another tab, a pushed screen, the background.
  void _stand() {
    final Pill? top = _top;
    final bool inSight = _presence?.showing ?? true;
    final CardRead? read = _read;
    if (read != null && (!inSight || read.pill.id != top?.id)) {
      _close(read, inSight ? 'gone' : _leftFor(_presence?.left));
    }
    if (_read != null || top == null || !inSight || !mounted || _throwing) {
      return;
    }
    _read = CardRead(
      top,
      reread:
          _stood.contains(top.id) || (widget.readBefore?.call(top.id) ?? false),
      back: _flipped,
    );
    _stood.add(top.id);
    _pages[top.id]?.show();
    widget.onStand?.call(top);
  }

  /// A card's way out, from why its screen went out of sight.
  static String _leftFor(String? left) => switch (left) {
    'push' => 'push',
    'background' => 'background',
    'switch' => 'tab',
    _ => 'closed',
  };

  void _close(CardRead read, String exit) {
    if (identical(_read, read)) _read = null;
    // Out of the reader's sight, a page holds still.
    _pages[read.pill.id]?.hide();
    if (read.ended) return;
    widget.onRead?.call(read.end(exit));
  }

  void _onPanStart(DragStartDetails d) {
    if (widget.index >= widget.count) return;
    // The reader has found the gesture, or is looking for it with a finger:
    // nothing is shown while a card is held.
    _hintTimer?.cancel();
    _controller.stop();
    _dragging = true;
    _dragTotalMove = 0;
  }

  void _onPanUpdate(DragUpdateDetails d) {
    if (!_dragging) return;
    setState(() {
      // Both axes, one to one with the finger. Sideways only meant a card
      // pulled upward stayed put under the thumb, which reads as the card
      // being stuck rather than held.
      _drag += d.delta;
      _dragTotalMove += d.delta.distance;
    });
    widget.onMotion?.call(true);
  }

  Future<void> _onPanEnd(DragEndDetails d) async {
    if (!_dragging) return;
    _dragging = false;
    // However it ended, a drag a page handed out is over.
    WebSurfaces.watchRelease(null);
    widget.onMotion?.call(false);

    final Offset thrown = d.velocity.pixelsPerSecond;
    // Out along the way it was sent — a card pushed up leaves upward. The
    // throw decides the heading when there is one, otherwise the drag does.
    final Offset heading = thrown.distance > 220 ? thrown : _drag;
    // To the right is back, where every reader looks for the card before,
    // and there is no going back in a deck: a card sent that way comes home
    // rather than skipping on unread. Left, up and down still send it.
    final bool back = heading.dx > 0 && heading.dx.abs() > heading.dy.abs();
    // Either carried far enough or thrown hard enough. Distance alone made a
    // quick flick do nothing, which is the gesture most people actually make.
    final bool gone =
        !back && (_drag.distance > kDeckThrow.value || thrown.distance > 620);
    if (gone) {
      // Straight down, and thrown rather than carried: the one heading a
      // card is never sent in by accident, so it can mean something —
      // less like this. A drag that drifts downward on its way sideways
      // is not it.
      // The card after the deck is not a pill: it cannot be disliked.
      final Pill? leaving = widget.index < widget.deck.length
          ? widget.deck[widget.index]
          : null;
      final bool down =
          leaving != null &&
          widget.onDislike != null &&
          thrown.dy > 520 &&
          thrown.dy > thrown.dx.abs() * 1.8;
      if (down) {
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.lightImpact();
      }
      await _throwOff(
        heading,
        exit: down
            ? 'thrown down'
            : thrown.distance > 620
            ? 'thrown'
            : 'swiped',
        dislike: down ? leaving : null,
      );
    } else if (_dragTotalMove < 7) {
      // Barely moved: put it back where it was and turn it over, with
      // nothing to settle first — the card never went anywhere.
      setState(() => _drag = Offset.zero);
      _turnOver();
    } else {
      await _animateTo(Offset.zero);
      if (_flipped) _hintIn(_hintAfterBack);
    }
  }

  /// Sends the card on top off the table along [heading] and moves the deck
  /// on: the end of every throw, and of a free card whose page is done with
  /// it. [exit] is how its read ended; [dislike] is the card thrown down.
  Future<void> _throwOff(
    Offset heading, {
    required String exit,
    Pill? dislike,
  }) async {
    // The card's read ends as it is let go, not when it has flown: the
    // flight is the deck's, not the reader's. Flung, carried off past the
    // line, or thrown down, which says less like this. No card stands
    // again until the throw is over.
    _throwing = true;
    final CardRead? read = _read;
    if (read != null && widget.index < widget.deck.length) _close(read, exit);
    final double length = heading.distance;
    // The last thing on the table, thrown (see below): whoever holds the
    // deck is told as soon as the card is well on its way, not once its
    // flight has eased to a stop far off the screen, so what comes after
    // rises while the card is still going rather than after a beat of
    // empty table.
    final bool last = widget.count > 1 && widget.index >= widget.count - 1;
    final Future<void> flight = _animateTo(
      length == 0 ? const Offset(480, 0) : heading * (1100 / length),
    );
    await (last ? _flown(0.4, flight) : flight);
    if (!mounted) return;
    if (dislike != null) widget.onDislike!(dislike);

    // The card is gone, and it stays gone until the next one is here.
    //
    // This used to put the drag back first and move the deck on after,
    // which is what the throw stuttered on. The index arrives on the far
    // side of three writes to disk — `AppState.advance` records the new
    // position, the cards read and the ids seen before it tells anyone —
    // so for every frame in between, the deck drew the card that had just
    // left back in the middle of the screen at full size, and the card
    // behind it dropped from where it had risen to back down to where it
    // started. Two cards moving backwards, which is the whole of it.
    //
    // Waiting means the new index and the cleared drag land in the same
    // frame: didUpdateWidget clears it the moment a new card is on top, so
    // nothing is ever drawn in between.
    _rising = widget.index + 1 < widget.deck.length
        ? widget.deck[widget.index + 1].id
        : null;
    // The last thing on the table, thrown: whoever holds the deck takes
    // it away now (Today's shelf comes up, the viewer closes), and the
    // deck is faded out as it is. Put back, the card that had just left
    // came back to the middle of the fading table and was seen going
    // twice.
    final int thrownAt = widget.index;
    await widget.onAdvance();
    if (!mounted) return;
    if (last && widget.index == thrownAt) {
      _throwing = false;
      return;
    }

    // Unless nothing arrived. A deck of one wraps to the same index, and a
    // state that declines to advance would otherwise leave the reader
    // looking at the empty square where their card used to be. By here the
    // clear above has already happened when there was one to do, so this
    // is a no-op in every case but that.
    if (_drag != Offset.zero || _flipped) {
      setState(() {
        _drag = Offset.zero;
        _flipped = false;
        _turning = false;
      });
    }
    // The card now on top stands, face up, once the deck is built with it
    // — the new index lands with the next frame, not with the await — and
    // even where the deck wrapped round to the one that was just thrown.
    _throwing = false;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) _stand();
      })
      ..ensureVisualUpdate();
  }

  /// How long the back is read before the card shows how it is sent on,
  /// and how soon after a turn back to the front, which is a reader looking
  /// for the way on.
  static const Duration _hintAfterBack = Duration(seconds: 4);
  static const Duration _hintAfterFront = Duration(milliseconds: 600);

  Timer? _hintTimer;

  /// True once the hint has been shown here: it is shown once.
  bool _hinted = false;

  void _hintIn(Duration after) {
    _hintTimer?.cancel();
    if (!widget.swipeHint || _hinted) return;
    _hintTimer = Timer(after, _hint);
  }

  void _hint() {
    if (!mounted || !widget.swipeHint || _hinted) return;
    if (_dragging || _throwing || widget.index >= widget.deck.length) return;
    // Away for another tab or behind another screen: shown when it is
    // back, after the same wait, rather than to nobody.
    if (!(_presence?.showing ?? true)) {
      _hintIn(_hintAfterBack);
      return;
    }
    _hinted = true;
    widget.onSwipeHint?.call();
    if (!MediaQuery.disableAnimationsOf(context)) _lean();
  }

  /// The card leans aside and settles, twice, the second time less: the
  /// start of a throw, shown rather than explained. The card behind rises
  /// a little with it, as it does under a finger.
  Future<void> _lean() async {
    _controller.stop();
    final Animation<double> lean = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.0,
          end: -34.0,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: -34.0,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 32,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 0.0,
          end: -14.0,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 18,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: -14.0,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 20,
      ),
    ]).animate(_controller);
    void follow() {
      if (mounted && !_dragging) setState(() => _drag = Offset(lean.value, 0));
    }

    _controller
      ..duration = const Duration(milliseconds: 1400)
      ..reset();
    lean.addListener(follow);
    try {
      await _controller.forward().orCancel;
    } on TickerCanceled {
      // Taken by a finger part way: the card is the reader's from there.
    } finally {
      lean.removeListener(follow);
      _controller.duration = const Duration(milliseconds: 300);
    }
  }

  /// A tap on an option of a card answered before, read back: the face has
  /// felt it and marked the right answer; a moment on, the card turns to
  /// what it has to say.
  void _revisit() {
    if (_flipped || _turning) return;
    final int at = widget.index;
    Future.delayed(const Duration(milliseconds: 280), () {
      if (!mounted || widget.index != at || _flipped) return;
      _turnOver();
    });
  }

  /// Turn the card over.
  ///
  /// This used to be reached only through a pan that happened not to move,
  /// which worked for exactly as long as the deck's drag was the only thing
  /// listening: a second recogniser on the card — a press held to keep it —
  /// puts two of them in the arena, and a still finger then wins nothing at
  /// all. It is a tap, so it is on the tap.
  void _turnOver() {
    if (!mounted || _turning) return;
    // The card after the deck has no back.
    if (widget.index >= widget.deck.length) return;
    // A card that asks turns over when the reader commits, not on a stray
    // tap — otherwise the answer can be reached without ever guessing. A
    // card that has come back has an answer already, so it must be asked
    // again rather than opened for free.
    final top = widget.deck[widget.index];
    if (_coverOf(top) case final TodayPresent how) {
      _openCover(top, how);
      return;
    }
    final mustAnswer =
        widget.answerFor(top.id) == null || widget.reviewIds.contains(top.id);
    // A free card that has lost its page cannot be answered on it, and is
    // read instead, as a card that only tells.
    final bool asks = top.asksSomething && !_pageLost(top);
    if (widget.answering && asks && mustAnswer && !_answeredHere) {
      return;
    }
    HapticFeedback.selectionClick();
    _pages[top.id]?.settle();
    setState(() => _flipped = !_flipped);
    widget.onTurned?.call(_flipped);
    _read?.turned(toBack: _flipped);
    _hintIn(_flipped ? _hintAfterBack : _hintAfterFront);
    // The turn itself, for the reader's own trace: a card turned over is a
    // card read, and the dealer hears it. PostHog hears it once, with the
    // rest of how the card was read, when the card leaves (CardRead).
    if (_flipped &&
        !widget.answering &&
        !_answeredHere &&
        top.isGraded &&
        widget.answerFor(top.id) == null) {
      widget.onPeek?.call(top);
    }
    if (_flipped) {
      final DateTime? upAt = _upAt;
      Trace.instance.note('card flipped', {
        'pill_id': top.id,
        'ms_to_flip': upAt == null
            ? null
            : DateTime.now().difference(upAt).inMilliseconds,
      });
    }
  }

  /// Done once the throw's controller has run [share] of its way, or once
  /// [flight] is over, whichever comes first.
  Future<void> _flown(double share, Future<void> flight) {
    final Completer<void> done = Completer<void>();
    void check() {
      if (!done.isCompleted && _controller.value >= share) done.complete();
    }

    _controller.addListener(check);
    flight.whenComplete(() {
      if (!done.isCompleted) done.complete();
    });
    return done.future.whenComplete(() => _controller.removeListener(check));
  }

  Future<void> _animateTo(Offset target) async {
    final start = _drag;
    _controller.reset();
    final anim = Tween<Offset>(
      begin: start,
      end: target,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    void listener() {
      if (mounted) setState(() => _drag = anim.value);
    }

    anim.addListener(listener);
    await _controller.forward();
    anim.removeListener(listener);
  }

  /// How far the top card has travelled towards being gone, 0 to 1.
  ///
  /// Everything behind it is placed against this rather than against its
  /// integer position in the stack. That is the whole fix: a card sitting at
  /// depth 1 used to hold a fixed opacity, scale and offset until the index
  /// moved, and then snap to the top card's values in a single frame — which
  /// is what read as the card underneath lighting up all at once. Sliding
  /// depth by the drag means that by the time the index actually moves, the
  /// card below is already exactly where the new top card belongs, and the
  /// change of index is invisible.
  double get _progress => (_drag.distance / 220).clamp(0.0, 1.0);

  /// The tallest a card goes against its own width.
  ///
  /// The deck takes the room it is given, up to this. At 1.55 it sat in
  /// the middle of the screen with a band of black above and below, which
  /// reads as a card measured for a smaller phone; past this it stops
  /// being a card and becomes a column.
  ///
  /// 1.92: at 1.82 a tall Android phone (412 by 915) stopped the card some
  /// thirty points short of the tab bar, a band of black the owner reads as
  /// a card too small for its phone.
  static const double _cardAspect = 1.92;

  /// The least black kept below the deck: room for the next card's edge.
  static const double _air = 10;

  /// The least kept above it, under the row over the deck: little, so the
  /// card stands with its page's head rather than apart from it, but not
  /// touching it (two read as stuck to "Today" on a phone, 16 December).
  static const double _airTop = 7;

  /// The card's height in [box]: the room less the air above and below,
  /// up to a card's tallest proportion.
  static double heightIn(BoxConstraints box) => math.min(
    math.max(0, box.maxHeight - _airTop - _air),
    box.maxWidth * _cardAspect,
  );

  /// How much of the card behind shows under the one being read, on every
  /// phone. It used to be sixteen points down less what the smaller card
  /// lost: eight on a small phone, five on a large one, where the sliver
  /// thinned to a line and its rounded ends to nothing.
  static const double _peek = 6;

  /// How much smaller each card further back is drawn.
  static const double _shrink = 0.035;

  /// How far a card further back is drawn toward the page's own colour.
  static double _dimBehind(Palette p) => p.isDark ? 0.4 : 0.45;

  @override
  Widget build(BuildContext context) {
    final remaining = widget.count - widget.index;
    // Three: the card being read, the one behind it, and the one after
    // that waiting at nothing — it fades in only as the top card leaves,
    // so what is on screen is never more than the next question.
    final visible = math.min(3, remaining);
    if (visible <= 0) return const SizedBox.shrink();

    // As big as the room allows, short of a slab: the card takes the
    // height it is given, minus a little black at each end so the deck
    // reads as sitting in a space rather than jammed into one, and stops
    // at a card's tallest proportion.
    //
    // A card's own scrolling — a back too long for a very large text size —
    // is the card's, measured by the card, and goes no further: the screen
    // the deck is on does not scroll when a card does.
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (_) => true,
      child: NotificationListener<ScrollNotification>(
        onNotification: (_) => true,
        // At the top of its room, under the row over it, rather than in
        // its middle: where a tall phone leaves more than a card's tallest
        // proportion, the black left over goes under the deck.
        child: Pad(
          padding: const EdgeInsets.only(top: _airTop),
          child: Align(
            alignment: Alignment.topCenter,
            child: LayoutBuilder(
              builder: (context, box) {
                final double height = heightIn(
                  box.copyWith(maxHeight: box.maxHeight + _airTop),
                );
                // The size a free card's page is drawn at, which it is told.
                final Size card = Size(box.maxWidth, height);
                if (card != _cardSize) {
                  _cardSize = card;
                  _queuePages();
                }
                final Pill? top = _top;
                return SizedBox(
                  width: box.maxWidth,
                  height: height,
                  // A free card in front comes in whole: the deck is out of
                  // sight until its page has drawn, then the card and its
                  // drawing come in together, and the cards behind it with
                  // them, never first in its place (PageHold). A card that
                  // rises to the front from under a thrown one drew its page
                  // there, and is whole already.
                  child: PageHold(
                    page: top == null ? null : _pages[top.id],
                    // The frame before its page is made, held already, so it
                    // does not show for a frame and then go.
                    waiting:
                        top != null && top.hasPage && WebSurfaces.available,
                    child: Stack(children: _layers(context, visible, height)),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// The cards on the table, the one furthest back first.
  List<Widget> _layers(BuildContext context, int visible, double height) {
    final progress = _progress;
    final Palette palette = context.p;

    final layers = <Widget>[];
    for (var d = visible - 1; d >= 0; d--) {
      final int k = widget.index + d;
      final isTop = d == 0;
      final Pill? pill = k < widget.deck.length ? widget.deck[k] : null;
      final given = pill == null ? null : widget.answerFor(pill.id);

      // Every depth is built the same shape, whether or not it is the one
      // being read. A card used to be a bare PillCard underneath and a
      // FlipCard on top, which meant the frame the deck landed on threw away
      // the card the reader was about to look at and built it again from
      // nothing — a whole card laid out in the one frame that has to be
      // smooth. Same widgets at every depth, and the card that rises keeps
      // the element it already had: that frame now pays for a transform.
      //
      // The back face is the exception, because it is the one thing a card
      // underneath truly does not have. FlipCard does not build it below a
      // half turn, and nothing but the top card is ever turned.
      final bool controls = isTop;
      final Skill? skill = pill == null ? null : widget.skillOf?.call(pill);
      final VoidCallback? onSkill =
          pill == null || skill == null || !controls || widget.onSkill == null
          ? null
          : () {
              _read?.opened('skill');
              widget.onSkill!(pill, skill);
            };
      final TodayPresent? cover = pill == null ? null : _coverOf(pill);
      Widget card = pill == null
          ? widget.trailing!
          : cover != null
          ? TodayCover(pill: pill, how: cover)
          : FlipCard(
              showBack: isTop && _flipped,
              onTurned: isTop ? () => _turning = false : null,
              front: PillCard(
                pill: pill,
                flipped: false,
                isReview: widget.reviewIds.contains(pill.id),
                isOwn: widget.ownIds.contains(pill.id),
                home: widget.home,
                note: widget.notes[pill.id],
                noteIcon: widget.noteIcons[pill.id],
                onNote: !controls || widget.onNote == null
                    ? null
                    : () {
                        _read?.opened('why');
                        widget.onNote!(pill);
                      },
                skill: skill,
                onSkill: onSkill,
                level: widget.levelOf?.call(pill),
                // A deck read again gives every card its answer, the ones
                // under the top too: a card answered before rises already
                // marked "yours", instead of coming up bare and getting its
                // mark a frame later. A deck being answered keeps it to the
                // top, where answering happens.
                given: controls || !widget.answering ? given : null,
                // The save and share, and the heart of a card liked, on every
                // card in the deck, live only on the one being read: a card
                // rises with them on it, instead of their popping in once it
                // has come up.
                saved: widget.isSaved(pill.id),
                onSave: () => widget.onSave(pill),
                controlsLive: controls,
                liked: widget.isLiked?.call(pill.id) ?? false,
                onLike: !controls || widget.onLike == null
                    ? null
                    : () => widget.onLike!(pill),
                onShare: () => widget.onShare(pill),
                onMoreLess: !controls || widget.onMoreLess == null
                    ? null
                    : (more) => widget.onMoreLess!(pill, more),
                page: _pages[pill.id],
                onPageMessage: controls
                    ? (message) => _fromPage(pill, message)
                    : null,
                // Read back, a card nobody answered can be answered now, with
                // all the feedback it had on the day; one answered keeps its
                // answer, and a tap on an option turns it ([_revisit]).
                onRevisit: controls && !widget.answering ? _revisit : null,
                skipped:
                    !widget.answering &&
                    given == null &&
                    pill.asksSomething &&
                    (widget.readBefore?.call(pill.id) ?? false),
                onAnswer:
                    !controls ||
                        !(widget.answering || given == null || _answeredHere) ||
                        _shownBefore(pill)
                    ? null
                    : (response, confidence, reason) {
                        // The answer's own feel, on the frame it is given:
                        // firmer for right, light for wrong — acknowledged,
                        // never punished.
                        if (pill.isGraded &&
                            !pill.challenge.accepts(response)) {
                          HapticFeedback.lightImpact();
                        } else {
                          HapticFeedback.mediumImpact();
                        }
                        widget.onAnswer(pill.id, response, confidence, reason);
                        setState(() {
                          _answeredHere = true;
                          _flipped = true;
                          _turning = true;
                        });
                        _read?.turned(toBack: true);
                        _hintIn(_hintAfterBack);
                      },
              ),
              back: !isTop
                  ? const SizedBox.shrink()
                  : PillCard(
                      pill: pill,
                      flipped: true,
                      isReview: widget.reviewIds.contains(pill.id),
                      isOwn: widget.ownIds.contains(pill.id),
                      home: widget.home,
                      skill: skill,
                      onSkill: onSkill,
                      given: given,
                      move: given == null ? null : widget.moveOf?.call(pill),
                      saved: widget.isSaved(pill.id),
                      onSave: () => widget.onSave(pill),
                      liked: widget.isLiked?.call(pill.id) ?? false,
                      onLike: widget.onLike == null
                          ? null
                          : () => widget.onLike!(pill),
                      onShare: () => widget.onShare(pill),
                      // Why this card, from the foot beside Go deeper.
                      onNote: widget.onNote == null
                          ? null
                          : () {
                              _read?.opened('why');
                              widget.onNote!(pill);
                            },
                    ),
            );

      // Continuous depth: 1 becomes 0 as the top card leaves.
      final depth = isTop ? 0.0 : d - progress;
      final translateY = depth * (_peek + height * _shrink / 2);
      final scale = 1 - depth * _shrink;
      // The card being dragged stays solid. Fading it turned it into a
      // window onto the card underneath, and two legible questions printed
      // over each other read as a fault rather than as one card leaving. It
      // travels far enough to clear the screen on its own.
      //
      // Behind it, only the next one, solid and quieter: drawn toward the
      // page's colour, and brought back to its own as the top card goes.
      // It used to be faded, and a faded card is a window — the shadow of
      // the card in front and the page showed through, and the edge of the
      // deck read as a grey or olive band. A stack that showed every card
      // it holds would show four questions at once, which is three more
      // than the reader asked for and a spoiler of the rest of the day, so
      // the third is drawn at nothing and arrives only as the top card goes.
      final double dim = isTop
          ? 0.0
          : math.min(depth, 1.0) * _dimBehind(palette);
      final double opacity = depth <= 1 ? 1.0 : (2 - depth).clamp(0.0, 1.0);

      card = Opacity(
        opacity: opacity,
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..translateByDouble(
              isTop ? _drag.dx : 0.0,
              isTop ? translateY + _drag.dy : translateY,
              0.0,
              1.0,
            )
            ..scaleByDouble(scale, scale, 1.0, 1.0)
            // Tilt follows the sideways travel only: a card lifted straight
            // up should rise, not spin.
            ..rotateZ(isTop ? _drag.dx * 0.035 * math.pi / 180 : 0.0),
          child: CardDim(
            amount: dim,
            ground: palette.surface,
            radius: 34,
            child: card,
          ),
        ),
      );

      // Same reason as above: one shape at every depth. The card underneath
      // is not listening because it is inside an IgnorePointer, not because
      // it was given a different widget to be. Every depth has its read
      // handed down too — none, for a card nobody is reading yet.
      layers.add(
        Positioned.fill(
          key: ValueKey(pill?.id ?? 'trailing'),
          child: IgnorePointer(
            ignoring: !isTop,
            child: Listener(
              onPointerDown: isTop ? (_) => _read?.touched() : null,
              child: GestureDetector(
                onTap: _turnOver,
                onPanStart: _onPanStart,
                onPanUpdate: _onPanUpdate,
                onPanEnd: _onPanEnd,
                // Only the card on top moves on its own: a living scene on
                // the card waiting behind it holds still until it rises.
                child: TickerMode(
                  enabled: isTop,
                  child: CardReadScope(
                    read: isTop ? () => _read : null,
                    child: card,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return layers;
  }
}

/// The deck before its cards have come: the card in front and the edge of
/// the one behind it, where they will stand, the way a feed opens on the
/// outline of its first post rather than on a wheel. Sized as the deck sizes
/// its cards, so nothing moves when the cards arrive.
///
/// The outline is a card's own: its subject's mark and name and the chip at
/// the head, the question's three lines, the drawing under them, and at the
/// foot the line to bring it up with and its two round buttons. A soft light
/// crosses the shapes from left to right and rests, as a feed's does; still
/// for a reader who asked for less motion.
class DeckSkeleton extends StatefulWidget {
  const DeckSkeleton({super.key});

  @override
  State<DeckSkeleton> createState() => _DeckSkeletonState();
}

class _DeckSkeletonState extends State<DeckSkeleton>
    with SingleTickerProviderStateMixin {
  /// One pass of the light and its rest.
  late final AnimationController _light = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  );

  /// The part of each cycle the light takes to cross.
  static const double _crossing = 0.68;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Still, for a reader who asked for less motion.
    if (MediaQuery.disableAnimationsOf(context)) {
      _light.stop();
    } else if (!_light.isAnimating) {
      _light.repeat();
    }
  }

  @override
  void dispose() {
    _light.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final bool dark = p.isDark;
    final Color ink = p.ink;
    // The card a shade off the page, the shapes on it a shade further, and
    // the light a shade lighter than they are: three steps of one grey.
    final Color card = Color.alphaBlend(
      ink.withValues(alpha: dark ? 0.065 : 0.05),
      p.surface,
    );
    final Color behind = Color.alphaBlend(
      ink.withValues(alpha: dark ? 0.035 : 0.03),
      p.surface,
    );
    final Color shape = Color.alphaBlend(
      ink.withValues(alpha: dark ? 0.075 : 0.07),
      card,
    );
    final Color glow = dark
        ? Colors.white.withValues(alpha: 0.07)
        : Colors.white.withValues(alpha: 0.75);

    Widget bar(double width, double tall, {double? radius}) => Container(
      width: width,
      height: tall,
      decoration: BoxDecoration(
        color: shape,
        borderRadius: rounded(radius ?? tall / 2),
      ),
    );
    Widget round(double size) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: shape, shape: BoxShape.circle),
    );

    return Pad(
      padding: const EdgeInsets.only(top: _PillCardStackState._airTop),
      child: Align(
        alignment: Alignment.topCenter,
        child: LayoutBuilder(
          builder: (context, box) {
            // The deck's own measure (_PillCardStackState.build).
            final double height = _PillCardStackState.heightIn(
              box.copyWith(
                maxHeight: box.maxHeight + _PillCardStackState._airTop,
              ),
            );
            const double shrink = _PillCardStackState._shrink;
            final double down = _PillCardStackState._peek + height * shrink / 2;
            // The question's lines at the size a card sets its question.
            final double q = math.max(height * 0.034, 18) * 0.92;
            final double inner = box.maxWidth - 52;
            final Widget shapes = Pad(
              padding: const EdgeInsets.fromLTRB(26, 26, 26, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // The head: the subject's mark and name, the chip.
                  Row(
                    children: [
                      round(14),
                      const Gap.across(9),
                      bar(inner * 0.22, 10),
                      const Spacer(),
                      bar(inner * 0.3, 22),
                    ],
                  ),
                  SizedBox(height: height * 0.045),
                  // The question.
                  bar(inner * 0.94, q, radius: 7),
                  SizedBox(height: q * 0.45),
                  bar(inner * 0.86, q, radius: 7),
                  SizedBox(height: q * 0.45),
                  bar(inner * 0.58, q, radius: 7),
                  SizedBox(height: height * 0.05),
                  // The drawing.
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: shape.withValues(alpha: shape.a * 0.7),
                        borderRadius: rounded(22),
                      ),
                    ),
                  ),
                  SizedBox(height: height * 0.045),
                  // The foot: the line to bring it up with, save and share.
                  Row(
                    children: [
                      bar(inner * 0.36, 10),
                      const Spacer(),
                      round(34),
                      const Gap.across(10),
                      round(34),
                    ],
                  ),
                ],
              ),
            );
            return SizedBox(
              key: const ValueKey('deck-skeleton-card'),
              width: box.maxWidth,
              height: height,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // The edge of the card behind, as the deck shows it.
                  Positioned.fill(
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..translateByDouble(0.0, down, 0.0, 1.0)
                        ..scaleByDouble(1 - shrink, 1 - shrink, 1.0, 1.0),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: behind,
                          borderRadius: rounded(34),
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: card,
                        borderRadius: rounded(34),
                      ),
                      // The light lights the shapes alone, never the card's
                      // ground between them.
                      child: AnimatedBuilder(
                        animation: _light,
                        builder: (context, child) {
                          final double v = _light.value;
                          if (v >= _crossing) return child!;
                          final double t = Curves.easeInOut.transform(
                            v / _crossing,
                          );
                          return ShaderMask(
                            blendMode: BlendMode.srcATop,
                            shaderCallback: (rect) {
                              // A band a third of the card wide, leaning a
                              // little, from off the left edge to off the right.
                              final double x = -0.45 + t * 1.9;
                              return LinearGradient(
                                begin: Alignment(x * 2 - 1 - 0.7, -0.25),
                                end: Alignment(x * 2 - 1 + 0.7, 0.25),
                                colors: [
                                  glow.withValues(alpha: 0),
                                  glow,
                                  glow.withValues(alpha: 0),
                                ],
                                stops: const [0, 0.5, 1],
                              ).createShader(rect);
                            },
                            child: child,
                          );
                        },
                        child: shapes,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
