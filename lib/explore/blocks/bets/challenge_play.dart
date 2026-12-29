part of 'three.dart';

// Today's challenge as a game of its own: an invitation at the top of
// Explore that says the whole game in one look (five questions, five
// subjects, one score set among today's players) and starts it in one tap;
// the five played on a page of their own, each in its subject's colour, the
// score running in the corner; and the result on the same page, with where
// it stands among everyone who played the same five today. What is sent to
// be counted, and how, is the day's games' own (finishDaily, sendDaily):
// the server contract is unchanged.

/// How tall the invitation is, in points (`challenge.invite`): lower than the
/// card it turns into when the reader plays, so that the day's first screen
/// shows there is more under it. 490 is as tall as the rest.
const RemoteNumber kChallengeInvite = RemoteNumber(
  'challenge.invite',
  fallback: 404,
  min: 340,
  max: 560,
);

/// Whether the invitation says, under its head, that the five are the same
/// for everyone (`challenge.line`).
const RemoteFlag kChallengeLine = RemoteFlag('challenge.line', fallback: false);

/// Whether the invitation shows the five cards fanned out under its head
/// (`challenge.hand`). Without them it is as tall as its words, whatever
/// [kChallengeInvite] says, so no empty band stands where they were.
const RemoteFlag kChallengeHand = RemoteFlag('challenge.hand', fallback: true);

/// The largest the invitation's head is set at (`challenge.title`): a longer
/// one is set smaller, down to 22, to keep to three lines.
const RemoteNumber kChallengeTitle = RemoteNumber(
  'challenge.title',
  fallback: 34,
  min: 26,
  max: 44,
);

/// How many facts stand on the line over the button (`challenge.facts`): the
/// minutes, the points, the players, the days in a row, the first of those
/// there are. At nought the line goes, and its room with it.
const RemoteNumber kChallengeFacts = RemoteNumber(
  'challenge.facts',
  fallback: 3,
  min: 0,
  max: 3,
);

/// How tall the card is while the five are played and on the result, in
/// points (`challenge.play`).
const RemoteNumber kChallengePlay = RemoteNumber(
  'challenge.play',
  fallback: 490,
  min: 440,
  max: 620,
);

/// The invitation to Today's challenge, until it is done: what it is, what
/// it is worth, who has played, and the one button that starts it (or goes
/// back to it, half played).
class FiveIntro extends StatelessWidget {
  const FiveIntro({
    super.key,
    required this.host,
    required this.shelf,
    required this.game,
    required this.cards,
    required this.at,
    required this.onStart,
  });

  final ExploreHost host;
  final BetSection shelf;
  final DailyGame game;
  final List<Pill> cards;

  /// Turns the card into the first question.
  final VoidCallback onStart;

