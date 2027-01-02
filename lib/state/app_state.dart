import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart' show Color, ThemeMode;
import 'package:flutter/foundation.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/date_symbols.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:shared_preferences/shared_preferences.dart';

import '../books/resume_kept.dart';
import '../goals/goal_progress.dart';
import '../courses/course_catalog.dart';
import '../courses/course_progress.dart';
import '../analytics.dart';
import '../data/card_pages.dart';
import '../data/card_json.dart';
import '../data/story_day.dart';
import '../data/daily.dart';
import '../data/day_rules.dart';
import '../data/first_days.dart';
import '../data/genres.dart';
import '../data/local_cards.dart';
import '../data/book_summaries.dart';
import '../data/sharpen_shelf.dart';
import '../data/books.dart';
import '../data/goals.dart';
import '../data/learn_reading.dart' show withFocusLean;
import '../data/skills.dart';
import '../data/news_paper.dart';
import '../data/pill_bank.dart';
import '../data/pills_repository.dart';
import '../data/score.dart';
import '../explore/feed_memory.dart';
import '../data/reader_profile.dart';
import '../data/topics.dart';
import '../l10n/l10n.dart';
import '../measure/card_read.dart';
import '../measure/first_steps.dart';
import '../measure/session.dart';
import '../models/pill.dart';
import '../models/place.dart';
import '../models/reminder.dart';
import '../models/trial.dart';
import '../remote/knobs.dart';
import '../remote/remote_pages.dart';
import '../remote/remote_messages.dart';
import '../remote/remote_screens.dart';
import '../remote/remote.dart';
import '../remote/remote_books.dart';
import '../remote/remote_cards.dart';
import '../remote/today_plan.dart';
import '../remote/widget_knobs.dart';
import '../data/video_cards.dart' show videoPills;
import '../sync/crowd.dart';
import '../sync/place_finder.dart';
import '../sync/reader_snapshot.dart';
import '../sync/served.dart';
import '../sync/tally.dart';
import '../sync/trace.dart';
import '../utils/home_widget.dart';
import '../utils/reminders.dart';
import '../retention/weekly_goal.dart';
import 'daily_played.dart';
import 'journey_record.dart';
import 'debug_looks.dart';
import 'ai_words.dart';
import 'music_sound.dart';
import 'personal_answers.dart';
import 'progress.dart';
import 'quick_prefs.dart';
import 'card_notes.dart';
import 'reading_log.dart';
import 'reminder_times.dart';
import 'less_more.dart';
import '../l10n/dates.dart';

/// Which paid plan the paywall has selected. Purchases are not wired up.
enum Plan { month, year }

/// How the reminder is asked about and armed. Function-typed so a test can
/// stand in for the platform, which has no notification centre.
typedef PermissionProbe = Future<bool> Function();
typedef ReminderArmer = Future<void> Function(List<Reminder> plan);
typedef HomeWidgetPusher = Future<void> Function(Map<String, Object?> data);

/// The step that is next on the path the reader follows, in their words.
typedef NextStep = ({String step, String chapter, String path});

/// Who says it: the app sets it as it starts (lib/paths/path_steps.dart,
/// nextStepIn), which knows the paths; a reminder that names the step is
/// not sent while nobody does.
NextStep? Function(AppState app, AppLocalizations l)? nextStepOf;

class AppState extends ChangeNotifier {
  AppState({
    PermissionProbe? hasPermission,
    PermissionProbe? askPermission,
    ReminderArmer? arm,
    Future<void> Function()? disarm,
    HomeWidgetPusher? pushWidget,
    DateTime Function()? clock,
  }) : _hasPermission = hasPermission ?? hasReminderPermission,
       _askPermission = askPermission ?? ensureReminderPermission,
       _arm = arm ?? armReminders,
       _disarm = disarm ?? disarmReminders,
       _pushWidget = pushWidget ?? pushHomeWidget,
       _clock = clock ?? clockForTest ?? DateTime.now;

  final PermissionProbe _hasPermission;
  final PermissionProbe _askPermission;
  final ReminderArmer _arm;
  final Future<void> Function() _disarm;
  final HomeWidgetPusher _pushWidget;

  /// What day it is where the reader is: the phone's clock, or a test's,
  /// so a Sunday or a midnight can be opened on whenever the tests run.
  final DateTime Function() _clock;

  /// The clock of an app a test or a camera starts whole, where there is no
  /// constructor to hand one to. Null in the app.
  @visibleForTesting
  static DateTime Function()? clockForTest;

  static const _kStreak = 'knowit.streak';
  static const _kBestStreak = 'knowit.bestStreak';
  static const _kSixtyBest = 'knowit.sixtyBest';
  static const _kLastCompletion = 'knowit.lastCompletionDate';
  static const _kFreezes = 'knowit.freezes';
  static const _kFrozeOn = 'knowit.frozeOn';
  static const _kFrozeDays = 'knowit.frozeDays';
  static const _kJollies = 'knowit.jollies';
  static const _kJollyDays = 'knowit.jollyDays';
  static const _kJollyWeeks = 'knowit.jollyWeeks';
  static const _kStreakTold = 'knowit.streakTold';
  static const _kCompletedDates = 'knowit.completedDates';
  static const _kSavedIds = 'knowit.savedIds';
  static const _kBookListIds = 'knowit.bookListIds';
  static const _kLikedIds = 'knowit.likedIds';
  static const _kHeldOnce = 'knowit.heldOnce';
  static const _kDislikedIds = 'knowit.dislikedIds';
  static const _kFriendCodes = 'knowit.friendCodes';
  static const _kTodayDate = 'knowit.todayDate';
  static const _kTodayIndex = 'knowit.todayIndex';
  static const _kOnboarded = 'knowit.onboarded';

  /// The day the first run last offered the free trial (see
  /// [trialOfferedOn]).
  static const _kTrialOfferedOn = 'knowit.trialOfferedOn';

  /// The days the first week's page and the first month's went up (see
  /// [firstWeekOfferedOn]).
  static const _kFirstWeekOfferedOn = 'knowit.firstWeekOfferedOn';
  static const _kFirstMonthOfferedOn = 'knowit.firstMonthOfferedOn';

  /// The new reader's gift of Astute+ (see [giftFrom]): its first day, the
  /// phone's own memory that it gave one, and the day its end was said.
  static const _kGiftFrom = 'knowit.giftFrom';
  static const _kGiftDaysKept = 'knowit.giftDays';
  static const _kGiftGiven = 'knowit.giftGiven';
  static const _kGiftEndShownOn = 'knowit.giftEndShownOn';
  static const _kTrialEndShownFor = 'knowit.trialEndShownFor';
  static const _kHeldPlus = 'knowit.heldPlus';

  /// The card after the fifth (lib/state/sixth_line.dart): the day it was
  /// last dealt after the five, and what it said on the day it last spoke.
  static const _kSixthDealtOn = 'knowit.sixthDealtOn';
  static const _kSixthSaid = 'knowit.sixthSaid';
  static const _kSixthEvening = 'knowit.sixthEvening';

  /// The day the first finished day was celebrated (see
  /// [firstDayCelebratedOn]).
  static const _kFirstDayCelebratedOn = 'knowit.firstDayCelebratedOn';

  /// Whether the tip pointing at Profile has been shown ([profileTipShown]).
  static const _kProfileTipShown = 'knowit.profileTipShown';

  /// The day What you want to learn was asked at its end ([skillsAskedOn]).
  static const _kSkillsAskedOn = 'knowit.skillsAskedOn';
  static const _kTopics = 'knowit.topics';
  static const _kTopicWeights = 'knowit.topicWeights';
  static const _kGoal = 'knowit.goal';
  static const _kGoals = 'knowit.goals';
  static const _kSkills = 'knowit.skills';
  static const _kGoalAsked = 'knowit.goalAsked';
  static const _kTopicLevels = 'knowit.topicLevels';
  static const _kGenresOff = 'knowit.genresOff';
  static const _kLoved = 'knowit.loved';
  static const _kLovesSeeded = 'knowit.lovesSeeded';
  static const _kLessHintSeen = 'knowit.lessHintSeen';
  static const _kLessSignals = 'knowit.lessSignals';
  static const _kUnderstoodOn = 'knowit.understoodOn';
  static const _kSuggestOn = 'knowit.suggestOn';
  static const _kSuggestSkip = 'knowit.suggestSkip';
  static const _kGenresMore = 'knowit.genresMore';
  static const _kPartsOffer = 'knowit.partsOffer';
  static const _kStrandsOff = 'knowit.strandsOff';
  static const _kNotifications = 'knowit.notifications';
  static const _kNotifyHour = 'knowit.notifyHour';
  static const _kPillsRead = 'knowit.pillsRead';
  static const _kComebackSeen = 'knowit.comebackSeenDate';
  static const _kName = 'knowit.name';
  static const _kPlus = 'knowit.plus';
  static const _kSeenIds = 'knowit.seenIds';
  static const _kExploreDeal = 'knowit.exploreDeal';
  static const _kFeedMemory = 'knowit.feedMemory';
  static const _kReachedIds = 'knowit.reachedIds';
  static const _kRevealedIds = 'knowit.revealedIds';
  static const _kDeckIds = 'knowit.todayDeckIds';

  /// Today's cards whole, as the server dealt them: a card the phone's own
  /// bank has not got yet still comes back after a restart.
  static const _kDeckCards = 'knowit.todayDeckCards';
  static const _kDeckHistory = 'knowit.deckHistory';
  static const _kDayStartRung = 'knowit.dayStartRung';
  static const _kDayStartScore = 'knowit.dayStartScore';
  static const _kRungDates = 'knowit.rungDates';
  static const _kReadDays = 'knowit.readDays';
  static const _kDayLog = 'knowit.dayLog';
  static const _kReadStarts = 'knowit.readStarts';
  static const _kSaidIds = 'knowit.saidIds';
  static const _kOwnIds = 'knowit.todayOwnIds';

  /// How today's cards played by hand from the server are shown, kept with
  /// the day they are for (lib/remote/today_plan.dart).
  static const _kPresents = 'knowit.todayPresents';
  static const _kAnswers = 'knowit.answersJson';
  static const _kJudgements = 'knowit.judgements';
  static const _kReadingLog = 'knowit.readingLog';
  static const _kPathsOpened = 'knowit.pathsOpened';
  static const _kJourneySeen = 'knowit.journeySeen';
  static const _kJourneySeenOn = 'knowit.journeySeenOn';
  static const _kJourneyClear = 'knowit.journeyClear';
  static const _kWeekShownFor = 'knowit.weekShownFor';
  static const _kWeekAccountShown = 'knowit.weekAccountShown';
  static const _kWeekAccountDeclined = 'knowit.weekAccountDeclined';
  static const _kNotes = 'knowit.notes';
  static const _kTasteVariant = 'knowit.exp.tasteVariant';
  static const _kReactions = 'knowit.reactions';
  static const _kPathMarks = 'knowit.pathMarks';
  static const _kSureSeed = 'knowit.exp.sureSeed';
  static const _kTheme = 'knowit.theme';
  static const _kPushAsked = 'knowit.pushAsked';
  static const _kPushDeferrals = 'knowit.pushDeferrals';
  // The day of the last "Not now", under the name it had when it was the
  // last day finished before it.
  static const _kPushDeferredAfter = 'knowit.pushDeferredAfter';
  static const _kReviewAsked = 'knowit.reviewAsked';
  static const _kReviewAsks = 'knowit.reviewAsks';
  static const _kAskedOn = 'knowit.askedOn';
  static const _kReviewAskedOn = 'knowit.reviewAskedOn';
  static const _kAccountOffered = 'knowit.accountOffered';
  static const _kWidgetAsked = 'knowit.widgetAsked';
  static const _kPushTokens = 'knowit.pushTokens';
  static const _kTrialEnds = 'knowit.trialEnds';
  static const _kTrialPrice = 'knowit.trialPrice';
  static const _kTrialWarnedFor = 'knowit.trialWarnedFor';
  static const _kTrialWarnedAt = 'knowit.trialWarnedAt';
  static const _kPlace = 'knowit.place';
  static const _kPlaceRemovedAt = 'knowit.placeRemovedAt';
  static const _kLocationPermission = 'knowit.locationPermission';
  static const _kPlaceAsks = 'knowit.placeAsks';
  static const _kPlaceDeferredAfter = 'knowit.placeDeferredAfter';
  static const _kPlaceCheckedAt = 'knowit.placeCheckedAt';

  late SharedPreferences _prefs;
  bool ready = false;

  int streak = 0;
  int bestStreak = 0;

  /// The most claims the reader has ever got right in one round of Sixty
  /// seconds on Explore, 0 before the first round. The round itself is a
  /// day's play (ExplorePlay) and starts clean every morning; the record is
  /// what outlasts it, so the game has something to beat tomorrow.
  int sixtyBest = 0;
  String? lastCompletionDate;

  /// Days the reader can miss without losing the streak. Earned by keeping
  /// one, not only bought — a protection you can only pay for is a threat.
  int freezes = 0;

  /// The day a freeze was spent, so it can be said out loud once.
  String? frozeOn;

  /// How many days the freezes spent on [frozeOn] covered: one, or up to
  /// three on Astute+.
  int frozeDays = 1;

  /// The week's goal's jollies (lib/retention/weekly_goal.dart): held now,
  /// the days they covered, and the weeks that earned one.
  int jollies = 0;
  List<String> jollyDays = [];
  List<String> jollyWeeks = [];

  /// The streaks whose moment has risen (lib/widgets/streak_moment.dart),
  /// each once on this phone.
  List<int> streakTold = [];
  List<String> completedDates = [];

  /// Saved pill ids, most recently kept first. A bookmark: the cards the
  /// reader wants to find again.
  List<String> savedIds = [];

  /// Book ids the reader put on their list to read later, newest first.
  List<String> bookListIds = [];

  /// Liked pill ids, most recently liked first. A card held down. What the
  /// reader liked is what the app deals more of, where it deals anything
  /// of its own — and a shelf of its own on the profile.
  List<String> likedIds = [];

  /// Whether the reader has ever held a card to like it: from the first
  /// heart on, the line that teaches the gesture is not said again, the
  /// heart taken back or not (owner, 20 December 2026).
  bool heldOnce = false;

  /// Cards thrown down: less of this. Quiet, and only a lean on the deal.
  List<String> dislikedIds = [];

  /// The codes of the friends the reader added while the app had friends.
  /// Nothing shows them any more; they are only kept, and carried in the
  /// backup as they were, so a reader's circle is not lost should friends
  /// come back in another shape.
  List<String> friendCodes = [];
  int todayIndex = 0;
  int pillsRead = 0;

  /// Every pill id already read, so later days open on something new.
  Set<String> seenIds = {};

  /// Cards whose answer a game showed without the reader giving one — a
  /// claim the time ran out on in Sixty seconds, two figures compared in
  /// Which is bigger. The card's answer is known now, so an answer given
  /// to it afterwards is not taken ([recordAnswer]) and the viewer opens
  /// it on its back ([isRevealed]). A card answered is never here: its
  /// answer already stands.
  Set<String> revealedIds = {};

  /// Where the reader is in each book's summary (lib/data/book_summaries.dart):
  /// the part, how far into it, the parts read or heard. A book's page and
  /// its reader listen to it.
  final SummaryShelf summaries = SummaryShelf();

  /// What each book left the reader with: checks answered, the week's
  /// exercise, the reviews that come back and the line taken away
  /// (lib/data/sharpen_shelf.dart).
  final SharpenShelf sharpen = SharpenShelf();

  /// Which of today's cards are the reader's own — chosen for them rather
  /// than dealt at random. Two of five on the free plan, and every one of
  /// them on Astute+.
  Set<String> ownIdsToday = {};

  /// Which of today's cards the reader has already answered once — the
  /// calendar can deal a card round again, and a card met before shows
  /// what was said the first time.
  Set<String> reviewIdsToday = {};

  /// What each day actually dealt, by date key, for the last few weeks.
  ///
  /// The calendar is re-dealt from the start whenever the pool grows, so
  /// asking it what last Tuesday held can get a different answer from the
  /// one last Tuesday gave. This is the one that was given.
  Map<String, List<String>> deckHistory = {};

  /// The rung the reader stood on when today was dealt, so the end of the
  /// day can say whether they climbed.
  int rungAtDayStart = 0;

  /// And what the score stood at, so the day can say what it was worth.
  int scoreAtDayStart = 0;

  /// The day each rung was first reached, by rung id — the dates on the
  /// journey. Written the moment a rung is cleared and never moved.
  Map<String, String> rungDates = {};

  /// The cards first read on each day, by date key, kept for as long as the
  /// app lives: what Your journey draws the weeks, the days and the shelves
  /// from. Cards read before the app wrote this down are in [seenIds] and
  /// not here, and the journey counts them as older than any day here.
  Map<String, List<String>> readDays = {};

  /// What each day the app was used came to, by date key — the score at the
  /// end of it, the seconds spent on its cards and the cards read in each
  /// part of it, laid out as [kLogScore] and the rest say.
  Map<String, List<int>> dayLog = {};

  /// When the reader starts reading: the minute after midnight the first
  /// card of each day was read at, by date key, for the last fortnight.
  /// What the reminder sheet starts on (see [usualReadMinute]).
  Map<String, int> readStarts = {};

  /// Cards the reader has said out loud to somebody. The one thing the app
  /// cannot check and the only one that proves the card left the phone.
  List<String> saidIds = [];

  /// Card id -> what the reader last committed to, and when it comes back.
  Map<String, Answer> answers = {};

  /// Every judgement ever made, oldest first. Calibration is a track record,
  /// so this is appended to and never rewritten.
  List<Judgement> judgements = [];

  /// The judgements made with a word on how sure the reader was: the ones
  /// calibration is read from. Some cards ask only some of the time (see
  /// [Pill.sureOdds]); their right or wrong is kept in [judgements] all the
  /// same, for the levels and the subjects.
  List<Judgement> get calibrated => [
    for (final j in judgements)
      if (j.confidence != null) j,
  ];

  /// Every read of a card, the last [ReadingLog.keep]: how long its front
  /// and its back held the reader, the turns, the hint, how it left
  /// (reading_log.dart). Kept on the phone and in the account's backup.
  List<CardReadEntry> readingLog = [];

  /// The paths the reader has opened, the latest first, each as
  /// `genre|subject|part|at` (the theme's id, the subject's key, the part
  /// from 1, seconds since the epoch): what Explore's Continue goes on
  /// with (continue_block.dart). Kept on the phone, six at most.
  List<String> pathsOpened = [];

  /// Every figure of Your journey as the reader last saw it, by its name
  /// ('score', 'skill.focus', 'held'), and the day they last looked:
  /// opened again, a figure that has moved since counts from here to where
  /// it stands (lib/widgets/count_since.dart). Written as each figure is
  /// seen, so one never scrolled to still counts from the last time it was.
  /// Kept on the phone only: what this phone showed is this phone's.
  Map<String, double> journeySeen = {};
  String? journeySeenOn;

  /// The reader's notes, by card: a few lines of their own on a card
  /// (card_notes.dart). A note taken away stays as an empty one, so that
  /// an older backup does not bring it back.
  Map<String, CardNote> notes = {};

  /// What the cards that ask ([Pill.reacts]) did for the reader, in their
  /// own word: the card's id to the [Reaction]'s key. The latest word on a
  /// card stands.
  Map<String, String> reactions = {};

  /// What the reader did on the paths (lib/paths/paths.dart), by name: a
  /// path they took up (`follow:economics`, and when), a step read to its
  /// end (`done:economics.pricing_tricks/1`), a chapter's questions and how
  /// they went (`check:economics/prices`, "4/5"), the steps they went past to
  /// answer them first (`past:economics/prices`). On the phone and in the
  /// account's backup.
  Map<String, String> pathMarks = {};

  /// How this install learns the reader's taste, for the experiment that
  /// weighs it: `implicit` reads how cards are read — a back read to its
  /// end, a card thrown on unturned — as well as what is liked and thrown
  /// down; `explicit` only what is said. Drawn once at random, and kept.
  String tasteVariant = 'explicit';

  bool onboarded = false;
  Set<String> pickedTopics = kTopicOrder.toSet();

  /// How much of each subject the reader asked for, 0..1 by topic key. Empty
  /// means they never said, and every subject is dealt evenly.
  Map<String, double> topicWeights = {};

  /// What the reader wants to get better at (lib/data/goals.dart), by key,
  /// in the order they picked: up to [kMostGoals], none until they say.
  /// The profile asks for one, where they want to see more clearly
  /// (lib/widgets/aim_picker.dart); until it is answered there, the areas
  /// of the skills picked on What to learn stand for it ([setSkills]).
  List<String> goals = const [];

  /// The first of [goals], or null.
  String? get goal => goals.isEmpty ? null : goals.first;

  /// The areas the reader aims at: their [goals], picked on the profile or
  /// read from the skills they want to learn; with none, the areas their
  /// first-run answer to why they learn stands for
  /// (PersonalAnswers.goalsOf), which never takes the place of a pick.
  /// What "Useful for" turns through, the deals lean to, and the books are
  /// recommended for.
  List<Goal> get aims {
    final List<Goal> picked = [for (final String k in goals) ?Goal.of(k)];
    return picked.isNotEmpty
        ? picked
        : PersonalAnswers.goalsOf(PersonalAnswers.current.why);
  }

  /// What the reader wants to learn (lib/data/skills.dart), by key, in the
  /// order they picked. Asked on the profile; each picks its area of life
  /// ([goals]), so the cards picked for the reader and the coach lean
  /// towards it. Told to the reader's profile in analytics too, for the
  /// people who write the cards.
  List<String> skills = const [];

  /// The areas of life the reader's skills serve, in the order they were
  /// picked, each once, [kMostGoals] at most.
  static List<String> areasOf(List<String> skills) => <String>{
    for (final String k in skills)
      if (Skill.of(k)?.area case final String area) area,
  }.take(kMostGoals).toList();

  /// Says what the reader wants to learn: the skills this build knows, each
  /// once, in the order given; their areas become the reader's goals, while
  /// the goals are still the skills' own. Once the reader has said on the
  /// profile where they want to see more clearly
  /// (lib/widgets/aim_picker.dart), that stands: the profile is the one
  /// place the goal is picked, and a skill picked after it does not move it.
  Future<void> setSkills(List<String> keys) async {
    // The goals follow the skills only while they are the skills' own: a
    // goal picked on the profile is the reader's word, and stays.
    final bool goalsFollow =
        goals.isEmpty || listEquals(goals, _keptGoals(areasOf(skills)));
    skills = List.unmodifiable(<String>{
      for (final String k in keys)
        if (Skill.of(k) case final Skill s) s.name,
    });
    await _prefs.setStringList(_kSkills, skills);
    Analytics.person(
      set: {'skills': skills.join(','), 'skills_count': skills.length},
    );
    // One list on the profile (owner, 11 December 2026): where to be
    // sharper is read from what the reader wants to learn, so Money and
    // shopping is part of Money and savings.
    if (goalsFollow) await setGoals(areasOf(skills));
  }

  /// Whether the reader has been asked what they want to get better at: on
  /// the first run, or once on Explore for a reader who came before the
  /// question did. Asked and passed over, they are not asked again; Profile
  /// still has it.
  bool goalAsked = false;

  /// What the reader says they already know of each subject: 0 curious,
  /// 1 some, 2 solid, by topic key. Only the subjects they were asked about
  /// are here; the rest count as 1.
  Map<String, int> topicLevels = {};

  /// The genres, and the strands under them, the reader turned off.
  ///
  /// Off rather than on, so that everything starts in and a reader who walks
  /// past the screen has turned nothing down — and so that a genre added in a
  /// later build reaches everybody instead of being hidden from every reader
  /// who chose before it existed.
  Set<String> genresOff = {};
  Set<String> strandsOff = {};

  /// The subjects the reader loves, in the order they picked them, at most
  /// three (kLovesMost): the first run's one question asked in the positive
  /// (lib/screens/loves_screen.dart). Their first days open on them
  /// (lib/data/first_days.dart) and their own cards lean to them after
  /// ([leanedWeights]).
  List<String> lovedTopics = const [];

  /// The swipe-down hint shown once, on the [kLessHintDay]th day.
  bool lessHintSeen = false;

  /// The cards thrown down since "we got it" last showed, oldest first.
  List<String> lessSignals = [];

  /// The day ([dateKey]) "we got it" last showed, or ''.
  String understoodOn = '';

  /// The day ([dateKey]) the weekly suggestion last showed, or ''.
  String suggestOn = '';

  /// The genres the weekly suggestion was answered "no thanks" for.
  Set<String> suggestSkip = {};

  /// The genres the reader asked more of from the weekly suggestion.
  Set<String> genresMore = {};
  bool notificationsOn = true;
  String notifyTime = kReminderDefault;

  /// Astute+ — every card of the day the reader's own, the map of what
  /// they know, and the whole archive — as the store holds it, or as the
  /// new reader's gift holds it while it lasts ([onGift]).
  bool get isPlus => _paid || onGift;

  /// Astute+ as the store last said the reader has it, or as a debug build
  /// turned it on: what was bought, or given through the store, never the
  /// gift. The paywall sells against this, so a reader in their gift can
  /// still buy.
  bool get paidPlus => _paid;
  bool _paid = false;

  // ── The new reader's gift (`trial.reverse`, lib/state/gift.dart) ──────

  /// How long a gift lasts when nothing says otherwise: two weeks, which is
  /// what every gift was before its length was the server's
  /// ([kGiftDaysKnob]) and was kept with it ([giftDays]).
  static const int kGiftDays = 14;

  /// How long a gift given from now on lasts (`trial.giftDays`); 0 gives
  /// none. Read once, as the gift is given: a reader's days never change
  /// under them.
  static const RemoteNumber kGiftDaysKnob = RemoteNumber(
    'trial.giftDays',
    fallback: kGiftDays,
    min: 0,
    max: 30,
  );

  /// The days this reader's gift was given for; null with no gift, or with
  /// one from before the length was kept.
  int? _giftDaysKept;

  /// How many days this reader's gift lasts.
  int get giftDays => _giftDaysKept ?? kGiftDays;

  /// The first day of the gift, as a date key; null for a reader who never
  /// had one. The reader's, so it travels in the backup and a new phone
  /// keeps the days a first one gave, no more.
  String? giftFrom;

  /// Whether this phone ever gave a gift: kept through a sign-out, so
  /// signing out and starting again is not a second one.
  bool giftGiven = false;

  /// The day the gift's end was said (GiftEndScreen), as a date key; null
  /// until it has been.
  String? giftEndShownOn;

  /// The first day after the gift, when the free plan is back.
  DateTime? get giftEndsOn {
    final DateTime? from = _dateOf(giftFrom);
    return from == null
        ? null
        : DateTime(from.year, from.month, from.day + giftDays);
  }

  /// The gift's last day.
  DateTime? get giftLastDay {
    final DateTime? ends = giftEndsOn;
    return ends == null ? null : DateTime(ends.year, ends.month, ends.day - 1);
  }

  /// Whether the gift covers [day]: one of its days.
  bool giftCovers(DateTime day) {
    final DateTime? ends = giftEndsOn;
    if (ends == null) return false;
    final String key = dateKey(day);
    return key.compareTo(giftFrom!) >= 0 && key.compareTo(dateKey(ends)) < 0;
  }

  /// Whether the gift covers today. Taken back by nothing once given, the
  /// server's switch included: a gift that ends early is not a gift.
  bool get onGift => giftFrom != null && giftCovers(today);

  /// Astute+ on [day], as the morning will deal it: the plan, or the gift
  /// on its days.
  bool plusOn(DateTime day) => _paid || giftCovers(day);

  /// The gift's last days, in which one quiet line says it is ending: two,
  /// the thirteenth and the fourteenth.
  static const int kGiftNoticeDays = 2;

  /// The days left of the gift, today included, in its last two, for a
  /// reader who has not bought Astute+ since; null on every other day.
  int? get giftDaysLeft {
    final DateTime? ends = giftEndsOn;
    if (_paid || ends == null || !onGift) return null;
    final int left = daysBetween(today, ends);
    return left <= kGiftNoticeDays ? left : null;
  }

  /// The store's free days as it last told them (Subscription.freeDays),
  /// running or over; null before it has answered, and for a reader with
  /// none.
  FreeDays? storeDays;

  /// Hears of them: whoever draws by them is told when they change.
  void applyFreeDays(FreeDays? next) {
    if (next == storeDays) return;
    storeDays = next;
    notifyListeners();
  }

  /// The last day of what the reader has for free: the gift's, or the
  /// store's free days'. Null with neither, and once they are over.
  DateTime? get freeUntil {
    if (!_paid) return onGift ? giftLastDay : null;
    final DateTime? ends = storeDays?.ends;
    return ends == null || !ends.isAfter(_clock())
        ? null
        : DateTime(ends.year, ends.month, ends.day);
  }

  /// The days left to it, today included.
  int? get freeLeft {
    final DateTime? until = freeUntil;
    return until == null ? null : math.max(1, daysBetween(today, until) + 1);
  }

  /// Whether the store ever said, on this phone, that Astute+ was theirs.
  bool _heldPlus = false;

  /// The end of the store's free days last said on a page of its own
  /// (GiftEndScreen, `trial`), as a date key; null until one has been.
  String? trialEndShownFor;

  /// Whether [day]'s nudge carries the note that the gift ends in two
  /// days: the thirteenth, while it is still a gift.
  bool _giftNoteOn(DateTime day) {
    final DateTime? ends = giftEndsOn;
    return !_paid &&
        ends != null &&
        giftCovers(day) &&
        daysBetween(day, ends) == kGiftNoticeDays;
  }

  String name = 'You';
  Plan plan = Plan.year;

  /// Light, dark, or whatever the phone is set to. One choice for the whole
  /// app — it does not change from screen to screen.
  ThemeMode themeMode = ThemeMode.dark;

  /// Whether the reader has been asked about notifications. iOS gives one
  /// prompt and no second chance, so this is asked once and remembered.
  bool pushAsked = false;

  /// How many times the app's own question about reminders, the sheet that
  /// comes before the system's prompt, was answered "Not now". It comes back
  /// [kPushAskGapDays] days later, until [kPushDeferralsAllowed] of them.
  int pushDeferrals = 0;

  /// The day the reader last said "Not now", as a date key, so the sheet
  /// waits for a day finished [kPushAskGapDays] after it.
  String? pushDeferredOn;

  /// The free trial the reader is in, as the store last described it, while
  /// it is set to charge; null otherwise. See [FreeTrial].
  FreeTrial? trial;

  /// The trial the warning before its charge was last armed for, and when
  /// that warning was set to land, so a warning whose moment has come is not
  /// given a second time.
  DateTime? _trialWarnedFor;
  DateTime? _trialWarnedAt;

  /// How many times the store's rating prompt has been asked for: three at
  /// the most, the budget Apple keeps for a year whatever an app asks — at
  /// a week in a row, then at [kReviewLaterDays] days read in all, each at
  /// least [kReviewGapDays] after the last. Only readers who keep coming
  /// back are asked again, months apart: those are the stars an app at its
  /// launch is short of, and the system shows nothing to a reader it
  /// judges asked enough.
  int reviewAsks = 0;

  /// The day the prompt was last asked for, `yyyy-mm-dd`.
  String? reviewAskedOn;

  /// Whether the prompt has been asked for, ever.
  bool get reviewAsked => reviewAsks > 0;

  /// Whether the sheet that offers an account after the first finished day
  /// has been put. Once: Profile keeps the row for anyone who wants it later.
  bool accountOffered = false;

  /// Whether the sheet that shows how to put Astute on the home screen has
  /// been put. Once, and only to a reader with no widget placed
  /// (lib/widgets/widget_ask.dart).
  bool widgetAsked = false;

  /// Every address the account can be reached at, this phone's included.
  /// Kept whole rather than reduced to this device, so backing up does not
  /// quietly unsubscribe the reader's other phone.
  List<String> pushTokens = [];

  /// Where the reader lives, as much of it as Astute keeps (see [Place]):
  /// read on the phone with their consent, backed up with the account, and
  /// what both dealers read to give them cards about it. Null until they
  /// say yes, and again once they remove it. See docs/PLACES.md.
  Place? place;

  /// When the reader last removed their place, so that a backup holding an
  /// older one cannot bring it back when two phones' records are merged.
  DateTime? placeRemovedAt;

  /// The reader's word on their location, as the app last heard it:
  /// [kLocationNotAsked], [kLocationGranted], [kLocationDenied] — the
  /// system's prompt was answered no, or the permission was taken back in
  /// the phone's settings — or [kLocationOff], the place removed in Profile.
  String locationPermission = kLocationNotAsked;

  /// How many times the app's own sheet about the place has been put to the
  /// reader, from wherever it was opened.
  int placeAsks = 0;

  /// The last day the reader had finished when they last said "Not now" to
  /// that sheet, so it asks again only after a day finished since.
  String? placeDeferredAfter;

  /// When the phone was last asked where the reader is, whatever it said:
  /// the weekly read waits a week from here.
  DateTime? placeCheckedAt;

  late DateTime today;
  List<Pill> get todaysDeck => _todaysDeck!;
  set todaysDeck(List<Pill> cards) => _todaysDeck = cards;
  List<Pill>? _todaysDeck;

  /// Whether a day has been dealt or restored yet: [todaysDeck] is not
  /// there to be read before.
  bool get _dealt => _todaysDeck != null;

  bool get todayCompleted => todayIndex >= todaysDeck.length;

  /// How the cards of today's deck that the server played by hand are
  /// shown, by id (the `today` part, lib/remote/today_plan.dart): empty on
  /// a day nobody played, which is most of them.
  Map<String, TodayPresent> plannedToday = const {};

  /// Whether today's deck was played by hand from the server.
  bool plannedDay = false;

  /// How each of today's cards is shown: under a cover that opens it on
  /// the whole screen, or, missing here, as a card. A day nobody played by
  /// hand shows a story as a story and a film as a film, as it always did.
  Map<String, TodayPresent> get presentsToday =>
      presentsOf(todaysDeck, plannedToday, isStory: isStoryCard);

  /// Plays the day just dealt as the remote document says, when it says
  /// anything of [today] for this reader: its cards, their order and how
  /// each is shown. A card it names that this build has not got, or that
  /// is not for this reader (about a place they do not live in), gives its
  /// slot to the next card of their own deal.
  void _playTodayByHand() {
    plannedToday = const {};
    plannedDay = false;
    final TodayPlan? plan;
    try {
      plan = TodayPlan.of(Remote.config, today, _here, subjects: pickedTopics);
    } catch (_) {
      // Whatever the server said, the reader's own day stands.
      return;
    }
    if (plan == null) return;
    final String language = _strings.localeName;
    final PlannedDay day = plan.apply(todaysDeck, (id) {
      Pill? p = PillBank.byId(id);
      if (p == null) {
        for (final Pill v in videoPills(language)) {
          if (v.id == id) p = v;
        }
      }
      if (p == null || !reachesReader(p, place)) return null;
      return p;
    });
    if (day.cards.isEmpty) return;
    todaysDeck = day.cards;
    plannedToday = day.presents;
    plannedDay = true;
    final Set<String> ids = {for (final Pill p in day.cards) p.id};
    ownIdsToday = ownIdsToday.intersection(ids);
  }

