// The switches, numbers and experiments the server can set: each the
// build's own until the document says otherwise in a way this build can
// take, each read where it matters, and every one of them in the list the
// checker holds documents to.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:astuto/screens/profile_screen.dart' show kProfileTopics;
import 'package:astuto/books/resume_kept.dart' show kResumeDays;
import 'package:astuto/courses/mini_dock.dart' show kDockSolid;
import 'package:astuto/explore/blocks/bets/day_others.dart';
import 'package:astuto/explore/blocks/core/daily_card_block.dart';
import 'package:astuto/explore/blocks/core/daily_card_line.dart';
import 'package:astuto/explore/blocks/core/daily_card_poll.dart';
import 'package:astuto/explore/blocks/core/daily_card_rows.dart';
import 'package:astuto/explore/blocks/core/daily_card_stance.dart';
import 'package:astuto/sync/daily_says.dart';
import 'package:astuto/widgets/astute_sheet.dart' show kSheetWhole;
import 'package:astuto/widgets/astute_window.dart';
import 'package:astuto/explore/blocks/core/continue_block.dart'
    show kContinueCourses;
import 'package:astuto/explore/blocks/bets/three.dart'
    show
        FiveInline,
        kChallengeFacts,
        kChallengeHand,
        kChallengeInvite,
        kChallengeLine,
        kChallengePlay,
        kChallengeTitle;
import 'package:astuto/explore/blocks/core/shelf_blocks.dart' show TopBlock;
import 'package:astuto/explore/blocks/core/skills_row_block.dart';
import 'package:astuto/explore/blocks/core/cards_see_all.dart';
import 'package:astuto/widgets/less_more.dart';
import 'package:astuto/widgets/news/news_ask.dart';
import 'package:astuto/widgets/skills_sheet.dart' show SkillRow;
import 'package:astuto/remote/widget_knobs.dart';
import 'package:astuto/widgets/widget_ask.dart';
import 'package:astuto/widgets/deeper_sheet.dart' show kDeeperParts;
import 'package:astuto/books/sharpen_view.dart'
    show kBookCheck, kBookExercise, kBookTakeaway;
import 'package:astuto/books/summary_reader.dart' show kBookText;
import 'package:astuto/screens/archive_screen.dart' show kFreeArchiveDays;
import 'package:astuto/state/sixth_line.dart' show kSixthInviteTurn, kSixthSays;
import 'package:astuto/widgets/pill_card_stack.dart' show kDeckThrow;
import 'package:astuto/data/reader_profile.dart' show kLovesMost;
import 'package:astuto/widgets/level_up.dart' show kLevelMoment;
import 'package:astuto/screens/intro_screen.dart' show kIntroParts;
import 'package:astuto/widgets/reveal_body.dart' show kBackParts;
import 'package:astuto/widgets/explore/card_tiles.dart';
import 'package:astuto/widgets/magic_card.dart';
import 'package:astuto/goals/goals.dart';
import 'package:astuto/widgets/subject_icon.dart' show CardMark;
import 'package:astuto/widgets/explore/game_scenes.dart' show kVividChallenges;
import 'package:astuto/explore/blocks/core/learn_for_block.dart'
    show kShelfMark, kShelfMarkSize, kSkillShelfWhole;
import 'package:astuto/widgets/why_sheet.dart' show kWhyThumb;
import 'package:astuto/screens/purchase_success_screen.dart'
    show kSuccessConfetti, kSuccessMarks, kSuccessPace;
import 'package:astuto/explore/blocks/core/books_block.dart'
    show kOneList, kWholeRows;
import 'package:astuto/explore/blocks/core/chapter_head.dart' show kChapterSize;
import 'package:astuto/explore/blocks/core/feed_block.dart'
    show kFeedCalm, kFeedPosters;
import 'package:astuto/widgets/explore/search_start.dart' show SearchStart;
import 'package:astuto/screens/crafting_screen.dart';
import 'package:astuto/screens/explore_screen.dart' show kExploreDoors;
import 'package:astuto/screens/journey_screen.dart';
import 'package:astuto/screens/personalize_screen.dart'
    show FirstRunLights, kFirstRunLines;
import 'package:astuto/widgets/pill_card.dart';
import 'package:astuto/widgets/small_print.dart';
import 'package:astuto/widgets/training.dart' show ScoreSun, TrainingChapter;
import 'package:astuto/screens/deck_viewer_screen.dart';
import 'package:astuto/explore/blocks/core/books_block.dart'
    show LibraryScreen, kBookShelfRows, kBookShelfWidth, kBookWeekDark;
import 'package:astuto/data/books.dart' show kBookFreeParts, kBooksFree;
import 'package:astuto/data/next_cards.dart'
    show
        kFlowEcho,
        kFlowForYou,
        kFlowHeadlines,
        kFlowMemory,
        kFlowMine,
        kFlowNew;
import 'package:astuto/data/day_rules.dart'
    show kAwayDays, kGoodFirst, kGoodPace, kLovedDaily, kVariety;
import 'package:astuto/explore/blocks/core/book_wall.dart'
    show kBookWall, kBookWallTall, kBookWide;
import 'package:astuto/explore/blocks/core/founders_block.dart'
    show kFounderFaceWide, kFounderFaces, kFounderPhoto;
import 'package:astuto/explore/blocks/core/goal_block.dart';
import 'package:astuto/courses/course_box.dart';
import 'package:astuto/widgets/explore/story_picture.dart';
import 'package:astuto/explore/blocks/core/learn_block.dart'
    show kCourseDecks, kCoursesBySubject, kCoursesFilters, kCoursesTurn;
import 'package:astuto/courses/course_wide.dart';
import 'package:astuto/courses/course_page.dart'
    show kCourseHead, kCoursePageLine, kCoursePageObject;
import 'package:astuto/courses/lesson_page.dart'
    show
        kCoursesFree,
        kCoursesTaste,
        kLessonAudio,
        kLessonFog,
        kLessonHeading,
        kLessonSerif,
        kLessonNext,
        kLessonRound,
        kLessonRow,
        kLessonRule,
        kLessonLead,
        kLessonOver,
        kLessonScene,
        kLessonText,
        kLessonTitle;
