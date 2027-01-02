import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('ru'),
    Locale('tr'),
    Locale('zh'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Astute'**
  String get appName;

  /// No description provided for @plusName.
  ///
  /// In en, this message translates to:
  /// **'Astute+'**
  String get plusName;

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @tabExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get tabExplore;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @couldNotSignInCarryOn.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in with {label}. You can carry on without an account.'**
  String couldNotSignInCarryOn(String label);

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String streakDays(int n);

  /// No description provided for @freezeKeptStreak.
  ///
  /// In en, this message translates to:
  /// **'A freeze kept the streak'**
  String get freezeKeptStreak;

  /// No description provided for @countWord.
  ///
  /// In en, this message translates to:
  /// **'{n, select, 1{one} 2{two} 3{three} 4{four} 5{five} 6{six} 7{seven} 8{eight} 9{nine} 10{ten} other{{n}}}'**
  String countWord(String n);

  /// The finished day's title at the top of Today, once the day's five are read: which day of the reader's run of days this is (the streak). Set as Today's own title is while the five are read, so keep it as short.
  ///
  /// In en, this message translates to:
  /// **'Day {n}'**
  String dayTitle(int n);

  /// No description provided for @shelfEyebrow.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S {word}'**
  String shelfEyebrow(String word);

  /// No description provided for @tapToFlip.
  ///
  /// In en, this message translates to:
  /// **'TAP TO FLIP'**
  String get tapToFlip;

  /// No description provided for @shareThisCard.
  ///
  /// In en, this message translates to:
  /// **'Share this card'**
  String get shareThisCard;

  /// No description provided for @removeFromSaved.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get removeFromSaved;

  /// No description provided for @saveThisPill.
  ///
  /// In en, this message translates to:
  /// **'Save this card'**
  String get saveThisPill;

  /// No description provided for @shareThisPill.
  ///
  /// In en, this message translates to:
  /// **'Share this card'**
  String get shareThisPill;

  /// The share sheet's main button: sends the card's picture.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @cardOf.
  ///
  /// In en, this message translates to:
  /// **'Card {k} of {n}'**
  String cardOf(int k, int n);

  /// One line under the finished day's cards, never two, when tomorrow's first card is not known: how long until the next five open. when is a compact time, already formatted: "3 h 50", "25 min".
  ///
  /// In en, this message translates to:
  /// **'Tomorrow\'s five · in {when}'**
  String tomorrowsFiveOpenIn(String when);

  /// One line under the finished day's cards, never two: the subject of tomorrow's first card, and how long until the next five open. when is a compact time, already formatted (journeyHoursMinutes or journeyMinutes): "3 h 50", "25 min". Keep it as short as the English.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow: {topic} · in {when}'**
  String topicOpensTomorrow(String topic, String when);

  /// No description provided for @exploreTodaysBest.
  ///
  /// In en, this message translates to:
  /// **'Explore today\'s best'**
  String get exploreTodaysBest;

  /// The action on the card after the fifth for a reader the store will still give the free trial. {days} is the trial's length, as the store has it.
  ///
  /// In en, this message translates to:
  /// **'Try {days} days free'**
  String magicUnlock(int days);

  /// The same action for a reader who has already had the free trial, which the store gives once.
  ///
  /// In en, this message translates to:
  /// **'Get Astute+'**
  String get getPlus;

  /// No description provided for @nothingInYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing in {subject} yet.'**
  String nothingInYet(String subject);

  /// No description provided for @here.
  ///
  /// In en, this message translates to:
  /// **'here'**
  String get here;

  /// No description provided for @todaysShelf.
  ///
  /// In en, this message translates to:
  /// **'Today\'s shelf'**
  String get todaysShelf;

  /// No description provided for @sameForEveryone.
  ///
  /// In en, this message translates to:
  /// **'The same for everyone, and only today'**
  String get sameForEveryone;

  /// No description provided for @becauseSitsAtFull.
  ///
  /// In en, this message translates to:
  /// **'Because {name} sits at full'**
  String becauseSitsAtFull(String name);

  /// No description provided for @olderFromTurnedUp.
  ///
  /// In en, this message translates to:
  /// **'Older cards from the subjects you turned up'**
  String get olderFromTurnedUp;

  /// No description provided for @moreOn.
  ///
  /// In en, this message translates to:
  /// **'More on {name}'**
  String moreOn(String name);

  /// No description provided for @subjectReadMost.
  ///
  /// In en, this message translates to:
  /// **'The subject you have read most of'**
  String get subjectReadMost;

  /// No description provided for @monthOf.
  ///
  /// In en, this message translates to:
  /// **'A month of {name}'**
  String monthOf(String name);

  /// No description provided for @somewhereToStart.
  ///
  /// In en, this message translates to:
  /// **'Somewhere to start that is not today'**
  String get somewhereToStart;

  /// No description provided for @searchEveryCard.
  ///
  /// In en, this message translates to:
  /// **'Search every card'**
  String get searchEveryCard;

  /// No description provided for @nothingForYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing for “{query}” yet.'**
  String nothingForYet(String query);

  /// No description provided for @matching.
  ///
  /// In en, this message translates to:
  /// **'{n} matching'**
  String matching(int n);

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @theArchive.
  ///
  /// In en, this message translates to:
  /// **'The archive'**
  String get theArchive;

  /// No description provided for @results.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 result} other{{n} results}}'**
  String results(int n);

  /// No description provided for @cardsTapADay.
  ///
  /// In en, this message translates to:
  /// **'{n} cards. Tap a day to open it.'**
  String cardsTapADay(int n);

  /// No description provided for @whatYouHaveCovered.
  ///
  /// In en, this message translates to:
  /// **'What you have covered'**
  String get whatYouHaveCovered;

  /// No description provided for @searchNCards.
  ///
  /// In en, this message translates to:
  /// **'Search {n} cards'**
  String searchNCards(int n);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @nCards.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 card} other{{n} cards}}'**
  String nCards(int n);

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @noPillsMatchFilter.
  ///
  /// In en, this message translates to:
  /// **'No cards match that filter yet.'**
  String get noPillsMatchFilter;

  /// No description provided for @nothingForTryTopic.
  ///
  /// In en, this message translates to:
  /// **'Nothing for “{query}”. Try a topic instead.'**
  String nothingForTryTopic(String query);

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @removedFromSaved.
  ///
  /// In en, this message translates to:
  /// **'Removed from saved.'**
  String get removedFromSaved;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @nothingKeptYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing kept yet'**
  String get nothingKeptYet;

  /// No description provided for @nInTopic.
  ///
  /// In en, this message translates to:
  /// **'{n} in {topic}'**
  String nInTopic(int n, String topic);

  /// No description provided for @keepTheOnesYoullUse.
  ///
  /// In en, this message translates to:
  /// **'Keep the ones you\'ll actually use'**
  String get keepTheOnesYoullUse;

  /// No description provided for @backToTodaysFive.
  ///
  /// In en, this message translates to:
  /// **'Back to today\'s five'**
  String get backToTodaysFive;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @yourWeek.
  ///
  /// In en, this message translates to:
  /// **'Your week'**
  String get yourWeek;

  /// No description provided for @nothingThisWeekYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing this week yet. Five cards start it.'**
  String get nothingThisWeekYet;

  /// No description provided for @keptDaysOfSeven.
  ///
  /// In en, this message translates to:
  /// **'Kept — {days} days of seven.'**
  String keptDaysOfSeven(int days);

  /// No description provided for @daysOfSevenFiveKeeps.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day of seven.} other{{days} days of seven.}} Five keeps the week.'**
  String daysOfSevenFiveKeeps(int days);

  /// No description provided for @howSureAgainstHowRight.
  ///
  /// In en, this message translates to:
  /// **'How sure, against how right'**
  String get howSureAgainstHowRight;

  /// No description provided for @sureAndWrong.
  ///
  /// In en, this message translates to:
  /// **'Sure, and wrong'**
  String get sureAndWrong;

  /// No description provided for @worthGoingBackTo.
  ///
  /// In en, this message translates to:
  /// **'The ones worth going back to. Being wrong about something you were sure of is the only cheap way to find out what you actually believe.'**
  String get worthGoingBackTo;

  /// No description provided for @whereThisIsGoing.
  ///
  /// In en, this message translates to:
  /// **'Where this is going'**
  String get whereThisIsGoing;

  /// No description provided for @ofNRight.
  ///
  /// In en, this message translates to:
  /// **'of {n} right'**
  String ofNRight(int n);

  /// No description provided for @sayHowSureOnMore.
  ///
  /// In en, this message translates to:
  /// **'Say how sure you are on a few more and the app will tell you what that confidence is worth.'**
  String get sayHowSureOnMore;

  /// No description provided for @confidenceOff.
  ///
  /// In en, this message translates to:
  /// **'Your confidence was {gap} points off what you actually knew.'**
  String confidenceOff(int gap);

  /// No description provided for @confidenceClosing.
  ///
  /// In en, this message translates to:
  /// **'Your confidence was {gap} points off, against {before} last week. It is closing.'**
  String confidenceClosing(int gap, int before);

  /// No description provided for @confidenceOpened.
  ///
  /// In en, this message translates to:
  /// **'Your confidence was {gap} points off, against {before} last week. It opened up.'**
  String confidenceOpened(int gap, int before);

  /// No description provided for @nextRung.
  ///
  /// In en, this message translates to:
  /// **'Next: {name}'**
  String nextRung(String name);

  /// No description provided for @youSaidPercentSure.
  ///
  /// In en, this message translates to:
  /// **'You said {n}% sure'**
  String youSaidPercentSure(int n);

  /// No description provided for @rungName.
  ///
  /// In en, this message translates to:
  /// **'{id, select, day_one{Day one} reading{Reading} answering{Answering} saying_how_sure{Saying how sure} calibrated{Calibrated} holding{Holding} sharp{Sharp} other{{id}}}'**
  String rungName(String id);

  /// No description provided for @rungClaim.
  ///
  /// In en, this message translates to:
  /// **'{id, select, day_one{Everybody starts here.} reading{The habit has started.} answering{You commit before you turn the card over.} saying_how_sure{You put a number on what you think you know.} calibrated{What you say you know, you know.} holding{It stays with you weeks later.} sharp{Sure when you should be, and right when you are.} other{{id}}}'**
  String rungClaim(String id);

  /// No description provided for @stepRead.
  ///
  /// In en, this message translates to:
  /// **'{n} more cards to read'**
  String stepRead(int n);

  /// No description provided for @stepAnswer.
  ///
  /// In en, this message translates to:
  /// **'{n} more cards to answer'**
  String stepAnswer(int n);

  /// No description provided for @stepJudge.
  ///
  /// In en, this message translates to:
  /// **'{n} more answers with how sure you are'**
  String stepJudge(int n);

  /// No description provided for @stepHold.
  ///
  /// In en, this message translates to:
  /// **'{n} more cards to hold'**
  String stepHold(int n);

  /// No description provided for @stepGap.
  ///
  /// In en, this message translates to:
  /// **'your confidence is {gap} points off — {target} does it'**
  String stepGap(int gap, int target);

  /// No description provided for @stepBeforeJudged.
  ///
  /// In en, this message translates to:
  /// **'{n} more answers before the app will judge your confidence'**
  String stepBeforeJudged(int n);

  /// No description provided for @stepThenRung.
  ///
  /// In en, this message translates to:
  /// **'{step} → {name}'**
  String stepThenRung(String step, String name);

  /// No description provided for @rungOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{at} / {of}'**
  String rungOfTotal(int at, int of);

  /// The name of one of the levels of the reader's Astute score (scoreTitle), from where everybody starts (curiosity) to the top (acumen): a quality of good thinking. A noun, never an adjective, so it never has to agree with the reader's gender. Shown big on the full-screen moment a level is reached, and small in Your journey. Each level is a step up from the one before: observation, method, judgement, insight, discernment, acumen. Avoid a word that also reads as a warning (Italian 'Attenzione', Polish 'Uwaga').
  ///
  /// In en, this message translates to:
  /// **'{id, select, curiosity{Curiosity} observation{Observation} method{Method} judgement{Judgement} insight{Insight} discernment{Discernment} acumen{Acumen} other{{id}}}'**
  String scoreLevel(String id);

  /// Over the level's name on the full-screen moment a new level of the Astute score is reached, and on the picture it is shared as. Shown in capitals. Quiet and plain, never an exclamation.
  ///
  /// In en, this message translates to:
  /// **'New level'**
  String get levelUpTitle;

  /// On the full-screen moment a new level is reached, under the score: what got the reader there. skill is the name of the skill whose score rose most in the last seven days (skillName); n is how far it rose, signed and formatted: "+34".
  ///
  /// In en, this message translates to:
  /// **'Your biggest gain this week: {skill}, {n}'**
  String levelUpGain(String skill, String n);

  /// On the full-screen moment a new level is reached, in place of levelUpGain when no skill rose this week: how many answers the Astute score stands on.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One answer so far.} other{{n} answers so far.}}'**
  String levelUpAnswers(int n);

  /// Your journey, small, beside the Astute score: over the name of the level the reader has reached (scoreLevel). One short word, shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get levelLabel;

  /// Your journey, small, beside the level the reader has reached: how many points of the Astute score the next level is away. level is the next level's name (scoreLevel).
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 point to {level}} other{{n} points to {level}}}'**
  String levelPointsTo(int n, String level);

  /// Your journey, small, in place of levelPointsTo for a new reader: a level needs ten answers behind the score, and this says how many more answers the next level needs. level is the next level's name (scoreLevel).
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 answer to {level}} other{{n} answers to {level}}}'**
  String levelAnswersTo(int n, String level);

  /// Your journey, small, in place of levelPointsTo once the reader has reached the last level: there is no next one.
  ///
  /// In en, this message translates to:
  /// **'The top level'**
  String get levelTop;

  /// Title of the sheet that sends the picture of a level just reached, as the day's is sent (shareDayTitle).
  ///
  /// In en, this message translates to:
  /// **'Share your level'**
  String get levelShareTitle;

  /// No description provided for @signOutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutQuestion;

  /// No description provided for @signOutBody.
  ///
  /// In en, this message translates to:
  /// **'Your streak, saved cards and record stay on your account. This clears them from this device.'**
  String get signOutBody;

  /// Profile row that deletes the reader's account (Apple requires it in the app).
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// The same row while the deletion runs.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account…'**
  String get deletingAccount;

  /// Title of the confirmation before deleting the account.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountQuestion;

  /// The delete-account dialog. {store} is apple on an iPhone, google on Android, other elsewhere: where the subscription, which deleting does not cancel, is managed.
  ///
  /// In en, this message translates to:
  /// **'Your account and its backup are deleted for good, and this device starts again from the beginning. This does not cancel Astute+: {store, select, apple{a subscription is managed in your App Store settings.} google{a subscription is managed in Google Play, under Payments & subscriptions.} other{a subscription is managed in the store you bought it from.}}'**
  String deleteAccountBody(String store);

  /// The destructive button of that confirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete for good'**
  String get deleteAccountConfirm;

  /// Shown once the account is gone.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get accountDeleted;

  /// Shown when the deletion failed.
  ///
  /// In en, this message translates to:
  /// **'The account could not be deleted. Try again in a moment.'**
  String get couldNotDeleteAccount;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signedInRecordOnAccount.
  ///
  /// In en, this message translates to:
  /// **'Signed in. Your streak and record are on your account now.'**
  String get signedInRecordOnAccount;

  /// No description provided for @couldNotSignInWith.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in with {label}.'**
  String couldNotSignInWith(String label);

  /// No description provided for @signInNotAvailableBuild.
  ///
  /// In en, this message translates to:
  /// **'Signing in is not available on this build.'**
  String get signInNotAvailableBuild;

  /// No description provided for @startOverQuestion.
  ///
  /// In en, this message translates to:
  /// **'Start over?'**
  String get startOverQuestion;

  /// No description provided for @startOverBody.
  ///
  /// In en, this message translates to:
  /// **'Wipes everything on this device — streak, saved cards, answers, your judgement record, topics and plan — and reopens the intro.'**
  String get startOverBody;

  /// No description provided for @wipeIt.
  ///
  /// In en, this message translates to:
  /// **'Wipe it'**
  String get wipeIt;

  /// No description provided for @yourRecord.
  ///
  /// In en, this message translates to:
  /// **'Your record'**
  String get yourRecord;

  /// Profile, the tile at the top that goes to Today: its title, the day's five cards. As the widget and the shared day call them.
  ///
  /// In en, this message translates to:
  /// **'Today\'s five'**
  String get profileTodayFive;

  /// Profile, the Today tile while the day is under way: how many of the day's cards are read, of how many. Short: it ends the tile's title row, after profileTodayFive.
  ///
  /// In en, this message translates to:
  /// **'{read} of {of}'**
  String profileTodayOf(int read, int of);

  /// Profile, the Today tile before any of the day's cards is read: how many there are to read. Short: it ends the tile's title row. Once all are read the tile says todaySeeAgain instead.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 to read} other{{n} to read}}'**
  String profileTodayToRead(int n);

  /// Profile, under 'Your journey', beside the Astute score: what the journey holds, the reader's scores over time. On the free plan the row also carries the Astute+ mark and opens the plans.
  ///
  /// In en, this message translates to:
  /// **'All your scores, week by week'**
  String get profileJourneyScores;

  /// Profile, one of three numbers in a row (score, days in a row, cards read): the label under the number of days in a row the reader finished their five. The number is shown above it, not in it.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{day in a row} other{days in a row}}'**
  String profileInARowLabel(int n);

  /// Profile, small capitals over what the last seven days added to the Astute score, with a bar for each of those days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get profileWeekTitle;

  /// Profile, beside the large number of points the last seven days added to the Astute score (+24): the word for points. The number is shown before it, not in it.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{point} other{points}}'**
  String profileWeekPoints(int n);

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @yourTopics.
  ///
  /// In en, this message translates to:
  /// **'Your topics'**
  String get yourTopics;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @howWellYouKnowYourself.
  ///
  /// In en, this message translates to:
  /// **'How well you know yourself'**
  String get howWellYouKnowYourself;

  /// No description provided for @journeyButtonLine.
  ///
  /// In en, this message translates to:
  /// **'Your level, the moves you keep missing, your week in questions'**
  String get journeyButtonLine;

  /// No description provided for @isTheGapClosing.
  ///
  /// In en, this message translates to:
  /// **'Is the gap closing?'**
  String get isTheGapClosing;

  /// No description provided for @movesYouKeepMissing.
  ///
  /// In en, this message translates to:
  /// **'The moves you keep missing'**
  String get movesYouKeepMissing;

  /// No description provided for @dailyNudge.
  ///
  /// In en, this message translates to:
  /// **'Daily nudge'**
  String get dailyNudge;

  /// No description provided for @everyDayAt.
  ///
  /// In en, this message translates to:
  /// **'Every day at {time}'**
  String everyDayAt(String time);

  /// No description provided for @yourFivePillsBeforeCoffee.
  ///
  /// In en, this message translates to:
  /// **'Your 5 cards, before the first coffee.'**
  String get yourFivePillsBeforeCoffee;

  /// No description provided for @browserOnlySpeaksOpen.
  ///
  /// In en, this message translates to:
  /// **'A browser can only speak while it is open, so this one needs the phone build.'**
  String get browserOnlySpeaksOpen;

  /// No description provided for @nudgeOff.
  ///
  /// In en, this message translates to:
  /// **'Nudge off.'**
  String get nudgeOff;

  /// No description provided for @nudgeOnEveryDayAt.
  ///
  /// In en, this message translates to:
  /// **'Nudge on, every day at {time}.'**
  String nudgeOnEveryDayAt(String time);

  /// No description provided for @nudgeOnSystemSaidNo.
  ///
  /// In en, this message translates to:
  /// **'Nudge on, but the system said no. Turn notifications on for Astute in settings.'**
  String get nudgeOnSystemSaidNo;

  /// No description provided for @nudgeOnNeedsPhone.
  ///
  /// In en, this message translates to:
  /// **'Nudge on. Delivery needs the phone build.'**
  String get nudgeOnNeedsPhone;

  /// No description provided for @savedN.
  ///
  /// In en, this message translates to:
  /// **'Saved · {n}'**
  String savedN(int n);

  /// Profile: the heading over Saved and Liked, the reader's own two shelves.
  ///
  /// In en, this message translates to:
  /// **'Your cards'**
  String get yourCards;

  /// Profile: under Liked while the shelf is empty, the gesture that likes a card (a long press).
  ///
  /// In en, this message translates to:
  /// **'Hold any card you like'**
  String get emptyLikedHint;

  /// Profile: under Saved while the shelf is empty, the gesture that saves a card (the bookmark on it).
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark on any card'**
  String get emptySavedHint;

  /// Profile: the Archive row's value on the free plan, whose archive shows only the last seven days (kFreeArchiveDays). Astute+ readers see how many days instead.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get lastSevenDays;

  /// Profile: the heading over Manage subscription and signing in or out.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSection;

  /// Profile: the heading over How cards are written and Usage data.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutSection;

  /// No description provided for @manageSubscription.
  ///
  /// In en, this message translates to:
  /// **'Manage subscription'**
  String get manageSubscription;

  /// No description provided for @howPillsAreWritten.
  ///
  /// In en, this message translates to:
  /// **'How we write the cards'**
  String get howPillsAreWritten;

  /// No description provided for @howTitle.
  ///
  /// In en, this message translates to:
  /// **'Every card here is written by an AI model.'**
  String get howTitle;

  /// No description provided for @howIntro.
  ///
  /// In en, this message translates to:
  /// **'We\'d rather say it up front than have you find out. Here is how a card reaches you.'**
  String get howIntro;

  /// No description provided for @howStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Written with AI'**
  String get howStep1Title;

  /// No description provided for @howStep1Line.
  ///
  /// In en, this message translates to:
  /// **'Each card is drafted to one brief: a question worth asking, an answer that says why, and one move you can use again.'**
  String get howStep1Line;

  /// How cards are written, step two: every card names its sources, and a second model reads most of them as a critic.
  ///
  /// In en, this message translates to:
  /// **'Sourced, then read by a critic'**
  String get howStep2Title;

  /// Step two, said as it is: every card names its sources, and three in four link to the original (74% of the bank, November 2026); most, not all, are read by a second model as a critic; what it cannot confirm waits on a list for a person, and that list is not empty. Do not promise that every claim is confirmed.
  ///
  /// In en, this message translates to:
  /// **'Every card names where its facts come from, and three in four link to the original, a tap away, so you can check it yourself. Most are read by a second model acting as a critic, and what it can’t confirm goes on a list for a person to check. That list isn’t empty yet.'**
  String get howStep2Line;

  /// No description provided for @howStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Five, dealt each morning'**
  String get howStep3Title;

  /// Step three: the day is dealt from the reader's subjects, cards they have not read, and a card they got right comes back later to see whether it stuck.
  ///
  /// In en, this message translates to:
  /// **'From the subjects you picked, cards you haven’t read yet. One you got right comes back later, to see if it stuck.'**
  String get howStep3Line;

  /// No description provided for @howStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Kept honest by readers'**
  String get howStep4Title;

  /// No description provided for @howStep4Line.
  ///
  /// In en, this message translates to:
  /// **'When enough readers say a card is wrong, it stops being dealt until a person has checked it.'**
  String get howStep4Line;

  /// No description provided for @howReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Found something wrong?'**
  String get howReportTitle;

  /// No description provided for @howReportLine.
  ///
  /// In en, this message translates to:
  /// **'Tap the flag next to a card\'s source to report it.'**
  String get howReportLine;

  /// The foot of How cards are written, under the way to report a card.
  ///
  /// In en, this message translates to:
  /// **'We read every report, and we’d rather fix a card than defend it.'**
  String get howFoot;

  /// The last line of How cards are written: where the books' covers come from (Open Library, a non-profit catalogue of books) and that they belong to their publishers. Keep 'Open Library' as it is.
  ///
  /// In en, this message translates to:
  /// **'Book covers via Open Library, © their publishers.'**
  String get howCoverCredit;

  /// No description provided for @signingIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get signingIn;

  /// No description provided for @signInWithApple.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple'**
  String get signInWithApple;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInWithGoogle;

  /// No description provided for @acrossNAnswersHowSure.
  ///
  /// In en, this message translates to:
  /// **'Across {n} answers you said how sure you were. Here is what happened.'**
  String acrossNAnswersHowSure(int n);

  /// No description provided for @perfectlyCalibratedLine.
  ///
  /// In en, this message translates to:
  /// **'A perfectly calibrated person is right 70% of the time when they say 70%.'**
  String get perfectlyCalibratedLine;

  /// No description provided for @notEnoughAnswersYet.
  ///
  /// In en, this message translates to:
  /// **'Not enough answers yet'**
  String get notEnoughAnswersYet;

  /// No description provided for @confidenceMatchesAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Your confidence matches your accuracy'**
  String get confidenceMatchesAccuracy;

  /// No description provided for @overconfidentBy.
  ///
  /// In en, this message translates to:
  /// **'You are overconfident by {points} points'**
  String overconfidentBy(int points);

  /// No description provided for @underconfidentBy.
  ///
  /// In en, this message translates to:
  /// **'You are underconfident by {points} points'**
  String underconfidentBy(int points);

  /// No description provided for @saidPercent.
  ///
  /// In en, this message translates to:
  /// **'Said {n}%'**
  String saidPercent(int n);

  /// No description provided for @rightPercentOf.
  ///
  /// In en, this message translates to:
  /// **'right {pct}% ({right} of {count})'**
  String rightPercentOf(int pct, int right, int count);

  /// No description provided for @moreOfThisToCome.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 more context of this to come} other{{n} more contexts of this to come}}'**
  String moreOfThisToCome(int n);

  /// No description provided for @seeEveryPrincipleWithPlus.
  ///
  /// In en, this message translates to:
  /// **'See every principle with Astute plus'**
  String get seeEveryPrincipleWithPlus;

  /// No description provided for @moreBeingTracked.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 more being tracked} other{{n} more being tracked}}'**
  String moreBeingTracked(int n);

  /// No description provided for @shareMyRecord.
  ///
  /// In en, this message translates to:
  /// **'Share my record'**
  String get shareMyRecord;

  /// No description provided for @lastCallsAgainstFirst.
  ///
  /// In en, this message translates to:
  /// **'Your last {n} calls, against your first {n}'**
  String lastCallsAgainstFirst(int n);

  /// No description provided for @closedByPoints.
  ///
  /// In en, this message translates to:
  /// **'Closed by {n} points'**
  String closedByPoints(int n);

  /// No description provided for @openedByPoints.
  ///
  /// In en, this message translates to:
  /// **'Opened by {n} points'**
  String openedByPoints(int n);

  /// No description provided for @holdingSteady.
  ///
  /// In en, this message translates to:
  /// **'Holding steady'**
  String get holdingSteady;

  /// No description provided for @measurementRunningPlus.
  ///
  /// In en, this message translates to:
  /// **'The measurement is running. Astute+ shows you which way it is going.'**
  String get measurementRunningPlus;

  /// No description provided for @firstN.
  ///
  /// In en, this message translates to:
  /// **'First {n}'**
  String firstN(int n);

  /// No description provided for @lastN.
  ///
  /// In en, this message translates to:
  /// **'Last {n}'**
  String lastN(int n);

  /// No description provided for @trackingMoreClosely.
  ///
  /// In en, this message translates to:
  /// **'Your confidence is tracking your accuracy more closely than it did.'**
  String get trackingMoreClosely;

  /// No description provided for @distanceHasGrown.
  ///
  /// In en, this message translates to:
  /// **'The distance has grown. Worth slowing down before you commit.'**
  String get distanceHasGrown;

  /// No description provided for @noRealMovementYet.
  ///
  /// In en, this message translates to:
  /// **'No real movement yet. This takes weeks, not days.'**
  String get noRealMovementYet;

  /// No description provided for @seeWhichWay.
  ///
  /// In en, this message translates to:
  /// **'SEE WHICH WAY'**
  String get seeWhichWay;

  /// No description provided for @spotOn.
  ///
  /// In en, this message translates to:
  /// **'spot on'**
  String get spotOn;

  /// No description provided for @pointsOver.
  ///
  /// In en, this message translates to:
  /// **'{n} over'**
  String pointsOver(int n);

  /// No description provided for @pointsUnder.
  ///
  /// In en, this message translates to:
  /// **'{n} under'**
  String pointsUnder(int n);

  /// No description provided for @plusNameCaps.
  ///
  /// In en, this message translates to:
  /// **'ASTUTE+'**
  String get plusNameCaps;

  /// No description provided for @trialDaysFree.
  ///
  /// In en, this message translates to:
  /// **'{days} days free'**
  String trialDaysFree(int days);

  /// No description provided for @seeThePlans.
  ///
  /// In en, this message translates to:
  /// **'See the plans'**
  String get seeThePlans;

  /// No description provided for @recordStartsToday.
  ///
  /// In en, this message translates to:
  /// **'Your record starts today.'**
  String get recordStartsToday;

  /// No description provided for @dayWord.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{day} other{days}}'**
  String dayWord(int n);

  /// No description provided for @pillReadWord.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{card read} other{cards read}}'**
  String pillReadWord(int n);

  /// No description provided for @nPillsRead.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 card read} other{{n} cards read}}'**
  String nPillsRead(int n);

  /// No description provided for @nWeeksKept.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 week kept} other{{n} weeks kept}}'**
  String nWeeksKept(int n);

  /// No description provided for @nComingBack.
  ///
  /// In en, this message translates to:
  /// **'{n} coming back'**
  String nComingBack(int n);

  /// No description provided for @nFreezesInHand.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 freeze in hand} other{{n} freezes in hand}}'**
  String nFreezesInHand(int n);

  /// No description provided for @freePlan.
  ///
  /// In en, this message translates to:
  /// **'Free plan'**
  String get freePlan;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// The come-back screen's title, under "Welcome back", for a reader whose streak lapsed: glad they are here, never what they missed.
  ///
  /// In en, this message translates to:
  /// **'Good to see you again.'**
  String get comebackTitle;

  /// Over what a lapsed streak did not take, on the come-back screen: the weeks kept, the most kept subject, the cards due back. Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'Still yours'**
  String get comebackStillYours;

  /// No description provided for @bestStreakStillRecord.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One day is} other{{n} days are}} still your record. Read today\'s five and the counter starts again from one.'**
  String bestStreakStillRecord(int n);

  /// No description provided for @stillMostKeptTopic.
  ///
  /// In en, this message translates to:
  /// **'{topic} is still your most kept topic'**
  String stillMostKeptTopic(String topic);

  /// No description provided for @cardsDueBackToday.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 card you got right is due back today} other{{n} cards you got right are due back today}}'**
  String cardsDueBackToday(int n);

  /// No description provided for @startAgainWithTodaysFive.
  ///
  /// In en, this message translates to:
  /// **'Start again with today\'s five'**
  String get startAgainWithTodaysFive;

  /// No description provided for @moveMyReminderTo.
  ///
  /// In en, this message translates to:
  /// **'Move my reminder to {time}'**
  String moveMyReminderTo(String time);

  /// No description provided for @dailyNudgeMovedTo.
  ///
  /// In en, this message translates to:
  /// **'Daily nudge moved to {time}.'**
  String dailyNudgeMovedTo(String time);

  /// Title of the sheet that asks when to remind the reader. It comes before the system's own notification prompt, which iOS shows only once.
  ///
  /// In en, this message translates to:
  /// **'When should we remind you?'**
  String get reminderAskTitle;

  /// Under the sheet's title: what the reminder is. One notification a day, each carrying a question from the reader's cards (most days the first question of that day's five).
  ///
  /// In en, this message translates to:
  /// **'One notification a day, with a question from your cards.'**
  String get reminderAskLine;

  /// On the reminder sheet, only for a reader in a free trial that will turn into a paid year: a notification also comes two days before it does.
  ///
  /// In en, this message translates to:
  /// **'We’ll remind you two days before your trial ends.'**
  String get reminderAskTrialLine;

  /// A choice on the reminder sheet, with 8:30 written beside it.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get reminderAskMorning;

  /// A choice on the reminder sheet, with 12:30 written beside it.
  ///
  /// In en, this message translates to:
  /// **'Lunchtime'**
  String get reminderAskLunch;

  /// A choice on the reminder sheet, with 19:00 written beside it.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get reminderAskEvening;

  /// A choice on the reminder sheet that opens a clock, to pick any other time.
  ///
  /// In en, this message translates to:
  /// **'Another time'**
  String get reminderAskOther;

  /// On the reminder sheet, under «Another time», where the time goes until the reader has picked one of their own: a tap opens the phone's clock. A couple of words.
  ///
  /// In en, this message translates to:
  /// **'You choose'**
  String get reminderAskPick;

  /// A note under the time on the reminder sheet that the sheet started on, because the reader tends to start reading then.
  ///
  /// In en, this message translates to:
  /// **'When you usually read'**
  String get reminderAskUsual;

  /// The reminder sheet's button: keeps the time chosen, then the system asks whether the app may send notifications.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get reminderAskYes;

  /// The reminder sheet's way out. Nothing is asked of the system; the sheet comes back after the next day the reader finishes, at most twice more.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get reminderAskNotNow;

  /// Title of the sheet that asks whether Astute may use the reader's location. It comes before the system's own location prompt, and only a yes on it leads there.
  ///
  /// In en, this message translates to:
  /// **'Cards about where you live'**
  String get placeAskTitle;

  /// Under the sheet's title: what the reader gets. Now and then — at most one a day — a card about their city, region or country.
  ///
  /// In en, this message translates to:
  /// **'Now and then, Astute will deal you a card about the place you live — its history, its science, its surprises.'**
  String get placeAskLine;

  /// The promise, on the sheet and in Profile: the phone's position is turned into a city on the phone and dropped. Only the country, the region, the city and a point rounded to about 10 km are kept.
  ///
  /// In en, this message translates to:
  /// **'Only your city is kept, never your exact position.'**
  String get placeOnlyCity;

  /// A small example card on the sheet: the line a card about the reader's own city carries. Modena is the example city; write it as your language does.
  ///
  /// In en, this message translates to:
  /// **'Near you · Modena'**
  String get placeAskPreviewLine;

  /// The example card's question. The Ghirlandina is the bell tower of Modena's cathedral, which leans a little.
  ///
  /// In en, this message translates to:
  /// **'The Ghirlandina leans. By how much?'**
  String get placeAskPreviewQuestion;

  /// The sheet's button: keeps the yes, then the system asks whether the app may use the location while it is open.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get placeAskYes;

  /// The sheet's way out. Nothing is asked of the system; the sheet comes back once, after the seventh finished day.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get placeAskNotNow;

  /// In Profile: the setting for the place the reader lives, and the title of its sheet.
  ///
  /// In en, this message translates to:
  /// **'Where you live'**
  String get placeRowTitle;

  /// In Profile, under Where you live, when Astute keeps no place.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get placeRowOff;

  /// In Profile, under Off: what switching it on gives.
  ///
  /// In en, this message translates to:
  /// **'Switch it on for cards about the place you live.'**
  String get placeRowOffLine;

  /// In Profile, beside Where you live when it is off: opens the sheet that asks.
  ///
  /// In en, this message translates to:
  /// **'Switch on'**
  String get placeSwitchOn;

  /// In the Where you live sheet: reads where the reader is again, now.
  ///
  /// In en, this message translates to:
  /// **'Use my location now'**
  String get placeUseNow;

  /// In the Where you live sheet: forgets the place on the phone, in the backup and in measurement.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get placeRemove;

  /// A short message once the place is read. {place} is the city, or the region or country when there is no city.
  ///
  /// In en, this message translates to:
  /// **'Where you live: {place}'**
  String placeSetTo(String place);

  /// A short message after the place is removed.
  ///
  /// In en, this message translates to:
  /// **'Removed. Astute no longer keeps where you live.'**
  String get placeRemoved;

  /// A short message when the phone could not say where the reader is (no fix, no name for it). The app tries again on a later day by itself.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t find where you are just now. Astute will try again another day.'**
  String get placeNotFound;

  /// A short message after the reader said no to the system's location prompt.
  ///
  /// In en, this message translates to:
  /// **'No problem. You can switch it on in Profile whenever you like.'**
  String get placeDeniedNote;

  /// A short message when location services are switched off for the whole phone.
  ///
  /// In en, this message translates to:
  /// **'Location is off on this phone. Switch it on in Settings, then try again.'**
  String get placeServicesOff;

  /// A short message where nothing can say where the reader is: the web.
  ///
  /// In en, this message translates to:
  /// **'This device can’t say where you are.'**
  String get placeNotHere;

  /// Title of the dialog shown when the phone will not show its notification prompt again, because it was refused before.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for Astute'**
  String get notifSettingsTitle;

  /// The body of that dialog; its button is placeSettingsOpen.
  ///
  /// In en, this message translates to:
  /// **'Your phone only asks once. Allow notifications in Settings and your five will be there every day.'**
  String get notifSettingsBody;

  /// Title of the dialog shown when the system will no longer ask for the location itself: the reader can only allow it in the phone's settings.
  ///
  /// In en, this message translates to:
  /// **'Location is off for Astute'**
  String get placeSettingsTitle;

  /// The body of that dialog.
  ///
  /// In en, this message translates to:
  /// **'To get cards about the place you live, allow location for Astute in Settings. Only your city is kept.'**
  String get placeSettingsBody;

  /// The dialog's button: opens the app's page in the phone's settings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get placeSettingsOpen;

  /// Title of the notification sent two days before a free trial turns into a paid year. {days} is how many calendar days are left: 0 is today, 1 tomorrow.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Your Astute+ trial ends today.} =1{Your Astute+ trial ends tomorrow.} other{Your Astute+ trial ends in {days} days.}}'**
  String trialWarningTitle(int days);

  /// Body of that notification. {date} is the day the trial ends, as the language writes a day and month; {price} is the store's own price for the year; {path} is the way to the subscription, made of the tab's and the row's own names, e.g. 'Profile → Manage subscription'.
  ///
  /// In en, this message translates to:
  /// **'On {date} your year starts at {price}. To keep going, do nothing. To stop: {path}.'**
  String trialWarningBody(String date, String price, String path);

  /// One quiet line on the profile in a free trial's last two days, for a reader no notification will reach. {days} is how many calendar days are left: 0 is today, 1 tomorrow. Followed by ' · ' and trialNoticeManage.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Your trial ends today} =1{Your trial ends tomorrow} other{Your trial ends in {days} days}}'**
  String trialEndsNotice(int days);

  /// After the trial's line on the profile: opens the store's own screen for managing the subscription.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get trialNoticeManage;

  /// No description provided for @subjectsInTheMix.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total} subjects in the mix'**
  String subjectsInTheMix(int n, int total);

  /// Read aloud by a screen reader on a subject of Your mix that is in: what a tap does. A verb, two words at most.
  ///
  /// In en, this message translates to:
  /// **'Leave it out'**
  String get mixLeaveOut;

  /// Read aloud by a screen reader on a subject of Your mix that is out: what a tap does. A verb, two or three words.
  ///
  /// In en, this message translates to:
  /// **'Put it back'**
  String get mixPutBack;

  /// The first run's one question, right after the welcome: the title over the twenty subjects, asking for up to three the reader loves. Asked in the positive; it can be skipped. Also the title of the page that changes them from Profile.
  ///
  /// In en, this message translates to:
  /// **'Pick the three you love'**
  String get lovesTitle;

  /// Under lovesTitle in the first run: what the picks do — the first days open on them, then they come up more often — and that they can be changed any time in Profile (the tab's own name, tabProfile). Two short sentences.
  ///
  /// In en, this message translates to:
  /// **'You can change them any time in Profile.'**
  String get lovesLine;

  /// Above the button on the loves step: how many of the three are picked, or, with none, what to do. Short: one line.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Tap up to three} other{{n} of 3}}'**
  String lovesCount(int n);

  /// The first run, after lovesTitle: the title over the subjects left, asking which the reader would rather not have. One line; it can be skipped.
  ///
  /// In en, this message translates to:
  /// **'Any you’d rather skip?'**
  String get skipsTitle;

  /// On the skips step, in place of its title for a moment when one too many is tapped. One line.
  ///
  /// In en, this message translates to:
  /// **'{n} at most: tap one to put it back.'**
  String skipsFull(int n);

  /// On the loves step, said for a moment in place of lovesCount when a fourth subject is tapped. One line.
  ///
  /// In en, this message translates to:
  /// **'Three at most: tap one to let it go.'**
  String get lovesFull;

  /// Profile, under Your topics: the heading over the subjects the reader loves, set in capitals by the heading as the other headings there are; the block opens the page that changes them.
  ///
  /// In en, this message translates to:
  /// **'Subjects you love'**
  String get lovesProfileTitle;

  /// Profile, under lovesProfileTitle while the reader loves none: an invitation to pick up to three, and what they do.
  ///
  /// In en, this message translates to:
  /// **'None yet. Pick up to three, and they come up more often.'**
  String get lovesProfileNone;

  /// Under lovesTitle on the page that changes the subjects loved, opened from Profile: how many, and what they do.
  ///
  /// In en, this message translates to:
  /// **'Up to three. They come up more often in your five.'**
  String get lovesEditLine;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @whatShouldWeTalkAbout.
  ///
  /// In en, this message translates to:
  /// **'What should we talk about?'**
  String get whatShouldWeTalkAbout;

  /// No description provided for @fivePillsADayPick.
  ///
  /// In en, this message translates to:
  /// **'Five cards a day, new every morning. Pick the topics you want in the mix — you can change them later.'**
  String get fivePillsADayPick;

  /// No description provided for @startWithNTopics.
  ///
  /// In en, this message translates to:
  /// **'Start with {n} topics'**
  String startWithNTopics(int n);

  /// No description provided for @saveNTopics.
  ///
  /// In en, this message translates to:
  /// **'Save {n} topics'**
  String saveNTopics(int n);

  /// No description provided for @pickAtLeastN.
  ///
  /// In en, this message translates to:
  /// **'Pick at least {n}'**
  String pickAtLeastN(int n);

  /// No description provided for @swipeToSeeMore.
  ///
  /// In en, this message translates to:
  /// **'Swipe to see more'**
  String get swipeToSeeMore;

  /// The welcome's first scene, under its picture (the name over five real cards, or the mark in its orbits): what Astute is, its first half. Two lines at most; no full stop, like the other scenes' titles.
  ///
  /// In en, this message translates to:
  /// **'Five cards a day'**
  String get introFiveTitle;

  /// Under introFiveTitle: twenty subjects, a question on every card, and many cards drawn — most of a first week's, about one in four after it, so say many, never most. Two lines on a phone.
  ///
  /// In en, this message translates to:
  /// **'Answer, say how sure you are, find out if you were right.'**
  String get introFiveLine;

  /// The welcome's second scene, under a card asking how sure, with ninety chosen and ten answers turned over: the reader says how sure they are. Two lines at most; no full stop.
  ///
  /// In en, this message translates to:
  /// **'Say how sure you are'**
  String get introSureTitle;

  /// Under introSureTitle: the app shows how often the reader is right when they say they are that sure — how sure, against how right. Two lines on a phone.
  ///
  /// In en, this message translates to:
  /// **'Astute shows you how often you’re right when you’re that sure.'**
  String get introSureLine;

  /// The welcome's third scene, over a card's back with its source highlighted: every card names where its facts come from. Two lines at most; no full stop.
  ///
  /// In en, this message translates to:
  /// **'Every card names its source'**
  String get introSourceTitle;

  /// Under introSourceTitle, the honest line: the cards are written with AI and then checked; How we write the cards (howPillsAreWritten) says how, a tap away under it. Promise no more than that.
  ///
  /// In en, this message translates to:
  /// **'The cards are written with AI. Here is how we check them.'**
  String get introSourceLine;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Learn the why behind things, and how far to trust what you know'**
  String get tagline;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// The intro's one button, and the last step's of the first run: into the app with no account.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startReading;

  /// The quiet line under Start reading, before the words that sign in.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAnAccount;

  /// The words that open the sign-in sheet, right after haveAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInLink;

  /// The sign-in sheet's title when it is opened from the intro, by a reader who already has an account.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get signInWelcomeTitle;

  /// Under signInWelcomeTitle: what an account brings back.
  ///
  /// In en, this message translates to:
  /// **'Sign in, and your streak, your saved cards and your record come back with you.'**
  String get signInWelcomeLine;

  /// Profile's row that offers an account, and the title of the sheet it opens.
  ///
  /// In en, this message translates to:
  /// **'Keep your streak on a new phone'**
  String get keepStreakOnNewPhone;

  /// The title of the sheet that offers an account once, after the reader's first finished day.
  ///
  /// In en, this message translates to:
  /// **'Keep your streak'**
  String get keepStreakTitle;

  /// Under keepStreakTitle and keepStreakOnNewPhone on the sign-in sheet: what an account keeps.
  ///
  /// In en, this message translates to:
  /// **'Sign in, and a new phone picks up where this one leaves off: your streak, your saved cards, your record.'**
  String get keepStreakLine;

  /// The way past the sign-in sheet, without an account.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get signInNotNow;

  /// A subject's name, by its key. Shown on the mix, the cards, the shelves and wherever else a subject is named. Keep each short: the mix sets them on one line in half the screen's width.
  ///
  /// In en, this message translates to:
  /// **'{topic, select, thinking{Thinking} science{Science} maths{Maths} space{Space} psychology{Psychology} economics{Economics} technology{Technology} history{History} human_body{Human body} philosophy{Philosophy} pop_culture{Pop culture} nature{Nature} language{Language} weird_facts{Weird facts} sport{Sport} cinema{Cinema} music{Music} art{Art} medicine{Medicine} food{Food} life{Life} other{{topic}}}'**
  String subjectName(String topic);

  /// Said once in the first run, on the page of the subjects the reader loves, to a reader whose phone is not in English: the cards themselves are written in English for now.
  ///
  /// In en, this message translates to:
  /// **'The cards are in English for now; the app speaks your language.'**
  String get cardsInEnglishNote;

  /// Under the intro's buttons. {terms} and {privacy} are termsLineTerms and termsLinePrivacy, drawn as links to the terms and the privacy policy; write them in the case and form this sentence needs.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to our {terms} and {privacy}'**
  String termsLine(String terms, String privacy);

  /// The link to the terms inside termsLine, in the form that sentence needs.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get termsLineTerms;

  /// The link to the privacy policy inside termsLine, in the form that sentence needs.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get termsLinePrivacy;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @barMoveCaps.
  ///
  /// In en, this message translates to:
  /// **'WHAT TO KEEP'**
  String get barMoveCaps;

  /// The home-screen widget's foot on a morning with no streak to show.
  ///
  /// In en, this message translates to:
  /// **'Five cards, two minutes.'**
  String get widgetFootPlain;

  /// The home-screen widget's foot while a streak is live.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1-day streak} other{{n}-day streak}}'**
  String widgetFootStreak(int n);

  /// The home-screen widget's foot once today's cards are read.
  ///
  /// In en, this message translates to:
  /// **'Done for today'**
  String get widgetFootDone;

  /// The streak widget's line while there is no streak.
  ///
  /// In en, this message translates to:
  /// **'Read today\'s five to start a streak.'**
  String get widgetStreakStart;

  /// The five widget's heading, in capitals.
  ///
  /// In en, this message translates to:
  /// **'Today’s five'**
  String get widgetFiveTitle;

  /// The five widget's count of today's cards read.
  ///
  /// In en, this message translates to:
  /// **'{n} of 5 read'**
  String widgetFiveRead(int n);

  /// The five widget once all of today's cards are read.
  ///
  /// In en, this message translates to:
  /// **'All five read'**
  String get widgetFiveDone;

  /// The five widget after midnight, before the app has dealt the new day.
  ///
  /// In en, this message translates to:
  /// **'A new five is waiting'**
  String get widgetFiveWaiting;

  /// No description provided for @widgetShelfTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get widgetShelfTitle;

  /// No description provided for @widgetShelfFrom.
  ///
  /// In en, this message translates to:
  /// **'From Explore'**
  String get widgetShelfFrom;

  /// No description provided for @dayStreakCaps.
  ///
  /// In en, this message translates to:
  /// **'DAY STREAK'**
  String get dayStreakCaps;

  /// No description provided for @sourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Source · {source}'**
  String sourceLabel(String source);

  /// A card's source line, with what kind of source it is first: "Study · Nature, 2019".
  ///
  /// In en, this message translates to:
  /// **'{kind} · {source}'**
  String sourceLabelKind(String kind, String source);

  /// What a screen reader says for the foot of a card's back, which opens Go deeper: the sheet's name, then the card's source, with the word Source that the card itself leaves out.
  ///
  /// In en, this message translates to:
  /// **'Go deeper. Source: {source}'**
  String deeperFootLabel(String source);

  /// The kind of a card's source, before its name on the card's source line (source_kind in the bank).
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get sourceKindPaper;

  /// The kind of a card's source, before its name on the card's source line (source_kind in the bank).
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get sourceKindBook;

  /// The kind of a card's source, before its name on the card's source line (source_kind in the bank).
  ///
  /// In en, this message translates to:
  /// **'Institution'**
  String get sourceKindInstitution;

  /// The kind of a card's source, before its name on the card's source line (source_kind in the bank).
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get sourceKindDocument;

  /// The kind of a card's source, before its name on the card's source line (source_kind in the bank).
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get sourceKindData;

  /// The kind of a card's source, before its name on the card's source line (source_kind in the bank).
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get sourceKindReference;

  /// The kind of a card's source, before its name on the card's source line (source_kind in the bank).
  ///
  /// In en, this message translates to:
  /// **'Newspaper'**
  String get sourceKindNews;

  /// The kind of a card's source, before its name on the card's source line (source_kind in the bank).
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get sourceKindCompany;

  /// The kind of a card's source, before its name on the card's source line (source_kind in the bank).
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get sourceKindStandard;

  /// The kind of a card's source, before its name on the card's source line (source_kind in the bank).
  ///
  /// In en, this message translates to:
  /// **'Worked out'**
  String get sourceKindArithmetic;

  /// No description provided for @plusIsActive.
  ///
  /// In en, this message translates to:
  /// **'ASTUTE+ IS ACTIVE'**
  String get plusIsActive;

  /// No description provided for @tryFreeThen.
  ///
  /// In en, this message translates to:
  /// **'Try {days} days free, then {price}{suffix}'**
  String tryFreeThen(int days, String price, String suffix);

  /// The paywall's button for a plan that starts without a free trial.
  ///
  /// In en, this message translates to:
  /// **'Subscribe for {price}{suffix}'**
  String subscribeFor(String price, String suffix);

  /// No description provided for @paywallRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'See how much you really know.'**
  String get paywallRecordTitle;

  /// The part of paywallRecordTitle painted in the gradient: the word for 'really', exactly as it is written there.
  ///
  /// In en, this message translates to:
  /// **'really'**
  String get paywallRecordMark;

  /// Under the paywall's headline when it was opened from the journey, for a reader without enough answers yet to have their own numbers.
  ///
  /// In en, this message translates to:
  /// **'How sure you are against how right you are, week by week.'**
  String get paywallRecordLine;

  /// Under the paywall's headline, for a reader more sure than right. {sure} is how sure they say they are on average, {right} how often they are right, both in percent.
  ///
  /// In en, this message translates to:
  /// **'You say {sure}% sure. You’re right {right}% of the time. Astute+ shows if the gap closes.'**
  String paywallRecordOver(int sure, int right);

  /// Under the paywall's headline, for a reader more often right than sure. {sure} is how sure they say they are on average, {right} how often they are right, both in percent.
  ///
  /// In en, this message translates to:
  /// **'You say {sure}% sure. You’re right {right}% of the time: you know more than you think.'**
  String paywallRecordUnder(int sure, int right);

  /// Under the paywall's headline, for a reader whose confidence is within five points of how often they are right. {sure} and {right} in percent.
  ///
  /// In en, this message translates to:
  /// **'You say {sure}% sure. You’re right {right}% of the time: a close match. Astute+ shows if it holds.'**
  String paywallRecordEven(int sure, int right);

  /// No description provided for @paywallOutcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Be the one nobody fools.'**
  String get paywallOutcomeTitle;

  /// The part of paywallOutcomeTitle painted in the gradient: the word for being fooled, exactly as it is written there.
  ///
  /// In en, this message translates to:
  /// **'fools.'**
  String get paywallOutcomeMark;

  /// No description provided for @paywallOutcomeLine.
  ///
  /// In en, this message translates to:
  /// **'Five chosen for you. The ones you miss come back.'**
  String get paywallOutcomeLine;

  /// No description provided for @paywallFiveTitle.
  ///
  /// In en, this message translates to:
  /// **'All five, yours.'**
  String get paywallFiveTitle;

  /// The part of paywallFiveTitle painted in the gradient: the word for 'yours', exactly as it is written there.
  ///
  /// In en, this message translates to:
  /// **'yours.'**
  String get paywallFiveMark;

  /// No description provided for @paywallReadTitle.
  ///
  /// In en, this message translates to:
  /// **'What you’ve read, day by day.'**
  String get paywallReadTitle;

  /// The part of paywallReadTitle painted in the gradient: the words for 'day by day', exactly as they are written there.
  ///
  /// In en, this message translates to:
  /// **'day by day.'**
  String get paywallReadMark;

  /// Under the paywall's headline when it was opened from the archive, which lists the days the reader finished, newest first.
  ///
  /// In en, this message translates to:
  /// **'Free, the last seven days. With Astute+, all of them.'**
  String get paywallReadLine;

  /// No description provided for @perkGapTitle.
  ///
  /// In en, this message translates to:
  /// **'The gap, week by week'**
  String get perkGapTitle;

  /// No description provided for @perkGapLine.
  ///
  /// In en, this message translates to:
  /// **'Week by week: how sure against how right, and the moves you keep missing.'**
  String get perkGapLine;

  /// No description provided for @perkOwnFiveTitle.
  ///
  /// In en, this message translates to:
  /// **'All five chosen for you'**
  String get perkOwnFiveTitle;

  /// No description provided for @perkOwnFiveLine.
  ///
  /// In en, this message translates to:
  /// **'Every day, at your level, with the ones you miss coming back.'**
  String get perkOwnFiveLine;

  /// No description provided for @perkReadTitle.
  ///
  /// In en, this message translates to:
  /// **'Every day you’ve read'**
  String get perkReadTitle;

  /// No description provided for @perkReadLine.
  ///
  /// In en, this message translates to:
  /// **'Your recent days, each with its five cards, ready to open again.'**
  String get perkReadLine;

  /// Paywall feature: the assistant on every card (Astute+).
  ///
  /// In en, this message translates to:
  /// **'An AI assistant that explains every card'**
  String get perkAskTitle;

  /// Paywall feature line under perkAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Then it tests you on a new case.'**
  String get perkAskLine;

  /// Paywall feature: the weekly AI coach (Astute+).
  ///
  /// In en, this message translates to:
  /// **'A note on you, every week'**
  String get perkCoachTitle;

  /// Paywall feature line under perkCoachTitle.
  ///
  /// In en, this message translates to:
  /// **'You ask, the AI writes it: where you slip, what to practise.'**
  String get perkCoachLine;

  /// Today's three: three questions of one subject at the top of its page in Explore, the same for everyone that day. A name, short.
  ///
  /// In en, this message translates to:
  /// **'Today\'s three'**
  String get threeTitle;

  /// Which of today's three the reader is on: 1 of 3.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total}'**
  String threeStep(int n, int total);

  /// Under the Lock in button of a subject's three.
  ///
  /// In en, this message translates to:
  /// **'The same three for everyone today. About a minute.'**
  String get threeSame;

  /// After a share is locked in, after 'It is 9%.': what the reader said.
  ///
  /// In en, this message translates to:
  /// **'You said {guess}.'**
  String threeYouSaid(String guess);

  /// Points an answer won, out of 100.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No points} =1{+1 point} other{+{n} points}}'**
  String threePoints(int n);

  /// Button: on to the next question.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get threeNext;

  /// Button after the last question: the day's score.
  ///
  /// In en, this message translates to:
  /// **'See your score'**
  String get threeSeeScore;

  /// Head of the result card of a subject's three.
  ///
  /// In en, this message translates to:
  /// **'Today\'s three · done'**
  String get threeDone;

  /// Under the bar of today's players by score that holds the reader's own score. One short word.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get threeYou;

  /// On one of today's cards, under its head: it trains a reasoning move the reader has got wrong more often than right.
  ///
  /// In en, this message translates to:
  /// **'A move you keep missing: {move}'**
  String whyMissing(String move);

  /// On one of today's cards: a reasoning move met before, back in a different card.
  ///
  /// In en, this message translates to:
  /// **'{move}, back in a new case'**
  String whyMoveAgain(String move);

  /// On one of today's cards: a card met before, come back on the review ladder.
  ///
  /// In en, this message translates to:
  /// **'Back for a second look'**
  String get whyAgain;

  /// On one of today's cards: it is about one of the goals the reader picked.
  ///
  /// In en, this message translates to:
  /// **'For your goal: {goal}'**
  String whyGoal(String goal);

  /// On one of today's cards: it is like cards the reader liked (same kind of card).
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Like a card you liked} other{Like {n} cards you liked}}'**
  String whyLiked(int n);

  /// On one of today's cards: a hard question, dealt because the reader is strong in its subject.
  ///
  /// In en, this message translates to:
  /// **'A hard one: you\'re strong in {subject}'**
  String whyHard(String subject);

  /// On one of today's cards: a question at the reader's level in its subject.
  ///
  /// In en, this message translates to:
  /// **'At your level in {subject}'**
  String whyLevel(String subject);

  /// On one of today's cards: an easy card, for a reader starting out in its subject.
  ///
  /// In en, this message translates to:
  /// **'An easy way into {subject}'**
  String whyGentle(String subject);

  /// On one of today's cards: from one of the subjects the reader picked.
  ///
  /// In en, this message translates to:
  /// **'From {subject}, one of your subjects'**
  String whyYourSubject(String subject);

  /// On one of today's cards, on the free plan: dealt at random from the reader's subjects.
  ///
  /// In en, this message translates to:
  /// **'Dealt at random from your subjects'**
  String get whyRandom;

  /// Title of the sheet that says why a card was dealt to the reader today.
  ///
  /// In en, this message translates to:
  /// **'Why this card'**
  String get whyTitle;

  /// On the sheet: the reasoning move the card trains. Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'It trains {move}'**
  String whyTrains(String move);

  /// On the sheet: how many cards with this reasoning move the reader has answered.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{You met it once.} other{You met it {n} times.}}'**
  String whyMet(int n);

  /// On the sheet, after whyMet: how many of them were right.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Not right yet.} =1{Right once.} other{Right {n} times.}}'**
  String whyRight(int n);

  /// On the sheet, a row: the reader's level in the card's subject (the value is whyLevelWord).
  ///
  /// In en, this message translates to:
  /// **'Your level in {subject}'**
  String whyLevelRow(String subject);

  /// The reader's level in a subject, as measured from their answers. One or two words.
  ///
  /// In en, this message translates to:
  /// **'{level, select, starting{Starting out} some{Getting there} strong{Strong} other{Getting there}}'**
  String whyLevelWord(String level);

  /// On the sheet, a row: when the reader last met this reasoning move (the value is whyDaysAgo).
  ///
  /// In en, this message translates to:
  /// **'You last met this move'**
  String get whyLastMetRow;

  /// How long ago, in days. Short.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Today} =1{Yesterday} other{{n} days ago}}'**
  String whyDaysAgo(int n);

  /// On the sheet, a row: the reader's goal the card is about (the value is the goal's name).
  ///
  /// In en, this message translates to:
  /// **'Your goal'**
  String get whyGoalRow;

  /// On the sheet, a row: how many cards like this one the reader liked (the value is a number).
  ///
  /// In en, this message translates to:
  /// **'Cards like it you liked'**
  String get whyLikedRow;

  /// On the sheet of a card dealt at random, on the free plan.
  ///
  /// In en, this message translates to:
  /// **'On the free plan, part of each day is dealt at random from the subjects you kept on.'**
  String get whyRandomLine;

  /// On the sheet of a card dealt at random: what Astute+ does instead.
  ///
  /// In en, this message translates to:
  /// **'With Astute+ all five are picked for you: at your level, leaning to what you like, with the moves you miss coming back.'**
  String get whyPlusLine;

  /// Button on that sheet: opens Astute+.
  ///
  /// In en, this message translates to:
  /// **'Make all five mine'**
  String get whyMakeMine;

  /// Button on the sheet: deal more cards like this one.
  ///
  /// In en, this message translates to:
  /// **'More like this'**
  String get whyMore;

  /// The same button once pressed.
  ///
  /// In en, this message translates to:
  /// **'More like it, noted'**
  String get whyMoreDone;

  /// Button on the sheet: deal fewer cards like this one. One short word.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get whyLess;

  /// Link at the foot of the sheet: opens the page where the reader tunes their mix of subjects.
  ///
  /// In en, this message translates to:
  /// **'Tune your mix'**
  String get whyTune;

  /// Search, before anything is typed: a few words to try. One short word, shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'Try'**
  String get searchTry;

  /// Search, before anything is typed: the areas of life cards help with. Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'By need'**
  String get searchByNeed;

  /// Search, before anything is typed: kinds of card (to play, quizzes...). Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'By kind'**
  String get searchByKind;

  /// A kind of card, by how it is played. play: an interactive page; quiz: pick one of a few answers; estimate: put a number on something; debate: take a side; quick: read in a breath.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, play{To play} quiz{Quizzes} estimate{Estimates} debate{Debates} quick{Quick reads} other{Cards}}'**
  String kindName(String kind);

  /// How many cards a kind has, above its list.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 card} other{{n} cards}}'**
  String kindCards(int n);

  /// Over an area's page: the area of life its cards help with. Shown in capitals, before the area's name below it.
  ///
  /// In en, this message translates to:
  /// **'Useful for'**
  String get areaUsefulFor;

  /// On an area's page, over its paths (ten cards on one theme). Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One course · ten cards} other{{n} courses · ten cards each}}'**
  String areaPaths(int n);

  /// On an area's page: title over the reasoning moves the area trains.
  ///
  /// In en, this message translates to:
  /// **'The moves you train here'**
  String get areaMoves;

  /// On an area's page: title over more cards for that area.
  ///
  /// In en, this message translates to:
  /// **'More cards for it'**
  String get areaMoreCards;

  /// Over a path's own page: the word for a path (ten cards on one theme, easy to hard). Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get pathKicker;

  /// In a path's head, in capitals: its subject, how many cards, about how many minutes.
  ///
  /// In en, this message translates to:
  /// **'{subject} · {n} cards · about {minutes} min'**
  String pathMeta(String subject, int n, int minutes);

  /// A theme with many cards goes on in parts of ten: which part this is.
  ///
  /// In en, this message translates to:
  /// **'Level {part} of {parts}'**
  String pathPartOf(int part, int parts);

  /// In a path's head: the reasoning moves its cards train.
  ///
  /// In en, this message translates to:
  /// **'Trains: {moves}'**
  String pathTrains(String moves);

  /// In a path's head: how many of its cards are read.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total} read'**
  String pathReadOf(int n, int total);

  /// A small tag on a card of a path that the free plan opens. One short word, shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get pathFreeTag;

  /// Button on a path's page, nothing read yet.
  ///
  /// In en, this message translates to:
  /// **'Start the course'**
  String get pathStart;

  /// Button on a path's page: go on from card n.
  ///
  /// In en, this message translates to:
  /// **'Go on · card {n}'**
  String pathContinueAt(int n);

  /// Beside a path begun, on an area's page. One short word.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get pathContinue;

  /// The reader's notes on cards, all of them: a row of the profile and the title of its page. One word.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesTitle;

  /// Over the reader's own note on a card, and the sheet it is written in.
  ///
  /// In en, this message translates to:
  /// **'Your note'**
  String get noteYours;

  /// On a card's own page, before the reader has written a note on it.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get noteAdd;

  /// Beside the reader's note on a card's page: tapping it opens the note to change.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get noteEdit;

  /// The button that keeps the note as written. One word.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get noteSave;

  /// What the bin beside the button does, for screen readers: takes the note away.
  ///
  /// In en, this message translates to:
  /// **'Delete the note'**
  String get noteDelete;

  /// In the empty field the note is written in.
  ///
  /// In en, this message translates to:
  /// **'What do you want to remember about this card?'**
  String get noteHint;

  /// The notes page before the reader has written any.
  ///
  /// In en, this message translates to:
  /// **'No notes yet. Open a card you kept and write what you want to remember.'**
  String get notesEmpty;

  /// Button on a path's page on the free plan, its free cards read: opens Astute+.
  ///
  /// In en, this message translates to:
  /// **'Unlock every course'**
  String get pathUnlock;

  /// Under that button.
  ///
  /// In en, this message translates to:
  /// **'The first two cards of every course are free.'**
  String get pathFreeLine;

  /// Button or row: the next part of the same theme, deeper.
  ///
  /// In en, this message translates to:
  /// **'Level {n}: go deeper'**
  String pathNextPart(int n);

  /// Under the next part's name.
  ///
  /// In en, this message translates to:
  /// **'{n} more cards on the same theme, harder.'**
  String pathDeeperLine(int n);

  /// Button on a path's page, every card read: read it again.
  ///
  /// In en, this message translates to:
  /// **'Read it again'**
  String get pathAgain;

  /// Over a subject's own page in Your journey. Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get subjectKicker;

  /// In a subject's head: its cards read, of all its cards.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total} cards read'**
  String subjectReadOf(int n, int total);

  /// In a subject's head: answers right, of those answered.
  ///
  /// In en, this message translates to:
  /// **'{right} right of {answered} answered'**
  String subjectRight(int right, int answered);

  /// In a subject's head: how many right answers (on new cards) the next level is away.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One right answer from level {level}} other{{n} right answers from level {level}}}'**
  String subjectToNext(int n, int level);

  /// Under the number in the level's ring. One short word, shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get subjectLevel;

  /// On a subject's page: title over its themes.
  ///
  /// In en, this message translates to:
  /// **'Inside {subject}'**
  String subjectInside(String subject);

  /// Under the wheel of subjects in Your journey: a tap on one opens its page.
  ///
  /// In en, this message translates to:
  /// **'Tap a subject for its own page.'**
  String get journeySubjectsTap;

  /// The name of a reasoning move a card trains, as short as the English. The key is the move.
  ///
  /// In en, this message translates to:
  /// **'{move, select, baseRate{Base rates} survivorship{Survivorship} regression{Regression to the mean} confirmation{Confirmation} anchoring{Anchoring} sampling{Sampling} confounding{Confounding} counterfactual{Compared to what} multipleComparisons{Multiple looks} availability{Availability} sunkCost{Sunk cost} conjunction{Conjunction} conditional{Conditional odds} independence{Independence} coincidence{Coincidence} exponential{Exponential growth} reflection{The quick answer} simpson{Aggregates} estimation{Estimation} computation{Working it out} other{Reasoning}}'**
  String moveName(String move);

  /// The one line that names a reasoning move. The key is the move.
  ///
  /// In en, this message translates to:
  /// **'{move, select, baseRate{How accurate a test is, is not how likely you are} survivorship{The data you have is the data that survived} regression{Extremes drift back on their own} confirmation{Looking for a yes is not a test} anchoring{The first number said moves every number after} sampling{Who ended up in the sample decides what it can say} confounding{Something else may be causing both} counterfactual{A change means nothing without a control} multipleComparisons{Test enough things and one will pass} availability{Easy to picture is not the same as common} sunkCost{Spent is spent; only what is left can be decided} conjunction{Detail makes a story likelier and less probable} conditional{What you were told changes the odds} independence{Chance has no memory} coincidence{Rare things are common when there are many tries} exponential{Nobody has intuition for doubling} reflection{The answer that arrives first is the one to check} simpson{A whole can lean the way no part of it does} estimation{Break the unanswerable into things you can guess} computation{A problem you can actually finish} other{Reasoning}}'**
  String moveLine(String move);

  /// Button: send the day's score to someone.
  ///
  /// In en, this message translates to:
  /// **'Send it'**
  String get threeSend;

  /// Button: open the cards, where each answer is explained.
  ///
  /// In en, this message translates to:
  /// **'See the why'**
  String get threeWhy;

  /// Under the result of a subject's three: yesterday's score.
  ///
  /// In en, this message translates to:
  /// **'Yesterday\'s three: {score} of 300.'**
  String threeYesterday(int score);

  /// Today's challenge: five questions from five subjects at the top of Explore, the same for everyone that day. A name, short, and never the words the reader's own five cards go by ("Today's five", Today), so the two are never taken for each other.
  ///
  /// In en, this message translates to:
  /// **'Today\'s challenge'**
  String get fiveTitle;

  /// Under the Lock in button of today's five.
  ///
  /// In en, this message translates to:
  /// **'The same five for everyone today. About two minutes.'**
  String get fiveSame;

  /// Head of the result card of today's five.
  ///
  /// In en, this message translates to:
  /// **'Today\'s challenge · done'**
  String get fiveDone;

  /// Beside the day's score in large figures: '380 of 500'.
  ///
  /// In en, this message translates to:
  /// **'of {max}'**
  String dailyOf(int max);

  /// The right answer, quoted or as a number: after a pick is locked in, when it is right, and on the result under each card.
  ///
  /// In en, this message translates to:
  /// **'Right: {answer}'**
  String dailyPickRight(String answer);

  /// After a pick is locked in, when it is wrong: the right answer, quoted.
  ///
  /// In en, this message translates to:
  /// **'Not quite. Right: {answer}'**
  String dailyPickWrong(String answer);

  /// A card on the result of the day's game, answered wrong: the reader's answer, on a line of its own above the right one. The answer comes quoted, or as a number.
  ///
  /// In en, this message translates to:
  /// **'Yours: {answer}'**
  String dailyYourPick(String answer);

  /// On the result of today's five or three: where the score stands among today's players, when it is in the upper half. Always five players or more.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, other{Better than {pct}% of today\'s {n} players.}}'**
  String dailyBetter(int pct, int n);

  /// On the result of today's five or three, when the score is in the lower half of today's players: how many have played so far.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 player today so far.} other{{n} players today so far.}}'**
  String dailyPlayers(int n);

  /// On the result, when fewer than five players have played today: too few to set the score among.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{The first to play today: too few players yet to compare.} other{One of the first {n} to play today: too few players yet to compare.}}'**
  String dailyFirst(int n);

  /// On the result, while the play is on its way to be counted.
  ///
  /// In en, this message translates to:
  /// **'Counting today\'s players…'**
  String get dailyCounting;

  /// On the result, when today's players cannot be counted but the server has said how often readers get each of these cards right: the reader's right answers, and the average over all readers. avg has one decimal: '2.6'.
  ///
  /// In en, this message translates to:
  /// **'You got {right} of {total} right. On these, readers get {avg} right on average.'**
  String dailyAverage(int right, int total, String avg);

  /// On the result, when today's players cannot be counted: offline, or the server not reachable.
  ///
  /// In en, this message translates to:
  /// **'Today\'s players can\'t be counted right now.'**
  String get dailyUncounted;

  /// Small heading over the questions on the result, each with how everybody did.
  ///
  /// In en, this message translates to:
  /// **'Question by question'**
  String get dailyEach;

  /// Under one question on the result: the share of today's players who got it right.
  ///
  /// In en, this message translates to:
  /// **'{pct}% of today\'s players got it right'**
  String dailyItemRight(int pct);

  /// Under a question answered with a share on the result: the average of today's players' guesses.
  ///
  /// In en, this message translates to:
  /// **'Today\'s average guess: {guess}'**
  String dailyItemGuess(String guess);

  /// Under one question on the result, when too few have answered it to compare.
  ///
  /// In en, this message translates to:
  /// **'Too few answers yet to compare'**
  String get dailyItemFew;

  /// Under the result: yesterday's score of today's five.
  ///
  /// In en, this message translates to:
  /// **'Yesterday\'s five: {score} of 500.'**
  String fiveYesterday(int score);

  /// First line of the message today's five is sent in.
  ///
  /// In en, this message translates to:
  /// **'Astute · Today\'s challenge · {date}'**
  String fiveShareHead(String date);

  /// Challenge a friend, from today's five: the line sent before the link to the site, where the friend plays the same five questions. It says how many of today's five the reader got right, from 0 to 4 (fiveChallengeAll says all five), then asks the friend, briefly, to do better. Plain, never a boast.
  ///
  /// In en, this message translates to:
  /// **'I got {right} of today\'s 5 on Astute. Can you beat me?'**
  String fiveChallengeLine(int right);

  /// Challenge a friend, from today's five, when the reader got all five right: the line sent before the link to the site, where the friend plays the same five questions. Asks the friend to do as well. Plain, never a boast or a cheer.
  ///
  /// In en, this message translates to:
  /// **'I got all of today\'s 5 on Astute. Can you match it?'**
  String get fiveChallengeAll;

  /// Challenge a friend, before the reader has played today's five: the line sent before the link to the site, where the friend plays the five questions that are the same for everyone today.
  ///
  /// In en, this message translates to:
  /// **'Today\'s challenge on Astute. How many can you get?'**
  String get fiveChallengeInvite;

  /// First line of the message a subject's three is sent in.
  ///
  /// In en, this message translates to:
  /// **'Astute · Today\'s three · {subject} · {date}'**
  String threeShareHeadIn(String subject, String date);

  /// Second line of the message: the score, the most it could be, and the days in a row.
  ///
  /// In en, this message translates to:
  /// **'{score} of {max} · day {day}'**
  String dailyShareScore(int score, int max, int day);

  /// Second line of the message for a subject's three: the score and the most it could be.
  ///
  /// In en, this message translates to:
  /// **'{score} of {max}'**
  String dailyShareScoreAlone(int score, int max);

  /// Headline of the screen where the reader picks the skills they want to learn (Profile).
  ///
  /// In en, this message translates to:
  /// **'What to learn'**
  String get skillsTitle;

  /// The one word of skillsTitle painted in colour. Must appear in skillsTitle exactly as written.
  ///
  /// In en, this message translates to:
  /// **'learn'**
  String get skillsTitleMark;

  /// Line under skillsTitle: each card read raises the reader's level in the skills it trains, and a card that trains a skill they picked carries that skill's mark.
  ///
  /// In en, this message translates to:
  /// **'Every answer moves your score. Cards that train what you pick will carry its mark.'**
  String get skillsLine;

  /// Button that closes the skills screen.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get skillsDone;

  /// Small capitals pill on a skill the reader picked (What to learn): the cards picked for them lean towards it, and cards that train it carry its mark. Short.
  ///
  /// In en, this message translates to:
  /// **'IN FOCUS'**
  String get skillsFocus;

  /// Small capitals over a skill's name, on the sheet a card's skill mark opens: the card trains this skill.
  ///
  /// In en, this message translates to:
  /// **'THIS CARD TRAINS'**
  String get skillMarkKicker;

  /// What a screen reader says for the small mark a card carries in its head, beside the heart, when it trains a skill the reader put in focus.
  ///
  /// In en, this message translates to:
  /// **'Trains {skill}'**
  String skillMarkLabel(String skill);

  /// On the sheet a card's skill mark opens: the skill is one the reader picked, and cards like this raise their level in it.
  ///
  /// In en, this message translates to:
  /// **'One of the skills you put in focus. Every answer on a card like this one moves your score in it.'**
  String get skillMarkBody;

  /// Button on that sheet (and on the finished day's): opens What to learn, where each skill shows the reader's score in it.
  ///
  /// In en, this message translates to:
  /// **'See this skill'**
  String get skillMarkOpen;

  /// Title of the reader's training: the skills they picked to get better at, with their level in each. The first chapter of Your journey, and a box on the profile.
  ///
  /// In en, this message translates to:
  /// **'Your training'**
  String get trainingTitle;

  /// Under the title of Your training in Your journey: what the scores are. Each skill picked follows with its score.
  ///
  /// In en, this message translates to:
  /// **'Every answer moves your score, a hard card right the most. There is no top.'**
  String get trainingLine;

  /// Small label over the skills the reader did not pick, each with its level, under the ones they did.
  ///
  /// In en, this message translates to:
  /// **'The others'**
  String get trainingOthers;

  /// Your training, before the reader has picked any skill.
  ///
  /// In en, this message translates to:
  /// **'Pick what you want to get better at. Every answer on a card that trains it moves your score in it, and the card carries its mark.'**
  String get trainingEmpty;

  /// Button under trainingEmpty: opens What to learn, where skills are picked.
  ///
  /// In en, this message translates to:
  /// **'Choose skills'**
  String get trainingPick;

  /// On the profile's Your training box, under the first three skills the reader picked: how many more they picked.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{and 1 more} other{and {n} more}}'**
  String trainingMore(int n);

  /// What to learn, look B (developer tools): the question at the end of the first run and on the profile, where the reader picks one aim, one of the six areas the cards name on their backs.
  ///
  /// In en, this message translates to:
  /// **'Where do you want to be sharper?'**
  String get aimTitle;

  /// Under aimTitle: pick one; every day there are cards for it (Explore's shelf of it, the cards dealt for it); it can be changed at any time.
  ///
  /// In en, this message translates to:
  /// **'Pick one. Every day there are cards for it, and you can change it whenever you like.'**
  String get aimLine;

  /// Look B, the reader's aim on the profile and in Your journey: how many cards of it they read in the last seven days.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No cards for it this week} =1{1 card for it this week} other{{n} cards for it this week}}'**
  String aimWeek(int n);

  /// How many of the answers given on some cards were right: 'right' right out of 'n' given. After aimWeek (look B), and beside a skill (look C).
  ///
  /// In en, this message translates to:
  /// **'{right, plural, =1{1 of {n} right} other{{right} of {n} right}}'**
  String answersRightOf(int right, int n);

  /// Look B, Your journey: link under the reader's aim that opens its page (its paths, the moves it trains, more of its cards).
  ///
  /// In en, this message translates to:
  /// **'Everything for this goal'**
  String get aimOpen;

  /// Look B, on the free plan, under the reader's aim on the profile beside a small Astute+ tag: what Astute+ adds for it. Opens the plans.
  ///
  /// In en, this message translates to:
  /// **'With Astute+: every course for it, and a weekly note on where you slip.'**
  String get aimPlus;

  /// Look B: where the reader's aim stands when they have not picked one: what an aim does.
  ///
  /// In en, this message translates to:
  /// **'Pick where you want to be sharper, and every day there will be cards for it.'**
  String get aimNone;

  /// Look B: button that opens the question of the reader's aim.
  ///
  /// In en, this message translates to:
  /// **'Pick a goal'**
  String get aimPick;

  /// What to learn, look C (developer tools): the name of the skills read from the reader's answers, strongest first, on the profile and in Your journey. Nothing is picked.
  ///
  /// In en, this message translates to:
  /// **'Where you\'re strong'**
  String get strengthsTitle;

  /// Look C, Your journey: under strengthsTitle, what the ranking is: read from the reader's answers, not chosen by them.
  ///
  /// In en, this message translates to:
  /// **'Read from your answers, not picked: where you get the most right, and where you slip.'**
  String get strengthsLine;

  /// Look C, Your journey: at the foot of the ranking, the skills with too few answers to rank yet. skills is their names, joined with commas.
  ///
  /// In en, this message translates to:
  /// **'Too few answers yet: {skills}.'**
  String strengthsFew(String skills);

  /// Look C, Your journey: button under the ranking that opens five cards of the reader's weakest skill to answer. skill is the skill's name.
  ///
  /// In en, this message translates to:
  /// **'Practise {skill}'**
  String strengthsPractice(String skill);

  /// Look C, on the profile: small capitals over the reader's strongest skill.
  ///
  /// In en, this message translates to:
  /// **'Your strong point'**
  String get strengthsBest;

  /// Look C, on the profile (Astute+): small capitals over the skill the reader gets wrong most.
  ///
  /// In en, this message translates to:
  /// **'Where you slip most'**
  String get strengthsWeak;

  /// Look C, on the profile (free plan), beside a lock under the strongest skill: the weakest skill and the whole ranking are in Your journey, with Astute+. The box opens the plans.
  ///
  /// In en, this message translates to:
  /// **'Where you slip most, and the rest, with Astute+.'**
  String get strengthsLocked;

  /// Look C: where the ranking stands before any skill has enough answers behind it.
  ///
  /// In en, this message translates to:
  /// **'A few more answers, and this will show where you\'re strong.'**
  String get strengthsEmpty;

  /// Look D, the profile: heading of the box under 'Where do you want to be sharper?', echoing it: where the reader's answers say they already see clearly, in the skills their goal takes.
  ///
  /// In en, this message translates to:
  /// **'Where you\'re already sharp'**
  String get readTitle;

  /// Look D: small label over the skill the reader gets most wrong among the ones their goal takes: their blind spot.
  ///
  /// In en, this message translates to:
  /// **'Your blind spot'**
  String get readBlind;

  /// Look D, the profile on the free plan: what Astute+ adds under the two lines: five cards to practise the blind spot, and every skill ranked.
  ///
  /// In en, this message translates to:
  /// **'Five cards on your blind spot, and your whole profile, with Astute+.'**
  String get readLocked;

  /// Look D: where the box stands before the goal's skills have enough answers behind them.
  ///
  /// In en, this message translates to:
  /// **'A few more answers, and this will show where you\'re sharp and where you\'re not.'**
  String get readEmpty;

  /// Look D, the profile: in the box when the reader has not picked where they want to be sharper, in the section just above.
  ///
  /// In en, this message translates to:
  /// **'Pick above where you want to be sharper, and your answers will show where you already are.'**
  String get readNoAim;

  /// Look D, Your journey: the line under the reader's goal, over its skills ranked by right answers.
  ///
  /// In en, this message translates to:
  /// **'The skills this goal takes, read from your answers: where you\'re sharp, and your blind spot.'**
  String get readLine;

  /// Look D, Your journey: heading over the skills the goal does not take, ranked the same way.
  ///
  /// In en, this message translates to:
  /// **'The rest of your profile'**
  String get readOthers;

  /// Look E: the one skill the reader trains this week, Monday to Sunday. Heading on the profile and in Your journey.
  ///
  /// In en, this message translates to:
  /// **'This week\'s focus'**
  String get focusTitle;

  /// Look E, free plan: how this week's skill was chosen: in turn from the skills the reader's goal takes.
  ///
  /// In en, this message translates to:
  /// **'Picked from your goal: a different skill each week.'**
  String get focusFromGoal;

  /// Look E, Astute+: how this week's skill was chosen: the one the reader got most wrong before the week began.
  ///
  /// In en, this message translates to:
  /// **'Picked from your answers: where you slip most.'**
  String get focusFromMisses;

  /// Look E, Your journey: under this week's skill. Cards that train it carry its small mark; on Sunday the week's result is shown.
  ///
  /// In en, this message translates to:
  /// **'Cards that train it carry its mark. On Sunday, how the week went.'**
  String get focusLine;

  /// Look E: last week's skill, before how its answers went on the line under it.
  ///
  /// In en, this message translates to:
  /// **'Last week: {skill}'**
  String focusLast(String skill);

  /// Look E, on Sunday: the skill of the week that starts on Monday.
  ///
  /// In en, this message translates to:
  /// **'From Monday: {skill}'**
  String focusNext(String skill);

  /// Look E, on Sunday: small heading over the week's result, its right answers out of those given.
  ///
  /// In en, this message translates to:
  /// **'How the week went'**
  String get focusResult;

  /// Look E, the profile on the free plan: what Astute+ changes: the week's skill is the one the reader slips on most.
  ///
  /// In en, this message translates to:
  /// **'With Astute+, your answers pick the focus: where you slip most.'**
  String get focusPlus;

  /// Look E: the sheet a card's small mark opens, under the skill's name: what the mark means.
  ///
  /// In en, this message translates to:
  /// **'This week you\'re training this skill: cards that train it carry this mark. On Sunday you\'ll see how it went.'**
  String get focusMarkBody;

  /// Look E, Explore: a shelf of cards that train this week's skill. skill is its name.
  ///
  /// In en, this message translates to:
  /// **'This week\'s focus: {skill}'**
  String focusShelf(String skill);

  /// Look E, Explore: the line under the shelf of this week's skill.
  ///
  /// In en, this message translates to:
  /// **'Cards that train it, not read yet.'**
  String get focusShelfLine;

  /// Look E: the button on the sheet a card's mark opens, to Your journey where the week is shown day by day.
  ///
  /// In en, this message translates to:
  /// **'Your week'**
  String get focusOpen;

  /// The reader's score in all the skills together: a number with no top, moved by every answer on a card (like a chess rating). Its name; Astute is the app's name.
  ///
  /// In en, this message translates to:
  /// **'Astute score'**
  String get scoreTitle;

  /// Under a score: how far it moved in the last seven days. n is the signed number, already formatted: "+24", "−8" or "0".
  ///
  /// In en, this message translates to:
  /// **'{n} this week'**
  String scoreWeek(String n);

  /// Under a skill's score that no answer has moved yet.
  ///
  /// In en, this message translates to:
  /// **'Your first answer starts it.'**
  String get scoreStart;

  /// Read out for the small chip beside the verdict on a card's back: how far this answer moved one of the reader's scores. name is the score's name, a skill's ("Money") or the Astute score's; n is the signed number, already formatted: "+12" or "−8".
  ///
  /// In en, this message translates to:
  /// **'{name}: {n} for this answer'**
  String scoreMoveLabel(String name, String n);

  /// On the sheet a skill's mark opens, after the reader's score in it: how many answers made it.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{from 1 answer} other{from {n} answers}}'**
  String scoreAnswers(int n);

  /// A video card's kind, said by VoiceOver with its length on its tile in Explore ("Video, 0:53").
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get videoKicker;

  /// What a tap on a video card does while its film is stopped, as VoiceOver says it.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get videoPlay;

  /// What a tap on a video card does while its film plays, as VoiceOver says it.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get videoPause;

  /// Button on a video card once its film has played to the end: plays it again from the start.
  ///
  /// In en, this message translates to:
  /// **'Watch again'**
  String get videoWatchAgain;

  /// On a video card whose film could not be fetched (no connection): a tap on the card tries again.
  ///
  /// In en, this message translates to:
  /// **'The film needs a connection. Tap to try again.'**
  String get videoOffline;

  /// Profile heading over the skills the reader picked, which opens the skills screen.
  ///
  /// In en, this message translates to:
  /// **'What you want to learn'**
  String get skillsRowTitle;

  /// A skill the reader may want to learn, by its key. Short: two of them share a row of tiles.
  ///
  /// In en, this message translates to:
  /// **'{key, select, critical{Critical thinking} decisions{Better decisions} money{Money and saving} numbers{Numbers and statistics} talk{Communication} persuade{Persuasion} people{Understanding people} fakes{Spotting fakes} science{Thinking like a scientist} focus{Focus} lead{Leadership} culture{General knowledge} other{{key}}}'**
  String skillName(String key);

  /// What a skill covers, in one short line, under its name on What to learn's sheet.
  ///
  /// In en, this message translates to:
  /// **'{key, select, critical{Telling a sound argument from a slippery one.} decisions{Choosing with odds and risks, not gut feel.} money{Prices, interest, offers: where your money goes.} numbers{Reading percentages and charts without being fooled.} talk{Being understood, out loud and in writing.} persuade{Convincing others, and noticing when you’re being convinced.} people{Why people do what they do.} fakes{Spotting fake news, doctored photos, inflated studies.} science{Testing an idea before believing it.} focus{Keeping your attention where it counts, for longer.} lead{Leading a group and deciding for everyone.} culture{History, science, art: the things everyone quotes.} other{}}'**
  String skillLine(String key);

  /// Paywall feature line under perkOwnFiveTitle: one short line.
  ///
  /// In en, this message translates to:
  /// **'At your level, and the ones you miss come back.'**
  String get perkFiveShort;

  /// Paywall feature: every path and every book in pills, whole (Astute+).
  ///
  /// In en, this message translates to:
  /// **'Books in 15 minutes, and every course'**
  String get perkShelvesTitle;

  /// Paywall feature line under perkShelvesTitle: one short line.
  ///
  /// In en, this message translates to:
  /// **'All open. The books, to listen to as well.'**
  String get perkShelvesLine;

  /// Paywall feature line under perkGapTitle: one short line.
  ///
  /// In en, this message translates to:
  /// **'How sure you are against how right you are.'**
  String get perkGapShort;

  /// Paywall feature line under perkReadTitle: one short line.
  ///
  /// In en, this message translates to:
  /// **'To open again whenever you like.'**
  String get perkReadShort;

  /// First step of the trial timeline under the paywall's button.
  ///
  /// In en, this message translates to:
  /// **'Today · all of Astute+, free'**
  String get trialToday;

  /// Second step of the trial timeline: the day, counted from today, a reminder that the trial is ending is sent.
  ///
  /// In en, this message translates to:
  /// **'Day {day} · we remind you'**
  String trialReminder(int day);

  /// The last step of the free trial under the paywall's button: the day the plan is charged, at the store's price, and that it renews automatically.
  ///
  /// In en, this message translates to:
  /// **'Day {day} · {price} {plan, select, year{a year} other{a month}}, renewing automatically until you cancel'**
  String trialCharge(int day, String price, String plan);

  /// Under the paywall's button, for a plan with no free days: what is charged today, and that it renews automatically.
  ///
  /// In en, this message translates to:
  /// **'{price}{suffix} charged today, renewing automatically until you cancel'**
  String chargedTodayRenews(String price, String suffix);

  /// Under the button that starts a subscription with free days, on a line of its own: the price once they are over, and that it renews automatically.
  ///
  /// In en, this message translates to:
  /// **'{days} days free, then {price}{suffix}, renewing automatically until you cancel'**
  String renewsAfterFree(int days, String price, String suffix);

  /// Under the paywall's terms: where the plan is cancelled, and by when. {where} is cancelWhereIos or cancelWhereAndroid.
  ///
  /// In en, this message translates to:
  /// **'Cancel any time in {where}, at least 24 hours before it renews.'**
  String cancelHow(String where);

  /// Where a subscription is cancelled on an iPhone, as the Settings app names it.
  ///
  /// In en, this message translates to:
  /// **'Settings › your name › Subscriptions'**
  String get cancelWhereIos;

  /// Where a subscription is cancelled on Android, as the Play Store names it.
  ///
  /// In en, this message translates to:
  /// **'Google Play › Payments & subscriptions › Subscriptions'**
  String get cancelWhereAndroid;

  /// On the paywall while the store is asked for its prices. apple is the App Store; other is Google Play.
  ///
  /// In en, this message translates to:
  /// **'{store, select, apple{Asking the App Store for the prices…} other{Asking Google Play for the prices…}}'**
  String storeAsking(String store);

  /// On the paywall when the store did not answer, in place of the plans; and after a restore that could not reach it.
  ///
  /// In en, this message translates to:
  /// **'{store, select, apple{Couldn’t reach the App Store} other{Couldn’t reach Google Play}}'**
  String storeUnreachable(String store);

  /// Under storeUnreachable on the paywall.
  ///
  /// In en, this message translates to:
  /// **'The prices and the free trial come from the store. Check your connection and try again.'**
  String get storeUnreachableLine;

  /// The button that asks the store again.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// After a purchase that waits on someone's approval (Ask to Buy, a bank): not a failure.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval. Astute+ opens as soon as the payment goes through.'**
  String get purchasePending;

  /// The paywall's button while a purchase is under way.
  ///
  /// In en, this message translates to:
  /// **'One moment…'**
  String get oneMoment;

  /// The line under the ring while the store confirms a purchase the reader has just paid for, before anything is celebrated.
  ///
  /// In en, this message translates to:
  /// **'Confirming your payment…'**
  String get purchaseConfirming;

  /// The same wait when it runs long (no network, a slow store): the payment is not lost, and Astute+ turns on by itself when the answer comes.
  ///
  /// In en, this message translates to:
  /// **'This is taking longer than usual. Your payment is safe: Astute+ turns on by itself.'**
  String get purchaseConfirmingSlow;

  /// What a screen reader says for the cross that closes the paywall.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeLabel;

  /// No description provided for @thatDidNotGoThrough.
  ///
  /// In en, this message translates to:
  /// **'That did not go through.'**
  String get thatDidNotGoThrough;

  /// No description provided for @plusIsBack.
  ///
  /// In en, this message translates to:
  /// **'Astute+ is back.'**
  String get plusIsBack;

  /// No description provided for @nothingToRestore.
  ///
  /// In en, this message translates to:
  /// **'Nothing to restore on this account.'**
  String get nothingToRestore;

  /// No description provided for @planYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get planYearly;

  /// No description provided for @planMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get planMonthly;

  /// No description provided for @perYearShort.
  ///
  /// In en, this message translates to:
  /// **'/yr'**
  String get perYearShort;

  /// No description provided for @perMonthShort.
  ///
  /// In en, this message translates to:
  /// **'/mo'**
  String get perMonthShort;

  /// No description provided for @perYear.
  ///
  /// In en, this message translates to:
  /// **'per year'**
  String get perYear;

  /// No description provided for @aMonth.
  ///
  /// In en, this message translates to:
  /// **'{price} a month'**
  String aMonth(String price);

  /// No description provided for @savePercent.
  ///
  /// In en, this message translates to:
  /// **'SAVE {n}%'**
  String savePercent(int n);

  /// No description provided for @perMonth.
  ///
  /// In en, this message translates to:
  /// **'per month'**
  String get perMonth;

  /// No description provided for @billedMonthly.
  ///
  /// In en, this message translates to:
  /// **'billed monthly'**
  String get billedMonthly;

  /// No description provided for @cancelTheTrial.
  ///
  /// In en, this message translates to:
  /// **'Cancel the trial'**
  String get cancelTheTrial;

  /// No description provided for @cancelAnyTime.
  ///
  /// In en, this message translates to:
  /// **'Cancel any time'**
  String get cancelAnyTime;

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restorePurchases;

  /// Link under the paywall to the terms of use (Apple's standard licence). Shares one line with Restore purchases and the privacy link, so keep it short.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get termsOfUse;

  /// Link under the paywall to the privacy policy. Shares one line with Restore purchases and the terms link, so keep it short.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @planPrice.
  ///
  /// In en, this message translates to:
  /// **'{label}, {price} {per}'**
  String planPrice(String label, String price, String per);

  /// No description provided for @pickASideNoRightAnswer.
  ///
  /// In en, this message translates to:
  /// **'Pick a side. There is no right answer.'**
  String get pickASideNoRightAnswer;

  /// No description provided for @estimateCloseEnough.
  ///
  /// In en, this message translates to:
  /// **'Estimate. Close enough counts.'**
  String get estimateCloseEnough;

  /// No description provided for @tapToReveal.
  ///
  /// In en, this message translates to:
  /// **'Tap to reveal'**
  String get tapToReveal;

  /// The verdict on the back of a card answered right, set large.
  ///
  /// In en, this message translates to:
  /// **'Right.'**
  String get verdictRight;

  /// The verdict on the back of an estimate placed close enough, set large.
  ///
  /// In en, this message translates to:
  /// **'Close enough.'**
  String get verdictClose;

  /// The verdict on the back of a card answered wrong, set large: kind, not a scolding.
  ///
  /// In en, this message translates to:
  /// **'Not quite.'**
  String get verdictWrong;

  /// Under the verdict: how sure the reader said they were. {pct} is 50 to 90.
  ///
  /// In en, this message translates to:
  /// **'You were {pct}% sure.'**
  String verdictSure(int pct);

  /// A card's back, after the verdict, when the answer was wrong: what the reader said, quoted, or as a number. The right answer follows after a dot.
  ///
  /// In en, this message translates to:
  /// **'You said {given}'**
  String verdictYouSaid(String given);

  /// A card's back, after the verdict, when the answer was wrong: what the reader said, quoted or as a number, and how sure they were. The number and its words never part across lines.
  ///
  /// In en, this message translates to:
  /// **'You said {given}, {pct}% sure'**
  String verdictYouSaidSure(String given, int pct);

  /// A card's back, after what the reader said when it was wrong: the right answer, quoted, or as a number.
  ///
  /// In en, this message translates to:
  /// **'Right: {answer}'**
  String verdictRightIs(String answer);

  /// A card's back, after what the reader said when an estimate was wrong: the right answer, and what counted as close enough.
  ///
  /// In en, this message translates to:
  /// **'Right: {answer} ({low} to {high} counted)'**
  String verdictRightWithin(String answer, String low, String high);

  /// No description provided for @giveMeANudge.
  ///
  /// In en, this message translates to:
  /// **'Give me a nudge'**
  String get giveMeANudge;

  /// No description provided for @beingRightMattersLess.
  ///
  /// In en, this message translates to:
  /// **'Being right matters less than knowing how often you are.'**
  String get beingRightMattersLess;

  /// No description provided for @writeItBeforeTheirs.
  ///
  /// In en, this message translates to:
  /// **'Write it before you read theirs.'**
  String get writeItBeforeTheirs;

  /// No description provided for @youAnsweredThisOne.
  ///
  /// In en, this message translates to:
  /// **'You answered this one.'**
  String get youAnsweredThisOne;

  /// No description provided for @reviewGotIt.
  ///
  /// In en, this message translates to:
  /// **'You got it'**
  String get reviewGotIt;

  /// No description provided for @reviewNotThisTime.
  ///
  /// In en, this message translates to:
  /// **'Not this time'**
  String get reviewNotThisTime;

  /// No description provided for @reviewSkipped.
  ///
  /// In en, this message translates to:
  /// **'You skipped this one'**
  String get reviewSkipped;

  /// No description provided for @reviewYourSide.
  ///
  /// In en, this message translates to:
  /// **'Your side'**
  String get reviewYourSide;

  /// No description provided for @reviewYourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get reviewYourAnswer;

  /// No description provided for @reviewTapForWhy.
  ///
  /// In en, this message translates to:
  /// **'Tap an answer to see why.'**
  String get reviewTapForWhy;

  /// On a card read again, under an answer that was typed or placed: what the reader answered.
  ///
  /// In en, this message translates to:
  /// **'Your answer: {answer}'**
  String reviewYouSaid(String answer);

  /// No description provided for @difficultyLabel.
  ///
  /// In en, this message translates to:
  /// **'{id, select, easy{Easy} medium{Medium} hard{Hard} other{{id}}}'**
  String difficultyLabel(String id);

  /// No description provided for @commitBeforeYouTurn.
  ///
  /// In en, this message translates to:
  /// **'{difficulty} · commit, then turn it.'**
  String commitBeforeYouTurn(String difficulty);

  /// No description provided for @yourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get yourAnswer;

  /// No description provided for @checkMyAnswer.
  ///
  /// In en, this message translates to:
  /// **'Check my answer'**
  String get checkMyAnswer;

  /// No description provided for @howSureAreYou.
  ///
  /// In en, this message translates to:
  /// **'How sure are you?'**
  String get howSureAreYou;

  /// No description provided for @percentSure.
  ///
  /// In en, this message translates to:
  /// **'{n} percent sure'**
  String percentSure(int n);

  /// No description provided for @inOneLineWhy.
  ///
  /// In en, this message translates to:
  /// **'In one line — why?'**
  String get inOneLineWhy;

  /// No description provided for @because.
  ///
  /// In en, this message translates to:
  /// **'Because…'**
  String get because;

  /// No description provided for @nowShowMeTheOtherSide.
  ///
  /// In en, this message translates to:
  /// **'Now show me the other side'**
  String get nowShowMeTheOtherSide;

  /// No description provided for @skipShowMeAnyway.
  ///
  /// In en, this message translates to:
  /// **'Skip — show me anyway'**
  String get skipShowMeAnyway;

  /// No description provided for @youTookCaps.
  ///
  /// In en, this message translates to:
  /// **'YOU TOOK'**
  String get youTookCaps;

  /// No description provided for @putSimplyCaps.
  ///
  /// In en, this message translates to:
  /// **'PUT SIMPLY'**
  String get putSimplyCaps;

  /// No description provided for @explainLikeImThree.
  ///
  /// In en, this message translates to:
  /// **'Explain it like I am three'**
  String get explainLikeImThree;

  /// No description provided for @whatTheOtherSideSaysCaps.
  ///
  /// In en, this message translates to:
  /// **'WHAT THE OTHER SIDE SAYS'**
  String get whatTheOtherSideSaysCaps;

  /// No description provided for @whatTheOtherSideSays.
  ///
  /// In en, this message translates to:
  /// **'What the other side says'**
  String get whatTheOtherSideSays;

  /// No description provided for @theTrap.
  ///
  /// In en, this message translates to:
  /// **'The trap: {trap}'**
  String theTrap(String trap);

  /// No description provided for @youTookTheSide.
  ///
  /// In en, this message translates to:
  /// **'You took the side: {side}'**
  String youTookTheSide(String side);

  /// No description provided for @atPercentSure.
  ///
  /// In en, this message translates to:
  /// **' at {n}% sure'**
  String atPercentSure(int n);

  /// No description provided for @youGotThisOne.
  ///
  /// In en, this message translates to:
  /// **'You got this one{sure}'**
  String youGotThisOne(String sure);

  /// No description provided for @youSaidAnswer.
  ///
  /// In en, this message translates to:
  /// **'You said {answer}{sure}'**
  String youSaidAnswer(String answer, String sure);

  /// No description provided for @swipeForTheNextOne.
  ///
  /// In en, this message translates to:
  /// **'Swipe for the next one'**
  String get swipeForTheNextOne;

  /// No description provided for @musicSound.
  ///
  /// In en, this message translates to:
  /// **'Sound in music cards'**
  String get musicSound;

  /// No description provided for @musicSoundIsOff.
  ///
  /// In en, this message translates to:
  /// **'Sound is off for music cards.'**
  String get musicSoundIsOff;

  /// No description provided for @musicSoundTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get musicSoundTurnOn;

  /// No description provided for @thatWasTheOnlyOne.
  ///
  /// In en, this message translates to:
  /// **'That was the only one'**
  String get thatWasTheOnlyOne;

  /// Under the re-read deck, on its last card: the next throw ends the deck.
  ///
  /// In en, this message translates to:
  /// **'The last one'**
  String get lastOne;

  /// The card after the last one in a re-read deck. {word} is how many cards there were, as countWord says it: 'eight'.
  ///
  /// In en, this message translates to:
  /// **'That\'s all {word}.'**
  String deckEndTitle(String word);

  /// The quiet button on the card after the last one: back to the first card of the deck.
  ///
  /// In en, this message translates to:
  /// **'Start again from the first'**
  String get deckEndAgain;

  /// No description provided for @indexOfN.
  ///
  /// In en, this message translates to:
  /// **'{i}/{n}'**
  String indexOfN(int i, int n);

  /// No description provided for @couldNotRenderCard.
  ///
  /// In en, this message translates to:
  /// **'Could not render the card.'**
  String get couldNotRenderCard;

  /// No description provided for @textCopiedInstead.
  ///
  /// In en, this message translates to:
  /// **'Text copied instead.'**
  String get textCopiedInstead;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard.'**
  String get copiedToClipboard;

  /// No description provided for @rendering.
  ///
  /// In en, this message translates to:
  /// **'Rendering…'**
  String get rendering;

  /// No description provided for @theSourceGoesWithIt.
  ///
  /// In en, this message translates to:
  /// **'The source goes with it'**
  String get theSourceGoesWithIt;

  /// No description provided for @shareMyDay.
  ///
  /// In en, this message translates to:
  /// **'Share day'**
  String get shareMyDay;

  /// No description provided for @climbedTo.
  ///
  /// In en, this message translates to:
  /// **'Today took you up to {rung}'**
  String climbedTo(String rung);

  /// No description provided for @rightOfAsked.
  ///
  /// In en, this message translates to:
  /// **'{right} of {asked} right'**
  String rightOfAsked(int right, int asked);

  /// No description provided for @saidSure.
  ///
  /// In en, this message translates to:
  /// **'said {sure}% sure'**
  String saidSure(int sure);

  /// No description provided for @cardsCameBack.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{A card you answered days ago, back to see if it stuck} other{{n} cards you answered days ago, back to see if they stuck}}'**
  String cardsCameBack(int n);

  /// No description provided for @cameBack.
  ///
  /// In en, this message translates to:
  /// **'Do you still remember?'**
  String get cameBack;

  /// No description provided for @holdACardYouLike.
  ///
  /// In en, this message translates to:
  /// **'Hold a card you like'**
  String get holdACardYouLike;

  /// No description provided for @likedToday.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 liked today} other{{n} liked today}}'**
  String likedToday(int n);

  /// No description provided for @liked.
  ///
  /// In en, this message translates to:
  /// **'Liked'**
  String get liked;

  /// No description provided for @likedN.
  ///
  /// In en, this message translates to:
  /// **'Liked · {n}'**
  String likedN(int n);

  /// No description provided for @nothingLikedYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing liked yet'**
  String get nothingLikedYet;

  /// No description provided for @likeThisPill.
  ///
  /// In en, this message translates to:
  /// **'Like this card'**
  String get likeThisPill;

  /// No description provided for @removeFromLiked.
  ///
  /// In en, this message translates to:
  /// **'Remove from liked'**
  String get removeFromLiked;

  /// No description provided for @removedFromLiked.
  ///
  /// In en, this message translates to:
  /// **'Removed from liked.'**
  String get removedFromLiked;

  /// No description provided for @lessLikeThis.
  ///
  /// In en, this message translates to:
  /// **'Less like this'**
  String get lessLikeThis;

  /// No description provided for @whatYouLikedLandsHere.
  ///
  /// In en, this message translates to:
  /// **'The ones you\'d read again'**
  String get whatYouLikedLandsHere;

  /// No description provided for @holdToLikeLandsHere.
  ///
  /// In en, this message translates to:
  /// **'Hold any card you like and it lands here — and the app deals you more of the same.'**
  String get holdToLikeLandsHere;

  /// No description provided for @tapTheBookmarkLandsHere.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark on any card and it lands here — the ones that changed how you think, kept.'**
  String get tapTheBookmarkLandsHere;

  /// No description provided for @nudgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your five are ready'**
  String get nudgeTitle;

  /// The title of the evening reminder on a day whose five cards are still unread; under it stands the question of the next card. Calm, never a reproach.
  ///
  /// In en, this message translates to:
  /// **'Still time for today’s five'**
  String get nudgeEveningTitle;

  /// No description provided for @nudgeBookTitle.
  ///
  /// In en, this message translates to:
  /// **'Free this week'**
  String get nudgeBookTitle;

  /// The Monday reminder: the week's free book, its author, and how long its big ideas take.
  ///
  /// In en, this message translates to:
  /// **'{title}, by {author}: the big ideas in {minutes} minutes.'**
  String nudgeBookBody(String title, String author, int minutes);

  /// No description provided for @nudgeFreezeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your freeze is holding'**
  String get nudgeFreezeTitle;

  /// No description provided for @nudgeFreezeBody.
  ///
  /// In en, this message translates to:
  /// **'Yesterday is covered. Today: {question}'**
  String nudgeFreezeBody(String question);

  /// No description provided for @nudgeSureTitle.
  ///
  /// In en, this message translates to:
  /// **'You were sure about this one'**
  String get nudgeSureTitle;

  /// No description provided for @nudgeSureBody.
  ///
  /// In en, this message translates to:
  /// **'{question} — you said {sure}%.'**
  String nudgeSureBody(String question, int sure);

  /// No description provided for @nudgeTwoWeeksTitle.
  ///
  /// In en, this message translates to:
  /// **'Two weeks ago you had read {read} cards'**
  String nudgeTwoWeeksTitle(int read);

  /// No description provided for @nudgeTwoWeeksBody.
  ///
  /// In en, this message translates to:
  /// **'Your confidence sat {gap} points off. Today: {question}'**
  String nudgeTwoWeeksBody(int gap, String question);

  /// No description provided for @nudgeTwoWeeksBodyNoGap.
  ///
  /// In en, this message translates to:
  /// **'{answered} answered so far. Today: {question}'**
  String nudgeTwoWeeksBodyNoGap(int answered, String question);

  /// No description provided for @yourJourney.
  ///
  /// In en, this message translates to:
  /// **'Your journey'**
  String get yourJourney;

  /// Under the title of Your journey, once a figure on it has moved since the reader last opened it: when that was. The figures that moved count up from there and carry a small mark of how far (journeySinceMark). days is how many days ago the last visit was: 0 for earlier today.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Since your last visit, earlier today} =1{Since your last visit, yesterday} other{Since your last visit, {days} days ago}}'**
  String journeySince(int days);

  /// Read aloud for the small mark beside a figure of Your journey that moved since the reader last opened it. n is the move with its sign, already formatted: "+12", "−3", "+6%".
  ///
  /// In en, this message translates to:
  /// **'{n} since your last visit'**
  String journeySinceMark(String n);

  /// No description provided for @thePath.
  ///
  /// In en, this message translates to:
  /// **'The path'**
  String get thePath;

  /// No description provided for @youAreHere.
  ///
  /// In en, this message translates to:
  /// **'YOU ARE HERE'**
  String get youAreHere;

  /// No description provided for @reachedOn.
  ///
  /// In en, this message translates to:
  /// **'Reached {date}'**
  String reachedOn(String date);

  /// No description provided for @readSoFar.
  ///
  /// In en, this message translates to:
  /// **'{n} of {of} read so far'**
  String readSoFar(int n, int of);

  /// No description provided for @nRead.
  ///
  /// In en, this message translates to:
  /// **'{n} read'**
  String nRead(int n);

  /// No description provided for @topLevel.
  ///
  /// In en, this message translates to:
  /// **'Top level'**
  String get topLevel;

  /// No description provided for @plusNToday.
  ///
  /// In en, this message translates to:
  /// **'+{n} today'**
  String plusNToday(int n);

  /// No description provided for @bySubject.
  ///
  /// In en, this message translates to:
  /// **'By subject'**
  String get bySubject;

  /// No description provided for @pts.
  ///
  /// In en, this message translates to:
  /// **'points'**
  String get pts;

  /// No description provided for @nStillWithYou.
  ///
  /// In en, this message translates to:
  /// **'{n} still with you'**
  String nStillWithYou(int n);

  /// No description provided for @nMoves.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 move} other{{n} moves}}'**
  String nMoves(int n);

  /// No description provided for @scoreStartsToday.
  ///
  /// In en, this message translates to:
  /// **'Your score starts with today\'s five.'**
  String get scoreStartsToday;

  /// No description provided for @anonymousUsage.
  ///
  /// In en, this message translates to:
  /// **'Usage data'**
  String get anonymousUsage;

  /// No description provided for @anonymousUsageLine.
  ///
  /// In en, this message translates to:
  /// **'How the app is used — what gets read, kept and said, and what goes wrong — so the next cards are better ones. Never your name, your email, or anything you write.'**
  String get anonymousUsageLine;

  /// No description provided for @usageOn.
  ///
  /// In en, this message translates to:
  /// **'Shared, without your name or your words.'**
  String get usageOn;

  /// No description provided for @usageOff.
  ///
  /// In en, this message translates to:
  /// **'Nothing more is measured.'**
  String get usageOff;

  /// The question about usage data, asked on a calm card on the first finished day's shelf, after the day's celebration and the reminder, before anything is measured: may Astute measure how the app is used? It stays until answered.
  ///
  /// In en, this message translates to:
  /// **'Help make Astute better?'**
  String get consentTitle;

  /// Profile's Usage data, and builds before this one: what would be shared, and what never is.
  ///
  /// In en, this message translates to:
  /// **'Share how you use the app — never your name, your email or what you write.'**
  String get consentLine;

  /// On the card that asks about usage data on the first finished day's shelf, under consentTitle: what a yes lets the app do, and what it never does. True to the privacy policy: PostHog keeps a short profile of counts under a random id, so never promise 'no profile'. One sentence.
  ///
  /// In en, this message translates to:
  /// **'We count how the app is used, with no advertising and never your name.'**
  String get consentCardLine;

  /// The answer that keeps measurement off. Exactly as prominent as consentYes, side by side.
  ///
  /// In en, this message translates to:
  /// **'No, thanks'**
  String get consentNo;

  /// The answer that turns measurement on. Exactly as prominent as consentNo, side by side.
  ///
  /// In en, this message translates to:
  /// **'Yes, share'**
  String get consentYes;

  /// The foot of the card that asks about usage data: where the answer can be changed. {profile} is the Profile tab's name (tabProfile), {setting} the switch's (anonymousUsage).
  ///
  /// In en, this message translates to:
  /// **'You can change this any time in {profile}, under {setting}.'**
  String consentChangeLater(String profile, String setting);

  /// The title of Which parts: the page where the reader picks which genres of each subject they want, offered once on the shelf from the third finished day, and over the offer itself.
  ///
  /// In en, this message translates to:
  /// **'Which parts?'**
  String get genresTitle;

  /// No description provided for @genresLine.
  ///
  /// In en, this message translates to:
  /// **'Tap a genre to skip it. Hold one and the smaller topics inside open right below.'**
  String get genresLine;

  /// On the finished day's shelf, once, from the third finished day: under genresTitle, why Which parts is offered now and what it does. Two short sentences.
  ///
  /// In en, this message translates to:
  /// **'A few days in, you know the cards. Inside each subject, keep the parts you want and leave the rest.'**
  String get partsOfferLine;

  /// No description provided for @partsOfferRow.
  ///
  /// In en, this message translates to:
  /// **'Pick the parts of each subject you like'**
  String get partsOfferRow;

  /// The offer of Which parts on the shelf: its button, which opens the page. Short.
  ///
  /// In en, this message translates to:
  /// **'Choose the parts'**
  String get partsOfferChoose;

  /// The offer of Which parts on the shelf: the quiet way to let it go. It is not offered again.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get partsOfferNotNow;

  /// No description provided for @insideGenre.
  ///
  /// In en, this message translates to:
  /// **'Inside'**
  String get insideGenre;

  /// No description provided for @nOfSixOn.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total} on'**
  String nOfSixOn(int n, int total);

  /// No description provided for @offInYourMix.
  ///
  /// In en, this message translates to:
  /// **'off in your mix'**
  String get offInYourMix;

  /// No description provided for @continueGenresOn.
  ///
  /// In en, this message translates to:
  /// **'Continue · {on} of {total} genres on'**
  String continueGenresOn(int on, int total);

  /// No description provided for @mixRarely.
  ///
  /// In en, this message translates to:
  /// **'Rarely'**
  String get mixRarely;

  /// No description provided for @mixSometimes.
  ///
  /// In en, this message translates to:
  /// **'Sometimes'**
  String get mixSometimes;

  /// No description provided for @mixOften.
  ///
  /// In en, this message translates to:
  /// **'Often'**
  String get mixOften;

  /// No description provided for @mixALot.
  ///
  /// In en, this message translates to:
  /// **'A lot'**
  String get mixALot;

  /// No description provided for @mixFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get mixFull;

  /// No description provided for @forYouChip.
  ///
  /// In en, this message translates to:
  /// **'FOR YOU'**
  String get forYouChip;

  /// No description provided for @againChip.
  ///
  /// In en, this message translates to:
  /// **'AGAIN'**
  String get againChip;

  /// On the card after the fifth, offering Astute+: what it gives from tomorrow. All five chosen for the reader, at their level, and the cards they miss come back (reviews are Astute+ only).
  ///
  /// In en, this message translates to:
  /// **'Five cards a day chosen for you: from your mix, at your level, and the ones you miss come back. From tomorrow.'**
  String get magicLine;

  /// No description provided for @plusCardHeadline.
  ///
  /// In en, this message translates to:
  /// **'Make all five yours.'**
  String get plusCardHeadline;

  /// No description provided for @plusCardLine.
  ///
  /// In en, this message translates to:
  /// **'Five cards a day from your mix, at your level. Your journey. Your whole archive.'**
  String get plusCardLine;

  /// No description provided for @archiveBeforeThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Before this week'**
  String get archiveBeforeThisWeek;

  /// The note the evening of a seventh day in a row on the free plan: tomorrow has one more card of the reader's own, so three of the five are chosen for them. Not "a week kept", which is five days of a calendar week.
  ///
  /// In en, this message translates to:
  /// **'Seven days in a row: tomorrow three of the five are yours.'**
  String get weekKeptThreeOwn;

  /// The note the evening of a seventh day in a row on the free plan, when tomorrow is also Sunday: the extra card of the reader's own and Sunday's both, so four of the five cards are chosen for them.
  ///
  /// In en, this message translates to:
  /// **'Seven days in a row, and tomorrow is Sunday: four of the five are yours.'**
  String get weekKeptSundayFourOwn;

  /// No description provided for @topOfTheWeek.
  ///
  /// In en, this message translates to:
  /// **'Top of the week'**
  String get topOfTheWeek;

  /// No description provided for @topOfTheMonth.
  ///
  /// In en, this message translates to:
  /// **'Top of the month'**
  String get topOfTheMonth;

  /// No description provided for @topIn.
  ///
  /// In en, this message translates to:
  /// **'Top in {subject}'**
  String topIn(String subject);

  /// No description provided for @topLineWeek.
  ///
  /// In en, this message translates to:
  /// **'Most liked, saved and said in the last 7 days'**
  String get topLineWeek;

  /// No description provided for @topLineMonth.
  ///
  /// In en, this message translates to:
  /// **'Most liked, saved and said in the last 30 days'**
  String get topLineMonth;

  /// No description provided for @topWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get topWeek;

  /// No description provided for @topMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get topMonth;

  /// No description provided for @topReaders.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 reader} other{{n} readers}}'**
  String topReaders(int n);

  /// Explore: the name of the shelf that stands in the readers' top list's place while real readers' counts are too few to make a list (fewer than five cards each held by three readers or more). The cards are picked by Astute, not by readers: the name must not suggest popularity, a ranking or a chart.
  ///
  /// In en, this message translates to:
  /// **'Astute’s picks'**
  String get topPicksTitle;

  /// Explore: the line under that shelf's name.
  ///
  /// In en, this message translates to:
  /// **'Good cards to start with.'**
  String get topPicksLine;

  /// No description provided for @readMark.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get readMark;

  /// No description provided for @lovedSinceTheStart.
  ///
  /// In en, this message translates to:
  /// **'Loved since the start'**
  String get lovedSinceTheStart;

  /// No description provided for @lovedIn.
  ///
  /// In en, this message translates to:
  /// **'Loved in {subject}'**
  String lovedIn(String subject);

  /// No description provided for @lovedLine.
  ///
  /// In en, this message translates to:
  /// **'What readers kept most, and you have not read yet'**
  String get lovedLine;

  /// No description provided for @forYouShelf.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get forYouShelf;

  /// No description provided for @forYouLine.
  ///
  /// In en, this message translates to:
  /// **'What your reading puts first'**
  String get forYouLine;

  /// Read aloud by a screen reader where a card's drawing is being fetched.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get cardComing;

  /// On a card whose drawing cannot be fetched: there is no internet connection.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get cardNoSignal;

  /// Under cardNoSignal: the drawing comes on its own once the phone is online again.
  ///
  /// In en, this message translates to:
  /// **'It appears as soon as you\'re back online.'**
  String get cardNoSignalLine;

  /// No description provided for @exploreOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. This is Explore as it was last read.'**
  String get exploreOffline;

  /// No description provided for @askYourselfCaps.
  ///
  /// In en, this message translates to:
  /// **'ASK YOURSELF'**
  String get askYourselfCaps;

  /// No description provided for @themeMyths.
  ///
  /// In en, this message translates to:
  /// **'Myths, busted'**
  String get themeMyths;

  /// No description provided for @themeMythsLine.
  ///
  /// In en, this message translates to:
  /// **'What almost everyone believes, and why it is wrong'**
  String get themeMythsLine;

  /// No description provided for @themeParadoxes.
  ///
  /// In en, this message translates to:
  /// **'Paradoxes'**
  String get themeParadoxes;

  /// No description provided for @themeParadoxesLine.
  ///
  /// In en, this message translates to:
  /// **'Two true things that should not both be true'**
  String get themeParadoxesLine;

  /// No description provided for @themeNumbers.
  ///
  /// In en, this message translates to:
  /// **'Numbers that surprise'**
  String get themeNumbers;

  /// No description provided for @themeNumbersLine.
  ///
  /// In en, this message translates to:
  /// **'Where the figure is the twist'**
  String get themeNumbersLine;

  /// No description provided for @themePractical.
  ///
  /// In en, this message translates to:
  /// **'Use it today'**
  String get themePractical;

  /// No description provided for @themePracticalLine.
  ///
  /// In en, this message translates to:
  /// **'Something to try, or to drop into a conversation, before tonight'**
  String get themePracticalLine;

  /// No description provided for @themeOrigins.
  ///
  /// In en, this message translates to:
  /// **'Where it came from'**
  String get themeOrigins;

  /// No description provided for @themeOriginsLine.
  ///
  /// In en, this message translates to:
  /// **'The beginnings of things you use every day'**
  String get themeOriginsLine;

  /// No description provided for @themeStories.
  ///
  /// In en, this message translates to:
  /// **'True stories'**
  String get themeStories;

  /// No description provided for @themeStoriesLine.
  ///
  /// In en, this message translates to:
  /// **'Things that really happened'**
  String get themeStoriesLine;

  /// No description provided for @storyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to go on · hold to pause'**
  String get storyHint;

  /// No description provided for @storyTapOn.
  ///
  /// In en, this message translates to:
  /// **'Tap to go on'**
  String get storyTapOn;

  /// No description provided for @storyPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get storyPrevious;

  /// No description provided for @storyClose.
  ///
  /// In en, this message translates to:
  /// **'Close the story'**
  String get storyClose;

  /// No description provided for @storySave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get storySave;

  /// No description provided for @storySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get storySaved;

  /// No description provided for @storyShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get storyShare;

  /// No description provided for @storyOpenCard.
  ///
  /// In en, this message translates to:
  /// **'Open the card'**
  String get storyOpenCard;

  /// No description provided for @themeDebates.
  ///
  /// In en, this message translates to:
  /// **'Pick a side'**
  String get themeDebates;

  /// No description provided for @themeDebatesLine.
  ///
  /// In en, this message translates to:
  /// **'No right answer, only a better argument'**
  String get themeDebatesLine;

  /// No description provided for @themeWorkItOut.
  ///
  /// In en, this message translates to:
  /// **'Work it out'**
  String get themeWorkItOut;

  /// No description provided for @themeWorkItOutLine.
  ///
  /// In en, this message translates to:
  /// **'Guess the number before the card tells you'**
  String get themeWorkItOutLine;

  /// No description provided for @themeSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen, not read'**
  String get themeSeen;

  /// No description provided for @themeSeenLine.
  ///
  /// In en, this message translates to:
  /// **'Cards that draw their point'**
  String get themeSeenLine;

  /// No description provided for @themeSharpest.
  ///
  /// In en, this message translates to:
  /// **'For the sharpest'**
  String get themeSharpest;

  /// No description provided for @themeSharpestLine.
  ///
  /// In en, this message translates to:
  /// **'The hardest cards there are'**
  String get themeSharpestLine;

  /// No description provided for @themePast0.
  ///
  /// In en, this message translates to:
  /// **'The ancient world'**
  String get themePast0;

  /// No description provided for @themePast1.
  ///
  /// In en, this message translates to:
  /// **'The 1600s to the 1800s'**
  String get themePast1;

  /// No description provided for @themePast2.
  ///
  /// In en, this message translates to:
  /// **'The last century'**
  String get themePast2;

  /// No description provided for @themePastLine.
  ///
  /// In en, this message translates to:
  /// **'A different age every time it comes round'**
  String get themePastLine;

  /// No description provided for @themePlace0.
  ///
  /// In en, this message translates to:
  /// **'Asia and the Middle East'**
  String get themePlace0;

  /// No description provided for @themePlace1.
  ///
  /// In en, this message translates to:
  /// **'The Americas'**
  String get themePlace1;

  /// No description provided for @themePlace2.
  ///
  /// In en, this message translates to:
  /// **'Europe'**
  String get themePlace2;

  /// No description provided for @themePlaceLine.
  ///
  /// In en, this message translates to:
  /// **'A different part of the world every time it comes round'**
  String get themePlaceLine;

  /// No description provided for @themeTrueOrFalse.
  ///
  /// In en, this message translates to:
  /// **'True or false?'**
  String get themeTrueOrFalse;

  /// No description provided for @themeTrueOrFalseLine.
  ///
  /// In en, this message translates to:
  /// **'Decide before you flip. Most people get these wrong'**
  String get themeTrueOrFalseLine;

  /// No description provided for @themeReasoning.
  ///
  /// In en, this message translates to:
  /// **'Just reasoning'**
  String get themeReasoning;

  /// No description provided for @themeReasoningLine.
  ///
  /// In en, this message translates to:
  /// **'No facts to know: only a way to think it through'**
  String get themeReasoningLine;

  /// No description provided for @themeIdeas.
  ///
  /// In en, this message translates to:
  /// **'Big ideas'**
  String get themeIdeas;

  /// No description provided for @themeIdeasLine.
  ///
  /// In en, this message translates to:
  /// **'The theory behind things, one idea at a time'**
  String get themeIdeasLine;

  /// No description provided for @themeCurious.
  ///
  /// In en, this message translates to:
  /// **'Just curious'**
  String get themeCurious;

  /// No description provided for @themeCuriousLine.
  ///
  /// In en, this message translates to:
  /// **'For the pleasure of knowing why'**
  String get themeCuriousLine;

  /// No description provided for @themeMoving.
  ///
  /// In en, this message translates to:
  /// **'Still moving'**
  String get themeMoving;

  /// No description provided for @themeMovingLine.
  ///
  /// In en, this message translates to:
  /// **'Things that are changing now, and why they matter'**
  String get themeMovingLine;

  /// No description provided for @themeHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'How it really works'**
  String get themeHowItWorks;

  /// No description provided for @themeHowItWorksLine.
  ///
  /// In en, this message translates to:
  /// **'The mechanism behind something you see every day'**
  String get themeHowItWorksLine;

  /// No description provided for @themePuzzles.
  ///
  /// In en, this message translates to:
  /// **'Work it out'**
  String get themePuzzles;

  /// No description provided for @themePuzzlesLine.
  ///
  /// In en, this message translates to:
  /// **'Puzzles you can solve with a pen and a minute'**
  String get themePuzzlesLine;

  /// Your journey, Review the week, on the free plan: under its button, how many of the week's cards are past the first five, and the way to Astute+.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 more from your week with Astute+} other{{n} more from your week with Astute+}}'**
  String weekRecapMore(int n);

  /// Your journey: the name of its last chapter, set in capitals after the chapter's number. The week's cards gone over again, each card that asks asked once more.
  ///
  /// In en, this message translates to:
  /// **'Review the week'**
  String get weekReviewTitle;

  /// Your journey, Review the week: the line under the chapter's name, over two or three of the week's questions.
  ///
  /// In en, this message translates to:
  /// **'The questions from your cards this week. Answer them again: that\'s how they stay.'**
  String get weekReviewLine;

  /// Your journey, Review the week: the button that plays the week's cards again, full size, from the first.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get weekReviewGo;

  /// Your journey, Review the week, before any card has been read this week (Monday on).
  ///
  /// In en, this message translates to:
  /// **'The cards you read this week come back here, to go over again.'**
  String get weekReviewNone;

  /// No description provided for @plusInTheApp.
  ///
  /// In en, this message translates to:
  /// **'Astute+ is in the app: download Astute on iPhone or Android to start your free trial.'**
  String get plusInTheApp;

  /// Purchase success screen (design 129a).
  ///
  /// In en, this message translates to:
  /// **'Purchase complete.'**
  String get purchaseComplete;

  /// The title of the screen a purchase ends on, when what began is a free trial rather than a paid plan.
  ///
  /// In en, this message translates to:
  /// **'Free trial started.'**
  String get trialStartedTitle;

  /// Purchase success screen (design 129a).
  ///
  /// In en, this message translates to:
  /// **'Welcome to Astute+. Today’s five cards are ready.'**
  String get successWelcome;

  /// Purchase success screen (design 129a).
  ///
  /// In en, this message translates to:
  /// **'Welcome to Astute+, {name}. Today’s five cards are ready.'**
  String successWelcomeNamed(String name);

  /// Under the title of the screen a purchase ends on, when today's five are already read.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Astute+. Tomorrow’s five are all yours.'**
  String get successWelcomeTomorrow;

  /// successWelcomeTomorrow with the reader's first name.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Astute+, {name}. Tomorrow’s five are all yours.'**
  String successWelcomeTomorrowNamed(String name);

  /// Purchase success screen (design 129a).
  ///
  /// In en, this message translates to:
  /// **'5 cards a day'**
  String get successFiveCards;

  /// Purchase success screen (design 129a).
  ///
  /// In en, this message translates to:
  /// **'Full archive'**
  String get successArchive;

  /// Purchase success screen (design 129a).
  ///
  /// In en, this message translates to:
  /// **'Astute+ {plan}'**
  String successPlanName(String plan);

  /// Purchase success screen (design 129a).
  ///
  /// In en, this message translates to:
  /// **'Free until {date}, then {price}{suffix}'**
  String successFreeUntil(String date, String price, String suffix);

  /// Purchase success screen (design 129a).
  ///
  /// In en, this message translates to:
  /// **'Renews {date} · {price}{suffix}'**
  String successRenewsLine(String date, String price, String suffix);

  /// Purchase success screen (design 129a).
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get successReceipt;

  /// Purchase success screen (design 129a).
  ///
  /// In en, this message translates to:
  /// **'Let’s start'**
  String get letsStart;

  /// Purchase success screen (design 129a).
  ///
  /// In en, this message translates to:
  /// **'First charge {date} · cancel any time'**
  String successFootFirstCharge(String date);

  /// Purchase success screen (design 129a).
  ///
  /// In en, this message translates to:
  /// **'Renews {date} · cancel any time'**
  String successFootRenews(String date);

  /// Footer of a card on the Use it today shelf: something to try before tonight.
  ///
  /// In en, this message translates to:
  /// **'TRY TODAY'**
  String get tryToday;

  /// How long a card takes, in minutes, short and uppercase.
  ///
  /// In en, this message translates to:
  /// **'{n} MIN'**
  String minutesShort(int n);

  /// Between the two sides of a debate on the Pick a side shelf: Yes or No.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get sideOr;

  /// Button under a worked solution: show its next step.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get nextStep;

  /// Button under a worked solution: show every step at once.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get showAllSteps;

  /// On the back of a card with no room for its diagram beside the words: tap to see the diagram in place of the answer.
  ///
  /// In en, this message translates to:
  /// **'See the picture'**
  String get revealSeePicture;

  /// On the back of a card with no room for its interactive scene beside the words: tap to play the scene in place of the answer.
  ///
  /// In en, this message translates to:
  /// **'Play with it'**
  String get revealPlayScene;

  /// Shown with the diagram or scene on the back of a card: tap to bring the answer back.
  ///
  /// In en, this message translates to:
  /// **'Back to the answer'**
  String get revealBackToAnswer;

  /// On the back of a card with no room for its worked solution beside the answer: tap to see the steps in place of the answer.
  ///
  /// In en, this message translates to:
  /// **'Show the working'**
  String get revealShowWorking;

  /// Label inside an interactive card scene.
  ///
  /// In en, this message translates to:
  /// **'Lock it in'**
  String get sceneLockIn;

  /// An estimate card, under its ruler, before the mark is moved: how to put it.
  ///
  /// In en, this message translates to:
  /// **'Drag along the ruler.'**
  String get placeItDrag;

  /// An estimate card, under its ruler, once the mark is moved, beside the button that confirms it.
  ///
  /// In en, this message translates to:
  /// **'Happy with that?'**
  String get placeItHappy;

  /// Said by a screen reader: the ruler an estimate is put on.
  ///
  /// In en, this message translates to:
  /// **'Your estimate'**
  String get placeItEstimate;

  /// Said by a screen reader: the ruler's value before the mark is moved.
  ///
  /// In en, this message translates to:
  /// **'not set'**
  String get placeItNotSet;

  /// Said by a screen reader: the button that confirms an estimate.
  ///
  /// In en, this message translates to:
  /// **'Lock in my estimate'**
  String get placeItLock;

  /// Label inside an interactive card scene.
  ///
  /// In en, this message translates to:
  /// **'YOU'**
  String get sceneYou;

  /// Label inside an interactive card scene.
  ///
  /// In en, this message translates to:
  /// **'TRUTH'**
  String get sceneTruth;

  /// Label inside an interactive card scene.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get sceneTryAgain;

  /// Label inside an interactive card scene.
  ///
  /// In en, this message translates to:
  /// **'Draw your guess with your finger'**
  String get sceneDrawHint;

  /// Label inside an interactive card scene.
  ///
  /// In en, this message translates to:
  /// **'Press and hold'**
  String get sceneHoldHint;

  /// Label inside an interactive card scene.
  ///
  /// In en, this message translates to:
  /// **'Swipe or tap'**
  String get sceneSwipeHint;

  /// Label inside an interactive card scene.
  ///
  /// In en, this message translates to:
  /// **'Pick one now, or turn the next clue'**
  String get sceneCluesHint;

  /// Label inside an interactive card scene.
  ///
  /// In en, this message translates to:
  /// **'Next clue'**
  String get sceneNextClue;

  /// Label inside an interactive card scene.
  ///
  /// In en, this message translates to:
  /// **'Tap a marked phrase'**
  String get sceneTranslateHint;

  /// Label inside an interactive card scene.
  ///
  /// In en, this message translates to:
  /// **'Tap the part that misleads'**
  String get sceneTrickHint;

  /// Label inside an interactive card scene.
  ///
  /// In en, this message translates to:
  /// **'Keep tapping, down to the root'**
  String get sceneWhyHint;

  /// Label inside an interactive card scene.
  ///
  /// In en, this message translates to:
  /// **'Tap your pick'**
  String get sceneTapToPick;

  /// Label inside an interactive card scene.
  ///
  /// In en, this message translates to:
  /// **'Show me'**
  String get sceneShowMe;

  /// Label inside an interactive card scene.
  ///
  /// In en, this message translates to:
  /// **'Your guess'**
  String get sceneYourGuess;

  /// A score inside a card scene, e.g. 4 of 7.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m}'**
  String sceneNOfM(int n, int m);

  /// Link under a card's source that opens the report sheet.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get reportProblem;

  /// Shown instead of the report link once this phone has reported the card.
  ///
  /// In en, this message translates to:
  /// **'Reported. Thank you.'**
  String get reportedThanks;

  /// Title of the sheet for reporting a problem with a card.
  ///
  /// In en, this message translates to:
  /// **'What\'s wrong with this card?'**
  String get reportTitle;

  /// Line under the report sheet's title.
  ///
  /// In en, this message translates to:
  /// **'We check every report against the sources and fix the card.'**
  String get reportLead;

  /// Report reason: the card states something untrue.
  ///
  /// In en, this message translates to:
  /// **'A fact is wrong'**
  String get reportFact;

  /// Report reason: the option marked correct is not correct.
  ///
  /// In en, this message translates to:
  /// **'The answer marked right is wrong'**
  String get reportAnswer;

  /// Report reason: the cited source does not support the card.
  ///
  /// In en, this message translates to:
  /// **'The source doesn\'t back it up'**
  String get reportSource;

  /// Report reason: the card is hard to understand.
  ///
  /// In en, this message translates to:
  /// **'It\'s confusing'**
  String get reportUnclear;

  /// Report reason: a spelling mistake or text laid out wrong.
  ///
  /// In en, this message translates to:
  /// **'A typo or a broken line'**
  String get reportTypo;

  /// Report reason: anything else.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get reportOther;

  /// Placeholder in the optional note field of the report sheet.
  ///
  /// In en, this message translates to:
  /// **'Anything that helps us check it (optional)'**
  String get reportNoteHint;

  /// Button that sends a report.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get reportSend;

  /// Brief message after a report is sent.
  ///
  /// In en, this message translates to:
  /// **'Thanks. We\'ll check it.'**
  String get reportSentToast;

  /// Beside the big number at the top of Your journey: how many points the reader's confidence runs off their results.
  ///
  /// In en, this message translates to:
  /// **'points off'**
  String get journeyPointsOff;

  /// Added to that line until there are enough answers with a confidence to measure it.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One more answer with how sure, and it is measured.} other{{n} more answers with how sure, and it is measured.}}'**
  String journeyOffNotYet(int n);

  /// Small capitals over the big score at the top of Your journey (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Your score'**
  String get journeyYourScore;

  /// Beside the big score: the word for points, no number (the number is set large before it).
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{point} other{points}}'**
  String journeyPointsUnit(int n);

  /// Green chip beside the score: what it gained in the last four weeks.
  ///
  /// In en, this message translates to:
  /// **'+{n} in 4 weeks'**
  String journeyGainedIn(String n);

  /// Under the score chart, for the week in hand.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{This week so far, you earned 1 point.} other{This week so far, you earned {n} points.}}'**
  String journeyWeekSoFar(int n);

  /// Under the score chart, for a past week the reader tapped. date is the day the week started, e.g. 14 July.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{In the week of {date}, you earned 1 point.} other{In the week of {date}, you earned {n} points.}}'**
  String journeyWeekOf(int n, String date);

  /// Beside that sentence: how many cards were first read that week.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 card} other{{n} cards}}'**
  String journeyCards(int n);

  /// Small print under the score chart. date is the first day, e.g. 14 July.
  ///
  /// In en, this message translates to:
  /// **'Your score at the end of each week since {date}. Tap a point to see that week.'**
  String journeyScoreCaption(String date);

  /// Small capitals over the level's name (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Level {n} of {of}'**
  String journeyLevelOf(int n, int of);

  /// Right of the level's name, on two lines: how far the next level is. what is e.g. '2 points' or '12 cards'; rung is the next level's name.
  ///
  /// In en, this message translates to:
  /// **'{what}\nfrom {rung}'**
  String journeyStepFrom(String what, String rung);

  /// How far the next level is: cards still to read.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 card} other{{n} cards}}'**
  String journeyToGoCards(int n);

  /// How far the next level is: answers still to give.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 answer} other{{n} answers}}'**
  String journeyToGoAnswers(int n);

  /// How far the next level is: answers given with how sure the reader was.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 answer with how sure} other{{n} answers with how sure}}'**
  String journeyToGoSure(int n);

  /// How far the next level is: cards still to keep (come back and get right).
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 card held} other{{n} cards held}}'**
  String journeyToGoHeld(int n);

  /// How far the next level is: points off still to lose.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 point} other{{n} points}}'**
  String journeyToGoPoints(int n);

  /// Tile title: what the cards read are worth in books.
  ///
  /// In en, this message translates to:
  /// **'Worth'**
  String get journeyWorth;

  /// Big number in the Worth tile: non-fiction books, at fifty cards a book.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 book} other{{n} books}}'**
  String journeyBooks(int n);

  /// Under the books: the same in hours of documentaries.
  ///
  /// In en, this message translates to:
  /// **'or {h} h of documentaries'**
  String journeyOrDocumentaries(int h);

  /// Under the cards read, before the first fifty: how many until the first book.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 to the first book} other{{n} to the first book}}'**
  String journeyToFirstBook(int n);

  /// Tile title: days in a row.
  ///
  /// In en, this message translates to:
  /// **'In a row'**
  String get journeyInARow;

  /// Big number in the In a row tile.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String journeyDays(int n);

  /// Under the days in a row: the best run, and the days read of the days since the first.
  ///
  /// In en, this message translates to:
  /// **'Best {best} · {active} of {days}'**
  String journeyBestActive(int best, int active, int days);

  /// Big number over the subjects chart: subjects opened of all of them.
  ///
  /// In en, this message translates to:
  /// **'{n} of {of}'**
  String journeySubjectsOf(int n, int of);

  /// Beside it: the dashed shape is the reading as it stood at the end of the first month, e.g. July.
  ///
  /// In en, this message translates to:
  /// **'subjects · dashed: {month}'**
  String journeySubjectsDashed(String month);

  /// Beside it, before there is a first month to compare with.
  ///
  /// In en, this message translates to:
  /// **'subjects'**
  String get journeySubjects;

  /// Tile title: how hard the cards the reader opens are.
  ///
  /// In en, this message translates to:
  /// **'How hard'**
  String get journeyHowHard;

  /// Beside the average level: out of 3 (easy 1, medium 2, hard 3).
  ///
  /// In en, this message translates to:
  /// **'of 3'**
  String get journeyOfThree;

  /// Under the average level.
  ///
  /// In en, this message translates to:
  /// **'The cards you open.'**
  String get journeyHardNow;

  /// Under the average level, once there is a first month to compare with, e.g. 1.8 in July.
  ///
  /// In en, this message translates to:
  /// **'The cards you open. {v} in {month}'**
  String journeyHardThen(String v, String month);

  /// Tile title: time spent on the cards.
  ///
  /// In en, this message translates to:
  /// **'Reading time'**
  String get journeyReadingTime;

  /// Big number: hours and minutes, e.g. 3 h 28.
  ///
  /// In en, this message translates to:
  /// **'{h} h {m}'**
  String journeyHoursMinutes(int h, String m);

  /// Big number under an hour.
  ///
  /// In en, this message translates to:
  /// **'{m} min'**
  String journeyMinutes(int m);

  /// Under the reading time: minutes a week lately, and at the start.
  ///
  /// In en, this message translates to:
  /// **'{now} min a week, from {was} min'**
  String journeyMinAWeek(int now, int was);

  /// Under the reading time, before there is a start to compare with.
  ///
  /// In en, this message translates to:
  /// **'{m} min this week'**
  String journeyMinThisWeek(int m);

  /// Beside the points off: what they were at the start.
  ///
  /// In en, this message translates to:
  /// **'points off, from {was}'**
  String journeyPointsOffFrom(int was);

  /// Green small capitals, right of the points off: what the top level asks (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'{rung} · {n} or less'**
  String journeyRungOrLess(String rung, int n);

  /// Tile title: how often the reader was right when 80% sure or more.
  ///
  /// In en, this message translates to:
  /// **'Right when sure'**
  String get journeyRightWhenSure;

  /// Under a number: what it was in the first month, e.g. From 50% in July.
  ///
  /// In en, this message translates to:
  /// **'From {v} in {month}'**
  String journeyFromIn(String v, String month);

  /// Tile title: the reasoning moves the reader has down.
  ///
  /// In en, this message translates to:
  /// **'Moves you can spot'**
  String get journeyMovesTitle;

  /// Your journey, the tile Right when sure: in place of its figure, before any answer said 80% sure or more.
  ///
  /// In en, this message translates to:
  /// **'Shows once you answer 80% sure or more.'**
  String get journeySureEmpty;

  /// Your journey, the tile Moves you can spot: in place of its figure, before any move counts as spotted (met on two cards or more, right on at least half).
  ///
  /// In en, this message translates to:
  /// **'Shows once you spot a move on two cards.'**
  String get journeyMovesEmpty;

  /// Your journey, the tile Most missed: in place of a subject, while only one subject has six answers.
  ///
  /// In en, this message translates to:
  /// **'Six answers in a second subject, and it is measured.'**
  String get journeyMissedEmpty;

  /// Your journey: in place of the figure on a tile with nothing to show yet (reading time, in time, in place, topics, words).
  ///
  /// In en, this message translates to:
  /// **'Fills in as you read.'**
  String get journeyFillsAsYouRead;

  /// Beside the moves: out of how many there are.
  ///
  /// In en, this message translates to:
  /// **'of {n}'**
  String journeyOfN(int n);

  /// Under the moves: the one the reader got most recently.
  ///
  /// In en, this message translates to:
  /// **'Newest: {name}'**
  String journeyNewest(String name);

  /// Beside the big number of cards held: no number in it.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{card still with you} other{cards still with you}}'**
  String journeyStillWithYou(int n);

  /// Under a bar: of the cards that came back after that many days, how many the reader still knew.
  ///
  /// In en, this message translates to:
  /// **'{right} of {of} after {days, plural, =1{a day} other{{days} days}}'**
  String journeyRecallDays(int right, int of, int days);

  /// The same, after weeks.
  ///
  /// In en, this message translates to:
  /// **'{right} of {of} after {weeks, plural, =1{a week} other{{weeks} weeks}}'**
  String journeyRecallWeeks(int right, int of, int weeks);

  /// Over the calendar: days read of the days since the first.
  ///
  /// In en, this message translates to:
  /// **'{active} of {days} days'**
  String journeyActiveDays(int active, int days);

  /// Right of it: when most cards are read.
  ///
  /// In en, this message translates to:
  /// **'Mostly mornings'**
  String get journeyMostlyMorning;

  /// Right of it: when most cards are read.
  ///
  /// In en, this message translates to:
  /// **'Mostly afternoons'**
  String get journeyMostlyAfternoon;

  /// Right of it: when most cards are read.
  ///
  /// In en, this message translates to:
  /// **'Mostly evenings'**
  String get journeyMostlyEvening;

  /// Right of it: when most cards are read.
  ///
  /// In en, this message translates to:
  /// **'Mostly at night'**
  String get journeyMostlyNight;

  /// Tile title: how far back in time the cards read reach.
  ///
  /// In en, this message translates to:
  /// **'In time'**
  String get journeyInTime;

  /// Big number: years, e.g. 5,000 years.
  ///
  /// In en, this message translates to:
  /// **'{n} years'**
  String journeyYears(int n);

  /// Under it: the oldest time the cards read are set in.
  ///
  /// In en, this message translates to:
  /// **'from {era} to this year'**
  String journeyFromEra(String era);

  /// An era, inside 'from … to this year'.
  ///
  /// In en, this message translates to:
  /// **'the ancient world'**
  String get journeyEraAncient;

  /// An era, inside 'from … to this year'.
  ///
  /// In en, this message translates to:
  /// **'the Middle Ages'**
  String get journeyEraMedieval;

  /// An era, inside 'from … to this year'.
  ///
  /// In en, this message translates to:
  /// **'the 1500s'**
  String get journeyEraEarlyModern;

  /// An era, inside 'from … to this year'.
  ///
  /// In en, this message translates to:
  /// **'the 1800s'**
  String get journeyEraNineteenth;

  /// An era, inside 'from … to this year'.
  ///
  /// In en, this message translates to:
  /// **'the 1900s'**
  String get journeyEraTwentieth;

  /// An era, inside 'from … to this year': the year 2000.
  ///
  /// In en, this message translates to:
  /// **'2000'**
  String get journeyEraRecent;

  /// Tile title: where in the world the cards read are set.
  ///
  /// In en, this message translates to:
  /// **'In place'**
  String get journeyInPlace;

  /// Big number: regions of the world.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 region} other{{n} regions}}'**
  String journeyRegions(int n);

  /// Under it: the regions read most, and space.
  ///
  /// In en, this message translates to:
  /// **'{list}, and space'**
  String journeyPlacesAndSpace(String list);

  /// A region of the world.
  ///
  /// In en, this message translates to:
  /// **'the Americas'**
  String get journeyRegionAmericas;

  /// A region of the world.
  ///
  /// In en, this message translates to:
  /// **'Europe'**
  String get journeyRegionEurope;

  /// A region of the world.
  ///
  /// In en, this message translates to:
  /// **'Asia'**
  String get journeyRegionAsia;

  /// A region of the world.
  ///
  /// In en, this message translates to:
  /// **'Oceania'**
  String get journeyRegionOceania;

  /// A region of the world.
  ///
  /// In en, this message translates to:
  /// **'Africa'**
  String get journeyRegionAfrica;

  /// A region of the world.
  ///
  /// In en, this message translates to:
  /// **'the Middle East'**
  String get journeyRegionMiddleEast;

  /// Tile title: the topics inside the subjects that the reader has met.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get journeyTopics;

  /// Big number: topics met.
  ///
  /// In en, this message translates to:
  /// **'{n} met'**
  String journeyMet(int n);

  /// Under it: how many of them are in the subject with most.
  ///
  /// In en, this message translates to:
  /// **'{n} of them in {subject}'**
  String journeyTopicsMost(int n, String subject);

  /// Tile title: the terms the reader has met in the cards.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get journeyWords;

  /// Big number: terms met for the first time.
  ///
  /// In en, this message translates to:
  /// **'{n} new'**
  String journeyNew(int n);

  /// No description provided for @anotherOne.
  ///
  /// In en, this message translates to:
  /// **'Another'**
  String get anotherOne;

  /// No description provided for @answerIs.
  ///
  /// In en, this message translates to:
  /// **'Answer: {said}'**
  String answerIs(String said);

  /// No description provided for @answeredAlready.
  ///
  /// In en, this message translates to:
  /// **'Answered already'**
  String get answeredAlready;

  /// No description provided for @anyCard.
  ///
  /// In en, this message translates to:
  /// **'Any subject, any shelf, one card'**
  String get anyCard;

  /// No description provided for @betN.
  ///
  /// In en, this message translates to:
  /// **'Bet {n}'**
  String betN(int n);

  /// No description provided for @betWord.
  ///
  /// In en, this message translates to:
  /// **'Bet'**
  String get betWord;

  /// No description provided for @biggerLabel.
  ///
  /// In en, this message translates to:
  /// **'Bigger'**
  String get biggerLabel;

  /// No description provided for @biggerYouGotIt.
  ///
  /// In en, this message translates to:
  /// **'Bigger · you got it'**
  String get biggerYouGotIt;

  /// No description provided for @cameBackAfterDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{After a day} other{After {n} days}}'**
  String cameBackAfterDays(int n);

  /// No description provided for @cameBackAfterWeek.
  ///
  /// In en, this message translates to:
  /// **'After a week'**
  String get cameBackAfterWeek;

  /// No description provided for @cameBackAfterWeeks.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{After a week} other{After {n} weeks}}'**
  String cameBackAfterWeeks(int n);

  /// No description provided for @check.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get check;

  /// No description provided for @closerDone.
  ///
  /// In en, this message translates to:
  /// **'It is {said}. You got {right} of {steps}.'**
  String closerDone(String said, int right, int steps);

  /// No description provided for @closerNoLess.
  ///
  /// In en, this message translates to:
  /// **'No: it is less than {v}.'**
  String closerNoLess(String v);

  /// No description provided for @closerNoMore.
  ///
  /// In en, this message translates to:
  /// **'No: it is more than {v}.'**
  String closerNoMore(String v);

  /// No description provided for @closerStart.
  ///
  /// In en, this message translates to:
  /// **'Three steps to close in on it.'**
  String get closerStart;

  /// No description provided for @closerYesLess.
  ///
  /// In en, this message translates to:
  /// **'Right: it is less than {v}.'**
  String closerYesLess(String v);

  /// No description provided for @closerYesMore.
  ///
  /// In en, this message translates to:
  /// **'Right: it is more than {v}.'**
  String closerYesMore(String v);

  /// No description provided for @didYouKnow.
  ///
  /// In en, this message translates to:
  /// **'Did you know?'**
  String get didYouKnow;

  /// No description provided for @didYouKnowLine.
  ///
  /// In en, this message translates to:
  /// **'Turn it over, then: new to you, or knew it?'**
  String get didYouKnowLine;

  /// No description provided for @dragToSet.
  ///
  /// In en, this message translates to:
  /// **'Drag to set'**
  String get dragToSet;

  /// No description provided for @dykAgain.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get dykAgain;

  /// No description provided for @dykKnew.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{None you knew} =1{1 you knew} other{{n} you knew}}'**
  String dykKnew(int n);

  /// No description provided for @dykNew.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Nothing new today} =1{1 new to you} other{{n} new to you}}'**
  String dykNew(int n);

  /// No description provided for @eraShortAncient.
  ///
  /// In en, this message translates to:
  /// **'Antiquity'**
  String get eraShortAncient;

  /// No description provided for @eraShortEarlyModern.
  ///
  /// In en, this message translates to:
  /// **'1500–1800'**
  String get eraShortEarlyModern;

  /// No description provided for @eraShortMedieval.
  ///
  /// In en, this message translates to:
  /// **'Middle Ages'**
  String get eraShortMedieval;

  /// No description provided for @eraShortNineteenth.
  ///
  /// In en, this message translates to:
  /// **'1800s'**
  String get eraShortNineteenth;

  /// No description provided for @eraShortRecent.
  ///
  /// In en, this message translates to:
  /// **'2000s'**
  String get eraShortRecent;

  /// No description provided for @eraShortTwentieth.
  ///
  /// In en, this message translates to:
  /// **'1900s'**
  String get eraShortTwentieth;

  /// No description provided for @fewCards.
  ///
  /// In en, this message translates to:
  /// **'In a few cards'**
  String get fewCards;

  /// No description provided for @fewCardsLine.
  ///
  /// In en, this message translates to:
  /// **'When one card isn\'t enough to explain it'**
  String get fewCardsLine;

  /// No description provided for @firstLabel.
  ///
  /// In en, this message translates to:
  /// **'First'**
  String get firstLabel;

  /// No description provided for @forYouNow.
  ///
  /// In en, this message translates to:
  /// **'For you, right now'**
  String get forYouNow;

  /// No description provided for @hardBadge.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get hardBadge;

  /// No description provided for @hidesIn.
  ///
  /// In en, this message translates to:
  /// **'In {where}'**
  String hidesIn(String where);

  /// No description provided for @howSure.
  ///
  /// In en, this message translates to:
  /// **'How sure am I, and why?'**
  String get howSure;

  /// No description provided for @inRange.
  ///
  /// In en, this message translates to:
  /// **'In range: +{pts} points. It is {said}.'**
  String inRange(int pts, String said);

  /// No description provided for @inYourMoves.
  ///
  /// In en, this message translates to:
  /// **'In your moves · {n}×'**
  String inYourMoves(int n);

  /// No description provided for @itIs.
  ///
  /// In en, this message translates to:
  /// **'It is {said}.'**
  String itIs(String said);

  /// No description provided for @knewIt.
  ///
  /// In en, this message translates to:
  /// **'Knew it'**
  String get knewIt;

  /// No description provided for @less.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get less;

  /// No description provided for @lookFirst.
  ///
  /// In en, this message translates to:
  /// **'Look at the chart before you believe the headline.'**
  String get lookFirst;

  /// No description provided for @minutesLabel.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String minutesLabel(int n);

  /// No description provided for @missedRange.
  ///
  /// In en, this message translates to:
  /// **'Missed: it is {said}.'**
  String missedRange(String said);

  /// No description provided for @modeBigger.
  ///
  /// In en, this message translates to:
  /// **'Which is bigger?'**
  String get modeBigger;

  /// No description provided for @modeCloser.
  ///
  /// In en, this message translates to:
  /// **'Closer, closer'**
  String get modeCloser;

  /// No description provided for @modePick.
  ///
  /// In en, this message translates to:
  /// **'Pick one'**
  String get modePick;

  /// No description provided for @modeRange.
  ///
  /// In en, this message translates to:
  /// **'Bet a range'**
  String get modeRange;

  /// No description provided for @modeSlide.
  ///
  /// In en, this message translates to:
  /// **'Move it'**
  String get modeSlide;

  /// No description provided for @modeStake.
  ///
  /// In en, this message translates to:
  /// **'Place your bet'**
  String get modeStake;

  /// No description provided for @monthShelfLine.
  ///
  /// In en, this message translates to:
  /// **'A new subject every month, the same for everyone'**
  String get monthShelfLine;

  /// No description provided for @moodMeta.
  ///
  /// In en, this message translates to:
  /// **'{cards, plural, =1{1 card} other{{cards} cards}} · {minutes} min'**
  String moodMeta(int cards, int minutes);

  /// No description provided for @moodTime.
  ///
  /// In en, this message translates to:
  /// **'Time you have'**
  String get moodTime;

  /// No description provided for @moodTitle.
  ///
  /// In en, this message translates to:
  /// **'Your mood, your minutes'**
  String get moodTitle;

  /// No description provided for @moodTone.
  ///
  /// In en, this message translates to:
  /// **'Tone'**
  String get moodTone;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @moreOrLess.
  ///
  /// In en, this message translates to:
  /// **'More or less than {v}?'**
  String moreOrLess(String v);

  /// No description provided for @moveComparedToWhat.
  ///
  /// In en, this message translates to:
  /// **'A lot, or a little?'**
  String get moveComparedToWhat;

  /// No description provided for @moveComparedToWhatLine.
  ///
  /// In en, this message translates to:
  /// **'“Up 30%” means nothing until you know: compared to what?'**
  String get moveComparedToWhatLine;

  /// No description provided for @askingTitle.
  ///
  /// In en, this message translates to:
  /// **'A question from every subject'**
  String get askingTitle;

  /// No description provided for @askingIn.
  ///
  /// In en, this message translates to:
  /// **'Questions in {subject}'**
  String askingIn(String subject);

  /// No description provided for @askingLine.
  ///
  /// In en, this message translates to:
  /// **'The same for everyone. Answer first, then see why'**
  String get askingLine;

  /// No description provided for @moveSampling.
  ///
  /// In en, this message translates to:
  /// **'Who\'s missing from the data?'**
  String get moveSampling;

  /// No description provided for @moveSamplingLine.
  ///
  /// In en, this message translates to:
  /// **'Every statistic counts some people and misses others. Who was left out can flip the answer'**
  String get moveSamplingLine;

  /// No description provided for @nOfM.
  ///
  /// In en, this message translates to:
  /// **'{at} of {of}'**
  String nOfM(int at, int of);

  /// No description provided for @newMove.
  ///
  /// In en, this message translates to:
  /// **'New to you'**
  String get newMove;

  /// No description provided for @newToMe.
  ///
  /// In en, this message translates to:
  /// **'New to me'**
  String get newToMe;

  /// No description provided for @notEnoughPoints.
  ///
  /// In en, this message translates to:
  /// **'Not enough points'**
  String get notEnoughPoints;

  /// No description provided for @notSureLine.
  ///
  /// In en, this message translates to:
  /// **'One card from anywhere in Astute'**
  String get notSureLine;

  /// No description provided for @notSureTitle.
  ///
  /// In en, this message translates to:
  /// **'Not sure where to start?'**
  String get notSureTitle;

  /// No description provided for @openWord.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openWord;

  /// No description provided for @pickOneFirst.
  ///
  /// In en, this message translates to:
  /// **'Pick one first'**
  String get pickOneFirst;

  /// No description provided for @rangeWidth.
  ///
  /// In en, this message translates to:
  /// **'±{w} · {pts} pts'**
  String rangeWidth(int w, int pts);

  /// No description provided for @rightLastTime.
  ///
  /// In en, this message translates to:
  /// **'Right last time'**
  String get rightLastTime;

  /// No description provided for @sayFalse.
  ///
  /// In en, this message translates to:
  /// **'False'**
  String get sayFalse;

  /// No description provided for @sayTrue.
  ///
  /// In en, this message translates to:
  /// **'True'**
  String get sayTrue;

  /// No description provided for @seriesAnchors.
  ///
  /// In en, this message translates to:
  /// **'First impressions'**
  String get seriesAnchors;

  /// No description provided for @seriesGrowth.
  ///
  /// In en, this message translates to:
  /// **'Numbers that run away'**
  String get seriesGrowth;

  /// No description provided for @seriesMeta.
  ///
  /// In en, this message translates to:
  /// **'{n} cards · about {m} min'**
  String seriesMeta(int n, int m);

  /// No description provided for @seriesOdds.
  ///
  /// In en, this message translates to:
  /// **'Odds that lie'**
  String get seriesOdds;

  /// No description provided for @seriesRetold.
  ///
  /// In en, this message translates to:
  /// **'History, retold'**
  String get seriesRetold;

  /// No description provided for @seriesStrand.
  ///
  /// In en, this message translates to:
  /// **'{name}, in a few cards'**
  String seriesStrand(String name);

  /// No description provided for @seriesStudies.
  ///
  /// In en, this message translates to:
  /// **'Why studies mislead'**
  String get seriesStudies;

  /// No description provided for @showAllN.
  ///
  /// In en, this message translates to:
  /// **'Show all {n}'**
  String showAllN(int n);

  /// No description provided for @showFewer.
  ///
  /// In en, this message translates to:
  /// **'Show fewer'**
  String get showFewer;

  /// No description provided for @sixtyAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get sixtyAgain;

  /// No description provided for @sixtyIn.
  ///
  /// In en, this message translates to:
  /// **'in {s} seconds'**
  String sixtyIn(int s);

  /// No description provided for @sixtyLine.
  ///
  /// In en, this message translates to:
  /// **'Eight true or false. Go with your gut'**
  String get sixtyLine;

  /// No description provided for @sixtyPerfect.
  ///
  /// In en, this message translates to:
  /// **'All eight right.'**
  String get sixtyPerfect;

  /// No description provided for @sixtyScore.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{None right yet} =1{1 right so far} other{{n} right so far}}'**
  String sixtyScore(int n);

  /// No description provided for @sixtySecondsFor.
  ///
  /// In en, this message translates to:
  /// **'seconds for eight\ntrue or false'**
  String get sixtySecondsFor;

  /// No description provided for @sixtySecondsLeft.
  ///
  /// In en, this message translates to:
  /// **'{s} s'**
  String sixtySecondsLeft(int s);

  /// No description provided for @sixtyStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get sixtyStart;

  /// No description provided for @sixtyTimeUp.
  ///
  /// In en, this message translates to:
  /// **'before the time ran out'**
  String get sixtyTimeUp;

  /// No description provided for @sixtyTitle.
  ///
  /// In en, this message translates to:
  /// **'Sixty seconds'**
  String get sixtyTitle;

  /// No description provided for @slideOff.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Spot on.} =1{You were 1 point off.} other{You were {n} points off.}}'**
  String slideOff(int n);

  /// No description provided for @stakeLabel.
  ///
  /// In en, this message translates to:
  /// **'Stake'**
  String get stakeLabel;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {at} of {of}'**
  String stepOf(int at, int of);

  /// No description provided for @surpriseMe.
  ///
  /// In en, this message translates to:
  /// **'Surprise me'**
  String get surpriseMe;

  /// No description provided for @tapIfBigger.
  ///
  /// In en, this message translates to:
  /// **'Tap if bigger'**
  String get tapIfBigger;

  /// No description provided for @tapToTurn.
  ///
  /// In en, this message translates to:
  /// **'Tap to turn it over'**
  String get tapToTurn;

  /// No description provided for @tfRight.
  ///
  /// In en, this message translates to:
  /// **'Right. Open it for why.'**
  String get tfRight;

  /// No description provided for @tfWrong.
  ///
  /// In en, this message translates to:
  /// **'It\'s {side}. Open it for why.'**
  String tfWrong(String side);

  /// No description provided for @theAnswer.
  ///
  /// In en, this message translates to:
  /// **'The answer: {said}.'**
  String theAnswer(String said);

  /// Under a debate on the Pick a side shelf, before the reader has leant either way: the word between the two sides is a handle to drag.
  ///
  /// In en, this message translates to:
  /// **'Slide the “{or}” to where you stand'**
  String leanHint(String or);

  /// How far the reader leant towards a side, from 1 (just past the middle) to 4 (the end of the track).
  ///
  /// In en, this message translates to:
  /// **'{level, select, 1{a little} 2{on balance} 3{firmly} other{all the way}}'**
  String leanHow(String level);

  /// A side and how far the reader leans to it: Yes, firmly.
  ///
  /// In en, this message translates to:
  /// **'{side}, {how}'**
  String leanSays(String side, String how);

  /// No description provided for @leanTook.
  ///
  /// In en, this message translates to:
  /// **'You took {side}'**
  String leanTook(String side);

  /// No description provided for @leanVerdict.
  ///
  /// In en, this message translates to:
  /// **'{says}. Open it for the other side.'**
  String leanVerdict(String says);

  /// No description provided for @spotTitle.
  ///
  /// In en, this message translates to:
  /// **'Spot the false one'**
  String get spotTitle;

  /// No description provided for @spotLine.
  ///
  /// In en, this message translates to:
  /// **'Four claims. Three are true, one is false.'**
  String get spotLine;

  /// No description provided for @spotPrompt.
  ///
  /// In en, this message translates to:
  /// **'Tap the one you think is false'**
  String get spotPrompt;

  /// No description provided for @spotConfirm.
  ///
  /// In en, this message translates to:
  /// **'That\'s the false one'**
  String get spotConfirm;

  /// No description provided for @spotFound.
  ///
  /// In en, this message translates to:
  /// **'Found it. The other three are true.'**
  String get spotFound;

  /// No description provided for @spotMissed.
  ///
  /// In en, this message translates to:
  /// **'Not that one: it\'s true. The false one is struck out.'**
  String get spotMissed;

  /// No description provided for @spotWhy.
  ///
  /// In en, this message translates to:
  /// **'Tap any of them to read why'**
  String get spotWhy;

  /// No description provided for @spotYours.
  ///
  /// In en, this message translates to:
  /// **'Your pick'**
  String get spotYours;

  /// No description provided for @todayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayLabel;

  /// No description provided for @toneCurious.
  ///
  /// In en, this message translates to:
  /// **'Curious'**
  String get toneCurious;

  /// No description provided for @toneLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get toneLight;

  /// No description provided for @toneSerious.
  ///
  /// In en, this message translates to:
  /// **'Serious'**
  String get toneSerious;

  /// No description provided for @toneTough.
  ///
  /// In en, this message translates to:
  /// **'Tough'**
  String get toneTough;

  /// No description provided for @unmaskBack.
  ///
  /// In en, this message translates to:
  /// **'Show it as published'**
  String get unmaskBack;

  /// No description provided for @unmaskFlipped.
  ///
  /// In en, this message translates to:
  /// **'Turn it the right way up'**
  String get unmaskFlipped;

  /// No description provided for @unmaskLine.
  ///
  /// In en, this message translates to:
  /// **'Same numbers, a different picture'**
  String get unmaskLine;

  /// No description provided for @unmaskStretched.
  ///
  /// In en, this message translates to:
  /// **'Use a fair scale'**
  String get unmaskStretched;

  /// No description provided for @unmaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Unmask the chart'**
  String get unmaskTitle;

  /// No description provided for @unmaskTotals.
  ///
  /// In en, this message translates to:
  /// **'Make the comparison fair'**
  String get unmaskTotals;

  /// No description provided for @unmaskTruncated.
  ///
  /// In en, this message translates to:
  /// **'Start the axis at zero'**
  String get unmaskTruncated;

  /// No description provided for @unmaskWindow.
  ///
  /// In en, this message translates to:
  /// **'Show the whole series'**
  String get unmaskWindow;

  /// Explore: the name of the shelf of real-looking charts whose numbers are true and whose drawing misleads (a cut axis, a cropped window, totals, an upside-down scale). Plain, serious: it says what the charts are.
  ///
  /// In en, this message translates to:
  /// **'Charts that mislead'**
  String get unmaskMisleadTitle;

  /// Explore: the line under that name, saying what is going on: the numbers on each chart are right, the way they are drawn is the trick.
  ///
  /// In en, this message translates to:
  /// **'The numbers are true. The trick is in the drawing.'**
  String get unmaskMisleadLine;

  /// On each chart card, before the reader has done anything: the question the card asks of the chart under it.
  ///
  /// In en, this message translates to:
  /// **'This chart misleads. Can you see how?'**
  String get unmaskAsk;

  /// The button under the chart that shows the trick: the chart redrawn fairly from the same numbers, and the trick said in a sentence. It must not give the trick away.
  ///
  /// In en, this message translates to:
  /// **'Show the trick'**
  String get unmaskShowTrick;

  /// Once the trick is shown, with the original chart and the corrected one over each other: the button that hides the corrected one and asks the question again.
  ///
  /// In en, this message translates to:
  /// **'Hide the trick'**
  String get unmaskHideTrick;

  /// Tag on the chart as it was drawn, the misleading one; also one side of the switch between the two charts. One short word, shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get unmaskOriginal;

  /// Tag on the same numbers drawn fairly; the other side of that switch. One short word, shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'Corrected'**
  String get unmaskCorrected;

  /// The trick, said plainly, for bars whose value axis does not start at zero. {from} is where it starts, as the chart prints it (77%, 9.5 s).
  ///
  /// In en, this message translates to:
  /// **'The axis starts at {from}, not at zero.'**
  String unmaskTrickTruncated(String from);

  /// The trick for a value axis squeezed round the data, so a small change fills the chart. {low} and {high} are the axis ends as printed.
  ///
  /// In en, this message translates to:
  /// **'The axis only runs from {low} to {high}, so a small change looks huge.'**
  String unmaskTrickZoomed(String low, String high);

  /// The trick for a value axis far wider than the data, so a real change looks flat. {low} and {high} are the axis ends as printed (-18 °C, 43 °C).
  ///
  /// In en, this message translates to:
  /// **'The axis runs from {low} to {high}, so a real change looks flat.'**
  String unmaskTrickWide(String low, String high);

  /// The trick for a chart that keeps only a stretch of a longer series. {shown} is the stretch shown and {all} the whole series, each two labels joined by a dash (2008–2012, 1999–2012).
  ///
  /// In en, this message translates to:
  /// **'It shows only {shown}, but the data cover {all}.'**
  String unmaskTrickWindow(String shown, String all);

  /// The trick for raw totals compared where only a rate is fair (medals, not medals per person; takings, not tickets).
  ///
  /// In en, this message translates to:
  /// **'It compares raw totals, not a fair measure.'**
  String get unmaskTrickTotals;

  /// The trick for an upside-down value axis on numbers that went up: the line seems to fall.
  ///
  /// In en, this message translates to:
  /// **'The axis is upside down, so a rise looks like a fall.'**
  String get unmaskTrickFlippedRise;

  /// The trick for an upside-down value axis on numbers that went down: the line seems to climb.
  ///
  /// In en, this message translates to:
  /// **'The axis is upside down, so a fall looks like a rise.'**
  String get unmaskTrickFlippedFall;

  /// No description provided for @whatIfTrue.
  ///
  /// In en, this message translates to:
  /// **'What if it\'s true?'**
  String get whatIfTrue;

  /// No description provided for @whatIfTrueLine.
  ///
  /// In en, this message translates to:
  /// **'Cards that keep working after you close them'**
  String get whatIfTrueLine;

  /// No description provided for @whatYouBelieve.
  ///
  /// In en, this message translates to:
  /// **'What you believe'**
  String get whatYouBelieve;

  /// No description provided for @wrongLastTime.
  ///
  /// In en, this message translates to:
  /// **'Wrong last time'**
  String get wrongLastTime;

  /// No description provided for @youLose.
  ///
  /// In en, this message translates to:
  /// **'You lose {n}.'**
  String youLose(int n);

  /// No description provided for @youWin.
  ///
  /// In en, this message translates to:
  /// **'You win {n}.'**
  String youWin(int n);

  /// No description provided for @yourPick.
  ///
  /// In en, this message translates to:
  /// **'Your pick'**
  String get yourPick;

  /// On the front of a card about the reader's city, in small type under the subject: why the card is in front of them. {place} is the city's name, in English for now.
  ///
  /// In en, this message translates to:
  /// **'Near you · {place}'**
  String placeNearYou(String place);

  /// On the front of a card about the reader's region, in small type under the subject. {place} is the region's name, in English for now: Emilia-Romagna.
  ///
  /// In en, this message translates to:
  /// **'Your region · {place}'**
  String placeYourRegion(String place);

  /// On the front of a card about the reader's country, in small type under the subject. {place} is the country's name, in English for now: Italy.
  ///
  /// In en, this message translates to:
  /// **'Your country · {place}'**
  String placeYourCountry(String place);

  /// On the reader's Sunday, on the free plan, a quiet line under the head of the first of their own cards: one of the five that would have come at random was chosen for them instead. The card is the one more, so it need not say 'card'.
  ///
  /// In en, this message translates to:
  /// **'Sunday: one more chosen for you'**
  String get sundayOneMore;

  /// Title of the Explore shelf of cards about the reader's city, region and country.
  ///
  /// In en, this message translates to:
  /// **'Where you live'**
  String get whereYouLive;

  /// Under the title of the Where you live shelf: the order its cards come in.
  ///
  /// In en, this message translates to:
  /// **'Your city first, then your region, then your country'**
  String get whereYouLiveLine;

  /// On the Where you live shelf for a reader who has not said where they live: what switching it on gives, and the promise about what is kept.
  ///
  /// In en, this message translates to:
  /// **'Cards about your city, your region and your country: one a day at most, and this shelf. Only your city is kept, never where you are exactly.'**
  String get whereYouLiveAsk;

  /// The button on the Where you live shelf that asks the reader where they live.
  ///
  /// In en, this message translates to:
  /// **'Switch it on'**
  String get whereYouLiveSwitchOn;

  /// The title of the full screen that asks the reader to update, shown when the server says this build can no longer be used (app.gate: minBuild or blocked). Nothing of the app is behind it.
  ///
  /// In en, this message translates to:
  /// **'Update Astute'**
  String get gateUpdateTitle;

  /// Under the update screen's title. {store} is apple on an iPhone, google on Android, other elsewhere: where the new version is. The server can put its own words in its place (app.gate.message.hard).
  ///
  /// In en, this message translates to:
  /// **'This version can’t carry on. {store, select, apple{The new one is waiting in the App Store} google{The new one is waiting on Google Play} other{The new one is waiting in your app store}}, with your cards and your streak just as you left them.'**
  String gateUpdateLine(String store);

  /// The update screen's button, and the update sheet's: opens Astute's page in the store.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get gateUpdateButton;

  /// The title of the sheet that says a newer version is out, once for each build the server suggests (app.gate.suggestBuild).
  ///
  /// In en, this message translates to:
  /// **'A new version of Astute is ready'**
  String get gateSoftTitle;

  /// Under the update sheet's title. {store} is apple on an iPhone, google on Android, other elsewhere. The server can put its own words in its place (app.gate.message.soft).
  ///
  /// In en, this message translates to:
  /// **'{store, select, apple{It’s waiting in the App Store.} google{It’s waiting on Google Play.} other{It’s waiting in your app store.}} Updating takes a moment, and your cards and your streak stay just as they are.'**
  String gateSoftLine(String store);

  /// The update sheet's second answer: closes it, and it does not come back for this build.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get gateSoftLater;

  /// The title of the full screen shown while the server pauses the app, for an emergency such as a backend that is down (app.gate.pause).
  ///
  /// In en, this message translates to:
  /// **'Astute is taking a short break'**
  String get gatePauseTitle;

  /// Under the pause screen's title. The server can put its own words in its place (app.gate.message.pause).
  ///
  /// In en, this message translates to:
  /// **'We’re putting something right behind the scenes. Everything you’ve done is safe. Try again in a little while.'**
  String get gatePauseLine;

  /// The pause screen's button while it asks the server again.
  ///
  /// In en, this message translates to:
  /// **'Trying again…'**
  String get gatePauseTrying;

  /// Under the pause screen's button, when asking again found the app still paused.
  ///
  /// In en, this message translates to:
  /// **'Still on a break. Try again in a few minutes.'**
  String get gatePauseStill;

  /// Over the read-or-do shelves: how many of their cards ask the reader to do something, and how many are to read.
  ///
  /// In en, this message translates to:
  /// **'{toDo} to do, {toRead} to read'**
  String purposeReadOrDoCount(int toDo, int toRead);

  /// Beside one read-or-do shelf: how many of its cards are to do and to read.
  ///
  /// In en, this message translates to:
  /// **'{toDo} to do · {toRead} to read'**
  String purposeShelfCount(int toDo, int toRead);

  /// The read-or-do filter: only the cards to read. Short, it shares a small bar with two others.
  ///
  /// In en, this message translates to:
  /// **'To read'**
  String get purposeFilterToRead;

  /// The read-or-do filter: only the cards that ask something of the reader. Short.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get purposeFilterToDo;

  /// What a card has the reader do, on a chip at its foot: answer true or false, pick an option, type a number, bet on a number, take a side, answer for yourself first, move a slider, guess what happens next, and the other ways a card can be played. Short: it sits on one line in a chip half a card wide.
  ///
  /// In en, this message translates to:
  /// **'{verb, select, trueFalse{True or false} pick{Pick one} typeNumber{Type a number} bet{Bet the number} side{Pick a side} youFirst{You first} moveIt{Move it and watch} whatNext{What happens next?} spotTrick{Spot the trick} drawIt{Draw it} sortThem{Sort them} putInOrder{Put them in order} holdIt{Hold it} growSample{Grow a sample} askWhy{Ask why} sayPlainly{Say it plainly} pairUp{Pair them up} followClues{Follow the clues} look{Just look} listen{Listen} other{{verb}}}'**
  String purposeVerb(String verb);

  /// On a card with nothing to answer: read it, and about how long it takes.
  ///
  /// In en, this message translates to:
  /// **'Read · {n} min'**
  String purposeVerbRead(int n);

  /// Over the shelves where the reader answers before the card opens, beside a lock.
  ///
  /// In en, this message translates to:
  /// **'Answer here, then open the card to see if you were right. A guess you commit to stays with you longer.'**
  String get purposeCommitNote;

  /// A shelf of cards answered on the shelf, before they open: true or false, a side, an amount.
  ///
  /// In en, this message translates to:
  /// **'Answer first'**
  String get purposeCommitTitle;

  /// Under Answer first.
  ///
  /// In en, this message translates to:
  /// **'Say what you think, then open the card'**
  String get purposeCommitLine;

  /// Under Work it out, on a shelf of numbers worked out before the card opens.
  ///
  /// In en, this message translates to:
  /// **'A number to reach in your head'**
  String get purposeInYourHeadLine;

  /// In the answer box on a card: work the number out in your head and type it. Small capitals.
  ///
  /// In en, this message translates to:
  /// **'In your head'**
  String get purposeInYourHead;

  /// Over a thinking move's name, set large in a box: what the box holds. Small capitals.
  ///
  /// In en, this message translates to:
  /// **'A move'**
  String get purposeMoveKicker;

  /// On a thinking move the reader has not met yet: what it adds to their score once they have it down.
  ///
  /// In en, this message translates to:
  /// **'New · +{points} when you have it down'**
  String purposeMoveNew(int points);

  /// A thinking move's name: the trap or the skill a card trains, by its key. Short: set large on a box and on a button.
  ///
  /// In en, this message translates to:
  /// **'{move, select, baseRate{Base rates} survivorship{Survivorship} regression{Regression to the mean} confirmation{Confirmation} anchoring{Anchoring} sampling{Sampling} confounding{Confounding} counterfactual{Compared to what} multipleComparisons{Multiple looks} availability{Availability} sunkCost{Sunk cost} conjunction{Conjunction} conditional{Conditional odds} independence{Independence} coincidence{Coincidence} exponential{Exponential growth} reflection{The quick answer} simpson{Aggregates} estimation{Estimation} computation{Working it out} other{{move}}}'**
  String purposeMoveName(String move);

  /// A thinking move in one line, under its name.
  ///
  /// In en, this message translates to:
  /// **'{move, select, baseRate{How accurate a test is, is not how likely you are} survivorship{The data you have is the data that survived} regression{Extremes drift back on their own} confirmation{Looking for a yes is not a test} anchoring{The first number said moves every number after} sampling{Who ended up in the sample decides what it can say} confounding{Something else may be causing both} counterfactual{A change means nothing without a control} multipleComparisons{Test enough things and one will pass} availability{Easy to picture is not the same as common} sunkCost{Spent is spent; only what is left can be decided} conjunction{Detail makes a story likelier and less probable} conditional{What you were told changes the odds} independence{Chance has no memory} coincidence{Rare things are common when there are many tries} exponential{Nobody has intuition for doubling} reflection{The answer that arrives first is the one to check} simpson{A whole can lean the way no part of it does} estimation{Break the unanswerable into things you can guess} computation{A problem you can actually finish} other{{move}}}'**
  String purposeMoveLine(String move);

  /// The question each thinking move asks: what to ask of a claim to catch the trap. One short question.
  ///
  /// In en, this message translates to:
  /// **'{move, select, baseRate{How common was it to begin with?} survivorship{What never made it into the data?} regression{Is it just an extreme drifting back?} confirmation{What would prove me wrong?} anchoring{Which number came first?} sampling{Who got counted?} confounding{What else could cause both?} counterfactual{Compared to what?} multipleComparisons{How many things were tried?} availability{Is it common, or just easy to picture?} sunkCost{What is left to decide from here?} conjunction{Does each detail make it less likely?} conditional{What does knowing that change?} independence{Does the last result change the next?} coincidence{How many chances were there?} exponential{What happens when it doubles again?} reflection{Is the first answer the right one?} simpson{Does every part lean the same way?} estimation{What can I guess on the way there?} computation{Can I work it out step by step?} other{{move}}}'**
  String purposeMoveAsk(String move);

  /// A shelf of cards a step harder than the reader's level in their subject.
  ///
  /// In en, this message translates to:
  /// **'A step above'**
  String get purposeStepAbove;

  /// Under A step above.
  ///
  /// In en, this message translates to:
  /// **'Harder than what you usually read'**
  String get purposeStepAboveLine;

  /// A shelf of the subject the reader has read least of. {subject} is the subject's name.
  ///
  /// In en, this message translates to:
  /// **'Thin for you: {subject}'**
  String purposeThinTitle(String subject);

  /// Under the thinnest subject's name: how much of its cards the reader has read, in per cent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the {subject} shelf read, your least'**
  String purposeThinLine(int percent, String subject);

  /// A shelf of the debates the reader took a side on, each opening on the case against it.
  ///
  /// In en, this message translates to:
  /// **'The other side'**
  String get purposeOtherSide;

  /// Under The other side.
  ///
  /// In en, this message translates to:
  /// **'You took a side. Here is the best case against it'**
  String get purposeOtherSideLine;

  /// On a debate the reader answered: the side they took, in a small badge. {side} is the side's word, from the card (Yes, No).
  ///
  /// In en, this message translates to:
  /// **'You said {side}'**
  String purposeYouSaid(String side);

  /// On a debate the reader answered: the button that opens the card on the other side's case. {side} is that side's word, from the card.
  ///
  /// In en, this message translates to:
  /// **'The case for “{side}”'**
  String purposeCaseFor(String side);

  /// At the foot of a card on How it really works: what the card explains. Small capitals.
  ///
  /// In en, this message translates to:
  /// **'The mechanism'**
  String get purposeMechanism;

  /// Across the top of a card about something still changing: when it was last brought up to date. {date} is a short date, 4 Oct.
  ///
  /// In en, this message translates to:
  /// **'Updated {date}'**
  String purposeMovingUpdated(String date);

  /// Across the top of a card whose answer could go stale within a few years.
  ///
  /// In en, this message translates to:
  /// **'Could change in a few years'**
  String get purposeMovingYears;

  /// Across the top of a card whose answer could go stale within the year.
  ///
  /// In en, this message translates to:
  /// **'Could change this year'**
  String get purposeMovingMonths;

  /// A shelf of cards that each explain one mechanism: the feeling of finally understanding why.
  ///
  /// In en, this message translates to:
  /// **'Ah, so that\'s why'**
  String get purposeWhy;

  /// Under Ah, so that's why.
  ///
  /// In en, this message translates to:
  /// **'One mechanism, explained until it clicks'**
  String get purposeWhyLine;

  /// At the foot of a card on Ah, so that's why: the why it explains, and how long it takes. Small capitals.
  ///
  /// In en, this message translates to:
  /// **'The why · {n} min'**
  String purposeWhyBand(int n);

  /// A shelf of cards about habits the reader may recognise in themselves, and the button on each to say so.
  ///
  /// In en, this message translates to:
  /// **'That\'s me'**
  String get purposeMe;

  /// Under That's me.
  ///
  /// In en, this message translates to:
  /// **'Things you do without noticing'**
  String get purposeMeLine;

  /// Beside the count of cards the reader marked That's me.
  ///
  /// In en, this message translates to:
  /// **'Mark the cards that sound like you.'**
  String get purposeMeFooter;

  /// Beside the count, once the reader has marked cards That's me today.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One card marked “That\'s me”.} other{{n} cards marked “That\'s me”.}}'**
  String purposeMeMarked(int n);

  /// A shelf of discoveries about the reader's own body and health.
  ///
  /// In en, this message translates to:
  /// **'News to me, and about me'**
  String get purposeAboutYou;

  /// Under News to me, and about me.
  ///
  /// In en, this message translates to:
  /// **'Your body, your health, your odds'**
  String get purposeAboutYouLine;

  /// A shelf of claims and studies set like newspaper headlines.
  ///
  /// In en, this message translates to:
  /// **'In a headline'**
  String get purposeHeadline;

  /// Under In a headline.
  ///
  /// In en, this message translates to:
  /// **'Studies and claims that sound better than they are'**
  String get purposeHeadlineLine;

  /// Over a headline on a card: what it is. Small capitals.
  ///
  /// In en, this message translates to:
  /// **'The claim'**
  String get purposeTheClaim;

  /// A shelf of figures that need a second look: odds, percentages.
  ///
  /// In en, this message translates to:
  /// **'In a number'**
  String get purposeNumber;

  /// Under In a number.
  ///
  /// In en, this message translates to:
  /// **'Odds and percentages that need a second look'**
  String get purposeNumberLine;

  /// Under a figure set large on a card: the question to ask of it. Small capitals.
  ///
  /// In en, this message translates to:
  /// **'Out of what?'**
  String get purposeOutOfWhat;

  /// A shelf of cards drawn as price tags: prices, deals and who pays.
  ///
  /// In en, this message translates to:
  /// **'In an offer'**
  String get purposeOffer;

  /// Under In an offer.
  ///
  /// In en, this message translates to:
  /// **'Prices, deals and who really pays'**
  String get purposeOfferLine;

  /// A shelf of cards drawn as speech bubbles: arguments and where they go wrong.
  ///
  /// In en, this message translates to:
  /// **'In an argument'**
  String get purposeArgument;

  /// Under In an argument.
  ///
  /// In en, this message translates to:
  /// **'Where the reasoning slips'**
  String get purposeArgumentLine;

  /// Over a short list of questions, each one a thinking move, that catch most of the tricks on the shelves above. {n} is how many, 1 to 5.
  ///
  /// In en, this message translates to:
  /// **'{n, select, 1{One question that catches most of these} 2{Two questions that catch most of these} 3{Three questions that catch most of these} 4{Four questions that catch most of these} 5{Five questions that catch most of these} other{{n} questions that catch most of these}}'**
  String purposeKeepHeading(String n);

  /// What a question for the reader's own life is about, in small capitals over it: money, work and time, time, the body, relationships, beliefs.
  ///
  /// In en, this message translates to:
  /// **'{topic, select, money{Money} work{Work and time} clock{Time} body{Your body} relationships{Relationships} belief{What you believe} other{{topic}}}'**
  String purposeLifeAbout(String topic);

  /// A question for the reader to ask of their own life, set large over the cards that ask it, by what it is about.
  ///
  /// In en, this message translates to:
  /// **'{topic, select, money{Am I paying for what I actually use?} work{What would make tomorrow easier to start?} clock{Where does my time actually go?} body{Is what I know about my body still true?} relationships{What do the people close to me actually need?} belief{How sure am I, and why?} other{{topic}}}'**
  String purposeLifeQuestion(String topic);

  /// A chip the reader picks to say what they want better questions about. Short.
  ///
  /// In en, this message translates to:
  /// **'{topic, select, money{Money} work{Work} clock{Time} body{Body} relationships{Relationships} belief{What I believe} other{{topic}}}'**
  String purposeLifeChip(String topic);

  /// Over the chips that pick what the reader wants better questions about.
  ///
  /// In en, this message translates to:
  /// **'What do you want better questions about?'**
  String get purposeLifeAsk;

  /// Under those chips: picking one shows its cards just below.
  ///
  /// In en, this message translates to:
  /// **'Pick any, and the cards that ask about it come up here.'**
  String get purposeLifeFooter;

  /// A shelf of cards where the reader picks the thinking move that would catch the trick in each.
  ///
  /// In en, this message translates to:
  /// **'Spot the trick'**
  String get purposeSpotTrick;

  /// Under Spot the trick.
  ///
  /// In en, this message translates to:
  /// **'Which question would catch it?'**
  String get purposeSpotTrickLine;

  /// Over what the reader played on Explore's shelves today.
  ///
  /// In en, this message translates to:
  /// **'What you played today'**
  String get purposePlayed;

  /// Under a number: how far off the reader's guesses on a slider were, on average, in points.
  ///
  /// In en, this message translates to:
  /// **'points off, on average'**
  String get purposePlayedOff;

  /// Under a count like 2 of 3: the tricks the reader spotted on the shelf.
  ///
  /// In en, this message translates to:
  /// **'tricks spotted'**
  String get purposePlayedTricks;

  /// Under a number: cards the reader answered on a shelf rather than on the card.
  ///
  /// In en, this message translates to:
  /// **'answered on a shelf'**
  String get purposePlayedAnswered;

  /// Under what was played: answers given on a shelf count in the reader's journey. Your journey and Today are the names of two screens.
  ///
  /// In en, this message translates to:
  /// **'Answers given on a shelf count in Your journey, like the ones from Today.'**
  String get purposePlayedFooter;

  /// A count out of a total, short: 2 of 3, 7 of 12.
  ///
  /// In en, this message translates to:
  /// **'{n} of {of}'**
  String purposeOf(int n, int of);

  /// Beside a set of cards to finish: how many of them the reader has read.
  ///
  /// In en, this message translates to:
  /// **'{n} of {of} read'**
  String purposeSetRead(int n, int of);

  /// A set the reader has read every card of. {n} is how many cards.
  ///
  /// In en, this message translates to:
  /// **'All {n} read. New ones join the set when the shelf comes round again.'**
  String purposeSetDone(int n);

  /// A set the reader has finished, on its ring.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get purposeComplete;

  /// Under a set drawn as stamps, one for each card.
  ///
  /// In en, this message translates to:
  /// **'Each card you read adds its stamp.'**
  String get purposeStampsFooter;

  /// A grid of every set of cards and how far along the reader is with each.
  ///
  /// In en, this message translates to:
  /// **'Your sets'**
  String get purposeSets;

  /// Under Your sets.
  ///
  /// In en, this message translates to:
  /// **'Reading counts. You don\'t have to answer to fill a set.'**
  String get purposeSetsLine;

  /// Near the bottom of Explore: the shelves that come tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow on the shelves'**
  String get purposeTomorrow;

  /// Under Tomorrow on the shelves.
  ///
  /// In en, this message translates to:
  /// **'The shelves change every day. These come next'**
  String get purposeTomorrowLine;

  /// The last line of Explore, at the very bottom. Explore is the name of the tab.
  ///
  /// In en, this message translates to:
  /// **'That\'s the bottom of Explore'**
  String get purposeEnd;

  /// Under the last line of Explore.
  ///
  /// In en, this message translates to:
  /// **'See you tomorrow'**
  String get purposeEndLine;

  /// Explore, bets: the name of the shelf where a share is bet on with a range, narrow or wide.
  ///
  /// In en, this message translates to:
  /// **'Bet a range'**
  String get betsRangeTitle;

  /// Under the shelf's name: a narrow range pays more, but only when the answer is in it.
  ///
  /// In en, this message translates to:
  /// **'The narrower you go, the more it pays, if you\'re right'**
  String get betsRangeLine;

  /// One of the range widths: plus or minus w percentage points either side of the guess, and the points it pays when the answer is in it. Short: it sits in a chip.
  ///
  /// In en, this message translates to:
  /// **'±{w} · {pts} pts'**
  String betsRangeWidth(int w, int pts);

  /// The button that lays a range bet.
  ///
  /// In en, this message translates to:
  /// **'Bet'**
  String get betsBet;

  /// After a range bet whose range held the answer: the points won, and the answer, said as a share ("21%").
  ///
  /// In en, this message translates to:
  /// **'In range: +{pts} points. It is {said}.'**
  String betsInRange(int pts, String said);

  /// After a range bet whose range missed the answer: the answer, said as a share.
  ///
  /// In en, this message translates to:
  /// **'Missed: it is {said}.'**
  String betsMissedRange(String said);

  /// What a screen reader calls the track a share is set on.
  ///
  /// In en, this message translates to:
  /// **'Your guess'**
  String get betsYourGuess;

  /// On a bet whose card the reader already answered somewhere else: nothing left to bet on.
  ///
  /// In en, this message translates to:
  /// **'Answered already'**
  String get betsAnsweredAlready;

  /// What a screen reader says a settled bet's tile does when tapped.
  ///
  /// In en, this message translates to:
  /// **'Open the card'**
  String get betsOpenCard;

  /// What a screen reader says for the points pill beside a shelf of bets: the points left of the day's hundred.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 point left today} other{{n} points left today}}'**
  String betsWalletSays(int n);

  /// The panel listing every bet laid today.
  ///
  /// In en, this message translates to:
  /// **'Your bet slip'**
  String get betsSlipTitle;

  /// Beside the slip's name: the points won or lost today, already signed ("+30", "−10").
  ///
  /// In en, this message translates to:
  /// **'{points} today'**
  String betsSlipToday(String points);

  /// The slip before any bet is laid.
  ///
  /// In en, this message translates to:
  /// **'No bets yet. Each one you place lands here.'**
  String get betsSlipEmpty;

  /// At the foot of the slip under the range bets, before any narrow bet: the narrowest range pays twice what the widest does.
  ///
  /// In en, this message translates to:
  /// **'Go narrow when you\'re sure: it pays twice as much.'**
  String get betsSlipTipTwice;

  /// At the foot of the slip under the range bets, before any narrow bet: the narrowest range pays three times what the widest does.
  ///
  /// In en, this message translates to:
  /// **'Go narrow when you\'re sure: it pays three times as much.'**
  String get betsSlipTipThrice;

  /// At the foot of the slip under the range bets, before any narrow bet: how many times more the narrowest range pays than the widest, four or more.
  ///
  /// In en, this message translates to:
  /// **'{times, plural, other{Go narrow when you\'re sure: it pays {times} times as much.}}'**
  String betsSlipTipTimes(int times);

  /// At the foot of the slip: how many of the narrowest range bets held the answer.
  ///
  /// In en, this message translates to:
  /// **'Narrow bets right: {right} of {n}.'**
  String betsSlipNarrow(int right, int n);

  /// At the foot of the slip: of the bets laid with how sure, how many were right, and how sure the reader said they were on average.
  ///
  /// In en, this message translates to:
  /// **'Right on {right} of {n}, at {pct}% sure on average.'**
  String betsSlipSure(int right, int n, int pct);

  /// What a screen reader says for the tick beside a bet on the slip that was right.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get betsRight;

  /// What a screen reader says for the cross beside a bet on the slip that was wrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong'**
  String get betsWrong;

  /// Odds, as a bet on them is said again on the slip and to a screen reader: "1 in 1K".
  ///
  /// In en, this message translates to:
  /// **'1 in {n}'**
  String betsOneIn(String n);

  /// Small capitals over a row of odds to pick from, whose notches say only the n of "1 in n": 10, 100, 1K.
  ///
  /// In en, this message translates to:
  /// **'1 in'**
  String get betsOneInLabel;

  /// A game of more or less, as the slip says it: how many steps were said right.
  ///
  /// In en, this message translates to:
  /// **'{right} of {steps}'**
  String betsScore(int right, int steps);

  /// After a game of more or less that ended early on the answer itself: how many steps were said right.
  ///
  /// In en, this message translates to:
  /// **'You got {right} of {steps}.'**
  String betsScoreSentence(int right, int steps);

  /// Explore, bets: the name of the shelf where points are staked on one of three amounts.
  ///
  /// In en, this message translates to:
  /// **'Place your bet'**
  String get betsStakeTitle;

  /// Under the shelf's name: the points a day starts with, and what a winning stake pays.
  ///
  /// In en, this message translates to:
  /// **'{points} points a day. Win and you double your stake'**
  String betsStakeLine(int points);

  /// Small capitals before the stakes to choose from (10, 20, 30).
  ///
  /// In en, this message translates to:
  /// **'Stake'**
  String get betsStakeLabel;

  /// The button that lays a stake of n points.
  ///
  /// In en, this message translates to:
  /// **'Bet {n}'**
  String betsBetN(int n);

  /// Where the stake button will be, before an amount is picked.
  ///
  /// In en, this message translates to:
  /// **'Pick one first'**
  String get betsPickFirst;

  /// Where the stake button would be, when the stake is more than the points left.
  ///
  /// In en, this message translates to:
  /// **'Not enough points'**
  String get betsNotEnough;

  /// After a stake on the right amount: the points won.
  ///
  /// In en, this message translates to:
  /// **'You win {n}.'**
  String betsWin(int n);

  /// After a stake on a wrong amount: the points lost.
  ///
  /// In en, this message translates to:
  /// **'You lose {n}.'**
  String betsLose(int n);

  /// After a bet laid with how sure: how sure the reader said they were.
  ///
  /// In en, this message translates to:
  /// **'You were {pct}% sure.'**
  String betsYouWereSure(int pct);

  /// Explore, bets: the name of the shelf that sends a card to a friend to guess.
  ///
  /// In en, this message translates to:
  /// **'Bet a friend'**
  String get betsFriendTitle;

  /// Under the shelf's name.
  ///
  /// In en, this message translates to:
  /// **'Send them a question, then compare your guesses'**
  String get betsFriendLine;

  /// Under the card about to be sent: the reader's guess is not sent, and the card is sent with its answer.
  ///
  /// In en, this message translates to:
  /// **'Your guess stays on your phone. The card goes with its answer, so ask for theirs first.'**
  String get betsFriendNote;

  /// Under the card about to be sent, once the reader bet on it: what they said, and that the card goes with its answer.
  ///
  /// In en, this message translates to:
  /// **'You said {said}. The card goes with its answer, so ask for their guess first.'**
  String betsFriendNoteSaid(String said);

  /// Opens the share sheet for the card.
  ///
  /// In en, this message translates to:
  /// **'Send to a friend'**
  String get betsFriendSend;

  /// Copies the card's question and its options, without the answer.
  ///
  /// In en, this message translates to:
  /// **'Copy the question'**
  String get betsFriendCopy;

  /// Said once the question is copied.
  ///
  /// In en, this message translates to:
  /// **'Question copied'**
  String get betsFriendCopied;

  /// Under a question copied to send to a friend: asking for their guess.
  ///
  /// In en, this message translates to:
  /// **'What do you say?'**
  String get betsFriendAsk;

  /// Explore, bets: the name of the shelf where a number is set on steppers and locked; also what a screen reader calls the number being set.
  ///
  /// In en, this message translates to:
  /// **'Your number'**
  String get betsNumberTitle;

  /// Under the shelf's name.
  ///
  /// In en, this message translates to:
  /// **'Set it, lock it, see how far off you were'**
  String get betsNumberLine;

  /// The button that locks a number set on steppers. Short: it sits beside four steppers.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get betsLock;

  /// After a number locked exactly on the answer.
  ///
  /// In en, this message translates to:
  /// **'Spot on.'**
  String get betsSpotOn;

  /// After a number off by less than the card allows, so still right: by how much, with its unit ("0.1 tonnes").
  ///
  /// In en, this message translates to:
  /// **'Close enough: off by {by}.'**
  String betsCloseEnough(String by);

  /// After a number off by more than the card allows: by how much, with its unit ("23 studies").
  ///
  /// In en, this message translates to:
  /// **'Off by {by}.'**
  String betsOffBy(String by);

  /// Under the scale a locked number is shown on: the ring is you. Lowercase.
  ///
  /// In en, this message translates to:
  /// **'you'**
  String get betsYou;

  /// Under the scale a locked number is shown on: the bar is the answer. Lowercase.
  ///
  /// In en, this message translates to:
  /// **'answer'**
  String get betsAnswer;

  /// Explore, bets: the name of the shelf of two hidden figures and a tap on the bigger.
  ///
  /// In en, this message translates to:
  /// **'Which is bigger?'**
  String get betsBiggerTitle;

  /// Under the shelf's name.
  ///
  /// In en, this message translates to:
  /// **'Two figures you can work out. Tap the bigger one'**
  String get betsBiggerLine;

  /// Small capitals on a hidden figure, before the pick.
  ///
  /// In en, this message translates to:
  /// **'Tap if bigger'**
  String get betsTapIfBigger;

  /// Small capitals on the bigger figure, when it was the one picked.
  ///
  /// In en, this message translates to:
  /// **'Bigger · you got it'**
  String get betsBiggerGotIt;

  /// Small capitals on the bigger figure, when the other was picked.
  ///
  /// In en, this message translates to:
  /// **'Bigger'**
  String get betsBigger;

  /// Small capitals on the figure picked, when it was the smaller.
  ///
  /// In en, this message translates to:
  /// **'Your pick'**
  String get betsYourPick;

  /// In the small disc between two figures to compare. Lowercase, as short as can be.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get betsOr;

  /// Under the pairs of figures, before any pick.
  ///
  /// In en, this message translates to:
  /// **'Each figure is a card\'s answer. Once you pick, tap one to open its card.'**
  String get betsBiggerFoot;

  /// Under the pairs of figures: how many picks were right.
  ///
  /// In en, this message translates to:
  /// **'Right on {right} of {n}.'**
  String betsBiggerScore(int right, int n);

  /// Explore, bets: the name of the shelf where a share is closed in on by saying more or less.
  ///
  /// In en, this message translates to:
  /// **'Closer, closer'**
  String get betsCloserTitle;

  /// Under the shelf's name: how many steps a game takes, 2 to 5, given as text so each can be a word.
  ///
  /// In en, this message translates to:
  /// **'{steps, select, 2{Two steps of more or less to close in on the number} 3{Three steps of more or less to close in on the number} 4{Four steps of more or less to close in on the number} 5{Five steps of more or less to close in on the number} other{{steps} steps of more or less to close in on the number}}'**
  String betsCloserLine(String steps);

  /// On a game of more or less, before the first step: how many steps it takes, 2 to 5, given as text so each can be a word.
  ///
  /// In en, this message translates to:
  /// **'{steps, select, 2{Two steps to close in on it.} 3{Three steps to close in on it.} 4{Four steps to close in on it.} 5{Five steps to close in on it.} other{{steps} steps to close in on it.}}'**
  String betsCloserStart(String steps);

  /// The question of a step: is the answer more or less than this share?
  ///
  /// In en, this message translates to:
  /// **'More or less than {v}?'**
  String betsMoreOrLess(String v);

  /// Small capitals beside the question: which step this is.
  ///
  /// In en, this message translates to:
  /// **'Step {at} of {of}'**
  String betsStepOf(int at, int of);

  /// The button that says the answer is more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get betsMore;

  /// The button that says the answer is less.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get betsLess;

  /// After a step said right: the answer is more than this share. Begins with the same word as the step said wrong ('Right' against 'Wrong').
  ///
  /// In en, this message translates to:
  /// **'Right: it is more than {v}.'**
  String betsCloserYesMore(String v);

  /// After a step said right: the answer is less than this share. Begins with the same word as the step said wrong ('Right' against 'Wrong').
  ///
  /// In en, this message translates to:
  /// **'Right: it is less than {v}.'**
  String betsCloserYesLess(String v);

  /// After a step said wrong: the answer is more than this share. Begins with the word for a wrong answer, never 'No'.
  ///
  /// In en, this message translates to:
  /// **'Wrong: it is more than {v}.'**
  String betsCloserNoMore(String v);

  /// After a step said wrong: the answer is less than this share. Begins with the word for a wrong answer, never 'No'.
  ///
  /// In en, this message translates to:
  /// **'Wrong: it is less than {v}.'**
  String betsCloserNoLess(String v);

  /// When the answer sits exactly on the share a step asked about, which ends the game.
  ///
  /// In en, this message translates to:
  /// **'It is exactly {said}.'**
  String betsCloserExact(String said);

  /// At the end of a game of more or less: the answer, and how many steps were said right.
  ///
  /// In en, this message translates to:
  /// **'It is {said}. You got {right} of {steps}.'**
  String betsCloserDone(String said, int right, int steps);

  /// Explore, bets: the name of the shelf where a size is picked by its order of magnitude.
  ///
  /// In en, this message translates to:
  /// **'Orders of magnitude'**
  String get betsMagnitudeTitle;

  /// Under the shelf's name.
  ///
  /// In en, this message translates to:
  /// **'Ten, a thousand or a million? Pick the size'**
  String get betsMagnitudeLine;

  /// After a size picked at the right order of magnitude.
  ///
  /// In en, this message translates to:
  /// **'Right order of magnitude.'**
  String get betsMagnitudeRight;

  /// After a size picked at the wrong order of magnitude: by how many powers of ten.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Off by 1 order of magnitude.} other{Off by {n} orders of magnitude.}}'**
  String betsMagnitudeOff(int n);

  /// Explore, bets: the name of the shelf with the bet of the day on top.
  ///
  /// In en, this message translates to:
  /// **'The bet of the day'**
  String get betsDayTitle;

  /// Under the shelf's name.
  ///
  /// In en, this message translates to:
  /// **'Lock in your guess, then see how far off you were'**
  String get betsDayLine;

  /// The tag over the bet of the day. Shown in small capitals.
  ///
  /// In en, this message translates to:
  /// **'Bet of the day'**
  String get betsDayTag;

  /// The tag over the bet of the day, where the server says every reader is given the same card. Shown in small capitals.
  ///
  /// In en, this message translates to:
  /// **'Bet of the day · the same for everyone'**
  String get betsDayTagSame;

  /// The button that locks a guess set on a track.
  ///
  /// In en, this message translates to:
  /// **'Lock in'**
  String get betsLockIn;

  /// Once a guess is locked: the answer, said as a share.
  ///
  /// In en, this message translates to:
  /// **'It is {said}.'**
  String betsItIs(String said);

  /// Once a guess on a share is locked: how far off it was, in percentage points.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Spot on.} =1{You were 1 percentage point off.} other{You were {n} percentage points off.}}'**
  String betsPointsOff(int n);

  /// Words set in this language's own quotation marks: an expert's question on Explore's 'Think like an expert', and a card's words (an option, an answer) inside the app's own sentences.
  ///
  /// In en, this message translates to:
  /// **'“{text}”'**
  String screensQuoted(String text);

  /// Explore: the title of the shelf where the reader picks an expert and sees the question that expert always asks.
  ///
  /// In en, this message translates to:
  /// **'Think like an expert'**
  String get screensExpertTitle;

  /// Explore: the line under 'Think like an expert'.
  ///
  /// In en, this message translates to:
  /// **'The question each of them always asks, and the cards that need it'**
  String get screensExpertLine;

  /// Explore, 'Think like an expert': an expert's name on its chip. Keep it to one or two words.
  ///
  /// In en, this message translates to:
  /// **'Statistician'**
  String get screensExpertStatistician;

  /// Explore, 'Think like an expert': the small capitals over the statistician's question.
  ///
  /// In en, this message translates to:
  /// **'Think like a statistician'**
  String get screensExpertStatisticianAs;

  /// Explore, 'Think like an expert': the question a statistician always asks of a figure. Shown large, in quotation marks.
  ///
  /// In en, this message translates to:
  /// **'Compared to what, and out of how many?'**
  String get screensExpertStatisticianAsks;

  /// Explore, 'Think like an expert': an expert's name on its chip.
  ///
  /// In en, this message translates to:
  /// **'Economist'**
  String get screensExpertEconomist;

  /// Explore, 'Think like an expert': the small capitals over the economist's question.
  ///
  /// In en, this message translates to:
  /// **'Think like an economist'**
  String get screensExpertEconomistAs;

  /// Explore, 'Think like an expert': the question an economist always asks.
  ///
  /// In en, this message translates to:
  /// **'Who pays, and what do they give up?'**
  String get screensExpertEconomistAsks;

  /// Explore, 'Think like an expert': an expert's name on its chip.
  ///
  /// In en, this message translates to:
  /// **'Historian'**
  String get screensExpertHistorian;

  /// Explore, 'Think like an expert': the small capitals over the historian's question.
  ///
  /// In en, this message translates to:
  /// **'Think like a historian'**
  String get screensExpertHistorianAs;

  /// Explore, 'Think like an expert': the question a historian always asks.
  ///
  /// In en, this message translates to:
  /// **'What did people know at the time?'**
  String get screensExpertHistorianAsks;

  /// Explore, 'Think like an expert': an expert's name on its chip: a physician.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get screensExpertDoctor;

  /// Explore, 'Think like an expert': the small capitals over the doctor's question.
  ///
  /// In en, this message translates to:
  /// **'Think like a doctor'**
  String get screensExpertDoctorAs;

  /// Explore, 'Think like an expert': the question a doctor always asks of a symptom.
  ///
  /// In en, this message translates to:
  /// **'How common is it, and what else could it be?'**
  String get screensExpertDoctorAsks;

  /// Explore, 'Think like an expert': an expert's name on its chip.
  ///
  /// In en, this message translates to:
  /// **'Scientist'**
  String get screensExpertScientist;

  /// Explore, 'Think like an expert': the small capitals over the scientist's question.
  ///
  /// In en, this message translates to:
  /// **'Think like a scientist'**
  String get screensExpertScientistAs;

  /// Explore, 'Think like an expert': the question a scientist always asks of a claim.
  ///
  /// In en, this message translates to:
  /// **'How would we know if it were wrong?'**
  String get screensExpertScientistAsks;

  /// Explore: the title of the shelf where every card sits where two subjects meet.
  ///
  /// In en, this message translates to:
  /// **'Connect the dots'**
  String get screensDotsTitle;

  /// Explore: the line under 'Connect the dots'.
  ///
  /// In en, this message translates to:
  /// **'Pick a subject to see where it meets the others'**
  String get screensDotsLine;

  /// Explore, 'Connect the dots': under the subject's name, how many other subjects it meets and in how many cards.
  ///
  /// In en, this message translates to:
  /// **'{subjects, plural, =1{Meets 1 subject} other{Meets {subjects} subjects}} {cards, plural, =1{in 1 card} other{in {cards} cards}}'**
  String screensDotsMeets(int subjects, int cards);

  /// Explore, 'Connect the dots': the title over the cards that sit between two subjects.
  ///
  /// In en, this message translates to:
  /// **'Where they meet'**
  String get screensDotsWhere;

  /// Explore, 'Connect the dots': the line under 'Where they meet'.
  ///
  /// In en, this message translates to:
  /// **'One question, two ways of looking at it'**
  String get screensDotsWhereLine;

  /// Explore, 'Ask first': the large question over the field where the reader types a question.
  ///
  /// In en, this message translates to:
  /// **'What do you want to understand?'**
  String get screensAskTitle;

  /// Explore, 'Ask first': the hint inside the empty question field.
  ///
  /// In en, this message translates to:
  /// **'Ask anything, or type a word'**
  String get screensAskHint;

  /// Explore, 'Ask first': small capitals before a few words the reader can tap to search for.
  ///
  /// In en, this message translates to:
  /// **'Try'**
  String get screensAskTry;

  /// Explore, 'Ask first': what a screen reader says for the button that empties the question field.
  ///
  /// In en, this message translates to:
  /// **'Clear the question'**
  String get screensAskClear;

  /// Explore, 'Ask first': over the cards that answer what the reader typed.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 card answers it} other{{n} cards answer it}}'**
  String screensAskFound(int n);

  /// Explore, 'Ask first': when no card answers what the reader typed.
  ///
  /// In en, this message translates to:
  /// **'No card on that yet'**
  String get screensAskNone;

  /// Explore, 'Ask first': under 'No card on that yet'. The question is kept on the phone and shown again with the first card that answers it.
  ///
  /// In en, this message translates to:
  /// **'Keep the question. When a card answers it, it will be here, under the question.'**
  String get screensAskNoneLine;

  /// Explore, 'Ask first': the button that keeps a question no card answers yet.
  ///
  /// In en, this message translates to:
  /// **'Keep the question'**
  String get screensAskKeep;

  /// Explore, 'Ask first': the same button once the question is kept.
  ///
  /// In en, this message translates to:
  /// **'Kept'**
  String get screensAskKept;

  /// Explore: the title of the shelf that shows the questions the reader typed.
  ///
  /// In en, this message translates to:
  /// **'Questions you asked'**
  String get screensAskedTitle;

  /// Explore: the line under 'Questions you asked'.
  ///
  /// In en, this message translates to:
  /// **'And the cards that answered them'**
  String get screensAskedLine;

  /// Explore, 'Questions you asked': after the subject's name, in small capitals, on the card that answered a question.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get screensAskedAnswered;

  /// Explore, 'Questions you asked': under a kept question that no card answers yet.
  ///
  /// In en, this message translates to:
  /// **'No card answers it yet. When one does, it will be here.'**
  String get screensAskedWaiting;

  /// Explore, 'Questions you asked': the action, held down or from a screen reader, that removes a question the reader typed.
  ///
  /// In en, this message translates to:
  /// **'Forget this question'**
  String get screensAskedForget;

  /// Explore, 'Questions you asked': the note shown once a question is removed, beside Undo.
  ///
  /// In en, this message translates to:
  /// **'Question forgotten'**
  String get screensAskedForgotten;

  /// Explore: the title of the shelf where every answer opens the next question.
  ///
  /// In en, this message translates to:
  /// **'Keep asking why'**
  String get screensWhyTitle;

  /// Explore: the line under 'Keep asking why'.
  ///
  /// In en, this message translates to:
  /// **'Every answer raises the next question'**
  String get screensWhyLine;

  /// Explore, 'Keep asking why': the button that opens the next question, and the small label between two answers.
  ///
  /// In en, this message translates to:
  /// **'Why?'**
  String get screensWhyAsk;

  /// Explore, 'Keep asking why': when the last answer of a chain is open.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 why deep.} other{{n} whys deep.}} That\'s the bottom of this one.'**
  String screensWhyBottom(int n);

  /// Explore, 'Keep asking why': the button that closes the chain back to its first question.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get screensWhyAgain;

  /// Explore, 'Keep asking why': the title over the other chains of questions to start.
  ///
  /// In en, this message translates to:
  /// **'More rabbit holes'**
  String get screensWhyHoles;

  /// Explore, 'Keep asking why': the line under 'More rabbit holes'.
  ///
  /// In en, this message translates to:
  /// **'Each one goes a few whys deep'**
  String get screensWhyHolesLine;

  /// Explore, 'Keep asking why': how many questions deep a chain goes, beside its first question.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 why} other{{n} whys}}'**
  String screensWhyCount(int n);

  /// Explore, 'Keep asking why': small capitals over the cards that go further than the chain.
  ///
  /// In en, this message translates to:
  /// **'Go deeper'**
  String get screensWhyDeeper;

  /// Explore, 'Keep asking why': where the answers of a chain come from, under its last answer.
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String screensWhySource(String source);

  /// Explore, 'Keep asking why': what a screen reader says for the little meter of how deep the chain is open.
  ///
  /// In en, this message translates to:
  /// **'{at, plural, =1{1 why} other{{at} whys}} of {of}'**
  String screensWhyDepth(int at, int of);

  /// Explore: the title of the shelf with a ruler of years to travel along.
  ///
  /// In en, this message translates to:
  /// **'Through time'**
  String get screensTimeTitle;

  /// Explore: the line under 'Through time'.
  ///
  /// In en, this message translates to:
  /// **'One age at a time, to this year. Drag to travel'**
  String get screensTimeLine;

  /// Explore, 'Through time': the caption under the ruler, which is drawn in powers of ten.
  ///
  /// In en, this message translates to:
  /// **'Years ago. Each tick is ten times further back.'**
  String get screensTimeCaption;

  /// Explore, 'Through time': the label at the right end of the ruler of years.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get screensTimeNow;

  /// Explore, 'Through time': what a screen reader says for the button that goes to the age before.
  ///
  /// In en, this message translates to:
  /// **'Further back'**
  String get screensTimeEarlier;

  /// Explore, 'Through time': what a screen reader says for the button that goes to the age after.
  ///
  /// In en, this message translates to:
  /// **'Closer to now'**
  String get screensTimeLater;

  /// Explore, 'Through time': an age on the ruler, in small capitals.
  ///
  /// In en, this message translates to:
  /// **'The ancient world'**
  String get screensEraAncient;

  /// Explore, 'Through time': when the ancient world was, shown large: the years before AD 500.
  ///
  /// In en, this message translates to:
  /// **'Before 500'**
  String get screensEraAncientWhen;

  /// Explore, 'Through time': an age on the ruler.
  ///
  /// In en, this message translates to:
  /// **'The Middle Ages'**
  String get screensEraMedieval;

  /// Explore, 'Through time': when the Middle Ages were, shown large.
  ///
  /// In en, this message translates to:
  /// **'500 to 1500'**
  String get screensEraMedievalWhen;

  /// Explore, 'Through time': an age on the ruler: about 1500 to 1800.
  ///
  /// In en, this message translates to:
  /// **'The early modern age'**
  String get screensEraEarlyModern;

  /// Explore, 'Through time': when the early modern age was, shown large.
  ///
  /// In en, this message translates to:
  /// **'1500 to 1800'**
  String get screensEraEarlyModernWhen;

  /// Explore, 'Through time': an age on the ruler.
  ///
  /// In en, this message translates to:
  /// **'The nineteenth century'**
  String get screensEraNineteenth;

  /// Explore, 'Through time': when the nineteenth century was, shown large.
  ///
  /// In en, this message translates to:
  /// **'1800 to 1900'**
  String get screensEraNineteenthWhen;

  /// Explore, 'Through time': an age on the ruler: the twentieth century.
  ///
  /// In en, this message translates to:
  /// **'The last century'**
  String get screensEraTwentieth;

  /// Explore, 'Through time': when the last century was, shown large.
  ///
  /// In en, this message translates to:
  /// **'1900 to 2000'**
  String get screensEraTwentiethWhen;

  /// Explore, 'Through time': an age on the ruler: from 2000 to today.
  ///
  /// In en, this message translates to:
  /// **'This century'**
  String get screensEraRecent;

  /// Explore, 'Through time': when this century began, shown large.
  ///
  /// In en, this message translates to:
  /// **'Since 2000'**
  String get screensEraRecentWhen;

  /// Explore: the title of the shelf where the reader says where they stand on a claim before reading, and again after.
  ///
  /// In en, this message translates to:
  /// **'Change your mind'**
  String get screensMindTitle;

  /// Explore: the line under 'Change your mind'.
  ///
  /// In en, this message translates to:
  /// **'Say where you stand before you read, then again after'**
  String get screensMindLine;

  /// Explore, 'Change your mind': after the subject's name, in small capitals: the sentence on the card is a claim to agree or disagree with.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get screensMindClaim;

  /// Explore, 'Change your mind': small capitals over the first scale, from disagree to agree.
  ///
  /// In en, this message translates to:
  /// **'Before you read'**
  String get screensMindBefore;

  /// Explore, 'Change your mind': beside the scale before the reader has tapped it.
  ///
  /// In en, this message translates to:
  /// **'Tap where you stand'**
  String get screensMindTap;

  /// Explore, 'Change your mind': small capitals over the evidence, shown once the reader has said where they stand.
  ///
  /// In en, this message translates to:
  /// **'What we know'**
  String get screensMindKnow;

  /// Explore, 'Change your mind': small capitals over the second scale, after the evidence.
  ///
  /// In en, this message translates to:
  /// **'And now?'**
  String get screensMindNow;

  /// Explore, 'Change your mind': beside the second scale before it is tapped.
  ///
  /// In en, this message translates to:
  /// **'Tap again'**
  String get screensMindAgain;

  /// Explore, 'Change your mind': the five places on the scale, from 0 (strongly disagree) to 4 (strongly agree). 1 and 3 also label the two ends of the scale.
  ///
  /// In en, this message translates to:
  /// **'{level, select, 0{Strongly disagree} 1{Disagree} 2{Not sure} 3{Agree} other{Strongly agree}}'**
  String screensMindLevel(String level);

  /// Explore, 'Change your mind': when the second answer is nearer to what the evidence says than the first.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{You moved 1 step toward the evidence.} other{You moved {n} steps toward the evidence.}}'**
  String screensMindToward(int n);

  /// Explore, 'Change your mind': when the second answer is the same as the first and the first was not where the evidence is.
  ///
  /// In en, this message translates to:
  /// **'Same as before. One card is only one card.'**
  String get screensMindSame;

  /// Explore, 'Change your mind': when both answers are where the evidence is.
  ///
  /// In en, this message translates to:
  /// **'You were with the evidence before you read it.'**
  String get screensMindAlready;

  /// Explore, 'Change your mind': when the second answer is further from what the evidence says than the first.
  ///
  /// In en, this message translates to:
  /// **'You moved away from the evidence. Worth a second read.'**
  String get screensMindAway;

  /// Explore, 'Change your mind': the panel under the claims before any second answer is given.
  ///
  /// In en, this message translates to:
  /// **'Say where you stand first. One tap, before you read.'**
  String get screensMindFirst;

  /// Explore, 'Change your mind': the panel under the claims: on how many of the claims answered twice the second answer differed from the first.
  ///
  /// In en, this message translates to:
  /// **'You changed your mind on {changed} of {total}.'**
  String screensMindChanged(int changed, int total);

  /// Explore, 'Change your mind': the small line in the panel under the claims.
  ///
  /// In en, this message translates to:
  /// **'A changed mind is a card that did its job.'**
  String get screensMindFoot;

  /// Explore: the title of the shelf of lines to say to somebody at dinner.
  ///
  /// In en, this message translates to:
  /// **'Say it tonight'**
  String get screensSayTitle;

  /// Explore: the line under 'Say it tonight'.
  ///
  /// In en, this message translates to:
  /// **'One line to bring to dinner. Tap once you\'ve said it'**
  String get screensSayLine;

  /// Explore, 'Say it tonight': small capitals on the first and largest line, before the subject's name.
  ///
  /// In en, this message translates to:
  /// **'Tonight\'s line'**
  String get screensSayTonight;

  /// Explore, 'Say it tonight': the button the reader taps once they have said the line to somebody.
  ///
  /// In en, this message translates to:
  /// **'I said it'**
  String get screensSaySaid;

  /// Explore, 'Say it tonight': the same button once tapped. It cannot be taken back.
  ///
  /// In en, this message translates to:
  /// **'Said it'**
  String get screensSayDone;

  /// Explore, 'Say it tonight': how many lines the reader has said since Monday.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Nothing said yet this week.} =1{You said 1 line this week.} other{You said {n} lines this week.}}'**
  String screensSayWeek(int n);

  /// Explore, 'Say it tonight': under the count. 'Top of the week' is the name of Explore's ranked shelf.
  ///
  /// In en, this message translates to:
  /// **'Every line you say also counts toward Top of the week.'**
  String get screensSayCounts;

  /// Explore's front page: the name at the top, set like a newspaper's. A name, kept in English.
  ///
  /// In en, this message translates to:
  /// **'The Astute'**
  String get screensFrontName;

  /// Explore's front page: small capitals under the name, on the left.
  ///
  /// In en, this message translates to:
  /// **'Today\'s edition'**
  String get screensFrontEdition;

  /// Explore's front page: small capitals under the name, on the right.
  ///
  /// In en, this message translates to:
  /// **'The same for everyone'**
  String get screensFrontSame;

  /// Explore's front page: after the subject's name on the first and largest story: a newspaper's lead story.
  ///
  /// In en, this message translates to:
  /// **'The lead'**
  String get screensFrontLead;

  /// Explore's front page: small capitals over three figures.
  ///
  /// In en, this message translates to:
  /// **'In numbers'**
  String get screensFrontNumbers;

  /// Explore's front page: small capitals over a common belief that is wrong, like a newspaper's corrections column.
  ///
  /// In en, this message translates to:
  /// **'Corrections'**
  String get screensFrontCorrections;

  /// Explore's front page: small capitals over a question to work out.
  ///
  /// In en, this message translates to:
  /// **'Puzzle of the day'**
  String get screensFrontPuzzle;

  /// Explore's front page: at the very end of the page.
  ///
  /// In en, this message translates to:
  /// **'That\'s today\'s edition'**
  String get screensFrontEnd;

  /// Explore's front page: under 'That's today's edition'.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow\'s is out in the morning'**
  String get screensFrontTomorrow;

  /// Explore, the panel of the reader's day at the top: how many of today's cards are read, of how many.
  ///
  /// In en, this message translates to:
  /// **'Today: {read} of {of} read'**
  String exploreDayRead(int read, int of);

  /// Explore, the panel of the reader's day: after 'Today: 3 of 5 read ·', how many of today's cards are still to read.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 left} other{{n} left}}'**
  String exploreDayLeft(int n);

  /// Explore, the panel of the reader's day: after 'Today: 5 of 5 read ·', once the day's cards are all read.
  ///
  /// In en, this message translates to:
  /// **'all read'**
  String get exploreDayDone;

  /// Explore, the panel of the reader's day: what a tap on it does, said to a screen reader.
  ///
  /// In en, this message translates to:
  /// **'Go to today\'s cards'**
  String get exploreDayOpen;

  /// Explore: a game opened on a page of its own, when it has nothing to play right now.
  ///
  /// In en, this message translates to:
  /// **'Nothing to play here right now. Come back tomorrow.'**
  String get exploreGameNone;

  /// Explore: the name of the section of games — Sixty seconds, Spot the false one and the others, four to a page — when the remote document gives it none. Short: a section's title.
  ///
  /// In en, this message translates to:
  /// **'Challenges'**
  String get challengesTitle;

  /// Explore, the challenges: the line under the section's name, when the remote document gives it none. Serious and plain: what they are, how long they take.
  ///
  /// In en, this message translates to:
  /// **'Short exercises in judgement and estimation, a few minutes each.'**
  String get challengesLine;

  /// Explore, the challenges: the dots under the pages of games, as a screen reader says them — the page showing and how many there are.
  ///
  /// In en, this message translates to:
  /// **'Page {n} of {of}'**
  String challengesPage(int n, int of);

  /// A challenge opened on the whole screen from Explore's challenges: the button that begins it. One short word: Begin, never Play.
  ///
  /// In en, this message translates to:
  /// **'Begin'**
  String get gamePlay;

  /// Sixty seconds on the whole screen, before the round, under its name: what it is and what it measures, and why that matters, in two sentences. Plain and serious.
  ///
  /// In en, this message translates to:
  /// **'Eight claims, true or false, in one minute. It measures how well you judge at speed, the way most of what we read is judged.'**
  String get sixtyRules;

  /// Sixty seconds on the whole screen, at the end of a round: over the round's eight claims again, each with whether the reader got it right. Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'The eight claims'**
  String get sixtyReview;

  /// A game played on the whole screen: an answer just given was right — said by a screen reader as it is given, and beside a claim at the end. Not the word for 'true': in Sixty seconds a claim is true or false, and an answer right or wrong.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get gameRight;

  /// A game played on the whole screen: an answer just given was wrong. Not the word for 'false' (see gameRight).
  ///
  /// In en, this message translates to:
  /// **'Wrong'**
  String get gameWrong;

  /// Sixty seconds, at the end of a round: a claim the time ran out on before the reader answered it, as a screen reader says it.
  ///
  /// In en, this message translates to:
  /// **'No answer'**
  String get gameUnanswered;

  /// At the end of a game played on the whole screen: over the name of the next game of Explore's challenges, which a tap opens. Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'Next challenge'**
  String get gameNext;

  /// First line of the message a round of Sixty seconds is sent in: the app, the game's name, and the day.
  ///
  /// In en, this message translates to:
  /// **'Astute · Sixty seconds · {date}'**
  String sixtyShareHead(String date);

  /// Second line of the message a round of Sixty seconds is sent in: how many of the claims were right, and in how many seconds.
  ///
  /// In en, this message translates to:
  /// **'{n} of {of} right · {s} s'**
  String sixtyShareScore(int n, int of, int s);

  /// Sixty seconds on the whole screen, during the round: the clock, as a screen reader says it.
  ///
  /// In en, this message translates to:
  /// **'{s, plural, =1{1 second left} other{{s} seconds left}}'**
  String sixtySecondsLeftLabel(int s);

  /// At the end of a challenge played on the whole screen: the heading over the round's cards again, each as it went. Shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'The cards'**
  String get gameReview;

  /// At the end of a challenge whose answers are the cards' own, played once a day: where Play again would be, when the next round comes. Short, beside the Share button.
  ///
  /// In en, this message translates to:
  /// **'New round tomorrow'**
  String get gameTomorrow;

  /// The first moment of a challenge on the whole screen: the big button, on a round already begun today.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get gameContinue;

  /// First line of the message a challenge's score is sent in: the app, the game's name, and the day.
  ///
  /// In en, this message translates to:
  /// **'Astute · {game} · {date}'**
  String gameShareHead(String game, String date);

  /// Second line of the message a challenge's score is sent in: how many were right, of how many.
  ///
  /// In en, this message translates to:
  /// **'{n} of {of} right'**
  String gameShareScore(int n, int of);

  /// The first moment of a challenge on the whole screen, under its rules: how many cards today's round has.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 card today} other{{n} cards today}}'**
  String gameCardsToday(int n);

  /// At the end of a challenge: the line under the score when every card was right.
  ///
  /// In en, this message translates to:
  /// **'Every one right.'**
  String get gameAllRight;

  /// A number of points in a challenge: won on the bets, or scored on the years. Shown after a plus or minus sign where it is a gain or a loss.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 point} other{{n} points}}'**
  String gamePoints(int n);

  /// A challenge on the whole screen, after its last card: the big button to the score.
  ///
  /// In en, this message translates to:
  /// **'See how it went'**
  String get gameSeeResult;

  /// A challenge on the whole screen, after a card is told: the big button to the next card.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get gameNextCard;

  /// Spot the false one on the whole screen, before playing: how often it can be played.
  ///
  /// In en, this message translates to:
  /// **'One pick a day'**
  String get spotOnce;

  /// Spot the false one on the whole screen: the claim picked was the false one.
  ///
  /// In en, this message translates to:
  /// **'You spotted the false one.'**
  String get spotGotIt;

  /// Spot the false one on the whole screen: the claim picked was true.
  ///
  /// In en, this message translates to:
  /// **'Not that one: it\'s true.'**
  String get spotMissedIt;

  /// True or false (the claims most people get wrong) on the whole screen, before the round, under its name: what it asks and what it measures, in two or three plain sentences, each ending with a full stop. Serious, no exclamation mark.
  ///
  /// In en, this message translates to:
  /// **'Claims most people get wrong. Say true or false, then read why. It measures judgement: telling what is so from what only seems obvious.'**
  String get tfRules;

  /// Explore, the challenges: the name of the game of putting four moments from the cards in the order they happened. Short: a tile's name.
  ///
  /// In en, this message translates to:
  /// **'In order'**
  String get inOrderTitle;

  /// In order, before the round, under its name: what it is and what it measures, and why that matters, in two sentences. Plain and serious.
  ///
  /// In en, this message translates to:
  /// **'Four moments from the cards, their years taken out, to put in the order they happened. It measures your sense of chronology, the first test of any explanation: a cause comes before its effect.'**
  String get inOrderRules;

  /// In order, while playing, before any moment is placed: what to tap first. One short sentence, with a full stop.
  ///
  /// In en, this message translates to:
  /// **'Tap the moment that came first.'**
  String get inOrderFirst;

  /// In order, while playing, once one or more moments are placed: what to tap next. One short sentence, with a full stop.
  ///
  /// In en, this message translates to:
  /// **'Now the one that came next.'**
  String get inOrderNext;

  /// In order, while playing, once every moment is placed, over the button that checks the order. Two or three words, with a full stop.
  ///
  /// In en, this message translates to:
  /// **'All placed.'**
  String get inOrderReady;

  /// In order, while playing: the big button that checks the order the moments were put in.
  ///
  /// In en, this message translates to:
  /// **'Check the order'**
  String get inOrderCheck;

  /// In order, while playing: where a moment was put, as a screen reader says it.
  ///
  /// In en, this message translates to:
  /// **'In place {n}'**
  String inOrderPlaced(int n);

  /// In order, at the end, under a moment: the place the reader had put it in.
  ///
  /// In en, this message translates to:
  /// **'Your place: {n}'**
  String inOrderYours(int n);

  /// In order, at the end: the line under the score when every moment was in its place.
  ///
  /// In en, this message translates to:
  /// **'Every one in its place.'**
  String get inOrderPerfect;

  /// The games of time: the gap where a moment's year is hidden, as a screen reader says it.
  ///
  /// In en, this message translates to:
  /// **'a missing year'**
  String get timeGap;

  /// Explore, the challenges: the name of the game of guessing the year a moment from the cards happened. Short: a tile's name.
  ///
  /// In en, this message translates to:
  /// **'What year?'**
  String get whatYearTitle;

  /// What year? (three moments, the year of each dialled in) on the whole screen, before the round, under its name: what it asks and what it measures, in two or three plain sentences, each ending with a full stop. Serious, no exclamation mark.
  ///
  /// In en, this message translates to:
  /// **'Three moments, their years taken out. Dial in the year of each: the nearer, the more points, up to ten. It measures your sense of when things happened.'**
  String get whatYearRules;

  /// What year?: the points scored, of the most there were, as a screen reader says the score and as the score is sent on.
  ///
  /// In en, this message translates to:
  /// **'{n} of {of} points'**
  String whatYearPoints(int n, int of);

  /// What year?, at the end: the line under the score when every year was exactly right.
  ///
  /// In en, this message translates to:
  /// **'Every year exactly right.'**
  String get whatYearPerfect;

  /// What year?, at the end: the line under the score, how many years off the guesses were, all added up.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 year off in all.} other{{n} years off in all.}}'**
  String whatYearOffInAll(int n);

  /// What year?: under a moment in the report, the year the reader dialled and the points it scored.
  ///
  /// In en, this message translates to:
  /// **'{points, plural, =1{You said {guess} · 1 point} other{You said {guess} · {points} points}}'**
  String whatYearSaid(String guess, int points);

  /// What year?: how many years off a dialled year was.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 year off} other{{n} years off}}'**
  String whatYearOff(int n);

  /// What year?: a button that moves the dial back, as a screen reader says it.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 year earlier} other{{n} years earlier}}'**
  String whatYearEarlier(int n);

  /// What year?: a button that moves the dial on, as a screen reader says it.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 year later} other{{n} years later}}'**
  String whatYearLater(int n);

  /// What year?: the dial of the years, as a screen reader names it.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get whatYearDial;

  /// Explore, the challenges: the name of the game of saying whether each moment from the cards happened before or after the one before it. Short: a tile's name.
  ///
  /// In en, this message translates to:
  /// **'Before or after?'**
  String get beforeAfterTitle;

  /// Before or after? (six moments, each against the one above it) on the whole screen, before the round, under its name: what it asks and what it measures, in two or three plain sentences, each ending with a full stop. Serious, no exclamation mark.
  ///
  /// In en, this message translates to:
  /// **'Six moments, one after another. Say whether each happened before or after the one above it. It measures your sense of sequence.'**
  String get beforeAfterRules;

  /// Before or after?: the button that says the moment happened before the one above it.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get beforeAfterBefore;

  /// Before or after?: the button that says the moment happened after the one above it.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get beforeAfterAfter;

  /// Before or after?, while playing: the question beside the picture, with the year of the moment above.
  ///
  /// In en, this message translates to:
  /// **'Before or after {year}?'**
  String beforeAfterAsk(String year);

  /// Before or after?, at the end, under a moment: the reader said it happened before the year of the one above it.
  ///
  /// In en, this message translates to:
  /// **'You said: before {year}'**
  String beforeAfterSaidBefore(String year);

  /// Before or after?, at the end, under a moment: the reader said it happened after the year of the one above it.
  ///
  /// In en, this message translates to:
  /// **'You said: after {year}'**
  String beforeAfterSaidAfter(String year);

  /// Before or after?, at the end, under the first moment: the one the chain began from, which was not asked.
  ///
  /// In en, this message translates to:
  /// **'Where the chain began'**
  String get beforeAfterStart;

  /// Before or after?, at the end: the line under the score when every call was right.
  ///
  /// In en, this message translates to:
  /// **'Not one out of place.'**
  String get beforeAfterPerfect;

  /// Which is bigger? on the whole screen, under its rules: how many pairs of figures today's round has.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 pair today} other{{n} pairs today}}'**
  String biggerPairsToday(int n);

  /// Explore, the challenges: in small capitals at the top of Sixty seconds (eight claims, true or false, in a minute)'s tile and over its name on its screen, the skill it trains. One or two words, a noun, like the name of a subject: short enough for half a phone's width.
  ///
  /// In en, this message translates to:
  /// **'Intuition'**
  String get sixtySkill;

  /// Explore, the challenges: in small capitals at the top of Spot the false one (four claims, one false)'s tile and over its name on its screen, the skill it trains. One or two words, a noun, like the name of a subject: short enough for half a phone's width.
  ///
  /// In en, this message translates to:
  /// **'Discernment'**
  String get spotSkill;

  /// Explore, the challenges: in small capitals at the top of True or false (the claims most people get wrong)'s tile and over its name on its screen, the skill it trains. One or two words, a noun, like the name of a subject: short enough for half a phone's width.
  ///
  /// In en, this message translates to:
  /// **'Judgement'**
  String get tfSkill;

  /// Explore, the challenges: in small capitals at the top of Which is bigger? (two figures compared)'s tile and over its name on its screen, the skill it trains. One or two words, a noun, like the name of a subject: short enough for half a phone's width.
  ///
  /// In en, this message translates to:
  /// **'Proportion'**
  String get biggerSkill;

  /// Explore, the challenges: in small capitals at the top of Closer, closer (a figure closed in on, more or less)'s tile and over its name on its screen, the skill it trains. One or two words, a noun, like the name of a subject: short enough for half a phone's width.
  ///
  /// In en, this message translates to:
  /// **'Estimation'**
  String get closerSkill;

  /// Explore, the challenges: in small capitals at the top of Orders of magnitude (the power of ten of a figure)'s tile and over its name on its screen, the skill it trains. One or two words, a noun, like the name of a subject: short enough for half a phone's width.
  ///
  /// In en, this message translates to:
  /// **'Scale'**
  String get magnitudeSkill;

  /// Explore, the challenges: in small capitals at the top of Bet a range (an interval sure to hold the answer)'s tile and over its name on its screen, the skill it trains. One or two words, a noun, like the name of a subject: short enough for half a phone's width.
  ///
  /// In en, this message translates to:
  /// **'Calibration'**
  String get rangeSkill;

  /// Explore, the challenges: in small capitals at the top of Place your bet (points staked on how sure)'s tile and over its name on its screen, the skill it trains. One or two words, a noun, like the name of a subject: short enough for half a phone's width.
  ///
  /// In en, this message translates to:
  /// **'Conviction'**
  String get stakeSkill;

  /// Explore, the challenges: in small capitals at the top of Your number (one figure, committed to)'s tile and over its name on its screen, the skill it trains. One or two words, a noun, like the name of a subject: short enough for half a phone's width.
  ///
  /// In en, this message translates to:
  /// **'Precision'**
  String get numberSkill;

  /// Explore, the challenges: in small capitals at the top of In order (four moments put in the order they happened)'s tile and over its name on its screen, the skill it trains. One or two words, a noun, like the name of a subject: short enough for half a phone's width.
  ///
  /// In en, this message translates to:
  /// **'Chronology'**
  String get inOrderSkill;

  /// Explore, the challenges: in small capitals at the top of What year? (the year of a moment, dialled in)'s tile and over its name on its screen, the skill it trains. One or two words, a noun, like the name of a subject: short enough for half a phone's width.
  ///
  /// In en, this message translates to:
  /// **'Dating'**
  String get whatYearSkill;

  /// Explore, the challenges: in small capitals at the top of Before or after? (each moment against the one before)'s tile and over its name on its screen, the skill it trains. One or two words, a noun, like the name of a subject: short enough for half a phone's width.
  ///
  /// In en, this message translates to:
  /// **'Sequence'**
  String get beforeAfterSkill;

  /// Explore, the challenges: on Sixty seconds's tile, under its name, what it asks, in one quiet line. A short sentence, no exclamation mark; it may take two lines on a small phone, never more.
  ///
  /// In en, this message translates to:
  /// **'Eight claims against the clock.'**
  String get sixtyAsks;

  /// Explore, the challenges: on Spot the false one's tile, under its name, what it asks, in one quiet line. A short sentence, no exclamation mark; it may take two lines on a small phone, never more.
  ///
  /// In en, this message translates to:
  /// **'Four claims, one of them false.'**
  String get spotAsks;

  /// Explore, the challenges: on True or false's tile, under its name, what it asks, in one quiet line. A short sentence, no exclamation mark; it may take two lines on a small phone, never more.
  ///
  /// In en, this message translates to:
  /// **'Claims most people get wrong.'**
  String get tfAsks;

  /// Explore, the challenges: on Which is bigger?'s tile, under its name, what it asks, in one quiet line. A short sentence, no exclamation mark; it may take two lines on a small phone, never more.
  ///
  /// In en, this message translates to:
  /// **'Two figures. Which is larger?'**
  String get biggerAsks;

  /// Explore, the challenges: on Closer, closer's tile, under its name, what it asks, in one quiet line. A short sentence, no exclamation mark; it may take two lines on a small phone, never more.
  ///
  /// In en, this message translates to:
  /// **'Close in on a figure, step by step.'**
  String get closerAsks;

  /// Explore, the challenges: on Orders of magnitude's tile, under its name, what it asks, in one quiet line. A short sentence, no exclamation mark; it may take two lines on a small phone, never more.
  ///
  /// In en, this message translates to:
  /// **'Find the right power of ten.'**
  String get magnitudeAsks;

  /// Explore, the challenges: on Bet a range's tile, under its name, what it asks, in one quiet line. A short sentence, no exclamation mark; it may take two lines on a small phone, never more.
  ///
  /// In en, this message translates to:
  /// **'A range just wide enough.'**
  String get rangeAsks;

  /// Explore, the challenges: on Place your bet's tile, under its name, what it asks, in one quiet line. A short sentence, no exclamation mark; it may take two lines on a small phone, never more.
  ///
  /// In en, this message translates to:
  /// **'Stake points on how sure you are.'**
  String get stakeAsks;

  /// Explore, the challenges: on Your number's tile, under its name, what it asks, in one quiet line. A short sentence, no exclamation mark; it may take two lines on a small phone, never more.
  ///
  /// In en, this message translates to:
  /// **'Commit to a single figure.'**
  String get numberAsks;

  /// Explore, the challenges: on In order's tile, under its name, what it asks, in one quiet line. A short sentence, no exclamation mark; it may take two lines on a small phone, never more.
  ///
  /// In en, this message translates to:
  /// **'Four moments, earliest first.'**
  String get inOrderAsks;

  /// Explore, the challenges: on What year?'s tile, under its name, what it asks, in one quiet line. A short sentence, no exclamation mark; it may take two lines on a small phone, never more.
  ///
  /// In en, this message translates to:
  /// **'Place a moment in its year.'**
  String get whatYearAsks;

  /// Explore, the challenges: on Before or after?'s tile, under its name, what it asks, in one quiet line. A short sentence, no exclamation mark; it may take two lines on a small phone, never more.
  ///
  /// In en, this message translates to:
  /// **'Each moment against the last.'**
  String get beforeAfterAsks;

  /// A challenge: the name of the reader's own best score, on its tile, before it and in its report beside the figure ('Best 6/8'). One short word.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get challengeBest;

  /// A challenge's tile: the name of today's score, beside it ('Today 3/4'), once today's round is over. One short word.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get challengeToday;

  /// A challenge's report: the name of the share of answers given that were right, beside it as a percentage. Not the same word as numberSkill.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get challengeAccuracy;

  /// A challenge's report: the name of how long the round took, beside it in seconds.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get challengeTime;

  /// A challenge's report: a number of seconds, short, in tabular figures ('41 s').
  ///
  /// In en, this message translates to:
  /// **'{s} s'**
  String challengeSeconds(int s);

  /// A challenge's report: under the score, when the round beat the reader's best. Said plainly, as words, without an exclamation mark.
  ///
  /// In en, this message translates to:
  /// **'Personal best'**
  String get challengePersonalBest;

  /// A challenge's report, the measured line reading the score: it is above what guessing alone gets, on average {n} right of {of}. Calm and factual, no exclamation mark.
  ///
  /// In en, this message translates to:
  /// **'Above chance: guessing alone averages {n} of {of}.'**
  String challengeAboveChance(int n, int of);

  /// A challenge's report, the measured line reading the score: it is level with what guessing alone gets, on average {n} right of {of}. Calm and factual, no exclamation mark.
  ///
  /// In en, this message translates to:
  /// **'Level with chance: guessing alone averages {n} of {of}.'**
  String challengeAtChance(int n, int of);

  /// A challenge's report, the measured line reading the score: it is below what guessing alone gets, on average {n} right of {of}. Calm and factual, no exclamation mark.
  ///
  /// In en, this message translates to:
  /// **'Below chance: guessing alone averages {n} of {of}.'**
  String challengeBelowChance(int n, int of);

  /// Sixty seconds' report, the line reading the score when the minute ran out before every claim was answered: how many were left. Calm, no exclamation mark.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{The time ran out with one claim unanswered.} other{The time ran out with {n} claims unanswered.}}'**
  String sixtyUnanswered(int n);

  /// A challenge's report, at its foot: the button that takes another round of the same challenge today. Not 'Play': a serious tool's words.
  ///
  /// In en, this message translates to:
  /// **'Another round'**
  String get challengeAgain;

  /// Spot the false one (four claims, one false) on the whole screen, before the round, under its name: what it asks and what it measures, in two or three plain sentences, each ending with a full stop. Serious, no exclamation mark.
  ///
  /// In en, this message translates to:
  /// **'Four claims: three are true and one is false. Find the false one. It measures how well you tell a sound claim from one that only sounds right.'**
  String get spotRules;

  /// Spot the false one on the whole screen, over the four claims: what to do. One short sentence, with a full stop.
  ///
  /// In en, this message translates to:
  /// **'Tap the claim you think is false.'**
  String get spotAsk;

  /// Which is bigger? (two hidden figures, each the answer to a card) on the whole screen, before the round, under its name: what it asks and what it measures, in two or three plain sentences, each ending with a full stop. Serious, no exclamation mark.
  ///
  /// In en, this message translates to:
  /// **'Two figures, each the answer to a card\'s question. Tap the one you think is bigger. It measures your sense of proportion.'**
  String get biggerRules;

  /// Which is bigger? on the whole screen, over the two cards before one is picked: what to do. One short sentence, with a full stop.
  ///
  /// In en, this message translates to:
  /// **'Tap the card whose answer is bigger.'**
  String get biggerAsk;

  /// Which is bigger?, once a card is picked, over the two cards: the pick was right; the bigger figure and the smaller, as figures ('95%', '85%').
  ///
  /// In en, this message translates to:
  /// **'Right: {big} is bigger than {small}.'**
  String biggerRight(String big, String small);

  /// Which is bigger?, once a card is picked, over the two cards: the pick was wrong; the bigger figure and the smaller, as figures ('95%', '85%').
  ///
  /// In en, this message translates to:
  /// **'Wrong: {big} is bigger than {small}.'**
  String biggerWrong(String big, String small);

  /// Closer, closer (a share closed in on, more or less, step by step) on the whole screen, before the round, under its name: what it asks and what it measures, in two or three plain sentences, each ending with a full stop. Serious, no exclamation mark.
  ///
  /// In en, this message translates to:
  /// **'Close in on a share step by step: each time, say whether it is more or less than the middle of what is left. It measures estimation.'**
  String get closerRules;

  /// Closer, closer on the whole screen, on the card once its steps are taken: what the share is, and how many of the steps taken were said right.
  ///
  /// In en, this message translates to:
  /// **'It is {said}: you were right on {right} of {steps} steps.'**
  String closerDoneSteps(String said, int right, int steps);

  /// Closer, closer on the whole screen, on the card once its steps are taken: what the share is (exactly the line of the last step, which ends the game), and how many of the steps taken were said right.
  ///
  /// In en, this message translates to:
  /// **'It is exactly {said}: you were right on {right} of {steps} steps.'**
  String closerExactSteps(String said, int right, int steps);

  /// Closer, closer's report, and a card's line in it: how many of the steps taken were said right, of how many.
  ///
  /// In en, this message translates to:
  /// **'You were right on {right} of {steps} steps.'**
  String closerStepsRight(int right, int steps);

  /// Orders of magnitude (the power of ten nearest a figure) on the whole screen, before the round, under its name: what it asks and what it measures, in two or three plain sentences, each ending with a full stop. Serious, no exclamation mark.
  ///
  /// In en, this message translates to:
  /// **'Ten, a thousand or a million? Pick the power of ten nearest the answer. It measures your sense of scale, which matters more than the exact digits.'**
  String get magnitudeRules;

  /// Bet a range (a guess, and a range around it that pays more the narrower it is) on the whole screen, before the round, under its name: what it asks and what it measures, in two or three plain sentences, each ending with a full stop. Serious, no exclamation mark.
  ///
  /// In en, this message translates to:
  /// **'Set your guess, then a range around it: the narrower the range, the more it pays if the answer falls inside. It measures calibration: knowing how much you know.'**
  String get rangeRules;

  /// Bet a range on the whole screen: one of the widths to pick, as a button: how far either side of the guess, in percentage points, and the points it pays if the answer falls inside. Short: three sit side by side.
  ///
  /// In en, this message translates to:
  /// **'±{w} · pays {pts}'**
  String rangeOption(int w, int pts);

  /// Bet a range, on the card once the bet is laid: the answer ('42%'), and that it fell inside the range bet on, and the points it paid.
  ///
  /// In en, this message translates to:
  /// **'{pts, plural, =1{It is {said}: inside your range, +1 point.} other{It is {said}: inside your range, +{pts} points.}}'**
  String rangeIn(String said, int pts);

  /// Bet a range, on the card once the bet is laid: the answer ('42%'), and that it fell outside the range bet on.
  ///
  /// In en, this message translates to:
  /// **'It is {said}: outside your range.'**
  String rangeOut(String said);

  /// Place your bet (an answer picked, and points staked on it from the day's) on the whole screen, before the round, under its name: what it asks and what it measures, in two or three plain sentences, each ending with a full stop. Serious, no exclamation mark.
  ///
  /// In en, this message translates to:
  /// **'Pick an answer and stake points on it, from {points} a day: right, your stake is doubled; wrong, it is lost. It measures conviction: backing what you know, and only that.'**
  String stakeRules(int points);

  /// Place your bet, on the card once the bet is laid: the answer picked was right, and the points won (the stake).
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Right: you win 1 point.} other{Right: you win {n} points.}}'**
  String stakeWon(int n);

  /// Place your bet, on the card once the bet is laid: the answer picked was wrong, and the points lost (the stake).
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Wrong: you lose 1 point.} other{Wrong: you lose {n} points.}}'**
  String stakeLost(int n);

  /// Your number (one figure, set with steppers and locked in) on the whole screen, before the round, under its name: what it asks and what it measures, in two or three plain sentences, each ending with a full stop. Serious, no exclamation mark.
  ///
  /// In en, this message translates to:
  /// **'Set a single figure with the steppers and lock it in. It measures precision: how near you can get when you have to commit to one number.'**
  String get numberRules;

  /// True or false on the whole screen, on the card once a claim is answered: the answer was right, and what the claim is ('true' or 'false': side is the word 'true' or anything else).
  ///
  /// In en, this message translates to:
  /// **'{side, select, true{Right: it is true.} other{Right: it is false.}}'**
  String tfRightIs(String side);

  /// True or false on the whole screen, on the card once a claim is answered: the answer was wrong, and what the claim is ('true' or 'false': side is the word 'true' or anything else).
  ///
  /// In en, this message translates to:
  /// **'{side, select, true{Wrong: it is true.} other{Wrong: it is false.}}'**
  String tfWrongIs(String side);

  /// In order, once the order is checked, over the moments: how many stand in their right place, of how many.
  ///
  /// In en, this message translates to:
  /// **'{n} of {of} in the right place.'**
  String inOrderTold(int n, int of);

  /// What year?, while a moment is played: the name over the year the reader has dialled, in small capitals. Two or three words.
  ///
  /// In en, this message translates to:
  /// **'Your year'**
  String get whatYearYours;

  /// What year?, once a moment is told: the year dialled was the year it happened. Calm, no exclamation mark.
  ///
  /// In en, this message translates to:
  /// **'The exact year'**
  String get whatYearExactly;

  /// Before or after?, once a moment is said, over the two moments: the call was right; the year of the moment asked about, and whether it came before or after the year of the one above it (side is 'before' or anything else, for after).
  ///
  /// In en, this message translates to:
  /// **'{side, select, before{Right: it was {year}, before {above}.} other{Right: it was {year}, after {above}.}}'**
  String beforeAfterRight(String side, String year, String above);

  /// Before or after?, once a moment is said, over the two moments: the call was wrong; the year of the moment asked about, and whether it came before or after the year of the one above it (side is 'before' or anything else, for after).
  ///
  /// In en, this message translates to:
  /// **'{side, select, before{Wrong: it was {year}, before {above}.} other{Wrong: it was {year}, after {above}.}}'**
  String beforeAfterWrong(String side, String year, String above);

  /// A challenge, once a round is told: the name over the right answer ('2012', '3.6'), in small capitals. One or two words.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get challengeAnswer;

  /// A challenge, once a round is told: the name over what the reader answered ('1925', '4.4'), in small capitals. One or two words.
  ///
  /// In en, this message translates to:
  /// **'You said'**
  String get challengeYouSaid;

  /// A challenge, once a round is told: the name over the points a moment scored ('7'), in small capitals. One or two words.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get challengePoints;

  /// A challenge's report, among its figures: the name of the points the round won or lost, beside them ('+40 points').
  ///
  /// In en, this message translates to:
  /// **'This round'**
  String get challengeThisRound;

  /// Place your bet's report, among its figures: the name of the points left to stake today, beside them ('80 points').
  ///
  /// In en, this message translates to:
  /// **'Left today'**
  String get challengeLeftToday;

  /// Explore, the subjects with their levels: one subject's ring, said to a screen reader. The level is 1 to 10.
  ///
  /// In en, this message translates to:
  /// **'{subject}, level {n}'**
  String exploreSubjectLevel(String subject, int n);

  /// Explore, cards like the ones the reader saved: the reason over the row, with the start of the saved card's question.
  ///
  /// In en, this message translates to:
  /// **'Because you saved “{question}”'**
  String exploreBecauseSaved(String question);

  /// Today, over the five once read, and Explore's panel of the day: opens today's cards again, full size, the way they first came.
  ///
  /// In en, this message translates to:
  /// **'See again'**
  String get todaySeeAgain;

  /// Said to a screen reader on the See again button: what it opens.
  ///
  /// In en, this message translates to:
  /// **'Today\'s cards again, full size, from the first'**
  String get todaySeeAgainHint;

  /// Explore, near the top once the day's five are read: a small row that opens the reader's own five cards of today again, full size. It names the reader's own cards, so it is never taken for the day's challenge that is the same for everyone ("Today's five").
  ///
  /// In en, this message translates to:
  /// **'Your five from today'**
  String get yourFiveFromToday;

  /// The screen that rises once, right after the day's five are read, with the day's picture and the way to send it (tried from the developer tools): its headline. Short, plain, never a cheer.
  ///
  /// In en, this message translates to:
  /// **'Day complete.'**
  String get dayMomentTitle;

  /// The screen that rises once the day's five are read: the quiet way past it, under the button that sends the day. Nothing is asked again that day.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get dayMomentLater;

  /// Today, once the five are read (tried from the developer tools): the card after the five on the shelf, which shows the day's picture and sends it. Its name, over the picture, and what a screen reader says for its dot.
  ///
  /// In en, this message translates to:
  /// **'Your day'**
  String get yourDayCard;

  /// The screen under the topics editor, and the row that opens it: how much of each subject, and which parts of each.
  ///
  /// In en, this message translates to:
  /// **'Tune your mix'**
  String get tuneTitle;

  /// The topics editor, under the title of the row that opens the fine-tuning.
  ///
  /// In en, this message translates to:
  /// **'How much of each subject, and which parts of it'**
  String get tuneEntryLine;

  /// The fine-tuning screen, under its title, once the reader has liked or thrown away cards: the bars already show what the app learned.
  ///
  /// In en, this message translates to:
  /// **'Already moved by the cards you liked and threw away. Slide to change it.'**
  String get tuneLearned;

  /// The fine-tuning screen, under its title, before the reader has liked or thrown away anything.
  ///
  /// In en, this message translates to:
  /// **'Slide a subject to see more or less of it.'**
  String get tuneFresh;

  /// The fine-tuning screen: the heading over the subjects' bars.
  ///
  /// In en, this message translates to:
  /// **'How much of each'**
  String get tuneHowMuch;

  /// The fine-tuning screen, under the heading of the parts of each subject, once the app has learned which the reader likes.
  ///
  /// In en, this message translates to:
  /// **'The parts you liked most come first. Tap one to skip it, hold it to see inside.'**
  String get tuneInsideLine;

  /// The fine-tuning screen: the button that keeps the bars and the parts as they are now.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get tuneSave;

  /// The fine-tuning screen, said once beside the first genre of the first subject while the app presses it by itself and its smaller topics unfold under it: what holding a genre does. One short line.
  ///
  /// In en, this message translates to:
  /// **'Hold a genre to open the smaller topics inside'**
  String get tuneHoldHint;

  /// The sheet that sends the day as a picture: its title.
  ///
  /// In en, this message translates to:
  /// **'Share your day'**
  String get shareDayTitle;

  /// The picture of the day sent to a friend: its headline when none of the five asked anything to be got right.
  ///
  /// In en, this message translates to:
  /// **'Five cards, read'**
  String get shareDayRead;

  /// The picture of the day sent to a friend: the line at its foot, before the address.
  ///
  /// In en, this message translates to:
  /// **'Five cards a day. Your turn.'**
  String get shareDayTurn;

  /// The picture of the day sent to a friend: how sure the reader was of today's answers, on average.
  ///
  /// In en, this message translates to:
  /// **'{n}% sure'**
  String shareDaySure(int n);

  /// The picture of the day sent to a friend: its headline, over the five cards' questions.
  ///
  /// In en, this message translates to:
  /// **'Today\'s five'**
  String get shareDayHeadline;

  /// The sheet that sends the day as a picture: the shape with one card large, its drawing beside its question, over the other four in a list. Four by five, like a magazine's cover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get shareFormatCover;

  /// The sheet that sends the day as a picture: the shape with the five cards alike in a list, each its drawing and its question. Four by five.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get shareFormatList;

  /// The sheet that sends the day as a picture: the tall shape for a story, nine by sixteen, with one card large over the other four.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get shareFormatStory;

  /// Under a card just answered right: how many of all the readers who answered it got it right too, counted anonymously.
  ///
  /// In en, this message translates to:
  /// **'{n}% of readers got it right'**
  String crowdGotRight(int n);

  /// Under a card just answered wrong: how many of all the readers who answered it got it wrong too, counted anonymously. Said kindly: the reader is not alone.
  ///
  /// In en, this message translates to:
  /// **'{n}% of readers got it wrong too'**
  String crowdGotWrong(int n);

  /// The share sheet of a card: the button that sends the card itself to a friend, to play in their browser, with or without the app.
  ///
  /// In en, this message translates to:
  /// **'Challenge a friend'**
  String get challengeFriend;

  /// The words sent with a card to a friend, before its question and the link to play it.
  ///
  /// In en, this message translates to:
  /// **'Can you get this one?'**
  String get challengeLine;

  /// On a path's tile in Explore, on the free plan: how many of its ten cards can be read without Astute+. Short, a chip beside the lock.
  ///
  /// In en, this message translates to:
  /// **'{n} free'**
  String pathFree(int n);

  /// The card after a path's free cards, on the free plan: how many of the path's cards are left, read with Astute+.
  ///
  /// In en, this message translates to:
  /// **'{n} more in this course.'**
  String pathMoreTitle(int n);

  /// Under pathMoreTitle: what Astute+ gives of the paths.
  ///
  /// In en, this message translates to:
  /// **'Every course whole, from the easiest card to the hardest, and a new row of them every week.'**
  String get pathMoreLine;

  /// The button on the card after a path's free cards: opens the plans, then the rest of the path.
  ///
  /// In en, this message translates to:
  /// **'Read the whole course'**
  String get pathMoreGo;

  /// The paywall's headline when it is opened from a path: every path, all ten cards.
  ///
  /// In en, this message translates to:
  /// **'Every course, whole.'**
  String get paywallPathsTitle;

  /// The words of paywallPathsTitle painted in the lights: must be its exact ending, as written there.
  ///
  /// In en, this message translates to:
  /// **'whole.'**
  String get paywallPathsMark;

  /// Under paywallPathsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your first course is free, all of it. With Astute+, every one.'**
  String get paywallPathsLine;

  /// The sheet that shows how to put Astute's widget on the home screen, once, after the second finished day: its headline.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow\'s first card, on your Home Screen.'**
  String get widgetAskTitle;

  /// Under widgetAskTitle: what the widget gives.
  ///
  /// In en, this message translates to:
  /// **'A new card every morning without opening the app, and your streak beside it.'**
  String get widgetAskLine;

  /// The first step, on both phones: start editing the home screen.
  ///
  /// In en, this message translates to:
  /// **'Touch and hold an empty spot on your Home Screen.'**
  String get widgetAskStepHold;

  /// The second step on an iPhone, with the system's own button names: Edit, then Add Widget.
  ///
  /// In en, this message translates to:
  /// **'Tap Edit, then Add Widget.'**
  String get widgetAskStepAppleAdd;

  /// The third step on an iPhone.
  ///
  /// In en, this message translates to:
  /// **'Find Astute, choose a size and tap Add Widget.'**
  String get widgetAskStepApplePick;

  /// The second step on Android: the launcher's widgets list.
  ///
  /// In en, this message translates to:
  /// **'Tap Widgets.'**
  String get widgetAskStepAndroidAdd;

  /// The third step on Android.
  ///
  /// In en, this message translates to:
  /// **'Find Astute, then hold a widget and drag it into place.'**
  String get widgetAskStepAndroidPick;

  /// Under the steps on an iPhone: the Lock Screen widgets.
  ///
  /// In en, this message translates to:
  /// **'On the Lock Screen too: touch and hold it, then tap Customize.'**
  String get widgetAskLockScreen;

  /// The sheet's button on an Android phone whose launcher can put the widget down itself.
  ///
  /// In en, this message translates to:
  /// **'Add to Home Screen'**
  String get widgetAskPin;

  /// The sheet's button where the reader places the widget themselves: closes it.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get widgetAskGotIt;

  /// The sheet's quiet button: not now.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get widgetAskNotNow;

  /// Over the question of the next card of a path, on the card after its free ones: which card of the path it is. Short, set in capitals.
  ///
  /// In en, this message translates to:
  /// **'Card {n} of {total}'**
  String pathCardOf(int n, int total);

  /// Under a card read from Explore that belongs to a path, after the path's name and where the card sits in it ("Physics · 4/10"): the way on to the path's next card. Short.
  ///
  /// In en, this message translates to:
  /// **'Next in the course'**
  String get pathDoorNext;

  /// A card's share sheet: the main button. Sends its question and the link to its page, where a friend answers it before seeing the answer.
  ///
  /// In en, this message translates to:
  /// **'Send the card'**
  String get shareSendCard;

  /// A card's share sheet: shares the card as a picture, for a story or a feed.
  ///
  /// In en, this message translates to:
  /// **'As an image'**
  String get shareAsImage;

  /// A card's share sheet: copies the link to the card's page.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get shareCopyLink;

  /// Share sheet: the round target that opens the phone's text messages app with the message typed.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get shareTargetMessages;

  /// Share sheet: Copy link, for a moment after the link was copied. Short: under a round button.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get shareCopied;

  /// Under a card's share buttons: what the friend gets. The answer is never in the message.
  ///
  /// In en, this message translates to:
  /// **'Your friend sees the question first. The answer is one tap away, on the card\'s page.'**
  String get shareAnswerNote;

  /// The first line of a debate card sent to a friend, before its question and the link.
  ///
  /// In en, this message translates to:
  /// **'Which side are you on?'**
  String get shareWhichSide;

  /// Under a drawn card opened again from the archive, saved or liked: the reader got it right when it was dealt.
  ///
  /// In en, this message translates to:
  /// **'You got it right the first time.'**
  String get rereadRight;

  /// Under a drawn card opened again from the archive, saved or liked: the reader missed it when it was dealt.
  ///
  /// In en, this message translates to:
  /// **'You missed it the first time.'**
  String get rereadWrong;

  /// The first line of the day's challenge sent to a friend, before its question and the link: how far off the reader was, never the answer. Points are percentage points.
  ///
  /// In en, this message translates to:
  /// **'The bet of the day on Astute: I was {off, plural, =0{spot on} =1{1 point off} other{{off} points off}}. Can you do better?'**
  String betsDayShareLine(int off);

  /// On a drawn card opened from saved, liked or the archive: opens the card itself at full size, its drawing live, to play again.
  ///
  /// In en, this message translates to:
  /// **'Play the card'**
  String get playTheCard;

  /// On a card in words opened from saved, liked or the archive: opens the card itself at full size, to turn over again.
  ///
  /// In en, this message translates to:
  /// **'Open the card'**
  String get openTheCard;

  /// A perk on the paywall: Astute+ opens every ten-card path whole (the free plan opens the first two cards of each).
  ///
  /// In en, this message translates to:
  /// **'Every course, whole'**
  String get perkPathsTitle;

  /// Under the paths perk on the paywall: what a path is.
  ///
  /// In en, this message translates to:
  /// **'Your first course is free, all of it. With Astute+, every one.'**
  String get perkPathsLine;

  /// Your journey: the label over the subject the reader gets right most often (of those with six answers or more).
  ///
  /// In en, this message translates to:
  /// **'Strongest'**
  String get journeyStrongest;

  /// Your journey: the label over the subject the reader gets wrong most often.
  ///
  /// In en, this message translates to:
  /// **'Most missed'**
  String get journeyMostMissed;

  /// Your journey: how often the reader is right in that subject; pct is a percentage already formatted, e.g. 82%.
  ///
  /// In en, this message translates to:
  /// **'{pct} right'**
  String journeyRightShare(String pct);

  /// Your journey: the label over how many cards changed the reader's mind, in the reader's own word on cards that ask what they did for them.
  ///
  /// In en, this message translates to:
  /// **'Changed your mind'**
  String get journeyChangedMind;

  /// Your journey: the label over how many cards taught the reader something new, in their own word.
  ///
  /// In en, this message translates to:
  /// **'New to you'**
  String get journeyNewToYou;

  /// Your journey: under the count of cards that changed the reader's mind, out of how many cards that asked they answered.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{of 1 card that asked} other{of {n} cards that asked}}'**
  String journeyReactedOf(int n);

  /// Your journey: under the count of cards new to the reader, how many they said they knew already.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 you knew already} other{{n} you knew already}}'**
  String journeyKnewAlready(int n);

  /// Your journey as a story (the version on trial under the tiles): storyLabTitle
  ///
  /// In en, this message translates to:
  /// **'Your journey, as a story'**
  String get storyLabTitle;

  /// Your journey as a story (the version on trial under the tiles): storyLabNote
  ///
  /// In en, this message translates to:
  /// **'New version · on trial, TestFlight only'**
  String get storyLabNote;

  /// Your journey as a story (the version on trial under the tiles): storyChapterWeek
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get storyChapterWeek;

  /// Your journey as a story (the version on trial under the tiles): storyChapterWhere
  ///
  /// In en, this message translates to:
  /// **'Where you are'**
  String get storyChapterWhere;

  /// Your journey as a story (the version on trial under the tiles): storyChapterReason
  ///
  /// In en, this message translates to:
  /// **'How you reason'**
  String get storyChapterReason;

  /// Your journey as a story (the version on trial under the tiles): storyChapterPractice
  ///
  /// In en, this message translates to:
  /// **'Practise'**
  String get storyChapterPractice;

  /// Your journey as a story (the version on trial under the tiles): storyChapterStory
  ///
  /// In en, this message translates to:
  /// **'Your story'**
  String get storyChapterStory;

  /// A chapter of Your journey, in small capitals: the subjects, places, times, topics and words the reader has met.
  ///
  /// In en, this message translates to:
  /// **'What you know'**
  String get journeyChapterKnow;

  /// A chapter of Your journey, in small capitals: days in a row, reading time, the calendar of days read and how hard the cards are.
  ///
  /// In en, this message translates to:
  /// **'Your habits'**
  String get journeyChapterHabits;

  /// A chapter of Your journey, in small capitals, on Astute+ with the answers by Claude: the coach's note on the week.
  ///
  /// In en, this message translates to:
  /// **'A note on you'**
  String get journeyChapterCoach;

  /// Your journey, the coach's chapter: what the note is, before it is asked for, and behind the lock on the free plan.
  ///
  /// In en, this message translates to:
  /// **'How you reason this week, written by AI when you ask: what went well, the trap to watch, what to try next.'**
  String get coachTeaser;

  /// Your journey, the coach's chapter: the button that asks for this week's note.
  ///
  /// In en, this message translates to:
  /// **'Read this week\'s note'**
  String get coachRead;

  /// Your journey as a story (the version on trial under the tiles): storyHeadlineSure
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{In the answers you gave with confidence, you were right 1 time in 10.} other{In the answers you gave with confidence, you were right {n} times in 10.}}'**
  String storyHeadlineSure(int n);

  /// Your journey as a story (the version on trial under the tiles): storyBetter
  ///
  /// In en, this message translates to:
  /// **'Better than last week.'**
  String get storyBetter;

  /// Your journey as a story (the version on trial under the tiles): storyWorse
  ///
  /// In en, this message translates to:
  /// **'A little less than last week.'**
  String get storyWorse;

  /// Your journey as a story (the version on trial under the tiles): storyHeadlineStreak
  ///
  /// In en, this message translates to:
  /// **'{n} days in a row. Keep the thread.'**
  String storyHeadlineStreak(int n);

  /// Your journey as a story (the version on trial under the tiles): storyHeadlineStrong
  ///
  /// In en, this message translates to:
  /// **'In {subject} you are right {pct} of the time.'**
  String storyHeadlineStrong(String subject, String pct);

  /// Your journey as a story (the version on trial under the tiles): storyHeadlineRead
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Your first card is waiting.} =1{One card read. The journey starts here.} other{{n} cards read. The journey starts here.}}'**
  String storyHeadlineRead(int n);

  /// Your journey, This week: the headline past the reader's first day, when the week is told in cards read: every card read so far, then those first read this week (Monday on).
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One card read} other{{n} cards read}}, {week, plural, =0{none yet this week.} =1{one this week.} other{{week} this week.}}'**
  String storyHeadlineReadWeek(int n, int week);

  /// Your journey, This week: the headline past the reader's first day, when every card they have read was read this week (Monday on).
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One card read so far.} other{{n} cards read, all this week.}}'**
  String storyHeadlineReadAllWeek(int n);

  /// Your journey as a story (the version on trial under the tiles): storySaidRight
  ///
  /// In en, this message translates to:
  /// **'Your confidence: {sure}. You are right {right} of the time.'**
  String storySaidRight(String sure, String right);

  /// Your journey as a story (the version on trial under the tiles): storySaidRightToGo
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One more answer saying how sure, and this gets measured.} other{{n} more answers saying how sure, and this gets measured.}}'**
  String storySaidRightToGo(int n);

  /// Your journey as a story (the version on trial under the tiles): storyOverconfident
  ///
  /// In en, this message translates to:
  /// **'Where you trust yourself too much: {subject}, by {points} points.'**
  String storyOverconfident(String subject, int points);

  /// Your journey as a story (the version on trial under the tiles): storyUnlock
  ///
  /// In en, this message translates to:
  /// **'See it with Astute+'**
  String get storyUnlock;

  /// Your journey as a story (the version on trial under the tiles): storyPracticeMisses
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{The one you got wrong with confidence} other{The {n} you got wrong with confidence}}'**
  String storyPracticeMisses(int n);

  /// Your journey as a story (the version on trial under the tiles): storyPracticeChanged
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{The card that changed your mind} other{The {n} that changed your mind}}'**
  String storyPracticeChanged(int n);

  /// Your journey as a story (the version on trial under the tiles): storyPracticeBlind
  ///
  /// In en, this message translates to:
  /// **'5 new cards in {subject}'**
  String storyPracticeBlind(String subject);

  /// Your journey as a story (the version on trial under the tiles): storyPracticeNone
  ///
  /// In en, this message translates to:
  /// **'Nothing to practise yet: answer a few cards and it comes.'**
  String get storyPracticeNone;

  /// Your journey as a story (the version on trial under the tiles): storyFirstCard
  ///
  /// In en, this message translates to:
  /// **'First card'**
  String get storyFirstCard;

  /// Your journey as a story (the version on trial under the tiles): storyReached
  ///
  /// In en, this message translates to:
  /// **'Reached {level}'**
  String storyReached(String level);

  /// Your journey as a story (the version on trial under the tiles): storyBestStreak
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Best run: 1 day} other{Best run: {n} days}}'**
  String storyBestStreak(int n);

  /// Your journey as a story (the version on trial under the tiles): storyCardsRead
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 card read} other{{n} cards read}}'**
  String storyCardsRead(int n);

  /// Your journey as a story (the version on trial under the tiles): storyToday
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get storyToday;

  /// Your journey as a story (the version on trial under the tiles): storySeePath
  ///
  /// In en, this message translates to:
  /// **'See the path'**
  String get storySeePath;

  /// Explore, after a pull at the top: how many of the first cards the feed now lays were not on screen before.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 new card at the top} other{{n} new cards at the top}}'**
  String exploreFreshCards(int n);

  /// Explore, after a pull at the top, when nothing at the top of the feed is new to the reader.
  ///
  /// In en, this message translates to:
  /// **'You\'re up to date: nothing new for now.'**
  String get exploreUpToDate;

  /// Go deeper, the sheet a tap on a card's source opens: deeperTitle
  ///
  /// In en, this message translates to:
  /// **'Go deeper'**
  String get deeperTitle;

  /// Go deeper, the sheet a tap on a card's source opens: deeperSimple
  ///
  /// In en, this message translates to:
  /// **'Explain it simply'**
  String get deeperSimple;

  /// Go deeper, the sheet a tap on a card's source opens: deeperWhy
  ///
  /// In en, this message translates to:
  /// **'Why it matters'**
  String get deeperWhy;

  /// Go deeper, the sheet a tap on a card's source opens: deeperSides
  ///
  /// In en, this message translates to:
  /// **'Both sides'**
  String get deeperSides;

  /// Go deeper, the sheet a tap on a card's source opens: deeperExample
  ///
  /// In en, this message translates to:
  /// **'An example from everyday life'**
  String get deeperExample;

  /// Go deeper, Astute+: the part, and its button, that asks for a new multiple-choice question on the card's idea, set in a case the card does not mention.
  ///
  /// In en, this message translates to:
  /// **'Test me on a new case'**
  String get deeperQuiz;

  /// Go deeper: said above the explanation when the reader picked the right option of the new question.
  ///
  /// In en, this message translates to:
  /// **'Right.'**
  String get deeperQuizRight;

  /// Go deeper: said above the explanation when the reader picked a wrong option of the new question.
  ///
  /// In en, this message translates to:
  /// **'Not quite.'**
  String get deeperQuizWrong;

  /// Explore, on the Maths page: the button on the problem of the day that opens it to answer.
  ///
  /// In en, this message translates to:
  /// **'Solve it'**
  String get mathsDailySolve;

  /// Explore, the problem of the day: said once the reader answered today's problem right, and in the result they can send.
  ///
  /// In en, this message translates to:
  /// **'Solved'**
  String get mathsDailySolved;

  /// Explore, the problem of the day: said once the reader answered today's problem wrong, and in the result they can send.
  ///
  /// In en, this message translates to:
  /// **'Not this time'**
  String get mathsDailyMissed;

  /// Explore, the problem of the day: under the result, that another problem comes tomorrow.
  ///
  /// In en, this message translates to:
  /// **'A new one tomorrow'**
  String get mathsDailyTomorrow;

  /// Explore, the problem of the day, once answered: on Astute+ with the answers by Claude, opens Go deeper to ask for a new problem on the same idea.
  ///
  /// In en, this message translates to:
  /// **'Another like this'**
  String get mathsDailyAnother;

  /// Explore, the reader's goal: the name of its shelf, with the goal the reader picked.
  ///
  /// In en, this message translates to:
  /// **'Useful for: {goal}'**
  String goalShelf(String goal);

  /// A goal the reader can pick on Explore: making better decisions.
  ///
  /// In en, this message translates to:
  /// **'Everyday decisions'**
  String get goalDecide;

  /// A goal the reader can pick on Explore: being better at talking with and understanding people.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get goalPeople;

  /// A goal the reader can pick on Explore: entrepreneurship, starting and running a business.
  ///
  /// In en, this message translates to:
  /// **'Work and business'**
  String get goalBusiness;

  /// A goal the reader can pick on Explore: handling money well.
  ///
  /// In en, this message translates to:
  /// **'Money and shopping'**
  String get goalMoney;

  /// A goal the reader can pick on Explore: health, body and food.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get goalHealth;

  /// The goal screen: under a goal's name, what it trains, in a line.
  ///
  /// In en, this message translates to:
  /// **'Choices, risks and odds, without the hunch.'**
  String get goalDecideLine;

  /// The goal screen: an area, the news, headlines and posts.
  ///
  /// In en, this message translates to:
  /// **'News and social media'**
  String get goalNews;

  /// The goal screen: under an area's name, what it trains, in a line.
  ///
  /// In en, this message translates to:
  /// **'Headlines, statistics and posts: what holds up.'**
  String get goalNewsLine;

  /// The goal screen: under a goal's name, what it trains, in a line.
  ///
  /// In en, this message translates to:
  /// **'Who is trying to convince you, and how to be understood.'**
  String get goalPeopleLine;

  /// The goal screen: under a goal's name, what it trains, in a line.
  ///
  /// In en, this message translates to:
  /// **'Negotiations, incentives and the numbers behind an idea.'**
  String get goalBusinessLine;

  /// The goal screen: under a goal's name, what it trains, in a line.
  ///
  /// In en, this message translates to:
  /// **'Prices, offers, interest: the traps in a deal.'**
  String get goalMoneyLine;

  /// The goal screen: under a goal's name, what it trains, in a line.
  ///
  /// In en, this message translates to:
  /// **'Diets, cures and studies: what the evidence says.'**
  String get goalHealthLine;

  /// Explore, the problem of the day: how many days in a row the reader has answered it, with a flame before it.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day in a row} other{{n} days in a row}}'**
  String mathsDailyStreak(int n);

  /// Go deeper, the sheet a tap on a card's source opens: deeperYourTake
  ///
  /// In en, this message translates to:
  /// **'Your take, looked at'**
  String get deeperYourTake;

  /// Go deeper, the sheet a tap on a card's source opens: deeperYourTakeHint
  ///
  /// In en, this message translates to:
  /// **'Write what you think about it…'**
  String get deeperYourTakeHint;

  /// Go deeper, the sheet a tap on a card's source opens: deeperAnalyse
  ///
  /// In en, this message translates to:
  /// **'Look at it'**
  String get deeperAnalyse;

  /// Go deeper, the sheet a tap on a card's source opens: deeperAsk
  ///
  /// In en, this message translates to:
  /// **'Ask about this card'**
  String get deeperAsk;

  /// Go deeper, the sheet a tap on a card's source opens: deeperAskHint
  ///
  /// In en, this message translates to:
  /// **'Your question…'**
  String get deeperAskHint;

  /// Go deeper, the sheet a tap on a card's source opens: deeperSend
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get deeperSend;

  /// Go deeper, the sheet a tap on a card's source opens: deeperSource
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get deeperSource;

  /// Go deeper, the sheet a tap on a card's source opens: deeperOpenSource
  ///
  /// In en, this message translates to:
  /// **'Open the original'**
  String get deeperOpenSource;

  /// Go deeper, the sheet a tap on a card's source opens: deeperAiNote
  ///
  /// In en, this message translates to:
  /// **'Answered by AI: it can be wrong.'**
  String get deeperAiNote;

  /// Go deeper, the sheet a tap on a card's source opens: deeperBusy
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get deeperBusy;

  /// Go deeper, the sheet a tap on a card's source opens: deeperTomorrow
  ///
  /// In en, this message translates to:
  /// **'That\'s enough for today: more tomorrow.'**
  String get deeperTomorrow;

  /// Go deeper, the sheet a tap on a card's source opens: deeperTryAgain
  ///
  /// In en, this message translates to:
  /// **'It didn\'t come through. Try again in a moment.'**
  String get deeperTryAgain;

  /// Go deeper and the coach's note: what is said when what the AI may spend this month is spent (the server's knob ai.monthCents, functions/src/knobs.ts), so nothing can be asked until the month turns; the day's spent says deeperPaused. Polite and calm; no blame, no retry button.
  ///
  /// In en, this message translates to:
  /// **'Not available right now. Please try again later.'**
  String get deeperUnavailable;

  /// Go deeper and the coach's note: what is said when what the AI may spend today, for every reader together, is spent (the server's knob ai.dayCents, functions/src/knobs.ts), so no answer can be asked until tomorrow. Not the reader's own doing: calm, no blame, no retry button.
  ///
  /// In en, this message translates to:
  /// **'The answers are paused for today. They\'re back tomorrow.'**
  String get deeperPaused;

  /// Explore's latest news: how many outlets report a story, over its headline and on its page (set in small capitals).
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 outlet} other{{n} outlets}}'**
  String newsOutlets(int n);

  /// Explore's latest news: how long ago a story's newest report came out, in hours, beside it (set in small capitals). 0 is under an hour.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Just now} =1{1h ago} other{{n}h ago}}'**
  String newsHoursAgo(int n);

  /// Explore's latest news: how long ago a story's newest report came out, in days, from one day on (set in small capitals).
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Yesterday} other{{n} days ago}}'**
  String newsDaysAgo(int n);

  /// Explore's latest news: where a story no subject fits is filed (politics, diplomacy, a conflict, a disaster), over its headline in small capitals, as a subject's name is.
  ///
  /// In en, this message translates to:
  /// **'World'**
  String get newsWorld;

  /// A story of Explore's latest news, on its page: the heading over the three or four points to know (set in small capitals).
  ///
  /// In en, this message translates to:
  /// **'Key points'**
  String get newsKeyPoints;

  /// A story of Explore's latest news, on its page: the heading over the question the story raises and its answer, the reasoning behind the news (set in small capitals).
  ///
  /// In en, this message translates to:
  /// **'Behind the news'**
  String get newsBehind;

  /// A news story's page, in small capitals: what the story means for the reader's own life (money, health, work, the everyday).
  ///
  /// In en, this message translates to:
  /// **'What it means for you'**
  String get newsMeansForYou;

  /// A news story's page, in small capitals: what the story means.
  ///
  /// In en, this message translates to:
  /// **'What it means'**
  String get newsMeans;

  /// A news story's page, in small capitals: a past case with the same mechanism, with its year.
  ///
  /// In en, this message translates to:
  /// **'It happened before'**
  String get newsHappenedBefore;

  /// A story of Explore's latest news, on its page: the heading over the list of reports it was made from, each opened in the browser (set in small capitals).
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get newsSources;

  /// A story of Explore's latest news, at the foot of its page: how it was made. Plain and quiet.
  ///
  /// In en, this message translates to:
  /// **'Written by Astute from these reports, and checked against them.'**
  String get newsMadeFrom;

  /// Explore's latest news, in the looks that lead with one story (a lead story, story cards): the heading, set in small capitals, over the one line that says what the story means for the reader, taken from the story's own step of what it means.
  ///
  /// In en, this message translates to:
  /// **'Why it matters'**
  String get newsWhyItMatters;

  /// Go deeper, the sheet a tap on a card's source opens: deeperDeclined
  ///
  /// In en, this message translates to:
  /// **'That\'s one it can\'t answer.'**
  String get deeperDeclined;

  /// Go deeper, the sheet a tap on a card's source opens: deeperPlusOnly
  ///
  /// In en, this message translates to:
  /// **'With Astute+'**
  String get deeperPlusOnly;

  /// Go deeper, Astute+: under the name of the part that asks Claude to explain the card simply, what it gives, before it is asked.
  ///
  /// In en, this message translates to:
  /// **'The card\'s idea, the way you\'d tell a curious ten-year-old.'**
  String get deeperSimpleLead;

  /// Go deeper, Astute+: under the name of the part that asks Claude for both sides of the card's question, what it gives, before it is asked.
  ///
  /// In en, this message translates to:
  /// **'The strongest case on each side, and what would settle it.'**
  String get deeperSidesLead;

  /// Go deeper, Astute+: under the name of the part that asks Claude for an everyday example of the card's idea, what it gives, before it is asked.
  ///
  /// In en, this message translates to:
  /// **'A moment from an ordinary day where this idea shows up.'**
  String get deeperExampleLead;

  /// Go deeper, Astute+: under the name of the part that asks Claude for a new multiple-choice question on the card's idea, what it gives: one question, three answers to pick from.
  ///
  /// In en, this message translates to:
  /// **'A case the card doesn\'t mention: one question, three answers.'**
  String get deeperQuizLead;

  /// Go deeper, Astute+: under the name of the part where the reader writes their own reasoning about the card, what Claude says back: what is strong in it, its weakest step, and a question that tests it.
  ///
  /// In en, this message translates to:
  /// **'What holds in your reasoning, where it slips, and a question to test it.'**
  String get deeperYourTakeLead;

  /// Go deeper, Astute+: under the name of the part where the reader asks Claude their own question about the card.
  ///
  /// In en, this message translates to:
  /// **'Anything the card left you wondering about.'**
  String get deeperAskLead;

  /// Go deeper, the two views facing each other: the name over the first view when the card gives it no label of its own.
  ///
  /// In en, this message translates to:
  /// **'One side'**
  String get deeperSideA;

  /// Go deeper, the two views facing each other: the name over the second view when the card gives it no label of its own, and over a debate card's other side.
  ///
  /// In en, this message translates to:
  /// **'The other side'**
  String get deeperSideB;

  /// Go deeper: the short word on the disc between the two views facing each other, as on a poster for a match. Two or three letters; keep VS where it is understood.
  ///
  /// In en, this message translates to:
  /// **'VS'**
  String get deeperVersus;

  /// Go deeper: the button under 'It didn't come through' that asks Claude again.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get deeperRetry;

  /// Go deeper, Astute+: the button that asks Claude to explain the card simply, under the part's name 'Explain it simply'. Short: it sits on one line beside a spark.
  ///
  /// In en, this message translates to:
  /// **'Explain it'**
  String get deeperSimpleGo;

  /// Go deeper, Astute+: the button that asks Claude for the strongest case on each side of the card's question, under the part's name 'Both sides'. Short.
  ///
  /// In en, this message translates to:
  /// **'Show me both sides'**
  String get deeperSidesGo;

  /// Go deeper, Astute+: the button that asks Claude for an everyday example of the card's idea, under the part's name 'An example from everyday life'. Short.
  ///
  /// In en, this message translates to:
  /// **'Give me an example'**
  String get deeperExampleGo;

  /// Go deeper, Astute+: the button that asks Claude for a new question on the card's idea, under the part's name 'Test me on a new case'. Short.
  ///
  /// In en, this message translates to:
  /// **'Test me'**
  String get deeperQuizGo;

  /// Books in pills, the Explore row of books in a few cards: bookOfTheWeek
  ///
  /// In en, this message translates to:
  /// **'Book of the week'**
  String get bookOfTheWeek;

  /// Books in pills, the Explore row of books in a few cards: bookIdeas
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 idea} other{{n} ideas}}'**
  String bookIdeas(int n);

  /// Books in pills, the Explore row of books in a few cards: bookMoreTitle
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One more idea from this book} other{{n} more ideas from this book}}'**
  String bookMoreTitle(int n);

  /// Books in pills, the Explore row of books in a few cards: bookMoreLine
  ///
  /// In en, this message translates to:
  /// **'The whole book with Astute+, and new free books every week.'**
  String get bookMoreLine;

  /// Books in pills: the button on the card after a book's free ideas, through the plans to the rest of the book.
  ///
  /// In en, this message translates to:
  /// **'Read the whole book'**
  String get bookMoreGo;

  /// Books in pills, a book's own page: bookMinutes
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String bookMinutes(int n);

  /// Books in pills, a book's own page: bookStart
  ///
  /// In en, this message translates to:
  /// **'Start reading'**
  String get bookStart;

  /// Books in pills, a book's own page: bookContinue
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get bookContinue;

  /// Books in pills, a book's own page: bookAgain
  ///
  /// In en, this message translates to:
  /// **'Read again'**
  String get bookAgain;

  /// Books in pills, a book's own page: bookTheIdeas
  ///
  /// In en, this message translates to:
  /// **'The ideas'**
  String get bookTheIdeas;

  /// Books in pills, a book's own page: the label over the people who built well-known companies and recommended the book, each with where they said it
  ///
  /// In en, this message translates to:
  /// **'Recommended by'**
  String get bookRecommendedBy;

  /// Books in pills, a book's own page: bookFreeThisWeek
  ///
  /// In en, this message translates to:
  /// **'Free this week'**
  String get bookFreeThisWeek;

  /// No description provided for @booksSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get booksSeeAll;

  /// No description provided for @booksLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'All the books'**
  String get booksLibraryTitle;

  /// No description provided for @bookDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Book finished'**
  String get bookDoneTitle;

  /// The card at the end of a book read whole: how many ideas, how long.
  ///
  /// In en, this message translates to:
  /// **'{ideas} big ideas, in {minutes} minutes.'**
  String bookDoneLine(int ideas, int minutes);

  /// No description provided for @bookDoneCount.
  ///
  /// In en, this message translates to:
  /// **'Books finished: {count}'**
  String bookDoneCount(int count);

  /// No description provided for @bookDoneNext.
  ///
  /// In en, this message translates to:
  /// **'Next book'**
  String get bookDoneNext;

  /// No description provided for @bookDoneGo.
  ///
  /// In en, this message translates to:
  /// **'Open it'**
  String get bookDoneGo;

  /// Books in pills, a book's own page: bookRetold
  ///
  /// In en, this message translates to:
  /// **'The ideas of {title} by {author}, retold in Astute\'s own words. To read the whole book, find it at your bookshop.'**
  String bookRetold(String title, String author);

  /// What founders read, Explore's row of the people who built well-known companies, each opening the books they recommended in public: the row's name when the remote document gives none.
  ///
  /// In en, this message translates to:
  /// **'What founders read'**
  String get foundersTitle;

  /// What founders read: how many of a person's recommended books are in the app as books in pills, on their tile.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 book} other{{n} books}}'**
  String founderBookCount(int n);

  /// What founders read, a person's own page: the label over the books they recommended in public. Without a pronoun where the language allows it.
  ///
  /// In en, this message translates to:
  /// **'The books they recommended'**
  String get founderTheirBooks;

  /// What a founder built, in a few words, under their name on Explore, their page and a book's page. One case per person, by their id (lib/data/founders.dart); any other is their role in English.
  ///
  /// In en, this message translates to:
  /// **'{id, select, bill_gates{Co-founder of Microsoft} warren_buffett{The investor who built Berkshire Hathaway} mark_zuckerberg{Founder of Facebook} charlie_munger{Warren Buffett’s partner at Berkshire Hathaway} marc_andreessen{Co-founder of Netscape and Andreessen Horowitz} tobi_lutke{Founder of Shopify} naval_ravikant{Co-founder of AngelList} other{{role}}}'**
  String founderRole(String id, String role);

  /// Where a founder recommended a book, as its source line says it, before the year ("…, 2017"); the first letter is set up in capitals when it starts the line. One case per place said as a phrase (lib/data/founders.dart); any other is a name kept as it is ("GatesNotes", "Twitter").
  ///
  /// In en, this message translates to:
  /// **'{id, select, gates_summer{GatesNotes, his books for the summer} berkshire_meeting{Berkshire Hathaway’s annual meeting} berkshire_letter{his letter to Berkshire Hathaway’s shareholders} year_of_books{A Year of Books, on Facebook} publisher_praise{his praise for the book, at its publisher} ferriss_five{The Tim Ferriss Show, among the five best books he has read} other{{where}}}'**
  String founderWhere(String id, String where);

  /// What founders read, at the foot of a person's own page: that these are books {name} (a famous founder or investor, e.g. 'Bill Gates') recommended in public, quoted, each with its source, and that {name} has no connection with the app, so nothing reads as an endorsement. Quiet and plain; use the name, not a pronoun, where the language would need a gender.
  ///
  /// In en, this message translates to:
  /// **'These are books {name} recommended in public, in the words quoted, each with where it was said. {name} has no connection with Astute.'**
  String founderAbout(String name);

  /// What founders read: the credit under a person's photo, as its licence asks: who took it ({author}, e.g. 'Nick'), its licence ({licence}, e.g. 'CC BY 2.0' or 'Public domain', not translated), where it is from, and that it was cropped.
  ///
  /// In en, this message translates to:
  /// **'Photo: {author}, {licence}, Wikimedia Commons, cropped'**
  String founderPhoto(String author, String licence);

  /// What founders read, on a subject's page: under a book's quote, the other people who recommended the same book ({names}, e.g. 'Mark Zuckerberg, Naval Ravikant').
  ///
  /// In en, this message translates to:
  /// **'Also recommended by {names}'**
  String founderAlso(String names);

  /// The first run, after the onboarding, when the server's switch trial.firstRun is on: the heading over the one card a new reader plays before the offer of the free trial. The card is a real one, chosen for them; the day's five come after the offer.
  ///
  /// In en, this message translates to:
  /// **'Your first card'**
  String get firstCardTitle;

  /// Beside that heading, once, quietly: how the card is sent on. What comes next is not another card but the offer, so not 'the next one'.
  ///
  /// In en, this message translates to:
  /// **'Swipe to go on'**
  String get firstCardSwipeOn;

  /// The headline of the first run's offer of the free trial, after the one card. Calm and plain: no price and no number in it (the year's price is the largest figure on the screen, as the stores ask), and no 'free'. trialOfferMark must appear in it word for word: that part is painted in the paywall's three colours.
  ///
  /// In en, this message translates to:
  /// **'Try all of Astute+.'**
  String get trialOfferTitle;

  /// The part of trialOfferTitle painted in the three colours: the plan's name, with the full stop when the title ends on it. It must be copied from trialOfferTitle exactly.
  ///
  /// In en, this message translates to:
  /// **'Astute+.'**
  String get trialOfferMark;

  /// Under that headline: whichever the reader chooses, the trial or the free plan, the day's five cards come next. It takes the pressure off the choice, and it is true.
  ///
  /// In en, this message translates to:
  /// **'Today’s five are waiting for you either way.'**
  String get trialOfferLine;

  /// The free trial's three days, on the offer, as a timeline: the first step's name, today. Beside it, the date.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get trialStepToday;

  /// Under 'Today' on that timeline: everything Astute+ adds opens today, and nothing is charged. The step's name already says today.
  ///
  /// In en, this message translates to:
  /// **'All of Astute+ opens. You pay nothing.'**
  String get trialStepTodayLine;

  /// A later step's name on that timeline: the trial's day it falls on, counted from today (day 12, the reminder; day 14, the first charge). Beside it, the date.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String trialStepDay(int day);

  /// Under the reminder's day on that timeline: the app sends a notification {days} days before the trial ends (always 2 today). Says 'notification' because that is how it comes, and only where the phone can show one.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{We send you a notification: 1 day to go.} other{We send you a notification: {days} days to go.}}'**
  String trialStepReminderLine(int days);

  /// Under the year's price, on the day the trial ends: the year renews every year until it is cancelled, and a trial cancelled at least 24 hours before its end is charged nothing (the stores' own rule).
  ///
  /// In en, this message translates to:
  /// **'Renews every year. Cancel at least 24 hours before and nothing is charged.'**
  String get trialStepChargeLine;

  /// The offer's button: starts the year's free trial, through the store's own sheet, which says the terms again before anything is charged.
  ///
  /// In en, this message translates to:
  /// **'Start the free trial'**
  String get trialOfferStart;

  /// The offer's way out, a button as plain as the other: the free plan, and the day's five cards.
  ///
  /// In en, this message translates to:
  /// **'Continue for free'**
  String get trialOfferFree;

  /// A prototype of the paywall (developer tools only, for now): the free trial as a short timeline over the button, three stops on one line. Under the first stop, 'Today': everything Astute+ adds opens, and nothing is paid. Two or three words: it sits in a third of the screen's width.
  ///
  /// In en, this message translates to:
  /// **'Everything, free'**
  String get paywallStepFree;

  /// On that timeline, under the date of the second stop: the app sends the reader a notification before the trial ends. Two or three words: it sits in a third of the screen's width.
  ///
  /// In en, this message translates to:
  /// **'We remind you'**
  String get paywallStepRemind;

  /// In that prototype, in the timeline's place when the plan picked starts with no free days (the month, or a reader the store gives no trial to): the plan is charged today, and it can be cancelled at any time. One short line; the price is on the button beside it.
  ///
  /// In en, this message translates to:
  /// **'Charged today · Cancel any time'**
  String get paywallChargedToday;

  /// A prototype of the paywall's headline that opens on what the reader said they want to get better at (their area of life, lib/data/goals.dart): 'for people who want to …'. Calm, plain, no price and no number. paywallGoalMark must appear in it word for word: that part is painted in the paywall's three colours.
  ///
  /// In en, this message translates to:
  /// **'{goal, select, decide{For people who want to decide better.} money{For people who see through a deal.} people{For people who want to read people.} news{For people who don’t fall for headlines.} health{For people who check the evidence on health.} business{For people who want to see clearly at work.} other{For people who want to see clearly.}}'**
  String paywallGoalTitle(String goal);

  /// The part of paywallGoalTitle painted in the three colours, for the same goal: the words it leans on, with the full stop when the title ends on them. It must be copied from paywallGoalTitle exactly.
  ///
  /// In en, this message translates to:
  /// **'{goal, select, decide{better.} money{deal.} people{people.} news{headlines.} health{health.} business{work.} other{clearly.}}'**
  String paywallGoalMark(String goal);

  /// Under that headline: the paywall's usual line, naming the subjects the reader leaned towards when they set their mix ({subjects} is two or three subject names already joined by subjectsTwo or subjectsThree). Five cards a day at their level, the ones they miss come back, and they see themselves change.
  ///
  /// In en, this message translates to:
  /// **'Five cards a day from {subjects}, at your level. The ones you miss come back until they stick. And you see yourself change, week by week.'**
  String paywallMadeLine(String subjects);

  /// Two subject names joined, as they are read inside a sentence: 'Psychology and Economics'.
  ///
  /// In en, this message translates to:
  /// **'{a} and {b}'**
  String subjectsTwo(String a, String b);

  /// Three subject names joined, as they are read inside a sentence: 'Psychology, Economics and Science'.
  ///
  /// In en, this message translates to:
  /// **'{a}, {b} and {c}'**
  String subjectsThree(String a, String b, String c);

  /// The first week's page, after the five on a reader's seventh day of reading, on the free plan (offer.firstWeek): its title, over the reader's own numbers and the offer of the year's free days.
  ///
  /// In en, this message translates to:
  /// **'Your first week'**
  String get firstWeekTitle;

  /// The first month's page, after the five on a day a month after the install, on the free plan (offer.firstMonth): its title.
  ///
  /// In en, this message translates to:
  /// **'Your first month'**
  String get firstMonthTitle;

  /// The first week's and the first month's page: the line over the title, shown in capitals: how many days the reader finished their five.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One day of reading} other{{n} days of reading}}'**
  String firstOfferDays(int n);

  /// The first week's page, shown in capitals over one card: the card the reader did the most with this week (told somebody about it, liked it, saved it, or it changed their mind).
  ///
  /// In en, this message translates to:
  /// **'The week\'s best card'**
  String get firstWeekBest;

  /// The first month's page: the same, for the month.
  ///
  /// In en, this message translates to:
  /// **'The month\'s best card'**
  String get firstMonthBest;

  /// Under that card's question: why it is the best. said: the reader marked it as said to somebody; liked: they liked it; saved: they saved it; changed: they said it changed their mind; right: they answered it right, the hardest they did.
  ///
  /// In en, this message translates to:
  /// **'{why, select, said{You told someone about it.} liked{You liked it.} saved{You saved it.} changed{It changed your mind.} right{You got it right.} other{You kept it.}}'**
  String firstOfferBestWhy(String why);

  /// The first week's and the first month's page: the line over the trial's days, under the reader's numbers. The word Astute+ is painted in the paywall's colours: keep it exactly 'Astute+'. days is the free days the store gives, 14.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Astute+, free for a day} other{Astute+, free for {days} days}}'**
  String firstOfferTrialTitle(int days);

  /// Under it, one line on what Astute+ is: five cards of the reader's own every day, every path and book, and their numbers week by week.
  ///
  /// In en, this message translates to:
  /// **'All five cards chosen for you every day, every course, and books in 15 minutes.'**
  String get firstOfferPlusLine;

  /// The first week's and the first month's page: the button that closes it, for good; a button as plain as the one that starts the trial.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get firstOfferNotNow;

  /// Today, at the end of the row with the day's name, while the five are read: opens Listen, the day's cards read aloud. Also said to a screen reader. The full words, where the row has room.
  ///
  /// In en, this message translates to:
  /// **'Listen to today\'s five'**
  String get listenEntry;

  /// The same button where the row is short: one word, beside a headphones mark. Also the eyebrow over the player.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listenEntryShort;

  /// The player's title: the day's five cards, read aloud one after another.
  ///
  /// In en, this message translates to:
  /// **'Today\'s five'**
  String get listenTitle;

  /// Beside the card being read, while its question is read aloud.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get listenQuestion;

  /// Beside the card being read, during the pause of about four seconds after its question, with a soft tone: the moment to think of the answer.
  ///
  /// In en, this message translates to:
  /// **'Think it over…'**
  String get listenThink;

  /// Beside the card being read, while its answer and why are read aloud.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get listenAnswer;

  /// In the player while the first card's voice is fetched (or made, the first time anyone hears it).
  ///
  /// In en, this message translates to:
  /// **'Getting the voice ready…'**
  String get listenPreparing;

  /// In the player when the next card's voice is still being fetched.
  ///
  /// In en, this message translates to:
  /// **'The next card is on its way…'**
  String get listenWaiting;

  /// Under the player's buttons, on the free plan: the first card of the day is heard free, the others with Astute+.
  ///
  /// In en, this message translates to:
  /// **'The first card is free; the rest come with Astute+.'**
  String get listenFreeNote;

  /// On the free plan, once the free card has been heard: the headline of the offer of the rest, read aloud.
  ///
  /// In en, this message translates to:
  /// **'The rest of today\'s cards, read to you'**
  String get listenOfferTitle;

  /// Under it: what Astute+ gives here, all five read aloud every day, and it goes on with the phone locked.
  ///
  /// In en, this message translates to:
  /// **'With Astute+ you hear all five every day, even with the screen locked.'**
  String get listenOfferLine;

  /// On a card in the player's list that is passed over: its words are about a drawing on its page, and mean nothing heard.
  ///
  /// In en, this message translates to:
  /// **'Nothing to hear on this card'**
  String get listenNothing;

  /// On a card in the player's list that could not be had right now (the voice's limits, or the network): passed over.
  ///
  /// In en, this message translates to:
  /// **'Not available right now'**
  String get listenCardUnavailable;

  /// In the player when nothing can be heard right now. Calm: it is not the reader's doing.
  ///
  /// In en, this message translates to:
  /// **'Listening isn\'t available right now. Try again later.'**
  String get listenUnavailable;

  /// Listen's sheet and a book read aloud: what is said in place of the player's buttons when the day's listening is spent (the reader's own cards or parts of the day, their connection's new audio, or everybody's characters: functions/src/listen.ts, books.ts). Calm, no retry button.
  ///
  /// In en, this message translates to:
  /// **'That\'s all the listening for today: more tomorrow.'**
  String get listenTomorrow;

  /// In the player once every card that could be heard was.
  ///
  /// In en, this message translates to:
  /// **'All of today\'s cards, heard.'**
  String get listenDone;

  /// Under it: plays the day's cards again from the first.
  ///
  /// In en, this message translates to:
  /// **'Listen again'**
  String get listenAgain;

  /// Said to a screen reader on the player's button that goes on to the next card.
  ///
  /// In en, this message translates to:
  /// **'Next card'**
  String get listenNextCard;

  /// A book's page, the first way in when the book has a summary: opens the summary, read whole in about a quarter of an hour. minutes is how long it takes.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{Read in 1 minute} other{Read in {minutes} minutes}}'**
  String summaryReadIn(int minutes);

  /// A book's page, the same button once the reader has started the summary and not finished it.
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get summaryContinue;

  /// A book's page, the same button once the summary has been read to its end.
  ///
  /// In en, this message translates to:
  /// **'Read again'**
  String get summaryAgain;

  /// Where the reader is in a book's summary: part n of so many. Also the eyebrow over a part in the reader, in capitals, and in the player.
  ///
  /// In en, this message translates to:
  /// **'Part {part} of {of}'**
  String summaryPartOf(int part, int of);

  /// How many minutes of a summary are left to read or to hear, beside where the reader is.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 min left} other{{n} min left}}'**
  String summaryMinutesLeft(int n);

  /// A book's page, the second way in beside reading: plays the summary aloud. minutes is how long it takes.
  ///
  /// In en, this message translates to:
  /// **'Listen · {minutes} min'**
  String summaryListenFor(int minutes);

  /// A book's page, the listening button while this book's summary is being read aloud: pauses it.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get summaryPause;

  /// A book's page, the listening button while this book's summary is paused: plays on from where it stopped.
  ///
  /// In en, this message translates to:
  /// **'Resume listening'**
  String get summaryResume;

  /// A book's page and the player, on the free plan, for a book that is not the week's: what of the summary is free.
  ///
  /// In en, this message translates to:
  /// **'The first part is free; the rest comes with Astute+.'**
  String get summaryFreeNote;

  /// A book's page: the name over the summary's parts, in capitals; also the reader's contents.
  ///
  /// In en, this message translates to:
  /// **'The summary'**
  String get summaryTitle;

  /// Beside the part of a summary being read aloud, on the book's page and in the player.
  ///
  /// In en, this message translates to:
  /// **'Now playing'**
  String get summaryNowPlaying;

  /// At the foot of a part in the reader, over the next part's title; and the player's button that goes on to the next part.
  ///
  /// In en, this message translates to:
  /// **'Next part'**
  String get summaryNextPart;

  /// At the foot of the last part in the reader: ends the summary.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get summaryFinish;

  /// The reader: the button that lists every part of the summary, and that list's title.
  ///
  /// In en, this message translates to:
  /// **'Contents'**
  String get summaryContents;

  /// The page after the last part of a summary: the book read. title is the book's title, as published.
  ///
  /// In en, this message translates to:
  /// **'You’ve read {title}'**
  String summaryDoneTitle(String title);

  /// That page, under its title: the book's cards, the short way in, offered to make the ideas stay.
  ///
  /// In en, this message translates to:
  /// **'The book’s cards are there to make its ideas stay.'**
  String get summaryDoneLine;

  /// That page's first button: opens the book's ideas as cards.
  ///
  /// In en, this message translates to:
  /// **'The ideas as cards'**
  String get summaryToCards;

  /// That page's second button: back to the book's page.
  ///
  /// In en, this message translates to:
  /// **'Back to the book'**
  String get summaryBackToBook;

  /// The reader, on the free plan, at a part past the first of a book that is not the week's: what the rest is.
  ///
  /// In en, this message translates to:
  /// **'The rest of this summary comes with Astute+'**
  String get summaryGateTitle;

  /// Under it: what Astute+ opens. parts is how many parts the summary has.
  ///
  /// In en, this message translates to:
  /// **'All {parts} parts, to read and to hear, for every book. The week’s books are free for everyone.'**
  String summaryGateLine(int parts);

  /// The reader, when a summary that was never opened cannot be fetched: no network.
  ///
  /// In en, this message translates to:
  /// **'This summary needs the internet once.'**
  String get summaryNeedsNetwork;

  /// Said to a screen reader on the player's button that goes back fifteen seconds; the button shows a circling arrow and 15.
  ///
  /// In en, this message translates to:
  /// **'Back 15 seconds'**
  String get bookAudioBack;

  /// The player, when the next part of the summary is still on its way (a slow network).
  ///
  /// In en, this message translates to:
  /// **'The next part is on its way…'**
  String get bookAudioWaiting;

  /// The player, once every part of the summary has been heard.
  ///
  /// In en, this message translates to:
  /// **'Heard to the end.'**
  String get bookAudioDone;

  /// The player on the free plan, once the free part is heard: the offer of the rest.
  ///
  /// In en, this message translates to:
  /// **'Hear the rest of the book'**
  String get bookAudioOfferTitle;

  /// Under it.
  ///
  /// In en, this message translates to:
  /// **'With Astute+ every summary is read to you whole, even with the screen locked.'**
  String get bookAudioOfferLine;

  /// The player's last button, and the small player's cross as a screen reader says it: stops the summary being read aloud.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get bookAudioStop;

  /// Said to a screen reader on the small player that stays over every screen while a book is read aloud: opens the whole player.
  ///
  /// In en, this message translates to:
  /// **'Open the player'**
  String get bookAudioOpen;

  /// Profile: the name over the box with the invitation's two rows (Invita un amico).
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get inviteSection;

  /// Profile: the row that sends a friend a link with the reader's code.
  ///
  /// In en, this message translates to:
  /// **'Invite a friend'**
  String get inviteRow;

  /// Profile: under 'Invite a friend', what it gives; also the title of the invitation's sheet. Keep 'Astute+' exactly.
  ///
  /// In en, this message translates to:
  /// **'A week of Astute+ for you both'**
  String get inviteRowLine;

  /// Profile: the row where a new reader types a friend's code. The site's invitation page names it (tool/site/invito_page.py).
  ///
  /// In en, this message translates to:
  /// **'Have a code?'**
  String get inviteCodeRow;

  /// Profile and the code's sheet: a friend's code taken, its week waiting on the reader's first day.
  ///
  /// In en, this message translates to:
  /// **'Code accepted'**
  String get inviteCodeAccepted;

  /// Profile: under 'Code accepted', when the week starts.
  ///
  /// In en, this message translates to:
  /// **'Your week starts when you finish your first day'**
  String get inviteCodeAcceptedLine;

  /// The invitation's sheet: how it works, under its title.
  ///
  /// In en, this message translates to:
  /// **'Send a friend your code. When they finish their first day, the five cards, you each get a week of Astute+.'**
  String get inviteSheetLine;

  /// The invitation's sheet: the small label over the reader's code.
  ///
  /// In en, this message translates to:
  /// **'Your code'**
  String get inviteYourCode;

  /// The invitation's sheet: the button beside the code that copies it.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get inviteCopy;

  /// The invitation's sheet: the button that opens the system's share sheet with the message.
  ///
  /// In en, this message translates to:
  /// **'Send the invitation'**
  String get inviteSend;

  /// The invitation's sheet: the rules in small print. cap is the most weeks an inviter gets in a year, 8.
  ///
  /// In en, this message translates to:
  /// **'For a new account that has never had Astute+. You get up to {cap} weeks a year.'**
  String inviteRules(int cap);

  /// The invitation's sheet and the profile's row: the weeks friends earned the reader in the last year, of the most there may be (cap, 8).
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 week of {cap} this year} other{{n} weeks of {cap} this year}}'**
  String inviteWeeksSoFar(int n, int cap);

  /// The invitation's sheet: the reader has had the year's weeks (cap, 8); a friend still gets theirs.
  ///
  /// In en, this message translates to:
  /// **'You’ve had this year’s {cap} weeks. Your friends still get theirs.'**
  String inviteCapped(int cap);

  /// The message the invitation sends through the share sheet: the line, then the link on a line of its own. code is the reader's code (six characters), link the site's page with it.
  ///
  /// In en, this message translates to:
  /// **'Join me on Astute: five cards a day to keep your mind sharp. With my code {code}, once you finish your first day we each get a week of Astute+.\n{link}'**
  String inviteMessage(String code, String link);

  /// The same message once the reader has had the year's weeks: it promises the friend's week alone.
  ///
  /// In en, this message translates to:
  /// **'Join me on Astute: five cards a day to keep your mind sharp. With my code {code}, once you finish your first day you get a week of Astute+.\n{link}'**
  String inviteMessageCapped(String code, String link);

  /// The code's sheet: its title, over the field where a friend's code is typed.
  ///
  /// In en, this message translates to:
  /// **'A friend’s code'**
  String get inviteCodeTitle;

  /// The code's sheet: what the code does, under its title.
  ///
  /// In en, this message translates to:
  /// **'Type the code a friend sent you. When you finish your first day, you each get a week of Astute+.'**
  String get inviteCodeLine;

  /// The code's sheet: the button that uses the code.
  ///
  /// In en, this message translates to:
  /// **'Use the code'**
  String get inviteCodeUse;

  /// The code's sheet, once the code is taken: what happens next.
  ///
  /// In en, this message translates to:
  /// **'Finish your first day, the five cards: then the week of Astute+ starts, for you and for the friend who invited you.'**
  String get inviteCodeWaitingLine;

  /// The code's sheet: no such code.
  ///
  /// In en, this message translates to:
  /// **'That code doesn’t exist. Check the letters and try again.'**
  String get inviteRefusedUnknown;

  /// The code's sheet: the reader typed their own code.
  ///
  /// In en, this message translates to:
  /// **'That’s your own code: send it to a friend.'**
  String get inviteRefusedOwn;

  /// The code's sheet: the reader has used a friend's code already; one per account.
  ///
  /// In en, this message translates to:
  /// **'You’ve already used a friend’s code.'**
  String get inviteRefusedUsed;

  /// The code's sheet: the account is more than a week old.
  ///
  /// In en, this message translates to:
  /// **'Codes are for new accounts, in their first week.'**
  String get inviteRefusedLate;

  /// The code's sheet: the account has held Astute+, a trial, a plan or a week.
  ///
  /// In en, this message translates to:
  /// **'Codes are for accounts that have never had Astute+.'**
  String get inviteRefusedPlus;

  /// The screen a friend's week opens on (the purchase's own screen): its title. Free time, never a purchase.
  ///
  /// In en, this message translates to:
  /// **'A week of Astute+, on a friend.'**
  String get inviteSuccessTitle;

  /// That screen: the plan's name on its card.
  ///
  /// In en, this message translates to:
  /// **'Astute+ · one week'**
  String get inviteSuccessPlan;

  /// That screen: under the plan's name, when the week ends. date is a day and a month, as the phone writes them.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String inviteSuccessUntil(String date);

  /// That screen: the small line under its button.
  ///
  /// In en, this message translates to:
  /// **'Nothing to pay and nothing to cancel: then you’re back on the free plan.'**
  String get inviteSuccessFoot;

  /// Profile, once: friends finished their first day with the reader's code, and n weeks of Astute+ were given the reader.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{A friend finished their first day: a week of Astute+ for you.} other{{n} friends finished their first day: {n} weeks of Astute+ for you.}}'**
  String inviteEarned(int n);

  /// The screen that celebrates the reader's first finished day, right after their fifth card (black at night, paper by day): its headline, in the display face, centred under the ring of the day's five with the points they earned inside it, over how sure against how right, the streak and tomorrow's first subject. Set on up to three lines; no full stop, as a headline.
  ///
  /// In en, this message translates to:
  /// **'Your first day is done'**
  String get firstDayTitle;

  /// That screen, the one plain line under its headline on a day no card asked how sure: how many of today's answers were right, right of total.
  ///
  /// In en, this message translates to:
  /// **'You got {right} of {total} right.'**
  String firstDayRight(int right, int total);

  /// That screen, its first button: raises the reminder sheet, which asks at what time to send the daily reminder. Short, as a button.
  ///
  /// In en, this message translates to:
  /// **'Remind me tomorrow'**
  String get firstDayRemind;

  /// That screen, in place of the first button once the reader chose a time and the phone allowed notifications: when the first reminder comes. time is the time as the phone writes it (19:00, or 7:00 PM).
  ///
  /// In en, this message translates to:
  /// **'We’ll remind you tomorrow at {time}.'**
  String firstDayReminded(String time);

  /// The screen that celebrates the reader's first finished day, the one plain line under its headline: how sure the reader said they were on today's answers, on average (sure, 50 to 90, a percent), against how many of today's answers were right (right of total), when the two are within five points of each other: said as the profile and the paywall say it (paywallRecordEven), a close match. Said only where a card asked how sure that day. Warm, never a boast.
  ///
  /// In en, this message translates to:
  /// **'You were {sure}% sure, and got {right} of {total} right: a close match.'**
  String firstDaySureEven(int sure, int right, int total);

  /// The same line when the reader was right more often than they were sure, by more than five points: they know more than they think, as the paywall says it (paywallRecordUnder).
  ///
  /// In en, this message translates to:
  /// **'You were {sure}% sure, and got {right} of {total} right: you know more than you think.'**
  String firstDaySureUnder(int sure, int right, int total);

  /// The same line when the reader was more sure than right, by more than five points: nothing held against them on a first day, only that in a few days they will see what their "sure" is worth, the app's promise as the intro says it (introQuestionLine). Two short sentences.
  ///
  /// In en, this message translates to:
  /// **'You were {sure}% sure, and got {right} of {total} right. In a few days you’ll see what your “sure” is worth.'**
  String firstDaySureOver(int sure, int right, int total);

  /// That screen, between hairlines beside the streak: in small capitals under the name of a subject (Space, Psychology…) set large in its own colour with its mark, the subject tomorrow's first card is of. Read with the name over it as one thing ("Space — opens tomorrow"), so it must not need to agree with the subject's gender or number: "tomorrow's first" where a verb would have to. A few words, on one line where it can be.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get firstDayOpensTomorrow;

  /// The first day's end: a quiet way out under the buttons when no reminder is offered; closes the screen. Short.
  ///
  /// In en, this message translates to:
  /// **'See you tomorrow'**
  String get firstDaySeeYou;

  /// A small tag in capitals over a provisional reading of how sure against how right, on the profile (How well you know yourself), in Your journey and its free preview: it is a first reading from the first few answers, firming up with more.
  ///
  /// In en, this message translates to:
  /// **'First reading'**
  String get earlyReadingTag;

  /// The provisional reading, before twelve answers said how sure: the level the reader said most often (level, a percentage) and how many times (n), every one of them right. Shown on the profile and in Your journey.
  ///
  /// In en, this message translates to:
  /// **'So far: you said {level}% {n, plural, =1{once, and you were right} =2{twice, and you were right twice} other{{n} times, and you were right every time}}.'**
  String earlyReadingAll(int level, int n);

  /// The same provisional reading when none of those answers (n of them, said at level %) was right.
  ///
  /// In en, this message translates to:
  /// **'So far: you said {level}% {n, plural, =1{once, and you were wrong} =2{twice, and you were wrong both times} other{{n} times, and you were wrong every time}}.'**
  String earlyReadingNone(int level, int n);

  /// The same provisional reading when some were right and some were not: said level % n times (two or more), right of them `right` times.
  ///
  /// In en, this message translates to:
  /// **'So far: you said {level}% {n, plural, =2{twice} other{{n} times}}, and you were right {right, plural, =1{once} =2{twice} other{{right} times}}.'**
  String earlyReadingSome(int level, int n, int right);

  /// Your journey on the free plan, the preview: the small capitals over the one figure shown in the clear this week, every other figure of the journey being blurred under it. A different one each week.
  ///
  /// In en, this message translates to:
  /// **'In the clear this week'**
  String get journeyClearEyebrow;

  /// The preview's figure in the clear, when it is the blind spot: the subject the reader misses most (subject, its name).
  ///
  /// In en, this message translates to:
  /// **'Your blind spot: {subject}'**
  String journeyClearBlind(String subject);

  /// The preview's figure in the clear, when it is the strong point: the subject the reader is best in (subject, its name).
  ///
  /// In en, this message translates to:
  /// **'Your strong point: {subject}'**
  String journeyClearStrong(String subject);

  /// Under the blind spot or the strong point in the clear: how often right (pct, a percentage as the phone writes it) of the reader's latest n answers in that subject (six to twenty).
  ///
  /// In en, this message translates to:
  /// **'{pct} right, of your last {n} answers in it.'**
  String journeyClearShare(String pct, int n);

  /// The preview's figure in the clear, when it is what the reader remembers: of the cards that came back after a wait of `days` days (two, the review ladder's first wait, after a miss), how many were known then (right of of).
  ///
  /// In en, this message translates to:
  /// **'After {days, plural, =1{a day} =2{two days} other{{days} days}}, you still remember {right} of {of}.'**
  String journeyClearMemoryDays(int days, int right, int of);

  /// The same, after a wait of `weeks` weeks (one after the first right answer, three after the second): of the cards that came back then, how many were still known (right of of).
  ///
  /// In en, this message translates to:
  /// **'After {weeks, plural, =1{a week} other{{weeks} weeks}}, you still remember {right} of {of}.'**
  String journeyClearMemoryWeeks(int weeks, int right, int of);

  /// The preview, the blind spot's week, when no subject has six answers yet: what it takes, rather than a sample.
  ///
  /// In en, this message translates to:
  /// **'Six answers in two subjects, and this shows the one you miss most.'**
  String get journeyClearBlindNotYet;

  /// The preview, the strong point's week, when no subject has six answers yet: what it takes.
  ///
  /// In en, this message translates to:
  /// **'Six answers in one subject, and this shows the one you’re best at.'**
  String get journeyClearStrongNotYet;

  /// The preview, the week of how sure against how right, before two answers said how sure: how many more it takes (n) for a first reading.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One more answer saying how sure, and a first reading shows here.} other{{n} more answers saying how sure, and a first reading shows here.}}'**
  String journeyClearSureNotYet(int n);

  /// The preview, the week of what the reader remembers, before any card has come back: how it comes.
  ///
  /// In en, this message translates to:
  /// **'Cards come back after 2, 7 and 21 days: this shows how many you still remember.'**
  String get journeyClearMemoryNotYet;

  /// The preview, the one quiet line under the figure in the clear, with a lock: it opens the plans, on the journey's door.
  ///
  /// In en, this message translates to:
  /// **'A different figure each week. Astute+ opens the rest.'**
  String get journeyPreviewDoor;

  /// Sunday's week, the sheet a free reader gets on Sunday after the five (or on Monday morning): the small capitals over its title, naming the week by its Monday (date, a day and a month as the phone writes them).
  ///
  /// In en, this message translates to:
  /// **'The week of {date}'**
  String weekSheetOf(String date);

  /// Sunday's week: the right answers of the week as a figure, right of n.
  ///
  /// In en, this message translates to:
  /// **'{right} of {n}'**
  String weekSheetRightValue(int right, int n);

  /// Sunday's week: the small capitals under that figure.
  ///
  /// In en, this message translates to:
  /// **'Right answers'**
  String get weekSheetRightLabel;

  /// Sunday's week: under how sure against how right, how many of the week's answers said how sure (n), so a figure of three answers says it is one.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{over 1 answer} other{over {n} answers}}'**
  String weekSheetAcross(int n);

  /// Sunday's week: the name over the one figure only Astute+ shows, blurred, when it is where the reader trusts themselves too much.
  ///
  /// In en, this message translates to:
  /// **'Where you trust yourself too much'**
  String get weekSheetOverLabel;

  /// Sunday's week: the name over that blurred figure when it is how many cards the reader still remembers after the review ladder's waits.
  ///
  /// In en, this message translates to:
  /// **'What you still remember'**
  String get weekSheetMemoryLabel;

  /// Sunday's week: the one line that offers the account (Apple or Google) to a reader not signed in, and the title of the sign-in sheet it opens.
  ///
  /// In en, this message translates to:
  /// **'Keep your week on every phone'**
  String get weekSheetAccount;

  /// The new reader's gift (trial.reverse), its moment in the first run, where the trial offer would stand: the headline. days is how long the gift lasts (always 14 today). 'Yours' because it is given, never sold: no card, nothing to cancel.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Astute+ is yours for a day.} other{Astute+ is yours for {days} days.}}'**
  String giftTitle(int days);

  /// That headline: the words in it painted in the three lights. Must be the very words as they stand in giftTitle.
  ///
  /// In en, this message translates to:
  /// **'yours'**
  String get giftMark;

  /// That moment: the line under the headline. Card as in a payment card: none is asked for, and there is nothing to cancel at the end.
  ///
  /// In en, this message translates to:
  /// **'No card, nothing to cancel.'**
  String get giftLine;

  /// That moment's timeline of the gift's days: under its last day, the fifteenth, when the free plan is back. Nothing is bought, so nothing is charged.
  ///
  /// In en, this message translates to:
  /// **'The free plan again. Nothing is charged.'**
  String get giftStepEndLine;

  /// That moment's one button: on to the day's five.
  ///
  /// In en, this message translates to:
  /// **'Start reading'**
  String get giftStart;

  /// The gift's last two days: one quiet line under the finished day's name on Today, and the title of the thirteenth's morning notification. days is the days left, today included: 2, then 1.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Last day of Astute+.} other{Astute+ is yours for {days} more days.}}'**
  String giftEndsSoon(int days);

  /// Profile, the plan's row, while the gift lasts: its value. date is the gift's last day, as the phone writes a day and a month.
  ///
  /// In en, this message translates to:
  /// **'Astute+ · a gift until {date}'**
  String giftPlanUntil(String date);

  /// The page the morning after the gift: the eyebrow over its title, set in capitals.
  ///
  /// In en, this message translates to:
  /// **'Your gift has ended'**
  String get giftEndEyebrow;

  /// That page: its title, over what the gift's days came to. days is how long the gift lasted (14).
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Your day of Astute+.} other{Your {days} days of Astute+.}}'**
  String giftEndTitle(int days);

  /// That page: under a figure like 11/14, the days the five were finished of the gift's days.
  ///
  /// In en, this message translates to:
  /// **'days read'**
  String get giftEndDaysLabel;

  /// That page: under a count, the moves the reader missed and then got right when they came back, in the gift's days.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{mistake put right} other{mistakes put right}}'**
  String giftEndBackRight(int n);

  /// That page: the heading over what changes with the free plan, from this morning.
  ///
  /// In en, this message translates to:
  /// **'From today, on the free plan'**
  String get giftLossTitle;

  /// That page, under that heading: how many of the day's five the free plan deals at random, today.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One of your five cards comes at random.} other{{n} of your five cards come at random.}}'**
  String giftLossRandom(int n);

  /// That page: on the free plan, cards answered wrong no longer come back among the five; they wait on Explore's shelf of cards that came back.
  ///
  /// In en, this message translates to:
  /// **'The ones you miss no longer come back in your five: they wait in Explore.'**
  String get giftLossMisses;

  /// That page, only where the answers by Claude are on: the assistant in Go deeper is Astute+'s.
  ///
  /// In en, this message translates to:
  /// **'The assistant on every card stays with Astute+.'**
  String get giftLossAsk;

  /// That page: its first button, which opens the paywall.
  ///
  /// In en, this message translates to:
  /// **'Keep Astute+'**
  String get giftKeep;

  /// The card after the fifth, on the free plan (one true thing a day): set large, how many of today's five came at random rather than chosen for the reader.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Today one of your five came at random.} other{Today {n} of your five came at random.}}'**
  String sixthRandomToday(int n);

  /// That card, under it: what Astute+ would have done with today.
  ///
  /// In en, this message translates to:
  /// **'With Astute+, all five would have been chosen for you.'**
  String get sixthRandomTodayPlus;

  /// The card after the fifth, on the free plan: set large, how many of tomorrow's five will come at random, as tomorrow is dealt.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Tomorrow one of your five will come at random.} other{Tomorrow {n} of your five will come at random.}}'**
  String sixthRandomTomorrow(int n);

  /// That card, under it: what Astute+ would do with tomorrow.
  ///
  /// In en, this message translates to:
  /// **'With Astute+, all five chosen for you: from your mix, at your level.'**
  String get sixthRandomTomorrowPlus;

  /// The card after the fifth, on the free plan: set large, a card the reader missed today though they said they were 80% sure or more. sure is that, as a percentage written the language's way (90%).
  ///
  /// In en, this message translates to:
  /// **'Today you missed one you were {sure} sure of.'**
  String sixthSureWrong(String sure);

  /// That card, under it: on Astute+ a card missed comes back among the five.
  ///
  /// In en, this message translates to:
  /// **'With Astute+ it comes back in your five.'**
  String get sixthSureWrongPlus;

  /// The card after the fifth, on the free plan: set large, how many cards the reader got wrong are back and waiting on Explore (on the free plan they wait there, outside the five).
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{A card you got wrong came back: it’s waiting in Explore.} other{{n} cards you got wrong came back: they’re waiting in Explore.}}'**
  String sixthMisses(int n);

  /// That card, under it: on Astute+ what is missed comes back among the five, one card a day.
  ///
  /// In en, this message translates to:
  /// **'With Astute+ the ones you miss come back in your five, one a day.'**
  String get sixthMissesPlus;

  /// The card after the fifth, on the free plan: set large, a subject whose latest answers measure the reader a level above the one the free plan deals it at. subject is the subject's name; right of of answers right.
  ///
  /// In en, this message translates to:
  /// **'In {subject} you get {right} out of {of} right.'**
  String sixthLevel(String subject, int right, int of);

  /// That card, under it: on Astute+ a subject's cards are dealt at the level the reader's answers measure, which here is one higher. subject is the subject's name.
  ///
  /// In en, this message translates to:
  /// **'With Astute+ your {subject} cards would go up a level.'**
  String sixthLevelPlus(String subject);

  /// The paywall, under what Astute+ is: what holds up of the evidence for what it trains. Calibration (how sure you are against how often you are right) can be measured and trained with feedback, as forecasting research does, and Astute measures the reader's. No percentage and nothing proven about the reader: the size of the training effect in the Good Judgment Project is disputed (Hauenstein et al., Psychological Science, 2025). The source is the line after it.
  ///
  /// In en, this message translates to:
  /// **'Calibration can be measured, and trained with feedback. Astute measures yours.'**
  String get paywallScience;

  /// The paywall: under that line, where it comes from, by its researchers' names.
  ///
  /// In en, this message translates to:
  /// **'Forecasting research: Tetlock, Mellers'**
  String get paywallScienceSource;

  /// The paywall, under the button, beside a check, on a plan that starts with free days, to a reader the app can notify: the app sends a notification two days before the trial's first charge (AppState.kTrialWarningDays, two).
  ///
  /// In en, this message translates to:
  /// **'We warn you two days before the charge'**
  String get paywallWarnBefore;

  /// The paywall on the web, where nothing is sold, while Astute is on Google Play and not yet on the App Store (kAppStoreOpen in lib/store_links.dart): where to get it, and that the iPhone app is coming, as the site says it.
  ///
  /// In en, this message translates to:
  /// **'Astute+ is in the app: download Astute on Android to start your free trial. It’s coming to iPhone.'**
  String get plusInTheAppAndroid;

  /// Explore, at the end of its endless flow, for a free reader on a day they have read as many cards as the server's explore.freeCards allows: the card's title. Calm, never an alarm.
  ///
  /// In en, this message translates to:
  /// **'That’s Explore for today.'**
  String get exploreCapTitle;

  /// That card, under its title: how many cards the reader read today beyond the day's five, and that more come tomorrow.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{You’ve read one card beyond your five. More tomorrow.} other{You’ve read {n} cards beyond your five. More tomorrow.}}'**
  String exploreCapLine(int n);

  /// That card: what Astute+ changes about it, over its button.
  ///
  /// In en, this message translates to:
  /// **'With Astute+, Explore has no end.'**
  String get exploreCapPlus;

  /// Top of Today on a new reader's second and third days, after "Day N.": how the day before went, its questions with a right answer got right of those answered, and how sure the reader said they were on average. Italian: the article before the number is mended in code (all’80%).
  ///
  /// In en, this message translates to:
  /// **'Yesterday {right} of {asked}, and you were {sure}% sure.'**
  String todayLineSure(int right, int asked, int sure);

  /// Top of Today on a new reader's second and third days, after "Day N.": the day before's questions with a right answer, right of those answered, where the reader never said how sure.
  ///
  /// In en, this message translates to:
  /// **'Yesterday {right} of {asked}.'**
  String todayLineRight(int right, int asked);

  /// Top of Today on a new reader's second and third days, after "Day N.", when the day before had no question with a right answer: the five were read.
  ///
  /// In en, this message translates to:
  /// **'Yesterday you read all five.'**
  String get todayLineRead;

  /// Top of Today on a new reader's second and third days, after the day before's numbers: a subject in today's five the reader has not met yet. subject is the subject's name.
  ///
  /// In en, this message translates to:
  /// **'Today, your first card in {subject}.'**
  String todayLineFirstSubject(String subject);

  /// Top of Today, on the morning a freeze kept the streak: the days missed were covered and the streak goes on.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{You skipped yesterday: your streak is safe.} other{You skipped {days} days: your streak is safe.}}'**
  String freezeSavedLine(int days);

  /// Under the finished day's heading, and on the streak's moment: one missed day is covered by a freeze, and how many the reader holds.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Miss a day and your streak holds: you have 1 freeze.} other{Miss a day and your streak holds: you have {n} freezes.}}'**
  String freezeCoversLine(int n);

  /// The small capitals over the streak's number on its moment, when it reaches seven days or another of the days the server names.
  ///
  /// In en, this message translates to:
  /// **'In a row'**
  String get streakMomentEyebrow;

  /// Under the streak's big number on its moment: the word for days.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{day} other{days}}'**
  String streakMomentUnit(int n);

  /// On the streak's moment at seven days, on the free plan: tomorrow one more of the five cards is chosen for the reader from their own mix (three instead of two).
  ///
  /// In en, this message translates to:
  /// **'A whole week. Tomorrow one more of your five is chosen for you.'**
  String get streakMomentWeek;

  /// On the streak's moment at two or three days when the reader holds no freeze: the streak tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow makes {next}.'**
  String streakMomentNext(int next);

  /// Go deeper, under the card's source: opens a video that tells the card's story at more length. Who made it follows, in the card's own words ("Geopop (YouTube, 2018)"). The video is extra, never the source.
  ///
  /// In en, this message translates to:
  /// **'Watch more'**
  String get deeperWatchMore;

  /// No description provided for @introTopicsTitle.
  ///
  /// In en, this message translates to:
  /// **'Twenty subjects'**
  String get introTopicsTitle;

  /// No description provided for @introMixTitle.
  ///
  /// In en, this message translates to:
  /// **'You choose the mix'**
  String get introMixTitle;

  /// No description provided for @introMixLine.
  ///
  /// In en, this message translates to:
  /// **'Turn a subject down to see less of it, or off for good.'**
  String get introMixLine;

  /// No description provided for @introThirtyTitle.
  ///
  /// In en, this message translates to:
  /// **'Two minutes a day'**
  String get introThirtyTitle;

  /// No description provided for @introThirtyLine.
  ///
  /// In en, this message translates to:
  /// **'One notification, five cards, and a streak you will not want to break.'**
  String get introThirtyLine;

  /// The time on the notification drawn in the intro's last scene. {time} is 8:30 in the reader's clock format.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow, {time}'**
  String introNotifyWhen(String time);

  /// The line of the notification drawn in the intro's last scene.
  ///
  /// In en, this message translates to:
  /// **'Your five are ready.'**
  String get introNotifyLine;

  /// On the card drawn in the intro's last scene, after the subject: the first of the day's five. Capitals where the script has them.
  ///
  /// In en, this message translates to:
  /// **'1 OF 5'**
  String get introOneOfFive;

  /// The day on the card drawn in the intro's last scene. Capitals where the script has them.
  ///
  /// In en, this message translates to:
  /// **'DAY 2'**
  String get introDayOne;

  /// The foot of the card drawn in the intro's last scene: its answer opens tomorrow. Capitals where the script has them.
  ///
  /// In en, this message translates to:
  /// **'TAP TOMORROW TO FIND OUT'**
  String get introTapTomorrow;

  /// Under the fourteen days in the intro's last scene, at the left: day one is tomorrow.
  ///
  /// In en, this message translates to:
  /// **'DAY 1 · TODAY'**
  String get introDayOneTomorrow;

  /// Under the fourteen days in the intro's last scene, at the right: the seventh day is the first streak.
  ///
  /// In en, this message translates to:
  /// **'DAY 7 · FIRST STREAK'**
  String get introDaySevenStreak;

  /// The welcome's second scene, under its title: five cards falling out of the twenty subjects, new each morning.
  ///
  /// In en, this message translates to:
  /// **'A new five every morning, drawn from all twenty.'**
  String get introRainLine;

  /// One of three short steps on a game intro screen, beside an icon.
  ///
  /// In en, this message translates to:
  /// **'Eight claims, one minute'**
  String get gameStepSixty1;

  /// One of three short steps on a game intro screen, beside an icon.
  ///
  /// In en, this message translates to:
  /// **'Tap True or False, fast'**
  String get gameStepSixty2;

  /// One of three short steps on a game intro screen, beside an icon.
  ///
  /// In en, this message translates to:
  /// **'Keep a streak going'**
  String get gameStepSixty3;

  /// One of three short steps on a game intro screen, beside an icon.
  ///
  /// In en, this message translates to:
  /// **'Two cards, two figures'**
  String get gameStepBigger1;

  /// One of three short steps on a game intro screen, beside an icon.
  ///
  /// In en, this message translates to:
  /// **'Tap the bigger one'**
  String get gameStepBigger2;

  /// One of three short steps on a game intro screen, beside an icon.
  ///
  /// In en, this message translates to:
  /// **'Learn the real numbers'**
  String get gameStepBigger3;

  /// One of three short steps on a game intro screen, beside an icon.
  ///
  /// In en, this message translates to:
  /// **'Guess the number'**
  String get gameStepRange1;

  /// One of three short steps on a game intro screen, beside an icon.
  ///
  /// In en, this message translates to:
  /// **'Pick how wide your range is'**
  String get gameStepRange2;

  /// One of three short steps on a game intro screen, beside an icon.
  ///
  /// In en, this message translates to:
  /// **'Narrow and right pays most'**
  String get gameStepRange3;

  /// One of three short steps on a game intro screen, beside an icon.
  ///
  /// In en, this message translates to:
  /// **'Four moments from history'**
  String get gameStepOrder1;

  /// One of three short steps on a game intro screen, beside an icon.
  ///
  /// In en, this message translates to:
  /// **'Put them in order'**
  String get gameStepOrder2;

  /// One of three short steps on a game intro screen, beside an icon.
  ///
  /// In en, this message translates to:
  /// **'See the years revealed'**
  String get gameStepOrder3;

  /// Results headline for a perfect round.
  ///
  /// In en, this message translates to:
  /// **'Flawless!'**
  String get gameVerdictTop;

  /// Results headline for a strong round (60%+).
  ///
  /// In en, this message translates to:
  /// **'Superb!'**
  String get gameVerdictGood;

  /// Results headline for a middling round.
  ///
  /// In en, this message translates to:
  /// **'Nice work'**
  String get gameVerdictOk;

  /// Results headline for a weak round, encouraging.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get gameVerdictLow;

  /// Shown on a game intro instead of a best score before the first round.
  ///
  /// In en, this message translates to:
  /// **'Your first round'**
  String get gameNoBest;

  /// First-run personalization and card back: see lib/state/personal_answers.dart.
  ///
  /// In en, this message translates to:
  /// **'Why do you want to learn?'**
  String get personalWhyTitle;

  /// Under the first run's question 'Why do you want to learn?'. The answer leans the subjects a little: never promise more than that.
  ///
  /// In en, this message translates to:
  /// **'Pick the one that sounds most like you.'**
  String get personalWhyLine;

  /// First-run personalization and card back: see lib/state/personal_answers.dart.
  ///
  /// In en, this message translates to:
  /// **'For work'**
  String get personalWhyWork;

  /// First-run personalization and card back: see lib/state/personal_answers.dart.
  ///
  /// In en, this message translates to:
  /// **'Sharper at what I do'**
  String get personalWhyWorkLine;

  /// First-run personalization and card back: see lib/state/personal_answers.dart.
  ///
  /// In en, this message translates to:
  /// **'Out of curiosity'**
  String get personalWhyCuriosity;

  /// First-run personalization and card back: see lib/state/personal_answers.dart.
  ///
  /// In en, this message translates to:
  /// **'I like knowing how things work'**
  String get personalWhyCuriosityLine;

  /// First-run personalization and card back: see lib/state/personal_answers.dart.
  ///
  /// In en, this message translates to:
  /// **'To impress'**
  String get personalWhyImpress;

  /// First-run personalization and card back: see lib/state/personal_answers.dart.
  ///
  /// In en, this message translates to:
  /// **'Something good to say at dinner'**
  String get personalWhyImpressLine;

  /// First-run personalization and card back: see lib/state/personal_answers.dart.
  ///
  /// In en, this message translates to:
  /// **'How much time a day?'**
  String get personalTimeTitle;

  /// Under the first-run question How much time a day?
  ///
  /// In en, this message translates to:
  /// **'Small and steady beats long and rare.'**
  String get personalTimeLine;

  /// A choice of time a day in the first run. {minutes} is 2, 5 or 10.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String personalMinutes(int minutes);

  /// First-run personalization and card back: see lib/state/personal_answers.dart.
  ///
  /// In en, this message translates to:
  /// **'A coffee\'s worth'**
  String get personalTime2Line;

  /// First-run personalization and card back: see lib/state/personal_answers.dart.
  ///
  /// In en, this message translates to:
  /// **'Five cards, unhurried'**
  String get personalTime5Line;

  /// First-run personalization and card back: see lib/state/personal_answers.dart.
  ///
  /// In en, this message translates to:
  /// **'Five cards and the why behind them'**
  String get personalTime10Line;

  /// First-run personalization and card back: see lib/state/personal_answers.dart.
  ///
  /// In en, this message translates to:
  /// **'When do you usually read?'**
  String get personalWhenTitle;

  /// Under the first run's 'When do you usually read?': the reminder comes then.
  ///
  /// In en, this message translates to:
  /// **'We\'ll nudge you then. You can change it any time.'**
  String get personalWhenLine;

  /// First-run personalization and card back: see lib/state/personal_answers.dart.
  ///
  /// In en, this message translates to:
  /// **'In the morning'**
  String get personalWhenMorning;

  /// First-run personalization and card back: see lib/state/personal_answers.dart.
  ///
  /// In en, this message translates to:
  /// **'On a break'**
  String get personalWhenLunch;

  /// First-run personalization and card back: see lib/state/personal_answers.dart.
  ///
  /// In en, this message translates to:
  /// **'In the evening'**
  String get personalWhenEvening;

  /// First-run personalization and card back: see lib/state/personal_answers.dart.
  ///
  /// In en, this message translates to:
  /// **'Set a goal'**
  String get personalGoalTitle;

  /// Under the goal's title in the first run. {minutes} is the minutes a day the reader picked.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes a day. How many days in a row?'**
  String personalGoalLine(int minutes);

  /// Under the big number of the streak goal in the first run: the number is the days.
  ///
  /// In en, this message translates to:
  /// **'days in a row'**
  String get personalGoalUnit;

  /// On the seven-day goal in the first run: the one the app advises. Not a count of what readers picked: never 'Popular'.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get personalGoalPopular;

  /// The button that sets the streak goal. {days} is 3, 7, 14 or 30.
  ///
  /// In en, this message translates to:
  /// **'I\'ll do {days} days'**
  String personalGoalCommit(int days);

  /// First-run streak goal: what this many days means, in plain words.
  ///
  /// In en, this message translates to:
  /// **'A first taste'**
  String get personalGoalMeaning3;

  /// First-run streak goal: what this many days means, in plain words.
  ///
  /// In en, this message translates to:
  /// **'Enough to see if it\'s for you.'**
  String get personalGoalMeaning3Line;

  /// First-run streak goal: seven days, plainly what they are.
  ///
  /// In en, this message translates to:
  /// **'One full week'**
  String get personalGoalMeaning7;

  /// First-run streak goal: the days and the cards they add up to, five a day.
  ///
  /// In en, this message translates to:
  /// **'Seven days, thirty-five cards.'**
  String get personalGoalMeaning7Line;

  /// First-run streak goal: fourteen days, plainly what they are.
  ///
  /// In en, this message translates to:
  /// **'Two full weeks'**
  String get personalGoalMeaning14;

  /// First-run streak goal: the days and the cards they add up to, five a day.
  ///
  /// In en, this message translates to:
  /// **'Fourteen days, seventy cards.'**
  String get personalGoalMeaning14Line;

  /// First-run streak goal: thirty days, plainly what they are.
  ///
  /// In en, this message translates to:
  /// **'One full month'**
  String get personalGoalMeaning30;

  /// First-run streak goal: the days and the cards they add up to, five a day.
  ///
  /// In en, this message translates to:
  /// **'Thirty days, a hundred and fifty cards.'**
  String get personalGoalMeaning30Line;

  /// Under the streak goal in the first run: what the goal adds up to. {count} is the days times the cards a day.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new thing you\'ll know} other{{count} new things you\'ll know}}'**
  String personalGoalCards(int count);

  /// The purchase page's headline for a reader who said they learn for work. The line break is chosen: two short lines.
  ///
  /// In en, this message translates to:
  /// **'At work,\nnobody fools you.'**
  String get paywallWhyWorkTitle;

  /// The painted part of paywallWhyWorkTitle, exactly as it stands there.
  ///
  /// In en, this message translates to:
  /// **'fools'**
  String get paywallWhyWorkMark;

  /// The purchase page's headline for a reader who said they learn out of curiosity. The line break is chosen: two short lines.
  ///
  /// In en, this message translates to:
  /// **'Curious,\nand hard to fool.'**
  String get paywallWhyCuriousTitle;

  /// The painted part of paywallWhyCuriousTitle, exactly as it stands there.
  ///
  /// In en, this message translates to:
  /// **'fool.'**
  String get paywallWhyCuriousMark;

  /// The purchase page's headline for a reader who said they learn to have good stories to tell. The line break is chosen: two short lines.
  ///
  /// In en, this message translates to:
  /// **'The best story.\nAnd it’s true.'**
  String get paywallWhyImpressTitle;

  /// The painted part of paywallWhyImpressTitle, exactly as it stands there.
  ///
  /// In en, this message translates to:
  /// **'true.'**
  String get paywallWhyImpressMark;

  /// On the streak's moment when the streak reaches the reader's goal. {goal} is the number of days.
  ///
  /// In en, this message translates to:
  /// **'{goal} in a row: your goal, kept.'**
  String streakGoalKept(int goal);

  /// On the streak's moment, the goal and the days left.
  ///
  /// In en, this message translates to:
  /// **'Your goal is {goal} in a row. {left} to go.'**
  String streakGoalToGo(int goal, int left);

  /// First-run personalization and card back: see lib/state/personal_answers.dart.
  ///
  /// In en, this message translates to:
  /// **'More like this'**
  String get moreLikeThis;

  /// A tiny confirmation after tapping More like this on a card. {subject} is the card's subject.
  ///
  /// In en, this message translates to:
  /// **'More {subject}'**
  String moreOfSubject(String subject);

  /// A tiny confirmation after tapping Less like this on a card. {subject} is the card's subject.
  ///
  /// In en, this message translates to:
  /// **'Less {subject}'**
  String lessOfSubject(String subject);

  /// The reminder sheet's title: the day's five, at the hour picked. Never one card a day: there are five.
  ///
  /// In en, this message translates to:
  /// **'Your five, right on time'**
  String get notifPreTitle;

  /// Line under that heading: what the notification is and how often.
  ///
  /// In en, this message translates to:
  /// **'One notification a day with the question waiting for you. You can change the time in Profile.'**
  String get notifPreLine;

  /// Button that turns notifications on (then the system asks).
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get notifPreYes;

  /// Button that leaves notifications off for now; asked again some days later.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notifPreNotNow;

  /// Small pill at the top of a card about the reader's city. {place} is the city.
  ///
  /// In en, this message translates to:
  /// **'Near {place}'**
  String placePillNear(String place);

  /// Small pill at the top of a card about the reader's region or country. {place} is its name.
  ///
  /// In en, this message translates to:
  /// **'In {place}'**
  String placePillIn(String place);

  /// Explore's news: Explore's news row: glass button beside the section name that opens all of the day's news.
  ///
  /// In en, this message translates to:
  /// **'All of today'**
  String get newsAllOfToday;

  /// Explore's news: Title of the page with all of the day's news.
  ///
  /// In en, this message translates to:
  /// **'Today\'s news'**
  String get newsTodaysNews;

  /// Explore's news: A story's page: segment that shows the key points.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get newsOverview;

  /// Explore's news: A story's page: segment that tells the story simply, for someone new to it.
  ///
  /// In en, this message translates to:
  /// **'Explain simply'**
  String get newsExplainSimply;

  /// Explore's news: A story's page: segment that shows the two sides of a contested story.
  ///
  /// In en, this message translates to:
  /// **'Two sides'**
  String get newsTwoSides;

  /// Explore's news: A story's page: heading of the timeline of earlier steps (set in small capitals).
  ///
  /// In en, this message translates to:
  /// **'How we got here'**
  String get newsHowWeGotHere;

  /// Explore's news: Button that reads a story aloud.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get newsListen;

  /// Explore's news: Button that reads all of the day's stories aloud.
  ///
  /// In en, this message translates to:
  /// **'Listen to all'**
  String get newsListenAll;

  /// Explore's news: How long listening takes, in minutes, after Listen.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String newsMinutes(int n);

  /// Explore's news: Title of one desk's page, as Economy today. {desk} is the desk's name.
  ///
  /// In en, this message translates to:
  /// **'{desk} today'**
  String newsDeskToday(String desk);

  /// Explore's news: How many stories a desk has today.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 story} other{{n} stories}}'**
  String newsStories(int n);

  /// Explore's news: Link beside a desk's row that opens the desk's page.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get newsSeeAll;

  /// Explore's news: Small tag on the day's lead story (set in small capitals).
  ///
  /// In en, this message translates to:
  /// **'Lead'**
  String get newsLead;

  /// Explore's news: Quiet question over the Less / More buttons at the foot of a story.
  ///
  /// In en, this message translates to:
  /// **'More stories like this?'**
  String get newsMoreLikeThis;

  /// Explore's news: Small line beside the Sources heading on a story's page.
  ///
  /// In en, this message translates to:
  /// **'Every claim checked against them'**
  String get newsSourcesChecked;

  /// Profile tip after the first day: title of the coach mark pointing at the Profile tab.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get profileTipTitle;

  /// Profile tip: one line saying subjects, skills and the reminder can be changed in Profile.
  ///
  /// In en, this message translates to:
  /// **'In Profile you can change your subjects, pick the skills you want to build, and move your reminder.'**
  String get profileTipLine;

  /// Profile tip: button that opens Profile, where subjects, skills and the reminder are lit in turn.
  ///
  /// In en, this message translates to:
  /// **'Open Profile'**
  String get profileTipOpen;

  /// Profile tip: button that closes the tip.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get profileTipLater;

  /// Profile tip: small eyebrow over the title.
  ///
  /// In en, this message translates to:
  /// **'In Profile'**
  String get profileTipEyebrow;

  /// Time stamp on the mock lock-screen notification, as iOS shows for one that just arrived.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get notifPreNow;

  /// Profile tip: one short line under the title saying the three things shown can be changed in Profile.
  ///
  /// In en, this message translates to:
  /// **'All of this, yours to change in Profile.'**
  String get profileTipShort;

  /// Profile tip: one-word label under the subject discs.
  ///
  /// In en, this message translates to:
  /// **'Subjects'**
  String get profileTipSubjects;

  /// Profile tip: one-word label under the skill badges.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get profileTipSkills;

  /// Profile tip: one-word label under the reminder time.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get profileTipReminder;

  /// Profile, arriving from the Profile tip: title of the slim self-dismissing line at the top saying this is where the app is tuned.
  ///
  /// In en, this message translates to:
  /// **'Here\'s where you tune Astute'**
  String get profileGuideTitle;

  /// Profile, arriving from the Profile tip: one line under the title pointing at the subjects and skills lit below, and at the reminder, behind the gear at the top of the page.
  ///
  /// In en, this message translates to:
  /// **'Your subjects and skills below. Your reminder behind the gear.'**
  String get profileGuideLine;

  /// Profile, arriving from the Profile tip: accessibility label of the button that closes the line at the top.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get profileGuideClose;

  /// Explore, Learn section: learnTitle
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get learnTitle;

  /// Explore, Learn section: learnLine
  ///
  /// In en, this message translates to:
  /// **'From ten minutes to an hour: pick by the time you have.'**
  String get learnLine;

  /// Explore, Learn section: learnMiniTitle
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get learnMiniTitle;

  /// Explore, Learn section: learnMiniLine
  ///
  /// In en, this message translates to:
  /// **'One theme in ten cards, easy to hard.'**
  String get learnMiniLine;

  /// Explore, Learn section: learnMiniDuration
  ///
  /// In en, this message translates to:
  /// **'10 cards · ~10 min'**
  String get learnMiniDuration;

  /// Explore, Learn section: learnLevel
  ///
  /// In en, this message translates to:
  /// **'Level {n}'**
  String learnLevel(int n);

  /// Explore, Learn section: learnCoursesTitle
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get learnCoursesTitle;

  /// Explore, Learn section: learnCoursesLine
  ///
  /// In en, this message translates to:
  /// **'Long lessons to read, listen to and watch.'**
  String get learnCoursesLine;

  /// Explore, Learn section: learnCourseDuration
  ///
  /// In en, this message translates to:
  /// **'{n} lessons · {minutes} min'**
  String learnCourseDuration(int n, int minutes);

  /// Explore, Learn section: learnBooksTitle
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get learnBooksTitle;

  /// Explore, Learn section: learnBooksLine
  ///
  /// In en, this message translates to:
  /// **'A whole book in about 15 minutes.'**
  String get learnBooksLine;

  /// Explore, Learn section: learnBookDuration
  ///
  /// In en, this message translates to:
  /// **'~15 min · read or listen'**
  String get learnBookDuration;

  /// Explore, Learn section: learnContinueCourse
  ///
  /// In en, this message translates to:
  /// **'Continue with the course'**
  String get learnContinueCourse;

  /// Explore, Learn section: learnSeeAll
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get learnSeeAll;

  /// Explore, Learn section: learnMiniKicker
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get learnMiniKicker;

  /// Explore, Learn section: learnCourseKicker
  ///
  /// In en, this message translates to:
  /// **'A course on this theme'**
  String get learnCourseKicker;

  /// Drawn cover corner label: coverMiniLabel
  ///
  /// In en, this message translates to:
  /// **'Course · {n} cards'**
  String coverMiniLabel(int n);

  /// Drawn cover corner label: coverCourseLabel
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get coverCourseLabel;

  /// Shown on the glass card while Apple or Google sign-in runs
  ///
  /// In en, this message translates to:
  /// **'Signing you in with {method}…'**
  String signingInWithMethod(String method);

  /// No description provided for @signInVeilDone.
  ///
  /// In en, this message translates to:
  /// **'You’re in'**
  String get signInVeilDone;

  /// No description provided for @signInVeilLine.
  ///
  /// In en, this message translates to:
  /// **'Keeping your days safe'**
  String get signInVeilLine;

  /// Small link on a true-or-false answered on Explore: opens the card for the explanation.
  ///
  /// In en, this message translates to:
  /// **'Why'**
  String get tfWhy;

  /// Verdict when the reader's true-or-false call was right.
  ///
  /// In en, this message translates to:
  /// **'Right.'**
  String get tfRightShort;

  /// Verdict when it was wrong. {side} is the right side, True or False.
  ///
  /// In en, this message translates to:
  /// **'It\'s {side}.'**
  String tfWrongShort(String side);

  /// Today's challenge, before it is played: the head on its card at the top of Explore. Short; says the game in one breath.
  ///
  /// In en, this message translates to:
  /// **'Five questions. Five subjects. One score.'**
  String get fiveIntroHead;

  /// Today's challenge, before it is played: the line under the head, what to do and what comes at the end (the score set among today's players).
  ///
  /// In en, this message translates to:
  /// **'The same five for everyone today. Answer, lock it in, and see where you stand.'**
  String get fiveIntroLine;

  /// Today's challenge: how long a play takes, beside a clock.
  ///
  /// In en, this message translates to:
  /// **'About 2 min'**
  String get fiveIntroMinutes;

  /// Today's challenge: the most points the five are worth, beside a trophy.
  ///
  /// In en, this message translates to:
  /// **'{max} points'**
  String fiveIntroPoints(int max);

  /// Today's challenge: how many people have played it so far today.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 player so far} other{{n} players so far}}'**
  String fiveIntroPlayers(int n);

  /// Today's challenge: how many days in a row the reader has played the day's games.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day in a row} other{{n} days in a row}}'**
  String fiveIntroStreak(int n);

  /// Today's challenge: the button that starts it. One short verb.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get fiveStart;

  /// Today's challenge, half played: the button that goes back to it, and the question the reader is on.
  ///
  /// In en, this message translates to:
  /// **'Carry on · {n} of {total}'**
  String fiveResume(int n, int total);

  /// Today's challenge, finished: one line over the result, by how many of the five were right (0 to 5, as digits). Warm, never mocking.
  ///
  /// In en, this message translates to:
  /// **'{right, select, 0{A tough five today.} 1{One right. Tomorrow brings five more.} 2{Two right. Not bad at all.} 3{Three right. Solid.} 4{Four right. Sharp.} 5{All five. Flawless.} other{{right} right.}}'**
  String fiveVerdict(String right);

  /// Today's challenge, finished: the small link on the result card that opens the five again question by question, with the spread of today's scores. One short verb.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get fiveReview;

  /// Today's challenge being played: what the running score beside the progress is, for a screen reader.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get fiveScore;

  /// Paywall comparison, Free column: on the free plan only the first n cards of each mini-course and book open. Very short (fits ~60pt).
  ///
  /// In en, this message translates to:
  /// **'First {n}'**
  String paywallFreeFirst(int n);

  /// The name of the daily crossword made from the day's news, on its tile among Explore's challenges.
  ///
  /// In en, this message translates to:
  /// **'The day\'s crossword'**
  String get xwTitle;

  /// The daily crossword's short name on its small tile among Explore's challenges: one or two words.
  ///
  /// In en, this message translates to:
  /// **'Crossword'**
  String get xwTile;

  /// The skill the daily crossword trains, in small capitals on its tile.
  ///
  /// In en, this message translates to:
  /// **'Recall'**
  String get xwSkill;

  /// A quiet line on the crossword's tile.
  ///
  /// In en, this message translates to:
  /// **'Today\'s news, in a small grid.'**
  String get xwAsks;

  /// The daily crossword: Rules.
  ///
  /// In en, this message translates to:
  /// **'A small crossword made each morning from the day\'s news: every answer is a word from one of the stories, and every clue is the story\'s own sentence. It measures how much of what you read stays with you.'**
  String get xwRules;

  /// The daily crossword: How.
  ///
  /// In en, this message translates to:
  /// **'Answers are four to eight letters, without spaces or accents.'**
  String get xwHow;

  /// The daily crossword: MadeFrom.
  ///
  /// In en, this message translates to:
  /// **'Made from'**
  String get xwMadeFrom;

  /// The daily crossword: Evergreen.
  ///
  /// In en, this message translates to:
  /// **'Today\'s news is thin, so today\'s grid is made of things that stay true.'**
  String get xwEvergreen;

  /// The daily crossword: WordCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 word} other{{count} words}}'**
  String xwWordCount(int count);

  /// The daily crossword: StoryCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 story} other{{count} stories}}'**
  String xwStoryCount(int count);

  /// The daily crossword: Across.
  ///
  /// In en, this message translates to:
  /// **'Across'**
  String get xwAcross;

  /// The daily crossword: Down.
  ///
  /// In en, this message translates to:
  /// **'Down'**
  String get xwDown;

  /// A clue's label in the crossword: its number and direction, e.g. '3 Across'.
  ///
  /// In en, this message translates to:
  /// **'{number} {direction}'**
  String xwClueHead(int number, String direction);

  /// The daily crossword: Clues.
  ///
  /// In en, this message translates to:
  /// **'Clues'**
  String get xwClues;

  /// The daily crossword: Reveal.
  ///
  /// In en, this message translates to:
  /// **'Reveal'**
  String get xwReveal;

  /// Accessibility label of the crossword's Reveal button: it opens a choice of a letter, a word or the grid.
  ///
  /// In en, this message translates to:
  /// **'Reveal a letter, a word or the grid'**
  String get xwRevealHint;

  /// The daily crossword: Delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get xwDelete;

  /// The daily crossword: Prev.
  ///
  /// In en, this message translates to:
  /// **'Previous clue'**
  String get xwPrev;

  /// The daily crossword: Next.
  ///
  /// In en, this message translates to:
  /// **'Next clue'**
  String get xwNext;

  /// The daily crossword: the button that marks wrong letters without showing the answers.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get xwCheck;

  /// Accessibility label of the crossword's Check button: it opens a choice of a letter, a word or the grid.
  ///
  /// In en, this message translates to:
  /// **'Check a letter, a word or the grid'**
  String get xwCheckHint;

  /// The crossword's Check sheet: what checking does.
  ///
  /// In en, this message translates to:
  /// **'Wrong letters are marked. The answers stay hidden.'**
  String get xwCheckLine;

  /// The crossword's Reveal sheet: revealing is counted in the result.
  ///
  /// In en, this message translates to:
  /// **'Each letter shown is counted.'**
  String get xwRevealLine;

  /// Check/Reveal sheet choice: the square in hand.
  ///
  /// In en, this message translates to:
  /// **'This letter'**
  String get xwThisLetter;

  /// Check/Reveal sheet choice: the word in hand.
  ///
  /// In en, this message translates to:
  /// **'This word'**
  String get xwThisWord;

  /// Check/Reveal sheet choice: the whole crossword grid.
  ///
  /// In en, this message translates to:
  /// **'The whole grid'**
  String get xwWholeGrid;

  /// Under a crossword grid that is full but not right: how many letters are wrong (they are marked).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Not quite: 1 letter is off.} other{Not quite: {count} letters are off.}}'**
  String xwOff(int count);

  /// After a check in the crossword: how many of the checked letters are wrong.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 letter is off.} other{{count} letters are off.}}'**
  String xwCheckOff(int count);

  /// After a check in the crossword: every checked letter is right.
  ///
  /// In en, this message translates to:
  /// **'All right so far.'**
  String get xwCheckFine;

  /// After a check in the crossword: the checked squares are all empty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to check yet.'**
  String get xwCheckEmpty;

  /// The crossword's result: how many wrong letters a check (or a full but wrong grid) pointed out.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 wrong letter was pointed out.} other{{count} wrong letters were pointed out.}}'**
  String xwChecked(int count);

  /// Accessibility: appended to a crossword square's label when its letter is marked wrong.
  ///
  /// In en, this message translates to:
  /// **'marked wrong'**
  String get xwMarked;

  /// The crossword's result: how long it took, e.g. 'Solved in 3:42'.
  ///
  /// In en, this message translates to:
  /// **'Solved in {time}'**
  String xwSolved(String time);

  /// The daily crossword: Clean.
  ///
  /// In en, this message translates to:
  /// **'Every square your own.'**
  String get xwClean;

  /// The daily crossword: FromNews.
  ///
  /// In en, this message translates to:
  /// **'Every word was in today\'s news.'**
  String get xwFromNews;

  /// The daily crossword: Helped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Solved, with 1 letter shown.} other{Solved, with {count} letters shown.}}'**
  String xwHelped(int count);

  /// The daily crossword: Time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get xwTime;

  /// The daily crossword: Shown.
  ///
  /// In en, this message translates to:
  /// **'Letters shown'**
  String get xwShown;

  /// The daily crossword: Words.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get xwWords;

  /// The daily crossword: Stories.
  ///
  /// In en, this message translates to:
  /// **'The stories in it'**
  String get xwStories;

  /// What a screen reader says for one square of the crossword.
  ///
  /// In en, this message translates to:
  /// **'Row {row}, column {column}, {letter}'**
  String xwSquare(int row, int column, String letter);

  /// The daily crossword: Empty.
  ///
  /// In en, this message translates to:
  /// **'empty'**
  String get xwEmpty;

  /// News page: Title of the compact section with the week's highlights, under today's news.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get newsWeek;

  /// News page: Title of the weekly recap page.
  ///
  /// In en, this message translates to:
  /// **'The week in news'**
  String get newsWeekTitle;

  /// Weekly recap: Headline summary at the top; {n} is how long the spoken briefing takes.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Your week in a minute} other{Your week in {n} minutes}}'**
  String newsWeekInMinutes(int n);

  /// Weekly recap: How many stories the week had and in how many themes they are grouped.
  ///
  /// In en, this message translates to:
  /// **'{stories, plural, =1{1 story} other{{stories} stories}} in {themes, plural, =1{1 theme} other{{themes} themes}}'**
  String newsWeekCount(int stories, int themes);

  /// Weekly recap: Shown when the week is not yet complete; {n} is how many days of news it holds.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day of news so far} other{{n} days of news so far}}'**
  String newsWeekSoFar(int n);

  /// Weekly recap: Button that reads the whole recap aloud as one briefing.
  ///
  /// In en, this message translates to:
  /// **'Listen to the briefing'**
  String get newsWeekListen;

  /// Weekly recap: Spoken first line of the audio briefing.
  ///
  /// In en, this message translates to:
  /// **'Your week in the news.'**
  String get newsWeekIntro;

  /// Weekly recap: Spoken last line of the audio briefing.
  ///
  /// In en, this message translates to:
  /// **'That was your week. Every story is in the app whenever you want more.'**
  String get newsWeekOutro;

  /// Weekly recap: Title when the week has no news yet.
  ///
  /// In en, this message translates to:
  /// **'Your week is still being written'**
  String get newsWeekEmptyTitle;

  /// Weekly recap: Text when the week has no news yet.
  ///
  /// In en, this message translates to:
  /// **'Each morning\'s paper adds to it. Come back in a day or two for the whole week, told in a few minutes.'**
  String get newsWeekEmptyBody;

  /// Weekly recap: Small heading over the week's top headlines.
  ///
  /// In en, this message translates to:
  /// **'The biggest stories'**
  String get newsWeekTop;

  /// News page: Link from the week's section to the full recap.
  ///
  /// In en, this message translates to:
  /// **'Read the recap'**
  String get newsWeekOpen;

  /// Today: the kind line on the cover of a card that is a true story, played full screen in frames.
  ///
  /// In en, this message translates to:
  /// **'Story · {n} frames'**
  String storyCardKind(int n);

  /// Today: how a story card is opened, at the foot of its cover.
  ///
  /// In en, this message translates to:
  /// **'Tap to play'**
  String get storyCardPlay;

  /// Today: the chip on the cover of a card the server shows on the whole screen. Short.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get todayCoverFull;

  /// Today: the chip on the cover of a card the server plays as a story. One word.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get todayCoverStory;

  /// Today: the button on a cover that opens the card on the whole screen. One word.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get todayCoverStart;

  /// Today: the button on a cover that plays a film. One word.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get todayCoverPlay;

  /// Today: what a screen reader says a tap on a card's cover does.
  ///
  /// In en, this message translates to:
  /// **'Opens full screen'**
  String get todayCoverHint;

  /// Today: the button under a card opened on the whole screen, once it is read: back to the day, the card goes on.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get todayFullContinue;

  /// Audio player: eyebrow over the title while something plays.
  ///
  /// In en, this message translates to:
  /// **'PLAYING'**
  String get playerPlaying;

  /// Small caps over the player queue while a voice is being prepared.
  ///
  /// In en, this message translates to:
  /// **'PREPARING'**
  String get playerPreparing;

  /// Small caps over the player queue while paused.
  ///
  /// In en, this message translates to:
  /// **'PAUSED'**
  String get playerPaused;

  /// Small caps at the head of the card that resumes a voice course.
  ///
  /// In en, this message translates to:
  /// **'CONTINUE LISTENING'**
  String get playerContinueListening;

  /// Audio player: eyebrow when playing from the reader's queue.
  ///
  /// In en, this message translates to:
  /// **'PLAYING FROM YOUR QUEUE'**
  String get playerPlayingFromQueue;

  /// Audio player: eyebrow when playing a course's lessons.
  ///
  /// In en, this message translates to:
  /// **'PLAYING FROM COURSE'**
  String get playerPlayingFromCourse;

  /// Audio player: label under the playback speed control.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get playerSpeed;

  /// Audio player: label under the sleep timer control when no timer is set.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get playerSleep;

  /// Label above the question after a chapter of a book summary that asks how the reader would apply the idea.
  ///
  /// In en, this message translates to:
  /// **'Use it'**
  String get sharpenCheckEyebrow;

  /// Said after the right answer to an apply-it question.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get sharpenCheckRight;

  /// Said after a wrong answer to an apply-it question; the reason follows.
  ///
  /// In en, this message translates to:
  /// **'Not quite'**
  String get sharpenCheckNotQuite;

  /// Label above the one practical exercise of a book.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get sharpenExerciseEyebrow;

  /// Button: accept the book's exercise for this week.
  ///
  /// In en, this message translates to:
  /// **'I\'ll do it'**
  String get sharpenExerciseTake;

  /// Shown once the exercise is accepted.
  ///
  /// In en, this message translates to:
  /// **'On your list this week'**
  String get sharpenExerciseTaken;

  /// Button: the reader did the exercise.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get sharpenExerciseDone;

  /// Shown once the exercise is marked done.
  ///
  /// In en, this message translates to:
  /// **'Done. Well kept.'**
  String get sharpenExerciseDoneSaid;

  /// Title of the box at the end of a book where the reader keeps one line.
  ///
  /// In en, this message translates to:
  /// **'What you take away'**
  String get sharpenTakeawayTitle;

  /// Under the takeaway title.
  ///
  /// In en, this message translates to:
  /// **'Pick a line or write your own. It stays in your profile.'**
  String get sharpenTakeawayLine;

  /// Hint in the field to write one's own takeaway.
  ///
  /// In en, this message translates to:
  /// **'In your own words'**
  String get sharpenTakeawayHint;

  /// Button: save the takeaway.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get sharpenTakeawayKeep;

  /// Shown once the takeaway is saved.
  ///
  /// In en, this message translates to:
  /// **'Kept in your profile'**
  String get sharpenTakeawayKept;

  /// Label on a review question that comes back days after a book is finished. title is the book.
  ///
  /// In en, this message translates to:
  /// **'Back from {title}'**
  String sharpenReviewEyebrow(String title);

  /// Profile heading over the lines kept from books.
  ///
  /// In en, this message translates to:
  /// **'What you took away'**
  String get sharpenTakeawaysProfile;

  /// Paywall: paywallTrustLine
  ///
  /// In en, this message translates to:
  /// **'Cancel before {date} and pay nothing'**
  String paywallTrustLine(String date);

  /// Paywall: paywallRemindNote
  ///
  /// In en, this message translates to:
  /// **'We’ll remind you 2 days before your trial ends'**
  String get paywallRemindNote;

  /// Paywall: paywallGetTitle
  ///
  /// In en, this message translates to:
  /// **'What you get'**
  String get paywallGetTitle;

  /// Paywall: paywallFaqTitle
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get paywallFaqTitle;

  /// Paywall: paywallFaqIncludeQ
  ///
  /// In en, this message translates to:
  /// **'What does Astute+ include?'**
  String get paywallFaqIncludeQ;

  /// The answer to paywallFaqIncludeQ. Everything Astute+ gives, in short sentences. The cards themselves are in English for now, whatever the app's language.
  ///
  /// In en, this message translates to:
  /// **'All five cards chosen for you. An AI assistant that explains any card, then tests you. Every course. The books in 15 minutes each, to read or listen to. A weekly note on where you slip.'**
  String get paywallFaqIncludeA;

  /// Paywall: paywallFaqRefundQ
  ///
  /// In en, this message translates to:
  /// **'Can I get a refund?'**
  String get paywallFaqRefundQ;

  /// The answer to paywallFaqRefundQ. Apple alone decides on an iPhone; on Android Google does, and we can refund too.
  ///
  /// In en, this message translates to:
  /// **'On iPhone, ask Apple: it decides. On Android, ask Google, or write to us.'**
  String get paywallFaqRefundA;

  /// Paywall: paywallFaqForgetQ
  ///
  /// In en, this message translates to:
  /// **'What if I forget to cancel?'**
  String get paywallFaqForgetQ;

  /// Paywall: paywallFaqForgetA
  ///
  /// In en, this message translates to:
  /// **'If your phone lets Astute send notifications, we remind you two days before a free trial ends. If you’re charged anyway, you can still ask Apple or Google for a refund.'**
  String get paywallFaqForgetA;

  /// Paywall: paywallFaqCancelQ
  ///
  /// In en, this message translates to:
  /// **'How do I cancel?'**
  String get paywallFaqCancelQ;

  /// Paywall: paywallFaqCancelA
  ///
  /// In en, this message translates to:
  /// **'Any time, in your store’s subscriptions: on iPhone in Settings, under your name, then Subscriptions; on Android in the Play Store, under Payments & subscriptions. Or in the app: Profile → Settings → Manage subscription.'**
  String get paywallFaqCancelA;

  /// Paywall: paywallFaqBeginnerQ
  ///
  /// In en, this message translates to:
  /// **'Is it for beginners?'**
  String get paywallFaqBeginnerQ;

  /// Paywall: paywallFaqBeginnerA
  ///
  /// In en, this message translates to:
  /// **'Yes. The cards start at your level and follow how you answer, and every card explains itself. No background needed.'**
  String get paywallFaqBeginnerA;

  /// Paywall: paywallFaqMissQ
  ///
  /// In en, this message translates to:
  /// **'What if I miss a day?'**
  String get paywallFaqMissQ;

  /// Paywall: paywallFaqMissA
  ///
  /// In en, this message translates to:
  /// **'Nothing is lost. The days you read stay there to open again, and tomorrow’s cards are waiting. There’s nothing to catch up on.'**
  String get paywallFaqMissA;

  /// No description provided for @paywallReviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'What readers say'**
  String get paywallReviewsTitle;

  /// No description provided for @paywallReviewSource.
  ///
  /// In en, this message translates to:
  /// **'Google Play'**
  String get paywallReviewSource;

  /// Under a quoted review shown translated. language is the original language name, in the app language.
  ///
  /// In en, this message translates to:
  /// **'Translated from {language}'**
  String paywallReviewTranslated(String language);

  /// No description provided for @paywallLangItalian.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get paywallLangItalian;

  /// No description provided for @paywallTlToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get paywallTlToday;

  /// No description provided for @paywallTlTodayLine.
  ///
  /// In en, this message translates to:
  /// **'Full access: every card, course and book unlocked'**
  String get paywallTlTodayLine;

  /// No description provided for @paywallTlRemindLine.
  ///
  /// In en, this message translates to:
  /// **'We remind you'**
  String get paywallTlRemindLine;

  /// No description provided for @paywallTlAlmostLine.
  ///
  /// In en, this message translates to:
  /// **'Your trial is almost over'**
  String get paywallTlAlmostLine;

  /// No description provided for @paywallTlStartLine.
  ///
  /// In en, this message translates to:
  /// **'Your plan starts, unless you cancelled at least 24 hours before'**
  String get paywallTlStartLine;

  /// Paywall headline: the reader is sharper by a month eight weeks from today. month is the month's name, painted.
  ///
  /// In en, this message translates to:
  /// **'Sharper by {month}'**
  String paywallHeroTitle(String month);

  /// Under the paywall headline: the reader's top subjects and five cards a day.
  ///
  /// In en, this message translates to:
  /// **'Your plan: {subjects} · 5 cards a day'**
  String paywallHeroPlan(String subjects);

  /// Under the paywall headline when the reader picked no subjects.
  ///
  /// In en, this message translates to:
  /// **'Your plan: 5 cards a day, at your level'**
  String get paywallHeroPlanPlain;

  /// Paywall pill: date eight weeks from today.
  ///
  /// In en, this message translates to:
  /// **'Finish your path by {date}'**
  String paywallFinishBy(String date);

  /// Paywall monthly plan row, under its name.
  ///
  /// In en, this message translates to:
  /// **'billed every month'**
  String get paywallBilledMonthly;

  /// Beside a tick, over the button, during a free trial: {date} is the day the plan starts; Apple asks for the cancellation at least 24 hours before it.
  ///
  /// In en, this message translates to:
  /// **'Cancel 24 hours before {date}, pay nothing'**
  String paywallCancelBefore(String date);

  /// Paywall button with a free trial; price is zero in the store's currency.
  ///
  /// In en, this message translates to:
  /// **'Try for {price}'**
  String paywallTryFor(String price);

  /// Paywall button without a free trial.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get paywallContinue;

  /// Paywall section heading over the trial timeline.
  ///
  /// In en, this message translates to:
  /// **'How your free trial works'**
  String get paywallTrialHowTitle;

  /// Paywall section heading: free plan against Astute+.
  ///
  /// In en, this message translates to:
  /// **'Free vs Astute+'**
  String get paywallCompareTitle;

  /// Paywall comparison table: the free plan's column.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get paywallCompareFree;

  /// Paywall comparison row: five daily cards, on both plans.
  ///
  /// In en, this message translates to:
  /// **'Five cards a day'**
  String get paywallCompareDaily;

  /// Paywall comparison row: the free book of the week, on both plans.
  ///
  /// In en, this message translates to:
  /// **'This week’s books'**
  String get paywallCompareWeekly;

  /// Reader's Library (Profile and Explore books): libraryTitle
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryTitle;

  /// Under Library in Profile: how many books are the reader's.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 book} other{{n} books}}'**
  String libraryBooks(int n);

  /// Reader's Library (Profile and Explore books): libraryMyList
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get libraryMyList;

  /// Reader's Library (Profile and Explore books): libraryStarted
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get libraryStarted;

  /// Reader's Library (Profile and Explore books): libraryFinished
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get libraryFinished;

  /// Reader's Library (Profile and Explore books): libraryEmptyMyList
  ///
  /// In en, this message translates to:
  /// **'Save a book from its page to read it later.'**
  String get libraryEmptyMyList;

  /// Reader's Library (Profile and Explore books): libraryEmptyStarted
  ///
  /// In en, this message translates to:
  /// **'Books you begin show up here.'**
  String get libraryEmptyStarted;

  /// Reader's Library (Profile and Explore books): libraryEmptyFinished
  ///
  /// In en, this message translates to:
  /// **'Books you read to the end show up here.'**
  String get libraryEmptyFinished;

  /// Reader's Library (Profile and Explore books): libraryBrowseBooks
  ///
  /// In en, this message translates to:
  /// **'Browse the books'**
  String get libraryBrowseBooks;

  /// Reader's Library (Profile and Explore books): libraryProfileValue
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Your books and cards} =1{1 book on your list} other{{n} books on your list}}'**
  String libraryProfileValue(int n);

  /// Reader's Library (Profile and Explore books): bookAddToList
  ///
  /// In en, this message translates to:
  /// **'Save to my list'**
  String get bookAddToList;

  /// Reader's Library (Profile and Explore books): bookRemoveFromList
  ///
  /// In en, this message translates to:
  /// **'Remove from my list'**
  String get bookRemoveFromList;

  /// Reader's Library (Profile and Explore books): bookAddedToList
  ///
  /// In en, this message translates to:
  /// **'Saved to your list'**
  String get bookAddedToList;

  /// Reader's Library (Profile and Explore books): bookRemovedFromList
  ///
  /// In en, this message translates to:
  /// **'Removed from your list'**
  String get bookRemovedFromList;

  /// Subject journey page / Explore entry.
  ///
  /// In en, this message translates to:
  /// **'Your {subject} journey'**
  String sjKicker(String subject);

  /// Subject journey page / Explore entry.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{idea learned in {subject}} other{ideas learned in {subject}}}'**
  String sjIdeasIn(int n, String subject);

  /// Subject journey page / Explore entry.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get sjRight;

  /// Subject journey page / Explore entry.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get sjThisWeek;

  /// Subject journey page / Explore entry.
  ///
  /// In en, this message translates to:
  /// **'To review'**
  String get sjToReview;

  /// Subject journey page / Explore entry.
  ///
  /// In en, this message translates to:
  /// **'Your last eight weeks'**
  String get sjWeeks;

  /// Subject journey page / Explore entry.
  ///
  /// In en, this message translates to:
  /// **'Ideas learned each week'**
  String get sjWeeksLine;

  /// Subject journey page / Explore entry.
  ///
  /// In en, this message translates to:
  /// **'Read a few {subject} cards and your weeks fill in here.'**
  String sjWeeksEmpty(String subject);

  /// Subject journey page / Explore entry.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} lessons'**
  String sjLessons(int done, int total);

  /// Subject journey page / Explore entry.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get sjContinue;

  /// Subject journey page / Explore entry.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get sjFinished;

  /// Subject journey page / Explore entry.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One idea to review} other{{n} ideas to review}}'**
  String sjReviewDue(int n);

  /// Subject journey page / Explore entry.
  ///
  /// In en, this message translates to:
  /// **'Answer them again before they fade.'**
  String get sjReviewLine;

  /// Subject journey page / Explore entry.
  ///
  /// In en, this message translates to:
  /// **'See your whole {subject} journey'**
  String sjLockedTitle(String subject);

  /// Under the locked page's title: what Astute+ opens in a subject (its path's steps, their accuracy, their weeks, what to review). {subject} is its name.
  ///
  /// In en, this message translates to:
  /// **'Every step of the path, your accuracy, your weeks, and what to review before it fades. All of it in {subject}.'**
  String sjLockedLine(String subject);

  /// Subject journey page / Explore entry.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Astute+'**
  String get sjUnlock;

  /// Courses, the page of every subject: the line under its title, how many subjects and courses.
  ///
  /// In en, this message translates to:
  /// **'{subjects} subjects · {courses} courses'**
  String coursesIndexLine(int subjects, int courses);

  /// Courses, a subject's row: how many courses it holds and their lessons, before any is begun.
  ///
  /// In en, this message translates to:
  /// **'{courses, plural, =1{One course} other{{courses} courses}} · {lessons} lessons'**
  String coursesSubjectLine(int courses, int lessons);

  /// Voice limit sheet: small label above the title, naming listening (news and lessons read aloud).
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get voiceLimitEyebrow;

  /// Voice limit sheet, free plan: title when the reader has used the stories and lessons they may hear today.
  ///
  /// In en, this message translates to:
  /// **'That\'s today\'s free listening'**
  String get voiceLimitFreeTitle;

  /// Voice limit sheet, free plan: why, and that Astute+ keeps listening going.
  ///
  /// In en, this message translates to:
  /// **'The free plan reads a few stories and lessons aloud each day. With Astute+ you can keep listening.'**
  String get voiceLimitFreeBody;

  /// Voice limit sheet, free plan: button opening Astute+.
  ///
  /// In en, this message translates to:
  /// **'Keep listening with Astute+'**
  String get voiceLimitFreeAction;

  /// Voice limit sheet, free plan: button closing the sheet.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get voiceLimitNotNow;

  /// Voice limit sheet, Astute+: title when an Astute+ reader has used the day's listening.
  ///
  /// In en, this message translates to:
  /// **'That\'s plenty of listening for today'**
  String get voiceLimitPlusTitle;

  /// Voice limit sheet, Astute+: when listening comes back. {when} is voiceLimitAtTime or voiceLimitTomorrowAt.
  ///
  /// In en, this message translates to:
  /// **'Listening is back {when}. Everything is still here to read.'**
  String voiceLimitPlusBody(String when);

  /// Voice limit sheet: later today, at a time ({time}, e.g. 4:00 PM). Goes into voiceLimitPlusBody.
  ///
  /// In en, this message translates to:
  /// **'at {time}'**
  String voiceLimitAtTime(String time);

  /// Voice limit sheet: tomorrow, at a time ({time}, e.g. 01:00). Goes into voiceLimitPlusBody.
  ///
  /// In en, this message translates to:
  /// **'tomorrow at {time}'**
  String voiceLimitTomorrowAt(String time);

  /// Voice limit sheet: button closing the sheet.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get voiceLimitOk;

  /// Voice sheet: title when a story or lesson cannot be read aloud right now.
  ///
  /// In en, this message translates to:
  /// **'Listening isn\'t available right now'**
  String get voiceUnavailableTitle;

  /// Voice sheet: calm line under voiceUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Try again in a little while. Every story and lesson is here to read meanwhile.'**
  String get voiceUnavailableBody;

  /// Voice sheet: title when the phone could not reach the server (offline, or the connection timed out).
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach Astute right now'**
  String get voiceOfflineTitle;

  /// Voice sheet: line under voiceOfflineTitle, what to do.
  ///
  /// In en, this message translates to:
  /// **'Check your connection, then tap play again.'**
  String get voiceOfflineBody;

  /// Voice sheet: title when this network connection's listening for the day is used up; back tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Listening is back tomorrow'**
  String get voiceTomorrowTitle;

  /// Voice sheet: line under voiceTomorrowTitle.
  ///
  /// In en, this message translates to:
  /// **'This connection has had a lot of listening today. Every story and lesson is here to read meanwhile.'**
  String get voiceTomorrowBody;

  /// Courses page, when no course is published yet: the title.
  ///
  /// In en, this message translates to:
  /// **'Courses are on their way'**
  String get coursesEmptyTitle;

  /// Courses page, when no course is published yet: the line under coursesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Long courses to read and listen to are being written. The courses and the books are ready now.'**
  String get coursesEmptyLine;

  /// A lesson of a course: the small heading over its sources, at the end of the lesson.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get lessonSources;

  /// Courses: a lesson that is read (its kind).
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get lessonKindRead;

  /// Courses: a lesson that is listened to.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get lessonKindListen;

  /// Courses: a lesson that is watched.
  ///
  /// In en, this message translates to:
  /// **'Watch'**
  String get lessonKindWatch;

  /// Courses: how many courses.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 course} other{{n} courses}}'**
  String coursesCount(int n);

  /// Courses: how many lessons.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 lesson} other{{n} lessons}}'**
  String lessonsCount(int n);

  /// A course: how many parts it has.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 part} other{{n} parts}}'**
  String partsCount(int n);

  /// Courses: lessons done out of all.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} lessons done'**
  String lessonsDoneOf(int done, int total);

  /// A course head: lessons done out of all, short.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String doneOf(int done, int total);

  /// A duration in whole hours.
  ///
  /// In en, this message translates to:
  /// **'{h} h'**
  String hoursLabel(int h);

  /// A duration in hours and minutes.
  ///
  /// In en, this message translates to:
  /// **'{h} h {m} min'**
  String hoursMinutesLabel(int h, int m);

  /// A course: the button to begin it.
  ///
  /// In en, this message translates to:
  /// **'Start the course'**
  String get courseStart;

  /// A finished course: the button to go through it again.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get courseStartAgain;

  /// A course begun: the button that continues at lesson n.
  ///
  /// In en, this message translates to:
  /// **'Continue · Lesson {n}'**
  String courseContinueLesson(int n);

  /// A course begun: play the lessons still to come.
  ///
  /// In en, this message translates to:
  /// **'Listen to the rest'**
  String get courseListenRest;

  /// A course: play all its lessons.
  ///
  /// In en, this message translates to:
  /// **'Listen to the course'**
  String get courseListenAll;

  /// A course: the label over part n (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Part {n}'**
  String coursePart(int n);

  /// Screen reader: a lesson row.
  ///
  /// In en, this message translates to:
  /// **'{title}, lesson {n}'**
  String lessonNumberA11y(String title, int n);

  /// Screen reader: appended to a lesson row that is done.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get lessonDoneA11y;

  /// Screen reader: appended to a lesson row that is locked.
  ///
  /// In en, this message translates to:
  /// **'locked'**
  String get lessonLockedA11y;

  /// A course: message when a locked lesson is tapped.
  ///
  /// In en, this message translates to:
  /// **'Finish the lesson before this one first.'**
  String get lessonLockedFirst;

  /// A lesson page: where it is in the course (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Lesson {n} of {total}'**
  String lessonOfTotal(int n, int total);

  /// A lesson page: the button on the last lesson.
  ///
  /// In en, this message translates to:
  /// **'Finish the course'**
  String get lessonFinishCourse;

  /// A lesson page: the button that marks it done and opens the next.
  ///
  /// In en, this message translates to:
  /// **'Done, next'**
  String get lessonDoneNext;

  /// A lesson page: the pill that reads it aloud.
  ///
  /// In en, this message translates to:
  /// **'Listen to this lesson'**
  String get lessonListen;

  /// Audio controls: skip forward 15 seconds.
  ///
  /// In en, this message translates to:
  /// **'Forward 15 seconds'**
  String get audioForward15;

  /// One line under the subscribe button on iPhone: the plan renews by itself, and where to cancel (the Settings app).
  ///
  /// In en, this message translates to:
  /// **'Renews automatically. Cancel any time in Settings.'**
  String get renewCancelIos;

  /// One line under the subscribe button on Android: the plan renews by itself, and where to cancel (Google Play).
  ///
  /// In en, this message translates to:
  /// **'Renews automatically. Cancel any time in Google Play.'**
  String get renewCancelAndroid;

  /// Explore: a shelf for one skill the reader picked in What you want to learn (cards, books and mini-courses for it). skill is the skill's name, as skillName gives it.
  ///
  /// In en, this message translates to:
  /// **'To learn: {skill}'**
  String learnForShelf(String skill);

  /// Explore: the line under a shelf for one skill the reader wants to learn.
  ///
  /// In en, this message translates to:
  /// **'Cards for what you want to learn.'**
  String get learnForLine;

  /// The books' library: the chip that narrows the shelf to the books recommended for the reader's own areas. Short.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get libraryForYou;

  /// Under the button of a subject's Today's three when its three were picked for this reader (no remote pick): replaces 'The same three for everyone today'.
  ///
  /// In en, this message translates to:
  /// **'Picked for you today. About a minute.'**
  String get threePicked;

  /// The small title of the top slot of a subject's page (or Explore) when it holds something other than three questions: one card, a story, a video, a link, or another number of questions. Short.
  ///
  /// In en, this message translates to:
  /// **'Today\'s pick'**
  String get slotTitle;

  /// Under the button of the top slot when its cards are the same for everyone today, and they are not three (or five).
  ///
  /// In en, this message translates to:
  /// **'The same for everyone today.'**
  String get slotSame;

  /// Under the button of the top slot when its cards were picked for this reader, and they are not three.
  ///
  /// In en, this message translates to:
  /// **'Picked for you today.'**
  String get slotPicked;

  /// The button on the top slot's cover that opens a card, or another part of the app. One word.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get slotOpen;

  /// The button on the top slot's cover that plays a video card. One word.
  ///
  /// In en, this message translates to:
  /// **'Watch'**
  String get slotWatch;

  /// Today's challenge before it is played, when the remote document sets another number of questions than five: the head on its card. n is the number of questions.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One question. One score.} other{{n} questions. One score.}}'**
  String slotHead(int n);

  /// The accessibility label of the small cross that puts away a message the server placed on a screen.
  ///
  /// In en, this message translates to:
  /// **'Hide this message'**
  String get messageHide;

  /// The button of a message from the server when the message gives no words of its own. One word.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get messageOpen;

  /// The quiet button under a message from the server shown as a sheet: closes it.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get messageNotNow;

  /// Accessibility label of the player's button that goes back 15 seconds.
  ///
  /// In en, this message translates to:
  /// **'Back 15 seconds'**
  String get playerBack15;

  /// Accessibility label of the player's button that goes forward 15 seconds.
  ///
  /// In en, this message translates to:
  /// **'Forward 15 seconds'**
  String get playerForward15;

  /// Accessibility label of the archive's search field.
  ///
  /// In en, this message translates to:
  /// **'Search every card'**
  String get archiveSearchEvery;

  /// On the back of an answered card, and over the panel it opens: how all the readers who answered this card answered it. Counted anonymously.
  ///
  /// In en, this message translates to:
  /// **'How readers answered'**
  String get crowdTitle;

  /// Over the same panel on a card of today's challenge: how everybody who played the same cards today answered this one.
  ///
  /// In en, this message translates to:
  /// **'How today\'s players answered'**
  String get crowdTodayTitle;

  /// Over the same panel on a debate card (Pick a side), where nothing is right or wrong: which side the other readers took.
  ///
  /// In en, this message translates to:
  /// **'What others say'**
  String get crowdSidesTitle;

  /// Large, at the top of the panel: the share of everybody who answered that got it right. pct is a whole number.
  ///
  /// In en, this message translates to:
  /// **'{pct}% got it right'**
  String crowdRight(int pct);

  /// Under it: how many answered, all readers. count is n already formatted with the language's digit grouping ('12,000').
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 answer} other{{count} answers}}'**
  String crowdAnswers(int n, String count);

  /// Under it, on today's challenge: how many played today. count is n formatted with digit grouping.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 player today} other{{count} players today}}'**
  String crowdPlayers(int n, String count);

  /// Under 'Too few answers yet to compare', when too few have answered a card for the breakdown to mean anything: how many have so far. count is n formatted.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 reader has answered so far.} other{{count} readers have answered so far.}}'**
  String crowdFewSoFar(int n, String count);

  /// A share in per cent, as the language writes one: '64%', '64 %'.
  ///
  /// In en, this message translates to:
  /// **'{pct}%'**
  String crowdPct(int pct);

  /// Beside the reader's own option or guess among everybody's. One short word.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get crowdYou;

  /// For screen readers, beside the option that is right.
  ///
  /// In en, this message translates to:
  /// **'Right answer'**
  String get crowdRightAnswer;

  /// Under the column of the right answer in the chart of everybody's guesses. One short word.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get crowdAnswerMark;

  /// Under the chart of everybody's numbers: the middle guess. value is a number with its unit.
  ///
  /// In en, this message translates to:
  /// **'Middle guess: {value}'**
  String crowdMedian(String value);

  /// Under the chart of everybody's guesses of a share: the average guess. value is a percentage.
  ///
  /// In en, this message translates to:
  /// **'Average guess: {value}'**
  String crowdAverage(String value);

  /// Large, at the top of the panel on a debate: the share of readers who took the same side as the reader. pct is a whole number.
  ///
  /// In en, this message translates to:
  /// **'{pct}% took your side'**
  String crowdSameSide(int pct);

  /// Under the left end of the chart of guesses: guesses far below the answer.
  ///
  /// In en, this message translates to:
  /// **'Too low'**
  String get crowdTooLow;

  /// Under the right end of the chart of guesses: guesses far above the answer.
  ///
  /// In en, this message translates to:
  /// **'Too high'**
  String get crowdTooHigh;

  /// Subject path: a level's node.
  ///
  /// In en, this message translates to:
  /// **'Level {n}'**
  String subjLevelNode(int n);

  /// Subject path: how far to the next level. A card read is 1 point, a right answer 2 more.
  ///
  /// In en, this message translates to:
  /// **'{n} points to level {next}'**
  String subjLevelToNext(int n, int next);

  /// Subject path: the button that narrows the cards to this subject.
  ///
  /// In en, this message translates to:
  /// **'Read {subject}'**
  String subjLevelRead(String subject);

  /// Subject path: under a level already passed.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get subjLevelDone;

  /// Level-up moment: the line over the title.
  ///
  /// In en, this message translates to:
  /// **'{subject}, level {n}'**
  String subjLevelUpLine(String subject, int n);

  /// Level-up moment: the title, with the tier name.
  ///
  /// In en, this message translates to:
  /// **'You\'re {tier}.'**
  String subjLevelUpTitle(String tier);

  /// Level-up moment: the button.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get subjLevelUpGo;

  /// Subject tier for levels 1-2.
  ///
  /// In en, this message translates to:
  /// **'Curious'**
  String get subjTier1;

  /// Subject tier for levels 3-4.
  ///
  /// In en, this message translates to:
  /// **'Keen'**
  String get subjTier2;

  /// Subject tier for levels 5-6.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get subjTier3;

  /// Subject tier for levels 7-8.
  ///
  /// In en, this message translates to:
  /// **'Scholar'**
  String get subjTier4;

  /// Subject tier for levels 9-10.
  ///
  /// In en, this message translates to:
  /// **'Master'**
  String get subjTier5;

  /// On a card, after the subject name: the reader's level in that subject. Short, capitals.
  ///
  /// In en, this message translates to:
  /// **'LV. {n}'**
  String cardLevelChip(int n);

  /// Day-end recap: over the title, the weekday and the cards of the day.
  ///
  /// In en, this message translates to:
  /// **'{day} · {n} cards'**
  String dayEndKicker(String day, int n);

  /// Day-end recap title when every card of the day was read. w is the count as a word key: three, four, five, six, or other with n.
  ///
  /// In en, this message translates to:
  /// **'{w, select, three{You read all three.} four{You read all four.} five{You read all five.} six{You read all six.} other{You read all {n}.}}'**
  String dayEndAll(String w, int n);

  /// Day-end recap title when not every card was read.
  ///
  /// In en, this message translates to:
  /// **'{read} of {n} cards read.'**
  String dayEndSome(int read, int n);

  /// Day-end recap: a subject row, its level.
  ///
  /// In en, this message translates to:
  /// **'lv. {n}'**
  String dayEndRowLevel(int n);

  /// Day-end recap: the next step, first line. A card read is 1 point, a right answer 2 more.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One more point in {subject}} other{{n} more points in {subject}}}'**
  String dayEndNextLine(int n, String subject);

  /// Day-end recap: the next step, second line, when the next level brings a new tier.
  ///
  /// In en, this message translates to:
  /// **'and you\'re {tier}.'**
  String dayEndNextTier(String tier);

  /// Day-end recap: the next step, second line.
  ///
  /// In en, this message translates to:
  /// **'and you reach level {n}.'**
  String dayEndNextLevel(int n);

  /// Day-end recap: the button.
  ///
  /// In en, this message translates to:
  /// **'See you tomorrow'**
  String get dayEndGo;

  /// Improving page: eyebrow in the first weeks.
  ///
  /// In en, this message translates to:
  /// **'Your first week'**
  String get improvingKickerFirst;

  /// Improving page: eyebrow later on.
  ///
  /// In en, this message translates to:
  /// **'These last days'**
  String get improvingKicker;

  /// Improving page title.
  ///
  /// In en, this message translates to:
  /// **'You\'re answering better in {subject}.'**
  String improvingTitle(String subject);

  /// Improving page title, across subjects.
  ///
  /// In en, this message translates to:
  /// **'You\'re answering better.'**
  String get improvingTitleAll;

  /// Improving page: after the big number.
  ///
  /// In en, this message translates to:
  /// **'out of 10'**
  String get improvingOutOf;

  /// Improving page: the chip, how much better since the first day of the span (a weekday).
  ///
  /// In en, this message translates to:
  /// **'+{n} since {day}'**
  String improvingDelta(int n, String day);

  /// Improving page: under the big number.
  ///
  /// In en, this message translates to:
  /// **'right answers, these last days'**
  String get improvingCaption;

  /// Improving page: under the last bar.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get improvingToday;

  /// Improving page: over the other subjects that got better.
  ///
  /// In en, this message translates to:
  /// **'Here too'**
  String get improvingAlso;

  /// Improving page: a subject row, its rate now.
  ///
  /// In en, this message translates to:
  /// **'{n} of 10'**
  String improvingRowOutOf(int n);

  /// Improving page: the button.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get improvingGo;

  /// Weekly goal: eyebrow.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get weekGoalKicker;

  /// Weekly goal title: days counted this week. w is the count as a word key, zero to seven.
  ///
  /// In en, this message translates to:
  /// **'{w, select, zero{No days yet.} one{One day of seven.} two{Two days of seven.} three{Three days of seven.} four{Four days of seven.} five{Five days of seven.} six{Six days of seven.} other{Seven days of seven.}}'**
  String weekGoalTitle(String w);

  /// Weekly goal: days still needed.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One more day and the week is full.} other{{n} more days and the week is full.}}'**
  String weekGoalNeed(int n);

  /// Weekly goal: goal reached.
  ///
  /// In en, this message translates to:
  /// **'Goal met for the week.'**
  String get weekGoalFull;

  /// Weekly goal: no longer reachable.
  ///
  /// In en, this message translates to:
  /// **'This one won\'t fill now. Monday starts fresh.'**
  String get weekGoalMissed;

  /// Weekly goal: in today's cell.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get weekGoalToday;

  /// Weekly goal: full weeks in a row before this one.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No full week yet} =1{One full week} other{{n} full weeks in a row}}'**
  String weekGoalRun(int n);

  /// Weekly goal: under the run.
  ///
  /// In en, this message translates to:
  /// **'This one can be the next.'**
  String get weekGoalRunNext;

  /// Weekly goal: jollies held, bold, followed by weekGoalJollyHow. Keep the trailing space.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No days off yet. } =1{1 day off. } other{{n} days off. }}'**
  String weekGoalJollies(int n);

  /// Weekly goal: what a jolly is.
  ///
  /// In en, this message translates to:
  /// **'Each covers a missed day. You earn one every full week.'**
  String get weekGoalJollyHow;

  /// Weekly goal page: the button.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get weekGoalGo;

  /// Notification the evening before the week needs every day left.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One day to a full week} other{From tomorrow, {n} days to a full week}}'**
  String weekGoalNudgeTitle(int n);

  /// Notification body, with weekGoalNudgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow, five cards will do.'**
  String get weekGoalNudgeBody;

  /// Journey chapter title.
  ///
  /// In en, this message translates to:
  /// **'The week\'s goal'**
  String get journeyChapterWeekGoal;

  /// Journey chapter title: the subjects' levels.
  ///
  /// In en, this message translates to:
  /// **'Levels'**
  String get journeyChapterLevels;

  /// Heading of the one-time hint over the card deck on the second day: a card can be dragged down.
  ///
  /// In en, this message translates to:
  /// **'Not for you?'**
  String get lessHintTitle;

  /// Line under it. {subject} is the shown card's subject.
  ///
  /// In en, this message translates to:
  /// **'Drag it down. From tomorrow, fewer {subject} cards.'**
  String lessHintBody(String subject);

  /// Button that closes the hint.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get lessHintOk;

  /// Toast after a card is dragged down. {subject} is its subject.
  ///
  /// In en, this message translates to:
  /// **'Fewer {subject} cards'**
  String lessToast(String subject);

  /// Small line under that toast: when it takes effect.
  ///
  /// In en, this message translates to:
  /// **'From tomorrow'**
  String get lessToastWhen;

  /// Title of the screen after a few cards of one subject were dragged down.
  ///
  /// In en, this message translates to:
  /// **'Less {subject}.'**
  String understoodLess(String subject);

  /// Under it: about how many cards of that subject a month brings from tomorrow, and until now. Both are 1 or more.
  ///
  /// In en, this message translates to:
  /// **'From tomorrow, about {after} a month instead of {before}. Your other subjects fill the gap.'**
  String understoodMonth(int after, int before);

  /// Button that keeps the change.
  ///
  /// In en, this message translates to:
  /// **'Sounds good'**
  String get understoodOk;

  /// Link that opens the subject mix instead.
  ///
  /// In en, this message translates to:
  /// **'Change the mix'**
  String get understoodChange;

  /// Eyebrow of the weekly suggestion card on the finished day.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get suggestEyebrow;

  /// Suggestion: how many cards of one theme were read to the end this week. {genre} is the theme.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{You read one card on {genre} to the end.} other{You read {n} cards on {genre} to the end.}}'**
  String suggestLine(int n, String genre);

  /// Button: deal more of this theme.
  ///
  /// In en, this message translates to:
  /// **'More {genre}'**
  String suggestMore(String genre);

  /// Button: dismiss the suggestion.
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get suggestNo;

  /// Short toast after accepting the suggestion.
  ///
  /// In en, this message translates to:
  /// **'More {genre} from tomorrow'**
  String suggestDone(String genre);

  /// Title of the Skills page.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get skillsHubTitle;

  /// Line under the Skills page title.
  ///
  /// In en, this message translates to:
  /// **'Not what you know: what you can do.'**
  String get skillsHubLine;

  /// Eyebrow on the hero card of the skill with the highest score.
  ///
  /// In en, this message translates to:
  /// **'Your strongest'**
  String get skillsHubTop;

  /// How far a skill's score moved this week; n is a signed number like +6.
  ///
  /// In en, this message translates to:
  /// **'{n} this week'**
  String skillsHubWeek(String n);

  /// Button on the Skills page that opens the picker of skills to train.
  ///
  /// In en, this message translates to:
  /// **'Choose what to train'**
  String get skillsHubPick;

  /// Heading on a skill's page over the reasoning moves it trains.
  ///
  /// In en, this message translates to:
  /// **'What it trains'**
  String get skillMoves;

  /// Under a move on a skill's page: how many of its cards the reader has read.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Still to discover} =1{1 card read} other{{n} cards read}}'**
  String skillMoveRead(int n);

  /// No description provided for @skillCards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get skillCards;

  /// Heading over the books chosen for a skill.
  ///
  /// In en, this message translates to:
  /// **'Books to train it'**
  String get skillBooks;

  /// Small tag on the first book chosen for a skill.
  ///
  /// In en, this message translates to:
  /// **'Start here'**
  String get skillBooksStart;

  /// On a skill page's card of the day, once its cards are all read.
  ///
  /// In en, this message translates to:
  /// **'Today\'s training is done.'**
  String get skillTodayDone;

  /// Button on a skill page's card of the day once done: opens more cards of the skill.
  ///
  /// In en, this message translates to:
  /// **'Keep training'**
  String get skillTodayMore;

  /// On a reasoning move's tile on a skill page, when the reader has read none of its cards.
  ///
  /// In en, this message translates to:
  /// **'Not tried yet'**
  String get skillMoveNew;

  /// Button on a skill's page that opens five cards training it.
  ///
  /// In en, this message translates to:
  /// **'Train for 5 minutes'**
  String get skillTrain;

  /// Heading on an area's page over what the reader will be able to do.
  ///
  /// In en, this message translates to:
  /// **'What you\'ll be able to do'**
  String get areaCanDo;

  /// Button at the foot of an area's page: continue its path.
  ///
  /// In en, this message translates to:
  /// **'Continue the path'**
  String get areaContinue;

  /// Button at the foot of an area's page when no path is started.
  ///
  /// In en, this message translates to:
  /// **'Start the path'**
  String get areaStart;

  /// Caption of a finished step on an area's page.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get areaStepDone;

  /// Title of the first run's page that shows two card covers to choose between.
  ///
  /// In en, this message translates to:
  /// **'Which would you open?'**
  String get firstPairsTitle;

  /// Under firstPairsTitle: what to do, and that it is four picks.
  ///
  /// In en, this message translates to:
  /// **'Tap the one that pulls you. Four quick picks.'**
  String get firstPairsBody;

  /// Button under the two covers: neither appeals.
  ///
  /// In en, this message translates to:
  /// **'Neither'**
  String get firstPairsNeither;

  /// Title of the first run's last page, which says back what the app understood.
  ///
  /// In en, this message translates to:
  /// **'Here\'s what we got about you'**
  String get firstMirrorTitle;

  /// On the mirror page: the subjects the reader picked, joined by commas.
  ///
  /// In en, this message translates to:
  /// **'You\'re drawn to {subjects}.'**
  String firstMirrorLoves(String subjects);

  /// On the mirror page when the reader picked no subject.
  ///
  /// In en, this message translates to:
  /// **'You\'re open to everything, so we start wide.'**
  String get firstMirrorOpen;

  /// On the mirror page: today's five cards come from the picks.
  ///
  /// In en, this message translates to:
  /// **'Your five for today are built on that. They get closer to you every day you read.'**
  String get firstMirrorToday;

  /// On the mirror page, over three choices of time of day for tomorrow's reminder.
  ///
  /// In en, this message translates to:
  /// **'When suits you tomorrow?'**
  String get firstMirrorWhen;

  /// Text button on the mirror page: back to the subjects to change them.
  ///
  /// In en, this message translates to:
  /// **'Not me. Change it'**
  String get firstMirrorFix;

  /// Under the title of the first run's page of the skills to pick.
  ///
  /// In en, this message translates to:
  /// **'Pick what you want to get better at.'**
  String get skillsPickLine;

  /// The card that closes the finished day's shelf, on Astute+: the day does not end at the five cards. A headline, short.
  ///
  /// In en, this message translates to:
  /// **'It doesn’t end at five.'**
  String get sixthMore;

  /// Under sixthMore: what waits in the Explore tab (named as the tab is).
  ///
  /// In en, this message translates to:
  /// **'New cards and books are waiting in Explore.'**
  String get sixthMoreLine;

  /// Paths with a goal: the shelf and page title
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get goalsTitle;

  /// Under goalsTitle
  ///
  /// In en, this message translates to:
  /// **'One goal each, step by step.'**
  String get goalsLine;

  /// A step of a path
  ///
  /// In en, this message translates to:
  /// **'Step {n}'**
  String goalStep(int n);

  /// The questions before a path
  ///
  /// In en, this message translates to:
  /// **'Where are you now?'**
  String get goalFirst;

  /// Under goalFirst
  ///
  /// In en, this message translates to:
  /// **'Three questions before you start'**
  String get goalFirstLine;

  /// The questions after a path
  ///
  /// In en, this message translates to:
  /// **'Prove it'**
  String get goalProve;

  /// Under goalProve
  ///
  /// In en, this message translates to:
  /// **'New questions, no help'**
  String get goalProveLine;

  /// Starts a path
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get goalStart;

  /// Goes on with a path
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get goalGoOn;

  /// Opens Astute+ from a path
  ///
  /// In en, this message translates to:
  /// **'Unlock every course'**
  String get goalUnlock;

  /// Under the button that opens a course, on the free plan: the first one the reader begins is theirs whole.
  ///
  /// In en, this message translates to:
  /// **'The first course you start is free, all of it.'**
  String get goalFreeLine;

  /// Right answers out of asked
  ///
  /// In en, this message translates to:
  /// **'{n} of {m}'**
  String goalScore(int n, int m);

  /// Over the score before
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get goalBefore;

  /// Over the score after
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get goalNow;

  /// Title when the after score is no better and not full
  ///
  /// In en, this message translates to:
  /// **'Not there yet.'**
  String get goalNotYet;

  /// Under goalNotYet
  ///
  /// In en, this message translates to:
  /// **'Go over the steps again, then try new questions.'**
  String get goalNotYetLine;

  /// Goes over the steps again
  ///
  /// In en, this message translates to:
  /// **'Go over it again'**
  String get goalAgain;

  /// Back to the paths
  ///
  /// In en, this message translates to:
  /// **'Choose the next course'**
  String get goalNext;

  /// On a finished path
  ///
  /// In en, this message translates to:
  /// **'Goal reached'**
  String get goalReached;

  /// Over a question the reader answered before a course, now that its answer is shown.
  ///
  /// In en, this message translates to:
  /// **'Your first answer'**
  String get goalSaid;

  /// Button after a course step's rule: on to a question to use it on.
  ///
  /// In en, this message translates to:
  /// **'Try it'**
  String get goalTry;

  /// Last row of a course, and a column of its marks: the check a week after it is proven.
  ///
  /// In en, this message translates to:
  /// **'A week later'**
  String get goalLater;

  /// Under goalLater.
  ///
  /// In en, this message translates to:
  /// **'To see if it stayed with you'**
  String get goalLaterLine;

  /// Title when every rule of a course is still known a week later.
  ///
  /// In en, this message translates to:
  /// **'It stayed with you.'**
  String get goalKept;

  /// Explore: the shelf of the cards readers get wrong most.
  ///
  /// In en, this message translates to:
  /// **'Most people get this wrong'**
  String get hardTitle;

  /// Under hardTitle: a dare to the reader.
  ///
  /// In en, this message translates to:
  /// **'Do you?'**
  String get hardLine;

  /// On a card of that shelf, right under a large percentage ('18%'): the share of readers who had it right.
  ///
  /// In en, this message translates to:
  /// **'got it right'**
  String get hardRight;

  /// Your journey: over a bar with how sure the reader said they were, on average, as a percentage.
  ///
  /// In en, this message translates to:
  /// **'How sure you say you are'**
  String get journeySaySure;

  /// Your journey: under journeySaySure, over a bar with how often those answers were right.
  ///
  /// In en, this message translates to:
  /// **'How often you are right'**
  String get journeyAreRight;

  /// Explore's news: title of the box, and of the sheet, where a reader asks the AI about a story.
  ///
  /// In en, this message translates to:
  /// **'Ask about this story'**
  String get newsAsk;

  /// Explore's news: a question the reader can tap to ask the AI about a story.
  ///
  /// In en, this message translates to:
  /// **'Why does it matter?'**
  String get newsAskMatters;

  /// Explore's news: a question the reader can tap: what could happen next in this story.
  ///
  /// In en, this message translates to:
  /// **'What happens next?'**
  String get newsAskNext;

  /// Explore's news: a question the reader can tap: what the story could change in their daily life.
  ///
  /// In en, this message translates to:
  /// **'What changes for me?'**
  String get newsAskMe;

  /// Explore's news: placeholder of the box after a first answer.
  ///
  /// In en, this message translates to:
  /// **'Ask something else…'**
  String get newsAskMore;

  /// Explore's news: small line at the foot of the conversation.
  ///
  /// In en, this message translates to:
  /// **'Written by AI from this story. It can be wrong.'**
  String get newsAskNote;

  /// At the foot of a lesson, under the picture of the one after it: where that one is in the course.
  ///
  /// In en, this message translates to:
  /// **'Next · Lesson {n} of {total}'**
  String lessonUpNext(int n, int total);

  /// The end of the first day, in the streak's orange beside the flame: the day in a row this is, of the days the reader set out to do. The words after it say 'days in a row' (profileInARowLabel). A fraction where the language would bend the noun after 'of'.
  ///
  /// In en, this message translates to:
  /// **'{n} of {goal}'**
  String firstDayOfGoal(String n, String goal);

  /// The question asked the first time something of the reader's own would go to Claude, Anthropic's AI: words they wrote to the assistant, or their week's numbers for the week's note. Answered yes or no.
  ///
  /// In en, this message translates to:
  /// **'OK to send it to Claude?'**
  String get aiWordsTitle;

  /// Under aiWordsTitle: who reads it, that the name never goes, what else the yes covers, and where the answer is changed (Profile, tabProfile's word).
  ///
  /// In en, this message translates to:
  /// **'What you write goes to Claude, Anthropic’s AI, without your name. For the weekly note, your week’s numbers do too. Change your mind any time: Profile → Settings.'**
  String get aiWordsBody;

  /// The yes to aiWordsTitle. The no is consentNo.
  ///
  /// In en, this message translates to:
  /// **'Yes, send it'**
  String get aiWordsYes;

  /// Profile, About: the switch that keeps the answer to aiWordsTitle. Short.
  ///
  /// In en, this message translates to:
  /// **'Questions to AI'**
  String get aiWordsRow;

  /// Under aiWordsRow, in Profile: what goes, to whom, and that the name never does.
  ///
  /// In en, this message translates to:
  /// **'What you write to the assistant, and your week’s numbers for the weekly note, go to Claude, Anthropic’s AI. Never your name.'**
  String get aiWordsRowLine;

  /// Astute+: the day's five cards and the books read aloud.
  ///
  /// In en, this message translates to:
  /// **'Listen instead of reading'**
  String get perkListenTitle;

  /// Under perkListenTitle. The voice reads in English, and goes on with the phone's screen locked.
  ///
  /// In en, this message translates to:
  /// **'The day’s five and the books, read aloud in English, even with the screen locked.'**
  String get perkListenLine;

  /// Under paywallFiveTitle, for a reader who reached for the card after the fifth: {n} is how many of the day's five are chosen for them on the free plan (two), and with Astute+ all five are.
  ///
  /// In en, this message translates to:
  /// **'Free, {n} of the 5 are chosen for you. With Astute+, all 5.'**
  String paywallFiveDiff(int n);

  /// Paywall headline for a reader who tapped to hear a card: all five of the day read aloud. The line break stands where the headline turns; keep it, and keep each half short.
  ///
  /// In en, this message translates to:
  /// **'Listen to all five,\nevery day.'**
  String get paywallListenTitle;

  /// The painted part of paywallListenTitle, exactly as it stands there.
  ///
  /// In en, this message translates to:
  /// **'all five,'**
  String get paywallListenMark;

  /// Under paywallListenTitle: the first card of the day is read aloud free, all five and the books with Astute+.
  ///
  /// In en, this message translates to:
  /// **'Free, the first of the day. With Astute+, all five, and the books.'**
  String get paywallListenLine;

  /// Paywall headline for a reader who tapped an answer by the assistant. The line break stands where the headline turns; keep it, and keep each half short.
  ///
  /// In en, this message translates to:
  /// **'Have any card\nexplained.'**
  String get paywallAskTitle;

  /// The painted part of paywallAskTitle, exactly as it stands there.
  ///
  /// In en, this message translates to:
  /// **'explained.'**
  String get paywallAskMark;

  /// Under paywallAskTitle: it is an AI, and the ways it answers (put simply, both sides, the reader's own question).
  ///
  /// In en, this message translates to:
  /// **'An AI answers: put simply, from both sides, or your own question.'**
  String get paywallAskLine;

  /// Paywall headline for a reader who came from a book. The line break stands where the headline turns; keep it, and keep each half short.
  ///
  /// In en, this message translates to:
  /// **'Every book,\nin 15 minutes.'**
  String get paywallBooksTitle;

  /// The painted part of paywallBooksTitle, exactly as it stands there.
  ///
  /// In en, this message translates to:
  /// **'15 minutes.'**
  String get paywallBooksMark;

  /// Under paywallBooksTitle: one book a week is free, all of them with Astute+.
  ///
  /// In en, this message translates to:
  /// **'Free, this week’s books. With Astute+, all of them, to read or listen to.'**
  String get paywallBooksLine;

  /// The smallest link at the foot of the paywall, beside Terms and Privacy: brings back a purchase already made. One word where the language allows.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreShort;

  /// The smallest link at the foot of the paywall: the terms of use. One word.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get termsShort;

  /// The smallest link at the foot of the paywall: the privacy policy. One word.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacyShort;

  /// The lessons' player: the button with the three dots, said aloud. More things to do with what plays.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get playerOptions;

  /// The lessons' player: under the sleep timer's moon when the voice stops at the end of the lesson. Very short, one line of 74 points.
  ///
  /// In en, this message translates to:
  /// **'At end'**
  String get playerAtEnd;

  /// The sleep timer: the chip beside its title when the voice stops at the end of what is heard. Short.
  ///
  /// In en, this message translates to:
  /// **'At the end'**
  String get playerAtTheEnd;

  /// The lessons' player: under the button that opens what plays next. Very short, one line of 74 points.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get playerQueue;

  /// The lessons' player: the title of the list of what plays next.
  ///
  /// In en, this message translates to:
  /// **'Playing next'**
  String get playerUpNext;

  /// The lessons' player: under the title of the list, when nothing comes after what plays.
  ///
  /// In en, this message translates to:
  /// **'Nothing after this'**
  String get playerNothingNext;

  /// The lessons' player: how many things to hear come next.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 item} other{{n} items}}'**
  String playerItems(int n);

  /// The lessons' player: beside the switch that lets the next lesson start on its own. Short.
  ///
  /// In en, this message translates to:
  /// **'Autoplay'**
  String get playerAutoplay;

  /// The lessons' player: a queued lesson's menu, plays it at once.
  ///
  /// In en, this message translates to:
  /// **'Play now'**
  String get playerPlayNow;

  /// The lessons' player: a queued lesson's menu, plays it right after this one.
  ///
  /// In en, this message translates to:
  /// **'Play next'**
  String get playerPlayNext;

  /// The lessons' player: a queued lesson's menu, takes it out of the queue.
  ///
  /// In en, this message translates to:
  /// **'Remove from queue'**
  String get playerRemove;

  /// The lessons' player: the menu of what plays, from its beginning.
  ///
  /// In en, this message translates to:
  /// **'Play from the start'**
  String get playerRestart;

  /// The lessons' player: in place of the list when it is empty. The words in quotes are playerPlayNext.
  ///
  /// In en, this message translates to:
  /// **'Add lessons with “Play next”.'**
  String get playerQueueEmpty;

  /// The lessons' player: in place of the list, on a course's last lesson.
  ///
  /// In en, this message translates to:
  /// **'The course ends here.'**
  String get playerCourseEnds;

  /// The lessons' player: after a queued lesson's length and a dot, when part of it was heard already. One word.
  ///
  /// In en, this message translates to:
  /// **'started'**
  String get playerStarted;

  /// The sleep timer's own title.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer'**
  String get playerSleepTimer;

  /// The sleep timer: the chip beside its title while it runs. {time} is like 14:32.
  ///
  /// In en, this message translates to:
  /// **'Stops in {time}'**
  String playerStopsIn(String time);

  /// The sleep timer: the line under its title. For a lesson, a story or a book.
  ///
  /// In en, this message translates to:
  /// **'It fades out and keeps your place.'**
  String get playerSleepLine;

  /// The sleep timer: the last row, when the timer is off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get playerSleepOff;

  /// The sleep timer: the last row, when it runs. Turns it off.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get playerSleepTurnOff;

  /// The sleep timer: under a big number of minutes. As short as can be.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get playerMinUnit;

  /// The sleep timer: under a big 1. One hour.
  ///
  /// In en, this message translates to:
  /// **'hour'**
  String get playerHourUnit;

  /// The sleep timer: a choice said aloud.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 minute} other{{n} minutes}}'**
  String playerMinutesSaid(int n);

  /// The sleep timer: the choice of one hour, said aloud.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get playerHourSaid;

  /// The sleep timer: stops the voice at the end of the lesson being heard.
  ///
  /// In en, this message translates to:
  /// **'End of this lesson'**
  String get playerEndLesson;

  /// The sleep timer: stops the voice at the end of the book's part being heard.
  ///
  /// In en, this message translates to:
  /// **'End of this part'**
  String get playerEndPart;

  /// The book's player: beside the moon when the voice stops at the end of the part. Short.
  ///
  /// In en, this message translates to:
  /// **'End of part'**
  String get playerEndPartShort;

  /// The card that offers to go on listening: the lesson's number and its course.
  ///
  /// In en, this message translates to:
  /// **'Lesson {n} · {course}'**
  String playerLessonIn(int n, String course);

  /// The list of courses: on one begun and not finished. Capitals.
  ///
  /// In en, this message translates to:
  /// **'IN PROGRESS'**
  String get courseInProgress;

  /// On a card, over its hint once opened. Capitals.
  ///
  /// In en, this message translates to:
  /// **'HINT'**
  String get cardHint;

  /// The title of the sheet that shares the reader's record: how sure they were against how right.
  ///
  /// In en, this message translates to:
  /// **'Share your record'**
  String get recordShareTitle;

  /// Under the picture of the record.
  ///
  /// In en, this message translates to:
  /// **'Nobody else can see your answers'**
  String get recordSharePrivate;

  /// On the picture of the record, at its top. Capitals.
  ///
  /// In en, this message translates to:
  /// **'MY RECORD'**
  String get recordCardHead;

  /// On the picture of the record: how sure the reader said they were, on average. {pct} is set large on a line of its own, with the words before it above and the words after it beside.
  ///
  /// In en, this message translates to:
  /// **'I said I was {pct} sure.'**
  String recordSaid(String pct);

  /// On the picture of the record: how often the reader was right. {pct} is set large on a line of its own, with the words before it above and the words after it beside.
  ///
  /// In en, this message translates to:
  /// **'I was right {pct} of the time.'**
  String recordRight(String pct);

  /// On the picture of the record: how sure and how right nearly match.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Calibrated within 1 point} other{Calibrated within {n} points}}'**
  String recordEven(int n);

  /// On the picture of the record: the reader is surer than they are right.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 point overconfident} other{{n} points overconfident}}'**
  String recordOver(int n);

  /// On the picture of the record: the reader is right more often than they say.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 point underconfident} other{{n} points underconfident}}'**
  String recordUnder(int n);

  /// On the picture of the record: how many answers it is measured on.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 call} other{{n} calls}}'**
  String recordCalls(int n);

  /// On the picture of the record: the reasoning move the reader still misses most. {what} is its name, in English.
  ///
  /// In en, this message translates to:
  /// **'Still missing: {what}'**
  String recordMissing(String what);

  /// What is sent with the record. {calls} is recordCalls, {verdict} is recordEven, recordOver or recordUnder.
  ///
  /// In en, this message translates to:
  /// **'My judgement, measured over {calls}:\n\nI said I was {said}% sure.\nI was right {right}% of the time.\n{verdict}.\n\nHow close would yours be?'**
  String recordShareWords(String calls, int said, int right, String verdict);

  /// Android settings: the name of the daily reminder's channel.
  ///
  /// In en, this message translates to:
  /// **'Daily cards'**
  String get notifyDailyName;

  /// Android settings: what the daily reminder's channel is for.
  ///
  /// In en, this message translates to:
  /// **'The nudge that your five are ready.'**
  String get notifyDailyLine;

  /// Android settings: the name of the media controls' channel, for lessons and books read aloud.
  ///
  /// In en, this message translates to:
  /// **'Lessons read aloud'**
  String get notifyVoiceName;

  /// Android settings: what the media controls' channel is for.
  ///
  /// In en, this message translates to:
  /// **'What is playing, with its controls.'**
  String get notifyVoiceLine;

  /// The title of the offer page that comes after the reader's first days (the second finished day): over the figures of what they did so far. As short as Your first week.
  ///
  /// In en, this message translates to:
  /// **'Your first days'**
  String get firstDaysTitle;

  /// On the same page, before why it is the best: the card the reader did the most with in their first days.
  ///
  /// In en, this message translates to:
  /// **'The best card so far'**
  String get firstDaysBest;

  /// The same line where the assistant is offered: what Astute+ opens, the assistant among it.
  ///
  /// In en, this message translates to:
  /// **'All five cards chosen for you, every course, books in 15 minutes, and an assistant for every card.'**
  String get firstOfferPlusLineAi;

  /// Under What you want to learn, where the app asks it after a few days: what picking does, and where to change it. Explore and Profile are the tabs' names.
  ///
  /// In en, this message translates to:
  /// **'Explore will have cards and books for it. You can change it any time in Profile.'**
  String get skillsAskLine;

  /// The headline of the card after the day's five, on the free plan, on an evening it invites the reader to a course, before they have begun one: the first one they start is theirs whole. A cover of the course is over it and what the course teaches is under it. Short: it is set large.
  ///
  /// In en, this message translates to:
  /// **'Your first course is free.'**
  String get sixthCourseFree;

  /// The page behind the gear at the top of Profile, and the gear itself for a screen reader: the reminder, the look, the sound, the plan, the policy and the terms.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// A path: which chapter the reader is in, before the chapter’s own title.
  ///
  /// In en, this message translates to:
  /// **'Chapter {n} of {total}'**
  String pathChapterOf(int n, int total);

  /// A path’s chapter: how many steps it has.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 step} other{{n} steps}}'**
  String pathStepsCount(int n);

  /// A path, Go deeper: how many more steps there are after its last chapter.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 more step} other{{n} more steps}}'**
  String pathMoreSteps(int n);

  /// A path’s chapter ends on a few questions: how many.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 question} other{{n} questions}}'**
  String pathQuestionsCount(int n);

  /// The last step of a path’s chapter: a few questions to see what stayed.
  ///
  /// In en, this message translates to:
  /// **'Check yourself'**
  String get pathCheck;

  /// A path walked to its last chapter.
  ///
  /// In en, this message translates to:
  /// **'You’ve finished this path.'**
  String get pathWalked;

  /// Under a path’s contents, on the free plan.
  ///
  /// In en, this message translates to:
  /// **'The first step of every path is free.'**
  String get pathFreeNote;

  /// The button to the plans, from a path.
  ///
  /// In en, this message translates to:
  /// **'Open every path'**
  String get pathOpenAll;

  /// The card after a step’s last card.
  ///
  /// In en, this message translates to:
  /// **'Step done.'**
  String get pathStepDone;

  /// The page after a chapter’s last step.
  ///
  /// In en, this message translates to:
  /// **'Chapter done.'**
  String get pathChapterDone;

  /// From the end of a step, back to the path’s contents.
  ///
  /// In en, this message translates to:
  /// **'Back to the path'**
  String get pathBack;

  /// The card after a step’s free cards: how many are left.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One more card in this step} other{{n} more cards in this step}}'**
  String pathStepMore(int n);

  /// Under it: what Astute+ opens.
  ///
  /// In en, this message translates to:
  /// **'With Astute+ every path is yours, from the first step to the last.'**
  String get pathStepMoreLine;

  /// The end of a chapter’s questions, every one right.
  ///
  /// In en, this message translates to:
  /// **'All of it stayed with you.'**
  String get pathCheckAll;

  /// The end of a chapter’s questions, most of them right.
  ///
  /// In en, this message translates to:
  /// **'Most of it stayed with you.'**
  String get pathCheckMost;

  /// The end of a chapter’s questions, fewer than most of them right.
  ///
  /// In en, this message translates to:
  /// **'Some of it slipped away. Read the chapter again, then try other questions.'**
  String get pathCheckSome;

  /// Takes a chapter’s questions again, with others.
  ///
  /// In en, this message translates to:
  /// **'Try other questions'**
  String get pathCheckAgain;

  /// Explore’s shelf of the paths the reader follows or asked for.
  ///
  /// In en, this message translates to:
  /// **'Your paths'**
  String get yourPaths;

  /// The page of all the paths.
  ///
  /// In en, this message translates to:
  /// **'Every path'**
  String get everyPath;

  /// Explore’s place for the books and the courses, a word in the row of subjects.
  ///
  /// In en, this message translates to:
  /// **'Books & courses'**
  String get booksAndCourses;

  /// The one line on the empty screen between the first run's last question and the first card, while a light runs round the edge: the day's first five cards are being chosen for this reader. Two short lines at most.
  ///
  /// In en, this message translates to:
  /// **'Choosing your first five…'**
  String get craftingFive;

  /// The page the morning after the gift: under a figure like 19/25, the answers got right of the questions answered in the gift's days.
  ///
  /// In en, this message translates to:
  /// **'answers right'**
  String get giftEndRight;

  /// That page: under a count, how many of the twenty subjects the cards read in the gift's days were about.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{subject} other{subjects}}'**
  String giftEndSubjects(int n);

  /// That page, under the heading of what changes with the free plan: the week's book is free, and the first course the reader began; every other book and course is Astute+'s.
  ///
  /// In en, this message translates to:
  /// **'The week’s free books and your first course. The others stay with Astute+.'**
  String get giftLossBooks;

  /// Explore: the name of the week's numbered list of ten cards, chosen by Astute (the app), until readers' own counts make a list. The name must say the list is Astute's: never that readers voted, liked or read anything. Short: it stands on one line at the head of a shelf.
  ///
  /// In en, this message translates to:
  /// **'Astute’s top ten'**
  String get topTenTitle;

  /// The line under that name on a subject whose ten do not change with the week. One short sentence; cards, not people.
  ///
  /// In en, this message translates to:
  /// **'The ten we’d show a friend first.'**
  String get topTenLine;

  /// The same line where the ten change every Monday. Two short sentences, on one line of a phone where they can be.
  ///
  /// In en, this message translates to:
  /// **'The ten we’d show a friend first. New every Monday.'**
  String get topTenLineMonday;

  /// The line once the reader has read all ten, on a subject whose ten do not change.
  ///
  /// In en, this message translates to:
  /// **'All ten read.'**
  String get topTenAllRead;

  /// The line once the reader has read all ten of this week.
  ///
  /// In en, this message translates to:
  /// **'All ten read. Ten new ones on Monday.'**
  String get topTenAllReadMonday;

  /// Explore, under the day's card (each weekday has its own: One number, Where do you stand?, Take a guess…): what tomorrow's is, by its name. {what} is that name as it stands over the card tomorrow, sometimes a question.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow: {what}'**
  String dailyTomorrow(String what);

  /// The title of the sheet over a step of a path reached for before its turn: which step comes first. {step} is that step's name, e.g. “Pricing tricks”.
  ///
  /// In en, this message translates to:
  /// **'First, {step}.'**
  String pathFirst(String step);

  /// Under it: how a path is taken on the free plan, and what Astute+ changes.
  ///
  /// In en, this message translates to:
  /// **'On the free plan, each step opens once you finish the one before it. With Astute+ you can skip ahead.'**
  String get pathFirstLine;

  /// The other way on, on the same sheet: the offer of Astute+, which takes a path's steps in any order.
  ///
  /// In en, this message translates to:
  /// **'Skip ahead with Astute+'**
  String get pathSkipAhead;

  /// Over the week's books, side by side at the head of the books, for a reader with Astute+ (one on the free plan reads bookFreeThisWeek there).
  ///
  /// In en, this message translates to:
  /// **'Books of the week'**
  String get booksOfTheWeek;

  /// Beside the name of the week's free books: when others take their place. Short.
  ///
  /// In en, this message translates to:
  /// **'New ones every Monday'**
  String get booksNewMonday;

  /// Today's challenge, on a question the reader just got right: how many of the others got it wrong, under the verdict. {wrong} decides the form, {said} is it as written, {of} is how many answered.
  ///
  /// In en, this message translates to:
  /// **'{wrong, plural, =0{Everyone else got this right too} other{{said} of {of} got this wrong}}'**
  String threeGotWrong(int wrong, String said, String of);

  /// Today's challenge, on a question the reader just got wrong: how many of the others got it wrong too, under the verdict. {wrong} decides the form, {said} is it as written, {of} is how many answered.
  ///
  /// In en, this message translates to:
  /// **'{wrong, plural, =0{Everyone else got this right} other{{said} of {of} got this wrong too}}'**
  String threeGotWrongToo(int wrong, String said, String of);

  /// Today's challenge, on a share the reader just guessed: how many of the others guessed further from the answer. {beaten} decides the form, {said} is it as written, {of} is how many answered.
  ///
  /// In en, this message translates to:
  /// **'{beaten, plural, =0{Everyone else was closer} other{Closer than {said} of {of}}}'**
  String threeCloserThan(int beaten, String said, String of);

  /// Today's challenge, under the verdict of a question too few people have answered yet to say how the others did.
  ///
  /// In en, this message translates to:
  /// **'You’re among the first to answer today'**
  String get threeAmongFirst;

  /// The streak widget's heading, over the number of days in a row.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get widgetStreakTitle;

  /// The title of the day's notification on the day the answer comes out to a question of the week the reader has answered. The question itself is the body.
  ///
  /// In en, this message translates to:
  /// **'The answer is in'**
  String get nudgeAnswerTitle;

  /// Over the page that says the store's free days are over, for a reader who did not stay: in capitals, like giftEndEyebrow beside it.
  ///
  /// In en, this message translates to:
  /// **'Your free days have ended'**
  String get trialEndEyebrow;

  /// Over the next course of the same subject, on the page at the end of a course.
  ///
  /// In en, this message translates to:
  /// **'Next in {subject}'**
  String courseNextIn(String subject);

  /// At the end of a course, under the next of its subject: the way to all the courses, to choose another.
  ///
  /// In en, this message translates to:
  /// **'Choose another'**
  String get courseAnother;

  /// What a path is called on its card, before how many chapters it has: Path · 4 chapters
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get pathLabel;

  /// How many chapters a path has
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 chapter} other{{n} chapters}}'**
  String chaptersCount(int n);

  /// A path: which step of its chapter this is. The word is the one the other lines on paths use.
  ///
  /// In en, this message translates to:
  /// **'Step {at} of {of}'**
  String pathStepOf(int at, int of);

  /// A path: the way on to its next step, as a button or over its name.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get pathNextStep;

  /// The first part of the first run, over its pages
  ///
  /// In en, this message translates to:
  /// **'Your tastes'**
  String get startPartTastes;

  /// The second part of the first run, over its pages: three real cards and a book
  ///
  /// In en, this message translates to:
  /// **'A first taste'**
  String get startPartTaste;

  /// The third part of the first run, over its pages
  ///
  /// In en, this message translates to:
  /// **'Your rhythm'**
  String get startPartRhythm;

  /// The last part of the first run, over its pages
  ///
  /// In en, this message translates to:
  /// **'Your start'**
  String get startPartBegin;

  /// The one button of the first run, on to the next page
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get startGoOn;

  /// Passes over saving the start to an account
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get startLater;

  /// The welcome’s title, on two lines
  ///
  /// In en, this message translates to:
  /// **'Two minutes, and you know\nmore than yesterday.'**
  String get startOpenTitle;

  /// Under the welcome’s title
  ///
  /// In en, this message translates to:
  /// **'Cards chosen for you, every day.'**
  String get startOpenLine;

  /// Under Out of curiosity
  ///
  /// In en, this message translates to:
  /// **'Know how things work'**
  String get startWhyCuriosityLine;

  /// Under For work
  ///
  /// In en, this message translates to:
  /// **'Think and decide better'**
  String get startWhyWorkLine;

  /// The fourth reason to learn
  ///
  /// In en, this message translates to:
  /// **'Instead of scrolling'**
  String get startWhySocial;

  /// Under Instead of scrolling
  ///
  /// In en, this message translates to:
  /// **'Two minutes better spent'**
  String get startWhySocialLine;

  /// What the app does with the answer Out of curiosity; the words between the stars are set strong
  ///
  /// In en, this message translates to:
  /// **'First, the questions that *stay with you*.'**
  String get startWhyCuriosityEcho;

  /// What the app does with the answer For work; the words between the stars are set strong
  ///
  /// In en, this message translates to:
  /// **'First, economics, decisions and *people*.'**
  String get startWhyWorkEcho;

  /// What the app does with the answer To impress; the words between the stars are set strong
  ///
  /// In en, this message translates to:
  /// **'First, the stories *worth telling*.'**
  String get startWhyImpressEcho;

  /// What the app does with the answer Instead of scrolling; the words between the stars are set strong
  ///
  /// In en, this message translates to:
  /// **'Five cards, and that’s it. *No endless feed.*'**
  String get startWhySocialEcho;

  /// The page that asks which subjects the reader loves
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Pick the one you love} =2{Pick the two you love} other{Pick the three you love}}'**
  String startThreeTitle(int n);

  /// On the button: how many subjects are left to pick
  ///
  /// In en, this message translates to:
  /// **'{n, select, 1{One more} 2{Two more} 3{Pick three} other{Pick {n}}}'**
  String startThreeLeft(String n);

  /// The page that asks the level in each loved subject
  ///
  /// In en, this message translates to:
  /// **'How much do you know?'**
  String get startLevelTitle;

  /// Under the title of the page where the reader says how much they know of each subject
  ///
  /// In en, this message translates to:
  /// **'We’ll start from where you are.'**
  String get startLevelLine;

  /// The lowest level, on a switch of three
  ///
  /// In en, this message translates to:
  /// **'From zero'**
  String get startLevelZero;

  /// The middle level, on a switch of three
  ///
  /// In en, this message translates to:
  /// **'A little'**
  String get startLevelSome;

  /// The highest level, on a switch of three
  ///
  /// In en, this message translates to:
  /// **'A lot'**
  String get startLevelLots;

  /// Over the first real card, which asks something: the reader plays it
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get startPlayTitle;

  /// Over the first real card, which only turns
  ///
  /// In en, this message translates to:
  /// **'Tap it to turn it'**
  String get startTurnTitle;

  /// Over the second real card
  ///
  /// In en, this message translates to:
  /// **'Try this one too'**
  String get startPlayTooTitle;

  /// Why this card: one of the subjects just picked
  ///
  /// In en, this message translates to:
  /// **'Chosen for you: {subject}'**
  String startForLoved(String subject);

  /// Why this card: one from another subject
  ///
  /// In en, this message translates to:
  /// **'Chosen to surprise you'**
  String get startForSurprise;

  /// Teaches the like: the card is held
  ///
  /// In en, this message translates to:
  /// **'Like it? Press and hold'**
  String get startLikeTitle;

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'More like it will come.'**
  String get startLikeLine;

  /// Teaches how a card is sent on
  ///
  /// In en, this message translates to:
  /// **'Now swipe left'**
  String get startSwipeTitle;

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'The next one comes up.'**
  String get startSwipeLine;

  /// Teaches less like this: the card is thrown down
  ///
  /// In en, this message translates to:
  /// **'Not for you? Throw it down'**
  String get startDownTitle;

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'You’ll see fewer like it.'**
  String get startDownLine;

  /// Over the third real card
  ///
  /// In en, this message translates to:
  /// **'The last one is all yours'**
  String get startLastTitle;

  /// Over the third real card, once it has been played
  ///
  /// In en, this message translates to:
  /// **'Whenever you like, go on'**
  String get startFreeTitle;

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'Swipe, hold or throw it down: up to you.'**
  String get startFreeLine;

  /// A card was just liked
  ///
  /// In en, this message translates to:
  /// **'More like it will come'**
  String get startMoreTitle;

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'More {subject} among your five.'**
  String startMoreLine(String subject);

  /// A card was just thrown down
  ///
  /// In en, this message translates to:
  /// **'You’ll see fewer like it'**
  String get startLessToast;

  /// After the three real cards
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One new thing, already yours} =2{Two new things, already yours} other{Three new things, already yours}}'**
  String startKeptTitle(int n);

  /// How long the three cards took, under a minute
  ///
  /// In en, this message translates to:
  /// **'It took you {s} seconds.'**
  String startKeptSeconds(int s);

  /// How long the three cards took
  ///
  /// In en, this message translates to:
  /// **'It took you {m} min {s} s.'**
  String startKeptMinutes(int m, int s);

  /// The same line where the time was long
  ///
  /// In en, this message translates to:
  /// **'Three cards, three things that stay.'**
  String get startKeptLine;

  /// Beside the number of new things in a year, on two lines
  ///
  /// In en, this message translates to:
  /// **'new things in a year,\nwith five cards a day'**
  String get startKeptYear;

  /// Six covers: which one would the reader open
  ///
  /// In en, this message translates to:
  /// **'Which would you open tonight?'**
  String get startBookTitle;

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'The heart of a real book, in a few minutes.'**
  String get startBookLine;

  /// On the button until a cover is picked
  ///
  /// In en, this message translates to:
  /// **'Pick one'**
  String get startBookNone;

  /// Keeps the picked book on the reader’s list
  ///
  /// In en, this message translates to:
  /// **'Keep it for later'**
  String get startBookKeep;

  /// The picked book: its title and its minutes
  ///
  /// In en, this message translates to:
  /// **'{title} · {n} min'**
  String startBookMeta(String title, int n);

  /// What the reader wants to train
  ///
  /// In en, this message translates to:
  /// **'What do you want to train?'**
  String get startSkillsTitle;

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'Up to three. Change them whenever you like.'**
  String get startSkillsLine;

  /// On the button until a skill is picked
  ///
  /// In en, this message translates to:
  /// **'Pick at least one'**
  String get startSkillsNone;

  /// What the app does with the skill just picked; the words between the stars are set strong
  ///
  /// In en, this message translates to:
  /// **'*{skill}*: cards and books in Explore.'**
  String startSkillsEcho(String skill);

  /// What usually stops the reader from learning
  ///
  /// In en, this message translates to:
  /// **'What usually stops you?'**
  String get startBrakeTitle;

  /// Under it: each row opens on its answer
  ///
  /// In en, this message translates to:
  /// **'Tap one: the answer is right here.'**
  String get startBrakeLine;

  /// A brake
  ///
  /// In en, this message translates to:
  /// **'I’m short on time'**
  String get startBrakeTime;

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'My days are already full'**
  String get startBrakeTimeLine;

  /// The app’s answer to it
  ///
  /// In en, this message translates to:
  /// **'Two minutes is enough.'**
  String get startBrakeTimeSaid;

  /// Under the answer
  ///
  /// In en, this message translates to:
  /// **'Five cards, and you’re done for the day.'**
  String get startBrakeTimeWhy;

  /// A brake
  ///
  /// In en, this message translates to:
  /// **'I don’t know where to start'**
  String get startBrakeWhere;

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'Too many things, no order'**
  String get startBrakeWhereLine;

  /// The app’s answer to it, under the first steps of a path
  ///
  /// In en, this message translates to:
  /// **'Start here.'**
  String get startBrakeWhereSaid;

  /// Under the answer
  ///
  /// In en, this message translates to:
  /// **'One step at a time, in the right order.'**
  String get startBrakeWhereWhy;

  /// A brake
  ///
  /// In en, this message translates to:
  /// **'I start, then I stop'**
  String get startBrakeStop;

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'It lasts a week'**
  String get startBrakeStopLine;

  /// The app’s answer to it, under a week with one day covered
  ///
  /// In en, this message translates to:
  /// **'Miss a day? Your streak holds.'**
  String get startBrakeStopSaid;

  /// Under the answer
  ///
  /// In en, this message translates to:
  /// **'A freeze covers the gap for you.'**
  String get startBrakeStopWhy;

  /// A brake
  ///
  /// In en, this message translates to:
  /// **'Then I forget it all'**
  String get startBrakeForget;

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'The next day it’s gone'**
  String get startBrakeForgetLine;

  /// The app’s answer to it, under a curve of memory
  ///
  /// In en, this message translates to:
  /// **'What you miss comes back.'**
  String get startBrakeForgetSaid;

  /// Under the answer: the days after which a missed card comes back
  ///
  /// In en, this message translates to:
  /// **'After {a}, {b} and {c} days, until you know it.'**
  String startBrakeForgetWhy(int a, int b, int c);

  /// How many steps a subject’s path has
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 step of {subject}, in order} other{{n} steps of {subject}, in order}}'**
  String startSteps(int n, String subject);

  /// A number of days
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String startDays(int n);

  /// When the reader usually reads
  ///
  /// In en, this message translates to:
  /// **'When do you usually read?'**
  String get startWhenTitle;

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'One notification a day, at that time.'**
  String get startWhenLine;

  /// The middle of the day, on a switch of three
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get startWhenBreak;

  /// On the button: turns the reminder on
  ///
  /// In en, this message translates to:
  /// **'Remind me at {time}'**
  String startWhenRemind(String time);

  /// Under Set a goal
  ///
  /// In en, this message translates to:
  /// **'Two minutes a day. For how many in a row?'**
  String get startGoalLine;

  /// Under the smallest goal
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get startGoalEasy;

  /// Under the third goal
  ///
  /// In en, this message translates to:
  /// **'Serious'**
  String get startGoalSerious;

  /// Under the largest goal
  ///
  /// In en, this message translates to:
  /// **'Intense'**
  String get startGoalIntense;

  /// What the goal comes to; the words between the stars are set strong
  ///
  /// In en, this message translates to:
  /// **'*{n} new things*, in {m} minutes all told.'**
  String startGoalEcho(int n, int m);

  /// The same, where it comes to an hour
  ///
  /// In en, this message translates to:
  /// **'*{n} new things*, in an hour all told.'**
  String startGoalEchoHour(int n);

  /// On the button, which is held
  ///
  /// In en, this message translates to:
  /// **'Press and hold: I promise'**
  String get startGoalHold;

  /// On the button while it is held
  ///
  /// In en, this message translates to:
  /// **'Keep holding…'**
  String get startGoalHolding;

  /// On the button near the end of the hold
  ///
  /// In en, this message translates to:
  /// **'Almost there…'**
  String get startGoalAlmost;

  /// The goal promised
  ///
  /// In en, this message translates to:
  /// **'Promised.'**
  String get startPromisedTitle;

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'{n, select, 3{Three days, two minutes a day.} 7{Seven days, two minutes a day.} 14{Fourteen days, two minutes a day.} 30{Thirty days, two minutes a day.} other{{n} days, two minutes a day.}}'**
  String startPromisedLine(String n);

  /// While the reader’s start is put together
  ///
  /// In en, this message translates to:
  /// **'Choosing for you…'**
  String get startMakingTitle;

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'From what you told me.'**
  String get startMakingLine;

  /// The reader’s start, put together
  ///
  /// In en, this message translates to:
  /// **'Your start is ready'**
  String get startReadyTitle;

  /// Under it, for who learns out of curiosity
  ///
  /// In en, this message translates to:
  /// **'Questions that stay with you, every day.'**
  String get startReadyCuriosity;

  /// Under it, for who learns for work
  ///
  /// In en, this message translates to:
  /// **'Things you can use tomorrow, every day.'**
  String get startReadyWork;

  /// Under it, for who learns to impress
  ///
  /// In en, this message translates to:
  /// **'Stories for the dinner table, every day.'**
  String get startReadyImpress;

  /// Under it, for who learns instead of scrolling
  ///
  /// In en, this message translates to:
  /// **'Five cards a day, and that’s it.'**
  String get startReadySocial;

  /// Under it, for who gave no reason
  ///
  /// In en, this message translates to:
  /// **'A start with a bit of everything.'**
  String get startReadyPlain;

  /// The tile of the day’s five cards
  ///
  /// In en, this message translates to:
  /// **'Your five for today'**
  String get startReadyFive;

  /// Beside it: how many of them are read
  ///
  /// In en, this message translates to:
  /// **'{n, select, 0{The first ones} 1{One already read} 2{Two already read} 3{Three already read} other{{n} already read}}'**
  String startReadyRead(String n);

  /// Under the name of a path’s first step
  ///
  /// In en, this message translates to:
  /// **'{subject}, step 1'**
  String startReadyStep(String subject);

  /// The start made ready: beside Reminder, when there is none
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get startReadySilent;

  /// Saves the start to an account
  ///
  /// In en, this message translates to:
  /// **'Save your start'**
  String get startSaveTitle;

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'Change phone, and it’s all still here.'**
  String get startSaveLine;

  /// On the pass, over the day the reader started
  ///
  /// In en, this message translates to:
  /// **'Since'**
  String get startPassSince;

  /// On the pass, over the goal
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get startPassGoal;

  /// A reader who already has an account
  ///
  /// In en, this message translates to:
  /// **'Pick up where you left off'**
  String get startBackTitle;

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'No questions: it’s all as you left it.'**
  String get startBackLine;

  /// The offer of the free trial; the words between the stars are painted
  ///
  /// In en, this message translates to:
  /// **'Try all of *Astute+*'**
  String get startOfferTitle;

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'{n, select, 7{Seven days free.} 14{Fourteen days free.} other{{n} days free.}}'**
  String startOfferLine(String n);

  /// What Astute+ opens: the cards
  ///
  /// In en, this message translates to:
  /// **'All five chosen for you'**
  String get startOfferCards;

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'Every day, from the subjects you love'**
  String get startOfferCardsLine;

  /// What Astute+ opens: the books
  ///
  /// In en, this message translates to:
  /// **'{n} books in a few minutes'**
  String startOfferBooks(int n);

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'Start with {title}'**
  String startOfferBooksLine(String title);

  /// What Astute+ opens: the paths
  ///
  /// In en, this message translates to:
  /// **'Every path, to the end'**
  String get startOfferPaths;

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 step of {subject} alone} other{{n} steps of {subject} alone}}'**
  String startOfferPathsLine(int n, String subject);

  /// What Astute+ opens: the assistant
  ///
  /// In en, this message translates to:
  /// **'An assistant on every card'**
  String get startOfferAsk;

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'Ask, and it explains it better'**
  String get startOfferAskLine;

  /// What Astute+ opens: more freezes
  ///
  /// In en, this message translates to:
  /// **'More freezes for your streak'**
  String get startOfferFreezes;

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'Miss a day, and you don’t start over'**
  String get startOfferFreezesLine;

  /// What Astute+ opens: missed cards back in the day
  ///
  /// In en, this message translates to:
  /// **'What you miss comes back'**
  String get startOfferMisses;

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'Among your five, until you know it'**
  String get startOfferMissesLine;

  /// Under Today, on the line of the free days
  ///
  /// In en, this message translates to:
  /// **'Everything opens'**
  String get startOfferTodayLine;

  /// Under the day of the reminder, on the line of the free days
  ///
  /// In en, this message translates to:
  /// **'We let you know'**
  String get startOfferWarn;

  /// Under the day of the first charge, on the line of the free days
  ///
  /// In en, this message translates to:
  /// **'First payment'**
  String get startOfferPay;

  /// The price after the free days; the words between the stars are set strong
  ///
  /// In en, this message translates to:
  /// **'Then *{price} a year*, {month} a month.\nCancel any time.'**
  String startOfferPrice(String price, String month);

  /// The same, where the store gives no price a month
  ///
  /// In en, this message translates to:
  /// **'Then *{price} a year*.\nCancel any time.'**
  String startOfferPriceOnly(String price);

  /// On the button: starts the free trial
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Start the free day} other{Start the {n} free days}}'**
  String startOfferStart(int n);

  /// The new reader’s gift
  ///
  /// In en, this message translates to:
  /// **'{n, select, 1{A day, on us} 7{A week, on us} other{{n} days, on us}}'**
  String startGiftTitle(String n);

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'All of Astute+. No card, no renewal.'**
  String get startGiftLine;

  /// When the gift ends; the words between the stars are set strong
  ///
  /// In en, this message translates to:
  /// **'Until *{date}*.\nThen your five stay free.'**
  String startGiftUntil(String date);

  /// On the button: on to the day’s cards
  ///
  /// In en, this message translates to:
  /// **'Let’s begin'**
  String get startGiftGo;

  /// On the pass of a reader coming back, over what follows
  ///
  /// In en, this message translates to:
  /// **'Your streak'**
  String get startBackStreak;

  /// Under "Your streak"
  ///
  /// In en, this message translates to:
  /// **'Safe'**
  String get startBackStreakSafe;

  /// On the same pass, over what follows
  ///
  /// In en, this message translates to:
  /// **'Your books'**
  String get startBackBooks;

  /// Under "Your books"
  ///
  /// In en, this message translates to:
  /// **'All here'**
  String get startBackBooksHere;

  /// Said once to a reader whose app is not in English, before the first card they see
  ///
  /// In en, this message translates to:
  /// **'For now, the cards are in English.'**
  String get startInEnglish;

  /// Under Twenty subjects, on the welcome: the reader picks theirs a moment later
  ///
  /// In en, this message translates to:
  /// **'You pick the ones you love.'**
  String get startOpenTwentyLine;

  /// The start: under 7 days, how hard that promise is: between Easy and Serious.
  ///
  /// In en, this message translates to:
  /// **'Steady'**
  String get startGoalSteady;

  /// The start made ready: the label of how much a day
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get startReadyEvery;

  /// The start made ready: how much a day, beside its label
  ///
  /// In en, this message translates to:
  /// **'5 cards, 2 minutes'**
  String get startReadyDaily;

  /// Button on a path's map: opens the whole of its road, every topic with its lessons
  ///
  /// In en, this message translates to:
  /// **'The whole path'**
  String get pathWhole;

  /// Button on the whole path: goes back to where the reader is on it
  ///
  /// In en, this message translates to:
  /// **'Back to where you are'**
  String get pathWhereYouAre;

  /// Over the name of the topic that comes next, at the foot of a topic's last lesson
  ///
  /// In en, this message translates to:
  /// **'Next topic'**
  String get pathNextTopic;

  /// Where a topic is on its subject's path: Topic 2 of 7
  ///
  /// In en, this message translates to:
  /// **'Topic {n} of {total}'**
  String pathTopicOf(int n, int total);

  /// In a lesson that has its name and not yet its words
  ///
  /// In en, this message translates to:
  /// **'This lesson is still being written.'**
  String get lessonDraft;

  /// Under the first parts of a subject's path, on the page of what stops the reader
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 topic of {subject}, in order} other{{n} topics of {subject}, in order}}'**
  String startTopics(int n, String subject);

  /// What the app does for a reader who knows nothing of a subject
  ///
  /// In en, this message translates to:
  /// **'We start from the basics.'**
  String get startLevelZeroDoes;

  /// What the app does for a reader who knows a little of a subject
  ///
  /// In en, this message translates to:
  /// **'A bit of everything.'**
  String get startLevelSomeDoes;

  /// What the app does for a reader who knows a lot of a subject
  ///
  /// In en, this message translates to:
  /// **'The less obvious first.'**
  String get startLevelLotsDoes;

  /// Title of the page that asks how long the reader has each day
  ///
  /// In en, this message translates to:
  /// **'How much time a day?'**
  String get startMinutesTitle;

  /// What two minutes a day hold
  ///
  /// In en, this message translates to:
  /// **'Your five cards'**
  String get startMinutesCards;

  /// Under what two minutes a day hold
  ///
  /// In en, this message translates to:
  /// **'Two minutes, and you’re done.'**
  String get startMinutesCardsLine;

  /// What five minutes a day hold
  ///
  /// In en, this message translates to:
  /// **'Five cards and a book’s idea'**
  String get startMinutesBook;

  /// Under what five minutes a day hold
  ///
  /// In en, this message translates to:
  /// **'One idea a day, a book a week.'**
  String get startMinutesBookLine;

  /// What ten minutes a day hold
  ///
  /// In en, this message translates to:
  /// **'Five cards, an idea, a lesson'**
  String get startMinutesCourse;

  /// Under what ten minutes a day hold
  ///
  /// In en, this message translates to:
  /// **'Ten minutes, and a subject takes shape.'**
  String get startMinutesCourseLine;

  /// What a goal of several days comes to, several hours in all
  ///
  /// In en, this message translates to:
  /// **'*{n} new things*, in {h} hours all told.'**
  String startGoalEchoHours(int n, int h);

  /// Under the goal promised, where the minutes a day were said
  ///
  /// In en, this message translates to:
  /// **'{n} days, {m} minutes a day.'**
  String startPromisedMinutes(int n, int m);

  /// What to train, on its poster: two short lines
  ///
  /// In en, this message translates to:
  /// **'{key, select, decisions{Decide\nbetter} money{Handle\nmoney} people{Read\npeople} talk{Speak\nwell} fakes{Spot\nfakes} focus{Stay\nfocused} other{{key}}}'**
  String startSkillCard(String key);

  /// Title of the page that says why the app works
  ///
  /// In en, this message translates to:
  /// **'Why it works'**
  String get startProofTitle;

  /// Under it: what the two numbers measure
  ///
  /// In en, this message translates to:
  /// **'What you still know after a week.'**
  String get startProofLine;

  /// After the first number, 40%
  ///
  /// In en, this message translates to:
  /// **'if you read it again'**
  String get startProofRead;

  /// After the second number, 61%
  ///
  /// In en, this message translates to:
  /// **'if you test yourself'**
  String get startProofTested;

  /// What the app does about it
  ///
  /// In en, this message translates to:
  /// **'Here the cards ask you first.'**
  String get startProofSaid;

  /// The study the numbers come from
  ///
  /// In en, this message translates to:
  /// **'Roediger and Karpicke, Psychological Science, 2006'**
  String get startProofSource;

  /// Title of the page that asks how the reader found the app
  ///
  /// In en, this message translates to:
  /// **'How did you find us?'**
  String get startFoundTitle;

  /// Under it
  ///
  /// In en, this message translates to:
  /// **'One tap, and it helps us a lot.'**
  String get startFoundLine;

  /// The ways a reader may have found the app, each on its poster: two short lines
  ///
  /// In en, this message translates to:
  /// **'{key, select, friend{From a\nfriend} video{In a\nvideo} store{In the\napp store} search{By\nsearching} press{Article\nor podcast} elsewhere{Somewhere\nelse} other{{key}}}'**
  String startFoundBy(String key);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'ja',
    'ko',
    'nl',
    'pl',
    'pt',
    'ru',
    'tr',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
