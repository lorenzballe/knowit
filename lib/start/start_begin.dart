/// The start's last part, the reader's own beginning: every answer put
/// together in one picture, the account that keeps it, the days of Astute+
/// the store gives, and the gift for who goes on without them.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:purchases_flutter/purchases_flutter.dart' show Package;

import '../data/books.dart';
import '../data/pill_bank.dart';
import '../data/topics.dart' show inkOn, topicKeyForName;
import '../explore/blocks/core/books_block.dart' show BookCover;
import '../l10n/dates.dart';
import '../l10n/l10n.dart';
import '../legal.dart';
import '../models/pill.dart' show Pill;
import '../paths/path_road.dart' show PathCrop;
import '../paths/path_steps.dart' show pathName, stepTitle;
import '../paths/paths.dart';
import '../screens/mix_screen.dart' show MixSubject;
import '../screens/paywall_screen.dart' show showPurchaseSuccess, yearPerMonth;
import '../screens/purchase_success_screen.dart';
import '../state/app_state.dart';
import '../state/personal_answers.dart';
import '../sync/subscription.dart';
import '../theme.dart';
import '../utils/reminders.dart' show remindersSupported;
import '../widgets/deeper_sheet.dart' show cardAiOn;
import '../widgets/fit_text.dart';
import '../widgets/subject_icon.dart';
import '../widgets/ui.dart' show clockTime;
import 'start_flame.dart';
import 'start_icons.dart';
import 'start_hues.dart';
import 'start_look.dart';
import 'start_model.dart';
import 'start_pass.dart';
import 'start_remote.dart';
import 'start_rhythm.dart' show startPath;
import 'start_taste.dart' show StartBook;
import 'start_tastes.dart';

// ── Put together ────────────────────────────────────────────────────────

/// Every answer, come back as the thing it made: today's five, the book, the
/// path's first step, the goal and its hour.
class StartReady extends StatelessWidget {
  const StartReady({super.key, required this.model});

  final StartModel model;

  String _line(BuildContext context) {
    final l = context.l10n;
    return switch (model.why) {
      LearnWhy.curiosity => l.startReadyCuriosity,
      LearnWhy.work => l.startReadyWork,
      LearnWhy.impress => l.startReadyImpress,
      LearnWhy.social => l.startReadySocial,
      null => l.startReadyPlain,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final double gap = geo.pick(10, small: 8);
    final double tile = geo.pick(252, middle: 204, small: 162);
    final CardBook? book = model.startBook;
    final LearnPath? path = startPath(model);
    final List<String> parts = kStartReady.value;
    Widget glass(Widget child) => StartGlass(
      radius: 22,
      child: ClipRRect(borderRadius: BorderRadius.circular(22), child: child),
    );
    Widget? of(String part) => switch (part) {
      'cards' => Expanded(child: _Hand(model: model, open: true)),
      'hand' => Expanded(child: _Hand(model: model)),
      'five' => glass(_Five(model: model)),
      'picks' when book != null || path != null => SizedBox(
        height: tile,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (book != null) Expanded(child: glass(_BookTile(book: book))),
            if (book != null && path != null) SizedBox(width: gap),
            if (path != null) Expanded(child: glass(_PathTile(path: path))),
          ],
        ),
      ),
      'plan' => Rise(3, after: 260, child: _Plan(model: model)),
      _ => null,
    };
    return StartPageFrame(
      title: StartTitle(l.startReadyTitle),
      sub: StartSub(_line(context)),
      needs: geo.pick(480, middle: 440, small: 360),
      child: Padding(
        padding: EdgeInsets.only(
          top: geo.pick(24, middle: 18, small: 10),
          bottom: geo.pick(6, small: 0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (int i, String part) in parts.indexed)
              if (of(part) case final Widget w) ...[
                if (i > 0) SizedBox(height: gap),
                w,
              ],
          ],
        ),
      ),
    );
  }
}

/// Today's five in a hand: as they are, or closed, each in its subject's
/// colour with its sign at the corner.
class _Hand extends StatefulWidget {
  const _Hand({required this.model, this.open = false});

  final StartModel model;

  /// The cards as they will be read, rather than from behind.
  final bool open;

  @override
  State<_Hand> createState() => _HandState();
}