import 'package:astuto/explore/blocks/core/daily_card_play.dart';
import 'package:astuto/explore/blocks/core/hard_block.dart';
import 'package:astuto/explore/blocks/core/inside_block.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/screens/today_done_view.dart';
import 'package:astuto/analytics.dart';
import 'package:astuto/data/pills_repository.dart';
import 'package:astuto/explore/blocks/core/paths_block.dart'
    show kPathFreeCards, kPathOpeners;
import 'package:astuto/main.dart' show kColumnWidth;
import 'package:astuto/paths/chapter_page.dart'
    show
        kPathChapterTitle,
        kPathSignLeast,
        kPathSignTall,
        kPathStepAsk,
        kPathStepLeast,
        kPathStepRow,
        kPathStepTitle;
import 'package:astuto/paths/path_cards.dart'
    show kPathCardTop, kPathPosterTall, kPathPosterTop;
import 'package:astuto/paths/path_chapter.dart'
    show kPathByChapter, kPathRoomy, kPathSheetHead, kPathSigns;
import 'package:astuto/paths/path_road.dart'
    show kPathRoad, kPathRoadRoom, kPathRoadTall, kPathRoadTitle;
import 'package:astuto/paths/path_view.dart'
    show kPathContents, kPathContentsSize, kPathTitleSize;
import 'package:astuto/paths/play/stage.dart'
    show kActFoot, kActTile, kActTitle, kActWhy;
import 'package:astuto/paths/play/story_play.dart'
    show kStepAsk, kStepPicture, kStepText, kStepTitle, kStepTurn, kStepWait;
import 'package:astuto/paths/play/talk_play.dart' show kActTalk;
import 'package:astuto/paths/path_search.dart'
    show kSearchBooks, kSearchHeld, kSearchPaths;
import 'package:astuto/paths/whole.dart'
    show kPathDrafts, kPathFreeLessons, kPathTopics;
import 'package:astuto/paths/whole_page.dart'
    show kPathGlideMs, kPathLessonSize, kPathTopicSize;
import 'package:astuto/paths/paths.dart'
    show
        kPathAhead,
        kPathFreeActs,
        kPathFreeScreens,
        kPathShade,
        kPathCardSeconds,
        kPathFreeSteps,
        kPathInOrder,
        kPathPass,
        kPathQuestions;
import 'package:astuto/paths/sign.dart'
    show kPathSign, kPathSignGlow, kPathSignLight;
import 'package:astuto/paths/sign_card.dart'
    show kPathCardRow, kPathCardSign, kPathCardTitle, kPathSignCards;
import 'package:astuto/remote/knobs.dart';
import 'package:astuto/screens/mix_screen.dart' show kMixGlow;
import 'package:astuto/widgets/web/page_turn.dart' show kCardTurnMs;
import 'package:astuto/widgets/web/web_card_page.dart' show WebCardPage;
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/pill_list_screen.dart';
import 'package:astuto/screens/reader_library_screen.dart'
    show ReaderLibraryScreen;
import 'package:astuto/screens/skills_hub_screen.dart' show SkillScreen;
import 'package:astuto/screens/paywall_screen.dart';
import 'package:astuto/start/start_remote.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/state/gift.dart' show kTrialEndPage;
import 'package:astuto/state/sixth_line.dart' show kSixthSellNights;
import 'package:astuto/widgets/sixth_invite.dart'
    show kSixthInviteMost, kSixthPath;
import 'package:astuto/sync/crowd.dart';
import 'package:astuto/retention/levels_live.dart'
    show kTitleCards, kTitlePace, kTitleConfetti;
import 'package:astuto/retention/retention_live.dart' show RetentionKnobs;
import 'package:astuto/widgets/news/news_field.dart'
    show NewsField, NewsStoryPicture;
import 'package:astuto/widgets/explore/challenge_screen.dart'
    show ChallengeScreen;
import 'package:astuto/explore/blocks/bets/parts.dart' show BetButton;
import 'package:astuto/retention/weekly_goal.dart';
import 'package:astuto/widgets/foot_fade.dart' show kFootFade;
import 'package:astuto/widgets/explore/first_shelves.dart' show TopRow;
import 'package:astuto/widgets/explore/poster_card.dart'
    show kPosterOff, kPosters;
import 'package:astuto/widgets/first_day.dart'
    show kFirstDayAskAgain, kFirstDayCard, kFirstDayRing, kFirstDayType;
import 'package:astuto/widgets/picture_card.dart' show kGoingTall, kGoingWide;
import 'package:astuto/widgets/profile_tip.dart' show kProfileTipDay;
import 'package:astuto/widgets/reminder_ask.dart';

int _docs = 0;

void _take(Map<String, Object?> app) => Remote.adopt(
  RemoteConfig.parse(
    jsonEncode({
      'schema': 1,
      'hash': 'knobs-${_docs++}',
      'app': app,
      'strings': <String, Object?>{},
      'explore': null,
      'looks': null,
    }),
  ),
);

RemoteContext _at({
  String platform = 'android',
  int build = 12,
  String language = 'en',
}) => RemoteContext(
  platform: platform,
  build: build,
  language: language,
  plus: false,
  daysSinceInstall: 3,
  now: DateTime(2026, 10, 20, 10),
);