  /// How many of the cards are already answered.
  final int at;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final BetInk ink = threeInk(context);
    final DateTime now = BetsDay.instance.now;
    final String locale = Localizations.localeOf(context).toString();
    String date;
    try {
      date = formatDay(DateFormat.MMMMd(locale), now);
    } catch (_) {
      date = DateFormat.MMMMd('en').format(now);
    }
    final int? players = DailyCrowd.countedWith(
      game.keyFor([for (final Pill c in cards) c.id]),
    )?.players;
    final int streak = ThreeDays.instance.streak(now);
    final bool begun = at > 0;
    // The remote slot's words for the day, where it has some
    // (daily_slot.dart); the build's own otherwise.
    final SlotScope? scope = SlotScope.maybeOf(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final int count = cards.length;
    final String head =
        scope?.text('subtitle', lang) ??
        (count == 5 ? l.fiveIntroHead : l.slotHead(count));
    final String introLine =
        scope?.text('line', lang) ??
        (count == 5 ? l.fiveIntroLine : l.slotSame);

    Widget fact(IconData icon, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: ink.sub),
        const SizedBox(width: 5),
        Text(
          text,
          maxLines: 1,
          style: AppText.body(
            size: 13,
            weight: FontWeight.w700,
            color: ink.sub,
          ),
        ),
      ],
    );

    // Three facts at most, on one line: what it is worth, who has played,
    // the days in a row; the minutes where there is room.
    final List<Widget> facts = [
      fact(Icons.emoji_events_outlined, l.fiveIntroPoints(game.max)),
      if (players != null && players > 0)
        fact(Icons.people_alt_outlined, l.fiveIntroPlayers(players)),
      if (streak > 0)
        fact(Icons.local_fire_department_outlined, l.fiveIntroStreak(streak)),
    ];
    if (facts.length < 3) {
      facts.insert(0, fact(Icons.timer_outlined, l.fiveIntroMinutes));
    }

    final List<Widget> said = facts.take(kChallengeFacts.value).toList();

    final bool lined = kChallengeLine.on(host.app.remoteHere);
    final bool fanned = kChallengeHand.on(host.app.remoteHere);
    // Without the five fanned out the card is as tall as its words, unless
    // the slot asks for a height of its own.
    final bool hug =
        !fanned &&
        (SlotScope.maybeOf(context)?.height ?? SlotHeight.standard) ==
            SlotHeight.standard;
    // The head, and the line under it where the server wants it.
    final Widget words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          flex: 5,
          child: FitText(
            head,
            textKey: const ValueKey('five-intro-head'),
            max: kChallengeTitle.value.toDouble(),
            min: 22,
            lines: 3,
            style: (size) => AppText.display(
              size: size,
              weight: FontWeight.w600,
              height: 1.08,
              spacing: -0.027 * size,
              color: ink.ink,
            ),
          ),
        ),
        if (lined) const SizedBox(height: 12),
        if (lined)
          Flexible(
            flex: 3,
            // Three lines: in Italian or German the line is long; two cut it
            // with an ellipsis.
            child: FitText(
              introLine,
              max: 15,
              min: 12,
              lines: 3,
              style: (size) =>
                  AppText.body(size: size, height: 1.35, color: ink.sub),
            ),
          ),
      ],
    );
    return FiveFrame(
      key: const ValueKey('five-intro'),
      ink: ink,
      wash: cards,
      height: fiveInviteHeight(context),
      hug: hug,
      child: Column(
        mainAxisSize: hug ? MainAxisSize.min : MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: BetKicker(
                  dailyTitle(context, game, count),
                  color: ink.ink,
                ),
              ),
              const SizedBox(width: 10),
              // At the card's own right edge, over the end of the head.
              Expanded(
                child: Text(
                  date,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(
                    size: 12,
                    weight: FontWeight.w700,
                    color: ink.sub,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // The head and the line as tall as they need, set smaller rather
          // than make the card taller; the five fanned out in what is left.
          // The card is of one height in every state, so the room under a
          // short head in English used to stand empty: the hand of five
          // fills it, whatever the language, and shrinks for a long one.
          if (hug)
            words
          else if (!fanned)
            Expanded(
              child: Align(alignment: Alignment.centerLeft, child: words),
            )
          else
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  const double hand = 92;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: math.max(0, box.maxHeight - hand),
                        ),
                        child: words,
                      ),
                      // The five, a card a subject, those answered ticked.
                      Expanded(
                        child: Semantics(
                          label: l.threeStep(at, cards.length),
                          excludeSemantics: true,
                          child: _Hand(cards: cards, at: at, ink: ink),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          if (said.isNotEmpty) ...[
            const SizedBox(height: 14),
            SizedBox(
              height: 20,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    for (final (int i, Widget f) in said.indexed) ...[
                      if (i > 0) const SizedBox(width: 16),
                      f,
                    ],
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          SheetPrimary(
            key: const ValueKey('five-start'),
            label: begun
                ? l.fiveResume(at + 1, cards.length)
                : scope?.text('button', lang) ?? l.fiveStart,
            onTap: () {
              BetFeel.lay();
              Analytics.capture('five opened', {'at': at});
              onStart();
            },
          ),
        ],
      ),
    );
  }
}

/// How tall the challenge's card on Explore is, whatever it holds: the
/// invitation, the five half played, the result. The same every day, a
/// little taller at a large text size (clamped at 1.3 inside the card).
///
/// The remote slot sets how much room it takes (SlotHeight): compact a
/// little less, never under the least the questions fit in, tall most of the
/// screen, hero all of it.
double fiveCardHeight(BuildContext context) {
  final double s = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.3);
  final double standard = kChallengePlay.value + (s - 1) * 340;
  final SlotHeight height =
      SlotScope.maybeOf(context)?.height ?? SlotHeight.standard;
  return switch (height) {
    SlotHeight.compact => math.max(
      kChallengePlay.min + (s - 1) * 340,
      standard - 50,
    ),
    SlotHeight.standard => standard,
    SlotHeight.tall ||
    SlotHeight.hero => math.max(standard, slotLeast(context, height)),
  };
}

