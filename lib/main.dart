import 'dart:async' show Completer, Timer, unawaited;
import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show ValueListenable, kIsWeb, visibleForTesting;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:in_app_review/in_app_review.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/scheduler.dart' show timeDilation;
import 'package:native_liquid_glass/native_liquid_glass.dart'
    show LiquidGlassTabBar, LiquidGlassTabItem, NativeLiquidGlassIcon;
import 'package:flutter/services.dart';
import 'package:posthog_flutter/posthog_flutter.dart' show PostHogWidget;
import 'package:shared_preferences/shared_preferences.dart';

import 'analytics.dart';
import 'books/book_player_view.dart' show BookPlayerHost, BookPlayerRoom;
import 'courses/course_catalog.dart';
import 'courses/lesson_page.dart' show courseReader;
import 'courses/mini_dock.dart' show MiniDock;
import 'courses/voice_player_view.dart' show VoicePlayerHost;
import 'cloud.dart';
import 'data/topics.dart' show DayGround, kTopicOrder;
import 'data/levels.dart' show LevelMemory;
import 'data/pill_bank.dart';
import 'data/reader_profile.dart' show kLovesMost;
import 'data/pills_repository.dart' show dateKey;
import 'debug_flags.dart';
import 'paths/path_steps.dart' show nextStepIn;
import 'remote/remote_pages.dart' show RemotePages;
import 'screens/remote_page_screen.dart' show StandIn;
import 'screens/comeback_screen.dart';
import 'screens/crafting_screen.dart';
import 'screens/deck_viewer_screen.dart';
import 'l10n/l10n.dart';
import 'measure/first_steps.dart';
import 'measure/install.dart';
import 'measure/screens.dart';
import 'measure/session.dart';
import 'models/pill.dart';
import 'screens/intro_screen.dart';
import 'screens/loves_screen.dart';
import 'screens/mix_screen.dart' show MixSubject, kMixSubjects;
import 'screens/profile_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/first_card_screen.dart';
import 'screens/first_contact.dart';
import 'screens/paywall_screen.dart';
import 'screens/today_screen.dart';
import 'start/start_flow.dart' show StartFlow;
import 'state/app_state.dart';
import 'state/gift.dart' show giftDue;
import 'state/your_week.dart' show yourWeekDue;
import 'sync/account.dart';
import 'sync/invite.dart';
import 'sync/place_finder.dart';
import 'sync/push.dart';
import 'sync/reports.dart';
import 'sync/subscription.dart';
import 'sync/served.dart';
import 'sync/tally.dart';
import 'sync/trace.dart';
import 'utils/home_widget.dart';
import 'utils/reminders.dart' show remindersSupported;
import 'utils/upright.dart';
import 'theme.dart';
import 'widgets/consent_card.dart' show ConsentCard;
import 'widgets/dress.dart' show standIn;
import 'widgets/deeper_sheet.dart';
import 'widgets/place_ask.dart';
import 'widgets/launch_intro.dart' show LaunchIntro, LaunchMark;
import 'widgets/widget_ask.dart';
import 'remote/remote_screens.dart';
import 'remote/build_number.dart';
import 'remote/gate.dart';
import 'remote/knobs.dart';
import 'remote/remote.dart';
import 'remote/remote_strings.dart' hide RemoteMessage;
import 'remote/remote_messages.dart' show RemoteMessage;
import 'remote/style.dart';
import 'screens/gate_screen.dart';
import 'screens/personalize_screen.dart';
import 'state/personal_answers.dart';
import 'widgets/news/news_ask.dart';
import 'widgets/news/news_story_page.dart';
import 'store_links.dart';
import 'widgets/remote_action.dart' show TabDoor;
import 'widgets/remote_message.dart' show messageDue, raiseMessage;
import 'widgets/reminder_ask.dart';
import 'widgets/notif_preprompt.dart'
    show offerNotificationSettings, showNotifPrePrompt;
import 'widgets/profile_guide.dart' show GuideCue;
import 'widgets/profile_tip.dart' show kProfileTipDay, showProfileTip;
import 'widgets/sign_in_sheet.dart';
import 'widgets/ui.dart' show clockTime;
import 'widgets/skills_sheet.dart' show SkillsSheet, showSkillsSheet;
import 'widgets/your_week_sheet.dart' show showYourWeek;
import 'widgets/hand_glass.dart';
import 'widgets/first_day.dart' show FirstDayHost, kFirstDayAskAgain;
import 'widgets/invite_sheet.dart';
import 'widgets/tab_zoom.dart';
import 'widgets/learn_looks.dart' show AimScreen, learnAsksAim;

Future<void> main() async {
  Analytics.launched();
  Session.instance.launched();
  WidgetsFlutterBinding.ensureInitialized();
  // Upright on a phone, said before the first frame and not waited for.
  unawaited(holdUpright());
  // Which build this is, asked of the phone now and answered while the rest
  // starts: the update gate is decided from it, before the first frame.
  final Future<int> build = readBuildNumber();
  // Where this install came from — the App Store, TestFlight, Google Play,
  // a test lab's robot — asked of the phone now, and answered while the
  // rest starts: by the time measurement is up it has long been said.
  final Future<String> installChannel = readInstallChannel();
  // Settled before anything is built, since the profile and a failed
  // sign-in both read it. An iPhone release build asks the phone where it
  // was installed from, and waits for the answer no longer than
  // kTestFlightWait.
  await readDebugTools();
  // The first run's answers, for the paywall and the streak to read.
  unawaited(PersonalAnswers.load());
  // Never blocks the app: see Cloud.start.
  final Stopwatch cloud = Stopwatch()..start();
  await Cloud.start();
  final int cloudMs = cloud.elapsedMilliseconds;
  // The first run's steps, counted on our own server with nothing that says
  // whose, from a phone the stores installed (lib/measure/first_steps.dart).
  unawaited(FirstSteps.instance.start(installChannel, HttpStepSink()));
  // Nor this, and for the same reason: see Analytics.start. It goes before
  // runApp so that the reader's answer is read before the first event could
  // be sent: measurement is set up only if they have said yes.
  await Analytics.start();
  if (Analytics.ready) {
    // Stamped before the first event, so a reviewer's phone or a robot is
    // told apart from its very first one.
    await Analytics.installedFrom(await installChannel);
  } else {
    // Kept for a yes given later, which stamps it on everything after.
    unawaited(installChannel.then(Analytics.installedFrom));
  }
  // How smoothly the phone draws, counted per session (see Session), once
  // measurement is up: now, or the moment the reader says yes.
  Analytics.whenStarted(() => Session.instance.frames.listen());
  // Said once measurement is up: a Firebase that would not start is the
  // cause of half the bug reports this app could ever get.
  Analytics.capture('cloud started', {
    'ok': Cloud.ready,
    'ms': cloudMs,
    'failure': Cloud.failure == null ? null : Analytics.short(Cloud.failure!),
  });
  // The build, and what the server last said about it, before anything is
  // built: a build the server no longer lets run shows nothing of itself —
  // offline, and even if its state never finishes loading (GateKeeper).
  await _restoreRemote(build);
  // Session replay takes its pictures from under this widget. Only in a
  // build that records (kSessionReplay, off in every store build), for a
  // reader who said yes, where the platform records at all.
  // The phone's launch screen stays up until Flutter's first frame, and that
  // frame is the same A on the same black (LaunchMark) — but only once its
  // picture is decoded. Drawn before, it was black without the A for a
  // frame or two, on every open: the flash. So the first frame waits for
  // the picture, never longer than a moment.
  final WidgetsBinding binding = WidgetsBinding.instance..deferFirstFrame();
  runApp(
    Analytics.ready && kSessionReplay && !kIsWeb
        ? const PostHogWidget(child: AstutoApp())
        : const AstutoApp(),
  );
  await _launchMarkDecoded(binding);
  binding.allowFirstFrame();
  WidgetsBinding.instance.addPostFrameCallback((_) => _saidStarted());
}

/// Waits, at most [kLaunchMarkWait], until the A the first frame draws is
/// decoded and in the image cache, so the frame that replaces the phone's
/// launch screen is that screen exactly.
Future<void> _launchMarkDecoded(WidgetsBinding binding) async {
  final double ratio =
      binding.platformDispatcher.implicitView?.devicePixelRatio ?? 3;
  final ImageConfiguration config = ImageConfiguration(
    devicePixelRatio: ratio,
    bundle: rootBundle,
  );
  // The A's dark inside, which the first open's fan draws over it, is read
  // now too, so it never arrives a frame after the A.
  const AssetImage('assets/brand/launch-hull.png').resolve(config);
  final ImageStream stream = const AssetImage('assets/brand/launch-a.png')
      .resolve(config);
  final Completer<void> done = Completer<void>();
  final ImageStreamListener listener = ImageStreamListener(
    (_, _) {
      if (!done.isCompleted) done.complete();
    },
    onError: (_, _) {
      if (!done.isCompleted) done.complete();
    },
  );
  stream.addListener(listener);
  await done.future.timeout(kLaunchMarkWait, onTimeout: () {});
  stream.removeListener(listener);
}

/// The longest the first frame waits for the launch A's picture.
const Duration kLaunchMarkWait = Duration(milliseconds: 600);

/// Sets the build number every audience is measured by (Remote.build),
/// takes up the document the last run kept, with what the gate keeps
/// beside it, and asks the server for a newer one — not waited for: it is
/// taken up the moment it arrives. AppState restores and asks again as it
/// starts, which by then is the same document and the same question.
Future<void> _restoreRemote(Future<int> build) async {
  Remote.build = await build;
  try {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    Remote.restore(prefs);
    UpdateGate.restore(prefs);
    unawaited(Remote.refresh(prefs));
  } catch (error) {
    // A phone whose storage will not open has the document it shipped with.
    debugPrint('Astute: the remote document was not restored: $error');
  }
}

/// The first frame is on screen: how long the reader waited for it, and the
/// phone it happened on, as far as it changes what they see — the language,
/// the text size they chose, dark or light, and whether they asked for less
/// motion.
void _saidStarted() {
  final dispatcher = WidgetsBinding.instance.platformDispatcher;
  final view = dispatcher.views.isEmpty ? null : dispatcher.views.first;
  Analytics.capture('app started', {
    'ms_to_first_frame': Analytics.msSinceLaunch,
    'locale': dispatcher.locale.toLanguageTag(),
    'text_scale': (dispatcher.textScaleFactor * 100).round() / 100,
    'system_dark': dispatcher.platformBrightness == Brightness.dark,
    'reduce_motion': dispatcher.accessibilityFeatures.disableAnimations,
    'bold_text': dispatcher.accessibilityFeatures.boldText,
    'screen_width': view == null
        ? null
        : (view.physicalSize.width / view.devicePixelRatio).round(),
  });
  _stampDisplay();
}

/// The phone's settings that change what the reader sees, stamped on every
/// event: the text size as a band, and whether they asked for less motion.
/// Again whenever the app comes back, since either can be changed while it
/// is away.
void _stampDisplay() {
  final dispatcher = WidgetsBinding.instance.platformDispatcher;
  Analytics.register(
    'text_scale_bucket',
    textScaleBucket(dispatcher.textScaleFactor),
  );
  Analytics.register(
    'reduce_motion',
    dispatcher.accessibilityFeatures.disableAnimations,
  );
}

/// A text size as a band: `smaller` under the phone's default, `default`,
/// `large` up to 1.3×, `larger` up to 1.6×, and `largest` past it — where
/// a card's back has to scroll.
@visibleForTesting
String textScaleBucket(double scale) => scale < 0.95
    ? 'smaller'
    : scale <= 1.05
    ? 'default'
    : scale <= 1.3
    ? 'large'
    : scale <= 1.6
    ? 'larger'
    : 'largest';

/// On the web a list should follow the mouse the way it follows a finger.
class _DragAnywhereScrollBehavior extends MaterialScrollBehavior {
  const _DragAnywhereScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}

/// Owns the stored state, because the theme is part of it and has to be
/// known above MaterialApp — otherwise the choice could only repaint the
/// screen that made it.
class AstutoApp extends StatefulWidget {
  const AstutoApp({super.key});

  @override
  State<AstutoApp> createState() => _AstutoAppState();
}

class _AstutoAppState extends State<AstutoApp> {
  late final AppState _app = courseReader = AppState();

  /// Tells the screens which full-screen route is on top, and nothing more:
  /// every screen names itself (see ScreenView).
  final ScreenObserver _screens = ScreenObserver();

