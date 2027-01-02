/// The first run, whole: the welcome, then one question a page, and the day
/// at the end of it (owner, 2 January 2027). It stands where the old
/// welcome and its questions stood (lib/screens/intro_screen.dart,
/// lib/screens/personalize_screen.dart), which are still there behind
/// `start.new` (AppState.kStartFlag): one word on the server brings them
/// back.
///
/// The rule every page keeps, learnt from the apps that do this best: one
/// question a page, its answer shown at once by a piece of the app itself,
/// the title, the button and the way out always in the same place.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../analytics.dart';
import '../l10n/l10n.dart';
import '../measure/screens.dart';
import '../screens/crafting_screen.dart' show CraftingScreen;
import '../state/app_state.dart';
import '../state/personal_answers.dart';
import '../sync/account.dart';
import '../theme.dart';
import '../widgets/ambient.dart' show kSceneBlooms;
import '../widgets/fit_text.dart';
import '../widgets/ui.dart' show clockTime;
import 'start_air.dart';
import 'start_begin.dart';
import 'start_flame.dart';
import 'start_found.dart';
import 'start_icons.dart';
import 'start_hues.dart';
import 'start_levels.dart';
import 'start_look.dart';
import 'start_minutes.dart';
import 'start_model.dart';
import 'start_open.dart';
import 'start_phone.dart';
import 'start_proof.dart';
import 'start_remote.dart';
import 'start_rhythm.dart';
import 'start_taste.dart';
import 'start_tastes.dart';

class StartFlow extends StatefulWidget {
  const StartFlow({
    super.key,
    required this.app,
    this.account,
    required this.onLeftWelcome,
    required this.onDone,
    this.askToNotify,
    this.begin,
  });

  final AppState app;
  final Account? account;

  /// The welcome is behind the reader, whichever way they left it.
  final Future<void> Function() onLeftWelcome;

  /// The start is over, and the day opens.
  final Future<void> Function() onDone;

  /// Puts the phone's own question about notifications; true once it said
  /// yes. Null where the phone cannot be asked.
  final Future<bool> Function()? askToNotify;

  /// The page to open on, past the welcome: for the tests and the pictures.
  @visibleForTesting
  final StartPage? begin;

  @override
  State<StartFlow> createState() => StartFlowState();
}

/// Where the reader is: at the door, coming back in, or among the pages.
enum StartPlace { welcome, back, pages }

/// A page on the screen: the one being read, or one on its way out.
class _Shown {
  _Shown(this.id, this.place, this.page, this.forward);

  final int id;
  final StartPlace place;
  final StartPage? page;
  bool forward;
  bool leaving = false;
}

class StartFlowState extends State<StartFlow> with TickerProviderStateMixin {
  late final StartModel model = StartModel(widget.app, account: widget.account);
  StartPlace place = StartPlace.welcome;
  final List<_Shown> _shown = [];
  int _made = 0;

