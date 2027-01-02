/// The start's second part, a taste of the app itself: three real cards,
/// played with the gestures they are played with every day, what stays of
/// them, and a book put aside for tonight.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:intl/intl.dart';

import '../data/books.dart';
import '../data/pill_bank.dart';
import '../data/skill_levels.dart';
import '../data/topics.dart';
import '../explore/blocks/core/books_block.dart' show BookCover;
import '../l10n/l10n.dart';
import '../measure/card_read.dart';
import '../measure/session.dart' show FirstCard;
import '../models/pill.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/fit_text.dart';
import '../widgets/learn_looks.dart' show markedSkills, scoredSkills;
import '../widgets/pill_card_stack.dart';
import '../widgets/share_sheet.dart';
import '../widgets/skill_score.dart' show todayMoveOf;
import 'start_icons.dart';
import 'start_look.dart';
import 'start_model.dart';
import 'start_tastes.dart';

// ── Three cards, played ─────────────────────────────────────────────────

/// What the reader is being shown about a card, one thing at a time.
enum _Step {
  /// The first one: theirs to play.
  play,

  /// Held, it is liked.
  like,

  /// To the left, and the next one comes.
  swipe,

  /// The one after.
  again,

  /// Down, and fewer like it.
  down,

  /// The last one, with nothing left to show.
  last,
  free,

  /// Liked on a later card: what that does.
  more,
}

enum _Gesture { tap, hold, left, down }

/// The first three of today's five, on the deck Today deals from: played,
/// liked, sent on and thrown down as they always are. Each gesture is said
/// once, when it is the one to make, by the title and by a finger that makes
/// it over the card.
class StartCards extends StatefulWidget {
  const StartCards({super.key, required this.model, required this.onDone});

  final StartModel model;
  final VoidCallback onDone;

  @override
  State<StartCards> createState() => _StartCardsState();
}

class _StartCardsState extends State<StartCards> {
  AppState get _app => widget.model.app;

  /// The cards, as they stood when the page came up: throwing one never
  /// deals the others again.
  List<Pill> _deck = const [];
  int _index = 0;

  _Step _step = _Step.play;
  _Gesture? _finger;
  bool _played = false;
  bool _toast = false;
  CardStint? _thrown;
  bool _down = false;
  final List<Timer> _waits = [];
  Timer? _still;
  final Stopwatch _clock = Stopwatch()..start();
  late int _before = widget.model.seconds;

  @override
  void initState() {
    super.initState();
    widget.model.addListener(_heard);
    _deal();
  }

  @override
  void dispose() {
    widget.model.removeListener(_heard);
    _stop();
    super.dispose();
  }

  void _heard() {
    // The morning is dealt again as the page comes up, by what was just
    // said (StartFlow): nothing was played yet.
    if (_index == 0 && !_played) _deal();
  }