/// Every knob the app declares, as the checker's list writes it. A knob
/// added to the code is added here and to tool/remote/parts/app_knobs.json,
/// or the tests below say which is missing.
final List<Object> _declared = [
  CardsSeeAll.kMost,
  kChapterSize,
  kExploreDoors,
  kPathFreeSteps,
  kPathFreeCards,
  kPathOpeners,
  kPathQuestions,
  kPathTopics,
  kPathDrafts,
  kPathFreeLessons,
  kPathTopicSize,
  kPathLessonSize,
  kPathGlideMs,
  kSearchPaths,
  kSearchBooks,
  kSearchHeld,
  kPathCardSeconds,
  kPathTitleSize,
  kColumnWidth,
  SkillScreen.kAtPath,
  TodayDoneView.kRiseMost,
  TodayDoneView.kRiseOverHint,
  TodayDoneView.kSideBandMost,
  TodayDoneView.kRiseMs,
  TodayDoneView.kWarmBack,
  TodayDoneView.kTallMost,
  TodayDoneView.kSixthAlways,
  TodayDoneView.kParts,
  kTrialPerks,
  kChallengeHand,
  kChallengeTitle,
  kChallengeFacts,
  kChallengePlay,
  kCardsWhy,
  kDeckThrow,
  kFreeArchiveDays,
  kBookFreeParts,
  kBookText,
  kBookCheck,
  kBookExercise,
  kBookTakeaway,
  kLessonAudio,
  kPathPass,
  kPathSheetHead,
  kPathRoomy,
  kPathSigns,
  kPathByChapter,
  kPathFreeActs,
  kPathFreeScreens,
  kPathSign,
  kPathSignGlow,
  kPathSignLight,
  kPathSignCards,
  kPathSignTall,
  kPathSignLeast,
  kPathChapterTitle,
  kPathStepTitle,
  kPathStepRow,
  kPathStepLeast,
  kPathStepAsk,
  kPathCardSign,
  kPathCardTitle,
  kPathCardRow,
  kStepPicture,
  kStepTitle,
  kStepText,
  kStepAsk,
  kStepWait,
  kStepTurn,
  kActTitle,
  kActWhy,
  kActTile,
  kActFoot,
  kCardTurnMs,
  kMixGlow,
  kLessonSerif,
  kActTalk,
  kSheetWhole,
  kSixthSays,
  kSixthInviteTurn,
  AppState.kAccountOfferDay,
  AppState.kAsksGap,
  AppState.kAsksWait,
  AppState.kDoneMoment,
  AppState.kEveningDays,
  AppState.kEveningFlag,
  AppState.kEveningHour,
  AppState.kFirstRunCards,
  AppState.kFirstTheme,
  AppState.kFreezeFree,
  AppState.kFreezePlus,
  AppState.kPushDaysAhead,
  AppState.kReviewLaterKnob,
  AppState.kStreakMoments,
  AppState.kSurePct,
  AppState.kWidgetAskDay,
  kLovesMost,
  kLevelMoment,
  kIntroParts,
  JourneyScreen.kChapters,
  kBackParts,
  kDeeperParts,
  kVividChallenges,
  CardMark.kSecondMark,
  kShelfMark,
  kShelfMarkSize,
  kWhyThumb,
  MagicCard.kPictureMost,
  kSixthSellNights,
  kSixthInviteMost,
  AppState.kSkillsAskDayKnob,
  kSuccessPace,
  kSuccessConfetti,
  kSuccessMarks,
  kFootFade,
  kFirstRunLines,
  FirstRunLights.kQuestions,
  JourneyScreen.kWheel,
  JourneyScreen.kCoachRim,
  TodayDoneView.kFlipHeight,
  TodayDoneView.kFillMost,
  SkillScreen.kPageCards,
  kTopTenBest,
  kBestWeight,
  kGoodWeight,
  kDrawnWeight,
  kFirstDaysFormats,
  kTastePower,
  kGoodFirst,
  kFlowForYou,
  kFlowMine,
  kFlowNew,
  kFlowEcho,
  kFlowMemory,
  kFlowHeadlines,
  kLovedDaily,
  kGoodPace,
  kAwayDays,
  kVariety,
  SkillsRowBlock.kTall,
  SkillsRowBlock.kLook,
  SkillScreen.kDayCards,
  SkillScreen.kPageBooks,
  SkillScreen.kPageCourses,
  SkillScreen.kAtToday,
  SkillScreen.kAtMoves,
  SkillScreen.kLineTall,
  SkillScreen.kScoreSize,
  JourneyScreen.kSubjects,
  ScoreSun.kSize,
  WidgetAsk.kPhone,
  WidgetKnobs.kSmall,
  WidgetKnobs.kMedium,
  WidgetKnobs.kLarge,
  WidgetKnobs.kTile,
  WidgetKnobs.kLock,
  WidgetKnobs.kLeast,
  WidgetKnobs.kAir,
  WidgetKnobs.kEdge,
  WidgetKnobs.kHead,
  WidgetKnobs.kFoot,
  WidgetKnobs.kFootEnd,
  WidgetKnobs.kWaiting,
  WidgetKnobs.kHours,
  WidgetKnobs.kLoved,
  WidgetKnobs.kCards,
  WidgetKnobs.kExplore,
  WidgetKnobs.kHard,
  PillCard.kTitleGap,
  kCardSmallPrint,
  TrainingChapter.kSkills,
  SkillScreen.kPageHead,
  SkillScreen.kMarkWide,
  SkillScreen.kMarkLine,
  SkillScreen.kLight,
  SkillScreen.kPageTopics,
  SkillScreen.kBlindAnswers,
  PillListScreen.kTall,
  SkillScreen.kAtBooks,
  SkillScreen.kAtCourses,
  SkillScreen.kAtCards,
  kGoalsFree,
  kGoalsLater,
  kHardCards,
  kHardAnswers,
  kHardShare,
  kCourseTall,
  kCourseWide,
  kCourseObject,
  kCoursePageObject,
  kCoursePageLine,
  AppState.kSkipsMost,
  kCourseSpine,
  kCourseHead,
  kCourseLine,
  kCoursesFree,
  kProfileTopics,
  kCoursesTaste,
  kLessonScene,
  kLessonOver,
  kLessonLead,
  kLessonText,
  kLessonTitle,
  kLessonHeading,
  kLessonRule,
  kLessonRow,
  kLessonRound,
  kLessonFog,
  kLessonNext,
  kCoursesBySubject,
  kCoursesFilters,
  kCoursesTurn,
  kStoryPicture,
  kStoryPan,
  SkillRow.kDisc,
  SkillRow.kRing,
  SkillRow.kPickedLook,
  SkillRow.kPickedLight,
  kFounderPhoto,
  kBookWeekDark,
  kBookShelfWidth,
  kBookShelfRows,
  kBooksFree,
  kDockSolid,
  kResumeDays,
  kCourseDecks,
  WebCardPage.retryEvery,
  WebCardPage.patienceSeconds,
  WebCardPage.waits,
  kContinueCourses,
  AppState.pagesDaysAhead,
  kSkillShelfWhole,
  TodayDoneView.kWordsAlign,
  TodayDoneView.kWordsMargin,
  TodayDoneView.kWordsAnswer,
  TodayDoneView.kWordsPlain,
  TodayDoneView.kDrawnInset,
  kTileReadLine,
  TodayDoneView.kWordsHead,
  TodayDoneView.kWordsFront,
  TodayDoneView.kWordsAnswerMost,
  TodayDoneView.kWordsShort,
  LibraryScreen.kCoverLock,
  LibraryScreen.kGrouped,
  InsideBlock.kCount,
  InsideBlock.kWidth,
  InsideBlock.kHeight,
  InsideBlock.kTurn,
  ThemeDayBlock.kCount,
  ThemeDayBlock.kSize,
  BetButton.kLetters,
  ReaderLibraryScreen.kCover,
  BetButton.kExplain,
  BetButton.kTile,
  BetButton.kAnswer,
  BetButton.kQuestion,
  BetButton.kWords,
  ChallengeScreen.kEndColour,
  ChallengeScreen.kConfettiFrom,
  NewsField.kPictures,
  NewsField.kScrim,
  NewsField.kLift,
  NewsField.kTint,
  NewsField.kFade,
  NewsField.kTop,
  NewsField.kTall,
  NewsStoryPicture.kHeight,
  NewsStoryPicture.kAt,
  kDailyHeight,
  kDailyTitle,
  kDailyMotion,
  kDailyPoster,
  kDailyHard,
  kDailyHardMore,
  kDailyDots,
  kDailyRow,
  kDailyClaims,
  kDailyClaimWords,
  kDailyScale,
  kDailyGuesses,
  kDailyConfirm,
  kDailyResume,
  kDailyGoOn,
  kDailyShareType,
  kDailyOthers,
  kDailyOthersMin,
  kDailyLive,
  kDailyPoll,
  kDailyPollArt,
  kDailyPolls,
  kDailyOwed,
  kDailyAsk,
  kDailyPollFold,
  kThreeOthers,
  kThreeConfirm,
  kThreeGoOn,
  kWindowPicture,
  kWindowTitle,
  kDailyGuess,
  kDailyClaim,
  kDailyClaimType,
  kDailyWeekday,
  kDailyTomorrow,
  TopBlock.kTopTen,
  TopBlock.kTopTenMonth,
  TopRow.kPoster,
  kPosters,
  kPosterOff,
  kFeedPosters,
  kPathContents,
  kPathContentsSize,
  kPathRoad,
  kPathInOrder,
  kPathAhead,
  kPathShade,
  kCoursesWide,
  kFounderFaces,
  kBookWall,
  kChallengeLine,
  kPathRoadTall,
  kPathRoadRoom,
  kPathRoadTitle,
  kPathCardTop,
  kPathPosterTop,
  kPathPosterTall,
  kCourseWideTall,
  kCourseWideRow,
  kCourseWideFrom,
  kChallengeInvite,
  kFounderFaceWide,
  kBookWallTall,
  kBookWide,
  kGoingWide,
  kGoingTall,
  kDailyDrawn,
  FirstRunLights.kEverywhere,
  TrainingChapter.kReading,
  AppState.kPushAskFlag,
  AppState.kSkipsFlag,
  AppState.kAccountOfferFlag,
  AppState.kPlaceAskFlag,
  AppState.kReviewAskFlag,
  AppState.kFirstRunTrialFlag,
  AppState.kFirstDayFlag,
  AppState.kReverseTrialFlag,
  AppState.kTrialLateFlag,
  AppState.kFirstWeekOfferFlag,
  AppState.kFirstMonthOfferFlag,
  AppState.kCardAiFlag,
  NewsAsk.kOn,
  AppState.kShareChallengeFlag,
  AppState.kListenFlag,
  AppState.kBookAudioFlag,
  AppState.kInviteFlag,
  AppState.kOpeningAsksFlag,
  AppState.kFirstWeekDrawnFlag,
  AppState.kDayLineFlag,
  AppState.kStreakToldFlag,
  AppState.kPointsMomentFlag,
  AppState.kJourneyPreviewFlag,
  AppState.kSundayWeekFlag,
  AppState.kEarlyReadingFlag,
  AppState.kLovesFlag,
  AppState.kSkillsAskFlag,
  AppState.kContactFlag,
  AppState.kPartsOfferFlag,
  kPaywallShowFlag,
  kPaywallShowTall,
  kPaywallShowThings,
  kPaywallShowPoints,
  AppState.kWidgetAskFlag,
  AppState.kComebackFlag,
  AppState.kPushAskGapKnob,
  AppState.kPushDeferralsKnob,
  kReminderTimesKnob,
  kFirstDayAskAgain,
  kFirstDayRing,
  kFirstDayCard,
  kFirstDayType,
  kProfileTipDay,
  AppState.kPlaceFirstAskKnob,
  AppState.kPlaceLastAskKnob,
  AppState.kReviewStreakKnob,
  AppState.kExploreFreeCardsKnob,
  AppState.kPartsOfferKnob,
  AppState.kTrialDayKnob,
  AppState.kConsentDayKnob,
  AppState.kGiftDayKnob,
  AppState.kGiftDaysKnob,
  kTrialEndPage,
  CraftingScreen.kMs,
  CraftingScreen.kThick,
  CraftingScreen.kLook,
  CraftingScreen.kTurns,
  CraftingScreen.kSubjects,
  AppState.kHandoverKnob,
  AppState.kPushFirstAskExperiment,
  AppState.kIntroLookExperiment,
  CrowdKnobs.cards,
  CrowdKnobs.daily,
  CrowdKnobs.picks,
  CrowdKnobs.numbers,
  CrowdKnobs.sides,
  CrowdKnobs.few,
  CrowdKnobs.minAnswers,
  CrowdKnobs.dailyMin,
  RetentionKnobs.cardLevel,
  RetentionKnobs.dayEnd,
  RetentionKnobs.improving,
  RetentionKnobs.improvingDays,
  RetentionKnobs.subjectUp,
  RetentionKnobs.weekFullOnly,
  RetentionKnobs.mostInARow,
  kTitleCards,
  kTitlePace,
  kTitleConfetti,
  WeekGoalKnobs.on,
  SkillScreen.kTwoPages,
  JourneyScreen.kWhole,
  SearchStart.kSkills,
  kFeedCalm,
  kOneList,
  kWholeRows,
  MagicCard.kRim,
  kSixthPath,
  WeekGoalKnobs.nudge,
  FiveInline.fold,
  WeekGoalKnobs.days,
  WeekGoalKnobs.jollyMax,
  WeekGoalKnobs.nudgeHour,
  AppState.kLessHintFlag,
  TodayDoneView.kSeeAgain,
  DeckViewerScreen.kCount,
  GoalBlock.kShown,
  AppState.kLessHintDay,
  AppState.kUnderstoodFlag,
  AppState.kUnderstoodAfter,
  AppState.kLessCutPct,
  AppState.kUnderstoodGapDays,
  kLessFanCards,
  kLessFanPct,
  AppState.kSuggestFlag,
  AppState.kSuggestGapDays,
  AppState.kSuggestMinFinished,
  AppState.kSuggestLeanKnob,
  AppState.kLovesSeedPct,
  // The start.
  AppState.kStartFlag,
  kStartPages,
  kStartReasons,
  kStartSkills,
  kStartSkillsDrawn,
  kStartSkillCards,
  kStartProofRead,
  kStartProofTested,
  kStartFinders,
  kStartBrakes,
  kStartPerks,
  kStartReady,
  kStartPerksMost,
  kStartSkillsMost,
  kStartCards,
  kStartBooks,
  kStartHold,
  kStartWhyDrawn,
  kStartLogo,
  kStartShade,
  kStartColour,
  kStartThreeLight,
  kStartAir,
  kStartAirTall,
  kStartGoalFlame,
  kStartWall,
  ...kStartWhyCards.values,
  kStartOpenMs,
  kStartRibbonMs,
  kStartBookIds,
];