  /// Keeps how today's cards are shown with the day, so a restart shows
  /// them the same way whatever the server says meanwhile.
  Future<void> _keepPresents() => _prefs.setString(
    _kPresents,
    jsonEncode({
      'day': dateKey(today),
      'planned': plannedDay,
      'presents': {
        for (final MapEntry<String, TodayPresent> e in plannedToday.entries)
          e.key: e.value.toJson(),
      },
    }),
  );

  /// Today's presents back from the phone; nothing for another day's.
  void _restorePresents() {
    plannedToday = const {};
    plannedDay = false;
    final Object? kept = _decodeJson(_prefs.getString(_kPresents));
    if (kept is! Map || kept['day'] != dateKey(today)) return;
    final Object? presents = kept['presents'];
    plannedDay = kept['planned'] == true;
    if (presents is! Map) return;
    final Set<String> ids = {for (final Pill p in todaysDeck) p.id};
    plannedToday = {
      for (final MapEntry<Object?, Object?> e in presents.entries)
        if (ids.contains(e.key))
          if (TodayPresent.fromJson(e.value, cardId: '${e.key}')
              case final TodayPresent how)
            '${e.key}': how,
    };
  }

  /// True once today's five have been finished, whether or not a second set
  /// was dealt after them.
  bool get dayClosed => lastCompletionDate == dateKey(today);

  /// Which day this is, counted along the streak. A streak counts finished
  /// days, so the day being read is one past it: the sixth day kept is
  /// "Day 6" from the moment it opens, not only once it is done.
  int get dayNumber => liveStreak + (dayClosed ? 0 : 1);

  /// How many of today's cards the reader liked.
  int get likedToday => todaysDeck.where((p) => likedIds.contains(p.id)).length;