class _HandState extends State<_Hand> with SingleTickerProviderStateMixin {
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1150),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_open.value > 0 || _open.isAnimating) return;
    MediaQuery.disableAnimationsOf(context) ? _open.value = 1 : _open.forward();
  }

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final StartGeo geo = StartGeo.of(context);
    final List<Pill> five = widget.model.app.todaysDeck.take(5).toList();
    return Semantics(
      label: [for (final Pill p in five) context.l10n.subjectOf(p.topic)]
          .join(', '),
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, box) {
            // How far apart two cards are, and how far below its foot a card
            // turns: what makes five of them as wide as the page.
            const double apart = 8.6 * math.pi / 180, below = 0.45;
            final double half = (five.length - 1) / 2;
            final double h = math.min(
              300,
              math.min(
                box.maxHeight / 1.16,
                (box.maxWidth + geo.side * (widget.open ? 0.5 : 1.5)) /
                    (2 * (0.5 + below) * math.sin(apart * half) +
                        StartCardFace.ratio * math.cos(apart * half) +
                        math.sin(apart * half)),
              ),
            );
            final double w = h * StartCardFace.ratio;
            return AnimatedBuilder(
              animation: _open,
              builder: (context, _) {
                final double k = const Interval(
                  0.18,
                  1,
                  curve: Cubic(0.2, 1.22, 0.36, 1),
                ).transform(_open.value);
                final double seen = (_open.value * 5).clamp(0, 1);
                return Opacity(
                  opacity: seen,
                  child: Stack(
                    alignment: const Alignment(0, -0.35),
                    clipBehavior: Clip.none,
                    children: [
                      for (final (int i, Pill p) in five.indexed)
                        Transform.rotate(
                          angle: apart * (i - half) * k,
                          alignment: const Alignment(0, 1 + 2 * below),
                          child: Transform.scale(
                            scale: 0.86 + 0.14 * k,
                            child: SizedBox(
                              width: w,
                              height: h,
                              child: widget.open
                                  ? StartPicture(
                                      width: w,
                                      height: h,
                                      radius: w * 0.09,
                                      child: StartCardFace(pill: p),
                                    )
                                  : _Closed(card: p, model: widget.model),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// A card from behind: its subject's colour, its sign, the app's letter.
class _Closed extends StatelessWidget {
  const _Closed({required this.card, required this.model});

  final Pill card;
  final StartModel model;

  @override
  Widget build(BuildContext context) {
    final String? key = topicKeyForName(card.topic);
    final Color colour = key == null
        ? card.color
        : model.subject(key)?.color ?? card.color;
    final Color ink = inkOn(colour);
    return LayoutBuilder(
      builder: (context, box) {
        final double w = box.maxWidth;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: colour,
            borderRadius: BorderRadius.circular(w * 0.12),
            boxShadow: const [
              BoxShadow(
                color: Color(0x80000000),
                blurRadius: 16,
                offset: Offset(-3, 4),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.all(w * 0.045),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(w * 0.08),
                      border: Border.all(
                        color: ink.withValues(alpha: 0.26),
                        width: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: w * 0.105,
                top: w * 0.11,
                child: SubjectIcon(
                  subject: card.topic,
                  size: w * 0.15,
                  ink: ink,
                  stroke: 2.1,
                ),
              ),
              Center(
                child: Text(
                  'A',
                  textScaler: TextScaler.noScaling,
                  style: AppText.display(
                    size: w * 0.62,
                    height: 1,
                    weight: FontWeight.w700,
                    color: ink.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// What was chosen, in three lines: how much a day, when the app calls, how
/// far the promise goes.
class _Plan extends StatelessWidget {
  const _Plan({required this.model});

  final StartModel model;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final bool calls =
        remindersSupported &&
        (model.reminded ?? model.app.notificationsAllowed) &&
        model.app.notificationsOn;
    final List<(String, String)> said = [
      (
        l.startReadyEvery,
        model.daily >= 10
            ? l.startMinutesCourse
            : model.daily >= 5
            ? l.startMinutesBook
            : l.startReadyDaily,
      ),
      (
        l.profileTipReminder,
        calls ? clockTime(context, model.at) : l.startReadySilent,
      ),
      (l.startPassGoal, l.mathsDailyStreak(model.goal)),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (int i, (String what, String how)) in said.indexed)
          Container(
            constraints: BoxConstraints(
              minHeight: geo.pick(52, middle: 46, small: 40),
            ),
            decoration: BoxDecoration(
              border: i == 0
                  ? null
                  : const Border(top: BorderSide(color: kStartLine)),
            ),
            child: Row(
              children: [
                Text(
                  what,
                  maxLines: 1,
                  style: AppText.body(
                    size: 16,
                    height: 22 / 16,
                    color: kStartMuted,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FitText(
                    how,
                    maxLines: 1,
                    minSize: 12,
                    textAlign: TextAlign.end,
                    style: AppText.body(
                      size: 16,
                      height: 22 / 16,
                      weight: FontWeight.w600,
                      color: kStartInk,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Today's five, the ones already read ticked.
class _Five extends StatelessWidget {
  const _Five({required this.model});

  final StartModel model;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final List<Pill> five = model.app.todaysDeck.take(5).toList();
    final int read = model.read.length;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        StartGeo.of(context).pick(15, small: 12),
        16,
        StartGeo.of(context).pick(16, small: 13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: FitText(
                  l.startReadyFive,
                  maxLines: 1,
                  minSize: 13,
                  style: AppText.body(
                    size: 16,
                    height: 21 / 16,
                    weight: FontWeight.w600,
                    color: kStartInk,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                l.startReadyRead('$read'),
                maxLines: 1,
                style: AppText.body(
                  size: 14,
                  height: 19 / 14,
                  color: kStartMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, box) {
              final double w = (box.maxWidth - 8 * 4) / 5;
              return Row(
                children: [
                  for (final (int i, Pill p) in five.indexed) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        StartPicture(
                          width: w,
                          height: w / StartCardFace.ratio,
                          radius: 8,
                          child: StartCardFace(pill: p),
                        ),
                        if (i < read)
                          const Positioned(
                            right: -5,
                            top: -5,
                            child: _Ticked(),
                          ),
                      ],
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// A tick set off from the card under it.
class _Ticked extends StatelessWidget {
  const _Ticked();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(2.5),
    decoration: const BoxDecoration(
      color: Color(0xFF161618),
      shape: BoxShape.circle,
    ),
    child: const StartTick(on: true, size: 19),
  );
}

/// What is under a tile's picture: its name, and a word of what it is.
class _Under extends StatelessWidget {
  const _Under(this.name, this.line, {this.ink = kStartMuted});

  final String name;
  final String line;
  final Color ink;

  @override
  Widget build(BuildContext context) => PositionedDirectional(
    start: 16,
    end: 12,
    bottom: StartGeo.of(context).pick(13, small: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FitText(
          name,
          maxLines: name.length > 20 ? 2 : 1,
          minSize: 14,
          ellipsis: true,
          style: AppText.display(
            size: StartGeo.of(context).pick(17, small: 15),
            height: 21 / 17,
            spacing: -0.1,
            color: kStartInk,
          ),
        ),
        Text(
          line,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.body(size: 13, height: 18 / 13, color: ink),
        ),
      ],
    ),
  );
}

class _BookTile extends StatelessWidget {
  const _BookTile({required this.book});

  final CardBook book;

  @override
  Widget build(BuildContext context) {
    final StartGeo geo = StartGeo.of(context);
    final double h = geo.pick(165, middle: 126, small: 94);
    return Stack(
      fit: StackFit.expand,
      children: [
        // The light the cover stands in.
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -1.1),
              radius: 1.05,
              colors: [Color(0x3DFFFFFF), Color(0x00FFFFFF)],
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: geo.pick(17, small: 12),
          child: Center(
            child: BookCover(book: book, width: h / 1.5),
          ),
        ),
        _Under(
          book.book.title,
          context.l10n.playerMinutesSaid(StartBook.minutesOf(book)),
        ),
      ],
    );
  }
}

class _PathTile extends StatelessWidget {
  const _PathTile({required this.path});

  final LearnPath path;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      PathCrop(path),
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x00000000), Color(0xB8000000), Color(0xE6000000)],
            stops: [0.4, 0.74, 1],
          ),
        ),
      ),
      _Under(
        stepTitle(context, path.chapters.first.steps.first),
        context.l10n.startReadyStep(pathName(context, path)),
        ink: const Color(0xB8F2F1EC),
      ),
    ],
  );
}

// ── Kept ────────────────────────────────────────────────────────────────

/// The account, asked for once there is something to keep: what it keeps is
/// on the page, on a pass of the reader's own.
class StartSave extends StatelessWidget {
  const StartSave({super.key, required this.model, required this.onIn});

  final StartModel model;
  final VoidCallback onIn;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final String tag = Localizations.localeOf(context).toLanguageTag();
    final int streak = model.app.liveStreak;
    return Stack(
      fit: StackFit.expand,
      children: [
        StartPageFrame(
          title: StartTitle(l.startSaveTitle),
          sub: StartSub(l.startSaveLine),
          needs: geo.pick(360, small: 270),
          bottom: geo.foot + geo.button * 2 + 10 + geo.pick(18, small: 10),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: geo.pick(18, small: 12)),
            child: Rise(
              2,
              child: StartPass(
                subjects: [
                  for (final String k in model.loved)
                    if (model.subject(k) case final MixSubject s) s,
                ],
                greeting: model.loved.isEmpty ? l.startReadyPlain : null,
                hues: startThree(model.loved),
                days: streak > 0 ? streak : null,
                foot: [
                  (
                    l.startPassSince,
                    formatDay(DateFormat.yMMMMd(tag), model.app.today),
                  ),
                  (l.startPassGoal, l.startDays(model.goal)),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: geo.side,
          right: geo.side,
          bottom: geo.foot,
          child: Rise(
            3,
            child: StartSignIn(
              app: model.app,
              account: model.account!,
              from: 'first run',
              onIn: onIn,
            ),
          ),
        ),
      ],
    );
  }
}

// ── The offer ───────────────────────────────────────────────────────────

/// What each thing that stops people wants to hear first.
const Map<Brake, List<String>> _first = {
  Brake.time: ['cards', 'books', 'paths', 'ask'],
  Brake.where: ['paths', 'cards', 'books', 'ask'],
  Brake.stop: ['freezes', 'cards', 'books', 'ask'],
  Brake.forget: ['misses', 'ask', 'books', 'paths'],
};

/// The store's free days of Astute+: what they open, the answer to what
/// stops this reader first, the days with their dates, the price as the
/// store writes it, and one button. The way out is at the top, as plain as
/// on every other page.
class StartOffer extends StatefulWidget {
  const StartOffer({super.key, required this.model, required this.onBought});

  final StartModel model;

  /// The days have started, or Astute+ turned out to be theirs already.
  final VoidCallback onBought;

  @override
  State<StartOffer> createState() => _StartOfferState();
}

class _StartOfferState extends State<StartOffer> {
  bool _buying = false;
  bool _done = false;

  /// What the store last answered, said on the page.
  String? _note;
  Timer? _quiet;

  /// The day the page went up, which the free days are counted from.
  final DateTime _opened = DateTime.now();

  AppState get _app => widget.model.app;
  Subscription get _store => Subscription.instance;

  @override
  void initState() {
    super.initState();
    // Noted as it goes up: an app closed on the offer does not put it again
    // the same day.
    unawaited(_app.notedTrialOffered());
    unawaited(PurchaseSuccessScreen.precache());
    _app.addListener(_watch);
    _store.addListener(_watch);
  }

  @override
  void dispose() {
    _quiet?.cancel();
    _app.removeListener(_watch);
    _store.removeListener(_watch);
    super.dispose();
  }

  /// Astute+ already theirs, by a restore or an account that has it: there
  /// is nothing to offer. Not while the days are being started, which ends
  /// on the screen a purchase ends on.
  void _watch() {
    if (_buying || _done) return;
    if (_app.isPlus || _store.isPlus) scheduleMicrotask(_leave);
  }

  void _leave() {
    if (_done || !mounted) return;
    _done = true;
    widget.onBought();
  }

  void _say(String words) {
    _quiet?.cancel();
    setState(() => _note = words);
    _quiet = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _note = null);
    });
  }

  /// The free days, through the store's own sheet, which says the terms
  /// again before anything is charged.
  Future<void> _start() async {
    if (_buying || _done) return;
    final Package? year = _store.yearly;
    if (year == null) {
      _leave();
      return;
    }
    setState(() {
      _buying = true;
      _note = null;
    });
    final PurchaseOutcome outcome = await _store.buy(year);
    if (!mounted) return;
    final l = context.l10n;
    switch (outcome) {
      case PurchaseOutcome.bought:
        _app.setPlan(Plan.year);
        final Future<void> applied = _app.applyEntitlement(true);
        await showPurchaseSuccess(
          context,
          _app,
          source: 'first run',
          plan: Plan.year,
        );
        await applied;
        _leave();
      case PurchaseOutcome.pending:
        _say(l.purchasePending);
        setState(() => _buying = false);
      case PurchaseOutcome.cancelled:
        setState(() => _buying = false);
      case PurchaseOutcome.failed:
        setState(() => _buying = false);
        _say(l.thatDidNotGoThrough);
    }
  }

  Future<void> _restore() async {
    if (_buying || _done) return;
    final RestoreOutcome outcome = await _store.restore();
    if (!mounted) return;
    final l = context.l10n;
    if (outcome == RestoreOutcome.restored) {
      await _app.applyEntitlement(true);
      _leave();
      return;
    }
    _say(
      outcome == RestoreOutcome.nothing
          ? l.nothingToRestore
          : l.storeUnreachable(
              defaultTargetPlatform == TargetPlatform.iOS ? 'apple' : 'google',
            ),
    );
  }

  /// Whether the word before the charge can reach this reader: promised
  /// only then.
  bool get _canWarn =>
      remindersSupported && (_app.notificationsAllowed || !_app.pushAsked);

  /// The things said, the reader's own first, and only what is true for
  /// them now.
  List<Widget> _perks(BuildContext context) {
    final l = context.l10n;
    final StartModel model = widget.model;
    final List<Pill> five = _app.todaysDeck.take(5).toList();
    final CardBook? book = model.startBook;
    final LearnPath? path = startPath(model);
    final int books = booksOf(PillBank.live, today: _app.today).length;
    final double size = StartGeo.of(context).pick(62, middle: 56, small: 48);
    Widget card(Pill p) => StartPicture(
      width: size * StartCardFace.ratio,
      height: size,
      radius: 6,
      child: StartCardFace(pill: p),
    );
    final Map<String, Widget Function()> all = {
      if (five.isNotEmpty)
        'cards': () => _Perk(
          picture: card(five.first),
          title: l.startOfferCards,
          line: l.startOfferCardsLine,
        ),
      if (book != null)
        'books': () => _Perk(
          picture: BookCover(book: book, width: size / 1.5),
          title: l.startOfferBooks(books),
          line: l.startOfferBooksLine(book.book.title),
        ),
      if (path != null)
        'paths': () => _Perk(
          picture: StartPicture(
            width: size * 52 / 62,
            height: size,
            radius: 10,
            child: PathCrop(path),
          ),
          title: l.startOfferPaths,
          line: l.startOfferPathsLine(
            path.chapters.fold(0, (n, c) => n + c.steps.length),
            pathName(context, path),
          ),
        ),
      if (cardAiOn(_app, Localizations.localeOf(context).languageCode))
        'ask': () => _Perk(
          picture: StartMark(size: size * 52 / 62, radius: size * 14 / 62),
          title: l.startOfferAsk,
          line: l.startOfferAskLine,
        ),
      if (AppState.kFreezePlus.value > AppState.kFreezeFree.value)
        'freezes': () => _Perk(
          picture: _Badged(
            sign: 'shield-check',
            size: size,
            child: OverflowBox(
              maxWidth: size * 1.4,
              maxHeight: size * 1.4,
              child: StartFlame(width: size * 1.2),
            ),
          ),
          title: l.startOfferFreezes,
          line: l.startOfferFreezesLine,
        ),
      if (five.length > 1)
        'misses': () => _Perk(
          picture: _Badged(sign: 'repeat', size: size, child: card(five[1])),
          title: l.startOfferMisses,
          line: l.startOfferMissesLine,
        ),
    };
    final List<String> allowed = kStartPerks.value;
    final List<String> order = <String>{
      for (final String name in _first[model.brake] ?? const <String>[])
        if (allowed.contains(name)) name,
      ...allowed,
    }.toList();
    return [
      for (final String name in order)
        if (all[name] case final Widget Function() make) make(),
    ].take(kStartPerksMost.value).toList();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _store,
    builder: (context, _) {
      final Package? year = _store.yearly;
      final int? days = _store.trialDays;
      // The store took back what it had on sale: nothing to say a price
      // for, so nothing is offered.
      if (year == null || days == null) {
        if (!_buying) scheduleMicrotask(_leave);
        return const SizedBox.expand();
      }
      return _page(context, year.storeProduct.priceString, days);
    },
  );

  Widget _page(BuildContext context, String price, int days) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final String tag = Localizations.localeOf(context).toLanguageTag();
    final String month = yearPerMonth(locale: tag);
    final List<Widget> perks = _perks(context);
    final double row = geo.pick(80, middle: 70, small: 60);
    // The links Apple asks for stand under the button, where the phone has
    // room over its own bar; on the others the button stands over them.
    final double lift = geo.inset.bottom >= 24 ? 0 : 24;
    final double foot = geo.foot + lift;
    return Stack(
      fit: StackFit.expand,
      children: [
        StartPageFrame(
          title: _PlusTitle(l.startOfferTitle),
          sub: StartSub(l.startOfferLine('$days')),
          needs: perks.length * row + geo.pick(180, middle: 160, small: 140),
          bottom: foot + geo.button + geo.pick(20, middle: 16, small: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: geo.pick(20, middle: 12, small: 8)),
              for (final (int i, Widget perk) in perks.indexed)
                Rise(
                  2 + math.min(i, 2),
                  child: Container(
                    height: row,
                    decoration: i == 0
                        ? null
                        : const BoxDecoration(
                            border: Border(top: BorderSide(color: kStartLine)),
                          ),
                    child: perk,
                  ),
                ),
              SizedBox(height: geo.pick(18, middle: 12, small: 8)),
              Rise(
                4,
                child: _Days(from: _opened, days: days, warns: _canWarn),
              ),
              const Spacer(),
              Rise(
                4,
                after: 260,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  child: StartRich(
                    _note ??
                        (month.isEmpty
                            ? l.startOfferPriceOnly(price)
                            : l.startOfferPrice(price, month)),
                    key: ValueKey(_note ?? price),
                    size: geo.pick(15, small: 14),
                    height: geo.pick(21, small: 19),
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: geo.side,
          right: geo.side,
          bottom: foot,
          child: Rise(
            2,
            child: StartButton(
              key: const ValueKey('start-trial'),
              label: _buying ? l.oneMoment : l.startOfferStart(days),
              busy: _buying,
              onTap: _buying ? null : _start,
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: lift > 0 ? 6 : geo.foot - 27,
          child: Rise(4, child: _Links(onRestore: _restore)),
        ),
      ],
    );
  }
}

/// The offer's title, its one painted word between the stars.
class _PlusTitle extends StatelessWidget {
  const _PlusTitle(this.text);

  final String text;

  static const LinearGradient _paint = LinearGradient(
    colors: [Color(0xFFFFE14D), Color(0xFF2DE0D2), Color(0xFF8B6CFF)],
    stops: [0, 0.52, 1],
  );

  @override
  Widget build(BuildContext context) {
    final bool small = StartGeo.of(context).small;
    final TextStyle style = AppText.display(
      size: small ? 27 : 30,
      height: small ? 32 / 27 : 36 / 30,
      spacing: -0.5,
      color: kStartInk,
    );
    final List<String> parts = text.split('*');
    return Semantics(
      header: true,
      label: text.replaceAll('*', ''),
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (int i, String part) in parts.indexed)
              if (part.isNotEmpty)
                i.isOdd
                    ? ShaderMask(
                        blendMode: BlendMode.srcIn,
                        shaderCallback: _paint.createShader,
                        child: Text(part, maxLines: 1, style: style),
                      )
                    : Text(part, maxLines: 1, style: style),
          ],
        ),
      ),
    );
  }
}

class _Perk extends StatelessWidget {
  const _Perk({required this.picture, required this.title, required this.line});

  final Widget picture;
  final String title;
  final String line;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: StartGeo.of(context).pick(58, middle: 54, small: 48),
        child: Center(child: picture),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FitText(
              title,
              maxLines: 1,
              minSize: 13,
              style: AppText.body(
                size: StartGeo.of(context).pick(17, small: 16),
                height: 22 / 17,
                weight: FontWeight.w600,
                color: kStartInk,
              ),
            ),
            const SizedBox(height: 1),
            FitText(
              line,
              maxLines: 1,
              minSize: 12,
              ellipsis: true,
              style: AppText.body(
                size: 14,
                height: 19 / 14,
                color: kStartMuted,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// A picture with a small disc on its corner that says what is done to it.
class _Badged extends StatelessWidget {
  const _Badged({required this.sign, required this.size, required this.child});

  final String sign;
  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size * 0.84,
    height: size,
    child: Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Positioned.fill(child: Center(child: child)),
        PositionedDirectional(
          end: -5,
          bottom: -2,
          child: Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: kStartInk,
              shape: BoxShape.circle,
              border: Border.all(
                width: 3,
                color: Colors.black,
                strokeAlign: BorderSide.strokeAlignInside,
              ),
            ),
            child: StartSign(sign, size: 14, ink: Colors.black, weight: 2.3),
          ),
        ),
      ],
    ),
  );
}

/// The free days on one line: today, the word before the charge where it can
/// reach the reader, and the charge.
class _Days extends StatelessWidget {
  const _Days({required this.from, required this.days, required this.warns});

  final DateTime from;
  final int days;
  final bool warns;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final String tag = Localizations.localeOf(context).toLanguageTag();
    String date(int after) => formatDay(
      DateFormat.MMMMd(tag),
      DateTime(from.year, from.month, from.day + after),
    );
    const int warn = AppState.kTrialWarningDays;
    final List<(String, String)> steps = [
      (l.trialStepToday, l.startOfferTodayLine),
      if (warns && days > warn) (date(days - warn), l.startOfferWarn),
      (date(days), l.startOfferPay),
    ];
    return Column(
      children: [
        SizedBox(
          height: 22,
          child: CustomPaint(
            size: const Size(double.infinity, 22),
            painter: _DaysLinePainter(steps.length),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (String day, String what) in steps)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1),
                  child: Column(
                    children: [
                      FitText(
                        day,
                        maxLines: 1,
                        minSize: 12,
                        textAlign: TextAlign.center,
                        style: AppText.body(
                          size: 15,
                          height: 20 / 15,
                          weight: FontWeight.w600,
                          color: kStartInk,
                        ),
                      ),
                      FitText(
                        what,
                        maxLines: 1,
                        minSize: 12,
                        textAlign: TextAlign.center,
                        style: AppText.body(
                          size: 13,
                          height: 18 / 13,
                          color: kStartMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _DaysLinePainter extends CustomPainter {
  const _DaysLinePainter(this.count);

  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width / count;
    const double y = 8;
    final Offset a = Offset(w / 2, y), b = Offset(size.width - w / 2, y);
    canvas.drawLine(
      a,
      b,
      Paint()
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..shader = ui.Gradient.linear(
          a,
          b,
          [kStartInk, kStartInk, kStartInk.withValues(alpha: 0.12)],
          const [0, 0.3, 1],
        ),
    );
    for (int i = 0; i < count; i++) {
      final Offset c = Offset(w * (i + 0.5), y);
      if (i == 0) {
        canvas
          ..drawCircle(c, 11, Paint()..color = const Color(0xFF262628))
          ..drawCircle(c, 6, Paint()..color = kStartInk);
      } else {
        canvas
          ..drawCircle(c, 6, Paint()..color = Colors.black)
          ..drawCircle(
            c,
            5,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = const Color(0xFF8B8B92),
          );
      }
    }
  }

  @override
  bool shouldRepaint(_DaysLinePainter old) => old.count != count;
}

/// What the stores ask for beside a subscription: a way back to what was
/// already paid for, the terms and the privacy policy.
class _Links extends StatelessWidget {
  const _Links({required this.onRestore});

  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final TextStyle style = AppText.body(
      size: 12,
      height: 16 / 12,
      color: kStartFaint,
    );
    Widget one(String word, String name, VoidCallback onTap, {Key? key}) =>
        Semantics(
          button: true,
          label: name,
          excludeSemantics: true,
          child: GestureDetector(
            key: key,
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
              child: Text(word, maxLines: 1, style: style),
            ),
          ),
        );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              one(
                l.restoreShort,
                l.restorePurchases,
                onRestore,
                key: const ValueKey('start-restore'),
              ),
              Text('·', style: style),
              one(
                l.termsShort,
                l.termsOfUse,
                () => openLink(termsUrlFor(defaultTargetPlatform)),
              ),
              Text('·', style: style),
              one(l.privacyShort, l.privacyPolicy, () => openLink(kPrivacyUrl)),
            ],
          ),
        ),
      ),
    );
  }
}

// ── The gift ────────────────────────────────────────────────────────────

/// What is said of the gift over its button: to which day, and what stays
/// after it. Null where the server gives no days.
String? giftEcho(BuildContext context, StartModel model) {
  final int days = model.app.giftDays;
  if (days <= 0) return null;
  final DateTime today = model.app.today;
  final DateTime last =
      model.app.giftLastDay ??
      DateTime(today.year, today.month, today.day + days - 1);
  final String tag = Localizations.localeOf(context).toLanguageTag();
  return context.l10n.startGiftUntil(
    formatDay(DateFormat.MMMMEEEEd(tag), last),
  );
}

/// For who goes on without the store's days: Astute+ all the same, for a
/// week, given as the page goes up. A day of it is an arc of the ring.
class StartGift extends StatefulWidget {
  const StartGift({super.key, required this.model});

  final StartModel model;

  @override
  State<StartGift> createState() => _StartGiftState();
}

class _StartGiftState extends State<StartGift>
    with SingleTickerProviderStateMixin {
  late final int _days = widget.model.app.giftDays;

  /// An arc is drawn in half a second, each starting a little after the one
  /// before.
  static const double _each = 500, _wait = 350;
  late final double _step = math.min(140, 1100 / math.max(1, _days));
  late final double _span = _wait + _each + _step * (_days - 1);
  late final AnimationController _draw = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _span.round()),
  )..addListener(_feel);
  int _begun = 0;

  @override
  void initState() {
    super.initState();
    // Given as it goes up, before any answer: an app closed on the page
    // opens the next time on a reader who has it.
    unawaited(widget.model.app.startGift());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_draw.status != AnimationStatus.dismissed) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _begun = _days;
      _draw.value = 1;
    } else {
      _draw.forward();
    }
  }

  void _feel() {
    final double ms = _draw.value * _span;
    final int begun = ((ms - _wait) / _step).floor().clamp(-1, _days - 1) + 1;
    if (begun > _begun) HapticFeedback.selectionClick();
    _begun = math.max(begun, _begun);
  }

  @override
  void dispose() {
    _draw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    // The word that stands beside the number in this language, alone.
    final String word = l
        .startDays(_days)
        .replaceAll(RegExp(r'[0-9]'), '')
        .trim();
    return StartPageFrame(
      title: StartTitle(l.startGiftTitle('$_days')),
      sub: StartSub(l.startGiftLine),
      needs: 300,
      bottom: geo.foot + geo.button + geo.pick(22, middle: 18, small: 12) + 54,
      child: Padding(
        padding: EdgeInsets.only(top: geo.pick(20, small: 10), bottom: 10),
        child: Rise(
          2,
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 310),
                child: AnimatedBuilder(
                  animation: _draw,
                  builder: (context, child) => CustomPaint(
                    painter: _WeekPainter(_days, [
                      for (int i = 0; i < _days; i++)
                        const Cubic(0.2, 0.8, 0.3, 1).transform(
                          ((_draw.value * _span - _wait - i * _step) / _each)
                              .clamp(0, 1),
                        ),
                    ]),
                    child: child,
                  ),
                  child: Center(
                    child: Semantics(
                      label: l.startDays(_days),
                      excludeSemantics: true,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ShaderMask(
                            blendMode: BlendMode.srcIn,
                            shaderCallback: (r) => const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.white, Color(0x80FFFFFF)],
                              stops: [0.3, 1],
                            ).createShader(r),
                            child: Text(
                              '$_days',
                              textScaler: TextScaler.noScaling,
                              style:
                                  AppText.display(
                                    size: geo.pick(118, small: 84),
                                    height: 112 / 118,
                                    spacing: -3,
                                    color: Colors.white,
                                  ).copyWith(
                                    fontFeatures: const [
                                      ui.FontFeature.liningFigures(),
                                    ],
                                  ),
                            ),
                          ),
                          if (word.isNotEmpty)
                            Text(
                              word,
                              textScaler: TextScaler.noScaling,
                              style: AppText.body(
                                size: 17,
                                height: 22 / 17,
                                color: kStartMuted,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The gift's days, an arc each, each its own colour.
class _WeekPainter extends CustomPainter {
  const _WeekPainter(this.days, this.drawn);

  final int days;
  final List<double> drawn;

  static const List<Color> _hues = [
    Color(0xFFFFC93C),
    Color(0xFFFF8A2A),
    Color(0xFFFF4A72),
    Color(0xFFCC4DFF),
    Color(0xFF8B6CFF),
    Color(0xFF1FB0FF),
    Color(0xFF2DE0D2),
  ];

  static Color _hue(int i, int of) {
    if (of <= 1) return _hues.first;
    final double at = i / (of - 1) * (_hues.length - 1);
    final int a = at.floor().clamp(0, _hues.length - 2);
    return Color.lerp(_hues[a], _hues[a + 1], at - a)!;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn 300 across, as the page was drawn.
    final double k = size.shortestSide / 300;
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(k);
    final double width = days <= 7 ? 17 : 17 * 7 / days + 3;
    final double turn = 360 / days;
    final double gap = days == 1 ? 0 : math.min(5.5, turn * 0.16);
    final Rect ring = Rect.fromCircle(center: Offset.zero, radius: 128);
    double rad(double d) => d * math.pi / 180;
    for (int i = 0; i < days; i++) {
      if (drawn[i] <= 0) continue;
      final double from = rad(i * turn + gap - 90);
      final double sweep = rad(turn - gap * 2) * drawn[i];
      final Color c = _hue(i, days);
      canvas
        ..drawArc(
          ring,
          from,
          sweep,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = width
            ..strokeCap = StrokeCap.round
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 11)
            ..color = c.withValues(alpha: 0.5),
        )
        ..drawArc(
          ring,
          from,
          sweep,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = width
            ..strokeCap = StrokeCap.round
            ..color = c,
        );
    }
  }

  @override
  bool shouldRepaint(_WeekPainter old) =>
      old.days != days || !listEquals(old.drawn, drawn);
}