Map<String, Object?> _asListed(List<Object> knobs) {
  final Map<String, Object?> flags = {}, tunables = {}, experiments = {};
  for (final Object knob in knobs) {
    switch (knob) {
      case RemoteFlag(:final String name, :final bool fallback):
        flags[name] = {'default': fallback};
      case RemoteNumber(
        :final String name,
        :final int fallback,
        :final int min,
        :final int max,
      ):
        tunables[name] = {
          'type': 'count',
          'default': fallback,
          'min': min,
          'max': max,
        };
      case RemoteTimes(
        :final String name,
        :final List<String> fallback,
        :final List<(String, String)> windows,
      ):
        tunables[name] = {
          'type': 'times',
          'default': fallback,
          'windows': [
            for (final (String, String) w in windows) [w.$1, w.$2],
          ],
        };
      case RemoteNames(
        :final String name,
        :final List<String> fallback,
        :final List<String> of,
      ):
        tunables[name] = {'type': 'names', 'default': fallback, 'of': of};
      case RemoteParts(
        :final String name,
        :final List<String> fallback,
        :final List<String>? of,
        :final List<String> always,
        :final bool repeats,
      ):
        tunables[name] = {
          'type': 'parts',
          'default': fallback,
          'of': ?of,
          if (always.isNotEmpty) 'always': always,
          if (repeats) 'repeats': true,
        };
      case RemoteCardList(:final String name, :final List<String> fallback):
        tunables[name] = {'type': 'cards', 'default': fallback};
      case RemoteExperiment(
        :final String name,
        :final List<String> variants,
        :final String fallback,
      ):
        experiments[name] = {'variants': variants, 'default': fallback};
    }
  }
  return {'flags': flags, 'tunables': tunables, 'experiments': experiments};
}