  /// Initials for the profile avatar.
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return 'KW';
    if (parts.length == 1) {
      final w = parts.first;
      return (w.length >= 2 ? w.substring(0, 2) : w).toUpperCase();
    }
    return (parts.first[0] + parts.elementAt(1)[0]).toUpperCase();
  }

  Future<void> init() async {
    // Who is reading, for the switches of the crowd on the cards.
    CardCrowd.instance.reader = () => _here;
    // Its writes are never waited for: what the reader does is on every
    // screen the moment they do it.
    _prefs = QuickPrefs(await SharedPreferences.getInstance());
    // What the start shows while the rest is read and the day dealt: Today
    // in grey to a reader who has a Today, and nothing to a first open,
    // which goes to the welcome.
    onboarded = _prefs.getBool(_kOnboarded) ?? false;
    // And in the reader's own light or dark from the first frame: read with
    // the rest, a reader in light saw the opening drawn dark and then
    // switched, a flash on every open.
    themeMode = _decodeTheme(_prefs.getString(_kTheme));
    notifyListeners();
    // The newest bank the last run downloaded, before a card is dealt from
    // the one built in. Adopting later, mid-day, would re-deal the table.
    PillBank.restore(_prefs);
    NewsPaper.restore(_prefs);
    // And the remote document: what the server last said about the app,
    // before anything reads a part of it.
    Remote.restore(_prefs);
    // The cards the server published, laid over the bank before a card is
    // dealt (lib/remote/remote_cards.dart).
    RemoteCards.restore(_prefs);
    // And its books: new covers, books changed or hidden, and the books it
    // added, whole once on the phone (lib/remote/remote_books.dart).
    RemoteBooks.restore(_prefs, who: () => _here);
    // And whatever reads a screen's part with no reader at hand
    // (lib/remote/remote_screens.dart, lib/remote/remote_messages.dart).
    Remote.who = () => _here;
    MessageLog.restore(_prefs);
    RemotePages.restore(_prefs);
    RemotePages.watch();
    summaries.restore(_prefs);
    ResumeKept.restore(_prefs);
    sharpen.restore(_prefs);
    today = _clock();

    // Stored state is read defensively. A value written by an older build,
    // or corrupted on disk, must not leave the app stuck on the splash: it
    // is better to start fresh than never to start.
    try {
      await _restore();
    } catch (error, stack) {
      debugPrint('Astute: could not restore stored state, starting fresh');
      debugPrintStack(stackTrace: stack, label: '$error');
      await _resumeOrDeal();
    }
    try {
      await _noteInstalled();
    } catch (_) {
      installedOn = dateKey(today);
    }
    // The first run's steps, counted with nothing that says whose: a first
    // open on a phone new to the app, or the return the day after it.
    await FirstSteps.instance.load(_prefs);
    unawaited(_noteOpened());

    ready = true;
    notifyListeners();
    // Not awaited: the splash must not wait on the notification centre, and
    // this never prompts — it only re-arms what is already permitted.
    unawaited(refreshDailyReminder());
    unawaited(refreshHomeWidget());
    // Nor on the phone's location, which is read again here only for a
    // reader who allowed it, and at most once a week.
    unawaited(refreshPlaceIfDue());
    // Nor on the bank: whatever it downloads is for tomorrow's start.
    unawaited(PillBank.refresh(_prefs));
    // Nor on the morning's paper, which is on Explore the moment it arrives.
    unawaited(refreshNews());
    // Nor on the server's word about the app, taken up when it arrives.
    unawaited(Remote.refresh(_prefs));
    // Nor on the courses: the ones the last run downloaded, then the
    // site's newest, each taken up the moment it is in hand.
    unawaited(CourseCatalog.restore().then((_) => CourseCatalog.refresh()));
  }

  /// Asks the server for a newer remote document (lib/remote/remote.dart),
  /// and the site for newer courses (lib/courses/course_catalog.dart): at
  /// every return to the app, never more than twice a minute.
  Future<bool> refreshRemote() {
    unawaited(CourseCatalog.refresh());
    return Remote.refresh(_prefs);
  }

  /// Says what the reader wants to get better at, or, with null, that they
  /// will say again.
  Future<void> setGoal(String? key) => setGoals([?key]);

  /// Says what the reader wants to get better at: the goals this build
  /// knows, each once, [kMostGoals] at most, in the order given.
  Future<void> setGoals(List<String> keys) async {
    goals = _keptGoals(keys);
    await _prefs.setStringList(_kGoals, goals);
    await _prefs.remove(_kGoal);
    await markGoalAsked();
  }

  static List<String> _keptGoals(List<String> keys) => List.unmodifiable(
    <String>{
      for (final String k in keys)
        if (Goal.of(k) case final Goal g) g.key,
    }.take(kMostGoals),
  );

  /// Notes that the reader was asked what they want to get better at,
  /// whatever they answered.
  Future<void> markGoalAsked() async {
    goalAsked = true;
    await _prefs.setBool(_kGoalAsked, true);
    notifyListeners();
  }

  /// Asks for the morning's paper (lib/data/news_paper.dart), at most every
  /// two hours, and shows a new one the moment it arrives.
  Future<bool> refreshNews() async {
    final bool changed = await NewsPaper.refresh(_prefs);
    if (changed) notifyListeners();
    return changed;
  }

  /// Who is looking, for the audience of whatever the remote document
  /// aims at somebody: a shelf, a look, a switch.
  RemoteContext remoteContext(String language) => RemoteContext(
    platform: Remote.platform,
    build: Remote.build,
    language: language,
    plus: isPlus,
    daysSinceInstall: daysSinceInstall,
    now: _clock(),
    trial: onGift || (trial != null && !trial!.endsAt.isBefore(_clock())),
    gift: onGift && !_paid,
    freeLeft: freeLeft,
    lapsed: !isPlus && (giftFrom != null || _heldPlus),
    doneToday: dayClosed,
    doneDays: completedDates.length,
    streak: liveStreak,
    read: seenIds.length,
  );

  /// The day turned while the app stayed in memory: it is dealt as a launch
  /// would deal it — a freeze spent on a day missed, a lapsed streak said,
  /// five new cards — and the reminder and the widgets hear of it. Asked at
  /// every return to the app; false when the day has not turned, or turning
  /// it would take a reader's evening from under them.
  Future<bool> turnDayIfDue() async {
    if (!ready || _turningDay) return false;
    final DateTime now = _clock();
    if (dateKey(now) == dateKey(today)) return false;
    // A day begun and not finished, picked up again in the small hours, is
    // still the evening's: the reader finishes the day they started, and it
    // counts for that day. The first return after three deals the new one.
    if (!todayCompleted &&
        todayIndex > 0 &&
        now.hour < 3 &&
        daysBetween(today, now) == 1) {
      return false;
    }
    _turningDay = true;
    try {
      today = now;
      await _spendFreezeIfMissed();
      await _sayStreakBroken();
      await _startNewDay();
    } finally {
      _turningDay = false;
    }
    // A night asleep in memory can be the night after the first open.
    unawaited(_noteOpened());
    notifyListeners();
    unawaited(refreshDailyReminder());
    unawaited(refreshHomeWidget());
    return true;
  }

  bool _turningDay = false;

  /// After a restore that failed part-way: the cards already read and the
  /// day already begun are kept whatever else could not be read. Dealing
  /// afresh with nothing remembered re-dealt the same five on every open
  /// whose stored state tripped the restore.
  Future<void> _resumeOrDeal() async {
    try {
      seenIds = (_prefs.getStringList(_kSeenIds) ?? []).toSet();
    } catch (_) {}
    try {
      final List<String> ids = _prefs.getStringList(_kDeckIds) ?? [];
      if (_prefs.getString(_kTodayDate) == dateKey(today) && ids.isNotEmpty) {
        final List<Pill> cards = _storedCards(ids);
        if (cards.isNotEmpty) {
          todaysDeck = cards;
          todayIndex = (_prefs.getInt(_kTodayIndex) ?? 0).clamp(
            0,
            cards.length,
          );
          return;
        }
      }
    } catch (_) {}
    await _startNewDay();
  }

  Future<void> _restore() async {
    streak = _prefs.getInt(_kStreak) ?? 0;
    bestStreak = _prefs.getInt(_kBestStreak) ?? 0;
    sixtyBest = _prefs.getInt(_kSixtyBest) ?? 0;
    lastCompletionDate = _prefs.getString(_kLastCompletion);
    freezes = _prefs.getInt(_kFreezes) ?? _firstFreeze;
    frozeOn = _prefs.getString(_kFrozeOn);
    frozeDays = _prefs.getInt(_kFrozeDays) ?? 1;
    jollies = _prefs.getInt(_kJollies) ?? 0;
    jollyDays = _prefs.getStringList(_kJollyDays) ?? [];
    jollyWeeks = _prefs.getStringList(_kJollyWeeks) ?? [];
    streakTold = [
      for (final String n in _prefs.getStringList(_kStreakTold) ?? const [])
        ?int.tryParse(n),
    ];
    completedDates = _prefs.getStringList(_kCompletedDates) ?? [];
    savedIds = _prefs.getStringList(_kSavedIds) ?? [];
    bookListIds = _prefs.getStringList(_kBookListIds) ?? [];
    likedIds = _prefs.getStringList(_kLikedIds) ?? [];
    heldOnce = (_prefs.getBool(_kHeldOnce) ?? false) || likedIds.isNotEmpty;
    dislikedIds = _prefs.getStringList(_kDislikedIds) ?? [];
    friendCodes = _prefs.getStringList(_kFriendCodes) ?? [];
    pillsRead = _prefs.getInt(_kPillsRead) ?? 0;

    onboarded = _prefs.getBool(_kOnboarded) ?? false;
    trialOfferedOn = _prefs.getString(_kTrialOfferedOn);
    firstWeekOfferedOn = _prefs.getString(_kFirstWeekOfferedOn);
    firstMonthOfferedOn = _prefs.getString(_kFirstMonthOfferedOn);
    giftFrom = _dateOf(_prefs.getString(_kGiftFrom)) == null
        ? null
        : _prefs.getString(_kGiftFrom);
    _giftDaysKept = giftFrom == null ? null : _prefs.getInt(_kGiftDaysKept);
    giftGiven = (_prefs.getBool(_kGiftGiven) ?? false) || giftFrom != null;
    giftEndShownOn = _prefs.getString(_kGiftEndShownOn);
    trialEndShownFor = _prefs.getString(_kTrialEndShownFor);
    sixthDealtOn = _prefs.getString(_kSixthDealtOn);
    sixthSaid = _prefs.getString(_kSixthSaid);
    _sixthEveningKept = _prefs.getString(_kSixthEvening);
    firstDayCelebratedOn = _prefs.getString(_kFirstDayCelebratedOn);
    profileTipShown = _prefs.getBool(_kProfileTipShown) ?? false;
    skillsAskedOn = _prefs.getString(_kSkillsAskedOn);
    // A reader not yet through the first run is new, and opens on the cards
    // chosen for a first impression; one who was through it before this
    // was kept is dealt as they always were.
    final bool? opening = _prefs.getBool(_kFirstDays);
    firstDays = opening ?? !onboarded;
    if (opening == null) await _prefs.setBool(_kFirstDays, firstDays);
    topicWeights = _decodeWeights(_prefs.getString(_kTopicWeights));
    // One goal was all a build before kept, under a key of its own.
    goals = _keptGoals(
      _prefs.getStringList(_kGoals) ?? [?_prefs.getString(_kGoal)],
    );
    goalAsked = goals.isNotEmpty || (_prefs.getBool(_kGoalAsked) ?? false);
    skills = List.unmodifiable(<String>{
      for (final String k in _prefs.getStringList(_kSkills) ?? const [])
        if (Skill.of(k) case final Skill s) s.name,
    });
    // Skills picked on a build where they changed nothing pick their areas
    // now, unless the reader already said what they want.
    if (goals.isEmpty) goals = _keptGoals(areasOf(skills));
    topicLevels = _decodeLevels(_prefs.getString(_kTopicLevels));
    genresOff = (_prefs.getStringList(_kGenresOff) ?? []).toSet();
    lovedTopics = _keptLoves(_prefs.getStringList(_kLoved) ?? const []);
    lessHintSeen = _prefs.getBool(_kLessHintSeen) ?? false;
    lessSignals = _prefs.getStringList(_kLessSignals) ?? [];
    understoodOn = _prefs.getString(_kUnderstoodOn) ?? '';
    suggestOn = _prefs.getString(_kSuggestOn) ?? '';
    suggestSkip = (_prefs.getStringList(_kSuggestSkip) ?? []).toSet();
    genresMore = (_prefs.getStringList(_kGenresMore) ?? []).toSet();
    partsOffer = _prefs.getString(_kPartsOffer);
    strandsOff = (_prefs.getStringList(_kStrandsOff) ?? []).toSet();
    final storedTopics = _prefs.getStringList(_kTopics);
    if (storedTopics != null && storedTopics.isNotEmpty) {
      pickedTopics = storedTopics.toSet();
    }
    // Loves picked on a build that leaned to them at deal time become
    // weights on the wheel once, where the reader can see and move them.
    if (!(_prefs.getBool(_kLovesSeeded) ?? false)) {
      await _seedLoves(lovedTopics);
    }
    notificationsOn = _prefs.getBool(_kNotifications) ?? true;
    notifyTime = _prefs.getString(_kNotifyHour) ?? kReminderDefault;
    name = _prefs.getString(_kName) ?? 'You';
    _paid = _prefs.getBool(_kPlus) ?? false;
    _heldPlus = _paid || (_prefs.getBool(_kHeldPlus) ?? false);
    Trace.instance.plus = isPlus;
    themeMode = _decodeTheme(_prefs.getString(_kTheme));
    MusicSound.load(_prefs);
    AiWords.load(_prefs);
    DebugLooks.load(_prefs);
    seenIds = (_prefs.getStringList(_kSeenIds) ?? []).toSet();
    revealedIds = (_prefs.getStringList(_kRevealedIds) ?? []).toSet();
    ownIdsToday = (_prefs.getStringList(_kOwnIds) ?? []).toSet();
    answers = _decodeAnswers(_prefs.getString(_kAnswers));
    pushAsked = _prefs.getBool(_kPushAsked) ?? false;
    pushDeferrals = _prefs.getInt(_kPushDeferrals) ?? 0;
    pushDeferredOn = _prefs.getString(_kPushDeferredAfter);
    // A build that kept only whether it had asked counted one ask.
    reviewAsks =
        _prefs.getInt(_kReviewAsks) ??
        ((_prefs.getBool(_kReviewAsked) ?? false) ? 1 : 0);
    reviewAskedOn = _prefs.getString(_kReviewAskedOn);
    _askedOn = _prefs.getString(_kAskedOn);
    accountOffered = _prefs.getBool(_kAccountOffered) ?? false;
    widgetAsked = _prefs.getBool(_kWidgetAsked) ?? false;
    pushTokens = _prefs.getStringList(_kPushTokens) ?? [];
    place = Place.fromJson(_decodeJson(_prefs.getString(_kPlace)));
    placeRemovedAt = _instantOf(_prefs.getString(_kPlaceRemovedAt));
    locationPermission = _locationWord(_prefs.getString(_kLocationPermission));
    placeAsks = _prefs.getInt(_kPlaceAsks) ?? 0;
    placeDeferredAfter = _prefs.getString(_kPlaceDeferredAfter);
    placeCheckedAt = _instantOf(_prefs.getString(_kPlaceCheckedAt));
    final DateTime? trialEnds = _instantOf(_prefs.getString(_kTrialEnds));
    trial = trialEnds == null
        ? null
        : FreeTrial(endsAt: trialEnds, price: _prefs.getString(_kTrialPrice));
    _trialWarnedFor = _instantOf(_prefs.getString(_kTrialWarnedFor));
    _trialWarnedAt = _instantOf(_prefs.getString(_kTrialWarnedAt));
    judgements = _decodeJudgements(_prefs.getString(_kJudgements));
    readingLog = ReadingLog.decode(_prefs.getString(_kReadingLog));
    reachedIds = _prefs.getStringList(_kReachedIds) ?? [];
    pathsOpened = _prefs.getStringList(_kPathsOpened) ?? [];
    journeySeen = _decodeWeights(_prefs.getString(_kJourneySeen));
    journeySeenOn = _prefs.getString(_kJourneySeenOn);
    journeyClear = _prefs.getString(_kJourneyClear);
    weekShownFor = _prefs.getString(_kWeekShownFor);
    weekAccountShown = _prefs.getInt(_kWeekAccountShown) ?? 0;
    weekAccountDeclined = _prefs.getBool(_kWeekAccountDeclined) ?? false;
    notes = CardNotes.decode(_prefs.getString(_kNotes));
    reactions = _decodeReactions(_prefs.getString(_kReactions));
    pathMarks = _decodeWords(_prefs.getString(_kPathMarks));
    // A theme opened before the paths were kept takes its subject's path up,
    // so what a reader had begun is still in hand after the update.
    if (pathMarks.isEmpty) {
      pathMarks = {
        for (final String raw in pathsOpened.reversed)
          if (raw.split('|') case [_, final String topic, _, final String at])
            'follow:$topic': at,
      };
    }
    // The phone's own draw for the cards that ask how sure only some of the
    // time (SureAsk): kept, so a card asks or not the same way all day.
    String? sureSeed = _prefs.getString(_kSureSeed);
    if (sureSeed == null) {
      // 0x7fffffff, not 1 << 32: on the web build an int is a double
      // and 1 << 32 is 0, which nextInt refuses.
      sureSeed = math.Random().nextInt(0x7fffffff).toRadixString(36);
      _prefs.setString(_kSureSeed, sureSeed);
    }
    SureAsk.seed = sureSeed;
    SureAsk.most = () => kSurePct.value;
    // On the opening's days every card with a right answer asks how sure,
    // never by chance (`opening.asks`): a new reader's first answers are
    // what the calibration record starts from.
    SureAsk.always = (Pill pill) =>
        _dealt &&
        openingAsksOn &&
        opensOn(today) &&
        todaysDeck.any((Pill p) => p.id == pill.id);
    final String? variant = _prefs.getString(_kTasteVariant);
    tasteVariant =
        variant ?? (math.Random().nextBool() ? 'implicit' : 'explicit');
    if (variant == null) _prefs.setString(_kTasteVariant, tasteVariant);
    // On every event, so the two ways can be told apart wherever they are
    // measured.
    Analytics.register('taste_variant', tasteVariant);
    deckHistory = _decodeHistory(_prefs.getString(_kDeckHistory));
    rungDates = _decodeDates(_prefs.getString(_kRungDates));
    readDays = _decodeHistory(_prefs.getString(_kReadDays));
    dayLog = _decodeDayLog(_prefs.getString(_kDayLog));
    readStarts = _decodeReadStarts(_prefs.getString(_kReadStarts));
    // A phone that read before reading was written down by day: what each
    // day dealt says when most of it was read.
    if (readDays.isEmpty && seenIds.isNotEmpty) {
      readDays = readDaysFrom(deckHistory, seenIds);
      if (readDays.isNotEmpty) {
        await _prefs.setString(_kReadDays, jsonEncode(readDays));
      }
    }
    saidIds = _prefs.getStringList(_kSaidIds) ?? [];
    // Absent on an install that started the day on an older build: the
    // reader is where they are now, and today reports no climb.
    rungAtDayStart = _prefs.getInt(_kDayStartRung) ?? standing.at;
    scoreAtDayStart = _prefs.getInt(_kDayStartScore) ?? score.total;
    await _noteClimb();

    final storedDay = _prefs.getString(_kTodayDate);
    final storedDeck = _prefs.getStringList(_kDeckIds) ?? [];
    if (storedDay == dateKey(today) && storedDeck.isNotEmpty) {
      // Restore the exact deck this day started with: recomputing it would
      // shuffle under the reader as their history grows.
      todaysDeck = _storedCards(storedDeck);
      _restorePresents();
      todayIndex = _prefs.getInt(_kTodayIndex) ?? 0;
      reviewIdsToday = {
        for (final p in todaysDeck)
          if (answers.containsKey(p.id)) p.id,
      };
      if (todaysDeck.isEmpty) {
        await _startNewDay();
      } else {
        _sayCardUp(resumed: true);
      }
    } else {
      await _spendFreezeIfMissed();
      await _sayStreakBroken();
      await _startNewDay();
    }
  }

  static const _kBrokenSaid = 'knowit.streakBrokenSaid';

  /// A streak the freezes could not cover is gone, and that is said once —
  /// not on every morning of the lapse. The last day kept marks which
  /// streak it was.
  Future<void> _sayStreakBroken() async {
    final String? last = lastCompletionDate;
    if (last == null || streak < 1 || missedDays < 1) return;
    if (_prefs.getString(_kBrokenSaid) == last) return;
    await _prefs.setString(_kBrokenSaid, last);
    Analytics.capture('streak broken', {
      'streak_lost': streak,
      'best_streak': bestStreak,
      'days_missed': missedDays,
      'freezes_left': freezes,
      'is_plus': isPlus,
    });
  }

  /// How many freezes can be held at once.
  ///
  /// One on the free plan is enough to cover the evening somebody falls
  /// asleep early. Three is the difference between a streak that survives a
  /// weekend away and one that does not, and that is worth paying for.
  ///
  /// Both as the server may set them (`freeze.free`, `freeze.plus`). A
  /// number brought down takes nothing from a reader who holds more: they
  /// earn no other until they hold fewer.
  int get freezeCapacity => isPlus ? kFreezePlus.value : kFreezeFree.value;

  /// The freezes the free plan holds at most.
  static const RemoteNumber kFreezeFree = RemoteNumber(
    'freeze.free',
    fallback: 1,
    min: 0,
    max: 5,
  );

  /// The freezes Astute+ holds at most.
  static const RemoteNumber kFreezePlus = RemoteNumber(
    'freeze.plus',
    fallback: 3,
    min: 1,
    max: 7,
  );

  /// The freeze every reader starts with, where the free plan has any.
  static int get _firstFreeze => math.min(1, kFreezeFree.value);

  /// Covers a gap, if the whole gap can be covered.
  ///
  /// Partial cover would be the worst of both: the freezes are gone and the
  /// streak breaks anyway. So it is all or nothing, and the freezes stay in
  /// the bank when they cannot save it.
  Future<void> _spendFreezeIfMissed() async {
    final missed = missedDays;
    if (missed < 1 || streak < 1) return;
    // The week's jollies stand behind the freezes: together, or not at all.
    final int jolly = weekGoalOn ? jollies : 0;
    if (freezes + jolly < missed) return;

    final int fromJollies = math.max(0, missed - freezes);
    freezes -= missed - fromJollies;
    if (fromJollies > 0) {
      jollies -= fromJollies;
      // The last days of the gap are the ones the jollies covered.
      jollyDays = [
        ...jollyDays,
        for (int i = fromJollies; i >= 1; i--) dateKey(dayShift(today, -i)),
      ];
      if (jollyDays.length > 30) {
        jollyDays = jollyDays.sublist(jollyDays.length - 30);
      }
      await _prefs.setInt(_kJollies, jollies);
      await _prefs.setStringList(_kJollyDays, jollyDays);
      Analytics.capture('jolly spent', {
        'days': fromJollies,
        'jollies': jollies,
      });
    }
    lastCompletionDate = dateKey(dayShift(today, -1));
    frozeOn = dateKey(today);
    frozeDays = missed;
    await _prefs.setInt(_kFreezes, freezes);
    await _prefs.setString(_kLastCompletion, lastCompletionDate!);
    await _prefs.setString(_kFrozeOn, frozeOn!);
    await _prefs.setInt(_kFrozeDays, frozeDays);
    Analytics.capture('streak frozen', {
      'days_covered': missed,
      'freezes_left': freezes,
      'streak_days': streak,
    });
  }

  /// True when a freeze saved the streak today and it has not been said yet.
  bool get streakWasFrozen => frozeOn == dateKey(today);

  /// The streaks that rise once, small, when they are reached
  /// (lib/widgets/streak_moment.dart): the seventh, a week. The first day's
  /// own moment is the end of the first five, and the second and third
  /// evenings have their own asks (the reminder, the place, Which parts),
  /// which a moment of the streak would take the evening from.
  ///
  /// The server says which (`streak.moments`), by their days; an empty list
  /// is none. The words under any but the seventh are the goal the reader
  /// set, the freezes in hand, or what tomorrow makes.
  static const RemoteNames kStreakMoments = RemoteNames(
    'streak.moments',
    fallback: ['7'],
    of: [
      '2',
      '3',
      '5',
      '7',
      '10',
      '14',
      '21',
      '30',
      '50',
      '75',
      '100',
      '150',
      '200',
      '250',
      '300',
      '365',
      '500',
      '1000',
    ],
  );

  /// Whether the streak just reached one of [kStreakMoments] with today's
  /// five, and its moment has not risen on this phone (`streak.told`).
  bool get streakMomentDue =>
      streakToldOn &&
      dayClosed &&
      kStreakMoments.value.contains('$liveStreak') &&
      !streakTold.contains(liveStreak);

  /// The streak's moment has risen: never again for this streak.
  Future<void> noteStreakTold() async {
    if (streakTold.contains(liveStreak)) return;
    streakTold = [...streakTold, liveStreak];
    await _prefs.setStringList(_kStreakTold, [
      for (final int n in streakTold) '$n',
    ]);
    Analytics.capture('streak told', {
      'streak_days': liveStreak,
      'freezes': freezes,
      'is_plus': isPlus,
    });
  }

  /// How the day [day] (a date key) went, in its own numbers: how many of
  /// its questions with a right answer were answered, how many were right,
  /// and how sure the reader said they were, on average, where they said;
  /// null for a day with no such answer.
  ({int asked, int right, int? sure})? numbersOn(String day) {
    final List<Judgement> theirs = [
      for (final Judgement j in judgements)
        if (j.on == day) j,
    ];
    if (theirs.isEmpty) return null;
    final List<int> said = [for (final Judgement j in theirs) ?j.confidence];
    return (
      asked: theirs.length,
      right: theirs.where((j) => j.correct).length,
      sure: said.isEmpty
          ? null
          : (said.reduce((a, b) => a + b) / said.length).round(),
    );
  }

  /// The subjects of today's five the reader meets for the first time: not
  /// one card read before today was of them. In the order the day has them.
  List<String> get firstSubjectsToday {
    final Set<String> todays = {for (final Pill p in todaysDeck) p.id};
    final Set<String> met = {
      for (final String id in seenIds)
        if (!todays.contains(id)) ?PillBank.byId(id)?.topic,
    };
    final List<String> first = [];
    for (final Pill p in todaysDeck) {
      if (!met.contains(p.topic) && !first.contains(p.topic)) {
        first.add(p.topic);
      }
    }
    return first;
  }

  /// Earns a freeze every seventh day kept, up to what can be held. The
  /// streak pays for its own insurance.
  Future<void> _earnFreeze() async {
    if (streak % 7 != 0) return;
    if (freezes >= freezeCapacity) return;
    freezes++;
    await _prefs.setInt(_kFreezes, freezes);
    Analytics.capture('freeze earned', {
      'freezes': freezes,
      'streak_days': streak,
    });
  }

  /// How many of a day's cards are the reader's own: all five on Astute+;
  /// on the free plan two, and three on the morning after a full week kept
  /// — the streak's own reward, tasted once a week — and on a Sunday one
  /// more than the day would have had. The rest are dealt at random.
  int get ownCardsToday => ownCardsOn(today);

  /// How many of [day]'s cards are the reader's own, as that morning will
  /// deal them: Sunday is the day's own, and the streak is as it stands.
  int ownCardsOn(DateTime day) =>
      ownCardsFor(plus: plusOn(day), streak: liveStreak, sunday: isSunday(day));

  /// True on the reader's Sunday when today's five hold the one more card
  /// chosen for them, which the first of their own says under its head on
  /// Today. Read off the
  /// deal itself, whoever dealt it, so the line never promises a card a
  /// day does not have; never on Astute+, whose five are all the reader's
  /// own every day.
  bool get sundayExtraToday =>
      !isPlus &&
      isSunday(today) &&
      ownIdsToday.length > ownCardsFor(plus: false, streak: liveStreak);

  /// The onboarding's answers, read as a person rather than a form: a
  /// starting level a notch above for every subject, the strands picked by
  /// hand, and a first week that opens on what the reader came for. See
  /// [ReaderProfile]. Read again whenever the mix changes.
  ReaderProfile get profile {
    final key = Object.hashAll([
      ...topicWeights.entries.map((e) => '${e.key}=${e.value}'),
      ...genresOff,
      '|',
      ...strandsOff,
      '|',
      ...lovedTopics,
    ]);
    if (_profileKey != key) {
      _profileKey = key;
      _profile = ReaderProfile.read(
        weights: topicWeights,
        genresOff: genresOff,
        strandsOff: strandsOff,
        loved: lovedTopics,
      );
    }
    return _profile;
  }

  int? _profileKey;
  ReaderProfile _profile = ReaderProfile.blank;

  /// Which of the reader's days [date] is: 0 for the first, counted by the
  /// days finished before it.
  int dayNumberOf(DateTime date) {
    final String key = dateKey(date);
    return completedDates.where((d) => d.compareTo(key) < 0).length;
  }

  /// Who dealt today: `server`, `server-cached` or `phone`. For the record
  /// and the debug section.
  String dealtBy = 'phone';

  /// How long the day took to be dealt, when it was dealt since the app
  /// started; null for a day the phone had already.
  int? msToDeal;

  static const _kInstalledOn = 'knowit.installedOn';

  /// The day the app was first opened on this phone, as a date key. An
  /// install older than this record gets the earliest day the phone
  /// remembers anything of, which is the nearest thing to it there is.
  String installedOn = '';

  Future<void> _noteInstalled() async {
    final String? kept = _prefs.getString(_kInstalledOn);
    if (kept != null && _dateOf(kept) != null) {
      installedOn = kept;
      return;
    }
    final List<String> days = [
      dateKey(today),
      for (final String day in [
        ...readDays.keys,
        ...dayLog.keys,
        ...completedDates,
        ...rungDates.values,
        ...deckHistory.keys,
        for (final Judgement j in judgements) ?j.on,
      ])
        if (_dateOf(day) != null) day,
    ]..sort();
    installedOn = days.first;
    await _prefs.setString(_kInstalledOn, installedOn);
  }

  /// Says the reader's facts to PostHog again: the ones that move without
  /// the app's own state moving, like the phone switching to dark at dusk.
  void refreshAnalytics() => _syncAnalytics();

  /// Today's cards back from the phone: whole, as they were stored, or
  /// looked up in the bank by id for a day stored by an older build.
  List<Pill> _storedCards(List<String> ids) {
    final String? raw = _prefs.getString(_kDeckCards);
    if (raw != null) {
      try {
        final Object? decoded = jsonDecode(raw);
        if (decoded is List) {
          final cards = <Pill>[
            for (final c in decoded)
              if (c is Map) cardFromJson(Map<String, Object?>.from(c)),
          ];
          if (cards.map((p) => p.id).toList().join(',') == ids.join(',')) {
            return cards;
          }
        }
      } catch (_) {}
    }
    return pillsByIds(ids);
  }

  /// Deals a day for this reader. See [dealDay] for what a day is.
  ///
  /// On Astute+ the cards are dealt at the level the app has measured,
  /// leaned by what the reader held and threw down, with a card that came
  /// due for review. On the free plan they are dealt at the level the
  /// onboarding was read as (a notch above, see [ReaderProfile]), leaned
  /// by their taste too, from the subjects and strands they kept on — the mix is everybody's — and what came due waits after
  /// the day instead; what is not their own is dealt at random, from the
  /// mix as they set it and nothing else. On both, the first three days
  /// lean to the top of the mix, and a reader who has said where they live
  /// gets a card about it when one is left (docs/PLACES.md §5).
  ///
  /// A new reader's first three days open on the cards chosen for a first
  /// impression instead ([dealOpening], lib/data/first_days.dart), their own
  /// subjects first, the day's shape the same.
  ///
  /// Whatever the plan, the good cards come before the ones nobody has
  /// judged, a loved one a day, and a morning after days away or after a day
  /// that went badly is an easier one ([recipeOn], lib/data/day_rules.dart).
  Deal _deal(
    DateTime date, {
    required Set<String> exclude,
    required List<Pill> reviews,
    required int own,
  }) {
    final int day = dayNumberOf(date);
    final DayRecipe recipe = recipeOn(date, read: exclude);
    // A reader coming back finds what they came for: the mix leaned to its
    // top, as on their second morning.
    final Map<String, double> leaned = leanedWeights;
    final Map<String, double> weights = profile.weightsOn(
      recipe.back ? 1 : day,
      leaned,
    );
    // The plan as that morning has it: the gift's last evening deals the
    // morning after it as the free plan will.
    final bool plus = plusOn(date);
    // In What to learn's look E, as the developer tools try it, the reader's
    // own cards lean into the week's skill too (lib/data/learn_reading.dart);
    // as it ships, the lean is the reader's alone.
    final Map<String, double> lean = withFocusLean(
      this,
      profile.tasteWith(taste),
    );
    final List<Pill> due = plus ? reviews : const [];
    final Map<String, int> levels = plus
        ? measuredLevels
        : profile.levelsUnder(topicLevels);
    if (firstDays && day < kOpeningDays) {
      final Deal? opening = dealOpening(
        date: date,
        topics: pickedTopics,
        claimed: profile.claimed,
        loved: profile.loved,
        mix: topicWeights,
        weights: weights,
        levels: levels,
        taste: lean,
        genresOff: genresOff,
        strandsOff: strandsOff,
        exclude: exclude,
        reviews: due,
        own: own,
        home: place,
        asking: openingAsksOn ? kOpeningAsks : null,
        recipe: recipe,
      );
      if (opening != null) return opening;
    }
    // The rest of the first week, still mostly drawn (`firstWeek.drawn`).
    if (firstDays && firstWeekDrawnOn(day) > 0 && firstWeekDrawnFlagOn) {
      final Deal? week = dealFirstWeek(
        date: date,
        day: day,
        topics: pickedTopics,
        claimed: profile.claimed,
        mix: topicWeights,
        weights: weights,
        levels: dealtLevels,
        taste: lean,
        genresOff: genresOff,
        strandsOff: strandsOff,
        exclude: exclude,
        reviews: due,
        own: own,
        home: place,
        recipe: recipe,
      );
      if (week != null) return week;
    }
    // Some days one card of the five is a true story, played full screen
    // (lib/data/story_day.dart).
    return withDayStory(
      dealDay(
        date: date,
        topics: pickedTopics,
        weights: weights,
        mix: topicWeights,
        levels: levels,
        taste: lean,
        genresOff: genresOff,
        strandsOff: strandsOff,
        exclude: exclude,
        reviews: due,
        own: own,
        home: place,
        day: day,
        recipe: recipe,
        // What they threw down turned them away from: the cards at random
        // bring less of it too.
        cooled: {
          for (final e in topicWeights.entries)
            if (e.value > 0 && (leaned[e.key] ?? e.value) < e.value)
              e.key: leaned[e.key]! / e.value,
        },
      ),
      date,
      exclude: exclude,
      topics: pickedTopics,
    );
  }

  /// What is said of the reader's [date] before a card of it is drawn
  /// (lib/data/day_rules.dart), with the cards in [read] behind them, the
  /// last read last.
  DayRecipe recipeOn(DateTime date, {required Set<String> read}) {
    final String key = dateKey(date);
    String last = '';
    for (final String d in completedDates) {
      if (d.compareTo(key) < 0 && d.compareTo(last) > 0) last = d;
    }
    final DateTime? finished = _dateOf(last);
    final List<String> ids = read.toList();
    return recipeFor(
      day: dayNumberOf(date),
      firstWeek: kShowcaseDays,
      away: finished == null ? null : daysBetween(finished, date),
      rough: _wentBadly(key),
      goodFirst: kGoodFirst.on(_here),
      claimed: profile.claimed,
      lately: pillsByIds(ids.sublist(math.max(0, ids.length - kLately))),
    );
  }

  /// Whether the last day dealt before [key] went badly: [kRoughThrows] of
  /// its cards thrown down, or [kRoughAnswers] answers and none of them
  /// right. No judgement on the reader: the day was dealt wrong, and the
  /// next makes up for it.
  bool _wentBadly(String key) {
    String last = '';
    for (final String d in deckHistory.keys) {
      if (d.compareTo(key) < 0 && d.compareTo(last) > 0) last = d;
    }
    int thrown = 0, answered = 0, right = 0;
    for (final Pill p in pillsByIds(deckHistory[last] ?? const [])) {
      if (dislikedIds.contains(p.id)) thrown++;
      final Answer? given = answers[p.id];
      if (given == null || !p.isGraded) continue;
      answered++;
      if (p.challenge.accepts(given.response)) right++;
    }
    return thrown >= kRoughThrows || (answered >= kRoughAnswers && right == 0);
  }

  /// Whether this phone's reader started on a build with the opening
  /// (lib/data/first_days.dart): a reader whose first run was here. A
  /// reader who was past the first run before it existed is dealt as
  /// they always were.
  bool firstDays = false;

  static const _kFirstDays = 'knowit.firstDays';

  /// Whether [date] is one of the reader's first days, which open on the
  /// cards chosen for them: dealt on the phone, whatever the server holds,
  /// because the server deals a first day as it deals any other.
  bool opensOn(DateTime date) => firstDays && dayNumberOf(date) < kOpeningDays;

  /// Whether the phone deals [date] itself, whatever the server holds: the
  /// opening's days ([opensOn]), and the rest of the first week while it is
  /// still mostly drawn (`firstWeek.drawn`, [dealFirstWeek]), which the
  /// server does not deal.
  bool dealtHere(DateTime date) =>
      opensOn(date) ||
      (firstDays &&
          firstWeekDrawnFlagOn &&
          firstWeekDrawnOn(dayNumberOf(date)) > 0);

  /// Deals a fresh day and records it, so a restart resumes the same deck.
  ///
  /// An app that never re-asks what you got wrong is not teaching, it is
  /// entertaining: on Astute+ a card that came due takes an asking slot
  /// before any fresh question does.
  Future<void> _startNewDay() async {
    // How long the day takes to arrive, server or phone: the reader waits
    // for it on the splash.
    final Stopwatch dealing = Stopwatch()..start();
    // The plan as this morning has it, said to the server when it moved: the
    // morning after the gift's last day is the free plan's, on the phone
    // and, from now, on the server.
    if (Trace.instance.plus != isPlus) {
      Trace.instance.plus = isPlus;
      unawaited(Trace.instance.sayPresence());
    }
    // The server's day first: dealt from what the reader did, not only from
    // what they said. It is usually on the phone already — asked for the
    // evening before, or dealt by the nightly pass and read from the
    // store's own cache — and the wait for it is bounded. Failing that, the
    // phone deals as it always did, from the same calendar. A new reader's
    // first days are the phone's: they open on the cards chosen for them.
    final ServedDay? served = dealtHere(today)
        ? null
        : await Served.instance.dayFor(today);
    final Set<String> dealtReviews;
    // A served day with a card about a place the reader does not live in —
    // a server older than the cards about places, or a place changed since
    // it dealt — is not the reader's day: the phone deals its own. Nor is an
    // Astute+ day, all five the reader's own, for a reader on the free plan:
    // the server dealt it the night before, from a plan that was still the
    // gift's.
    // Nor a served day that hands back a card the reader has already read
    // (a review that came due aside): the server deals from what it has
    // been told, and a phone whose reads had not reached it was served the
    // same five again, open after open — the owner's "same five cards
    // every time I open the app". The phone knows what was read; it deals.
    if (served != null &&
        served.cards.length >= kPillsPerDay &&
        served.cards.every(
          (p) => !seenIds.contains(p.id) || served.reviews.contains(p.id),
        ) &&
        served.cards.every((p) => reachesReader(p, place)) &&
        (isPlus || served.own.length < kPillsPerDay)) {
      todaysDeck = _asOpened(today, served.cards, keep: served.reviews);
      ownIdsToday = _ownAfterLoves(served.own, served.cards, todaysDeck);
      dealtReviews = served.reviews;
      dealtBy = served.fromCache ? 'server-cached' : 'server';
    } else {
      final reviews = dueReviews;
      final Deal deal = _deal(
        today,
        exclude: seenIds,
        reviews: reviews,
        own: ownCardsToday,
      );
      todaysDeck = _asOpened(
        today,
        deal.cards,
        keep: {for (final p in reviews) p.id},
      );
      ownIdsToday = _ownAfterLoves(deal.own, deal.cards, todaysDeck);
      dealtReviews = reviews.map((p) => p.id).toSet();
      dealtBy = 'phone';
    }
    // A day the server plays by hand, its cards and how each is shown.
    _playTodayByHand();
    reviewIdsToday = {
      for (final p in todaysDeck)
        if (dealtReviews.contains(p.id) || answers.containsKey(p.id)) p.id,
    };
    todayIndex = 0;
    rungAtDayStart = standing.at;
    scoreAtDayStart = score.total;
    await _prefs.setString(_kTodayDate, dateKey(today));
    await _prefs.setInt(_kTodayIndex, 0);
    await _prefs.setInt(_kDayStartRung, rungAtDayStart);
    await _prefs.setInt(_kDayStartScore, scoreAtDayStart);
    await _prefs.setStringList(_kDeckIds, todaysDeck.map((p) => p.id).toList());
    await _prefs.setString(
      _kDeckCards,
      jsonEncode([for (final p in todaysDeck) cardToJson(p)]),
    );
    await _prefs.setStringList(_kOwnIds, ownIdsToday.toList());
    await _keepPresents();
    await _noteDealt(today, todaysDeck);
    msToDeal = dealing.elapsedMilliseconds;
    // A reader still in the first run has not reached their day, and it is
    // dealt again from what they answer: it is said when they get there
    // (completeOnboarding), once, as the day they are shown.
    if (!onboarded) {
      _dayUnsaid = true;
      return;
    }
    _sayDayStarted();
  }

  /// True while a day dealt during the first run waits to be said.
  bool _dayUnsaid = false;

  /// Says the day that was just dealt, and its first card up.
  void _sayDayStarted() {
    _dayUnsaid = false;
    Analytics.capture('day started', {
      'cards': todaysDeck.length,
      // Who dealt it: the server, the server's copy on the phone, or the
      // phone itself. The whole claim of the server is this number.
      'dealt_by': dealtBy,
      // Whether the server played the day by hand (the `today` part), and
      // how many of its cards open on the whole screen.
      'planned': plannedDay,
      'covered': presentsToday.values.where((h) => h.covered).length,
      // And how long it took to arrive, waited for and written down.
      'ms_to_deal': msToDeal,
      // How much of the day is the reader's own, and how much of it is a
      // re-asking. The whole claim of the plan is the first number; the
      // whole claim of the review ladder is the second.
      'own': ownIdsToday.length,
      'reviews': reviewIdsToday.length,
      // Whether the day holds a card about where the reader lives, and
      // whether it is the Sunday that gives them one more of their own.
      'local': todaysDeck.any((p) => p.isAboutAPlace),
      'sunday': sundayExtraToday,
      'topics': pickedTopics.length,
      'streak_days': streak,
      'rung': standing.at,
      'is_plus': isPlus,
      // Which of the day's cards are which, in order.
      'slots': [for (final p in todaysDeck) cardFacts(p.id)['slot']].join(','),
      'challenges': [for (final p in todaysDeck) challengeKind(p.challenge)]
          .join(','),
    });
    _sayCardUp();
  }

  /// Writes down what a day was dealt, and forgets what is older than the
  /// archive shows.
  Future<void> _noteDealt(DateTime day, List<Pill> deck) async {
    deckHistory[dateKey(day)] = deck.map((p) => p.id).toList();
    final keys = deckHistory.keys.toList()..sort();
    while (keys.length > 60) {
      deckHistory.remove(keys.removeAt(0));
    }
    await _prefs.setString(_kDeckHistory, jsonEncode(deckHistory));
  }

  static Map<String, List<String>> _decodeHistory(String? raw) {
    final parsed = _decodeJson(raw);
    if (parsed is! Map) return {};
    return {
      for (final e in parsed.entries)
        if (e.value is List)
          '${e.key}': (e.value as List).whereType<String>().toList(),
    };
  }

  /// What a past day was dealt: what this phone wrote down, or failing
  /// that the day dealt again from the same date and mix — which is what
  /// it was, less the review and the history, and closer to the truth than
  /// showing nothing.
  List<Pill> deckOn(DateTime day) {
    if (dateKey(day) == dateKey(today)) return todaysDeck;
    final noted = deckHistory[dateKey(day)];
    if (noted != null && noted.isNotEmpty) return pillsByIds(noted);
    return _deal(
      day,
      exclude: const {},
      reviews: const [],
      own: ownCardsFor(plus: plusOn(day), streak: 0, sunday: isSunday(day)),
    ).cards;
  }

  /// True when today's five carried the reader up a rung.
  bool get climbedToday => standing.at > rungAtDayStart;

  /// The record as one number, and what today has added to it.
  Score get score => Score(
    read: seenIds.length,
    held: heldCards,
    moves: movesDown,
    weeks: keptWeeks,
  );

  int get pointsToday => (score.total - scoreAtDayStart).clamp(0, 1 << 30);

  /// Today's five as a row of squares, with nothing in it a friend could
  /// not be shown: which cards asked, and of those which went right — never
  /// what was asked or what was said.
  DaySummary get daySummary {
    final squares = StringBuffer();
    var asked = 0;
    var right = 0;
    for (final p in todaysDeck.take(kPillsPerDay)) {
      if (!p.asksSomething) {
        squares.write(DaySummary.readSquare);
        continue;
      }
      final Answer? given = answers[p.id];
      if (given == null) {
        squares.write(DaySummary.passedSquare);
      } else if (!p.isGraded) {
        squares.write(DaySummary.sidedSquare);
      } else {
        asked++;
        final bool ok = p.challenge.accepts(given.response);
        if (ok) right++;
        squares.write(ok ? DaySummary.rightSquare : DaySummary.wrongSquare);
      }
    }
    final String day = dateKey(today);
    final todays = [
      for (final j in calibrated)
        if (j.on == day) j,
    ];
    final double? sure = todays.isEmpty
        ? null
        : todays.fold<int>(0, (a, j) => a + j.confidence!) / todays.length;
    return DaySummary(
      edition: editionOf(today),
      squares: squares.toString(),
      asked: asked,
      right: right,
      sure: sure,
      streak: liveStreak,
    );
  }

  /// A round of Sixty seconds ended with [right] claims right: kept as the
  /// record when it beats it. A round that only ties it changes nothing.
  Future<void> noteSixtyRound(int right) async {
    if (right <= sixtyBest) return;
    sixtyBest = right;
    await _prefs.setInt(_kSixtyBest, sixtyBest);
    notifyListeners();
  }

  // ── Streak ────────────────────────────────────────────────────────────

  /// The streak as it stands right now. A stored streak only still counts if
  /// the last completed day was today or yesterday; otherwise it has lapsed.
  int get liveStreak {
    if (lastCompletionDate == null) return 0;
    final todayK = dateKey(today);
    final yesterdayK = dateKey(dayShift(today, -1));
    if (lastCompletionDate == todayK || lastCompletionDate == yesterdayK) {
      return streak;
    }
    return 0;
  }

  /// Whole days missed since the last completed day, 0 when up to date.
  int get missedDays {
    if (lastCompletionDate == null) return 0;
    final parts = lastCompletionDate!.split('-').map(int.parse).toList();
    final last = DateTime(parts[0], parts[1], parts[2]);
    final gap = daysBetween(last, today);
    return gap > 1 ? gap - 1 : 0;
  }

  /// The last day [liveStreak] still stands on with nothing more read, or
  /// null with no streak: the day after the last finished one, and a day
  /// more for each freeze and jolly the app would spend on the gap
  /// ([_spendFreezeIfMissed]).
  DateTime? get streakStandsUntil {
    final DateTime? last = _dateOf(lastCompletionDate);
    if (last == null || liveStreak < 1) return null;
    return dayShift(last, 1 + freezes + (weekGoalOn ? jollies : 0));
  }

  /// True when a streak lapsed and the come-back screen has not been shown
  /// yet today.
  bool get shouldShowComeback {
    if (missedDays < 1 || streak < 1) return false;
    if (!kComebackFlag.on(_here)) return false;
    return _prefs.getString(_kComebackSeen) != dateKey(today);
  }

  /// The come-back screen after a lapsed streak (`comeback`), which the
  /// server can hold back: the app opens straight on Today. On as built.
  static const RemoteFlag kComebackFlag = RemoteFlag(
    'comeback',
    fallback: true,
  );

  Future<void> dismissComeback() async {
    await _prefs.setString(_kComebackSeen, dateKey(today));
    notifyListeners();
  }

  // ── What a card is, for measurement ──────────────────────────────────

  /// A card as every event about it describes it: what kind of card it is,
  /// from its own tags, and — when it is one of today's — where it sits in
  /// the day and why it was dealt. Never the card's text, and never what
  /// the reader wrote about it.
  Map<String, Object?> cardFacts(String pillId) {
    final Pill? p = pillById(pillId);
    String? tag(String? value) =>
        value == null || value.trim().isEmpty ? null : value;
    final int at = todaysDeck.indexWhere((c) => c.id == pillId);
    // Today's own copy where there is one: a served card the bank on the
    // phone has not got yet is still a card about a place.
    final CardPlace? where = (at < 0 ? p : todaysDeck[at])?.place;
    final String? slot = at < 0
        ? null
        : reviewIdsToday.contains(pillId)
        ? 'review'
        : ownIdsToday.contains(pillId)
        ? 'own'
        : where != null
        ? 'local'
        : 'random';
    return {
      'pill_id': pillId,
      'topic': p?.topic,
      'genre': tag(p?.genre),
      'strand': tag(p?.strand),
      'principle': p == null || !p.principle.isReal ? null : p.principle.name,
      'difficulty': p?.difficulty.name,
      'challenge': p == null ? null : challengeKind(p.challenge),
      // What the card asks the reader to do with it: the scene played on it,
      // the way it is answered, or `read` (see interactionOf).
      'interaction': p == null ? null : interactionOf(p),
      'graded': p?.isGraded,
      'era': tag(p?.era),
      'region': tag(p?.region),
      'hook': tag(p?.hook),
      'mood': tag(p?.mood),
      'numeracy': p?.numeracy,
      'abstraction': tag(p?.abstraction),
      'shelf_life': tag(p?.shelfLife),
      'has_figure': p?.figure.trim().isNotEmpty,
      // On a card about a place, how near it is to the reader: their city,
      // their region, their country, or `none` for one that reached them
      // some other way. Never the place itself.
      'place_fit': where == null ? null : placeFit(where, place).name,
      'position': at < 0 ? null : at + 1,
      'of': at < 0 ? null : todaysDeck.length,
      'slot': slot,
      'edition': editionOf(today),
      'is_plus': isPlus,
    };
  }

  /// The kind of question a card asks, as a word an event can carry.
  static String challengeKind(Challenge challenge) => switch (challenge) {
    NoChallenge() => 'fact',
    PickOne() => 'pick_one',
    TypeNumber() => 'type_number',
    Estimate() => 'estimate',
    TakeASide() => 'take_a_side',
    PageJudged() => 'on_page',
  };

  /// When the card in front of the reader came up, for how long they
  /// stayed on it.
  DateTime? _cardUpAt;

  /// Puts [id], one of today's cards still to read, in front: the card a
  /// tap on a widget asked for. The others keep their order behind it.
  /// Nothing for the one in front already, one read, or one that is not
  /// today's.
  Future<void> bringForward(String id) async {
    final int at = todaysDeck.indexWhere((p) => p.id == id);
    if (at <= todayIndex) return;
    todaysDeck = [
      ...todaysDeck.take(todayIndex),
      todaysDeck[at],
      for (final (int i, Pill p) in todaysDeck.indexed)
        if (i >= todayIndex && i != at) p,
    ];
    _sayCardUp();
    notifyListeners();
    await _prefs.setStringList(_kDeckIds, todaysDeck.map((p) => p.id).toList());
    await _prefs.setString(
      _kDeckCards,
      jsonEncode([for (final p in todaysDeck) cardToJson(p)]),
    );
    await _noteDealt(today, todaysDeck);
  }

  /// The card now in front of the reader, said as seen. [resumed] when the
  /// app opened on a day already under way.
  void _sayCardUp({bool resumed = false}) {
    if (todayIndex >= todaysDeck.length) {
      _cardUpAt = null;
      return;
    }
    _cardUpAt = DateTime.now();
    Analytics.capture('card viewed', {
      ...cardFacts(todaysDeck[todayIndex].id),
      'resumed': resumed ? true : null,
    });
  }

  // ── Reading ───────────────────────────────────────────────────────────

  /// A card read outside the day — opened in Explore and turned past or
  /// closed on. It counts as read like any other: the day never deals it
  /// again, and Explore's shelves for finding things stop offering it. A
  /// card met in Explore and handed back as a daily card months later is
  /// the one thing that would make Explore feel like a spoiler.
  /// [pillId]'s answer was shown by a game without the reader giving one:
  /// read, and closed to an answer for credit, as a card answered is,
  /// until it comes back for review. Nothing for a card already answered.
  Future<void> markRevealed(String pillId) async {
    if (answers.containsKey(pillId)) {
      await markReadElsewhere(pillId);
      return;
    }
    if (revealedIds.add(pillId)) {
      await _prefs.setStringList(_kRevealedIds, revealedIds.toList());
      Analytics.capture('card revealed', cardFacts(pillId));
      notifyListeners();
    }
    await markReadElsewhere(pillId);
  }

  /// Whether [pillId]'s answer was shown by a game, never given: the
  /// viewer opens it on its back and takes no answer for it.
  bool isRevealed(String pillId) =>
      !answers.containsKey(pillId) && revealedIds.contains(pillId);

  Future<void> markReadElsewhere(String pillId) async {
    if (!seenIds.add(pillId)) return;
    await _prefs.setStringList(_kSeenIds, seenIds.toList());
    await _noteDay(firstRead: pillId);
    Analytics.capture('card read elsewhere', cardFacts(pillId));
    notifyListeners();
  }

  /// A card's stint that ended without the day moving on: a card of the day
  /// left standing for another tab, a pushed screen or the background, and
  /// every card read in the viewer, however it left. [where] is where it was
  /// read — `today`, or the screen the viewer was opened from.
  ///
  /// A card read in the viewer adds its time in sight to the day's reading
  /// time, as a card of the day adds its own when it is thrown ([advance]);
  /// one of the day's left standing is timed then, so not here as well. The
  /// journey's reading time used to count the day's five alone: a reader
  /// who read in Explore, a path or a book, or went over the week again,
  /// saw none of it.
  void cardClosed(CardStint stint, {required String where}) {
    _logRead(stint.pill.id, stint.facts, thrown: stint.thrown);
    if (where != 'today') {
      unawaited(
        _noteDay(
          seconds: (stint.msOn / 1000).round().clamp(0, kMostSecondsACard),
        ),
      );
    }
    Analytics.capture('card closed', {
      // In sight in this stint, first: the trace keeps one duration per
      // event, and for this one it is how long the card held the reader.
      'ms_on_card': stint.msOn,
      ...cardFacts(stint.pill.id),
      'where': where,
      ...stint.facts,
    });
  }

  /// The reader's note on [pillId], or null when there is none.
  String? noteOn(String pillId) {
    final CardNote? note = notes[pillId];
    return note == null || note.isEmpty ? null : note.text;
  }

  /// The cards with a note, the one written last first.
  List<String> get notedIds {
    final List<MapEntry<String, CardNote>> kept = [
      for (final MapEntry<String, CardNote> e in notes.entries)
        if (!e.value.isEmpty) e,
    ]..sort((a, b) => b.value.at.compareTo(a.value.at));
    return [for (final MapEntry<String, CardNote> e in kept) e.key];
  }

  /// Writes [text] as the reader's note on [pillId], trimmed and cut to
  /// [CardNotes.maxLength]; empty, it takes the note away.
  Future<void> setNote(String pillId, String text) async {
    String kept = text.trim();
    if (kept.length > CardNotes.maxLength) {
      kept = kept.substring(0, CardNotes.maxLength).trimRight();
    }
    final String? was = noteOn(pillId);
    if (kept == (was ?? '')) return;
    notes = {
      ...notes,
      pillId: CardNote(kept, _clock().millisecondsSinceEpoch ~/ 1000),
    };
    await _prefs.setString(_kNotes, CardNotes.encode(notes));
    Analytics.capture(
      kept.isEmpty
          ? 'note removed'
          : was == null
          ? 'note written'
          : 'note changed',
      {...cardFacts(pillId), 'length': kept.length, 'notes': notedIds.length},
    );
    notifyListeners();
  }

  /// Notes that the reader opened part [part] of theme [genre], of the
  /// subject keyed [topicKey]: first in [pathsOpened], once.
  Future<void> notePathOpened(String genre, String topicKey, int part) async {
    final String head = '$genre|$topicKey|$part|';
    final int at = _clock().millisecondsSinceEpoch ~/ 1000;
    pathsOpened = [
      '$head$at',
      for (final String k in pathsOpened)
        if (!k.startsWith(head)) k,
    ].take(6).toList();
    await _prefs.setStringList(_kPathsOpened, pathsOpened);
  }

  /// The reader takes the path [id] up, now.
  Future<void> followPath(String id) => markPaths({
    'follow:$id': '${_clock().millisecondsSinceEpoch ~/ 1000}',
  });

  /// Writes [marks] down among [pathMarks], when any of them is news.
  Future<void> markPaths(Map<String, String> marks) async {
    if (marks.entries.every((e) => pathMarks[e.key] == e.value)) return;
    pathMarks = {...pathMarks, ...marks};
    notifyListeners();
    await _prefs.setString(_kPathMarks, jsonEncode(pathMarks));
  }

  /// Writes a read down (reading_log.dart): on the phone now, and into the
  /// account's backup with the rest.
  void _logRead(String id, Map<String, Object?> facts, {required bool thrown}) {
    readingLog = ReadingLog.added(
      readingLog,
      CardReadEntry.fromFacts(id, facts, thrown: thrown),
    );
    _prefs.setString(_kReadingLog, ReadingLog.encode(readingLog));
  }

  /// The reader said what a card did for them: new to them, changed their
  /// mind, or known already. Kept on the phone and in the backup, and said
  /// to analytics with the card's facts, the reaction and nothing else.
  Future<void> react(String id, Reaction reaction) async {
    if (reactions[id] == reaction.key) return;
    reactions = {...reactions, id: reaction.key};
    notifyListeners();
    Analytics.capture('card reacted', {
      ...cardFacts(id),
      'reaction': reaction.key,
    });
    await _prefs.setString(_kReactions, jsonEncode(reactions));
  }

  /// How many cards drew each reaction.
  Map<Reaction, int> get reactionCounts {
    final Map<Reaction, int> out = {for (final r in Reaction.values) r: 0};
    for (final String key in reactions.values) {
      final Reaction? r = Reaction.of(key);
      if (r != null) out[r] = out[r]! + 1;
    }
    return out;
  }

  /// Words by name, as they were written down; none from what cannot be
  /// read.
  static Map<String, String> _decodeWords(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final Object? map = jsonDecode(raw);
      return {
        if (map is Map)
          for (final MapEntry<Object?, Object?> e in map.entries)
            if (e.key is String && e.value is String)
              e.key! as String: e.value! as String,
      };
    } catch (_) {
      return {};
    }
  }

  static Map<String, String> _decodeReactions(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final Object? map = jsonDecode(raw);
      if (map is! Map) return {};
      return {
        for (final e in map.entries)
          if (e.key is String && Reaction.of(e.value) != null)
            e.key as String: e.value as String,
      };
    } catch (_) {
      return {};
    }
  }

  /// What 'first card shown' says about the day it showed: how long the day
  /// took to be dealt, by whom, and which of its cards came up first — the
  /// first of a fresh day, or one further in.
  Map<String, Object?> get firstCardFacts => {
    'ms_to_deal': msToDeal,
    'dealt_by': msToDeal == null ? null : dealtBy,
    'position': todayIndex + 1,
  };

  /// Moves the day on past the card on top. [read] is how the deck saw it
  /// read in its last stint (see CardRead): the time on its front and its
  /// back, the turns, the hint, the answer taken back, how much of the back
  /// was in sight, how it was thrown.
  Future<void> advance({Map<String, Object?> read = const {}}) async {
    if (todayCompleted) return;
    final Pill card = todaysDeck[todayIndex];
    final DateTime? upAt = _cardUpAt;
    _logRead(card.id, read, thrown: true);
    Analytics.capture('card advanced', {
      // Which of the day's cards this was, so the drop-off inside a day can
      // be read as a curve rather than as a single completion rate — and
      // what kind of card it was, and how long it held the reader. That
      // time is from the card coming up, background and all; the read's
      // own times below count only the card in sight.
      ...cardFacts(card.id),
      'review': reviewIdsToday.contains(card.id),
      'ms_on_card': upAt == null
          ? null
          : DateTime.now().difference(upAt).inMilliseconds,
      ...read,
    });
    // "Not for you?" is said over one card, and goes with it: it stood over
    // every card after until its button was found, half of each covered.
    final bool hinted = lessHintDue && pillsRead > 0;
    final bool firstTime = seenIds.add(card.id);
    todayIndex += 1;
    if (hinted) unawaited(markLessHintSeen());
    pillsRead += 1;
    await _prefs.setInt(_kTodayIndex, todayIndex);
    await _prefs.setInt(_kPillsRead, pillsRead);
    await _prefs.setStringList(_kSeenIds, seenIds.toList());
    if (todayCompleted) await _completeToday();
    await _noteDay(
      firstRead: firstTime ? card.id : null,
      seconds: upAt == null
          ? 0
          : (DateTime.now().difference(upAt).inMilliseconds / 1000)
                .round()
                .clamp(0, kMostSecondsACard),
      card: true,
    );
    _sayCardUp();
    // After every card, not only the last: the five widget counts them.
    unawaited(refreshHomeWidget());
    await _noteClimb();
    notifyListeners();
  }

  /// Dates every rung the reader now stands on or above, once. A rung
  /// reached on an install that predates the dating gets today, which is
  /// the day the app first knew.
  Future<void> _noteClimb() async {
    var changed = false;
    final int at = standing.at;
    // Whether this is the first climb of a fresh install — which dates every
    // rung under the reader at once — or one step taken now. Only the second
    // is a moment worth an event apiece.
    final bool firstEver = rungDates.isEmpty;
    for (var i = 0; i <= at && i < kRungs.length; i++) {
      if (rungDates.containsKey(kRungs[i].id)) continue;
      rungDates[kRungs[i].id] = dateKey(today);
      changed = true;
      if (!firstEver) {
        Analytics.capture('rung reached', {
          'rung': kRungs[i].id,
          'rung_index': i,
          'days_in': completedDates.length,
          'pills_read': pillsRead,
        });
      }
    }
    if (changed) {
      await _prefs.setString(_kRungDates, jsonEncode(rungDates));
      Analytics.register('rung', at);
    }
  }

  /// Writes down what today has come to: the card first read, if one was,
  /// the score as it now stands, the seconds on the card and the part of
  /// the day it was read in. The journey draws its weeks from this.
  Future<void> _noteDay({
    String? firstRead,
    int seconds = 0,
    bool card = false,
  }) async {
    final String day = dateKey(today);
    if (firstRead != null) {
      final List<String> ids = readDays.putIfAbsent(day, () => []);
      if (!ids.contains(firstRead)) ids.add(firstRead);
      await _prefs.setString(_kReadDays, jsonEncode(readDays));
    }
    final List<int> log = [...(dayLog[day] ?? const <int>[])];
    while (log.length < kDayLogLength) {
      log.add(0);
    }
    log[kLogScore] = score.total;
    log[kLogSeconds] += seconds;
    if (card) log[kLogParts + partOfDay(DateTime.now().hour).index] += 1;
    dayLog[day] = log;
    await _prefs.setString(_kDayLog, jsonEncode(dayLog));
    if (card && !readStarts.containsKey(day)) {
      final DateTime now = _clock();
      readStarts[day] = now.hour * 60 + now.minute;
      final List<String> days = readStarts.keys.toList()..sort();
      while (days.length > 14) {
        readStarts.remove(days.removeAt(0));
      }
      await _prefs.setString(_kReadStarts, jsonEncode(readStarts));
    }
  }

  static Map<String, int> _decodeReadStarts(String? raw) {
    final parsed = _decodeJson(raw);
    if (parsed is! Map) return {};
    return {
      for (final e in parsed.entries)
        if (e.value is num) '${e.key}': (e.value as num).round(),
    };
  }

  /// The minute after midnight the reader tends to start reading at: the
  /// day's own while there are only a day or two to go by, and after that
  /// the middle of the last five. A start before three in the morning is
  /// the night before's, as a day is. Null before the first card.
  int? get usualReadMinute {
    if (readStarts.isEmpty) return null;
    final List<String> days = readStarts.keys.toList()..sort();
    if (days.length < 3) return readStarts[days.last];
    int late(int minute) => minute < 180 ? minute + 1440 : minute;
    final List<int> recent = [
      for (final String day in days.reversed.take(5)) late(readStarts[day]!),
    ]..sort();
    return recent[(recent.length - 1) ~/ 2] % 1440;
  }

  static Map<String, List<int>> _decodeDayLog(String? raw) {
    final parsed = _decodeJson(raw);
    if (parsed is! Map) return {};
    return {
      for (final e in parsed.entries)
        if (e.value is List)
          '${e.key}': [
            for (final Object? n in e.value as List)
              if (n is num) n.round(),
          ],
    };
  }

  /// The record over time, as the journey asks about it.
  JourneyRecord get record => JourneyRecord(
    today: today,
    seen: seenIds,
    readDays: readDays,
    dayLog: dayLog,
    judgements: judgements,
    answers: answers,
    completedDates: completedDates,
    // Every card the reader could have met, those about their home with
    // the rest: the journey is what they read, wherever it was about.
    cards: {for (final p in PillBank.live) p.id: p},
    liveScore: score.total,
    otherDays: rungDates.values,
  );

  static Map<String, String> _decodeDates(String? raw) {
    final parsed = _decodeJson(raw);
    if (parsed is! Map) return {};
    return {
      for (final e in parsed.entries)
        if (e.value is String) '${e.key}': e.value as String,
    };
  }

  Future<void> _completeToday() async {
    final key = dateKey(today);
    if (lastCompletionDate == key) return;

    final yesterday = dateKey(dayShift(today, -1));
    final int bestBefore = bestStreak;
    streak = (lastCompletionDate == yesterday) ? streak + 1 : 1;
    lastCompletionDate = key;
    if (streak > bestStreak) bestStreak = streak;

    completedDates = [...completedDates, key];
    if (completedDates.length > 30) {
      completedDates = completedDates.sublist(completedDates.length - 30);
    }

    await _prefs.setInt(_kStreak, streak);
    await _prefs.setInt(_kBestStreak, bestStreak);
    await _prefs.setString(_kLastCompletion, lastCompletionDate!);
    await _prefs.setStringList(_kCompletedDates, completedDates);
    // The first day this phone finished, once, as a step of the first run.
    unawaited(FirstSteps.instance.note(FirstStep.firstDayDone, today));
    // Tomorrow, asked for tonight, so the morning is one read: the trace of
    // today goes first, so tomorrow is dealt from a day that includes it.
    unawaited(_askTomorrow());
    Analytics.capture('day completed', {
      'streak_days': streak,
      'best_streak': bestStreak,
      'cards': todaysDeck.length,
      'days_completed': completedDates.length,
      'rung': standing.at,
      // What the day was worth, rather than what the reader now holds: the
      // second number is the same on a day they did nothing.
      'score_gained': score.total - scoreAtDayStart,
      'rungs_climbed': standing.at - rungAtDayStart,
      'is_plus': isPlus,
      // How the day went: the questions got right and got wrong today.
      'answered_right': judgements
          .where((j) => j.on == key && j.correct)
          .length,
      'answered_wrong': judgements
          .where((j) => j.on == key && !j.correct)
          .length,
      'reviews': reviewIdsToday.length,
      'own': ownIdsToday.length,
    });
    // The streaks worth a moment of their own, and the day a record falls.
    if (const {3, 7, 14, 21, 30, 50, 75, 100, 150, 200, 365}.contains(streak)) {
      Analytics.capture('streak milestone', {
        'streak_days': streak,
        'is_plus': isPlus,
      });
    }
    if (streak > bestBefore && bestBefore > 0) {
      Analytics.capture('best streak beaten', {
        'streak_days': streak,
        'previous_best': bestBefore,
      });
    }
    await _earnFreeze();
    await _earnJolly();
    // What was still to come today is taken back, and the days ahead are
    // written again with this one finished in them. In the first week
    // nothing else does it: tomorrow is dealt on the phone ([_askTomorrow]).
    unawaited(refreshDailyReminder());
  }

  /// Whether the week's goal and its jollies are on (`weekGoal`).
  bool get weekGoalOn => WeekGoalKnobs.on.on(_here);

  /// The week as the reader stands in it.
  WeekGoal get weekGoal => WeekGoal(
    today: today,
    completed: completedDates,
    jollyDays: jollyDays,
    goal: WeekGoalKnobs.days.value,
    jollies: jollies,
  );

  /// A full week earns one jolly, once, up to what can be held.
  Future<void> _earnJolly() async {
    if (!weekGoalOn) return;
    final WeekGoal w = weekGoal;
    final String week = weekKeyOf(today);
    if (!w.full || jollyWeeks.contains(week)) return;
    jollyWeeks = [...jollyWeeks, week];
    if (jollyWeeks.length > 12) jollyWeeks = jollyWeeks.sublist(1);
    await _prefs.setStringList(_kJollyWeeks, jollyWeeks);
    if (jollies >= WeekGoalKnobs.jollyMax.value) return;
    jollies++;
    await _prefs.setInt(_kJollies, jollies);
    Analytics.capture('jolly earned', {'jollies': jollies});
  }

  // ── Answers ───────────────────────────────────────────────────────────

  static Map<String, Answer> _decodeAnswers(String? raw) {
    final parsed = _decodeJson(raw);
    if (parsed is! Map) return {};
    final out = <String, Answer>{};
    for (final entry in parsed.entries) {
      final answer = Answer.fromJson(entry.value);
      if (answer != null) out['${entry.key}'] = answer;
    }
    return out;
  }

  static List<Judgement> _decodeJudgements(String? raw) {
    final parsed = _decodeJson(raw);
    if (parsed is! List) return [];
    return [for (final item in parsed) ?Judgement.fromJson(item)];
  }

  static Object? _decodeJson(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw);
    } on FormatException {
      return null;
    }
  }

  Future<void> _saveAnswers() async {
    await _prefs.setString(
      _kAnswers,
      jsonEncode({for (final e in answers.entries) e.key: e.value.toJson()}),
    );
    await _prefs.setString(
      _kJudgements,
      jsonEncode([for (final j in judgements) j.toJson()]),
    );
  }

  /// What the reader last committed to on this card, or null if never.
  Answer? answerFor(String pillId) => answers[pillId];

  /// Cards answered, paired with the pill, for the ones that can be marked.
  Iterable<MapEntry<Pill, Answer>> get _graded sync* {
    for (final e in answers.entries) {
      final pill = PillBank.live.where((p) => p.id == e.key).firstOrNull;
      if (pill != null && pill.isGraded) yield MapEntry(pill, e.value);
    }
  }

  int get puzzlesAnswered => _graded.length;

  int get puzzlesRight {
    var right = 0;
    for (final e in _graded) {
      // Grading belongs to the challenge, not here: a new kind of card
      // brings its own rule and this stays untouched.
      if (e.key.challenge.accepts(e.value.response)) right++;
    }
    return right;
  }

  /// Share of challenges the reader got right, 0 when none answered yet.
  double get puzzleAccuracy =>
      puzzlesAnswered == 0 ? 0 : puzzlesRight / puzzlesAnswered;

  // ── What it adds up to ────────────────────────────────────────────────

  /// Cards that came back and stuck: got right often enough that the app
  /// has stopped asking for a while.
  int get heldCards =>
      answers.values.where((a) => a.stage >= kHeldFromStage).length;

  /// How far off the reader's confidence is, in points, whichever way.
  ///
  /// Averaged over the levels rather than over the whole run, so being
  /// right about being unsure counts as much as being right about being
  /// sure: two errors in opposite directions are two errors, not none.
  /// Null until there is enough of a record to draw a line through.
  double? get confidenceGap {
    final buckets = calibration.toList();
    final int n = buckets.fold<int>(0, (a, b) => a + b.count);
    if (n < kCalibrationFloor) return null;
    return buckets.fold<double>(0, (a, b) => a + b.gap.abs() * b.count) / n;
  }

  /// The same gap as it stood at the end of [day]: the answers made by
  /// then, and the ones from before the app dated them, which are older
  /// than any that are dated. Null when there were too few to say.
  double? confidenceGapOn(String day) {
    final made = judgements.where(
      (j) => j.on == null || j.on!.compareTo(day) <= 0,
    );
    var n = 0;
    var off = 0.0;
    for (final level in kConfidenceLevels) {
      final at = made.where((j) => j.confidence == level).toList();
      if (at.isEmpty) continue;
      final bucket = CalibrationBucket(
        level,
        at.length,
        at.where((j) => j.correct).length,
      );
      n += bucket.count;
      off += bucket.gap.abs() * bucket.count;
    }
    if (n < kCalibrationFloor) return null;
    return off / n;
  }

  /// Where the reader stands on the ladder, and what the next step is.
  Standing get standing => Standing(
    read: seenIds.length,
    answered: answers.length,
    judged: calibratedAnswers,
    held: heldCards,
    gap: confidenceGap,
  );

  /// Weeks kept in a row, a week being five days out of seven.
  int get keptWeeks => weeksKept(completedDates.toSet(), today);

  /// The cards the reader was sure about and wrong about, newest first.
  List<Miss> get misses => missesFrom(judgements);

  /// What this week came to.
  WeekReport get thisWeek => weekReport(
    judgements: judgements,
    completedDates: completedDates,
    today: today,
  );

  /// The mix as the personal deals see it: what the reader asked for,
  /// leaned by what they liked and threw down, by what they want to get
  /// better at, and by the subjects they said they love. The day's own
  /// cards are dealt from it (sharpened on the first three days, see
  /// [ReaderProfile.weightsOn]), and so are the second set and the swaps.
  Map<String, double> get leanedWeights {
    final Map<String, double> leaned = _leanedByReading;
    final List<Goal> aims = this.aims;
    final Set<String> aimed = {for (final Goal g in aims) ...g.topics};
    final Map<String, double> near = aimNudges(aims);
    // The loves are on the wheel itself now ([_seedLoves]), not a lean.
    if (aimed.isEmpty) return leaned;
    final base = leaned.isEmpty
        ? {for (final key in kTopicOrder) key: 1.0}
        : leaned;
    // What the reader wants to get better at counts half again, and a
    // subject they love twice; a subject that is not one of the aims' own
    // but holds their genres or trains their moves, a little
    // ([aimNudges]).
    return {
      for (final e in base.entries)
        e.key:
            (e.value * (aimed.contains(e.key) ? kGoalLean : (near[e.key] ?? 1)))
                .clamp(0.05, 3.0)
                .toDouble(),
    };
  }

  /// How much more a subject that holds one of the aims' genres is dealt,
  /// when it is not one of their subjects: Life's work and career for
  /// business, Food's food claims for health. Gently, a tenth of a goal's
  /// subject's lean and a little.
  static const double kGenreLean = 1.15;

  /// How much more a subject is dealt where many of its cards train one
  /// of the aims' moves: at most this, for a subject whose every card does.
  static const double kMoveLean = 1.25;

  /// A subject's moves count only where at least this share of its cards
  /// train one: a few cards here and there say nothing of the subject.
  static const double kMoveShare = 0.12;

  static final Map<String, Map<String, double>> _nudges = {};

  /// The subjects near [aims] that are not their own, and how much each
  /// is leaned: one holding their genres by [kGenreLean], one whose cards
  /// train their moves by up to [kMoveLean], the larger of the two. Worked
  /// out once a set of aims and a bank.
  static Map<String, double> aimNudges(List<Goal> aims) {
    if (aims.isEmpty) return const {};
    final List<Pill> bank = PillBank.live;
    final String key =
        '${identityHashCode(bank)}|${[for (final g in aims) g.key].join(',')}';
    final Map<String, double>? kept = _nudges[key];
    if (kept != null) return kept;
    final Set<String> own = {for (final Goal g in aims) ...g.topics};
    final Set<String> genres = {for (final Goal g in aims) ...g.genres};
    final Set<Principle> moves = {for (final Goal g in aims) ...g.moves};
    final Map<String, double> out = {};
    for (final String genre in genres) {
      final String subject = genre.split('.').first;
      if (!own.contains(subject) && kTopics.containsKey(subject)) {
        out[subject] = kGenreLean;
      }
    }
    if (moves.isNotEmpty) {
      final keyOf = {for (final e in kTopics.entries) e.value.name: e.key};
      final Map<String, int> all = {}, training = {};
      for (final Pill p in bank) {
        final String? subject = keyOf[p.topic];
        if (subject == null || own.contains(subject)) continue;
        all[subject] = (all[subject] ?? 0) + 1;
        if (moves.contains(p.principle)) {
          training[subject] = (training[subject] ?? 0) + 1;
        }
      }
      for (final MapEntry<String, int> e in training.entries) {
        final double share = e.value / all[e.key]!;
        if (share < kMoveShare) continue;
        final double lean = 1 + (kMoveLean - 1) * share;
        if (lean > (out[e.key] ?? 1)) out[e.key] = lean;
      }
    }
    if (_nudges.length > 32) _nudges.clear();
    return _nudges[key] = Map.unmodifiable(out);
  }

  /// What every gesture the phone keeps came to, card by card
  /// (lib/data/score.dart): a like, a save, a throw down, and a card held
  /// or passed over where the reads are learned from.
  Map<String, double> get _gesturePoints {
    // Every card met, in silence until something below speaks for it: the
    // ones that did go to the end, where the latest are kept.
    final Map<String, double> out = {for (final id in seenIds) id: 0};
    void say(String id, double points) =>
        out[id] = (out.remove(id) ?? 0) + points;
    readPoints(readingLog, today.millisecondsSinceEpoch ~/ 1000).forEach(say);
    void add(Iterable<String> ids, double points) {
      for (final String id in ids) {
        say(id, points);
      }
    }

    add(likedIds, kLikedPoints);
    add(savedIds, kSavedPoints);
    add(dislikedIds, kThrownPoints);
    // Opened of the reader's own choice, from a page of many: a word for
    // it, until a clearer one is said.
    add(
      reachedIds.where(
        (id) =>
            !likedIds.contains(id) &&
            !savedIds.contains(id) &&
            !dislikedIds.contains(id),
      ),
      kReachedPoints,
    );
    return out;
  }

  /// What was learned of the reader, worked out again only when a gesture,
  /// the bank or the power moved.
  Map<String, double> get _learned {
    final Map<String, double> points = _gesturePoints;
    final double power = kTastePower.value.toDouble();
    final int key = Object.hash(
      power,
      PillBank.version,
      Object.hashAll(points.keys),
      Object.hashAll(points.values),
    );
    if (_learnedKey == key) return _learnedTaste;
    final keyOf = {for (final e in kTopics.entries) e.value.name: e.key};
    _learnedKey = key;
    return _learnedTaste = Map.unmodifiable(
      learnTaste(
        points,
        PillBank.byId,
        topicKey: (p) => keyOf[p.topic],
        power: power,
      ),
    );
  }

  int? _learnedKey;
  Map<String, double> _learnedTaste = const {};

  /// The mix leaned by each subject's liking, as it was learned.
  Map<String, double> get _leanedByReading {
    final Map<String, double> learned = _learned;
    if (learned.isEmpty) return topicWeights;
    final base = topicWeights.isEmpty
        ? {for (final key in kTopicOrder) key: 1.0}
        : topicWeights;
    return {
      for (final e in base.entries)
        e.key: (e.value * math.exp(learned['topic:${e.key}'] ?? 0)).clamp(
          0.02,
          6.0,
        ),
    };
  }

  /// How much more a subject of the reader's goal is dealt.
  static const double kGoalLean = 1.5;

  /// The reader's lean on every tag value, from what they held and what
  /// they threw down: `genre:space.the_moon` to a signed amount, and the
  /// same for the strand, the era, the hook, the mood and the rest. The
  /// dealer reads it through [leanOf]; nothing here ever leaves the phone.
  Map<String, double> get taste {
    final Map<String, double> learned = _learned;
    if (learned.isEmpty && genresMore.isEmpty) return const {};
    final Map<String, double> out = {
      for (final e in learned.entries)
        if (!e.key.startsWith('topic:')) e.key: e.value,
    };
    // What the weekly suggestion was told yes to.
    for (final String g in genresMore) {
      out['genre:$g'] = (out['genre:$g'] ?? 0) + kSuggestLeanKnob.value / 100;
    }
    return out;
  }

  /// The reader's level in each subject as the day is dealt at it: measured
  /// from their answers on Astute+, as the onboarding was read on the free
  /// plan. 0 starting out, 1 some, 2 strong. Today's cards say why they are
  /// there from the same levels (lib/data/why.dart).
  Map<String, int> get dealtLevels =>
      isPlus ? measuredLevels : profile.levelsUnder(topicLevels);

  /// How many of a subject's most recent judgements decide its level, and
  /// how many there have to be before they decide anything.
  static const int kLevelSample = 8;
  static const int kLevelFloor = 4;

  /// What the reader knows of each subject, measured rather than asked.
  ///
  /// The onboarding once asked the reader to rate themselves before they
  /// had seen a card, and nothing ever updated the answer. This does: the
  /// last [kLevelSample] judgements on a subject, once there are
  /// [kLevelFloor] of them, set its level — three in four right is solid,
  /// two in five or fewer is curious, between is some — over whatever the
  /// reader said. A subject they have not been asked about keeps what they
  /// said, or where the onboarding was read to start it ([ReaderProfile]):
  /// solid for a subject claimed, some for the rest.
  Map<String, int> get measuredLevels {
    final out = profile.levelsUnder(topicLevels);
    final keyOf = {for (final e in kTopics.entries) e.value.name: e.key};
    final recent = <String, List<bool>>{};
    for (final j in judgements.reversed) {
      final String? id = j.pillId;
      if (id == null) continue;
      final String? key = keyOf[PillBank.byId(id)?.topic];
      if (key == null) continue;
      final list = recent.putIfAbsent(key, () => []);
      if (list.length < kLevelSample) list.add(j.correct);
    }
    for (final e in recent.entries) {
      if (e.value.length < kLevelFloor) continue;
      final double share = e.value.where((c) => c).length / e.value.length;
      out[e.key] = share >= 0.75
          ? 2
          : share <= 0.4
          ? 0
          : 1;
    }
    return out;
  }

  /// Records a commitment.
  ///
  /// A card can be answered again only when it has come back for review —
  /// otherwise the first answer stands, so a score cannot be retaken by
  /// reopening a card from the archive. A card whose answer a game showed
  /// before one was given ([markRevealed]) takes none.
  Future<void> recordAnswer(
    String pillId,
    String response, {
    int? confidence,
    String? reason,
  }) async {
    final existing = answers[pillId];
    if (existing != null && !isDueForReview(pillId)) return;
    // Its answer shown by a game before one was given: anything said now
    // is said knowing it, and is not taken.
    if (existing == null && revealedIds.contains(pillId)) return;

    final pill = pillById(pillId);
    final graded = pill?.isGraded ?? false;
    final right = graded && (pill?.challenge.accepts(response) ?? false);

    answers[pillId] = _scheduled(
      Answer(response, confidence: confidence, reason: reason),
      graded: graded,
      right: right,
      previous: existing,
    );

    // Right or wrong is kept for every graded card, said how sure or not:
    // the levels and the subjects are read from it. Calibration reads only
    // the ones with a confidence ([calibrated]).
    if (graded) {
      judgements.add(
        Judgement(
          confidence,
          correct: right,
          pillId: pillId,
          on: dateKey(today),
        ),
      );
    }

    await _saveAnswers();
    await _noteDay();
    Session.instance.answered();
    Analytics.capture('card answered', {
      ...cardFacts(pillId),
      'graded': graded,
      'ms_to_answer': _cardUpAt == null
          ? null
          : DateTime.now().difference(_cardUpAt!).inMilliseconds,
      // Only meaningful on a graded card; an ungraded one has nothing to be
      // right about, and the property is left off rather than sent as false.
      'correct': graded ? right : null,
      // How sure they said they were. The number, never the reason they
      // wrote beside it — that is prose, and prose stays on the phone.
      'confidence': confidence,
      'gave_reason': reason != null && reason.trim().isNotEmpty,
      'review': existing != null,
      'review_stage': existing?.stage,
      // Which option, or what number: the shape of the wrong answers is
      // what tells a trap from a slip. A number, never the reason. A side
      // taken on a debate is counted by its place too, so the card can say
      // how readers split (functions/src/scorecard.ts, crowdDetailOf).
      'response_index':
          pill?.challenge is PickOne || pill?.challenge is TakeASide
          ? int.tryParse(response)
          : null,
      'response_value':
          pill?.challenge is PickOne || pill?.challenge is TakeASide
          ? null
          : double.tryParse(response.replaceAll(',', '.')),
      'hint_available': pill?.hasHint,
    });
    await _noteClimb();
    notifyListeners();
  }

  // ── Review ────────────────────────────────────────────────────────────

  /// Works out when this card should come back.
  ///
  /// Wrong knocks it to the bottom of the ladder; right moves it up one, and
  /// past the top it retires. Ungraded cards never come back: there is
  /// nothing to get right.
  Answer _scheduled(
    Answer answer, {
    required bool graded,
    required bool right,
    Answer? previous,
  }) {
    if (!graded) return answer;

    final stage = right ? (previous?.stage ?? 0) + 1 : 0;
    if (stage >= kReviewLadder.length) {
      return answer.copyWith(stage: stage, clearDue: true);
    }
    final due = dayShift(today, kReviewLadder[stage]);
    return answer.copyWith(stage: stage, dueOn: dateKey(due));
  }

  bool isDueForReview(String pillId) => _dueBy(pillId, today);

  bool _dueBy(String pillId, DateTime on) {
    final due = answers[pillId]?.dueOn;
    if (due == null) return false;
    return due.compareTo(dateKey(on)) <= 0;
  }

  /// The cards to bring back, oldest due first.
  ///
  /// A card that came due is returned as a *different instance of the same
  /// principle* wherever one exists. Meeting the identical card again tests
  /// whether you remember that card; meeting base-rate neglect in a context
  /// you have not seen tests whether you learned base rates — and only the
  /// second is what transfer means.
  List<Pill> get dueReviews => _reviewsDue(today);

  /// The cards that came due and found no room in the five. They stay due,
  /// and the finished day no longer points at them.
  List<Pill> get reviewsWaiting {
    final dealt = todaysDeck.map((p) => p.id).toSet();
    return dueReviews.where((p) => !dealt.contains(p.id)).toList();
  }

  /// The cards that came due and found no room in the five, each with the
  /// answer that sent it back: how long it waited and whether it was right
  /// last time, which is what Explore's Came back shelf says on each.
  List<({Pill card, Answer last})> get reviewsWaitingWithAnswers {
    final dealt = todaysDeck.map((p) => p.id).toSet();
    return [
      for (final r in _dueWithAnswers(today))
        if (!dealt.contains(r.card.id)) r,
    ];
  }

  /// The same, for a day that has not started: what [on] will bring back.
  List<Pill> _reviewsDue(DateTime on) => [
    for (final r in _dueWithAnswers(on)) r.card,
  ];

  List<({Pill card, Answer last})> _dueWithAnswers(DateTime on) {
    final due = <({Pill card, Answer last})>[];
    final claimed = <String>{};

    final entries = answers.entries.where((e) => _dueBy(e.key, on)).toList()
      ..sort((a, b) => a.value.dueOn!.compareTo(b.value.dueOn!));

    for (final e in entries) {
      final original = PillBank.live.where((p) => p.id == e.key).firstOrNull;
      if (original == null) continue;
      final pick = _freshInstanceOf(original, claimed, on);
      // A card about a place comes back only to a reader who still lives
      // there; one who moved meets its principle in another card, or not.
      if (!reachesReader(pick, place)) continue;
      claimed.add(pick.id);
      due.add((card: pick, last: e.value));
    }
    return due;
  }

  /// How many of today's five came at random: neither chosen for the reader
  /// nor back for another go nor about where they live.
  int get randomToday => [
    for (final Pill p in todaysDeck.take(kPillsPerDay))
      if (!ownIdsToday.contains(p.id) &&
          !reviewIdsToday.contains(p.id) &&
          !p.isAboutAPlace)
        p,
  ].length;

  /// How many of tomorrow's five will come at random, as the morning will
  /// deal them ([tomorrowsDeck]): what the card after the fifth says of
  /// tomorrow (lib/state/sixth_line.dart).
  int get randomTomorrow {
    final (:cards, :own) = _dayToCome(dayShift(today, 1));
    return [
      for (final Pill p in cards.take(kPillsPerDay))
        if (!own.contains(p.id) && !p.isAboutAPlace) p,
    ].length;
  }

  // ── Explore's end, for a free reader (`explore.freeCards`) ────────────

  /// The cards a reader on the free plan reads in a day, beyond the day's
  /// five, before Explore's endless flow ends on a card that names Astute+
  /// (lib/explore/blocks/core/feed_cap.dart). Nought, as built: no end. A
  /// soft end: what is on the page stays open, and the shelves above it
  /// are as they were.
  static const RemoteNumber kExploreFreeCardsKnob = RemoteNumber(
    'explore.freeCards',
    fallback: 0,
    min: 0,
    max: 500,
  );

  /// Cards first read today beyond today's five, wherever they were read.
  int get readBeyondFiveToday {
    final Set<String> five = {
      for (final Pill p in todaysDeck.take(kPillsPerDay)) p.id,
    };
    return [
      for (final String id in readDays[dateKey(today)] ?? const <String>[])
        if (!five.contains(id)) id,
    ].length;
  }

  /// Whether Explore's endless flow has ended for today: on the free plan,
  /// with an end set, once the cards read beyond the five have reached it.
  bool get exploreCapped {
    if (isPlus) return false;
    final int cap = kExploreFreeCardsKnob.value;
    return cap > 0 && readBeyondFiveToday >= cap;
  }

  /// Tomorrow's cards, dealt the way tomorrow will deal them, and in the
  /// order the morning will show them ([_asOpened]).
  ///
  /// The dealer is deterministic in the date and the reading history, and
  /// once a day is done the history is exactly what tomorrow will see — so
  /// tonight can say what opens the morning and the morning will agree: the
  /// first evening's card, the reminder's question and the first card of
  /// the day are one and the same.
  List<Pill> get tomorrowsDeck => _dayToCome(dayShift(today, 1)).cards;

  /// A day still to come, as far as tonight can tell: its five in the order
  /// they will be met, and which of them are the reader's own. Tomorrow is
  /// the server's when the evening's ask came back; any other is the
  /// phone's own deal, for a reader who has been away since.
  ({List<Pill> cards, Set<String> own}) _dayToCome(DateTime day) {
    final ServedDay? kept = daysBetween(today, day) == 1
        ? _servedTomorrow
        : null;
    // Not an Astute+ day for a morning the free plan will deal: the gift's
    // last evening, whose server still had the gift (see _startNewDay).
    if (kept != null &&
        !dealtHere(day) &&
        (plusOn(day) || kept.own.length < kPillsPerDay)) {
      final List<Pill> five = _asOpened(day, kept.cards, keep: kept.reviews);
      return (cards: five, own: _ownAfterLoves(kept.own, kept.cards, five));
    }
    final List<Pill> reviews = _reviewsDue(day);
    final Deal deal = _deal(
      day,
      exclude: {...seenIds, ...todaysDeck.map((p) => p.id)},
      reviews: reviews,
      own: ownCardsOn(day),
    );
    final List<Pill> five = _asOpened(
      day,
      deal.cards,
      keep: {for (final Pill p in reviews) p.id},
    );
    return (cards: five, own: _ownAfterLoves(deal.own, deal.cards, five));
  }

  /// [day]'s five as the reader meets them, from what the dealer or the
  /// server gave: the subjects they love in it ([_withLoves]), the order of
  /// a day ([_inRoles]; the first days keep the order they were chosen in),
  /// and the subject they picked first at its head ([_lovedFirst]). One
  /// road for today and for every day to come, so what is said tonight of
  /// tomorrow is what tomorrow opens on.
  List<Pill> _asOpened(
    DateTime day,
    List<Pill> dealt, {
    Set<String> keep = const {},
  }) {
    final List<Pill> five = _withLoves(day, dealt, keep: keep);
    return _lovedFirst(dealtHere(day) ? five : _inRoles(five));
  }

  /// How many of a day's five are of the subjects the reader loves, at
  /// the least: what a reader said outright is worth more than anything
  /// read off their taps, so no day goes by without it.
  static const int kLovedADay = 2;

  /// [cards] with a card of a loved subject put in for one that came at
  /// random, until the day holds [kLovedADay] of them (one a subject, as
  /// far as the loves go round). The cards in [keep] — the reader's own, a
  /// review — and a card about their place are never the ones to go, and
  /// the card that comes in asks when the one that goes did, so the day
  /// keeps its shape. As it came when nothing is loved, or nothing unread
  /// of those subjects is left.
  ///
  /// The first of them is worth any card; the second only one at least as
  /// good as the card it takes the place of ([kGoodFirst]): a day of good
  /// cards never gives one up for a card nobody has judged, and the day's
  /// loved card stays one ([kLovedDaily]).
  List<Pill> _withLoves(
    DateTime day,
    List<Pill> cards, {
    Set<String> keep = const {},
  }) {
    if (lovedTopics.isEmpty || cards.length < kPillsPerDay) return cards;
    final Map<String, String> keyOf = {
      for (final e in kTopics.entries) e.value.name: e.key,
    };
    bool loved(Pill p) => lovedTopics.contains(keyOf[p.topic]);
    final List<Pill> out = [...cards];
    final int want = math.min(kLovedADay, lovedTopics.length);
    bool strandOn(String strand) =>
        !strandsOff.contains(strand) &&
        !genresOff.contains(strand.substring(0, strand.lastIndexOf('.')));
    final bool early = dayNumberOf(day) < kShowcaseDays;
    final bool goodFirst = kGoodFirst.on(_here);
    // A day still to come never takes a card of today's.
    final Set<String> gone = {
      ...seenIds,
      if (dateKey(day) != dateKey(today)) ...todaysDeck.map((p) => p.id),
    };
    while (out.where(loved).length < want) {
      // The loved subject the day has least of, the first picked first.
      final Map<String, int> held = {for (final String k in lovedTopics) k: 0};
      for (final Pill p in out.where(loved)) {
        held[keyOf[p.topic]!] = held[keyOf[p.topic]!]! + 1;
      }
      final List<String> order = [...lovedTopics]
        ..sort((a, b) => held[a]!.compareTo(held[b]!));
      // The last card that came at random goes.
      final int at = out.lastIndexWhere(
        (p) => !loved(p) && !keep.contains(p.id) && !p.isAboutAPlace,
      );
      if (at < 0) break;
      final Pill going = out[at];
      final Set<String> taken = {...gone, ...out.map((p) => p.id)};
      final int most = kLovedDaily.value;
      final bool spare =
          early ||
          most == 0 ||
          out.where((p) => p != going && markOf(p) >= 2).length < most;
      // How good a card is here: a loved one past the day's own waits.
      int goodness(Pill p) =>
          !goodFirst || markOf(p) <= 0 || (markOf(p) >= 2 && !spare) ? 0 : 1;
      final bool any = !goodFirst || !out.any(loved);
      Pill? coming;
      for (final String key in order) {
        // One that asks as the card going did, and a drawn one before one
        // of words alone; the same card for the same day, whatever else.
        int first = -1;
        int seed = 0;
        for (final Pill p in _cardsOf(kTopics[key]?.name)) {
          if (taken.contains(p.id) ||
              !dealableOn(p, day) ||
              p.isAboutAPlace ||
              p.challenge is TakeASide ||
              (early && (p.mature || p.mood == 'dark')) ||
              (p.strands.isNotEmpty && !p.strands.any(strandOn)) ||
              !p.buildsOn.every(seenIds.contains) ||
              (!any && goodness(p) < math.min(1, markOf(going)))) {
            continue;
          }
          final int rank =
              (p.asksSomething == going.asksSomething ? 4 : 0) +
              goodness(p) * 2 +
              (p.hasPage && (!goodFirst || goodness(p) > 0) ? 1 : 0);
          if (rank < first) continue;
          final int hash = stableHash('${dateKey(day)}:${p.id}');
          if (rank > first || hash < seed) {
            coming = p;
            first = rank;
            seed = hash;
          }
        }
        if (coming != null) break;
      }
      if (coming == null) break;
      out[at] = coming;
    }
    return out;
  }

  /// The bank's cards of the subject cards name [topic], kept until the bank
  /// changes: a fortnight of days to come is dealt after every card read.
  static List<Pill> _cardsOf(String? topic) {
    if (!identical(_filedBank, PillBank.cards)) {
      _filedBank = PillBank.cards;
      _filed = <String, List<Pill>>{};
      for (final Pill p in PillBank.cards) {
        (_filed[p.topic] ??= <Pill>[]).add(p);
      }
    }
    return _filed[topic] ?? const [];
  }

  static List<Pill>? _filedBank;
  static Map<String, List<Pill>> _filed = const {};

  /// The reader's own cards of a day once [_withLoves] has been through
  /// what was [dealt]: those still among the day's [five], and the loved
  /// ones that came in.
  Set<String> _ownAfterLoves(
    Set<String> own,
    List<Pill> dealt,
    List<Pill> five,
  ) {
    final Set<String> before = {for (final p in dealt) p.id};
    return {
      for (final p in five)
        if (own.contains(p.id) || !before.contains(p.id)) p.id,
    };
  }

  /// A day with a card of a subject the reader loves at its head, the
  /// subject picked first before the second: a reader who has just said
  /// what they love opens on it, not on whatever the day's arrangement
  /// happened to lead with. As it came when nothing is loved, or no card of
  /// the five is.
  List<Pill> _lovedFirst(List<Pill> cards) {
    if (cards.isEmpty || lovedTopics.isEmpty) return cards;
    for (final String key in lovedTopics) {
      final String? name = kTopics[key]?.name;
      final int at = cards.indexWhere((p) => p.topic == name);
      if (at < 0) continue;
      return at == 0
          ? cards
          : [cards[at], ...cards.take(at), ...cards.skip(at + 1)];
    }
    return cards;
  }

  /// The day's five in the order of a day (arrangeByRoles): what is most
  /// the reader's by subject and by taste opens and nears the end, what
  /// is least theirs sits in the middle.
  List<Pill> _inRoles(List<Pill> cards) {
    final Map<String, double> weights = leanedWeights;
    final Map<String, double> lean = taste;
    final keyOf = {for (final e in kTopics.entries) e.value.name: e.key};
    return arrangeByRoles(
      cards,
      (p) => (weights[keyOf[p.topic]] ?? 1) * leanOf(p, lean),
    );
  }

  /// Tomorrow as the server dealt it, when the evening's ask came back.
  /// Read synchronously off the last answer kept in memory.
  ServedDay? servedTomorrow;

  /// [servedTomorrow] while it is still tomorrow: an app left open overnight
  /// holds, in the morning, an answer that is today's.
  ServedDay? get _servedTomorrow {
    final ServedDay? kept = servedTomorrow;
    return kept != null && kept.date == dateKey(dayShift(today, 1))
        ? kept
        : null;
  }

  /// From this hour of the reader's day the server deals their tomorrow on
  /// its own (PREPARE_TOMORROW_FROM in functions/src/serve.ts), and so the
  /// phone asks for it too.
  static const int kTomorrowFrom = 17;

  bool _askingTomorrow = false;

  /// Tomorrow, asked for whenever the app goes out of sight or comes back
  /// from the late afternoon on, so the morning opens on what the phone
  /// already holds, the first card at once, as a feed opens on its first
  /// post, and not on a request to a server. Not earlier: the server keeps
  /// the first deal of a day, and a morning's ask would deal tomorrow from a
  /// day barely begun. Asked until it comes back, then kept.
  Future<void> askTomorrowIfDue({DateTime? now}) async {
    if (!ready || _servedTomorrow != null) return;
    if ((now ?? DateTime.now()).hour < kTomorrowFrom) return;
    await _askTomorrow();
  }

  /// Asks the server for tomorrow, today's trace first, keeps the answer, and
  /// fetches the pages of its first free cards, so the morning's first card
  /// comes up drawn.
  Future<void> _askTomorrow() async {
    // A first day's tomorrow is the opening's, dealt on the phone, and so is
    // the rest of the first week: there is nothing to ask for.
    if (_askingTomorrow || dealtHere(dayShift(today, 1))) return;
    _askingTomorrow = true;
    try {
      await Trace.instance.flush();
      final ServedDay? day = await Served.instance.prefetch(dayShift(today, 1));
      if (day == null) return;
      servedTomorrow = day;
      CardPages.instance.warm(day.cards.where((p) => p.hasPage).take(3));
      notifyListeners();
      // The reminder and the widget were written from the phone's own guess
      // at tomorrow: they say the card it will open on.
      unawaited(refreshDailyReminder());
      unawaited(refreshHomeWidget());
    } finally {
      _askingTomorrow = false;
    }
  }

  /// How many days after today have their cards' drawings put on the phone
  /// before they come (`pages.daysAhead`), so a day opened with no signal
  /// is drawn like any other.
  static const RemoteNumber pagesDaysAhead = RemoteNumber(
    'pages.daysAhead',
    fallback: 3,
    min: 0,
    max: 7,
  );

  bool _keepingPages = false;

  /// Puts on the phone the drawings of today's cards and of the days after
  /// it, as far as today can tell what they will deal.
  Future<void> keepPagesAhead() async {
    if (!ready || _keepingPages) return;
    _keepingPages = true;
    try {
      await CardPages.instance.keep([
        ...todaysDeck,
        for (int i = 1; i <= pagesDaysAhead.value; i++)
          ...i == 1 ? tomorrowsDeck : _deckAhead(dayShift(today, i)),
      ]);
    } finally {
      _keepingPages = false;
    }
  }

  /// True when tomorrow is the morning after a full week kept, and so has
  /// three cards of the reader's own instead of two. Astute+ has five every
  /// day, so there it is nothing to say.
  bool get tomorrowIsRewarded =>
      !isPlus && liveStreak > 0 && liveStreak % 7 == 0;

  /// The card a morning opens on — for the reminder that quotes it and the
  /// widget that shows it: the first of that day's five, in the order the
  /// morning will show them ([_asOpened]) to a reader who has been away
  /// since tonight, which is the reader a reminder is for. So the evening's
  /// "tomorrow", the reminder's question and the card the app opens on are
  /// the same one. The calendar's question only when there is no deck to
  /// open on.
  ///
  /// Never the card about where the reader lives: a reminder lands on a
  /// lock screen and the widget sits on a home screen, where anyone can
  /// read them, and that card would say where the reader's home is.
  Pill leadOn(DateTime day) {
    final List<Pill> deck = dateKey(day) == dateKey(today)
        ? todaysDeck
        : _deckAhead(day);
    return deck.where((p) => !p.isAboutAPlace).firstOrNull ??
        questionOfTheDay(day);
  }

  /// The card a reminder on [day] quotes: [leadOn], and on a day begun and
  /// not finished the next card to read, never one already read — as on the
  /// first evening, whose first cards are read in the start itself
  /// (lib/start/start_taste.dart).
  Pill nudgeOn(DateTime day) => dateKey(day) == dateKey(today)
      ? todaysDeck
                .skip(todayIndex)
                .where((p) => !p.isAboutAPlace)
                .firstOrNull ??
            leadOn(day)
      : leadOn(day);

  /// Another card teaching the same principle that the reader has not met,
  /// or the original when the principle has only the one instance.
  Pill _freshInstanceOf(Pill original, Set<String> claimed, DateTime on) {
    if (!original.principle.isReal) return original;

    final siblings = PillBank.cards
        .where(
          (p) =>
              p.principle == original.principle &&
              p.id != original.id &&
              !claimed.contains(p.id) &&
              !answers.containsKey(p.id),
        )
        .toList();
    if (siblings.isEmpty) return original;

    // Deterministic per day, so the deck does not shuffle under the reader.
    siblings.sort((a, b) => a.id.compareTo(b.id));
    final seed = dateKey(on).hashCode.abs() + original.id.hashCode.abs();
    return siblings[seed % siblings.length];
  }

  // ── Mastery ───────────────────────────────────────────────────────────

  /// How the reader is doing on one principle, across every context of it
  /// they have met.
  Mastery masteryOf(Principle principle) {
    var met = 0;
    var right = 0;
    for (final e in _graded) {
      if (e.key.principle != principle) continue;
      met++;
      if (e.key.challenge.accepts(e.value.response)) right++;
    }
    final total = PillBank.cards.where((p) => p.principle == principle).length;
    return Mastery(principle, met: met, right: right, contexts: total);
  }

  /// Every principle the reader has met, weakest first — the ones worth
  /// putting in front of them again.
  List<Mastery> get masteryByWeakness {
    final out = [
      for (final principle in Principle.values)
        if (principle.isReal) masteryOf(principle),
    ]..removeWhere((m) => m.met == 0);
    out.sort((a, b) => a.share.compareTo(b.share));
    return out;
  }

  // ── Calibration ───────────────────────────────────────────────────────

  /// One confidence level, and how it actually went.
  Iterable<CalibrationBucket> get calibration sync* {
    for (final level in kConfidenceLevels) {
      var count = 0;
      var right = 0;
      for (final j in judgements) {
        if (j.confidence != level) continue;
        count++;
        if (j.correct) right++;
      }
      if (count > 0) yield CalibrationBucket(level, count, right);
    }
  }

  int get calibratedAnswers =>
      judgements.where((j) => j.confidence != null).length;

  /// A first reading of how sure against how right, while there are too
  /// few answers to measure it ([kEarlyReadingFrom] to one under
  /// [kCalibrationFloor]): the level said most often, the higher of two said
  /// as often, and how it went. Null outside those, and while the server
  /// holds it back ([kEarlyReadingFlag]); the profile and the journey then
  /// say how many more answers it takes, as they did.
  EarlyReading? get earlyReading {
    if (!kEarlyReadingFlag.on(_here)) return null;
    final List<CalibrationBucket> levels = calibration.toList();
    final int n = levels.fold<int>(0, (a, b) => a + b.count);
    if (n < kEarlyReadingFrom || n >= kCalibrationFloor) return null;
    final CalibrationBucket most = levels.reduce(
      (a, b) =>
          b.count > a.count || (b.count == a.count && b.said > a.said) ? b : a,
    );
    return EarlyReading(
      level: most.said,
      count: most.count,
      right: most.right,
      answers: n,
    );
  }

  /// The first reading under the floor (`calibration.early`): on as built,
  /// so the profile and the journey say what the first answers came to; the
  /// server can hold it back, and they wait for twelve again.
  static const RemoteFlag kEarlyReadingFlag = RemoteFlag(
    'calibration.early',
    fallback: true,
  );

  /// Whether the server lets the first reading be said.
  bool get earlyReadingOn => kEarlyReadingFlag.on(_here);

  /// How the gap between confidence and accuracy has moved across the run.
  ///
  /// Judgements are append-only and kept in order, so the earliest window and
  /// the most recent one can be compared without storing a date against each
  /// answer. Null until there are two full windows: before that, a "trend" is
  /// just the last few answers wearing a serious word.
  Trend? get trend {
    const window = 10;
    final said = calibrated;
    if (said.length < window * 2) return null;
    return Trend(
      early: _gapOver(said.take(window)),
      recent: _gapOver(said.skip(said.length - window)),
      window: window,
    );
  }

  static double _gapOver(Iterable<Judgement> run) {
    var claimed = 0.0;
    var right = 0;
    var n = 0;
    for (final j in run) {
      claimed += j.confidence!;
      if (j.correct) right++;
      n++;
    }
    if (n == 0) return 0;
    return claimed / n - right * 100 / n;
  }

  /// How far the reader's confidence sits from their accuracy, in points.
  /// Positive means overconfident — the usual direction. Null until there
  /// are [kCalibrationFloor] answers to say it from, the same floor the
  /// journey keeps: one answer said at 90% and missed is not "overconfident
  /// by 90 points", and the profile used to say exactly that.
  double? get overconfidence {
    final said = sureAgainstRight;
    return said == null ? null : said.sure - said.right;
  }

  /// [overconfidence] in whole points, as the two numbers it is the
  /// distance between are shown: 69% sure and right 56% of the time is
  /// thirteen everywhere. Rounded at the end instead, Profile said twelve
  /// and the journey thirteen, of the same answers.
  int? get overconfidencePoints {
    final said = sureAgainstRight;
    return said == null ? null : said.sure.round() - said.right.round();
  }

  /// The two numbers [overconfidence] is the distance between, in percent:
  /// how sure the reader says they are, on average over every judgement,
  /// and how often they turned out right. Null under the same floor, for
  /// the same reason. The paywall says them to a reader who has them,
  /// because "80% sure, right 62% of the time" is the reader's own and a
  /// gap of eighteen points is a statistic.
  ({double sure, double right})? get sureAgainstRight {
    final said = calibrated;
    if (said.length < kCalibrationFloor) return null;
    var claimed = 0.0;
    var right = 0;
    for (final j in said) {
      claimed += j.confidence!;
      if (j.correct) right++;
    }
    final n = said.length;
    return (sure: claimed / n, right: right / n * 100);
  }

  bool isSaved(String pillId) => savedIds.contains(pillId);

  bool onBookList(String bookId) => bookListIds.contains(bookId);

  /// Puts a book on the reader's list to read later, or takes it off.
  Future<void> toggleBookList(String bookId) async {
    final bool had = bookListIds.remove(bookId);
    if (!had) bookListIds.insert(0, bookId);
    await _prefs.setStringList(_kBookListIds, bookListIds);
    Analytics.capture(had ? 'book unlisted' : 'book listed', {
      'book': bookId,
      'list_size': bookListIds.length,
    });
    notifyListeners();
  }

  Future<void> toggleSaved(String pillId) async {
    final bool had = savedIds.contains(pillId);
    if (had) {
      savedIds.remove(pillId);
    } else {
      savedIds.insert(0, pillId);
      reached(pillId);
      unawaited(Tallies.instance.held(pillId));
    }
    await _prefs.setStringList(_kSavedIds, savedIds);
    Analytics.capture(had ? 'pill unsaved' : 'pill saved', {
      ...cardFacts(pillId),
      'shelf_size': savedIds.length,
    });
    notifyListeners();
  }

  /// Puts a pill back where it was — the undo behind the "removed" message.
  Future<void> restoreSaved(String pillId, int at) async {
    if (savedIds.contains(pillId)) return;
    savedIds.insert(at.clamp(0, savedIds.length), pillId);
    await _prefs.setStringList(_kSavedIds, savedIds);
    Analytics.capture('pill unsave undone', cardFacts(pillId));
    notifyListeners();
  }

  bool isLiked(String pillId) => likedIds.contains(pillId);

  /// A card held down. Liking one that was thrown down takes the throw
  /// back: the reader has changed their mind, and the newer word stands.
  Future<void> toggleLiked(String pillId) async {
    final bool had = likedIds.contains(pillId);
    if (had) {
      likedIds.remove(pillId);
    } else {
      likedIds.insert(0, pillId);
      reached(pillId);
      if (!heldOnce) {
        heldOnce = true;
        await _prefs.setBool(_kHeldOnce, true);
      }
      unawaited(Tallies.instance.held(pillId));
      dislikedIds.remove(pillId);
      await _prefs.setStringList(_kDislikedIds, dislikedIds);
    }
    await _prefs.setStringList(_kLikedIds, likedIds);
    Analytics.capture(had ? 'pill unliked' : 'pill liked', {
      ...cardFacts(pillId),
      'shelf_size': likedIds.length,
    });
    notifyListeners();
  }

  Future<void> restoreLiked(String pillId, int at) async {
    if (likedIds.contains(pillId)) return;
    likedIds.insert(at.clamp(0, likedIds.length), pillId);
    await _prefs.setStringList(_kLikedIds, likedIds);
    Analytics.capture('pill unlike undone', cardFacts(pillId));
    notifyListeners();
  }

  bool hasSaid(String pillId) => saidIds.contains(pillId);

  /// Marks a card as said out loud. Newest first, and never unsaid: it
  /// either left the phone or it did not.
  Future<void> markSaid(String pillId) async {
    if (saidIds.contains(pillId)) return;
    saidIds.insert(0, pillId);
    unawaited(Tallies.instance.held(pillId));
    await _prefs.setStringList(_kSaidIds, saidIds);
    // The one thing the app is actually for: a card that left the phone and
    // was said to somebody. If any number here is the north star, it is this.
    Analytics.capture('pill said', {
      ...cardFacts(pillId),
      'said_total': saidIds.length,
    });
    notifyListeners();
  }

  /// The moves the reader has down: a principle met in at least two
  /// contexts and got right more often than not. What "something you can
  /// explain" means here, counted rather than claimed.
  int get movesDown =>
      masteryByWeakness.where((m) => m.isSettled && m.share >= 0.5).length;

  bool isDisliked(String pillId) => dislikedIds.contains(pillId);

  /// A card thrown down: less of this. It leaves the liked shelf if it
  /// was on it, for the same reason a like takes a throw back.
  Future<void> dislike(String pillId) async {
    if (dislikedIds.contains(pillId)) return;
    dislikedIds.insert(0, pillId);
    likedIds.remove(pillId);
    lessSignals = [...lessSignals.where((id) => id != pillId), pillId];
    unawaited(_prefs.setStringList(_kLessSignals, lessSignals));
    await _prefs.setStringList(_kDislikedIds, dislikedIds);
    await _prefs.setStringList(_kLikedIds, likedIds);
    Analytics.capture('pill disliked', {
      ...cardFacts(pillId),
      'disliked_total': dislikedIds.length,
    });
    notifyListeners();
  }

  /// The undo behind "less like this".
  Future<void> undislike(String pillId) async {
    if (!dislikedIds.remove(pillId)) return;
    if (lessSignals.remove(pillId)) {
      unawaited(_prefs.setStringList(_kLessSignals, lessSignals));
    }
    await _prefs.setStringList(_kDislikedIds, dislikedIds);
    Analytics.capture('pill dislike undone', cardFacts(pillId));
    notifyListeners();
  }

  // ── Less of this, more of that ────────────────────────────────────────

  /// Whether the swipe-down hint may show at all (`less.hint`).
  static const RemoteFlag kLessHintFlag = RemoteFlag(
    'less.hint',
    fallback: true,
  );

  /// The day of the install, counted from 1, the hint shows on or after
  /// (`less.hintDay`): the second, when the deck is no longer new.
  static const RemoteNumber kLessHintDay = RemoteNumber(
    'less.hintDay',
    fallback: 2,
    min: 1,
    max: 30,
  );

  /// Whether "we got it" follows enough swipes down (`less.understood`).
  static const RemoteFlag kUnderstoodFlag = RemoteFlag(
    'less.understood',
    fallback: true,
  );

  /// How many swipes down bring "we got it" (`less.understoodAfter`).
  static const RemoteNumber kUnderstoodAfter = RemoteNumber(
    'less.understoodAfter',
    fallback: 3,
    min: 2,
    max: 12,
  );

  /// Days "we got it" keeps quiet for once it has shown
  /// (`less.understoodGapDays`).
  static const RemoteNumber kUnderstoodGapDays = RemoteNumber(
    'less.understoodGapDays',
    fallback: 7,
    min: 0,
    max: 60,
  );

  /// What "we got it" leaves of the subject's weight, in percent
  /// (`less.cutPct`).
  static const RemoteNumber kLessCutPct = RemoteNumber(
    'less.cutPct',
    fallback: 50,
    min: 10,
    max: 90,
  );

  /// Whether the weekly suggestion shows (`suggest.weekly`).
  static const RemoteFlag kSuggestFlag = RemoteFlag(
    'suggest.weekly',
    fallback: true,
  );

  /// Days between two suggestions (`suggest.gapDays`).
  static const RemoteNumber kSuggestGapDays = RemoteNumber(
    'suggest.gapDays',
    fallback: 7,
    min: 3,
    max: 60,
  );

  /// Cards of one genre read to the end in the week before it is suggested
  /// (`suggest.minFinished`).
  static const RemoteNumber kSuggestMinFinished = RemoteNumber(
    'suggest.minFinished',
    fallback: 3,
    min: 1,
    max: 20,
  );

  /// How much a genre told yes to leans its cards, in hundredths of a taste
  /// lean (`suggest.leanPct`): 100 is about a like on the genre.
  static const RemoteNumber kSuggestLeanKnob = RemoteNumber(
    'suggest.leanPct',
    fallback: 100,
    min: 5,
    max: 200,
  );

  /// What the first run's loves leave of every other subject on the wheel,
  /// in percent (`loves.seedPct`): 50 is the old "twice as much".
  static const RemoteNumber kLovesSeedPct = RemoteNumber(
    'loves.seedPct',
    fallback: 50,
    min: 10,
    max: 100,
  );

  /// Whether the swipe-down hint is due: once, from its day on.
  bool get lessHintDue =>
      onboarded &&
      !lessHintSeen &&
      daysSinceInstall + 1 >= kLessHintDay.value &&
      kLessHintFlag.on(_here);

  Future<void> markLessHintSeen() async {
    if (lessHintSeen) return;
    lessHintSeen = true;
    await _prefs.setBool(_kLessHintSeen, true);
    Analytics.capture('less hint seen', const {});
    notifyListeners();
  }

  String? _subjectOf(String pillId) {
    final String? name = PillBank.byId(pillId)?.topic;
    for (final e in kTopics.entries) {
      if (e.value.name == name) return e.key;
    }
    return null;
  }

  /// The subject a card is in, by topic key.
  String? subjectOfCard(String pillId) => _subjectOf(pillId);

  /// "Less of this?", when enough swipes down are in: the subject to deal
  /// less of, about how many of its cards a month brings before and after,
  /// and the subjects on the wheel. Null while nothing would change: a
  /// screen that says less and shows the same number says nothing (owner,
  /// 25 December 2026).
  ({String less, int before, int after, List<String> wheel})? get understood {
    if (lessSignals.length < kUnderstoodAfter.value) return null;
    if (!kUnderstoodFlag.on(_here)) return null;
    final DateTime? last = _dateOf(understoodOn);
    if (last != null && daysBetween(last, today) < kUnderstoodGapDays.value) {
      return null;
    }
    final String? less = mostSaid([
      for (final id in lessSignals) ?_subjectOf(id),
    ]);
    if (less == null) return null;
    final Map<String, double> now = leanedWeights.isEmpty
        ? {for (final k in pickedTopics) k: 1.0}
        : leanedWeights;
    final Map<String, int> was = shareOf(now, cards: kMonthCards);
    final int before = was[less] ?? 0;
    // Never none: it is dealt less, still now and then.
    final int after = math.max(
      1,
      shareOf(cutTo(now, less, kLessCutPct.value), cards: kMonthCards)[less] ??
          0,
    );
    if (after >= before) return null;
    return (less: less, before: before, after: after, wheel: was.keys.toList());
  }

  /// "We got it" answered: [keep] puts the cut on the wheel itself; either
  /// way the count starts again.
  Future<void> answerUnderstood({required bool keep}) async {
    final String? less = understood?.less;
    lessSignals = [];
    understoodOn = dateKey(today);
    unawaited(_prefs.setString(_kUnderstoodOn, understoodOn));
    await _prefs.setStringList(_kLessSignals, lessSignals);
    if (keep && less != null) {
      final Map<String, double> base = topicWeights.isEmpty
          ? {
              for (final k in pickedTopics)
                if (k != 'thinking') k: 1.0,
            }
          : topicWeights;
      if (base.containsKey(less)) {
        await setTopicMix(cutTo(base, less, kLessCutPct.value));
      }
    }
    Analytics.capture('less understood', {'subject': ?less, 'kept': keep});
    notifyListeners();
  }

  /// This week's suggestion, when one is due: the genre most read to the
  /// end in the last seven days, not suggested in [kSuggestGapDays], not
  /// told no, not already asked for.
  ({String genre, int n})? get weeklySuggestion {
    if (!kSuggestFlag.on(_here)) return null;
    final DateTime? last = _dateOf(suggestOn);
    if (last != null &&
        suggestOn != dateKey(today) &&
        daysBetween(last, today) < kSuggestGapDays.value) {
      return null;
    }
    final int since =
        today.subtract(const Duration(days: 7)).millisecondsSinceEpoch ~/ 1000;
    final pick = mostFinished(
      readingLog,
      sinceSec: since,
      min: kSuggestMinFinished.value,
      genreOf: (id) => PillBank.byId(id)?.genre,
      skip: {...suggestSkip, ...genresMore, ...genresOff},
    );
    if (pick == null || genreById(pick.genre) == null) return null;
    // Seen today: kept for the rest of the day, then the gap runs.
    if (suggestOn != dateKey(today)) {
      suggestOn = dateKey(today);
      unawaited(_prefs.setString(_kSuggestOn, suggestOn));
      Analytics.capture('suggestion shown', {'genre': pick.genre});
    }
    return pick;
  }

  /// The weekly suggestion answered: [yes] leans the genre ([taste]).
  Future<void> answerSuggestion(String genre, {required bool yes}) async {
    if (yes) {
      genresMore = {...genresMore, genre};
      await _prefs.setStringList(_kGenresMore, genresMore.toList());
    } else {
      suggestSkip = {...suggestSkip, genre};
      await _prefs.setStringList(_kSuggestSkip, suggestSkip.toList());
    }
    Analytics.capture('suggestion answered', {'genre': genre, 'yes': yes});
    notifyListeners();
  }

  /// The loves as weights on the wheel ([seededBy]), once per answer;
  /// [before] is the loves it was seeded for last, none the first time.
  Future<void> _seedLoves(
    List<String> loved, {
    List<String> before = const [],
  }) async {
    await _prefs.setBool(_kLovesSeeded, true);
    if (loved.isEmpty) return;
    final Map<String, double> seeded = seededBy(
      topicWeights,
      loved,
      keys: [
        for (final k in pickedTopics)
          if (k != 'thinking') k,
      ],
      pct: kLovesSeedPct.value,
      before: before,
    );
    if (seeded.isEmpty) return;
    topicWeights = seeded;
    await _prefs.setString(_kTopicWeights, jsonEncode(topicWeights));
  }

  // ── Onboarding & settings ─────────────────────────────────────────────

  Future<void> setTopics(Set<String> topics) async {
    pickedTopics = topics;
    await _prefs.setStringList(_kTopics, topics.toList());
    // The mix only takes effect on pills not yet dealt: re-dealing a day in
    // progress would drop what the reader is part-way through. Leave today's
    // remaining cards alone and let tomorrow follow the new mix.
    notifyListeners();
  }

  /// The app open on a new day of this phone, for the first run's steps
  /// (lib/measure/first_steps.dart): its first open, or the next day.
  Future<void> _noteOpened() => FirstSteps.instance.opened(
    onboarded: onboarded,
    installedOn: installedOn,
    today: today,
  );

  /// The first day's five, dealt from what the reader has said so far, for
  /// the start that plays the first of them among its own pages
  /// (lib/start/): three of the five are read there, and the day goes on
  /// from the fourth when the reader gets to it ([completeOnboarding] never
  /// deals again a day begun).
  Future<void> openFirstMorning() async {
    await _dealFirstMorningAgain();
    if (_dayUnsaid) _sayDayStarted();
    notifyListeners();
  }

  /// The start written as one piece, from the welcome to the first day
  /// (lib/start/start_flow.dart), in place of the steps it took over from
  /// (lib/screens/intro_screen.dart and those after it), which are all still
  /// here: the server turns it off, and the first run is as it was.
  static const RemoteFlag kStartFlag = RemoteFlag('start.new', fallback: true);

  /// The developer tools' and the tests' own say on [kStartFlag].
  static bool? startForced;

  bool get startOn => startForced ?? kStartFlag.on(remoteHere);

  Future<void> completeOnboarding() async {
    onboarded = true;
    await _prefs.setBool(_kOnboarded, true);
    unawaited(FirstSteps.instance.note(FirstStep.firstRunDone, today));
    Analytics.capture('onboarding completed', {
      'topics': pickedTopics.length,
      ...profile.facts,
    });
    await _dealFirstMorningAgain();
    if (_dayUnsaid) _sayDayStarted();
    notifyListeners();
  }

  // ── The first run's free trial ────────────────────────────────────────

  /// The first run's free trial (`trial.firstRun`): after the onboarding a
  /// new reader plays one card, the opening's best for them
  /// ([firstRunCard]), and is then offered the year's free days on a
  /// screen of their own (lib/screens/trial_offer.dart) before the day's
  /// five. Off as built: the first run goes from the subjects to the five
  /// with nothing in between, and the server can turn it on for some
  /// readers or all of them.
  static const RemoteFlag kFirstRunTrialFlag = RemoteFlag(
    'trial.firstRun',
    fallback: false,
  );

  /// The new reader's gift (`trial.reverse`): where the first run would
  /// offer the trial, after its one card, a new reader is given Astute+ for
  /// some days instead ([kGiftDaysKnob]), held on the phone, with no
  /// purchase and no card; two days before the end one quiet line says so,
  /// and the morning after it, what the days came to and what goes back to
  /// free (lib/state/gift.dart). Off as built: the first run is what
  /// `trial.firstRun` makes it. A gift given is never taken back by the
  /// switch.
  static const RemoteFlag kReverseTrialFlag = RemoteFlag(
    'trial.reverse',
    fallback: false,
  );

  /// Astute+ on the first day (`trial.firstDay`), the owner's model of 28
  /// December 2026: the first run ends on one real card, then the offer
  /// whole, with the way out as plain as the way in; and a reader who says
  /// no, or whom the store has nothing to offer, is given the gift, every
  /// one of them. When its days are over the offer comes back with their own
  /// numbers. Nearly eight trials in ten of an app like this one start on
  /// the day it is installed, and no page waited there.
  ///
  /// It stands over `trial.late` and `trial.reverse`, which are the model
  /// before it and what a build without this switch still follows; off, they
  /// hold again. Off as built, on in remote/app.json.
  static const RemoteFlag kFirstDayFlag = RemoteFlag(
    'trial.firstDay',
    fallback: false,
  );

  /// Whether Astute+ is offered, and then given, on the first day.
  bool get firstDayOn => kFirstDayFlag.on(_here);

  /// Whether the server has the new reader's gift on for this reader.
  bool get reverseTrialOn => firstDayOn || kReverseTrialFlag.on(_here);

  /// The answers by Claude: the assistant in Go deeper and the weekly coach
  /// in Your journey, both Astute+'s (a free reader sees them locked). Off
  /// as built; the developer tools have them on whatever the server says
  /// (cardAiOn, lib/widgets/deeper_sheet.dart).
  static const RemoteFlag kCardAiFlag = RemoteFlag('cardAi', fallback: false);

  /// "Challenge a friend" on today's five (`share.challenge`): at the end
  /// of the five on Explore, in place of sending the score as squares, and
  /// in the finished day's share, a link to the site's page where a friend
  /// plays the same five in a browser and sees both scores
  /// (lib/explore/blocks/bets/five_challenge.dart). Off as built; the
  /// server turns it on.
  static const RemoteFlag kShareChallengeFlag = RemoteFlag(
    'share.challenge',
    fallback: false,
  );

  /// Whether today's five can be sent to a friend as a challenge.
  bool get shareChallengeOn => kShareChallengeFlag.on(_here);

  /// Listen (`listen`): the day's five read aloud by ElevenLabs, from a
  /// quiet entry at the end of Today's header while the five are read
  /// (lib/listen/). The first card of a day for everybody, the rest for
  /// Astute+. Off as built, and off in remote/app.json until the owner has
  /// added the ElevenLabs key and its plan; a server without a key says
  /// "not configured", and the app hides it then too.
  static const RemoteFlag kListenFlag = RemoteFlag('listen', fallback: false);

  /// Whether Listen is offered on Today, as far as the server's switch goes.
  bool get listenOn => kListenFlag.on(_here);

  /// Books read aloud (`bookAudio`): a book's summary heard from its page, a
  /// part a clip, played on with the screen locked and kept by a small
  /// player over every screen (lib/books/). The week's book and the first
  /// part of any book for everybody, the rest for Astute+. Reading the
  /// summary needs no switch; this one only adds the voice. Off as built,
  /// and off in remote/app.json until the owner has added the ElevenLabs
  /// key and its plan; a server without a key says "not configured", and
  /// the app hides listening then too.
  static const RemoteFlag kBookAudioFlag = RemoteFlag(
    'bookAudio',
    fallback: false,
  );

  /// Whether a book's summary can be listened to, as far as the server's
  /// switch goes.
  bool get bookAudioOn => kBookAudioFlag.on(_here);

  /// Invita un amico (`invite`): in the profile, a link with the reader's
  /// code to send a friend, and "Have a code?" for a friend's; a week of
  /// Astute+ for each of the two once the friend has finished a first day
  /// (lib/sync/invite.dart, functions/src/invite.ts). Off as built, and off
  /// on the server until RevenueCat's key is in place; even on, nothing
  /// shows where the server says invitations are not set up.
  static const RemoteFlag kInviteFlag = RemoteFlag('invite', fallback: false);

  /// Whether the server has invitations on for this reader.
  bool get inviteOn => kInviteFlag.on(_here);

  /// Whether the first run plays a card and offers the trial after it.
  bool get firstRunTrialOn => kFirstRunTrialFlag.on(_here) && !trialLateOn;

  /// The full offer of Astute+ waits for the end of a day after the first
  /// (`trial.late`): with it on, the first run's trial offer is not put on
  /// day one, which asks only for the reminder, and the page with the
  /// reader's own numbers ([kTrialDayKnob]) is where Astute+ is first
  /// offered whole. On as built.
  static const RemoteFlag kTrialLateFlag = RemoteFlag(
    'trial.late',
    fallback: true,
  );

  /// Whether the offer waits for a day after the first: never where the
  /// first day has it ([firstDayOn]).
  bool get trialLateOn => !firstDayOn && kTrialLateFlag.on(_here);

  /// The finished day the page with the full offer comes on
  /// (`trial.offerDay`): the second, as built. It was the seventh, and many
  /// readers never reach a seventh (the owner, 27 December 2026).
  static const RemoteNumber kTrialDayKnob = RemoteNumber(
    'trial.offerDay',
    fallback: 2,
    min: 2,
    max: 30,
  );

  /// The finished day the new reader's gift is given on, with `trial.late`
  /// on (`trial.giftDay`): the seventh, as built, days after the full offer.
  static const RemoteNumber kGiftDayKnob = RemoteNumber(
    'trial.giftDay',
    fallback: 7,
    min: 2,
    max: 30,
  );

  /// How long the end of the first run takes to turn from its dark steps
  /// into the app's own ground (`onboarding.handoverMs`, lib/main.dart).
  static const RemoteNumber kHandoverKnob = RemoteNumber(
    'onboarding.handoverMs',
    fallback: 1400,
    min: 0,
    max: 4000,
  );

  /// The finished day the question about usage data first waits on the
  /// shelf (`consent.offerDay`): the second, as built, or the first after it
  /// nothing larger was asked on ([eveningAsked]).
  static const RemoteNumber kConsentDayKnob = RemoteNumber(
    'consent.offerDay',
    fallback: 2,
    min: 2,
    max: 30,
  );

  // ── The three loved, and Which parts later ────────────────────────────

  /// The first run's one question (`firstRun.loves`): after the welcome, up
  /// to three subjects the reader loves (lib/screens/loves_screen.dart),
  /// which their first days open on and their own cards lean to. On as
  /// built; off, the first run goes from the welcome to the day.
  static const RemoteFlag kLovesFlag = RemoteFlag(
    'firstRun.loves',
    fallback: true,
  );

  /// Whether the first run asks for the three the reader loves.
  bool get lovesAsked => kLovesFlag.on(_here);

  /// The question after the loves (`firstRun.skips`): the subjects the
  /// reader would rather not have, or none (Skip). Knowing them lifts the
  /// first week's cards more than any other answer does
  /// (functions/tools/taste_sim.mjs, 26 December 2026).
  static const RemoteFlag kSkipsFlag = RemoteFlag(
    'firstRun.skips',
    fallback: false,
  );

  /// The most subjects the first run lets a reader skip.
  static const RemoteNumber kSkipsMost = RemoteNumber(
    'firstRun.skipsMost',
    fallback: 5,
    min: 1,
    max: 10,
  );

  /// Whether the first run asks what the reader would rather skip.
  bool get skipsAsked => kSkipsFlag.on(_here);

  /// What was skipped in this first run, with the weight each had: put back
  /// when the reader returns to the question and answers it again.
  Map<String, double> _skipped = {};

  /// The subjects skipped in this first run, by key.
  List<String> get skippedFirst => List.unmodifiable(_skipped.keys);

  /// Takes [keys] out of the reader's mix, as Your mix does, where they can
  /// be put back any time; a subject loved is never one of them.
  Future<void> setSkips(List<String> keys, {String by = 'continue'}) async {
    final Map<String, double> base = {
      ...topicWeights.isEmpty
          ? {
              for (final String k in pickedTopics)
                if (k != 'thinking') k: 1.0,
            }
          : topicWeights,
      ..._skipped,
    };
    final Set<String> out = {
      for (final String k in keys)
        if (base.containsKey(k) && !lovedTopics.contains(k)) k,
    };
    Analytics.capture('skips set', {
      'count': out.length,
      'skipped': out.join(','),
      'by': by,
    });
    if (out.isEmpty && _skipped.isEmpty) return;
    if (out.length >= base.length) return;
    _skipped = {for (final String k in out) k: base[k]!};
    await setTopicMix({
      for (final e in base.entries)
        if (!out.contains(e.key)) e.key: e.value,
    });
  }

  /// What the reader wants to get better at as the first run's last question
  /// (`firstRun.skills`): as many as they like or none (Skip), the same list
  /// the profile has (lib/widgets/skills_sheet.dart). Off as built: it is
  /// asked after a few days instead ([skillsAskDue]), of a reader who knows
  /// by then what a card is (the owner, 27 December 2026).
  static const RemoteFlag kSkillsAskFlag = RemoteFlag(
    'firstRun.skills',
    fallback: false,
  );

  /// Whether the first run asks which skills to train.
  bool get skillsAsked => kSkillsAskFlag.on(_here);

  /// The finished day at whose end what the reader wants to learn is asked
  /// (`skills.askDay`), or the first quiet evening after it: the fourth, as
  /// built; 0, never.
  static const RemoteNumber kSkillsAskDayKnob = RemoteNumber(
    'skills.askDay',
    fallback: 4,
    min: 0,
    max: 60,
  );

  /// The day it was asked, as a date key, once for good; null while it never
  /// has been.
  String? skillsAskedOn;

  /// Whether it was asked this evening: nothing else is then.
  bool get skillsAskedToday => skillsAskedOn == dateKey(today);

  /// Whether to ask it at the end of today: never of a reader who picked
  /// theirs already, in the first run or in Profile, nor on an evening with
  /// a larger question of its own ([eveningAsked]). main.dart chooses the
  /// moment.
  bool get skillsAskDue =>
      kSkillsAskDayKnob.value > 0 &&
      skillsAskedOn == null &&
      skills.isEmpty &&
      dayClosed &&
      completedDates.length >= kSkillsAskDayKnob.value &&
      !askedLately &&
      !eveningAsked;

  /// Notes the question as it goes up.
  Future<void> notedSkillsAsked() async {
    skillsAskedOn = dateKey(today);
    await _prefs.setString(_kSkillsAskedOn, skillsAskedOn!);
  }

  /// The first run that opens on a card (`firstRun.contact`): one real
  /// card, then pairs of covers to choose between, the three loved, and
  /// what the app understood said back (lib/screens/first_contact.dart).
  /// Off as built: the first run asks its questions first, as it always
  /// did, until the owner turns this on.
  static const RemoteFlag kContactFlag = RemoteFlag(
    'firstRun.contact',
    fallback: false,
  );

  /// Set by a test that walks the first run one way or the other.
  @visibleForTesting
  static bool? contactForced;

  bool get contactFirst => contactForced ?? kContactFlag.on(_here);

  /// The covers the first run's pairs show: the opening's cards the reader
  /// has not seen, one a subject, two to a pair.
  List<Pill> firstPairs({int pairs = 4}) {
    final Set<String> subjects = {};
    final List<Pill> out = [];
    for (final Pill p in openingFor(
      today,
      genresOff: genresOff,
      strandsOff: strandsOff,
      exclude: {...seenIds, ...answers.keys, ..._firstRunCardIds},
    )) {
      if (!subjects.add(p.topic)) continue;
      out.add(p);
      if (out.length == pairs * 2) break;
    }
    return out.sublist(0, out.length - out.length % 2);
  }

  /// The welcome's look (`intro.look`): which of its four ways a new
  /// reader's first screen opens on (lib/screens/intro_screen.dart,
  /// IntroLook) — the mark in its orbits, five real cards fanned, the
  /// twenty subjects fanned as swatches, or the orbits gathering into the
  /// five cards. The last as built
  /// (DebugLooks.introShips); the server can give some readers another, or
  /// everybody.
  static const RemoteExperiment kIntroLookExperiment = RemoteExperiment(
    'intro.look',
    variants: ['orbits', 'deck', 'twenty', 'mix'],
    fallback: 'mix',
  );

  /// The welcome's look for this reader: the developer tools' pick, or the
  /// server's, or the build's own. Read as the welcome opens, which is
  /// where the looks part ways.
  IntroLook get introLook =>
      DebugLooks.introPicked ??
      IntroLook.values.asNameMap()[kIntroLookExperiment.variant(_here)] ??
      DebugLooks.introShips;

  /// The welcome left for the first run's question — by Start reading or
  /// by a sign-in — counted once on our server (lib/measure/
  /// first_steps.dart): with the first open and the first run done, it
  /// says whether a reader lost was lost on the welcome or on the question.
  Future<void> passedIntro() async {
    await FirstSteps.instance.note(FirstStep.introDone, today);
    await _settleFirstTheme();
  }

  /// The light a new reader's app starts in (`theme.first`): 0, the dark, as
  /// built; 1, the phone's own; 2, the light. Settled as they leave the
  /// welcome, which is black in any light, and kept from then on: a change
  /// reaches the readers who come after it and turns nobody's app over, and
  /// Profile has the choice.
  static const RemoteNumber kFirstTheme = RemoteNumber(
    'theme.first',
    fallback: 0,
    min: 0,
    max: 2,
  );

  Future<void> _settleFirstTheme() async {
    final int first = kFirstTheme.value;
    if (first == 0 || onboarded || _prefs.getString(_kTheme) != null) return;
    themeMode = first == 1 ? ThemeMode.system : ThemeMode.light;
    notifyListeners();
    await _prefs.setString(_kTheme, themeMode.name);
  }

  /// A page of the first run's questions on screen, by the name the server's
  /// order gives it (OnboardingRemote): counted once on our server, the page
  /// and never the answer, so that a reader lost is lost on a page we can
  /// name. Nothing once the first run is over, when a page of it is only
  /// looked at again.
  Future<void> sawFirstRunPage(String page) async {
    final FirstStep? step = FirstStep.ofPage(page);
    if (step == null || onboarded) return;
    await FirstSteps.instance.note(step, today);
  }

  /// Which parts of each subject, offered once on the finished day's shelf
  /// (`parts.offer`, lib/widgets/parts_offer.dart), from the
  /// [kPartsOfferKnob]th finished day: the question the first run used to
  /// ask before a single card, two hundred genres and their strands, asked
  /// once the reader knows what a card is. On as built.
  static const RemoteFlag kPartsOfferFlag = RemoteFlag(
    'parts.offer',
    fallback: true,
  );

  /// The finished days before Which parts is offered, as the server may
  /// tune it: five, as built, past the evenings of the offer, of the store's
  /// rating and of what the reader wants to learn.
  static const int kPartsOfferDay = 5;
  static const RemoteNumber kPartsOfferKnob = RemoteNumber(
    'parts.offerDay',
    fallback: kPartsOfferDay,
    min: 2,
    max: 30,
  );

  /// Where the offer of Which parts stands: null before it was shown; the
  /// day it was shown on, which it stays on that evening until answered and
  /// never comes back after; or `done`, once answered.
  String? partsOffer;

  /// Whether Which parts is offered on the shelf now: on the finished day's
  /// shelf from the [kPartsOfferKnob]th finished day, to a reader who has
  /// not chosen any parts already (in the fine-tuning), once — the evening
  /// it is first shown, until it is answered, and never again.
  bool get partsOfferDue {
    if (!kPartsOfferFlag.on(_here) || !dayClosed) return false;
    if (genresOff.isNotEmpty || strandsOff.isNotEmpty) return false;
    if (completedDates.length < kPartsOfferKnob.value) return false;
    return partsOffer == null || partsOffer == dateKey(today);
  }

  /// The offer has been put on the shelf: noted on the day it was, so it
  /// is not put on another.
  Future<void> notedPartsOfferShown() async {
    if (partsOffer != null) return;
    partsOffer = dateKey(today);
    await _prefs.setString(_kPartsOffer, partsOffer!);
    Analytics.capture('parts offer shown', {
      'days_completed': completedDates.length,
    });
  }

  /// The reader answered the offer: Which parts opened ([chose]), or let go.
  Future<void> notedPartsOfferAnswered({required bool chose}) async {
    partsOffer = 'done';
    await _prefs.setString(_kPartsOffer, 'done');
    Analytics.capture('parts offer answered', {
      'choice': chose ? 'choose' : 'not now',
    });
    notifyListeners();
  }

  /// The opening's own shape (`opening.asks`): three of an opening day's
  /// five ask (lib/data/first_days.dart, kOpeningAsks), and every card of
  /// those days with a right answer asks how sure, never by chance
  /// ([SureAsk.always]). On as built; off, an opening day asks two, as
  /// every day does, and a card that gives odds asks how sure by them.
  static const RemoteFlag kOpeningAsksFlag = RemoteFlag(
    'opening.asks',
    fallback: true,
  );

  /// Whether the opening's days ask three and always how sure.
  bool get openingAsksOn => kOpeningAsksFlag.on(_here);

  /// How often a card with a right answer asks how sure, out of a hundred
  /// (`cards.surePct`): every time, as built. Lowered, each card draws for
  /// each reader and day ([SureAsk]); a new reader's opening days go on
  /// asking every time while `opening.asks` is on.
  static const RemoteNumber kSurePct = RemoteNumber(
    'cards.surePct',
    fallback: 100,
    min: 0,
    max: 100,
  );

  /// The rest of the first week, still mostly drawn (`firstWeek.drawn`):
  /// days four to seven are dealt on the phone, four, four, three and three
  /// of their five from the strongest drawings (dealFirstWeek). On as
  /// built; off, they are dealt as any day, by the server first.
  static const RemoteFlag kFirstWeekDrawnFlag = RemoteFlag(
    'firstWeek.drawn',
    fallback: true,
  );

  /// Whether the rest of the first week leans to the strong drawings.
  bool get firstWeekDrawnFlagOn => kFirstWeekDrawnFlag.on(_here);

  /// The line at the top of Today on the opening's second and third days
  /// (`opening.dayLine`): which day it is, how the day before went, in its
  /// own numbers, and what is new today (lib/widgets/today_line.dart). On
  /// as built.
  static const RemoteFlag kDayLineFlag = RemoteFlag(
    'opening.dayLine',
    fallback: true,
  );

  /// Whether Today opens the second and third days on their line.
  bool get dayLineOn => kDayLineFlag.on(_here);

  /// The streak told (`streak.told`): on the morning after a freeze kept
  /// it, Today says so first; the finished day says that a day missed is
  /// covered and how many freezes there are; and the streak reaching two,
  /// three and seven days rises once, small (lib/widgets/streak_moment.dart).
  /// On as built.
  static const RemoteFlag kStreakToldFlag = RemoteFlag(
    'streak.told',
    fallback: true,
  );

  /// Whether the streak and its freezes are told.
  bool get streakToldOn => kStreakToldFlag.on(_here);

  /// The day's points told as its shelf lands (`points.moment`), on every
  /// day after the first, which has its celebration: a small capsule over
  /// the shelf with the streak and the points, and confetti in the colours
  /// of the day's five, gone in about two seconds; never a screen of its
  /// own, and never over another moment (lib/widgets/points_moment.dart).
  /// On as built.
  static const RemoteFlag kPointsMomentFlag = RemoteFlag(
    'points.moment',
    fallback: true,
  );

  /// Whether the days after the first are told their points on the shelf.
  bool get pointsMomentOn => kPointsMomentFlag.on(_here);

  /// The day the offer was last put, as a date key; null when never. Kept
  /// for the phone rather than the reader, like the experiments' draws: a
  /// sign-out and a first run again the same day is not a second chance to
  /// ask.
  String? trialOfferedOn;

  /// Whether the offer has been put today: it never is twice in a day.
  bool get trialOfferedToday => trialOfferedOn == dateKey(today);

  /// Noted as the offer goes up, before the reader answers it, so an app
  /// closed on it does not put it again the same day.
  Future<void> notedTrialOffered() async {
    trialOfferedOn = dateKey(today);
    await _prefs.setString(_kTrialOfferedOn, trialOfferedOn!);
  }

  /// The card the first run plays before its offer: the first of the
  /// opening this reader may be dealt (lib/data/first_days.dart), their own
  /// subjects first, a subject they turned off never, and nothing read.
  /// Null when the opening has nothing left for them; then there is no
  /// card, and no offer either.
  Pill? get firstRunCard => _firstRunOpening.firstOrNull;

  /// The cards the first run plays, where it plays any ([kFirstRunCards]).
  List<Pill> get firstRunCards =>
      _firstRunOpening.take(kFirstRunCards.value).toList();

  /// How many real cards the first run puts in a new reader's hands where it
  /// plays them: after the welcome, with `firstRun.contact` on, and before
  /// the offer of the free trial or the gift (`firstRun.cards`). One, as
  /// built; 0 goes straight on.
  static const RemoteNumber kFirstRunCards = RemoteNumber(
    'firstRun.cards',
    fallback: 1,
    min: 0,
    max: 3,
  );

  List<Pill> get _firstRunOpening => openingFor(
    today,
    topics: pickedTopics,
    claimed: profile.claimed,
    loved: profile.loved,
    mix: topicWeights,
    genresOff: genresOff,
    strandsOff: strandsOff,
    exclude: {...seenIds, ...answers.keys},
  );

  /// The cards the first run played, once they have been thrown on.
  final Set<String> _firstRunCardIds = {};

  /// A card of the first run's, read: it counts as read like a card opened
  /// in Explore, so the day dealt after it never deals it again.
  Future<void> readFirstRunCard(String pillId) async {
    _firstRunCardIds.add(pillId);
    await markReadElsewhere(pillId);
  }

  // ── The first week's page, and the first month's ──────────────────────

  /// The first week's page (`offer.firstWeek`): at the end of the seventh
  /// day the five are finished, a reader on the free plan who never had a
  /// trial is shown what their first week came to, in their own numbers,
  /// and offered the year's free days under them, once
  /// (lib/state/first_offers.dart says when, lib/screens/first_offer.dart
  /// shows it). Off as built: the finished day is what it always was.
  static const RemoteFlag kFirstWeekOfferFlag = RemoteFlag(
    'offer.firstWeek',
    fallback: false,
  );

  /// Its twin a month after the install (`offer.firstMonth`), with the
  /// month's numbers. Off as built.
  static const RemoteFlag kFirstMonthOfferFlag = RemoteFlag(
    'offer.firstMonth',
    fallback: false,
  );

  /// Whether the server has the first week's page on for this reader.
  bool get firstWeekOfferOn => kFirstWeekOfferFlag.on(_here);

  /// Whether the server has the first month's page on for this reader.
  bool get firstMonthOfferOn => kFirstMonthOfferFlag.on(_here);

  /// The day the first week's page went up, as a date key; null when it
  /// never has. Noted as it goes up, before any answer, and kept for the
  /// phone through a sign-out, like [trialOfferedOn]: the page is put once
  /// on a phone, and "Not now" closes it for good.
  String? firstWeekOfferedOn;

  /// The same for the first month's page.
  String? firstMonthOfferedOn;

  /// Whether the first week's page or the first month's went up today. A
  /// day has one full-screen moment at most, and the evening one of them
  /// rises asks nothing else: the account's, the place's and the widget's
  /// sheets wait for another evening.
  bool get firstOfferRoseToday {
    final String day = dateKey(today);
    return firstWeekOfferedOn == day || firstMonthOfferedOn == day;
  }

  /// Whether tonight has had its one large question: Astute+ offered whole,
  /// or the store's rating sheet, which the stores want nothing asked
  /// beside. The shelf's own two questions then wait for another evening
  /// (lib/widgets/shelf_ask.dart).
  bool get eveningAsked =>
      trialOfferedToday ||
      firstOfferRoseToday ||
      reviewAskedOn == dateKey(today);

  /// Notes the first week's page as it goes up.
  Future<void> notedFirstWeekOffered() async {
    firstWeekOfferedOn = dateKey(today);
    await _prefs.setString(_kFirstWeekOfferedOn, firstWeekOfferedOn!);
  }

  /// Notes the first month's page as it goes up.
  Future<void> notedFirstMonthOffered() async {
    firstMonthOfferedOn = dateKey(today);
    await _prefs.setString(_kFirstMonthOfferedOn, firstMonthOfferedOn!);
  }

  // ── The card after the fifth (lib/state/sixth_line.dart) ──────────────

  /// The day the card after the fifth was last dealt after the five, as a
  /// date key: that day, the finished day's shelf does not show it again.
  String? sixthDealtOn;

  /// What the card after the fifth said on the last day it said anything,
  /// as `date|kind`: a day says one thing all day, and never what the day
  /// before it said.
  String? sixthSaid;

  /// Whether the card after the fifth was dealt after today's five.
  bool get sixthDealtToday => sixthDealtOn == dateKey(today);

  /// Notes the card after the fifth as it is dealt after the five.
  Future<void> noteSixthDealt() async {
    sixthDealtOn = dateKey(today);
    await _prefs.setString(_kSixthDealtOn, sixthDealtOn!);
  }

  /// Notes what the card after the fifth says today.
  Future<void> noteSixthSaid(String said) async {
    if (sixthSaid == said) return;
    sixthSaid = said;
    await _prefs.setString(_kSixthSaid, said);
  }

  /// The last evening the card after the fifth was shown and which it was,
  /// as `date|number` ([sixthEvening]).
  String? _sixthEveningKept;

  /// Which of the reader's evenings today's is for the card after the
  /// fifth, the first being 1: the days the five were finished, counted on
  /// from the card's own last, as the finished days are kept for a month
  /// only. What the card does with it is in lib/state/sixth_line.dart.
  int get sixthEvening {
    final List<String> kept = (_sixthEveningKept ?? '').split('|');
    final int last = kept.length == 2 ? int.tryParse(kept[1]) ?? 0 : 0;
    final String day = dateKey(today);
    if (last > 0) return kept[0] == day ? last : last + 1;
    return completedDates.where((d) => d != day).toSet().length + 1;
  }

  /// Notes that the card after the fifth was shown today, once a day.
  Future<void> noteSixthEvening() async {
    final String now = '${dateKey(today)}|$sixthEvening';
    if (_sixthEveningKept == now) return;
    _sixthEveningKept = now;
    await _prefs.setString(_kSixthEvening, now);
  }

  /// The day the reader's first finished day was celebrated, on a screen of
  /// its own right after the fifth card (lib/widgets/first_day.dart), as a
  /// date key; null while it never has been. Noted as the screen rises, so
  /// it rises once whatever happens next. A reader who signs out leaves it
  /// behind: whoever reads here next has a first day of their own.
  String? firstDayCelebratedOn;

  /// Whether this is the evening the first day was celebrated. That screen
  /// is the evening's one full-screen moment and its one question: the
  /// reminder is asked from it, never again by the shell on the same
  /// evening, and a level reached waits for the next calm moment.
  bool get celebratedToday => firstDayCelebratedOn == dateKey(today);

  /// Notes the celebration as it rises. Kept at once, before the write
  /// lands: the shell asks whether this is its evening in the same frame.
  Future<void> notedFirstDayCelebrated() async {
    firstDayCelebratedOn = dateKey(today);
    await _prefs.setString(_kFirstDayCelebratedOn, firstDayCelebratedOn!);
  }

  /// Whether the tip after the first finished day — the subjects and the
  /// reminder are all in Profile (lib/widgets/profile_tip.dart) — has been
  /// shown. Once, for good.
  bool profileTipShown = false;

  Future<void> notedProfileTip() async {
    profileTipShown = true;
    await _prefs.setBool(_kProfileTipShown, true);
  }

  // ── Your journey's preview, and Sunday's week ─────────────────────────

  /// Your journey's preview (`journey.preview`): a reader on the free plan
  /// who opens Your journey sees their own, worked out from their answers,
  /// behind a soft blur, one figure of it in the clear each week, and the
  /// way to Astute+ under it (lib/screens/journey_screen.dart). Off as
  /// built: the journey's doors open the plans, as they always did.
  static const RemoteFlag kJourneyPreviewFlag = RemoteFlag(
    'journey.preview',
    fallback: false,
  );

  /// Whether the server has the preview on for this reader.
  bool get journeyPreviewOn => kJourneyPreviewFlag.on(_here);

  /// Sunday's week (`week.sunday`): on Sunday, once the five are read, or
  /// on Monday morning for a reader who missed Sunday, a reader on the free
  /// plan is shown what the week came to, with one figure of Astute+'s
  /// blurred and, to a reader without an account, the account in one line
  /// (lib/state/your_week.dart says when, lib/widgets/your_week_sheet.dart
  /// shows it). Off as built.
  static const RemoteFlag kSundayWeekFlag = RemoteFlag(
    'week.sunday',
    fallback: false,
  );

  /// Whether the server has Sunday's week on for this reader.
  bool get sundayWeekOn => kSundayWeekFlag.on(_here);

  /// The figure the journey's preview shows in the clear this week, as
  /// `yyyy-mm-dd|figure`, the week by its Monday: chosen the first time the
  /// preview is opened in a week that has one to show, and kept for that
  /// week, so the figure in the clear does not change under the reader as
  /// more of the others can be said. Kept on the phone only.
  String? journeyClear;

  /// Keeps [figure] as the one in the clear for the week of [monday].
  Future<void> keepJourneyClear(String monday, String figure) async {
    journeyClear = '$monday|$figure';
    await _prefs.setString(_kJourneyClear, journeyClear!);
  }

  /// The Monday of the last week Sunday's week was shown for, as a date
  /// key: it is shown once a week at most.
  String? weekShownFor;

  /// How many weeks the account's line was offered with the week, and
  /// whether the reader said no to the sheet it opened: three times at
  /// most, and never again after a no.
  int weekAccountShown = 0;
  bool weekAccountDeclined = false;

  /// Notes the week of [monday] as shown, and the account's line with it
  /// when it was there. Noted as the sheet rises, so a sheet that fails to
  /// show is not a reason to put it again.
  Future<void> notedWeekShown(String monday, {required bool account}) async {
    weekShownFor = monday;
    await _prefs.setString(_kWeekShownFor, monday);
    if (account) {
      weekAccountShown += 1;
      await _prefs.setInt(_kWeekAccountShown, weekAccountShown);
    }
  }

  /// Notes the account's sheet, opened from the week, closed without an
  /// account: the line is not offered again.
  Future<void> notedWeekAccountDeclined() async {
    weekAccountDeclined = true;
    await _prefs.setBool(_kWeekAccountDeclined, true);
  }

  /// The first morning, dealt again now that the reader has said what they
  /// want. It was dealt when the app opened, before the first run asked
  /// anything, so every new reader of a date met the same five whatever
  /// they chose. Only a day not begun is dealt again, and only on the
  /// phone: a first day is the opening's (lib/data/first_days.dart). The
  /// card the first run played before its offer was read outside the day,
  /// and is dealt out of it again rather than taken for a day begun.
  Future<void> _dealFirstMorningAgain() async {
    if (!opensOn(today) || todayIndex > 0) return;
    if (todaysDeck.any(
      (p) =>
          !_firstRunCardIds.contains(p.id) &&
          (seenIds.contains(p.id) || answers.containsKey(p.id)),
    )) {
      return;
    }
    final Stopwatch dealing = Stopwatch()..start();
    final List<Pill> reviews = dueReviews;
    final Deal deal = _deal(
      today,
      exclude: seenIds,
      reviews: reviews,
      own: ownCardsToday,
    );
    final Set<String> dealtReviews = reviews.map((p) => p.id).toSet();
    todaysDeck = _asOpened(today, deal.cards, keep: dealtReviews);
    ownIdsToday = _ownAfterLoves(deal.own, deal.cards, todaysDeck);
    _playTodayByHand();
    reviewIdsToday = {
      for (final p in todaysDeck)
        if (dealtReviews.contains(p.id) || answers.containsKey(p.id)) p.id,
    };
    dealtBy = 'phone';
    await _prefs.setStringList(_kDeckIds, todaysDeck.map((p) => p.id).toList());
    await _prefs.setString(
      _kDeckCards,
      jsonEncode([for (final p in todaysDeck) cardToJson(p)]),
    );
    await _prefs.setStringList(_kOwnIds, ownIdsToday.toList());
    await _keepPresents();
    await _noteDealt(today, todaysDeck);
    msToDeal = dealing.elapsedMilliseconds;
  }

  static ThemeMode _decodeTheme(String? raw) => switch (raw) {
    'light' => ThemeMode.light,
    'system' => ThemeMode.system,
    _ => ThemeMode.dark,
  };

  /// The day Explore was last dealt on, how many times it was pulled since,
  /// and the cards read by then: what the page is held to until it is dealt
  /// again (ExploreShelves). Null before the first deal.
  ({String day, int round, Set<String> read})? get exploreDeal {
    if (!ready) return null;
    final List<String>? kept = _prefs.getStringList(_kExploreDeal);
    if (kept == null || kept.length < 2) return null;
    return (
      day: kept[0],
      round: int.tryParse(kept[1]) ?? 0,
      read: kept.skip(2).toSet(),
    );
  }

  void keepExploreDeal(String day, int round, Set<String> read) {
    if (!ready) return;
    unawaited(_prefs.setStringList(_kExploreDeal, [day, '$round', ...read]));
  }

  /// What Explore's feed laid today and what it showed before
  /// (lib/explore/feed_memory.dart): on this phone alone.
  FeedMemory get feedMemory => ready
      ? _feedMemory ??= FeedMemory.decode(_prefs.getString(_kFeedMemory))
      : FeedMemory();
  FeedMemory? _feedMemory;

  /// Writes [feedMemory] down as it is by now.
  void keepFeedMemory() {
    if (!ready || _feedMemory == null) return;
    final String said = _feedMemory!.encode();
    if (said == _feedMemorySaid) return;
    _feedMemorySaid = said;
    unawaited(_prefs.setString(_kFeedMemory, said));
  }

  String? _feedMemorySaid;

  /// The cards the reader reached for, the last one last: opened of their
  /// own choice from a page of many, liked or kept. What Explore's stream
  /// brings more of next (lib/data/next_cards.dart).
  List<String> reachedIds = [];

  /// How many of them are kept.
  static const int kReachedKept = 200;

  /// Notes that the reader reached for [pillId].
  void reached(String pillId) {
    reachedIds = [
      for (final String id in reachedIds)
        if (id != pillId) id,
      pillId,
    ];
    if (reachedIds.length > kReachedKept) {
      reachedIds = reachedIds.sublist(reachedIds.length - kReachedKept);
    }
    if (ready) unawaited(_prefs.setStringList(_kReachedIds, reachedIds));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    await _prefs.setString(_kTheme, mode.name);
    Analytics.capture('theme set', {'theme': mode.name});
    notifyListeners();
  }

  /// True once the reader turned the nudge on and the system agreed to it.
  /// The switch reflects what will actually happen rather than what was
  /// asked for — a toggle that says on while nothing is scheduled is worse
  /// than no toggle.
  bool remindersLive = false;

  /// Whether the system lets the app notify this reader, as of the last time
  /// it was checked or asked. False until then.
  bool notificationsAllowed = false;

  /// True from the switch being turned on to the system answering whether
  /// the app may notify; and, after, true for the rest of the session.
  bool _askingToNotify = false;
  bool _askedToNotify = false;

  /// What the daily nudge's switch shows.
  ///
  /// The setting is on from the install, so the switch showing the setting
  /// alone said "on, every day at 08:30" to a reader the app had never
  /// asked, for whom nothing was ever going to arrive. So it is off until
  /// the system has been asked; on from the tap that asks, so it answers
  /// the tap rather than the system's prompt; and after that the setting,
  /// with the system's answer said beside it when it was no. Where the
  /// phone build is needed to deliver at all, it is the setting.
  bool get nudgeShownOn {
    if (!notificationsOn) return false;
    if (!remindersSupported) return true;
    return notificationsAllowed ||
        pushAsked ||
        _askingToNotify ||
        _askedToNotify;
  }

  Future<void> setNotifications(bool on) async {
    notificationsOn = on;
    _askingToNotify = on;
    await _prefs.setBool(_kNotifications, on);
    Analytics.capture('reminder switched', {'on': on, 'at': notifyTime});
    // The switch shows the setting, not the platform's response time. Told
    // only after the notification centre answered, it sat on its old value
    // for as long as that took — and a second tap then flipped it back.
    notifyListeners();
    try {
      await _applyReminder();
    } finally {
      _askingToNotify = false;
    }
    notifyListeners();
  }

  /// [quietly] stores the time and re-arms only what is already permitted.
  /// It is for the sheet that asks for a time before the system's prompt,
  /// which then puts that prompt itself: a second one springing from here
  /// first would be the prompt the sheet exists to hold back. Nor is the
  /// re-arming waited for — the prompt comes next, and its answer re-arms
  /// everything again (see [notedPushAnswer]); a notification centre slow
  /// to answer must not hold the prompt back.
  /// Whether the reader has picked the reminder's time: on the sheet, in
  /// Profile or on the come-back screen. Until they have, [notifyTime] is
  /// only the app's default, and the sheet starts on their habit instead.
  bool get notifyTimeChosen => _prefs.containsKey(_kNotifyHour);

  Future<void> setNotifyTime(String time, {bool quietly = false}) async {
    notifyTime = time;
    await _prefs.setString(_kNotifyHour, time);
    // The hour a reader picks is the hour the content pipeline has to be
    // ready by, so it is worth knowing what they actually pick.
    Analytics.capture('reminder time set', {'at': time});
    notifyListeners();
    if (quietly) {
      unawaited(refreshDailyReminder());
      return;
    }
    await _applyReminder();
    notifyListeners();
  }

  /// Puts the daily reminder in step with the settings, whichever way they
  /// moved. Called from both setters so the two can never disagree. This is
  /// the one path that may prompt for permission, because it runs when the
  /// reader has just touched the switch.
  Future<void> _applyReminder() async {
    if (!remindersSupported) {
      remindersLive = false;
      return;
    }
    // A host with no notification implementation behind the plugin — a
    // desktop, a test — throws on the first call. Losing the reminder is a
    // small thing; losing the settings screen with it is not.
    try {
      if (!notificationsOn) {
        remindersLive = false;
        // The switch is the daily nudge's. The warning that a trial is about
        // to charge is not a nudge, so it stays wherever the system allows
        // it, and nothing is asked for its sake.
        if (trialWarning() == null) {
          await _disarm();
          return;
        }
        final bool allowed = await _hasPermission();
        _noteAllowed(allowed);
        await (allowed ? _armNow() : _disarm());
        return;
      }
      final bool granted;
      try {
        granted = await _askPermission();
      } finally {
        _askedToNotify = true;
      }
      _noteAllowed(granted);
      if (!granted) {
        remindersLive = false;
        return;
      }
      await _armNow();
    } catch (_) {
      remindersLive = false;
    }
  }

  /// Re-arms the reminder without ever asking for anything.
  ///
  /// Run at every launch and every return to the foreground. The switch was
  /// the only thing that ever scheduled, so a fresh install with the switch
  /// on never scheduled at all — and a reminder armed once carries the
  /// streak it was armed with, which is stale by the next morning. This
  /// keeps it both present and current, and stays silent where permission
  /// has not been given: that prompt belongs to a moment the reader chose.
  ///
  /// With the nudge switched off it still runs: the plan is then only the
  /// warning before a trial's charge, or nothing, and arming nothing clears
  /// what was armed before — a warning for a trial since cancelled must not
  /// survive to say a charge is coming.
  Future<void> refreshDailyReminder() async {
    if (!remindersSupported) return;
    try {
      // No patience timer on this path. It is never awaited by anything
      // that shows on screen, so a centre that never answers costs nothing
      // here — and the timer itself outlived every widget test as a
      // pending timer, which is a worse fault than the one it guarded.
      final bool allowed = await _hasPermission();
      _noteAllowed(allowed);
      if (!allowed) {
        remindersLive = false;
        return;
      }
      await _armNow();
    } catch (_) {
      remindersLive = false;
    }
  }

  /// Puts the phone's own question about notifications, with nothing of the
  /// messaging service in between. False when it says no or cannot answer.
  Future<bool> askSystemToNotify() async {
    try {
      final bool allowed = await _askPermission();
      _noteAllowed(allowed);
      return allowed;
    } catch (_) {
      return false;
    }
  }

  /// Notes what the system says about notifying this reader, and tells the
  /// screens when it moved: the profile's line about a trial's last days is
  /// for a reader it will not let the app reach.
  void _noteAllowed(bool allowed) {
    if (allowed == notificationsAllowed) return;
    notificationsAllowed = allowed;
    notifyListeners();
  }

  Future<void> _armNow() async {
    // Which answers are to come to this reader, and on which day.
    await DailyPlayed.load();
    final List<Reminder> plan = reminderPlan();
    await _arm(plan);
    remindersLive = notificationsOn;
    // A warning once armed is remembered with the moment it lands, so that
    // once the moment has come it counts as given and is not given again.
    final FreeTrial? t = trial;
    for (final Reminder r in plan) {
      if (r.id == kTrialWarningId && t != null) {
        await _noteTrialWarning(t.endsAt, r.when);
      }
    }
  }

  Future<void> _noteTrialWarning(DateTime ends, DateTime at) async {
    if ((_trialWarnedFor?.isAtSameMomentAs(ends) ?? false) &&
        (_trialWarnedAt?.isAtSameMomentAs(at) ?? false)) {
      return;
    }
    _trialWarnedFor = ends;
    _trialWarnedAt = at;
    await _prefs.setString(_kTrialWarnedFor, ends.toUtc().toIso8601String());
    await _prefs.setString(_kTrialWarnedAt, at.toUtc().toIso8601String());
  }

  /// How many days ahead the notifications are planned, and the widgets'
  /// days with them.
  static const int kPlannedDays = 14;

  /// The notifications' days, as the server may set them (`push.daysAhead`):
  /// a reader who stays away hears from the app for so many days and then no
  /// more. Under 14 the last of the lapse's messages is never reached, and
  /// under 7 the one before it.
  static const RemoteNumber kPushDaysAhead = RemoteNumber(
    'push.daysAhead',
    fallback: kPlannedDays,
    min: 3,
    max: 30,
  );

  /// A second word in the evening of a day whose five are still unread
  /// (`push.evening`), taken back the moment they are read. Off as built.
  static const RemoteFlag kEveningFlag = RemoteFlag(
    'push.evening',
    fallback: false,
  );

  /// Its hour (`push.eveningHour`): 20 is 20:30.
  static const RemoteNumber kEveningHour = RemoteNumber(
    'push.eveningHour',
    fallback: 20,
    min: 17,
    max: 22,
  );

  /// How many evenings in a row it comes to a reader who stays away
  /// (`push.eveningDays`): the first unread day's alone, as built, the
  /// evening the streak would end on.
  static const RemoteNumber kEveningDays = RemoteNumber(
    'push.eveningDays',
    fallback: 1,
    min: 1,
    max: 7,
  );

  /// The fortnight of notifications, each carrying the question of the
  /// day it lands on.
  ///
  /// One a day at the reader's hour, and never "we miss you": a message
  /// about the app's feelings is not worth the interruption. On the days a
  /// lapse reaches, it says something about the reader instead — that the
  /// freeze is holding, the card they were sure and wrong about, what two
  /// weeks came to — and after a fortnight it stops. Re-planned at every
  /// launch, so a reader who comes back is never told they were away.
  ///
  /// The fortnight is the daily nudge, so it is planned only while its
  /// switch is on. The warning before a free trial's charge (see
  /// [trialWarning]) is planned whatever the switch says, here and not
  /// beside the plan: arming a plan cancels everything armed before it.
  List<Reminder> reminderPlan({DateTime? now}) {
    final l = _strings;
    final (int hour, int minute) = _notifyClock;
    final DateTime clock = now ?? _clock();
    final DateTime? lastDone = dayClosed
        ? DateTime(today.year, today.month, today.day)
        : _dateOf(lastCompletionDate);

    final plan = <Reminder>[];
    // Asked for by the first day whose words name it, and once.
    late final NextStep? step = nextStepOf?.call(this, l);
    if (notificationsOn) {
      for (var i = 0; i <= kPushDaysAhead.value; i++) {
        final day = DateTime(today.year, today.month, today.day + i);
        final at = DateTime(day.year, day.month, day.day, hour, minute);
        if (!at.isAfter(clock)) continue;
        if (i == 0 && todayCompleted) continue;
        final Pill lead = nudgeOn(day);

        // How long the reader will have been away when this one lands.
        final int gap = lastDone == null ? 0 : daysBetween(lastDone, day);
        String title = l.nudgeTitle;
        String body = lead.question;
        bool gift = false;
        if (gap == 2 && freezes > 0 && NudgeRemote.on('freeze')) {
          title = l.nudgeFreezeTitle;
          body = l.nudgeFreezeBody(lead.question);
        } else if (gap == 7 &&
            NudgeRemote.on('sure') &&
            misses.any((m) => !m.pill.isAboutAPlace)) {
          // A card about the reader's home is never quoted on a lock
          // screen, where anyone can read where it is.
          final Miss miss = misses.firstWhere((m) => !m.pill.isAboutAPlace);
          title = l.nudgeSureTitle;
          body = l.nudgeSureBody(miss.pill.question, miss.confidence);
        } else if (gap == 14 && NudgeRemote.on('twoWeeks')) {
          final double? off = confidenceGap;
          title = l.nudgeTwoWeeksTitle(seenIds.length);
          body = off == null
              ? l.nudgeTwoWeeksBodyNoGap(answers.length, lead.question)
              : l.nudgeTwoWeeksBody(off.round(), lead.question);
        } else if (_giftNoteOn(day)) {
          // Two days before the gift ends, that morning's nudge says so:
          // the one notification the gift ever sends, and only to a reader
          // who has the nudge on.
          title = l.giftEndsSoon(kGiftNoticeDays);
          gift = true;
        } else if (DailyPlayed.owedOn(dateKey(day)) case final String asked
            when NudgeRemote.on('answer')) {
          // The day the answer to a question they locked one in on comes
          // out (daily_card_poll.dart).
          title = l.nudgeAnswerTitle;
          body = asked;
        } else if (day.weekday == DateTime.monday &&
            gap < 2 &&
            NudgeRemote.on('book')) {
          // On Mondays a reader who keeps coming is told the week's free
          // book: something new to open, once a week.
          final List<CardBook> books = booksOf(PillBank.live, today: day);
          if (books.isNotEmpty) {
            final CardBook book = books.first;
            title = l.nudgeBookTitle;
            body = l.nudgeBookBody(
              book.book.title,
              book.book.author,
              bookMinutes(book),
            );
          }
        }
        // The server's words for this day, where it has some
        // (lib/remote/remote_screens.dart, NudgeRemote): over every other
        // but the gift's one notice.
        if (!gift) {
          final said = NudgeRemote.forDay(
            dateKey(day),
            l.localeName,
            question: lead.question,
            special: title != l.nudgeTitle,
            value: (name) => switch (name) {
              'step' => step?.step,
              'chapter' => step?.chapter,
              'path' => step?.path,
              'streak' when liveStreak > 0 => '$liveStreak',
              'read' when seenIds.isNotEmpty => '${seenIds.length}',
              'days' when completedDates.isNotEmpty =>
                '${completedDates.length}',
              _ => null,
            },
          );
          if (said != null) {
            title = said.title;
            body = said.body;
          }
        }
        plan.add(Reminder(id: i + 1, when: at, title: title, body: body));
      }
    }
    final Reminder? week = weekGoalNudge(now: clock);
    plan.addAll(_evenings(lastDone, clock: clock, week: week));
    if (week != null) plan.add(week);
    final Reminder? warning = trialWarning(now: clock);
    if (warning != null) plan.add(warning);
    return plan;
  }

  /// The evenings a day's five are said to be still open on
  /// ([kEveningFlag]): from the day after the last one finished, for
  /// [kEveningDays], each with the question the day would open on. Never
  /// within two hours of the reader's own hour, nor on the evening the week
  /// has its word ([week]); and none before a first day is finished.
  ///
  /// With the days ahead at their most and the evenings too, a plan is
  /// forty: iOS keeps the sixty-four soonest and drops the rest unsaid.
  List<Reminder> _evenings(
    DateTime? lastDone, {
    required DateTime clock,
    required Reminder? week,
  }) {
    if (lastDone == null || !notificationsOn || !kEveningFlag.on(_here)) {
      return const [];
    }
    final (int hour, int minute) = _notifyClock;
    final int evening = kEveningHour.value * 60 + 30;
    if ((evening - hour * 60 - minute).abs() < 120) return const [];
    final List<Reminder> out = [];
    for (int gap = 1; gap <= kEveningDays.value; gap++) {
      final DateTime day = dayShift(lastDone, gap);
      final int ahead = daysBetween(today, day);
      if (ahead < 0) continue;
      final DateTime at = DateTime(
        day.year,
        day.month,
        day.day,
        kEveningHour.value,
        30,
      );
      if (!at.isAfter(clock)) continue;
      if (week != null && dateKey(week.when) == dateKey(day)) continue;
      final Pill lead = nudgeOn(day);
      out.add(
        Reminder(
          id: kEveningId + ahead,
          when: at,
          title: _strings.nudgeEveningTitle,
          body: lead.question,
        ),
      );
    }
    return out;
  }

  /// The first slot of the evenings' words, one for each day ahead.
  static const int kEveningId = 200;

  /// The reader's hour, as numbers.
  (int, int) get _notifyClock => _clockOf(notifyTime);

  /// A time of day written "HH:mm", as numbers: the morning's
  /// ([kReminderDefault]) where it does not read.
  static (int, int) _clockOf(String at) {
    final parts = at.split(':');
    final int hour = int.tryParse(parts.first) ?? 8;
    final int minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return (hour, minute);
  }

  /// When the daily nudge would first land were it set for [at] ("HH:mm"):
  /// today at that time, while it is still to come and today's five are
  /// still to read, otherwise tomorrow — the first of [reminderPlan]'s, by
  /// the same two rules. The reminder sheet draws that notification at its
  /// head as a time is picked: the nudge's title and the question of the
  /// card that morning opens on ([leadOn]), which is what it will carry.
  DateTime firstNudgeAt(String at, {DateTime? now}) {
    final (int hour, int minute) = _clockOf(at);
    final DateTime clock = now ?? _clock();
    final DateTime later = DateTime(
      today.year,
      today.month,
      today.day,
      hour,
      minute,
    );
    if (later.isAfter(clock) && !todayCompleted) return later;
    return DateTime(today.year, today.month, today.day + 1, hour, minute);
  }

  /// The slot the warning before a trial's charge takes in the plan: apart
  /// from the fortnight's, so re-planning replaces it rather than piling a
  /// second one up. "reminder opened" reports it as its slot.
  static const int kTrialWarningId = 100;

  /// The slot of the week's evening-before reminder.
  static const int kWeekGoalNudgeId = 101;

  /// The evening before the last day the week can still be filled on, when
  /// every day from then on is needed (lib/retention/weekly_goal.dart): one
  /// reminder, at `weekGoal.nudgeHour`:30, with the nudge switched on.
  Reminder? weekGoalNudge({DateTime? now}) {
    if (!notificationsOn || !weekGoalOn || !WeekGoalKnobs.nudge.on(_here)) {
      return null;
    }
    final WeekGoal w = weekGoal;
    final DateTime? eve = w.nudgeEvening();
    if (eve == null) return null;
    final DateTime at = DateTime(
      eve.year,
      eve.month,
      eve.day,
      WeekGoalKnobs.nudgeHour.value,
      30,
    );
    if (!at.isAfter(now ?? DateTime.now())) return null;
    final l = _strings;
    return Reminder(
      id: kWeekGoalNudgeId,
      when: at,
      title: l.weekGoalNudgeTitle(w.needed),
      body: l.weekGoalNudgeBody,
    );
  }

  /// How far ahead a warning is set when its own moment has passed and the
  /// trial has not ended: late, but still before the charge.
  static const Duration kLateTrialWarning = Duration(minutes: 1);

  /// How many days before a free trial's charge its warning comes: two. The
  /// first run's offer promises the warning on this day, so the two are
  /// one number (lib/screens/trial_offer.dart).
  static const int kTrialWarningDays = 2;

  /// The warning two days before a free trial turns into a paid year, at
  /// the reader's hour: when it ends, what the year will cost, and the way
  /// to stop it, in the phone's language and at the store's own price.
  ///
  /// Null when nothing will be charged — no trial, or one set not to renew
  /// — when the store has not named the price, once the trial is over, and
  /// once the warning has been given: armed for a moment that has come. A
  /// trial whose warning moment passed unarmed — notifications allowed only
  /// in its last two days, a phone that learnt of the trial late — is
  /// warned a minute from now instead, still before the charge.
  Reminder? trialWarning({DateTime? now}) {
    final FreeTrial? t = trial;
    final String? price = t?.price;
    if (t == null || price == null) return null;
    final DateTime clock = now ?? DateTime.now();
    final DateTime ends = t.endsAt;
    final DateTime? warnedAt = _trialWarnedAt;
    if ((_trialWarnedFor?.isAtSameMomentAs(ends) ?? false) &&
        warnedAt != null &&
        !warnedAt.isAfter(clock)) {
      return null;
    }
    final (int hour, int minute) = _notifyClock;
    DateTime when = DateTime(
      ends.year,
      ends.month,
      ends.day - kTrialWarningDays,
      hour,
      minute,
    );
    if (!when.isAfter(clock)) when = clock.add(kLateTrialWarning);
    if (!when.isBefore(ends)) return null;
    final AppLocalizations l = _strings;
    return Reminder(
      id: kTrialWarningId,
      when: when,
      title: l.trialWarningTitle(_daysBetween(when, ends)),
      body: l.elided(
        l.trialWarningBody(
          _longDate(l.localeName, ends),
          price,
          // The way out, named exactly as the tab and the row are named.
          '${l.tabProfile} → ${l.manageSubscription}',
        ),
      ),
    );
  }

  /// Whether a warning will land two days before the trial's charge: what
  /// the reminder sheet may promise a reader who is in a trial. A warning
  /// that can only come late is still given, but not promised as that.
  bool get warnsBeforeTrialEnds {
    final Reminder? warning = trialWarning();
    final FreeTrial? t = trial;
    return warning != null &&
        t != null &&
        _daysBetween(warning.when, t.endsAt) == kTrialWarningDays;
  }

  /// The days left on a trial that will charge, in its last two, for a
  /// reader the warning does not reach — the system will not notify them,
  /// or no warning was armed for this trial. Null when there is nothing to
  /// say. The profile says it in one quiet line, where the plan is.
  int? trialNoticeDays({DateTime? now}) {
    final FreeTrial? t = trial;
    if (t == null) return null;
    final DateTime clock = now ?? DateTime.now();
    final Duration left = t.endsAt.difference(clock);
    if (left <= Duration.zero || left > const Duration(days: 2)) return null;
    final bool reached =
        notificationsAllowed &&
        (_trialWarnedFor?.isAtSameMomentAs(t.endsAt) ?? false);
    return reached ? null : _daysBetween(clock, t.endsAt);
  }

  /// What the store says about the reader's free trial: one that will
  /// charge, or none. Kept, like the plan, as the last thing the store said,
  /// and the notifications re-planned at once — a trial started, cancelled
  /// or turned into the year each moves the warning before the charge.
  Future<void> applyTrial(FreeTrial? next) async {
    final FreeTrial? before = trial;
    // The store can describe the trial before it says what is on sale. The
    // same trial keeps the price it was last given rather than losing it to
    // a slow offering.
    final FreeTrial? merged =
        next != null &&
            next.price == null &&
            before != null &&
            before.endsAt.isAtSameMomentAs(next.endsAt)
        ? FreeTrial(endsAt: next.endsAt, price: before.price)
        : next;
    if (merged == before) return;
    trial = merged;
    final String? price = merged?.price;
    if (merged == null) {
      await _prefs.remove(_kTrialEnds);
    } else {
      await _prefs.setString(
        _kTrialEnds,
        merged.endsAt.toUtc().toIso8601String(),
      );
    }
    if (price == null) {
      await _prefs.remove(_kTrialPrice);
    } else {
      await _prefs.setString(_kTrialPrice, price);
    }
    notifyListeners();
    await refreshDailyReminder();
  }

  /// Calendar days from [from] to [to]: 0 on the same day, 1 the day before.
  /// Counted on dates rather than hours, so a clock change is not a day.
  static int _daysBetween(DateTime from, DateTime to) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  /// A day of a month as the phone's language writes it — 23 October,
  /// 23 ottobre, 10月23日 — for what is said with no screen to say it on.
  static String _longDate(String locale, DateTime day) {
    // The formats arrive with the app's localizations, which a plan made
    // at launch can outrun; this loads them, and does nothing once loaded.
    unawaited(initializeDateFormatting());
    try {
      return formatDay(DateFormat.MMMMd(locale), day);
    } catch (_) {
      return DateFormat.MMMMd('en').format(day);
    }
  }

  /// What the home-screen widgets show, handed over whenever it could have
  /// changed: at launch, on coming back, after every card, and on leaving.
  ///
  /// Every widget is cards, and every card on one opens that card: one of
  /// today's five, or one of the day's cards from Explore, the same for
  /// everybody. So each card goes over with its id, and the widget draws it
  /// the way the app does — the subject's colour for a ground, its mark and
  /// its name over the question, a hard card dark and ringed — with every
  /// line already in the reader's language, since the widget has no
  /// translations of its own.
  ///
  /// Today's card is the next of the five to read, which is the card Today
  /// opens on; once they are read, the widget turns to Explore's. Each of
  /// the next fourteen mornings goes over too — its five, the one it opens
  /// on, and its cards from Explore — so the widgets turn over at midnight
  /// on their own, and go quiet after a fortnight rather than lying. Nothing
  /// about the reader beyond the streak: the widget is on the home screen,
  /// where anyone can read it. So no card about where the reader lives is
  /// ever handed over: it would say where their home is to anyone who picked
  /// up the phone. The five widget shows the day's others, and the card it
  /// would have opened on gives way to the next.
  ///
  /// In the phone's own words, or in [words], for whoever draws a widget as
  /// it is in another language.
  Map<String, Object?> homeWidgetData({AppLocalizations? words}) {
    // The card the widget shows today: the next to read, or, the five read,
    // the one the morning opened on, for a widget with no shelf to turn to.
    final bool fiveRead = todayIndex >= todaysDeck.length;
    final Pill card = fiveRead
        ? leadOn(today)
        : todaysDeck
                  .skip(todayIndex)
                  .where((p) => !p.isAboutAPlace)
                  .firstOrNull ??
              leadOn(today);
    final List<Pill> tomorrows = tomorrowsDeck;
    final AppLocalizations l = words ?? _strings;

    // A card as the widgets draw one: its subject's name as the reader
    // reads it, and as the bank files it, which finds its mark.
    Map<String, Object> drawn(Pill p) => {
      'id': p.id,
      'topic': l.subjectOf(p.topic),
      'subject': p.topic,
      'color': hexOf(p.color),
      'ink': hexOf(p.ink),
      'question': p.question,
      if (hardOnWidget(p)) 'hard': true,
    };

    // A day's five in the order they are read, less a card about home.
    List<Map<String, Object>> five(List<Pill> deck, int read) => [
      for (final (int i, Pill p) in deck.indexed)
        if (!p.isAboutAPlace) {...drawn(p), 'read': i < read},
    ];

    final ahead = <String, String>{};
    final aheadId = <String, String>{};
    final aheadTopic = <String, String>{};
    final aheadSubject = <String, String>{};
    final aheadColor = <String, String>{};
    final aheadInk = <String, String>{};
    final aheadHard = <String, String>{};
    final fiveAhead = <String, String>{};
    final shelf = <String, String>{};
    List<Pill> before = const [];
    for (var i = 0; i <= kPlannedDays; i++) {
      final day = DateTime(today.year, today.month, today.day + i);
      final List<Pill> deck = i == 0
          ? todaysDeck
          : i == 1
          ? tomorrows
          : _deckAhead(day);
      // Each later morning by the card it opens on — the first of its five,
      // which is what the deck will show — so a tap on it lands on it.
      final Pill opens = i == 0
          ? card
          : deck.where((p) => !p.isAboutAPlace).firstOrNull ?? leadOn(day);
      final String key = dateKey(day);
      ahead[key] = opens.question;
      aheadId[key] = opens.id;
      aheadTopic[key] = l.subjectOf(opens.topic);
      aheadSubject[key] = opens.topic;
      aheadColor[key] = hexOf(opens.color);
      aheadInk[key] = hexOf(opens.ink);
      if (hardOnWidget(opens)) aheadHard[key] = '1';
      // And by its whole five, so the five widget has each new day's cards
      // at midnight without the app.
      if (i > 0) fiveAhead[key] = jsonEncode(five(deck, 0));
      // Explore's widget stands on the same home screen as the five's: never
      // one of that day's five, nor of the evening before's.
      final Set<String> beside = {
        for (final Pill p in [...deck, ...before]) p.id,
      };
      shelf[key] = jsonEncode([
        for (final Pill p in widgetShelfOn(day, beside: beside)) drawn(p),
      ]);
      before = deck;
    }

    // The streak widget's week: the last seven days, oldest first, as a
    // row of 1s and 0s for read through or not, and each day's initial in
    // the reader's language. Initials repeat every seven days, so a widget
    // that has not heard from the app for a while can still roll them on.
    final Set<String> readThrough = completedDates.toSet();
    final Map<dynamic, dynamic> symbols = dateTimeSymbolMap();
    final List<String> initials =
        (symbols[l.localeName] as DateSymbols? ?? symbols['en'] as DateSymbols)
            .NARROWWEEKDAYS;
    final week = StringBuffer();
    final weekLabels = <String>[];
    for (var i = 6; i >= 0; i--) {
      final day = DateTime(today.year, today.month, today.day - i);
      week.write(readThrough.contains(dateKey(day)) ? '1' : '0');
      weekLabels.add(initials[day.weekday % 7]);
    }

    final int readToday = todayIndex.clamp(0, todaysDeck.length);
    // The widget says all five are read once every card it shows is. On a
    // day whose card about home is left off, that is not yet the day's
    // five, so until it is, the line it would show says how many are.
    final bool homeLeftOff =
        todaysDeck.any((p) => p.isAboutAPlace) &&
        readToday < todaysDeck.length &&
        !dayClosed;

    final DateTime? until = streakStandsUntil;
    return {
      'date': dateKey(today),
      'cardId': card.id,
      'question': card.question,
      'topic': l.subjectOf(card.topic),
      'subject': card.topic,
      'color': hexOf(card.color),
      'ink': hexOf(card.ink),
      'hard': hardOnWidget(card),
      'streak': liveStreak,
      // The last day it still stands on by itself, the freezes counted, so
      // the widget goes on showing it for as long as the app would.
      'streakUntil': until == null ? '' : dateKey(until),
      'done': dayClosed,
      'footPlain': l.widgetFootPlain,
      'footStreak': l.widgetFootStreak(liveStreak),
      'footDone': l.widgetFootDone,
      'ahead': ahead,
      'aheadId': aheadId,
      'aheadTopic': aheadTopic,
      'aheadSubject': aheadSubject,
      'aheadColor': aheadColor,
      'aheadInk': aheadInk,
      'aheadHard': aheadHard,
      'streakTitle': l.widgetStreakTitle,
      'streakText': l.streakDays(liveStreak),
      'streakStart': l.widgetStreakStart,
      'weekDone': week.toString(),
      'weekLabels': jsonEncode(weekLabels),
      'fiveJson': jsonEncode(five(todaysDeck, readToday)),
      'fiveAhead': fiveAhead,
      'fiveRead': readToday,
      'fiveTitle': l.widgetFiveTitle,
      'fiveReadText': l.widgetFiveRead(readToday),
      'fiveDone': homeLeftOff ? l.widgetFiveRead(readToday) : l.widgetFiveDone,
      'fiveWaiting': l.widgetFiveWaiting,
      'shelf': shelf,
      'shelfTitle': l.widgetShelfTitle,
      'shelfFrom': l.widgetShelfFrom,
      // The widgets' own sizes and switches, as the server has them.
      'knobs': WidgetKnobs.json(_here),
    };
  }

  /// Whether a widget draws [p] as a hard card, dark and ringed in its
  /// colour, as the app does (HardRing), while the server has it so.
  bool hardOnWidget(Pill p) =>
      p.difficulty == Difficulty.hard &&
      WidgetKnobs.kHard.on(_here) &&
      DebugLooks.hardCardsPicked == HardCardLook.ringed;

  /// How many of a day's cards from Explore the widgets are handed: enough
  /// for a day of turns.
  static const int kWidgetShelf = 8;

  /// Explore's cards of [day] as the widgets show them, the same for
  /// everybody and other ones every day of a fortnight ([wheelOn]), less what
  /// this reader has read, so the widget always has something new to offer.
  /// None that says where the reader lives, and none for grown-ups only: a
  /// home screen is seen by whoever is near it. None of those [beside] it,
  /// on the other widgets.
  List<Pill> widgetShelfOn(DateTime day, {Set<String> beside = const {}}) =>
      wheelOn(
        day,
        many: kWidgetShelf,
        loved: WidgetKnobs.kLoved.value,
        named: WidgetKnobs.kCards.value,
        left: (p) =>
            seenIds.contains(p.id) ||
            beside.contains(p.id) ||
            p.isAboutAPlace ||
            p.mature,
      );

  /// The five a later morning will deal, as far as tonight can tell
  /// ([_dayToCome]).
  List<Pill> _deckAhead(DateTime day) => _dayToCome(day).cards;

  /// The reader as PostHog's profile holds them: the slow-moving facts
  /// worth cutting every chart by. Counts and enums, like every event.
  Map<String, Object> get analyticsProfile => {
    'is_plus': isPlus,
    // Astute+ as the new reader's gift holds it, nothing bought.
    'on_gift': onGift && !_paid,
    'rung': standing.at,
    'streak_days': streak,
    'best_streak': bestStreak,
    'days_completed': completedDates.length,
    'weeks_kept': keptWeeks,
    'topics_count': pickedTopics.length,
    'genres_off': genresOff.length,
    'strands_off': strandsOff.length,
    'saved_count': savedIds.length,
    'liked_count': likedIds.length,
    'disliked_count': dislikedIds.length,
    'reminders_on': notificationsOn,
    'reminder_hour': int.tryParse(notifyTime.split(':').first) ?? -1,
    'theme': themeMode.name,
    'app_language': _strings.localeName,
    'onboarded': onboarded,
    'freezes': freezes,
    'last_day_completed': ?lastCompletionDate,
    // Where the reader lives, to the city and no closer: the country, the
    // region (its ISO code where the app knows the country's regions, else
    // the name the phone gave), the city. Never the point.
    'location_permission': locationPermission,
    'place_country': ?place?.country,
    'place_region': ?(place?.region ?? place?.regionName),
    'place_city': ?place?.city,
  };

  /// What the profile says once and never again (`$set_once`): when the app
  /// was installed, and the first day the reader finished — as far back as
  /// the phone remembers, which is its last thirty finished days.
  Map<String, Object> get analyticsProfileOnce => {
    'install_date': installedOn,
    if (completedDates.isNotEmpty)
      'first_day_completed': (List.of(completedDates)..sort()).first,
  };

  /// What the profile says about the reader as a reader, worked out from
  /// everything they did: the subjects they read most, how sure they say
  /// they are against how often they are right, how many cards they have
  /// answered, and the hour they were last here. Written when the app
  /// leaves the screen, not at every card (see main.dart).
  Map<String, Object?> get readerFacts {
    final Map<String, int> read = {};
    for (final String id in seenIds) {
      final String? topic = pillById(id)?.topic;
      if (topic != null) read[topic] = (read[topic] ?? 0) + 1;
    }
    final List<String> top =
        (read.entries.toList()..sort(
              (a, b) => b.value != a.value
                  ? b.value.compareTo(a.value)
                  : a.key.compareTo(b.key),
            ))
            .take(3)
            .map((e) => e.key)
            .toList();
    // Below the floor the journey keeps, there is nothing to say: one
    // answer at 90% and missed is not a reader ninety points too sure.
    final ({double sure, double right})? said = sureAgainstRight;
    return {
      'top_subjects': top.isEmpty ? null : top.join(','),
      'top_subject': top.firstOrNull,
      'answers_count': answers.length,
      'avg_sure': said?.sure.round(),
      'pct_right': said?.right.round(),
      'calibration_gap': said == null ? null : (said.sure - said.right).round(),
      'last_active_local_hour': DateTime.now().hour,
      'skills': skills.isEmpty ? null : skills.join(','),
      'skills_count': skills.length,
    };
  }

  /// The facts every event carries as well, so a funnel can be cut by them
  /// without a join.
  static const List<String> _everyEvent = [
    'is_plus',
    'on_gift',
    'rung',
    'streak_days',
    'days_completed',
    'topics_count',
    'reminders_on',
    'theme',
    'app_language',
  ];

  /// Every event's facts that are not the profile's: how long ago the app
  /// was installed, how long the streak is as a band, what the phone lets
  /// the app do about notifications, and whether the app is dark.
  Map<String, Object> get everyEventFacts => {
    'days_since_install': daysSinceInstall,
    'streak_bucket': streakBucket(liveStreak),
    'notifications': notificationsAllowed
        ? 'granted'
        : pushAsked
        ? 'denied'
        : 'not asked',
    'dark_mode':
        themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            PlatformDispatcher.instance.platformBrightness == Brightness.dark),
  };

  /// A streak as a band, for cutting a chart by: `0`, `1-2`, `3-6`, `7-13`,
  /// `14-29` or `30+` days.
  static String streakBucket(int days) => switch (days) {
    <= 0 => '0',
    <= 2 => '1-2',
    <= 6 => '3-6',
    <= 13 => '7-13',
    <= 29 => '14-29',
    _ => '30+',
  };

  /// Whole days since [installedOn].
  int get daysSinceInstall {
    final DateTime? installed = _dateOf(installedOn);
    if (installed == null) return 0;
    return daysBetween(installed, today).clamp(0, 1 << 20);
  }

  Map<String, Object>? _profileSent;
  final Map<String, Object> _registered = {};

  /// Keeps PostHog's picture of the reader current. Sent only when something
  /// in it moved, so reading a card is not a profile update — and even then
  /// only handed over, to be written with whatever else moved when the app
  /// leaves the screen (see Analytics.person).
  void _syncAnalytics() {
    if (!ready || !Analytics.ready) return;
    final Map<String, Object> profile = analyticsProfile;
    final Map<String, Object> stamped = {
      for (final String key in _everyEvent) key: ?profile[key],
      ...everyEventFacts,
    };
    for (final MapEntry<String, Object> e in stamped.entries) {
      if (_registered[e.key] == e.value) continue;
      _registered[e.key] = e.value;
      Analytics.register(e.key, e.value);
    }
    if (mapEquals(profile, _profileSent)) return;
    _profileSent = profile;
    Analytics.person(set: profile, setOnce: analyticsProfileOnce);
  }

  @override
  void notifyListeners() {
    super.notifyListeners();
    _syncAnalytics();
  }

  /// A colour as the widgets read it: `#RRGGBB`, opaque.
  static String hexOf(Color c) =>
      '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  Future<void> refreshHomeWidget() async {
    try {
      await _pushWidget(homeWidgetData());
    } catch (_) {
      // The widget is a convenience; the app never fails for it.
    }
  }

  static DateTime? _dateOf(String? key) {
    if (key == null) return null;
    final parts = key.split('-').map(int.tryParse).toList();
    if (parts.length != 3 || parts.contains(null)) return null;
    return DateTime(parts[0]!, parts[1]!, parts[2]!);
  }

  /// A moment written down as ISO 8601, back on the phone's own clock.
  static DateTime? _instantOf(String? raw) =>
      raw == null ? null : DateTime.tryParse(raw)?.toLocal();

  /// The strings, in the phone's language, for what is said with no screen
  /// to say it on — the reminders, the trial's warning, the widgets — with
  /// the server's words in place of the build's wherever the remote
  /// document has some, as on every screen. They reach a reminder when it
  /// is armed again: at every launch and every return to the app.
  AppLocalizations get _strings => phoneWords();

  /// Who is looking, for the switches and experiments this state reads:
  /// in the app's own language, as [remoteContext] measures everything
  /// else.
  RemoteContext get _here => remoteContext(_strings.localeName);

  /// The reader as the server's knobs see them, for the screens outside.
  RemoteContext get remoteHere => _here;

  Future<void> setName(String value) async {
    name = value.trim().isEmpty ? 'You' : value.trim();
    await _prefs.setString(_kName, name);
    notifyListeners();
  }

  /// Records the mix the reader dragged into shape.
  ///
  /// The weights and the picked set are two views of one answer, so they are
  /// written together and never separately.
  /// Keeps what the reader says they know. The whole answer at once: the
  /// screen that asks is the only writer, and it always writes all of it.
  /// What the reader turned off one layer under the mix.
  ///
  /// Taken whole rather than a toggle at a time: the screen is one decision
  /// made across a scrolling list, and writing to disk on every tap of a chip
  /// would be a write per tap for a choice that is not final until they leave.
  Future<void> setGenresOff(Set<String> genres, Set<String> strands) async {
    genresOff = {...genres};
    strandsOff = {...strands};
    await _prefs.setStringList(_kGenresOff, genresOff.toList());
    await _prefs.setStringList(_kStrandsOff, strandsOff.toList());
    Analytics.capture('genres set', {
      'genres_off': genresOff.length,
      'strands_off': strandsOff.length,
      'genres_on': kAllGenres.length - genresOff.length,
    });
    notifyListeners();
  }

  /// Whether this genre is dealt from. Everything is, until turned off.
  bool genreIsOn(String id) => !genresOff.contains(id);

  bool strandIsOn(String id) =>
      !strandsOff.contains(id) && genreIsOn(genreIdOf(id));

  Future<void> setTopicLevels(Map<String, int> levels) async {
    topicLevels = {...levels};
    await _prefs.setString(_kTopicLevels, jsonEncode(levels));
    Analytics.capture('levels set', {'subjects_rated': levels.length});
    notifyListeners();
  }

  static Map<String, int> _decodeLevels(String? raw) {
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      return {
        for (final e in decoded.entries)
          if (e.value is num) e.key.toString(): (e.value as num).round(),
      };
    } catch (_) {
      return {};
    }
  }

  Future<void> setTopicMix(Map<String, double> weights) async {
    topicWeights = {...weights};
    // Thinking is never on the wheel and never off the deck: every card that
    // asks something lives there, and those are the training.
    pickedTopics = {...weights.keys, 'thinking'};
    await _prefs.setString(
      _kTopicWeights,
      jsonEncode(weights.map((k, v) => MapEntry(k, v))),
    );
    await _prefs.setStringList(_kTopics, pickedTopics.toList());
    // Which subjects the wheel ended on, and how leaned it is. The names
    // decide what the pipeline writes next.
    Analytics.capture('mix set', {
      'topics': pickedTopics.length,
      'leaned_to': [
        for (final e
            in (weights.entries.toList()
                  ..sort((a, b) => b.value.compareTo(a.value)))
                .take(3))
          e.key,
      ].join(','),
    });
    notifyListeners();
  }

  /// Keeps the subjects the reader loves, in the order picked: the first
  /// run's one question, asked in the positive, and up to three of them.
  /// None is an answer too, and is kept as one. [by] is how it was given:
  /// `start reading` or `skip` in the first run, `profile` from Profile.
  Future<void> setLoved(
    List<String> keys, {
    String by = 'start reading',
  }) async {
    final List<String> before = lovedTopics;
    lovedTopics = _keptLoves(keys, most: kLovesMost.value);
    // Skipped a moment ago, and now loved: back in the mix.
    if (lovedTopics.any(_skipped.containsKey)) {
      await setSkips(_skipped.keys.toList(), by: 'loved');
    }
    await _prefs.setStringList(_kLoved, lovedTopics);
    await _seedLoves(lovedTopics, before: before);
    // How many, and which: the names decide what the bank writes next, as
    // the mix's do ('mix set').
    Analytics.capture('loves set', {
      'count': lovedTopics.length,
      'loved': lovedTopics.join(','),
      'by': by,
    });
    notifyListeners();
  }

  /// [keys] as loves: subjects the app has, each once, and at most [most]:
  /// the server's number where the reader is picking, and the greatest it
  /// can be where they are read back, so that bringing it down forgets
  /// nothing a reader said.
  static List<String> _keptLoves(Iterable<String> keys, {int? most}) =>
      List.unmodifiable(
        <String>{
          for (final String k in keys)
            if (kTopics.containsKey(k) && k != 'thinking') k,
        }.take(most ?? kLovesMost.max),
      );

  /// The figures of Your journey just seen, written over what was seen of
  /// them before, and today as the day they were.
  Future<void> rememberJourney(Map<String, double> seen) async {
    if (seen.isEmpty) return;
    journeySeen = {...journeySeen, ...seen};
    journeySeenOn = dateKey(today);
    await _prefs.setString(_kJourneySeen, jsonEncode(journeySeen));
    await _prefs.setString(_kJourneySeenOn, journeySeenOn!);
  }

  static Map<String, double> _decodeWeights(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      final out = <String, double>{};
      for (final entry in decoded.entries) {
        final key = entry.key;
        final value = entry.value;
        if (key is String && value is num) out[key] = value.toDouble();
      }
      return out;
    } catch (_) {
      return {};
    }
  }

  void setPlan(Plan value) {
    plan = value;
    notifyListeners();
  }

  /// Unlocks the Astute+ screens locally. No billing is wired up, so this
  /// only flips a stored flag — the paywall says as much when it calls it.
  Future<void> startPlusTrial() async {
    _paid = _heldPlus = true;
    Trace.instance.plus = true;
    await _prefs.setBool(_kPlus, true);
    // Said to the server now, not with the next things read: it is what
    // the answers by Claude are given on.
    unawaited(Trace.instance.sayPresence());
    Analytics.capture('trial started');
    Analytics.register('is_plus', true);
    notifyListeners();
  }

  /// What the store says the reader is entitled to.
  ///
  /// Kept in prefs so a launch with no network still opens on the right side
  /// of the paywall: the store is the truth, this is the last thing it said.
  Future<void> applyEntitlement(bool active) async {
    if (_paid == active) return;
    _paid = active;
    if (!_heldPlus) {
      _heldPlus = true;
      unawaited(_prefs.setBool(_kHeldPlus, true));
    }
    // Astute+ as the reader has it, which a gift still running keeps on.
    Trace.instance.plus = isPlus;
    await _prefs.setBool(_kPlus, active);
    // Said to the server now, not with the next things read: it is what
    // the answers by Claude are given on.
    unawaited(Trace.instance.sayPresence());
    // What the store said, not what a screen hoped: this is the one place
    // the plan actually changes, so it is the one place it is counted —
    // and the one place the profile is told at once, beside the store's
    // own word on the trial (Subscription.planFacts).
    Analytics.capture('plan changed', {'is_plus': active});
    Analytics.register('is_plus', isPlus);
    Analytics.person(set: {'is_plus': isPlus}, now: true);
    notifyListeners();
    // A plan bought in the gift's days takes the note about its end off
    // the morning it was to ride on.
    if (giftFrom != null) unawaited(refreshDailyReminder());
  }

  Future<void> endPlus() async {
    _paid = false;
    Trace.instance.plus = isPlus;
    await _prefs.setBool(_kPlus, false);
    Analytics.register('is_plus', isPlus);
    // Said to the server now, not with the next things read: it is what
    // the answers by Claude are given on.
    unawaited(Trace.instance.sayPresence());
    notifyListeners();
  }

  /// Gives the new reader Astute+ for [kGiftDaysKnob] days from today, held
  /// on the phone: nothing bought, nothing to cancel, and nothing the store
  /// knows of (lib/state/gift.dart says who is given it, and when). Once a
  /// reader, and once a phone.
  Future<void> startGift() async {
    final int days = kGiftDaysKnob.value;
    if (giftFrom != null || giftGiven || days <= 0) return;
    giftFrom = dateKey(today);
    _giftDaysKept = days;
    giftGiven = true;
    await _prefs.setString(_kGiftFrom, giftFrom!);
    await _prefs.setInt(_kGiftDaysKept, days);
    await _prefs.setBool(_kGiftGiven, true);
    // Said to the server now: the days it deals and the answers by Claude
    // are given on it.
    Trace.instance.plus = isPlus;
    unawaited(Trace.instance.sayPresence());
    Analytics.capture('gift started', {
      'days': days,
      'ends_on': dateKey(giftEndsOn!),
    });
    notifyListeners();
    // The note two days before its end rides on that morning's nudge.
    unawaited(refreshDailyReminder());
  }

  /// Notes the gift's end as it is said, so it is said once.
  Future<void> notedGiftEnd() async {
    giftEndShownOn = dateKey(today);
    await _prefs.setString(_kGiftEndShownOn, giftEndShownOn!);
  }

  /// Notes that the end of the store's free days was said, for the ones that
  /// ended on [ends].
  Future<void> notedTrialEnd(DateTime ends) async {
    trialEndShownFor = dateKey(ends);
    await _prefs.setString(_kTrialEndShownFor, trialEndShownFor!);
  }

  /// Wipes local state — used by "Sign out" on the profile.
  Future<void> signOut() async {
    // Said before the wipe, while there is still a streak to report losing.
    Analytics.capture('signed out', {
      'streak_days': streak,
      'days_completed': completedDates.length,
      'pills_read': pillsRead,
    });
    await _prefs.clear();
    // The experiment's draws belong to the phone, not to the account.
    await _prefs.setString(_kTasteVariant, tasteVariant);
    await _prefs.setString(_kSureSeed, SureAsk.seed);
    // So does the day the first run last offered the trial: never twice in
    // a day, whoever runs it.
    final String? offered = trialOfferedOn;
    if (offered != null) await _prefs.setString(_kTrialOfferedOn, offered);
    // And the days the first week's page and the first month's went up:
    // once each on this phone, whoever reads on it.
    final String? week = firstWeekOfferedOn;
    if (week != null) await _prefs.setString(_kFirstWeekOfferedOn, week);
    final String? month = firstMonthOfferedOn;
    if (month != null) await _prefs.setString(_kFirstMonthOfferedOn, month);
    // And that this phone gave its gift: the gift was the reader's and goes
    // with them, but signing out and starting again is not a second one.
    if (giftGiven) await _prefs.setBool(_kGiftGiven, true);
    // The store's free days are the phone's store account's, whoever reads.
    final String? trialEnd = trialEndShownFor;
    if (trialEnd != null) await _prefs.setString(_kTrialEndShownFor, trialEnd);
    if (_heldPlus) await _prefs.setBool(_kHeldPlus, true);
    // So do the looks the developer tools are trying on this phone.
    await DebugLooks.keep(_prefs);
    // And the first run's steps this phone has counted: a reader who signs
    // out and runs the first run again is not a new phone.
    await FirstSteps.instance.keep();
    // The clear above took the reader's own answer to "measure this?" with
    // it. An opt-out a sign-out quietly undoes is not a choice, it is a
    // delay — so it goes back down before anything else is written.
    unawaited(Analytics.persistChoice());
    // And this phone is no longer that reader. What the next person does
    // here is theirs, counted as somebody new.
    unawaited(Analytics.reset());
    // Somebody new has none of the last reader's facts stamped on them yet.
    _registered.clear();
    _profileSent = null;
    streak = 0;
    bestStreak = 0;
    sixtyBest = 0;
    lastCompletionDate = null;
    completedDates = [];
    savedIds = [];
    likedIds = [];
    dislikedIds = [];
    friendCodes = [];
    rungDates = {};
    readDays = {};
    dayLog = {};
    readStarts = {};
    saidIds = [];
    todayIndex = 0;
    pillsRead = 0;
    onboarded = false;
    pickedTopics = kTopicOrder.toSet();
    notificationsOn = true;
    notifyTime = kReminderDefault;
    freezes = _firstFreeze;
    frozeOn = null;
    frozeDays = 1;
    jollies = 0;
    jollyDays = [];
    jollyWeeks = [];
    streakTold = [];
    name = 'You';
    _paid = false;
    giftFrom = null;
    _giftDaysKept = null;
    giftEndShownOn = null;
    sixthDealtOn = null;
    sixthSaid = null;
    _sixthEveningKept = null;
    themeMode = ThemeMode.dark;
    MusicSound.load(_prefs);
    AiWords.load(_prefs);
    seenIds = {};
    unawaited(_prefs.remove(_kExploreDeal));
    unawaited(_prefs.remove(_kFeedMemory));
    _feedMemory = null;
    _feedMemorySaid = null;
    unawaited(_prefs.remove(_kReachedIds));
    reachedIds = [];
    revealedIds = {};
    summaries.forget();
    unawaited(ResumeKept.clear());
    sharpen.forget();
    pushAsked = false;
    pushDeferrals = 0;
    pushDeferredOn = null;
    trial = null;
    _trialWarnedFor = null;
    _trialWarnedAt = null;
    reviewAsks = 0;
    reviewAskedOn = null;
    _askedOn = null;
    accountOffered = false;
    widgetAsked = false;
    firstDayCelebratedOn = null;
    profileTipShown = false;
    skillsAskedOn = null;
    pushTokens = [];
    place = null;
    placeRemovedAt = null;
    locationPermission = kLocationNotAsked;
    placeAsks = 0;
    placeDeferredAfter = null;
    placeCheckedAt = null;
    ownIdsToday = {};
    reviewIdsToday = {};
    answers = {};
    judgements = [];
    readingLog = [];
    pathsOpened = [];
    pathMarks = {};
    unawaited(_prefs.remove(_kPathMarks));
    unawaited(GoalProgress.instance.forget());
    unawaited(CourseProgress.instance.forget());
    journeySeen = {};
    journeySeenOn = null;
    journeyClear = null;
    weekShownFor = null;
    weekAccountShown = 0;
    weekAccountDeclined = false;
    notes = {};
    reactions = {};
    topicWeights = {};
    topicLevels = {};
    genresOff = {};
    strandsOff = {};
    lovedTopics = const [];
    lessSignals = [];
    understoodOn = '';
    suggestOn = '';
    suggestSkip = {};
    genresMore = {};
    partsOffer = null;
    deckHistory = {};
    // Whoever reads here next starts as a new reader does.
    firstDays = true;
    await _prefs.setBool(_kFirstDays, true);
    await _startNewDay();
    notifyListeners();
  }

  /// How many times the reminder sheet may be answered "Not now": the first
  /// time it comes, and twice more.
  static const int kPushDeferralsAllowed = 3;

  /// The days a "Not now" holds the reminder sheet back for.
  static const int kPushAskGapDays = 3;

  /// The two, as the server may tune them (`app.tunables`, docs/REMOTE.md):
  /// the build's own above whenever it says nothing, or something out of
  /// range.
  static const RemoteNumber kPushDeferralsKnob = RemoteNumber(
    'push.deferralsAllowed',
    fallback: kPushDeferralsAllowed,
    min: 1,
    max: 10,
  );
  static const RemoteNumber kPushAskGapKnob = RemoteNumber(
    'push.askGapDays',
    fallback: kPushAskGapDays,
    min: 1,
    max: 30,
  );

  /// The reminder sheet, and the system's prompt behind it, held back from
  /// the server (`push.ask`) — for a week whose notifications would not
  /// arrive, say: nothing is spent, and the sheet comes when it is back on.
  /// On as built.
  static const RemoteFlag kPushAskFlag = RemoteFlag('push.ask', fallback: true);

  /// When the reminder sheet first comes: to a reader who came back, as
  /// built (`cameBack`), or at the end of the very first finished day
  /// (`firstDay`) — the one question about the sheet worth an experiment
  /// (`push.firstAsk`). Asked on the first evening it reaches everybody who
  /// finishes a day; asked later, only those who returned, and those say
  /// yes more often. Read on that first evening and at no other time, as
  /// that is the only one where the two part ways.
  static const RemoteExperiment kPushFirstAskExperiment = RemoteExperiment(
    'push.firstAsk',
    variants: ['cameBack', 'firstDay'],
    fallback: 'cameBack',
  );

  /// Whether the reader has come back: finished a day later than the first
  /// one they read on. The first day is the app's, to show what it is; a
  /// question at the end of it, about reminders or an account, lands on
  /// somebody who has read five cards and decided nothing yet. A reader who
  /// comes back another day has decided something, and is the one to ask.
  bool get cameBack {
    if (completedDates.isEmpty) return false;
    final String last = completedDates.reduce(
      (a, b) => a.compareTo(b) > 0 ? a : b,
    );
    bool before(String day) => day.compareTo(last) < 0;
    return completedDates.any(before) || readDays.keys.any(before);
  }

  /// True when the question about notifications is waiting to be put: the
  /// reader came back for a day and finished it ([cameBack]), the system's
  /// prompt has not been spent, and the daily nudge has not been switched
  /// off. Asked any sooner, it spends the single prompt iOS allows on
  /// somebody who does not yet know what the app is.
  ///
  /// The question is the app's own sheet first (see main.dart), and "Not
  /// now" there spends nothing: it comes back on a day finished
  /// [kPushAskGapDays] later, and after the [kPushDeferralsAllowed]th it
  /// stops coming — both as the server may tune them, which may also hold
  /// the question back ([kPushAskFlag]) or put it on the first evening
  /// ([kPushFirstAskExperiment]).
  bool get shouldAskForPush {
    if (pushAsked || !notificationsOn) return false;
    if (!kPushAskFlag.on(_here)) return false;
    if (pushDeferrals >= kPushDeferralsKnob.value) return false;
    if (!cameBack && !_asksOnFirstDay) return false;
    if (pushDeferrals == 0) return true;
    final DateTime? last = _dateOf(lastCompletionDate);
    final DateTime? said = _dateOf(pushDeferredOn);
    return last != null &&
        (said == null || daysBetween(said, last) >= kPushAskGapKnob.value);
  }

  /// Whether this is the end of the reader's first finished day, and the
  /// experiment on the sheet's moment has them asked on it.
  ///
  /// The owner's decision (December 2026): every reader is asked at the end
  /// of their first finished day, the five read, never at the start; the
  /// experiment that held it back to a later day is no longer read.
  bool get _asksOnFirstDay => dayClosed && completedDates.length == 1;

  /// The reader answered the reminder sheet "Not now". Nothing of the
  /// system's is spent; the sheet waits [kPushAskGapDays] days.
  Future<void> notedPushDeferred() async {
    pushDeferrals += 1;
    pushDeferredOn = dateKey(today);
    await _prefs.setInt(_kPushDeferrals, pushDeferrals);
    await _prefs.setString(_kPushDeferredAfter, pushDeferredOn!);
    notifyListeners();
  }

  /// True at a moment worth asking the store for a rating: today's five
  /// just read, the question about notifications answered on an earlier day
  /// and not waiting to be put again, and one of the three moments due
  /// ([_reviewMomentDue]). Answered is the system's prompt, a "Not now" on
  /// the app's own sheet, or the nudge switched off. A reader who kept seven
  /// days has decided the app is theirs; the stars that come in the first
  /// week otherwise come mostly from those who left. The server can ask for
  /// a longer run or a shorter one ([kReviewStreakKnob]), or hold the
  /// prompt back ([kReviewAskFlag]); a question about notifications it
  /// holds back is not waited for.
  bool get shouldAskForReview =>
      _reviewMomentDue &&
      !askedLately &&
      (pushAsked ||
          pushDeferrals > 0 ||
          !notificationsOn ||
          !kPushAskFlag.on(_here)) &&
      !shouldAskForPush &&
      dayClosed &&
      kReviewAskFlag.on(_here);

  /// Which of the three moments has come: the first at a week of days in a
  /// row ([kReviewStreakKnob]); the next two at [kReviewLaterDays] days read
  /// in all, each at least [kReviewGapDays] after the ask before it.
  bool get _reviewMomentDue {
    if (reviewAsks == 0) return liveStreak >= kReviewStreakKnob.value;
    final List<int> later = [kReviewLaterKnob.value, kReviewLaterDays.last];
    if (reviewAsks > later.length) return false;
    final DateTime? last = DateTime.tryParse(reviewAskedOn ?? '');
    if (last != null && daysBetween(last, today) < kReviewGapDays) {
      return false;
    }
    // The finished days a phone keeps stop at the last thirty: past those,
    // the days with a card read in them are counted too.
    final int due = later[reviewAsks - 1];
    if (completedDates.length < math.min(due, 30)) return false;
    return due <= 30 || {...completedDates, ...readDays.keys}.length >= due;
  }

  /// True when the home-screen widget is worth showing of the app's own
  /// accord: a day just finished, the [kWidgetAskDays]th or later, and the
  /// sheet never put. A widget on the home screen is the day's first card
  /// seen without opening anything, every morning; built, and never
  /// offered, it was found only by readers who went looking. Not on the
  /// evening the first week's page or the first month's rose
  /// ([firstOfferRoseToday]): that evening asks nothing more.
  bool get shouldAskForWidget =>
      kWidgetAskFlag.on(_here) &&
      !widgetAsked &&
      !askedLately &&
      dayClosed &&
      completedDates.length >= kWidgetAskDay.value &&
      !firstOfferRoseToday;

  /// The widget's sheet (`widget.ask`), which the server can hold back:
  /// the widget stays in the phone's own gallery. On as built.
  static const RemoteFlag kWidgetAskFlag = RemoteFlag(
    'widget.ask',
    fallback: true,
  );

  /// The days finished before the widget is offered: the second, once the
  /// first day's own questions — the reminder, the account — have had theirs.
  static const int kWidgetAskDays = 2;

  /// The same, as the server may move it (`widgetAsk.day`): no later than
  /// the thirtieth, the last of the finished days a phone keeps.
  static const RemoteNumber kWidgetAskDay = RemoteNumber(
    'widgetAsk.day',
    fallback: kWidgetAskDays,
    min: 2,
    max: 30,
  );

  /// Noted before the sheet is shown, so it is put once whatever happens.
  Future<void> notedWidgetAsked() async {
    widgetAsked = true;
    await _prefs.setBool(_kWidgetAsked, true);
  }

  /// The days read in all at the second and the third ask.
  static const List<int> kReviewLaterDays = [30, 100];

  /// The second's, as the server may move it (`review.laterDay`).
  static const RemoteNumber kReviewLaterKnob = RemoteNumber(
    'review.laterDay',
    fallback: 30,
    min: 14,
    max: 99,
  );

  /// The least time between two asks.
  static const int kReviewGapDays = 30;

  /// The days in a row that end in the rating prompt: a week, as built.
  static const int kReviewStreakDays = 7;

  /// The same, as the server may tune it (`review.streakDays`).
  static const RemoteNumber kReviewStreakKnob = RemoteNumber(
    'review.streakDays',
    fallback: kReviewStreakDays,
    min: 3,
    max: 60,
  );

  /// The store's rating prompt, held back from the server (`review.ask`) —
  /// for the week a release has a fault that would earn it the stars it
  /// deserves. Nothing is spent: it is asked once it is back on. On as
  /// built.
  static const RemoteFlag kReviewAskFlag = RemoteFlag(
    'review.ask',
    fallback: true,
  );

  /// Noted before the prompt is shown, so a failure to show it is not a
  /// reason to ask again.
  Future<void> notedReviewAsked() async {
    reviewAsks += 1;
    reviewAskedOn = dateKey(today);
    await _prefs.setInt(_kReviewAsks, reviewAsks);
    await _prefs.setString(_kReviewAskedOn, reviewAskedOn!);
    await _prefs.setBool(_kReviewAsked, true);
  }

  /// True when an account is worth offering of the app's own accord: the
  /// reader came back for a day and finished it ([cameBack]), so there are
  /// days a new phone would lose, and the offer has not been made before.
  /// The intro no longer leads with a sign-in, so this is where most readers
  /// first hear an account exists. main.dart chooses the moment, after the
  /// reminder sheet, and only where a sign-in can run. The server can hold
  /// the offer back ([kAccountOfferFlag]); Profile's row is always there.
  /// Not on the evening the first week's page or the first month's rose
  /// ([firstOfferRoseToday]).
  bool get shouldOfferAccount =>
      !accountOffered &&
      !askedLately &&
      cameBack &&
      (kAccountOfferDay.value <= 2 ||
          completedDates.length >= kAccountOfferDay.value) &&
      !firstOfferRoseToday &&
      kAccountOfferFlag.on(_here);

  /// The finished day the account is offered at the end of
  /// (`account.offerDay`): 2, as built, is the first the reader came back
  /// for, whether or not they had finished the one before it. No later than
  /// the thirtieth, the last of the finished days a phone keeps.
  static const RemoteNumber kAccountOfferDay = RemoteNumber(
    'account.offerDay',
    fallback: 2,
    min: 2,
    max: 30,
  );

  /// The account's sheet, held back from the server (`account.offer`) —
  /// for a day the sign-in itself is down, say. On as built.
  static const RemoteFlag kAccountOfferFlag = RemoteFlag(
    'account.offer',
    fallback: true,
  );

  /// Whether the server lets the app offer an account of its own accord:
  /// the sheet after the first day, and the line under Sunday's week.
  bool get accountOfferOn => kAccountOfferFlag.on(_here);

  /// Noted before the sheet rises, so a sheet that fails to show is not a
  /// reason to put it again.
  Future<void> notedAccountOffered() async {
    accountOffered = true;
    await _prefs.setBool(_kAccountOffered, true);
  }

  /// Records the answer to that question, whatever it was. A refusal is
  /// remembered as firmly as a yes: asking twice is not possible anyway.
  Future<void> notedPushAnswer({String? token}) async {
    pushAsked = true;
    await _prefs.setBool(_kPushAsked, true);
    if (token != null && !pushTokens.contains(token)) {
      pushTokens = [...pushTokens, token];
      await _prefs.setStringList(_kPushTokens, pushTokens);
    }
    notifyListeners();
    // The reader has just answered the system's notification prompt. If they
    // said yes, the daily nudge can be armed now rather than at the next
    // launch.
    await refreshDailyReminder();
  }

  /// A token can be reissued by the system; one that changed is one the
  /// server can no longer reach.
  Future<void> rememberPushToken(String token) async {
    if (pushTokens.contains(token)) return;
    pushTokens = [...pushTokens, token];
    await _prefs.setStringList(_kPushTokens, pushTokens);
    notifyListeners();
  }

  // ── The days between two questions ────────────────────────────────────

  /// The least days from one sheet the app raises by itself to the next
  /// (`asks.gapDays`): 0, as built, where one a sitting is all it keeps to.
  /// It holds back the account, the place, the widget, the store's rating
  /// and What you want to learn. The reminder's sheet has days of its own
  /// (`push.askGapDays`) and counts as one of them once it is put; Sunday's
  /// week and a new version's window ask nothing and wait for nobody.
  static const RemoteNumber kAsksGap = RemoteNumber(
    'asks.gapDays',
    fallback: 0,
    min: 0,
    max: 14,
  );

  /// The beat between a sheet's moment arriving and the sheet rising
  /// (`asks.waitMs`), so what the reader just did lands first.
  static const RemoteNumber kAsksWait = RemoteNumber(
    'asks.waitMs',
    fallback: 1500,
    min: 500,
    max: 10000,
  );

  /// The beat between the finished day's shelf landing and what rises over
  /// it once: a level, the first week's page, the streak's moment
  /// (`done.momentMs`).
  static const RemoteNumber kDoneMoment = RemoteNumber(
    'done.momentMs',
    fallback: 650,
    min: 0,
    max: 5000,
  );

  /// How long a sheet waits, in milliseconds: never less than half a second
  /// after a moment would have risen, which it would otherwise shut out.
  static int get asksWaitMs =>
      math.max(kAsksWait.value, kDoneMoment.value + 500);

  /// The day a sheet of the app's own was last put, as a date key.
  String? _askedOn;

  /// Whether one was put too few days ago for another ([kAsksGap]).
  bool get askedLately {
    final int gap = kAsksGap.value;
    final DateTime? last = gap > 0 ? _dateOf(_askedOn) : null;
    return last != null && daysBetween(last, today) < gap;
  }

  /// Notes that one is being put, by any of the sheets (main.dart).
  Future<void> notedAsk() async {
    _askedOn = dateKey(today);
    await _prefs.setString(_kAskedOn, _askedOn!);
  }

  // ── Where the reader lives ────────────────────────────────────────────

  /// The reader's word on their location (see [locationPermission]), as
  /// PostHog's `location_permission` carries it.
  static const String kLocationNotAsked = 'not_asked';
  static const String kLocationGranted = 'granted';
  static const String kLocationDenied = 'denied';
  static const String kLocationOff = 'off';

  /// The profile's properties a place fills, and takes back when removed.
  static const List<String> kPlaceProfileKeys = [
    'place_country',
    'place_region',
    'place_city',
  ];

  /// A reader moves rarely, and a week is soon enough to notice: the phone
  /// is asked again no more often than this.
  static const Duration kPlaceRefreshEvery = Duration(days: 7);

  /// A read that found nothing — no fix indoors, no name for the point — is
  /// tried again a day later rather than at every return to the app.
  static const Duration kPlaceRetryEvery = Duration(days: 1);

  /// The app's own sheet first asks once [kPlaceFirstAskDay] days are
  /// finished, and never in a sitting something else was asked in: the
  /// reminder, due on the same evening, goes first. "Not now" is asked once
  /// more, once
  /// [kPlaceLastAskDay] are, and that is the end of it: Profile keeps the
  /// switch.
  static const int kPlaceFirstAskDay = 2;
  static const int kPlaceLastAskDay = 7;
  static const int kPlaceAsksAllowed = 2;

  /// The two days, as the server may move them (`app.tunables`): no later
  /// than the thirtieth, the last of the finished days a phone keeps, and
  /// the second after the first (tool/remote/parts/app.py refuses them the
  /// other way round).
  static const RemoteNumber kPlaceFirstAskKnob = RemoteNumber(
    'place.firstAskDay',
    fallback: kPlaceFirstAskDay,
    min: 1,
    max: 20,
  );
  static const RemoteNumber kPlaceLastAskKnob = RemoteNumber(
    'place.lastAskDay',
    fallback: kPlaceLastAskDay,
    min: 2,
    max: 30,
  );

  /// The place's sheet, held back from the server (`place.ask`) — for the
  /// days the phone's geocoder is not answering, say. Explore's shelf and
  /// Profile still ask when the reader asks them to. On as built.
  static const RemoteFlag kPlaceAskFlag = RemoteFlag(
    'place.ask',
    fallback: true,
  );

  /// True when the app's sheet about the place is waiting to be put: the
  /// reader has no place, has never been asked by the system, and has
  /// finished their second day — or said "Not now" once, has finished a
  /// seventh, and a day since — the two days as the server may move them.
  /// main.dart chooses the moment. Not on the evening the first week's page
  /// or the first month's rose ([firstOfferRoseToday]).
  bool get shouldAskForPlace {
    if (place != null || locationPermission != kLocationNotAsked) return false;
    if (!kPlaceAskFlag.on(_here)) return false;
    if (firstOfferRoseToday || askedLately) return false;
    final int days = completedDates.length;
    if (placeAsks == 0) return days >= kPlaceFirstAskKnob.value;
    if (placeAsks >= kPlaceAsksAllowed) return false;
    final String? last = lastCompletionDate;
    final String? after = placeDeferredAfter;
    return days >= kPlaceLastAskKnob.value &&
        last != null &&
        (after == null || last.compareTo(after) > 0);
  }

  /// The sheet was put to the reader, from wherever: it counts towards the
  /// two the app ever asks of its own accord.
  Future<void> notedPlaceAsked() async {
    placeAsks += 1;
    await _prefs.setInt(_kPlaceAsks, placeAsks);
  }

  /// The reader answered the sheet "Not now". Nothing of the system's is
  /// spent; the sheet waits for a seventh day, and a day finished after
  /// this one.
  Future<void> notedPlaceDeferred() async {
    placeDeferredAfter = lastCompletionDate;
    final String? after = placeDeferredAfter;
    if (after == null) {
      await _prefs.remove(_kPlaceDeferredAfter);
    } else {
      await _prefs.setString(_kPlaceDeferredAfter, after);
    }
    notifyListeners();
  }

  /// What the reader and the system have said about their location: one of
  /// the four words of [locationPermission].
  Future<void> notedLocationPermission(String word) async {
    if (locationPermission == word) return;
    locationPermission = word;
    await _prefs.setString(_kLocationPermission, word);
    notifyListeners();
  }

  Future<Place?>? _placeReading;

  /// Asks the phone where the reader is, and keeps the place it names —
  /// [from] says who asked: the sheet's moment (`day done`), `explore`,
  /// `profile`, the weekly `refresh`, or `settings` for a permission given
  /// there. Two asks at once are one read. Null when the phone could not
  /// say; the weekly read tries again a day later.
  Future<Place?> readPlace({required String from, DateTime? now}) =>
      _placeReading ??= _readPlace(
        from,
        now ?? DateTime.now(),
      ).whenComplete(() => _placeReading = null);

  Future<Place?> _readPlace(String from, DateTime now) async {
    placeCheckedAt = now;
    await _prefs.setString(_kPlaceCheckedAt, now.toUtc().toIso8601String());
    final Place? found = await PlaceFinder.instance.find();
    // A reader who removed it while the phone was still looking keeps it
    // removed.
    if (found == null || locationPermission == kLocationOff) return null;
    await setPlace(found, from: from);
    return found;
  }

  /// Keeps [next] as where the reader lives: on the phone, in the backup
  /// (where the server reads it to deal), and, to the city, on PostHog's
  /// profile. Said as `place set` — except for a weekly read that found
  /// the reader where they were, which is no news.
  Future<void> setPlace(Place next, {required String from}) async {
    final bool changed = !next.samePlaceAs(place);
    place = next;
    placeRemovedAt = null;
    await _prefs.setString(_kPlace, jsonEncode(next.toJson()));
    await _prefs.remove(_kPlaceRemovedAt);
    if (changed || from != 'refresh') {
      // Country, region and city: the point stays out of every event, and
      // out of the trace, which keeps these three under short names.
      Analytics.capture('place set', {
        'country': next.country,
        'region': next.region ?? next.regionName,
        'city': next.city,
        'changed': changed,
        'from': from,
      });
    }
    notifyListeners();
  }

  /// Forgets where the reader lives, everywhere it was kept: on the phone
  /// at once, in the backup with the next write (which replaces the whole
  /// document, `place` and all), and on PostHog's profile, which is told
  /// to drop it with the event that says so. The phone is not asked again
  /// until the reader switches it back on.
  Future<void> clearPlace() async {
    place = null;
    final DateTime removed = DateTime.now();
    placeRemovedAt = removed;
    locationPermission = kLocationOff;
    await _prefs.remove(_kPlace);
    await _prefs.setString(_kPlaceRemovedAt, removed.toUtc().toIso8601String());
    await _prefs.setString(_kLocationPermission, kLocationOff);
    unawaited(Analytics.forgetPerson(kPlaceProfileKeys));
    Analytics.capture('place removed', {r'$unset': kPlaceProfileKeys});
    notifyListeners();
  }

  /// Reads the place again when it is due, so that a move is noticed: at
  /// launch and at every return to the app, for a reader who allowed it,
  /// at most once every [kPlaceRefreshEvery] — or a day after a read that
  /// found nothing. It never prompts.
  ///
  /// It also hears what changed in the phone's settings. A permission taken
  /// back there stops the reading, and the place already kept stays until
  /// the reader removes it; one given there, by a reader who said yes on
  /// the app's sheet and no to the system's, starts it.
  Future<void> refreshPlaceIfDue({DateTime? now}) async {
    final String said = locationPermission;
    if (said != kLocationGranted && said != kLocationDenied) return;
    final PlaceFinder finder = PlaceFinder.instance;
    if (!finder.canAsk || _placeReading != null) return;
    final DateTime clock = now ?? DateTime.now();
    final LocationAccess access = await finder.access();
    // Location switched off for the whole phone: next time.
    if (access == LocationAccess.unavailable) return;
    if (access != LocationAccess.granted) {
      if (said == kLocationGranted) {
        await notedLocationPermission(kLocationDenied);
      }
      return;
    }
    if (said == kLocationDenied) {
      await notedLocationPermission(kLocationGranted);
      await readPlace(from: 'settings', now: clock);
      return;
    }
    final DateTime? last = placeCheckedAt;
    final Duration every = place == null
        ? kPlaceRetryEvery
        : kPlaceRefreshEvery;
    // A clock moved back before the last read counts as due, once.
    if (last != null) {
      final Duration since = clock.difference(last);
      if (!since.isNegative && since < every) return;
    }
    await readPlace(from: 'refresh', now: clock);
  }

  static String _locationWord(String? raw) => switch (raw) {
    kLocationGranted || kLocationDenied || kLocationOff => raw!,
    _ => kLocationNotAsked,
  };

  /// What this phone knows about the reader, for the account to hold.
  ReaderSnapshot snapshot() => ReaderSnapshot(
    name: name,
    streak: streak,
    bestStreak: bestStreak,
    lastCompletionDate: lastCompletionDate,
    completedDates: List<String>.from(completedDates),
    savedIds: List<String>.from(savedIds),
    likedIds: List<String>.from(likedIds),
    dislikedIds: List<String>.from(dislikedIds),
    friendCodes: List<String>.from(friendCodes),
    rungDates: Map<String, String>.from(rungDates),
    readDays: {
      for (final e in readDays.entries) e.key: List<String>.from(e.value),
    },
    dayLog: {for (final e in dayLog.entries) e.key: List<int>.from(e.value)},
    saidIds: List<String>.from(saidIds),
    seenIds: seenIds.toList(),
    pillsRead: pillsRead,
    answers: Map<String, Answer>.from(answers),
    judgements: List<Judgement>.from(judgements),
    readingLog: List<CardReadEntry>.from(readingLog),
    reactions: Map<String, String>.from(reactions),
    pathMarks: {
      ...pathMarks,
      // The lessons finished are steps of the paths: they travel with them.
      for (final String id in CourseProgress.instance.done) 'lesson:$id': '1',
    },
    notes: Map<String, CardNote>.from(notes),
    pickedTopics: pickedTopics.toList(),
    topicWeights: Map<String, double>.from(topicWeights),
    topicLevels: Map<String, int>.from(topicLevels),
    genresOff: genresOff.toList(),
    strandsOff: strandsOff.toList(),
    lovedTopics: List<String>.from(lovedTopics),
    lovesSeeded: _prefs.getBool(_kLovesSeeded) ?? false,
    pushTokens: List<String>.from(pushTokens),
    place: place,
    placeRemovedAt: placeRemovedAt,
    giftFrom: giftFrom,
    giftDays: giftFrom == null ? null : _giftDaysKept,
    giftEndSaid: giftEndShownOn,
  );

  /// Takes on a snapshot that has already been merged, and stores it.
  ///
  /// Today's deck is deliberately left alone. The reader is part-way through
  /// five cards; re-dealing under them because a sign-in finished would lose
  /// the one thing they were actually doing.
  Future<void> adopt(ReaderSnapshot s) async {
    name = s.name;
    streak = s.streak;
    bestStreak = s.bestStreak;
    lastCompletionDate = s.lastCompletionDate;
    completedDates = List<String>.from(s.completedDates);
    savedIds = List<String>.from(s.savedIds);
    likedIds = List<String>.from(s.likedIds);
    dislikedIds = List<String>.from(s.dislikedIds);
    friendCodes = List<String>.from(s.friendCodes);
    rungDates = Map<String, String>.from(s.rungDates);
    readDays = {
      for (final e in s.readDays.entries) e.key: List<String>.from(e.value),
    };
    dayLog = {for (final e in s.dayLog.entries) e.key: List<int>.from(e.value)};
    saidIds = List<String>.from(s.saidIds);
    seenIds = s.seenIds.toSet();
    pillsRead = s.pillsRead;
    answers = Map<String, Answer>.from(s.answers);
    judgements = List<Judgement>.from(s.judgements);
    readingLog = List<CardReadEntry>.from(s.readingLog);
    reactions = Map<String, String>.from(s.reactions);
    pathMarks = {
      for (final MapEntry<String, String> e in s.pathMarks.entries)
        if (!e.key.startsWith('lesson:')) e.key: e.value,
    };
    for (final String key in s.pathMarks.keys) {
      if (key.startsWith('lesson:')) {
        unawaited(CourseProgress.instance.finish(key.substring(7)));
      }
    }
    notes = Map<String, CardNote>.from(s.notes);
    if (s.pickedTopics.isNotEmpty) pickedTopics = s.pickedTopics.toSet();
    topicWeights = Map<String, double>.from(s.topicWeights);
    topicLevels = Map<String, int>.from(s.topicLevels);
    genresOff = s.genresOff.toSet();
    strandsOff = s.strandsOff.toSet();
    lovedTopics = _keptLoves(s.lovedTopics);
    // A backup from before the loves were weights: they become weights now.
    await _prefs.setBool(_kLovesSeeded, s.lovesSeeded);
    pushTokens = List<String>.from(s.pushTokens);
    place = s.place;
    placeRemovedAt = s.placeRemovedAt;
    // The gift as the account has it: from its first day on whichever phone
    // gave it, so a second phone keeps those days and gives no more.
    giftFrom = s.giftFrom;
    _giftDaysKept = giftFrom == null ? null : s.giftDays;
    giftEndShownOn = s.giftEndSaid;
    giftGiven = giftGiven || giftFrom != null;
    // A place removed on another phone stops this one reading it again; a
    // place set on another phone since this one removed it is the reader's
    // newer word, and this phone's "off" no longer stands.
    if (place == null &&
        placeRemovedAt != null &&
        (locationPermission == kLocationGranted ||
            locationPermission == kLocationDenied)) {
      locationPermission = kLocationOff;
    } else if (place != null && locationPermission == kLocationOff) {
      locationPermission = kLocationNotAsked;
    }

    await _prefs.setString(_kName, name);
    await _prefs.setInt(_kStreak, streak);
    await _prefs.setInt(_kBestStreak, bestStreak);
    if (lastCompletionDate != null) {
      await _prefs.setString(_kLastCompletion, lastCompletionDate!);
    }
    await _prefs.setStringList(_kCompletedDates, completedDates);
    await _prefs.setStringList(_kSavedIds, savedIds);
    await _prefs.setStringList(_kLikedIds, likedIds);
    await _prefs.setStringList(_kDislikedIds, dislikedIds);
    await _prefs.setStringList(_kFriendCodes, friendCodes);
    await _prefs.setString(_kRungDates, jsonEncode(rungDates));
    await _prefs.setString(_kReadDays, jsonEncode(readDays));
    await _prefs.setString(_kDayLog, jsonEncode(dayLog));
    await _prefs.setString(_kReadingLog, ReadingLog.encode(readingLog));
    await _prefs.setString(_kReactions, jsonEncode(reactions));
    await _prefs.setString(_kPathMarks, jsonEncode(pathMarks));
    await _prefs.setString(_kNotes, CardNotes.encode(notes));
    await _prefs.setStringList(_kSaidIds, saidIds);
    await _prefs.setStringList(_kSeenIds, seenIds.toList());
    await _prefs.setInt(_kPillsRead, pillsRead);
    await _prefs.setStringList(_kTopics, pickedTopics.toList());
    await _prefs.setString(_kTopicWeights, jsonEncode(topicWeights));
    await _prefs.setString(_kTopicLevels, jsonEncode(topicLevels));
    await _prefs.setStringList(_kLoved, lovedTopics);
    if (!(_prefs.getBool(_kLovesSeeded) ?? false))
      await _seedLoves(lovedTopics);
    await _prefs.setStringList(_kPushTokens, pushTokens);
    final Place? kept = place;
    final DateTime? removed = placeRemovedAt;
    if (kept == null) {
      await _prefs.remove(_kPlace);
    } else {
      await _prefs.setString(_kPlace, jsonEncode(kept.toJson()));
    }
    if (removed == null) {
      await _prefs.remove(_kPlaceRemovedAt);
    } else {
      await _prefs.setString(
        _kPlaceRemovedAt,
        removed.toUtc().toIso8601String(),
      );
    }
    await _prefs.setString(_kLocationPermission, locationPermission);
    final String? gift = giftFrom;
    if (gift == null) {
      await _prefs.remove(_kGiftFrom);
    } else {
      await _prefs.setString(_kGiftFrom, gift);
      await _prefs.setBool(_kGiftGiven, true);
    }
    final int? giftFor = _giftDaysKept;
    if (giftFor == null) {
      await _prefs.remove(_kGiftDaysKept);
    } else {
      await _prefs.setInt(_kGiftDaysKept, giftFor);
    }
    final String? giftEnd = giftEndShownOn;
    if (giftEnd != null) await _prefs.setString(_kGiftEndShownOn, giftEnd);
    // Astute+ as the gift now has it, said to the server.
    if (Trace.instance.plus != isPlus) {
      Trace.instance.plus = isPlus;
      unawaited(Trace.instance.sayPresence());
    }
    await _saveAnswers();
    await _noteClimb();
    notifyListeners();
  }

  /// True/false for the last 7 calendar days, oldest first.
  List<bool> weekCompletion() {
    final set = completedDates.toSet();
    return List.generate(7, (i) {
      final d = dayShift(today, i - 6);
      return set.contains(dateKey(d));
    });
  }
}