  @override
  void initState() {
    super.initState();
    // A tap on a card's source opens Go deeper, wherever the card is.
    GoDeeper.open = (context, pill) => showDeeperSheet(context, _app, pill);
    // A reminder that names the next step on the reader's path.
    nextStepOf = nextStepIn;
    // A question about a story of the news, answered by Claude.
    NewsAsk.reader = _app;
    // More or less of a story's subject, from the foot of a news page.
    NewsStoryPage.moreLess = (context, pill, more) =>
        PersonalAnswers.moreLess(_app, pill.topic, more: more, card: pill.id);
    _app.addListener(_onChanged);
    // A newer remote document redraws the whole app, as a change of state
    // does: its words, its Explore and its looks are everywhere.
    Remote.revision.addListener(_onChanged);
    // And newer courses, published with the site (CourseCatalog): wherever
    // a course is listed, it is there at once.
    CourseCatalog.revision.addListener(_onChanged);
    // A screen the server has drawn again is shown in the build's place.
    standIn = (name, page) => StandIn(app: _app, name: name, child: page);
    _app.init();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _app.removeListener(_onChanged);
    Remote.revision.removeListener(_onChanged);
    CourseCatalog.revision.removeListener(_onChanged);
    standIn = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Astute',
      // Every language the app has strings for, and the phone's own
      // choice among them. Anything the phone asks for that is not here
      // falls back to English; anything not yet translated inside a
      // language falls back to English one string at a time.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      theme: buildAstutoTheme(Brightness.light),
      darkTheme: buildAstutoTheme(Brightness.dark),
      themeMode: _app.themeMode,
      // The small player over every screen sits above the navigator, so it
      // opens the whole player through this key, and steps aside under a
      // sheet or a dialog by the routes it counts (lib/books/).
      navigatorKey: BookPlayerRoom.navigator,
      navigatorObservers: [_screens, BookPlayerRoom.routes],
      home: AstutoRoot(app: _app),
      scrollBehavior: const _DragAnywhereScrollBehavior(),
      // Above the navigator, so that nothing the app pushes is ever drawn
      // over the gate, and every screen's words are redrawn when a newer
      // document brings new ones.
      builder: (context, child) {
        DayGround.on = !context.p.isDark;
        // How fast what moves moves, for the whole app (`style.pace`).
        timeDilation = 100 / AppStyle.now.pace;
        return PhoneFrame(
          // And how everything is dressed (lib/remote/style.dart): each screen
          // has its own over this one, by its name.
          child: Dressed(
            name: 'app',
            child: RemoteWordsScope(
              child: GateKeeper(
                app: _app,
                // A book read aloud keeps a small player over every screen.
                child: BookPlayerHost(
                  app: _app,
                  // And a lesson heard keeps its own, just above the tab bar on
                  // every tab, a tap from "Now playing" (lib/courses/).
                  child: VoicePlayerHost(
                    app: _app,
                    child: child ?? const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// How wide the app stands on a screen wider than a phone's, in points: on a
/// tablet, and on the web page at a desk.
const RemoteNumber kColumnWidth = RemoteNumber(
  'column.width',
  fallback: 460,
  min: 390,
  max: 700,
);

/// Astute is a phone app served from a web page, so on anything wider than a
/// handset it sits in a centred column ([kColumnWidth]) rather than stretching
/// a card across a desktop monitor.
class PhoneFrame extends StatelessWidget {
  final Widget? child;
  const PhoneFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final content = child ?? const SizedBox.shrink();
    final double wide = kColumnWidth.value.toDouble();
    final MediaQueryData media = MediaQuery.of(context);
    if (media.size.width <= wide) return content;

    return ColoredBox(
      color: context.p.surface,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: wide),
          child: ClipRect(
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.symmetric(
                  vertical: BorderSide(color: context.p.line),
                ),
              ),
              // The column is the app's whole screen: what measures itself by
              // the screen's width measures the column's. By the tablet's, a
              // row of books ran 572 points out of an iPad's.
              child: MediaQuery(
                data: media.copyWith(size: Size(wide, media.size.height)),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Where the first-run flow lives. Everything before [_Stage.shell] runs once
/// per install; after that the app opens straight on the tab bar.
/// The onboarding is the welcome that says what the app is, then the one
/// question, the three subjects the reader loves (behind `firstRun.loves`,
/// on as built), and then the first day. Your mix, twenty bars to slide,
/// stood between the two until build 6: the owner asked why a reader who
/// says the three they love should be asked the twenty as well, and the
/// mix waits in Profile's fine-tuning (lib/screens/tune_screen.dart) for
/// whoever wants it. A reader who never touches it is dealt every subject,
/// evenly, the loves first on the first days (lib/data/first_days.dart).
///
/// Nothing stands between the last question and the first card: no offer,
/// no sign-in, no permission, and no question about usage data, which
/// waits for the end of the first day, on its shelf (lib/widgets/
/// consent_card.dart). Which parts of each subject is asked later too,
/// offered once on the shelf from the third finished day (lib/widgets/
/// parts_offer.dart): 202 genres before a single card was too many.
/// Astute+ is offered by the card after the fifth, in Profile and at the
/// features it opens, once the reader has seen what it adds to.
///
/// Behind the server's switch `trial.firstRun`, off as built, two steps
/// come between the onboarding and the day: one real card
/// ([_Stage.firstCard]), and then the offer of the free trial
/// ([_Stage.trialOffer]), the day's five after it whichever the answer.
/// Behind `trial.reverse`, off as built, the card is followed by the new
/// reader's gift instead ([_Stage.gift]): Astute+ given for two weeks,
/// nothing sold (lib/state/gift.dart).
///
/// Since 2 January 2027 the whole of it is one stage, [_Stage.start]
/// (lib/start/start_flow.dart): the welcome, its pages, the account, the
/// offer and the gift. The stages under it are the first run as it was,
/// walked again where the server turns `start.new` off.
enum _Stage {
  start,
  intro,
  personalize,
  loves,
  skips,
  skills,
  crafting,
  firstCard,
  pairs,
  mirror,
  gift,
  trialOffer,
  comeback,
  shell;

  /// Whether it is one of the first run's pages that are black whatever the
  /// reader's theme: from one of those the day comes in out of the night
  /// (`onboarding.handoverMs`). [crafting] ends on the app's own ground.
  bool get night => switch (this) {
    start ||
    personalize ||
    loves ||
    skips ||
    skills ||
    pairs ||
    mirror => true,
    _ => false,
  };

  /// What this stage is called in the funnel. The onboarding is the one part
  /// of the app worth watching screen by screen: it is the only place a
  /// reader can be lost before they have seen a single card.
  String get screen => switch (this) {
    _Stage.start => 'start',
    _Stage.intro => 'intro',
    _Stage.personalize => 'onboarding personalize',
    _Stage.loves => 'onboarding loves',
    _Stage.skips => 'onboarding skips',
    _Stage.skills => 'onboarding skills',
    _Stage.crafting => 'onboarding crafting',
    _Stage.firstCard => 'onboarding first card',
    _Stage.pairs => 'onboarding pairs',
    _Stage.mirror => 'onboarding mirror',
    _Stage.gift => 'onboarding gift',
    _Stage.trialOffer => 'onboarding trial',
    _Stage.comeback => 'comeback',
    _Stage.shell => 'today',
  };
}

class AstutoRoot extends StatefulWidget {
  final AppState app;
  const AstutoRoot({super.key, required this.app});

  @override
  State<AstutoRoot> createState() => _AstutoRootState();
}

class _AstutoRootState extends State<AstutoRoot> {
  AppState get _app => widget.app;

  /// One account for the whole app. It works signed out — this only decides
  /// whether the phone's work also lives somewhere it survives the phone.
  final Account _account = Account();

  /// Backing up is best done at the last moment anything is certain to run,
  /// which on a phone is the moment the app leaves the screen.
  AppLifecycleListener? _lifecycle;

  Push get _push => Push.instance;

  /// True while the question about notifications is being put: the app's
  /// own sheet, and the system's prompt behind it until it is answered.
  bool _askingForPush = false;

  /// Whether the question about notifications was put in this session — the
  /// app's own sheet, and the system's prompt where it led there: the
  /// store's rating prompt never follows it in the same one, two sheets in
  /// a row being one too many.
  bool _pushAskedThisSession = false;

  /// Whether the Today tab has a deck on its table: the five, or the card
  /// after them, which is the evening's offer. Told by the shell.
  bool _deckOnTable = true;

  /// Whether the tabs are the top of the stack, nothing pushed over them —
  /// no paywall, no screen a purchase ends on, no card, dialog or sheet.
  /// Read from the route, which says so again whenever it changes.
  bool _onTop = true;

  /// A trial started in this session, while the system's prompt was still
  /// unasked: the sheet is offered for it once the purchase's screens close.
  bool _trialAskDue = false;

  /// The tab in front (AstutoShell.onTab): the finished day's reminder
  /// sheet rises over Today's shelf, never over a challenge being played
  /// on Explore or anything on the profile.
  int _shellTab = 0;

  /// Whether the reader was in a trial when the app last looked, so one that
  /// starts in this session can be told from one the phone already knew.
  bool? _hadTrial;

  /// The beat between a sheet's moment arriving and the sheet rising, so
  /// what the reader just did — the shelf coming up, a paywall closing —
  /// lands first (`asks.waitMs`).
  static Duration get _askBeat => Duration(milliseconds: AppState.asksWaitMs);

  /// On a later day the finished shelf has its own line to read first
  /// ("Hold a card you like"): the reminder's sheet waits three seconds
  /// longer, so the two never arrive together (the owner, 17 December 2026).
  static Duration get _askLaterBeat => _askBeat + const Duration(seconds: 3);
  Timer? _reminderAskTimer;

  /// The tip after the first finished day, that everything is in Profile
  /// (lib/widgets/profile_tip.dart): waiting its beat, or up.
  Timer? _tipTimer;
  bool _showingTip = false;

  /// Whether this sitting saw the day still open: the tip follows the five
  /// read here, never a launch onto a day already finished.
  bool _sawDayOpen = false;
  bool get _tipWaiting =>
      _showingTip ||
      (_tipTimer?.isActive ?? false) ||
      _askingSkills ||
      (_skillsTimer?.isActive ?? false);

  /// What you want to learn, asked once at the end of a day
  /// (AppState.skillsAskDue): waiting its beat, or up.
  Timer? _skillsTimer;
  bool _askingSkills = false;

  /// Ticked to have the shell open Profile's mix, from the tip.
  final ValueNotifier<int> _openTune = ValueNotifier<int>(0);

  /// Whether a question has been put in this sitting — the reminder sheet,
  /// a system prompt, the store's rating sheet or the place sheet — and
  /// whether the place sheet was that question. A sitting ends when the app
  /// goes to the background; a system prompt only makes it inactive, so the
  /// one the reminder sheet leads to is in the same sitting as the sheet.
  /// The place sheet waits for a sitting nothing else has asked in, and
  /// nothing else asks in the sitting it did.
  bool _askedThisSitting = false;
  bool _placeAskedThisSitting = false;

  /// True while the place is being asked about: the sheet, the system's
  /// prompt behind it, and the read after.
  bool _askingForPlace = false;
  bool _askingForWidget = false;
  Timer? _widgetAskTimer;
  Timer? _placeAskTimer;

  /// True while an account is being offered after a finished day: the
  /// sheet, and Apple's or Google's own behind it.
  bool _askingForAccount = false;
  Timer? _accountAskTimer;

  /// True while Sunday's week is up, and what follows from it; and the day
  /// a level rose on, which has the evening, so the week waits for Monday.
  bool _askingForWeek = false;
  Timer? _weekAskTimer;
  String? _weekRestsOn;

  bool _askingForReview = false;

  /// True while the sheet that says a newer build is out is up, and whether
  /// it was put in this sitting: once it has been, nothing else is asked
  /// in it.
  bool _askingForUpdate = false;
  bool _updateAskedThisSitting = false;
  Timer? _updateAskTimer;

  /// Whether the update gate is closed over the app (GateKeeper): it is out
  /// of sight then, and puts no question to anybody.
  bool _gated = false;

  _Stage _stage = _Stage.intro;

  /// Whether the stage now coming in is the app after the first run's
  /// dark steps: then the night under them turns slowly into the app's own
  /// ground, and the day comes up through it, instead of a cut.
  bool _handover = false;
  bool _stageResolved = false;

  /// The cards the first run plays before its offer, while it does: one,
  /// as built (AppState.kFirstRunCards).
  List<Pill> _firstRunCards = const [];

  /// True while the first run is the one that opens on a card
  /// (`firstRun.contact`): the card, the pairs, the three loved, the
  /// mirror.
  bool _contact = false;

  /// The covers the pairs show, and the subjects tapped on them, which the
  /// three loved open lit on.
  List<Pill> _pairCards = const [];
  List<String> _guessed = const [];

  /// A home-screen widget's tap, waiting for the tabs. The splash, the
  /// first run and the come-back screen hold it; the shell takes it the
  /// moment it is built, and lands on the card it names.
  final ValueNotifier<WidgetOpen?> _widgetOpen = ValueNotifier(null);

  @override
  void initState() {
    super.initState();
    _account.watch(_app);
    // Invita un amico: before the server is asked whether a first day is
    // done, the backup goes up with it.
    Invites.instance.beforeSettle = _account.flush;
    _lifecycle = AppLifecycleListener(
      onPause: () {
        // The sitting, said once as it ends: how long the app was open this
        // time — the one number a daily habit is measured by — how it was
        // opened, how much was read in it and whether the phone kept up.
        // Every screen visit, card and shelf still open is said first, and
        // all of it before the flush that carries it.
        Analytics.capture('app paused', Session.instance.end());
        // The reader's profile, written once for the sitting rather than at
        // every card it changed on.
        if (_app.ready) Analytics.person(set: _app.readerFacts);
        Analytics.flushPerson();
        _account.flush();
        Trace.instance.flush();
        // The home screen is what the reader sees next, so the widgets
        // hear of everything since the last card: a card of today's shelf
        // read in Explore is not offered there again.
        if (_app.ready) _app.refreshHomeWidget();
        // From the late afternoon, tomorrow is fetched as the reader leaves,
        // so the morning opens on cards the phone already holds.
        unawaited(_app.askTomorrowIfDue().whenComplete(_app.keepPagesAhead));
        // The sitting is over, and the questions put in it with it — and
        // the experiments it was in, said again in the next one.
        _askedThisSitting = false;
        _placeAskedThisSitting = false;
        _updateAskedThisSitting = false;
        _updateAskTimer?.cancel();
        _openingTimer?.cancel();
        _updateAskTimer = null;
        Experiments.sittingEnded();
        _placeAskTimer?.cancel();
        _placeAskTimer = null;
        _widgetAskTimer?.cancel();
        _widgetAskTimer = null;
        _accountAskTimer?.cancel();
        _accountAskTimer = null;
        _weekAskTimer?.cancel();
        _weekAskTimer = null;
      },
      onDetach: () {
        _account.flush();
        Trace.instance.flush();
      },
      // Coming back to the foreground re-arms tomorrow's nudge with today's
      // streak in it, and quietly — no prompt ever comes from here.
      onResume: () {
        // A new sitting, and the screen in front a new visit in it; what
        // the phone may have changed while away is stamped again.
        Session.instance.begin();
        _stampDisplay();
        if (_app.ready) _app.refreshAnalytics();
        _app.refreshDailyReminder();
        _app.refreshHomeWidget();
        // A store that did not answer is asked again: the network that was
        // missing at launch is often back by now.
        unawaited(Subscription.instance.reloadOffering());
        // And the server, for whatever it now says about the app.
        if (_app.ready) unawaited(_app.refreshRemote());
        // And the morning's paper, if it is time to ask again.
        if (_app.ready) unawaited(_app.refreshNews());
        // Where the reader lives, read again once a week for a reader who
        // allowed it, and never with a prompt.
        if (_app.ready) _app.refreshPlaceIfDue();
        unawaited(_app.askTomorrowIfDue().whenComplete(_app.keepPagesAhead));
        // A night asleep in memory: the day turned while the app was away,
        // and it is dealt before a widget's tap looks for its card in it.
        unawaited(
          _app.turnDayIfDue().then((_) {
            if (mounted) _takeWidgetOpen();
          }),
        );
        _sayWidgets();
        // A new sitting can be the moment of the account's sheet or the
        // place's: a finished day still on the screen.
        _considerAccountAsk();
        _considerWeekAsk();
        _considerPlaceAsk();
        _considerWidgetAsk();
        _considerUpdateAsk();
      },
    );
    // A newer document from the server can switch a sheet on or off, or
    // suggest a newer build: each sheet is asked again whether this is its
    // moment.
    Remote.revision.addListener(_onRemoteChanged);
    // What a message opens may land after the document that names it.
    RemotePages.landed.addListener(_considerOpening);
    // A widget's tap: the one that started the app, and any that brings it
    // back, which the phone also says the moment it arrives.
    onWidgetOpened(_takeWidgetOpen);
    _takeWidgetOpen();
    _refreshPushToken();
    _startAccountAndStore();
    _app.addListener(_onAppStateChanged);
    if (_app.ready) _onAppStateChanged();
    // On the site, /app/?simulate=purchase opens the screen a purchase ends
    // on, to look at. Only the screen: nothing is unlocked, so the link is
    // safe to have in the open.
    if (kIsWeb && Uri.base.queryParameters['simulate'] == 'purchase') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          showPurchaseSuccess(context, _app, source: 'site preview');
        }
      });
    }
  }

  /// The store and the account, side by side. The store used to wait for
  /// the account — the Firebase sign-in and the backup fold behind it — so
  /// a phone whose account was slow to come up could not buy at all. Now
  /// it starts at once, under the account the phone already has if it has
  /// one, and is told who the reader is the moment the account is there:
  /// the entitlement follows them to a new phone rather than staying here.
  Future<void> _startAccountAndStore() async {
    final Subscription store = Subscription.instance
      ..addListener(_onEntitlementChanged);
    final Future<void> storeStarted = store.start(accountId: _account.uid);
    final Future<void> invites = Invites.instance.restore();
    await _account.ensureAnonymous(_app);
    if (!mounted) return;
    _identify();
    // A friend's code taken whose week waited on a first day read in an
    // earlier sitting, and whose answer never came: asked again now.
    await invites;
    if (Invites.instance.waiting && _app.inviteOn) {
      unawaited(Invites.instance.settle());
    }
    // Signed in, even anonymously, is what the counts ask of a reader.
    Tallies.instance.refresh();
    // And what a report waits for, when one was made before there was an
    // account or a signal.
    Reports.instance.flush();
    await _sayWidgets();
    await storeStarted;
    if (!mounted) return;
    await store.switchTo(_account.uid);
  }

  /// Takes the widget whose tap brought the app forward, if one did, and
  /// hands it to the tabs. Taking clears it, so whichever of launch, the
  /// return to the foreground and the phone's own word asks first has it,
  /// and the tap is followed once.
  Future<void> _takeWidgetOpen() async {
    final WidgetOpen? open = await takeWidgetOpen();
    if (open == null || !mounted) return;
    if (open.place == WidgetOpen.invite) {
      // An invitation's link: the code kept until it is used, which can be
      // after the first run, or once the server has invitations on. Never
      // measured with the code.
      Session.instance.cameFrom('link');
      Analytics.capture('app opened from link', {'invite': true});
      Invites.instance.hold(open.code);
    } else if (open.place == WidgetOpen.link) {
      // A card's link, tapped somewhere else on the phone.
      Session.instance.cameFrom('link');
      Analytics.capture('app opened from link', {
        'pill_id': ?open.card,
        'known': open.card != null && PillBank.byId(open.card!) != null,
      });
    } else {
      Session.instance.cameFrom('widget');
      Analytics.capture('app opened from widget', {
        'widget': open.from,
        'pill_id': open.card,
        'where': open.place,
      });
    }
    _widgetOpen.value = open;
  }

  static const _kWidgetsSaid = 'knowit.widgetsSaid';

  /// Which widgets the reader has placed — said when the set changes, not
  /// at every launch, and carried on every event as a count.
  Future<void> _sayWidgets() async {
    final List<String> placed = await installedHomeWidgets();
    final String summary = placed.isEmpty
        ? 'none'
        : (List.of(placed)..sort()).join(',');
    Analytics.register('widgets_placed', placed.length);
    Analytics.register('widget_on_home', placed.isNotEmpty);
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getString(_kWidgetsSaid) == summary) return;
      await prefs.setString(_kWidgetsSaid, summary);
    } catch (_) {
      return;
    }
    Analytics.capture('widgets placed', {
      'count': placed.length,
      'widgets': summary,
      'kinds': {for (final w in placed) w.split('.').first}.join(','),
    });
    Analytics.person(
      set: {'widgets_placed': placed.length, 'widgets': summary},
    );
  }

  void _onEntitlementChanged() {
    final Subscription store = Subscription.instance;
    // Until the store has answered, the app should not decide the reader has
    // nothing: a launch with no network would drop them off their own plan.
    // A reviewer's code needs no store to answer: it is already on the phone.
    // The trial goes first, so a plan that turns on with a trial is heard of
    // with the trial already known — and for the same reason it waits for
    // an answer: before one, no trial means "not asked", not "none".
    if (store.ready) {
      _app
        ..applyFreeDays(store.freeDays)
        ..applyTrial(store.trial);
    }
    if (store.ready || store.reviewAccess) _app.applyEntitlement(store.isPlus);
  }

  /// A token the system reissued is one the server can no longer reach, so
  /// it is picked up again on every launch — without asking anything.
  Future<void> _refreshPushToken() async {
    final String? token = await _push.refresh();
    if (token != null && mounted) await _app.rememberPushToken(token);
  }

  /// The one prompt iOS allows, spent at the only moment it is worth
  /// something: a day is finished, so there is a streak to protect and the
  /// reader knows what they would be agreeing to — and, on a phone, once
  /// they have chosen a time on the app's own sheet (see [_offerReminder]).
  /// Where no sheet can lead to it, it is asked for as it always was; there
  /// it shows nothing and only settles that it was asked. [onAnswer] hears
  /// whether the reader said yes the moment the system says, before the
  /// reminders are armed for it.
  Future<void> _askForPush({
    ValueChanged<bool>? onAnswer,
    bool afterSheet = false,
  }) async {
    if (_askingForPush) return;
    _askingForPush = true;
    _pushAskedThisSession = true;
    _askedThisSitting = true;
    Analytics.capture('push permission asked');
    final String? token = await _push.ask();
    if (!mounted) return;
    bool granted = _push.allowed ?? token != null;
    // No answer at all: the messaging service failed before the phone was
    // asked. The reminders are the phone's own, so it is asked directly.
    if (_push.allowed == null && token == null && _push.canAsk) {
      granted = await _app.askSystemToNotify();
      if (!mounted) return;
    }
    Analytics.capture('push permission answered', {
      'granted': granted,
      'blocked': _push.blocked,
    });
    onAnswer?.call(granted);
    // A notification centre slow to answer must not hold back what the
    // reader is told.
    final Future<void> noted = _app.notedPushAnswer(token: token);
    // Refused before, so the phone showed nothing: said, with the way to
    // its settings, never left as a button that does nothing.
    if (mounted && _push.blocked) {
      await offerNotificationSettings(context);
    } else if (mounted && granted && afterSheet) {
      // Allowed: said, or a phone that had said yes before would show
      // nothing at all.
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.nudgeOnEveryDayAt(
                clockTime(context, _app.notifyTime),
              ),
            ),
          ),
        );
    }
    await noted;
    _askingForPush = false;
    _considerProfileTip();
  }

  /// Notes that a question is being put: nothing else asks in this sitting,
  /// and the days the server keeps free between two of them
  /// (AppState.kAsksGap) start again from today.
  void _noteAsked() {
    _askedThisSitting = true;
    unawaited(_app.notedAsk());
  }

  /// Whether the app's own sheet can lead anywhere here: a phone, whose
  /// reminders can be delivered, with a system prompt behind the sheet to
  /// put. The web build has neither, and a test has no Firebase.
  bool get _canOfferReminder => remindersSupported && _push.canAsk;

  /// The app's own question about notifications: when, before the system
  /// asks whether. A time chosen is kept, and then the system's prompt is
  /// put exactly as it always was. "Not now" spends nothing, and the sheet
  /// comes back three days later (AppState.shouldAskForPush).
  ///
  /// [from] names the screen the reader raised it from, where it was not
  /// the shell's own moment: `celebration`, the first day's
  /// (lib/widgets/first_day.dart). The time the reminder will come at, once
  /// one was chosen and the system said yes; null otherwise.
  Future<String?> _offerReminder(String reason, {String? from}) async {
    if (_askingForPush) return null;
    _askingForPush = true;
    // The sheet is a question too, and the store's rating prompt never
    // follows one in the same session.
    _pushAskedThisSession = true;
    _noteAsked();
    _trialAskDue = false;
    // Where the sheet starts, and whether the reader's habit chose it: read
    // against the time answered, it says whether the habit was the right
    // guess.
    final String? habit = habitReminderTime(_app);
    Analytics.capture('push preprompt shown', {
      'reason': reason,
      'starts_on': habit ?? _app.notifyTime,
      'from_habit': habit != null,
      'from': from,
    });
    final String? at = await showNotifPrePrompt(context, _app);
    if (!mounted) return null;
    Analytics.capture('push preprompt answered', {'choice': at ?? 'not now'});
    if (at == null) {
      await _app.notedPushDeferred();
      _askingForPush = false;
      _considerProfileTip();
      return null;
    }
    // Kept quietly: the prompt is the one below, and only that one.
    await _app.setNotifyTime(at, quietly: true);
    _askingForPush = false;
    if (!mounted) return null;
    // Said as soon as the system has answered, not once the reminders are
    // armed for it: a screen waiting on the answer has nothing to wait for.
    final Completer<bool> granted = Completer<bool>();
    unawaited(
      _askForPush(
        onAnswer: granted.complete,
        afterSheet: from == null,
      ).whenComplete(() {
        if (!granted.isCompleted) granted.complete(false);
      }),
    );
    return await granted.future ? at : null;
  }

  /// Whether the celebration of the first finished day offers to remind
  /// the reader (lib/widgets/first_day.dart): exactly when this evening
  /// would have had the reminder sheet at the finished day — the system's
  /// prompt unspent, the nudge on, the sheet due (AppState.shouldAskForPush,
  /// which the first evening has as the server's experiment says), nothing
  /// else asked or being asked that keeps the sheet waiting — and never
  /// where notifications are on already: there is nothing to ask.
  bool _celebrationMayRemind() {
    if (_stage != _Stage.shell || !_canOfferReminder || _askingForPush) {
      return false;
    }
    if (_app.pushAsked || !_app.notificationsOn) return false;
    if (_app.notificationsAllowed) return false;
    if (_askingForPlace || _placeAskedThisSitting) return false;
    if (_askingForUpdate || _updateAskedThisSitting) return false;
    return _app.shouldAskForPush;
  }

  /// The reminder sheet, raised from the celebration of the first day: the
  /// shell's own road, with the moment the shell would have given it —
  /// the day done — so it is asked once and counted once.
  Future<String?> _remindFromCelebration() {
    _reminderAskTimer?.cancel();
    _reminderAskTimer = null;
    return _offerReminder('day done', from: 'celebration');
  }

  /// Why the reminder sheet would rise now — 'trial' or 'day done' — or
  /// null when this is not its moment.
  ///
  /// Never over anything: whatever is pushed over the tabs, from a paywall
  /// to the screen a purchase ends on, keeps it waiting until it closes.
  /// Never over the evening's offer either, the card after the fifth, which
  /// stays on the table until it is thrown. The shelf that comes up under
  /// it is the finished day at rest — on Astute+, which deals no such card,
  /// straight after the fifth — and that is the day's moment; so is a launch
  /// that opens on a finished day. A trial just started has its own moment:
  /// the purchase's screens closed, whatever is on the table.
  String? _reminderAskReason() {
    if (_stage != _Stage.shell || !_onTop || !_canOfferReminder) return null;
    if (_app.pushAsked || !_app.notificationsOn) return null;
    // Nothing to ask of a phone that already lets the reminders through.
    if (_app.notificationsAllowed) return null;
    // Not over the place sheet, nor in the sitting it was put in; nor over
    // the update sheet, nor in its sitting.
    if (_askingForPlace || _placeAskedThisSitting) return null;
    if (_askingForUpdate || _updateAskedThisSitting) return null;
    // A trial started in the onboarding comes before the first card: the
    // sheet then waited for nothing and rose over card one of five. Until
    // a first day is finished, the trial's sheet waits for the day's own
    // moment — the five read, nothing on the table — like the rest.
    if (_trialAskDue &&
        (_app.completedDates.isNotEmpty ||
            (_app.dayClosed && !_deckOnTable && _shellTab == 0))) {
      return 'trial';
    }
    // Not the evening the first day was celebrated: the celebration was the
    // day's moment, and asked from there or passed over, the reminder is
    // not asked twice in an evening. It comes back on a day finished later,
    // as the sheet always does (AppState.shouldAskForPush).
    // The server can have the first day the exception ([kFirstDayAskAgain]):
    // the celebration closed with the question unanswered there, it comes
    // once it has gone.
    if (_app.shouldAskForPush &&
        _app.dayClosed &&
        !_deckOnTable &&
        _shellTab == 0 &&
        (!_app.celebratedToday ||
            (_app.completedDates.length == 1 &&
                kFirstDayAskAgain.on(_app.remoteContext(_language))))) {
      return 'day done';
    }
    return null;
  }

  /// Raises the reminder sheet a beat after its moment arrives, and only if
  /// the moment is still there when the beat is over. Called whenever
  /// anything it depends on moves: the state, the table, the stack.
  void _considerReminderAsk() {
    _considerSkillsAsk();
    _considerProfileTip();
    if (!mounted || _askingForPush) return;
    if (_reminderAskReason() == null) {
      _reminderAskTimer?.cancel();
      _reminderAskTimer = null;
      return;
    }
    if (_reminderAskTimer?.isActive ?? false) return;
    final bool laterDay =
        _reminderAskReason() == 'day done' && _app.completedDates.length > 1;
    _reminderAskTimer = Timer(laterDay ? _askLaterBeat : _askBeat, () {
      _reminderAskTimer = null;
      if (!mounted || _askingForPush) return;
      final String? reason = _reminderAskReason();
      if (reason != null) _offerReminder(reason);
    });
  }

  /// Whether the evening is free for its last word: on Today, a day's five
  /// read in this sitting, finished and at rest — the celebration gone, the
  /// card after the fifth thrown — and after the reminder's sheet and the
  /// system's prompt, never over them or anything else pushed over the tabs.
  bool _lastWordFree() {
    if (!_app.ready || _stage != _Stage.shell || !_onTop) return false;
    if (!_app.dayClosed) _sawDayOpen = true;
    if (!_sawDayOpen) return false;
    if (!_app.dayClosed || _deckOnTable || _shellTab != 0) return false;
    if (_askingForPush || _askingForPlace || _askingForAccount) return false;
    if (_askingForWeek || _askingForWidget || _askingForUpdate) return false;
    if (_askingForReview) return false;
    if (_reminderAskReason() != null ||
        (_reminderAskTimer?.isActive ?? false)) {
      return false;
    }
    return true;
  }

  /// Whether to ask now what the reader wants to learn: due
  /// (AppState.skillsAskDue), in a sitting nothing else has asked in.
  bool _skillsAskDue() =>
      _lastWordFree() &&
      _app.skillsAskDue &&
      !ConsentCard.eveningTaken(_app) &&
      !_askedThisSitting &&
      !_showingTip &&
      !(_tipTimer?.isActive ?? false);

  /// Asks it a beat after its moment arrives, if it is still there: never on
  /// an evening a level rose, which is the reader's.
  void _considerSkillsAsk() {
    if (!mounted || _askingSkills) return;
    if (!_skillsAskDue()) {
      _skillsTimer?.cancel();
      _skillsTimer = null;
      return;
    }
    if (_skillsTimer?.isActive ?? false) return;
    _skillsTimer = Timer(_askBeat, () async {
      _skillsTimer = null;
      if (!mounted || !_skillsAskDue()) return;
      _askingSkills = true;
      final String? level = await LevelMemory.roseOn();
      if (!mounted || !_skillsAskDue() || level == dateKey(_app.today)) {
        _askingSkills = false;
        return;
      }
      _noteAsked();
      await _app.notedSkillsAsked();
      if (mounted) {
        await showSkillsSheet(context, _app, from: 'evening', asked: true);
      }
      _askingSkills = false;
    });
  }

  /// Whether the tip pointing at Profile is due now: once ever, the sixth
  /// day ([kProfileTipDay]; or a later one, if it never had the chance), or
  /// the next finished day for a reader who came before the tip.
  bool _profileTipDue() {
    if (!_lastWordFree() || _app.profileTipShown) return false;
    if (_app.completedDates.length < kProfileTipDay.value) return false;
    // The second finished day is where the city's question asks: the tip
    // never takes its place. Nor What you want to learn's.
    if (_app.completedDates.length == 2) return false;
    return !_app.skillsAskDue && !_app.skillsAskedToday && !_askingSkills;
  }

  /// Puts the tip a beat after its moment arrives, if it is still there.
  void _considerProfileTip() {
    if (!mounted || _showingTip) return;
    if (!_profileTipDue()) {
      _tipTimer?.cancel();
      _tipTimer = null;
      return;
    }
    if (_tipTimer?.isActive ?? false) return;
    _tipTimer = Timer(_askBeat, () async {
      _tipTimer = null;
      if (!mounted || !_profileTipDue()) return;
      _showingTip = true;
      // A tip, not a question, but the evening's last word all the same:
      // nothing else rises after it in this sitting.
      _askedThisSitting = true;
      await _app.notedProfileTip();
      Analytics.capture('profile tip shown', {
        'days_in': _app.completedDates.length,
      });
      if (!mounted) return;
      final bool open = await showProfileTip(
        context,
        // Theirs in the order they gave them: "Make it yours" over three
        // subjects nobody had named was not.
        subjects: [
          ..._app.lovedTopics,
          for (final String k in kTopicOrder)
            if (_app.pickedTopics.contains(k) && !_app.lovedTopics.contains(k))
              k,
        ],
        skills: _app.skills,
        time: _app.notifyTime,
      );
      _showingTip = false;
      Analytics.capture('profile tip answered', {
        'choice': open ? 'open' : 'later',
      });
      if (open && mounted) _openTune.value++;
    });
  }

  /// Why the place sheet would rise now — after a finished day — or null
  /// when this is not its moment (AppState.shouldAskForPlace says whether
  /// it is due at all).
  ///
  /// The same moment as the reminder sheet's — the finished day at rest,
  /// with nothing pushed over the tabs and the card after the fifth thrown —
  /// and the reminder goes first, then the account: the place sheet waits
  /// while either is due, and for a sitting in which nothing else, the
  /// system's prompts and the store's rating sheet included, has been
  /// asked. Only on a phone, where there is a place to read.
  String? _placeAskReason() {
    if (!_app.ready || _stage != _Stage.shell) return null;
    if (!_onTop || _deckOnTable || _tipWaiting) return null;
    if (_askingForPush || _askingForPlace || _askedThisSitting) return null;
    if (_askingForAccount) return null;
    if (_reminderAskReason() != null ||
        (_reminderAskTimer?.isActive ?? false)) {
      return null;
    }
    if (_accountAskReason() != null || (_accountAskTimer?.isActive ?? false)) {
      return null;
    }
    if (!_app.dayClosed || !_app.shouldAskForPlace) return null;
    if (!PlaceFinder.instance.canAsk) return null;
    return 'day done';
  }

  /// Raises the place sheet a beat after its moment arrives, as the
  /// reminder sheet rises, and only if the moment is still there then.
  void _considerPlaceAsk() {
    if (!mounted || _askingForPlace) return;
    if (_placeAskReason() == null) {
      _placeAskTimer?.cancel();
      _placeAskTimer = null;
      return;
    }
    if (_placeAskTimer?.isActive ?? false) return;
    _placeAskTimer = Timer(_askBeat, () {
      _placeAskTimer = null;
      if (!mounted || _placeAskReason() == null) return;
      _offerPlace();
    });
  }

  /// Why the widget sheet would rise now — after a finished day — or null
  /// when this is not its moment (AppState.shouldAskForWidget says whether
  /// it is due at all).
  ///
  /// The same moment as the place sheet's, and last of them all: it waits
  /// while the reminder, the account or the place is due, and
  /// for a sitting in which nothing else has been asked. Whether there is a
  /// home screen to put it on, and nothing on it yet, the phone says when
  /// it is offered (offerWidget).
  String? _widgetAskReason() {
    if (!_app.ready || _stage != _Stage.shell) return null;
    if (!_onTop || _deckOnTable || _tipWaiting) return null;
    if (_askingForPush || _askingForPlace || _askingForWidget) return null;
    if (_askingForAccount || _askedThisSitting) return null;
    if (_reminderAskReason() != null ||
        (_reminderAskTimer?.isActive ?? false)) {
      return null;
    }
    if (_accountAskReason() != null || (_accountAskTimer?.isActive ?? false)) {
      return null;
    }
    if (_placeAskReason() != null || (_placeAskTimer?.isActive ?? false)) {
      return null;
    }
    if (!_app.shouldAskForWidget) return null;
    return 'day done';
  }

  /// Raises the widget sheet a beat after its moment arrives, as the others
  /// rise, and only if the moment is still there then.
  void _considerWidgetAsk() {
    if (!mounted || _askingForWidget) return;
    if (_widgetAskReason() == null) {
      _widgetAskTimer?.cancel();
      _widgetAskTimer = null;
      return;
    }
    if (_widgetAskTimer?.isActive ?? false) return;
    _widgetAskTimer = Timer(_askBeat, () {
      _widgetAskTimer = null;
      if (!mounted || _widgetAskReason() == null) return;
      _offerWidget();
    });
  }

  Future<void> _offerWidget() async {
    if (_askingForWidget) return;
    _askingForWidget = true;
    try {
      // A phone with a widget placed, or nothing to ask, has had its turn
      // without a sheet: the sitting is still free for anything else.
      if (await offerWidget(context, _app)) _noteAsked();
    } finally {
      _askingForWidget = false;
    }
  }

  Future<void> _offerPlace() async {
    if (_askingForPlace) return;
    _askingForPlace = true;
    // Asked or not, this sitting has had its chance: a phone that turned
    // out to have nothing to give is not asked again until the next one.
    _askedThisSitting = true;
    try {
      _placeAskedThisSitting = await offerPlace(context, _app);
      if (_placeAskedThisSitting) _noteAsked();
    } finally {
      _askingForPlace = false;
    }
  }

  /// Notes a trial that starts in this session — a purchase just made, or a
  /// phone that has just heard of one — rather than one it knew at launch.
  void _noteTrialStart() {
    if (!_app.ready) return;
    final bool inTrial = _app.trial != null;
    if (_hadTrial == false && inTrial && _canOfferReminder) {
      _trialAskDue = true;
    }
    if (_app.pushAsked || !_app.notificationsOn) _trialAskDue = false;
    _hadTrial = inTrial;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Told again whenever the route stops or starts being the top of the
    // stack: a paywall pushed over the tabs, and the moment it closes. The
    // update gate closing over everything is something over them too.
    _gated = GateKeeper.closes(context);
    _onTop = !_gated && (ModalRoute.isCurrentOf(context) ?? true);
    _considerReminderAsk();
    _considerAccountAsk();
    _considerWeekAsk();
    _considerPlaceAsk();
    _considerWidgetAsk();
    _considerUpdateAsk();
  }

  /// Where a reader who has not begun is met: the new start, or the welcome
  /// it took the place of where the server says so.
  _Stage get _firstStage => _app.startOn ? _Stage.start : _Stage.intro;

  void _onAppStateChanged() {
    if (!mounted) return;
    setState(() {
      // The opening stage is decided once, the first time state is ready:
      // after that the flow drives itself and must not be reset under it.
      if (_app.ready && !_stageResolved) {
        _stageResolved = true;
        if (!_app.onboarded) {
          _stage = _firstStage;
          Analytics.capture('onboarding started');
        } else if (_app.shouldShowComeback) {
          _stage = _Stage.comeback;
          Analytics.capture('comeback shown', {
            'days_missed': _app.missedDays,
            'streak_lost': _app.streak,
          });
        } else {
          _stage = _Stage.shell;
        }
        // Which screen this is, the stage says itself (see _stageScreen).
      }
    });
    _noteTrialStart();
    if (_stage == _Stage.shell &&
        !_gated &&
        _app.shouldAskForPush &&
        !_canOfferReminder) {
      _askForPush();
    }
    _considerReminderAsk();
    if (_stage == _Stage.shell &&
        !_gated &&
        _app.shouldAskForReview &&
        !_pushAskedThisSession &&
        !_placeAskedThisSitting &&
        !_askingForWidget &&
        !_askingForPlace &&
        !_askingForAccount &&
        !_askingForUpdate &&
        !_updateAskedThisSitting &&
        !_trialAskDue) {
      _askForReview();
    }
    // Last, so that a rating sheet decided just now has this sitting; and
    // the update sheet after the rest, since a day's own questions are due
    // only at its end and a newer build waits for any moment at all.
    _considerAccountAsk();
    _considerWeekAsk();
    _considerPlaceAsk();
    _considerWidgetAsk();
    _considerUpdateAsk();
  }

  /// The store's own rating sheet, at the end of a seventh day in a row and
  /// later at thirty and a hundred days read (AppState.shouldAskForReview). Nothing of the app's is asked first:
  /// Google forbids a question before its sheet and Apple allows only its
  /// own. A moment after the day closes, so the shelf has landed first.
  Future<void> _askForReview() async {
    if (_askingForReview) return;
    _askingForReview = true;
    _noteAsked();
    await _app.notedReviewAsked();
    await Future<void>.delayed(const Duration(seconds: 2));
    // The store's sheet is the phone's own, drawn over everything: never
    // over a gate that closed in the meantime.
    if (!mounted || _gated) return;
    try {
      final InAppReview review = InAppReview.instance;
      if (!await review.isAvailable()) return;
      Analytics.capture('rating prompt requested', {
        'ask': _app.reviewAsks,
        'days_read': _app.completedDates.length,
        'streak_days': _app.liveStreak,
        'is_plus': _app.isPlus,
      });
      await review.requestReview();
    } catch (_) {
      // No store behind this build — a browser, a test: nothing to ask.
    }
  }

  @override
  void dispose() {
    _reminderAskTimer?.cancel();
    _skillsTimer?.cancel();
    _tipTimer?.cancel();
    _openTune.dispose();
    _placeAskTimer?.cancel();
    _widgetAskTimer?.cancel();
    _accountAskTimer?.cancel();
    _weekAskTimer?.cancel();
    _updateAskTimer?.cancel();
    _openingTimer?.cancel();
    Remote.revision.removeListener(_onRemoteChanged);
    RemotePages.landed.removeListener(_considerOpening);
    _app.removeListener(_onAppStateChanged);
    _lifecycle?.dispose();
    Subscription.instance.removeListener(_onEntitlementChanged);
    _account.dispose();
    onWidgetOpened(null);
    _widgetOpen.dispose();
    super.dispose();
  }

  /// How long the reader has been on the current stage of the first run.
  final Stopwatch _stageClock = Stopwatch()..start();

  void _go(_Stage stage) {
    final _Stage from = _stage;
    // The first run, step by step: which step was left for which, and how
    // long it held the reader. Where a funnel drops, this says how long
    // people stood there first.
    if (from != _Stage.shell &&
        from != _Stage.comeback &&
        // The start counts its own pages, one by one.
        from != _Stage.start &&
        from != stage) {
      Analytics.capture('onboarding step done', {
        'step': from.screen,
        'next': stage.screen,
        'ms_on_step': _stageClock.elapsedMilliseconds,
      });
    }
    _stageClock
      ..reset()
      ..start();
    setState(() {
      _handover = stage == _Stage.shell && from.night;
      _stage = stage;
    });
    // The first run's own pages, counted once on our server as the pages of
    // the few questions are (PersonalizeScreen).
    if (stage case _Stage.loves || _Stage.skips || _Stage.skills) {
      unawaited(_app.sawFirstRunPage(stage.name));
    }
    // The sheets wait for the tabs: arriving on them, each is asked whether
    // this is its moment.
    _considerReminderAsk();
    _considerAccountAsk();
    _considerWeekAsk();
    _considerPlaceAsk();
    _considerWidgetAsk();
    _considerUpdateAsk();
  }

  /// Why the account sheet would rise now — after a finished day — or null
  /// when this is not its moment (AppState.shouldOfferAccount says whether
  /// it is due at all).
  ///
  /// The finished day at rest, as for the place sheet, with nothing pushed
  /// over the tabs and the card after the fifth thrown; after the reminder
  /// sheet, which goes first, and in a sitting nothing else has asked in.
  /// Only where a sign-in can run, and only for a reader not signed in.
  String? _accountAskReason() {
    if (!_app.ready || _stage != _Stage.shell) return null;
    if (!_onTop || _deckOnTable || _tipWaiting) return null;
    if (_askingForPush || _askingForPlace || _askingForAccount) return null;
    if (_askedThisSitting) return null;
    if (_reminderAskReason() != null ||
        (_reminderAskTimer?.isActive ?? false)) {
      return null;
    }
    if (!_app.dayClosed || !_app.shouldOfferAccount) return null;
    if (!_account.canSignIn || _account.signedInForReal) return null;
    return 'day done';
  }

  /// Raises the account sheet a beat after its moment arrives, as the
  /// reminder and place sheets rise, and only if the moment is still there.
  void _considerAccountAsk() {
    if (!mounted || _askingForAccount) return;
    if (_accountAskReason() == null) {
      _accountAskTimer?.cancel();
      _accountAskTimer = null;
      return;
    }
    if (_accountAskTimer?.isActive ?? false) return;
    _accountAskTimer = Timer(_askBeat, () {
      _accountAskTimer = null;
      if (!mounted || _accountAskReason() == null) return;
      _offerAccount();
    });
  }

  /// The offer itself: once, whatever the answer.
  Future<void> _offerAccount() async {
    if (_askingForAccount) return;
    _askingForAccount = true;
    _noteAsked();
    try {
      await _app.notedAccountOffered();
      if (!mounted) return;
      final bool signedIn = await showSignInSheet(
        context,
        account: _account,
        app: _app,
        door: SignInDoor.firstDay,
      );
      if (signedIn && mounted) _say(context.l10n.signedInRecordOnAccount);
    } finally {
      _askingForAccount = false;
    }
  }

  /// Why Sunday's week would rise now, or null when this is not its moment
  /// (lib/state/your_week.dart says whether one is due at all).
  ///
  /// On Sunday the finished day at rest, as for the account's sheet, with
  /// nothing pushed over the tabs and the card after the fifth thrown; on
  /// Monday morning that, or Today before its first card is thrown, never
  /// in the middle of the five. After the reminder's sheet and the
  /// account's own, and in a sitting nothing else has asked in. (The
  /// question about usage data is no sheet: it is a card on the shelf.)
  String? _weekAskReason() {
    if (!_app.ready || _stage != _Stage.shell || !_onTop) return null;
    if (_askingForPush || _askingForPlace || _askingForAccount) return null;
    if (_askingForWidget || _askingForUpdate) return null;
    if (_askingForWeek || _askedThisSitting) return null;
    if (_weekRestsOn == dateKey(_app.today)) return null;
    if (_reminderAskReason() != null ||
        (_reminderAskTimer?.isActive ?? false)) {
      return null;
    }
    if (_accountAskReason() != null || (_accountAskTimer?.isActive ?? false)) {
      return null;
    }
    final bool atRest = _app.dayClosed ? !_deckOnTable : _app.todayIndex == 0;
    if (!atRest || yourWeekDue(_app) == null) return null;
    return _app.dayClosed ? 'day done' : 'morning';
  }

  /// Raises Sunday's week a beat after its moment arrives, as the other
  /// sheets rise, and only if the moment is still there then.
  void _considerWeekAsk() {
    if (!mounted || _askingForWeek) return;
    if (_weekAskReason() == null) {
      _weekAskTimer?.cancel();
      _weekAskTimer = null;
      return;
    }
    if (_weekAskTimer?.isActive ?? false) return;
    _weekAskTimer = Timer(_askBeat, () {
      _weekAskTimer = null;
      if (!mounted || _weekAskReason() == null) return;
      _offerWeek();
    });
  }

  /// The week itself, once for its week whatever is done with it. Not on
  /// the evening a level rose, which has that evening: then it waits for
  /// Monday morning.
  Future<void> _offerWeek() async {
    if (_askingForWeek) return;
    _askingForWeek = true;
    try {
      final String today = dateKey(_app.today);
      if (await LevelMemory.roseOn() == today) {
        _weekRestsOn = today;
        return;
      }
      if (!mounted || _askedThisSitting) return;
      final DateTime? monday = yourWeekDue(_app);
      if (monday == null) return;
      _askedThisSitting = true;
      await showYourWeek(context, app: _app, account: _account, monday: monday);
    } finally {
      _askingForWeek = false;
    }
  }

  /// The app's language, as the gate's and the switches' rules read it.
  String get _language => Localizations.localeOf(context).languageCode;

  /// The build the server suggests this phone moves to, when this is the
  /// moment to say so (UpdateGate.suggestion), or null.
  ///
  /// The build still works, so the sheet waits for a moment that costs the
  /// reader nothing: the tabs on top with nothing over them and nothing
  /// else being asked, in a sitting nothing has been asked in yet, and
  /// never in the middle of the five — before the first card is thrown, or
  /// once the day is done.
  int? _updateAskBuild() {
    if (!_app.ready || _stage != _Stage.shell || !_onTop) return null;
    if (_askingForPush || _askingForPlace || _askingForAccount) return null;
    if (_askingForUpdate || _askedThisSitting) return null;
    if (_app.todayIndex > 0 && !_app.dayClosed) return null;
    return UpdateGate.suggestion(_app.remoteContext(_language));
  }

  /// Raises the update sheet a beat after its moment arrives, as the other
  /// sheets rise, and only if the moment is still there then.
  void _considerUpdateAsk() {
    if (!mounted || _askingForUpdate) return;
    if (_updateAskBuild() == null) {
      _updateAskTimer?.cancel();
      _updateAskTimer = null;
      _considerOpening();
      return;
    }
    if (_updateAskTimer?.isActive ?? false) return;
    _updateAskTimer = Timer(_askBeat, () {
      _updateAskTimer = null;
      if (!mounted) return;
      final int? build = _updateAskBuild();
      if (build != null) _offerUpdate(build);
    });
  }

  /// The sheet itself, once for the build it names, whatever the answer;
  /// Update opens the store.
  Future<void> _offerUpdate(int build) async {
    if (_askingForUpdate) return;
    _askingForUpdate = true;
    _askedThisSitting = true;
    _updateAskedThisSitting = true;
    try {
      await UpdateGate.noteSuggested(build);
      if (!mounted) return;
      Analytics.capture('update suggested', {
        'build': Remote.build,
        'suggested_build': build,
      });
      final bool update = await showUpdateSheet(
        context,
        platform: Remote.platform,
        message: UpdateGate.message('soft', _language),
      );
      Analytics.capture('update suggestion answered', {
        'choice': update ? 'update' : 'later',
        'suggested_build': build,
      });
      if (!update) return;
      final bool opened = await openStorePage(Remote.platform);
      Analytics.capture('update store opened', {
        'from': 'sheet',
        'opened': opened,
        'build': Remote.build,
      });
    } finally {
      _askingForUpdate = false;
    }
  }

  // ── What the server wants said as the app opens ──────────────────────

  bool _opening = false;
  Timer? _openingTimer;

  /// The message for the moment the app is open and at rest (`open`,
  /// lib/remote/remote_messages.dart), or null: under the same manners as the
  /// update's window, which goes before it, and one a sitting.
  RemoteMessage? _openingDue() {
    if (!_app.ready || _stage != _Stage.shell || !_onTop) return null;
    if (_askingForPush || _askingForPlace || _askingForAccount) return null;
    if (_askingForUpdate || _askedThisSitting || _opening) return null;
    if (_app.todayIndex > 0 && !_app.dayClosed) return null;
    return messageDue(_app, 'open', _language, rises: true);
  }

  void _considerOpening() {
    if (!mounted) return;
    if (_openingDue() == null) {
      _openingTimer?.cancel();
      _openingTimer = null;
      return;
    }
    if (_openingTimer?.isActive ?? false) return;
    _openingTimer = Timer(_askBeat, () async {
      _openingTimer = null;
      if (!mounted) return;
      final RemoteMessage? message = _openingDue();
      if (message == null) return;
      _opening = true;
      _askedThisSitting = true;
      try {
        await raiseMessage(context, _app, message);
      } finally {
        _opening = false;
      }
    });
  }

  /// A newer remote document was taken up. Its switches can put a sheet
  /// on or take one off, and it can suggest a newer build: each is asked
  /// again whether this is its moment.
  void _onRemoteChanged() {
    _considerReminderAsk();
    _considerAccountAsk();
    _considerWeekAsk();
    _considerPlaceAsk();
    _considerWidgetAsk();
    _considerUpdateAsk();
  }

  /// Tells the funnel which account this phone is, without telling it who.
  ///
  /// The id is the Firebase uid: the same one the backup is keyed by, so a
  /// reader who restores onto a new phone is one person here rather than two.
  /// The email and the name they typed stay on the phone — see Analytics.
  void _identify({String? method}) {
    final String? uid = _account.uid;
    if (uid == null) return;
    Analytics.identify(
      uid,
      anonymous: !_account.signedInForReal,
      method: method,
    );
  }

  void _say(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _finishOnboarding() async {
    await _app.completeOnboarding();
    if (mounted) _go(_Stage.shell);
  }

  /// The welcome left for the first run's question — by Start reading, or
  /// by a sign-in — or, with `firstRun.loves` off, for the first day.
  Future<void> _afterIntro() async {
    await _app.passedIntro();
    if (!mounted) return;
    if (_app.contactFirst) {
      // A card in the hand before anything is asked.
      _contact = true;
      final List<Pill> cards = _app.firstRunCards;
      if (cards.isEmpty) return _toPairs();
      _firstRunCards = cards;
      _go(_Stage.firstCard);
      return;
    }
    await _askStep(null);
  }

  /// The pairs of covers, or the three loved at once when the opening has
  /// too few cards left to make two pairs of.
  void _toPairs() {
    _pairCards = _app.firstPairs();
    _go(_pairCards.length >= 4 ? _Stage.pairs : _Stage.loves);
  }

  /// The mirror answered: the reminder's time kept, when one was picked,
  /// then the gift or the offer where one is due, and the day.
  Future<void> _afterMirror(ReadWhen? when) async {
    if (when != null) {
      await PersonalAnswers.keep(
        _app,
        why: null,
        minutes: null,
        when: when,
        goal: kDefaultStreakGoal,
      );
      if (!mounted) return;
    }
    _afterFirstCard(offers: true);
  }

  /// The first run's next question after [after] (null: after the
  /// welcome), in the order the server gives and with the steps it asks
  /// (lib/remote/remote_screens.dart, OnboardingRemote) — as built, the
  /// few questions, then the three loved behind `firstRun.loves` — or the
  /// end of the questions when none is left.
  String? _nextStep(String? after) => OnboardingRemote.next(
    after,
    lovesOn: _app.lovesAsked,
    skillsOn: _app.skillsAsked,
    skipsOn: _app.skipsAsked,
  );

  Future<void> _askStep(String? after) async {
    if (!mounted) return;
    switch (_nextStep(after)) {
      case 'personalize':
        _go(_Stage.personalize);
      case 'loves':
        _go(_Stage.loves);
      case 'skips':
        _go(_Stage.skips);
      case 'skills':
        _go(_Stage.skills);
      default:
        await _endOnboardingAsked();
    }
  }

  /// The few questions that change the app answered, the first run on.
  Future<void> _afterPersonalize() async {
    if (_contact) {
      if (mounted) _go(_Stage.mirror);
      return;
    }
    await _askStep('personalize');
  }

  /// The three loved answered, picked or skipped, and the first run on.
  Future<void> _lovesAnswered(List<String> loved, {required String by}) async {
    await _app.setLoved(loved, by: by);
    if (_contact) {
      // The few questions, where the server still asks them, then the
      // mirror.
      final bool asked = (OnboardingRemote.stepsFor() ?? OnboardingRemote.steps)
          .contains('personalize');
      if (mounted) _go(asked ? _Stage.personalize : _Stage.mirror);
      return;
    }
    await _askStep('loves');
  }

  /// The onboarding's questions are over, answered or passed over. As
  /// built, the day's five come at once. With the server's switch
  /// `trial.firstRun` on, and the offer due (trialOfferDue: Astute+ not
  /// already the reader's, not put today, the store's year on sale with
  /// free days for this reader), one real card comes first, and the offer
  /// after it.
  /// The first run's end, after one more question in the looks of What to
  /// learn built on the reader's aim (B, D and E), as the developer tools
  /// try them (lib/widgets/learn_looks.dart): where the reader wants to be
  /// sharper, one aim, or Skip. Laid over the first run rather than made a
  /// step of it, so the funnel's steps are as they were.
  Future<void> _endOnboardingAsked() async {
    if (learnAsksAim) {
      await Navigator.of(context).push(
        AstuteRoute<void>(builder: (_) => AimScreen(app: _app, firstRun: true)),
      );
      if (!mounted) return;
    }
    // One line and the light round the edge while the first five are chosen
    // (lib/screens/crafting_screen.dart); 0 on the server leaves it out.
    if (CraftingScreen.on) return _go(_Stage.crafting);
    await _endOnboarding();
  }

  Future<void> _endOnboarding() async {
    // The new reader's gift, where the server has it on, stands where the
    // offer of the trial would: after the one card, or at once when the
    // opening has no card left for this reader.
    final bool gift = giftDue(_app);
    final List<Pill> cards = gift || trialOfferDue(_app)
        ? _app.firstRunCards
        : const [];
    if (cards.isEmpty) {
      // Nor where the server plays none: the offer or the gift comes at once.
      if (_app.firstDayOn || AppState.kFirstRunCards.value == 0) {
        return _afterFirstCard(offers: true);
      }
      if (gift) {
        _go(_Stage.gift);
        return;
      }
      return _finishOnboarding();
    }
    _firstRunCards = cards;
    _go(_Stage.firstCard);
  }

  /// The first run's card, thrown on: the gift, or the offer, unless it
  /// stopped being due while the card was read — Astute+ turned out to be
  /// the reader's, say — and then the day's five.
  void _afterFirstCard({bool offers = false}) {
    if (!mounted) return;
    if (_contact && !offers) return _toPairs();
    // With `trial.firstDay` the offer comes first, and the gift is for the
    // reader who said no to it, or whom the store had nothing to offer.
    if (_app.firstDayOn && trialOfferDue(_app)) {
      _go(_Stage.trialOffer);
    } else if (giftDue(_app)) {
      _go(_Stage.gift);
    } else if (trialOfferDue(_app)) {
      _go(_Stage.trialOffer);
    } else {
      _finishOnboarding();
    }
  }

  /// The offer answered: on to the day's five, by way of the gift where the
  /// reader said no and the first day has one (`trial.firstDay`). A reader
  /// whose trial has started is not given it ([giftDue]).
  void _afterOffer() {
    if (!mounted) return;
    if (_app.firstDayOn && giftDue(_app)) return _go(_Stage.gift);
    _finishOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    // The opening frame gives way to the app in a short fade, as a feed's
    // outline does to its posts: its grey card stands where the day's first
    // card lands, so the grey turns into the card rather than snapping to
    // it. The frame stays whole under the app as the app comes in over it.
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOut,
      transitionBuilder: (child, animation) =>
          child.key == const ValueKey('app-opening')
          ? child
          : FadeTransition(opacity: animation, child: child),
      child: _app.ready
          ? KeyedSubtree(
              key: const ValueKey('app-ready'),
              child: _stages(context),
            )
          : _Splash(key: const ValueKey('app-opening'), today: _app.onboarded),
    );
  }

  /// The app once its stored state has loaded: the first run's steps, or
  /// the tabs.
  Widget _stages(BuildContext context) {
    // The page's own ground under the cross-fade: a step that hands over to
    // the next — the welcome after a sign-in, say — fades through paper or
    // night, never through the bare black of an empty window.
    final Color ground = context.p.surface;
    if (_handover) {
      // From the night of the first run's steps to the app's own ground,
      // slowly: on paper, the dark gives way to the light.
      final int ms = AppState.kHandoverKnob.value;
      return TweenAnimationBuilder<Color?>(
        tween: ColorTween(begin: const Color(0xFF000000), end: ground),
        duration: Duration(milliseconds: ms),
        curve: Curves.easeInOutCubic,
        builder: (context, c, child) =>
            ColoredBox(color: c ?? ground, child: child),
        child: _stageSwitcher(),
      );
    }
    return ColoredBox(color: ground, child: _stageSwitcher());
  }

  Widget _stageSwitcher() {
    if (_handover) {
      // The steps fade out first, the day comes in after them.
      return AnimatedSwitcher(
        duration: Duration(milliseconds: AppState.kHandoverKnob.value),
        switchInCurve: const Interval(0.4, 1, curve: Curves.easeOutCubic),
        switchOutCurve: const Interval(0.55, 1, curve: Curves.easeIn),
        child: KeyedSubtree(key: ValueKey(_stage), child: _stageScreen()),
      );
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 320),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) {
        // Into the light round the edge: it opens on the night the questions
        // were asked in, so it comes up over the last of them, which stays
        // whole under it. On paper the app's own ground would otherwise be
        // seen for a moment between two black pages. The same widgets round
        // the page either way, or it would start again from nothing.
        final bool light = _stage == _Stage.crafting;
        final bool under =
            light && child.key != const ValueKey(_Stage.crafting);
        return FadeTransition(
          opacity: under ? kAlwaysCompleteAnimation : animation,
          child: SlideTransition(
            position: light
                ? const AlwaysStoppedAnimation(Offset.zero)
                : Tween(
                    begin: const Offset(0, 0.02),
                    end: Offset.zero,
                  ).animate(animation),
            child: child,
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey(_stage),
        // Each step of the first run is a screen of its own, named for the
        // funnel, and the tabs name their own three.
        // The start names its pages one by one too.
        child: _stage == _Stage.shell || _stage == _Stage.start
            ? _stageScreen()
            : ScreenView(name: _stage.screen, child: _stageScreen()),
      ),
    );
  }

  Widget _stageScreen() {
    switch (_stage) {
      // The first run, whole, and the day at the end of it.
      case _Stage.start:
        return StartFlow(
          app: _app,
          account: _account,
          onLeftWelcome: _app.passedIntro,
          onDone: _finishOnboarding,
          // Put here only where the phone can still be asked: a phone that
          // cannot hears nothing of it, and its button just goes on.
          askToNotify: _canOfferReminder
              ? () async {
                  bool yes = false;
                  await _askForPush(onAnswer: (granted) => yes = granted);
                  return yes;
                }
              : null,
        );

      // The welcome, in the look the server gives this reader or the
      // developer tools picked, read once as it opens.
      case _Stage.intro:
        // Opened from the A the phone's launch screen drew: on a first
        // open the cards fan out from behind it and the welcome comes up
        // through them (lib/widgets/launch_intro.dart).
        return LaunchIntro(
          child: IntroScreen(
            look: _app.introLook,
            onContinue: _afterIntro,
            onSignIn: (context) => showSignInSheet(
              context,
              account: _account,
              app: _app,
              door: SignInDoor.intro,
            ),
          ),
        );

      // The one question, asked in the positive, and the last step of the
      // first run: up to three subjects loved, none an answer too, and the
      // first day's cards after it. Every subject is offered: there is no
      // mix before it any more. A reader whose account came back with a
      // sign-in finds the three it had, picked. There used to be an offer
      // of Astute+ here, the paywall with "continue free" under it — one
      // more screen, and one more tap, between a new reader and the first
      // card, for a plan they had not yet seen anything of; and then Which
      // parts, two hundred genres before a single card.
      // Why, how long, when, and a days-in-a-row goal: each answer changes
      // the app (lib/state/personal_answers.dart).
      case _Stage.personalize:
        return PersonalizeScreen(
          app: _app,
          onDone: _afterPersonalize,
          after: _contact
              ? 0
              : [
                  _app.lovesAsked,
                  _app.skipsAsked,
                  _app.skillsAsked,
                ].where((on) => on).length,
        );

      case _Stage.loves:
        return LovesScreen(
          initial: _contact && _app.lovedTopics.isEmpty
              ? _guessed
              : _app.lovedTopics,
          onDone: (loved) => _lovesAnswered(loved, by: 'start reading'),
          onSkip: () => _lovesAnswered(const [], by: 'skip'),
          // Start reading only where the reading starts.
          last: _contact || _nextStep('loves') == null,
          lights: FirstRunLights.kEverywhere.on(_app.remoteHere),
          page: _contact ? 0 : OnboardingRemote.pagesFor().length,
          count: _contact
              ? 1
              : OnboardingRemote.pagesFor().length +
                    1 +
                    (_app.skipsAsked ? 1 : 0) +
                    (_app.skillsAsked ? 1 : 0),
        );

      // What the reader would rather not have: the same subjects, but those
      // just loved.
      case _Stage.skips:
        return LovesScreen(
          key: const ValueKey('skips'),
          skips: AppState.kSkipsMost.value,
          offered: {
            for (final MixSubject s in kMixSubjects)
              if (!_app.lovedTopics.contains(s.key)) s.key,
          },
          initial: _app.skippedFirst,
          onDone: (out) async {
            await _app.setSkips(out);
            await _askStep('skips');
          },
          onSkip: () async {
            await _app.setSkips(const [], by: 'skip');
            await _askStep('skips');
          },
          last: _nextStep('skips') == null,
          lights: FirstRunLights.kEverywhere.on(_app.remoteHere),
          page: OnboardingRemote.pagesFor().length + (_app.lovesAsked ? 1 : 0),
          count:
              OnboardingRemote.pagesFor().length +
              (_app.lovesAsked ? 1 : 0) +
              1 +
              (_app.skillsAsked ? 1 : 0),
        );

      // What the reader wants to get better at: the profile's own list.
      case _Stage.skills:
        return SkillsSheet.firstRun(
          app: _app,
          last: _nextStep('skills') == null,
          page:
              OnboardingRemote.pagesFor().length +
              (_app.lovesAsked ? 1 : 0) +
              (_app.skipsAsked ? 1 : 0),
          onBack: _app.skipsAsked
              ? () => _go(_Stage.skips)
              : _app.lovesAsked
              ? () => _go(_Stage.loves)
              : null,
          onDone: () => unawaited(_askStep('skills')),
        );

      // The questions over, and before the first card: a light round the
      // edge, and one line.
      case _Stage.crafting:
        return CraftingScreen(
          // The three loved, or everything they said they want to learn.
          subjects: _app.lovedTopics.isNotEmpty
              ? _app.lovedTopics
              : _app.pickedTopics.toList(),
          onDone: () => unawaited(_endOnboarding()),
        );

      // Behind `trial.firstRun`: one real card, the opening's best for this
      // reader, before anything is offered to them.
      case _Stage.firstCard:
        if (_firstRunCards.isEmpty) return const SizedBox.shrink();
        return FirstCardScreen(
          key: ValueKey('first-card-${_firstRunCards.first.id}'),
          app: _app,
          card: _firstRunCards.first,
          more: _firstRunCards.sublist(1),
          onDone: _afterFirstCard,
        );

      case _Stage.pairs:
        return FirstPairsScreen(
          cards: _pairCards,
          onDone: (picked) {
            _guessed = picked.take(kLovesMost.value).toList();
            _go(_Stage.loves);
          },
        );

      case _Stage.mirror:
        return FirstMirrorScreen(
          loved: _app.lovedTopics,
          // When was asked among the few questions, unless they were
          // passed over.
          askWhen: PersonalAnswers.current.when == null,
          onDone: _afterMirror,
          onFix: () => _go(_Stage.loves),
        );

      // Or, behind `trial.reverse`, Astute+ given for two weeks: no card,
      // nothing to cancel, and the day's five after it.
      case _Stage.gift:
        return GiftScreen(app: _app, onDone: _finishOnboarding);

      // And the free trial, said day by day at the store's own price, with
      // the way out as plain as the way in; the day's five after it.
      case _Stage.trialOffer:
        return TrialOfferScreen(app: _app, onDone: _afterOffer);

      case _Stage.comeback:
        return ComebackScreen(
          app: _app,
          onContinue: () async {
            await _app.dismissComeback();
            if (mounted) _go(_Stage.shell);
          },
        );

      case _Stage.shell:
        return AstutoShell(
          app: _app,
          account: _account,
          widgetOpen: _widgetOpen,
          // The first day's celebration asks for the reminder down the
          // shell's own road, so it is asked once on that evening.
          mayRemindOnFirstDay: _celebrationMayRemind,
          remindOnFirstDay: _remindFromCelebration,
          openTune: _openTune,
          onTab: (tab) {
            if (tab == _shellTab) return;
            _shellTab = tab;
            _considerReminderAsk();
          },
          onDeckOnTable: (onTable) {
            _deckOnTable = onTable;
            _considerReminderAsk();
            _considerAccountAsk();
            _considerWeekAsk();
            _considerPlaceAsk();
            _considerWidgetAsk();
            _considerUpdateAsk();
          },
          onSignedOut: () {
            // Back at the first screen, as a stranger: AppState.signOut has
            // already told the funnel to forget who this was, and the intro
            // says itself.
            setState(() {
              _stageResolved = true;
              _stage = _firstStage;
            });
          },
        );
    }
  }
}

/// The opening frame: the wordmark on paper, so the app never shows a bare
/// spinner while stored state loads.
class _Splash extends StatefulWidget {
  const _Splash({super.key, required this.today});

  /// Whether the reader has a Today to open on. A first open goes to the
  /// welcome, and shows nothing of a screen it will not see.
  final bool today;

  /// How long a reader coming back sees only the A the phone's launch
  /// screen drew before the outline of Today is shown under it. Most opens
  /// are ready well inside it, and go from the A to the day in one fade:
  /// the outline that once came up at once and went again a moment later
  /// was the flicker on every open.
  static const Duration patience = Duration(milliseconds: 700);

  @override
  State<_Splash> createState() => _SplashState();
}

class _SplashState extends State<_Splash> {
  /// No tab is lit yet, and none answers: the bar is the bar the app opens
  /// on, drawn before the day has come.
  static final ValueNotifier<List<double>> _unlit = ValueNotifier(const [
    1,
    0,
    0,
  ]);

  Timer? _wait;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _wait = Timer(_Splash.patience, () {
      if (mounted) setState(() => _slow = true);
    });
  }

  @override
  void dispose() {
    _wait?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // A first open: the A on black, exactly where the phone's launch
    // screen left it, until the welcome opens from it.
    if (!widget.today || !_slow) return const LaunchMark();
    // A slow start (a server slow to answer): the app's own screen before
    // its day has come, the shell, the bar and Today in grey where the
    // cards will stand, as a feed opens on the outline of its posts and
    // never on a wheel. The same frame as [_AstutoShellState.build], so
    // nothing moves when the day lands. The A melts into it.
    return Stack(
      fit: StackFit.expand,
      children: [
        Scaffold(
          backgroundColor: context.p.surface,
          extendBody: true,
          body: SafeArea(
            bottom: false,
            minimum: const EdgeInsets.only(top: 12),
            child: Builder(
              builder: (context) => Pad(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.paddingOf(context).bottom,
                ),
                child: const TodaySkeleton(),
              ),
            ),
          ),
          bottomNavigationBar: _AstutoTabBar(lit: _unlit, onChanged: (_) {}),
        ),
        IgnorePointer(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 1, end: 0),
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeInCubic,
            builder: (context, shown, mark) => shown <= 0
                ? const SizedBox.shrink()
                : Opacity(opacity: shown, child: mark),
            child: const LaunchMark(),
          ),
        ),
      ],
    );
  }
}