/// How tall the invitation is: its own height ([kChallengeInvite]) where the
/// card has its own; where the slot asks for more or less, the card's.
double fiveInviteHeight(BuildContext context) {
  final double card = fiveCardHeight(context);
  final SlotHeight height =
      SlotScope.maybeOf(context)?.height ?? SlotHeight.standard;
  if (height != SlotHeight.standard) return card;
  final double s = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.3);
  return kChallengeInvite.value + (s - 1) * 340;
}

/// The challenge's card on Explore: its ground in the reversed ink, the
/// subjects' colours washed in a corner; of one height through the five and
/// the result, lower as the invitation.
class FiveFrame extends StatelessWidget {
  const FiveFrame({
    super.key,
    required this.ink,
    required this.child,
    this.wash,
    this.height,
    this.hug = false,
  });

  final BetInk ink;
  final Widget child;
  final List<Pill>? wash;

  /// Null, the card's own ([fiveCardHeight]).
  final double? height;

  /// As tall as what it holds, whatever [height] says.
  final bool hug;

  @override
  Widget build(BuildContext context) {
    final double? height = hug ? null : this.height ?? fiveCardHeight(context);
    // Inside, the page's colours the other way round, so the shared answers
    // (sheet_actions.dart) read on the reversed ground as they do on a page.
    final Widget inside = Theme(
      data: Theme.of(context).copyWith(
        extensions: [context.p.isDark ? Palette.light : Palette.dark],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
        child: child,
      ),
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Container(
        height: height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: ink.ground,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Stack(
          children: [
            if (wash case final List<Pill> cards)
              // The five subjects' colours, a soft wash in the corner: the
              // game's variety, before a word is read.
              Positioned(
                right: -60,
                top: -70,
                child: ExcludeSemantics(child: _Wash(cards: cards)),
              ),
            if (hug) inside else Positioned.fill(child: inside),
          ],
        ),
      ),
    );
  }
}

/// Words set as large as their box allows, from [max] down to [min], in
/// [lines] lines at most: a long question set smaller rather than its box
/// made taller. Below [min] only if even that does not fit, then cut.
class FitText extends StatelessWidget {
  const FitText(
    this.text, {
    super.key,
    required this.style,
    required this.max,
    required this.min,
    this.lines = 3,
    this.textKey,
    this.align = TextAlign.start,
    this.floor,
  });

  final String text;
  final TextStyle Function(double size) style;
  final double max;
  final double min;

  /// The least it is ever set at, where even [min] does not fit, before
  /// whole lines are given up: two thirds of [min] unless said. Words to be
  /// read through (an answer's explanation) say [min], since two thirds of
  /// eleven was print the owner could not read (15 December 2026).
  final double? floor;
  final int lines;
  final Key? textKey;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final TextDirection direction = Directionality.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        bool fits(double size) {
          final TextPainter tp = TextPainter(
            text: TextSpan(text: text, style: style(size)),
            textDirection: direction,
            textScaler: scaler,
            maxLines: lines,
          )..layout(maxWidth: box.maxWidth);
          final bool ok =
              !tp.didExceedMaxLines &&
              (!box.hasBoundedHeight || tp.height <= box.maxHeight + 0.5);
          tp.dispose();
          return ok;
        }