  void _deal() {
    final List<Pill> now = widget.model.playing;
    final int at = _app.todayIndex.clamp(0, now.length);
    final bool same =
        _deck.length == now.length &&
        _index == at &&
        [for (int i = 0; i < now.length; i++) now[i].id == _deck[i].id]
            .every((s) => s);
    if (same) return;
    _deck = now;
    _index = at;
    if (_deck.isEmpty || _index >= _deck.length) return;
    _enter(_index);
    if (mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(_bar);
      });
    }
  }

  // ── What is said, and when ───────────────────────────────────────────

  void _stop() {
    for (final Timer t in _waits) {
      t.cancel();
    }
    _waits.clear();
    _still?.cancel();
  }

  void _after(int ms, VoidCallback then) => _waits.add(
    Timer(Duration(milliseconds: ms), () {
      if (mounted) then();
    }),
  );

  bool get _isLast => _index == _deck.length - 1;

  /// Whether a tap on the card turns it: a card of words alone. The others
  /// are pages, which take the finger and turn when they are answered.
  static bool _taps(Pill p) => p.web == null && !p.asksSomething;

  /// The card at [i] has come to the top.
  void _enter(int i) {
    _stop();
    _played = false;
    _finger = null;
    _step = i == 0
        ? _Step.play
        : i == _deck.length - 1
        ? _Step.last
        : _Step.again;
    if (_taps(_deck[i])) {
      _after(
        i == 0 ? 1100 : 3600,
        () => setState(() => _finger = _Gesture.tap),
      );
    }
  }

  /// The card in front has given what it had: answered, turned, said how it
  /// was, or played with and then left alone for a while.
  void _gave() {
    if (_played || !mounted || _index >= _deck.length) return;
    _played = true;
    _stop();
    setState(() => _finger = null);
    final int at = _index;
    void say(_Step step, _Gesture? g, {int wait = 500}) {
      if (_index != at) return;
      setState(() => _step = step);
      if (g != null) _after(wait, () => setState(() => _finger = g));
    }

    if (at == 0 && _deck.length > 1) {
      _after(1900, () {
        // Liked already, without being told: on to the next thing.
        if (_app.isLiked(_deck[at].id)) return _toSwipe();
        say(_Step.like, _Gesture.hold);
        _after(7000, _toSwipe);
      });
    } else if (!_isLast) {
      if (at == 1) _after(1900, () => say(_Step.down, _Gesture.down));
    } else {
      _after(3200, () => say(_Step.free, null));
    }
  }

  void _toSwipe() {
    if (_index != 0 || _step == _Step.swipe) return;
    _stop();
    setState(() {
      _step = _Step.swipe;
      _finger = null;
    });
    _after(900, () => setState(() => _finger = _Gesture.left));
  }

  void _touched() {
    _still?.cancel();
    // A finger on the card: the one that was showing it is not needed.
    if (_finger != null) setState(() => _finger = null);
  }

  void _letGo() {
    _still?.cancel();
    if (!_played) _still = Timer(const Duration(milliseconds: 6500), _gave);
  }

  void _bar() {
    if (_deck.isEmpty) return;
    widget.model
      ..within = ((_index + 0.35) / _deck.length).clamp(0, 1)
      ..touch();
  }

  Future<void> _advance() async {
    final int at = _index;
    if (at >= _deck.length) return;
    final CardStint? read = _thrown;
    _thrown = null;
    final bool down = _down;
    _down = false;
    _stop();
    await _app.advance(read: read?.facts ?? const {});
    if (!mounted) return;
    setState(() {
      _index = at + 1;
      _finger = null;
      if (_index < _deck.length) _enter(_index);
    });
    widget.model.seconds = _before + _clock.elapsed.inSeconds;
    _bar();
    if (_index >= _deck.length) {
      // A breath on the empty table; longer where the note is still up.
      _after(down ? 1000 : 380, widget.onDone);
    }
  }

  void _dislike(Pill pill) {
    _down = true;
    _app.dislike(pill.id);
    if (_app.lessHintDue) unawaited(_app.markLessHintSeen());
    setState(() => _toast = true);
    Timer(const Duration(milliseconds: 2000), () {
      if (mounted) setState(() => _toast = false);
    });
  }

  void _like(Pill pill) {
    _app.toggleLiked(pill.id);
    setState(() => _finger = null);
    if (!_app.isLiked(pill.id)) return;
    if (_index == 0 && _deck.length > 1) {
      _played = true;
      _toSwipe();
    } else {
      setState(() => _step = _Step.more);
    }
  }

  // ── The page ─────────────────────────────────────────────────────────

  (String, String) _words(BuildContext context) {
    final l = context.l10n;
    if (_deck.isEmpty) return (l.startPlayTitle, '');
    final Pill card = _deck[_index.clamp(0, _deck.length - 1)];
    final String? key = topicKeyForName(card.topic);
    final String subject = l.subjectOf(card.topic);
    final String chosen = widget.model.loved.contains(key)
        ? l.startForLoved(subject)
        : l.startForSurprise;
    return switch (_step) {
      _Step.play => (
        _taps(card) ? l.startTurnTitle : l.startPlayTitle,
        // The first page with a card's own words on it, and those are in
        // English for everybody: said before the reader wonders.
        widget.model.inEnglish ? l.startInEnglish : chosen,
      ),
      _Step.like => (l.startLikeTitle, l.startLikeLine),
      _Step.swipe => (l.startSwipeTitle, l.startSwipeLine),
      _Step.again => (l.startPlayTooTitle, chosen),
      _Step.down => (l.startDownTitle, l.startDownLine),
      _Step.last => (l.startLastTitle, chosen),
      _Step.free => (l.startFreeTitle, l.startFreeLine),
      _Step.more => (l.startMoreTitle, l.startMoreLine(subject)),
    };
  }

  @override
  Widget build(BuildContext context) {
    final StartGeo geo = StartGeo.of(context);
    final AppState app = _app;
    final (String title, String line) = _words(context);
    final Pill? card = _index < _deck.length ? _deck[_index] : null;
    return Stack(
      children: [
        Positioned.fill(
          child: Padding(
            padding: EdgeInsets.only(top: geo.top, bottom: geo.low + 2),
            child: Column(
              children: [
                // The words keep their height as they change, so the card
                // under them never moves.
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: geo.side),
                  child: Semantics(
                    liveRegion: true,
                    container: true,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      reverseDuration: const Duration(milliseconds: 140),
                      layoutBuilder: (now, before) => Stack(
                        alignment: Alignment.topCenter,
                        children: [...before, ?now],
                      ),
                      child: Column(
                        key: ValueKey('$title$line'),
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Rise(0, child: StartTitle(title)),
                          SizedBox(height: geo.small ? 6 : 9),
                          Rise(1, child: StartSub(line)),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: geo.pick(14, small: 10)),
                Expanded(
                  child: Rise(
                    2,
                    child: Padding(
                      // Today's own margins: the card stands as wide as it
                      // will every day.
                      padding: EdgeInsets.symmetric(
                        horizontal:
                            geo.side - (geo.small ? 20 : 24) + kDeckMargin,
                      ),
                      child: Listener(
                        onPointerDown: (_) => _touched(),
                        onPointerUp: (_) => _letGo(),
                        onPointerCancel: (_) => _letGo(),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (_deck.isNotEmpty) _stack(app),
                            if (_finger case final _Gesture g?)
                              if (card != null)
                                _Finger(
                                  key: ValueKey('${card.id}-${g.name}'),
                                  gesture: g,
                                  // A page that is played with the finger
                                  // keeps its middle for itself: the deck is
                                  // moved by the question above it.
                                  high: card.web?.touch == WebTouch.drags,
                                ),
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
        Positioned(
          left: geo.side,
          right: geo.side,
          bottom: geo.low + 22,
          child: IgnorePointer(
            child: AnimatedSlide(
              offset: Offset(0, _toast ? 0 : 0.6),
              duration: const Duration(milliseconds: 400),
              curve: const Cubic(0.2, 1.2, 0.4, 1),
              child: AnimatedOpacity(
                opacity: _toast ? 1 : 0,
                duration: const Duration(milliseconds: 250),
                child: Center(child: _Note(context.l10n.startLessToast)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _stack(AppState app) => PillCardStack(
    key: const ValueKey('start-deck'),
    deck: _deck,
    index: _index,
    onAdvance: _advance,
    onRead: (stint) {
      if (stint.thrown) {
        _thrown = stint;
      } else {
        app.cardClosed(stint, where: 'today');
      }
    },
    onStand: (_) => FirstCard.shown(app.firstCardFacts),
    readBefore: (id) => app.seenIds.contains(id),
    home: app.place,
    reviewIds: const {},
    answerFor: app.answerFor,
    onAnswer: (id, response, confidence, reason) {
      app.recordAnswer(id, response, confidence: confidence, reason: reason);
      _gave();
    },
    onReact: (id, reaction) {
      app.react(id, reaction);
      _gave();
    },
    onTurned: (toBack) {
      if (toBack) _gave();
    },
    isSaved: app.isSaved,
    onSave: (pill) {
      app.toggleSaved(pill.id);
      setState(() {});
    },
    isLiked: app.isLiked,
    onLike: _like,
    onDislike: _dislike,
    onShare: (pill) => showShareSheet(context, pill),
    skillOf: (pill) => skillMarkOf(pill, markedSkills(app)),
    moveOf: (pill) =>
        todayMoveOf(app, pill, skillMarkOf(pill, scoredSkills(app))),
  );
}

/// The note under the finger that threw a card down.
class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 46),
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
    decoration: BoxDecoration(
      color: kStartInk,
      borderRadius: BorderRadius.circular(23),
      boxShadow: const [
        BoxShadow(
          color: Colors.black,
          blurRadius: 30,
          offset: Offset(0, 16),
          spreadRadius: -10,
        ),
      ],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const StartSign('check', size: 18, ink: kStartOnInk, weight: 2.6),
        const SizedBox(width: 9),
        Flexible(
          child: Text(
            text,
            style: AppText.body(
              size: 15,
              height: 20 / 15,
              weight: FontWeight.w600,
              color: kStartOnInk,
            ),
          ),
        ),
      ],
    ),
  );
}

/// A finger making the gesture over the card, again and again until the
/// reader's own takes its place.
class _Finger extends StatefulWidget {
  const _Finger({super.key, required this.gesture, required this.high});

  final _Gesture gesture;
  final bool high;

  @override
  State<_Finger> createState() => _FingerState();
}

class _FingerState extends State<_Finger> with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: Duration(
      milliseconds: switch (widget.gesture) {
        _Gesture.tap => 1700,
        _Gesture.hold => 2400,
        _Gesture.left || _Gesture.down => 2000,
      },
    ),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      // Still, where it presses or sets off from.
      _loop.value = switch (widget.gesture) {
        _Gesture.tap => 0.5,
        _Gesture.hold => 0.5,
        _Gesture.left || _Gesture.down => 0.5,
      };
    } else if (!_loop.isAnimating) {
      _loop.repeat();
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  /// [stops] of (when, value), eased between one and the next.
  static double _at(double t, List<(double, double)> stops, Curve curve) {
    for (int i = 1; i < stops.length; i++) {
      if (t <= stops[i].$1) {
        final (double a, double va) = stops[i - 1];
        final (double b, double vb) = stops[i];
        if (b == a) return vb;
        return va + (vb - va) * curve.transform((t - a) / (b - a));
      }
    }
    return stops.last.$2;
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: Align(
        alignment: Alignment(0, widget.high ? -0.62 : 0.12),
        child: AnimatedBuilder(
          animation: _loop,
          builder: (context, _) {
            final double t = _loop.value;
            const Curve soft = Curves.easeInOut;
            const Curve drag = Cubic(0.5, 0, 0.3, 1);
            double opacity, scale, ring = 9;
            Offset by = Offset.zero;
            switch (widget.gesture) {
              case _Gesture.tap:
                opacity = _at(t, const [
                  (0, 0),
                  (0.22, 1),
                  (0.54, 1),
                  (0.8, 0),
                  (1, 0),
                ], soft);
                scale = _at(t, const [
                  (0, 1.25),
                  (0.22, 1.1),
                  (0.38, 0.82),
                  (0.54, 1.06),
                  (0.8, 1.25),
                  (1, 1.25),
                ], soft);
              case _Gesture.hold:
                opacity = _at(t, const [
                  (0, 0),
                  (0.18, 1),
                  (0.74, 1),
                  (0.92, 0),
                  (1, 0),
                ], soft);
                scale = _at(t, const [
                  (0, 1.25),
                  (0.18, 1.08),
                  (0.3, 0.8),
                  (0.74, 0.8),
                  (0.92, 1.2),
                  (1, 1.2),
                ], soft);
                ring = _at(t, const [
                  (0, 9),
                  (0.18, 9),
                  (0.3, 20),
                  (0.74, 20),
                  (0.92, 9),
                  (1, 9),
                ], soft);
              case _Gesture.left:
                opacity = _at(t, const [
                  (0, 0),
                  (0.22, 1),
                  (0.72, 1),
                  (0.9, 0),
                  (1, 0),
                ], drag);
                scale = _at(t, const [
                  (0, 1),
                  (0.22, 0.9),
                  (0.72, 0.9),
                  (1, 1),
                ], drag);
                by = Offset(
                  _at(t, const [
                    (0, 70),
                    (0.22, 62),
                    (0.72, -88),
                    (0.9, -116),
                    (1, -116),
                  ], drag),
                  0,
                );
              case _Gesture.down:
                opacity = _at(t, const [
                  (0, 0),
                  (0.22, 1),
                  (0.72, 1),
                  (0.9, 0),
                  (1, 0),
                ], drag);
                scale = _at(t, const [
                  (0, 1),
                  (0.22, 0.9),
                  (0.72, 0.9),
                  (1, 1),
                ], drag);
                by = Offset(
                  0,
                  _at(t, const [
                    (0, -70),
                    (0.22, -62),
                    (0.72, 92),
                    (0.9, 120),
                    (1, 120),
                  ], drag),
                );
            }
            return Opacity(
              opacity: opacity,
              child: Transform.translate(
                offset: by,
                child: Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const RadialGradient(
                        center: Alignment(0, -0.4),
                        colors: [Color(0xF2FFFFFF), Color(0xB8FFFFFF)],
                      ),
                      boxShadow: [
                        const BoxShadow(
                          color: Color(0x99000000),
                          blurRadius: 26,
                          offset: Offset(0, 10),
                          spreadRadius: -4,
                        ),
                        BoxShadow(
                          color: const Color(0x38FFFFFF),
                          spreadRadius: ring,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

// ── What stays ──────────────────────────────────────────────────────────

/// What is the reader's already: the cards just read, each by the one line
/// worth keeping, and what three a sitting come to in a year.
class StartKept extends StatefulWidget {
  const StartKept({super.key, required this.model});

  final StartModel model;

  @override
  State<StartKept> createState() => _StartKeptState();
}

class _StartKeptState extends State<StartKept>
    with SingleTickerProviderStateMixin {
  late final AnimationController _count = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2650),
  );

  /// The cards, as they were when the page came up.
  late final List<Pill> _read = widget.model.read;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_count.status == AnimationStatus.dismissed) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _count.value = 1;
      } else {
        _count.forward();
      }
    }
  }

  @override
  void dispose() {
    _count.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final int s = widget.model.seconds;
    final String line = s <= 0 || s > 420
        ? l.startKeptLine
        : s < 60
        ? l.startKeptSeconds(s)
        : l.startKeptMinutes(s ~/ 60, s % 60);
    final int n = _read.length;
    final int year = widget.model.app.todaysDeck.length.clamp(1, 20) * 365;
    final NumberFormat format = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    );
    final double w = geo.pick(52, middle: 46, small: 40);
    return StartPageFrame(
      title: StartTitle(l.startKeptTitle(n)),
      sub: StartSub(line),
      needs: geo.pick(470, middle: 400, small: 330),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: geo.pick(28, middle: 16, small: 12)),
          for (final (int i, Pill p) in _read.indexed)
            Rise(
              2,
              after: 110 + i * 130,
              child: Container(
                padding: EdgeInsets.symmetric(
                  vertical: geo.pick(13, middle: 9, small: 8),
                ),
                decoration: i == 0
                    ? null
                    : const BoxDecoration(
                        border: Border(top: BorderSide(color: kStartLine)),
                      ),
                child: Row(
                  children: [
                    StartPicture(
                      width: w,
                      height: w / StartCardFace.ratio,
                      radius: 7,
                      child: StartCardFace(pill: p),
                    ),
                    SizedBox(width: geo.pick(18, middle: 16, small: 14)),
                    Expanded(
                      child: FitText(
                        p.barMove.isNotEmpty ? p.barMove : p.question,
                        maxLines: 3,
                        minSize: 14,
                        balanced: true,
                        ellipsis: true,
                        style: AppText.display(
                          size: geo.pick(19, middle: 18, small: 17),
                          height: 1.32,
                          spacing: -0.15,
                          color: kStartInk,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const Spacer(),
          Rise(
            3,
            after: 300,
            child: Semantics(
              label: '${format.format(year)} ${l.startKeptYear}'.replaceAll(
                '\n',
                ' ',
              ),
              excludeSemantics: true,
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _count,
                    builder: (context, _) {
                      final double k = ((_count.value * 2650 - 950) / 1700)
                          .clamp(0, 1);
                      final double e =
                          1 - (1 - k) * (1 - k) * (1 - k) * (1 - k);
                      return StartLit(
                        format.format((n + (year - n) * e).round()),
                        size: geo.pick(92, middle: 78, small: 66),
                        line: 0.96,
                      );
                    },
                  ),
                  SizedBox(height: geo.pick(8, middle: 4, small: 4)),
                  Text(
                    l.startKeptYear,
                    textAlign: TextAlign.center,
                    style: AppText.body(
                      size: geo.pick(16, middle: 15, small: 14),
                      height: 1.36,
                      color: kStartMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: geo.pick(10, middle: 6, small: 2)),
        ],
      ),
    );
  }
}

// ── A book ──────────────────────────────────────────────────────────────

/// Six covers, of the subjects loved first: the one the reader would open
/// tonight comes forward with the question it answers, and waits for them in
/// their list.
class StartBook extends StatelessWidget {
  const StartBook({super.key, required this.model});

  final StartModel model;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final List<CardBook> books = model.books;
    final CardBook? picked = model.picked;
    return StartPageFrame(
      title: StartTitle(l.startBookTitle),
      sub: StartSub(l.startBookLine),
      needs: geo.pick(470, middle: 430, small: 380),
      child: LayoutBuilder(
        builder: (context, box) {
          final double gap = geo.pick(15, small: 12);
          final double wide = geo.small ? 264 : box.maxWidth;
          final double w = (wide.clamp(0, box.maxWidth) - gap * 2) / 3;
          return Column(
            children: [
              SizedBox(height: geo.pick(30, middle: 20, small: 19)),
              Rise(
                2,
                child: Column(
                  children: [
                    for (int r = 0; r < books.length; r += 3) ...[
                      if (r > 0) SizedBox(height: gap + 1),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (int c = 0; c < 3; c++) ...[
                            if (c > 0) SizedBox(width: gap),
                            _cover(context, books[r + c], w, picked),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 380),
                    reverseDuration: const Duration(milliseconds: 140),
                    switchInCurve: kStartEase,
                    transitionBuilder: (child, a) => FadeTransition(
                      opacity: a,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(0, 0.1),
                          end: Offset.zero,
                        ).animate(a),
                        child: child,
                      ),
                    ),
                    child: picked == null
                        ? const SizedBox(width: double.infinity)
                        : Column(
                            key: ValueKey(picked.id),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FitText(
                                picked.first.question,
                                maxLines: 3,
                                minSize: 16,
                                balanced: true,
                                ellipsis: true,
                                textAlign: TextAlign.center,
                                style: AppText.display(
                                  size: geo.pick(21, middle: 20, small: 18),
                                  height: 1.29,
                                  spacing: -0.17,
                                  color: kStartInk,
                                ),
                              ),
                              const SizedBox(height: 8),
                              FitText(
                                l.startBookMeta(
                                  picked.book.title,
                                  minutesOf(picked),
                                ),
                                maxLines: 1,
                                minSize: 12,
                                ellipsis: true,
                                textAlign: TextAlign.center,
                                style: AppText.body(
                                  size: 14,
                                  height: 19 / 14,
                                  color: kStartMuted,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// How long a book takes here: its summary, or its cards.
  static int minutesOf(CardBook b) =>
      PillBank.summaryOf(b.id)?.minutes ?? bookMinutes(b);

  Widget _cover(BuildContext context, CardBook b, double w, CardBook? picked) {
    final bool on = picked?.id == b.id;
    final bool dim = picked != null && !on;
    return StartTap(
      key: ValueKey('start-book-${b.id}'),
      label: '${b.book.title}, ${b.book.author}',
      picked: on,
      onTap: () => model.pickBook(b.id),
      child: AnimatedOpacity(
        opacity: dim ? 0.38 : 1,
        duration: const Duration(milliseconds: 300),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: on ? 1 : 0),
          duration: const Duration(milliseconds: 420),
          curve: const Cubic(0.2, 1.1, 0.35, 1),
          child: Stack(
            children: [
              BookCover(book: b, width: w),
              // The fold of the spine.
              const Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0x00000000),
                          Color(0x3DFFFFFF),
                          Color(0x2E000000),
                          Color(0x00000000),
                        ],
                        stops: [0, 0.035, 0.06, 0.11],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          builder: (context, k, child) => Transform.translate(
            offset: Offset(0, -4 * k),
            child: Transform.scale(
              scale: 1 + 0.07 * k,
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: const BoxDecoration(),
                child: CustomPaint(
                  foregroundPainter: _RingPainter(k.clamp(0, 1)),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The light ring round the cover that is the one: a hair of black, then the
/// ink.
class _RingPainter extends CustomPainter {
  const _RingPainter(this.k);

  final double k;

  @override
  void paint(Canvas canvas, Size size) {
    if (k <= 0) return;
    final RRect r = RRect.fromRectAndRadius(
      (Offset.zero & size).inflate(3),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = kStartInk.withValues(alpha: k),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.k != k;
}

/// What a page says aloud when nothing else on it changed.
void startSay(BuildContext context, String words) =>
    SemanticsService.sendAnnouncement(
      View.of(context),
      words,
      Directionality.of(context),
    );