  /// The circle of fire the promise goes off in.
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1360),
  );
  final ValueNotifier<double> _hold = ValueNotifier(0);

  /// The scene the welcome is on, whose colours are behind it.
  int _scene = 0;

  bool _busy = false;
  final Stopwatch _clock = Stopwatch()..start();

  @override
  void initState() {
    super.initState();
    model.addListener(_heard);
    if (widget.begin case final StartPage p) {
      place = StartPlace.pages;
      model.page = p;
      _shown.add(_Shown(_made++, place, p, true));
      unawaited(_entering(p));
    } else {
      _shown.add(_Shown(_made++, place, null, true));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    model.inEnglish = Localizations.localeOf(context).languageCode != 'en';
  }

  @override
  void dispose() {
    model
      ..removeListener(_heard)
      ..dispose();
    _burst.dispose();
    _hold.dispose();
    super.dispose();
  }

  void _heard() {
    if (mounted) setState(() {});
    // The three are in: the landscapes of the next page are asked for now.
    if (mounted && model.loved.length == 3) startLands(context, model.loved);
  }

  // ── Going from page to page ──────────────────────────────────────────

  void _show(StartPlace to, StartPage? page, {bool forward = true}) {
    Analytics.capture('onboarding step done', {
      'step': _name(place, model.page),
      'next': _name(to, page),
      'ms_on_step': _clock.elapsedMilliseconds,
    });
    _clock
      ..reset()
      ..start();
    setState(() {
      for (final _Shown s in _shown) {
        s
          ..leaving = true
          ..forward = forward;
      }
      place = to;
      if (to == StartPlace.welcome) _scene = 0;
      _shown.add(_Shown(_made++, to, page, forward));
      if (page != null) model.go(page);
    });
    if (page case final StartPage p) unawaited(_entering(p));
  }

  static String _name(StartPlace place, StartPage? page) => switch (place) {
    StartPlace.welcome => 'start welcome',
    StartPlace.back => 'start sign in',
    StartPlace.pages => 'start ${page?.name}',
  };

  /// What has to be ready as [p] comes up.
  Future<void> _entering(StartPage p) async {
    unawaited(widget.app.sawFirstRunPage(p.name));
    final bool deals =
        p == StartPage.cards ||
        p == StartPage.making ||
        (p == StartPage.ready && !model.made);
    if (p == StartPage.ready) model.made = true;
    if (deals && widget.app.todayIndex == 0) {
      // The day's own five, dealt by what was just said: played here, or
      // shown to have been chosen.
      await widget.app.openFirstMorning();
      if (mounted) setState(() {});
    }
  }

  /// On from [model.page], keeping what it asked.
  Future<void> next() async {
    if (_busy) return;
    final StartPage from = model.page;
    _busy = true;
    await model.keep(from);
    _busy = false;
    if (!mounted || model.page != from) return;
    _to(model.after(from));
  }

  void _to(StartPage? page) {
    if (page == null) {
      unawaited(widget.onDone());
      return;
    }
    _show(StartPlace.pages, page);
  }

  /// The way out at the top right: this page passed over, and no more than
  /// this one.
  void skip() {
    final StartPage from = model.page;
    model.skipped(from);
    if (from == StartPage.when) model.reminded = false;
    _to(model.after(from));
  }

  /// The first five are chosen: what they make comes up, and is never made
  /// again.
  void _chosen() {
    if (!mounted || model.page != StartPage.making) return;
    model.made = true;
    _to(model.after(StartPage.making));
  }

  void back() {
    if (place == StartPlace.back) {
      _show(StartPlace.welcome, null, forward: false);
      return;
    }
    if (place != StartPlace.pages) return;
    final StartPage? p = model.before(model.page);
    if (p == null) {
      _show(StartPlace.welcome, null, forward: false);
    } else {
      _show(StartPlace.pages, p, forward: false);
    }
  }

  /// Whether there is a way back from here: none from a promise kept, a
  /// gift given, or a start already put together and saved.
  bool get _mayGoBack => switch (place) {
    StartPlace.welcome => false,
    StartPlace.back => true,
    StartPlace.pages => switch (model.page) {
      StartPage.promised || StartPage.making || StartPage.gift => false,
      _ => true,
    },
  };

  Future<void> _start() async {
    await widget.onLeftWelcome();
    if (!mounted) return;
    _to(model.first);
  }

  /// A reader whose account came back: with days of theirs in it, straight
  /// to the day, with nothing asked again; a new one goes on like everybody.
  Future<void> _signedIn() async {
    await widget.onLeftWelcome();
    if (!mounted) return;
    final AppState app = widget.app;
    if (app.pillsRead > 0 || app.completedDates.isNotEmpty) {
      unawaited(widget.onDone());
    } else {
      _to(model.first);
    }
  }

  // ── What each button does ────────────────────────────────────────────

  Future<void> _remind() async {
    if (_busy) return;
    _busy = true;
    await model.keep(StartPage.when);
    final bool yes = await widget.askToNotify?.call() ?? false;
    _busy = false;
    model.reminded = yes;
    if (!mounted || model.page != StartPage.when) return;
    _to(model.after(StartPage.when));
  }

  void _promise() {
    model.promised = true;
    _hold.value = 0;
    unawaited(model.keep(StartPage.goal));
    if (MediaQuery.disableAnimationsOf(context)) {
      _to(StartPage.promised);
      return;
    }
    _burst.forward(from: 0);
    Future<void>.delayed(const Duration(milliseconds: 470), () {
      if (mounted) _to(StartPage.promised);
    });
  }

  // ── The screen ───────────────────────────────────────────────────────

  /// The three lights behind the page. The welcome's are the opening's own,
  /// three a scene; then the reader's: those of the reason picked, one more
  /// of each subject's as it is picked, and from there on the three of them,
  /// the fire's where the goal is.
  List<Color> get _lights {
    if (place == StartPlace.welcome) {
      return kSceneBlooms[_scene % kSceneBlooms.length];
    }
    if (place == StartPlace.back) return kSceneBlooms.first;
    List<Color> hearts(List<StartHue> hues) => [for (final h in hues) h.$1];
    final List<Color> reason = switch (kReasonLight[model.why]) {
      final StartHue h => [h.$1, h.$2, h.$1],
      null => kSceneBlooms.first,
    };
    return switch (model.page) {
      StartPage.why => reason,
      StartPage.three => [
        for (int i = 0; i < 3; i++)
          i < model.loved.length ? startFar(model.loved)[i].$1 : reason[i],
      ],
      StartPage.goal || StartPage.promised => hearts(kFireLight),
      StartPage.gift => hearts(kGiftLight),
      _ => hearts(startFar(model.loved)),
    };
  }

  /// How strong they are: what the server says, and softer where the page has
  /// a light of its own in the middle of it.
  double get _light => switch (place) {
    StartPlace.welcome || StartPlace.back => kStartAir.value / 100,
    StartPlace.pages => switch (model.page) {
      StartPage.making => 0,
      StartPage.three => kStartThreeLight.value / 100,
      StartPage.goal || StartPage.promised => kStartColour.value / 100 * 0.8,
      _ => kStartColour.value / 100,
    },
  };

  @override
  Widget build(BuildContext context) {
    final StartGeo geo = StartGeo.of(context);
    final bool pages = place == StartPlace.pages;
    final StartPage page = model.page;
    final bool bare =
        pages && (page == StartPage.promised || page == StartPage.making);
    return Theme(
      data: buildAstutoTheme(Brightness.dark),
      // Pages that hold one thing each, set to the size of the phone: larger
      // letters are followed as far as a page can take them.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Colors.black,
            systemNavigationBarIconBrightness: Brightness.light,
          ),
          child: PopScope(
            canPop: !_mayGoBack,
            onPopInvokedWithResult: (did, _) {
              if (!did) back();
            },
            child: Scaffold(
              backgroundColor: Colors.black,
              resizeToAvoidBottomInset: false,
              body: Builder(
                builder: (context) => Stack(
                  fit: StackFit.expand,
                  children: [
                    StartAir(colours: _lights, strength: _light, asks: pages),
                    for (final _Shown s in _shown)
                      _Moving(
                        key: ValueKey('start-page-${s.id}'),
                        leaving: s.leaving,
                        forward: s.forward,
                        // The promise and the gift come up from below: they
                        // are not one more question.
                        rises:
                            s.page == StartPage.promised ||
                            s.page == StartPage.ready ||
                            s.page == StartPage.kept ||
                            s.page == StartPage.gift,
                        onGone: () => setState(() => _shown.remove(s)),
                        child: ScreenView(
                          name: _name(s.place, s.page),
                          showing: !s.leaving,
                          child: _page(s),
                        ),
                      ),
                    Positioned.fill(
                      child: RisingSparks(
                        force: _hold,
                        foot: geo.foot + geo.button / 2,
                      ),
                    ),
                    _foot(geo),
                    _Head(
                      shown: pages && !bare && page != StartPage.gift,
                      model: model,
                      onBack: back,
                      onSkip: _skips(page) ? skip : null,
                      skip: switch (page) {
                        StartPage.save => context.l10n.startLater,
                        StartPage.offer => context.l10n.trialOfferFree,
                        _ => context.l10n.skip,
                      },
                    ),
                    Positioned.fill(child: _Burst(_burst, from: geo)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Whether [p] has a way out at its top right: not those that only show
  /// something.
  bool _skips(StartPage p) => switch (p) {
    StartPage.proof ||
    StartPage.promised ||
    StartPage.making ||
    StartPage.ready ||
    StartPage.gift => false,
    _ => true,
  };

  Widget _page(_Shown s) => switch (s.place) {
    StartPlace.welcome => StartWelcome(
      app: widget.app,
      onStart: _start,
      onSignIn: widget.account?.canSignIn ?? false
          ? () => _show(StartPlace.back, null)
          : null,
      leaving: s.leaving,
      onScene: (scene) {
        if (mounted && !s.leaving) setState(() => _scene = scene);
      },
    ),
    StartPlace.back => StartBack(
      app: widget.app,
      account: widget.account!,
      onBack: back,
      onIn: _signedIn,
    ),
    StartPlace.pages => switch (s.page!) {
      StartPage.why => StartWhy(model: model),
      StartPage.three => StartThree(model: model),
      StartPage.level => StartLevel(model: model),
      StartPage.cards => StartCards(model: model, onDone: next),
      StartPage.kept => StartKept(model: model),
      StartPage.book => StartBook(model: model),
      StartPage.skills => StartSkills(model: model),
      StartPage.brake => StartBrake(model: model),
      StartPage.proof => StartProof(model: model),
      StartPage.minutes => StartMinutes(model: model),
      StartPage.when => StartWhen(model: model),
      StartPage.found => StartFound(model: model),
      StartPage.goal => StartGoal(model: model, hold: _hold),
      StartPage.promised => StartPromised(model: model),
      StartPage.making => _Whole(
        child: CraftingScreen(
          subjects: model.loved.isNotEmpty
              ? model.loved
              : widget.app.pickedTopics.toList(),
          onDone: _chosen,
        ),
      ),
      StartPage.ready => StartReady(model: model),
      StartPage.save => StartSave(model: model, onIn: next),
      StartPage.offer => StartOffer(
        model: model,
        onBought: () => unawaited(widget.onDone()),
      ),
      StartPage.gift => StartGift(model: model),
    },
  };

  /// The button, in its place on every page that has one, and what the app
  /// does with the answer, said right above it.
  Widget _foot(StartGeo geo) {
    final l = context.l10n;
    final StartPage page = model.page;
    final bool stands =
        place == StartPlace.pages &&
        switch (page) {
          // These keep buttons of their own: the cards and the five being
          // chosen none, the account two, the offer the store's.
          StartPage.cards ||
          StartPage.making ||
          StartPage.save ||
          StartPage.offer => false,
          _ => true,
        };
    final (String label, VoidCallback? tap) = switch (page) {
      StartPage.why => (l.startGoOn, model.why == null ? null : next),
      StartPage.three => (
        model.loved.length >= model.lovesMost
            ? l.startGoOn
            : l.startThreeLeft('${model.lovesMost - model.loved.length}'),
        model.loved.length >= model.lovesMost ? next : null,
      ),
      StartPage.book => (
        model.book == null ? l.startBookNone : l.startBookKeep,
        model.book == null ? null : next,
      ),
      StartPage.skills => (
        model.skills.isEmpty ? l.startSkillsNone : l.startGoOn,
        model.skills.isEmpty ? null : next,
      ),
      StartPage.brake => (l.startGoOn, model.brake == null ? null : next),
      StartPage.found => (l.startGoOn, model.found == null ? null : next),
      StartPage.when =>
        widget.askToNotify == null
            ? (l.startGoOn, next)
            : (l.startWhenRemind(clockTime(context, model.at)), _remind),
      StartPage.gift => (l.startGiftGo, next),
      _ => (l.startGoOn, next),
    };
    final String? echo = switch (page) {
      StartPage.why => switch (model.why) {
        LearnWhy.curiosity => l.startWhyCuriosityEcho,
        LearnWhy.work => l.startWhyWorkEcho,
        LearnWhy.impress => l.startWhyImpressEcho,
        LearnWhy.social => l.startWhySocialEcho,
        null => null,
      },
      StartPage.goal => switch ((
        model.goal * model.things,
        model.goal * model.daily,
      )) {
        (final int n, final int m) when m < 60 => l.startGoalEcho(n, m),
        (final int n, final int m) when m < 90 => l.startGoalEchoHour(n),
        (final int n, final int m) => l.startGoalEchoHours(n, (m / 60).round()),
      },
      StartPage.gift => giftEcho(context, model),
      _ => null,
    };
    return Positioned(
      left: geo.side,
      right: geo.side,
      bottom: geo.foot,
      child: IgnorePointer(
        ignoring: !stands,
        child: AnimatedOpacity(
          opacity: stands ? 1 : 0,
          duration: Duration(milliseconds: stands ? 420 : 160),
          child: AnimatedSlide(
            offset: Offset(0, stands ? 0 : 0.18),
            duration: const Duration(milliseconds: 420),
            curve: kStartEase,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StartEcho(stands ? echo : null),
                SizedBox(height: geo.pick(22, middle: 18, small: 12)),
                if (page == StartPage.goal)
                  StartHold(
                    key: const ValueKey('start-hold'),
                    label: l.startGoalHold,
                    during: l.startGoalHolding,
                    nearly: l.startGoalAlmost,
                    onHold: (k) => _hold.value = k,
                    onDone: _promise,
                  )
                else
                  StartButton(
                    key: const ValueKey('start-go'),
                    label: label,
                    onTap: tap,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A page as it comes in, stays and goes.
class _Moving extends StatefulWidget {
  const _Moving({
    super.key,
    required this.leaving,
    required this.forward,
    required this.rises,
    required this.onGone,
    required this.child,
  });

  final bool leaving;
  final bool forward;
  final bool rises;
  final VoidCallback onGone;
  final Widget child;

  @override
  State<_Moving> createState() => _MovingState();
}

class _MovingState extends State<_Moving> with TickerProviderStateMixin {
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: StartMotion.span),
  );
  late final AnimationController _leave = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 170),
  );
  late final Animation<double> _seen = CurvedAnimation(
    parent: ReverseAnimation(_leave),
    curve: Curves.easeIn,
  );
  late final Offset _from = widget.rises
      ? const Offset(0, 16)
      : Offset(widget.forward ? 26 : -26, 0);

  @override
  void initState() {
    super.initState();
    _enter.forward();
  }

  @override
  void didUpdateWidget(_Moving old) {
    super.didUpdateWidget(old);
    if (widget.leaving && !old.leaving) {
      _leave.forward().whenComplete(() {
        if (mounted) widget.onGone();
      });
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    _leave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: IgnorePointer(
      ignoring: widget.leaving,
      child: ExcludeSemantics(
        excluding: widget.leaving,
        child: StartMotion(
          enter: _enter,
          leave: _leave,
          from: _from,
          to: Offset(widget.forward ? -22 : 22, 0),
          // Whole, and before the next one is there: two pages are never
          // read at once.
          child: FadeTransition(opacity: _seen, child: widget.child),
        ),
      ),
    ),
  );
}

/// A page that is the whole screen: it comes up and goes where it is.
class _Whole extends StatelessWidget {
  const _Whole({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final StartMotion? m = StartMotion.maybeOf(context);
    if (m == null) return child;
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: m.enter,
        curve: const Interval(0, 0.5, curve: Curves.easeOut),
      ),
      child: FadeTransition(opacity: ReverseAnimation(m.leave), child: child),
    );
  }
}

/// The top of every page, on one line: the way back, a dot for each
/// question, and the way out.
class _Head extends StatelessWidget {
  const _Head({
    required this.shown,
    required this.model,
    required this.onBack,
    required this.onSkip,
    required this.skip,
  });

  final bool shown;
  final StartModel model;
  final VoidCallback onBack;
  final VoidCallback? onSkip;
  final String skip;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    final List<StartPage> asking = model.asking;
    final int at = asking.indexOf(model.page);
    return Positioned(
      top: geo.inset.top + 4,
      left: 0,
      right: 0,
      height: 44,
      child: IgnorePointer(
        ignoring: !shown,
        child: AnimatedOpacity(
          opacity: shown ? 1 : 0,
          duration: const Duration(milliseconds: 300),
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.25,
            child: Stack(
              children: [
                PositionedDirectional(
                  start: geo.side - 14,
                  top: 0,
                  child: Semantics(
                    button: true,
                    label: MaterialLocalizations.of(context).backButtonTooltip,
                    child: GestureDetector(
                      key: const ValueKey('start-back'),
                      behavior: HitTestBehavior.opaque,
                      onTap: onBack,
                      child: const SizedBox.square(
                        dimension: 44,
                        child: Center(
                          child: StartSign(
                            'chevron-left',
                            size: 24,
                            ink: kStartInk,
                            weight: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // After the last question there is nothing left to count.
                Center(
                  child: AnimatedOpacity(
                    opacity: at < 0 ? 0 : 1,
                    duration: const Duration(milliseconds: 220),
                    child: Semantics(
                      label: at < 0 ? null : l.stepOf(at + 1, asking.length),
                      child: _Dots(count: asking.length, at: at),
                    ),
                  ),
                ),
                PositionedDirectional(
                  end: geo.side - 10,
                  top: 0,
                  bottom: 0,
                  child: AnimatedOpacity(
                    opacity: onSkip == null ? 0 : 1,
                    duration: const Duration(milliseconds: 220),
                    child: Semantics(
                      button: true,
                      child: GestureDetector(
                        key: const ValueKey('start-skip'),
                        behavior: HitTestBehavior.opaque,
                        onTap: onSkip,
                        child: Container(
                          alignment: AlignmentDirectional.centerEnd,
                          constraints: BoxConstraints(
                            maxWidth: geo.size.width * (at < 0 ? 0.6 : 0.34),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: FitText(
                            skip,
                            maxLines: 1,
                            minSize: 12,
                            textAlign: TextAlign.end,
                            style: AppText.body(
                              size: 15,
                              height: 20 / 15,
                              weight: FontWeight.w500,
                              color: kStartMuted,
                            ),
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

/// The dots: the one here long and white, those behind it half lit, the rest
/// faint.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.at});

  final int count;
  final int at;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (int i = 0; i < count; i++)
        AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          curve: kStartEase,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: i == at ? 18 : 7,
          height: 7,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: kStartInk.withValues(
              alpha: i == at
                  ? 1
                  : i < at
                  ? 0.55
                  : 0.2,
            ),
          ),
        ),
    ],
  );
}

/// The promise going off: a circle of fire opening from under the finger
/// until it is the whole screen, and fading on what comes after it.
class _Burst extends StatelessWidget {
  const _Burst(this.turn, {required this.from});

  final Animation<double> turn;
  final StartGeo from;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: turn,
      builder: (context, _) => turn.isAnimating
          ? CustomPaint(
              painter: _BurstPainter(
                turn.value,
                Offset(
                  from.size.width / 2,
                  from.size.height - from.foot - from.button / 2,
                ),
              ),
            )
          : const SizedBox.shrink(),
    ),
  );
}

class _BurstPainter extends CustomPainter {
  const _BurstPainter(this.t, this.at);

  final double t;
  final Offset at;

  @override
  void paint(Canvas canvas, Size size) {
    final double ms = t * 1360;
    final double k = const Cubic(
      0.5,
      0,
      0.4,
      1,
    ).transform((ms / 560).clamp(0, 1));
    final double a = 1 - Curves.ease.transform(((ms - 500) / 800).clamp(0, 1));
    final double r =
        math.sqrt(size.width * size.width + size.height * size.height) * 1.22;
    if (k <= 0 || a <= 0) return;
    canvas.drawCircle(
      at,
      r * k,
      Paint()
        ..shader = RadialGradient(
          colors: [
            for (final Color c in const [
              Color(0xFFFFE9A8),
              Color(0xFFFFB52E),
              Color(0xFFFF6A1F),
              Color(0xFFD9201F),
              Color(0xFF7A0C1C),
            ])
              c.withValues(alpha: a),
          ],
          stops: const [0, 0.26, 0.52, 0.78, 1],
        ).createShader(Rect.fromCircle(center: at, radius: r * k)),
    );
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t;
}