        double size = max;
        while (size > min && !fits(size)) {
          size -= 0.5;
        }
        // Still too much for the box: a little smaller, down to two thirds
        // of the least, before it is cut.
        while (size > (floor ?? min * 0.67) && !fits(size)) {
          size -= 0.5;
        }
        // Even the least too tall: as many whole lines as the box holds,
        // the last one ended, never one cut through the middle.
        int shown = lines;
        if (box.hasBoundedHeight && !fits(size)) {
          final TextPainter one = TextPainter(
            text: TextSpan(text: 'Hg', style: style(size)),
            textDirection: direction,
            textScaler: scaler,
          )..layout();
          shown = (box.maxHeight / one.height).floor().clamp(1, lines);
          one.dispose();
        }
        return Text(
          text,
          key: textKey,
          maxLines: shown,
          overflow: TextOverflow.ellipsis,
          textAlign: align,
          style: style(size),
        );
      },
    );
  }
}

/// The five on the invitation, fanned out like a hand of cards: each its
/// subject's colour and mark, ticked once answered. As large as the room
/// under the words allows, and centred in it.
class _Hand extends StatelessWidget {
  const _Hand({required this.cards, required this.at, required this.ink});

  final List<Pill> cards;
  final int at;
  final BetInk ink;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final int n = cards.length;
        if (n == 0) return const SizedBox.shrink();
        // A card is 0.74 as wide as tall; each next one 0.64 of a width
        // along, so five span 3.56 widths. The fan's tilt and lift take a
        // little more height than the cards themselves.
        // Where the card is taller (a tall or hero slot), the cards grow
        // into the room and overlap more, a hand held closer, rather than
        // leave a band of nothing round a small fan.
        const double aspect = 0.74;
        final double most = n <= 1 ? 1 : n - 1.0;
        // How far the outer two hang under the middle one, of a card's
        // height: their drop, and their corner as they tilt. The hand is
        // set by it, so neither they nor their shadow meet the facts below.
        final double half = (n - 1) / 2;
        final double hang = half * half * 0.035 + half * 0.085 * aspect / 2;
        final double room = 1 + hang + 0.18;
        double tall = math.min(box.maxHeight / room, 190);
        double step = ((box.maxWidth / 1.06 / (tall * aspect)) - 1) / most;
        if (step > 0.64) {
          step = 0.64;
          tall = math.min(tall, 124);
          tall = math.min(
            tall,
            box.maxWidth / ((1 + step * most) * aspect) / 1.06,
          );
        } else if (step < 0.36) {
          step = 0.36;
          tall = box.maxWidth / ((1 + step * most) * aspect) / 1.06;
        }
        final double span = 1 + step * (n - 1);
        if (tall < 30) return const SizedBox.shrink();
        final double wide = tall * aspect;
        final double mid = (n - 1) / 2;
        return Center(
          child: SizedBox(
            width: wide * span * 1.06,
            height: tall * room,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                for (final (int i, Pill p) in cards.indexed)
                  Transform.translate(
                    offset: Offset(
                      (i - mid) * wide * step,
                      ((i - mid) * (i - mid) * 0.035 - hang / 2) * tall,
                    ),
                    child: Transform.rotate(
                      angle: (i - mid) * 0.085,
                      child: _HandCard(
                        pill: p,
                        done: i < at,
                        width: wide,
                        height: tall,
                        ground: ink.ground,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// One card of the hand: its subject's colour, its mark in the middle, its
/// number in the corner; a tick in place of the mark once answered.
class _HandCard extends StatelessWidget {
  const _HandCard({
    required this.pill,
    required this.done,
    required this.width,
    required this.height,
    required this.ground,
  });

  final Pill pill;
  final bool done;
  final double width;
  final double height;
  final Color ground;

  @override
  Widget build(BuildContext context) {
    // A colour too close to the card's ground is lifted by its shadow and
    // a touch of light, never ringed.
    final bool faint = _faint(pill.color, ground);
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(width * 0.16),
        color: pill.color,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: faint ? 0.22 : 0.16),
            blurRadius: width * 0.18,
            offset: Offset(0, width * 0.06),
          ),
        ],
      ),
      child: done
          ? Icon(Icons.check_rounded, size: width * 0.42, color: pill.ink)
          : SubjectIcon(subject: pill.topic, size: width * 0.38, ink: pill.ink),
    );
  }
}

/// The subjects' colours, blurred into one another.
class _Wash extends StatelessWidget {
  const _Wash({required this.cards});

  final List<Pill> cards;