class AstutoShell extends StatefulWidget {
  final AppState app;
  final Account account;
  final VoidCallback onSignedOut;

  /// A home-screen widget's tap still to follow. The shell lands on the
  /// card it names and clears it.
  final ValueNotifier<WidgetOpen?>? widgetOpen;

  /// Told whenever the Today tab's table changes: a deck on it — the five,
  /// or the card after them — or the shelf.
  final ValueChanged<bool>? onDeckOnTable;

  /// Told which tab is in front whenever it changes: 0 Today, 1 Explore,
  /// 2 the profile.
  final ValueChanged<int>? onTab;

  /// Whether the celebration of the first finished day may offer the
  /// reminder, and the way it asks: the root's own, which keeps the
  /// questions of an evening in order (lib/widgets/first_day.dart).
  final bool Function()? mayRemindOnFirstDay;
  final Future<String?> Function()? remindOnFirstDay;

  /// Ticked when the tip after the first day asks for Profile's mix: the
  /// shell goes to Profile and opens Tune your mix over it.
  final Listenable? openTune;

  const AstutoShell({
    super.key,
    required this.app,
    required this.account,
    required this.onSignedOut,
    this.widgetOpen,
    this.onDeckOnTable,
    this.onTab,
    this.mayRemindOnFirstDay,
    this.remindOnFirstDay,
    this.openTune,
  });

