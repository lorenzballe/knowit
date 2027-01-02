// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Astute';

  @override
  String get plusName => 'Astute+';

  @override
  String get tabToday => 'Today';

  @override
  String get tabExplore => 'Explore';

  @override
  String get tabProfile => 'Profile';

  @override
  String couldNotSignInCarryOn(String label) {
    return 'Could not sign in with $label. You can carry on without an account.';
  }

  @override
  String streakDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get freezeKeptStreak => 'A freeze kept the streak';

  @override
  String countWord(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'one',
      '2': 'two',
      '3': 'three',
      '4': 'four',
      '5': 'five',
      '6': 'six',
      '7': 'seven',
      '8': 'eight',
      '9': 'nine',
      '10': 'ten',
      'other': '$n',
    });
    return '$_temp0';
  }

  @override
  String dayTitle(int n) {
    return 'Day $n';
  }

  @override
  String shelfEyebrow(String word) {
    return 'TODAY\'S $word';
  }

  @override
  String get tapToFlip => 'TAP TO FLIP';

  @override
  String get shareThisCard => 'Share this card';

  @override
  String get removeFromSaved => 'Remove from saved';

  @override
  String get saveThisPill => 'Save this card';

  @override
  String get shareThisPill => 'Share this card';

  @override
  String get share => 'Share';

  @override
  String cardOf(int k, int n) {
    return 'Card $k of $n';
  }

  @override
  String tomorrowsFiveOpenIn(String when) {
    return 'Tomorrow\'s five · in $when';
  }

  @override
  String topicOpensTomorrow(String topic, String when) {
    return 'Tomorrow: $topic · in $when';
  }

  @override
  String get exploreTodaysBest => 'Explore today\'s best';

  @override
  String magicUnlock(int days) {
    return 'Try $days days free';
  }

  @override
  String get getPlus => 'Get Astute+';

  @override
  String nothingInYet(String subject) {
    return 'Nothing in $subject yet.';
  }

  @override
  String get here => 'here';

  @override
  String get todaysShelf => 'Today\'s shelf';

  @override
  String get sameForEveryone => 'The same for everyone, and only today';

  @override
  String becauseSitsAtFull(String name) {
    return 'Because $name sits at full';
  }

  @override
  String get olderFromTurnedUp => 'Older cards from the subjects you turned up';

  @override
  String moreOn(String name) {
    return 'More on $name';
  }

  @override
  String get subjectReadMost => 'The subject you have read most of';

  @override
  String monthOf(String name) {
    return 'A month of $name';
  }

  @override
  String get somewhereToStart => 'Somewhere to start that is not today';

  @override
  String get searchEveryCard => 'Search every card';

  @override
  String nothingForYet(String query) {
    return 'Nothing for “$query” yet.';
  }

  @override
  String matching(int n) {
    return '$n matching';
  }

  @override
  String get all => 'All';

  @override
  String get theArchive => 'The archive';

  @override
  String results(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n results',
      one: '1 result',
    );
    return '$_temp0';
  }

  @override
  String cardsTapADay(int n) {
    return '$n cards. Tap a day to open it.';
  }

  @override
  String get whatYouHaveCovered => 'What you have covered';

  @override
  String searchNCards(int n) {
    return 'Search $n cards';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String nCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cards',
      one: '1 card',
    );
    return '$_temp0';
  }

  @override
  String get yesterday => 'Yesterday';

  @override
  String get noPillsMatchFilter => 'No cards match that filter yet.';

  @override
  String nothingForTryTopic(String query) {
    return 'Nothing for “$query”. Try a topic instead.';
  }

  @override
  String get saved => 'Saved';

  @override
  String get removedFromSaved => 'Removed from saved.';

  @override
  String get undo => 'Undo';

  @override
  String get nothingKeptYet => 'Nothing kept yet';

  @override
  String nInTopic(int n, String topic) {
    return '$n in $topic';
  }

  @override
  String get keepTheOnesYoullUse => 'Keep the ones you\'ll actually use';

  @override
  String get backToTodaysFive => 'Back to today\'s five';

  @override
  String get archive => 'Archive';

  @override
  String get yourWeek => 'Your week';

  @override
  String get nothingThisWeekYet =>
      'Nothing this week yet. Five cards start it.';

  @override
  String keptDaysOfSeven(int days) {
    return 'Kept — $days days of seven.';
  }

  @override
  String daysOfSevenFiveKeeps(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days of seven.',
      one: '1 day of seven.',
    );
    return '$_temp0 Five keeps the week.';
  }

  @override
  String get howSureAgainstHowRight => 'How sure, against how right';

  @override
  String get sureAndWrong => 'Sure, and wrong';

  @override
  String get worthGoingBackTo =>
      'The ones worth going back to. Being wrong about something you were sure of is the only cheap way to find out what you actually believe.';

  @override
  String get whereThisIsGoing => 'Where this is going';

  @override
  String ofNRight(int n) {
    return 'of $n right';
  }

  @override
  String get sayHowSureOnMore =>
      'Say how sure you are on a few more and the app will tell you what that confidence is worth.';

  @override
  String confidenceOff(int gap) {
    return 'Your confidence was $gap points off what you actually knew.';
  }

  @override
  String confidenceClosing(int gap, int before) {
    return 'Your confidence was $gap points off, against $before last week. It is closing.';
  }

  @override
  String confidenceOpened(int gap, int before) {
    return 'Your confidence was $gap points off, against $before last week. It opened up.';
  }

  @override
  String nextRung(String name) {
    return 'Next: $name';
  }

  @override
  String youSaidPercentSure(int n) {
    return 'You said $n% sure';
  }

  @override
  String rungName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'day_one': 'Day one',
      'reading': 'Reading',
      'answering': 'Answering',
      'saying_how_sure': 'Saying how sure',
      'calibrated': 'Calibrated',
      'holding': 'Holding',
      'sharp': 'Sharp',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String rungClaim(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'day_one': 'Everybody starts here.',
      'reading': 'The habit has started.',
      'answering': 'You commit before you turn the card over.',
      'saying_how_sure': 'You put a number on what you think you know.',
      'calibrated': 'What you say you know, you know.',
      'holding': 'It stays with you weeks later.',
      'sharp': 'Sure when you should be, and right when you are.',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String stepRead(int n) {
    return '$n more cards to read';
  }

  @override
  String stepAnswer(int n) {
    return '$n more cards to answer';
  }

  @override
  String stepJudge(int n) {
    return '$n more answers with how sure you are';
  }

  @override
  String stepHold(int n) {
    return '$n more cards to hold';
  }

  @override
  String stepGap(int gap, int target) {
    return 'your confidence is $gap points off — $target does it';
  }

  @override
  String stepBeforeJudged(int n) {
    return '$n more answers before the app will judge your confidence';
  }

  @override
  String stepThenRung(String step, String name) {
    return '$step → $name';
  }

  @override
  String rungOfTotal(int at, int of) {
    return '$at / $of';
  }

  @override
  String scoreLevel(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'curiosity': 'Curiosity',
      'observation': 'Observation',
      'method': 'Method',
      'judgement': 'Judgement',
      'insight': 'Insight',
      'discernment': 'Discernment',
      'acumen': 'Acumen',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String get levelUpTitle => 'New level';

  @override
  String levelUpGain(String skill, String n) {
    return 'Your biggest gain this week: $skill, $n';
  }

  @override
  String levelUpAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n answers so far.',
      one: 'One answer so far.',
    );
    return '$_temp0';
  }

  @override
  String get levelLabel => 'Level';

  @override
  String levelPointsTo(int n, String level) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n points to $level',
      one: '1 point to $level',
    );
    return '$_temp0';
  }

  @override
  String levelAnswersTo(int n, String level) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n answers to $level',
      one: '1 answer to $level',
    );
    return '$_temp0';
  }

  @override
  String get levelTop => 'The top level';

  @override
  String get levelShareTitle => 'Share your level';

  @override
  String get signOutQuestion => 'Sign out?';

  @override
  String get signOutBody =>
      'Your streak, saved cards and record stay on your account. This clears them from this device.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deletingAccount => 'Deleting your account…';

  @override
  String get deleteAccountQuestion => 'Delete your account?';

  @override
  String deleteAccountBody(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'a subscription is managed in your App Store settings.',
      'google': 'a subscription is managed in Google Play, under Payments & subscriptions.',
      'other': 'a subscription is managed in the store you bought it from.',
    });
    return 'Your account and its backup are deleted for good, and this device starts again from the beginning. This does not cancel Astute+: $_temp0';
  }

  @override
  String get deleteAccountConfirm => 'Delete for good';

  @override
  String get accountDeleted => 'Your account has been deleted.';

  @override
  String get couldNotDeleteAccount =>
      'The account could not be deleted. Try again in a moment.';

  @override
  String get signOut => 'Sign out';

  @override
  String get signedInRecordOnAccount =>
      'Signed in. Your streak and record are on your account now.';

  @override
  String couldNotSignInWith(String label) {
    return 'Could not sign in with $label.';
  }

  @override
  String get signInNotAvailableBuild =>
      'Signing in is not available on this build.';

  @override
  String get startOverQuestion => 'Start over?';

  @override
  String get startOverBody =>
      'Wipes everything on this device — streak, saved cards, answers, your judgement record, topics and plan — and reopens the intro.';

  @override
  String get wipeIt => 'Wipe it';

  @override
  String get yourRecord => 'Your record';

  @override
  String get profileTodayFive => 'Today\'s five';

  @override
  String profileTodayOf(int read, int of) {
    return '$read of $of';
  }

  @override
  String profileTodayToRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n to read',
      one: '1 to read',
    );
    return '$_temp0';
  }

  @override
  String get profileJourneyScores => 'All your scores, week by week';

  @override
  String profileInARowLabel(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'days in a row',
      one: 'day in a row',
    );
    return '$_temp0';
  }

  @override
  String get profileWeekTitle => 'Last 7 days';

  @override
  String profileWeekPoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'points',
      one: 'point',
    );
    return '$_temp0';
  }

  @override
  String get appearance => 'Appearance';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get yourTopics => 'Your topics';

  @override
  String get edit => 'Edit';

  @override
  String get howWellYouKnowYourself => 'How well you know yourself';

  @override
  String get journeyButtonLine =>
      'Your level, the moves you keep missing, your week in questions';

  @override
  String get isTheGapClosing => 'Is the gap closing?';

  @override
  String get movesYouKeepMissing => 'The moves you keep missing';

  @override
  String get dailyNudge => 'Daily nudge';

  @override
  String everyDayAt(String time) {
    return 'Every day at $time';
  }

  @override
  String get yourFivePillsBeforeCoffee =>
      'Your 5 cards, before the first coffee.';

  @override
  String get browserOnlySpeaksOpen =>
      'A browser can only speak while it is open, so this one needs the phone build.';

  @override
  String get nudgeOff => 'Nudge off.';

  @override
  String nudgeOnEveryDayAt(String time) {
    return 'Nudge on, every day at $time.';
  }

  @override
  String get nudgeOnSystemSaidNo =>
      'Nudge on, but the system said no. Turn notifications on for Astute in settings.';

  @override
  String get nudgeOnNeedsPhone => 'Nudge on. Delivery needs the phone build.';

  @override
  String savedN(int n) {
    return 'Saved · $n';
  }

  @override
  String get yourCards => 'Your cards';

  @override
  String get emptyLikedHint => 'Hold any card you like';

  @override
  String get emptySavedHint => 'Tap the bookmark on any card';

  @override
  String get lastSevenDays => 'Last 7 days';

  @override
  String get accountSection => 'Account';

  @override
  String get aboutSection => 'About';

  @override
  String get manageSubscription => 'Manage subscription';

  @override
  String get howPillsAreWritten => 'How we write the cards';

  @override
  String get howTitle => 'Every card here is written by an AI model.';

  @override
  String get howIntro =>
      'We\'d rather say it up front than have you find out. Here is how a card reaches you.';

  @override
  String get howStep1Title => 'Written with AI';

  @override
  String get howStep1Line =>
      'Each card is drafted to one brief: a question worth asking, an answer that says why, and one move you can use again.';

  @override
  String get howStep2Title => 'Sourced, then read by a critic';

  @override
  String get howStep2Line =>
      'Every card names where its facts come from, and three in four link to the original, a tap away, so you can check it yourself. Most are read by a second model acting as a critic, and what it can’t confirm goes on a list for a person to check. That list isn’t empty yet.';

  @override
  String get howStep3Title => 'Five, dealt each morning';

  @override
  String get howStep3Line =>
      'From the subjects you picked, cards you haven’t read yet. One you got right comes back later, to see if it stuck.';

  @override
  String get howStep4Title => 'Kept honest by readers';

  @override
  String get howStep4Line =>
      'When enough readers say a card is wrong, it stops being dealt until a person has checked it.';

  @override
  String get howReportTitle => 'Found something wrong?';

  @override
  String get howReportLine =>
      'Tap the flag next to a card\'s source to report it.';

  @override
  String get howFoot =>
      'We read every report, and we’d rather fix a card than defend it.';

  @override
  String get howCoverCredit =>
      'Book covers via Open Library, © their publishers.';

  @override
  String get signingIn => 'Signing in…';

  @override
  String get signInWithApple => 'Sign in with Apple';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String acrossNAnswersHowSure(int n) {
    return 'Across $n answers you said how sure you were. Here is what happened.';
  }

  @override
  String get perfectlyCalibratedLine =>
      'A perfectly calibrated person is right 70% of the time when they say 70%.';

  @override
  String get notEnoughAnswersYet => 'Not enough answers yet';

  @override
  String get confidenceMatchesAccuracy =>
      'Your confidence matches your accuracy';

  @override
  String overconfidentBy(int points) {
    return 'You are overconfident by $points points';
  }

  @override
  String underconfidentBy(int points) {
    return 'You are underconfident by $points points';
  }

  @override
  String saidPercent(int n) {
    return 'Said $n%';
  }

  @override
  String rightPercentOf(int pct, int right, int count) {
    return 'right $pct% ($right of $count)';
  }

  @override
  String moreOfThisToCome(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more contexts of this to come',
      one: '1 more context of this to come',
    );
    return '$_temp0';
  }

  @override
  String get seeEveryPrincipleWithPlus =>
      'See every principle with Astute plus';

  @override
  String moreBeingTracked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more being tracked',
      one: '1 more being tracked',
    );
    return '$_temp0';
  }

  @override
  String get shareMyRecord => 'Share my record';

  @override
  String lastCallsAgainstFirst(int n) {
    return 'Your last $n calls, against your first $n';
  }

  @override
  String closedByPoints(int n) {
    return 'Closed by $n points';
  }

  @override
  String openedByPoints(int n) {
    return 'Opened by $n points';
  }

  @override
  String get holdingSteady => 'Holding steady';

  @override
  String get measurementRunningPlus =>
      'The measurement is running. Astute+ shows you which way it is going.';

  @override
  String firstN(int n) {
    return 'First $n';
  }

  @override
  String lastN(int n) {
    return 'Last $n';
  }

  @override
  String get trackingMoreClosely =>
      'Your confidence is tracking your accuracy more closely than it did.';

  @override
  String get distanceHasGrown =>
      'The distance has grown. Worth slowing down before you commit.';

  @override
  String get noRealMovementYet =>
      'No real movement yet. This takes weeks, not days.';

  @override
  String get seeWhichWay => 'SEE WHICH WAY';

  @override
  String get spotOn => 'spot on';

  @override
  String pointsOver(int n) {
    return '$n over';
  }

  @override
  String pointsUnder(int n) {
    return '$n under';
  }

  @override
  String get plusNameCaps => 'ASTUTE+';

  @override
  String trialDaysFree(int days) {
    return '$days days free';
  }

  @override
  String get seeThePlans => 'See the plans';

  @override
  String get recordStartsToday => 'Your record starts today.';

  @override
  String dayWord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String pillReadWord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'cards read',
      one: 'card read',
    );
    return '$_temp0';
  }

  @override
  String nPillsRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cards read',
      one: '1 card read',
    );
    return '$_temp0';
  }

  @override
  String nWeeksKept(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n weeks kept',
      one: '1 week kept',
    );
    return '$_temp0';
  }

  @override
  String nComingBack(int n) {
    return '$n coming back';
  }

  @override
  String nFreezesInHand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n freezes in hand',
      one: '1 freeze in hand',
    );
    return '$_temp0';
  }

  @override
  String get freePlan => 'Free plan';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get comebackTitle => 'Good to see you again.';

  @override
  String get comebackStillYours => 'Still yours';

  @override
  String bestStreakStillRecord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days are',
      one: 'One day is',
    );
    return '$_temp0 still your record. Read today\'s five and the counter starts again from one.';
  }

  @override
  String stillMostKeptTopic(String topic) {
    return '$topic is still your most kept topic';
  }

  @override
  String cardsDueBackToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cards you got right are due back today',
      one: '1 card you got right is due back today',
    );
    return '$_temp0';
  }

  @override
  String get startAgainWithTodaysFive => 'Start again with today\'s five';

  @override
  String moveMyReminderTo(String time) {
    return 'Move my reminder to $time';
  }

  @override
  String dailyNudgeMovedTo(String time) {
    return 'Daily nudge moved to $time.';
  }

  @override
  String get reminderAskTitle => 'When should we remind you?';

  @override
  String get reminderAskLine =>
      'One notification a day, with a question from your cards.';

  @override
  String get reminderAskTrialLine =>
      'We’ll remind you two days before your trial ends.';

  @override
  String get reminderAskMorning => 'Morning';

  @override
  String get reminderAskLunch => 'Lunchtime';

  @override
  String get reminderAskEvening => 'Evening';

  @override
  String get reminderAskOther => 'Another time';

  @override
  String get reminderAskPick => 'You choose';

  @override
  String get reminderAskUsual => 'When you usually read';

  @override
  String get reminderAskYes => 'Remind me';

  @override
  String get reminderAskNotNow => 'Not now';

  @override
  String get placeAskTitle => 'Cards about where you live';

  @override
  String get placeAskLine =>
      'Now and then, Astute will deal you a card about the place you live — its history, its science, its surprises.';

  @override
  String get placeOnlyCity =>
      'Only your city is kept, never your exact position.';

  @override
  String get placeAskPreviewLine => 'Near you · Modena';

  @override
  String get placeAskPreviewQuestion => 'The Ghirlandina leans. By how much?';

  @override
  String get placeAskYes => 'Use my location';

  @override
  String get placeAskNotNow => 'Not now';

  @override
  String get placeRowTitle => 'Where you live';

  @override
  String get placeRowOff => 'Off';

  @override
  String get placeRowOffLine =>
      'Switch it on for cards about the place you live.';

  @override
  String get placeSwitchOn => 'Switch on';

  @override
  String get placeUseNow => 'Use my location now';

  @override
  String get placeRemove => 'Remove';

  @override
  String placeSetTo(String place) {
    return 'Where you live: $place';
  }

  @override
  String get placeRemoved => 'Removed. Astute no longer keeps where you live.';

  @override
  String get placeNotFound =>
      'Couldn’t find where you are just now. Astute will try again another day.';

  @override
  String get placeDeniedNote =>
      'No problem. You can switch it on in Profile whenever you like.';

  @override
  String get placeServicesOff =>
      'Location is off on this phone. Switch it on in Settings, then try again.';

  @override
  String get placeNotHere => 'This device can’t say where you are.';

  @override
  String get notifSettingsTitle => 'Notifications are off for Astute';

  @override
  String get notifSettingsBody =>
      'Your phone only asks once. Allow notifications in Settings and your five will be there every day.';

  @override
  String get placeSettingsTitle => 'Location is off for Astute';

  @override
  String get placeSettingsBody =>
      'To get cards about the place you live, allow location for Astute in Settings. Only your city is kept.';

  @override
  String get placeSettingsOpen => 'Open Settings';

  @override
  String trialWarningTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Your Astute+ trial ends in $days days.',
      one: 'Your Astute+ trial ends tomorrow.',
      zero: 'Your Astute+ trial ends today.',
    );
    return '$_temp0';
  }

  @override
  String trialWarningBody(String date, String price, String path) {
    return 'On $date your year starts at $price. To keep going, do nothing. To stop: $path.';
  }

  @override
  String trialEndsNotice(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Your trial ends in $days days',
      one: 'Your trial ends tomorrow',
      zero: 'Your trial ends today',
    );
    return '$_temp0';
  }

  @override
  String get trialNoticeManage => 'Manage';

  @override
  String subjectsInTheMix(int n, int total) {
    return '$n of $total subjects in the mix';
  }

  @override
  String get mixLeaveOut => 'Leave it out';

  @override
  String get mixPutBack => 'Put it back';

  @override
  String get lovesTitle => 'Pick the three you love';

  @override
  String get lovesLine => 'You can change them any time in Profile.';

  @override
  String lovesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n of 3',
      zero: 'Tap up to three',
    );
    return '$_temp0';
  }

  @override
  String get skipsTitle => 'Any you’d rather skip?';

  @override
  String skipsFull(int n) {
    return '$n at most: tap one to put it back.';
  }

  @override
  String get lovesFull => 'Three at most: tap one to let it go.';

  @override
  String get lovesProfileTitle => 'Subjects you love';

  @override
  String get lovesProfileNone =>
      'None yet. Pick up to three, and they come up more often.';

  @override
  String get lovesEditLine =>
      'Up to three. They come up more often in your five.';

  @override
  String get next => 'Next';

  @override
  String get whatShouldWeTalkAbout => 'What should we talk about?';

  @override
  String get fivePillsADayPick =>
      'Five cards a day, new every morning. Pick the topics you want in the mix — you can change them later.';

  @override
  String startWithNTopics(int n) {
    return 'Start with $n topics';
  }

  @override
  String saveNTopics(int n) {
    return 'Save $n topics';
  }

  @override
  String pickAtLeastN(int n) {
    return 'Pick at least $n';
  }

  @override
  String get swipeToSeeMore => 'Swipe to see more';

  @override
  String get introFiveTitle => 'Five cards a day';

  @override
  String get introFiveLine =>
      'Answer, say how sure you are, find out if you were right.';

  @override
  String get introSureTitle => 'Say how sure you are';

  @override
  String get introSureLine =>
      'Astute shows you how often you’re right when you’re that sure.';

  @override
  String get introSourceTitle => 'Every card names its source';

  @override
  String get introSourceLine =>
      'The cards are written with AI. Here is how we check them.';

  @override
  String get tagline =>
      'Learn the why behind things, and how far to trust what you know';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get startReading => 'Start';

  @override
  String get haveAnAccount => 'Already have an account?';

  @override
  String get signInLink => 'Sign in';

  @override
  String get signInWelcomeTitle => 'Welcome back';

  @override
  String get signInWelcomeLine =>
      'Sign in, and your streak, your saved cards and your record come back with you.';

  @override
  String get keepStreakOnNewPhone => 'Keep your streak on a new phone';

  @override
  String get keepStreakTitle => 'Keep your streak';

  @override
  String get keepStreakLine =>
      'Sign in, and a new phone picks up where this one leaves off: your streak, your saved cards, your record.';

  @override
  String get signInNotNow => 'Not now';

  @override
  String subjectName(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'thinking': 'Thinking',
      'science': 'Science',
      'maths': 'Maths',
      'space': 'Space',
      'psychology': 'Psychology',
      'economics': 'Economics',
      'technology': 'Technology',
      'history': 'History',
      'human_body': 'Human body',
      'philosophy': 'Philosophy',
      'pop_culture': 'Pop culture',
      'nature': 'Nature',
      'language': 'Language',
      'weird_facts': 'Weird facts',
      'sport': 'Sport',
      'cinema': 'Cinema',
      'music': 'Music',
      'art': 'Art',
      'medicine': 'Medicine',
      'food': 'Food',
      'life': 'Life',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String get cardsInEnglishNote =>
      'The cards are in English for now; the app speaks your language.';

  @override
  String termsLine(String terms, String privacy) {
    return 'By continuing you agree to our $terms and $privacy';
  }

  @override
  String get termsLineTerms => 'Terms of Use';

  @override
  String get termsLinePrivacy => 'Privacy Policy';

  @override
  String get skip => 'Skip';

  @override
  String get barMoveCaps => 'WHAT TO KEEP';

  @override
  String get widgetFootPlain => 'Five cards, two minutes.';

  @override
  String widgetFootStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n-day streak',
      one: '1-day streak',
    );
    return '$_temp0';
  }

  @override
  String get widgetFootDone => 'Done for today';

  @override
  String get widgetStreakStart => 'Read today\'s five to start a streak.';

  @override
  String get widgetFiveTitle => 'Today’s five';

  @override
  String widgetFiveRead(int n) {
    return '$n of 5 read';
  }

  @override
  String get widgetFiveDone => 'All five read';

  @override
  String get widgetFiveWaiting => 'A new five is waiting';

  @override
  String get widgetShelfTitle => 'Explore';

  @override
  String get widgetShelfFrom => 'From Explore';

  @override
  String get dayStreakCaps => 'DAY STREAK';

  @override
  String sourceLabel(String source) {
    return 'Source · $source';
  }

  @override
  String sourceLabelKind(String kind, String source) {
    return '$kind · $source';
  }

  @override
  String deeperFootLabel(String source) {
    return 'Go deeper. Source: $source';
  }

  @override
  String get sourceKindPaper => 'Study';

  @override
  String get sourceKindBook => 'Book';

  @override
  String get sourceKindInstitution => 'Institution';

  @override
  String get sourceKindDocument => 'Document';

  @override
  String get sourceKindData => 'Data';

  @override
  String get sourceKindReference => 'Reference';

  @override
  String get sourceKindNews => 'Newspaper';

  @override
  String get sourceKindCompany => 'Company';

  @override
  String get sourceKindStandard => 'Standard';

  @override
  String get sourceKindArithmetic => 'Worked out';

  @override
  String get plusIsActive => 'ASTUTE+ IS ACTIVE';

  @override
  String tryFreeThen(int days, String price, String suffix) {
    return 'Try $days days free, then $price$suffix';
  }

  @override
  String subscribeFor(String price, String suffix) {
    return 'Subscribe for $price$suffix';
  }

  @override
  String get paywallRecordTitle => 'See how much you really know.';

  @override
  String get paywallRecordMark => 'really';

  @override
  String get paywallRecordLine =>
      'How sure you are against how right you are, week by week.';

  @override
  String paywallRecordOver(int sure, int right) {
    return 'You say $sure% sure. You’re right $right% of the time. Astute+ shows if the gap closes.';
  }

  @override
  String paywallRecordUnder(int sure, int right) {
    return 'You say $sure% sure. You’re right $right% of the time: you know more than you think.';
  }

  @override
  String paywallRecordEven(int sure, int right) {
    return 'You say $sure% sure. You’re right $right% of the time: a close match. Astute+ shows if it holds.';
  }

  @override
  String get paywallOutcomeTitle => 'Be the one nobody fools.';

  @override
  String get paywallOutcomeMark => 'fools.';

  @override
  String get paywallOutcomeLine =>
      'Five chosen for you. The ones you miss come back.';

  @override
  String get paywallFiveTitle => 'All five, yours.';

  @override
  String get paywallFiveMark => 'yours.';

  @override
  String get paywallReadTitle => 'What you’ve read, day by day.';

  @override
  String get paywallReadMark => 'day by day.';

  @override
  String get paywallReadLine =>
      'Free, the last seven days. With Astute+, all of them.';

  @override
  String get perkGapTitle => 'The gap, week by week';

  @override
  String get perkGapLine =>
      'Week by week: how sure against how right, and the moves you keep missing.';

  @override
  String get perkOwnFiveTitle => 'All five chosen for you';

  @override
  String get perkOwnFiveLine =>
      'Every day, at your level, with the ones you miss coming back.';

  @override
  String get perkReadTitle => 'Every day you’ve read';

  @override
  String get perkReadLine =>
      'Your recent days, each with its five cards, ready to open again.';

  @override
  String get perkAskTitle => 'An AI assistant that explains every card';

  @override
  String get perkAskLine => 'Then it tests you on a new case.';

  @override
  String get perkCoachTitle => 'A note on you, every week';

  @override
  String get perkCoachLine =>
      'You ask, the AI writes it: where you slip, what to practise.';

  @override
  String get threeTitle => 'Today\'s three';

  @override
  String threeStep(int n, int total) {
    return '$n of $total';
  }

  @override
  String get threeSame => 'The same three for everyone today. About a minute.';

  @override
  String threeYouSaid(String guess) {
    return 'You said $guess.';
  }

  @override
  String threePoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '+$n points',
      one: '+1 point',
      zero: 'No points',
    );
    return '$_temp0';
  }

  @override
  String get threeNext => 'Next';

  @override
  String get threeSeeScore => 'See your score';

  @override
  String get threeDone => 'Today\'s three · done';

  @override
  String get threeYou => 'You';

  @override
  String whyMissing(String move) {
    return 'A move you keep missing: $move';
  }

  @override
  String whyMoveAgain(String move) {
    return '$move, back in a new case';
  }

  @override
  String get whyAgain => 'Back for a second look';

  @override
  String whyGoal(String goal) {
    return 'For your goal: $goal';
  }

  @override
  String whyLiked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Like $n cards you liked',
      one: 'Like a card you liked',
    );
    return '$_temp0';
  }

  @override
  String whyHard(String subject) {
    return 'A hard one: you\'re strong in $subject';
  }

  @override
  String whyLevel(String subject) {
    return 'At your level in $subject';
  }

  @override
  String whyGentle(String subject) {
    return 'An easy way into $subject';
  }

  @override
  String whyYourSubject(String subject) {
    return 'From $subject, one of your subjects';
  }

  @override
  String get whyRandom => 'Dealt at random from your subjects';

  @override
  String get whyTitle => 'Why this card';

  @override
  String whyTrains(String move) {
    return 'It trains $move';
  }

  @override
  String whyMet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'You met it $n times.',
      one: 'You met it once.',
    );
    return '$_temp0';
  }

  @override
  String whyRight(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Right $n times.',
      one: 'Right once.',
      zero: 'Not right yet.',
    );
    return '$_temp0';
  }

  @override
  String whyLevelRow(String subject) {
    return 'Your level in $subject';
  }

  @override
  String whyLevelWord(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'starting': 'Starting out',
      'some': 'Getting there',
      'strong': 'Strong',
      'other': 'Getting there',
    });
    return '$_temp0';
  }

  @override
  String get whyLastMetRow => 'You last met this move';

  @override
  String whyDaysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days ago',
      one: 'Yesterday',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String get whyGoalRow => 'Your goal';

  @override
  String get whyLikedRow => 'Cards like it you liked';

  @override
  String get whyRandomLine =>
      'On the free plan, part of each day is dealt at random from the subjects you kept on.';

  @override
  String get whyPlusLine =>
      'With Astute+ all five are picked for you: at your level, leaning to what you like, with the moves you miss coming back.';

  @override
  String get whyMakeMine => 'Make all five mine';

  @override
  String get whyMore => 'More like this';

  @override
  String get whyMoreDone => 'More like it, noted';

  @override
  String get whyLess => 'Less';

  @override
  String get whyTune => 'Tune your mix';

  @override
  String get searchTry => 'Try';

  @override
  String get searchByNeed => 'By need';

  @override
  String get searchByKind => 'By kind';

  @override
  String kindName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'play': 'To play',
      'quiz': 'Quizzes',
      'estimate': 'Estimates',
      'debate': 'Debates',
      'quick': 'Quick reads',
      'other': 'Cards',
    });
    return '$_temp0';
  }

  @override
  String kindCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cards',
      one: '1 card',
    );
    return '$_temp0';
  }

  @override
  String get areaUsefulFor => 'Useful for';

  @override
  String areaPaths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n courses · ten cards each',
      one: 'One course · ten cards',
    );
    return '$_temp0';
  }

  @override
  String get areaMoves => 'The moves you train here';

  @override
  String get areaMoreCards => 'More cards for it';

  @override
  String get pathKicker => 'Course';

  @override
  String pathMeta(String subject, int n, int minutes) {
    return '$subject · $n cards · about $minutes min';
  }

  @override
  String pathPartOf(int part, int parts) {
    return 'Level $part of $parts';
  }

  @override
  String pathTrains(String moves) {
    return 'Trains: $moves';
  }

  @override
  String pathReadOf(int n, int total) {
    return '$n of $total read';
  }

  @override
  String get pathFreeTag => 'Free';

  @override
  String get pathStart => 'Start the course';

  @override
  String pathContinueAt(int n) {
    return 'Go on · card $n';
  }

  @override
  String get pathContinue => 'Continue';

  @override
  String get notesTitle => 'Notes';

  @override
  String get noteYours => 'Your note';

  @override
  String get noteAdd => 'Add a note';

  @override
  String get noteEdit => 'Edit';

  @override
  String get noteSave => 'Save';

  @override
  String get noteDelete => 'Delete the note';

  @override
  String get noteHint => 'What do you want to remember about this card?';

  @override
  String get notesEmpty =>
      'No notes yet. Open a card you kept and write what you want to remember.';

  @override
  String get pathUnlock => 'Unlock every course';

  @override
  String get pathFreeLine => 'The first two cards of every course are free.';

  @override
  String pathNextPart(int n) {
    return 'Level $n: go deeper';
  }

  @override
  String pathDeeperLine(int n) {
    return '$n more cards on the same theme, harder.';
  }

  @override
  String get pathAgain => 'Read it again';

  @override
  String get subjectKicker => 'Subject';

  @override
  String subjectReadOf(int n, int total) {
    return '$n of $total cards read';
  }

  @override
  String subjectRight(int right, int answered) {
    return '$right right of $answered answered';
  }

  @override
  String subjectToNext(int n, int level) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n right answers from level $level',
      one: 'One right answer from level $level',
    );
    return '$_temp0';
  }

  @override
  String get subjectLevel => 'Level';

  @override
  String subjectInside(String subject) {
    return 'Inside $subject';
  }

  @override
  String get journeySubjectsTap => 'Tap a subject for its own page.';

  @override
  String moveName(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'Base rates',
      'survivorship': 'Survivorship',
      'regression': 'Regression to the mean',
      'confirmation': 'Confirmation',
      'anchoring': 'Anchoring',
      'sampling': 'Sampling',
      'confounding': 'Confounding',
      'counterfactual': 'Compared to what',
      'multipleComparisons': 'Multiple looks',
      'availability': 'Availability',
      'sunkCost': 'Sunk cost',
      'conjunction': 'Conjunction',
      'conditional': 'Conditional odds',
      'independence': 'Independence',
      'coincidence': 'Coincidence',
      'exponential': 'Exponential growth',
      'reflection': 'The quick answer',
      'simpson': 'Aggregates',
      'estimation': 'Estimation',
      'computation': 'Working it out',
      'other': 'Reasoning',
    });
    return '$_temp0';
  }

  @override
  String moveLine(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'How accurate a test is, is not how likely you are',
      'survivorship': 'The data you have is the data that survived',
      'regression': 'Extremes drift back on their own',
      'confirmation': 'Looking for a yes is not a test',
      'anchoring': 'The first number said moves every number after',
      'sampling': 'Who ended up in the sample decides what it can say',
      'confounding': 'Something else may be causing both',
      'counterfactual': 'A change means nothing without a control',
      'multipleComparisons': 'Test enough things and one will pass',
      'availability': 'Easy to picture is not the same as common',
      'sunkCost': 'Spent is spent; only what is left can be decided',
      'conjunction': 'Detail makes a story likelier and less probable',
      'conditional': 'What you were told changes the odds',
      'independence': 'Chance has no memory',
      'coincidence': 'Rare things are common when there are many tries',
      'exponential': 'Nobody has intuition for doubling',
      'reflection': 'The answer that arrives first is the one to check',
      'simpson': 'A whole can lean the way no part of it does',
      'estimation': 'Break the unanswerable into things you can guess',
      'computation': 'A problem you can actually finish',
      'other': 'Reasoning',
    });
    return '$_temp0';
  }

  @override
  String get threeSend => 'Send it';

  @override
  String get threeWhy => 'See the why';

  @override
  String threeYesterday(int score) {
    return 'Yesterday\'s three: $score of 300.';
  }

  @override
  String get fiveTitle => 'Today\'s challenge';

  @override
  String get fiveSame => 'The same five for everyone today. About two minutes.';

  @override
  String get fiveDone => 'Today\'s challenge · done';

  @override
  String dailyOf(int max) {
    return 'of $max';
  }

  @override
  String dailyPickRight(String answer) {
    return 'Right: $answer';
  }

  @override
  String dailyPickWrong(String answer) {
    return 'Not quite. Right: $answer';
  }

  @override
  String dailyYourPick(String answer) {
    return 'Yours: $answer';
  }

  @override
  String dailyBetter(int pct, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Better than $pct% of today\'s $n players.',
    );
    return '$_temp0';
  }

  @override
  String dailyPlayers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n players today so far.',
      one: '1 player today so far.',
    );
    return '$_temp0';
  }

  @override
  String dailyFirst(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'One of the first $n to play today: too few players yet to compare.',
      one: 'The first to play today: too few players yet to compare.',
    );
    return '$_temp0';
  }

  @override
  String get dailyCounting => 'Counting today\'s players…';

  @override
  String dailyAverage(int right, int total, String avg) {
    return 'You got $right of $total right. On these, readers get $avg right on average.';
  }

  @override
  String get dailyUncounted => 'Today\'s players can\'t be counted right now.';

  @override
  String get dailyEach => 'Question by question';

  @override
  String dailyItemRight(int pct) {
    return '$pct% of today\'s players got it right';
  }

  @override
  String dailyItemGuess(String guess) {
    return 'Today\'s average guess: $guess';
  }

  @override
  String get dailyItemFew => 'Too few answers yet to compare';

  @override
  String fiveYesterday(int score) {
    return 'Yesterday\'s five: $score of 500.';
  }

  @override
  String fiveShareHead(String date) {
    return 'Astute · Today\'s challenge · $date';
  }

  @override
  String fiveChallengeLine(int right) {
    return 'I got $right of today\'s 5 on Astute. Can you beat me?';
  }

  @override
  String get fiveChallengeAll =>
      'I got all of today\'s 5 on Astute. Can you match it?';

  @override
  String get fiveChallengeInvite =>
      'Today\'s challenge on Astute. How many can you get?';

  @override
  String threeShareHeadIn(String subject, String date) {
    return 'Astute · Today\'s three · $subject · $date';
  }

  @override
  String dailyShareScore(int score, int max, int day) {
    return '$score of $max · day $day';
  }

  @override
  String dailyShareScoreAlone(int score, int max) {
    return '$score of $max';
  }

  @override
  String get skillsTitle => 'What to learn';

  @override
  String get skillsTitleMark => 'learn';

  @override
  String get skillsLine =>
      'Every answer moves your score. Cards that train what you pick will carry its mark.';

  @override
  String get skillsDone => 'Done';

  @override
  String get skillsFocus => 'IN FOCUS';

  @override
  String get skillMarkKicker => 'THIS CARD TRAINS';

  @override
  String skillMarkLabel(String skill) {
    return 'Trains $skill';
  }

  @override
  String get skillMarkBody =>
      'One of the skills you put in focus. Every answer on a card like this one moves your score in it.';

  @override
  String get skillMarkOpen => 'See this skill';

  @override
  String get trainingTitle => 'Your training';

  @override
  String get trainingLine =>
      'Every answer moves your score, a hard card right the most. There is no top.';

  @override
  String get trainingOthers => 'The others';

  @override
  String get trainingEmpty =>
      'Pick what you want to get better at. Every answer on a card that trains it moves your score in it, and the card carries its mark.';

  @override
  String get trainingPick => 'Choose skills';

  @override
  String trainingMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'and $n more',
      one: 'and 1 more',
    );
    return '$_temp0';
  }

  @override
  String get aimTitle => 'Where do you want to be sharper?';

  @override
  String get aimLine =>
      'Pick one. Every day there are cards for it, and you can change it whenever you like.';

  @override
  String aimWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cards for it this week',
      one: '1 card for it this week',
      zero: 'No cards for it this week',
    );
    return '$_temp0';
  }

  @override
  String answersRightOf(int right, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      right,
      locale: localeName,
      other: '$right of $n right',
      one: '1 of $n right',
    );
    return '$_temp0';
  }

  @override
  String get aimOpen => 'Everything for this goal';

  @override
  String get aimPlus =>
      'With Astute+: every course for it, and a weekly note on where you slip.';

  @override
  String get aimNone =>
      'Pick where you want to be sharper, and every day there will be cards for it.';

  @override
  String get aimPick => 'Pick a goal';

  @override
  String get strengthsTitle => 'Where you\'re strong';

  @override
  String get strengthsLine =>
      'Read from your answers, not picked: where you get the most right, and where you slip.';

  @override
  String strengthsFew(String skills) {
    return 'Too few answers yet: $skills.';
  }

  @override
  String strengthsPractice(String skill) {
    return 'Practise $skill';
  }

  @override
  String get strengthsBest => 'Your strong point';

  @override
  String get strengthsWeak => 'Where you slip most';

  @override
  String get strengthsLocked =>
      'Where you slip most, and the rest, with Astute+.';

  @override
  String get strengthsEmpty =>
      'A few more answers, and this will show where you\'re strong.';

  @override
  String get readTitle => 'Where you\'re already sharp';

  @override
  String get readBlind => 'Your blind spot';

  @override
  String get readLocked =>
      'Five cards on your blind spot, and your whole profile, with Astute+.';

  @override
  String get readEmpty =>
      'A few more answers, and this will show where you\'re sharp and where you\'re not.';

  @override
  String get readNoAim =>
      'Pick above where you want to be sharper, and your answers will show where you already are.';

  @override
  String get readLine =>
      'The skills this goal takes, read from your answers: where you\'re sharp, and your blind spot.';

  @override
  String get readOthers => 'The rest of your profile';

  @override
  String get focusTitle => 'This week\'s focus';

  @override
  String get focusFromGoal =>
      'Picked from your goal: a different skill each week.';

  @override
  String get focusFromMisses =>
      'Picked from your answers: where you slip most.';

  @override
  String get focusLine =>
      'Cards that train it carry its mark. On Sunday, how the week went.';

  @override
  String focusLast(String skill) {
    return 'Last week: $skill';
  }

  @override
  String focusNext(String skill) {
    return 'From Monday: $skill';
  }

  @override
  String get focusResult => 'How the week went';

  @override
  String get focusPlus =>
      'With Astute+, your answers pick the focus: where you slip most.';

  @override
  String get focusMarkBody =>
      'This week you\'re training this skill: cards that train it carry this mark. On Sunday you\'ll see how it went.';

  @override
  String focusShelf(String skill) {
    return 'This week\'s focus: $skill';
  }

  @override
  String get focusShelfLine => 'Cards that train it, not read yet.';

  @override
  String get focusOpen => 'Your week';

  @override
  String get scoreTitle => 'Astute score';

  @override
  String scoreWeek(String n) {
    return '$n this week';
  }

  @override
  String get scoreStart => 'Your first answer starts it.';

  @override
  String scoreMoveLabel(String name, String n) {
    return '$name: $n for this answer';
  }

  @override
  String scoreAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'from $n answers',
      one: 'from 1 answer',
    );
    return '$_temp0';
  }

  @override
  String get videoKicker => 'Video';

  @override
  String get videoPlay => 'Play';

  @override
  String get videoPause => 'Pause';

  @override
  String get videoWatchAgain => 'Watch again';

  @override
  String get videoOffline => 'The film needs a connection. Tap to try again.';

  @override
  String get skillsRowTitle => 'What you want to learn';

  @override
  String skillName(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'critical': 'Critical thinking',
      'decisions': 'Better decisions',
      'money': 'Money and saving',
      'numbers': 'Numbers and statistics',
      'talk': 'Communication',
      'persuade': 'Persuasion',
      'people': 'Understanding people',
      'fakes': 'Spotting fakes',
      'science': 'Thinking like a scientist',
      'focus': 'Focus',
      'lead': 'Leadership',
      'culture': 'General knowledge',
      'other': '$key',
    });
    return '$_temp0';
  }

  @override
  String skillLine(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'critical': 'Telling a sound argument from a slippery one.',
      'decisions': 'Choosing with odds and risks, not gut feel.',
      'money': 'Prices, interest, offers: where your money goes.',
      'numbers': 'Reading percentages and charts without being fooled.',
      'talk': 'Being understood, out loud and in writing.',
      'persuade':
          'Convincing others, and noticing when you’re being convinced.',
      'people': 'Why people do what they do.',
      'fakes': 'Spotting fake news, doctored photos, inflated studies.',
      'science': 'Testing an idea before believing it.',
      'focus': 'Keeping your attention where it counts, for longer.',
      'lead': 'Leading a group and deciding for everyone.',
      'culture': 'History, science, art: the things everyone quotes.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get perkFiveShort => 'At your level, and the ones you miss come back.';

  @override
  String get perkShelvesTitle => 'Books in 15 minutes, and every course';

  @override
  String get perkShelvesLine => 'All open. The books, to listen to as well.';

  @override
  String get perkGapShort => 'How sure you are against how right you are.';

  @override
  String get perkReadShort => 'To open again whenever you like.';

  @override
  String get trialToday => 'Today · all of Astute+, free';

  @override
  String trialReminder(int day) {
    return 'Day $day · we remind you';
  }

  @override
  String trialCharge(int day, String price, String plan) {
    String _temp0 = intl.Intl.selectLogic(plan, {
      'year': 'a year',
      'other': 'a month',
    });
    return 'Day $day · $price $_temp0, renewing automatically until you cancel';
  }

  @override
  String chargedTodayRenews(String price, String suffix) {
    return '$price$suffix charged today, renewing automatically until you cancel';
  }

  @override
  String renewsAfterFree(int days, String price, String suffix) {
    return '$days days free, then $price$suffix, renewing automatically until you cancel';
  }

  @override
  String cancelHow(String where) {
    return 'Cancel any time in $where, at least 24 hours before it renews.';
  }

  @override
  String get cancelWhereIos => 'Settings › your name › Subscriptions';

  @override
  String get cancelWhereAndroid =>
      'Google Play › Payments & subscriptions › Subscriptions';

  @override
  String storeAsking(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'Asking the App Store for the prices…',
      'other': 'Asking Google Play for the prices…',
    });
    return '$_temp0';
  }

  @override
  String storeUnreachable(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'Couldn’t reach the App Store',
      'other': 'Couldn’t reach Google Play',
    });
    return '$_temp0';
  }

  @override
  String get storeUnreachableLine =>
      'The prices and the free trial come from the store. Check your connection and try again.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get purchasePending =>
      'Waiting for approval. Astute+ opens as soon as the payment goes through.';

  @override
  String get oneMoment => 'One moment…';

  @override
  String get purchaseConfirming => 'Confirming your payment…';

  @override
  String get purchaseConfirmingSlow =>
      'This is taking longer than usual. Your payment is safe: Astute+ turns on by itself.';

  @override
  String get closeLabel => 'Close';

  @override
  String get thatDidNotGoThrough => 'That did not go through.';

  @override
  String get plusIsBack => 'Astute+ is back.';

  @override
  String get nothingToRestore => 'Nothing to restore on this account.';

  @override
  String get planYearly => 'Yearly';

  @override
  String get planMonthly => 'Monthly';

  @override
  String get perYearShort => '/yr';

  @override
  String get perMonthShort => '/mo';

  @override
  String get perYear => 'per year';

  @override
  String aMonth(String price) {
    return '$price a month';
  }

  @override
  String savePercent(int n) {
    return 'SAVE $n%';
  }

  @override
  String get perMonth => 'per month';

  @override
  String get billedMonthly => 'billed monthly';

  @override
  String get cancelTheTrial => 'Cancel the trial';

  @override
  String get cancelAnyTime => 'Cancel any time';

  @override
  String get restorePurchases => 'Restore purchases';

  @override
  String get termsOfUse => 'Terms of Use';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String planPrice(String label, String price, String per) {
    return '$label, $price $per';
  }

  @override
  String get pickASideNoRightAnswer => 'Pick a side. There is no right answer.';

  @override
  String get estimateCloseEnough => 'Estimate. Close enough counts.';

  @override
  String get tapToReveal => 'Tap to reveal';

  @override
  String get verdictRight => 'Right.';

  @override
  String get verdictClose => 'Close enough.';

  @override
  String get verdictWrong => 'Not quite.';

  @override
  String verdictSure(int pct) {
    return 'You were $pct% sure.';
  }

  @override
  String verdictYouSaid(String given) {
    return 'You said $given';
  }

  @override
  String verdictYouSaidSure(String given, int pct) {
    return 'You said $given, $pct% sure';
  }

  @override
  String verdictRightIs(String answer) {
    return 'Right: $answer';
  }

  @override
  String verdictRightWithin(String answer, String low, String high) {
    return 'Right: $answer ($low to $high counted)';
  }

  @override
  String get giveMeANudge => 'Give me a nudge';

  @override
  String get beingRightMattersLess =>
      'Being right matters less than knowing how often you are.';

  @override
  String get writeItBeforeTheirs => 'Write it before you read theirs.';

  @override
  String get youAnsweredThisOne => 'You answered this one.';

  @override
  String get reviewGotIt => 'You got it';

  @override
  String get reviewNotThisTime => 'Not this time';

  @override
  String get reviewSkipped => 'You skipped this one';

  @override
  String get reviewYourSide => 'Your side';

  @override
  String get reviewYourAnswer => 'Your answer';

  @override
  String get reviewTapForWhy => 'Tap an answer to see why.';

  @override
  String reviewYouSaid(String answer) {
    return 'Your answer: $answer';
  }

  @override
  String difficultyLabel(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'easy': 'Easy',
      'medium': 'Medium',
      'hard': 'Hard',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String commitBeforeYouTurn(String difficulty) {
    return '$difficulty · commit, then turn it.';
  }

  @override
  String get yourAnswer => 'Your answer';

  @override
  String get checkMyAnswer => 'Check my answer';

  @override
  String get howSureAreYou => 'How sure are you?';

  @override
  String percentSure(int n) {
    return '$n percent sure';
  }

  @override
  String get inOneLineWhy => 'In one line — why?';

  @override
  String get because => 'Because…';

  @override
  String get nowShowMeTheOtherSide => 'Now show me the other side';

  @override
  String get skipShowMeAnyway => 'Skip — show me anyway';

  @override
  String get youTookCaps => 'YOU TOOK';

  @override
  String get putSimplyCaps => 'PUT SIMPLY';

  @override
  String get explainLikeImThree => 'Explain it like I am three';

  @override
  String get whatTheOtherSideSaysCaps => 'WHAT THE OTHER SIDE SAYS';

  @override
  String get whatTheOtherSideSays => 'What the other side says';

  @override
  String theTrap(String trap) {
    return 'The trap: $trap';
  }

  @override
  String youTookTheSide(String side) {
    return 'You took the side: $side';
  }

  @override
  String atPercentSure(int n) {
    return ' at $n% sure';
  }

  @override
  String youGotThisOne(String sure) {
    return 'You got this one$sure';
  }

  @override
  String youSaidAnswer(String answer, String sure) {
    return 'You said $answer$sure';
  }

  @override
  String get swipeForTheNextOne => 'Swipe for the next one';

  @override
  String get musicSound => 'Sound in music cards';

  @override
  String get musicSoundIsOff => 'Sound is off for music cards.';

  @override
  String get musicSoundTurnOn => 'Turn on';

  @override
  String get thatWasTheOnlyOne => 'That was the only one';

  @override
  String get lastOne => 'The last one';

  @override
  String deckEndTitle(String word) {
    return 'That\'s all $word.';
  }

  @override
  String get deckEndAgain => 'Start again from the first';

  @override
  String indexOfN(int i, int n) {
    return '$i/$n';
  }

  @override
  String get couldNotRenderCard => 'Could not render the card.';

  @override
  String get textCopiedInstead => 'Text copied instead.';

  @override
  String get copiedToClipboard => 'Copied to clipboard.';

  @override
  String get rendering => 'Rendering…';

  @override
  String get theSourceGoesWithIt => 'The source goes with it';

  @override
  String get shareMyDay => 'Share day';

  @override
  String climbedTo(String rung) {
    return 'Today took you up to $rung';
  }

  @override
  String rightOfAsked(int right, int asked) {
    return '$right of $asked right';
  }

  @override
  String saidSure(int sure) {
    return 'said $sure% sure';
  }

  @override
  String cardsCameBack(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cards you answered days ago, back to see if they stuck',
      one: 'A card you answered days ago, back to see if it stuck',
    );
    return '$_temp0';
  }

  @override
  String get cameBack => 'Do you still remember?';

  @override
  String get holdACardYouLike => 'Hold a card you like';

  @override
  String likedToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n liked today',
      one: '1 liked today',
    );
    return '$_temp0';
  }

  @override
  String get liked => 'Liked';

  @override
  String likedN(int n) {
    return 'Liked · $n';
  }

  @override
  String get nothingLikedYet => 'Nothing liked yet';

  @override
  String get likeThisPill => 'Like this card';

  @override
  String get removeFromLiked => 'Remove from liked';

  @override
  String get removedFromLiked => 'Removed from liked.';

  @override
  String get lessLikeThis => 'Less like this';

  @override
  String get whatYouLikedLandsHere => 'The ones you\'d read again';

  @override
  String get holdToLikeLandsHere =>
      'Hold any card you like and it lands here — and the app deals you more of the same.';

  @override
  String get tapTheBookmarkLandsHere =>
      'Tap the bookmark on any card and it lands here — the ones that changed how you think, kept.';

  @override
  String get nudgeTitle => 'Your five are ready';

  @override
  String get nudgeEveningTitle => 'Still time for today’s five';

  @override
  String get nudgeBookTitle => 'Free this week';

  @override
  String nudgeBookBody(String title, String author, int minutes) {
    return '$title, by $author: the big ideas in $minutes minutes.';
  }

  @override
  String get nudgeFreezeTitle => 'Your freeze is holding';

  @override
  String nudgeFreezeBody(String question) {
    return 'Yesterday is covered. Today: $question';
  }

  @override
  String get nudgeSureTitle => 'You were sure about this one';

  @override
  String nudgeSureBody(String question, int sure) {
    return '$question — you said $sure%.';
  }

  @override
  String nudgeTwoWeeksTitle(int read) {
    return 'Two weeks ago you had read $read cards';
  }

  @override
  String nudgeTwoWeeksBody(int gap, String question) {
    return 'Your confidence sat $gap points off. Today: $question';
  }

  @override
  String nudgeTwoWeeksBodyNoGap(int answered, String question) {
    return '$answered answered so far. Today: $question';
  }

  @override
  String get yourJourney => 'Your journey';

  @override
  String journeySince(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Since your last visit, $days days ago',
      one: 'Since your last visit, yesterday',
      zero: 'Since your last visit, earlier today',
    );
    return '$_temp0';
  }

  @override
  String journeySinceMark(String n) {
    return '$n since your last visit';
  }

  @override
  String get thePath => 'The path';

  @override
  String get youAreHere => 'YOU ARE HERE';

  @override
  String reachedOn(String date) {
    return 'Reached $date';
  }

  @override
  String readSoFar(int n, int of) {
    return '$n of $of read so far';
  }

  @override
  String nRead(int n) {
    return '$n read';
  }

  @override
  String get topLevel => 'Top level';

  @override
  String plusNToday(int n) {
    return '+$n today';
  }

  @override
  String get bySubject => 'By subject';

  @override
  String get pts => 'points';

  @override
  String nStillWithYou(int n) {
    return '$n still with you';
  }

  @override
  String nMoves(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n moves',
      one: '1 move',
    );
    return '$_temp0';
  }

  @override
  String get scoreStartsToday => 'Your score starts with today\'s five.';

  @override
  String get anonymousUsage => 'Usage data';

  @override
  String get anonymousUsageLine =>
      'How the app is used — what gets read, kept and said, and what goes wrong — so the next cards are better ones. Never your name, your email, or anything you write.';

  @override
  String get usageOn => 'Shared, without your name or your words.';

  @override
  String get usageOff => 'Nothing more is measured.';

  @override
  String get consentTitle => 'Help make Astute better?';

  @override
  String get consentLine =>
      'Share how you use the app — never your name, your email or what you write.';

  @override
  String get consentCardLine =>
      'We count how the app is used, with no advertising and never your name.';

  @override
  String get consentNo => 'No, thanks';

  @override
  String get consentYes => 'Yes, share';

  @override
  String consentChangeLater(String profile, String setting) {
    return 'You can change this any time in $profile, under $setting.';
  }

  @override
  String get genresTitle => 'Which parts?';

  @override
  String get genresLine =>
      'Tap a genre to skip it. Hold one and the smaller topics inside open right below.';

  @override
  String get partsOfferLine =>
      'A few days in, you know the cards. Inside each subject, keep the parts you want and leave the rest.';

  @override
  String get partsOfferRow => 'Pick the parts of each subject you like';

  @override
  String get partsOfferChoose => 'Choose the parts';

  @override
  String get partsOfferNotNow => 'Not now';

  @override
  String get insideGenre => 'Inside';

  @override
  String nOfSixOn(int n, int total) {
    return '$n of $total on';
  }

  @override
  String get offInYourMix => 'off in your mix';

  @override
  String continueGenresOn(int on, int total) {
    return 'Continue · $on of $total genres on';
  }

  @override
  String get mixRarely => 'Rarely';

  @override
  String get mixSometimes => 'Sometimes';

  @override
  String get mixOften => 'Often';

  @override
  String get mixALot => 'A lot';

  @override
  String get mixFull => 'Full';

  @override
  String get forYouChip => 'FOR YOU';

  @override
  String get againChip => 'AGAIN';

  @override
  String get magicLine =>
      'Five cards a day chosen for you: from your mix, at your level, and the ones you miss come back. From tomorrow.';

  @override
  String get plusCardHeadline => 'Make all five yours.';

  @override
  String get plusCardLine =>
      'Five cards a day from your mix, at your level. Your journey. Your whole archive.';

  @override
  String get archiveBeforeThisWeek => 'Before this week';

  @override
  String get weekKeptThreeOwn =>
      'Seven days in a row: tomorrow three of the five are yours.';

  @override
  String get weekKeptSundayFourOwn =>
      'Seven days in a row, and tomorrow is Sunday: four of the five are yours.';

  @override
  String get topOfTheWeek => 'Top of the week';

  @override
  String get topOfTheMonth => 'Top of the month';

  @override
  String topIn(String subject) {
    return 'Top in $subject';
  }

  @override
  String get topLineWeek => 'Most liked, saved and said in the last 7 days';

  @override
  String get topLineMonth => 'Most liked, saved and said in the last 30 days';

  @override
  String get topWeek => 'Week';

  @override
  String get topMonth => 'Month';

  @override
  String topReaders(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n readers',
      one: '1 reader',
    );
    return '$_temp0';
  }

  @override
  String get topPicksTitle => 'Astute’s picks';

  @override
  String get topPicksLine => 'Good cards to start with.';

  @override
  String get readMark => 'Read';

  @override
  String get lovedSinceTheStart => 'Loved since the start';

  @override
  String lovedIn(String subject) {
    return 'Loved in $subject';
  }

  @override
  String get lovedLine => 'What readers kept most, and you have not read yet';

  @override
  String get forYouShelf => 'For you';

  @override
  String get forYouLine => 'What your reading puts first';

  @override
  String get cardComing => 'Loading';

  @override
  String get cardNoSignal => 'No connection';

  @override
  String get cardNoSignalLine => 'It appears as soon as you\'re back online.';

  @override
  String get exploreOffline =>
      'You are offline. This is Explore as it was last read.';

  @override
  String get askYourselfCaps => 'ASK YOURSELF';

  @override
  String get themeMyths => 'Myths, busted';

  @override
  String get themeMythsLine =>
      'What almost everyone believes, and why it is wrong';

  @override
  String get themeParadoxes => 'Paradoxes';

  @override
  String get themeParadoxesLine =>
      'Two true things that should not both be true';

  @override
  String get themeNumbers => 'Numbers that surprise';

  @override
  String get themeNumbersLine => 'Where the figure is the twist';

  @override
  String get themePractical => 'Use it today';

  @override
  String get themePracticalLine =>
      'Something to try, or to drop into a conversation, before tonight';

  @override
  String get themeOrigins => 'Where it came from';

  @override
  String get themeOriginsLine => 'The beginnings of things you use every day';

  @override
  String get themeStories => 'True stories';

  @override
  String get themeStoriesLine => 'Things that really happened';

  @override
  String get storyHint => 'Tap to go on · hold to pause';

  @override
  String get storyTapOn => 'Tap to go on';

  @override
  String get storyPrevious => 'Previous';

  @override
  String get storyClose => 'Close the story';

  @override
  String get storySave => 'Save';

  @override
  String get storySaved => 'Saved';

  @override
  String get storyShare => 'Share';

  @override
  String get storyOpenCard => 'Open the card';

  @override
  String get themeDebates => 'Pick a side';

  @override
  String get themeDebatesLine => 'No right answer, only a better argument';

  @override
  String get themeWorkItOut => 'Work it out';

  @override
  String get themeWorkItOutLine => 'Guess the number before the card tells you';

  @override
  String get themeSeen => 'Seen, not read';

  @override
  String get themeSeenLine => 'Cards that draw their point';

  @override
  String get themeSharpest => 'For the sharpest';

  @override
  String get themeSharpestLine => 'The hardest cards there are';

  @override
  String get themePast0 => 'The ancient world';

  @override
  String get themePast1 => 'The 1600s to the 1800s';

  @override
  String get themePast2 => 'The last century';

  @override
  String get themePastLine => 'A different age every time it comes round';

  @override
  String get themePlace0 => 'Asia and the Middle East';

  @override
  String get themePlace1 => 'The Americas';

  @override
  String get themePlace2 => 'Europe';

  @override
  String get themePlaceLine =>
      'A different part of the world every time it comes round';

  @override
  String get themeTrueOrFalse => 'True or false?';

  @override
  String get themeTrueOrFalseLine =>
      'Decide before you flip. Most people get these wrong';

  @override
  String get themeReasoning => 'Just reasoning';

  @override
  String get themeReasoningLine =>
      'No facts to know: only a way to think it through';

  @override
  String get themeIdeas => 'Big ideas';

  @override
  String get themeIdeasLine => 'The theory behind things, one idea at a time';

  @override
  String get themeCurious => 'Just curious';

  @override
  String get themeCuriousLine => 'For the pleasure of knowing why';

  @override
  String get themeMoving => 'Still moving';

  @override
  String get themeMovingLine =>
      'Things that are changing now, and why they matter';

  @override
  String get themeHowItWorks => 'How it really works';

  @override
  String get themeHowItWorksLine =>
      'The mechanism behind something you see every day';

  @override
  String get themePuzzles => 'Work it out';

  @override
  String get themePuzzlesLine =>
      'Puzzles you can solve with a pen and a minute';

  @override
  String weekRecapMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more from your week with Astute+',
      one: '1 more from your week with Astute+',
    );
    return '$_temp0';
  }

  @override
  String get weekReviewTitle => 'Review the week';

  @override
  String get weekReviewLine =>
      'The questions from your cards this week. Answer them again: that\'s how they stay.';

  @override
  String get weekReviewGo => 'Review';

  @override
  String get weekReviewNone =>
      'The cards you read this week come back here, to go over again.';

  @override
  String get plusInTheApp =>
      'Astute+ is in the app: download Astute on iPhone or Android to start your free trial.';

  @override
  String get purchaseComplete => 'Purchase complete.';

  @override
  String get trialStartedTitle => 'Free trial started.';

  @override
  String get successWelcome =>
      'Welcome to Astute+. Today’s five cards are ready.';

  @override
  String successWelcomeNamed(String name) {
    return 'Welcome to Astute+, $name. Today’s five cards are ready.';
  }

  @override
  String get successWelcomeTomorrow =>
      'Welcome to Astute+. Tomorrow’s five are all yours.';

  @override
  String successWelcomeTomorrowNamed(String name) {
    return 'Welcome to Astute+, $name. Tomorrow’s five are all yours.';
  }

  @override
  String get successFiveCards => '5 cards a day';

  @override
  String get successArchive => 'Full archive';

  @override
  String successPlanName(String plan) {
    return 'Astute+ $plan';
  }

  @override
  String successFreeUntil(String date, String price, String suffix) {
    return 'Free until $date, then $price$suffix';
  }

  @override
  String successRenewsLine(String date, String price, String suffix) {
    return 'Renews $date · $price$suffix';
  }

  @override
  String get successReceipt => 'Receipt';

  @override
  String get letsStart => 'Let’s start';

  @override
  String successFootFirstCharge(String date) {
    return 'First charge $date · cancel any time';
  }

  @override
  String successFootRenews(String date) {
    return 'Renews $date · cancel any time';
  }

  @override
  String get tryToday => 'TRY TODAY';

  @override
  String minutesShort(int n) {
    return '$n MIN';
  }

  @override
  String get sideOr => 'or';

  @override
  String get nextStep => 'Next step';

  @override
  String get showAllSteps => 'Show all';

  @override
  String get revealSeePicture => 'See the picture';

  @override
  String get revealPlayScene => 'Play with it';

  @override
  String get revealBackToAnswer => 'Back to the answer';

  @override
  String get revealShowWorking => 'Show the working';

  @override
  String get sceneLockIn => 'Lock it in';

  @override
  String get placeItDrag => 'Drag along the ruler.';

  @override
  String get placeItHappy => 'Happy with that?';

  @override
  String get placeItEstimate => 'Your estimate';

  @override
  String get placeItNotSet => 'not set';

  @override
  String get placeItLock => 'Lock in my estimate';

  @override
  String get sceneYou => 'YOU';

  @override
  String get sceneTruth => 'TRUTH';

  @override
  String get sceneTryAgain => 'Try again';

  @override
  String get sceneDrawHint => 'Draw your guess with your finger';

  @override
  String get sceneHoldHint => 'Press and hold';

  @override
  String get sceneSwipeHint => 'Swipe or tap';

  @override
  String get sceneCluesHint => 'Pick one now, or turn the next clue';

  @override
  String get sceneNextClue => 'Next clue';

  @override
  String get sceneTranslateHint => 'Tap a marked phrase';

  @override
  String get sceneTrickHint => 'Tap the part that misleads';

  @override
  String get sceneWhyHint => 'Keep tapping, down to the root';

  @override
  String get sceneTapToPick => 'Tap your pick';

  @override
  String get sceneShowMe => 'Show me';

  @override
  String get sceneYourGuess => 'Your guess';

  @override
  String sceneNOfM(int n, int m) {
    return '$n of $m';
  }

  @override
  String get reportProblem => 'Report a problem';

  @override
  String get reportedThanks => 'Reported. Thank you.';

  @override
  String get reportTitle => 'What\'s wrong with this card?';

  @override
  String get reportLead =>
      'We check every report against the sources and fix the card.';

  @override
  String get reportFact => 'A fact is wrong';

  @override
  String get reportAnswer => 'The answer marked right is wrong';

  @override
  String get reportSource => 'The source doesn\'t back it up';

  @override
  String get reportUnclear => 'It\'s confusing';

  @override
  String get reportTypo => 'A typo or a broken line';

  @override
  String get reportOther => 'Something else';

  @override
  String get reportNoteHint => 'Anything that helps us check it (optional)';

  @override
  String get reportSend => 'Send';

  @override
  String get reportSentToast => 'Thanks. We\'ll check it.';

  @override
  String get journeyPointsOff => 'points off';

  @override
  String journeyOffNotYet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more answers with how sure, and it is measured.',
      one: 'One more answer with how sure, and it is measured.',
    );
    return '$_temp0';
  }

  @override
  String get journeyYourScore => 'Your score';

  @override
  String journeyPointsUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'points',
      one: 'point',
    );
    return '$_temp0';
  }

  @override
  String journeyGainedIn(String n) {
    return '+$n in 4 weeks';
  }

  @override
  String journeyWeekSoFar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'This week so far, you earned $n points.',
      one: 'This week so far, you earned 1 point.',
    );
    return '$_temp0';
  }

  @override
  String journeyWeekOf(int n, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'In the week of $date, you earned $n points.',
      one: 'In the week of $date, you earned 1 point.',
    );
    return '$_temp0';
  }

  @override
  String journeyCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cards',
      one: '1 card',
    );
    return '$_temp0';
  }

  @override
  String journeyScoreCaption(String date) {
    return 'Your score at the end of each week since $date. Tap a point to see that week.';
  }

  @override
  String journeyLevelOf(int n, int of) {
    return 'Level $n of $of';
  }

  @override
  String journeyStepFrom(String what, String rung) {
    return '$what\nfrom $rung';
  }

  @override
  String journeyToGoCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cards',
      one: '1 card',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n answers',
      one: '1 answer',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoSure(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n answers with how sure',
      one: '1 answer with how sure',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoHeld(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cards held',
      one: '1 card held',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoPoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n points',
      one: '1 point',
    );
    return '$_temp0';
  }

  @override
  String get journeyWorth => 'Worth';

  @override
  String journeyBooks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n books',
      one: '1 book',
    );
    return '$_temp0';
  }

  @override
  String journeyOrDocumentaries(int h) {
    return 'or $h h of documentaries';
  }

  @override
  String journeyToFirstBook(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n to the first book',
      one: '1 to the first book',
    );
    return '$_temp0';
  }

  @override
  String get journeyInARow => 'In a row';

  @override
  String journeyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String journeyBestActive(int best, int active, int days) {
    return 'Best $best · $active of $days';
  }

  @override
  String journeySubjectsOf(int n, int of) {
    return '$n of $of';
  }

  @override
  String journeySubjectsDashed(String month) {
    return 'subjects · dashed: $month';
  }

  @override
  String get journeySubjects => 'subjects';

  @override
  String get journeyHowHard => 'How hard';

  @override
  String get journeyOfThree => 'of 3';

  @override
  String get journeyHardNow => 'The cards you open.';

  @override
  String journeyHardThen(String v, String month) {
    return 'The cards you open. $v in $month';
  }

  @override
  String get journeyReadingTime => 'Reading time';

  @override
  String journeyHoursMinutes(int h, String m) {
    return '$h h $m';
  }

  @override
  String journeyMinutes(int m) {
    return '$m min';
  }

  @override
  String journeyMinAWeek(int now, int was) {
    return '$now min a week, from $was min';
  }

  @override
  String journeyMinThisWeek(int m) {
    return '$m min this week';
  }

  @override
  String journeyPointsOffFrom(int was) {
    return 'points off, from $was';
  }

  @override
  String journeyRungOrLess(String rung, int n) {
    return '$rung · $n or less';
  }

  @override
  String get journeyRightWhenSure => 'Right when sure';

  @override
  String journeyFromIn(String v, String month) {
    return 'From $v in $month';
  }

  @override
  String get journeyMovesTitle => 'Moves you can spot';

  @override
  String get journeySureEmpty => 'Shows once you answer 80% sure or more.';

  @override
  String get journeyMovesEmpty => 'Shows once you spot a move on two cards.';

  @override
  String get journeyMissedEmpty =>
      'Six answers in a second subject, and it is measured.';

  @override
  String get journeyFillsAsYouRead => 'Fills in as you read.';

  @override
  String journeyOfN(int n) {
    return 'of $n';
  }

  @override
  String journeyNewest(String name) {
    return 'Newest: $name';
  }

  @override
  String journeyStillWithYou(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'cards still with you',
      one: 'card still with you',
    );
    return '$_temp0';
  }

  @override
  String journeyRecallDays(int right, int of, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: 'a day',
    );
    return '$right of $of after $_temp0';
  }

  @override
  String journeyRecallWeeks(int right, int of, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks weeks',
      one: 'a week',
    );
    return '$right of $of after $_temp0';
  }

  @override
  String journeyActiveDays(int active, int days) {
    return '$active of $days days';
  }

  @override
  String get journeyMostlyMorning => 'Mostly mornings';

  @override
  String get journeyMostlyAfternoon => 'Mostly afternoons';

  @override
  String get journeyMostlyEvening => 'Mostly evenings';

  @override
  String get journeyMostlyNight => 'Mostly at night';

  @override
  String get journeyInTime => 'In time';

  @override
  String journeyYears(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return '$nString years';
  }

  @override
  String journeyFromEra(String era) {
    return 'from $era to this year';
  }

  @override
  String get journeyEraAncient => 'the ancient world';

  @override
  String get journeyEraMedieval => 'the Middle Ages';

  @override
  String get journeyEraEarlyModern => 'the 1500s';

  @override
  String get journeyEraNineteenth => 'the 1800s';

  @override
  String get journeyEraTwentieth => 'the 1900s';

  @override
  String get journeyEraRecent => '2000';

  @override
  String get journeyInPlace => 'In place';

  @override
  String journeyRegions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n regions',
      one: '1 region',
    );
    return '$_temp0';
  }

  @override
  String journeyPlacesAndSpace(String list) {
    return '$list, and space';
  }

  @override
  String get journeyRegionAmericas => 'the Americas';

  @override
  String get journeyRegionEurope => 'Europe';

  @override
  String get journeyRegionAsia => 'Asia';

  @override
  String get journeyRegionOceania => 'Oceania';

  @override
  String get journeyRegionAfrica => 'Africa';

  @override
  String get journeyRegionMiddleEast => 'the Middle East';

  @override
  String get journeyTopics => 'Topics';

  @override
  String journeyMet(int n) {
    return '$n met';
  }

  @override
  String journeyTopicsMost(int n, String subject) {
    return '$n of them in $subject';
  }

  @override
  String get journeyWords => 'Words';

  @override
  String journeyNew(int n) {
    return '$n new';
  }

  @override
  String get anotherOne => 'Another';

  @override
  String answerIs(String said) {
    return 'Answer: $said';
  }

  @override
  String get answeredAlready => 'Answered already';

  @override
  String get anyCard => 'Any subject, any shelf, one card';

  @override
  String betN(int n) {
    return 'Bet $n';
  }

  @override
  String get betWord => 'Bet';

  @override
  String get biggerLabel => 'Bigger';

  @override
  String get biggerYouGotIt => 'Bigger · you got it';

  @override
  String cameBackAfterDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'After $n days',
      one: 'After a day',
    );
    return '$_temp0';
  }

  @override
  String get cameBackAfterWeek => 'After a week';

  @override
  String cameBackAfterWeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'After $n weeks',
      one: 'After a week',
    );
    return '$_temp0';
  }

  @override
  String get check => 'Check';

  @override
  String closerDone(String said, int right, int steps) {
    return 'It is $said. You got $right of $steps.';
  }

  @override
  String closerNoLess(String v) {
    return 'No: it is less than $v.';
  }

  @override
  String closerNoMore(String v) {
    return 'No: it is more than $v.';
  }

  @override
  String get closerStart => 'Three steps to close in on it.';

  @override
  String closerYesLess(String v) {
    return 'Right: it is less than $v.';
  }

  @override
  String closerYesMore(String v) {
    return 'Right: it is more than $v.';
  }

  @override
  String get didYouKnow => 'Did you know?';

  @override
  String get didYouKnowLine => 'Turn it over, then: new to you, or knew it?';

  @override
  String get dragToSet => 'Drag to set';

  @override
  String get dykAgain => 'Again';

  @override
  String dykKnew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n you knew',
      one: '1 you knew',
      zero: 'None you knew',
    );
    return '$_temp0';
  }

  @override
  String dykNew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n new to you',
      one: '1 new to you',
      zero: 'Nothing new today',
    );
    return '$_temp0';
  }

  @override
  String get eraShortAncient => 'Antiquity';

  @override
  String get eraShortEarlyModern => '1500–1800';

  @override
  String get eraShortMedieval => 'Middle Ages';

  @override
  String get eraShortNineteenth => '1800s';

  @override
  String get eraShortRecent => '2000s';

  @override
  String get eraShortTwentieth => '1900s';

  @override
  String get fewCards => 'In a few cards';

  @override
  String get fewCardsLine => 'When one card isn\'t enough to explain it';

  @override
  String get firstLabel => 'First';

  @override
  String get forYouNow => 'For you, right now';

  @override
  String get hardBadge => 'Hard';

  @override
  String hidesIn(String where) {
    return 'In $where';
  }

  @override
  String get howSure => 'How sure am I, and why?';

  @override
  String inRange(int pts, String said) {
    return 'In range: +$pts points. It is $said.';
  }

  @override
  String inYourMoves(int n) {
    return 'In your moves · $n×';
  }

  @override
  String itIs(String said) {
    return 'It is $said.';
  }

  @override
  String get knewIt => 'Knew it';

  @override
  String get less => 'Less';

  @override
  String get lookFirst => 'Look at the chart before you believe the headline.';

  @override
  String minutesLabel(int n) {
    return '$n min';
  }

  @override
  String missedRange(String said) {
    return 'Missed: it is $said.';
  }

  @override
  String get modeBigger => 'Which is bigger?';

  @override
  String get modeCloser => 'Closer, closer';

  @override
  String get modePick => 'Pick one';

  @override
  String get modeRange => 'Bet a range';

  @override
  String get modeSlide => 'Move it';

  @override
  String get modeStake => 'Place your bet';

  @override
  String get monthShelfLine =>
      'A new subject every month, the same for everyone';

  @override
  String moodMeta(int cards, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: '$cards cards',
      one: '1 card',
    );
    return '$_temp0 · $minutes min';
  }

  @override
  String get moodTime => 'Time you have';

  @override
  String get moodTitle => 'Your mood, your minutes';

  @override
  String get moodTone => 'Tone';

  @override
  String get more => 'More';

  @override
  String moreOrLess(String v) {
    return 'More or less than $v?';
  }

  @override
  String get moveComparedToWhat => 'A lot, or a little?';

  @override
  String get moveComparedToWhatLine =>
      '“Up 30%” means nothing until you know: compared to what?';

  @override
  String get askingTitle => 'A question from every subject';

  @override
  String askingIn(String subject) {
    return 'Questions in $subject';
  }

  @override
  String get askingLine => 'The same for everyone. Answer first, then see why';

  @override
  String get moveSampling => 'Who\'s missing from the data?';

  @override
  String get moveSamplingLine =>
      'Every statistic counts some people and misses others. Who was left out can flip the answer';

  @override
  String nOfM(int at, int of) {
    return '$at of $of';
  }

  @override
  String get newMove => 'New to you';

  @override
  String get newToMe => 'New to me';

  @override
  String get notEnoughPoints => 'Not enough points';

  @override
  String get notSureLine => 'One card from anywhere in Astute';

  @override
  String get notSureTitle => 'Not sure where to start?';

  @override
  String get openWord => 'Open';

  @override
  String get pickOneFirst => 'Pick one first';

  @override
  String rangeWidth(int w, int pts) {
    return '±$w · $pts pts';
  }

  @override
  String get rightLastTime => 'Right last time';

  @override
  String get sayFalse => 'False';

  @override
  String get sayTrue => 'True';

  @override
  String get seriesAnchors => 'First impressions';

  @override
  String get seriesGrowth => 'Numbers that run away';

  @override
  String seriesMeta(int n, int m) {
    return '$n cards · about $m min';
  }

  @override
  String get seriesOdds => 'Odds that lie';

  @override
  String get seriesRetold => 'History, retold';

  @override
  String seriesStrand(String name) {
    return '$name, in a few cards';
  }

  @override
  String get seriesStudies => 'Why studies mislead';

  @override
  String showAllN(int n) {
    return 'Show all $n';
  }

  @override
  String get showFewer => 'Show fewer';

  @override
  String get sixtyAgain => 'Play again';

  @override
  String sixtyIn(int s) {
    return 'in $s seconds';
  }

  @override
  String get sixtyLine => 'Eight true or false. Go with your gut';

  @override
  String get sixtyPerfect => 'All eight right.';

  @override
  String sixtyScore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n right so far',
      one: '1 right so far',
      zero: 'None right yet',
    );
    return '$_temp0';
  }

  @override
  String get sixtySecondsFor => 'seconds for eight\ntrue or false';

  @override
  String sixtySecondsLeft(int s) {
    return '$s s';
  }

  @override
  String get sixtyStart => 'Start';

  @override
  String get sixtyTimeUp => 'before the time ran out';

  @override
  String get sixtyTitle => 'Sixty seconds';

  @override
  String slideOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'You were $n points off.',
      one: 'You were 1 point off.',
      zero: 'Spot on.',
    );
    return '$_temp0';
  }

  @override
  String get stakeLabel => 'Stake';

  @override
  String stepOf(int at, int of) {
    return 'Step $at of $of';
  }

  @override
  String get surpriseMe => 'Surprise me';

  @override
  String get tapIfBigger => 'Tap if bigger';

  @override
  String get tapToTurn => 'Tap to turn it over';

  @override
  String get tfRight => 'Right. Open it for why.';

  @override
  String tfWrong(String side) {
    return 'It\'s $side. Open it for why.';
  }

  @override
  String theAnswer(String said) {
    return 'The answer: $said.';
  }

  @override
  String leanHint(String or) {
    return 'Slide the “$or” to where you stand';
  }

  @override
  String leanHow(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      '1': 'a little',
      '2': 'on balance',
      '3': 'firmly',
      'other': 'all the way',
    });
    return '$_temp0';
  }

  @override
  String leanSays(String side, String how) {
    return '$side, $how';
  }

  @override
  String leanTook(String side) {
    return 'You took $side';
  }

  @override
  String leanVerdict(String says) {
    return '$says. Open it for the other side.';
  }

  @override
  String get spotTitle => 'Spot the false one';

  @override
  String get spotLine => 'Four claims. Three are true, one is false.';

  @override
  String get spotPrompt => 'Tap the one you think is false';

  @override
  String get spotConfirm => 'That\'s the false one';

  @override
  String get spotFound => 'Found it. The other three are true.';

  @override
  String get spotMissed =>
      'Not that one: it\'s true. The false one is struck out.';

  @override
  String get spotWhy => 'Tap any of them to read why';

  @override
  String get spotYours => 'Your pick';

  @override
  String get todayLabel => 'Today';

  @override
  String get toneCurious => 'Curious';

  @override
  String get toneLight => 'Light';

  @override
  String get toneSerious => 'Serious';

  @override
  String get toneTough => 'Tough';

  @override
  String get unmaskBack => 'Show it as published';

  @override
  String get unmaskFlipped => 'Turn it the right way up';

  @override
  String get unmaskLine => 'Same numbers, a different picture';

  @override
  String get unmaskStretched => 'Use a fair scale';

  @override
  String get unmaskTitle => 'Unmask the chart';

  @override
  String get unmaskTotals => 'Make the comparison fair';

  @override
  String get unmaskTruncated => 'Start the axis at zero';

  @override
  String get unmaskWindow => 'Show the whole series';

  @override
  String get unmaskMisleadTitle => 'Charts that mislead';

  @override
  String get unmaskMisleadLine =>
      'The numbers are true. The trick is in the drawing.';

  @override
  String get unmaskAsk => 'This chart misleads. Can you see how?';

  @override
  String get unmaskShowTrick => 'Show the trick';

  @override
  String get unmaskHideTrick => 'Hide the trick';

  @override
  String get unmaskOriginal => 'Original';

  @override
  String get unmaskCorrected => 'Corrected';

  @override
  String unmaskTrickTruncated(String from) {
    return 'The axis starts at $from, not at zero.';
  }

  @override
  String unmaskTrickZoomed(String low, String high) {
    return 'The axis only runs from $low to $high, so a small change looks huge.';
  }

  @override
  String unmaskTrickWide(String low, String high) {
    return 'The axis runs from $low to $high, so a real change looks flat.';
  }

  @override
  String unmaskTrickWindow(String shown, String all) {
    return 'It shows only $shown, but the data cover $all.';
  }

  @override
  String get unmaskTrickTotals => 'It compares raw totals, not a fair measure.';

  @override
  String get unmaskTrickFlippedRise =>
      'The axis is upside down, so a rise looks like a fall.';

  @override
  String get unmaskTrickFlippedFall =>
      'The axis is upside down, so a fall looks like a rise.';

  @override
  String get whatIfTrue => 'What if it\'s true?';

  @override
  String get whatIfTrueLine => 'Cards that keep working after you close them';

  @override
  String get whatYouBelieve => 'What you believe';

  @override
  String get wrongLastTime => 'Wrong last time';

  @override
  String youLose(int n) {
    return 'You lose $n.';
  }

  @override
  String youWin(int n) {
    return 'You win $n.';
  }

  @override
  String get yourPick => 'Your pick';

  @override
  String placeNearYou(String place) {
    return 'Near you · $place';
  }

  @override
  String placeYourRegion(String place) {
    return 'Your region · $place';
  }

  @override
  String placeYourCountry(String place) {
    return 'Your country · $place';
  }

  @override
  String get sundayOneMore => 'Sunday: one more chosen for you';

  @override
  String get whereYouLive => 'Where you live';

  @override
  String get whereYouLiveLine =>
      'Your city first, then your region, then your country';

  @override
  String get whereYouLiveAsk =>
      'Cards about your city, your region and your country: one a day at most, and this shelf. Only your city is kept, never where you are exactly.';

  @override
  String get whereYouLiveSwitchOn => 'Switch it on';

  @override
  String get gateUpdateTitle => 'Update Astute';

  @override
  String gateUpdateLine(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'The new one is waiting in the App Store',
      'google': 'The new one is waiting on Google Play',
      'other': 'The new one is waiting in your app store',
    });
    return 'This version can’t carry on. $_temp0, with your cards and your streak just as you left them.';
  }

  @override
  String get gateUpdateButton => 'Update';

  @override
  String get gateSoftTitle => 'A new version of Astute is ready';

  @override
  String gateSoftLine(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'It’s waiting in the App Store.',
      'google': 'It’s waiting on Google Play.',
      'other': 'It’s waiting in your app store.',
    });
    return '$_temp0 Updating takes a moment, and your cards and your streak stay just as they are.';
  }

  @override
  String get gateSoftLater => 'Later';

  @override
  String get gatePauseTitle => 'Astute is taking a short break';

  @override
  String get gatePauseLine =>
      'We’re putting something right behind the scenes. Everything you’ve done is safe. Try again in a little while.';

  @override
  String get gatePauseTrying => 'Trying again…';

  @override
  String get gatePauseStill => 'Still on a break. Try again in a few minutes.';

  @override
  String purposeReadOrDoCount(int toDo, int toRead) {
    return '$toDo to do, $toRead to read';
  }

  @override
  String purposeShelfCount(int toDo, int toRead) {
    return '$toDo to do · $toRead to read';
  }

  @override
  String get purposeFilterToRead => 'To read';

  @override
  String get purposeFilterToDo => 'To do';

  @override
  String purposeVerb(String verb) {
    String _temp0 = intl.Intl.selectLogic(verb, {
      'trueFalse': 'True or false',
      'pick': 'Pick one',
      'typeNumber': 'Type a number',
      'bet': 'Bet the number',
      'side': 'Pick a side',
      'youFirst': 'You first',
      'moveIt': 'Move it and watch',
      'whatNext': 'What happens next?',
      'spotTrick': 'Spot the trick',
      'drawIt': 'Draw it',
      'sortThem': 'Sort them',
      'putInOrder': 'Put them in order',
      'holdIt': 'Hold it',
      'growSample': 'Grow a sample',
      'askWhy': 'Ask why',
      'sayPlainly': 'Say it plainly',
      'pairUp': 'Pair them up',
      'followClues': 'Follow the clues',
      'look': 'Just look',
      'listen': 'Listen',
      'other': '$verb',
    });
    return '$_temp0';
  }

  @override
  String purposeVerbRead(int n) {
    return 'Read · $n min';
  }

  @override
  String get purposeCommitNote =>
      'Answer here, then open the card to see if you were right. A guess you commit to stays with you longer.';

  @override
  String get purposeCommitTitle => 'Answer first';

  @override
  String get purposeCommitLine => 'Say what you think, then open the card';

  @override
  String get purposeInYourHeadLine => 'A number to reach in your head';

  @override
  String get purposeInYourHead => 'In your head';

  @override
  String get purposeMoveKicker => 'A move';

  @override
  String purposeMoveNew(int points) {
    return 'New · +$points when you have it down';
  }

  @override
  String purposeMoveName(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'Base rates',
      'survivorship': 'Survivorship',
      'regression': 'Regression to the mean',
      'confirmation': 'Confirmation',
      'anchoring': 'Anchoring',
      'sampling': 'Sampling',
      'confounding': 'Confounding',
      'counterfactual': 'Compared to what',
      'multipleComparisons': 'Multiple looks',
      'availability': 'Availability',
      'sunkCost': 'Sunk cost',
      'conjunction': 'Conjunction',
      'conditional': 'Conditional odds',
      'independence': 'Independence',
      'coincidence': 'Coincidence',
      'exponential': 'Exponential growth',
      'reflection': 'The quick answer',
      'simpson': 'Aggregates',
      'estimation': 'Estimation',
      'computation': 'Working it out',
      'other': '$move',
    });
    return '$_temp0';
  }

  @override
  String purposeMoveLine(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'How accurate a test is, is not how likely you are',
      'survivorship': 'The data you have is the data that survived',
      'regression': 'Extremes drift back on their own',
      'confirmation': 'Looking for a yes is not a test',
      'anchoring': 'The first number said moves every number after',
      'sampling': 'Who ended up in the sample decides what it can say',
      'confounding': 'Something else may be causing both',
      'counterfactual': 'A change means nothing without a control',
      'multipleComparisons': 'Test enough things and one will pass',
      'availability': 'Easy to picture is not the same as common',
      'sunkCost': 'Spent is spent; only what is left can be decided',
      'conjunction': 'Detail makes a story likelier and less probable',
      'conditional': 'What you were told changes the odds',
      'independence': 'Chance has no memory',
      'coincidence': 'Rare things are common when there are many tries',
      'exponential': 'Nobody has intuition for doubling',
      'reflection': 'The answer that arrives first is the one to check',
      'simpson': 'A whole can lean the way no part of it does',
      'estimation': 'Break the unanswerable into things you can guess',
      'computation': 'A problem you can actually finish',
      'other': '$move',
    });
    return '$_temp0';
  }

  @override
  String purposeMoveAsk(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'How common was it to begin with?',
      'survivorship': 'What never made it into the data?',
      'regression': 'Is it just an extreme drifting back?',
      'confirmation': 'What would prove me wrong?',
      'anchoring': 'Which number came first?',
      'sampling': 'Who got counted?',
      'confounding': 'What else could cause both?',
      'counterfactual': 'Compared to what?',
      'multipleComparisons': 'How many things were tried?',
      'availability': 'Is it common, or just easy to picture?',
      'sunkCost': 'What is left to decide from here?',
      'conjunction': 'Does each detail make it less likely?',
      'conditional': 'What does knowing that change?',
      'independence': 'Does the last result change the next?',
      'coincidence': 'How many chances were there?',
      'exponential': 'What happens when it doubles again?',
      'reflection': 'Is the first answer the right one?',
      'simpson': 'Does every part lean the same way?',
      'estimation': 'What can I guess on the way there?',
      'computation': 'Can I work it out step by step?',
      'other': '$move',
    });
    return '$_temp0';
  }

  @override
  String get purposeStepAbove => 'A step above';

  @override
  String get purposeStepAboveLine => 'Harder than what you usually read';

  @override
  String purposeThinTitle(String subject) {
    return 'Thin for you: $subject';
  }

  @override
  String purposeThinLine(int percent, String subject) {
    return '$percent% of the $subject shelf read, your least';
  }

  @override
  String get purposeOtherSide => 'The other side';

  @override
  String get purposeOtherSideLine =>
      'You took a side. Here is the best case against it';

  @override
  String purposeYouSaid(String side) {
    return 'You said $side';
  }

  @override
  String purposeCaseFor(String side) {
    return 'The case for “$side”';
  }

  @override
  String get purposeMechanism => 'The mechanism';

  @override
  String purposeMovingUpdated(String date) {
    return 'Updated $date';
  }

  @override
  String get purposeMovingYears => 'Could change in a few years';

  @override
  String get purposeMovingMonths => 'Could change this year';

  @override
  String get purposeWhy => 'Ah, so that\'s why';

  @override
  String get purposeWhyLine => 'One mechanism, explained until it clicks';

  @override
  String purposeWhyBand(int n) {
    return 'The why · $n min';
  }

  @override
  String get purposeMe => 'That\'s me';

  @override
  String get purposeMeLine => 'Things you do without noticing';

  @override
  String get purposeMeFooter => 'Mark the cards that sound like you.';

  @override
  String purposeMeMarked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cards marked “That\'s me”.',
      one: 'One card marked “That\'s me”.',
    );
    return '$_temp0';
  }

  @override
  String get purposeAboutYou => 'News to me, and about me';

  @override
  String get purposeAboutYouLine => 'Your body, your health, your odds';

  @override
  String get purposeHeadline => 'In a headline';

  @override
  String get purposeHeadlineLine =>
      'Studies and claims that sound better than they are';

  @override
  String get purposeTheClaim => 'The claim';

  @override
  String get purposeNumber => 'In a number';

  @override
  String get purposeNumberLine =>
      'Odds and percentages that need a second look';

  @override
  String get purposeOutOfWhat => 'Out of what?';

  @override
  String get purposeOffer => 'In an offer';

  @override
  String get purposeOfferLine => 'Prices, deals and who really pays';

  @override
  String get purposeArgument => 'In an argument';

  @override
  String get purposeArgumentLine => 'Where the reasoning slips';

  @override
  String purposeKeepHeading(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'One question that catches most of these',
      '2': 'Two questions that catch most of these',
      '3': 'Three questions that catch most of these',
      '4': 'Four questions that catch most of these',
      '5': 'Five questions that catch most of these',
      'other': '$n questions that catch most of these',
    });
    return '$_temp0';
  }

  @override
  String purposeLifeAbout(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'money': 'Money',
      'work': 'Work and time',
      'clock': 'Time',
      'body': 'Your body',
      'relationships': 'Relationships',
      'belief': 'What you believe',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String purposeLifeQuestion(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'money': 'Am I paying for what I actually use?',
      'work': 'What would make tomorrow easier to start?',
      'clock': 'Where does my time actually go?',
      'body': 'Is what I know about my body still true?',
      'relationships': 'What do the people close to me actually need?',
      'belief': 'How sure am I, and why?',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String purposeLifeChip(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'money': 'Money',
      'work': 'Work',
      'clock': 'Time',
      'body': 'Body',
      'relationships': 'Relationships',
      'belief': 'What I believe',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String get purposeLifeAsk => 'What do you want better questions about?';

  @override
  String get purposeLifeFooter =>
      'Pick any, and the cards that ask about it come up here.';

  @override
  String get purposeSpotTrick => 'Spot the trick';

  @override
  String get purposeSpotTrickLine => 'Which question would catch it?';

  @override
  String get purposePlayed => 'What you played today';

  @override
  String get purposePlayedOff => 'points off, on average';

  @override
  String get purposePlayedTricks => 'tricks spotted';

  @override
  String get purposePlayedAnswered => 'answered on a shelf';

  @override
  String get purposePlayedFooter =>
      'Answers given on a shelf count in Your journey, like the ones from Today.';

  @override
  String purposeOf(int n, int of) {
    return '$n of $of';
  }

  @override
  String purposeSetRead(int n, int of) {
    return '$n of $of read';
  }

  @override
  String purposeSetDone(int n) {
    return 'All $n read. New ones join the set when the shelf comes round again.';
  }

  @override
  String get purposeComplete => 'Complete';

  @override
  String get purposeStampsFooter => 'Each card you read adds its stamp.';

  @override
  String get purposeSets => 'Your sets';

  @override
  String get purposeSetsLine =>
      'Reading counts. You don\'t have to answer to fill a set.';

  @override
  String get purposeTomorrow => 'Tomorrow on the shelves';

  @override
  String get purposeTomorrowLine =>
      'The shelves change every day. These come next';

  @override
  String get purposeEnd => 'That\'s the bottom of Explore';

  @override
  String get purposeEndLine => 'See you tomorrow';

  @override
  String get betsRangeTitle => 'Bet a range';

  @override
  String get betsRangeLine =>
      'The narrower you go, the more it pays, if you\'re right';

  @override
  String betsRangeWidth(int w, int pts) {
    return '±$w · $pts pts';
  }

  @override
  String get betsBet => 'Bet';

  @override
  String betsInRange(int pts, String said) {
    return 'In range: +$pts points. It is $said.';
  }

  @override
  String betsMissedRange(String said) {
    return 'Missed: it is $said.';
  }

  @override
  String get betsYourGuess => 'Your guess';

  @override
  String get betsAnsweredAlready => 'Answered already';

  @override
  String get betsOpenCard => 'Open the card';

  @override
  String betsWalletSays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n points left today',
      one: '1 point left today',
    );
    return '$_temp0';
  }

  @override
  String get betsSlipTitle => 'Your bet slip';

  @override
  String betsSlipToday(String points) {
    return '$points today';
  }

  @override
  String get betsSlipEmpty => 'No bets yet. Each one you place lands here.';

  @override
  String get betsSlipTipTwice =>
      'Go narrow when you\'re sure: it pays twice as much.';

  @override
  String get betsSlipTipThrice =>
      'Go narrow when you\'re sure: it pays three times as much.';

  @override
  String betsSlipTipTimes(int times) {
    String _temp0 = intl.Intl.pluralLogic(
      times,
      locale: localeName,
      other: 'Go narrow when you\'re sure: it pays $times times as much.',
    );
    return '$_temp0';
  }

  @override
  String betsSlipNarrow(int right, int n) {
    return 'Narrow bets right: $right of $n.';
  }

  @override
  String betsSlipSure(int right, int n, int pct) {
    return 'Right on $right of $n, at $pct% sure on average.';
  }

  @override
  String get betsRight => 'Right';

  @override
  String get betsWrong => 'Wrong';

  @override
  String betsOneIn(String n) {
    return '1 in $n';
  }

  @override
  String get betsOneInLabel => '1 in';

  @override
  String betsScore(int right, int steps) {
    return '$right of $steps';
  }

  @override
  String betsScoreSentence(int right, int steps) {
    return 'You got $right of $steps.';
  }

  @override
  String get betsStakeTitle => 'Place your bet';

  @override
  String betsStakeLine(int points) {
    return '$points points a day. Win and you double your stake';
  }

  @override
  String get betsStakeLabel => 'Stake';

  @override
  String betsBetN(int n) {
    return 'Bet $n';
  }

  @override
  String get betsPickFirst => 'Pick one first';

  @override
  String get betsNotEnough => 'Not enough points';

  @override
  String betsWin(int n) {
    return 'You win $n.';
  }

  @override
  String betsLose(int n) {
    return 'You lose $n.';
  }

  @override
  String betsYouWereSure(int pct) {
    return 'You were $pct% sure.';
  }

  @override
  String get betsFriendTitle => 'Bet a friend';

  @override
  String get betsFriendLine =>
      'Send them a question, then compare your guesses';

  @override
  String get betsFriendNote =>
      'Your guess stays on your phone. The card goes with its answer, so ask for theirs first.';

  @override
  String betsFriendNoteSaid(String said) {
    return 'You said $said. The card goes with its answer, so ask for their guess first.';
  }

  @override
  String get betsFriendSend => 'Send to a friend';

  @override
  String get betsFriendCopy => 'Copy the question';

  @override
  String get betsFriendCopied => 'Question copied';

  @override
  String get betsFriendAsk => 'What do you say?';

  @override
  String get betsNumberTitle => 'Your number';

  @override
  String get betsNumberLine => 'Set it, lock it, see how far off you were';

  @override
  String get betsLock => 'Lock';

  @override
  String get betsSpotOn => 'Spot on.';

  @override
  String betsCloseEnough(String by) {
    return 'Close enough: off by $by.';
  }

  @override
  String betsOffBy(String by) {
    return 'Off by $by.';
  }

  @override
  String get betsYou => 'you';

  @override
  String get betsAnswer => 'answer';

  @override
  String get betsBiggerTitle => 'Which is bigger?';

  @override
  String get betsBiggerLine =>
      'Two figures you can work out. Tap the bigger one';

  @override
  String get betsTapIfBigger => 'Tap if bigger';

  @override
  String get betsBiggerGotIt => 'Bigger · you got it';

  @override
  String get betsBigger => 'Bigger';

  @override
  String get betsYourPick => 'Your pick';

  @override
  String get betsOr => 'or';

  @override
  String get betsBiggerFoot =>
      'Each figure is a card\'s answer. Once you pick, tap one to open its card.';

  @override
  String betsBiggerScore(int right, int n) {
    return 'Right on $right of $n.';
  }

  @override
  String get betsCloserTitle => 'Closer, closer';

  @override
  String betsCloserLine(String steps) {
    String _temp0 = intl.Intl.selectLogic(steps, {
      '2': 'Two steps of more or less to close in on the number',
      '3': 'Three steps of more or less to close in on the number',
      '4': 'Four steps of more or less to close in on the number',
      '5': 'Five steps of more or less to close in on the number',
      'other': '$steps steps of more or less to close in on the number',
    });
    return '$_temp0';
  }

  @override
  String betsCloserStart(String steps) {
    String _temp0 = intl.Intl.selectLogic(steps, {
      '2': 'Two steps to close in on it.',
      '3': 'Three steps to close in on it.',
      '4': 'Four steps to close in on it.',
      '5': 'Five steps to close in on it.',
      'other': '$steps steps to close in on it.',
    });
    return '$_temp0';
  }

  @override
  String betsMoreOrLess(String v) {
    return 'More or less than $v?';
  }

  @override
  String betsStepOf(int at, int of) {
    return 'Step $at of $of';
  }

  @override
  String get betsMore => 'More';

  @override
  String get betsLess => 'Less';

  @override
  String betsCloserYesMore(String v) {
    return 'Right: it is more than $v.';
  }

  @override
  String betsCloserYesLess(String v) {
    return 'Right: it is less than $v.';
  }

  @override
  String betsCloserNoMore(String v) {
    return 'Wrong: it is more than $v.';
  }

  @override
  String betsCloserNoLess(String v) {
    return 'Wrong: it is less than $v.';
  }

  @override
  String betsCloserExact(String said) {
    return 'It is exactly $said.';
  }

  @override
  String betsCloserDone(String said, int right, int steps) {
    return 'It is $said. You got $right of $steps.';
  }

  @override
  String get betsMagnitudeTitle => 'Orders of magnitude';

  @override
  String get betsMagnitudeLine => 'Ten, a thousand or a million? Pick the size';

  @override
  String get betsMagnitudeRight => 'Right order of magnitude.';

  @override
  String betsMagnitudeOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Off by $n orders of magnitude.',
      one: 'Off by 1 order of magnitude.',
    );
    return '$_temp0';
  }

  @override
  String get betsDayTitle => 'The bet of the day';

  @override
  String get betsDayLine => 'Lock in your guess, then see how far off you were';

  @override
  String get betsDayTag => 'Bet of the day';

  @override
  String get betsDayTagSame => 'Bet of the day · the same for everyone';

  @override
  String get betsLockIn => 'Lock in';

  @override
  String betsItIs(String said) {
    return 'It is $said.';
  }

  @override
  String betsPointsOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'You were $n percentage points off.',
      one: 'You were 1 percentage point off.',
      zero: 'Spot on.',
    );
    return '$_temp0';
  }

  @override
  String screensQuoted(String text) {
    return '“$text”';
  }

  @override
  String get screensExpertTitle => 'Think like an expert';

  @override
  String get screensExpertLine =>
      'The question each of them always asks, and the cards that need it';

  @override
  String get screensExpertStatistician => 'Statistician';

  @override
  String get screensExpertStatisticianAs => 'Think like a statistician';

  @override
  String get screensExpertStatisticianAsks =>
      'Compared to what, and out of how many?';

  @override
  String get screensExpertEconomist => 'Economist';

  @override
  String get screensExpertEconomistAs => 'Think like an economist';

  @override
  String get screensExpertEconomistAsks =>
      'Who pays, and what do they give up?';

  @override
  String get screensExpertHistorian => 'Historian';

  @override
  String get screensExpertHistorianAs => 'Think like a historian';

  @override
  String get screensExpertHistorianAsks => 'What did people know at the time?';

  @override
  String get screensExpertDoctor => 'Doctor';

  @override
  String get screensExpertDoctorAs => 'Think like a doctor';

  @override
  String get screensExpertDoctorAsks =>
      'How common is it, and what else could it be?';

  @override
  String get screensExpertScientist => 'Scientist';

  @override
  String get screensExpertScientistAs => 'Think like a scientist';

  @override
  String get screensExpertScientistAsks =>
      'How would we know if it were wrong?';

  @override
  String get screensDotsTitle => 'Connect the dots';

  @override
  String get screensDotsLine =>
      'Pick a subject to see where it meets the others';

  @override
  String screensDotsMeets(int subjects, int cards) {
    String _temp0 = intl.Intl.pluralLogic(
      subjects,
      locale: localeName,
      other: 'Meets $subjects subjects',
      one: 'Meets 1 subject',
    );
    String _temp1 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: 'in $cards cards',
      one: 'in 1 card',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String get screensDotsWhere => 'Where they meet';

  @override
  String get screensDotsWhereLine => 'One question, two ways of looking at it';

  @override
  String get screensAskTitle => 'What do you want to understand?';

  @override
  String get screensAskHint => 'Ask anything, or type a word';

  @override
  String get screensAskTry => 'Try';

  @override
  String get screensAskClear => 'Clear the question';

  @override
  String screensAskFound(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cards answer it',
      one: '1 card answers it',
    );
    return '$_temp0';
  }

  @override
  String get screensAskNone => 'No card on that yet';

  @override
  String get screensAskNoneLine =>
      'Keep the question. When a card answers it, it will be here, under the question.';

  @override
  String get screensAskKeep => 'Keep the question';

  @override
  String get screensAskKept => 'Kept';

  @override
  String get screensAskedTitle => 'Questions you asked';

  @override
  String get screensAskedLine => 'And the cards that answered them';

  @override
  String get screensAskedAnswered => 'Answered';

  @override
  String get screensAskedWaiting =>
      'No card answers it yet. When one does, it will be here.';

  @override
  String get screensAskedForget => 'Forget this question';

  @override
  String get screensAskedForgotten => 'Question forgotten';

  @override
  String get screensWhyTitle => 'Keep asking why';

  @override
  String get screensWhyLine => 'Every answer raises the next question';

  @override
  String get screensWhyAsk => 'Why?';

  @override
  String screensWhyBottom(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n whys deep.',
      one: '1 why deep.',
    );
    return '$_temp0 That\'s the bottom of this one.';
  }

  @override
  String get screensWhyAgain => 'Start again';

  @override
  String get screensWhyHoles => 'More rabbit holes';

  @override
  String get screensWhyHolesLine => 'Each one goes a few whys deep';

  @override
  String screensWhyCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n whys',
      one: '1 why',
    );
    return '$_temp0';
  }

  @override
  String get screensWhyDeeper => 'Go deeper';

  @override
  String screensWhySource(String source) {
    return 'Source: $source';
  }

  @override
  String screensWhyDepth(int at, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      at,
      locale: localeName,
      other: '$at whys',
      one: '1 why',
    );
    return '$_temp0 of $of';
  }

  @override
  String get screensTimeTitle => 'Through time';

  @override
  String get screensTimeLine =>
      'One age at a time, to this year. Drag to travel';

  @override
  String get screensTimeCaption =>
      'Years ago. Each tick is ten times further back.';

  @override
  String get screensTimeNow => 'Now';

  @override
  String get screensTimeEarlier => 'Further back';

  @override
  String get screensTimeLater => 'Closer to now';

  @override
  String get screensEraAncient => 'The ancient world';

  @override
  String get screensEraAncientWhen => 'Before 500';

  @override
  String get screensEraMedieval => 'The Middle Ages';

  @override
  String get screensEraMedievalWhen => '500 to 1500';

  @override
  String get screensEraEarlyModern => 'The early modern age';

  @override
  String get screensEraEarlyModernWhen => '1500 to 1800';

  @override
  String get screensEraNineteenth => 'The nineteenth century';

  @override
  String get screensEraNineteenthWhen => '1800 to 1900';

  @override
  String get screensEraTwentieth => 'The last century';

  @override
  String get screensEraTwentiethWhen => '1900 to 2000';

  @override
  String get screensEraRecent => 'This century';

  @override
  String get screensEraRecentWhen => 'Since 2000';

  @override
  String get screensMindTitle => 'Change your mind';

  @override
  String get screensMindLine =>
      'Say where you stand before you read, then again after';

  @override
  String get screensMindClaim => 'Claim';

  @override
  String get screensMindBefore => 'Before you read';

  @override
  String get screensMindTap => 'Tap where you stand';

  @override
  String get screensMindKnow => 'What we know';

  @override
  String get screensMindNow => 'And now?';

  @override
  String get screensMindAgain => 'Tap again';

  @override
  String screensMindLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      '0': 'Strongly disagree',
      '1': 'Disagree',
      '2': 'Not sure',
      '3': 'Agree',
      'other': 'Strongly agree',
    });
    return '$_temp0';
  }

  @override
  String screensMindToward(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'You moved $n steps toward the evidence.',
      one: 'You moved 1 step toward the evidence.',
    );
    return '$_temp0';
  }

  @override
  String get screensMindSame => 'Same as before. One card is only one card.';

  @override
  String get screensMindAlready =>
      'You were with the evidence before you read it.';

  @override
  String get screensMindAway =>
      'You moved away from the evidence. Worth a second read.';

  @override
  String get screensMindFirst =>
      'Say where you stand first. One tap, before you read.';

  @override
  String screensMindChanged(int changed, int total) {
    return 'You changed your mind on $changed of $total.';
  }

  @override
  String get screensMindFoot => 'A changed mind is a card that did its job.';

  @override
  String get screensSayTitle => 'Say it tonight';

  @override
  String get screensSayLine =>
      'One line to bring to dinner. Tap once you\'ve said it';

  @override
  String get screensSayTonight => 'Tonight\'s line';

  @override
  String get screensSaySaid => 'I said it';

  @override
  String get screensSayDone => 'Said it';

  @override
  String screensSayWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'You said $n lines this week.',
      one: 'You said 1 line this week.',
      zero: 'Nothing said yet this week.',
    );
    return '$_temp0';
  }

  @override
  String get screensSayCounts =>
      'Every line you say also counts toward Top of the week.';

  @override
  String get screensFrontName => 'The Astute';

  @override
  String get screensFrontEdition => 'Today\'s edition';

  @override
  String get screensFrontSame => 'The same for everyone';

  @override
  String get screensFrontLead => 'The lead';

  @override
  String get screensFrontNumbers => 'In numbers';

  @override
  String get screensFrontCorrections => 'Corrections';

  @override
  String get screensFrontPuzzle => 'Puzzle of the day';

  @override
  String get screensFrontEnd => 'That\'s today\'s edition';

  @override
  String get screensFrontTomorrow => 'Tomorrow\'s is out in the morning';

  @override
  String exploreDayRead(int read, int of) {
    return 'Today: $read of $of read';
  }

  @override
  String exploreDayLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n left',
      one: '1 left',
    );
    return '$_temp0';
  }

  @override
  String get exploreDayDone => 'all read';

  @override
  String get exploreDayOpen => 'Go to today\'s cards';

  @override
  String get exploreGameNone =>
      'Nothing to play here right now. Come back tomorrow.';

  @override
  String get challengesTitle => 'Challenges';

  @override
  String get challengesLine =>
      'Short exercises in judgement and estimation, a few minutes each.';

  @override
  String challengesPage(int n, int of) {
    return 'Page $n of $of';
  }

  @override
  String get gamePlay => 'Begin';

  @override
  String get sixtyRules =>
      'Eight claims, true or false, in one minute. It measures how well you judge at speed, the way most of what we read is judged.';

  @override
  String get sixtyReview => 'The eight claims';

  @override
  String get gameRight => 'Right';

  @override
  String get gameWrong => 'Wrong';

  @override
  String get gameUnanswered => 'No answer';

  @override
  String get gameNext => 'Next challenge';

  @override
  String sixtyShareHead(String date) {
    return 'Astute · Sixty seconds · $date';
  }

  @override
  String sixtyShareScore(int n, int of, int s) {
    return '$n of $of right · $s s';
  }

  @override
  String sixtySecondsLeftLabel(int s) {
    String _temp0 = intl.Intl.pluralLogic(
      s,
      locale: localeName,
      other: '$s seconds left',
      one: '1 second left',
    );
    return '$_temp0';
  }

  @override
  String get gameReview => 'The cards';

  @override
  String get gameTomorrow => 'New round tomorrow';

  @override
  String get gameContinue => 'Continue';

  @override
  String gameShareHead(String game, String date) {
    return 'Astute · $game · $date';
  }

  @override
  String gameShareScore(int n, int of) {
    return '$n of $of right';
  }

  @override
  String gameCardsToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cards today',
      one: '1 card today',
    );
    return '$_temp0';
  }

  @override
  String get gameAllRight => 'Every one right.';

  @override
  String gamePoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n points',
      one: '1 point',
    );
    return '$_temp0';
  }

  @override
  String get gameSeeResult => 'See how it went';

  @override
  String get gameNextCard => 'Next';

  @override
  String get spotOnce => 'One pick a day';

  @override
  String get spotGotIt => 'You spotted the false one.';

  @override
  String get spotMissedIt => 'Not that one: it\'s true.';

  @override
  String get tfRules =>
      'Claims most people get wrong. Say true or false, then read why. It measures judgement: telling what is so from what only seems obvious.';

  @override
  String get inOrderTitle => 'In order';

  @override
  String get inOrderRules =>
      'Four moments from the cards, their years taken out, to put in the order they happened. It measures your sense of chronology, the first test of any explanation: a cause comes before its effect.';

  @override
  String get inOrderFirst => 'Tap the moment that came first.';

  @override
  String get inOrderNext => 'Now the one that came next.';

  @override
  String get inOrderReady => 'All placed.';

  @override
  String get inOrderCheck => 'Check the order';

  @override
  String inOrderPlaced(int n) {
    return 'In place $n';
  }

  @override
  String inOrderYours(int n) {
    return 'Your place: $n';
  }

  @override
  String get inOrderPerfect => 'Every one in its place.';

  @override
  String get timeGap => 'a missing year';

  @override
  String get whatYearTitle => 'What year?';

  @override
  String get whatYearRules =>
      'Three moments, their years taken out. Dial in the year of each: the nearer, the more points, up to ten. It measures your sense of when things happened.';

  @override
  String whatYearPoints(int n, int of) {
    return '$n of $of points';
  }

  @override
  String get whatYearPerfect => 'Every year exactly right.';

  @override
  String whatYearOffInAll(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n years off in all.',
      one: '1 year off in all.',
    );
    return '$_temp0';
  }

  @override
  String whatYearSaid(String guess, int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'You said $guess · $points points',
      one: 'You said $guess · 1 point',
    );
    return '$_temp0';
  }

  @override
  String whatYearOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n years off',
      one: '1 year off',
    );
    return '$_temp0';
  }

  @override
  String whatYearEarlier(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n years earlier',
      one: '1 year earlier',
    );
    return '$_temp0';
  }

  @override
  String whatYearLater(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n years later',
      one: '1 year later',
    );
    return '$_temp0';
  }

  @override
  String get whatYearDial => 'Year';

  @override
  String get beforeAfterTitle => 'Before or after?';

  @override
  String get beforeAfterRules =>
      'Six moments, one after another. Say whether each happened before or after the one above it. It measures your sense of sequence.';

  @override
  String get beforeAfterBefore => 'Before';

  @override
  String get beforeAfterAfter => 'After';

  @override
  String beforeAfterAsk(String year) {
    return 'Before or after $year?';
  }

  @override
  String beforeAfterSaidBefore(String year) {
    return 'You said: before $year';
  }

  @override
  String beforeAfterSaidAfter(String year) {
    return 'You said: after $year';
  }

  @override
  String get beforeAfterStart => 'Where the chain began';

  @override
  String get beforeAfterPerfect => 'Not one out of place.';

  @override
  String biggerPairsToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pairs today',
      one: '1 pair today',
    );
    return '$_temp0';
  }

  @override
  String get sixtySkill => 'Intuition';

  @override
  String get spotSkill => 'Discernment';

  @override
  String get tfSkill => 'Judgement';

  @override
  String get biggerSkill => 'Proportion';

  @override
  String get closerSkill => 'Estimation';

  @override
  String get magnitudeSkill => 'Scale';

  @override
  String get rangeSkill => 'Calibration';

  @override
  String get stakeSkill => 'Conviction';

  @override
  String get numberSkill => 'Precision';

  @override
  String get inOrderSkill => 'Chronology';

  @override
  String get whatYearSkill => 'Dating';

  @override
  String get beforeAfterSkill => 'Sequence';

  @override
  String get sixtyAsks => 'Eight claims against the clock.';

  @override
  String get spotAsks => 'Four claims, one of them false.';

  @override
  String get tfAsks => 'Claims most people get wrong.';

  @override
  String get biggerAsks => 'Two figures. Which is larger?';

  @override
  String get closerAsks => 'Close in on a figure, step by step.';

  @override
  String get magnitudeAsks => 'Find the right power of ten.';

  @override
  String get rangeAsks => 'A range just wide enough.';

  @override
  String get stakeAsks => 'Stake points on how sure you are.';

  @override
  String get numberAsks => 'Commit to a single figure.';

  @override
  String get inOrderAsks => 'Four moments, earliest first.';

  @override
  String get whatYearAsks => 'Place a moment in its year.';

  @override
  String get beforeAfterAsks => 'Each moment against the last.';

  @override
  String get challengeBest => 'Best';

  @override
  String get challengeToday => 'Today';

  @override
  String get challengeAccuracy => 'Accuracy';

  @override
  String get challengeTime => 'Time';

  @override
  String challengeSeconds(int s) {
    return '$s s';
  }

  @override
  String get challengePersonalBest => 'Personal best';

  @override
  String challengeAboveChance(int n, int of) {
    return 'Above chance: guessing alone averages $n of $of.';
  }

  @override
  String challengeAtChance(int n, int of) {
    return 'Level with chance: guessing alone averages $n of $of.';
  }

  @override
  String challengeBelowChance(int n, int of) {
    return 'Below chance: guessing alone averages $n of $of.';
  }

  @override
  String sixtyUnanswered(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'The time ran out with $n claims unanswered.',
      one: 'The time ran out with one claim unanswered.',
    );
    return '$_temp0';
  }

  @override
  String get challengeAgain => 'Another round';

  @override
  String get spotRules =>
      'Four claims: three are true and one is false. Find the false one. It measures how well you tell a sound claim from one that only sounds right.';

  @override
  String get spotAsk => 'Tap the claim you think is false.';

  @override
  String get biggerRules =>
      'Two figures, each the answer to a card\'s question. Tap the one you think is bigger. It measures your sense of proportion.';

  @override
  String get biggerAsk => 'Tap the card whose answer is bigger.';

  @override
  String biggerRight(String big, String small) {
    return 'Right: $big is bigger than $small.';
  }

  @override
  String biggerWrong(String big, String small) {
    return 'Wrong: $big is bigger than $small.';
  }

  @override
  String get closerRules =>
      'Close in on a share step by step: each time, say whether it is more or less than the middle of what is left. It measures estimation.';

  @override
  String closerDoneSteps(String said, int right, int steps) {
    return 'It is $said: you were right on $right of $steps steps.';
  }

  @override
  String closerExactSteps(String said, int right, int steps) {
    return 'It is exactly $said: you were right on $right of $steps steps.';
  }

  @override
  String closerStepsRight(int right, int steps) {
    return 'You were right on $right of $steps steps.';
  }

  @override
  String get magnitudeRules =>
      'Ten, a thousand or a million? Pick the power of ten nearest the answer. It measures your sense of scale, which matters more than the exact digits.';

  @override
  String get rangeRules =>
      'Set your guess, then a range around it: the narrower the range, the more it pays if the answer falls inside. It measures calibration: knowing how much you know.';

  @override
  String rangeOption(int w, int pts) {
    return '±$w · pays $pts';
  }

  @override
  String rangeIn(String said, int pts) {
    String _temp0 = intl.Intl.pluralLogic(
      pts,
      locale: localeName,
      other: 'It is $said: inside your range, +$pts points.',
      one: 'It is $said: inside your range, +1 point.',
    );
    return '$_temp0';
  }

  @override
  String rangeOut(String said) {
    return 'It is $said: outside your range.';
  }

  @override
  String stakeRules(int points) {
    return 'Pick an answer and stake points on it, from $points a day: right, your stake is doubled; wrong, it is lost. It measures conviction: backing what you know, and only that.';
  }

  @override
  String stakeWon(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Right: you win $n points.',
      one: 'Right: you win 1 point.',
    );
    return '$_temp0';
  }

  @override
  String stakeLost(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Wrong: you lose $n points.',
      one: 'Wrong: you lose 1 point.',
    );
    return '$_temp0';
  }

  @override
  String get numberRules =>
      'Set a single figure with the steppers and lock it in. It measures precision: how near you can get when you have to commit to one number.';

  @override
  String tfRightIs(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'true': 'Right: it is true.',
      'other': 'Right: it is false.',
    });
    return '$_temp0';
  }

  @override
  String tfWrongIs(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'true': 'Wrong: it is true.',
      'other': 'Wrong: it is false.',
    });
    return '$_temp0';
  }

  @override
  String inOrderTold(int n, int of) {
    return '$n of $of in the right place.';
  }

  @override
  String get whatYearYours => 'Your year';

  @override
  String get whatYearExactly => 'The exact year';

  @override
  String beforeAfterRight(String side, String year, String above) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'before': 'Right: it was $year, before $above.',
      'other': 'Right: it was $year, after $above.',
    });
    return '$_temp0';
  }

  @override
  String beforeAfterWrong(String side, String year, String above) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'before': 'Wrong: it was $year, before $above.',
      'other': 'Wrong: it was $year, after $above.',
    });
    return '$_temp0';
  }

  @override
  String get challengeAnswer => 'Answer';

  @override
  String get challengeYouSaid => 'You said';

  @override
  String get challengePoints => 'Points';

  @override
  String get challengeThisRound => 'This round';

  @override
  String get challengeLeftToday => 'Left today';

  @override
  String exploreSubjectLevel(String subject, int n) {
    return '$subject, level $n';
  }

  @override
  String exploreBecauseSaved(String question) {
    return 'Because you saved “$question”';
  }

  @override
  String get todaySeeAgain => 'See again';

  @override
  String get todaySeeAgainHint =>
      'Today\'s cards again, full size, from the first';

  @override
  String get yourFiveFromToday => 'Your five from today';

  @override
  String get dayMomentTitle => 'Day complete.';

  @override
  String get dayMomentLater => 'Later';

  @override
  String get yourDayCard => 'Your day';

  @override
  String get tuneTitle => 'Tune your mix';

  @override
  String get tuneEntryLine => 'How much of each subject, and which parts of it';

  @override
  String get tuneLearned =>
      'Already moved by the cards you liked and threw away. Slide to change it.';

  @override
  String get tuneFresh => 'Slide a subject to see more or less of it.';

  @override
  String get tuneHowMuch => 'How much of each';

  @override
  String get tuneInsideLine =>
      'The parts you liked most come first. Tap one to skip it, hold it to see inside.';

  @override
  String get tuneSave => 'Save';

  @override
  String get tuneHoldHint => 'Hold a genre to open the smaller topics inside';

  @override
  String get shareDayTitle => 'Share your day';

  @override
  String get shareDayRead => 'Five cards, read';

  @override
  String get shareDayTurn => 'Five cards a day. Your turn.';

  @override
  String shareDaySure(int n) {
    return '$n% sure';
  }

  @override
  String get shareDayHeadline => 'Today\'s five';

  @override
  String get shareFormatCover => 'Cover';

  @override
  String get shareFormatList => 'List';

  @override
  String get shareFormatStory => 'Story';

  @override
  String crowdGotRight(int n) {
    return '$n% of readers got it right';
  }

  @override
  String crowdGotWrong(int n) {
    return '$n% of readers got it wrong too';
  }

  @override
  String get challengeFriend => 'Challenge a friend';

  @override
  String get challengeLine => 'Can you get this one?';

  @override
  String pathFree(int n) {
    return '$n free';
  }

  @override
  String pathMoreTitle(int n) {
    return '$n more in this course.';
  }

  @override
  String get pathMoreLine =>
      'Every course whole, from the easiest card to the hardest, and a new row of them every week.';

  @override
  String get pathMoreGo => 'Read the whole course';

  @override
  String get paywallPathsTitle => 'Every course, whole.';

  @override
  String get paywallPathsMark => 'whole.';

  @override
  String get paywallPathsLine =>
      'Your first course is free, all of it. With Astute+, every one.';

  @override
  String get widgetAskTitle => 'Tomorrow\'s first card, on your Home Screen.';

  @override
  String get widgetAskLine =>
      'A new card every morning without opening the app, and your streak beside it.';

  @override
  String get widgetAskStepHold =>
      'Touch and hold an empty spot on your Home Screen.';

  @override
  String get widgetAskStepAppleAdd => 'Tap Edit, then Add Widget.';

  @override
  String get widgetAskStepApplePick =>
      'Find Astute, choose a size and tap Add Widget.';

  @override
  String get widgetAskStepAndroidAdd => 'Tap Widgets.';

  @override
  String get widgetAskStepAndroidPick =>
      'Find Astute, then hold a widget and drag it into place.';

  @override
  String get widgetAskLockScreen =>
      'On the Lock Screen too: touch and hold it, then tap Customize.';

  @override
  String get widgetAskPin => 'Add to Home Screen';

  @override
  String get widgetAskGotIt => 'Got it';

  @override
  String get widgetAskNotNow => 'Not now';

  @override
  String pathCardOf(int n, int total) {
    return 'Card $n of $total';
  }

  @override
  String get pathDoorNext => 'Next in the course';

  @override
  String get shareSendCard => 'Send the card';

  @override
  String get shareAsImage => 'As an image';

  @override
  String get shareCopyLink => 'Copy link';

  @override
  String get shareTargetMessages => 'Messages';

  @override
  String get shareCopied => 'Copied';

  @override
  String get shareAnswerNote =>
      'Your friend sees the question first. The answer is one tap away, on the card\'s page.';

  @override
  String get shareWhichSide => 'Which side are you on?';

  @override
  String get rereadRight => 'You got it right the first time.';

  @override
  String get rereadWrong => 'You missed it the first time.';

  @override
  String betsDayShareLine(int off) {
    String _temp0 = intl.Intl.pluralLogic(
      off,
      locale: localeName,
      other: '$off points off',
      one: '1 point off',
      zero: 'spot on',
    );
    return 'The bet of the day on Astute: I was $_temp0. Can you do better?';
  }

  @override
  String get playTheCard => 'Play the card';

  @override
  String get openTheCard => 'Open the card';

  @override
  String get perkPathsTitle => 'Every course, whole';

  @override
  String get perkPathsLine =>
      'Your first course is free, all of it. With Astute+, every one.';

  @override
  String get journeyStrongest => 'Strongest';

  @override
  String get journeyMostMissed => 'Most missed';

  @override
  String journeyRightShare(String pct) {
    return '$pct right';
  }

  @override
  String get journeyChangedMind => 'Changed your mind';

  @override
  String get journeyNewToYou => 'New to you';

  @override
  String journeyReactedOf(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'of $n cards that asked',
      one: 'of 1 card that asked',
    );
    return '$_temp0';
  }

  @override
  String journeyKnewAlready(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n you knew already',
      one: '1 you knew already',
    );
    return '$_temp0';
  }

  @override
  String get storyLabTitle => 'Your journey, as a story';

  @override
  String get storyLabNote => 'New version · on trial, TestFlight only';

  @override
  String get storyChapterWeek => 'This week';

  @override
  String get storyChapterWhere => 'Where you are';

  @override
  String get storyChapterReason => 'How you reason';

  @override
  String get storyChapterPractice => 'Practise';

  @override
  String get storyChapterStory => 'Your story';

  @override
  String get journeyChapterKnow => 'What you know';

  @override
  String get journeyChapterHabits => 'Your habits';

  @override
  String get journeyChapterCoach => 'A note on you';

  @override
  String get coachTeaser =>
      'How you reason this week, written by AI when you ask: what went well, the trap to watch, what to try next.';

  @override
  String get coachRead => 'Read this week\'s note';

  @override
  String storyHeadlineSure(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'In the answers you gave with confidence, you were right $n times in 10.',
      one: 'In the answers you gave with confidence, you were right 1 time in 10.',
    );
    return '$_temp0';
  }

  @override
  String get storyBetter => 'Better than last week.';

  @override
  String get storyWorse => 'A little less than last week.';

  @override
  String storyHeadlineStreak(int n) {
    return '$n days in a row. Keep the thread.';
  }

  @override
  String storyHeadlineStrong(String subject, String pct) {
    return 'In $subject you are right $pct of the time.';
  }

  @override
  String storyHeadlineRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cards read. The journey starts here.',
      one: 'One card read. The journey starts here.',
      zero: 'Your first card is waiting.',
    );
    return '$_temp0';
  }

  @override
  String storyHeadlineReadWeek(int n, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cards read',
      one: 'One card read',
    );
    String _temp1 = intl.Intl.pluralLogic(
      week,
      locale: localeName,
      other: '$week this week.',
      one: 'one this week.',
      zero: 'none yet this week.',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String storyHeadlineReadAllWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cards read, all this week.',
      one: 'One card read so far.',
    );
    return '$_temp0';
  }

  @override
  String storySaidRight(String sure, String right) {
    return 'Your confidence: $sure. You are right $right of the time.';
  }

  @override
  String storySaidRightToGo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more answers saying how sure, and this gets measured.',
      one: 'One more answer saying how sure, and this gets measured.',
    );
    return '$_temp0';
  }

  @override
  String storyOverconfident(String subject, int points) {
    return 'Where you trust yourself too much: $subject, by $points points.';
  }

  @override
  String get storyUnlock => 'See it with Astute+';

  @override
  String storyPracticeMisses(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'The $n you got wrong with confidence',
      one: 'The one you got wrong with confidence',
    );
    return '$_temp0';
  }

  @override
  String storyPracticeChanged(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'The $n that changed your mind',
      one: 'The card that changed your mind',
    );
    return '$_temp0';
  }

  @override
  String storyPracticeBlind(String subject) {
    return '5 new cards in $subject';
  }

  @override
  String get storyPracticeNone =>
      'Nothing to practise yet: answer a few cards and it comes.';

  @override
  String get storyFirstCard => 'First card';

  @override
  String storyReached(String level) {
    return 'Reached $level';
  }

  @override
  String storyBestStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Best run: $n days',
      one: 'Best run: 1 day',
    );
    return '$_temp0';
  }

  @override
  String storyCardsRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cards read',
      one: '1 card read',
    );
    return '$_temp0';
  }

  @override
  String get storyToday => 'Today';

  @override
  String get storySeePath => 'See the path';

  @override
  String exploreFreshCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n new cards at the top',
      one: '1 new card at the top',
    );
    return '$_temp0';
  }

  @override
  String get exploreUpToDate => 'You\'re up to date: nothing new for now.';

  @override
  String get deeperTitle => 'Go deeper';

  @override
  String get deeperSimple => 'Explain it simply';

  @override
  String get deeperWhy => 'Why it matters';

  @override
  String get deeperSides => 'Both sides';

  @override
  String get deeperExample => 'An example from everyday life';

  @override
  String get deeperQuiz => 'Test me on a new case';

  @override
  String get deeperQuizRight => 'Right.';

  @override
  String get deeperQuizWrong => 'Not quite.';

  @override
  String get mathsDailySolve => 'Solve it';

  @override
  String get mathsDailySolved => 'Solved';

  @override
  String get mathsDailyMissed => 'Not this time';

  @override
  String get mathsDailyTomorrow => 'A new one tomorrow';

  @override
  String get mathsDailyAnother => 'Another like this';

  @override
  String goalShelf(String goal) {
    return 'Useful for: $goal';
  }

  @override
  String get goalDecide => 'Everyday decisions';

  @override
  String get goalPeople => 'People';

  @override
  String get goalBusiness => 'Work and business';

  @override
  String get goalMoney => 'Money and shopping';

  @override
  String get goalHealth => 'Health';

  @override
  String get goalDecideLine => 'Choices, risks and odds, without the hunch.';

  @override
  String get goalNews => 'News and social media';

  @override
  String get goalNewsLine => 'Headlines, statistics and posts: what holds up.';

  @override
  String get goalPeopleLine =>
      'Who is trying to convince you, and how to be understood.';

  @override
  String get goalBusinessLine =>
      'Negotiations, incentives and the numbers behind an idea.';

  @override
  String get goalMoneyLine => 'Prices, offers, interest: the traps in a deal.';

  @override
  String get goalHealthLine =>
      'Diets, cures and studies: what the evidence says.';

  @override
  String mathsDailyStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days in a row',
      one: '1 day in a row',
    );
    return '$_temp0';
  }

  @override
  String get deeperYourTake => 'Your take, looked at';

  @override
  String get deeperYourTakeHint => 'Write what you think about it…';

  @override
  String get deeperAnalyse => 'Look at it';

  @override
  String get deeperAsk => 'Ask about this card';

  @override
  String get deeperAskHint => 'Your question…';

  @override
  String get deeperSend => 'Ask';

  @override
  String get deeperSource => 'Source';

  @override
  String get deeperOpenSource => 'Open the original';

  @override
  String get deeperAiNote => 'Answered by AI: it can be wrong.';

  @override
  String get deeperBusy => 'Thinking…';

  @override
  String get deeperTomorrow => 'That\'s enough for today: more tomorrow.';

  @override
  String get deeperTryAgain =>
      'It didn\'t come through. Try again in a moment.';

  @override
  String get deeperUnavailable =>
      'Not available right now. Please try again later.';

  @override
  String get deeperPaused =>
      'The answers are paused for today. They\'re back tomorrow.';

  @override
  String newsOutlets(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n outlets',
      one: '1 outlet',
    );
    return '$_temp0';
  }

  @override
  String newsHoursAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '${n}h ago',
      one: '1h ago',
      zero: 'Just now',
    );
    return '$_temp0';
  }

  @override
  String newsDaysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days ago',
      one: 'Yesterday',
    );
    return '$_temp0';
  }

  @override
  String get newsWorld => 'World';

  @override
  String get newsKeyPoints => 'Key points';

  @override
  String get newsBehind => 'Behind the news';

  @override
  String get newsMeansForYou => 'What it means for you';

  @override
  String get newsMeans => 'What it means';

  @override
  String get newsHappenedBefore => 'It happened before';

  @override
  String get newsSources => 'Sources';

  @override
  String get newsMadeFrom =>
      'Written by Astute from these reports, and checked against them.';

  @override
  String get newsWhyItMatters => 'Why it matters';

  @override
  String get deeperDeclined => 'That\'s one it can\'t answer.';

  @override
  String get deeperPlusOnly => 'With Astute+';

  @override
  String get deeperSimpleLead =>
      'The card\'s idea, the way you\'d tell a curious ten-year-old.';

  @override
  String get deeperSidesLead =>
      'The strongest case on each side, and what would settle it.';

  @override
  String get deeperExampleLead =>
      'A moment from an ordinary day where this idea shows up.';

  @override
  String get deeperQuizLead =>
      'A case the card doesn\'t mention: one question, three answers.';

  @override
  String get deeperYourTakeLead =>
      'What holds in your reasoning, where it slips, and a question to test it.';

  @override
  String get deeperAskLead => 'Anything the card left you wondering about.';

  @override
  String get deeperSideA => 'One side';

  @override
  String get deeperSideB => 'The other side';

  @override
  String get deeperVersus => 'VS';

  @override
  String get deeperRetry => 'Try again';

  @override
  String get deeperSimpleGo => 'Explain it';

  @override
  String get deeperSidesGo => 'Show me both sides';

  @override
  String get deeperExampleGo => 'Give me an example';

  @override
  String get deeperQuizGo => 'Test me';

  @override
  String get bookOfTheWeek => 'Book of the week';

  @override
  String bookIdeas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ideas',
      one: '1 idea',
    );
    return '$_temp0';
  }

  @override
  String bookMoreTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more ideas from this book',
      one: 'One more idea from this book',
    );
    return '$_temp0';
  }

  @override
  String get bookMoreLine =>
      'The whole book with Astute+, and new free books every week.';

  @override
  String get bookMoreGo => 'Read the whole book';

  @override
  String bookMinutes(int n) {
    return '$n min';
  }

  @override
  String get bookStart => 'Start reading';

  @override
  String get bookContinue => 'Continue';

  @override
  String get bookAgain => 'Read again';

  @override
  String get bookTheIdeas => 'The ideas';

  @override
  String get bookRecommendedBy => 'Recommended by';

  @override
  String get bookFreeThisWeek => 'Free this week';

  @override
  String get booksSeeAll => 'See all';

  @override
  String get booksLibraryTitle => 'All the books';

  @override
  String get bookDoneTitle => 'Book finished';

  @override
  String bookDoneLine(int ideas, int minutes) {
    return '$ideas big ideas, in $minutes minutes.';
  }

  @override
  String bookDoneCount(int count) {
    return 'Books finished: $count';
  }

  @override
  String get bookDoneNext => 'Next book';

  @override
  String get bookDoneGo => 'Open it';

  @override
  String bookRetold(String title, String author) {
    return 'The ideas of $title by $author, retold in Astute\'s own words. To read the whole book, find it at your bookshop.';
  }

  @override
  String get foundersTitle => 'What founders read';

  @override
  String founderBookCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n books',
      one: '1 book',
    );
    return '$_temp0';
  }

  @override
  String get founderTheirBooks => 'The books they recommended';

  @override
  String founderRole(String id, String role) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'bill_gates': 'Co-founder of Microsoft',
      'warren_buffett': 'The investor who built Berkshire Hathaway',
      'mark_zuckerberg': 'Founder of Facebook',
      'charlie_munger': 'Warren Buffett’s partner at Berkshire Hathaway',
      'marc_andreessen': 'Co-founder of Netscape and Andreessen Horowitz',
      'tobi_lutke': 'Founder of Shopify',
      'naval_ravikant': 'Co-founder of AngelList',
      'other': '$role',
    });
    return '$_temp0';
  }

  @override
  String founderWhere(String id, String where) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'gates_summer': 'GatesNotes, his books for the summer',
      'berkshire_meeting': 'Berkshire Hathaway’s annual meeting',
      'berkshire_letter': 'his letter to Berkshire Hathaway’s shareholders',
      'year_of_books': 'A Year of Books, on Facebook',
      'publisher_praise': 'his praise for the book, at its publisher',
      'ferriss_five':
          'The Tim Ferriss Show, among the five best books he has read',
      'other': '$where',
    });
    return '$_temp0';
  }

  @override
  String founderAbout(String name) {
    return 'These are books $name recommended in public, in the words quoted, each with where it was said. $name has no connection with Astute.';
  }

  @override
  String founderPhoto(String author, String licence) {
    return 'Photo: $author, $licence, Wikimedia Commons, cropped';
  }

  @override
  String founderAlso(String names) {
    return 'Also recommended by $names';
  }

  @override
  String get firstCardTitle => 'Your first card';

  @override
  String get firstCardSwipeOn => 'Swipe to go on';

  @override
  String get trialOfferTitle => 'Try all of Astute+.';

  @override
  String get trialOfferMark => 'Astute+.';

  @override
  String get trialOfferLine => 'Today’s five are waiting for you either way.';

  @override
  String get trialStepToday => 'Today';

  @override
  String get trialStepTodayLine => 'All of Astute+ opens. You pay nothing.';

  @override
  String trialStepDay(int day) {
    return 'Day $day';
  }

  @override
  String trialStepReminderLine(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'We send you a notification: $days days to go.',
      one: 'We send you a notification: 1 day to go.',
    );
    return '$_temp0';
  }

  @override
  String get trialStepChargeLine =>
      'Renews every year. Cancel at least 24 hours before and nothing is charged.';

  @override
  String get trialOfferStart => 'Start the free trial';

  @override
  String get trialOfferFree => 'Continue for free';

  @override
  String get paywallStepFree => 'Everything, free';

  @override
  String get paywallStepRemind => 'We remind you';

  @override
  String get paywallChargedToday => 'Charged today · Cancel any time';

  @override
  String paywallGoalTitle(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'decide': 'For people who want to decide better.',
      'money': 'For people who see through a deal.',
      'people': 'For people who want to read people.',
      'news': 'For people who don’t fall for headlines.',
      'health': 'For people who check the evidence on health.',
      'business': 'For people who want to see clearly at work.',
      'other': 'For people who want to see clearly.',
    });
    return '$_temp0';
  }

  @override
  String paywallGoalMark(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'decide': 'better.',
      'money': 'deal.',
      'people': 'people.',
      'news': 'headlines.',
      'health': 'health.',
      'business': 'work.',
      'other': 'clearly.',
    });
    return '$_temp0';
  }

  @override
  String paywallMadeLine(String subjects) {
    return 'Five cards a day from $subjects, at your level. The ones you miss come back until they stick. And you see yourself change, week by week.';
  }

  @override
  String subjectsTwo(String a, String b) {
    return '$a and $b';
  }

  @override
  String subjectsThree(String a, String b, String c) {
    return '$a, $b and $c';
  }

  @override
  String get firstWeekTitle => 'Your first week';

  @override
  String get firstMonthTitle => 'Your first month';

  @override
  String firstOfferDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days of reading',
      one: 'One day of reading',
    );
    return '$_temp0';
  }

  @override
  String get firstWeekBest => 'The week\'s best card';

  @override
  String get firstMonthBest => 'The month\'s best card';

  @override
  String firstOfferBestWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'said': 'You told someone about it.',
      'liked': 'You liked it.',
      'saved': 'You saved it.',
      'changed': 'It changed your mind.',
      'right': 'You got it right.',
      'other': 'You kept it.',
    });
    return '$_temp0';
  }

  @override
  String firstOfferTrialTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Astute+, free for $days days',
      one: 'Astute+, free for a day',
    );
    return '$_temp0';
  }

  @override
  String get firstOfferPlusLine =>
      'All five cards chosen for you every day, every course, and books in 15 minutes.';

  @override
  String get firstOfferNotNow => 'Not now';

  @override
  String get listenEntry => 'Listen to today\'s five';

  @override
  String get listenEntryShort => 'Listen';

  @override
  String get listenTitle => 'Today\'s five';

  @override
  String get listenQuestion => 'Question';

  @override
  String get listenThink => 'Think it over…';

  @override
  String get listenAnswer => 'Answer';

  @override
  String get listenPreparing => 'Getting the voice ready…';

  @override
  String get listenWaiting => 'The next card is on its way…';

  @override
  String get listenFreeNote =>
      'The first card is free; the rest come with Astute+.';

  @override
  String get listenOfferTitle => 'The rest of today\'s cards, read to you';

  @override
  String get listenOfferLine =>
      'With Astute+ you hear all five every day, even with the screen locked.';

  @override
  String get listenNothing => 'Nothing to hear on this card';

  @override
  String get listenCardUnavailable => 'Not available right now';

  @override
  String get listenUnavailable =>
      'Listening isn\'t available right now. Try again later.';

  @override
  String get listenTomorrow =>
      'That\'s all the listening for today: more tomorrow.';

  @override
  String get listenDone => 'All of today\'s cards, heard.';

  @override
  String get listenAgain => 'Listen again';

  @override
  String get listenNextCard => 'Next card';

  @override
  String summaryReadIn(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Read in $minutes minutes',
      one: 'Read in 1 minute',
    );
    return '$_temp0';
  }

  @override
  String get summaryContinue => 'Continue reading';

  @override
  String get summaryAgain => 'Read again';

  @override
  String summaryPartOf(int part, int of) {
    return 'Part $part of $of';
  }

  @override
  String summaryMinutesLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n min left',
      one: '1 min left',
    );
    return '$_temp0';
  }

  @override
  String summaryListenFor(int minutes) {
    return 'Listen · $minutes min';
  }

  @override
  String get summaryPause => 'Pause';

  @override
  String get summaryResume => 'Resume listening';

  @override
  String get summaryFreeNote =>
      'The first part is free; the rest comes with Astute+.';

  @override
  String get summaryTitle => 'The summary';

  @override
  String get summaryNowPlaying => 'Now playing';

  @override
  String get summaryNextPart => 'Next part';

  @override
  String get summaryFinish => 'Finish';

  @override
  String get summaryContents => 'Contents';

  @override
  String summaryDoneTitle(String title) {
    return 'You’ve read $title';
  }

  @override
  String get summaryDoneLine =>
      'The book’s cards are there to make its ideas stay.';

  @override
  String get summaryToCards => 'The ideas as cards';

  @override
  String get summaryBackToBook => 'Back to the book';

  @override
  String get summaryGateTitle => 'The rest of this summary comes with Astute+';

  @override
  String summaryGateLine(int parts) {
    return 'All $parts parts, to read and to hear, for every book. The week’s books are free for everyone.';
  }

  @override
  String get summaryNeedsNetwork => 'This summary needs the internet once.';

  @override
  String get bookAudioBack => 'Back 15 seconds';

  @override
  String get bookAudioWaiting => 'The next part is on its way…';

  @override
  String get bookAudioDone => 'Heard to the end.';

  @override
  String get bookAudioOfferTitle => 'Hear the rest of the book';

  @override
  String get bookAudioOfferLine =>
      'With Astute+ every summary is read to you whole, even with the screen locked.';

  @override
  String get bookAudioStop => 'Stop listening';

  @override
  String get bookAudioOpen => 'Open the player';

  @override
  String get inviteSection => 'Friends';

  @override
  String get inviteRow => 'Invite a friend';

  @override
  String get inviteRowLine => 'A week of Astute+ for you both';

  @override
  String get inviteCodeRow => 'Have a code?';

  @override
  String get inviteCodeAccepted => 'Code accepted';

  @override
  String get inviteCodeAcceptedLine =>
      'Your week starts when you finish your first day';

  @override
  String get inviteSheetLine =>
      'Send a friend your code. When they finish their first day, the five cards, you each get a week of Astute+.';

  @override
  String get inviteYourCode => 'Your code';

  @override
  String get inviteCopy => 'Copy';

  @override
  String get inviteSend => 'Send the invitation';

  @override
  String inviteRules(int cap) {
    return 'For a new account that has never had Astute+. You get up to $cap weeks a year.';
  }

  @override
  String inviteWeeksSoFar(int n, int cap) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n weeks of $cap this year',
      one: '1 week of $cap this year',
    );
    return '$_temp0';
  }

  @override
  String inviteCapped(int cap) {
    return 'You’ve had this year’s $cap weeks. Your friends still get theirs.';
  }

  @override
  String inviteMessage(String code, String link) {
    return 'Join me on Astute: five cards a day to keep your mind sharp. With my code $code, once you finish your first day we each get a week of Astute+.\n$link';
  }

  @override
  String inviteMessageCapped(String code, String link) {
    return 'Join me on Astute: five cards a day to keep your mind sharp. With my code $code, once you finish your first day you get a week of Astute+.\n$link';
  }

  @override
  String get inviteCodeTitle => 'A friend’s code';

  @override
  String get inviteCodeLine =>
      'Type the code a friend sent you. When you finish your first day, you each get a week of Astute+.';

  @override
  String get inviteCodeUse => 'Use the code';

  @override
  String get inviteCodeWaitingLine =>
      'Finish your first day, the five cards: then the week of Astute+ starts, for you and for the friend who invited you.';

  @override
  String get inviteRefusedUnknown =>
      'That code doesn’t exist. Check the letters and try again.';

  @override
  String get inviteRefusedOwn => 'That’s your own code: send it to a friend.';

  @override
  String get inviteRefusedUsed => 'You’ve already used a friend’s code.';

  @override
  String get inviteRefusedLate =>
      'Codes are for new accounts, in their first week.';

  @override
  String get inviteRefusedPlus =>
      'Codes are for accounts that have never had Astute+.';

  @override
  String get inviteSuccessTitle => 'A week of Astute+, on a friend.';

  @override
  String get inviteSuccessPlan => 'Astute+ · one week';

  @override
  String inviteSuccessUntil(String date) {
    return 'Until $date';
  }

  @override
  String get inviteSuccessFoot =>
      'Nothing to pay and nothing to cancel: then you’re back on the free plan.';

  @override
  String inviteEarned(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n friends finished their first day: $n weeks of Astute+ for you.',
      one: 'A friend finished their first day: a week of Astute+ for you.',
    );
    return '$_temp0';
  }

  @override
  String get firstDayTitle => 'Your first day is done';

  @override
  String firstDayRight(int right, int total) {
    return 'You got $right of $total right.';
  }

  @override
  String get firstDayRemind => 'Remind me tomorrow';

  @override
  String firstDayReminded(String time) {
    return 'We’ll remind you tomorrow at $time.';
  }

  @override
  String firstDaySureEven(int sure, int right, int total) {
    return 'You were $sure% sure, and got $right of $total right: a close match.';
  }

  @override
  String firstDaySureUnder(int sure, int right, int total) {
    return 'You were $sure% sure, and got $right of $total right: you know more than you think.';
  }

  @override
  String firstDaySureOver(int sure, int right, int total) {
    return 'You were $sure% sure, and got $right of $total right. In a few days you’ll see what your “sure” is worth.';
  }

  @override
  String get firstDayOpensTomorrow => 'tomorrow';

  @override
  String get firstDaySeeYou => 'See you tomorrow';

  @override
  String get earlyReadingTag => 'First reading';

  @override
  String earlyReadingAll(int level, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n times, and you were right every time',
      two: 'twice, and you were right twice',
      one: 'once, and you were right',
    );
    return 'So far: you said $level% $_temp0.';
  }

  @override
  String earlyReadingNone(int level, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n times, and you were wrong every time',
      two: 'twice, and you were wrong both times',
      one: 'once, and you were wrong',
    );
    return 'So far: you said $level% $_temp0.';
  }

  @override
  String earlyReadingSome(int level, int n, int right) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n times',
      two: 'twice',
    );
    String _temp1 = intl.Intl.pluralLogic(
      right,
      locale: localeName,
      other: '$right times',
      two: 'twice',
      one: 'once',
    );
    return 'So far: you said $level% $_temp0, and you were right $_temp1.';
  }

  @override
  String get journeyClearEyebrow => 'In the clear this week';

  @override
  String journeyClearBlind(String subject) {
    return 'Your blind spot: $subject';
  }

  @override
  String journeyClearStrong(String subject) {
    return 'Your strong point: $subject';
  }

  @override
  String journeyClearShare(String pct, int n) {
    return '$pct right, of your last $n answers in it.';
  }

  @override
  String journeyClearMemoryDays(int days, int right, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      two: 'two days',
      one: 'a day',
    );
    return 'After $_temp0, you still remember $right of $of.';
  }

  @override
  String journeyClearMemoryWeeks(int weeks, int right, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks weeks',
      one: 'a week',
    );
    return 'After $_temp0, you still remember $right of $of.';
  }

  @override
  String get journeyClearBlindNotYet =>
      'Six answers in two subjects, and this shows the one you miss most.';

  @override
  String get journeyClearStrongNotYet =>
      'Six answers in one subject, and this shows the one you’re best at.';

  @override
  String journeyClearSureNotYet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more answers saying how sure, and a first reading shows here.',
      one: 'One more answer saying how sure, and a first reading shows here.',
    );
    return '$_temp0';
  }

  @override
  String get journeyClearMemoryNotYet =>
      'Cards come back after 2, 7 and 21 days: this shows how many you still remember.';

  @override
  String get journeyPreviewDoor =>
      'A different figure each week. Astute+ opens the rest.';

  @override
  String weekSheetOf(String date) {
    return 'The week of $date';
  }

  @override
  String weekSheetRightValue(int right, int n) {
    return '$right of $n';
  }

  @override
  String get weekSheetRightLabel => 'Right answers';

  @override
  String weekSheetAcross(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'over $n answers',
      one: 'over 1 answer',
    );
    return '$_temp0';
  }

  @override
  String get weekSheetOverLabel => 'Where you trust yourself too much';

  @override
  String get weekSheetMemoryLabel => 'What you still remember';

  @override
  String get weekSheetAccount => 'Keep your week on every phone';

  @override
  String giftTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Astute+ is yours for $days days.',
      one: 'Astute+ is yours for a day.',
    );
    return '$_temp0';
  }

  @override
  String get giftMark => 'yours';

  @override
  String get giftLine => 'No card, nothing to cancel.';

  @override
  String get giftStepEndLine => 'The free plan again. Nothing is charged.';

  @override
  String get giftStart => 'Start reading';

  @override
  String giftEndsSoon(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Astute+ is yours for $days more days.',
      one: 'Last day of Astute+.',
    );
    return '$_temp0';
  }

  @override
  String giftPlanUntil(String date) {
    return 'Astute+ · a gift until $date';
  }

  @override
  String get giftEndEyebrow => 'Your gift has ended';

  @override
  String giftEndTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Your $days days of Astute+.',
      one: 'Your day of Astute+.',
    );
    return '$_temp0';
  }

  @override
  String get giftEndDaysLabel => 'days read';

  @override
  String giftEndBackRight(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'mistakes put right',
      one: 'mistake put right',
    );
    return '$_temp0';
  }

  @override
  String get giftLossTitle => 'From today, on the free plan';

  @override
  String giftLossRandom(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n of your five cards come at random.',
      one: 'One of your five cards comes at random.',
    );
    return '$_temp0';
  }

  @override
  String get giftLossMisses =>
      'The ones you miss no longer come back in your five: they wait in Explore.';

  @override
  String get giftLossAsk => 'The assistant on every card stays with Astute+.';

  @override
  String get giftKeep => 'Keep Astute+';

  @override
  String sixthRandomToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Today $n of your five came at random.',
      one: 'Today one of your five came at random.',
    );
    return '$_temp0';
  }

  @override
  String get sixthRandomTodayPlus =>
      'With Astute+, all five would have been chosen for you.';

  @override
  String sixthRandomTomorrow(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tomorrow $n of your five will come at random.',
      one: 'Tomorrow one of your five will come at random.',
    );
    return '$_temp0';
  }

  @override
  String get sixthRandomTomorrowPlus =>
      'With Astute+, all five chosen for you: from your mix, at your level.';

  @override
  String sixthSureWrong(String sure) {
    return 'Today you missed one you were $sure sure of.';
  }

  @override
  String get sixthSureWrongPlus => 'With Astute+ it comes back in your five.';

  @override
  String sixthMisses(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cards you got wrong came back: they’re waiting in Explore.',
      one: 'A card you got wrong came back: it’s waiting in Explore.',
    );
    return '$_temp0';
  }

  @override
  String get sixthMissesPlus =>
      'With Astute+ the ones you miss come back in your five, one a day.';

  @override
  String sixthLevel(String subject, int right, int of) {
    return 'In $subject you get $right out of $of right.';
  }

  @override
  String sixthLevelPlus(String subject) {
    return 'With Astute+ your $subject cards would go up a level.';
  }

  @override
  String get paywallScience =>
      'Calibration can be measured, and trained with feedback. Astute measures yours.';

  @override
  String get paywallScienceSource => 'Forecasting research: Tetlock, Mellers';

  @override
  String get paywallWarnBefore => 'We warn you two days before the charge';

  @override
  String get plusInTheAppAndroid =>
      'Astute+ is in the app: download Astute on Android to start your free trial. It’s coming to iPhone.';

  @override
  String get exploreCapTitle => 'That’s Explore for today.';

  @override
  String exploreCapLine(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'You’ve read $n cards beyond your five. More tomorrow.',
      one: 'You’ve read one card beyond your five. More tomorrow.',
    );
    return '$_temp0';
  }

  @override
  String get exploreCapPlus => 'With Astute+, Explore has no end.';

  @override
  String todayLineSure(int right, int asked, int sure) {
    return 'Yesterday $right of $asked, and you were $sure% sure.';
  }

  @override
  String todayLineRight(int right, int asked) {
    return 'Yesterday $right of $asked.';
  }

  @override
  String get todayLineRead => 'Yesterday you read all five.';

  @override
  String todayLineFirstSubject(String subject) {
    return 'Today, your first card in $subject.';
  }

  @override
  String freezeSavedLine(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'You skipped $days days: your streak is safe.',
      one: 'You skipped yesterday: your streak is safe.',
    );
    return '$_temp0';
  }

  @override
  String freezeCoversLine(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Miss a day and your streak holds: you have $n freezes.',
      one: 'Miss a day and your streak holds: you have 1 freeze.',
    );
    return '$_temp0';
  }

  @override
  String get streakMomentEyebrow => 'In a row';

  @override
  String streakMomentUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String get streakMomentWeek =>
      'A whole week. Tomorrow one more of your five is chosen for you.';

  @override
  String streakMomentNext(int next) {
    return 'Tomorrow makes $next.';
  }

  @override
  String get deeperWatchMore => 'Watch more';

  @override
  String get introTopicsTitle => 'Twenty subjects';

  @override
  String get introMixTitle => 'You choose the mix';

  @override
  String get introMixLine =>
      'Turn a subject down to see less of it, or off for good.';

  @override
  String get introThirtyTitle => 'Two minutes a day';

  @override
  String get introThirtyLine =>
      'One notification, five cards, and a streak you will not want to break.';

  @override
  String introNotifyWhen(String time) {
    return 'Tomorrow, $time';
  }

  @override
  String get introNotifyLine => 'Your five are ready.';

  @override
  String get introOneOfFive => '1 OF 5';

  @override
  String get introDayOne => 'DAY 2';

  @override
  String get introTapTomorrow => 'TAP TOMORROW TO FIND OUT';

  @override
  String get introDayOneTomorrow => 'DAY 1 · TODAY';

  @override
  String get introDaySevenStreak => 'DAY 7 · FIRST STREAK';

  @override
  String get introRainLine =>
      'A new five every morning, drawn from all twenty.';

  @override
  String get gameStepSixty1 => 'Eight claims, one minute';

  @override
  String get gameStepSixty2 => 'Tap True or False, fast';

  @override
  String get gameStepSixty3 => 'Keep a streak going';

  @override
  String get gameStepBigger1 => 'Two cards, two figures';

  @override
  String get gameStepBigger2 => 'Tap the bigger one';

  @override
  String get gameStepBigger3 => 'Learn the real numbers';

  @override
  String get gameStepRange1 => 'Guess the number';

  @override
  String get gameStepRange2 => 'Pick how wide your range is';

  @override
  String get gameStepRange3 => 'Narrow and right pays most';

  @override
  String get gameStepOrder1 => 'Four moments from history';

  @override
  String get gameStepOrder2 => 'Put them in order';

  @override
  String get gameStepOrder3 => 'See the years revealed';

  @override
  String get gameVerdictTop => 'Flawless!';

  @override
  String get gameVerdictGood => 'Superb!';

  @override
  String get gameVerdictOk => 'Nice work';

  @override
  String get gameVerdictLow => 'Keep going';

  @override
  String get gameNoBest => 'Your first round';

  @override
  String get personalWhyTitle => 'Why do you want to learn?';

  @override
  String get personalWhyLine => 'Pick the one that sounds most like you.';

  @override
  String get personalWhyWork => 'For work';

  @override
  String get personalWhyWorkLine => 'Sharper at what I do';

  @override
  String get personalWhyCuriosity => 'Out of curiosity';

  @override
  String get personalWhyCuriosityLine => 'I like knowing how things work';

  @override
  String get personalWhyImpress => 'To impress';

  @override
  String get personalWhyImpressLine => 'Something good to say at dinner';

  @override
  String get personalTimeTitle => 'How much time a day?';

  @override
  String get personalTimeLine => 'Small and steady beats long and rare.';

  @override
  String personalMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get personalTime2Line => 'A coffee\'s worth';

  @override
  String get personalTime5Line => 'Five cards, unhurried';

  @override
  String get personalTime10Line => 'Five cards and the why behind them';

  @override
  String get personalWhenTitle => 'When do you usually read?';

  @override
  String get personalWhenLine =>
      'We\'ll nudge you then. You can change it any time.';

  @override
  String get personalWhenMorning => 'In the morning';

  @override
  String get personalWhenLunch => 'On a break';

  @override
  String get personalWhenEvening => 'In the evening';

  @override
  String get personalGoalTitle => 'Set a goal';

  @override
  String personalGoalLine(int minutes) {
    return '$minutes minutes a day. How many days in a row?';
  }

  @override
  String get personalGoalUnit => 'days in a row';

  @override
  String get personalGoalPopular => 'Recommended';

  @override
  String personalGoalCommit(int days) {
    return 'I\'ll do $days days';
  }

  @override
  String get personalGoalMeaning3 => 'A first taste';

  @override
  String get personalGoalMeaning3Line => 'Enough to see if it\'s for you.';

  @override
  String get personalGoalMeaning7 => 'One full week';

  @override
  String get personalGoalMeaning7Line => 'Seven days, thirty-five cards.';

  @override
  String get personalGoalMeaning14 => 'Two full weeks';

  @override
  String get personalGoalMeaning14Line => 'Fourteen days, seventy cards.';

  @override
  String get personalGoalMeaning30 => 'One full month';

  @override
  String get personalGoalMeaning30Line =>
      'Thirty days, a hundred and fifty cards.';

  @override
  String personalGoalCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new things you\'ll know',
      one: '1 new thing you\'ll know',
    );
    return '$_temp0';
  }

  @override
  String get paywallWhyWorkTitle => 'At work,\nnobody fools you.';

  @override
  String get paywallWhyWorkMark => 'fools';

  @override
  String get paywallWhyCuriousTitle => 'Curious,\nand hard to fool.';

  @override
  String get paywallWhyCuriousMark => 'fool.';

  @override
  String get paywallWhyImpressTitle => 'The best story.\nAnd it’s true.';

  @override
  String get paywallWhyImpressMark => 'true.';

  @override
  String streakGoalKept(int goal) {
    return '$goal in a row: your goal, kept.';
  }

  @override
  String streakGoalToGo(int goal, int left) {
    return 'Your goal is $goal in a row. $left to go.';
  }

  @override
  String get moreLikeThis => 'More like this';

  @override
  String moreOfSubject(String subject) {
    return 'More $subject';
  }

  @override
  String lessOfSubject(String subject) {
    return 'Less $subject';
  }

  @override
  String get notifPreTitle => 'Your five, right on time';

  @override
  String get notifPreLine =>
      'One notification a day with the question waiting for you. You can change the time in Profile.';

  @override
  String get notifPreYes => 'Turn on';

  @override
  String get notifPreNotNow => 'Not now';

  @override
  String placePillNear(String place) {
    return 'Near $place';
  }

  @override
  String placePillIn(String place) {
    return 'In $place';
  }

  @override
  String get newsAllOfToday => 'All of today';

  @override
  String get newsTodaysNews => 'Today\'s news';

  @override
  String get newsOverview => 'Overview';

  @override
  String get newsExplainSimply => 'Explain simply';

  @override
  String get newsTwoSides => 'Two sides';

  @override
  String get newsHowWeGotHere => 'How we got here';

  @override
  String get newsListen => 'Listen';

  @override
  String get newsListenAll => 'Listen to all';

  @override
  String newsMinutes(int n) {
    return '$n min';
  }

  @override
  String newsDeskToday(String desk) {
    return '$desk today';
  }

  @override
  String newsStories(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n stories',
      one: '1 story',
    );
    return '$_temp0';
  }

  @override
  String get newsSeeAll => 'See all';

  @override
  String get newsLead => 'Lead';

  @override
  String get newsMoreLikeThis => 'More stories like this?';

  @override
  String get newsSourcesChecked => 'Every claim checked against them';

  @override
  String get profileTipTitle => 'Make it yours';

  @override
  String get profileTipLine =>
      'In Profile you can change your subjects, pick the skills you want to build, and move your reminder.';

  @override
  String get profileTipOpen => 'Open Profile';

  @override
  String get profileTipLater => 'Later';

  @override
  String get profileTipEyebrow => 'In Profile';

  @override
  String get notifPreNow => 'now';

  @override
  String get profileTipShort => 'All of this, yours to change in Profile.';

  @override
  String get profileTipSubjects => 'Subjects';

  @override
  String get profileTipSkills => 'Skills';

  @override
  String get profileTipReminder => 'Reminder';

  @override
  String get profileGuideTitle => 'Here\'s where you tune Astute';

  @override
  String get profileGuideLine =>
      'Your subjects and skills below. Your reminder behind the gear.';

  @override
  String get profileGuideClose => 'Close';

  @override
  String get learnTitle => 'Learn';

  @override
  String get learnLine =>
      'From ten minutes to an hour: pick by the time you have.';

  @override
  String get learnMiniTitle => 'Courses';

  @override
  String get learnMiniLine => 'One theme in ten cards, easy to hard.';

  @override
  String get learnMiniDuration => '10 cards · ~10 min';

  @override
  String learnLevel(int n) {
    return 'Level $n';
  }

  @override
  String get learnCoursesTitle => 'Courses';

  @override
  String get learnCoursesLine => 'Long lessons to read, listen to and watch.';

  @override
  String learnCourseDuration(int n, int minutes) {
    return '$n lessons · $minutes min';
  }

  @override
  String get learnBooksTitle => 'Books';

  @override
  String get learnBooksLine => 'A whole book in about 15 minutes.';

  @override
  String get learnBookDuration => '~15 min · read or listen';

  @override
  String get learnContinueCourse => 'Continue with the course';

  @override
  String get learnSeeAll => 'See all';

  @override
  String get learnMiniKicker => 'Course';

  @override
  String get learnCourseKicker => 'A course on this theme';

  @override
  String coverMiniLabel(int n) {
    return 'Course · $n cards';
  }

  @override
  String get coverCourseLabel => 'Course';

  @override
  String signingInWithMethod(String method) {
    return 'Signing you in with $method…';
  }

  @override
  String get signInVeilDone => 'You’re in';

  @override
  String get signInVeilLine => 'Keeping your days safe';

  @override
  String get tfWhy => 'Why';

  @override
  String get tfRightShort => 'Right.';

  @override
  String tfWrongShort(String side) {
    return 'It\'s $side.';
  }

  @override
  String get fiveIntroHead => 'Five questions. Five subjects. One score.';

  @override
  String get fiveIntroLine =>
      'The same five for everyone today. Answer, lock it in, and see where you stand.';

  @override
  String get fiveIntroMinutes => 'About 2 min';

  @override
  String fiveIntroPoints(int max) {
    return '$max points';
  }

  @override
  String fiveIntroPlayers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n players so far',
      one: '1 player so far',
    );
    return '$_temp0';
  }

  @override
  String fiveIntroStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days in a row',
      one: '1 day in a row',
    );
    return '$_temp0';
  }

  @override
  String get fiveStart => 'Play';

  @override
  String fiveResume(int n, int total) {
    return 'Carry on · $n of $total';
  }

  @override
  String fiveVerdict(String right) {
    String _temp0 = intl.Intl.selectLogic(right, {
      '0': 'A tough five today.',
      '1': 'One right. Tomorrow brings five more.',
      '2': 'Two right. Not bad at all.',
      '3': 'Three right. Solid.',
      '4': 'Four right. Sharp.',
      '5': 'All five. Flawless.',
      'other': '$right right.',
    });
    return '$_temp0';
  }

  @override
  String get fiveReview => 'Review';

  @override
  String get fiveScore => 'Score';

  @override
  String paywallFreeFirst(int n) {
    return 'First $n';
  }

  @override
  String get xwTitle => 'The day\'s crossword';

  @override
  String get xwTile => 'Crossword';

  @override
  String get xwSkill => 'Recall';

  @override
  String get xwAsks => 'Today\'s news, in a small grid.';

  @override
  String get xwRules =>
      'A small crossword made each morning from the day\'s news: every answer is a word from one of the stories, and every clue is the story\'s own sentence. It measures how much of what you read stays with you.';

  @override
  String get xwHow =>
      'Answers are four to eight letters, without spaces or accents.';

  @override
  String get xwMadeFrom => 'Made from';

  @override
  String get xwEvergreen =>
      'Today\'s news is thin, so today\'s grid is made of things that stay true.';

  @override
  String xwWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return '$_temp0';
  }

  @override
  String xwStoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories',
      one: '1 story',
    );
    return '$_temp0';
  }

  @override
  String get xwAcross => 'Across';

  @override
  String get xwDown => 'Down';

  @override
  String xwClueHead(int number, String direction) {
    return '$number $direction';
  }

  @override
  String get xwClues => 'Clues';

  @override
  String get xwReveal => 'Reveal';

  @override
  String get xwRevealHint => 'Reveal a letter, a word or the grid';

  @override
  String get xwDelete => 'Delete';

  @override
  String get xwPrev => 'Previous clue';

  @override
  String get xwNext => 'Next clue';

  @override
  String get xwCheck => 'Check';

  @override
  String get xwCheckHint => 'Check a letter, a word or the grid';

  @override
  String get xwCheckLine =>
      'Wrong letters are marked. The answers stay hidden.';

  @override
  String get xwRevealLine => 'Each letter shown is counted.';

  @override
  String get xwThisLetter => 'This letter';

  @override
  String get xwThisWord => 'This word';

  @override
  String get xwWholeGrid => 'The whole grid';

  @override
  String xwOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Not quite: $count letters are off.',
      one: 'Not quite: 1 letter is off.',
    );
    return '$_temp0';
  }

  @override
  String xwCheckOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count letters are off.',
      one: '1 letter is off.',
    );
    return '$_temp0';
  }

  @override
  String get xwCheckFine => 'All right so far.';

  @override
  String get xwCheckEmpty => 'Nothing to check yet.';

  @override
  String xwChecked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wrong letters were pointed out.',
      one: '1 wrong letter was pointed out.',
    );
    return '$_temp0';
  }

  @override
  String get xwMarked => 'marked wrong';

  @override
  String xwSolved(String time) {
    return 'Solved in $time';
  }

  @override
  String get xwClean => 'Every square your own.';

  @override
  String get xwFromNews => 'Every word was in today\'s news.';

  @override
  String xwHelped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Solved, with $count letters shown.',
      one: 'Solved, with 1 letter shown.',
    );
    return '$_temp0';
  }

  @override
  String get xwTime => 'Time';

  @override
  String get xwShown => 'Letters shown';

  @override
  String get xwWords => 'Words';

  @override
  String get xwStories => 'The stories in it';

  @override
  String xwSquare(int row, int column, String letter) {
    return 'Row $row, column $column, $letter';
  }

  @override
  String get xwEmpty => 'empty';

  @override
  String get newsWeek => 'This week';

  @override
  String get newsWeekTitle => 'The week in news';

  @override
  String newsWeekInMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Your week in $n minutes',
      one: 'Your week in a minute',
    );
    return '$_temp0';
  }

  @override
  String newsWeekCount(int stories, int themes) {
    String _temp0 = intl.Intl.pluralLogic(
      stories,
      locale: localeName,
      other: '$stories stories',
      one: '1 story',
    );
    String _temp1 = intl.Intl.pluralLogic(
      themes,
      locale: localeName,
      other: '$themes themes',
      one: '1 theme',
    );
    return '$_temp0 in $_temp1';
  }

  @override
  String newsWeekSoFar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days of news so far',
      one: '1 day of news so far',
    );
    return '$_temp0';
  }

  @override
  String get newsWeekListen => 'Listen to the briefing';

  @override
  String get newsWeekIntro => 'Your week in the news.';

  @override
  String get newsWeekOutro =>
      'That was your week. Every story is in the app whenever you want more.';

  @override
  String get newsWeekEmptyTitle => 'Your week is still being written';

  @override
  String get newsWeekEmptyBody =>
      'Each morning\'s paper adds to it. Come back in a day or two for the whole week, told in a few minutes.';

  @override
  String get newsWeekTop => 'The biggest stories';

  @override
  String get newsWeekOpen => 'Read the recap';

  @override
  String storyCardKind(int n) {
    return 'Story · $n frames';
  }

  @override
  String get storyCardPlay => 'Tap to play';

  @override
  String get todayCoverFull => 'Full screen';

  @override
  String get todayCoverStory => 'Story';

  @override
  String get todayCoverStart => 'Start';

  @override
  String get todayCoverPlay => 'Play';

  @override
  String get todayCoverHint => 'Opens full screen';

  @override
  String get todayFullContinue => 'Continue';

  @override
  String get playerPlaying => 'PLAYING';

  @override
  String get playerPreparing => 'PREPARING';

  @override
  String get playerPaused => 'PAUSED';

  @override
  String get playerContinueListening => 'CONTINUE LISTENING';

  @override
  String get playerPlayingFromQueue => 'PLAYING FROM YOUR QUEUE';

  @override
  String get playerPlayingFromCourse => 'PLAYING FROM COURSE';

  @override
  String get playerSpeed => 'Speed';

  @override
  String get playerSleep => 'Sleep';

  @override
  String get sharpenCheckEyebrow => 'Use it';

  @override
  String get sharpenCheckRight => 'Right';

  @override
  String get sharpenCheckNotQuite => 'Not quite';

  @override
  String get sharpenExerciseEyebrow => 'This week';

  @override
  String get sharpenExerciseTake => 'I\'ll do it';

  @override
  String get sharpenExerciseTaken => 'On your list this week';

  @override
  String get sharpenExerciseDone => 'Mark as done';

  @override
  String get sharpenExerciseDoneSaid => 'Done. Well kept.';

  @override
  String get sharpenTakeawayTitle => 'What you take away';

  @override
  String get sharpenTakeawayLine =>
      'Pick a line or write your own. It stays in your profile.';

  @override
  String get sharpenTakeawayHint => 'In your own words';

  @override
  String get sharpenTakeawayKeep => 'Keep it';

  @override
  String get sharpenTakeawayKept => 'Kept in your profile';

  @override
  String sharpenReviewEyebrow(String title) {
    return 'Back from $title';
  }

  @override
  String get sharpenTakeawaysProfile => 'What you took away';

  @override
  String paywallTrustLine(String date) {
    return 'Cancel before $date and pay nothing';
  }

  @override
  String get paywallRemindNote =>
      'We’ll remind you 2 days before your trial ends';

  @override
  String get paywallGetTitle => 'What you get';

  @override
  String get paywallFaqTitle => 'Questions';

  @override
  String get paywallFaqIncludeQ => 'What does Astute+ include?';

  @override
  String get paywallFaqIncludeA =>
      'All five cards chosen for you. An AI assistant that explains any card, then tests you. Every course. The books in 15 minutes each, to read or listen to. A weekly note on where you slip.';

  @override
  String get paywallFaqRefundQ => 'Can I get a refund?';

  @override
  String get paywallFaqRefundA =>
      'On iPhone, ask Apple: it decides. On Android, ask Google, or write to us.';

  @override
  String get paywallFaqForgetQ => 'What if I forget to cancel?';

  @override
  String get paywallFaqForgetA =>
      'If your phone lets Astute send notifications, we remind you two days before a free trial ends. If you’re charged anyway, you can still ask Apple or Google for a refund.';

  @override
  String get paywallFaqCancelQ => 'How do I cancel?';

  @override
  String get paywallFaqCancelA =>
      'Any time, in your store’s subscriptions: on iPhone in Settings, under your name, then Subscriptions; on Android in the Play Store, under Payments & subscriptions. Or in the app: Profile → Settings → Manage subscription.';

  @override
  String get paywallFaqBeginnerQ => 'Is it for beginners?';

  @override
  String get paywallFaqBeginnerA =>
      'Yes. The cards start at your level and follow how you answer, and every card explains itself. No background needed.';

  @override
  String get paywallFaqMissQ => 'What if I miss a day?';

  @override
  String get paywallFaqMissA =>
      'Nothing is lost. The days you read stay there to open again, and tomorrow’s cards are waiting. There’s nothing to catch up on.';

  @override
  String get paywallReviewsTitle => 'What readers say';

  @override
  String get paywallReviewSource => 'Google Play';

  @override
  String paywallReviewTranslated(String language) {
    return 'Translated from $language';
  }

  @override
  String get paywallLangItalian => 'Italian';

  @override
  String get paywallTlToday => 'Today';

  @override
  String get paywallTlTodayLine =>
      'Full access: every card, course and book unlocked';

  @override
  String get paywallTlRemindLine => 'We remind you';

  @override
  String get paywallTlAlmostLine => 'Your trial is almost over';

  @override
  String get paywallTlStartLine =>
      'Your plan starts, unless you cancelled at least 24 hours before';

  @override
  String paywallHeroTitle(String month) {
    return 'Sharper by $month';
  }

  @override
  String paywallHeroPlan(String subjects) {
    return 'Your plan: $subjects · 5 cards a day';
  }

  @override
  String get paywallHeroPlanPlain => 'Your plan: 5 cards a day, at your level';

  @override
  String paywallFinishBy(String date) {
    return 'Finish your path by $date';
  }

  @override
  String get paywallBilledMonthly => 'billed every month';

  @override
  String paywallCancelBefore(String date) {
    return 'Cancel 24 hours before $date, pay nothing';
  }

  @override
  String paywallTryFor(String price) {
    return 'Try for $price';
  }

  @override
  String get paywallContinue => 'Continue';

  @override
  String get paywallTrialHowTitle => 'How your free trial works';

  @override
  String get paywallCompareTitle => 'Free vs Astute+';

  @override
  String get paywallCompareFree => 'Free';

  @override
  String get paywallCompareDaily => 'Five cards a day';

  @override
  String get paywallCompareWeekly => 'This week’s books';

  @override
  String get libraryTitle => 'Library';

  @override
  String libraryBooks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n books',
      one: '1 book',
    );
    return '$_temp0';
  }

  @override
  String get libraryMyList => 'Saved';

  @override
  String get libraryStarted => 'Started';

  @override
  String get libraryFinished => 'Finished';

  @override
  String get libraryEmptyMyList =>
      'Save a book from its page to read it later.';

  @override
  String get libraryEmptyStarted => 'Books you begin show up here.';

  @override
  String get libraryEmptyFinished => 'Books you read to the end show up here.';

  @override
  String get libraryBrowseBooks => 'Browse the books';

  @override
  String libraryProfileValue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n books on your list',
      one: '1 book on your list',
      zero: 'Your books and cards',
    );
    return '$_temp0';
  }

  @override
  String get bookAddToList => 'Save to my list';

  @override
  String get bookRemoveFromList => 'Remove from my list';

  @override
  String get bookAddedToList => 'Saved to your list';

  @override
  String get bookRemovedFromList => 'Removed from your list';

  @override
  String sjKicker(String subject) {
    return 'Your $subject journey';
  }

  @override
  String sjIdeasIn(int n, String subject) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ideas learned in $subject',
      one: 'idea learned in $subject',
    );
    return '$_temp0';
  }

  @override
  String get sjRight => 'Right';

  @override
  String get sjThisWeek => 'This week';

  @override
  String get sjToReview => 'To review';

  @override
  String get sjWeeks => 'Your last eight weeks';

  @override
  String get sjWeeksLine => 'Ideas learned each week';

  @override
  String sjWeeksEmpty(String subject) {
    return 'Read a few $subject cards and your weeks fill in here.';
  }

  @override
  String sjLessons(int done, int total) {
    return '$done of $total lessons';
  }

  @override
  String get sjContinue => 'Continue';

  @override
  String get sjFinished => 'Finished';

  @override
  String sjReviewDue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ideas to review',
      one: 'One idea to review',
    );
    return '$_temp0';
  }

  @override
  String get sjReviewLine => 'Answer them again before they fade.';

  @override
  String sjLockedTitle(String subject) {
    return 'See your whole $subject journey';
  }

  @override
  String sjLockedLine(String subject) {
    return 'Every step of the path, your accuracy, your weeks, and what to review before it fades. All of it in $subject.';
  }

  @override
  String get sjUnlock => 'Unlock with Astute+';

  @override
  String coursesIndexLine(int subjects, int courses) {
    return '$subjects subjects · $courses courses';
  }

  @override
  String coursesSubjectLine(int courses, int lessons) {
    String _temp0 = intl.Intl.pluralLogic(
      courses,
      locale: localeName,
      other: '$courses courses',
      one: 'One course',
    );
    return '$_temp0 · $lessons lessons';
  }

  @override
  String get voiceLimitEyebrow => 'Listening';

  @override
  String get voiceLimitFreeTitle => 'That\'s today\'s free listening';

  @override
  String get voiceLimitFreeBody =>
      'The free plan reads a few stories and lessons aloud each day. With Astute+ you can keep listening.';

  @override
  String get voiceLimitFreeAction => 'Keep listening with Astute+';

  @override
  String get voiceLimitNotNow => 'Not now';

  @override
  String get voiceLimitPlusTitle => 'That\'s plenty of listening for today';

  @override
  String voiceLimitPlusBody(String when) {
    return 'Listening is back $when. Everything is still here to read.';
  }

  @override
  String voiceLimitAtTime(String time) {
    return 'at $time';
  }

  @override
  String voiceLimitTomorrowAt(String time) {
    return 'tomorrow at $time';
  }

  @override
  String get voiceLimitOk => 'Got it';

  @override
  String get voiceUnavailableTitle => 'Listening isn\'t available right now';

  @override
  String get voiceUnavailableBody =>
      'Try again in a little while. Every story and lesson is here to read meanwhile.';

  @override
  String get voiceOfflineTitle => 'Can\'t reach Astute right now';

  @override
  String get voiceOfflineBody => 'Check your connection, then tap play again.';

  @override
  String get voiceTomorrowTitle => 'Listening is back tomorrow';

  @override
  String get voiceTomorrowBody =>
      'This connection has had a lot of listening today. Every story and lesson is here to read meanwhile.';

  @override
  String get coursesEmptyTitle => 'Courses are on their way';

  @override
  String get coursesEmptyLine =>
      'Long courses to read and listen to are being written. The courses and the books are ready now.';

  @override
  String get lessonSources => 'Sources';

  @override
  String get lessonKindRead => 'Read';

  @override
  String get lessonKindListen => 'Listen';

  @override
  String get lessonKindWatch => 'Watch';

  @override
  String coursesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n courses',
      one: '1 course',
    );
    return '$_temp0';
  }

  @override
  String lessonsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lessons',
      one: '1 lesson',
    );
    return '$_temp0';
  }

  @override
  String partsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n parts',
      one: '1 part',
    );
    return '$_temp0';
  }

  @override
  String lessonsDoneOf(int done, int total) {
    return '$done of $total lessons done';
  }

  @override
  String doneOf(int done, int total) {
    return '$done of $total done';
  }

  @override
  String hoursLabel(int h) {
    return '$h h';
  }

  @override
  String hoursMinutesLabel(int h, int m) {
    return '$h h $m min';
  }

  @override
  String get courseStart => 'Start the course';

  @override
  String get courseStartAgain => 'Start again';

  @override
  String courseContinueLesson(int n) {
    return 'Continue · Lesson $n';
  }

  @override
  String get courseListenRest => 'Listen to the rest';

  @override
  String get courseListenAll => 'Listen to the course';

  @override
  String coursePart(int n) {
    return 'Part $n';
  }

  @override
  String lessonNumberA11y(String title, int n) {
    return '$title, lesson $n';
  }

  @override
  String get lessonDoneA11y => 'done';

  @override
  String get lessonLockedA11y => 'locked';

  @override
  String get lessonLockedFirst => 'Finish the lesson before this one first.';

  @override
  String lessonOfTotal(int n, int total) {
    return 'Lesson $n of $total';
  }

  @override
  String get lessonFinishCourse => 'Finish the course';

  @override
  String get lessonDoneNext => 'Done, next';

  @override
  String get lessonListen => 'Listen to this lesson';

  @override
  String get audioForward15 => 'Forward 15 seconds';

  @override
  String get renewCancelIos =>
      'Renews automatically. Cancel any time in Settings.';

  @override
  String get renewCancelAndroid =>
      'Renews automatically. Cancel any time in Google Play.';

  @override
  String learnForShelf(String skill) {
    return 'To learn: $skill';
  }

  @override
  String get learnForLine => 'Cards for what you want to learn.';

  @override
  String get libraryForYou => 'For you';

  @override
  String get threePicked => 'Picked for you today. About a minute.';

  @override
  String get slotTitle => 'Today\'s pick';

  @override
  String get slotSame => 'The same for everyone today.';

  @override
  String get slotPicked => 'Picked for you today.';

  @override
  String get slotOpen => 'Open';

  @override
  String get slotWatch => 'Watch';

  @override
  String slotHead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n questions. One score.',
      one: 'One question. One score.',
    );
    return '$_temp0';
  }

  @override
  String get messageHide => 'Hide this message';

  @override
  String get messageOpen => 'Open';

  @override
  String get messageNotNow => 'Not now';

  @override
  String get playerBack15 => 'Back 15 seconds';

  @override
  String get playerForward15 => 'Forward 15 seconds';

  @override
  String get archiveSearchEvery => 'Search every card';

  @override
  String get crowdTitle => 'How readers answered';

  @override
  String get crowdTodayTitle => 'How today\'s players answered';

  @override
  String get crowdSidesTitle => 'What others say';

  @override
  String crowdRight(int pct) {
    return '$pct% got it right';
  }

  @override
  String crowdAnswers(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count answers',
      one: '1 answer',
    );
    return '$_temp0';
  }

  @override
  String crowdPlayers(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count players today',
      one: '1 player today',
    );
    return '$_temp0';
  }

  @override
  String crowdFewSoFar(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count readers have answered so far.',
      one: '1 reader has answered so far.',
    );
    return '$_temp0';
  }

  @override
  String crowdPct(int pct) {
    return '$pct%';
  }

  @override
  String get crowdYou => 'You';

  @override
  String get crowdRightAnswer => 'Right answer';

  @override
  String get crowdAnswerMark => 'Answer';

  @override
  String crowdMedian(String value) {
    return 'Middle guess: $value';
  }

  @override
  String crowdAverage(String value) {
    return 'Average guess: $value';
  }

  @override
  String crowdSameSide(int pct) {
    return '$pct% took your side';
  }

  @override
  String get crowdTooLow => 'Too low';

  @override
  String get crowdTooHigh => 'Too high';

  @override
  String subjLevelNode(int n) {
    return 'Level $n';
  }

  @override
  String subjLevelToNext(int n, int next) {
    return '$n points to level $next';
  }

  @override
  String subjLevelRead(String subject) {
    return 'Read $subject';
  }

  @override
  String get subjLevelDone => 'Done';

  @override
  String subjLevelUpLine(String subject, int n) {
    return '$subject, level $n';
  }

  @override
  String subjLevelUpTitle(String tier) {
    return 'You\'re $tier.';
  }

  @override
  String get subjLevelUpGo => 'Continue';

  @override
  String get subjTier1 => 'Curious';

  @override
  String get subjTier2 => 'Keen';

  @override
  String get subjTier3 => 'Expert';

  @override
  String get subjTier4 => 'Scholar';

  @override
  String get subjTier5 => 'Master';

  @override
  String cardLevelChip(int n) {
    return 'LV. $n';
  }

  @override
  String dayEndKicker(String day, int n) {
    return '$day · $n cards';
  }

  @override
  String dayEndAll(String w, int n) {
    String _temp0 = intl.Intl.selectLogic(w, {
      'three': 'You read all three.',
      'four': 'You read all four.',
      'five': 'You read all five.',
      'six': 'You read all six.',
      'other': 'You read all $n.',
    });
    return '$_temp0';
  }

  @override
  String dayEndSome(int read, int n) {
    return '$read of $n cards read.';
  }

  @override
  String dayEndRowLevel(int n) {
    return 'lv. $n';
  }

  @override
  String dayEndNextLine(int n, String subject) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more points in $subject',
      one: 'One more point in $subject',
    );
    return '$_temp0';
  }

  @override
  String dayEndNextTier(String tier) {
    return 'and you\'re $tier.';
  }

  @override
  String dayEndNextLevel(int n) {
    return 'and you reach level $n.';
  }

  @override
  String get dayEndGo => 'See you tomorrow';

  @override
  String get improvingKickerFirst => 'Your first week';

  @override
  String get improvingKicker => 'These last days';

  @override
  String improvingTitle(String subject) {
    return 'You\'re answering better in $subject.';
  }

  @override
  String get improvingTitleAll => 'You\'re answering better.';

  @override
  String get improvingOutOf => 'out of 10';

  @override
  String improvingDelta(int n, String day) {
    return '+$n since $day';
  }

  @override
  String get improvingCaption => 'right answers, these last days';

  @override
  String get improvingToday => 'Today';

  @override
  String get improvingAlso => 'Here too';

  @override
  String improvingRowOutOf(int n) {
    return '$n of 10';
  }

  @override
  String get improvingGo => 'Continue';

  @override
  String get weekGoalKicker => 'This week';

  @override
  String weekGoalTitle(String w) {
    String _temp0 = intl.Intl.selectLogic(w, {
      'zero': 'No days yet.',
      'one': 'One day of seven.',
      'two': 'Two days of seven.',
      'three': 'Three days of seven.',
      'four': 'Four days of seven.',
      'five': 'Five days of seven.',
      'six': 'Six days of seven.',
      'other': 'Seven days of seven.',
    });
    return '$_temp0';
  }

  @override
  String weekGoalNeed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more days and the week is full.',
      one: 'One more day and the week is full.',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalFull => 'Goal met for the week.';

  @override
  String get weekGoalMissed => 'This one won\'t fill now. Monday starts fresh.';

  @override
  String get weekGoalToday => 'today';

  @override
  String weekGoalRun(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n full weeks in a row',
      one: 'One full week',
      zero: 'No full week yet',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalRunNext => 'This one can be the next.';

  @override
  String weekGoalJollies(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days off. ',
      one: '1 day off. ',
      zero: 'No days off yet. ',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalJollyHow =>
      'Each covers a missed day. You earn one every full week.';

  @override
  String get weekGoalGo => 'Continue';

  @override
  String weekGoalNudgeTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'From tomorrow, $n days to a full week',
      one: 'One day to a full week',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalNudgeBody => 'Tomorrow, five cards will do.';

  @override
  String get journeyChapterWeekGoal => 'The week\'s goal';

  @override
  String get journeyChapterLevels => 'Levels';

  @override
  String get lessHintTitle => 'Not for you?';

  @override
  String lessHintBody(String subject) {
    return 'Drag it down. From tomorrow, fewer $subject cards.';
  }

  @override
  String get lessHintOk => 'Got it';

  @override
  String lessToast(String subject) {
    return 'Fewer $subject cards';
  }

  @override
  String get lessToastWhen => 'From tomorrow';

  @override
  String understoodLess(String subject) {
    return 'Less $subject.';
  }

  @override
  String understoodMonth(int after, int before) {
    return 'From tomorrow, about $after a month instead of $before. Your other subjects fill the gap.';
  }

  @override
  String get understoodOk => 'Sounds good';

  @override
  String get understoodChange => 'Change the mix';

  @override
  String get suggestEyebrow => 'This week';

  @override
  String suggestLine(int n, String genre) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'You read $n cards on $genre to the end.',
      one: 'You read one card on $genre to the end.',
    );
    return '$_temp0';
  }

  @override
  String suggestMore(String genre) {
    return 'More $genre';
  }

  @override
  String get suggestNo => 'No thanks';

  @override
  String suggestDone(String genre) {
    return 'More $genre from tomorrow';
  }

  @override
  String get skillsHubTitle => 'Skills';

  @override
  String get skillsHubLine => 'Not what you know: what you can do.';

  @override
  String get skillsHubTop => 'Your strongest';

  @override
  String skillsHubWeek(String n) {
    return '$n this week';
  }

  @override
  String get skillsHubPick => 'Choose what to train';

  @override
  String get skillMoves => 'What it trains';

  @override
  String skillMoveRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cards read',
      one: '1 card read',
      zero: 'Still to discover',
    );
    return '$_temp0';
  }

  @override
  String get skillCards => 'Cards';

  @override
  String get skillBooks => 'Books to train it';

  @override
  String get skillBooksStart => 'Start here';

  @override
  String get skillTodayDone => 'Today\'s training is done.';

  @override
  String get skillTodayMore => 'Keep training';

  @override
  String get skillMoveNew => 'Not tried yet';

  @override
  String get skillTrain => 'Train for 5 minutes';

  @override
  String get areaCanDo => 'What you\'ll be able to do';

  @override
  String get areaContinue => 'Continue the path';

  @override
  String get areaStart => 'Start the path';

  @override
  String get areaStepDone => 'Done';

  @override
  String get firstPairsTitle => 'Which would you open?';

  @override
  String get firstPairsBody => 'Tap the one that pulls you. Four quick picks.';

  @override
  String get firstPairsNeither => 'Neither';

  @override
  String get firstMirrorTitle => 'Here\'s what we got about you';

  @override
  String firstMirrorLoves(String subjects) {
    return 'You\'re drawn to $subjects.';
  }

  @override
  String get firstMirrorOpen => 'You\'re open to everything, so we start wide.';

  @override
  String get firstMirrorToday =>
      'Your five for today are built on that. They get closer to you every day you read.';

  @override
  String get firstMirrorWhen => 'When suits you tomorrow?';

  @override
  String get firstMirrorFix => 'Not me. Change it';

  @override
  String get skillsPickLine => 'Pick what you want to get better at.';

  @override
  String get sixthMore => 'It doesn’t end at five.';

  @override
  String get sixthMoreLine => 'New cards and books are waiting in Explore.';

  @override
  String get goalsTitle => 'Courses';

  @override
  String get goalsLine => 'One goal each, step by step.';

  @override
  String goalStep(int n) {
    return 'Step $n';
  }

  @override
  String get goalFirst => 'Where are you now?';

  @override
  String get goalFirstLine => 'Three questions before you start';

  @override
  String get goalProve => 'Prove it';

  @override
  String get goalProveLine => 'New questions, no help';

  @override
  String get goalStart => 'Start';

  @override
  String get goalGoOn => 'Continue';

  @override
  String get goalUnlock => 'Unlock every course';

  @override
  String get goalFreeLine => 'The first course you start is free, all of it.';

  @override
  String goalScore(int n, int m) {
    return '$n of $m';
  }

  @override
  String get goalBefore => 'Before';

  @override
  String get goalNow => 'Now';

  @override
  String get goalNotYet => 'Not there yet.';

  @override
  String get goalNotYetLine =>
      'Go over the steps again, then try new questions.';

  @override
  String get goalAgain => 'Go over it again';

  @override
  String get goalNext => 'Choose the next course';

  @override
  String get goalReached => 'Goal reached';

  @override
  String get goalSaid => 'Your first answer';

  @override
  String get goalTry => 'Try it';

  @override
  String get goalLater => 'A week later';

  @override
  String get goalLaterLine => 'To see if it stayed with you';

  @override
  String get goalKept => 'It stayed with you.';

  @override
  String get hardTitle => 'Most people get this wrong';

  @override
  String get hardLine => 'Do you?';

  @override
  String get hardRight => 'got it right';

  @override
  String get journeySaySure => 'How sure you say you are';

  @override
  String get journeyAreRight => 'How often you are right';

  @override
  String get newsAsk => 'Ask about this story';

  @override
  String get newsAskMatters => 'Why does it matter?';

  @override
  String get newsAskNext => 'What happens next?';

  @override
  String get newsAskMe => 'What changes for me?';

  @override
  String get newsAskMore => 'Ask something else…';

  @override
  String get newsAskNote => 'Written by AI from this story. It can be wrong.';

  @override
  String lessonUpNext(int n, int total) {
    return 'Next · Lesson $n of $total';
  }

  @override
  String firstDayOfGoal(String n, String goal) {
    return '$n of $goal';
  }

  @override
  String get aiWordsTitle => 'OK to send it to Claude?';

  @override
  String get aiWordsBody =>
      'What you write goes to Claude, Anthropic’s AI, without your name. For the weekly note, your week’s numbers do too. Change your mind any time: Profile → Settings.';

  @override
  String get aiWordsYes => 'Yes, send it';

  @override
  String get aiWordsRow => 'Questions to AI';

  @override
  String get aiWordsRowLine =>
      'What you write to the assistant, and your week’s numbers for the weekly note, go to Claude, Anthropic’s AI. Never your name.';

  @override
  String get perkListenTitle => 'Listen instead of reading';

  @override
  String get perkListenLine =>
      'The day’s five and the books, read aloud in English, even with the screen locked.';

  @override
  String paywallFiveDiff(int n) {
    return 'Free, $n of the 5 are chosen for you. With Astute+, all 5.';
  }

  @override
  String get paywallListenTitle => 'Listen to all five,\nevery day.';

  @override
  String get paywallListenMark => 'all five,';

  @override
  String get paywallListenLine =>
      'Free, the first of the day. With Astute+, all five, and the books.';

  @override
  String get paywallAskTitle => 'Have any card\nexplained.';

  @override
  String get paywallAskMark => 'explained.';

  @override
  String get paywallAskLine =>
      'An AI answers: put simply, from both sides, or your own question.';

  @override
  String get paywallBooksTitle => 'Every book,\nin 15 minutes.';

  @override
  String get paywallBooksMark => '15 minutes.';

  @override
  String get paywallBooksLine =>
      'Free, this week’s books. With Astute+, all of them, to read or listen to.';

  @override
  String get restoreShort => 'Restore';

  @override
  String get termsShort => 'Terms';

  @override
  String get privacyShort => 'Privacy';

  @override
  String get playerOptions => 'More';

  @override
  String get playerAtEnd => 'At end';

  @override
  String get playerAtTheEnd => 'At the end';

  @override
  String get playerQueue => 'Queue';

  @override
  String get playerUpNext => 'Playing next';

  @override
  String get playerNothingNext => 'Nothing after this';

  @override
  String playerItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get playerAutoplay => 'Autoplay';

  @override
  String get playerPlayNow => 'Play now';

  @override
  String get playerPlayNext => 'Play next';

  @override
  String get playerRemove => 'Remove from queue';

  @override
  String get playerRestart => 'Play from the start';

  @override
  String get playerQueueEmpty => 'Add lessons with “Play next”.';

  @override
  String get playerCourseEnds => 'The course ends here.';

  @override
  String get playerStarted => 'started';

  @override
  String get playerSleepTimer => 'Sleep timer';

  @override
  String playerStopsIn(String time) {
    return 'Stops in $time';
  }

  @override
  String get playerSleepLine => 'It fades out and keeps your place.';

  @override
  String get playerSleepOff => 'Off';

  @override
  String get playerSleepTurnOff => 'Turn off';

  @override
  String get playerMinUnit => 'min';

  @override
  String get playerHourUnit => 'hour';

  @override
  String playerMinutesSaid(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get playerHourSaid => '1 hour';

  @override
  String get playerEndLesson => 'End of this lesson';

  @override
  String get playerEndPart => 'End of this part';

  @override
  String get playerEndPartShort => 'End of part';

  @override
  String playerLessonIn(int n, String course) {
    return 'Lesson $n · $course';
  }

  @override
  String get courseInProgress => 'IN PROGRESS';

  @override
  String get cardHint => 'HINT';

  @override
  String get recordShareTitle => 'Share your record';

  @override
  String get recordSharePrivate => 'Nobody else can see your answers';

  @override
  String get recordCardHead => 'MY RECORD';

  @override
  String recordSaid(String pct) {
    return 'I said I was $pct sure.';
  }

  @override
  String recordRight(String pct) {
    return 'I was right $pct of the time.';
  }

  @override
  String recordEven(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Calibrated within $n points',
      one: 'Calibrated within 1 point',
    );
    return '$_temp0';
  }

  @override
  String recordOver(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n points overconfident',
      one: '1 point overconfident',
    );
    return '$_temp0';
  }

  @override
  String recordUnder(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n points underconfident',
      one: '1 point underconfident',
    );
    return '$_temp0';
  }

  @override
  String recordCalls(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n calls',
      one: '1 call',
    );
    return '$_temp0';
  }

  @override
  String recordMissing(String what) {
    return 'Still missing: $what';
  }

  @override
  String recordShareWords(String calls, int said, int right, String verdict) {
    return 'My judgement, measured over $calls:\n\nI said I was $said% sure.\nI was right $right% of the time.\n$verdict.\n\nHow close would yours be?';
  }

  @override
  String get notifyDailyName => 'Daily cards';

  @override
  String get notifyDailyLine => 'The nudge that your five are ready.';

  @override
  String get notifyVoiceName => 'Lessons read aloud';

  @override
  String get notifyVoiceLine => 'What is playing, with its controls.';

  @override
  String get firstDaysTitle => 'Your first days';

  @override
  String get firstDaysBest => 'The best card so far';

  @override
  String get firstOfferPlusLineAi =>
      'All five cards chosen for you, every course, books in 15 minutes, and an assistant for every card.';

  @override
  String get skillsAskLine =>
      'Explore will have cards and books for it. You can change it any time in Profile.';

  @override
  String get sixthCourseFree => 'Your first course is free.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String pathChapterOf(int n, int total) {
    return 'Chapter $n of $total';
  }

  @override
  String pathStepsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String pathMoreSteps(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more steps',
      one: '1 more step',
    );
    return '$_temp0';
  }

  @override
  String pathQuestionsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n questions',
      one: '1 question',
    );
    return '$_temp0';
  }

  @override
  String get pathCheck => 'Check yourself';

  @override
  String get pathWalked => 'You’ve finished this path.';

  @override
  String get pathFreeNote => 'The first step of every path is free.';

  @override
  String get pathOpenAll => 'Open every path';

  @override
  String get pathStepDone => 'Step done.';

  @override
  String get pathChapterDone => 'Chapter done.';

  @override
  String get pathBack => 'Back to the path';

  @override
  String pathStepMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more cards in this step',
      one: 'One more card in this step',
    );
    return '$_temp0';
  }

  @override
  String get pathStepMoreLine =>
      'With Astute+ every path is yours, from the first step to the last.';

  @override
  String get pathCheckAll => 'All of it stayed with you.';

  @override
  String get pathCheckMost => 'Most of it stayed with you.';

  @override
  String get pathCheckSome =>
      'Some of it slipped away. Read the chapter again, then try other questions.';

  @override
  String get pathCheckAgain => 'Try other questions';

  @override
  String get yourPaths => 'Your paths';

  @override
  String get everyPath => 'Every path';

  @override
  String get booksAndCourses => 'Books & courses';

  @override
  String get craftingFive => 'Choosing your first five…';

  @override
  String get giftEndRight => 'answers right';

  @override
  String giftEndSubjects(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'subjects',
      one: 'subject',
    );
    return '$_temp0';
  }

  @override
  String get giftLossBooks =>
      'The week’s free books and your first course. The others stay with Astute+.';

  @override
  String get topTenTitle => 'Astute’s top ten';

  @override
  String get topTenLine => 'The ten we’d show a friend first.';

  @override
  String get topTenLineMonday =>
      'The ten we’d show a friend first. New every Monday.';

  @override
  String get topTenAllRead => 'All ten read.';

  @override
  String get topTenAllReadMonday => 'All ten read. Ten new ones on Monday.';

  @override
  String dailyTomorrow(String what) {
    return 'Tomorrow: $what';
  }

  @override
  String pathFirst(String step) {
    return 'First, $step.';
  }

  @override
  String get pathFirstLine =>
      'On the free plan, each step opens once you finish the one before it. With Astute+ you can skip ahead.';

  @override
  String get pathSkipAhead => 'Skip ahead with Astute+';

  @override
  String get booksOfTheWeek => 'Books of the week';

  @override
  String get booksNewMonday => 'New ones every Monday';

  @override
  String threeGotWrong(int wrong, String said, String of) {
    String _temp0 = intl.Intl.pluralLogic(
      wrong,
      locale: localeName,
      other: '$said of $of got this wrong',
      zero: 'Everyone else got this right too',
    );
    return '$_temp0';
  }

  @override
  String threeGotWrongToo(int wrong, String said, String of) {
    String _temp0 = intl.Intl.pluralLogic(
      wrong,
      locale: localeName,
      other: '$said of $of got this wrong too',
      zero: 'Everyone else got this right',
    );
    return '$_temp0';
  }

  @override
  String threeCloserThan(int beaten, String said, String of) {
    String _temp0 = intl.Intl.pluralLogic(
      beaten,
      locale: localeName,
      other: 'Closer than $said of $of',
      zero: 'Everyone else was closer',
    );
    return '$_temp0';
  }

  @override
  String get threeAmongFirst => 'You’re among the first to answer today';

  @override
  String get widgetStreakTitle => 'Day streak';

  @override
  String get nudgeAnswerTitle => 'The answer is in';

  @override
  String get trialEndEyebrow => 'Your free days have ended';

  @override
  String courseNextIn(String subject) {
    return 'Next in $subject';
  }

  @override
  String get courseAnother => 'Choose another';

  @override
  String get pathLabel => 'Path';

  @override
  String chaptersCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n chapters',
      one: '1 chapter',
    );
    return '$_temp0';
  }

  @override
  String pathStepOf(int at, int of) {
    return 'Step $at of $of';
  }

  @override
  String get pathNextStep => 'Next step';

  @override
  String get startPartTastes => 'Your tastes';

  @override
  String get startPartTaste => 'A first taste';

  @override
  String get startPartRhythm => 'Your rhythm';

  @override
  String get startPartBegin => 'Your start';

  @override
  String get startGoOn => 'Continue';

  @override
  String get startLater => 'Later';

  @override
  String get startOpenTitle =>
      'Two minutes, and you know\nmore than yesterday.';

  @override
  String get startOpenLine => 'Cards chosen for you, every day.';

  @override
  String get startWhyCuriosityLine => 'Know how things work';

  @override
  String get startWhyWorkLine => 'Think and decide better';

  @override
  String get startWhySocial => 'Instead of scrolling';

  @override
  String get startWhySocialLine => 'Two minutes better spent';

  @override
  String get startWhyCuriosityEcho =>
      'First, the questions that *stay with you*.';

  @override
  String get startWhyWorkEcho => 'First, economics, decisions and *people*.';

  @override
  String get startWhyImpressEcho => 'First, the stories *worth telling*.';

  @override
  String get startWhySocialEcho =>
      'Five cards, and that’s it. *No endless feed.*';

  @override
  String startThreeTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Pick the three you love',
      two: 'Pick the two you love',
      one: 'Pick the one you love',
    );
    return '$_temp0';
  }

  @override
  String startThreeLeft(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'One more',
      '2': 'Two more',
      '3': 'Pick three',
      'other': 'Pick $n',
    });
    return '$_temp0';
  }

  @override
  String get startLevelTitle => 'How much do you know?';

  @override
  String get startLevelLine => 'We’ll start from where you are.';

  @override
  String get startLevelZero => 'From zero';

  @override
  String get startLevelSome => 'A little';

  @override
  String get startLevelLots => 'A lot';

  @override
  String get startPlayTitle => 'Your turn';

  @override
  String get startTurnTitle => 'Tap it to turn it';

  @override
  String get startPlayTooTitle => 'Try this one too';

  @override
  String startForLoved(String subject) {
    return 'Chosen for you: $subject';
  }

  @override
  String get startForSurprise => 'Chosen to surprise you';

  @override
  String get startLikeTitle => 'Like it? Press and hold';

  @override
  String get startLikeLine => 'More like it will come.';

  @override
  String get startSwipeTitle => 'Now swipe left';

  @override
  String get startSwipeLine => 'The next one comes up.';

  @override
  String get startDownTitle => 'Not for you? Throw it down';

  @override
  String get startDownLine => 'You’ll see fewer like it.';

  @override
  String get startLastTitle => 'The last one is all yours';

  @override
  String get startFreeTitle => 'Whenever you like, go on';

  @override
  String get startFreeLine => 'Swipe, hold or throw it down: up to you.';

  @override
  String get startMoreTitle => 'More like it will come';

  @override
  String startMoreLine(String subject) {
    return 'More $subject among your five.';
  }

  @override
  String get startLessToast => 'You’ll see fewer like it';

  @override
  String startKeptTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Three new things, already yours',
      two: 'Two new things, already yours',
      one: 'One new thing, already yours',
    );
    return '$_temp0';
  }

  @override
  String startKeptSeconds(int s) {
    return 'It took you $s seconds.';
  }

  @override
  String startKeptMinutes(int m, int s) {
    return 'It took you $m min $s s.';
  }

  @override
  String get startKeptLine => 'Three cards, three things that stay.';

  @override
  String get startKeptYear => 'new things in a year,\nwith five cards a day';

  @override
  String get startBookTitle => 'Which would you open tonight?';

  @override
  String get startBookLine => 'The heart of a real book, in a few minutes.';

  @override
  String get startBookNone => 'Pick one';

  @override
  String get startBookKeep => 'Keep it for later';

  @override
  String startBookMeta(String title, int n) {
    return '$title · $n min';
  }

  @override
  String get startSkillsTitle => 'What do you want to train?';

  @override
  String get startSkillsLine => 'Up to three. Change them whenever you like.';

  @override
  String get startSkillsNone => 'Pick at least one';

  @override
  String startSkillsEcho(String skill) {
    return '*$skill*: cards and books in Explore.';
  }

  @override
  String get startBrakeTitle => 'What usually stops you?';

  @override
  String get startBrakeLine => 'Tap one: the answer is right here.';

  @override
  String get startBrakeTime => 'I’m short on time';

  @override
  String get startBrakeTimeLine => 'My days are already full';

  @override
  String get startBrakeTimeSaid => 'Two minutes is enough.';

  @override
  String get startBrakeTimeWhy => 'Five cards, and you’re done for the day.';

  @override
  String get startBrakeWhere => 'I don’t know where to start';

  @override
  String get startBrakeWhereLine => 'Too many things, no order';

  @override
  String get startBrakeWhereSaid => 'Start here.';

  @override
  String get startBrakeWhereWhy => 'One step at a time, in the right order.';

  @override
  String get startBrakeStop => 'I start, then I stop';

  @override
  String get startBrakeStopLine => 'It lasts a week';

  @override
  String get startBrakeStopSaid => 'Miss a day? Your streak holds.';

  @override
  String get startBrakeStopWhy => 'A freeze covers the gap for you.';

  @override
  String get startBrakeForget => 'Then I forget it all';

  @override
  String get startBrakeForgetLine => 'The next day it’s gone';

  @override
  String get startBrakeForgetSaid => 'What you miss comes back.';

  @override
  String startBrakeForgetWhy(int a, int b, int c) {
    return 'After $a, $b and $c days, until you know it.';
  }

  @override
  String startSteps(int n, String subject) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n steps of $subject, in order',
      one: '1 step of $subject, in order',
    );
    return '$_temp0';
  }

  @override
  String startDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get startWhenTitle => 'When do you usually read?';

  @override
  String get startWhenLine => 'One notification a day, at that time.';

  @override
  String get startWhenBreak => 'Break';

  @override
  String startWhenRemind(String time) {
    return 'Remind me at $time';
  }

  @override
  String get startGoalLine => 'Two minutes a day. For how many in a row?';

  @override
  String get startGoalEasy => 'Easy';

  @override
  String get startGoalSerious => 'Serious';

  @override
  String get startGoalIntense => 'Intense';

  @override
  String startGoalEcho(int n, int m) {
    return '*$n new things*, in $m minutes all told.';
  }

  @override
  String startGoalEchoHour(int n) {
    return '*$n new things*, in an hour all told.';
  }

  @override
  String get startGoalHold => 'Press and hold: I promise';

  @override
  String get startGoalHolding => 'Keep holding…';

  @override
  String get startGoalAlmost => 'Almost there…';

  @override
  String get startPromisedTitle => 'Promised.';

  @override
  String startPromisedLine(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '3': 'Three days, two minutes a day.',
      '7': 'Seven days, two minutes a day.',
      '14': 'Fourteen days, two minutes a day.',
      '30': 'Thirty days, two minutes a day.',
      'other': '$n days, two minutes a day.',
    });
    return '$_temp0';
  }

  @override
  String get startMakingTitle => 'Choosing for you…';

  @override
  String get startMakingLine => 'From what you told me.';

  @override
  String get startReadyTitle => 'Your start is ready';

  @override
  String get startReadyCuriosity => 'Questions that stay with you, every day.';

  @override
  String get startReadyWork => 'Things you can use tomorrow, every day.';

  @override
  String get startReadyImpress => 'Stories for the dinner table, every day.';

  @override
  String get startReadySocial => 'Five cards a day, and that’s it.';

  @override
  String get startReadyPlain => 'A start with a bit of everything.';

  @override
  String get startReadyFive => 'Your five for today';

  @override
  String startReadyRead(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '0': 'The first ones',
      '1': 'One already read',
      '2': 'Two already read',
      '3': 'Three already read',
      'other': '$n already read',
    });
    return '$_temp0';
  }

  @override
  String startReadyStep(String subject) {
    return '$subject, step 1';
  }

  @override
  String get startReadySilent => 'Off';

  @override
  String get startSaveTitle => 'Save your start';

  @override
  String get startSaveLine => 'Change phone, and it’s all still here.';

  @override
  String get startPassSince => 'Since';

  @override
  String get startPassGoal => 'Goal';

  @override
  String get startBackTitle => 'Pick up where you left off';

  @override
  String get startBackLine => 'No questions: it’s all as you left it.';

  @override
  String get startOfferTitle => 'Try all of *Astute+*';

  @override
  String startOfferLine(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '7': 'Seven days free.',
      '14': 'Fourteen days free.',
      'other': '$n days free.',
    });
    return '$_temp0';
  }

  @override
  String get startOfferCards => 'All five chosen for you';

  @override
  String get startOfferCardsLine => 'Every day, from the subjects you love';

  @override
  String startOfferBooks(int n) {
    return '$n books in a few minutes';
  }

  @override
  String startOfferBooksLine(String title) {
    return 'Start with $title';
  }

  @override
  String get startOfferPaths => 'Every path, to the end';

  @override
  String startOfferPathsLine(int n, String subject) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n steps of $subject alone',
      one: '1 step of $subject alone',
    );
    return '$_temp0';
  }

  @override
  String get startOfferAsk => 'An assistant on every card';

  @override
  String get startOfferAskLine => 'Ask, and it explains it better';

  @override
  String get startOfferFreezes => 'More freezes for your streak';

  @override
  String get startOfferFreezesLine => 'Miss a day, and you don’t start over';

  @override
  String get startOfferMisses => 'What you miss comes back';

  @override
  String get startOfferMissesLine => 'Among your five, until you know it';

  @override
  String get startOfferTodayLine => 'Everything opens';

  @override
  String get startOfferWarn => 'We let you know';

  @override
  String get startOfferPay => 'First payment';

  @override
  String startOfferPrice(String price, String month) {
    return 'Then *$price a year*, $month a month.\nCancel any time.';
  }

  @override
  String startOfferPriceOnly(String price) {
    return 'Then *$price a year*.\nCancel any time.';
  }

  @override
  String startOfferStart(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Start the $n free days',
      one: 'Start the free day',
    );
    return '$_temp0';
  }

  @override
  String startGiftTitle(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'A day, on us',
      '7': 'A week, on us',
      'other': '$n days, on us',
    });
    return '$_temp0';
  }

  @override
  String get startGiftLine => 'All of Astute+. No card, no renewal.';

  @override
  String startGiftUntil(String date) {
    return 'Until *$date*.\nThen your five stay free.';
  }

  @override
  String get startGiftGo => 'Let’s begin';

  @override
  String get startBackStreak => 'Your streak';

  @override
  String get startBackStreakSafe => 'Safe';

  @override
  String get startBackBooks => 'Your books';

  @override
  String get startBackBooksHere => 'All here';

  @override
  String get startInEnglish => 'For now, the cards are in English.';

  @override
  String get startOpenTwentyLine => 'You pick the ones you love.';

  @override
  String get startGoalSteady => 'Steady';

  @override
  String get startReadyEvery => 'Every day';

  @override
  String get startReadyDaily => '5 cards, 2 minutes';

  @override
  String get pathWhole => 'The whole path';

  @override
  String get pathWhereYouAre => 'Back to where you are';

  @override
  String get pathNextTopic => 'Next topic';

  @override
  String pathTopicOf(int n, int total) {
    return 'Topic $n of $total';
  }

  @override
  String get lessonDraft => 'This lesson is still being written.';

  @override
  String startTopics(int n, String subject) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n topics of $subject, in order',
      one: '1 topic of $subject, in order',
    );
    return '$_temp0';
  }

  @override
  String get startLevelZeroDoes => 'We start from the basics.';

  @override
  String get startLevelSomeDoes => 'A bit of everything.';

  @override
  String get startLevelLotsDoes => 'The less obvious first.';

  @override
  String get startMinutesTitle => 'How much time a day?';

  @override
  String get startMinutesCards => 'Your five cards';

  @override
  String get startMinutesCardsLine => 'Two minutes, and you’re done.';

  @override
  String get startMinutesBook => 'Five cards and a book’s idea';

  @override
  String get startMinutesBookLine => 'One idea a day, a book a week.';

  @override
  String get startMinutesCourse => 'Five cards, an idea, a lesson';

  @override
  String get startMinutesCourseLine =>
      'Ten minutes, and a subject takes shape.';

  @override
  String startGoalEchoHours(int n, int h) {
    return '*$n new things*, in $h hours all told.';
  }

  @override
  String startPromisedMinutes(int n, int m) {
    return '$n days, $m minutes a day.';
  }

  @override
  String startSkillCard(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'decisions': 'Decide\nbetter',
      'money': 'Handle\nmoney',
      'people': 'Read\npeople',
      'talk': 'Speak\nwell',
      'fakes': 'Spot\nfakes',
      'focus': 'Stay\nfocused',
      'other': '$key',
    });
    return '$_temp0';
  }

  @override
  String get startProofTitle => 'Why it works';

  @override
  String get startProofLine => 'What you still know after a week.';

  @override
  String get startProofRead => 'if you read it again';

  @override
  String get startProofTested => 'if you test yourself';

  @override
  String get startProofSaid => 'Here the cards ask you first.';

  @override
  String get startProofSource =>
      'Roediger and Karpicke, Psychological Science, 2006';

  @override
  String get startFoundTitle => 'How did you find us?';

  @override
  String get startFoundLine => 'One tap, and it helps us a lot.';

  @override
  String startFoundBy(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'friend': 'From a\nfriend',
      'video': 'In a\nvideo',
      'store': 'In the\napp store',
      'search': 'By\nsearching',
      'press': 'Article\nor podcast',
      'elsewhere': 'Somewhere\nelse',
      'other': '$key',
    });
    return '$_temp0';
  }
}