  @override
  Widget build(BuildContext context) {
    final List<Color> colours = [for (final Pill p in cards) p.color];
    return IgnorePointer(
      child: ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: 36, sigmaY: 36),
        child: Container(
          width: 220,
          height: 220,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: SweepGradient(
              colors: [
                for (final Color c in [...colours, colours.first])
                  c.withValues(alpha: 0.42),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Today's challenge, played where it is, at the top of Explore: one card
/// of one height that turns from the invitation into each question in its
/// subject's colour, then into the result. Never a page of its own.
///
/// The result stands whole where the reader has just played. Come back to,
/// it is one short row at the head of the page ([FiveShort]), so the day's
/// first screen goes to what is still to do; a tap opens it whole again.
class FiveInline extends StatefulWidget {
  /// Whether a result come back to is the short row (`challenge.fold`).
  static const RemoteFlag fold = RemoteFlag('challenge.fold', fallback: true);

  const FiveInline({
    super.key,
    required this.host,
    required this.shelf,
    required this.game,
    required this.cards,
  });

  final ExploreHost host;
  final BetSection shelf;
  final DailyGame game;
  final List<Pill> cards;

  @override
  State<FiveInline> createState() => _FiveInlineState();
}

class _FiveInlineState extends State<FiveInline> {
  ExploreHost get host => widget.host;
  BetSection get shelf => widget.shelf;
  DailyGame get game => widget.game;
  List<Pill> get cards => widget.cards;

  String get _atKey => 'daily:${game.id}:at';
  String get _openKey => 'daily:${game.id}:open';

  /// The game whose result stands whole: just played here, or opened.
  String? _whole;

  /// Whether what comes next is a taller card than what stands (the
  /// invitation played, the short row opened): the new one then comes up over
  /// the old, which stays whole under it, and neither changes its width.
  /// Shrunk, or seen through, the card would show square corners and the
  /// page's black while it grows.
  bool _grows = false;

  /// Whether a play the server could not take was tried again, as the whole
  /// result does when it opens.
  bool _sent = false;

  @override
  Widget build(BuildContext context) {
    final BetsDay day = BetsDay.instance;
    final int n = cards.length;
    final int at = (day.draft(_atKey) as num?)?.toInt().clamp(0, n) ?? 0;
    final List<Bet?> bets = [
      for (final Pill c in cards) day.betOn(kDailyBet, c.id),
    ];
    final int answered = bets.where((b) => b != null).length;
    final bool done = at >= n && bets.every((b) => b != null);
    final bool open = day.draft(_openKey) == true || answered > 0;
    final int step = at.clamp(0, n - 1);
    final Widget child;
    if (done &&
        _whole != game.id &&
        FiveInline.fold.on(host.app.remoteContext(host.language))) {
      if (!_sent) {
        _sent = true;
        sendDaily(game, cards);
      }
      child = FiveShort(
        cards: cards,
        bets: [for (final Bet? b in bets) b!],
        of: game.max,
        onOpen: () => setState(() {
          _whole = game.id;
          _grows = true;
        }),
      );
    } else if (done) {
      child = DailyResult(
        key: const ValueKey('three-result'),
        host: host,
        shelf: shelf,
        game: game,
        cards: cards,
        bets: [for (final Bet? b in bets) b!],
        compact: true,
      );
    } else if (!open) {
      child = FiveIntro(
        host: host,
        shelf: shelf,
        game: game,
        cards: cards,
        at: answered,
        onStart: () {
          _grows = true;
          day.keepDraft(_openKey, true);
        },
      );
    } else {
      final BetInk ink = BetInk.of(context, cards[step], BetTone.subject);
      child = FiveFrame(
        key: ValueKey('five-frame-$step'),
        ink: ink,
        child: _DailyStep(
          key: ValueKey('three-step-$step'),
          host: host,
          shelf: shelf,
          game: game,
          cards: cards,
          at: step,
          bet: bets[step],
          ink: ink,
          bare: true,
          onNext: () {
            _whole = game.id;
            _grows = false;
            day.keepDraft(_atKey, step + 1);
          },
        ),
      );
    }
    // The invitation opens into the taller card it is played in, the page
    // under it moving down with it, round at the foot at every height.
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: AnimatedSize(
        duration: betMotion(context, 340),
        curve: Curves.easeInOutCubic,
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        child: AnimatedSwitcher(
          duration: betMotion(context, 340),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topCenter,
            children: [
              // What goes takes no room, so the card is as tall as what comes.
              for (final Widget old in previous)
                Positioned(top: 0, left: 0, right: 0, child: old),
              ?current,
            ],
          ),
          transitionBuilder: (c, a) => _grows
              ? c.key == child.key
                    ? FadeTransition(opacity: a, child: c)
                    : c
              : FadeTransition(
                  opacity: a,
                  child: ScaleTransition(
                    scale: Tween(begin: 0.97, end: 1.0).animate(a),
                    child: c,
                  ),
                ),
          child: child,
        ),
      ),
    );
  }
}

/// Today's challenge played, come back to: the score and the five, in one
/// row. A tap opens the whole result.
class FiveShort extends StatelessWidget {
  const FiveShort({
    super.key,
    required this.cards,
    required this.bets,
    required this.of,
    required this.onOpen,
  });

  final List<Pill> cards;
  final List<Bet> bets;
  final int of;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final BetInk ink = threeInk(context);
    final int total = bets.fold(
      0,
      (s, b) => s + ((b.facts['pts'] as num?)?.toInt() ?? 0),
    );
    return Semantics(
      button: true,
      label: '${l.fiveDone}. $total ${l.dailyOf(of)}',
      excludeSemantics: true,
      child: Material(
        color: ink.ground,
        borderRadius: BorderRadius.circular(26),
        child: InkWell(
          key: const ValueKey('five-short'),
          borderRadius: BorderRadius.circular(26),
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BetKicker(l.fiveDone, color: ink.ink),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '$total',
                              style: AppText.display(
                                size: 34,
                                weight: FontWeight.w600,
                                height: 1.1,
                                spacing: -1,
                                color: ink.ink,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              l.dailyOf(of),
                              style: AppText.body(
                                size: 14,
                                weight: FontWeight.w600,
                                color: ink.sub,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    for (final (int i, Pill p) in cards.indexed)
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: _Verdict(
                          pill: p,
                          bet: bets[i],
                          delay: 0,
                          size: 26,
                        ),
                      ),
                    const SizedBox(width: 6),
                    Icon(Icons.expand_more_rounded, size: 24, color: ink.ink),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One of the five on the result: its colour, ticked when it scored, the
/// mark coming in one after another.
class _Verdict extends StatelessWidget {
  const _Verdict({
    required this.pill,
    required this.bet,
    required this.delay,
    this.size = 44,
  });

  final Pill pill;
  final Bet bet;
  final int delay;
  final double size;

  @override
  Widget build(BuildContext context) {
    final int points = (bet.facts['pts'] as num?)?.toInt() ?? 0;
    final bool good = points >= 80;
    // The card is the inverse of the theme; a subject colour too close to
    // it would vanish, so it takes the card's ink instead.
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color card = dark ? const Color(0xFFF3F1EC) : const Color(0xFF151518);
    final Color tone = _faint(pill.color, card)
        ? (dark ? const Color(0xFF39404F) : const Color(0xFFE9E7E2))
        : pill.color;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: betMotion(context, 380 + 90 * delay),
      curve: Curves.easeOutBack,
      builder: (context, v, child) => Transform.scale(
        scale: (0.6 + 0.4 * v).clamp(0, 1.2),
        child: Opacity(opacity: v.clamp(0, 1), child: child),
      ),
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: good ? tone : Colors.transparent,
          border: Border.all(color: tone, width: size / 16),
        ),
        child: Icon(
          good
              ? Icons.check_rounded
              : points > 0
              ? Icons.remove_rounded
              : Icons.close_rounded,
          size: size / 2,
          color: good ? (tone == pill.color ? pill.ink : card) : tone,
        ),
      ),
    );
  }
}

/// Whether [c] sits too close to [ground] to be seen.
bool _faint(Color c, Color ground) =>
    (c.computeLuminance() - ground.computeLuminance()).abs() < 0.12;