  @override
  State<AstutoShell> createState() => _AstutoShellState();
}

class _AstutoShellState extends State<AstutoShell>
    with SingleTickerProviderStateMixin {
  /// The tab the app is on. Only ever changed once a move has settled:
  /// setting it mid-gesture would rebuild the shell — and swap the page
  /// physics — while a finger is still on the glass.
  int _tab = 0;

  /// The three tabs as pages, so a finger can slide between them.
  final PageController _pages = PageController();

  /// How lit each tab is, 0 to 1, rebuilt every frame of a move.
  ///
  /// The bar used to follow the page index, which changes once, in the
  /// middle of a move: two tabs apart that meant two 240ms animations
  /// starting one on top of the other, which is what read as a stutter.
  /// This is a number per tab instead, and nothing else on the screen
  /// rebuilds while it changes.
  final ValueNotifier<List<double>> _lit = ValueNotifier(const [1, 0, 0]);

  /// Whether a list on a tab is being scrolled down, so the bar is drawn a
  /// size smaller, as Instagram's is.
  final ValueNotifier<bool> _barSmall = ValueNotifier(false);

  /// Carries the bar across a jump the page does not animate.
  late final AnimationController _jump = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );
  int _jumpFrom = 0;
  int _jumpTo = 0;

  /// True while a card is under the finger.
  bool _cardMoving = false;

  /// True while a deck is on the Today tab — the five, or the card after
  /// them. The tabs are locked for as long as it is, because a throw and a
  /// swipe to the next tab are the same gesture and the deck must win it.
  bool _deckOnTable = true;

  /// The Explore tab keeps its state across tab changes, which is right
  /// until the finished day sends the reader to "today's best" and finds
  /// the tab still on last week's month filter.
  final GlobalKey<ExploreScreenState> _explore = GlobalKey();

  /// Opens Today out of the profile's tile (lib/widgets/tab_zoom.dart).
  final GlobalKey<TabZoomState> _zoom = GlobalKey();

  @override
  void initState() {
    super.initState();
    _pages.addListener(_followPage);
    _jump.addListener(_followJump);
    TabDoor.open = _openTab;
    // A tap that came in before the tabs existed — on the splash, through
    // the first run — is followed as soon as they do.
    widget.widgetOpen?.addListener(_followWidget);
    _followWidget();
    widget.openTune?.addListener(_openTune);
  }

  /// Where something of the server's leads to a tab: a message's button, a
  /// section, a page of ours (lib/widgets/remote_action.dart).
  void _openTab(String name) => _goTo(_tabNames.indexOf(name), by: 'remote');

  /// From the tip after the first day: Profile itself, where the tip's
  /// three things are. Profile listens to the same counter and, once the
  /// tab has arrived, brings the subjects up and lights them, the skills
  /// and the reminder in turn (lib/widgets/profile_guide.dart). Nothing is
  /// pushed over it: the tab bar stays the way back.
  void _openTune() {
    if (!mounted) return;
    _goTo(2, by: 'tip');
    _profileGuide.start();
  }

  /// Profile's guide, started by "Open Profile".
  final GuideCue _profileGuide = GuideCue();

  @override
  void didUpdateWidget(covariant AstutoShell old) {
    super.didUpdateWidget(old);
    if (old.openTune != widget.openTune) {
      old.openTune?.removeListener(_openTune);
      widget.openTune?.addListener(_openTune);
    }
    if (old.widgetOpen == widget.widgetOpen) return;
    old.widgetOpen?.removeListener(_followWidget);
    widget.widgetOpen?.addListener(_followWidget);
    _followWidget();
  }

  @override
  void dispose() {
    widget.widgetOpen?.removeListener(_followWidget);
    widget.openTune?.removeListener(_openTune);
    if (TabDoor.open == _openTab) TabDoor.open = null;
    _profileGuide.dispose();
    _pages.removeListener(_followPage);
    _pages.dispose();
    _jump.dispose();
    _lit.dispose();
    _barSmall.dispose();
    super.dispose();
  }

  /// A widget's tap is followed after the frame: the pages have to be laid
  /// out before one can be jumped to, and a card cannot be opened over a
  /// tab that is not there yet.
  void _followWidget() {
    if (widget.widgetOpen?.value == null) return;
    _afterFrame(_land);
  }

  /// Runs [then] after the next frame, and asks for that frame: a tap that
  /// comes in while the app sits still would otherwise wait for the
  /// reader's next touch to be followed.
  void _afterFrame(VoidCallback then) {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => then())
      ..ensureVisualUpdate();
  }

  /// Where a widget's tap lands: exactly on the card it showed.
  ///
  /// One of today's five still to read comes to the front of the deck on
  /// Today, wherever in the five it was. One already read opens over Today,
  /// read back, among the cards read so far: the ones still to come stay
  /// face down where they are. One of Explore's opens there, among the
  /// cards it came with. One from a day that is over opens over Today, on
  /// its own. Anything else — the streak, a card that is no more — is Today.
  void _land() {
    final ValueNotifier<WidgetOpen?>? pending = widget.widgetOpen;
    final WidgetOpen? open = pending?.value;
    if (!mounted || pending == null || open == null) return;
    if (!_pages.hasClients) {
      _afterFrame(_land);
      return;
    }
    pending.value = null;
    final AppState app = widget.app;
    final String? id = open.card;
    // Whatever was open over the tabs gives way to the card asked for.
    Navigator.of(context).popUntil((route) => route.isFirst);

    // An invitation's link: the friend's code in its sheet, ready to use,
    // while the server has invitations on; otherwise kept for when it does.
    if (open.place == WidgetOpen.invite) {
      final String? code = Invites.instance.held;
      if (code != null && inviteShown(app)) {
        showInviteCodeSheet(context, app, code: code, from: 'link');
      }
      return;
    }

    // A card's link: the card, on its own, over the tab the reader was on,
    // as a post opens from its link. One this build does not have yet (a
    // card newer than the app), or one taken out of the app, leaves the app
    // where it was.
    if (open.place == WidgetOpen.link) {
      final Pill? card = id == null || PillBank.isRetired(id)
          ? null
          : PillBank.byId(id);
      if (card == null) return;
      Navigator.of(context).push(
        AstuteRoute(
          builder: (_) => DeckViewerScreen(
            app: app,
            deck: [card],
            title: context.l10n.subjectOf(card.topic),
            initialIndex: 0,
            source: 'link',
          ),
        ),
      );
      return;
    }

    final bool shelf =
        open.place == WidgetOpen.shelf ||
        (open.place == null && id == null && open.kind == 'shelf');
    if (shelf) {
      _goTo(1, by: 'widget');
      if (id != null) _openOnShelf(id);
      return;
    }

    _goTo(0, by: 'widget');
    if (id == null) return;
    final int at = app.todaysDeck.indexWhere((p) => p.id == id);
    if (at >= app.todayIndex) {
      // Still to read: in front, wherever in the five it was.
      app.bringForward(id);
      return;
    }
    // Read already, it opens among the ones read so far, and only those. One
    // that is not today's — tapped on a widget still on the day before, or
    // on a morning the app has dealt otherwise since — opens on its own.
    final Pill? other = at >= 0 || PillBank.isRetired(id)
        ? null
        : PillBank.byId(id);
    if (at < 0 && other == null) return;
    Navigator.of(context).push(
      AstuteRoute(
        builder: (_) => DeckViewerScreen(
          app: app,
          deck: other != null
              ? [other]
              : app.todaysDeck.take(app.todayIndex).toList(),
          title: other != null
              ? context.l10n.subjectOf(other.topic)
              : context.l10n.tabToday,
          initialIndex: other != null ? 0 : at,
          countsAsRead: other != null,
          source: 'widget',
        ),
      ),
    );
  }

  /// Opens a card of today's shelf in Explore, once the tab is there.
  void _openOnShelf(String id, {int tries = 3}) {
    _afterFrame(() {
      if (!mounted) return;
      final ExploreScreenState? explore = _explore.currentState;
      if (explore != null) {
        explore.openFromWidget(id);
      } else if (tries > 0) {
        _openOnShelf(id, tries: tries - 1);
      }
    });
  }

  /// The bar follows the page while the page is moving under a finger, or
  /// animating to the tab beside it.
  void _followPage() {
    if (_jump.isAnimating || !_pages.hasClients) return;
    final double? page = _pages.page;
    if (page == null) return;
    final int lo = page.floor().clamp(0, _AstutoTabBar.tabs.length - 1);
    final int hi = page.ceil().clamp(0, _AstutoTabBar.tabs.length - 1);
    final double t = page - lo;
    _lit.value = [
      for (int i = 0; i < _AstutoTabBar.tabs.length; i++)
        i == lo && i == hi
            ? 1
            : i == lo
            ? 1 - t
            : i == hi
            ? t
            : 0,
    ];
  }

  void _followJump() {
    final double t = Curves.easeOutCubic.transform(_jump.value);
    _lit.value = [
      for (int i = 0; i < _AstutoTabBar.tabs.length; i++)
        i == _jumpFrom
            ? 1 - t
            : i == _jumpTo
            ? t
            : 0,
    ];
  }

  /// Goes to a tab from the bar, or for a widget's tap.
  ///
  /// The tab beside this one slides, because there is nothing in between to
  /// drag across. Two tabs apart, the page cuts instead: a slide would haul
  /// the middle screen over the glass on its way past, which is a screen
  /// nobody asked for. The bar carries that move on its own, and it moves
  /// from the tab you left to the tab you asked for without lighting the
  /// one between them. A widget's tap always cuts, and without the click:
  /// the app is only just on the screen, and nobody touched the bar.
  ///
  /// From the profile's Today tile, [tile] is where the tile is on the
  /// screen, and Today opens out of it ([TabZoom]) while the bar's light
  /// travels across with it: the cut read as the app jumping. With less
  /// motion asked for, a dissolve, and the light just moves.
  void _goTo(int tab, {String by = 'bar', Rect? tile}) {
    if (!mounted) return;
    // Explore's tab tapped on Explore: back up to its head, where the
    // subjects are, since the head no longer comes down mid-list.
    if (tab == _tab) {
      if (tab == 1 && by == 'bar') _explore.currentState?.toTop();
      return;
    }
    final bool fromBar = by == 'bar';
    if (fromBar) HapticFeedback.selectionClick();
    final int from = _tab;
    // Today still opening out of the profile's tile: it lands now.
    _zoom.currentState?.finish();
    _barSmall.value = false;
    setState(() => _tab = tab);
    _sayDeck();
    _noteTab(tab, by: by);
    if ((tab - from).abs() == 1 && fromBar) {
      _jump.stop();
      _pages.animateToPage(
        tab,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    final TabZoomState? zoom = _zoom.currentState;
    if (tile != null && zoom != null) {
      _jump.stop();
      if (!MediaQuery.disableAnimationsOf(context)) {
        _jumpFrom = from;
        _jumpTo = tab;
        _jump
          ..reset()
          ..animateTo(1, duration: const Duration(milliseconds: 420));
      }
      zoom.play(tile: tile, swap: () => _pages.jumpToPage(tab));
      return;
    }
    _jumpFrom = from;
    _jumpTo = tab;
    _jump
      ..reset()
      ..forward();
    _pages.jumpToPage(tab);
  }

  /// A move is over. This is the only place the tab is written down, so a
  /// drag that crosses into Today is not cut short by the page locking
  /// under the finger that is still dragging it.
  bool _settle(ScrollNotification note) {
    // A list on a tab scrolled down by the reader shrinks the bar; scrolled
    // back up, it is whole again. Sideways, a shelf or the pages, nothing.
    if (note is UserScrollNotification && note.metrics.axis == Axis.vertical) {
      if (note.direction == ScrollDirection.reverse) _barSmall.value = true;
      if (note.direction == ScrollDirection.forward) _barSmall.value = false;
    }
    // The pages themselves dragged sideways (depth 0: not a shelf inside a
    // tab): the reader is going to another tab, and the bar is whole again
    // from the first move, as a tap on it makes it (the owner).
    if (note.depth == 0 &&
        note.metrics.axis == Axis.horizontal &&
        note is ScrollStartNotification) {
      _barSmall.value = false;
    }
    if (note is! ScrollEndNotification || !_pages.hasClients) return false;
    final int page = (_pages.page ?? _tab.toDouble()).round();
    if (page != _tab) {
      _barSmall.value = false;
      setState(() => _tab = page);
      _sayDeck();
      _noteTab(page, by: 'swipe');
    }
    return false;
  }

  /// Tells the small player of a book read aloud whether Today's deck is in
  /// front, where it must not cover a card (lib/books/book_player_view.dart).
  void _sayDeck() {
    BookPlayerRoom.todayDeck.value = _tab == 0 && _deckOnTable;
    BookPlayerRoom.today.value = _tab == 0;
    widget.onTab?.call(_tab);
  }

  /// The three tabs, by the names their screens go by.
  static const List<String> _tabNames = ['today', 'explore', 'profile'];

  /// Says which of the three the reader is now on, and how they got there.
  ///
  /// The tabs are one route, so the navigator cannot tell them apart:
  /// pushing a PostHog route observer at this app would report "/" three
  /// times and call it a session. Each tab is a ScreenView instead, shown
  /// only while it is the one in front, and says `$screen` itself when the
  /// reader arrives; this says the arrival.
  void _noteTab(int tab, {required String by}) {
    if (tab < 0 || tab >= _tabNames.length) return;
    Analytics.capture('tab opened', {'tab': _tabNames[tab], 'by': by});
    // Explore's top list, read again on the way in when it is ten minutes
    // old; the call says so itself when it is not.
    if (_tabNames[tab] == 'explore') {
      Tallies.instance.refresh();
      Served.instance.explore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      TodayScreen(
        app: widget.app,
        // The first day's celebration: the reminder the root asks, and
        // Today's challenge, the first thing on Explore, the tab beside
        // this one, put back the way it opens: every subject, no search,
        // at its top.
        firstDay: FirstDayHost(
          mayRemind: () => widget.mayRemindOnFirstDay?.call() ?? false,
          remind: () =>
              widget.remindOnFirstDay?.call() ?? Future<String?>.value(),
          challenge: () {
            _goTo(1, by: 'first day');
            _explore.currentState?.showBest();
          },
        ),
        onCardMotion: (moving) {
          if (moving != _cardMoving) setState(() => _cardMoving = moving);
        },
        onDeckOnTable: (onTable) {
          if (onTable != _deckOnTable) {
            setState(() => _deckOnTable = onTable);
            _sayDeck();
          }
          widget.onDeckOnTable?.call(onTable);
        },
      ),
      ExploreScreen(
        key: _explore,
        app: widget.app,
        onToday: () => _goTo(0, by: 'explore'),
      ),
      ProfileScreen(
        app: widget.app,
        account: widget.account,
        onSignedOut: widget.onSignedOut,
        onToday: (tile) => _goTo(0, by: 'shelf', tile: tile),
        guide: _profileGuide,
      ),
    ];
    // Each tab is a screen of its own, in front only while it is the tab
    // the reader is on: the one beside it is built before it is reached,
    // and neither it nor what is on it has been seen.
    final List<Widget> tabs = [
      for (int i = 0; i < screens.length; i++)
        ScreenView(name: _tabNames[i], showing: _tab == i, child: screens[i]),
    ];

    // The status bar follows the one palette, like everything else.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value:
          (context.p.isDark
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark)
              .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        // Still, and black. The drifting light belongs to the onboarding,
        // which is a pitch and can afford atmosphere; this is the thing
        // itself, and a tool reads as well made when it holds still. The
        // cards are the only colour, which is the whole idea.
        backgroundColor: context.p.surface,
        // The body runs the whole height, under the tab bar, and each
        // screen puts the bar's height back as padding — so nothing moves,
        // and a card thrown downward is not sliced off at the top of a bar
        // that has already faded out of its way. A card is the thing on
        // this screen: nothing should be able to cover it.
        extendBody: true,
        // The status bar's room is each tab's own: Today and the profile
        // keep it, Explore gives it to its cards once its head is put away
        // (as Instagram's does), so the shell keeps none.
        body: SafeArea(
          top: false,
          bottom: false,
          // The tabs slide under the finger, the way they do in every app
          // with three of them side by side, and the bar is the other way
          // to the same place.
          //
          // Except while the day is running. Today is then a screen with
          // one thing on it, and every sideways drag belongs to the card
          // being thrown — a page that slid instead, depending on where the
          // finger landed, was the worst of both. The five are a screen you
          // finish, not one you slide off. The bar still goes anywhere; it
          // is the sliding that stops.
          //
          // No glow at the ends: there is nothing past the last tab, and
          // the Android indicator would say so in a colour of its own.
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(overscroll: false),
            child: NotificationListener<ScrollNotification>(
              onNotification: _settle,
              child: TabZoom(
                key: _zoom,
                child: PageView(
                  controller: _pages,
                  physics: _tab == 0 && _deckOnTable
                      ? const NeverScrollableScrollPhysics()
                      : null,
                  // The next tab is built before it is reached, so the first
                  // swipe does not pay for a screen being laid out
                  // mid-gesture.
                  allowImplicitScrolling: true,
                  children: [
                    // Clipped to its own page. A screen is free to paint past
                    // its edges — the shelf lets a card's glow bleed, a card
                    // being thrown goes under the tab bar — and without this
                    // the overflow lands on the tab beside it and rides there
                    // until the next repaint.
                    //
                    // The padding is the height the tab bar would have taken
                    // if it still reserved room, read back from the media
                    // query the Scaffold hands a body it has extended. The
                    // page is taller than the screen it draws; the screens
                    // are exactly where they were.
                    for (int i = 0; i < tabs.length; i++)
                      ClipRect(
                        child: _KeepAlive(
                          child: Builder(
                            // Today keeps the bar's room: its card is the
                            // whole screen and nothing may cover it. Explore
                            // and the profile scroll on under a glass bar,
                            // and pad their own foot so the last row can
                            // still be lifted clear of it.
                            builder: (context) => Pad(
                              padding: EdgeInsets.only(
                                bottom: i == 0 || !barGlass
                                    ? MediaQuery.paddingOf(context).bottom
                                    : 0,
                              ),
                              // Explore and the profile run on under the
                              // status bar and soften it themselves (the
                              // profile through UnderStatusBar): a SafeArea
                              // here would take the inset away, leaving
                              // them nothing to soften and a hard line
                              // under the time. The profile still gets the
                              // browser's 12 as its top.
                              child: i == 1
                                  ? tabs[i]
                                  : i == 2
                                  ? MediaQuery(
                                      data: MediaQuery.of(context).copyWith(
                                        padding: MediaQuery.paddingOf(context)
                                            .copyWith(
                                              top: math.max(
                                                MediaQuery.paddingOf(context)
                                                    .top,
                                                12,
                                              ),
                                            ),
                                      ),
                                      child: tabs[i],
                                    )
                                  : SafeArea(
                                      bottom: false,
                                      // A browser has no status bar to sit
                                      // under, so the page would otherwise
                                      // start hard against the top edge. On a
                                      // phone the real inset is larger and
                                      // this does nothing.
                                      minimum: const EdgeInsets.only(top: 12),
                                      child: tabs[i],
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
        ),
        // The bar steps aside while a card is being thrown. Two rows of
        // controls along the bottom edge was one too many, and a card thrown
        // downward should not be thrown at a row of buttons.
        bottomNavigationBar: _AstutoTabBar(
          hidden: _cardMoving,
          lit: _lit,
          onChanged: _goTo,
          small: _barSmall,
        ),
      ),
    );
  }
}

/// Keeps a tab alive while another is on screen.
///
/// The tabs used to sit in an IndexedStack, which builds all three and
/// keeps them. A page view lets go of a page once it has slid out of
/// reach, and a tab that forgets its search, its range or how far down it
/// was scrolled every time the reader looks away is a worse tab than the
/// one it replaced.
class _KeepAlive extends StatefulWidget {
  final Widget child;
  const _KeepAlive({required this.child});

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

/// The app's own tab bar, for the camera that photographs what floats over
/// it (tool/miniplayer_shots.dart).
@visibleForTesting
Widget debugTabBar(ValueListenable<List<double>> lit) =>
    _AstutoTabBar(lit: lit, onChanged: (_) {});

/// The tab bar, floating.
///
/// It used to be a full-width slab pinned to the bottom edge with a hairline
/// over it, and two rows of content — icon above label — which made it the
/// thickest thing on the screen after the card. A detached pill reads as
/// something laid on top of the app rather than part of its frame, and
/// putting the label beside the icon rather than under it takes a row out.
///
/// The Scaffold still reserves the height rather than letting content run
/// underneath: a bar that floats over a scrolling list has to be paid for in
/// bottom padding on every screen, and getting that wrong hides the last row
/// of something.
class _AstutoTabBar extends StatelessWidget {
  /// How lit each tab is, 0 to 1. A number rather than a selected index, so
  /// the bar can follow a finger between two tabs and cross straight from
  /// one end to the other without the middle one lighting up on the way.
  final ValueListenable<List<double>> lit;
  final ValueChanged<int> onChanged;
  final bool hidden;

  /// Whether a list is being scrolled down: the bar a size smaller.
  final ValueListenable<bool>? small;
  const _AstutoTabBar({
    required this.lit,
    required this.onChanged,
    this.hidden = false,
    this.small,
  });

  /// Icons here; the labels come from the strings, by tab.
  /// Icons here; the labels come from the strings, by tab.
  static const tabs = [
    (
      icon: Icons.wb_sunny_outlined,
      lit: Icons.wb_sunny_rounded,
      label: 'Today',
    ),
    // A compass, not a bookmark and not a lens: the middle tab stopped being
    // the reader's own shelf and became the one place with cards nobody
    // dealt them. Saved moved into the profile, where a list of your own
    // things belongs, and the tab is named for the shelf rather than for
    // the search field at the top of it.
    //
    // Drawn in outline, like the lens it replaced. Filled, it is a solid
    // disc — the heaviest thing on the bar by some way, and enough on its
    // own to make a bar whose measurements never changed look fatter.
    (icon: Icons.explore_outlined, lit: Icons.explore, label: 'Explore'),
    (
      icon: Icons.person_outline_rounded,
      lit: Icons.person_rounded,
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // Faded and lifted away rather than removed: taking it out of the tree
    // would change the page's height mid-gesture and shove the card.
    return AnimatedSlide(
      offset: hidden ? const Offset(0, 0.6) : Offset.zero,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: hidden ? 0 : 1,
        duration: const Duration(milliseconds: 180),
        child: IgnorePointer(ignoring: hidden, child: _bar(context)),
      ),
    );
  }

  /// Apple's own tab bar, on iOS 26 and later, as Instagram's is: the
  /// UIKit tab bar, so its Liquid Glass, its lens and its motion are the
  /// system's and follow iOS. Icons are drawn from Flutter, not SF Symbols,
  /// since iOS fills every tab bar symbol: outlined, and filled when lit, icons only, the
  /// lit one in the ink. Nothing of its glass is ours.
  Widget _appleBar(BuildContext context) {
    final l = context.l10n;
    return ValueListenableBuilder<List<double>>(
      valueListenable: lit,
      builder: (context, lit, _) {
        // The tab most lit is the one the bar shows: Apple's bar lights one
        // tab at a time, and moves its lens itself.
        var at = 0;
        for (var i = 1; i < lit.length; i++) {
          if (lit[i] > lit[at]) at = i;
        }
        return LiquidGlassTabBar(
          currentIndex: at,
          onTabSelected: onChanged,
          height: MiniDock.appleBarHeight,
          showLabels: true,
          selectedItemColor: context.p.ink,
          // SF Symbols, drawn by the system at the bar's own size: thin when
          // off, filled when lit, as Apple's apps are. (A Flutter IconData
          // reaches the plugin as a 64-logical-pixel PNG decoded at scale 1,
          // so with no iconSize it was laid out at 64 x 3 points — the giant
          // icons. A symbol has no such picture to mis-scale.)
          items: [
            LiquidGlassTabItem(
              label: l.tabToday,
              icon: const NativeLiquidGlassIcon.sfSymbol('sun.max'),
              selectedIcon: const NativeLiquidGlassIcon.sfSymbol(
                'sun.max.fill',
              ),
            ),
            LiquidGlassTabItem(
              label: l.tabExplore,
              icon: const NativeLiquidGlassIcon.sfSymbol('safari'),
              selectedIcon: const NativeLiquidGlassIcon.sfSymbol('safari.fill'),
            ),
            LiquidGlassTabItem(
              label: l.tabProfile,
              icon: const NativeLiquidGlassIcon.sfSymbol('person'),
              selectedIcon: const NativeLiquidGlassIcon.sfSymbol('person.fill'),
            ),
          ],
        );
      },
    );
  }

  Widget _bar(BuildContext context) {
    // Apple's own bar where the system draws its glass, set low, as iOS 26
    // sets a bar, and a size smaller while a list is scrolled down, as
    // Instagram's is. Everywhere else the solid bar it first was.
    if (!appleGlass) return _solidBar(context);
    final double foot = MediaQuery.paddingOf(context).bottom;
    final Widget bar = _appleBar(context);
    return Pad(
      padding: EdgeInsets.fromLTRB(22, 4, 22, MiniDock.appleBarFoot(foot)),
      child: small == null
          ? bar
          : ValueListenableBuilder<bool>(
              valueListenable: small!,
              builder: (context, small, child) => AnimatedScale(
                scale: small ? 0.86 : 1,
                alignment: Alignment.bottomCenter,
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                child: child,
              ),
              child: bar,
            ),
    );
  }

  /// The bar as it first was, where there is no system glass to draw it:
  /// Android, the web, an iPhone before iOS 26, and the camera that
  /// photographs the app. A solid floating bar; the lit tab a pill of the
  /// inverse colour, its name unfurling in it as the reader arrives.
  Widget _solidBar(BuildContext context) {
    return Pad(
      padding: EdgeInsets.fromLTRB(
        18,
        4,
        18,
        MiniDock.solidBarFoot(MediaQuery.of(context).padding.bottom),
      ),
      child: Container(
        height: MiniDock.solidBarHeight,
        decoration: BoxDecoration(
          color: context.p.surfaceRaised,
          // A little less round than a pill: 26 on the bar and 16 on the lit
          // tab, the pair chosen on the tab-bar sheet (107b).
          borderRadius: rounded(26),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: context.p.isDark ? 0.5 : 0.1,
              ),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        // Only the row of tabs is rebuilt as a move runs. The bar itself —
        // its ground, its ring, its shadow — is built once and held.
        child: ValueListenableBuilder<List<double>>(
          valueListenable: lit,
          builder: (context, lit, _) => Row(
            children: List.generate(tabs.length, (i) {
              final double on = lit[i].clamp(0.0, 1.0);
              final tab = tabs[i];
              final String label = switch (i) {
                0 => context.l10n.tabToday,
                1 => context.l10n.tabExplore,
                _ => context.l10n.tabProfile,
              };
              // Every tab carries its name under its icon, as the system's
              // bars do; the lit one sits in a soft pill, its icon filled.
              final Color lit2 = Color.lerp(
                context.p.inkFaint,
                context.p.ink,
                on,
              )!;
              return Expanded(
                child: Semantics(
                  key: ValueKey('tab-${tab.label}'),
                  button: true,
                  selected: on > 0.5,
                  label: label,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(i),
                    child: Pad(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 5,
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: context.p.ink.withValues(alpha: 0.09 * on),
                          borderRadius: rounded(20),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              on > 0.5 ? tab.lit : tab.icon,
                              size: 22,
                              color: lit2,
                            ),
                            const Gap(2),
                            Text(
                              label,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.body(
                                size: 12,
                                weight: on > 0.5
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: lit2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