/// A day, said without spoiling it.
class DaySummary {
  const DaySummary({
    required this.edition,
    required this.squares,
    required this.asked,
    required this.right,
    required this.sure,
    required this.streak,
  });

  /// One square a card: read, right, wrong, a side taken, or passed.
  static const String readSquare = '\u2b1c';
  static const String rightSquare = '\u{1f7e9}';
  static const String wrongSquare = '\u{1f7e5}';
  static const String sidedSquare = '\u{1f7e8}';
  static const String passedSquare = '\u2b1b';

  final int edition;
  final String squares;

  /// Cards that could be marked and were answered, and how many went right.
  final int asked;
  final int right;

  /// The confidence the reader put on today's answers, averaged, or null
  /// when nothing today carried one.
  final double? sure;
  final int streak;
}

/// One confidence level and how it actually turned out.
class CalibrationBucket {
  /// What the reader claimed, as a percentage.
  final int said;
  final int count;
  final int right;

  const CalibrationBucket(this.said, this.count, this.right);

  /// What actually happened, as a percentage.
  double get actual => count == 0 ? 0 : right / count * 100;

  /// Positive when the reader was more sure than they should have been.
  double get gap => said - actual;
}

/// How one principle is going, across every context of it the reader has met.
class Mastery {
  final Principle principle;

  /// Contexts met, and of those how many were got right.
  final int met;
  final int right;

  /// How many contexts of this principle exist at all.
  final int contexts;

  const Mastery(
    this.principle, {
    required this.met,
    required this.right,
    required this.contexts,
  });

  double get share => met == 0 ? 0 : right / met;

  /// One instance proves nothing either way; the label waits for a second.
  bool get isSettled => met >= 2;

  bool get isWeak => isSettled && share < 0.5;
}

/// Two windows of the same run, so the reader can see whether the distance
/// between how sure they were and how right they were is actually closing.
class Trend {
  /// Signed gaps in points; positive means overconfident.
  final double early;
  final double recent;
  final int window;

  const Trend({
    required this.early,
    required this.recent,
    required this.window,
  });

  /// Positive means the gap has narrowed, whichever side it started on.
  double get closedBy => early.abs() - recent.abs();

  /// A couple of points either way is noise, not progress.
  bool get isMoving => closedBy.abs() >= 3;

  bool get isImproving => isMoving && closedBy > 0;
}