/// The checker's list, without what is only the checker's: which number
/// must come after which, and the knobs no build reads any more.
Map<String, Object?> _listed() {
  final Map<String, Object?> raw = jsonDecode(
    File('tool/remote/parts/app_knobs.json').readAsStringSync(),
  ) as Map<String, Object?>;
  return {
    for (final MapEntry<String, Object?> kind in raw.entries)
      kind.key: {
        for (final MapEntry<String, Object?> knob
            in (kind.value as Map<String, Object?>).entries)
          if ((knob.value as Map)['retired'] != true)
            knob.key: {
              for (final MapEntry<Object?, Object?> e
                  in (knob.value as Map).entries)
                if (e.key != 'after') e.key: e.value,
            },
      },
  };
}

class _Said implements AnalyticsSink {
  final List<(String, Map<String, Object>)> events = [];
  final List<Map<String, Object>> person = [];
  final Map<String, Object> stamped = {};

  Iterable<Map<String, Object>> of(String event) =>
      events.where((e) => e.$1 == event).map((e) => e.$2);

  @override
  Future<void> capture(String event, Map<String, Object> properties) async =>
      events.add((event, properties));

  @override
  Future<void> screen(String name) async {}

  @override
  Future<void> identify(String id, Map<String, Object> properties) async {}

  @override
  Future<void> reset() async {}

  @override
  Future<void> register(String key, Object value) async => stamped[key] = value;

  @override
  Future<void> setCollecting(bool on) async {}

  @override
  Future<void> setPerson(
    Map<String, Object> set,
    Map<String, Object> setOnce,
  ) async => person.add(set);

  @override
  Future<void> error(
    Object error,
    StackTrace? stack,
    Map<String, Object> properties,
  ) async {}
}

String _day(int fromToday) {
  final DateTime now = DateTime.now();
  return dateKey(DateTime(now.year, now.month, now.day + fromToday));
}

Future<AppState> _app(Map<String, Object> prefs) async {
  SharedPreferences.setMockInitialValues({'knowit.onboarded': true, ...prefs});
  final AppState state = AppState();
  await state.init();
  return state;
}

void main() {
  setUp(() {
    Remote.reset();
    // The app asks the server as it starts: here nothing answers, so the
    // document in use is the one each test takes up.
    Remote.fetch = (url) async => null;
    Remote.seedForTest = 'seed-knobs';
    Experiments.resetForTest();
  });

  tearDown(() {
    Remote.reset();
    Analytics.useForTest(null);
  });

  group('the list', () {
    test('every knob the app declares is the checker\'s, as it is', () {
      final Map<String, Object?> declared = _asListed(_declared);
      final Map<String, Object?> listed = _listed();
      for (final String kind in ['flags', 'tunables', 'experiments']) {
        expect(
          declared[kind],
          listed[kind],
          reason:
              '$kind: lib/ and tool/remote/parts/app_knobs.json must name the '
              'same knobs, with the same defaults and ranges',
        );
      }
    });

    test('what a build has, by name, is the checker\'s too', () {
      final Map<String, Object?> told = jsonDecode(
        File('tool/remote/parts/app_has.json').readAsStringSync(),
      ) as Map<String, Object?>;
      expect(kBuildHas, told.keys.toSet());
    });

    test('and no knob is declared in lib/ that the list above leaves out', () {
      final RegExp declaration = RegExp(
        r"\b(?:RemoteFlag|RemoteNumber|RemoteNames|RemoteParts|RemoteCardList|RemoteTimes|RemoteExperiment)\(\s*'([^']+)'",
      );
      final Set<String> inCode = {
        for (final FileSystemEntity f in Directory(
          'lib',
        ).listSync(recursive: true))
          if (f is File && f.path.endsWith('.dart'))
            for (final RegExpMatch m in declaration.allMatches(
              f.readAsStringSync(),
            ))
              m.group(1)!,
      };
      final Map<String, Object?> declared = _asListed(_declared);
      final Set<String> listed = {
        for (final Object? kind in declared.values)
          ...(kind as Map<String, Object?>).keys,
      };
      expect(inCode, listed);
    });
  });

  group('switches', () {
    const RemoteFlag on = RemoteFlag('push.ask', fallback: true);
    const RemoteFlag off = RemoteFlag('push.ask', fallback: false);

    test('the build\'s own, until the document says otherwise', () {
      expect(on.on(_at()), isTrue);
      expect(off.on(_at()), isFalse);
      _take({'flags': <String, Object?>{}});
      expect(on.on(_at()), isTrue);
      _take({
        'flags': {'push.ask': false},
      });
      expect(on.on(_at()), isFalse);
      _take({
        'flags': {
          'push.ask': {'on': true},
        },
      });
      expect(off.on(_at()), isTrue);
    });

    test('for the readers its audience allows, and the build\'s for the '
        'rest', () {
      _take({
        'flags': {
          'push.ask': {
            'on': false,
            'audience': {
              'platforms': ['ios'],
            },
          },
        },
      });
      expect(on.on(_at(platform: 'ios')), isFalse);
      expect(on.on(_at(platform: 'android')), isTrue);
      expect(off.on(_at(platform: 'android')), isFalse);
    });

    test('a switch written wrong is the build\'s own, and does not take the '
        'others with it', () {
      _take({
        'flags': {
          'push.ask': {'on': 'no'},
          'review.ask': false,
        },
      });
      expect(on.on(_at()), isTrue);
      expect(AppState.kReviewAskFlag.on(_at()), isFalse);
      _take({'flags': 'everything off'});
      expect(on.on(_at()), isTrue);
    });
  });

  group('numbers', () {
    test('within their range, whole when the build\'s is whole', () {
      _take({
        'tunables': {
          'a': 5,
          'b': 31,
          'c': 2.5,
          'd': '4',
          'e': true,
          'f': 4.0,
          'g': 0.25,
        },
      });
      expect(Tunables.number('a', 3, min: 1, max: 30), 5);
      expect(Tunables.number('b', 3, min: 1, max: 30), 3);
      expect(Tunables.number('c', 3, min: 1, max: 30), 3);
      expect(Tunables.number('d', 3, min: 1, max: 30), 3);
      expect(Tunables.number('e', 3, min: 1, max: 30), 3);
      expect(Tunables.number('f', 3, min: 1, max: 30), 4);
      expect(Tunables.number('f', 3, min: 1, max: 30), isA<int>());
      expect(Tunables.number('g', 0.5, min: 0.0, max: 1.0), 0.25);
      expect(Tunables.number('missing', 3), 3);
    });

    test('words and lists', () {
      _take({
        'tunables': {
          'tone': 'warm',
          'blank': ' ',
          'list': ['a', 'b'],
          'mixed': ['a', 1],
        },
      });
      expect(Tunables.string('tone', 'calm'), 'warm');
      expect(Tunables.string('tone', 'calm', oneOf: ['calm', 'bold']), 'calm');
      expect(Tunables.string('blank', 'calm'), 'calm');
      expect(Tunables.list('list', ['x']), ['a', 'b']);
      expect(Tunables.list('list', ['x'], maxLength: 1), ['x']);
      expect(Tunables.list('mixed', ['x']), ['x']);
      expect(
        Tunables.list('list', ['x'], valid: (items) => items.contains('z')),
        ['x'],
      );
    });

    test('the formats of the first days are the server\'s, none to all, and '
        'one this build does not know is passed over', () {
      expect(kFirstDaysFormats.value, kFirstDaysFormats.fallback);
      _take({
        'tunables': {
          'firstDays.formats': ['poll', 'a format of next year'],
        },
      });
      expect(kFirstDaysFormats.value, ['poll']);
      _take({
        'tunables': {'firstDays.formats': <String>[]},
      });
      expect(kFirstDaysFormats.value, isEmpty);
      for (final Object bad in [
        'poll',
        ['poll', 3],
      ]) {
        _take({
          'tunables': {'firstDays.formats': bad},
        });
        expect(kFirstDaysFormats.value, kFirstDaysFormats.fallback);
      }
    });

    test('a screen\'s parts come in the server\'s order, and a list that says '
        'nothing this build knows leaves them as built', () {
      const RemoteParts page = RemoteParts(
        'page.parts',
        fallback: ['head', 'list', 'note', 'foot'],
        always: ['list', 'foot'],
      );
      void set(Object? to) => _take({
        'tunables': {'page.parts': to},
      });
      expect(page.value, ['head', 'list', 'note', 'foot']);
      set(['foot', 'note', 'list', 'head']);
      expect(page.value, ['foot', 'note', 'list', 'head']);
      set(['list', 'foot']);
      expect(page.value, ['list', 'foot'], reason: 'the others are gone');
      set(['foot', 'list', 'foot', 'a part of next year']);
      expect(page.value, ['foot', 'list']);
      // What the page cannot do without goes back where it was built.
      set(['head', 'note']);
      expect(page.value, ['head', 'list', 'note', 'foot']);
      set(['note']);
      expect(page.value, ['list', 'note', 'foot']);
      // And no list at all is the page as built.
      for (final Object? bad in [
        <String>[],
        ['a part of next year'],
        'foot',
        ['foot', 3],
        null,
      ]) {
        set(bad);
        expect(page.value, page.fallback, reason: '$bad');
      }
    });

    test('a part the build leaves out can be asked for, and one can come '
        'back when parts repeat', () {
      const RemoteParts page = RemoteParts(
        'page.parts',
        fallback: ['a', 'b'],
        of: ['a', 'b', 'c'],
      );
      const RemoteParts round = RemoteParts(
        'round.parts',
        fallback: ['a', 'b', 'a'],
        repeats: true,
      );
      _take({
        'tunables': {
          'page.parts': ['c', 'a', 'c'],
          'round.parts': ['b', 'b', 'a'],
        },
      });
      expect(page.value, ['c', 'a']);
      expect(round.value, ['b', 'b', 'a']);
    });

    test('the reminder times stay inside their parts of the day', () {
      expect(reminderTimes(), kReminderTimes);
      _take({
        'tunables': {
          'push.times': ['07:45', '13:00', '21:30'],
        },
      });
      expect(reminderTimes(), ['07:45', '13:00', '21:30']);
      // The habit is matched against the server's three.
      expect(reminderTimeFor(7 * 60 + 50), '07:45');
      expect(reminderTimeFor(21 * 60 + 40), '21:30');
      for (final List<String> bad in [
        ['08:30', '12:30'],
        ['08:30', '16:00', '19:00'],
        ['8:30', '12:30', '19:00'],
        ['08:30', '12:30', '23:00'],
      ]) {
        _take({
          'tunables': {'push.times': bad},
        });
        expect(reminderTimes(), kReminderTimes, reason: '$bad');
      }
    });
  });

  group('experiments', () {
    late _Said said;

    setUp(() {
      said = _Said();
      Analytics.useForTest(said);
    });

    test('a variant for every reader its audience allows, the same every '
        'time, said once a sitting', () async {
      SharedPreferences.setMockInitialValues({});
      const RemoteExperiment e = AppState.kPushFirstAskExperiment;
      expect(e.variant(_at()), 'cameBack');
      expect(said.events, isEmpty, reason: 'no experiment, nothing to say');
      _take({
        'experiments': {
          'push.firstAsk': {
            'variants': ['cameBack', 'firstDay'],
            'weights': [0, 1],
          },
        },
      });
      expect(e.variant(_at()), 'firstDay');
      expect(e.variant(_at()), 'firstDay');
      expect(said.of('experiment exposed').single, {
        'experiment': 'push.firstAsk',
        'variant': 'firstDay',
        'remote_hash': Remote.config.hash,
      });
      // On every later event, and on the profile, written with the rest of
      // it as the app leaves.
      expect(said.stamped, {'experiment_push_first_ask': 'firstDay'});
      expect(said.person, isEmpty);
      await Analytics.flushPerson(force: true);
      expect(said.person.single, {'experiment_push_first_ask': 'firstDay'});
      Experiments.sittingEnded();
      expect(e.variant(_at()), 'firstDay');
      expect(said.of('experiment exposed'), hasLength(2));
    });

    test('the split is the phone\'s, by weight', () {
      _take({
        'experiments': {
          'push.firstAsk': {
            'variants': ['cameBack', 'firstDay'],
          },
        },
      });
      final Map<String, int> given = {};
      for (int i = 0; i < 400; i++) {
        Remote.seedForTest = 'phone-$i';
        final String v = AppState.kPushFirstAskExperiment.variant(_at());
        given[v] = (given[v] ?? 0) + 1;
      }
      expect(given['cameBack']! + given['firstDay']!, 400);
      expect(given['firstDay']!, inInclusiveRange(150, 250));
    });

    test('outside its audience, or written wrong, a reader is in no '
        'experiment and nothing is said', () {
      for (final Object? experiment in [
        {
          'variants': ['cameBack', 'firstDay'],
          'audience': {
            'platforms': ['ios'],
          },
        },
        {
          'variants': ['cameBack', 'firstDay'],
          'weights': [1],
        },
        {
          'variants': ['cameBack', 'firstDay'],
          'weights': [0, 0],
        },
        {
          'variants': ['firstDay', 'firstDay'],
        },
        {'variants': <String>[]},
        {
          'variants': ['someNewWay'],
        },
        'firstDay',
      ]) {
        _take({
          'experiments': {'push.firstAsk': experiment},
        });
        expect(
          Experiments.variant(
            'push.firstAsk',
            _at(),
            known: AppState.kPushFirstAskExperiment.variants,
          ),
          isNull,
          reason: '$experiment',
        );
      }
      expect(said.of('experiment exposed'), isEmpty);
    });

    test('its profile property', () {
      expect(
        Experiments.personProperty('push.firstAsk'),
        'experiment_push_first_ask',
      );
      expect(Experiments.personProperty('a.b2C'), 'experiment_a_b2_c');
    });
  });

  group('where they are read', () {
    test(
      'the reminder sheet: held back, its wait, how often it asks',
      () async {
        // Back for a second day, which is finished: the sheet's moment.
        final Map<String, Object> back = {
          'knowit.lastCompletionDate': _day(0),
          'knowit.completedDates': [_day(-1), _day(0)],
        };
        expect((await _app(back)).shouldAskForPush, isTrue);
        _take({
          'flags': {'push.ask': false},
        });
        expect((await _app(back)).shouldAskForPush, isFalse);

        // "Not now" two days ago: the build waits three.
        final Map<String, Object> deferred = {
          ...back,
          'knowit.pushDeferrals': 1,
          'knowit.pushDeferredAfter': _day(-2),
        };
        _take({});
        expect((await _app(deferred)).shouldAskForPush, isFalse);
        _take({
          'tunables': {'push.askGapDays': 2},
        });
        expect((await _app(deferred)).shouldAskForPush, isTrue);

        // Asked three times: the build's last.
        final Map<String, Object> thrice = {
          ...back,
          'knowit.pushDeferrals': 3,
          'knowit.pushDeferredAfter': _day(-9),
        };
        _take({});
        expect((await _app(thrice)).shouldAskForPush, isFalse);
        _take({
          'tunables': {'push.deferralsAllowed': 4},
        });
        expect((await _app(thrice)).shouldAskForPush, isTrue);
      },
    );

    test('the reminder sheet on the very first evening, for every reader '
        '(the experiment is no longer read)', () async {
      final _Said said = _Said();
      Analytics.useForTest(said);
      final AppState first = await _app({
        'knowit.lastCompletionDate': _day(0),
        'knowit.completedDates': [_day(0)],
      });
      expect(first.shouldAskForPush, isTrue);
      expect(said.of('experiment exposed'), isEmpty);
      // Not on a morning before the day is done.
      final AppState morning = await _app({
        'knowit.lastCompletionDate': _day(-1),
        'knowit.completedDates': [_day(-1)],
      });
      expect(morning.shouldAskForPush, isFalse);
      Analytics.useForTest(null);
    });

    test('the rating prompt: its streak, and held back', () async {
      final Map<String, Object> five = {
        'knowit.streak': 5,
        'knowit.lastCompletionDate': _day(0),
        'knowit.pushAsked': true,
      };
      expect((await _app(five)).shouldAskForReview, isFalse);
      _take({
        'tunables': {'review.streakDays': 5},
      });
      expect((await _app(five)).shouldAskForReview, isTrue);
      _take({
        'tunables': {'review.streakDays': 5},
        'flags': {'review.ask': false},
      });
      expect((await _app(five)).shouldAskForReview, isFalse);
      // A question about notifications the server holds back is not one
      // the rating waits for.
      _take({
        'tunables': {'review.streakDays': 5},
        'flags': {'push.ask': false},
      });
      final AppState neverAsked = await _app({
        'knowit.streak': 5,
        'knowit.lastCompletionDate': _day(0),
      });
      expect(neverAsked.shouldAskForReview, isTrue);
    });

    test('the first week\'s page and the first month\'s: off as built, each '
        'on only where the server says', () async {
      final AppState app = await _app({});
      expect(app.firstWeekOfferOn, isFalse);
      expect(app.firstMonthOfferOn, isFalse);
      _take({
        'flags': {'offer.firstWeek': true},
      });
      expect(app.firstWeekOfferOn, isTrue);
      expect(app.firstMonthOfferOn, isFalse);
      _take({
        'flags': {
          'offer.firstWeek': true,
          'offer.firstMonth': {'on': true},
        },
      });
      expect(app.firstWeekOfferOn, isTrue);
      expect(app.firstMonthOfferOn, isTrue);
      _take({
        'flags': {'offer.firstWeek': 'yes', 'offer.firstMonth': true},
      });
      expect(app.firstWeekOfferOn, isFalse, reason: 'written wrong: as built');
      expect(app.firstMonthOfferOn, isTrue);
    });

    test('the day\'s points told on the shelf: on as built, held back '
        'where the server says', () async {
      final Map<String, Object> back = {
        'knowit.lastCompletionDate': _day(0),
        'knowit.completedDates': [_day(-1), _day(0)],
      };
      expect((await _app(back)).pointsMomentOn, isTrue);
      _take({
        'flags': {'points.moment': false},
      });
      expect((await _app(back)).pointsMomentOn, isFalse);
      _take({
        'flags': {
          'points.moment': {
            'on': false,
            'audience': {
              'platforms': ['ios'],
            },
          },
        },
      });
      expect(
        (await _app(back)).pointsMomentOn,
        isTrue,
        reason: 'held back on iPhone only, and this is Android',
      );
    });

    test('the account\'s offer, held back', () async {
      final Map<String, Object> back = {
        'knowit.lastCompletionDate': _day(0),
        'knowit.completedDates': [_day(-1), _day(0)],
      };
      expect((await _app(back)).shouldOfferAccount, isTrue);
      _take({
        'flags': {'account.offer': false},
      });
      expect((await _app(back)).shouldOfferAccount, isFalse);
    });

    test('the place\'s sheet: its days, and held back', () async {
      final Map<String, Object> oneDay = {
        'knowit.lastCompletionDate': _day(0),
        'knowit.completedDates': [_day(0)],
      };
      expect((await _app(oneDay)).shouldAskForPlace, isFalse);
      _take({
        'tunables': {'place.firstAskDay': 1},
      });
      expect((await _app(oneDay)).shouldAskForPlace, isTrue);
      _take({
        'tunables': {'place.firstAskDay': 1},
        'flags': {'place.ask': false},
      });
      expect((await _app(oneDay)).shouldAskForPlace, isFalse);

      // Said "Not now" once, five days finished since: the build waits for
      // a seventh.
      final Map<String, Object> five = {
        'knowit.lastCompletionDate': _day(0),
        'knowit.completedDates': [for (int i = -4; i <= 0; i++) _day(i)],
        'knowit.placeAsks': 1,
        'knowit.placeDeferredAfter': _day(-1),
      };
      _take({});
      expect((await _app(five)).shouldAskForPlace, isFalse);
      _take({
        'tunables': {'place.lastAskDay': 5},
      });
      expect((await _app(five)).shouldAskForPlace, isTrue);
    });

    test('the challenge on today\'s five: off as built, on where the '
        'document says, and on in the one the server publishes', () async {
      expect((await _app({})).shareChallengeOn, isFalse);
      _take({
        'flags': {'share.challenge': true},
      });
      expect((await _app({})).shareChallengeOn, isTrue);
      _take({
        'flags': {
          'share.challenge': {
            'on': true,
            'audience': {
              'platforms': ['ios'],
            },
          },
        },
      });
      expect((await _app({})).shareChallengeOn, isFalse, reason: 'android');
      final Map<String, Object?> published = jsonDecode(
        File('remote/app.json').readAsStringSync(),
      ) as Map<String, Object?>;
      expect((published['flags']! as Map)['share.challenge'], isTrue);
    });
  });
}
